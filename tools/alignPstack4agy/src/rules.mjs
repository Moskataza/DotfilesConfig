import fs from 'node:fs';
import path from 'node:path';

const MODEL_SHEET_PATH = '${AGY_PROFILE_DIR:-~/.agy-profiles/pstack-origin}/.agents/pstack-models.md';
const AGY_TRANSCRIPT_FILE =
  '~/.gemini/antigravity-cli/brain/<conversation-id>/.system_generated/logs/transcript.jsonl';
const AGY_BRAIN_DIR = '~/.gemini/antigravity-cli/brain/';

const PROTECTED_FILES = new Set([
  'skills/poteto-mode/references/agy-tools.md',
]);

function toPosix(relPath) {
  return relPath.split(path.sep).join('/');
}

function walkFiles(baseDir, currentDir, predicate, out) {
  if (!fs.existsSync(currentDir)) return;
  const entries = fs.readdirSync(currentDir, { withFileTypes: true });
  entries.sort((a, b) => a.name.localeCompare(b.name));
  for (const entry of entries) {
    const absPath = path.join(currentDir, entry.name);
    if (entry.isDirectory()) {
      walkFiles(baseDir, absPath, predicate, out);
    } else if (entry.isFile()) {
      const relPath = toPosix(path.relative(baseDir, absPath));
      if (predicate(relPath)) {
        out.push(relPath);
      }
    }
  }
}

function applyReplacements(text, pairs) {
  let updated = text;
  let replacements = 0;
  for (const [pattern, replacement] of pairs) {
    if (typeof pattern === 'string') {
      if (!updated.includes(pattern)) continue;
      const parts = updated.split(pattern);
      replacements += parts.length - 1;
      updated = parts.join(replacement);
    } else {
      const globalRegex = pattern.flags.includes('g')
        ? pattern
        : new RegExp(pattern.source, `${pattern.flags}g`);
      updated = updated.replace(globalRegex, (...args) => {
        replacements += 1;
        return typeof replacement === 'function' ? replacement(...args) : replacement;
      });
    }
  }
  return { updated, replacements };
}

function transformMarkdownFiles(ctx, pairs, { skip = new Set() } = {}) {
  let filesModified = 0;
  let totalReplacements = 0;
  for (const relPath of ctx.listMarkdownFiles()) {
    if (PROTECTED_FILES.has(relPath) || skip.has(relPath)) continue;
    const content = ctx.readFile(relPath);
    const { updated, replacements } = applyReplacements(content, pairs);
    if (replacements > 0 && updated !== content) {
      ctx.writeFile(relPath, updated);
      filesModified += 1;
      totalReplacements += replacements;
    }
  }
  return { filesModified, replacements: totalReplacements };
}

function stripCursorFrontmatterFromText(text) {
  const match = text.match(/^(---\r?\n)([\s\S]*?)(\r?\n---(?:\r?\n|$))/);
  if (!match) return { updated: text, replacements: 0 };

  const [, open, body, close] = match;
  const rest = text.slice(match[0].length);
  const lines = body.split(/\r?\n/);
  const kept = [];
  let removed = 0;

  for (const line of lines) {
    if (/^(icon|color|disable-model-invocation):/.test(line)) {
      removed += 1;
      continue;
    }
    kept.push(line);
  }

  if (removed === 0) return { updated: text, replacements: 0 };
  const eol = open.includes('\r\n') ? '\r\n' : '\n';
  return {
    updated: `${open}${kept.join(eol)}${close}${rest}`,
    replacements: removed,
  };
}

