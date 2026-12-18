---
name: x-research
description: Read X/Twitter posts, threads, replies, profiles, timelines, and trends through the local FxEmbed service. Use when answering questions that reference specific X URLs, accounts, timelines, or trending topics.
---

# X Research via FxEmbed

Run `/home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs` for all X queries. Do not call `curl` directly unless debugging. Search endpoints are disabled in this toolkit.

## Service Lifecycle

- Single lookup: pass `--auto` so the CLI starts `fxembed`, runs the query, and stops `fxembed` only if it started it.
- Multi-step lookup (2 or more queries):
  1. Start: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs service start` (wraps `systemctl --user start fxembed` and waits for port `8787`).
  2. Query with `post`, `thread`, `replies`, `profile`, `timeline`, or `trends`.
  3. Stop as soon as data gathering finishes: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs service stop`.

## Common Commands

- Single post: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs post <id-or-url>`
- Unroll thread: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs thread <id-or-url>`
- Top replies: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs replies <id-or-url> --rank likes`
- User profile: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs profile <handle>`
- User recent posts: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs timeline <handle> --count 10`
- Trends: `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs trends --type trending --count 15`
- Raw JSON when full fields are needed: append `--json`

## Answering Rules

- Keep `--count` small (5 to 15) first; paginate with `--cursor` only when needed.
- Cite the post URL and `@handle` for claims taken from X.
- If queries return HTTP 401/403 or session errors, follow the `fxembed-ops` skill to refresh credentials.
- For full endpoint details, read [references/api-reference.md](references/api-reference.md).
