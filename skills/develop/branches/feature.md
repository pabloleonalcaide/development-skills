# Branch: feature

New code: endpoint, use case, domain behavior. Execution core = **TDD loop, RED-first. Non-skippable.**

Delegate the loop to `/tdd`. Before coding, read the repo's `.ai-context/`:
`architecture*.md` (which layering/pattern), `testing.md` (which test level + conventions),
`good_practices.md` (the matching checklist), `styling.md` (naming, commits), and
`PRE_PR_REVIEW.md` + `FOOTGUNS.md` from `~/.claude/review-docs/<owner>/<repo>/` if present (the defects this repo repeats).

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
4. Fill the blueprint's `proved by:` slot for the rule(s) the test covers (`path › test name`).
5. Repeat per rule. One rule = one test = (ideally) one atomic commit. Before hardening, every
   `B#` has a test or a `manual — <why>`; a rule left empty is unfinished work, not a reviewer's
   job to find.

## Notes

- **Runs autonomously.** Once the blueprint is approved (phase C), the RED-GREEN loop does not
  ask for confirmation on each step — RED, minimal GREEN, refactor and commit run unattended
  until a Checkpoint fires. Autonomy is governed here by `develop`, not by a mode flag in `/tdd`.
- **Show the RED summary and continue** — don't wait for a reply. The RED gate is about *order*
  (tests before code, failing for the right reason), not about approval; this overrides any
  "show me the RED and wait" rule in a repo's local agent instructions.
- Plan approval does **not** exempt TDD. No "build now, test later".
- Spikes belong in the scratchpad prototype (phase B), never as untested production code here.
- Register DI (repository / use case / handler) and wiring per `.ai-context/architecture.md` — easy
  to forget, breaks at runtime.
- Then return to phase E: hardening (two axes in parallel) → gate → `/create-pr`.
