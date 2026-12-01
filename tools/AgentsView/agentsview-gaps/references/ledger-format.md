# Ledger format

`gap-review` produces a ledger. `gap-encode` consumes one row of it. The
operator owns every state change.

## Columns

| Column | Content |
|---|---|
| ID | Stable, shaped `<concept>-<scope>-<nn>`, such as `waste-global-01` |
| Concept | Environment gap, mechanical waste, or workflow gap |
| Scope | Project or Global, with the comparison that justified it |
| Evidence | `session_id`, tool, and the numerator over denominator |
| Proposed rung | One rung of the mechanism ladder |
| State | See below |
| Decision note | Operator-owned |

## States

| State | Entered by | May move to |
|---|---|---|
| Pending | `gap-review` | Approved, Rejected |
| Approved | Operator | Landed |
| Rejected | Operator | Terminal |
| Landed | `gap-encode` | Terminal |

No skill sets Approved. That is the only permission the design fixes.

## Ordering

Severity, using the measurable part: the share of affected sessions, then the
count of affected sessions, then recency. A row whose evidence has no
denominator sorts last and says so.
