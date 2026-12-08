# Performance regressions

The perf branch of [SKILL.md](SKILL.md)'s Phase 4. For performance regressions, logs are usually
the wrong instrument.

Establish a baseline measurement (timing harness, `performance.now()`, profiler, query plan), then bisect. Measure first, fix second.

- **Beat the noise, not just the mean.** Run baseline and candidate several times; a change only counts if it improves beyond the run-to-run variance.
- **Neutral = revert.** A change that doesn't clearly beat the noise is reverted, even if it "should" help — it adds complexity for no measured gain.
- **Keep a ledger of every attempt**, including the reverted ones (`PERF-LEDGER.md` in the scratchpad: change · measurement before/after · kept/reverted · why), and link it from the report or the task. Dead ideas stay dead instead of being retried next time.
