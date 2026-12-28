# Stack Gate & Cloudflare-Ready Local Architecture

## `docs/stack.md` Contract

```markdown
# Stack

Only the owner moves choices into **Confirmed**. Anything not listed under Confirmed is **Open** — present options + a recommendation and wait for approval.

## Confirmed
| Area | Choice | Date |
| --- | --- | --- |
| Local dev | Docker Compose behind reverse-proxy gateway (Caddy default) | YYYY-MM-DD |
| CI | 2-tier GitHub Actions on self-hosted runner (fast PR + nightly full) | YYYY-MM-DD |
| Secret scanning | Gitleaks in `make check` + pre-commit hook | YYYY-MM-DD |

## Open
| Area | Options + Recommendation | Needed by |
| --- | --- | --- |
| Production hosting split | Vercel / CF Workers (web) + CF Workers/R2/D1 vs. consolidated Dokploy VPS | `<M1>-INT` |
| Transactional email | Resend (HTTP) vs. SMTP provider (Mailpit locally) | `<M1>-INT` |
| Object storage | Cloudflare R2 in prod (SeaweedFS S3 locally) | `<M1>-INT` |
```

## Gateway-Fronted Local Docker Compose Rules
1. **Single gateway entry point**: Route `web`, `api`, and local admin/storage endpoints through **Caddy** (default, ~25 MiB RAM, simple `Caddyfile`) or **Kong** (only if API-gateway plugins are confirmed in `docs/stack.md`).
2. **Worktree isolation**: Never hardcode host ports (`5432:5432`, `3000:3000`) in `compose.yaml`. Use ephemeral/override ports and `COMPOSE_PROJECT_NAME` derived from the folder name so parallel lanes never collide; print assigned URLs via `make urls`.
3. **Cloudflare-ready decoupling (dev in Compose -> low-cost prod on Cloudflare + Vercel)**:
   - Keep `web/` (Next.js) stateless and communicating with `api/` solely over HTTP (`API_URL` / `NEXT_PUBLIC_API_URL`) so `web/` deploys cleanly to **Vercel** or **Cloudflare Workers (`@opennextjs/cloudflare`)**.
   - Keep file/media uploads behind an S3-compatible storage adapter (**SeaweedFS** in local Compose -> **Cloudflare R2** in prod, `$0` egress).
   - Keep async jobs behind a thin queue/outbox interface so prod can use **Cloudflare Queues** (for stateless/edge apps) or Celery on the single consolidated VPS (for heavy Python/native workloads).
   - Keep external 3rd-party services behind a `Connector` interface + deterministic local mock (`SUPPLIER=mock`, Mailpit).
   - Keep domain modules isolated and enforced mechanically via `import-linter` (Python) or ESLint boundary rules (TS).
