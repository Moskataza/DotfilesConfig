# Ousterhout-Informed Design Judgment

## Evidence and attribution

Read on 2026-10-19. This is an independent operational adaptation, not the author's
instructions to an agent, an endorsement, or a substitute for the complete book.
Sources inspected:
- [C: CS190 Winter 2022](https://web.stanford.edu/~ouster/cs190-winter22/) identifies John Ousterhout and the course's design focus.
- [I: Introduction](https://web.stanford.edu/~ouster/cs190-winter22/lectures/intro): complexity, dependencies, incremental design and revision.
- [D: Book discussion](https://web.stanford.edu/~ouster/cs190-winter22/lectures/aposd): topic agenda, including designing twice; not detailed arguments.
- [W: Wrapup slides](https://web.stanford.edu/~ouster/cs190-winter22/slides/wrapup.pdf): slide 1 concepts, slide 2 warning signs; visually read both slides.
- [B: Author's book page](https://web.stanford.edu/~ouster/cgi-bin/aposd.php): second edition, July 2021; emphasizes generality and deciding what matters.
The linked second-edition extract could not be retrieved within the tool's size limit.
Do not claim full-book coverage. Rules below are our applications of the cited themes.

## Decision rules

### 1. Diagnose complexity before choosing a pattern [I; W1, W2]
When a change crosses boundaries, name the dependencies or obscurity causing difficulty.
Trace what must change together and what a caller must learn; distinguish evidence
from a hypothetical future change. Remove unnecessary concepts before adding machinery.
Repeated conditions and special cases are investigation signals, not automatic defects.
Do not infer simplicity from fewer lines, files, classes, or dependencies alone.

### 2. Evaluate depth by caller burden, not implementation size [W1, W2]
For a proposed boundary, state its useful behavior and everything callers must know:
inputs, ordering, ownership, configuration, failures, and lifecycle obligations.
Prefer substantial hidden work behind a coherent interface; this is not a mandate for large classes.
If a wrapper only forwards calls, compare removing it with its actual policy, isolation,
or compatibility benefit. Necessary adapters are not defects merely because they delegate.
Combining unrelated state may reduce interface count while making the system harder to understand.

### 3. Hide design decisions under explicit ownership [W1, W2; D]
When callers share representation knowledge or must coordinate edits, name that leaked decision.
Place its policy and invariants with one owner; expose the behavior callers need instead.
Do not split modules solely into execution phases when doing so spreads one decision
across them. A pipeline remains appropriate when stages have independent, stable contracts.
Keep externally necessary shape, dtype, device, ownership, and failure contracts visible.
Information hiding does not justify concealing obligations or creating a global state owner.

### 4. Compare alternatives and invest incrementally [I; D; W1]
For a consequential choice, compare a direct implementation with one meaningfully
different boundary; this comparison procedure operationalizes the discussion agenda.
Evaluate caller burden, change locality, coupling, testability, and runtime costs.
Select the simpler sufficient design; avoid a second design for a trivial direct call.
Revise after implementation feedback rather than pretending a blueprint proves correctness.
Improvement is an investment, not permission for unrequested migration or whole-project cleanup.

### 5. Move shared complexity down, keep specialization up [W1; B]
When several callers repeat policy, consider a cohesive lower-level operation with
simple common behavior and narrowly scoped caller-specific choices above it.
Demonstrate a current use and one realistic variation; prefer an existing function
or parameter before inventing a registry, plugin framework, or inheritance hierarchy.
General-purpose behavior does not require anticipating every future requirement.
Different abstraction levels should contribute distinct meaning, not chains of aliases.
Reject consolidation when it adds hidden coupling or worsens critical performance constraints.

### 6. Eliminate avoidable error states without hiding failures [W1]
When an error case results from a needlessly fragile API, consider a contract that
makes the invalid state unrepresentable or an idempotent operation with explicit semantics.
Do not suppress errors, weaken input validation, bypass authorization, or report false success.
A repeated close may be harmless by contract; failed persistence is not a successful save.
Make residual errors, cancellation, cleanup, and retry responsibility explicit at the boundary.
Operational visibility and domain invariants take priority over reducing exception counts.

### 7. Use documentation as an interface-design probe [W1, W2; D]
Before implementation, try describing the contract without narrating internal steps.
State purpose, invariants, side effects, ownership, failures, and non-obvious rationale.
If describing ordinary use requires many caveats, reconsider the interface before adding prose.
Keep implementation-specific explanations near the implementation, not in caller-facing contracts.
Precise domain names beat vague manager/helper labels; comments should add missing knowledge.
Long documentation is a warning to investigate, not evidence that a necessary contract is wrong.

## Handoff and limits

For a non-trivial recommendation, integrate a compact reasoning record into the existing
handoff: observed complexity -> decision owner -> selected boundary versus alternative
-> caller contract -> one change walkthrough with explicit wiring and validation seam.
Example adaptation: if parsing and writing both encode a file layout, consider one codec
owner rather than two phase-owned copies; keep phases separate if contracts justify it.
State which complexity is removed versus relocated, and what is unnecessary now.
Do not force every rule, an architecture style, an extra class, or a numerical depth score.
Preserve user scope, exclusions, read-only investigation, and iteration approval limits.
If this reference is unavailable, disclose the gap and reason from inspected project facts.
Static tests check installation and textual contracts only. Live behavioral validation: NOT RUN.
