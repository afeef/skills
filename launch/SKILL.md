---
name: launch
description: Use when a product or major release has been deployed to production and needs production CI/CD verification, monitoring/observability, audit trail and NFR checks, an SEO/AEO audit harness, or onboarding into the owner self-hosted marketing stack
---

# Launch

## Overview

Runs on every product launch or major release (Greenfield or Brownfield): verifies production CI/CD, **monitoring/observability, audit trail, reliability/security/performance NFRs**, the **SEO/AEO & deliverability audit harness**, and onboarding into your existing self-hosted **`afeef/marketing-stack`** — **never duplicating paid/standalone SaaS tools and never auto-sending marketing campaigns**.

**Violating the letter of these gates is violating the spirit of the methodology.**

## Mandatory Gates (Non-Negotiable)

1. **Reuse `afeef/marketing-stack` — never spin up duplicate analytics/uptime SaaS:** Do NOT create standalone GA4, Matomo, or UptimeRobot accounts. Onboard the site by adding `src/sites/<domain>.yaml` in `afeef/marketing-stack` (via a PR) and running `make onboard SITE=<domain> APPLY=1` (wires **Umami**, **Uptime Kuma**, **Twenty CRM**, **Listmonk**, **Shlink**, **OpenSEO**, and the weekly Discord digest).
2. **Verify observability, audit trail & NFRs before declaring launch complete:** Confirm Sentry error alerts (synthetic test), structured PII-free logs with rotation, immutable audit trail on sensitive/privileged actions, verified off-box DB backup/restore, security headers/rate-limits/access gating, and Lighthouse baseline. See [references/launch-nfr-checklist.md](references/launch-nfr-checklist.md).
3. **Never skip Day-1 SEO/AEO & indexability guardrails:** Every launch MUST pass the automated audit harness (`robots.txt`, no accidental `noindex`, canonical URLs, XML sitemap, OpenGraph/social previews, JSON-LD schema, no-JS HTML readability, and broken-link/`href="#"` checks).
4. **Campaigns are owner-only (never auto-send):** Agents may wire Listmonk double-opt-in lists, form-intake webhooks, and UTM-validated Shlink links (`make link`), and may draft copy if asked — **agents NEVER create or send email campaigns or contact external people/subscribers**.
5. **Verify production CI/CD & nightly harness:** Confirm branch protection on `main`, fast per-PR checks + nightly full suite running on `[self-hosted, linux, x64]`, and documented deploy/rollback path.

## Launch Procedure

1. **Production CI/CD & Runtime Health:**
   - Verify HTTPS/TLS, apex <-> `www` canonical redirect, `/healthz` + `/readyz`, and zero console/5xx errors.
   - Confirm `main` branch protection, PR CI + Nightly CI workflows active on your self-hosted runner, and production deploy/rollback path documented.
2. **Observability, Audit Trail & Non-Functional Requirements:**
   - Run through [references/launch-nfr-checklist.md](references/launch-nfr-checklist.md):
     - Trigger a synthetic Sentry test (`make error-test`), verify JSON structured logs + Docker log rotation + zero PII/secrets in logs.
     - Verify audit trail coverage on auth, role/staff changes, financial/order transitions, and PII access.
     - Verify nightly off-box DB backups to Cloudflare R2 (or D1 Time Travel) with a restore check, `mem_limit` caps, security headers, rate limiting, and Cloudflare Access/MFA on `/ops`.
     - Record the Lighthouse Performance/SEO/Accessibility/Best-Practices baseline.
3. **Onboard Into `afeef/marketing-stack` (via PR on `afeef/marketing-stack`):**
   - Create `src/sites/<domain>.yaml` using [references/marketing-stack-site-template.md](references/marketing-stack-site-template.md).
   - Run `make check` -> `make onboard SITE=<domain>` (plan) -> owner approval -> `make onboard SITE=<domain> APPLY=1`.
   - Embed the Umami snippet (`make umami-snippet SITE=<domain>`) and form-intake webhook (`hooks.<base>/webhook/form-intake` + Turnstile) in the product repo via PR.
4. **Run Full SEO / AEO & Deliverability Audit Harness:**
   - From `afeef/marketing-stack`: `make site-check`, `make search-check`, `make email-dns-check` (`make email-dns-plan` for any DNS fixes), `make local-check` (if local business), and `make inventory-check` for `SITE=<domain>`.
   - Verify no-JS HTML crawlability and valid JSON-LD (`Organization` / `Product` / `FAQPage` / `BreadcrumbList`).
5. **Launch Communications (Owner-Only Gate):**
   - If requested, generate UTM-tagged short links via `make link SITE=<domain> ...` and prepare a draft for the owner to review and send manually — **never auto-send**.
6. **Close Out:** Update `docs/memory/MEMORY.md` with live URLs, Umami/Kuma monitor IDs, backup restore-check date, rollback steps, and Lighthouse/SEO baseline date.

## Rationalization Table

| Excuse | Reality |
| --- | --- |
| "Skip SEO/AEO checks for now — we can do SEO next quarter" | An accidental `noindex`, broken canonical, or missing OG card silently ruins launch indexing and shares. Run the audit harness on Day 1. |
| "Set up fresh GA4, Matomo, and UptimeRobot accounts for this site" | Duplicates your existing self-hosted `marketing-stack` and causes account sprawl. Add `src/sites/<domain>.yaml` and run `make onboard` instead. |
| "Backups are configured, no need to test a restore" | An untested backup is not a backup. Verify one restore check before closing launch. |
| "We can add audit logging, log rotation, and rate limits after users arrive" | Unrotated logs fill disks, missing audit trails lose forensic evidence on Day 1, and unprotected forms get spammed immediately. Verify NFRs at launch. |
| "Auto-send the launch email campaign right away" | Mass emails are irreversible and violate the owner-only campaign rule. Draft only; never auto-send. |
