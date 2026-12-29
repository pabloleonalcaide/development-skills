---
kind: feature
---
# Blueprint — <desc>

> Single human approval gate. Produced in plan mode (phase C). Lives in the scratchpad, linked
> from the tracker task — not in the repo tree.

> **The front-matter is machine-read** (tooling such as a `Stop` hook can log it as the task
> type). It must be the file's **first three lines**, exactly `---` / `kind: <value>` / `---`, with
> `<value>` one of `feature | bugfix | refactor | deprecation` — the **primary** branch
> confirmed in Step 0. Key and value stay in English and are **never translated or dropped**,
> whatever language the rest of the blueprint is written in. Section headings below may be
> translated; this block may not. If the blueprint is renamed at registration, the front-matter
> stays intact as its first lines.

## Context
What and why, in one short paragraph. Link the tracker task / source.

## Branch
feature | bugfix | refactor | deprecation — and one line on why. (An analysis has no blueprint: `/analyze`'s report carries `kind: analysis`.)

## Behaviour
What must be true when the work is done, as **observable rules** numbered `B1…Bn` — outcomes a
test (or a person) can check, never the solution. Each rule carries a `proved by:` slot, left
empty here and filled during Build with the test that proves it (`path › test name`), or
`manual — <why>` when no automated test can reach it.

- **B1** — <observable rule> · _proved by:_
- **B2** — <observable rule> · _proved by:_

For a refactor the rules are the behaviours that must **not** change; for a bugfix, B1 is the
corrected behaviour (observed → expected). The *Spec* reviewer receives these rules, not the
plan, and flags any code that no rule asks for.

## Decisions
The resolved decision tree from the alignment grilling (scope, needs, trade-offs). Bullet each call made.
Flag the **hard** ones (⚑ — hard to reverse, surprising without context, a real trade-off) and
keep their reasoning: it travels to the tracker task.

## Steps
Numbered, ordered by dependency. Each step small enough to be one atomic commit.

## Files
| File | Action (new/edit/delete) | Why |
|------|--------------------------|-----|

**Every symbol, path and import quoted in this blueprint is verified against the current code**
before it is presented — an identifier that doesn't exist is the most common plan defect. When a
type, signature or contract changes, list **the whole ripple** (every caller, implementer, test
and fixture that must follow) in this table, not just the file where the change starts.

## Seams under test
The public interfaces through which each behavior is observed (endpoint, use case, rendered
page…). Prefer existing seams and the highest level that reaches the behavior. Mark any **new**
seam and point to the decision in B that introduced it — ideally there are none.

| Rule (B#) | Seam | New? | Test author |
|-----------|------|------|-------------|

**Test author** (feature, and a bugfix's rules beyond B1) is `session` by default. Mark a rule
`blind` — a fresh `test-author` agent writes its test — when a *yes* on **Security** or **Data**
in [Impacts](#impacts) affects that rule, or when it is easy to read in two ways even after
rewording it. Decide rule by rule, not for the whole task, and give the seam's exact public
signature for each `blind` one: it is all the author sees of the solution. B1 of a bugfix is
always `blind`; a refactor or a deprecation leaves the column as `—`.

## Impacts
Answer **yes / no** on every row. This table is the single registry of impacts: a *skill* row
runs that skill before this blueprint is final (its decisions go into Decisions, its
Verification checklist into the hardening's *Standards* input); a *checkpoint* row arms that
checkpoint for D–E. A new kind of impact is one more row here, nothing else.

| Impact | Yes when the change… | If yes | Declared |
|---|---|---|---|
| Visual | changes what is rendered (components, pages, styles, tokens) | checkpoint 1 — browser confirmation before `/create-pr` | yes / no |
| Data | alters the shape of persisted data (added / renamed / retyped / deleted fields) | checkpoint 4 — downstream data notice | yes / no |
| Security | adds or changes a trust boundary: authn/authz, payments, external input, webhooks, file paths, outbound requests, secrets, new dependencies | skill `security-hardening` | yes / no |
| API contract | adds or changes an endpoint, request/response/event shape, error format, or a retryable operation | skill `api-design` | yes / no |
| Observability | adds an entry point (endpoint, cron, job, consumer) or a third-party integration | skill `observability` | yes / no |

## Verification
The repo's CI commands to run, in order (discovered, not assumed). Test levels touched.

## Out of scope
Anything deliberately excluded / to be split into separate tasks.
