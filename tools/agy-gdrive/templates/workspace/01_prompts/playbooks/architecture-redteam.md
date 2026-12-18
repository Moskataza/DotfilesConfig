---
project: template
account: local-agent
kind: prompt
updated: 2026-12-18
status: active
---

# Playbook: Architecture & Decision Red-Team (`architecture-redteam`)

> **Best for**: High-stakes system design, migrations, and trade-off reviews where a second Google account provides genuine independent adversarial scrutiny.

## Directory Mapping (`03_projects/<slug>/`)
- `src/`: Real code snapshots, schemas, configs, or runnable repros synced from local workspace.
- `docs/`: Design docs, RFCs, system diagrams, and Matt Pocock-style living documentation.
- `outputs/adrs/`: Architecture Decision Records (`ADR-001_<slug>.md`) capturing context, options, decision, and consequences.
- `states/<proposer>.md`: Proposer's assumptions, constraints, and open trade-offs.
- `states/<auditor>.md`: Independent adversarial findings, failure modes, and blast-radius proofs (written BEFORE reading `states/<proposer>.md`).
- `logs/`: Debate transcripts and post-mortem retrospectives.

## Operating Loop
1. **Freeze Proposal**: Account A (`proposer`) places real `src/` + `docs/` + draft `outputs/adrs/` in Drive and locks the scope in `CONTEXT.md`.
2. **Independent Red-Team**: Account B (`auditor`) joins with `states/<accB>.md`, reads ONLY `CONTEXT.md`, `src/`, `docs/`, and `outputs/adrs/`, and attacks assumptions, failure modes, security boundaries, and rollback paths.
3. **Resolve & Record**: Account A (or local agent) resolves accepted findings, updates `src/` and `docs/` together, and finalizes the ADR with explicit rejected alternatives in `CONTEXT.md`.
4. **Handoff**: Record resolved vs. open risks in `TASKS.md` and `CONTEXT.md`.
