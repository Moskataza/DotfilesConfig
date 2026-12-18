import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';
import { auditCursorResiduals } from '../src/audit.mjs';
import { getTargetPluginDir, resolveConfig } from '../src/config.mjs';
import { atomicSwapPlugin, ensureModelSheet, rollbackPlugin } from '../src/install.mjs';
import { ADAPTATION_RULES, applyAdaptationRules } from '../src/rules.mjs';
import { injectAntigravityAdaptation, OVERLAYS_DIR, stagePlugin } from '../src/transform.mjs';
import { fetchUpstream, readUpstreamState } from '../src/upstream.mjs';
import { validatePlugin } from '../src/validate.mjs';

const TEST_DIR = path.dirname(fileURLToPath(import.meta.url));
const CLI_PATH = path.resolve(TEST_DIR, '..', 'bin', 'alignPstack4agy.mjs');

function makeTempDir(prefix = 'align-pstack-test-') {
  return fs.mkdtempSync(path.join(os.tmpdir(), prefix));
}

function createUpstreamFixture(
  rootDir,
  { version = '1.2.3', skills = ['poteto-mode', 'tdd', 'how'], includeIcon = true } = {},
) {
  fs.mkdirSync(path.join(rootDir, '.cursor-plugin'), { recursive: true });
  fs.writeFileSync(
    path.join(rootDir, '.cursor-plugin', 'plugin.json'),
    JSON.stringify({ name: 'pstack', version, description: 'Upstream pstack plugin.' }, null, 2),
    'utf8',
  );
  fs.mkdirSync(path.join(rootDir, 'agents'), { recursive: true });
  fs.writeFileSync(path.join(rootDir, 'agents', 'poteto-agent.md'), '# Agent\n', 'utf8');
  fs.mkdirSync(path.join(rootDir, 'automations'), { recursive: true });
  fs.writeFileSync(path.join(rootDir, 'automations', 'auto.json'), '{}\n', 'utf8');

  if (includeIcon) {
    fs.mkdirSync(path.join(rootDir, 'assets'), { recursive: true });
    fs.writeFileSync(path.join(rootDir, 'assets', 'pstack-icon.png'), Buffer.from([137, 80, 78, 71]));
  }

  for (const skill of skills) {
    const skillDir = path.join(rootDir, 'skills', skill);
    fs.mkdirSync(skillDir, { recursive: true });
    const body =
      skill === 'poteto-mode'
        ? [
            '---',
            'name: poteto-mode',
            'description: poteto mode',
            'disable-model-invocation: true',
            'icon: crown',
            'color: yellow',
            '---',
            '',
            '# Poteto mode',
            '',
            'Follow the playbooks.',
            '',
          ].join('\n')
        : `---\nname: ${skill}\ndescription: ${skill} skill\ndisable-model-invocation: true\n---\n\n# ${skill}\n`;
    fs.writeFileSync(path.join(skillDir, 'SKILL.md'), body, 'utf8');
  }
}

function runCli(args, env = {}) {
  return spawnSync(process.execPath, [CLI_PATH, ...args], {
    encoding: 'utf8',
    env: { ...process.env, ...env },
  });
}

test('resolveConfig defaults targetProfileDir to ~/.agy-profiles/pstack-origin and parses v2 flags', () => {
  const fakeHome = '/tmp/fake-home-pstack';
  const cfgDefault = resolveConfig(['plan'], { HOME: fakeHome });
  assert.equal(cfgDefault.command, 'plan');
  assert.equal(cfgDefault.targetProfileDir, path.join(fakeHome, '.agy-profiles', 'pstack-origin'));
  assert.equal(cfgDefault.apply, false);
  assert.equal(cfgDefault.json, false);

  const cfgEnv = resolveConfig(['check', '--json'], {
    HOME: fakeHome,
    AGY_PSTACK_ORIGIN_DIR: '~/custom-origin',
  });
  assert.equal(cfgEnv.command, 'check');
  assert.equal(cfgEnv.json, true);
  assert.equal(cfgEnv.targetProfileDir, path.join(fakeHome, 'custom-origin'));

  const cfgApply = resolveConfig(['sync', '--apply'], { HOME: fakeHome });
  assert.equal(cfgApply.command, 'sync');
  assert.equal(cfgApply.apply, true);
});

