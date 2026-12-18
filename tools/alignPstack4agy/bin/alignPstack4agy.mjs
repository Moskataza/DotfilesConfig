#!/usr/bin/env node

import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { auditCursorResiduals } from '../src/audit.mjs';
import { getTargetPluginDir, resolveConfig } from '../src/config.mjs';
import { atomicSwapPlugin, ensureModelSheet, rollbackPlugin } from '../src/install.mjs';
import { OVERLAYS_DIR, stagePlugin } from '../src/transform.mjs';
import { fetchUpstream, listSkillNames, readUpstreamState } from '../src/upstream.mjs';
import { validatePlugin } from '../src/validate.mjs';

const HELP_TEXT = `Usage: alignPstack4agy <command> [options]

Commands:
  plan      Stage upstream cursor/plugins/pstack in a temp dir, validate, audit Cursor residuals,
            and show the skill diff without modifying the target profile (alias: check)
  sync      Preview plan by default; pass --apply to atomically install into the target profile
  status    Show installed pstack alignment state and cached upstream version
  diff      Compare installed pstack version and skills against upstream
  verify    Validate an installed pstack plugin directory, test its SessionStart hook,
            and audit for uncovered Cursor residuals
  rollback  Restore the previous plugin install from pstack.prev

Options:
  --target <dir>      Target Antigravity profile dir (default: $AGY_PSTACK_ORIGIN_DIR or ~/.agy-profiles/pstack-origin)
  --cache-dir <dir>   Local sparse-checkout cache dir (default: ~/.cache/alignPstack4agy/cursor-plugins)
  --ref <git-ref>     Pin upstream checkout to a specific git ref, tag, or commit SHA
  --source-dir <dir>  Use a local pstack directory instead of fetching from GitHub
  --include-agents    Keep upstream agents/ directory instead of stripping it
  --apply             Commit staged changes to the target profile (required for sync to write)
  --dry-run           Alias for non-applying plan preview
  --json              Emit machine-readable JSON output (for plan/check/sync preview/verify)
  -h, --help          Show this help message
`;

function readJsonIfExists(filePath) {
  if (!fs.existsSync(filePath)) return null;
  try {
    return JSON.parse(fs.readFileSync(filePath, 'utf8'));
  } catch {
    return null;
  }
}

function resolveUpstreamSource(config, { allowFetch = true } = {}) {
  if (config.sourceDir) {
    if (!fs.existsSync(config.sourceDir)) {
      throw new Error(`Source directory not found: ${config.sourceDir}`);
    }
    return { repoDir: null, sourceDir: config.sourceDir };
  }

  const cachedSource = path.join(config.cacheDir, config.upstreamSubdir);
  if (!allowFetch) {
    if (fs.existsSync(cachedSource)) {
      return { repoDir: config.cacheDir, sourceDir: cachedSource };
    }
    return null;
  }

  return fetchUpstream(config);
}

function hashDirectory(dirPath) {
  const hash = crypto.createHash('sha256');
  const walk = (current) => {
    const entries = fs.readdirSync(current, { withFileTypes: true });
    entries.sort((a, b) => a.name.localeCompare(b.name));
    for (const entry of entries) {
      const abs = path.join(current, entry.name);
      const rel = path.relative(dirPath, abs).split(path.sep).join('/');
      if (entry.isDirectory()) {
        hash.update(`D:${rel}\0`);
        walk(abs);
      } else if (entry.isFile()) {
        hash.update(`F:${rel}\0`);
        hash.update(fs.readFileSync(abs));
        hash.update('\0');
      }
    }
  };
  walk(dirPath);
  return hash.digest('hex');
}

function computeSkillDiff(stageDir, targetPluginDir) {
  const stagedSkills = new Set(listSkillNames(stageDir));
  const installedSkills = new Set(fs.existsSync(targetPluginDir) ? listSkillNames(targetPluginDir) : []);

  const added = [...stagedSkills].filter((s) => !installedSkills.has(s)).sort();
  const removed = [...installedSkills].filter((s) => !stagedSkills.has(s)).sort();
  const changed = [];

  for (const skill of [...stagedSkills].sort()) {
    if (!installedSkills.has(skill)) continue;
    const stagedHash = hashDirectory(path.join(stageDir, 'skills', skill));
    const installedHash = hashDirectory(path.join(targetPluginDir, 'skills', skill));
    if (stagedHash !== installedHash) {
      changed.push(skill);
    }
  }

  return {
    installedCount: installedSkills.size,
    stagedCount: stagedSkills.size,
    added,
    removed,
    changed,
  };
}

