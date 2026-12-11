# Downstream data notice

The message sent to whoever consumes the persisted data a change touches (analytics, data
pipelines, other services reading the same store). Canonical for both callers:
[SKILL.md](SKILL.md) step 4 (expand and contract) and `develop`'s data-impact checkpoint.

## When

- The diff changes the shape of persisted data. Which paths count (schemas, models, migrations)
  is the repo's `.ai-context/` call: decide from the diff's paths, not from memory.
- In an expand/contract migration: at **expand** (step 1) and at **contract** (step 5).

## Content

- **Where**: collections or tables, and fields, named as they appear in storage (not as the
  code names them).
- **What**: each field added / renamed / retyped / deleted.
- **Existing records**: backfilled (when, how to tell it finished) or left as they are.
- **Step**: for an expand/contract migration, which step this is and what comes next.

## Sending it

The user approves the draft before it goes out. Send it to the consumers and channel the repo
documents; if it names none, ask once. If there is nowhere to send it yet, park it and list it
under **Pending** in the closing.
