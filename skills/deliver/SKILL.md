---
name: deliver
description: >-
  Unified composable planning-to-delivery workflow skill supporting both Planner
  Mode and Integrator Mode (including explicit authorization of Antigravity's
  native `swarm` tool). Combine flags in any order (or natural language):
  interactive (default) vs. `--auto`, target stage `to-spec` | `to-tickets`
  (default) | `to-result`, and execution mode `--swarm` (default for
  `to-result`) | `--serial`. Use whenever the user invokes `deliver`,
  `/deliver`, or asks to run an end-to-end spec/ticket/swarm delivery flow.
---

# Deliver (Composable Planning → Tickets → Execution)

One composable skill covering the full delivery pipeline from idea to verified code. Built on top of the Matt Pocock engineering base skills (`grilling`, `to-spec`, `to-tickets`, `implement`, `tdd`, `code-review`) and Antigravity's native `swarm` and `conversations` primitives.

Flags may be given in **any order** or expressed in natural language.

## Syntax & Defaults

| Axis | Options | Default |
| --- | --- | --- |
| **Planning** | Interactive interview (`ask_question`) vs. `--auto` | Interactive |
| **Target Stage** | `to-spec` \| `to-tickets` \| `to-result` *(or veto-only if `--auto` is used with no stage)* | `to-tickets` *(or veto-only with bare `--auto`)* |
| **Execution (`to-result`)** | `--swarm` (parallel native Swarm in fresh chat) \| `--serial` (sequential `/implement` in fresh chat) | `--swarm` |

Examples:
- `deliver` → interactive interview → publish Parent Spec + Sub-Issues (`to-tickets`) + offer launch
- `deliver to-spec` → interactive interview → publish Parent Spec only
- `deliver to-result` → interactive interview → Spec + Sub-Issues → immediately spawn fresh Integrator Swarm
- `deliver --auto` → resolve internally → 1 compact decision block for single-shot veto (no tracker writes yet)
- `deliver --auto to-tickets` → resolve internally → publish Spec + Sub-Issues directly
- `deliver --auto to-result` → resolve internally → publish Spec + Sub-Issues → immediately spawn fresh Integrator Swarm
- `deliver --auto to-result --serial` → same, but fresh Integrator chat runs tickets sequentially via `/implement`

---

## Planner Mode (Default Entry Point)

### 1. Ground in Facts First (Never Ask Facts)

1. Read `AGENTS.md`, `docs/agents/{issue-tracker.md, delivery-workflow.md, domain.md}`, and any project handoff/decision docs (e.g. `GLOSSARY.md`, `docs/adr/*`).
2. Inspect relevant code, git branches/worktrees, open issues, and active global/project rules (cost/credit caps, branch protection).
3. Verify tracker access (`gh auth status` / `glab auth status` or local fallback). If no tracker or workflow is configured yet, tell the user and recommend `project-bootstrap` first.

### 2. Resolve the Design Tree

- **Interactive (default):** Walk open design decisions with `ask_question` (recommended option first, prefixed `(Recommended)`). Never ask for facts available in the repo; respect previously settled/rejected decisions; stop as soon as all branches are settled.
- **`--auto`:** Resolve every standard technical, UX, scope, and test-seam choice internally using the strongest recommended option.
- **Hard Stop Gates (ALWAYS enforced, even in `--auto to-result`):** Pause and ask via `ask_question` ONLY if an unresolved branch triggers:
  1. **Unapproved paid external costs / credits** beyond active user rules or explicit prompt authorization.
  2. **Destructive or irreversible action** (deleting data/production branches, pushing to `main`, live deployments).
  3. **Security, privacy, legal, or credential boundary** that cannot be safely defaulted.
- **Bare `deliver --auto` (no stage given):** Output **one** compact numbered summary of decisions + test seam + scope boundaries and wait for a single "Go" / override before creating any issues. Stop here.

### 3. Publish Parent Spec (`to-spec`, `to-tickets`, `to-result`)

Read and follow `<spec-template>` in the installed `to-spec` skill (`~/.gemini/config/skills/to-spec/SKILL.md`: `Problem Statement`, `Solution`, extensive numbered `User Stories`, `Implementation Decisions`, `Testing Decisions` preferring the fewest highest existing seams, `Out of Scope`, `Further Notes`):
- Skip the interactive seam check — publish directly with label `ready-for-agent` (creating the label if missing).
- **No specific file paths or code snippets** inside `## Implementation Decisions`.
- If stage is `to-spec`, return the clickable Spec link + compact decision recap and stop here.

### 4. Publish Vertical-Slice Sub-Issues (`to-tickets`, `to-result`)