function rewriteWorktreeAuditScript(ctx) {
  const relPath = 'skills/poteto-mode/scripts/worktree-audit.sh';
  const absPath = path.join(ctx.stageDir, relPath);
  if (!fs.existsSync(absPath)) return { filesModified: 0, replacements: 0 };

  const content = ctx.readFile(relPath);
  let updated = content;
  let replacements = 0;

  const blockPattern =
    /# Transcripts dir: ~\/\.cursor\/projects\/<slugified-repo-path>\/agent-transcripts\.\r?\nslug=\$\(printf '%s' "\$main_wt" \| sed 's#\^\/##; s#\/#-#g'\)\r?\ntranscripts="\$HOME\/\.cursor\/projects\/\$slug\/agent-transcripts"/;

  if (blockPattern.test(updated)) {
    updated = updated.replace(
      blockPattern,
      '# Transcripts dir: ~/.gemini/antigravity-cli/brain/<conversation-id>/.system_generated/logs/transcript.jsonl.\ntranscripts="$HOME/.gemini/antigravity-cli/brain"',
    );
    replacements += 1;
  } else if (updated.includes('$HOME/.cursor/projects/$slug/agent-transcripts')) {
    updated = updated
      .replace(
        /# Transcripts dir:[^\r\n]*/,
        '# Transcripts dir: ~/.gemini/antigravity-cli/brain/<conversation-id>/.system_generated/logs/transcript.jsonl.',
      )
      .replace(
        'transcripts="$HOME/.cursor/projects/$slug/agent-transcripts"',
        'transcripts="$HOME/.gemini/antigravity-cli/brain"',
      );
    replacements += 1;
  }

  const rgOriginal = 'rg -l -e "${wt}/" -e "${wt}\\"" "$transcripts" 2>/dev/null';
  const rgReplacement =
    'rg -l --glob \'transcript.jsonl\' -e "${wt}/" -e "${wt}\\"" "$transcripts" 2>/dev/null';
  if (updated.includes(rgOriginal)) {
    updated = updated.replace(rgOriginal, rgReplacement);
    replacements += 1;
  }

  if (replacements > 0 && updated !== content) {
    ctx.writeFile(relPath, updated);
    fs.chmodSync(absPath, 0o755);
    return { filesModified: 1, replacements };
  }
  return { filesModified: 0, replacements: 0 };
}

