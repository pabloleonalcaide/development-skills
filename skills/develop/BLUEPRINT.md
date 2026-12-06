---
kind: feature
---
# Blueprint — <desc>

> Single human approval gate. Produced in plan mode (phase C). Lives in the scratchpad, linked
> from the tracker task — not in the repo tree.

> **The front-matter is machine-read** (tooling such as a `Stop` hook can log it as the task
> type). It must be the file's **first three lines**, exactly `---` / `kind: <value>` / `---`, with
> `<value>` one of `feature | bugfix | refactor | deprecation | analysis` — the **primary** branch
> confirmed in Step 0. Key and value stay in English and are **never translated or dropped**,
> whatever language the rest of the blueprint is written in. Section headings below may be
> translated; this block may not. If the blueprint is renamed at registration, the front-matter
> stays intact as its first lines.

## Context
What and why, in one short paragraph. Link the tracker task / source.

## Branch
feature | bugfix | refactor | deprecation | analysis  — and one line on why.

## Decisions
The resolved decision tree from the alignment grilling (scope, needs, trade-offs). Bullet each call made.
Flag the **hard** ones (⚑ — hard to reverse, surprising without context, a real trade-off) and
keep their reasoning: it travels to the tracker task.

## Steps
Numbered, ordered by dependency. Each step small enough to be one atomic commit.

## Files
| File | Action (new/edit/delete) | Why |
|------|--------------------------|-----|

## Seams under test
The public interfaces through which each behavior is observed (endpoint, use case, rendered
page…). Prefer existing seams and the highest level that reaches the behavior. Mark any **new**
seam and point to the decision in B that introduced it — ideally there are none.

| Behavior | Seam | New? |
|----------|------|------|

## Visual impact
**yes / no.** If yes → browser confirmation is a hard checkpoint before `/create-pr`.

## Data impact
**yes / no.** Does the change alter the shape of persisted data (added / renamed / retyped /
deleted fields; backfill or not)? If yes → a notice to the downstream data consumers is a hard
checkpoint.

## Security impact
**yes / no.** New or changed trust boundary — authn/authz, payments, external input, webhooks,
file paths, outbound requests, secrets, new dependencies? If yes → `security-hardening` runs
before this blueprint is final.

## API contract impact
**yes / no.** New or changed endpoint, request/response/event shape, error format, or a
retryable operation? If yes → `api-design` runs before this blueprint is final.

## Observability impact
**yes / no.** New entry point (endpoint, cron, job, consumer) or third-party integration? If
yes → `observability` runs before this blueprint is final.

## Verification
The repo's CI commands to run, in order (discovered, not assumed). Test levels touched.

## Out of scope
Anything deliberately excluded / to be split into separate tasks.