function printPlanReport(report, { fromSync = false } = {}) {
  console.log(`Plan for pstack@${report.upstream.version} (${report.upstream.shortSha})`);
  console.log(`Target: ${report.targetPluginDir}`);
  console.log(`Previous: ${report.previousVersion}`);
  console.log(
    `Skills: ${report.skillDiff.installedCount} -> ${report.skillDiff.stagedCount} ` +
      `(added: ${report.skillDiff.added.length}, removed: ${report.skillDiff.removed.length}, changed: ${report.skillDiff.changed.length})`,
  );
  if (report.skillDiff.added.length > 0) {
    console.log(`  Added: ${report.skillDiff.added.join(', ')}`);
  }
  if (report.skillDiff.removed.length > 0) {
    console.log(`  Removed: ${report.skillDiff.removed.join(', ')}`);
  }
  if (report.skillDiff.changed.length > 0) {
    console.log(`  Changed: ${report.skillDiff.changed.join(', ')}`);
  }

  console.log(
    `Adaptation rules: ${report.ruleReport.totalReplacements} replacements across ${report.ruleReport.totalFilesModified} files`,
  );
  for (const rule of report.ruleReport.rules) {
    console.log(`  - ${rule.id}: ${rule.replacements} replacements (${rule.filesModified} files)`);
  }

  console.log(`Validation: ${report.validation.ok ? 'PASS' : 'FAIL'}`);
  for (const err of report.validation.errors) {
    console.error(`  - FAIL ${err}`);
  }
  for (const warning of report.validation.warnings) {
    console.warn(`  - WARN ${warning}`);
  }

  console.log(
    `Cursor residual audit: ${report.auditReport.clean ? 'CLEAN' : 'UNCOVERED'} ` +
      `(${report.auditReport.uncoveredCount} uncovered, ${report.auditReport.allowlistedCount} allowlisted)`,
  );
  for (const hit of report.auditReport.uncovered.slice(0, 20)) {
    console.warn(`  - [${hit.ruleId}] ${hit.file}:${hit.line} (${hit.match})`);
  }
  if (report.auditReport.uncovered.length > 20) {
    console.warn(`  ... and ${report.auditReport.uncovered.length - 20} more`);
  }

  if (fromSync) {
    console.log(`No changes written to ${report.targetProfileDir}. Pass --apply to commit.`);
  }
}

function cmdPlan(config, { fromSync = false } = {}) {
  const { repoDir, sourceDir } = resolveUpstreamSource(config, { allowFetch: true });
  const upstreamState = readUpstreamState(sourceDir, repoDir);
  const targetPluginDir = getTargetPluginDir(config.targetProfileDir);
  const prevManifest = readJsonIfExists(path.join(targetPluginDir, '.align-manifest.json'));
  const previousVersion = prevManifest?.upstream
    ? `${prevManifest.upstream.version} (${prevManifest.upstream.shortSha})`
    : 'none';

  const stageDir = fs.mkdtempSync(path.join(os.tmpdir(), '.pstack-plan-'));
  try {
    const { ruleReport, auditReport } = stagePlugin(sourceDir, stageDir, upstreamState, config);
    const validation = validatePlugin(stageDir, { includeAgents: config.includeAgents });
    const skillDiff = computeSkillDiff(stageDir, targetPluginDir);

    const report = {
      applied: false,
      targetProfileDir: config.targetProfileDir,
      targetPluginDir,
      previousVersion,
      upstream: upstreamState,
      includeAgents: Boolean(config.includeAgents),
      skillDiff,
      ruleReport,
      validation,
      auditReport,
      ...(fromSync ? { hint: 'Pass --apply to commit changes to the target profile.' } : {}),
    };

    if (config.json) {
      console.log(JSON.stringify(report, null, 2));
    } else {
      printPlanReport(report, { fromSync });
    }

    return validation.ok ? 0 : 1;
  } finally {
    fs.rmSync(stageDir, { recursive: true, force: true });
  }
}

