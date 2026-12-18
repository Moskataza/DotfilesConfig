import os from 'node:os';
import path from 'node:path';

export const DEFAULT_UPSTREAM_REPO = 'https://github.com/cursor/plugins.git';
export const DEFAULT_UPSTREAM_BRANCH = 'main';
export const DEFAULT_UPSTREAM_SUBDIR = 'pstack';

const VALID_COMMANDS = new Set(['plan', 'check', 'sync', 'status', 'diff', 'verify', 'rollback']);

function expandHome(value, homeDir) {
  if (!value) return value;
  if (value === '~') return homeDir;
  if (value.startsWith('~/')) return path.join(homeDir, value.slice(2));
  return value;
}

export function resolveConfig(argv = process.argv.slice(2), env = process.env) {
  const homeDir = env.HOME || os.homedir();
  const xdgCache = env.XDG_CACHE_HOME || path.join(homeDir, '.cache');

  const config = {
    command: null,
    upstreamRepo: env.ALIGN_PSTACK_REPO || DEFAULT_UPSTREAM_REPO,
    upstreamBranch: env.ALIGN_PSTACK_BRANCH || DEFAULT_UPSTREAM_BRANCH,
    upstreamSubdir: env.ALIGN_PSTACK_SUBDIR || DEFAULT_UPSTREAM_SUBDIR,
    ref: null,
    cacheDir: path.join(xdgCache, 'alignPstack4agy', 'cursor-plugins'),
    targetProfileDir: env.AGY_PSTACK_ORIGIN_DIR || path.join(homeDir, '.agy-profiles', 'pstack-origin'),
    sourceDir: null,
    includeAgents: false,
    includeAgentsExplicit: false,
    apply: false,
    dryRun: false,
    json: false,
    help: false,
  };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];

    if (arg === '-h' || arg === '--help') {
      config.help = true;
      continue;
    }

    if (arg === '--include-agents') {
      config.includeAgents = true;
      config.includeAgentsExplicit = true;
      continue;
    }

    if (arg === '--apply') {
      config.apply = true;
      continue;
    }

    if (arg === '--dry-run') {
      config.dryRun = true;
      continue;
    }

    if (arg === '--json') {
      config.json = true;
      continue;
    }

    const nextValue = () => {
      const value = argv[i + 1];
      if (!value || value.startsWith('-')) {
        throw new Error(`Missing value for ${arg}`);
      }
      i += 1;
      return value;
    };

    if (arg === '--target') {
      config.targetProfileDir = path.resolve(expandHome(nextValue(), homeDir));
      continue;
    }

    if (arg === '--cache-dir') {
      config.cacheDir = path.resolve(expandHome(nextValue(), homeDir));
      continue;
    }

    if (arg === '--ref') {
      config.ref = nextValue();
      continue;
    }

    if (arg === '--repo') {
      config.upstreamRepo = nextValue();
      continue;
    }

    if (arg === '--branch') {
      config.upstreamBranch = nextValue();
      continue;
    }

    if (arg === '--subdir') {
      config.upstreamSubdir = nextValue();
      continue;
    }

    if (arg === '--source-dir') {
      config.sourceDir = path.resolve(expandHome(nextValue(), homeDir));
      continue;
    }

    if (arg.startsWith('-')) {
      throw new Error(`Unknown option: ${arg}`);
    }

    if (!config.command) {
      if (!VALID_COMMANDS.has(arg)) {
        throw new Error(`Unknown command: ${arg}`);
      }
      config.command = arg;
      continue;
    }

    throw new Error(`Unexpected positional argument: ${arg}`);
  }

  config.cacheDir = path.resolve(expandHome(config.cacheDir, homeDir));
  config.targetProfileDir = path.resolve(expandHome(config.targetProfileDir, homeDir));

  return config;
}

export function getTargetPluginDir(targetProfileDir) {
  return path.join(targetProfileDir, '.agents', 'plugins', 'pstack');
}
