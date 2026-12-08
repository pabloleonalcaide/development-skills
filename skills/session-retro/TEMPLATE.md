# Retro note template

Path, filename, title and language come from the **Settings** in [SKILL.md](SKILL.md) (or the
local overlay). Write the headings and field labels in the note's language; the frontmatter keys
and values (`type`, `status`, `period`) stay in English, because `/retro` reads them.

```markdown
---
title: Session retro YYYY-MM-DD → YYYY-MM-DD
date: YYYY-MM-DD
session: session-retro
type: retro
status: pending          # pending → in-review → reviewed (only /retro changes it)
period: YYYY-MM-DD..YYYY-MM-DD
---

## Summary

3–5 lines: number of sessions, projects, friction metrics (corrections, rejections,
interruptions, compactions) and comparison with the previous retro if there is one.

## Rule proposals

### R1 · <short title phrased as a rule>
- **Kind:** sensor | discoverability | guide.
- **Observed problem:** what happened and why it is friction.
- **Evidence:** session ids + short quote («…»). At least 2 sessions, or 1 if the cost was high.
- **Proposal:** target (`~/.claude/CLAUDE.md` · skill `<name>` · memory of `<project>` ·
  hook/permission in settings · lint rule or test in `<repo>`) and the exact text to add or
  change (code block or diff).
- **Check (sensors only):** passes on the current code because «…»; fails on the mistake
  because «…»; prints «what to do instead».
- **Confidence:** high | medium | low — and what would lower it.
- **Related current rules:** the existing rule that already covers or clashes with this, or «none».

## Learning for you

### A1 · <pattern in how you work>
- **Pattern:** what you (not the agent) do that causes friction or wastes something.
- **Evidence:** ids + quotes.
- **Practical suggestion:** something you can try next week.
- **Confidence:** high | medium | low.

## Discarded

Signals seen and not turned into a proposal (false positives, isolated cases, previously
rejected without new evidence), one line each.

## Decisions

_Pending review with /retro._
```

Rules: 3–7 items in total between R and A; fewer and solid beats many and weak. Each item
must be independently decidable. Number items so /retro can refer to them (R1, A2…).
