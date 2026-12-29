# develop — phase E · implementation loop

The detail behind phase E in [SKILL.md](SKILL.md). **Every rule here is binding.** It runs
autonomously after the blueprint's approval ([PHASES.md § C](PHASES.md#c--blueprint--the-single-human-approval-gate))
and stops only at a [checkpoint](CHECKPOINTS.md). The local overlay
(`~/.claude/skill-overlays/develop.md`) wins over this file where they conflict.

1. **Build** = run the branch's execution core (`branches/<branch>.md`) until its *Exit
   evidence* holds. For feature/bugfix this is the **TDD loop, RED-first — non-skippable**, not
   "build then test". Every test goes through a seam named in the blueprint; behavior that reaches
   none is not a license to test internals → Checkpoint 3. **Print the RED summary** (tests,
   failure reason) and continue to GREEN in the same turn — the RED gate enforces *order*, not
   approval.
   **Expectations are frozen (every branch).** Once a test has been seen RED for the right
   reason — or green, when it pins existing behaviour — never change what it expects to make the
   code pass. If the expectation itself is wrong, correct it citing the `B#` it contradicts, see
   it RED again when it covers new behaviour, and report it under Deviations. Fixing a fixture,
   an import or the setup is not changing an expectation.
2. **Harden** — run `/harden <base>` with the blueprint's **Behaviour** rules (with `proved by:`),
   **Out of scope** and the tracker task for the Spec axis — never its Steps or Decisions — and,
   for the Standards axis, the Verification checklists of the impact skills that ran in C plus the
   overlay's extra checks. Fix what it finds **before** the gate; justified `guard-bar.sh` hits are
   said in the closing.
3. **Verification gate** — **discover** the repo's CI commands (package.json / CI / `.ai-context`),
   don't hardcode. Run in order, stop at first failure. Ask once if undiscoverable.
   **Preflight** (only on a fresh worktree or after switching branch): rebuild the workspace's
   internal dependencies (stale builds from another branch fail the gate falsely), check the
   container runtime when the gate needs it, and warn if free disk is low. A preflight failure is
   reported as environment, not as a failure of the change.
4. **Explain** — build the PR explainer per [create-pr's EXPLAINER.md](../create-pr/EXPLAINER.md)
   from the blueprint, the task and the **frozen** final diff. Every PR `develop` opens gets one;
   the blueprint authorized it — don't ask.
5. **Deliver** with `/create-pr` **without asking** — the blueprint authorized it (the branch
   already exists): short PR (what/why + tracker link) **plus the explainer**, **plus the
   captures from Checkpoint 1 and the Mermaid diagram**, full detail in the task.
6. **Closing — report by exception.** The approved blueprint is already shared context: don't
   repeat it. Print only:
   - **PR**: the URL, on one line.
   - **Explainer**: its URL on one line (with "private — share it with the reviewers" if it is),
     or "embedded in the PR body". If any attachment could not be uploaded, list its path to
     attach by hand.
   - **Deviations**: what changed with respect to the blueprint — unplanned work that got in,
     decisions taken along the way and why.
   - **Risks and findings** discovered during implementation (including the out-of-scope work
     noted at Checkpoint 2, which did not make it into the PR).
   - **Pending**: what was left out and why (including a data notice parked at Checkpoint 4 and
     the out-of-scope notes from Checkpoint 2). **Offer to create them as tracker tasks** in one
     line; create them only on your yes.

   If there is none of that, the closing is **the PR and explainer lines** plus "no deviations
   from the blueprint". Don't print: a ticket/branch/PR table, a list of changed files, or a
   verification checklist — the gate already ran, and its detail is mentioned only if **it
   failed or something was skipped** (that one *is* mandatory to report).
