import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

function runGit(args, options = {}) {
  return execFileSync('git', args, {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'pipe'],
    ...options,
  }).trim();
}

function tryRunGit(args, options = {}) {
  try {
    return runGit(args, options);
  } catch {
    return null;
  }
}

export function fetchUpstream(config) {
  const { cacheDir, upstreamRepo, upstreamBranch, upstreamSubdir, ref } = config;
  const gitDir = path.join(cacheDir, '.git');

  if (!fs.existsSync(gitDir)) {
    fs.mkdirSync(path.dirname(cacheDir), { recursive: true });
    runGit([
      'clone',
      '--filter=blob:none',
      '--no-checkout',
      '--sparse',
      '--branch',
      upstreamBranch,
      upstreamRepo,
      cacheDir,
    ]);
    runGit(['-C', cacheDir, 'sparse-checkout', 'set', upstreamSubdir]);
  } else {
    runGit(['-C', cacheDir, 'sparse-checkout', 'set', upstreamSubdir]);
    runGit(['-C', cacheDir, 'fetch', 'origin', upstreamBranch]);
  }

  if (ref) {
    tryRunGit(['-C', cacheDir, 'fetch', 'origin', ref]);
    runGit(['-C', cacheDir, 'checkout', '--force', ref]);
  } else {
    runGit(['-C', cacheDir, 'checkout', '--force', `origin/${upstreamBranch}`]);
  }

  const sourceDir = path.join(cacheDir, upstreamSubdir);
  if (!fs.existsSync(sourceDir)) {
    throw new Error(`Upstream subdir not found after checkout: ${sourceDir}`);
  }

  return { repoDir: cacheDir, sourceDir };
}

export function readUpstreamPluginJson(sourceDir) {
  const candidates = [
    path.join(sourceDir, 'plugin.json'),
    path.join(sourceDir, '.cursor-plugin', 'plugin.json'),
  ];
  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) {
      return JSON.parse(fs.readFileSync(candidate, 'utf8'));
    }
  }
  throw new Error(`No plugin.json found in ${sourceDir}`);
}

export function listSkillNames(pluginDir) {
  const skillsDir = path.join(pluginDir, 'skills');
  if (!fs.existsSync(skillsDir)) return [];
  return fs
    .readdirSync(skillsDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort((a, b) => a.localeCompare(b));
}

export function readUpstreamState(sourceDir, repoDir = null) {
  const pluginJson = readUpstreamPluginJson(sourceDir);
  const skills = listSkillNames(sourceDir);

  let commitSha = 'local';
  let shortSha = 'local';
  let commitDate = null;
  let commitSubject = 'local source';

  const gitTarget = repoDir || sourceDir;
  const logOut = tryRunGit(['-C', gitTarget, 'log', '-1', '--format=%H%n%h%n%cI%n%s']);
  if (logOut) {
    const [sha, short, date, subject] = logOut.split('\n');
    if (sha) {
      commitSha = sha;
      shortSha = short || sha.slice(0, 7);
      commitDate = date || null;
      commitSubject = subject || '';
    }
  }

  return {
    commitSha,
    shortSha,
    commitDate,
    commitSubject,
    version: String(pluginJson.version || '0.0.0'),
    skills,
  };
}
