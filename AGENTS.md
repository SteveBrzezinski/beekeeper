# BeeKeeper — Agent Development Guidelines

## Purpose

**BeeKeeper** is a lean, open-source-ready workflow & skill repository for autonomous AI delivery. It currently targets **Antigravity (Gemini-first)** and layers composable orchestration (`deliver`) and zero-bloat repository setup (`project-bootstrap`) cleanly on top of the **Matt Pocock engineering base skills** (`grilling`, `grill-with-docs`, `domain-modeling`, `to-spec`, `to-tickets`, `implement`, `tdd`, `code-review`, `setup-matt-pocock-skills`).

## Repository Layout

- `skills/deliver/SKILL.md` — Composable planning-to-delivery skill (Planner Mode + Integrator Mode for native Swarm & Serial execution + mandatory 5-point final report).
- `skills/project-bootstrap/SKILL.md` — Per-repo setup skill (checks & optionally installs missing Matt Pocock base skills, configures 3-tier Git branches, tracker, `docs/agents/*`, and `AGENTS.md`).
- `templates/` — Stack-agnostic starter templates (`delivery-workflow.web.md`, `delivery-workflow.software.md`).
- `scripts/install.ps1` & `scripts/install.sh` — Cross-platform installer into `~/.gemini/config/skills/` with Matt Pocock base-skill detection.
- `scripts/verify.ps1` — Deterministic 0-token verification gate (frontmatter, open-source hygiene/leak scan, PowerShell syntax, installer dry-run).

## Strict Engineering & Open-Source Rules

1. **No third-party skill copies:** Never copy or commit Matt Pocock's upstream skill files into `skills/`. Keep BeeKeeper legally clean and maintainable: detect missing base skills and offer opt-in installation from their official upstream source.
2. **Public-ready hygiene from day one:** Never commit hardcoded OS user home directories, client/company names, personal rules, tokens, or credentials. Keep every skill and template 100% portable across Windows, macOS, and Linux.
3. **Anti-bloat / No DIY orchestrator:** Do **not** rebuild Antigravity's native Swarm/Board/Worktree runtime inside BeeKeeper. Rely on the host platform's native orchestration primitives; if multi-platform support (e.g. Claude Code, Codex) is ever added later, add lightweight platform adapter sections inside `deliver/SKILL.md` only when concretely needed.
4. **3-Tier Branch Model:**
   - Develop changes on `feat/*` / `fix/*` branched from `development`.
   - Integrate and verify on `development`.
   - Merge `development -> main`, tag releases (`vX.Y.Z`), push to remote, or change repository visibility (`private` -> `public`) **only after explicit user approval**.
5. **Mandatory verification before every commit:** Run `powershell -ExecutionPolicy Bypass -File scripts/verify.ps1` and ensure it exits `0` with zero findings. Keep `CHANGELOG.md` and `README.md` in sync whenever skill flags, templates, or install behavior change.
6. **Local sync:** Installing updated skills into the local Antigravity config is an explicit step (`scripts/install.ps1`); editing files in this repo does not silently mutate `~/.gemini/config/skills/` until installed.
