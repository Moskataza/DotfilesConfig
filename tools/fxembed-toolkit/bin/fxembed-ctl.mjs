#!/usr/bin/env node
import http from 'node:http';
import net from 'node:net';
import { execFileSync, spawnSync } from 'node:child_process';

const SERVICE = process.env.FXEMBED_SERVICE || 'fxembed';
const HOST = process.env.FXEMBED_HOST || '127.0.0.1';
const PORT = Number(process.env.FXEMBED_PORT || 8787);
const API_HOST_HEADER = 'api.fxtwitter.com';
const FXEMBED_DIR = process.env.FXEMBED_DIR || '/home/kataz/tools/FxEmbed';

function printHelp() {
  console.log(`Usage: fxembed-ctl.mjs <command> [args] [options]

Service lifecycle:
  service start                 Start fxembed via systemctl --user and wait for port ${PORT}
  service stop                  Stop fxembed via systemctl --user
  service status                Show systemctl --user status fxembed
  service logs [--lines N]      Show recent journalctl --user logs (default 40)

X/Twitter queries (append --auto for one-shot start/stop, --json for raw JSON):
  post <id-or-url>
  thread <id-or-url>
  replies <id-or-url> [--rank likes|recency] [--cursor C]
  profile <handle>
  timeline <handle> [--count N] [--replies] [--cursor C]
  trends [--type trending|news|sports|entertainment] [--count N]

Maintenance:
  refresh-account               Refresh X cookies via update-x-account.sh and restart if active`);
}

function parseArgs(argv) {
  const positionals = [];
  const flags = {};
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === '--') {
      positionals.push(...argv.slice(i + 1));
      break;
    }
    if (arg.startsWith('--')) {
      const eq = arg.indexOf('=');
      if (eq !== -1) {
        flags[arg.slice(2, eq)] = arg.slice(eq + 1);
      } else {
        const key = arg.slice(2);
        const next = argv[i + 1];
        if (
          key === 'auto' ||
          key === 'json' ||
          key === 'replies' ||
          key === 'help' ||
          next === undefined ||
          next.startsWith('--')
        ) {
          flags[key] = true;
        } else {
          flags[key] = next;
          i++;
        }
      }
    } else if (arg === '-h') {
      flags.help = true;
    } else {
      positionals.push(arg);
    }
  }
  return { positionals, flags };
}

function isServiceActive() {
  const res = spawnSync('systemctl', ['--user', 'is-active', '--quiet', SERVICE]);
  return res.status === 0;
}

function isPortOpen() {
  return new Promise((resolve) => {
    const socket = net.createConnection({ host: HOST, port: PORT });
    socket.once('connect', () => {
      socket.destroy();
      resolve(true);
    });
    socket.once('error', () => {
      socket.destroy();
      resolve(false);
    });
  });
}

function waitForPort(timeoutMs = 15000, requireActive = true) {
  const deadline = Date.now() + timeoutMs;
  return new Promise((resolve, reject) => {
    const attempt = () => {
      if (requireActive && !isServiceActive()) {
        reject(new Error(`fxembed service exited before listening on ${HOST}:${PORT}`));
        return;
      }
      const socket = net.createConnection({ host: HOST, port: PORT });
      socket.once('connect', () => {
        socket.destroy();
        resolve();
      });
      socket.once('error', () => {
        socket.destroy();
        if (Date.now() >= deadline) {
          reject(new Error(`fxembed did not listen on ${HOST}:${PORT} within ${timeoutMs}ms`));
        } else {
          setTimeout(attempt, 250);
        }
      });
    };
    attempt();
  });
}

async function ensureStarted() {
  if (isServiceActive()) {
    await waitForPort(5000, true);
    return { startedByUs: false };
  }
  if (await isPortOpen()) {
    throw new Error(
      `Port ${HOST}:${PORT} is already in use by another process while ${SERVICE}.service is inactive`
    );
  }
  execFileSync('systemctl', ['--user', 'start', SERVICE], { stdio: 'inherit' });
  await waitForPort(15000, true);
  return { startedByUs: true };
}

function stopService() {
  execFileSync('systemctl', ['--user', 'stop', SERVICE], { stdio: 'inherit' });
}

