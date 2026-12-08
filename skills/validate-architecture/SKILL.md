---
name: validate-architecture
description: Validate hexagonal-architecture rules — layer dependency direction, bounded-context isolation, required decorators and, on request, design-quality checks. Use when reviewing code structure, checking layer dependencies, or before committing changes in projects with domain/use-cases/infrastructure layers. Run by /develop's hardening (dependency rules only) in such repos.
---

# Architecture Validator

Validates hexagonal architecture rules: layer dependency direction, bounded context isolation, and optionally deeper design quality checks.

Works with any project that follows `domain/`, `use-cases/`, `infrastructure/` layer structure. Reads `.ai-context/` when available to enrich validation with project-specific rules.

## When NOT to use

- The repo has no `domain/`, `use-cases/`, `infrastructure/` layers: the rules have nothing to
  classify. Use `/develop`'s Standards review against `.ai-context/` instead.
- General code-quality or smell review: that is the Standards reviewer and `SMELL-BASELINE.md`.
- Non-TypeScript code: the scope and the import checks assume `.ts`.

## Usage

Accepts an optional argument:

- **No argument**: Validates modified `.ts` files from `git status` (excludes tests)
- **File path**: Validates that single file
- **Directory**: Validates all `.ts` files in that directory (excludes tests)
- **A base ref** (`--base <ref>`, as `/develop` passes it): validates the `.ts` files changed in
  `git diff --name-only <ref>...HEAD` (excludes tests and deletions)

**Non-interactive mode.** When another skill runs this one (e.g. `/develop` phase E.2), run
steps 1–4 and 7 only: skip the question in step 5 and the judgment rules. The caller treats
CRITICAL and ERROR as findings to fix; it never stops the flow to ask.

## Validation Process

### Step 1: Determine files to validate

If no argument:
```bash
git status --short | grep '\.ts$' | grep -v '\.test\.ts$'
```
Parse the output to extract file paths. Skip files with deletion status (`D` prefix) since they no longer exist on disk.

With `--base <ref>`: `git diff --name-only --diff-filter=d <ref>...HEAD -- '*.ts'`, minus tests.

Otherwise use the argument as file or directory scope.

### Step 2: Read .ai-context/ (if exists)

Check whether the project's working directory contains an `.ai-context/` directory. If found, scan its markdown files and extract:

- **Bounded contexts**: from `architecture.md` or `product_context.md` -- look for directory lists described as "contexts" or "subdomains"
- **Required decorators**: from `architecture-patterns.md` -- look for "MUST have" patterns tied to layer directories
- **Infrastructure naming conventions**: class prefixes/suffixes mentioned in architecture docs

See `rules-reference.md` > ".ai-context/ Enrichment Guide" for full extraction details.

If `.ai-context/` does not exist, skip this step and apply only generic hexagonal rules.

### Step 3: Classify each file by layer

Based on file path:

| Path contains | Layer |
|---|---|
| `/domain/` (not `/cross-cutting/domain/`) | domain |
| `/use-cases/` | application |
| `/infrastructure/` | infrastructure |
| `/controllers/` | presentation |
| `/cross-cutting/domain/` | cross-cutting-domain |
| `/cross-cutting/infrastructure/` | cross-cutting-infrastructure |

Files that don't match any pattern are excluded from layer-specific rules.

### Step 4: Execute dependency rules

Run rules D1-D4 from `rules-reference.md`. These are deterministic, grep-based, and fast.

| Rule | Severity | Always runs? |
|---|---|---|
| D1: Domain must not import use-cases/infrastructure | CRITICAL | Yes |
| D2: Use-cases must not import concrete infrastructure | CRITICAL | Yes |
| D3: Bounded context isolation | ERROR or CRITICAL | Yes (severity depends on .ai-context/) |
| D4: Required decorators | ERROR | Only with .ai-context/ |

See `rules-reference.md` for detailed check logic and examples for each rule.

### Step 5: Ask about deep validation (interactive only)

After dependency rules complete, ask the user:

> Dependency validation complete. Do you also want to validate design rules? This requires reading each file in detail:
> - **Business logic in use cases**: detect logic that should live in domain
> - **Anemic models**: entities without behavior (only getters/setters)
> - **State changes without domain events**: mutations that don't register events
>
> Consumes more tokens but ensures better architectural quality.

### Step 6: Execute judgment rules (if accepted)

Run rules J1-J3 from `rules-reference.md`. All are WARNING severity -- recommendations, not blockers.

### Step 7: Generate report

Use the layout in [REPORT.md](REPORT.md): scope, CRITICAL / ERROR / WARNING sections (only
those with findings), then the summary counts.

## Common Rationalizations

| Rationalization | Reality |
|---|---|
| "The import is only a type, it doesn't count" | A type import still couples the layer to the concrete module; D1/D2 apply. |
| "It's a cross-cutting helper, any layer may use it" | Only `/cross-cutting/domain/` is layer-neutral; cross-cutting infrastructure is still infrastructure. |
| "No `.ai-context/`, so D3 is just a guess" | The heuristic still runs; report its findings as ERROR, not CRITICAL, and say it was a heuristic. |

## Red Flags

- A CRITICAL reported without the file, the line and the import.
- Judgment rules (J1–J3) run in non-interactive mode, or reported as blockers.
- A file classified by its name instead of its path.

## Verification

- [ ] Scope stated (source and file count); deleted files excluded.
- [ ] Every violation carries file:line, the offending import and where it should come from.
- [ ] Severities follow `rules-reference.md`; the summary counts match the listed findings.

## Tips for Accurate Validation

1. **Read full context**: Don't just grep -- read the file to understand intent when checking judgment rules.
2. **Be specific**: Point to exact line numbers when possible.
3. **Provide actionable suggestions**: Show what the correct import or pattern should look like.
4. **Reference documentation**: Link to `.ai-context/` sections when available, or cite "Hexagonal Architecture" generic rules.
5. **Prioritize severity**: Critical blocks, errors should fix before merge, warnings are recommendations.
