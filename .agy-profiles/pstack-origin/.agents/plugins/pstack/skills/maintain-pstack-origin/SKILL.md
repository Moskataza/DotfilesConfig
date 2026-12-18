---
name: maintain-pstack-origin
description: "Check upstream cursor/plugins/pstack updates, audit Cursor-specific configurations, and maintain the isolated Antigravity pstack-origin profile using alignPstack4agy. Use when asked to check, update, sync, verify, or roll back pstack-origin."
---

# Maintain pstack-origin

Use `alignPstack4agy` (`/home/kataz/tools/alignPstack4agy`, linked at `/home/kataz/.local/bin/alignPstack4agy`) to keep the isolated Antigravity profile `${AGY_PSTACK_ORIGIN_DIR:-~/.agy-profiles/pstack-origin}` aligned with official upstream `cursor/plugins/pstack`. Never modify `~/.agy-profiles/pstack` or `agy-pstack`.

## Procedure

1. **Inspect upstream changes (read-only).** Run `alignPstack4agy plan` via `run_command`. This fetches upstream `cursor/plugins/pstack` into cache, stages the 7 adaptation rules in a temporary directory, runs validation, and runs the residual Cursor audit without touching the target profile. Use `alignPstack4agy status` or `alignPstack4agy diff` for quick checks.
2. **Deliver the report to the user.** Summarize the exact output:
   - Upstream version and commit SHA compared against the installed version.
   - Added, removed, and changed skills.
   - Rule replacement counts across files.
   - Validation status (`PASS` or `FAIL`) and residual Cursor audit status (`CLEAN` or exact uncovered findings).
3. **Wait for user decision.** Never run `alignPstack4agy sync --apply` without explicit user approval after they review the plan report.
4. **Handle uncovered residuals before applying.** If the residual audit flags new Cursor-only configs or dependencies introduced upstream, inspect the flagged lines, add or update the matching declarative rule in `/home/kataz/tools/alignPstack4agy/src/rules.mjs` (and a test in `/home/kataz/tools/alignPstack4agy/test/align.test.mjs`), run `npm test`, and rerun `alignPstack4agy plan` until the audit is clean. Present the updated plan for approval.
5. **Apply and verify.** After the user approves, run:
   - `alignPstack4agy sync --apply`
   - `alignPstack4agy verify`
   Confirm all validation checks pass and `Cursor residual audit` reports 0 uncovered items.
6. **Rollback if needed.** If a synced update misbehaves in a new `agy-pstack-origin` session, run `alignPstack4agy rollback` to restore the `.prev` backup atomically.
