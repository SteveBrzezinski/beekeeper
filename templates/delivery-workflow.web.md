# Delivery Workflow (Web Profile Template)

Binding execution rules for autonomous ticket delivery (`deliver`, `/implement`, Swarm) in this repository.

## 1. 3-Tier Branch Hierarchy & `main` Protection

1. **Working branches (`feat/*`, `fix/*` + isolated `workspace: "share"` worktrees):**
   - Always branch off `development`, never directly off `main`.
   - Implementation, 0-token gates, affected tests, 2-axis `/code-review`, and Stage-1 Visual QA run isolated here.
2. **Integration branch (`development`):**
   - Receives verified worker branches one by one via the coordinator's serial merge queue.
   - Hosts central wave gates (lint, typecheck, production build, full parallel Playwright suite, `axe-core`, Lighthouse >= 95, Stage-2 interactive Browser QA).
3. **Production branch (`main`):**
   - Merging `development -> main`, pushing to `origin/main`, or deploying live happens **only after explicit user approval**.
   - Never reset, stage, commit, or switch a dirty local `main` checkout.

## 2. Frontier Scheduling, Parallelism & Merge Queue

- Identify open unblocked `ready-for-agent` Sub-Issues from the tracker frontier (`blocked_by == 0`).
- Issues labeled `ready-for-agent` are pre-approved for autonomous execution.
- **Single active Swarm per repository:** Never run two Integrator Swarms concurrently against the same repository/branch.
- Run **up to 3 parallel workers** by default (hard ceiling **4**) only on truly file-disjoint frontier tickets to avoid quota exhaustion and local CPU/RAM thrashing during concurrent builds/tests; use disposable workers (1 ticket per fresh worker, `kill` after merge).
- Merge finished worker branches **serially** into `development`, rebasing cleanly on conflicts and running **targeted** verification per intermediate merge before dispatching newly unblocked tickets.

## 3. Model Policy

- **Architecture, coding, coordination, code review:** Always use the strongest coding model (never weak models for production code).
- **Light/Flash models:** Only for read-only search or read-only visual inspection subagents.

## 4. 0-Token Gates, Testing, Resource Hygiene & 2-Stage Visual/UX QA

- **Worker loop:** Strict `/implement` + TDD (Red → Green). Run typecheck and **only the affected** unit/E2E test files during iteration and debugging (`vitest run <file>`, `playwright test <spec> -g "..."`) — never re-run the entire repository suite on every edit or retry.
- **0-token gates mandatory before AI review:** formatter, lint, typecheck, high-severity audit, and affected tests must pass before launching 2-axis `/code-review` (Standards + Spec).
- **Anti-test-cheating:** Never delete/weaken assertions or bypass checks with `test.skip`, `.only`, `eslint-disable`, or `@ts-ignore`.
- **Single-run full wave gate (zero duplicate runs):** Run targeted affected tests per intermediate merge, and run the **full** unit suite + production build + full Playwright/`axe-core` + Lighthouse >= 95 **exactly once** per completed wave. Do not run the full E2E suite twice back-to-back (once inside a final QA ticket worker and again immediately in the coordinator): either have the final ticket test only its new/changed specs and run the single full suite once centrally after merge, or skip repeating an identical full E2E pass if nothing merged afterward.
- **Build, worktree & Playwright CPU hygiene:**
  - Exclude `.worktrees` and `.scratch` in `tsconfig.json`, linter ignores, and test discovery so main-repo checks never scan active worktrees repeatedly.
  - On Windows worktrees using junctioned `node_modules`, unlink the junction (`cmd /c rmdir "<wt>\node_modules"`) before deleting the worktree directory.
  - Avoid forcing CPU software WebGL (`--use-angle=swiftshader`) globally across all functional and `axe-core` Playwright specs; scope software WebGL strictly to dedicated WebGL/canvas specs and keep functional/accessibility specs lightweight (e.g. hardware rendering or `reducedMotion: "reduce"`).
  - Keep E2E runtime bounded by consolidating multi-page route and `axe-core` checks into shared batched suites rather than duplicating full sweeps per feature wave.
- **Diff-triggered 2-stage Visual & UX QA (UI diffs only):**
  - *Stage 1 (per UI ticket):* Capture deterministic screenshots (`360`/`768`/`1440`/`1920`) and `3–6s` `.webm` clips (never `.gif`) for animated/interactive elements, reviewed by a fresh Vision/UX reviewer (max 2 fix rounds).
  - *Stage 2 (once per UI wave):* Interactive browser walkthrough + network/console verification.
  - *Exploration → Regression:* Every genuine bug found in Visual/Browser QA becomes a permanent deterministic Playwright regression test.

## 5. Hygiene & Prompt Minimalism

- Close all temporary background servers before finishing a run; include the local preview command in the final 5-point report.
- Persist recurring workflow rules and local tool pointers in this file instead of repeating them in launch prompts.
