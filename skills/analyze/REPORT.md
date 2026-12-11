---
kind: analysis
---
# Analysis — <topic>

> Output of `analyze`. No PR. Post to the tracker task if one exists; otherwise keep in the
> scratchpad. The front-matter is machine-read (task-type logging, as in `develop`'s blueprint):
> keep it as the first three lines, in English.

## Context
What was investigated and why. Scope and boundaries of the analysis.

## Findings
Each finding = a claim **with evidence** and a verification verdict.

### <finding title>
- **Evidence:** `path/to/file:123` (+ more locations)
- **What:** the observed fact.
- **Verdict:** ✅ verified (survived refutation) | ⚠️ hypothesis (could not be confirmed)
- **Impact:** why it matters.

## Risks
What could go wrong / what's fragile, ranked.

## Recommendation
**Actionable** next steps — not a description. If work falls out, list candidate tasks
and offer `/to-tickets`.
