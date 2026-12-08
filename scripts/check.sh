#!/usr/bin/env bash
# Repo self-check: skill/agent front-matter, SKILL.md size, relative links, trigger evals,
# shell syntax and the bundled test scripts. Bash 3.2 compatible (macOS default).
# Usage: scripts/check.sh        exit 0 = clean (warnings allowed), 1 = at least one error
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 2

errors=0
warnings=0
err()  { echo "ERROR: $*"; errors=$((errors + 1)); }
warn() { echo "WARN:  $*"; warnings=$((warnings + 1)); }

MAX_LINES=150
MAX_DESC=1024

# Print the value of a front-matter key (first `---` block only).
fm_value() {
  perl -ne '
    BEGIN { $key = shift @ARGV }
    if ($. == 1) { exit unless /^---\s*$/; next }
    exit if /^---\s*$/;
    if (/^\Q$key\E:\s*(.*?)\s*$/) { print $1; exit }
  ' "$2" "$1"
}

echo "== Skills"
for dir in skills/*/; do
  dir="${dir%/}"
  skill="$(basename "$dir")"
  file="$dir/SKILL.md"
  if [ ! -f "$file" ]; then err "$dir has no SKILL.md"; continue; fi
  if [ "$(head -n 1 "$file")" != "---" ]; then err "$file: missing front-matter"; continue; fi
  name="$(fm_value "$file" name)"
  desc="$(fm_value "$file" description)"
  [ "$name" = "$skill" ] || err "$file: name '$name' does not match folder '$skill'"
  if [ -z "$desc" ]; then
    err "$file: empty or missing description"
  else
    len="$(printf '%s' "$desc" | perl -CS -ne 'print length')"
    [ "$len" -le "$MAX_DESC" ] || err "$file: description is $len chars (max $MAX_DESC)"
  fi
  lines="$(wc -l < "$file" | tr -d ' ')"
  [ "$lines" -le "$MAX_LINES" ] || warn "$file: $lines lines (ceiling $MAX_LINES; move detail to a sibling file)"
done

echo "== Agents"
for file in agents/*.md; do
  [ -e "$file" ] || continue
  agent="$(basename "$file" .md)"
  name="$(fm_value "$file" name)"
  [ "$name" = "$agent" ] || err "$file: name '$name' does not match file name '$agent'"
  [ -n "$(fm_value "$file" description)" ] || err "$file: empty or missing description"
done

echo "== Relative links"
links="$(mktemp)"
# Outside fenced code blocks and inline code: every [text](target) that is not a URL or a
# pure anchor must resolve to an existing path, relative to the file that holds it.
while IFS= read -r md; do
  perl -ne '
    if (/^\s*(```|~~~)/) { $fence = !$fence; next }
    next if $fence;
    s/`[^`]*`//g;
    while (/\]\(([^)\s]+)(?:\s+"[^"]*")?\)/g) {
      my $t = $1;
      next if $t =~ m{^(?:[a-z][a-z0-9+.-]*:|#|<)}i;
      $t =~ s/#.*$//;
      print "$.\t$t\n" if length $t;
    }
  ' "$md" | while IFS="$(printf '\t')" read -r lineno target; do
    base="$(dirname "$md")"
    case "$target" in
      /*|~*) echo "ERROR: $md:$lineno: absolute link '$target' (use a relative path)"; continue ;;
    esac
    [ -e "$base/$target" ] || echo "ERROR: $md:$lineno: broken link '$target'"
  done
done < <(find . -name '*.md' -not -path './.git/*' -not -path './node_modules/*' | sort) \
  > "$links" 2>&1
if [ -s "$links" ]; then
  cat "$links"
  errors=$((errors + $(grep -c '^ERROR' "$links")))
fi
rm -f "$links"

echo "== Trigger evals"
for file in skills/*/evals/triggers.json; do
  [ -e "$file" ] || continue
  out="$(perl -MJSON::PP -e '
    local $/; open my $fh, "<", $ARGV[0] or die "cannot open\n";
    my $d = eval { JSON::PP->new->decode(<$fh>) } or do { print "invalid JSON: $@"; exit };
    ref $d eq "ARRAY" or do { print "top level must be an array"; exit };
    my ($yes, $no) = (0, 0);
    for my $i (0 .. $#$d) {
      my $c = $d->[$i];
      ref $c eq "HASH" && defined $c->{query} && !ref $c->{query} && length $c->{query}
        or do { print "case $i: missing query"; exit };
      JSON::PP::is_bool($c->{should_trigger})
        or do { print "case $i: should_trigger must be true or false"; exit };
      $c->{should_trigger} ? $yes++ : $no++;
    }
    print "needs at least one should_trigger true and one false" unless $yes && $no;
  ' "$file")"
  [ -z "$out" ] || err "$file: $out"
done

echo "== Shell syntax"
while IFS= read -r sh; do
  bash -n "$sh" 2>/dev/null || err "$sh: bash -n failed"
done < <(find . -name '*.sh' -not -path './.git/*' -not -path './node_modules/*' | sort)

echo "== Bundled tests"
for t in hooks/test-git-guardrails.sh skills/create-pr/scripts/test-scan-staged.sh; do
  [ -e "$t" ] || { err "$t: missing"; continue; }
  if out="$(bash "$t" 2>&1)"; then
    echo "ok:    $t"
  else
    echo "$out" | tail -n 20
    err "$t failed"
  fi
done

echo
echo "$errors error(s), $warnings warning(s)"
[ "$errors" -eq 0 ]
