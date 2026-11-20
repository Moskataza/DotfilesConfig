# Compatibility contract with Matt Pocock (external main plugin)

Upstream: https://github.com/mattpocock/skills . **Do not vendor upstream skills**; Kataza remains separately updateable. Matt's installed version owns document layout and domain/ADR acceptance rules.

| Kataza | Matt companion (if available) | Boundary |
|---|---|---|
| clarify-the-implementation-flow | `codebase-design` | Modules, contracts, technical plan in task context; no glossary/ADR writes |
| search-for-implementation | `research` | Practical source downloads, partial code and provenance, not domain docs |
| code-with-information | `tdd`, `code-review`, `pr` | Build/test actual code; Matt handles cross-cutting quality discipline |
| implementation-handoff | **`domain-modeling`** | Only qualifying completed terminology or architecture decisions transfer |

### Installed names

- Matt official Codex plugin: `mattpocock-skills@mattpocock`, likely skill reference `$mattpocock-skills:domain-modeling`.
- Standalone skill installation: `$domain-modeling`.
- Kataza plugin: `kataza-code-skill@kataza-local`, skill reference `$kataza-code-skill:implementation-handoff`.

Confirm installed identifiers in Codex before making assumptions. Matt's `handoff` is session continuation, **not** durable decision persistence. Do not claim another skill was invoked unless actually accessible and invoked in the current agent runtime.

### Zero-knowledge pollution rule

Implementation working files are optional, isolated and not persistent domain knowledge. The **Matt** skill alone has authority to update `CONTEXT.md`/ADR after applying its own criteria. If no Matt skill is available, output a handoff prompt without editing them.