export const ADAPTATION_RULES = [
  {
    id: 'strip-cursor-frontmatter',
    category: 'frontmatter',
    description: 'Remove Cursor-only frontmatter keys (icon, color, disable-model-invocation) from SKILL.md files',
    apply(ctx) {
      let filesModified = 0;
      let replacements = 0;
      for (const relPath of ctx.listMarkdownFiles()) {
        if (!relPath.endsWith('/SKILL.md') && relPath !== 'skills/SKILL.md') continue;
        const content = ctx.readFile(relPath);
        const result = stripCursorFrontmatterFromText(content);
        if (result.replacements > 0 && result.updated !== content) {
          ctx.writeFile(relPath, result.updated);
          filesModified += 1;
          replacements += result.replacements;
        }
      }
      return { filesModified, replacements };
    },
  },
  {
    id: 'rewrite-model-sheet-path',
    category: 'paths',
    description: 'Rewrite ~/.cursor/rules/pstack-models.mdc to Antigravity profile pstack-models.md path',
    apply(ctx) {
      return transformMarkdownFiles(ctx, [
        ['~/.cursor/rules/pstack-models.mdc', MODEL_SHEET_PATH],
      ]);
    },
  },
  {
    id: 'rewrite-cursor-paths',
    category: 'paths',
    description: 'Rewrite .cursor/skills/, ~/.cursor/skills/, and .cursor/worktrees/ paths to Antigravity equivalents',
    apply(ctx) {
      return transformMarkdownFiles(
        ctx,
        [
          ['~/.cursor/skills/', '~/.gemini/config/skills/'],
          ['.cursor/skills/', '.agents/skills/'],
          ['.cursor/worktrees/', '.agents/worktrees/'],
        ],
        { skip: new Set(['skills/no-prose/SKILL.md']) },
      );
    },
  },
  {
    id: 'rewrite-transcript-paths',
    category: 'transcripts',
    description: 'Rewrite Cursor agent-transcripts paths and worktree-audit.sh to Antigravity brain transcripts',
    apply(ctx) {
      const mdResult = transformMarkdownFiles(ctx, [
        ['~/.cursor/projects/<slug>/agent-transcripts/<uuid>/<uuid>.jsonl', AGY_TRANSCRIPT_FILE],
        ['~/.cursor/projects/*/', AGY_BRAIN_DIR],
        ['`agent-transcripts/` directory', `\`${AGY_TRANSCRIPT_FILE}\` path`],
        ['agent-transcripts/', AGY_TRANSCRIPT_FILE],
      ]);
      const scriptResult = rewriteWorktreeAuditScript(ctx);
      return {
        filesModified: mdResult.filesModified + scriptResult.filesModified,
        replacements: mdResult.replacements + scriptResult.replacements,
      };
    },
  },
  {
    id: 'rewrite-interaction-primitives',
    category: 'primitives',
    description: 'Rewrite AskQuestion, create-skill, generalPurpose, and Cursor cloud agent to Antigravity primitives',
    apply(ctx) {
      return transformMarkdownFiles(ctx, [
        [/\bAskQuestion\b/g, 'ask_question'],
        ["Cursor's built-in `create-skill`", "Antigravity's built-in `agy-customizations`"],
        ['`/create-skill`', '`agy-customizations`'],
        ['/create-skill', 'agy-customizations'],
        [/\bcreate-skill\b/g, 'agy-customizations'],
        [/\bgeneralPurpose\b/g, 'self'],
        ['Cursor cloud agent', 'background subagent'],
      ]);
    },
  },
  {
    id: 'rewrite-cursor-team-kit',
    category: 'plugins',
    description: 'Replace cursor-team-kit (/deslop, control-ui, control-cli) references with Antigravity native workflows',
    apply(ctx) {
      return transformMarkdownFiles(ctx, [
        [
          'the `deslop` skill from the `cursor-team-kit` plugin (`/deslop`)',
          'a direct git diff cleanup pass (remove dead comments, redundant guards, and AI slop)',
        ],
        [
          '`/deslop` from the `cursor-team-kit` plugin',
          'a direct git diff cleanup pass (remove dead comments, redundant guards, and AI slop)',
        ],
        [
          '`/deslop` from `cursor-team-kit`',
          'a direct git diff cleanup pass (remove dead comments, redundant guards, and AI slop)',
        ],
        [
          '`control-ui` or `control-cli` from `cursor-team-kit`',
          'a project verification skill under .agents/skills/verify-<app>/ or run_command',
        ],
        [
          '- `/deslop`, `control-cli`, and `control-ui` ship in the `cursor-team-kit` plugin.',
          '- On Antigravity, use a direct git diff cleanup pass before commit, a project verification skill under `.agents/skills/verify-<app>/` for UI verification, and `run_command` for CLI verification.',
        ],
        ['cursor-team-kit', 'Antigravity native tools'],
      ]);
    },
  },
  {
    id: 'rewrite-cursor-model-slugs',
    category: 'models',
    description: 'Rewrite hardcoded Cursor model slugs to Antigravity Model enum values (pro, flash, flash_lite)',
    apply(ctx) {
      return transformMarkdownFiles(
        ctx,
        [
          ['`claude-fable-*`, `claude-*`, and `gemini-*`, after dropping a leading `cursor-`', '`pro`, `flash`, and `flash_lite`'],
          ['claude-fable-5-2-high', 'pro'],
          ['claude-opus-5-5-xhigh-fast', 'pro'],
          ['claude-opus-5-5-high-fast', 'pro'],
          ['claude-opus-5-5-medium-fast', 'flash'],
          ['claude-opus-5-5-low-fast', 'flash_lite'],
          ['gemini-4-neon-xhigh', 'flash'],
          ['gemini-4-neon-high', 'flash'],
          ['gemini-4-neon-medium', 'flash_lite'],
        ],
        { skip: new Set(['skills/setup-pstack/SKILL.md']) },
      );
    },
  },
];

export function applyAdaptationRules(stageDir, config = {}) {
  const skillsDir = path.join(stageDir, 'skills');
  const modifiedFiles = new Set();
  let cachedMarkdownFiles = null;

  const ctx = {
    stageDir,
    config,
    listMarkdownFiles() {
      if (!cachedMarkdownFiles) {
        cachedMarkdownFiles = [];
        walkFiles(stageDir, skillsDir, (rel) => rel.endsWith('.md'), cachedMarkdownFiles);
      }
      return cachedMarkdownFiles;
    },
    readFile(relPath) {
      return fs.readFileSync(path.join(stageDir, relPath), 'utf8');
    },
    writeFile(relPath, content) {
      fs.writeFileSync(path.join(stageDir, relPath), content, 'utf8');
      modifiedFiles.add(relPath);
    },
  };

  const ruleSummaries = [];
  let totalReplacements = 0;

  for (const rule of ADAPTATION_RULES) {
    const result = rule.apply(ctx);
    const filesModified = Number(result?.filesModified || 0);
    const replacements = Number(result?.replacements || 0);
    totalReplacements += replacements;
    ruleSummaries.push({
      id: rule.id,
      category: rule.category,
      description: rule.description,
      filesModified,
      replacements,
    });
  }

  return {
    totalFilesModified: modifiedFiles.size,
    totalReplacements,
    rules: ruleSummaries,
  };
}
