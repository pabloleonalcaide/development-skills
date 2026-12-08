#!/usr/bin/env bash
# Scan what is staged for things that must never be committed: env files, private keys, tokens,
# hard-coded credentials and absolute paths that carry a user name. Only ADDED lines are checked.
# Usage: scan-staged.sh [extra-regex ...]   (e.g. an internal hostname pattern from an overlay)
# Exit 0: clean. Exit 1: findings printed as  file:line · kind · excerpt. Exit 2: not a git repo.
set -u

git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 2; }

found=0
report() { printf '%s · %s · %s\n' "$1" "$2" "$3"; found=1; }

# 1. Files that should never be staged, whatever they contain.
while IFS= read -r f; do
  [ -n "$f" ] || continue
  base=${f##*/}
  case "$base" in
    .env.example|.env.sample|.env.template|.env.dist) ;;
    .env|.env.*|*.pem|*.key|*.p12|*.pfx|id_rsa|id_ed25519|credentials.json|.npmrc|.netrc)
      report "$f" "sensitive file" "staged file name" ;;
  esac
done < <(git diff --cached --name-only --diff-filter=ACMR)

# 2. Added lines: patterns of secrets and user paths.
patterns=(
  'private key|-----BEGIN [A-Z ]*PRIVATE KEY-----'
  'aws access key|AKIA[0-9A-Z]{16}'
  'github token|gh[pousr]_[A-Za-z0-9]{36,}'
  'slack token|xox[abprs]-[A-Za-z0-9-]{10,}'
  'api key (sk-)|sk-[A-Za-z0-9_-]{20,}'
  'stripe live key|(sk|rk)_live_[A-Za-z0-9]{16,}'
  'jwt|eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'
  'hard-coded credential|(password|passwd|secret|api[_-]?key|access[_-]?token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]$<{]{8,}["'"'"']'
  'user home path|/(Users|home)/[A-Za-z0-9._-]+/'
)
for extra in "$@"; do patterns+=("custom pattern|$extra"); done

file=""; line=0
while IFS= read -r l; do
  case "$l" in
    '+++ b/'*) file=${l#+++ b/}; continue ;;
    '+++ '*) file=""; continue ;;
    '@@ '*)
      hunk=${l#*+}; hunk=${hunk%% *}; line=$(( ${hunk%%,*} - 1 )); continue ;;
    '+'*)
      line=$((line + 1))
      [ -n "$file" ] || continue
      text=${l#+}
      for p in "${patterns[@]}"; do
        kind=${p%%|*}; re=${p#*|}
        if printf '%s' "$text" | grep -Eiq -- "$re"; then
          report "$file:$line" "$kind" "$(printf '%s' "$text" | sed 's/^[[:space:]]*//' | cut -c1-80)"
        fi
      done ;;
    '-'*|'\'*) ;;
    *) line=$((line + 1)) ;;
  esac
done < <(git diff --cached -U0 --no-color --diff-filter=ACMR)

if [ $found -eq 1 ]; then
  echo >&2
  echo "Unstage or fix these before committing. A false positive (e.g. a test fixture) needs the user's ok, said in the report." >&2
  exit 1
fi
exit 0
