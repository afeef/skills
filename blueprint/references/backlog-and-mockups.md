# Screenshot-Backed Backlog & `<M>-INT` Contract

## Feature Backlog Item (`docs/backlog/items/<ID>.md`)
```markdown
---
id: M1-03
title: Add vehicle form and list view
milestone: M1-core-fleet
status: ready
depends_on: [M1-01, M1-02]
mockups:
  - docs/mockups/m1-vehicles-list.png
  - docs/mockups/m1-vehicles-add-modal.png
---

## Expected Functionality
User-visible behavior matching the approved mockup screenshots.

## Verification Criteria
- [ ] Unit/API test: ...
- [ ] Playwright E2E: ...
- [ ] Visual parity: matches `docs/mockups/m1-vehicles-list.png` and `docs/mockups/m1-vehicles-add-modal.png`.

## Local Mock & Deferred Integrations
- Local dev/CI uses: local SeaweedFS S3 adapter (no real AWS/R2 creds).
- Deferred to `M1-INT`: wire `STORAGE_*` env vars to Cloudflare R2.
```

## Milestone Integration Issue (`docs/backlog/items/<M>-INT.md`)
```markdown
---
id: M1-INT
title: Milestone 1 live integrations, env vars, and hosting
milestone: M1-core-fleet
status: blocked
depends_on: [M1-01, M1-02, M1-03]
---

## Deferred Integrations & Env Vars
- [ ] Object storage: Cloudflare R2 bucket + `STORAGE_*` secrets
- [ ] Transactional email: Resend API key + DNS verification
- [ ] Hosting: Cloudflare / Vercel + consolidated VPS deployment (via `integrate` skill)

## Verification Criteria
- [ ] Full E2E smoke test passes against real integrated environment.
```