Read and follow `<vertical-slice-rules>` and `<issue-template>` in the installed `to-tickets` skill (`~/.gemini/config/skills/to-tickets/SKILL.md`):
- Skip the interactive breakdown quiz — publish directly in dependency order (blockers first), sized for one worker context window, keeping parallel frontier slices file-disjoint.
- **No specific file paths or code snippets** inside ticket bodies.
- For **GitHub Issues (`gh`)**:
  - Apply label `ready-for-agent`; include `## Parent` (`Part of #<parent>`), `## What to build`, `## Acceptance criteria`.
  - Wire **native GitHub sub-issue links** (`POST repos/<owner>/<repo>/issues/<parent>/sub_issues` with numeric `.id`) and **native `blocked_by` edges** (`POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by` with numeric `.id`); omit the text `## Blocked by` section.
  - Keep Parent Issue `OPEN` and verify all links via `gh api`.
- For **Local Markdown Tracker (`.scratch/<feature-slug>/`)** when `docs/agents/issue-tracker.md` specifies local files (no GitHub/GitLab remote):
  - Save the Parent Spec at `.scratch/<feature-slug>/spec.md` (`Status: open`, `Label: ready-for-agent`) and write one numbered file per slice under `.scratch/<feature-slug>/issues/<NN>-<slug>.md` using `<local-ticket-template>` (`**Blocked by:**`, `**Status:** ready-for-agent`).
- Persist any newly uncovered durable workflow rules or local tool pointers in `docs/agents/delivery-workflow.md` instead of repeating them in launch prompts.
- If stage is `to-tickets`, return a compact summary (key decisions, clickable Parent + Sub-Issue links, 1-line launch command) and offer to spawn the fresh Integrator chat directly on the user's "Go". Stop here.

### 5. Spawn Fresh Integrator Chat (`to-result` or Explicit User "Go")

1. **Single-Swarm-Per-Repo Guard:** Before spawning, verify via `ConversationService/ListConversations` (`tags: ["integrator"]`) and `git worktree list` that no other Integrator Swarm is actively running against the same repository/branch. Wait or finish/clean up first — never overlap two Swarms on the same repo (avoids CPU contention, Windows build locks, and merge conflicts).
2. Read Antigravity's built-in `conversations` skill (`SKILL.md`).
3. Call `ConversationService/CreateConversation` with:
   - `projectId`: `$ANTIGRAVITY_PROJECT_ID`
   - `title`: `Integrator · <Repo> #<N>` *(or `Integrator · <Repo> <feature-slug>` for local tracker)*
   - `tags`: `["integrator", "parent-<N>"]` *(or `["integrator", "local-<feature-slug>"]`)*
   - `model`: strongest available coding model ID (e.g. current coordinator model or `"gemini-4-neon-high"` when conserving `xhigh` quota — **never** leave the `"flash"` default!)
   - `prompt`: `[{"text": "Read and follow the installed 'deliver' skill (~/.gemini/config/skills/deliver/SKILL.md) under 'Integrator Mode (<Swarm|Serial>)' for Parent Issue #<N> (<owner>/<repo>) [or local spec .scratch/<feature-slug>/spec.md]. All Sub-Issues carry ready-for-agent and are pre-approved — start immediately without asking questions."}]`
4. Return clickable links to the Parent Spec, Sub-Issues, and the newly launched `[Integrator · <Repo> #<N>](conversation://<id>)` chat.

---

## Integrator Mode (Swarm & Serial)

When a fresh Integrator chat is invoked for a Parent Issue `#<N>` (or local feature folder `.scratch/<feature-slug>/`):

### Shared Startup
1. Read `AGENTS.md`, `docs/agents/delivery-workflow.md`, and `docs/agents/issue-tracker.md`.
2. Load the Parent Spec and all open Sub-Issues + blocking edges according to `docs/agents/issue-tracker.md`:
   - **GitHub / GitLab:** Query remote issues and native `blocked_by` dependencies (`gh` / `glab`).
   - **Local Markdown (`.scratch/<feature-slug>/`):** Read `.scratch/<feature-slug>/spec.md` and every `.scratch/<feature-slug>/issues/<NN>-*.md`; treat tickets with `**Status:** ready-for-agent` whose `**Blocked by:**` entries are all `done` (or `None`) as the active frontier. Keep `.scratch/` status updates **coordinator-only** so parallel `workspace: "share"` workers never collide on ticket files.
3. Strictly respect `main` protection (never touch/commit dirty local `main` checkouts; never merge/push `main` or deploy live without explicit user approval).
4. **Worktree & Tooling Hygiene:** Ensure `.worktrees` and `.scratch` are ignored by project typecheckers (`tsconfig.json`), linters, and test runners so main-repo checks never scan active worktrees multiple times. On Windows, always unlink junctioned `node_modules` directories (`cmd /c rmdir "<wt>\node_modules"`) before deleting a worktree.

### Integrator Mode (Swarm) — Default

