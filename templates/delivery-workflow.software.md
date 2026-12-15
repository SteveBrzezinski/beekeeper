# Delivery Workflow (Software / Backend / CLI Profile Template)

Binding execution rules for autonomous ticket delivery (`deliver`, `/implement`, Swarm) in this repository.

## 1. 3-Tier Branch Hierarchy & `main` Protection

1. **Working branches (`feat/*`, `fix/*` + isolated `workspace: "share"` worktrees):**
   - Always branch off `development`, never directly off `main`.
   - Implementation, 0-token gates, affected unit/integration tests, and 2-axis `/code-review` run isolated here.
2. **Integration branch (`development`):**
   - Receives verified worker branches one by one via the coordinator's serial merge queue.
   - Hosts central wave gates (format, lint, typecheck, build, full test suite, dependency audit).
3. **Production branch (`main`):**
   - Merging `development -> main`, pushing to `origin/main`, or publishing releases happens **only after explicit user approval**.
   - Never reset, stage, commit, or switch a dirty local `main` checkout.

## 2. Frontier Scheduling, Parallelism & Merge Queue

- Identify open unblocked `ready-for-agent` Sub-Issues from the tracker frontier (`blocked_by == 0`).
- Issues labeled `ready-for-agent` are pre-approved for autonomous execution.
- **Single active Swarm per repository:** Never run two Integrator Swarms concurrently against the same repository/branch.
- Run **up to 3 parallel workers** by default (hard ceiling **4**) only on file-disjoint frontier tickets to avoid quota exhaustion and local CPU/RAM contention; use disposable workers (1 ticket per fresh worker, `kill` after merge).
- Merge finished worker branches **serially** into `development`, rebasing cleanly on conflicts and running targeted verification per merge before dispatching newly unblocked tickets.

## 3. Model Policy & Verification Discipline

- Always use the strongest coding model for architecture, coding, coordination, and review (switch workers in-place on quota limits instead of restarting); lighter models only for read-only research.
- Strict `/implement` + TDD (Red → Green). Never weaken assertions, skip tests, or add lint/type suppressions.
- Run all deterministic 0-token gates on affected scope before launching 2-axis `/code-review` (Standards + Spec).
- **Single-run full gate & worktree hygiene:** Run targeted affected tests in workers, retries, and per-merge checks, and run the full test suite **exactly once** per completed wave (never double-run the full suite in both a final QA ticket and the coordinator). Exclude `.worktrees` and `.scratch` from typecheckers, linters, and test discovery; leave zero background processes running.