function parseStatusId(input) {
  const match = String(input).match(/(?:status\/|^)(\d{1,22})(?:$|[/?#])/);
  if (!match) throw new Error(`Invalid X post ID or URL: ${input}`);
  return match[1];
}

function cleanHandle(input) {
  return String(input).trim().replace(/^@/, '');
}

function buildPath(base, params = {}) {
  const search = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) {
    if (v !== undefined && v !== null && v !== '') {
      search.set(k, String(v));
    }
  }
  const qs = search.toString();
  return qs ? `${base}?${qs}` : base;
}

function requestApi(pathWithQuery, timeoutMs = 25000) {
  return new Promise((resolve, reject) => {
    const req = http.request(
      {
        host: HOST,
        port: PORT,
        path: pathWithQuery,
        method: 'GET',
        headers: {
          Host: API_HOST_HEADER,
          Accept: 'application/json',
          'User-Agent': 'fxembed-toolkit/1.0'
        },
        timeout: timeoutMs
      },
      (res) => {
        let body = '';
        res.setEncoding('utf8');
        res.on('data', (chunk) => {
          body += chunk;
        });
        res.on('end', () => {
          try {
            resolve({ status: res.statusCode ?? 0, data: JSON.parse(body) });
          } catch {
            resolve({ status: res.statusCode ?? 0, data: { raw: body } });
          }
        });
      }
    );
    req.on('timeout', () => req.destroy(new Error(`Request timed out: ${pathWithQuery}`)));
    req.on('error', reject);
    req.end();
  });
}

async function queryWithRetry(pathWithQuery) {
  const first = await requestApi(pathWithQuery);
  if (first.status >= 200 && first.status < 300) return first;
  if (first.status === 500 || first.status === 504) {
    await new Promise((r) => setTimeout(r, 1000));
    return requestApi(pathWithQuery);
  }
  return first;
}

function formatStatus(s) {
  if (!s) return '(empty status)';
  const author = s.author ? `${s.author.name} (@${s.author.screen_name})` : 'unknown';
  const stats = `likes=${s.likes ?? 0} reposts=${s.reposts ?? 0} replies=${s.replies ?? 0}`;
  const header = `[${s.id}] ${author} | ${s.created_at ?? ''} | ${stats}`;
  const lines = [header];
  if (s.url) lines.push(`URL: ${s.url}`);
  if (s.text) lines.push(s.text.trim());
  const photos = s.media?.photos ?? [];
  const videos = s.media?.videos ?? [];
  for (const p of photos) {
    if (p.url) lines.push(`Photo: ${p.url}`);
  }
  for (const v of videos) {
    if (v.url) lines.push(`Video: ${v.url}`);
  }
  if (s.quote) {
    const qa = s.quote.author ? `@${s.quote.author.screen_name}` : 'unknown';
    lines.push(`Quote (${qa} [${s.quote.id}]): ${(s.quote.text || '').trim()}`);
  }
  return lines.join('\n');
}

function formatProfile(u) {
  if (!u) return '(no user)';
  const lines = [
    `${u.name} (@${u.screen_name}) [id:${u.id}]`,
    `URL: ${u.url || `https://x.com/${u.screen_name}`}`,
    `followers=${u.followers ?? 0} following=${u.following ?? 0} posts=${u.statuses ?? u.tweets ?? 0}`
  ];
  if (u.location) lines.push(`Location: ${u.location}`);
  if (u.joined) lines.push(`Joined: ${u.joined}`);
  if (u.description) lines.push(`Bio: ${u.description.trim()}`);
  return lines.join('\n');
}

function formatTimelineResults(data) {
  const results = data.results ?? [];
  if (results.length === 0) return 'No results.';
  const blocks = results.map((item) => formatStatus(item));
  if (data.cursor?.bottom) {
    blocks.push(`Next cursor: ${data.cursor.bottom}`);
  }
  return blocks.join('\n\n---\n\n');
}

function formatTrends(data) {
  const trends = data.trends ?? data.results ?? [];
  if (trends.length === 0) return 'No trends available.';
  return trends
    .map((t, idx) => {
      const name = t.name ?? t.title ?? JSON.stringify(t);
      const meta = [t.context, t.post_count != null ? `${t.post_count} posts` : null]
        .filter(Boolean)
        .join(' | ');
      return meta ? `${idx + 1}. ${name} (${meta})` : `${idx + 1}. ${name}`;
    })
    .join('\n');
}

function formatConversation(data) {
  const parts = [];
  if (Array.isArray(data.thread) && data.thread.length > 0) {
    parts.push('=== THREAD ===\n' + data.thread.map(formatStatus).join('\n\n'));
  } else if (data.status) {
    parts.push('=== POST ===\n' + formatStatus(data.status));
  }
  if (Array.isArray(data.replies) && data.replies.length > 0) {
    parts.push('=== REPLIES ===\n' + data.replies.map(formatStatus).join('\n\n---\n\n'));
  }
  if (data.cursor?.bottom) {
    parts.push(`Next cursor: ${data.cursor.bottom}`);
  }
  return parts.length > 0 ? parts.join('\n\n') : 'No conversation data.';
}

async function handleService(sub, flags) {
  if (sub === 'start') {
    const { startedByUs } = await ensureStarted();
    console.log(
      startedByUs
        ? `fxembed started and listening on ${HOST}:${PORT}`
        : `fxembed already active on ${HOST}:${PORT}`
    );
    return;
  }
  if (sub === 'stop') {
    if (!isServiceActive()) {
      console.log('fxembed already inactive');
      return;
    }
    stopService();
    console.log('fxembed stopped');
    return;
  }
  if (sub === 'status') {
    const res = spawnSync('systemctl', ['--user', 'status', SERVICE, '--no-pager'], {
      stdio: 'inherit'
    });
    process.exit(res.status ?? 0);
  }
  if (sub === 'logs') {
    const lines = String(flags.lines || 40);
    const res = spawnSync(
      'journalctl',
      ['--user', '-u', SERVICE, '-n', lines, '--no-pager'],
      { stdio: 'inherit' }
    );
    process.exit(res.status ?? 0);
  }
  throw new Error(`Unknown service subcommand: ${sub || '(none)'}`);
}

async function handleRefreshAccount() {
  const wasActive = isServiceActive();
  execFileSync(`${FXEMBED_DIR}/update-x-account.sh`, [], { stdio: 'inherit' });
  if (wasActive) {
    execFileSync('systemctl', ['--user', 'restart', SERVICE], { stdio: 'inherit' });
    await waitForPort(15000);
    console.log('fxembed restarted with refreshed credentials');
  }
}

function buildQuerySpec(cmd, rest, flags) {
  switch (cmd) {
    case 'post': {
      if (!rest[0]) throw new Error('post requires an ID or URL');
      const id = parseStatusId(rest[0]);
      return {
        path: `/2/status/${id}`,
        format: (d) => formatStatus(d.status)
      };
    }
    case 'thread': {
      if (!rest[0]) throw new Error('thread requires an ID or URL');
      const id = parseStatusId(rest[0]);
      return {
        path: `/2/thread/${id}`,
        format: formatConversation
      };
    }
    case 'replies': {
      if (!rest[0]) throw new Error('replies requires an ID or URL');
      const id = parseStatusId(rest[0]);
      return {
        path: buildPath(`/2/conversation/${id}`, {
          ranking_mode: flags.rank || 'likes',
          cursor: flags.cursor
        }),
        format: formatConversation
      };
    }
    case 'profile': {
      if (!rest[0]) throw new Error('profile requires a handle');
      const handle = encodeURIComponent(cleanHandle(rest[0]));
      return {
        path: `/2/profile/${handle}`,
        format: (d) => formatProfile(d.user)
      };
    }
    case 'timeline': {
      if (!rest[0]) throw new Error('timeline requires a handle');
      const handle = encodeURIComponent(cleanHandle(rest[0]));
      return {
        path: buildPath(`/2/profile/${handle}/statuses`, {
          count: flags.count || 10,
          with_replies: flags.replies ? '1' : undefined,
          cursor: flags.cursor
        }),
        format: formatTimelineResults
      };
    }
    case 'trends': {
      return {
        path: buildPath('/2/trends', {
          type: flags.type || 'trending',
          count: flags.count || 20
        }),
        format: formatTrends
      };
    }
    default:
      throw new Error(`Unknown command: ${cmd}`);
  }
}

async function main() {
  const { positionals, flags } = parseArgs(process.argv.slice(2));
  const [cmd, ...rest] = positionals;

  if (!cmd || flags.help) {
    printHelp();
    process.exit(0);
  }

  if (cmd === 'service') {
    await handleService(rest[0], flags);
    return;
  }

  if (cmd === 'refresh-account') {
    await handleRefreshAccount();
    return;
  }

  const spec = buildQuerySpec(cmd, rest, flags);
  let startedByUs = false;

  if (flags.auto) {
    ({ startedByUs } = await ensureStarted());
  }

  try {
    const res = await queryWithRetry(spec.path);
    if (flags.json) {
      console.log(JSON.stringify(res.data, null, 2));
    } else if (res.status >= 200 && res.status < 300) {
      console.log(spec.format(res.data));
    } else {
      console.error(`HTTP ${res.status} for ${spec.path}`);
      console.error(JSON.stringify(res.data, null, 2));
      process.exitCode = 1;
    }
  } finally {
    if (startedByUs) {
      stopService();
    }
  }
}

main().catch((err) => {
  console.error(`Error: ${err.message}`);
  process.exit(1);
});
