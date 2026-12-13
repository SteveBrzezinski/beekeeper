# Changelog

All notable changes to BeeKeeper are documented in this file.

## [Unreleased]

### Added
- GitHub Actions CI verification workflow (`.github/workflows/verify.yml`) running `verify-windows` (`scripts/verify.ps1`) and `verify-unix` (`scripts/install.sh` syntax, execute permission, and `--dry-run`).
- Pull request checklist template (`.github/pull_request_template.md`) and `.gitattributes` enforcing LF endings for shell scripts.
- Explicit GitHub workflow, branching, PR, CI, and release governance rules in `AGENTS.md`.
- Self-bootstrapped BeeKeeper agent configuration in `docs/agents/{issue-tracker.md, domain.md, delivery-workflow.md}` and `## Agent skills` wiring in `AGENTS.md` for dogfooding `deliver` directly on this repository.

### Changed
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
