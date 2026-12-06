---
name: create-pr
description: Commit the current branch, push it, and open a pull request. Use at the delivery step of a development task, once the work is done and verified. Triggered by "open a PR", "ship this", "create the pull request", or as the delivery step of /develop.
---

# create-pr

Ship the finished work as a pull request. The branch already exists (created in `develop` phase D). Keep the PR small and readable; the full detail lives in the tracker task.

## Steps

1. **Confirm the branch and diff.** `git status` + `git diff <base>...HEAD`. Never open a PR from the main branch.
2. **Commit** any pending work in atomic commits with clear messages (follow `.ai-context/styling.md` if present). Never silence `git commit` output: a failing pre-commit hook aborts the commit and its error is the only signal. After each commit, check the exit code and that `git log -1 --oneline` shows it; if a hook reformatted files, re-stage and commit again before pushing.
3. **Push** the branch: `git push -u origin HEAD`.
4. **Prepare visual support** (see [Visual support](#visual-support)): screenshots or video when
   the diff changes what is rendered, a Mermaid diagram when it changes a flow. Most backend-only
   PRs need none.
5. **Open the PR** with the tracker's CLI — `gh pr create` for GitHub, `glab mr create` for GitLab (see `docs/agents/issue-tracker.md`):
   - **Title**: what the change does, imperative mood.
   - **Body**: what / why + a link to the tracker task. Keep it short — detail lives in the task. If that task has subtasks, link the subtask this change implements, never the parent; ask if it's ambiguous.
   - **Before / after** and **Flow** sections, only when step 4 produced something — dropped
     entirely otherwise, never "N/A".
   - **Explainer** (when the caller, e.g. `/develop`, passes one): a URL goes on its own line under
     the what/why ("Full explanation: <URL>"); a markdown explainer is appended at the end of the
     body as-is (already wrapped in `<details>`). Without one, nothing changes.
   - **Reviewers / labels / CI**: apply whatever your repo documents in `.ai-context/`. This skill hardcodes none.
   - **Body as a file**: write the body to a file outside the repo tree (scratchpad / temp dir)
     with the media copied next to it, and pass `--body-file` plus one `--attach '<file>#<alt>'`
     per image or video. `gh` (≥ 2.106) uploads each file and rewrites the matching
     `![alt](./file)` reference to the uploaded asset; unreferenced files are appended.
     If `gh` exits non-zero but prints a URL, the PR exists: never create it again — retry the
     missing files with `gh pr edit <number> --attach …`. Without `--attach` (older `gh`, or
     `glab`), open the PR without media and list the file paths in the report so the user can
     drag them in.
6. **Report** the PR URL.
7. **Remove the worktree the PR came from.** If the PR was opened from a linked worktree (not
   the main one), the branch now lives on origin; bring it back later if more work is needed.
   Leave the worktree and remove it in one command, so the shell never sits in a deleted directory:
   ```bash
   wt="$(git rev-parse --show-toplevel)"; main="$(git worktree list --porcelain | head -1 | cut -d' ' -f2-)"
   [ "$wt" != "$main" ] && cd "$main" && ~/.claude/skills/disk-cleanup/scripts/worktree-cleanup.sh --remove "$wt"
   ```
   It refuses, changing nothing, if there are uncommitted changes or the branch tip is not on
   origin — then report why and keep it. Large `node_modules` make this slow: run it in the background.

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
- **Non-analysis branches only.** An `analysis` task produces a report, not a PR.
