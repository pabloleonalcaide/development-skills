# PR explainer — the page a PR links to

> Built before the PR is opened, from the frozen final diff. The PR body stays short (what/why as
> a summary) and links here — or embeds it — for the full picture. `/develop` builds one for
> every PR it opens (phase E, step **Explain**); on its own, `create-pr` builds one when the user
> asks or the change has real trade-offs a reviewer needs.

## Who it is for

A reviewer with **no context**: they have not read the plan, the alignment conversation or the
agent session. Write so they understand the problem and can judge the solution in five minutes.

## Sources — and only these

- The approved plan, if there is one (from `/develop`'s blueprint: Context, Decisions with ⚑,
  Seams under test, Out of scope).
- The tracker task (the subtask the PR links).
- The **frozen final diff** (`git diff <base>...HEAD`) and the verification result.
- The captures prepared per [SKILL.md § Visual support](SKILL.md#visual-support).

Nothing from agent memory or personal notes: what isn't in those sources doesn't go in.

## Content (in the PR's language)

1. **Problem** — in plain words: what was wrong or missing, who it affects, how it showed up.
   From the task and the plan's Context, not from the code.
2. **Chosen solution** — what was done and where, by concept (use case, endpoint, page), not a
   file list.
3. **Decisions** — the ⚑ decisions with their reasoning, and the **alternatives discarded** and
   why. Omit the section if there was no real trade-off.
4. **Before / after** — only when there is something to see: the captures, or the Mermaid
   diagram from § Visual support. Otherwise omit.
5. **How to verify** — steps a reviewer can follow, and which behaviors the tests cover (the
   seams). If part of the verification was skipped, say so here too.
6. **Deviations and risks** — what changed against the plan and what was found on the way.
   Empty → omit.

Keep it short: an empty section is dropped, never filled with "N/A".

## Publishing — depends on the harness

- **Harness can publish a rich page** (e.g. Claude Code Artifacts): build an HTML page with the
  sections above and the captures, publish it with the harness's own tool, and put its URL in the
  PR body. If the page is private by default, the report reminds the user to share it with the
  reviewers.
- **Otherwise (default)**: render sections 1–6 as markdown and append them to the PR body inside
  `<details><summary>Full explanation</summary>…</details>`.

The report says which path ran.
