---
name: blueprint
description: Use when shaping a new project milestone or epic from a brief, SRS, project plan, or reference screenshots before writing feature backend code or creating implementation backlog issues
---

# Blueprint

## Overview

Turns a project plan, brief, or reference screenshots for a milestone into an **owner-approved clickable E2E mockup in `web/`**, Playwright reference screenshots, and **screenshot-backed backlog issues** synced to GitHub — **before any feature backend code is written**.

**Violating the letter of these gates is violating the spirit of the methodology.**

## Scope & Brownfield Rule

- **Greenfield / New Milestone**: Mock every screen and user flow in the milestone.
- **Brownfield (Existing Live App)**: Leave already-live production screens untouched unless the owner explicitly requested a replatform. Run `blueprint` **only** for the new/unbuilt milestone screens.

## Mandatory Gates (Non-Negotiable)

1. **No feature backend code before mockup sign-off:** Do not write DB models, migrations, API endpoints, or 3rd-party integrations for the milestone until the owner explicitly approves the clickable `web/` mockup.
2. **Build inside real `web/` (not throwaway HTML):** Build the interactive mockup directly in the repo `web/` app backed by deterministic local fixture data so implementation issues wire real APIs onto the approved UI instead of rebuilding it.
3. **Strict UI discipline:** Create or update `DESIGN.md` (adapted from `getdesign.md`) and build screens using **`shadcn/ui`** first, then approved OSS blocks, themed strictly through `DESIGN.md` CSS variables. No custom CSS/components unless explicitly waived by the owner.
4. **Screenshot-backed issues with verification steps:** Every backlog item in `docs/backlog/items/<ID>.md` MUST link its approved `docs/mockups/*.png` screenshot(s) and list explicit verification criteria (unit/API + E2E + visual parity).
5. **Defer all 3rd-party & env wiring to `<M>-INT`:** Feature issues must specify their local mock/adapter (Mailpit, SeaweedFS, mock connector) and record every real env var or 3rd-party integration into the milestone final **`<M>-INT`** issue.

## Blueprint Procedure

1. **Visual System (`DESIGN.md`):** Adapt `DESIGN.md` from `getdesign.md` (and any reference screenshots). Map colours, fonts, and radii to `shadcn/ui` theme variables.
2. **Clickable E2E Mockup (`web/`):** Build every milestone screen and interactive flow (forms, empty/error/loading states, staff/ops views) in `web/` using local fixtures. Land on a branch/PR (never push directly to `main`).
3. **Owner Approval Gate (STOP):** Demo the clickable mockup via the local Docker Compose gateway URL (`make urls`) and iterate until the owner explicitly approves every screen.
4. **Playwright Screenshots (`docs/mockups/`):** Capture full-page/state screenshots of every approved screen via Playwright into `docs/mockups/<milestone>-<screen>.png`.
5. **Backlog Decomposition & GitHub Sync:** Create `docs/backlog/items/<ID>.md` for every vertical slice (see [references/backlog-and-mockups.md](references/backlog-and-mockups.md)), plus one **`<M>-INT.md`** integration issue collecting all deferred env/3rd-party/hosting tasks, and run `make backlog-sync APPLY=1` to sync to GitHub Issues & Milestones.

## Rationalization Table

| Excuse | Reality |
| --- | --- |
| "We are in a rush — skip the mockup and write the API endpoint now" | A clickable `web/` mockup demos faster to partners AND prevents weeks of API/DB rework. Mockup first. |
| "Code-as-spec is faster than mockups and screenshots" | Ambiguous text issues cause visual drift and PR rework across lanes. Screenshots lock visual truth. |
| "Build a quick throwaway HTML/Figma prototype outside `web/`" | Throwaway prototypes get rebuilt from scratch. Build in real `web/` with `shadcn/ui` + fixtures. |
| "Custom CSS Modules are faster for this form" | Custom CSS drifts across lanes. Use `shadcn/ui` + approved OSS blocks unless explicitly waived. |
| "Rebuild existing live production screens as mockups too" | Wastes time and risks breaking live UI. Mock only new/unbuilt screens unless replatforming. |
| "Behind schedule — just code the synced issues sequentially in this session instead of spinning up parallel lanes" | The meta session orchestrates parallel worker lanes in dependency waves (one worktree/PR per issue) and never writes feature code directly. |

## Handoff
Once issues are synced to GitHub, the **meta session** orchestrates parallel development in dependency waves:
- Whenever 2+ independent issues are unblocked, the meta session dispatches them in parallel isolated worker lanes (one worktree/branch/PR per issue, each running the confirmed per-issue workflow from `docs/stack.md` — default **Superpowers** from `superpowers:brainstorming` through its full flow). When only 1 issue is unblocked, it dispatches a single worker lane.
- The meta session never writes feature code directly; it answers lane questions (or escalates to the owner), merges green up-to-date PRs sequentially into `main`, verifies immediate post-merge worktree + Docker cleanup, updates `docs/memory/MEMORY.md`, and runs **`integrate`** on `<M>-INT` once all milestone feature lanes are merged.
