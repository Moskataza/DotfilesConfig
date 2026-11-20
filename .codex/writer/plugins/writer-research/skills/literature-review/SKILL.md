---
name: literature-review
description: Conducts systematic, scoping, and narrative literature reviews using PubMed, arXiv, bioRxiv, Semantic Scholar, and other appropriate sources. Use for research synthesis, reproducible literature searches, screening, citation checking, or preparing Markdown and PDF reviews. Tracks search coverage, records versus studies, and evidence limitations; supports meta-analysis planning but does not supply a meta-analysis engine.
allowed-tools: Read Write Edit Bash
license: MIT license
metadata:
  version: "1.11"
  last-reviewed: "2026-09-30"
  skill-author: K-Dense Inc.
  openclaw:
    primaryEnv: OPENROUTER_API_KEY
    envVars:
    - name: OPENROUTER_API_KEY
      required: false
      description: OpenRouter API key for the skill's LLM-powered steps.
---

# Literature Review

## Workflow

1. Set the review question, review type, eligibility criteria, date range, and databases. Match the search rigor to the requested systematic, scoping, or narrative review.
2. Record database-specific queries, dates, filters, exports, and deduplication. Track records, reports, and studies separately; retain exclusion reasons and retrieval gaps.
3. Screen and extract from accessible full texts, appraise evidence using design-appropriate criteria, and synthesize findings with source provenance. Separate reported findings from interpretation and unresolved evidence.
4. Verify references, reconcile screening counts, and deliver the review with search coverage and limitations. Claim systematic or PRISMA coverage only when supported by the recorded process. Bundled scripts are helpers, not a complete review or meta-analysis engine.

## Read by task

- Planning, screening, extraction, appraisal, or synthesis: the relevant phase in [core workflow](references/core_workflow.md).
- Database selection and query design: [database strategies](references/database_strategies.md).
- Search tools and reference verification: [search and citation](references/search_and_citation.md).
- Bibliography formatting: [citation styles](references/citation_styles.md).
- Worked example: [example workflow](references/example_workflow.md).

Load only the current phase or guide. Preserve exact counts in tables or deterministic diagrams. Optional generated illustrations must use verified labels and evidence; disclose their limitations. Inspect relevant script `--help` before running tools.
