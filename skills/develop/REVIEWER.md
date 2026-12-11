# Hardening dispatch — reviewer prompts and triage

> For the orchestrator in phase E2. The reviewers themselves are the named agents
> `standards-reviewer` and `spec-reviewer` (`agents/` in this repo, linked into `~/.claude/agents/`
> by `install.sh`); their rules live there. If they are not installed, dispatch a fresh
> `general-purpose` subagent with the agent file's body pasted at the top of the prompt. **Never a
> fork**, and never review in the authoring session.

## What goes in each prompt

| Always | *Standards* | *Spec* |
|---|---|---|
| absolute repo path, base ref, the exact `git diff <base>...HEAD` command, the changed-file list | the repo's `.ai-context/` conventions; [SMELL-BASELINE.md](SMELL-BASELINE.md) **pasted in**, not linked; the repo's review docs if present (location and lookup: [setup-review-docs](../setup-review-docs/SKILL.md#where-they-live--never-in-the-repo)); the overlay's extra Standards checks | the blueprint's **Behaviour** rules verbatim (with `proved by:`), **Out of scope**, the tracker task; for a bugfix, the symptom (observed → expected) |

## What never goes in

The session's reasoning, hypotheses or discarded alternatives; the blueprint's Steps and
Decisions (they describe the solution — the reviewer must judge the code, not the intent); your
own view of the diff's quality; earlier review verdicts. Expected results are written as
**outcomes, not solutions**: "an expired coupon is rejected with `COUPON_EXPIRED`", not "the
`isExpired` check in `applyCoupon` returns an error".

## Triage (yours, before fixing)

Classify every finding, then act:

| Class | Meaning | Action |
|---|---|---|
| **Real** | confirmed against the code | fix before the gate |
| **Already handled** | the concern is covered elsewhere — cite `file:line` | drop, say where |
| **Speculative** | no concrete failure path you can name | drop; note it under Risks if plausible |
| **Unrequested** | built but no `B#` asks for it | remove it, or add the rule if it was truly needed and say so under Deviations |

A finding both reviewers raise (same spot, ±5 lines) is strong: don't drop it as Speculative
without reading the code twice. Report both axes under `## Standards` and `## Spec`, unranked
across axes.
