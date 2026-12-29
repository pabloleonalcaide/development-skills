# Branch: bugfix

Something is broken / regressed. Execution core = `/diagnose` + **regression test in RED first**.

## Loop

1. **Enter `/diagnose`** — reproduce the bug deterministically before theorizing.
2. **Root-cause before any guard.** Open the file where the effect actually lives. Defensive
   guards without a root cause are wasted commits. Don't blame a refactor
   without opening the code that produces the effect.
3. **Write the regression test RED — blind to the fix.** Dispatch `test-author` per
   [BLIND-DISPATCH.md](../BLIND-DISPATCH.md): the **symptom** (observed vs expected — the
   blueprint's B1), the **seam** named in the blueprint and the repo's `testing.md`. Then you check
   it: right level (unit / integration / e2e per `testing.md`), the highest seam that reaches
   the bug, and it **fails for the real reason**. Print the RED summary and continue.
4. **Minimal fix** — the simplest change that turns it green. Nothing extra.
5. **Verify** the whole gate (the bug's level + the surrounding suite) stays green.

## Proved by

B1 (observed → expected) is proved by the regression test (`path › test name`). Any other `B#`
follows the feature rule: one test through a named seam, or `manual — <why>`, written by the test
author the blueprint names ([blind rules](feature.md#blind-rules)).

## Exit evidence

- The regression test was seen failing for the real reason, and is green after the fix.
- The surrounding suite is green.

## Notes

- The regression test is the proof the bug existed and is gone — it is **not** optional.
- If the fix reveals unrelated breakage, that's a scope signal → Checkpoints (note aside / separate branch).
