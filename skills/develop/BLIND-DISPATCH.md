# Blind dispatch — handing work to a fresh agent without your conclusion

Whoever already knows the answer checks the answer, not the work. When a task needs an
independent read, hand it to a fresh agent that **does not know what you think**. Canonical for:

| Use | Caller | What the agent gets | What it never gets |
|---|---|---|---|
| Hardening reviewers | [REVIEWER.md](REVIEWER.md) | the frozen diff; conventions (Standards) or the `B#` rules (Spec) | the blueprint's Steps and Decisions |
| Regression test | [branches/bugfix.md](branches/bugfix.md), [`diagnose`](../diagnose/SKILL.md) phase 5 | the symptom (observed → expected), the seam, `testing.md` | the hypothesis, the fix |
| Finding verification | [branches/analysis.md](branches/analysis.md) | the artifact (`file:line` range) and a neutral question | the claim |

## Rules

1. **Fresh, never a fork.** A named agent when one exists for the job; otherwise a
   `general-purpose` subagent (paste the named agent's body at the top of its prompt if it is not
   installed). A fork inherits your context and your blind spots; never do the work in the
   authoring session either.
2. **Outcomes, not solutions.** Write what must be true, not how it was achieved: "an expired
   coupon is rejected with `COUPON_EXPIRED`", not "the `isExpired` check in `applyCoupon` returns
   an error". For a question: "how many queries does `X.ts:30-60` issue per element?", not "there
   is an N+1 at `X.ts:40`".
3. **Never in the prompt:** your reasoning, hypotheses, discarded alternatives, the intended fix,
   your verdict on quality, or an earlier agent's verdict. Told the conclusion, an agent anchors:
   it confirms it, or contradicts it for the sake of it.
4. **You check the result** against the code before acting on it. An independent answer is
   evidence, not authority.
