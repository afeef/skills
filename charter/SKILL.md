---
name: charter
description: Use when establishing, retrofitting, or amending a repository project charter, engineering constitution, default stack overrides, worktree-isolated gateway Docker Compose setup, Makefile rails, or fast-PR/nightly CI
---

# Charter

## Overview

Creates, retrofits, or amends **`docs/charter.md`** and the repository engineering rails before feature work begins. **Violating the letter of these gates is violating the spirit of the methodology.**

## Scope Guard

This skill owns **charter, governance, and repo rails only** — never feature code or production deployments.
- Classify every part of the user input as either **charter/rails** or a **deferred intent** (feature implementation, UI mockup, live 3rd-party wiring, deployment).
- **Do NOT execute deferred intents** during `charter`. After finishing the charter PR, output a `## Next Actions` section mapping each deferred intent to the right follow-up skill (`blueprint`, per-issue delivery, `integrate`, or `launch`).

## Mode Detection (Step 0)

Inspect the repository before writing any file:
- **Greenfield** (empty repo or brief/docs only): create `docs/charter.md` (`Version: 1.0.0`) and all rails via **PR #1** (`chore/charter`).
- **Brownfield** (existing application code, no `docs/charter.md`): read [references/brownfield-audit.md](references/brownfield-audit.md) first. Produce a read-only Gap Audit (`present` / `drifted` / `missing`), pre-fill `docs/stack.md` **Confirmed** from live code, and add `docs/charter.md` + missing rails via a non-breaking retrofit PR (`chore/adopt-charter`). Never delete working Compose files or push directly to `main`.
- **Amend** (`docs/charter.md` already exists): load it as the source of truth, preserve applicable principles/milestones, apply requested amendments via PR, bump SemVer (`MAJOR`: principle removed/redefined, `MINOR`: principle or milestone added, `PATCH`: clarification), and update `Last Amended`.

## Mandatory Gates (Non-Negotiable)

1. **Default stack first, ask only for overrides and project-specific choices:** Pre-populate `docs/stack.md` **Confirmed** with the owner standard default stack (see [stack-and-architecture.md](references/stack-and-architecture.md)) and ask once only for **overrides** (e.g., Edge Cloudflare Workers/Hono/D1 track instead of FastAPI/Postgres). Put only genuinely **project-specific / non-default** choices (payment gateway, supplier APIs, non-standard libraries) under **Open** with options + a pick, and never install an Open item without owner confirmation.
2. **Always work in worktrees & clean up infra after merge:** Every task runs in an isolated git worktree on its own branch (never directly on `main`). Immediately after a PR merges, remove the worktree, delete the local branch, and tear down every Docker container, volume, network, and built image created for that lane/worktree (strictly scoped to that lane project name — never run a global `docker prune`).
3. **Gateway-fronted, worktree-isolated local Docker Compose:** Route all local services behind **Caddy** (default) or **Kong** (if overridden). Never hardcode host ports (`5432:5432`) so parallel worktree lanes never collide. Design storage (SeaweedFS -> Cloudflare R2), stateless web (`web/` -> Vercel/Cloudflare Workers), and async jobs (outbox/queue) so production maximizes Cloudflare compute to keep costs low.
4. **Mock-first feature lanes:** Bind `docs/ground-rules.md` so feature PRs never require live 3rd-party credentials or external APIs. All real 3rd-party/env wiring is deferred to each milestone final `<M>-INT` issue (executed with `integrate`).
5. **Smart 2-tier CI on `[self-hosted, linux, x64]`:** Fast per-PR CI (`gitleaks` + affected-path lint/format/type/import/unit checks only, <5-10 min; no cloud cache upload overhead on persistent runners) + Nightly full E2E/Docker build suite.
6. **Protected `main`:** Install local `pre-push` hook blocking `main` and enforce PR + green CI. Even the initial charter, retrofit, or amendment lands via a PR.
7. **Confirm per-issue implementation workflow:** Ask the owner during `charter` which per-issue workflow this repo uses (**Superpowers** starting from `superpowers:brainstorming` through its full flow, **SpecKit**, or another spec+TDD workflow), record the confirmed choice in `docs/charter.md` and `docs/stack.md`, and bind it in `docs/ground-rules.md`.
8. **Meta-session parallel orchestration:** A dedicated **meta session** orchestrates milestone delivery across isolated worker lanes in dependency waves and never writes feature code directly. When 2+ independent issues are unblocked, it dispatches them in parallel worker lanes (one worktree/branch/PR per issue); when 1 issue is unblocked, it dispatches a single worker lane. The meta session answers lane questions (or escalates to the owner), merges green up-to-date PRs sequentially into `main`, verifies immediate post-merge worktree + Docker cleanup, updates `docs/memory/MEMORY.md`, and kicks off `integrate` on `<M>-INT` once all feature lanes merge.

