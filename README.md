# afeef/skills

Personal Agile software engineering and product delivery skills for Claude Code, Codex, and Antigravity (`agy`).

Versioned here and symlinked into `~/.agents/skills/`, `~/.claude/skills/`, and `~/.gemini/config/skills/` across your development machines and servers.

---

## 1. What These Skills Are

This repository codifies a repeatable, end-to-end Agile delivery methodology that works on **both brand-new (Greenfield) projects and existing (Brownfield) repositories**:

```text
  [1] charter   ──►  [2] blueprint   ──►  (Meta → Parallel Lanes) ──►  [3] integrate  ──►  [4] launch
  Repo rails &       Clickable web/        Isolated worktrees in        Wire <M>-INT:       Prod CI/CD, NFRs,
  constitution       mockup -> PNGs ->     dependency waves             env vars, live      observability, SEO,
  (once/retrofit)    screenshot issues     (mock-first, fast PRs)       3rd-party, hosting  marketing-stack
```

| Skill | Cadence | Purpose |
| --- | --- | --- |
| **[`charter`](charter/SKILL.md)** | Once per repo, or brownfield retrofit | Produces `docs/charter.md` and establishes repo governance (`docs/ground-rules.md`, `CLAUDE.md`, `docs/memory/MEMORY.md`), the **Confirmed vs. Open** `docs/stack.md` gate, owner choice of per-issue workflow (Superpowers / SpecKit / other), gateway-fronted worktree-isolated Docker Compose (Caddy/Kong, Cloudflare-ready), `Makefile` + `gitleaks`, protected `main`, and 2-tier CI (fast PR + nightly full) on your self-hosted CI runner. |
| **[`blueprint`](blueprint/SKILL.md)** | Every milestone / epic | Builds `DESIGN.md` (from `getdesign.md`) and a **clickable E2E mockup in real `web/`** (`shadcn/ui` + fixtures, zero backend) → waits for owner approval → captures Playwright screenshots (`docs/mockups/*.png`) → decomposes into screenshot-backed `docs/backlog/items/<ID>.md` + one `<M>-INT` issue per milestone synced to GitHub Issues & Milestones. |
| **[`integrate`](integrate/SKILL.md)** | End of every milestone (`<M>-INT`) | Wires all deferred env vars, real 3rd-party services, and production hosting — maximizing **Cloudflare + Vercel** (Workers/R2/D1/Queues) and consolidating always-on stateful backends on **one Dokploy VPS** behind Cloudflare Tunnel (`mem_limit` + nightly R2 DB backups). Keeps PR CI 100% mock-based and secrets out of git. |
| **[`launch`](launch/SKILL.md)** | Every launch / major release | Verifies production CI/CD + nightly suite + HTTPS + `/healthz`/`/readyz` + Sentry, onboards the domain into **`afeef/marketing-stack`** (`src/sites/<domain>.yaml` → Umami, Uptime Kuma, Twenty CRM, Listmonk, Shlink, OpenSEO, weekly Discord digest), and runs the full Day-1 SEO/AEO & email-DNS audit harness. |

### Core Principles Across All 4 Skills
- **Mock-first feature velocity**: Feature lanes run 100% locally in Docker Compose against deterministic mocks (Mailpit, SeaweedFS, mock connectors) with zero real 3rd-party credentials in PR CI. Real integrations happen once per milestone in `<M>-INT`.
- **Mockup before backend**: No milestone backend code is written until the clickable `web/` mockup is approved and screenshotted into backlog issues.
- **Owner-controlled gates**: Agents never unilaterally pick tools/libraries, spend money, push to `main`, go live, or auto-send email campaigns.
- **Brownfield-safe**: On existing repos, skills audit first (`present` / `drifted` / `missing`), preserve working code/DBs, retrofit via PR, and only mock new/unbuilt screens.

---

## 2. How to Use Them (For Humans)

### Starting a New Project (Greenfield)
1. **Charter**: Open a session in the new repo with your brief, SRS, or reference screenshots:
   > *"Run `charter` on this repo using this brief. Confirm our per-issue workflow (and any stack overrides or project-specific tools) before opening PR #1."*
2. **Blueprint (M1)**: After the charter PR merges:
   > *"Run `blueprint` for Milestone 1. Build the clickable `web/` mockup first and stop for my approval before taking screenshots or creating backlog issues."*
3. **Feature Delivery (Meta Session → Parallel Lanes)**: Keep a dedicated **meta session** orchestrating unblocked GitHub issues in parallel isolated worktree lanes (in dependency waves), each executing the workflow you chose in `charter` (e.g., Superpowers starting from `brainstorming` through its full flow, or SpecKit). The meta session answers lane questions, merges green PRs, and enforces post-merge worktree + Docker cleanup.
4. **Integrate (`M1-INT`)**: Once all M1 feature issues are merged:
   > *"Run `integrate` on `M1-INT`. Confirm hosting and 3rd-party choices with me before provisioning or going live."*
