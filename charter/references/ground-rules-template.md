# Ground Rules Template (`docs/ground-rules.md`)

```markdown
# Ground rules

These bind every session. Propose changes in a PR; the owner decides.

## How work is organised
1. **Always work in an isolated git worktree:** One item = one backlog file (`docs/backlog/items/<ID>.md`) = one GitHub issue = one lane = one git worktree = one branch (`<ID>-<slug>`) = one PR. Never work directly on `main`.
2. **Use the confirmed defaults in `docs/stack.md` without re-asking.** Ask the owner only for overrides or genuinely non-default/project-specific tools, libraries, or services (give options and a pick, then log confirmed choices in `docs/stack.md`).
3. Every milestone starts with `blueprint`: approved E2E clickable mockup in `web/` -> Playwright screenshots in `docs/mockups/` -> screenshot-backed backlog issues + `<M>-INT`.
4. Per-issue implementation follows the workflow confirmed in `docs/stack.md` (e.g., **Superpowers** starting from `superpowers:brainstorming` through its full flow, **SpecKit**, or another owner-approved workflow). Every workflow must still produce an approved spec, draft PR, automated tests, and passing `make check`.
5. **Meta session orchestrates parallel lanes:** A dedicated meta session dispatches unblocked independent issues in parallel worker lanes (in dependency waves, one isolated worktree/branch/PR per issue) and never writes feature code directly. When only 1 issue is unblocked, it dispatches a single worker lane. Lanes send questions to the meta session, which answers from docs or escalates to the owner.
6. Out-of-scope work discovered along the way becomes a new backlog item, never extra scope.
7. No AI attribution in commits or PRs.

## Mock-first & Deferred Integrations
8. During milestone feature lanes, never require live 3rd-party credentials or external APIs. Code behind an adapter/connector interface with a deterministic local mock or container (Mailpit, local S3/SeaweedFS, mock connector).
9. Every deferred env var, webhook, or 3rd-party wiring requirement is appended to the milestone integration issue (`<M>-INT`) and executed once at milestone close via `integrate`.

## Merging, Isolation, and Releasing
10. Never push to `main`. The meta session merges when CI is green and the branch is up to date with `main`.
11. Secrets never enter git. List every setting in `.env.example` with blank/dummy values.
12. Production deploys, spending money, and contacting external people/companies always require explicit owner approval.
13. **Mandatory post-merge cleanup:** Immediately after merging any PR, remove its git worktree, delete its local branch, and tear down every Docker container, volume, network, and built image created for that worktree/lane (verify nothing is uncommitted or missing from `main` first; scope strictly to that lane project name — never run a global `docker prune`).

## User Interface
14. Use `shadcn/ui` components first, then approved open-source blocks. Ask before adding a new block source.
15. Colours, typography, and radii come from `DESIGN.md` via `shadcn/ui` theme variables only. No custom CSS/components unless explicitly waived by the owner.
16. Every UI issue references its approved Playwright screenshot(s) in `docs/mockups/` and states explicit verification steps.

## Quality & Memory
17. Run `make check` with verified passing output before marking any PR ready.
18. Check current library docs (e.g., `node_modules/next/dist/docs/`) instead of relying on memory.
19. Cross-lane facts go into `docs/memory/<topic>.md` and `docs/memory/MEMORY.md` in the same PR.
```
