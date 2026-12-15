---
name: project-bootstrap
description: >-
  Initializes the BeeKeeper autonomous AI delivery workflow in any new or
  existing repository: checks required Matt Pocock base skills (with opt-in
  install if missing), verifies Git and tracker auth (GitHub, GitLab, or local),
  optionally creates a remote repo, sets up the 3-tier branch model
  (feat/* -> development -> main), configures the ready-for-agent label, writes
  docs/agents/{issue-tracker.md, domain.md, delivery-workflow.md} tailored to
  the project profile (Web, Software/Backend, or Game), and wires AGENTS.md.
  Use when the user invokes `project-bootstrap`, `/project-bootstrap`, or wants
  to prepare a project folder for `deliver` and native Swarm execution.
---

# Project Bootstrap (BeeKeeper Delivery Setup)

Sets up a clean, repeatable, zero-bloat delivery foundation in any workspace so `deliver`, `/implement`, `/code-review`, and Swarm execution work out of the box from minute one.

## Process

### 1. Inspect the Workspace First (Read-Only)

Gather facts before asking anything:
- Check whether `.git` exists, current branch, working tree cleanliness, and existing remotes (`git status`, `git branch -a`, `git remote -v`).
- Detect project type hints (`package.json`, Next.js/Playwright/Vite, Python/Rust/Go, Godot/Unreal/Unity).
- Check existing `AGENTS.md`, `docs/agents/*`, `GLOSSARY.md`, `docs/adr/*`.
- Check the global Antigravity skills directory (`~/.gemini/config/skills/` on macOS/Linux, `%USERPROFILE%\.gemini\config\skills\` on Windows) for the 9 required Matt Pocock base skills used by `deliver`: `grilling`, `grill-with-docs`, `domain-modeling`, `to-spec`, `to-tickets`, `implement`, `tdd`, `code-review`, `setup-matt-pocock-skills`. Record any missing skills.
- Check CLI availability and auth status without ever asking for passwords or tokens:
  - `gh auth status` (GitHub)
  - `glab auth status` (GitLab)
- **Security rule:** Never ask the user to paste passwords, PATs, or secrets into chat. If a chosen CLI is not authenticated, show the official login command (`gh auth login` / `glab auth login`) and pause until authenticated.

### 2. Ask One Compact Setup Round (`ask_question`)

Ask **only** what could not be determined safely from Step 1 (recommended option first):
0. **Missing Matt Pocock base skills (ONLY if one or more of the 9 base skills are missing from the global skills directory):**
   - *Install missing Matt Pocock base skills now (Recommended)* — automatically fetch/install the missing base skills from the official upstream source (e.g. `npx skills add mattpocock/skills`) into the global skills directory and verify them; if upstream requires access/auth or is unreachable, clearly report the exact missing skills and manual install command instead of faking success.
   - *Skip base-skill installation for now* — only bootstrap this repository.
1. **Project profile** (for test & QA gates in `delivery-workflow.md`):
   - *Web-App / Website* (0-token lint/typecheck/build + parallel Playwright + `axe-core` + 2-stage Visual/UX QA on UI diffs + Lighthouse if applicable)
   - *Software / Backend / CLI* (0-token format/lint/typecheck + targeted unit/integration tests + anti-test-cheating)
   - *Game / Interactive Editor* (build/smoke checks + deterministic logic tests + visual/playtest verification)
2. **Git host & Issue tracker:**
   - *GitHub (`gh` CLI)* — native Sub-Issues & `blocked_by` edges (Recommended when `gh` is available)
   - *GitLab (`glab` CLI)* — GitLab Issues & labels
   - *Local only* — file-based tickets under `.scratch/` (no remote tracker required)
3. **Remote creation (ONLY if no remote exists and GitHub/GitLab was chosen):**
   - *Create new private repo (Recommended)* vs. *Create public repo* vs. *Skip remote for now*
4. **Branch model:**
   - *3-tier (`feat/*`/`fix/*` + worktrees → `development` → `main`) (Recommended)* vs. *2-tier (`feat/*` → `main`)*

### 3. Apply the Setup Safely

Never reset, overwrite, or discard uncommitted user files.

0. **Base Skills (ONLY if missing skills were detected and approved in Step 2):**
   - Install the missing Matt Pocock base skills from the official upstream source into the global skills directory without overwriting customized BeeKeeper skills (`deliver`, `project-bootstrap`).
   - Verify each required `SKILL.md` is readable; if any skill cannot be installed automatically (e.g. gated upstream or offline environment), report the exact missing list and official install instructions clearly in the final summary.
1. **Git & Branches:**
   - If `.git` is missing, initialize with default branch `main` (`git init -b main`).
   - If a new remote was approved, create it with the chosen visibility (`gh repo create ... --private` or `--public`).
   - For the 3-tier model: ensure a clean `development` branch exists (never force-push or push to `main` without explicit user approval).
2. **Tracker Setup:**
   - For GitHub: ensure label `ready-for-agent` exists (`gh label create ready-for-agent --color 0E8A16 --description "Spec or ticket ready for autonomous execution" --force`).
   - Write `docs/agents/issue-tracker.md` documenting exact CLI operations for creating specs, sub-issues, `blocked_by` edges, commenting, and closing tickets.
3. **Domain Docs Config:**
   - Write `docs/agents/domain.md` (single-context by default: lazy `GLOSSARY.md` + `docs/adr/` only when hard-to-reverse trade-offs arise).
4. **Delivery Workflow (`docs/agents/delivery-workflow.md`):**
   Write a crisp, project-tailored workflow covering:
   - **Branch hierarchy & `main` protection:** `feat/*`/`fix/*` + parallel `workspace: "share"` worktrees branched from `development` → serial merge queue into `development` after tests & review → merge/push to `main` and live deployment **only** after explicit user approval.
   - **Frontier scheduling & parallelism:** `ready-for-agent` issues are pre-approved (no coordinator ping-pong); default **max 3 parallel workers** (hard ceiling `4`) on file-disjoint frontier tickets; **single active Swarm per repository** (never overlap two Swarms on the same repo); fresh disposable worker per ticket (`kill` after merge); serial coordinator merge queue.
   - **Model policy:** Strong main model for architecture, coding, coordination, and code review (switch workers in-place on quota limits instead of restarting); lighter/Flash models only for read-only search or visual inspection subagents.
   - **0-token gates, single-run full gate & review discipline:** `/implement` + TDD (Red → Green), strict anti-test-cheating (never weaken/skip tests or add lint/TS suppressions), deterministic 0-token gates green *before* starting 2-axis `/code-review` (Standards + Spec). Run **targeted affected tests** during worker TDD, retries, and per-merge checks; run the full unit + build + E2E suite **exactly once** per completed wave (never duplicate the full suite in both a final QA worker and the coordinator).
   - **Worktree & Web/Playwright CPU hygiene:** Exclude `.worktrees` and `.scratch` from `tsconfig.json`, linters, and test runners; on Windows unlink `node_modules` junctions before deleting worktrees. For Web profiles, avoid forcing CPU software WebGL (`--use-angle=swiftshader`) globally across all functional/`axe-core` E2E specs (scope software WebGL strictly to dedicated canvas/WebGL tests), and consolidate multi-page smoke/`axe-core` checks into batched suites rather than duplicating full sweeps per wave.
   - **Profile-specific QA:** Include the 2-stage diff-triggered Visual & UX QA (Playwright capture PNG + 3–6s WebM clips + fresh vision reviewer, max 2 fix rounds; phase-end interactive browser QA + Exploration→Regression) for Web profiles, or equivalent verification for Backend/Game profiles.
   - **Prompt minimalism & local pointers:** Keep launch prompts minimal; persist recurring rules and local tool/workspace pointers in `docs/agents/delivery-workflow.md` rather than repeating them in prompts. No lingering background servers after runs.
5. **Wire `AGENTS.md`:**
   - Append or update an `## Agent skills` section pointing to `docs/agents/issue-tracker.md`, `docs/agents/domain.md`, and `docs/agents/delivery-workflow.md` while preserving all existing instructions in `AGENTS.md`.

### 4. Verify & Report

Verify every created component:
- Confirm all required Matt Pocock base skills + `deliver` are present in the global skills directory (or clearly list any skipped/uninstalled ones).
- Confirm `docs/agents/{issue-tracker.md, domain.md, delivery-workflow.md}` and `AGENTS.md` exist and are consistent.
- Confirm git branches (`main`, `development` if 3-tier) and tracker access (`ready-for-agent` label if remote).
- Report a short summary telling the user they can immediately start planning and delivering with `deliver` (e.g. `deliver`, `deliver to-result`, or `deliver --auto to-result`).

## Non-Goals (Anti-Bloat)

- Do **not** scaffold application frameworks, cloud infrastructure, or CI/CD pipelines here (keep bootstrap stack-agnostic and timeless).
- Do **not** re-implement Antigravity's native Swarm orchestrator as a Markdown skill; rely on the host platform's native orchestrator guided by `docs/agents/delivery-workflow.md`.
- Do **not** push to `main` or deploy live automatically.