**This skill explicitly instructs and authorizes you (as coordinator) to call the native `swarm` tool.**
1. Call `swarm(action: "title", title: "<Repo> #<N> Delivery")`. If the built-in `swarm_pane` skill is available, read and follow it for clean Swarm UI Overview updates.
2. **Frontier loop:** For every open unblocked `ready-for-agent` Sub-Issue (default **max 3 parallel workers**, hard ceiling **4** unless explicitly overridden in `docs/agents/delivery-workflow.md`, keeping parallel workers file-disjoint):
   - Call `swarm(action: "add", name: "ticket-<num>", workspace: "share", brief: "...")` (use `workspace: "inherit"` only for read-only verifiers).
   - **Always omit `model`** in `swarm(action: "add")` so workers inherit your strong coordinator model cleanly (short aliases like `"flash"` are rejected by `swarm`). If a worker hits model quota, switch it in-place via `swarm(action: "model", ...)` instead of killing and restarting it.
   - Give each worker a complete self-contained brief: Parent `#<N>` (or `.scratch/<feature-slug>/spec.md`), ticket `#<num>` (or `<NN>`), base branch/worktree per `docs/agents/delivery-workflow.md`, `/implement` (TDD Red→Green, zero test-cheating), **targeted** 0-token gates (only affected unit/E2E files during iteration and debugging — never re-run the entire repository suite on every edit) before 2-axis `/code-review` (Standards + Spec), commit (`Refs #<num>` or `Refs <feature-slug>/<NN>`), and safety boundaries (never edit `.scratch/` ticket status from workers).
3. Stop calling tools and wait reactively for board messages (never poll).
4. **Serial merge queue:** Merge finished worker branches one by one into the integration branch (rebase cleanly on conflicts), run **targeted** verification gates per intermediate merge (affected tests + typecheck/lint, not a full E2E sweep per merge), record completion in the tracker (**GitHub/GitLab:** factual `gh issue comment <num>` + close Sub-Issue; **Local Markdown:** coordinator updates `**Status:** done` and appends a short `## Resolution` note with commit SHA & gate summary in `.scratch/<feature-slug>/issues/<NN>-*.md`), permanently clean up finished workers via `swarm(action: "kill", name: "ticket-<num>")`, and immediately dispatch newly unblocked frontier tickets.
5. **Wave completion (Single-Run Full Gate — Zero Duplicate Runs):** Run the central full gate **once** on the final merged integration branch (full unit suite, production build, full E2E/accessibility/Visual & Motion QA per `docs/agents/delivery-workflow.md`). **Never run the full E2E + full unit suite twice back-to-back:** if the final ticket is a dedicated E2E/QA ticket, have that worker write and run only its new/changed specs (`-g` / single spec file) and let the coordinator execute the **single** full-suite + Visual QA pass after merging (or, if the final ticket already passed the exact full suite on the identical merged tree with zero intervening merges, skip repeating the identical full E2E run and verify only build/git hygiene). When debugging a failing E2E case, re-run only that single failing test before any final pass. Ensure zero background servers remain open, record a concise wave summary on the Parent Spec (**GitHub/GitLab:** `gh issue comment`, keeping Parent `OPEN`; **Local Markdown:** append `## Delivery Summary` to `.scratch/<feature-slug>/spec.md`), and output the final report strictly following **Mandatory Final Report Format** below.

### Integrator Mode (Serial) — When `--serial` Is Specified

1. Work on a clean worktree/branch off `development` (or the target branch per `docs/agents/delivery-workflow.md`) without calling `swarm`.
2. Process open unblocked frontier Sub-Issues sequentially: for each ticket strictly follow `/implement` (TDD, 0-token gates, zero test-cheating) + 2-axis `/code-review` (Standards + Spec), commit (`Refs #<num>` or `Refs <feature-slug>/<NN>`), and close/mark `done` in the configured tracker (GitHub/GitLab comment + close, or `.scratch/<feature-slug>/issues/<NN>-*.md` status update).
3. Run the central full gate + Visual/UX QA once all tickets are done, ensure zero background servers remain open, record the summary on the Parent Spec (keeping Parent `OPEN`), and output the final report strictly following **Mandatory Final Report Format** below.

### Mandatory Final Report Format (Integrator Mode)

Never dump raw/cryptic agent logs or sprawling commit transcripts as the user-facing finish. End every completed Integrator run with this compact 5-point report (in the user's conversation language):

```markdown
### Summary · <Repo> #<Parent>
- **Delivered:** <User-visible outcome + closed Sub-Issues & final merge SHA>
- **Verification:** <Hard numbers only: tests X/Y passing, a11y/perf/Visual-QA PASS/FAIL>
- **Local preview:** <1-line start command + URL/port; zero lingering background servers>
- **Risks & status:** <Real remaining caveats + branch status: on development, NOT merged to main/live>
- **Next step:** <Concrete recommendation or needed user decision>
```

---

## Archiving Completed Integrator Chats (On Request)

Never auto-archive an Integrator chat before the user has seen its result unless explicitly instructed. When the user asks to clean up/archive completed Integrator chats:
1. Call `ConversationService/ListConversations` filtered by `projectId: $ANTIGRAVITY_PROJECT_ID` and `tags: ["integrator"]`.
2. For each chat where `state.runState == "RUN_STATE_IDLE"`, verify via the tracker that all Sub-Issues of its `parent-<N>` tag are `CLOSED`.
3. Archive only verified-complete chats via `ConversationService/UpdateConversation` (`annotations: { archived: true }`) and report which chats were archived.
