---
name: scientific-visualization
description: Creates and audits truthful, accessible, publication-ready scientific figures with Matplotlib, Seaborn, or Plotly. Use it for figure design, multi-panel layouts, uncertainty and missing-data displays, color/contrast review, image metadata validation, and journal export planning.
license: MIT
allowed-tools: Read Write Edit Bash Glob Grep
metadata:
  version: "1.4"
  last-reviewed: "2026-10-01"
  skill-author: K-Dense Inc.
---

# Scientific Visualization

## Workflow

1. Establish source data, variables/units, replicate structure, missingness, uncertainty definition, audience, and intended dimensions.
2. Choose an encoding that preserves the evidence. Distinguish missing from zero; disclose filtering, normalization, smoothing, and image adjustments. Preserve raw inputs and analysis provenance.
3. Use redundant visual cues and legible labels. Export at the intended physical size, inspect the output, and report unresolved limitations.

## Read by task

- Encoding, uncertainty, integrity, and accessibility: [publication guidelines](references/publication_guidelines.md).
- Palette semantics and contrast: [color palettes](references/color_palettes.md).
- Plot implementation: relevant example in [Matplotlib examples](references/matplotlib_examples.md).
- Journal delivery: [journal requirements](references/journal_requirements.md), then confirm the exact journal's current official rules and submission phase.
- Bundled palette audit, metadata inspection, export planning, or style tools: the matching CLI heading in [detailed workflow](references/legacy_workflow.md).

Read only the needed guide or heading. Inspect script `--help` before use. Automated contrast, DPI, and format checks support visual review; they do not certify accessibility or journal compliance. For interactive figures, provide appropriate labels, accessible data, and a static fallback.
