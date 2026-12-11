---
name: analyze
description: Produce a verified findings report on a codebase question — an audit, an investigation, "how does X really work", "where are we exposed to Y" — where every claim carries file:line evidence and survives blind adversarial verification. No production code and no PR. Use when the user asks to analyze, audit or investigate part of a codebase and wants a report as the deliverable, or when /develop routes an analysis task here. Not for a quick question about the code (just answer it) or for a broken behaviour (that is diagnose).
---

# analyze

Audit / investigation, no production code. Exit = **verified findings report, no PR.**

The process is `develop`'s discovery without the build: no blueprint, no seams, no hardening. A
claim that hasn't survived an independent read is reported as a hypothesis, never a conclusion.

## When NOT to use

- A question with a short answer in the code — answer it; a report is for when the report is the deliverable.
- Something is broken or regressed — that is `diagnose` (or `develop`'s bugfix branch).
- Inside a subagent: verification dispatches its own subagents from the main conversation.

## Process

1. **Confirm the scope in one line** — the question, its boundaries, what is out.
2. **Discovery at full depth** — parallel `Explore`/`Plan` agents by subsystem. Greps cover every
   source extension in play (a single-extension sweep hides callers). Read the ticket, if any,
   before memory; what comes from memory is a premise to verify, not a finding.
3. **Gather findings**, each with concrete evidence (`file:line`). No claim without a location.
4. **Blind adversarial verification (the exit gate).** For each material finding, dispatch a
   fresh agent with **the artifact and a neutral question — never the claim**, per
   [BLIND-DISPATCH.md](../develop/BLIND-DISPATCH.md).
   - It reaches the same conclusion independently → **✅ verified**.
   - It reaches a different one → reconcile against the code yourself; if still unresolved,
     **⚠️ hypothesis**, never a conclusion.
   - At most **3 cycles** per finding.
5. **Write the report** from [REPORT.md](REPORT.md): context · findings (with evidence and
   verdict) · risks · **actionable recommendation** (not just description).
6. **Where it goes.** Born from a tracker task → post the report there (comment/doc). Loose
   exploration → keep it in the scratchpad; the user decides whether to upload it. Never a PR.
7. **If work falls out**, list candidate tasks and offer `/to-tickets` (or `/develop` for one).

## Common Rationalizations

| Rationalization | Reality |
|---|---|
| "I'll tell the verifier what I found, it's quicker" | Told the conclusion, a verifier anchors: it confirms it, or contradicts it for the sake of it. Artifact and a neutral question only. |
| "The finding is obvious, no need to verify it" | Obvious findings are the ones that turn out to have a caller in another file type. Verify the material ones. |
| "The report describes the problem well" | A report without an actionable recommendation leaves the reader where they started. |

## Red Flags

- A claim in the report with no `file:line`.
- A verifier prompt that states the finding.
- **Doubt theater**: several verification cycles with substantive objections and none classified
  as actionable — stop and report the finding as unresolved.
- Production code changed during an analysis.

## Verification

- [ ] Every finding cites evidence and carries a verdict (✅ verified / ⚠️ hypothesis)
- [ ] Each material finding went through blind verification
- [ ] The recommendation names concrete next steps; tasks offered if work falls out
