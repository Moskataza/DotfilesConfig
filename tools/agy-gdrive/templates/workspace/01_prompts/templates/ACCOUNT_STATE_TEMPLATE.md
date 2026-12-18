---
project: <project-slug>
account: <account-id>
kind: account-state
role: proposer
last_handoff_id: 1
updated: YYYY-MM-DD
status: active
---

# Account State: <account-id> (`<project-slug>`)

> **Why this file exists**: Separates this account's role, comprehension receipt, and independent critique from shared project truth (`CONTEXT.md`) and other accounts' states. Prevents self-review bias (`自己审查自己`) across Family accounts.

## Role & Boundary
- **Account**: `<account-id>`
- **Assigned Role**: `proposer` | `reviewer` | `auditor`
- **Rule**: If `role` is `reviewer` or `auditor`, form your critique from primary artifacts (`src/`, `docs/`, `outputs/`, `refs/`) before reading the proposer's self-assessment.

## Turn-1 Relay Comprehension Receipt
- **Verified `handoff_id`**: `<number>`
- **Verified `updated_at`**: `<ISO-8601 timestamp>`
- **Goal Summary (in own words)**: <1-2 sentences>
- **Settled Decisions & Dead Ends Acknowledged**: <bullet list>
- **Required Reading 1-Line Takeaways**:
  1. `<file>`: <takeaway>
- **User Approved to Proceed**: `pending` | `approved (YYYY-MM-DD)`

## Independent Observations / Critique
- <Account-specific findings, blind spots, counterarguments, or verification results>

## Outgoing Handoff Delta
- **Files Created / Modified**:
  - `<path>`
- **Notes for Next Account**:
  - <Anything the incoming account needs to watch out for>
