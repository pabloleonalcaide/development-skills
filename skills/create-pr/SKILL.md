---
name: create-pr
description: Commit the current branch, push it, and open a pull request. Use at the delivery step of a development task, once the work is done and verified. Triggered by "open a PR", "ship this", "create the pull request", or as the delivery step of /develop.
---

# create-pr

> **Local overlay:** if `~/.claude/skill-overlays/create-pr.md` exists, read it before
> starting. It holds your local conventions and wins over this file where they conflict.

Ship the finished work as a pull request. The branch already exists (created in `develop` phase D). Keep the PR small and readable; the full detail lives in the tracker task.

## Steps

1. **Confirm the branch and diff.** `git status` + `git diff <base>...HEAD`. Never open a PR from the main branch.
2. **Update the repo's `.ai-context/`** when the diff is architecturally significant for an
   affected app or package — a new feature or behavioural branch in the domain, dead code removed
   (services, use cases, handlers, jobs), a new cross-cutting concept (shared abstraction, pattern,
   domain error), or a refactor that changes how a bounded context works. Edit only what changed.
   Context files loaded into every session describe the **current state**: never append a dated
   history to them (a `CHANGELOG.md` in `.ai-context/`, if there is one, takes the dated entry).
   Commit it before the main commit (`docs: update .ai-context after …`). No `.ai-context/`, or
   purely internal changes (test tweaks, minor fixes, config) → skip silently.
3. **Commit** any pending work in atomic commits with clear messages (follow `.ai-context/styling.md` if present):
   - Stage specific files — never `git add -A` blindly (secrets, `.env`, binaries).
   - **Check what was staged** before committing: `git status --short` and
     `git diff --cached --stat`. `git add` can silently stage nothing (wrong path, ignored file)
     or capture only a rename without its edits; fix the staging before committing.
   - **Scan what was staged** with [scripts/scan-staged.sh](scripts/scan-staged.sh) (pass any
     extra pattern your overlay lists, e.g. internal hostnames). It checks only added lines for
     env files, private keys, tokens, hard-coded credentials and absolute paths with a user name
     (`/Users/<name>/`, `/home/<name>/`). **On any hit, stop before committing**: unstage or fix
     it. A false positive (a test fixture, a documented example) is committed only with the
     user's ok, and the report says so.
   - One file mixing two topics is split across commits without `git add -p` (interactive):
     see [PARTIAL-STAGING.md](PARTIAL-STAGING.md).
   - Never silence `git commit` output: a failing pre-commit hook aborts the commit and its error is the only signal. After each commit, check the exit code and that `git log -1 --oneline` shows it; if a hook reformatted files, re-stage and commit again before pushing.
   - Never `git stash`, `git reset --hard` or force-push to recover state without asking: show
     `git status` and wait for the user.
