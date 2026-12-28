# `marketing-stack` Onboarding Checklist (`src/sites/<domain>.yaml`)

1. Copy the stub in `afeef/marketing-stack/src/sites/` (see `src/sites/README.md`) to `src/sites/<domain>.yaml`.
2. Fill per-site facts (never hardcode in code):
   - `domain`, `name`, `site_key`, canonical host
   - `tools.umami`: website ID + declared conversion events
   - `tools.uptime_kuma`: public URL + `/healthz` monitor entries
   - `tools.twenty`: `site_value` for lead/opportunity attribution
   - `tools.listmonk`: double opt-in list config (sender, public address, send cap)
   - `tools.openseo`: project + competitor domains for GSC/SEO tracking
   - `tools.email`: expected SPF/DKIM/DMARC records
   - `tools.site_check` & `tools.search_consoles` & `inventory`
3. Validate & onboard:
   ```bash
   make check
   make onboard SITE=<domain>          # dry-run plan
   make onboard SITE=<domain> APPLY=1  # apply & verify in-sync
   make umami-snippet SITE=<domain>    # snippet to add to product web/ via PR
   ```
4. Verify live site & DNS:
   ```bash
   make site-check SITE=<domain>
   make search-check SITE=<domain>
   make email-dns-check SITE=<domain>
   make inventory-check SITE=<domain>
   ```
