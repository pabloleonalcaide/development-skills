# Staging part of a file without `git add -p`

`git add -p` is interactive and unavailable to an agent. Two non-interactive ways to stage only
some of a file's changes. Open this file only when one file holds changes for two commits.

## A · Stage a prepared version of the file (whole-file control)

Write the version you want committed to a temp file outside the repo, then point the index at it.
The working tree keeps all your changes.

```bash
blob=$(git hash-object -w /tmp/part.ts)                 # store the prepared content
git update-index --cacheinfo 100644,"$blob",src/part.ts  # stage it under the real path
git diff --cached src/part.ts                             # check: only the first topic
```

Use `100755` for executable files. After committing, `git diff src/part.ts` shows the rest.

## B · Apply a trimmed patch to the index (hunk control)

```bash
git diff -U0 src/part.ts > /tmp/all.patch   # every hunk
# copy /tmp/all.patch to /tmp/first.patch and delete the hunks for the second topic
git apply --cached --unidiff-zero /tmp/first.patch
git diff --cached src/part.ts               # check before committing
```

Prefer A when hunks interleave; B when they are cleanly separated.

## Always

- `git diff --cached` before each commit; `git diff` after, to see what is left.
- Run `scripts/scan-staged.sh` on each partial staging, as on a full one.
- Never `git stash` or `git checkout -- <file>` to get there: both can lose the other topic.
