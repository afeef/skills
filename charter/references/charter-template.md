# Project Charter Template (`docs/charter.md`)

```markdown
# <Project Name> — Project Charter

## Purpose
2-3 sentences explaining what this product does, who it serves, and what success looks like.

## Core Principles

### I. Mockup-First Before Backend (NON-NEGOTIABLE)
Every milestone starts with an owner-approved clickable E2E mockup in `web/` (`DESIGN.md` + `shadcn/ui` + fixtures) captured as Playwright screenshots before backend implementation begins.
*Rationale:* Locks visual truth and user flows in hours instead of weeks of API/DB rework.

### II. Worktree Isolation & Post-Merge Infra Cleanup (NON-NEGOTIABLE)
All work happens in an isolated git worktree on its own branch (never on `main`). Immediately after a PR merges, remove the worktree, local branch, and every Docker container, volume, network, and built image created for that lane (scoped strictly to that lane project name — never global `docker prune`).
*Rationale:* Prevents cross-lane interference, leaked crash-looping containers, and Docker subnet/disk exhaustion.

### III. Mock-First Feature Lanes
Feature lanes code behind adapter/connector interfaces against deterministic local mocks/containers (Mailpit, SeaweedFS, mock connectors) with zero real 3rd-party credentials in PR CI. Real wiring happens once per milestone in `<M>-INT`.
*Rationale:* Keeps PR velocity high and PR CI fast, deterministic, and secret-free.

### IV. Cloudflare-First Cost Discipline
Local development runs in gateway-fronted Docker Compose; production offloads frontends, edge compute, object storage, and DB backups to Cloudflare + Vercel, placing only always-on stateful backends on a consolidated VPS.
*Rationale:* Minimizes fixed VPS costs without sacrificing local developer parity.

### V. Domain Boundaries & Simplicity (YAGNI)
Domains communicate only through service interfaces (enforced mechanically by import checks). Prefer standard defaults over custom abstractions; log out-of-scope discoveries as new backlog items.
*Rationale:* Keeps the codebase readable and prevents premature complexity.

## Goals & Non-Goals
- **Goals (Current Phase):** ...
- **Non-Goals (Deferred):** ...

## Constraints & Compliance
- Security/Privacy: no secrets in git, no PII/PHI in logs, `.env.example` lists every setting with blank/dummy values.
- Domain invariants: e.g., integer minor units for money, UTC in DB, AEO no-JS HTML crawlability, static outbound IP (adapt per project).

## Milestones
| Milestone | Scope | Integration Gate |
| --- | --- | --- |
| M1 | ... | `M1-INT` (deferred env vars, 3rd-party services, hosting) |
| M2 | ... | `M2-INT` |

## Delivery & References
- **Mode:** Greenfield | Brownfield
- **Per-issue workflow:** Superpowers (`brainstorming` -> full flow) | SpecKit | Other
- **Ground rules:** [docs/ground-rules.md](ground-rules.md)
- **Stack & overrides:** [docs/stack.md](stack.md)
- **Shared memory:** [docs/memory/MEMORY.md](memory/MEMORY.md)
- **Backlog:** [docs/backlog/items/](backlog/items/)

## Governance
This charter supersedes ad-hoc conventions and prompt shortcuts. Every spec, `blueprint`, and PR review verifies compliance against the Core Principles. Amendments require a PR with rationale, owner approval, and a SemVer bump (`MAJOR`: principle removed/redefined; `MINOR`: principle or milestone added; `PATCH`: clarification/typo).

**Version**: 1.0.0 | **Ratified**: YYYY-MM-DD | **Last Amended**: YYYY-MM-DD
```
