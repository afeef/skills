---
name: integrate
description: Use at the end of a milestone when all feature issues are merged and it is time to execute the milestone integration issue (<M>-INT), wire deferred environment variables and real third-party services, or deploy backend and frontend hosting
---

# Integrate

## Overview

Executes the end-of-milestone integration gate (**`<M>-INT`**): wires all deferred environment variables, real 3rd-party services, and production hosting **once per milestone** — keeping PR CI fast/mock-only and minimizing hosting spend by maximizing **Cloudflare + Vercel** and consolidating stateful backends onto **one Dokploy VPS**.

**Violating the letter of these gates is violating the spirit of the methodology.**

## Preconditions (Step 0)

1. Confirm all feature issues in the milestone are merged to `main` and local `make check` passes.
2. Read `docs/backlog/items/<M>-INT.md`, `docs/stack.md`, `docs/ground-rules.md`, and `docs/memory/MEMORY.md`.
3. **Brownfield support:** If the repo is already live, audit current production hosting, secrets, and DBs first; never disrupt live traffic or wipe existing volumes.

## Mandatory Gates (Non-Negotiable)

1. **Owner approval before spending money, provisioning infra, or going live:** Present the hosting split, 3rd-party services, and domain plan from `docs/stack.md` (**Open** -> **Confirmed**) and wait for explicit owner approval before provisioning or cutting over DNS.
2. **Never commit secrets or run live 3rd-party secrets on PR CI:** Keep `.env` gitignored; commit only `.env.example` with placeholders. Store live credentials only in hosting secret managers (Cloudflare/Vercel/Dokploy) or protected GitHub Environments. PR CI stays 100% mock-based (Mailpit, SeaweedFS, mock connectors).
3. **Maximize Cloudflare + Vercel; consolidate stateful backends on ONE VPS:** Never spin up a new per-project VPS or duplicate MinIO when Cloudflare R2 + existing consolidated Dokploy VPS can host it. See [references/hosting-and-secrets.md](references/hosting-and-secrets.md).
4. **No unnecessary staging environment:** Unless the owner explicitly requested staging in `docs/stack.md`, do not invent a paid staging stack. Verify adapters locally with mocks, then run a controlled live smoke test against production/sandbox endpoints during `<M>-INT`.
5. **Co-hosting hygiene on the consolidated VPS:** Every container on the shared VPS MUST declare `mem_limit`, route privately through **Cloudflare Tunnel (`cloudflared`)** or Dokploy Traefik (zero unnecessary public ports), and register its DB in the nightly **Cloudflare R2** backup cron.

## Integration Procedure

1. **Audit `<M>-INT` & Lock `docs/stack.md`:** Collect every deferred env var, 3rd-party service (Resend, payment gateway, supplier API, R2), and hosting decision. Move approved choices from **Open** to **Confirmed** in `docs/stack.md`.
2. **Select the Low-Cost Hosting Split** (see [references/hosting-and-secrets.md](references/hosting-and-secrets.md)):
   - **Next.js frontends (`web/`)**: **Vercel** or **Cloudflare Workers (`@opennextjs/cloudflare`)**.
   - **Stateless edge APIs / SQLite / storage / queues**: **Cloudflare Workers (Hono) + D1 + R2 + Queues** (zero VPS, zero cold start).
   - **Always-on Python / FastAPI / Celery / Strapi / Postgres backends**: **Single consolidated Dokploy VPS** behind Cloudflare Tunnel (static IP, zero cold start, `mem_limit` caps, nightly R2 DB backups).
3. **Wire Production Adapters (PR on branch, never push to `main`):**
   - Switch adapters purely via env vars (`STORAGE_PROVIDER=s3` -> Cloudflare R2 `region=auto`, `EMAIL_PROVIDER=resend`, real supplier connector).
   - Add startup env validation (fail fast on missing required prod vars), `/healthz` + `/readyz` endpoints, and idempotent DB migrations.
4. **Provision Out-of-Band & Configure Secrets:** Provision R2 buckets (bucket-scoped tokens + CORS), DNS/SPF/DKIM/DMARC for email, and Dokploy/Cloudflare/Vercel secrets.
5. **Live End-to-End Smoke Verification:** Verify HTTPS/TLS, DB migrations, R2 upload/presigned download/delete, real transactional email delivery, CORS/auth cookies, and nightly R2 DB backup restore check.
6. **Close Out `<M>-INT`:** Update `docs/memory/MEMORY.md` with live hostnames/runbook links, mark `<M>-INT` done, and hand off to **`launch`** for post-launch CI/CD, SEO/AEO, and `marketing-stack` onboarding.

## Rationalization Table

| Excuse | Reality |
| --- | --- |
| "Commit `.env` on a private branch so CI can test real keys" | Secrets in git history leak permanently. Inject secrets only via hosting/GitHub Environment secret stores; PR CI stays mock-only. |
| "Spin up a fresh $20/mo VPS with local MinIO for this project" | Wastes money and duplicates R2. Use Cloudflare R2 ($0 egress) + existing consolidated Dokploy VPS. |
| "Build a full managed PaaS + staging stack first (Railway/Render + staging DB)" | Adds unnecessary monthly bills and violates no-staging default. Use Cloudflare/Vercel + consolidated VPS directly unless staging is confirmed. |
| "Go live immediately without owner sign-off" | Spending money and production cutover always require explicit owner approval. |
