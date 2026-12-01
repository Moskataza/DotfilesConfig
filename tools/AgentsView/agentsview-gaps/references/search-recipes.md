# Search recipes

Semantic search is not available in this archive. These recipes recover most of
what it would have given, using keywords, variants, and regex.

## Build the query

| Step | Action |
|---|---|
| 1 | Write the concept in two forms: the phrase you would type, and the phrase a colleague would type |
| 2 | Add the English and Chinese wording for both. The archive holds both heavily |
| 3 | Join variants with `|` in `get_term_trends`; issue them as separate `search_content` calls otherwise |
| 4 | For identifiers, paths, and error codes, use `mode: regex` instead of words |

## Choose the tool by target

| Target | Call |
|---|---|
| A topic across the archive | `search_sessions` with `query`; every word must appear |
| An exact phrase | `search_content` with `mode: substring` and the phrase quoted |
| A structural pattern | `search_content` with `mode: regex` |
| A term's trend over time | `get_term_trends` with `|` variants |
| A decision and its rationale | Hunt with the above, then `get_messages` with `around: match_ordinal` |

## Read the result

A snippet shows the sentence that matched, not the reasoning behind it. Before
treating a hit as a finding, open its context with `get_messages` and read the
turns around `match_ordinal`.

`matched_words` is unreliable and reads zero on real hits. Rank by `score` and
read the `snippet`.

## Narrow by metadata first

Searching text is the expensive path. When the question has a time, an agent, or
a project in it, filter with `list_sessions` or `get_activity_report` first and
search only inside what remains.
