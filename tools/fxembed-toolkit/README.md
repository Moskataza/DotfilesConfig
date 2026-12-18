# FxEmbed Skill Toolkit

Standalone, harness-neutral skill toolkit and `systemd --user` service for querying X/Twitter through a local FxEmbed instance (`/home/kataz/tools/FxEmbed`).

## Contents

- `systemd/fxembed.service`: `systemd --user` unit running `tools/dev-proxy.mjs` on `127.0.0.1:8787`
- `bin/fxembed-ctl.mjs`: zero-dependency Node CLI for service lifecycle and compact X queries
- `skills/x-research/`: skill for reading X posts, threads, replies, profiles, timelines, and trends
- `skills/fxembed-ops/`: skill for service status, logs, troubleshooting, and X credential refresh

## Service Lifecycle

```bash
systemctl --user start fxembed
systemctl --user status fxembed
systemctl --user stop fxembed
```

The service is not enabled at login so it stays off until a harness starts it.

## CLI Quick Reference

```bash
# One-shot query (starts fxembed if stopped, stops it on exit if it started it)
node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs post 20 --auto

# Multi-query session
node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs service start
node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs post 20
node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs timeline openai --count 5
node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs service stop
```

## Attaching to Harnesses

- Antigravity (`agy`): symlinked at `~/.gemini/config/plugins/fxembed-toolkit` and disabled by default (`plugin.json` sets `"disabled": true`). Toggle with `agy plugin enable fxembed-toolkit` / `agy plugin disable fxembed-toolkit`.
- Other harnesses (Claude Code, Codex, OpenCode, or any harness reading Agent Skills): symlink the two skill directories without copying so `/home/kataz/tools/fxembed-toolkit/` stays the single source of truth:

```bash
# Generic ~/.agents/skills/ example (swap target dir for ~/.claude/skills/, etc.)
ln -s /home/kataz/tools/fxembed-toolkit/skills/x-research ~/.agents/skills/x-research
ln -s /home/kataz/tools/fxembed-toolkit/skills/fxembed-ops ~/.agents/skills/fxembed-ops
```
