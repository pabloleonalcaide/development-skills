---
name: tdd
description: Test-driven development with red-green-refactor loop. Use when user wants to build features or fix bugs using TDD, mentions "red-green-refactor", wants integration tests, or asks for test-first development.
---

# Test-Driven Development

## Philosophy

**Core principle**: Tests should verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't.

**Good tests** are integration-style: they exercise real code paths through public APIs. They describe _what_ the system does, not _how_ it does it. A good test reads like a specification - "user can checkout with valid cart" tells you exactly what capability exists. These tests survive refactors because they don't care about internal structure.

**Bad tests** are coupled to implementation. They mock internal collaborators, test private methods, or verify through external means (like querying a database directly instead of using the interface). The warning sign: your test breaks when you refactor, but behavior hasn't changed. If you rename an internal function and tests fail, those tests were testing implementation, not behavior.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Anti-Pattern: Horizontal Slices

**DO NOT write all tests first, then all implementation.** This is "horizontal slicing" - treating RED as "write all tests" and GREEN as "write all code."

This produces **crap tests**:

- Tests written in bulk test _imagined_ behavior, not _actual_ behavior
- You end up testing the _shape_ of things (data structures, function signatures) rather than user-facing behavior
- Tests become insensitive to real changes - they pass when behavior breaks, fail when behavior is fine
- You outrun your headlights, committing to test structure before understanding the implementation

**Correct approach**: Vertical slices via tracer bullets. One test → one implementation → repeat. Each test responds to what you learned from the previous cycle. Because you just wrote the code, you know exactly what behavior matters and how to verify it.

```
WRONG (horizontal):
  RED:   test1, test2, test3, test4, test5
  GREEN: impl1, impl2, impl3, impl4, impl5

RIGHT (vertical):
  RED→GREEN: test1→impl1
  RED→GREEN: test2→impl2
  RED→GREEN: test3→impl3
  ...
```

## Workflow

### 1. Planning

> When invoked from `develop`, the approved blueprint already covers these confirmations
> (interface, behaviors, plan): skip the questions below and go straight to the loop.

When exploring the codebase, use the project's domain glossary so that test names and interface vocabulary match the project's language, and respect ADRs in the area you're touching.

Before writing any code:

- [ ] Confirm with user what interface changes are needed
- [ ] Confirm with user which behaviors to test (prioritize)
- [ ] Identify opportunities for [deep modules](deep-modules.md) (small interface, deep implementation)
- [ ] Design interfaces for [testability](interface-design.md)
- [ ] List the behaviors to test (not implementation steps)
- [ ] Get user approval on the plan

Ask: "What should the public interface look like? Which behaviors are most important to test?"

**You can't test everything.** Confirm with the user exactly which behaviors matter most. Focus testing effort on critical paths and complex logic, not every possible edge case.

### 2. Tracer Bullet

Write ONE test that confirms ONE thing about the system:

```
RED:   Write test for first behavior → test fails
GREEN: Write minimal code to pass → test passes
```

This is your tracer bullet - proves the path works end-to-end.

### 3. Incremental Loop

For each remaining behavior:

```
RED:   Write next test → fails
GREEN: Minimal code to pass → passes
```

Rules:

- One test at a time
- Only enough code to pass current test
- Don't anticipate future tests
- Keep tests focused on observable behavior

### 4. Refactor

After all tests pass, look for [refactor candidates](refactoring.md):

- [ ] Extract duplication
- [ ] Deepen modules (move complexity behind simple interfaces)
- [ ] Apply SOLID principles where natural
- [ ] Consider what new code reveals about existing code
- [ ] Run tests after each refactor step

**Never refactor while RED.** Get to GREEN first.

## Checklist Per Cycle

```
[ ] Test describes behavior, not implementation
[ ] Test uses public interface only
[ ] Test would survive internal refactor
[ ] Code is minimal for this test
[ ] No speculative features added
```

## When NOT to use

- Throwaway spikes and prototypes (they live in the scratchpad and get deleted).
- Purely mechanical changes with no new behavior (renames, type-only migrations) — the existing suite is the contract.
- Behavior-preserving refactors — use the existing tests; add characterization tests only where coverage is missing.

## Common Rationalizations

| Rationalization | Reality |
|---|---|
| "This is too simple to need a test" | Simple code breaks too; the test costs a minute and pins the behavior for the next refactor. |
| "I'll write the tests after, it's faster" | Tests written after the code test what you built, not what was asked — and they never see a RED. |
| "I'll write all the tests now and implement after" | Horizontal slicing: tests of imagined behavior that pass when it breaks. One test → one implementation. |
| "Mocking this internal collaborator is easier" | It couples the test to the implementation; mock only at system boundaries ([mocking.md](mocking.md)). |
| "It's RED, I'll tidy the code a bit while I'm here" | Never refactor while RED — you lose the signal that tells you which change broke what. |

## Red Flags

- A new test **passes on its first run** — you never saw the RED, so you don't know it can fail. Break the code on purpose or fix the test.
- A test fails for the wrong reason (import/compile error, missing fixture) and you move on to GREEN.
- A test reaches into private methods, internal state or the database instead of the public interface.
- Several tests were written before any implementation.
- An expectation was changed to reach GREEN. Change it only when it contradicts the agreed behavior, and see it RED again.
- An internal rename makes tests fail while behavior is unchanged.

## Verification

- [ ] Every new behavior has a test that was seen failing for the right reason (RED output observed)
- [ ] All tests pass through public interfaces; mocks only at boundaries
- [ ] The full suite at the touched level is green after the last refactor step
