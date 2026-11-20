---
name: ml-paper-writing
description: Write publication-ready ML/AI papers for NeurIPS, ICML, ICLR, ACL, AAAI, COLM. Use when drafting papers from research repos, structuring arguments, verifying citations, or preparing camera-ready submissions. For systems venues (OSDI, NSDI, ASPLOS, SOSP), use systems-paper-writing instead.
license: MIT
metadata:
  version: 1.2.0
  category: research-writing
  maintainer: Kalaris Labs
  tags: Academic Writing, NeurIPS, ICML, ICLR, ACL, AAAI, COLM, LaTeX, Paper Writing, Citations, Research
  dependencies: semanticscholar, arxiv, habanero, requests
---

# ML Paper Writing

Build the paper around a defensible contribution and the actual experiments. Preserve supplied results; mark missing evidence, unrun experiments, and unverified citations explicitly.

## Read by task

- Starting from a research repository: [from research repo](references/from-research-repo.md). Inspect code, logs, and artifacts before drafting claims.
- Contribution, narrative, or argument: [writing philosophy](references/writing-philosophy.md).
- Drafting or revising a section: the relevant section in [writing guide](references/writing-guide.md).
- Discovering or verifying citations: [citation workflow](references/citation-workflow.md). Verify bibliographic records and claim support before citing.
- LaTeX setup, venue conversion, or resubmission: [templates and conversion](references/latex-templates-and-conversion.md); inspect bundled `templates/` only for the chosen venue.
- Figures, common problems, or rebuttals: [issues, reviewers, and figures](references/issues-reviewers-figures.md).
- Submission audit: applicable sections of [checklists](references/checklists.md) and [reviewer guidelines](references/reviewer-guidelines.md).

Read only what the current task requires. Verify current official venue requirements before claiming submission compliance. Compile changed LaTeX and inspect the resulting PDF when tools are available; report compilation or evidence gaps in the handoff.
