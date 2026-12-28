---
name: launch
description: Use when a product or major release has been deployed to production and needs production CI/CD verification, an SEO/AEO audit harness, or onboarding into the owner self-hosted marketing stack
---

# Launch

## Overview

Runs on every product launch or major release (Greenfield or Brownfield): verifies production CI/CD, runs the full **SEO / AEO & deliverability audit harness**, and onboards the domain into your existing self-hosted **`afeef/marketing-stack`** (Umami, Uptime Kuma, Twenty CRM, Listmonk, Shlink, OpenSEO, weekly Discord digest) — **never duplicating paid/standalone SaaS tools and never auto-sending marketing campaigns**.

**Violating the letter of these gates is violating the spirit of the methodology.**

## Mandatory Gates (Non-Negotiable)

1. **Reuse `afeef/marketing-stack` — never spin up duplicate analytics/uptime SaaS:** Do NOT create standalone GA4, Matomo, or UptimeRobot accounts. Onboard the site by adding `src/sites/<domain>.yaml` in `afeef/marketing-stack` (via a PR) and running `make onboard SITE=<domain> APPLY=1` (wires **Umami**, **Uptime Kuma**, **Twenty CRM**, **Listmonk**, **Shlink**, **OpenSEO**, and the weekly Discord digest).
2. **Never skip Day-1 SEO/AEO & indexability guardrails:** Even if content marketing waits, every launch MUST pass the automated audit harness (`robots.txt`, no accidental `noindex`, canonical URLs, XML sitemap, OpenGraph/social previews, JSON-LD schema, no-JS HTML readability, and broken-link/`href="#"` checks).
3. **Campaigns are owner-only (never auto-send):** Agents may wire Listmonk double-opt-in lists, form-intake webhooks, and UTM-validated Shlink links (`make link`), and may draft copy if asked — **agents NEVER create or send email campaigns or contact external people/subscribers**.
4. **Verify production CI/CD & nightly harness:** Confirm branch protection on `main`, fast per-PR checks + nightly full suite running on `[self-hosted, linux, x64]`, and automated deploy/rollback path.

## Launch Procedure

1. **Production CI/CD & Health Verification:**
   - Verify HTTPS/TLS, apex <-> `www` canonical redirect, `/healthz` + `/readyz`, error tracking (Sentry), and zero console/5xx errors.
   - Confirm `main` branch protection, PR CI + Nightly CI workflows active on your self-hosted runner, and production deploy workflow tested.
2. **Onboard Into `afeef/marketing-stack` (via PR on `afeef/marketing-stack`):**
   - Create `src/sites/<domain>.yaml` using [references/marketing-stack-site-template.md](references/marketing-stack-site-template.md) (never edit site repos from inside `marketing-stack`; embed printed snippets in the site repo via its own PR).
   - Run `make check` -> `make onboard SITE=<domain>` (plan) -> owner approval -> `make onboard SITE=<domain> APPLY=1`.
   - Paste the Umami snippet (`make umami-snippet SITE=<domain>`) and form-intake webhook (`hooks.<base>/webhook/form-intake` + Turnstile) into the product repo via PR.
3. **Run Full SEO / AEO & Deliverability Audit Harness:**
   - From `afeef/marketing-stack`:
     - `make site-check SITE=<domain>` (page load, internal links, `#anchors`, no `href="#"`, canonicals, robots, sitemap, images)
     - `make search-check SITE=<domain>` (`robots.txt`, sitemaps, IndexNow, Search Console verification)
     - `make email-dns-check SITE=<domain>` (SPF, DKIM, DMARC vs. live DNS; `make email-dns-plan` for any Cloudflare DNS changes requiring owner approval)
     - `make local-check SITE=<domain>` (if local business: NAP + `LocalBusiness` JSON-LD)
     - `make inventory-check SITE=<domain>` (declared page/feature inventory vs. live HTML)
   - Verify no-JS HTML rendering (AEO crawlability), valid JSON-LD (`Organization` / `Product` / `FAQPage` / `BreadcrumbList`), and Lighthouse performance/SEO/accessibility baseline.
4. **Launch Communications (Owner-Only Gate):**
   - If the owner requests a launch announcement, generate UTM-tagged short links via `make link SITE=<domain> ...` and prepare a draft for the owner to review and send manually — **never auto-send**.
5. **Close Out:** Update `docs/memory/MEMORY.md` in the product repo with live URLs, Umami/Kuma monitor IDs, and SEO baseline date.

## Rationalization Table

| Excuse | Reality |
| --- | --- |
| "Skip SEO/AEO checks for now — we can do SEO next quarter" | An accidental `noindex`, broken canonical, or missing OG card silently ruins launch indexing and shares. Run the 10-minute audit harness on Day 1. |
| "Set up fresh GA4, Matomo, and UptimeRobot accounts for this site" | Duplicates your existing self-hosted `marketing-stack` and causes account sprawl. Add `src/sites/<domain>.yaml` and run `make onboard` instead. |
| "Auto-send the launch email campaign right away" | Mass emails are irreversible and violate the owner-only campaign rule. Draft only; never auto-send. |
