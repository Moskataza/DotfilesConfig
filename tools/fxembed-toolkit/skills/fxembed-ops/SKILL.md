---
name: fxembed-ops
description: Start, stop, inspect, troubleshoot, and refresh credentials for the local FxEmbed systemd user service. Use when fxembed fails to start, returns auth errors, or needs lifecycle management.
---

# FxEmbed Service Operations

Manage the local FxEmbed service through `systemctl --user` or `/home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs`.

## Service Commands

- Start: `systemctl --user start fxembed` (or `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs service start` to wait for port `8787`)
- Status: `systemctl --user status fxembed`
- Stop: `systemctl --user stop fxembed`
- Logs: `journalctl --user -u fxembed -n 50 --no-pager`

## Troubleshooting and Credential Refresh

- If queries return 401/403 or empty auth errors, run `node /home/kataz/tools/fxembed-toolkit/bin/fxembed-ctl.mjs refresh-account`. This runs `/home/kataz/tools/FxEmbed/update-x-account.sh` and restarts `fxembed` if active.
- If `refresh-account` reports an expired `auth_token`, ask the user for fresh `auth_token` and `ct0` cookies from `x.com`, then run `/home/kataz/tools/FxEmbed/update-x-account.sh --set`.
- If `systemctl --user start fxembed` fails with `EADDRINUSE`, another process is already bound to `127.0.0.1:8787`. Check with `ss -ltnp | grep 8787`.
- Never print `auth_token`, `ct0`, or `.credential-key` contents.
