---
name: citation-management
description: Find scholarly sources, verify bibliographic metadata, convert identifiers to BibTeX, and validate or format research bibliographies.
allowed-tools: Read Write Edit Bash WebSearch WebFetch
license: MIT License
metadata:
  version: "2.3"
  last-reviewed: "2026-09-30"
  skill-author: K-Dense Inc.
  openclaw:
    envVars:
    - name: NCBI_EMAIL
      required: false
      description: Email for NCBI Entrez identification.
    - name: NCBI_API_KEY
      required: false
      description: NCBI API key to raise Entrez rate limits.
    - name: OPENALEX_EMAIL
      required: false
      description: Optional contact email for OpenAlex.
    - name: OPENALEX_API_KEY
      required: false
      description: Optional OpenAlex key for a higher account budget.
---

# Citation Management

Find sources, verify their identity and metadata against authoritative records, then format or integrate the bibliography. Keep publication versions distinct and preserve identifiers and provenance. Flag unresolved fields rather than inventing them; search snippets do not verify a claim.

## Read by task

- Discover papers: [search strategies](references/search_strategies.md); use [PubMed](references/pubmed_search.md) or [Google Scholar](references/google_scholar_search.md) for provider-specific details.
- DOI/PMID/arXiv lookup and missing metadata: [metadata extraction](references/metadata_extraction.md).
- Entry types, keys, escaping, and normalization: [BibTeX formatting](references/bibtex_formatting.md).
- Duplicates, identifiers, and bibliography consistency: [citation validation](references/citation_validation.md).
- Choose a bundled CLI and inspect its arguments: [script reference](references/script_reference.md); for service limits or credentials, read [API contracts](references/api_contracts.md).

Load only the relevant guide or heading. Use `scripts/<tool> --help` before execution. Validate changed entries with the applicable bundled tool; distinguish metadata validation from whether a source supports a manuscript claim. Deliver the bibliography and unresolved verification issues.