function cmdSync(config) {
  if (!config.apply || config.dryRun) {
    return cmdPlan(config, { fromSync: true });
  }

  const { repoDir, sourceDir } = resolveUpstreamSource(config, { allowFetch: true });
  const upstreamState = readUpstreamState(sourceDir, repoDir);
  const targetPluginDir = getTargetPluginDir(config.targetProfileDir);
  const prevManifest = readJsonIfExists(path.join(targetPluginDir, '.align-manifest.json'));

  const stageParent = path.dirname(targetPluginDir);
  fs.mkdirSync(stageParent, { recursive: true });
  const stageDir = fs.mkdtempSync(path.join(stageParent, '.pstack-stage-'));

  try {
    const { ruleReport, auditReport } = stagePlugin(sourceDir, stageDir, upstreamState, config);
    const validation = validatePlugin(stageDir, { includeAgents: config.includeAgents });

    if (!validation.ok) {
      fs.rmSync(stageDir, { recursive: true, force: true });
      console.error('Validation failed; target profile was not modified:');
      for (const err of validation.errors) {
        console.error(`  - ${err}`);
      }
      return 1;
    }

    for (const warning of validation.warnings) {
      console.warn(`Warning: ${warning}`);
    }

    const swap = atomicSwapPlugin(stageDir, targetPluginDir);
    const sheet = ensureModelSheet(
      config.targetProfileDir,
      path.join(OVERLAYS_DIR, 'pstack-models.md'),
    );

    const prevLabel = prevManifest?.upstream
      ? `${prevManifest.upstream.version} (${prevManifest.upstream.shortSha})`
      : 'none';
    console.log(`Installed pstack@${upstreamState.version} (${upstreamState.shortSha}) [previous: ${prevLabel}]`);
    console.log(`Target: ${swap.targetPluginDir}`);
    console.log(`Skills: ${upstreamState.skills.length}`);
    console.log(
      `Adaptation rules: ${ruleReport.totalReplacements} replacements across ${ruleReport.totalFilesModified} files`,
    );
    console.log(
      `Cursor residual audit: ${auditReport.clean ? 'CLEAN' : 'UNCOVERED'} ` +
        `(${auditReport.uncoveredCount} uncovered, ${auditReport.allowlistedCount} allowlisted)`,
    );
    console.log(`Model sheet: ${sheet.path} (${sheet.created ? 'created' : 'preserved'})`);
    if (swap.prevDir) {
      console.log(`Rollback backup: ${swap.prevDir}`);
    }
    return 0;
  } catch (err) {
    fs.rmSync(stageDir, { recursive: true, force: true });
    throw err;
  }
}

function cmdStatus(config) {
  const targetPluginDir = getTargetPluginDir(config.targetProfileDir);
  const alignManifest = readJsonIfExists(path.join(targetPluginDir, '.align-manifest.json'));
  const agyManifest = readJsonIfExists(path.join(targetPluginDir, '.antigravity-plugin', 'plugin.json'));
  const sheetPath = path.join(config.targetProfileDir, '.agents', 'pstack-models.md');
  const prevExists = fs.existsSync(`${targetPluginDir}.prev`);

  console.log(`Target profile: ${config.targetProfileDir}`);
  console.log(`Plugin dir: ${targetPluginDir}`);

  if (!fs.existsSync(targetPluginDir)) {
    console.log('Installed: no');
  } else {
    const version = alignManifest?.upstream?.version || agyManifest?.version || 'unknown';
    const shortSha = alignManifest?.upstream?.shortSha || 'unmanaged';
    const skills = alignManifest?.upstream?.skills || listSkillNames(targetPluginDir);
    console.log(`Installed: yes (pstack@${version}, ${shortSha})`);
    console.log(`Skills: ${skills.length}`);
    console.log(`Include agents: ${Boolean(alignManifest?.includeAgents ?? fs.existsSync(path.join(targetPluginDir, 'agents')))}`);
    if (alignManifest?.auditReport) {
      console.log(
        `Cursor residuals: ${alignManifest.auditReport.uncoveredCount} uncovered, ` +
          `${alignManifest.auditReport.allowlistedCount} allowlisted`,
      );
    }
    if (alignManifest?.alignedAt) {
      console.log(`Aligned at: ${alignManifest.alignedAt}`);
    }
  }

  console.log(`Model sheet: ${fs.existsSync(sheetPath) ? sheetPath : 'missing'}`);
  console.log(`Rollback backup: ${prevExists ? `${targetPluginDir}.prev` : 'none'}`);

  const cached = resolveUpstreamSource(config, { allowFetch: false });
  if (cached) {
    try {
      const state = readUpstreamState(cached.sourceDir, cached.repoDir);
      console.log(`Upstream cache: pstack@${state.version} (${state.shortSha}, ${state.skills.length} skills)`);
    } catch {
      console.log(`Upstream cache: unreadable (${cached.sourceDir})`);
    }
  } else {
    console.log(`Upstream cache: not initialized (${config.cacheDir})`);
  }

  return 0;
}