## Required Output Contract

| Artifact | Required Contents | Reference |
| --- | --- | --- |
| `docs/charter.md` | Purpose, goals/non-goals, Constraints & Compliance, Milestones (ending in `<M>-INT`), delivery workflow, Governance + SemVer footer (rules/principles live in `docs/ground-rules.md`) | [charter-template.md](references/charter-template.md) |
| `docs/stack.md` | Pre-filled **Confirmed** from owner defaults (override on request) + **Open** for project-specific 3rd-party/non-default choices only | [stack-and-architecture.md](references/stack-and-architecture.md) |
| `docs/ground-rules.md` | Meta vs. Lane roles, mandatory worktree + post-merge infra cleanup, mock-first rule, strict UI rule | [ground-rules-template.md](references/ground-rules-template.md) |
| `CLAUDE.md` | Read-first order (starting with `docs/charter.md` & `docs/ground-rules.md`), Meta/Lane roles, `Makefile` commands, domain boundaries | [ground-rules-template.md](references/ground-rules-template.md) |
| `docs/memory/MEMORY.md` | Cross-lane shared facts index (`- [Title](file.md): summary`) | [ground-rules-template.md](references/ground-rules-template.md) |
| `compose.yaml` + gateway | Caddy (default) or Kong, worktree-isolated ports, local mocks (Mailpit, SeaweedFS), Cloudflare-ready boundaries | [stack-and-architecture.md](references/stack-and-architecture.md) |
| `Makefile` + `.gitleaks.toml` + `.env.example` | `make up`, `down`, `reset`, `urls`, `check`, `secrets`, `format`, `hooks`, `backlog-sync` | [ci-rails.md](references/ci-rails.md) |
| `.github/workflows/` | Fast per-PR (`ci.yml`) + Nightly full (`nightly.yml`) on `[self-hosted, linux, x64]` | [ci-rails.md](references/ci-rails.md) |

## Rationalization Table

| Excuse | Reality |
| --- | --- |
| "Ask the owner to re-confirm Next.js, FastAPI, Pydantic, Typer, PydanticAI, Postgres, Caddy, and gitleaks from scratch" | Those are already the owner default stack. Pre-fill them in `docs/stack.md` and ask only for overrides or project-specific Open tools. |
| "Install a non-default 3rd-party SDK or library without asking" | Anything outside the default stack goes in `docs/stack.md` **Open** with options + a pick until confirmed. |
| "Quick edit on `main` — a worktree is overkill" | Always work in a worktree and clean up its branch + Docker containers/volumes/networks after merge. |
| "Leave the merged lane Docker stack running in case we need it" | Leaked lane stacks waste RAM, crash-loop, and exhaust Docker subnets. Tear down every merged lane immediately. |
| "Behind schedule — code multiple issues sequentially in this session instead of orchestrating parallel lanes" | Collapsing meta and lane roles into one session serializes independent work and mixes orchestration with feature code. Dispatch unblocked issues in parallel worker lanes; keep the meta session strictly for orchestration, Q&A, merges, and cleanup. |
| "Push the initial scaffold straight to `main`" | Bypasses CI verification of the rails. Always land via PR #1. |
| "Run the full E2E + Docker matrix on every PR" | Hour-long PRs bog down runners and stall lanes. Affected checks on PR; full suite nightly. |
| "Delete the old brownfield `docker-compose.yml` right away" | Breaks live dev workflows. Run Gap Audit first and retrofit non-breakingly via PR. |

## Next Step in Lifecycle
Once the `charter` PR merges, run **`blueprint`** to build the clickable E2E mockup, capture Playwright screenshots, and generate screenshot-backed GitHub issues for the milestone.
