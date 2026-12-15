# Delivery Workflow (BeeKeeper Repository)

Binding execution rules for autonomous ticket delivery (`deliver`, `/implement`, Swarm) when developing BeeKeeper itself.

## 1. 3-Tier Branch Hierarchy & `main` Protection

1. **Working branches (`feat/*`, `fix/*`, `docs/*`, `chore/*` + isolated `workspace: "share"` worktrees):**
   - Always branch off `development`, never directly off `main`.
   - Implementation, deterministic 0-token gates, and 2-axis `/code-review` run isolated here.
2. **Integration branch (`development`):**
   - Receives verified worker branches one by one via the coordinator's serial merge queue.
   - Hosts central wave verification (`scripts/verify.ps1`, installer dry-run, and GitHub Actions `verify-windows` + `verify-unix`).
   - Protected against deletion and force-push.
3. **Production branch (`main`):**
   - Always stable and release-ready. Protected via GitHub Ruleset (PR-only, no force-push, no deletion, `verify-windows` & `verify-unix` required).
   - Opening/merging a release PR (`development -> main`), tagging (`vX.Y.Z`), or publishing GitHub Releases happens **only after explicit user approval**.

## 2. Frontier Scheduling, Parallelism & Merge Queue

- Identify open unblocked `ready-for-agent` Sub-Issues from the GitHub tracker frontier (`issue_dependencies_summary.blocked_by == 0`).
- Issues labeled `ready-for-agent` are pre-approved for autonomous execution.
- **Single active Swarm per repository:** Never run two Integrator Swarms concurrently against the same repository/branch.
- Run **up to 3 parallel workers** by default (hard ceiling **4**) only on file-disjoint frontier tickets; use disposable workers (1 ticket per fresh worker, `kill` after merge).
- Merge finished worker branches **serially** into `development`, rebasing cleanly on conflicts and re-running `scripts/verify.ps1` once per merge without duplicating identical final verification passes.

## 3. Model Policy

- **Architecture, skill/script authoring, coordination, code review:** Always use the strongest coding model.
- **Light/Flash models:** Only for read-only search or read-only inspection subagents.

## 4. 0-Token Gates, Review & Open-Source Hygiene

- **Mandatory 0-token gate before `/code-review` and before every commit:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\verify.ps1
  ```
  Must exit `0` with zero findings (valid YAML frontmatter, zero leak/secret matches, clean PowerShell AST parse, passing `install.ps1 -DryRun`).
- **Cross-platform script discipline:** Keep `scripts/install.sh` LF-only (`.gitattributes`) with executable bit (`100755`); changes to shell installers must stay clean for `verify-unix` (`bash -n` + `./scripts/install.sh --dry-run`).
- **2-Axis `/code-review` (Standards + Spec):** Run only after 0-token gates pass. Standards axis checks strict compliance with `AGENTS.md`.
- **Anti-test-cheating & hygiene:**
  - Never weaken or disable checks in `scripts/verify.ps1` or `.github/workflows/verify.yml` to make a change pass.
  - Never copy or commit third-party Matt Pocock upstream skills into `skills/`.
  - Never commit hardcoded OS user paths, client/company names, tokens, or secrets (optional local patterns go only into gitignored `.verify-local-patterns.txt`).
  - Keep `CHANGELOG.md` (`[Unreleased]`) and `README.md` in sync whenever skill flags, templates, or install behavior change.

## 5. Local Sync & Run Hygiene

- **Explicit local install:** Developing on branches in this repository must never silently mutate `~/.gemini/config/skills/`; updating local installed skills is an explicit user step (`.\scripts\install.ps1`).
- Leave zero lingering background processes after runs and conclude every Integrator run with the mandatory 5-point summary format from `deliver`.
