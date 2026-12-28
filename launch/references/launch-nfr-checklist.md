# Launch NFR, Observability & Audit Trail Checklist

Verify every applicable item against live production before closing `launch`:

## 1. Monitoring & Observability
- [ ] **Uptime & SSL**: Uptime Kuma monitors configured via `afeef/marketing-stack` (`tools.uptime_kuma`) for public URL, `/healthz`, and `/readyz`, with Discord/alert channel verified.
- [ ] **Error Tracking**: Sentry (or confirmed tracker in `docs/stack.md`) receives production events with `release` + `environment=production`, verified via a synthetic `make error-test`, with PII/secrets scrubbed.
- [ ] **Structured Logging**: JSON logs with request/correlation IDs, zero PII/tokens/passwords logged, and Docker log rotation (`max-size: 10m`, `max-file: 5`) enabled on VPS containers.
- [ ] **Key Metrics & Alerts**: Critical failure alerts wired (failed background jobs/queues, 5xx spike, disk/RAM headroom on consolidated VPS).

## 2. Audit Trail & Compliance
- [ ] **Privileged & Sensitive Actions Logged**: Auth events, role/staff changes, financial/ledger/order transitions, and PII/document access write structured audit records (UTC timestamp, actor, action, target ID, correlation ID).
- [ ] **Separation of Concerns**: User-visible history lives in dedicated domain tables; operational audit logs do not leak raw secrets or unmasked credentials.
- [ ] **Retention & Access**: Audit records are append-only/protected from non-admin modification and backed up with the database.

## 3. Reliability, Backups & Recovery
- [ ] **Off-Box Backups Verified**: Nightly DB dump (`pg_dump`/`mariadb-dump` -> `zstd` -> Cloudflare R2) or D1 Time Travel enabled **and verified via a restore drill**.
- [ ] **Resource Caps**: Every container on the consolidated VPS has `mem_limit`, `restart: unless-stopped`, and a working `healthcheck`.
- [ ] **Rollback Path**: Documented rollback steps (previous image/deployment + backward-compatible migrations) recorded in `docs/memory/MEMORY.md`.

## 4. Security & Performance NFRs
- [ ] **Edge & Transport**: HTTPS/TLS enforced, apex <-> `www` canonical redirect, security headers (HSTS, `X-Content-Type-Options`, `Referrer-Policy`, CSP where applicable), strict CORS allowlist.
- [ ] **Access & Abuse Protection**: Debug mode off, zero public DB/Redis ports, rate limiting + Cloudflare Turnstile on public forms/auth, internal `/ops` or admin desks gated by Cloudflare Access or MFA.
- [ ] **Performance & AEO Baseline**: Lighthouse (Performance, Accessibility, Best Practices, SEO) + Core Web Vitals / TTFB recorded as the launch baseline.
