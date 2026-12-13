# Changelog

All notable changes to BeeKeeper are documented in this file.

## [0.1.0] - 2026-12-13

### Added
- Initial portable BeeKeeper skill set:
  - `skills/deliver/SKILL.md`: Composable Planner + Integrator Mode (`--auto`, `to-spec` | `to-tickets` | `to-result`, `--swarm` | `--serial`) and mandatory 5-point final report template.
  - `skills/project-bootstrap/SKILL.md`: Standard 3-tier repo bootstrap with automatic Matt Pocock base-skill detection and opt-in install prompt.
- Generic delivery workflow templates (`templates/delivery-workflow.web.md`, `templates/delivery-workflow.software.md`).
- Cross-platform installers (`scripts/install.ps1`, `scripts/install.sh`) and deterministic verification gate (`scripts/verify.ps1`).
- Repository governance and development guide in `AGENTS.md`.
