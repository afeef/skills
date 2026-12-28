---
name: charter
description: Use when establishing or retrofitting a repository engineering constitution, stack confirmation gate, worktree-isolated gateway Docker Compose setup, Makefile rails, or fast-PR/nightly CI on a new or existing project
---

# Charter

## Overview

Establishes (or retrofits) the repository engineering constitution and delivery rails before feature work begins. **Violating the letter of these gates is violating the spirit of the methodology.**

## Mode Detection (Step 0)

Inspect the repository before writing any file:
- **Greenfield** (empty repo or brief/docs only): create all artifacts below via **PR #1** (`chore/charter`).
- **Brownfield** (existing application code, live DB, or deploy configs): read [references/brownfield-audit.md](references/brownfield-audit.md) first. Produce a read-only Gap Audit (`present` / `drifted` / `missing`), pre-fill `docs/stack.md` **Confirmed** from live code, and add only missing rails via a non-breaking retrofit PR (`chore/adopt-charter`). Never delete working Compose files or push directly to `main`.

## Mandatory Gates (Non-Negotiable)

1. **Default stack first, ask only for overrides and project-specific choices:** Pre-populate `docs/stack.md` **Confirmed** with the owner standard default stack (see [stack-and-architecture.md](references/stack-and-architecture.md)) and ask once only for **overrides** (e.g., Edge Cloudflare Workers/Hono/D1 track instead of FastAPI/Postgres). Put only genuinely **project-specific / non-default** choices (payment gateway, supplier APIs, non-standard libraries) under **Open** with options + a pick, and never install an Open item without owner confirmation.
2. **Gateway-fronted, worktree-isolated local Docker Compose:** Route all local services behind **Caddy** (default) or **Kong** (if confirmed). Never hardcode host ports (`5432:5432`) so parallel worktree lanes never collide. Design storage (local S3/SeaweedFS -> Cloudflare R2), stateless web (`web/` -> Vercel/Cloudflare Workers), and async jobs (outbox/queue) so production maximizes Cloudflare compute to keep costs low.
3. **Mock-first feature lanes:** Bind `docs/ground-rules.md` so feature PRs never require live 3rd-party credentials or external APIs. All real 3rd-party/env wiring is deferred to each milestone final `<M>-INT` issue (executed with `integrate`).
4. **Smart 2-tier CI on `[self-hosted, linux, x64]`:** Fast per-PR CI (`gitleaks` + affected-path lint/format/type/import/unit checks only, <5-10 min; no cloud cache upload overhead on persistent runners) + Nightly full E2E/Docker build suite.
5. **Protected `main`:** Install local `pre-push` hook blocking `main` and enforce PR + green CI. Even the initial charter/retrofit lands via a PR.
6. **Confirm per-issue implementation workflow:** Ask the owner during `charter` which per-issue workflow this repo uses (**Superpowers** starting from `superpowers:brainstorming` through its full flow, **SpecKit**, or another spec+TDD workflow), record the confirmed choice in `docs/stack.md`, and bind it in `docs/ground-rules.md` (every option still enforces approved spec -> draft PR -> tests -> `make check` green -> meta-session merge).

## Required Output Contract

| Artifact | Required Contents | Reference |
| --- | --- | --- |
| `docs/charter.md` | Product purpose, goals, non-goals, milestones (each ending in `<M>-INT`), confirmed per-issue workflow, links to rules/stack/memory | [charter-template.md](references/charter-template.md) |
| `docs/stack.md` | Pre-filled **Confirmed** from owner defaults (override on request) + **Open** for project-specific 3rd-party/non-default choices only | [stack-and-architecture.md](references/stack-and-architecture.md) |
| `docs/ground-rules.md` | Meta vs. Lane roles, mock-first rule, strict UI rule, clean per-lane Docker teardown | [ground-rules-template.md](references/ground-rules-template.md) |
| `CLAUDE.md` | Read-first order, Meta/Lane roles, `Makefile` commands, domain boundaries | [ground-rules-template.md](references/ground-rules-template.md) |
| `docs/memory/MEMORY.md` | Cross-lane shared facts index (`- [Title](file.md): summary`) | [ground-rules-template.md](references/ground-rules-template.md) |
| `compose.yaml` + gateway | Caddy (default) or Kong, worktree-isolated ports, local mocks (Mailpit, SeaweedFS), Cloudflare-ready boundaries | [stack-and-architecture.md](references/stack-and-architecture.md) |
| `Makefile` + `.gitleaks.toml` + `.env.example` | `make up`, `down`, `reset`, `urls`, `check`, `secrets`, `format`, `hooks`, `backlog-sync` | [ci-rails.md](references/ci-rails.md) |
| `.github/workflows/` | Fast per-PR (`ci.yml`) + Nightly full (`nightly.yml`) on `[self-hosted, linux, x64]` | [ci-rails.md](references/ci-rails.md) |

## Rationalization Table

| Excuse | Reality |
| --- | --- |
| "Ask the owner to re-confirm Next.js, FastAPI, Postgres, Caddy, and gitleaks from scratch" | Those are already the owner default stack. Pre-fill them in `docs/stack.md` and ask only for overrides or project-specific Open tools. |
| "Install a non-default 3rd-party SDK or library without asking" | Anything outside the default stack goes in `docs/stack.md` **Open** with options + a pick until confirmed. |
| "Push the initial scaffold straight to `main`" | Bypasses CI verification of the rails. Always land via PR #1. |
| "Run the full E2E + Docker matrix on every PR" | Hour-long PRs bog down runners and stall lanes. Affected checks on PR; full suite nightly. |
| "Delete the old brownfield `docker-compose.yml` right away" | Breaks live dev workflows. Run Gap Audit first and retrofit non-breakingly via PR. |

## Next Step in Lifecycle
Once `charter` PR merges, run **`blueprint`** to build the clickable E2E mockup, capture Playwright screenshots, and generate screenshot-backed GitHub issues for the milestone.
