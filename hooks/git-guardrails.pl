#!/usr/bin/env perl
# PreToolUse(Bash) hook: deny git commands that bypass the repo's safety nets or throw away
# uncommitted work, and ask before merging a pull request.
#   git add -A / --all          → stage specific files
#   git push --force / -f / +ref → --force-with-lease
#   --no-verify, git commit -n  → let the hooks run and fix what they report
#   --no-gpg-sign, *.gpgsign=false → keep signing on
#   git reset --hard             → --keep, which aborts if it would lose changes
#   git checkout . / restore .   → name the files (git checkout -- <file> is allowed)
#   git clean -f                 → list with -n, then name the paths (git clean -f <path> is allowed)
#   git stash drop / clear       → keep the stash
#   gh pr merge                  → asks the user
# Heredoc bodies, quoted strings and comments are ignored, so a commit message that mentions a
# flag is not blocked. It catches slips, not someone set on getting round it.
# Input: the hook JSON on stdin. Output: a deny or ask decision as JSON, or nothing (allow).
use strict;
use warnings;
use JSON::PP;

my $raw = do { local $/; <STDIN> } // '';
my $in  = eval { decode_json($raw) } || {};
my $cmd = $in->{tool_input}{command} // '';
exit 0 unless $cmd =~ /\b(?:git|gh)\b/;

# Strip what is data, not command.
$cmd =~ s/(<<-?\s*['"]?(\w+)['"]?[^\n]*)\n.*?\n[ \t]*\2[ \t]*(?=\n|$)/$1/sg;   # heredoc bodies
$cmd =~ s/'[^']*'/''/g;                                                          # '…'
$cmd =~ s/"(?:\\.|[^"\\])*"/""/g;                                                # "…"
$cmd =~ s/(^|\s)#[^\n]*//g;                                                      # comments

my (@reasons, $merge);
for my $seg (split /&&|\|\||;|\||\n|\$\(|`|\(|\)/, $cmd) {
  $seg =~ s/^\s+|\s+$//g;
  $seg =~ s/^(?:\w+=\S*\s+)+//;                 # leading VAR=value
  $seg =~ s/^(?:sudo|command|exec|time)\s+//;
  $merge = 1 if $seg =~ /^gh\s(?:.*\s)?pr\s+merge(?:\s|$)/;
  next unless $seg =~ /^git(?:\s|$)/;
  my @w = split /\s+/, $seg;
  shift @w;                                      # git
  my @config;
  while (@w && $w[0] =~ /^-/) {                  # global options before the subcommand
    my $o = shift @w;
    if ($o eq '-C' || $o eq '--git-dir' || $o eq '--work-tree') { shift @w; next }
    if ($o eq '-c') { push @config, shift(@w) // ''; next }
  }
  my $sub  = shift(@w) // '';
  my @args = @w;
  my $has  = sub { my $re = shift; scalar grep { $_ =~ $re } @args };

  push @reasons, 'signing disabled through -c: keep commit and tag signing on.'
    if grep { /gpgsign=(false|no|off|0)\b/i } @config;
  push @reasons, 'signing disabled in git config: keep commit and tag signing on.'
    if $sub eq 'config' && "@args" =~ /\b(commit|tag)\.gpgsign\s+(false|no|off|0)\b/i;
  push @reasons, '--no-gpg-sign: keep signing on.'
    if $has->(qr/^--no-gpg-sign$/);

  if ($sub eq 'add' && $has->(qr/^(--all|-[a-zA-Z]*A[a-zA-Z]*)$/)) {
    push @reasons, 'git add -A stages everything, secrets and stray files included: stage the specific files.';
  }
  if ($sub eq 'push'
      && ($has->(qr/^(--force|-[a-zA-Z]*f[a-zA-Z]*)$/) || $has->(qr/^\+[^\s]+$/) || $has->(qr/^[^\s+:]*:?\+/))) {
    push @reasons, 'force push can drop commits on the remote: use --force-with-lease.';
  }
  if ($has->(qr/^--no-verify$/)
      || ($sub eq 'commit' && $has->(qr/^-[a-zA-Z]*n[a-zA-Z]*$/))) {
    push @reasons, 'skipping hooks (--no-verify / commit -n): let the hooks run and fix what they report.';
  }

  # Uncommitted work has no reflog: once discarded it is gone.
  my $all = $has->(qr{^(?:\./?|:/|\*)$});          # the whole tree, not named files
  if ($sub eq 'reset' && $has->(qr/^--hard$/)) {
    push @reasons, 'git reset --hard discards every uncommitted change: use git reset --keep <ref>, which aborts instead of losing them, or commit first.';
  }
  if ($sub eq 'checkout' && $all) {
    push @reasons, 'git checkout on the whole tree discards every unstaged change: name the files (git checkout -- <file>).';
  }
  if ($sub eq 'restore' && $all
      && (!$has->(qr/^(--staged|-[a-zA-Z]*S[a-zA-Z]*)$/) || $has->(qr/^(--worktree|-[a-zA-Z]*W[a-zA-Z]*)$/))) {
    push @reasons, 'git restore on the whole tree discards every unstaged change: name the files (git restore <file>).';
  }
  if ($sub eq 'clean' && $has->(qr/^(--force|-[a-zA-Z]*f[a-zA-Z]*)$/)
      && !$has->(qr/^(--dry-run|-[a-zA-Z]*n[a-zA-Z]*)$/)
      && ($all || "@args" !~ /(?:^|\s)(?!-)\S/ || $has->(qr/^(-[a-zA-Z]*e|--exclude)$/))) {
    push @reasons, 'git clean -f deletes untracked files for good: list them with git clean -n, then name the paths (git clean -f <path>).';
  }
  if ($sub eq 'stash' && @args && $args[0] =~ /^(drop|clear)$/) {
    push @reasons, "git stash $args[0] deletes stashed work: leave the stash in place.";
  }
}

if ($merge && !@reasons) {
  print encode_json({ hookSpecificOutput => {
    hookEventName            => 'PreToolUse',
    permissionDecision       => 'ask',
    permissionDecisionReason => 'git-guardrails: merging a pull request is the user\'s call.',
  } }), "\n";
  exit 0;
}
exit 0 unless @reasons;
my %seen; @reasons = grep { !$seen{$_}++ } @reasons;
my $msg = 'Blocked by git-guardrails: ' . join(' ', @reasons)
  . ' If it is really needed, ask the user to run it themselves with `! <command>`.';
print encode_json({ hookSpecificOutput => {
  hookEventName            => 'PreToolUse',
  permissionDecision       => 'deny',
  permissionDecisionReason => $msg,
} }), "\n";
exit 0;
