# Brownfield Retrofit Audit (Existing Projects)

Run this BEFORE modifying any existing repository:

1. **Inventory existing repo state** (read-only):
   - Check `CLAUDE.md`, `AGENTS.md`, `DESIGN.md`, `Makefile`, `compose*.yml`, `.github/workflows/`, `.gitleaks.toml`, `docs/`, live deploy configs.
   - Check git status, active branches, and whether production is live (never disrupt live deployments or databases).
2. **Produce a Gap Audit Table** for owner review:
   - Mark each rail from the Required Output Contract as `Present`, `Drifted`, or `Missing`.
   - Pre-populate `docs/stack.md` **Confirmed** from dependencies already in production/code; list only unmade or migration decisions under **Open**.
3. **Propose a scoped Retrofit PR (`chore/adopt-methodology`)**:
   - Never overwrite existing working app code or destructive-reset databases.
   - Add only missing governance docs (`docs/ground-rules.md`, `docs/stack.md`, `docs/memory/MEMORY.md`, `docs/backlog/`), `gitleaks`, `pre-push` hook, `Makefile` wrappers around existing scripts, and 2-tier CI optimization.
   - If existing services run without a local reverse-proxy gateway, add an opt-in gateway overlay (`compose.gateway.yaml` or Caddy service) without breaking existing dev commands until verified.
   - For **new/unbuilt milestones or screens only**, require the E2E mockup -> Playwright screenshots -> screenshot-backed issues flow; do NOT retroactively mock already-live screens unless the owner is replatforming them.
