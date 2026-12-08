#!/usr/bin/env bash
# Tests for scan-staged.sh against a throwaway repo. Run: bash test-scan-staged.sh
set -u
scan="$(cd "$(dirname "$0")" && pwd)/scan-staged.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp" && git init -q && git config user.email t@t && git config user.name t
printf 'base\n' > a.txt && git add a.txt && git commit -qm init
fail=0

expect() { # $1 name, $2 expected exit, $3 expected substring in output ("" = none)
  out=$(bash "$scan" "${extra[@]+"${extra[@]}"}" 2>&1); code=$?
  if [ "$code" != "$2" ] || { [ -n "$3" ] && ! grep -qF -- "$3" <<<"$out"; }; then
    echo "FAIL $1 (exit $code)"; echo "$out" | sed 's/^/     /'; fail=1
  else
    echo "ok   $1"
  fi
  git reset -q; git checkout -q -- . 2>/dev/null; git clean -qfd
  extra=()
}
extra=()

# Fixtures are assembled at run time so the scanner never flags this file itself.
HOME_DIR="/Us""ers/someone"
AWS="AKIA""ABCDEFGHIJKLMNOP"
PW="hunter2""hunter2"

printf 'base\nconst x = 1\n' > a.txt; git add a.txt
expect "clean change" 0 ""

printf 'TOKEN=abc\n' > .env; git add -f .env
expect "staged .env" 1 ".env · sensitive file"

printf 'X=\n' > .env.example; git add .env.example
expect ".env.example allowed" 0 ""

printf 'base\nconst p = "%s/dev/repo/file.ts"\n' "$HOME_DIR" > a.txt; git add a.txt
expect "user home path, line number" 1 "a.txt:2 · user home path"

printf 'base\nkey = "%s"\n' "$AWS" > a.txt; git add a.txt
expect "aws key" 1 "aws access key"

printf 'base\nconst password = "%s"\n' "$PW" > a.txt; git add a.txt
expect "hard-coded password" 1 "hard-coded credential"

printf 'base\nconst password = process.env.DB_PASSWORD\n' > a.txt; git add a.txt
expect "password from env is fine" 0 ""

printf 'base\nconst u = "https://grafana.internal.example/x"\n' > a.txt; git add a.txt
extra=('internal\.example')
expect "custom internal host pattern" 1 "custom pattern"

printf 'base\n' > a.txt; git rm -q --cached a.txt 2>/dev/null; git add a.txt
expect "deletion only" 0 ""

exit $fail
