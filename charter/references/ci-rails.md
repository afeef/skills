# Smart 2-Tier CI/CD & Makefile Rails

## 2-Tier CI on `[self-hosted, linux, x64]`
- **Per-PR (`.github/workflows/ci.yml`) — target <5-10 min:**
  - `concurrency: { group: ci-${{ github.ref }}, cancel-in-progress: true }`.
  - Fast `gitleaks` secret scan first.
  - Affected-path filtering (`dorny/paths-filter` or `git diff`) so backend-only PRs skip web build/Playwright and web-only PRs skip Python/DB suites.
  - Run lint, format check, typecheck, import-linter, fast unit tests, and affected E2E only.
  - Omit cloud `cache: npm` / `cache: pip` uploads on persistent self-hosted runners (local caches stay warm).
  - Always clean up ephemeral Docker stacks (`if: always()`). Zero real 3rd-party secrets.
- **Nightly (`.github/workflows/nightly.yml`) — `schedule` + `workflow_dispatch`:**
  - Full backend + frontend + complete Playwright E2E suite.
  - Full production Docker image build verification.
  - Dependency/security audit checks.

## Standard `Makefile` Targets
`make up`, `down`, `reset`, `urls`, `logs`, `secrets`, `check` (supports `AFFECTED=1`), `format`, `hooks` (`pre-push` blocking `main` + `pre-commit` gitleaks), `backlog-sync [APPLY=1]`.
