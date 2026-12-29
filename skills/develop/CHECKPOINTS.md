# develop — checkpoints (hard stops, by trigger — not by phase)

Phases D–E run autonomously **except** when one of these triggers fires. Each is armed either by
the blueprint's [Impacts](BLUEPRINT.md#impacts) table (1, 4) or by what happens during the work.

1. **Visual impact declared** → confirm in the browser **before** `/create-pr` (green
   typecheck/lint ≠ correct render). Capture before/after per
   [create-pr § Visual support](../create-pr/SKILL.md#visual-support): they go into the explainer
   and the PR body.
2. **Out-of-scope work appears** → **stop & ask if it blocks** the main work; otherwise **note it
   and continue**, report at the end (never fold it into this PR).
3. **Genuine design gap** → stop & ask. This includes **behavior that reaches no seam named in
   the blueprint**: a missing seam is a design finding, not permission to test internals. It also
   includes a **rule that reads two ways**: the `test-author` reports it as ambiguous, or you and
   the author still disagree on the test after one round.
4. **Data impact** — the diff changes the shape of persisted data → draft the downstream notice
   per [DATA-NOTICE.md](../deprecation/DATA-NOTICE.md) (when it applies, what it says, where it
   goes); you approve the draft before it goes out, or it is parked under **Pending**.
5. **RED for the wrong reason** (compile/import error, passes on first run) that you can't fix in
   the test itself → stop & ask.
6. **Gate fails** and the fix is outside the blueprint's scope → stop & ask.

Nothing else stops the flow: printing the RED, committing, pushing, building the explainer and
opening the PR are not checkpoints.
