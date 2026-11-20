---
name: "pdf"
description: "Use when tasks involve reading, creating, or reviewing PDF files where rendering and layout matter; prefer visual checks by rendering pages (Poppler) and use Python tools such as `reportlab`, `pdfplumber`, and `pypdf` for generation and extraction."
---

# PDF Documents

Use `pdfplumber` or `pypdf` for extraction and structural checks; use page rendering when layout, tables, or figures affect interpretation. For new PDFs, `reportlab` provides precise page layout.

## Workflow

1. Establish the requested content, page size, output path, and formatting requirements. Preserve source files.
2. Extract, create, or modify the PDF using available tools. Keep intermediate files separate from final deliverables.
3. Render affected pages with `pdftoppm -png input.pdf output-prefix` and inspect them at the intended reading size. After meaningful changes, re-render and check for clipped text, overlaps, broken tables, unreadable glyphs, and poor image resolution.
4. Check page count, order, headers/footers, references, and section transitions as applicable. Deliver the PDF with any unresolved limitations.

Text extraction cannot establish layout fidelity. If rendering or a dependency is unavailable, state the missing check and provide a way to reproduce it; install dependencies only within the environment's authorization.