5. **Launch**: Right after production deployment:
   > *"Run `launch` for `<domain>`. Onboard it into `afeef/marketing-stack` and run the full Day-1 SEO/AEO and email-DNS audit."*

### Retrofitting an Existing Project (Brownfield)
> *"Run `charter` in brownfield mode on this repo — produce a read-only Gap Audit and `docs/stack.md` first without modifying working code or pushing to `main`."*

When starting a new milestone (e.g., M2) on an existing live project:
> *"Run `blueprint` for Milestone 2 only — leave existing live screens untouched."*

### Installing / Syncing on a Machine

**Quick install (auto-detects Claude Code, Antigravity, Codex, Cursor, OpenCode + `~/.agents/skills`):**
```bash
curl -fsSL https://raw.githubusercontent.com/afeef/skills/main/install.sh | bash
```

**Or from a local clone:**
```bash
git clone https://github.com/afeef/skills.git ~/Workspace/skills
cd ~/Workspace/skills
./install.sh                              # Auto-detect installed agents & symlink
./install.sh --agent claude,antigravity   # Target specific agent(s)
./install.sh --agent all --copy           # Copy instead of symlink
./install.sh --dry-run                    # Preview without changing anything
./install.sh --uninstall                  # Cleanly remove installed skills
```

**Updating:**
Because `./install.sh` symlinks by default, pulling updates immediately refreshes every linked agent:
```bash
git -C ~/Workspace/skills pull
```

---

## 3. How to Use Them (For Agents)

1. **Load on trigger**: When the user task matches a skill's `description`, read `<skill>/SKILL.md` in full before taking any action.
2. **Lazy-load `references/`**: Read files under `<skill>/references/` only at the step that references them to preserve context budget.
3. **Always run Step 0 (Mode Detection / Preconditions)** before editing any file:
   - Never overwrite live brownfield code, delete working `docker-compose.yml`, or re-mock already-live production screens.
4. **Respect every STOP gate**:
   - `charter`: Stop for owner confirmation of `docs/stack.md` **Open** items and per-issue workflow choice.
   - `blueprint`: Stop for owner visual sign-off on the clickable `web/` mockup before capturing Playwright screenshots or creating backlog issues.
   - `integrate`: Stop for owner approval before spending money, provisioning infra, or cutting over DNS.
   - `launch`: Never create or send email campaigns; never create standalone GA4/Matomo/UptimeRobot accounts when `afeef/marketing-stack` exists.
5. **Handoff cleanly**: Each skill ends by updating `docs/memory/MEMORY.md` and naming the next lifecycle skill (`charter` → `blueprint` → per-issue workflow → `integrate` → `launch`).

---

## 4. How to Keep Improving These Skills

### For Humans (Feedback Loop)
1. **Save real slip-ups**: Whenever an agent skips a gate, invents an excuse, or makes a mistake on a real project, copy the exact excuse/behavior.
2. **Run a post-milestone retro** in `~/Workspace/skills`:
   > *"Use `superpowers:writing-skills` to review our last milestone in `~/Workspace/<project>` against `<skill-name>`. Write a RED pressure test reproducing the slip-up we saw, update the skill minimally, verify GREEN, and commit."*
3. **Install / update where needed**: Merge via PR into `afeef/skills`; install or update explicitly on whichever machine you choose using `./install.sh` (or `git -C ~/Workspace/skills pull`).

### For Agents (Mandatory `superpowers:writing-skills` TDD Protocol)
Never edit a skill blindly — follow **RED → GREEN → REFACTOR** for every change:

1. **RED (Watch it fail first)**:
   - Run a fresh subagent against a realistic pressure scenario (combining urgency, authority, or sunk-cost pressure) **without** the proposed edit.
   - Document the exact violation and verbatim rationalization. If the baseline already passes, **stop — do not bloat the skill**.
2. **GREEN (Minimal targeted edit)**:
   - Match the guidance form to the failure type:
     - *Discipline skip under pressure* → explicit gate + entry in the **Rationalization Table**.
     - *Wrong output shape* → positive **Output Contract** (state exact required artifacts/sections, not "don't X" lists).
     - *Omitted field* → required slot in the template under `references/`.
   - Keep frontmatter `description` starting with `"Use when..."` with **trigger conditions only** — never summarize the workflow in `description` (agents will follow the summary and skip reading `SKILL.md`).
   - Keep every `SKILL.md` well under **20,000 bytes** (`wc -c */SKILL.md`); move bulky templates/checklists into `references/`.
   - Re-run the exact same scenario in a fresh subagent **with** the updated skill and verify full compliance.
3. **REFACTOR (Close loopholes & deploy)**:
   - If the GREEN test reveals a new rationalization or edge case, tighten the rule and re-test.
   - Commit with a clear message (`feat(<skill>): ...` or `fix(<skill>): ...`), open a PR into `afeef/skills`, and let each machine opt in via `./install.sh` (or `git -C ~/Workspace/skills pull`).
