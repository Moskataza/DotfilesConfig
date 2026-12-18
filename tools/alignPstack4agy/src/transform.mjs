import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { auditCursorResiduals } from './audit.mjs';
import { applyAdaptationRules } from './rules.mjs';
import { readUpstreamPluginJson } from './upstream.mjs';

const MODULE_DIR = path.dirname(fileURLToPath(import.meta.url));
export const OVERLAYS_DIR = path.resolve(MODULE_DIR, '..', 'overlays');

export const OVERLAY_FILES = [
  { src: 'hooks.json', dest: 'hooks.json', mode: 0o644 },
  { src: 'session-start.sh', dest: 'hooks/session-start.sh', mode: 0o755 },
  { src: 'session-start-agy.md', dest: 'hooks/session-start-agy.md', mode: 0o644 },
  { src: 'agy-tools.md', dest: 'skills/poteto-mode/references/agy-tools.md', mode: 0o644 },
  { src: 'setup-pstack-SKILL.md', dest: 'skills/setup-pstack/SKILL.md', mode: 0o644 },
  { src: 'maintain-pstack-origin-SKILL.md', dest: 'skills/maintain-pstack-origin/SKILL.md', mode: 0o644 },
];

const ADAPTATION_HEADING = '## Antigravity Platform Adaptation';
const ADAPTATION_BLOCK = [
  ADAPTATION_HEADING,
  '',
  'On Antigravity CLI (`agy`), resolve every Cursor tool, model name, skill, and transcript path referenced by pstack through [`references/agy-tools.md`](references/agy-tools.md). Read this file in full with `read_file` when a task routes through `poteto-mode`.',
].join('\n');

function copyFilteredTree(sourceDir, targetDir, excludedTopLevel) {
  fs.mkdirSync(targetDir, { recursive: true });
  for (const entry of fs.readdirSync(sourceDir, { withFileTypes: true })) {
    if (excludedTopLevel.has(entry.name)) continue;
    const srcPath = path.join(sourceDir, entry.name);
    const destPath = path.join(targetDir, entry.name);
    fs.cpSync(srcPath, destPath, { recursive: true, force: true });
  }
}

export function injectAntigravityAdaptation(skillMarkdown) {
  if (
    skillMarkdown.includes(ADAPTATION_HEADING) ||
    skillMarkdown.includes('references/agy-tools.md')
  ) {
    return skillMarkdown;
  }

  const headingMatch = skillMarkdown.match(/^# Poteto mode[^\n]*$/m);
  if (headingMatch && headingMatch.index !== undefined) {
    const insertAt = headingMatch.index + headingMatch[0].length;
    const before = skillMarkdown.slice(0, insertAt);
    const after = skillMarkdown.slice(insertAt);
    return `${before}\n\n${ADAPTATION_BLOCK}${after.startsWith('\n') ? after : `\n${after}`}`;
  }

  const frontmatterMatch = skillMarkdown.match(/^---\n[\s\S]*?\n---\n?/);
  if (frontmatterMatch) {
    const insertAt = frontmatterMatch[0].length;
    const before = skillMarkdown.slice(0, insertAt).trimEnd();
    const after = skillMarkdown.slice(insertAt).replace(/^\n*/, '');
    return `${before}\n\n${ADAPTATION_BLOCK}\n\n${after}`;
  }

  return `${ADAPTATION_BLOCK}\n\n${skillMarkdown}`;
}

export function stagePlugin(sourceDir, stageDir, upstreamState, config) {
  const excluded = new Set([
    '.git',
    '.cursor-plugin',
    'automations',
    '.antigravity-plugin',
    '.align-manifest.json',
  ]);
  if (!config.includeAgents) {
    excluded.add('agents');
  }

  copyFilteredTree(sourceDir, stageDir, excluded);

  const ruleReport = applyAdaptationRules(stageDir, config);

  const upstreamPlugin = readUpstreamPluginJson(sourceDir);
  const agyPluginDir = path.join(stageDir, '.antigravity-plugin');
  fs.mkdirSync(agyPluginDir, { recursive: true });

  const baseDesc =
    typeof upstreamPlugin.description === 'string' && upstreamPlugin.description.trim()
      ? upstreamPlugin.description.trim()
      : 'Rigorous agent workflows you can parallelize with confidence.';
  const description = baseDesc.includes('cursor/plugins/pstack')
    ? baseDesc
    : `${baseDesc} Aligned for Antigravity CLI from cursor/plugins/pstack.`;

  const agyManifest = {
    name: 'pstack',
    version: upstreamState.version,
    description,
    author: 'Lauren Tan (poteto)',
    repository: 'https://github.com/cursor/plugins',
  };

  if (fs.existsSync(path.join(stageDir, 'assets', 'pstack-icon.png'))) {
    agyManifest.logo = 'assets/pstack-icon.png';
  }

  fs.writeFileSync(
    path.join(agyPluginDir, 'plugin.json'),
    `${JSON.stringify(agyManifest, null, 2)}\n`,
    'utf8',
  );

  for (const overlay of OVERLAY_FILES) {
    const srcPath = path.join(OVERLAYS_DIR, overlay.src);
    const destPath = path.join(stageDir, overlay.dest);
    fs.mkdirSync(path.dirname(destPath), { recursive: true });
    fs.copyFileSync(srcPath, destPath);
    fs.chmodSync(destPath, overlay.mode);
  }

  const potetoSkillPath = path.join(stageDir, 'skills', 'poteto-mode', 'SKILL.md');
  if (fs.existsSync(potetoSkillPath)) {
    const current = fs.readFileSync(potetoSkillPath, 'utf8');
    const updated = injectAntigravityAdaptation(current);
    if (updated !== current) {
      fs.writeFileSync(potetoSkillPath, updated, 'utf8');
    }
  }

  const auditReport = auditCursorResiduals(stageDir);

  const alignManifest = {
    tool: 'alignPstack4agy',
    schemaVersion: 2,
    upstream: {
      repo: config.upstreamRepo,
      branch: config.upstreamBranch,
      subdir: config.upstreamSubdir,
      ...upstreamState,
    },
    includeAgents: Boolean(config.includeAgents),
    ruleReport,
    auditReport: {
      clean: auditReport.clean,
      uncoveredCount: auditReport.uncoveredCount,
      allowlistedCount: auditReport.allowlistedCount,
    },
    alignedAt: new Date().toISOString(),
  };

  fs.writeFileSync(
    path.join(stageDir, '.align-manifest.json'),
    `${JSON.stringify(alignManifest, null, 2)}\n`,
    'utf8',
  );

  return { alignManifest, agyManifest, ruleReport, auditReport };
}
