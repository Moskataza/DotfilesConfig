---
name: gdrive-handoff
description: "Prepare a cross-account web Gemini handoff pack: synthesize recent project logs into CONTEXT.md and generate CONTEXT.handoff.txt so any Google account can attach it via 'Add from Google Drive'."
---

# GDrive Cross-Account Handoff

Prepare a clean, single-file handoff so switching Google accounts in web Gemini (with Voyager) takes one "Add from Google Drive" attachment.

## Steps

1. Verify mount: `gdrive-lib mount --status` (mount with `gdrive-lib mount` if needed).
2. Read `03_projects/<slug>/CONTEXT.md` (if present) and any newer files in `03_projects/<slug>/logs/`.
3. Update `03_projects/<slug>/CONTEXT.md` with:
   - Current goal and state (5–10 bullets max)
   - Decisions already settled (with source log filenames)
   - Open questions / exact next prompt for the next Gemini account
   - Referenced files in `03_projects/<slug>/refs/`
4. Run `gdrive-lib pack <slug>` to atomically generate `03_projects/<slug>/CONTEXT.handoff.txt` (guaranteed selectable in Gemini Web's Drive picker even when `.md` is greyed out).
5. Run `gdrive-lib index --write` and report the exact Drive path (`gemini-workspace/03_projects/<slug>/CONTEXT.handoff.txt`) to attach in the next account.
