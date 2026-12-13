# BeeKeeper

Composable AI delivery skills for **Antigravity (Gemini-first)** — turning ideas into verified, review-gated code via structured specs, tracer-bullet vertical-slice tickets, isolated worktrees, and native Swarm execution.

BeeKeeper builds cleanly on top of the **Matt Pocock engineering base skills** without duplicating or forking them.

## What's Included

| Component | Purpose |
| --- | --- |
| [`skills/deliver/SKILL.md`](skills/deliver/SKILL.md) | One composable skill for the full flow: interactive interview or `--auto`, targeting `to-spec`, `to-tickets`, or `to-result` (`--swarm` default or `--serial`), plus Integrator Mode and a clean 5-point final report format. |
| [`skills/project-bootstrap/SKILL.md`](skills/project-bootstrap/SKILL.md) | One-time setup for any new or existing repo: verifies Matt Pocock base skills (with opt-in install if missing), configures 3-tier branches (`feat/* -> development -> main`), GitHub/GitLab/local tracker, `docs/agents/*`, and `AGENTS.md`. |
| [`templates/`](templates/) | Generic starter templates for Web and Software/Backend delivery workflows (0-token gates, 2-axis code review, 2-stage diff-triggered Visual & UX QA). |
| [`scripts/install.ps1`](scripts/install.ps1) / [`scripts/install.sh`](scripts/install.sh) | Installs BeeKeeper skills into `~/.gemini/config/skills/` and checks for the required Matt Pocock base skills. |

## Quick Start

### 1. Clone & Install BeeKeeper Skills

```bash
git clone https://github.com/SteveBrzezinski/beekeeper.git
cd beekeeper
```

**Windows (PowerShell):**
```powershell
.\scripts\install.ps1
```

**macOS / Linux:**
```bash
./scripts/install.sh
```

> **Prerequisites:** BeeKeeper's `deliver` skill builds on the 9 Matt Pocock base skills (`grilling`, `grill-with-docs`, `domain-modeling`, `to-spec`, `to-tickets`, `implement`, `tdd`, `code-review`, `setup-matt-pocock-skills`). If any are missing, the installer notifies you — pass `-InstallBase` / `--install-base` or run `/project-bootstrap` inside Antigravity to install them from their official upstream source.

### 2. Bootstrap a Repository

Open any project in Antigravity and run:
```text
/project-bootstrap
```

### 3. Deliver Features End-to-End

| Command | Behavior |
| --- | --- |
| `/deliver` | Interactive interview → publish Parent Spec + vertical-slice Sub-Issues |
| `/deliver to-spec` | Interactive interview → publish Parent Spec only |
| `/deliver to-result` | Interactive interview → Spec + Sub-Issues → launch fresh Swarm Integrator |
| `/deliver --auto` | Resolve internally → single-shot decision block for veto (no tracker writes) |
| `/deliver --auto to-tickets` | Resolve internally → publish Spec + Sub-Issues directly |
| `/deliver --auto to-result` | Resolve internally → Spec + Sub-Issues → launch fresh Swarm Integrator |
| `/deliver --auto to-result --serial` | Same, executed sequentially via `/implement` instead of parallel Swarm |

## Development, GitHub Workflow & Verification

BeeKeeper uses a lean 3-tier GitHub workflow (documented in [AGENTS.md](AGENTS.md)):
- Develop on short-lived branches (`feat/*`, `fix/*`, `docs/*`, `chore/*`) created from `development`.
- Integrate and test on `development`.
- Release `development` → `main` via Pull Request with green CI (`.github/workflows/verify.yml`) and Semantic Versioning tags (`vX.Y.Z`).

Before committing changes locally, run the deterministic 0-token verification gate:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify.ps1
```

## License

MIT — see [LICENSE](LICENSE). Third-party Matt Pocock base skills are not bundled in this repository and remain subject to their respective upstream terms.
