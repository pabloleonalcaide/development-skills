# Report format

The layout of step 7's report. Omit a severity section that has no findings.

```
Validating architecture...

Scope: [N] files ([source: git status / file argument / directory argument])
Project: [project name] | .ai-context: [detected/not detected]
Bounded contexts: [list or "auto-detected via heuristic"]

---

[If CRITICAL violations:]
CRITICAL ([count])

  1. [Title]
     File: [path]:[line]
     Import: [what it imports] -> [where it should import from]
     Reference: [.ai-context/ section or "Hexagonal Architecture - dependency rule"]

[If ERROR violations:]
ERROR ([count])
  [same format]

[If judgment rules ran and WARNING violations found:]
WARNING ([count])
  [same format with recommendation instead of mandatory fix]

---

SUMMARY
  Passed: [N] files
  Critical: [N] | Error: [N] | Warning: [N]

[If critical > 0:]
  Fix critical violations before proceeding

[If all clean:]
  Architecture validated successfully.
```
