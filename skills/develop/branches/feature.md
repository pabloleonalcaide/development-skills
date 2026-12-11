# Branch: feature

New code: endpoint, use case, domain behavior. Execution core = **TDD loop, RED-first. Non-skippable.**

Delegate the loop to `/tdd`. Before coding, read the repo's `.ai-context/`:
`architecture*.md` (which layering/pattern), `testing.md` (which test level + conventions),
`good_practices.md` (the matching checklist), `styling.md` (naming, commits), and the repo's
`PRE_PR_REVIEW.md` + `FOOTGUNS.md` review docs if present (the defects this repo repeats; where
they live: [setup-review-docs](../../setup-review-docs/SKILL.md#where-they-live--never-in-the-repo)).

> The concrete naming and wiring of your architecture (use-case entry points, DI registration,
> layer boundaries) is **project-specific** and lives in `.ai-context/architecture.md` — this file
> only holds the generic hexagonal shape.

## Pick the sub-type, then the RED entry point

| Sub-type | RED-first test | Then |
|----------|----------------|------|
| **Endpoint / adapter (driving)** | end-to-end test RED **before wiring anything** | wire adapter → use case → domain down to green |
| **Use case / application service** | unit test RED for the behavior (happy + each error/branch) | implement the use case to green |
| **Domain element** (value object / aggregate / domain service) | **no dedicated test** — covered black-box via the use case that exercises it | only test directly if complexity warrants (per `testing.md`) |

The sub-type only picks the entry point: the test itself goes through a **seam named in the
blueprint** (*Seams under test*). If the behavior reaches none, don't open a side door into
internals — that's a design gap (Checkpoint 3).

## Loop

1. Write the failing test at the right level, through a named seam. Run it — confirm RED for the right reason.
2. Minimal code to green. No more than the test demands.
3. Refactor with tests green. Apply architecture rules (layer deps, value objects over
   primitives, ports/adapters, DI registration) per `.ai-context/architecture.md`.
4. Repeat per rule. One rule = one test = (ideally) one atomic commit.

## Proved by

Fill each rule's `proved by:` with the test that covers it (`path › test name`) as soon as it is
green, or `manual — <why>` when no automated test can reach it. A rule left empty is unfinished
work, not a reviewer's job to find.

## Exit evidence

- Every `B#` has a test seen RED for the right reason before its GREEN, or a `manual — <why>`.
- The suite at the touched levels is green after the last refactor step.

## Notes

- **Runs autonomously** — RED, minimal GREEN, refactor and commit run unattended until a
  Checkpoint fires; print the RED summary and continue. The rule, and what it overrides, lives in
  [PHASES.md § C](../PHASES.md#c--blueprint--the-single-human-approval-gate).
- Plan approval does **not** exempt TDD. No "build now, test later".
- Spikes belong in the scratchpad prototype (phase B), never as untested production code here.
- Register DI (repository / use case / handler) and wiring per `.ai-context/architecture.md` — easy
  to forget, breaks at runtime.
