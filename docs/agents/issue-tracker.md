# Issue Tracker: GitHub (`SteveBrzezinski/beekeeper`)

Specs and vertical-slice tickets for BeeKeeper live in GitHub Issues. Use the `gh` CLI for all tracker operations.

## Conventions

- **Create a spec or ticket:** `gh issue create --title "..." --label ready-for-agent --body "..."` (use a PowerShell here-string or `--body-file` for multi-line bodies).
- **Read an issue:** `gh issue view <number> --json number,title,body,labels,comments`
- **List open issues:** `gh issue list --state open --json number,title,labels` (add `--label ready-for-agent` for pre-approved work).
- **Fetch numeric database ID (required for native links):** `gh api repos/SteveBrzezinski/beekeeper/issues/<number> --jq .id`
- **Attach sub-issue to parent spec:**
  `gh api --method POST repos/SteveBrzezinski/beekeeper/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>`
- **Add native `blocked_by` dependency:**
  `gh api --method POST repos/SteveBrzezinski/beekeeper/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`
- **Inspect sub-issues & open blockers:**
  - `gh api repos/SteveBrzezinski/beekeeper/issues/<parent>/sub_issues`
  - `gh api repos/SteveBrzezinski/beekeeper/issues/<number> --jq '.issue_dependencies_summary'`
- **Comment / label / close:**
  - `gh issue comment <number> --body "..."`
  - `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
  - `gh issue close <number> --comment "..."`

## Pull Requests as a Triage Surface

**PRs as a request surface: no.** (External PRs are not automatically routed through issue triage.)

## Skill Mappings

- **"Publish to the issue tracker"** → create a GitHub issue with `gh issue create`.
- **"Fetch the relevant ticket"** → read via `gh issue view <number>`.
- **Pre-approved autonomous work** → labeled `ready-for-agent` (`#0E8A16`).
