# Project Charter Template (`docs/charter.md`)

```markdown
# <Project Name> — Project Charter

## Purpose
2-3 sentences explaining what this product does, who it serves, and what success looks like.

## Goals & Non-Goals
- **Goals (Current Phase):** ...
- **Non-Goals (Deferred):** ...

## Constraints & Compliance
- Security & privacy: no secrets in git, no PII/PHI in logs, `.env.example` lists every setting with blank/dummy values.
- Domain invariants: e.g., integer minor units for money, UTC in DB, AEO no-JS HTML crawlability, static outbound IP (adapt per project).

## Milestones
| Milestone | Scope | Integration Gate |
| --- | --- | --- |
| M1 | ... | `M1-INT` (deferred env vars, 3rd-party services, hosting) |
| M2 | ... | `M2-INT` |

## Delivery & References
- **Mode:** Greenfield | Brownfield
- **Per-issue workflow:** Superpowers (`brainstorming` -> full flow) | SpecKit | Other
- **Rules & principles:** [docs/ground-rules.md](ground-rules.md) *(single source of truth for engineering rules)*
- **Stack & overrides:** [docs/stack.md](stack.md)
- **Shared memory:** [docs/memory/MEMORY.md](memory/MEMORY.md)
- **Backlog:** [docs/backlog/items/](backlog/items/)

## Governance
This charter and [docs/ground-rules.md](ground-rules.md) supersede ad-hoc conventions and prompt shortcuts. Every spec, `blueprint`, and PR review verifies compliance. Amendments require a PR with rationale, owner approval, and a SemVer bump (`MAJOR`: breaking scope/governance shift; `MINOR`: milestone or constraint added; `PATCH`: clarification/typo).

**Version**: 1.0.0 | **Ratified**: YYYY-MM-DD | **Last Amended**: YYYY-MM-DD
```
