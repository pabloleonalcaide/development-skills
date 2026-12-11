# Hardening dispatch — reviewer prompts and triage

> For `harden` step 2. The reviewers themselves are the named agents
> `standards-reviewer` and `spec-reviewer` (`agents/` in this repo, linked into `~/.claude/agents/`
> by `install.sh`); their rules live there. They are dispatched blind — fresh, never a fork, with
> outcomes and not solutions — per [BLIND-DISPATCH.md](../develop/BLIND-DISPATCH.md).

## What goes in each prompt

| Always | *Standards* | *Spec* |
|---|---|---|
| absolute repo path, base ref, the exact `git diff <base>...HEAD` command, the changed-file list | the repo's `.ai-context/` conventions; [SMELL-BASELINE.md](SMELL-BASELINE.md) **pasted in**, not linked; the repo's review docs if present (location and lookup: [setup-review-docs](../setup-review-docs/SKILL.md#where-they-live--never-in-the-repo)); the overlay's extra Standards checks | the **Behaviour** rules (`B#`) verbatim (with `proved by:`), **Out of scope**, the tracker task; for a bugfix, the symptom (observed → expected) |

## What never goes in

Everything [BLIND-DISPATCH.md](../develop/BLIND-DISPATCH.md) rule 3 excludes, plus the blueprint's Steps
and Decisions: they describe the solution, and the reviewer must judge the code, not the intent.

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
