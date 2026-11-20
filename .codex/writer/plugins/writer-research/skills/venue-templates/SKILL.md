---
name: venue-templates
description: Prepares journal manuscripts, conference papers, research posters, and grant documents using venue-specific formatting guidance and bundled LaTeX scaffolds. Supports selecting an official template, checking current page or anonymity rules, adapting academic writing to a venue, or inspecting a submission PDF.
license: MIT license
metadata:
  version: "1.6"
  last-reviewed: "2026-10-01"
  skill-author: K-Dense Inc.
---

# Venue Templates

Identify the exact venue, document/article type, year, and submission phase. Verify current official template, page limits, anonymity, and required statements; bundled guidance is a starting point, not current authority. Preserve the user's scientific claims and results during formatting.

## Read by task

- Locate official requirements: [current sources](references/current_sources.md).
- Journal layout: [journal formatting](references/journals_formatting.md).
- Conference layout: [conference formatting](references/conferences_formatting.md).
- Poster: [poster guidelines](references/posters_guidelines.md).
- Grant: [grant requirements](references/grants_requirements.md).
- Venue prose: [writing styles](references/venue_writing_styles.md), then only the relevant [Nature/Science](references/nature_science_style.md), [Cell](references/cell_press_style.md), [medical](references/medical_journal_styles.md), [ML](references/ml_conference_style.md), or [CS](references/cs_conference_style.md) guide.

Load only the relevant branch or heading. Inspect `scripts/query_template.py --help` to find a scaffold; consult the customization and validation tools' help when needed. Compile/render the result and inspect page count, overflow, figures, fonts, and anonymity as applicable. State which rules were verified and which remain unresolved; structural checks do not guarantee acceptance.
