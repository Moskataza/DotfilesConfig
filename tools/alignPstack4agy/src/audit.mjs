import fs from 'node:fs';
import path from 'node:path';

const TEXT_EXTENSIONS = new Set([
  '.md',
  '.sh',
  '.bash',
  '.mjs',
  '.js',
  '.cjs',
  '.ts',
  '.tsx',
  '.py',
  '.json',
  '.yaml',
  '.yml',
  '.txt',
  '.tla',
  '.cfg',
  '.lean',
]);

export const AUDIT_PATTERNS = [
  { id: 'pstack-models-mdc', regex: /pstack-models\.mdc/g },
  { id: 'cursor-dir', regex: /\.cursor\//g },
  { id: 'agent-transcripts', regex: /agent-transcripts/g },
  { id: 'cursor-team-kit', regex: /cursor-team-kit/g },
  { id: 'cursor-control-skills', regex: /\b(?:control-ui|control-cli)\b/g },
  { id: 'cursor-ask-question', regex: /\bAskQuestion\b/g },
  { id: 'cursor-general-purpose', regex: /\bgeneralPurpose\b/g },
  { id: 'cursor-create-skill', regex: /\bcreate-skill\b/g },
  { id: 'cursor-model-slugs', regex: /claude-fable-|claude-opus-5-5-|gemini-4-neon-/g },
];

const FRONTMATTER_KEY_REGEX = /^(icon|color|disable-model-invocation):/;

function toPosix(relPath) {
  return relPath.split(path.sep).join('/');
}

function walkTextFiles(baseDir, currentDir, out) {
  if (!fs.existsSync(currentDir)) return;
  const entries = fs.readdirSync(currentDir, { withFileTypes: true });
  entries.sort((a, b) => a.name.localeCompare(b.name));
  for (const entry of entries) {
    const absPath = path.join(currentDir, entry.name);
    if (entry.isDirectory()) {
      walkTextFiles(baseDir, absPath, out);
    } else if (entry.isFile()) {
      const ext = path.extname(entry.name).toLowerCase();
      if (TEXT_EXTENSIONS.has(ext) || entry.name === 'SKILL.md') {
        out.push(toPosix(path.relative(baseDir, absPath)));
      }
    }
  }
}

function isAllowlisted(relPath, ruleId) {
  if (relPath === 'skills/poteto-mode/references/agy-tools.md') {
    return true;
  }
  if (relPath === 'skills/no-prose/SKILL.md' && ruleId === 'cursor-dir') {
    return true;
  }
  if (relPath.startsWith('skills/statechart/scripts/test/')) {
    return true;
  }
  return false;
}

function extractFrontmatterRange(lines) {
  if (lines.length === 0 || lines[0].trim() !== '---') {
    return null;
  }
  for (let i = 1; i < lines.length; i += 1) {
    if (lines[i].trim() === '---') {
      return { start: 1, end: i - 1 };
    }
  }
  return null;
}

export function auditCursorResiduals(pluginDir) {
  const skillsDir = path.join(pluginDir, 'skills');
  const files = [];
  walkTextFiles(pluginDir, skillsDir, files);

  const uncovered = [];
  const allowlistedMap = new Map();

  const recordHit = (ruleId, relPath, line, matchText) => {
    if (isAllowlisted(relPath, ruleId)) {
      const key = `${ruleId}::${relPath}`;
      const prev = allowlistedMap.get(key);
      if (prev) {
        prev.count += 1;
      } else {
        allowlistedMap.set(key, { ruleId, file: relPath, count: 1 });
      }
      return;
    }
    uncovered.push({ ruleId, file: relPath, line, match: matchText });
  };

  for (const relPath of files) {
    const absPath = path.join(pluginDir, relPath);
    const content = fs.readFileSync(absPath, 'utf8');
    const lines = content.split(/\r?\n/);

    // Check line-level patterns
    for (let idx = 0; idx < lines.length; idx += 1) {
      const lineText = lines[idx];
      const lineNum = idx + 1;
      for (const pattern of AUDIT_PATTERNS) {
        pattern.regex.lastIndex = 0;
        let m;
        while ((m = pattern.regex.exec(lineText)) !== null) {
          recordHit(pattern.id, relPath, lineNum, m[0]);
        }
      }
    }

    // Check Cursor-only frontmatter keys in SKILL.md files
    if (relPath.endsWith('/SKILL.md') || relPath === 'skills/SKILL.md') {
      const fm = extractFrontmatterRange(lines);
      if (fm) {
        for (let idx = fm.start; idx <= fm.end; idx += 1) {
          const m = lines[idx].match(FRONTMATTER_KEY_REGEX);
          if (m) {
            recordHit('cursor-frontmatter-keys', relPath, idx + 1, m[0]);
          }
        }
      }
    }
  }

  const allowlisted = [...allowlistedMap.values()].sort(
    (a, b) => a.file.localeCompare(b.file) || a.ruleId.localeCompare(b.ruleId),
  );
  const allowlistedCount = allowlisted.reduce((sum, item) => sum + item.count, 0);

  return {
    clean: uncovered.length === 0,
    uncoveredCount: uncovered.length,
    allowlistedCount,
    uncovered,
    allowlisted,
  };
}
