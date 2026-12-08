#!/usr/bin/env bash
# Tests for git-guardrails.pl: each case feeds a PreToolUse JSON and checks deny/allow.
set -u
hook="$(cd "$(dirname "$0")" && pwd)/git-guardrails.pl"
fail=0

check() { # $1 expected (deny|allow), $2 command
  out=$(jq -nc --arg c "$2" '{tool_name:"Bash", tool_input:{command:$c}}' | perl "$hook")
  got=allow; grep -q '"deny"' <<<"$out" && got=deny
  if [ "$got" = "$1" ]; then echo "ok   $1  $2"; else echo "FAIL expected $1, got $got: $2"; fail=1; fi
}

check deny  'git add -A'
check deny  'git add --all'
check deny  'cd repo && git add -Av'
check allow 'git add src/a.ts src/b.ts'
check allow 'git add .'
check deny  'git push --force'
check deny  'git push -f origin main'
check deny  'git push origin +main'
check allow 'git push --force-with-lease'
check allow 'git push -u origin HEAD'
check deny  'git commit --no-verify -m "x"'
check deny  'git commit -n -m "x"'
check deny  'git -C /tmp/r push --no-verify'
check allow 'git commit -m "docs: explain why --no-verify is banned"'
check allow "git commit -m 'never git add -A'"
check allow $'git commit -F - <<EOF\nfix: stop using --no-verify and git push --force\nEOF'
check deny  'git commit --no-gpg-sign -m x'
check deny  'git -c commit.gpgsign=false commit -m x'
check deny  'git config commit.gpgsign false'
check allow 'git config user.name x'
check allow 'echo "git push --force"'
check allow 'grep -- --no-verify README.md'
check allow 'gitk --all'
check deny  'FOO=1 git push --force'
check allow 'ls -la # git add -A'

exit $fail
