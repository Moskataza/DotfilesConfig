import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const INLINE_SKILL_WARN_BYTES = 24000;

function record(checks, errors, name, ok, message) {
  checks.push({ name, ok, message });
  if (!ok) errors.push(`${name}: ${message}`);
}

export function validatePlugin(pluginDir, options = {}) {
  const includeAgents = Boolean(options.includeAgents);
  const errors = [];
  const warnings = [];
  const checks = [];

  if (!fs.existsSync(pluginDir)) {
    record(checks, errors, 'plugin-dir', false, `Plugin directory not found: ${pluginDir}`);
    return { ok: false, errors, warnings, checks };
  }

  // 1. .antigravity-plugin/plugin.json
  const manifestPath = path.join(pluginDir, '.antigravity-plugin', 'plugin.json');
  try {
    const raw = fs.readFileSync(manifestPath, 'utf8');
    const manifest = JSON.parse(raw);
    const hasFields =
      typeof manifest.name === 'string' &&
      manifest.name.trim().length > 0 &&
      typeof manifest.version === 'string' &&
      manifest.version.trim().length > 0;
    record(
      checks,
      errors,
      'plugin-manifest',
      hasFields,
      hasFields
        ? `Valid manifest (${manifest.name}@${manifest.version})`
        : 'Manifest missing required name or version',
    );
  } catch (err) {
    record(checks, errors, 'plugin-manifest', false, `Invalid or missing ${manifestPath}: ${err.message}`);
  }

  // 2. hooks.json
  const hooksJsonPath = path.join(pluginDir, 'hooks.json');
  try {
    const raw = fs.readFileSync(hooksJsonPath, 'utf8');
    const hooks = JSON.parse(raw);
    const serialized = JSON.stringify(hooks);
    const hasHookRef = serialized.includes('./hooks/session-start.sh');
    record(
      checks,
      errors,
      'hooks-json',
      hasHookRef,
      hasHookRef
        ? 'hooks.json references ./hooks/session-start.sh'
        : 'hooks.json does not reference ./hooks/session-start.sh',
    );
  } catch (err) {
    record(checks, errors, 'hooks-json', false, `Invalid or missing ${hooksJsonPath}: ${err.message}`);
  }

  // 3. skills/poteto-mode/SKILL.md
  const potetoSkillPath = path.join(pluginDir, 'skills', 'poteto-mode', 'SKILL.md');
  if (!fs.existsSync(potetoSkillPath)) {
    record(checks, errors, 'poteto-mode-skill', false, 'Missing skills/poteto-mode/SKILL.md');
  } else {
    const content = fs.readFileSync(potetoSkillPath, 'utf8');
    const bytes = Buffer.byteLength(content, 'utf8');
    const mentionsMapping = content.includes('references/agy-tools.md');
    record(
      checks,
      errors,
      'poteto-mode-skill',
      mentionsMapping,
      mentionsMapping
        ? `SKILL.md references references/agy-tools.md (${bytes} bytes)`
        : 'SKILL.md does not mention references/agy-tools.md',
    );
    if (bytes > INLINE_SKILL_WARN_BYTES) {
      warnings.push(
        `skills/poteto-mode/SKILL.md is ${bytes} bytes (> ${INLINE_SKILL_WARN_BYTES} bytes; Antigravity truncates inline skill bodies at 24 KB)`,
      );
    }
  }

  // 4. skills/poteto-mode/references/agy-tools.md
  const agyToolsPath = path.join(pluginDir, 'skills', 'poteto-mode', 'references', 'agy-tools.md');
  const hasAgyTools = fs.existsSync(agyToolsPath) && fs.statSync(agyToolsPath).size > 0;
  record(
    checks,
    errors,
    'agy-tools-ref',
    hasAgyTools,
    hasAgyTools
      ? 'skills/poteto-mode/references/agy-tools.md present'
      : 'Missing or empty skills/poteto-mode/references/agy-tools.md',
  );

  // 5. agents/ absence when includeAgents is false
  const agentsDir = path.join(pluginDir, 'agents');
  const agentsExists = fs.existsSync(agentsDir);
  if (!includeAgents) {
    record(
      checks,
      errors,
      'agents-policy',
      !agentsExists,
      !agentsExists
        ? 'agents/ stripped as expected'
        : 'agents/ directory present while includeAgents is false',
    );
  } else {
    record(checks, errors, 'agents-policy', true, 'includeAgents enabled');
  }

  // 6. Execute ./hooks/session-start.sh in ON and OFF modes
  const hookScript = path.join(pluginDir, 'hooks', 'session-start.sh');
  if (!fs.existsSync(hookScript)) {
    record(checks, errors, 'hook-exec-on', false, 'Missing hooks/session-start.sh');
    record(checks, errors, 'hook-exec-off', false, 'Missing hooks/session-start.sh');
  } else {
    const tmpProfile = fs.mkdtempSync(path.join(os.tmpdir(), 'align-pstack-validate-'));
    try {
      const agentsCfgDir = path.join(tmpProfile, '.agents');
      fs.mkdirSync(agentsCfgDir, { recursive: true });
      fs.writeFileSync(path.join(agentsCfgDir, 'pstack-models.md'), 'session hook: on\n', 'utf8');

      const onEnv = { ...process.env, AGY_PROFILE_DIR: tmpProfile, AGY_PSTACK_ORIGIN_DIR: tmpProfile };
      delete onEnv.PSTACK_SESSION_HOOK;

      const onRun = spawnSync('./hooks/session-start.sh', [], {
        cwd: pluginDir,
        env: onEnv,
        encoding: 'utf8',
      });

      if (onRun.error || onRun.status !== 0) {
        const detail = onRun.error ? onRun.error.message : `exit ${onRun.status}: ${onRun.stderr}`;
        record(checks, errors, 'hook-exec-on', false, `Hook ON failed (${detail})`);
      } else {
        try {
          const payload = JSON.parse(onRun.stdout);
          const msg = payload?.injectSteps?.[0]?.systemMessage?.systemMessage;
          const validMsg =
            typeof msg === 'string' && msg.includes('poteto-mode') && msg.includes('agy-tools.md');
          record(
            checks,
            errors,
            'hook-exec-on',
            validMsg,
            validMsg
              ? 'Hook ON emits valid injectSteps systemMessage'
              : 'Hook ON JSON missing poteto-mode or agy-tools.md in injectSteps[0].systemMessage.systemMessage',
          );
        } catch (err) {
          record(checks, errors, 'hook-exec-on', false, `Hook ON stdout is not valid JSON: ${err.message}`);
        }
      }

      const offEnv = {
        ...process.env,
        AGY_PROFILE_DIR: tmpProfile,
        AGY_PSTACK_ORIGIN_DIR: tmpProfile,
        PSTACK_SESSION_HOOK: 'off',
      };
      const offRun = spawnSync('./hooks/session-start.sh', [], {
        cwd: pluginDir,
        env: offEnv,
        encoding: 'utf8',
      });

      if (offRun.error || offRun.status !== 0) {
        const detail = offRun.error ? offRun.error.message : `exit ${offRun.status}: ${offRun.stderr}`;
        record(checks, errors, 'hook-exec-off', false, `Hook OFF failed (${detail})`);
      } else {
        const isEmpty = offRun.stdout === '';
        record(
          checks,
          errors,
          'hook-exec-off',
          isEmpty,
          isEmpty
            ? 'Hook OFF exits 0 with empty stdout'
            : `Hook OFF expected empty stdout, got: ${JSON.stringify(offRun.stdout)}`,
        );
      }
    } finally {
      fs.rmSync(tmpProfile, { recursive: true, force: true });
    }
  }

  return {
    ok: errors.length === 0,
    errors,
    warnings,
    checks,
  };
}