4. **Push** the branch: `git push -u origin HEAD`. Don't push if the commit step failed.
5. **Prepare visual support** (see [Visual support](#visual-support)): screenshots or video when
   the diff changes what is rendered, a Mermaid diagram when it changes a flow. Most backend-only
   PRs need none.
6. **Open the PR** with the tracker's CLI — `gh pr create` for GitHub, `glab mr create` for GitLab (see `docs/agents/issue-tracker.md`):
   - **Title**: what the change does, imperative mood.
   - **Body**: what / why + a link to the tracker task. Keep it short — detail lives in the task. If that task has subtasks, link the subtask this change implements, never the parent; ask if it's ambiguous.
   - **Before / after** and **Flow** sections, only when step 5 produced something — dropped
     entirely otherwise, never "N/A".
   - **Explainer** (built per [EXPLAINER.md](EXPLAINER.md) when the caller, e.g. `/develop`, asks
     for one or the user does): a URL goes on its own line under the what/why ("Full
     explanation: <URL>"); a markdown explainer is appended at the end of the body inside
     `<details>`. Without one, nothing changes.
   - **Reviewers / labels / CI**: apply whatever your repo documents in `.ai-context/`. This skill hardcodes none.
   - **Body as a file**: write the body to a file outside the repo tree (scratchpad / temp dir)
     with the media copied next to it, and pass `--body-file` plus one `--attach '<file>#<alt>'`
     per image or video. `gh` (≥ 2.106) uploads each file and rewrites the matching
     `![alt](./file)` reference to the uploaded asset; unreferenced files are appended.
     If `gh` exits non-zero but prints a URL, the PR exists: never create it again — retry the
     missing files with `gh pr edit <number> --attach …`. Without `--attach` (older `gh`, or
     `glab`), open the PR without media and list the file paths in the report so the user can
     drag them in.
7. **Report** the PR URL, plus only what the user could not already know: unplanned changes,
   decisions taken while writing the PR, or a verification step that failed or was skipped. Don't
   restate branch, ticket, changed files or a green checklist.
8. **Remove the worktree the PR came from.** If the PR was opened from a linked worktree (not
   the main one), the branch now lives on origin; bring it back later if more work is needed.
   Leave the worktree and remove it in one command, so the shell never sits in a deleted directory:
   ```bash
   wt="$(git rev-parse --show-toplevel)"; main="$(git worktree list --porcelain | head -1 | cut -d' ' -f2-)"
   [ "$wt" != "$main" ] && cd "$main" && ~/.claude/skills/disk-cleanup/scripts/worktree-cleanup.sh --remove "$wt"
   ```
   It refuses, changing nothing, if there are uncommitted changes or the branch tip is not on
   origin — then report why and keep it. Large `node_modules` make this slow: run it in the background.
   If the session entered the worktree with the `EnterWorktree` tool, leave it first with
   `ExitWorktree` `action: "keep"`; never `action: "remove"`, which on large worktrees can't verify
   state and can leave a half-deleted directory. Add one line to the report: removed, or kept and why.

## Visual support

The PR body carries its own visual support, so a reviewer gets it without opening anything else.
Decide it from the final diff.

**Media (screenshots, video).** Use the files the caller (e.g. `/develop`) or the user passes.
When invoked on its own, the diff changes what is rendered (components, pages, styles, design
tokens) and there are no files, **ask once**: capture now (the project's browser preview or an
OS screen-capture tool) or the user passes paths. On a no, open the PR without media. Never
describe a capture that does not exist on disk: a tool that only shows the image to the agent is
not enough.

- **Format**: PNG for static states, ideally a *before / after* pair (before = the base branch or
  the toggle off), side by side in a two-column table. Video (`.mp4` / `.mov`) for flows with
  interaction; it renders as a player and takes no alt text. GIF only if one already exists.
- **Privacy**: everyone with access to the repo reads the PR. Local or test data only. Look at
  every image before attaching it: real emails, customer IDs, tokens or production data → do not
  attach it, recapture with test data.
- **Alt text**: one short phrase per image saying what it shows, not the filename.

**Mermaid diagram.** When the change alters a flow between pieces (client ↔ API ↔ third party, a
webhook, a scheduled job), a state machine or the shape of a data structure — frequent in
backend, where there is nothing to capture — add a small ```` ```mermaid ```` block:
`sequenceDiagram` for calls between services, `stateDiagram-v2` for states, `flowchart` for
branching. About 15 nodes at most, derived from the final diff, never from memory. No diagram for
trivial or local changes. If the caller passes the explainer's diagram as Mermaid, reuse it.

**Media for a PR already open** (a later iteration, review feedback): `gh pr edit <number>
--attach …` appends to the body; `gh pr comment <number> --attach …` when it is a before / after
of that review round.

## Notes

- This is the **generic** delivery skill. Anything repo-specific — required reviewers, CI gates, a PR template, protected-branch rules, a branch-naming convention — belongs in your repo's `.ai-context/`, not here.
- **Code changes only.** An `analyze` task produces a report, not a PR.
