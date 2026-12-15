# Posting the approved drafts

Open this only after the user said yes to posting, in this review, and chose which drafts.

1. Write the payload to a scratch file (never inline in the shell):

```json
{
  "commit_id": "<headRefOid from gh pr view>",
  "event": "COMMENT",
  "body": "<general drafts, or empty>",
  "comments": [
    { "path": "src/a.ts", "line": 42, "side": "RIGHT", "body": "<draft>" }
  ]
}
```

   - `line` is the line number in the PR's version of the file, and it must fall inside a diff
     hunk; a draft about a line outside the hunks goes into `body`, naming `path:line`.
   - A comment on a deleted line uses `"side": "LEFT"` and the base line number.
   - `event` is always `COMMENT`.

2. Post it: `gh api repos/<owner>/<repo>/pulls/<n>/reviews --input <file>`.
3. If GitHub answers 422 ("line must be part of the diff"), move that draft into `body` and
   retry once; do not drop it silently.
4. Reply with the review's `html_url` and the list of what was posted.
