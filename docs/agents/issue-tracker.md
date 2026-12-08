# Issue tracker: GitHub

Issues and specs live in GitHub Issues in `Arsalan-Namvar/eclipse`. Use the `gh` CLI from this checkout.

## Conventions

- Before the first issue creation in a session, run `gh repo view --json nameWithOwner`. The target must be `Arsalan-Namvar/eclipse`, not upstream Impasto or the skills repository. If it differs, resolve the target before writing.
- Create: `gh issue create --title "..." --body-file -`, supplying a heredoc for multiline bodies.
- Read: `gh issue view <number> --json number,title,body,labels,comments`.
- List: `gh issue list --state open --json number,title,body,labels,comments`, adding label or state filters as needed.
- Comment: `gh issue comment <number> --body "..."`.
- Apply or remove labels: `gh issue edit <number> --add-label "..."` or `--remove-label "..."`. Read `docs/agents/triage-labels.md` for triage roles.
- Close: post the explanation with `gh issue comment`, then run `gh issue close <number>`. Post the comment separately even if the issue is already closed.

## Parent tickets and blockers

Use GitHub's native sub-issues and issue dependencies when available. Resolve an issue's numeric database ID with `gh api repos/Arsalan-Namvar/eclipse/issues/<number> --jq .id`; this is not its issue number or node ID.

- Link a child: `gh api --method POST repos/Arsalan-Namvar/eclipse/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>`.
- Add a blocker: `gh api --method POST repos/Arsalan-Namvar/eclipse/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`.
- Count open blockers: `gh api repos/Arsalan-Namvar/eclipse/issues/<number> --jq .issue_dependencies_summary.blocked_by`. Zero means no open blockers.

If native relationships are unavailable, put `Part of #<parent>` and `Blocked by: #<number>, #<number>` at the top of the child body, and list the child in the parent's task list. A ticket is unblocked when every blocker is closed.

## Pull requests as a triage surface

**PRs as a request surface: no.**

If changed to `yes`, triage external PRs with `gh pr view`, `gh pr diff`, `gh pr comment`, `gh pr edit`, and `gh pr close` using the same triage roles as issues. Read the body with `gh pr view <number>` and comments separately with `gh pr view <number> --comments`. GitHub shares issue and PR numbers; resolve a bare number before operating on it.

## Skill operations

- “Publish to the issue tracker” means create a GitHub issue.
- “Fetch the relevant ticket” means read the GitHub issue.

## Wayfinding operations

- Map: one issue labelled `wayfinder:map`, holding Notes, Decisions-so-far, and Fog.
- Child ticket: a sub-issue of the map, labelled `wayfinder:<type>` where type is `research`, `prototype`, `grilling`, or `task`. Use the parent/task-list fallback above when needed.
- Frontier: consider the map's open children in map order; select the first with no open blockers and no assignee.
- Claim: `gh issue edit <number> --add-assignee @me`, before other ticket writes.
- Resolve: comment with the answer, close the ticket, and append a gist and link to the map's Decisions-so-far.