test('all 7 adaptation rules + setup-pstack overlay transform Cursor constructs cleanly', () => {
  const tmp = makeTempDir();
  try {
    const upstreamDir = path.join(tmp, 'upstream');
    const stageDir = path.join(tmp, 'stage');
    createUpstreamFixture(upstreamDir, {
      version: '0.15.51',
      skills: ['poteto-mode', 'setup-pstack', 'automate-me', 'recall', 'no-prose', 'poteto-help', 'arena'],
    });

    // Inject representative Cursor constructs across skills
    fs.writeFileSync(
      path.join(upstreamDir, 'skills', 'poteto-mode', 'SKILL.md'),
      [
        '---',
        'name: poteto-mode',
        'description: poteto mode',
        'user-invocable: true',
        'disable-model-invocation: true',
        'icon: crown',
        'color: yellow',
        '---',
        '',
        '# Poteto mode',
        '',
        '- Read `~/.cursor/rules/pstack-models.mdc`.',
        '- Before commit -> `/deslop` from the `cursor-team-kit` plugin.',
        '- Shipping UI / IDE / CLI -> `control-ui` or `control-cli` from `cursor-team-kit`.',
        '- Spawn `generalPurpose` or a Cursor cloud agent.',
        '- Default models: `claude-opus-5-5-xhigh-fast`, `claude-opus-5-5-high-fast`, `claude-opus-5-5-medium-fast`, `claude-opus-5-5-low-fast`, `claude-fable-5-2-high`, `gemini-4-neon-xhigh`, `gemini-4-neon-high`, `gemini-4-neon-medium`.',
        '',
      ].join('\n'),
      'utf8',
    );

    fs.mkdirSync(path.join(upstreamDir, 'skills', 'poteto-mode', 'scripts'), { recursive: true });
    const auditScriptPath = path.join(upstreamDir, 'skills', 'poteto-mode', 'scripts', 'worktree-audit.sh');
    fs.writeFileSync(
      auditScriptPath,
      [
        '#!/usr/bin/env bash',
        '# Transcripts dir: ~/.cursor/projects/<slugified-repo-path>/agent-transcripts.',
        'slug=$(printf \'%s\' "$main_wt" | sed \'s#^/##; s#/#-#g\')',
        'transcripts="$HOME/.cursor/projects/$slug/agent-transcripts"',
        'f=$(rg -l -e "${wt}/" -e "${wt}\\"" "$transcripts" 2>/dev/null)',
        '',
      ].join('\n'),
      'utf8',
    );
    fs.chmodSync(auditScriptPath, 0o755);

    fs.writeFileSync(
      path.join(upstreamDir, 'skills', 'automate-me', 'SKILL.md'),
      [
        '---',
        'name: automate-me',
        'description: automate me',
        'disable-model-invocation: true',
        '---',
        '',
        "Use Cursor's built-in `create-skill` and `AskQuestion`.",
        'Write to `.cursor/skills/me/SKILL.md` or `~/.cursor/skills/me/SKILL.md`.',
        "Read the workspace's `agent-transcripts/` directory, not `~/.cursor/projects/*/`.",
        '',
      ].join('\n'),
      'utf8',
    );

    fs.writeFileSync(
      path.join(upstreamDir, 'skills', 'recall', 'SKILL.md'),
      [
        '---',
        'name: recall',
        'description: recall',
        '---',
        '',
        'Transcripts live at `~/.cursor/projects/<slug>/agent-transcripts/<uuid>/<uuid>.jsonl`.',
        '',
      ].join('\n'),
      'utf8',
    );

    fs.writeFileSync(
      path.join(upstreamDir, 'skills', 'no-prose', 'SKILL.md'),
      [
        '---',
        'name: no-prose',
        'description: audit prose',
        'disable-model-invocation: true',
        '---',
        '',
        'Audit `.cursor/rules/` and `.cursor/skills/` in user repos.',
        '',
      ].join('\n'),
      'utf8',
    );

    fs.writeFileSync(
      path.join(upstreamDir, 'skills', 'poteto-help', 'SKILL.md'),
      [
        '---',
        'name: poteto-help',
        'description: help',
        '---',
        '',
        '- `/deslop`, `control-cli`, and `control-ui` ship in the `cursor-team-kit` plugin.',
        '- Run `/deslop` from `cursor-team-kit`.',
        '- Use the `deslop` skill from the `cursor-team-kit` plugin (`/deslop`).',
        '',
      ].join('\n'),
      'utf8',
    );

    fs.writeFileSync(
      path.join(upstreamDir, 'skills', 'setup-pstack', 'SKILL.md'),
      '---\nname: setup-pstack\ndescription: old cursor setup\n---\n\nWrite `~/.cursor/rules/pstack-models.mdc` with `claude-opus-5-5-xhigh-fast`.\n',
      'utf8',
    );

    assert.equal(ADAPTATION_RULES.length, 7);

    const config = resolveConfig(['plan', '--target', path.join(tmp, 'profile')], process.env);
    const { ruleReport, auditReport } = stagePlugin(
      upstreamDir,
      stageDir,
      readUpstreamState(upstreamDir),
      config,
    );

    assert.equal(ruleReport.rules.length, 7);
    assert.ok(ruleReport.totalReplacements > 0);
    for (const r of ruleReport.rules) {
      assert.ok(r.replacements > 0, `Expected rule ${r.id} to make at least 1 replacement`);
    }

    // Rule 1: frontmatter stripped, user-invocable preserved
    const potetoMd = fs.readFileSync(path.join(stageDir, 'skills', 'poteto-mode', 'SKILL.md'), 'utf8');
    assert.match(potetoMd, /user-invocable: true/);
    assert.doesNotMatch(potetoMd, /^icon:/m);
    assert.doesNotMatch(potetoMd, /^color:/m);
    assert.doesNotMatch(potetoMd, /^disable-model-invocation:/m);

    // Rule 2: model sheet path
    assert.match(potetoMd, /\$\{AGY_PROFILE_DIR:-~\/\.agy-profiles\/pstack-origin\}\/\.agents\/pstack-models\.md/);
    assert.doesNotMatch(potetoMd, /pstack-models\.mdc/);

    // Rule 3: .cursor/skills/ rewritten except no-prose/SKILL.md
    const automateMd = fs.readFileSync(path.join(stageDir, 'skills', 'automate-me', 'SKILL.md'), 'utf8');
    assert.match(automateMd, /\.agents\/skills\/me\/SKILL\.md/);
    assert.match(automateMd, /~\/\.gemini\/config\/skills\/me\/SKILL\.md/);
    const noProseMd = fs.readFileSync(path.join(stageDir, 'skills', 'no-prose', 'SKILL.md'), 'utf8');
    assert.match(noProseMd, /\.cursor\/skills\//);

    // Rule 4: transcript paths + worktree-audit.sh + 0755 preserved
    const recallMd = fs.readFileSync(path.join(stageDir, 'skills', 'recall', 'SKILL.md'), 'utf8');
    assert.match(
      recallMd,
      /~\/\.gemini\/antigravity-cli\/brain\/<conversation-id>\/\.system_generated\/logs\/transcript\.jsonl/,
    );
    assert.match(automateMd, /~\/\.gemini\/antigravity-cli\/brain\//);
    const stagedScript = path.join(stageDir, 'skills', 'poteto-mode', 'scripts', 'worktree-audit.sh');
    const scriptText = fs.readFileSync(stagedScript, 'utf8');
    assert.match(scriptText, /transcripts="\$HOME\/\.gemini\/antigravity-cli\/brain"/);
    assert.match(scriptText, /--glob 'transcript\.jsonl'/);
    assert.doesNotMatch(scriptText, /agent-transcripts/);
    assert.equal(fs.statSync(stagedScript).mode & 0o777, 0o755);

    // Rule 5: interaction primitives
    assert.match(automateMd, /Antigravity's built-in `agy-customizations`/);
    assert.match(automateMd, /`ask_question`/);
    assert.match(potetoMd, /`self`/);
    assert.match(potetoMd, /background subagent/);

    // Rule 6: cursor-team-kit
    assert.match(potetoMd, /direct git diff cleanup pass/);
    assert.match(potetoMd, /\.agents\/skills\/verify-<app>\/ or run_command/);
    const helpMd = fs.readFileSync(path.join(stageDir, 'skills', 'poteto-help', 'SKILL.md'), 'utf8');
    assert.doesNotMatch(helpMd, /cursor-team-kit/);

    // Rule 7: model slugs
    assert.doesNotMatch(potetoMd, /claude-fable-|claude-opus-5-5-|gemini-4-neon-/);
    assert.match(potetoMd, /`pro`/);
    assert.match(potetoMd, /`flash`/);
    assert.match(potetoMd, /`flash_lite`/);

    // setup-pstack overlay replaced upstream setup-pstack/SKILL.md
    const setupMd = fs.readFileSync(path.join(stageDir, 'skills', 'setup-pstack', 'SKILL.md'), 'utf8');
    assert.match(setupMd, /ask_question/);
    assert.match(setupMd, /flash_lite/);
    assert.match(setupMd, /session hook: on/);
    assert.doesNotMatch(setupMd, /pstack-models\.mdc/);

    // Audit report must be clean (0 uncovered) while allowlisting agy-tools.md and no-prose/SKILL.md
    assert.equal(auditReport.clean, true, `Unexpected uncovered hits: ${JSON.stringify(auditReport.uncovered)}`);
    assert.equal(auditReport.uncoveredCount, 0);
    assert.ok(auditReport.allowlistedCount > 0);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});

test('auditCursorResiduals catches intentionally injected Cursor residual (known-bad control)', () => {
  const tmp = makeTempDir();
  try {
    const upstreamDir = path.join(tmp, 'upstream');
    const stageDir = path.join(tmp, 'stage');
    createUpstreamFixture(upstreamDir, { skills: ['poteto-mode', 'tdd'] });
    const config = resolveConfig(['plan', '--target', path.join(tmp, 'profile')], process.env);
    stagePlugin(upstreamDir, stageDir, readUpstreamState(upstreamDir), config);

    const cleanAudit = auditCursorResiduals(stageDir);
    assert.equal(cleanAudit.clean, true);
    assert.equal(cleanAudit.uncoveredCount, 0);

    // Inject known-bad Cursor residuals into a non-allowlisted skill
    fs.appendFileSync(
      path.join(stageDir, 'skills', 'tdd', 'SKILL.md'),
      '\nCall AskQuestion and read ~/.cursor/rules/pstack-models.mdc with claude-opus-5-5-high-fast.\n',
      'utf8',
    );

    const badAudit = auditCursorResiduals(stageDir);
    assert.equal(badAudit.clean, false);
    assert.ok(badAudit.uncoveredCount >= 3);
    const ruleIds = new Set(badAudit.uncovered.map((u) => u.ruleId));
    assert.ok(ruleIds.has('cursor-ask-question'));
    assert.ok(ruleIds.has('pstack-models-mdc'));
    assert.ok(ruleIds.has('cursor-model-slugs'));

    // Applying adaptation rules directly on a fixture is idempotent
    const directReport = applyAdaptationRules(stageDir, config);
    assert.ok(directReport.totalReplacements >= 3);
    assert.equal(auditCursorResiduals(stageDir).clean, true);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});

test('stagePlugin + validatePlugin transforms fixture, strips agents, and verifies hooks', () => {
  const tmp = makeTempDir();
  try {
    const upstreamDir = path.join(tmp, 'upstream');
    const stageDir = path.join(tmp, 'stage');
    createUpstreamFixture(upstreamDir, { version: '0.9.200' });

    const config = resolveConfig(['sync', '--apply', '--target', path.join(tmp, 'profile')], process.env);
    const upstreamState = readUpstreamState(upstreamDir);
    assert.equal(upstreamState.version, '0.9.200');
    assert.deepEqual(upstreamState.skills, ['how', 'poteto-mode', 'tdd']);

    stagePlugin(upstreamDir, stageDir, upstreamState, config);

    // Verify generated manifest
    const agyManifest = JSON.parse(
      fs.readFileSync(path.join(stageDir, '.antigravity-plugin', 'plugin.json'), 'utf8'),
    );
    assert.equal(agyManifest.name, 'pstack');
    assert.equal(agyManifest.version, '0.9.200');
    assert.equal(agyManifest.author, 'Lauren Tan (poteto)');
    assert.equal(agyManifest.logo, 'assets/pstack-icon.png');
    assert.match(agyManifest.description, /cursor\/plugins\/pstack/);

    // Verify excluded dirs
    assert.equal(fs.existsSync(path.join(stageDir, 'agents')), false);
    assert.equal(fs.existsSync(path.join(stageDir, 'automations')), false);
    assert.equal(fs.existsSync(path.join(stageDir, '.cursor-plugin')), false);

    // Verify SKILL.md injection and idempotency
    const skillPath = path.join(stageDir, 'skills', 'poteto-mode', 'SKILL.md');
    const skillText = fs.readFileSync(skillPath, 'utf8');
    assert.match(skillText, /## Antigravity Platform Adaptation/);
    assert.match(skillText, /references\/agy-tools\.md/);
    assert.equal(injectAntigravityAdaptation(skillText), skillText);

    // Verify .align-manifest.json (v2)
    const alignManifest = JSON.parse(
      fs.readFileSync(path.join(stageDir, '.align-manifest.json'), 'utf8'),
    );
    assert.equal(alignManifest.tool, 'alignPstack4agy');
    assert.equal(alignManifest.schemaVersion, 2);
    assert.equal(alignManifest.includeAgents, false);
    assert.equal(alignManifest.upstream.version, '0.9.200');
    assert.deepEqual(alignManifest.upstream.skills, ['how', 'poteto-mode', 'tdd']);
    assert.equal(alignManifest.auditReport.clean, true);
    assert.equal(alignManifest.auditReport.uncoveredCount, 0);
    assert.ok(Array.isArray(alignManifest.ruleReport.rules));

    // Validate plugin (includes live hook ON and OFF execution)
    const validation = validatePlugin(stageDir, { includeAgents: false });
    assert.equal(validation.ok, true, `Expected valid plugin, errors: ${validation.errors.join('; ')}`);
    assert.equal(validation.warnings.length, 0);

    // Also verify hook OFF via pstack-models.md ("session hook: off")
    const offProfile = path.join(tmp, 'off-profile');
    fs.mkdirSync(path.join(offProfile, '.agents'), { recursive: true });
    fs.writeFileSync(path.join(offProfile, '.agents', 'pstack-models.md'), 'session hook: off\n', 'utf8');
    const offSheetRun = spawnSync('./hooks/session-start.sh', [], {
      cwd: stageDir,
      encoding: 'utf8',
      env: { ...process.env, AGY_PROFILE_DIR: offProfile, AGY_PSTACK_ORIGIN_DIR: offProfile },
    });
    assert.equal(offSheetRun.status, 0);
    assert.equal(offSheetRun.stdout, '');
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});

test('stagePlugin with --include-agents preserves agents/ and passes validation', () => {
  const tmp = makeTempDir();
  try {
    const upstreamDir = path.join(tmp, 'upstream');
    const stageDir = path.join(tmp, 'stage');
    createUpstreamFixture(upstreamDir, { version: '0.9.201', includeIcon: false });

    const config = resolveConfig(
      ['sync', '--apply', '--include-agents', '--target', path.join(tmp, 'profile')],
      process.env,
    );
    const upstreamState = readUpstreamState(upstreamDir);
    stagePlugin(upstreamDir, stageDir, upstreamState, config);

    assert.equal(fs.existsSync(path.join(stageDir, 'agents', 'poteto-agent.md')), true);
    const agyManifest = JSON.parse(
      fs.readFileSync(path.join(stageDir, '.antigravity-plugin', 'plugin.json'), 'utf8'),
    );
    assert.equal(agyManifest.logo, undefined);

    const validationStrict = validatePlugin(stageDir, { includeAgents: false });
    assert.equal(validationStrict.ok, false);

    const validationWithAgents = validatePlugin(stageDir, { includeAgents: true });
    assert.equal(validationWithAgents.ok, true, validationWithAgents.errors.join('; '));
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});

test('validatePlugin warns when poteto-mode SKILL.md exceeds 24000 bytes', () => {
  const tmp = makeTempDir();
  try {
    const upstreamDir = path.join(tmp, 'upstream');
    const stageDir = path.join(tmp, 'stage');
    createUpstreamFixture(upstreamDir);
    fs.appendFileSync(
      path.join(upstreamDir, 'skills', 'poteto-mode', 'SKILL.md'),
      `\n${'x'.repeat(25000)}\n`,
      'utf8',
    );

    const config = resolveConfig(['plan', '--target', path.join(tmp, 'profile')], process.env);
    stagePlugin(upstreamDir, stageDir, readUpstreamState(upstreamDir), config);

    const validation = validatePlugin(stageDir, { includeAgents: false });
    assert.equal(validation.ok, true);
    assert.equal(validation.warnings.length, 1);
    assert.match(validation.warnings[0], /24 KB/);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});

test('atomicSwapPlugin, ensureModelSheet preservation, idempotent double-sync, and rollback', () => {
  const tmp = makeTempDir();
  try {
    const profileDir = path.join(tmp, 'profile');
    const targetPluginDir = getTargetPluginDir(profileDir);
    const overlaySheet = path.join(OVERLAYS_DIR, 'pstack-models.md');

    const v1Stage = path.join(tmp, 'stage-v1');
    fs.mkdirSync(v1Stage, { recursive: true });
    fs.writeFileSync(path.join(v1Stage, 'marker.txt'), 'v1', 'utf8');

    const firstSwap = atomicSwapPlugin(v1Stage, targetPluginDir);
    assert.equal(firstSwap.prevDir, null);
    assert.equal(fs.readFileSync(path.join(targetPluginDir, 'marker.txt'), 'utf8'), 'v1');

    const firstSheet = ensureModelSheet(profileDir, overlaySheet);
    assert.equal(firstSheet.created, true);

    // Customize user model sheet
    fs.writeFileSync(firstSheet.path, '# custom\nstrongest judgment: pro\nsession hook: on\n', 'utf8');

    // Second swap (v2)
    const v2Stage = path.join(tmp, 'stage-v2');
    fs.mkdirSync(v2Stage, { recursive: true });
    fs.writeFileSync(path.join(v2Stage, 'marker.txt'), 'v2', 'utf8');

    const secondSwap = atomicSwapPlugin(v2Stage, targetPluginDir);
    assert.equal(secondSwap.prevDir, `${targetPluginDir}.prev`);
    assert.equal(fs.readFileSync(path.join(targetPluginDir, 'marker.txt'), 'utf8'), 'v2');
    assert.equal(fs.readFileSync(path.join(secondSwap.prevDir, 'marker.txt'), 'utf8'), 'v1');

    // Model sheet must be preserved
    const secondSheet = ensureModelSheet(profileDir, overlaySheet);
    assert.equal(secondSheet.created, false);
    assert.match(fs.readFileSync(secondSheet.path, 'utf8'), /# custom/);

    // Rollback restores v1
    rollbackPlugin(targetPluginDir);
    assert.equal(fs.readFileSync(path.join(targetPluginDir, 'marker.txt'), 'utf8'), 'v1');
    assert.equal(fs.existsSync(`${targetPluginDir}.prev`), false);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});

test('fetchUpstream performs idempotent sparse-checkout from a local git repository', () => {
  const tmp = makeTempDir();
  try {
    const repoDir = path.join(tmp, 'remote-repo');
    const pstackSubdir = path.join(repoDir, 'pstack');
    createUpstreamFixture(pstackSubdir, { version: '2.0.0' });
    fs.mkdirSync(path.join(repoDir, 'other-plugin'), { recursive: true });
    fs.writeFileSync(path.join(repoDir, 'other-plugin', 'README.md'), 'other\n', 'utf8');

    execFileSync('git', ['init', '-b', 'main'], { cwd: repoDir, stdio: 'ignore' });
    execFileSync('git', ['config', 'user.email', 'test@example.com'], { cwd: repoDir, stdio: 'ignore' });
    execFileSync('git', ['config', 'user.name', 'Test'], { cwd: repoDir, stdio: 'ignore' });
    execFileSync('git', ['add', '.'], { cwd: repoDir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'init pstack 2.0.0'], { cwd: repoDir, stdio: 'ignore' });

    const cacheDir = path.join(tmp, 'cache');
    const config = resolveConfig(
      ['plan', '--repo', repoDir, '--branch', 'main', '--cache-dir', cacheDir],
      process.env,
    );

    const first = fetchUpstream(config);
    assert.equal(fs.existsSync(path.join(first.sourceDir, 'skills', 'poteto-mode', 'SKILL.md')), true);
    assert.equal(fs.existsSync(path.join(cacheDir, 'other-plugin')), false);

    // Second fetch is idempotent and picks up new commits
    createUpstreamFixture(pstackSubdir, { version: '2.1.0', skills: ['poteto-mode', 'tdd', 'how', 'arena'] });
    execFileSync('git', ['add', '.'], { cwd: repoDir, stdio: 'ignore' });
    execFileSync('git', ['commit', '-m', 'bump to 2.1.0'], { cwd: repoDir, stdio: 'ignore' });

    const second = fetchUpstream(config);
    const state = readUpstreamState(second.sourceDir, second.repoDir);
    assert.equal(state.version, '2.1.0');
    assert.equal(state.commitSubject, 'bump to 2.1.0');
    assert.ok(state.skills.includes('arena'));
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});

test('CLI end-to-end: plan, sync without --apply refuses write, sync --apply, status, diff, verify, rollback', () => {
  const tmp = makeTempDir();
  try {
    const profileDir = path.join(tmp, 'profile');
    const srcV1 = path.join(tmp, 'src-v1');
    const srcV2 = path.join(tmp, 'src-v2');
    createUpstreamFixture(srcV1, { version: '1.0.0', skills: ['poteto-mode', 'tdd'] });
    createUpstreamFixture(srcV2, { version: '1.1.0', skills: ['poteto-mode', 'tdd', 'arena'] });

    // 1. plan --json does not modify target
    const planJson = runCli(['plan', '--json', '--target', profileDir, '--source-dir', srcV1]);
    assert.equal(planJson.status, 0, planJson.stderr);
    const parsedPlan = JSON.parse(planJson.stdout);
    assert.equal(parsedPlan.applied, false);
    assert.equal(parsedPlan.upstream.version, '1.0.0');
    assert.equal(parsedPlan.auditReport.clean, true);
    assert.equal(fs.existsSync(profileDir), false);

    // 2. sync without --apply MUST NOT write to target
    const syncNoApply = runCli(['sync', '--target', profileDir, '--source-dir', srcV1]);
    assert.equal(syncNoApply.status, 0, syncNoApply.stderr);
    assert.match(syncNoApply.stdout, /Pass --apply to commit/);
    assert.equal(fs.existsSync(profileDir), false);

    // 3. sync --dry-run (even with --apply) MUST NOT write to target
    const syncDry = runCli(['sync', '--apply', '--dry-run', '--target', profileDir, '--source-dir', srcV1]);
    assert.equal(syncDry.status, 0, syncDry.stderr);
    assert.equal(fs.existsSync(profileDir), false);

    // 4. sync --apply v1 commits atomically
    const sync1 = runCli(['sync', '--apply', '--target', profileDir, '--source-dir', srcV1]);
    assert.equal(sync1.status, 0, sync1.stderr);
    assert.match(sync1.stdout, /Installed pstack@1\.0\.0/);
    assert.equal(fs.existsSync(getTargetPluginDir(profileDir)), true);

    // 5. status
    const statusRes = runCli(['status', '--target', profileDir, '--source-dir', srcV1]);
    assert.equal(statusRes.status, 0, statusRes.stderr);
    assert.match(statusRes.stdout, /Installed: yes \(pstack@1\.0\.0/);
    assert.match(statusRes.stdout, /Cursor residuals: 0 uncovered/);

    // 6. verify passes on clean install
    const verifyRes = runCli(['verify', '--target', profileDir]);
    assert.equal(verifyRes.status, 0, verifyRes.stderr);
    assert.match(verifyRes.stdout, /PASS hook-exec-on/);
    assert.match(verifyRes.stdout, /PASS hook-exec-off/);
    assert.match(verifyRes.stdout, /PASS cursor-residuals: 0 uncovered/);

    // 7. verify fails when a Cursor residual is injected into the installed plugin
    const installedTdd = path.join(getTargetPluginDir(profileDir), 'skills', 'tdd', 'SKILL.md');
    const origTdd = fs.readFileSync(installedTdd, 'utf8');
    fs.appendFileSync(installedTdd, '\nResidual AskQuestion call.\n', 'utf8');
    const verifyFail = runCli(['verify', '--target', profileDir]);
    assert.equal(verifyFail.status, 1);
    assert.match(verifyFail.stdout, /FAIL cursor-residuals: 1 uncovered/);
    fs.writeFileSync(installedTdd, origTdd, 'utf8');

    // 8. diff against v2
    const diffRes = runCli(['diff', '--target', profileDir, '--source-dir', srcV2]);
    assert.equal(diffRes.status, 0, diffRes.stderr);
    assert.match(diffRes.stdout, /Version: 1\.0\.0 .* -> 1\.1\.0/);
    assert.match(diffRes.stdout, /Added skills \(1\): arena/);

    // 9. sync --apply v2 and double-sync idempotency
    const sync2 = runCli(['sync', '--apply', '--target', profileDir, '--source-dir', srcV2]);
    assert.equal(sync2.status, 0, sync2.stderr);
    assert.match(sync2.stdout, /Installed pstack@1\.1\.0/);

    const diffAfter = runCli(['diff', '--target', profileDir, '--source-dir', srcV2]);
    assert.equal(diffAfter.status, 0, diffAfter.stderr);
    assert.match(diffAfter.stdout, /Status: up to date/);

    // 10. rollback to v1
    const rbRes = runCli(['rollback', '--target', profileDir]);
    assert.equal(rbRes.status, 0, rbRes.stderr);
    assert.match(rbRes.stdout, /Rolled back .* to pstack@1\.0\.0/);

    const statusAfterRb = runCli(['status', '--target', profileDir]);
    assert.equal(statusAfterRb.status, 0, statusAfterRb.stderr);
    assert.match(statusAfterRb.stdout, /Installed: yes \(pstack@1\.0\.0/);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
});
