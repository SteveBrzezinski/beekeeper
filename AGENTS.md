# BeeKeeper — Agent Development Guidelines

## Purpose

**BeeKeeper** is a lean, open-source-ready workflow & skill repository for autonomous AI delivery. It currently targets **Antigravity (Gemini-first)** and layers composable orchestration (`deliver`) and zero-bloat repository setup (`project-bootstrap`) cleanly on top of the **Matt Pocock engineering base skills** (`grilling`, `grill-with-docs`, `domain-modeling`, `to-spec`, `to-tickets`, `implement`, `tdd`, `code-review`, `setup-matt-pocock-skills`).

## Repository Layout

- `skills/deliver/SKILL.md` — Composable planning-to-delivery skill (Planner Mode + Integrator Mode for native Swarm & Serial execution + mandatory 5-point final report).
- `skills/project-bootstrap/SKILL.md` — Per-repo setup skill (checks & optionally installs missing Matt Pocock base skills, configures 3-tier Git branches, tracker, `docs/agents/*`, and `AGENTS.md`).
- `templates/` — Stack-agnostic starter templates (`delivery-workflow.web.md`, `delivery-workflow.software.md`).
- `scripts/install.ps1` & `scripts/install.sh` — Cross-platform installer into `~/.gemini/config/skills/` with Matt Pocock base-skill detection.
- `scripts/verify.ps1` — Deterministic 0-token verification gate (frontmatter, open-source hygiene/leak scan, PowerShell syntax, installer dry-run).
- `.github/workflows/verify.yml` & `.github/pull_request_template.md` — Automated CI checks (`verify-windows`, `verify-unix`) and PR checklist.
- `docs/agents/` — Self-bootstrapped BeeKeeper agent config (`issue-tracker.md`, `domain.md`, `delivery-workflow.md`) so `deliver` can be used directly on this repository.

## GitHub Workflow & Branching Rules

This repository follows a **lean 3-tier GitHub workflow** (`feat/*` / `fix/*` / `docs/*` / `chore/*` → `development` → `main`):

1. **Branch roles & protection:**
   - `main` *(default branch on GitHub)* — Always stable and release-ready so `git clone` anywhere yields verified skills. Protected: no direct commits, no force-push, no deletion; updates enter **only via Pull Request** with passing CI (`verify-windows`, `verify-unix`).
   - `development` — Integration branch. All routine work branches off `development` and is verified here (including local `scripts/install.ps1` smoke checks) before release. Protected against deletion and force-push.
   - `feat/*`, `fix/*`, `docs/*`, `chore/*` — Short-lived working branches created from `development` and deleted immediately after merging into `development`.
   - *Emergency hotfix exception:* For critical bugs on `main`, open a targeted `fix/*` PR directly to `main` and immediately back-merge `main` into `development`.
2. **Pull Requests, Releases & Approval Gates:**
   - Routine work merges into `development` (directly or via PR) only after `scripts/verify.ps1` exits `0`.
   - **Explicit user approval is mandatory** before merging `development -> main`, tagging releases (`vX.Y.Z`), publishing GitHub Releases, pushing unapproved changes to remote, or changing repository visibility.
   - Every `development -> main` release goes through a GitHub PR with green CI, updates `CHANGELOG.md` from `[Unreleased]` to `[X.Y.Z]`, and receives a matching Semantic Versioning tag (`vX.Y.Z`) + GitHub Release.
3. **Commits & Issues:**
   - Use **Conventional Commits** (`feat:`, `fix:`, `docs:`, `chore:`, `refactor:`).
   - Larger changes and ideas may be tracked via GitHub Issues; apply label `ready-for-agent` only when an issue is approved for autonomous execution.

## Strict Engineering & Open-Source Rules

1. **No third-party skill copies:** Never copy or commit Matt Pocock's upstream skill files into `skills/`. Keep BeeKeeper legally clean and maintainable: detect missing base skills and offer opt-in installation from their official upstream source.
2. **Public-ready hygiene from day one:** Never commit hardcoded OS user home directories, client/company names, personal rules, tokens, or credentials. Keep every skill and template 100% portable across Windows, macOS, and Linux. Optional local blocklist regexes belong only in gitignored `.verify-local-patterns.txt`.
3. **Anti-bloat / No DIY orchestrator:** Do **not** rebuild Antigravity's native Swarm/Board/Worktree runtime inside BeeKeeper. Rely on the host platform's native orchestration primitives; if multi-platform support (e.g. Claude Code, Codex) is ever added later, add lightweight platform adapter sections inside `deliver/SKILL.md` only when concretely needed.
4. **Mandatory verification before every commit:** Run `powershell -ExecutionPolicy Bypass -File scripts/verify.ps1` and ensure it exits `0` with zero findings. Keep `CHANGELOG.md` and `README.md` in sync whenever skill flags, templates, or install behavior change.
5. **Local sync:** Installing updated skills into the local Antigravity config is an explicit step (`scripts/install.ps1`); editing files in this repo does not silently mutate `~/.gemini/config/skills/` until installed.

## Agent skills

### Issue tracker

GitHub Issues (`SteveBrzezinski/beekeeper`) via `gh` CLI with native sub-issues, `blocked_by` dependencies, and `ready-for-agent` label. See `docs/agents/issue-tracker.md`.

### Domain docs

Single-context (`GLOSSARY.md` and `docs/adr/` created lazily on demand). See `docs/agents/domain.md`.

### Delivery workflow

BeeKeeper 3-tier delivery workflow (Software/CLI & Skills profile using `scripts/verify.ps1` as mandatory 0-token gate). See `docs/agents/delivery-workflow.md`.
