# Changelog

All notable changes to BeeKeeper are documented in this file.

## [Unreleased]

### Added
- GitHub Actions CI verification workflow (`.github/workflows/verify.yml`) running `verify-windows` (`scripts/verify.ps1`) and `verify-unix` (`scripts/install.sh` syntax, execute permission, and `--dry-run`).
- Pull request checklist template (`.github/pull_request_template.md`) and `.gitattributes` enforcing LF endings for shell scripts.
- Explicit GitHub workflow, branching, PR, CI, and release governance rules in `AGENTS.md`.
- Self-bootstrapped BeeKeeper agent configuration in `docs/agents/{issue-tracker.md, domain.md, delivery-workflow.md}` and `## Agent skills` wiring in `AGENTS.md` for dogfooding `deliver` directly on this repository.

### Changed
- Optimized Swarm resource efficiency across `skills/deliver/SKILL.md`, `skills/project-bootstrap/SKILL.md`, `templates/delivery-workflow.{web,software}.md`, and `docs/agents/delivery-workflow.md`:
  - Lowered default Swarm concurrency from 10 to **3 parallel workers** (hard ceiling 4) and added a strict **single active Swarm per repository** guard to prevent quota spikes, CPU contention, and overlapping builds.
  - Added the **Single-Run Full Gate** rule (targeted affected unit/E2E tests in workers, retries, and intermediate merges; exactly one central full suite + Visual QA pass per wave instead of running full E2E/unit suites twice back-to-back).
  - Documented worktree/tooling hygiene (`.worktrees`/`.scratch` excluded from `tsconfig.json`/linters/test discovery, Windows `node_modules` junction unlink before worktree removal) and Web Playwright CPU hygiene (scoping CPU software WebGL `--use-angle=swiftshader` strictly to dedicated canvas/WebGL specs).
- Generalized `scripts/verify.ps1` leak checks to generic OS user path and credential/token markers with optional gitignored `.verify-local-patterns.txt`.
- Updated `README.md` with clone instructions and the 3-tier GitHub workflow summary.

## [0.1.0] - 2026-12-13

### Added
- Initial portable BeeKeeper skill set:
  - `skills/deliver/SKILL.md`: Composable Planner + Integrator Mode (`--auto`, `to-spec` | `to-tickets` | `to-result`, `--swarm` | `--serial`) and mandatory 5-point final report template.
  - `skills/project-bootstrap/SKILL.md`: Standard 3-tier repo bootstrap with automatic Matt Pocock base-skill detection and opt-in install prompt.
- Generic delivery workflow templates (`templates/delivery-workflow.web.md`, `templates/delivery-workflow.software.md`).
- Cross-platform installers (`scripts/install.ps1`, `scripts/install.sh`) and deterministic verification gate (`scripts/verify.ps1`).
- Repository governance and development guide in `AGENTS.md`.
