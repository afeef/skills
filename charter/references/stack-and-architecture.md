# Default Stack, Override Gate & Cloudflare-Ready Local Architecture

## `docs/stack.md` Contract (Defaults Pre-Confirmed, Ask Only for Overrides)

Pre-fill **Confirmed** with the owner standard defaults below on greenfield projects (on brownfield projects, pre-fill from the existing live codebase instead). Present the summary once and ask only: *"Any overrides for this project?"* Put only genuinely **project-specific / non-default** choices (billing/payment gateway, external supplier APIs, special auth/ML libraries) in **Open**.

```markdown
# Stack

Standard defaults are pre-confirmed below; ask the owner only for overrides or items listed under **Open**.

## Confirmed (Defaults — Override if Needed)
| Area | Choice | Date |
| --- | --- | --- |
| Frontend (`web/`) | Next.js (App Router, TypeScript), Tailwind CSS, shadcn/ui + approved OSS blocks, pnpm, Vitest, Playwright | YYYY-MM-DD |
| Backend (`api/`, Docker track) | Python 3.13, FastAPI, Pydantic, SQLAlchemy + Alembic, uv, ruff, pyright, import-linter, pytest | YYYY-MM-DD |
| Python scripts & CLIs | Typer (`typer-cli`) + Pydantic (all Python scripts/CLIs) | YYYY-MM-DD |
| Python AI agents | PydanticAI (`pydantic-ai`) + Pydantic | YYYY-MM-DD |
| Database (Docker track) | PostgreSQL | YYYY-MM-DD |
| Local dev & gateway | Worktree-isolated Docker Compose behind Caddy reverse-proxy gateway | YYYY-MM-DD |
| Local mocks | Mailpit (email), SeaweedFS (S3-compatible object storage), mock connector interfaces | YYYY-MM-DD |
| Secret scanning | Gitleaks in `make check` + pre-commit hook | YYYY-MM-DD |
| CI | 2-tier GitHub Actions on self-hosted runner (fast affected PR + nightly full) | YYYY-MM-DD |
| Production hosting split | Vercel / Cloudflare Workers (`web/`) + Cloudflare R2 (storage & DB backups) + consolidated Dokploy VPS behind Cloudflare Tunnel (stateful backends) | YYYY-MM-DD |

## Overrides (Optional per Project)
- **Zero-VPS Edge track** (for lightweight CRUD/AEO apps): Cloudflare Workers (Hono + TypeScript) + Cloudflare D1 (Drizzle) + R2 + Queues instead of FastAPI + Postgres.
- **Per-issue workflow**: Confirmed during `charter` (Superpowers from `brainstorming` through full flow, SpecKit, or other).

## Open (Project-Specific Only)
| Area | Options + Recommendation | Needed by |
| --- | --- | --- |
| Transactional email provider | Resend (recommended) vs. SMTP provider (Mailpit locally) | `<M1>-INT` |
| Payment / domain-specific 3rd-party APIs | List options + pick | `<M1>-INT` |
```

## Gateway-Fronted Local Docker Compose Rules
1. **Single gateway entry point**: Route `web`, `api`, and local admin/storage endpoints through **Caddy** (default, ~25 MiB RAM, simple `Caddyfile`) or **Kong** (only if overridden in `docs/stack.md`).
2. **Worktree isolation**: Never hardcode host ports (`5432:5432`, `3000:3000`) in `compose.yaml`. Use ephemeral/override ports and `COMPOSE_PROJECT_NAME` derived from the folder name so parallel lanes never collide; print assigned URLs via `make urls`.
3. **Cloudflare-ready decoupling (dev in Compose -> low-cost prod on Cloudflare + Vercel)**:
   - Keep `web/` (Next.js) stateless and communicating with `api/` solely over HTTP (`API_URL` / `NEXT_PUBLIC_API_URL`) so `web/` deploys cleanly to **Vercel** or **Cloudflare Workers (`@opennextjs/cloudflare`)**.
   - Keep file/media uploads behind an S3-compatible storage adapter (**SeaweedFS** in local Compose -> **Cloudflare R2** in prod, `$0` egress).
   - Keep async jobs behind a thin queue/outbox interface so prod can use **Cloudflare Queues** (for stateless/edge apps) or Celery on the single consolidated VPS (for heavy Python/native workloads).
   - Keep external 3rd-party services behind a `Connector` interface + deterministic local mock.
   - Keep domain modules isolated and enforced mechanically via `import-linter` (Python) or ESLint boundary rules (TS).
