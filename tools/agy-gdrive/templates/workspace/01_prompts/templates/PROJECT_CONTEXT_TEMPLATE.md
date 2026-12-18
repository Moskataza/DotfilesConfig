---
project: <project-slug>
title: <Project Title>
account: <initial-account>
kind: handoff
playbook: <deep-research-wiki | longform-canvas | multimodal-corpus | socratic-tutoring | architecture-redteam | custom>
status: active
phase: discovery
handoff_id: 1
updated: YYYY-MM-DD
updated_at: YYYY-MM-DDTHH:MM:SSZ
active_account: <initial-account>
mastery_mode: false
mastery_stage: none
source_url:
---

# Project Context: <Project Title>

## Goal & Scope
- **Objective**: <1-2 concrete sentences describing the target outcome>
- **Out of Scope**: <What this project explicitly will NOT do>
- **Playbook**: `01_prompts/playbooks/<playbook>.md`

## Settled Decisions
- <Decision 1> (source: `logs/YYYY-MM-DD_HHMM_<acc>_<topic>.md`)

## Dead Ends & Rejections
- <Approach tried and rejected, and why, so the next account does not repeat it>

## Source & Docs Sync (`src/` & `docs/`)
- `src/`: <Key working/source files>
- `docs/`: <Project docs to keep updated whenever `src/` or architecture changes>

## Required Reading Manifest (Max 6 Shared Files)
1. `03_projects/<project-slug>/CONTEXT.md` — Full canonical state
2. `03_projects/<project-slug>/TASKS.md` — Current phase and active tasks
3. `03_projects/<project-slug>/states/<prev-account>.md` — Last account handoff notes (read after forming your own view if auditing)

## Exact Next Action & Done Criteria
- **Next Action**: <Single concrete step the incoming account should execute first>
- **Done Criteria**: <How we verify this step succeeded>

## Handoff Completeness Checklist (Outgoing Account Must Verify)
- [ ] Bumped `handoff_id` and `updated_at` in frontmatter above
- [ ] Listed all changed/created files in `logs/` or `states/<account>.md`
- [ ] Recorded settled decisions and dead ends above
- [ ] Kept `Required Reading Manifest` to `<= 6` shared files with section anchors
- [ ] Updated `docs/` for any `src/` or architecture changes
- [ ] Stated exact next action and done criteria above
