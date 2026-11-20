---
name: docx
description: Create, read, edit, or annotate Word documents (.docx/.dotx), including formatting, tracked changes, comments, and rendered output checks.
license: Proprietary. LICENSE.txt has complete terms
---

# Word Documents

Choose the smallest operation that preserves document structure, formatting, comments, and tracked changes. Keep unpacked intermediates separate from final deliverables.

Read only the relevant heading in [document procedures](references/legacy_workflow.md):

- New document: `Creating with docx-js — gotchas` for page dimensions, table widths, lists, images, and headings.
- Existing document or redlining: `Editing existing documents` for fragmented runs, XML schema ordering, tracking, and accepting deletions. `docx-js` cannot open an existing document.
- Comments or replies: `Comments` for helper commands and the required anchor markers.
- Rendering: `Verify the output`; inspect the rendered pages after meaningful layout changes.

For text-only reading, use an available document extractor (for example, `pandoc -t markdown input.docx`). Before running bundled helpers, inspect their `--help`. Validate edits with the applicable office validator, including the original document and author for redlining. Deliver the final document and report any rendering or validation limitation.