function cmdDiff(config) {
  const targetPluginDir = getTargetPluginDir(config.targetProfileDir);
  const alignManifest = readJsonIfExists(path.join(targetPluginDir, '.align-manifest.json'));
  const installedVersion = alignManifest?.upstream?.version || 'none';
  const installedSha = alignManifest?.upstream?.shortSha || 'none';
  const installedSkills = new Set(
    alignManifest?.upstream?.skills || (fs.existsSync(targetPluginDir) ? listSkillNames(targetPluginDir) : []),
  );

  const source = resolveUpstreamSource(config, { allowFetch: !config.sourceDir });
  const upstreamState = readUpstreamState(source.sourceDir, source.repoDir);
  const upstreamSkills = new Set(upstreamState.skills);

  const added = [...upstreamSkills].filter((s) => !installedSkills.has(s)).sort();
  const removed = [...installedSkills].filter((s) => !upstreamSkills.has(s)).sort();

  console.log(`Version: ${installedVersion} (${installedSha}) -> ${upstreamState.version} (${upstreamState.shortSha})`);
  console.log(`Skills: ${installedSkills.size} -> ${upstreamSkills.size}`);

  if (added.length > 0) {
    console.log(`Added skills (${added.length}): ${added.join(', ')}`);
  }
  if (removed.length > 0) {
    console.log(`Removed skills (${removed.length}): ${removed.join(', ')}`);
  }
  if (
    installedVersion === upstreamState.version &&
    installedSha === upstreamState.shortSha &&
    added.length === 0 &&
    removed.length === 0
  ) {
    console.log('Status: up to date');
  }

  return 0;
}

function cmdVerify(config) {
  const targetPluginDir = getTargetPluginDir(config.targetProfileDir);
  const alignManifest = readJsonIfExists(path.join(targetPluginDir, '.align-manifest.json'));
  const includeAgents = config.includeAgentsExplicit
    ? config.includeAgents
    : Boolean(alignManifest?.includeAgents);

  const result = validatePlugin(targetPluginDir, { includeAgents });
  const auditReport = fs.existsSync(targetPluginDir)
    ? auditCursorResiduals(targetPluginDir)
    : { clean: false, uncoveredCount: 0, allowlistedCount: 0, uncovered: [], allowlisted: [] };

  const ok = result.ok && auditReport.clean;

  if (config.json) {
    console.log(JSON.stringify({ ok, validation: result, auditReport }, null, 2));
    return ok ? 0 : 1;
  }

  for (const check of result.checks) {
    console.log(`${check.ok ? 'PASS' : 'FAIL'} ${check.name}: ${check.message}`);
  }
  if (fs.existsSync(targetPluginDir)) {
    console.log(
      `${auditReport.clean ? 'PASS' : 'FAIL'} cursor-residuals: ` +
        `${auditReport.uncoveredCount} uncovered (${auditReport.allowlistedCount} allowlisted)`,
    );
    for (const hit of auditReport.uncovered.slice(0, 20)) {
      console.warn(`  - [${hit.ruleId}] ${hit.file}:${hit.line} (${hit.match})`);
    }
    if (auditReport.uncovered.length > 20) {
      console.warn(`  ... and ${auditReport.uncovered.length - 20} more`);
    }
  }
  for (const warning of result.warnings) {
    console.warn(`WARN ${warning}`);
  }

  return ok ? 0 : 1;
}

function cmdRollback(config) {
  const targetPluginDir = getTargetPluginDir(config.targetProfileDir);
  const result = rollbackPlugin(targetPluginDir);
  const restoredManifest = readJsonIfExists(path.join(targetPluginDir, '.align-manifest.json'));
  const label = restoredManifest?.upstream
    ? `pstack@${restoredManifest.upstream.version} (${restoredManifest.upstream.shortSha})`
    : 'previous install';
  console.log(`Rolled back ${result.targetPluginDir} to ${label}`);
  return 0;
}

function main() {
  let config;
  try {
    config = resolveConfig(process.argv.slice(2), process.env);
  } catch (err) {
    console.error(`Error: ${err.message}`);
    console.error('Run with --help for usage.');
    process.exit(1);
  }

  if (config.help || !config.command) {
    console.log(HELP_TEXT.trimEnd());
    process.exit(config.help ? 0 : 1);
  }

  try {
    let code = 0;
    switch (config.command) {
      case 'plan':
      case 'check':
        code = cmdPlan(config);
        break;
      case 'sync':
        code = cmdSync(config);
        break;
      case 'status':
        code = cmdStatus(config);
        break;
      case 'diff':
        code = cmdDiff(config);
        break;
      case 'verify':
        code = cmdVerify(config);
        break;
      case 'rollback':
        code = cmdRollback(config);
        break;
      default:
        throw new Error(`Unsupported command: ${config.command}`);
    }
    process.exit(code);
  } catch (err) {
    console.error(`Error: ${err.message}`);
    process.exit(1);
  }
}

main();
