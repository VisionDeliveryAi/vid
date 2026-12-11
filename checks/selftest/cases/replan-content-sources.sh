#!/bin/sh
# Purpose: selftest case — the proposal's content holds the files it reads at its target (BL-B1 R5.1, R3.2). On the form fixture's
# toy (fixtures/form.sh), S02 posted as #N2; ROW-021 added and committed (pending); the analysis of a candidate putting it in a new
# step S06 keeps .vid/next/proposal/content with an `at <path>` line for each file it reads at its target, BASELINE.md (an export
# source) among them, and none for the issue form issue-form: names (SP-F69 hotfix: the form is in no fingerprint). A commit changing BASELINE.md alone, analysed again with the same
# candidate, changes `replan.sh content`'s fingerprint. A commit changing the issue form alone makes the proposal stale naming the
# files it reads at HEAD, and the stale line never says the yes stands. BL-B1 line check (R5.1, one shared list): github.sh's export
# loop reads lib.sh's $EXPORTP and writes out none of its paths. Env: CHECKS.
# selftest-reads: the files checks/github.sh, checks/lib.sh — the scripts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-content-sources: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
# R5.1: the export's paths are one list, lib.sh's EXPORTP; github.sh's export loop reads it and holds no copy of it
awk '/^  for p in / { f = 1 } f { print } f && /^  done$/ { exit }' "$CHECKS/github.sh" > "$T/loop"
EP=$(sed -n "s/^EXPORTP='\(.*\)'\$/\1/p" "$CHECKS/lib.sh"); [ -n "$EP" ] || fail 'lib.sh holds no EXPORTP list'
head -n 1 "$T/loop" | grep -qF '"$EXPORTP"' || { cp "$T/loop" "$T/out"; fail "github.sh's export loop does not read lib.sh's \$EXPORTP"; }
for x in $(printf '%s\n' "$EP" | tr ' ' '\n'); do ! grep -qF "$x" "$T/loop" || { cp "$T/loop" "$T/out"; fail "github.sh's export loop writes out $x, a copy of the list"; }; done
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-021 landed'
SL=$(git rev-parse --short HEAD)   # the evidence the candidate's changes name, whatever HEAD is
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
analyse() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; C=$T/cand; rm -rf "$C"; mkdir -p "$C"
  blk | sed -e '/^step S05 /{p;s/.*/step S06 | name: the day of the last digest | modules: digest | builds-on: S02 | rows: ROW-021 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 | -/;}' > "$C/block"
  printf 'S06\tscope-change\tcommit:%s\tROW-021 is built and tested in a step of its own\n' "$SL" > "$C/changes"
  printf 'trigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\n' "$N2" > "$C/left"
  printf 'none\n' > "$C/review"; pt_placed "$C/placement"
  sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail "the analysis was refused ($1)"; }
fp() { sh "$CHECKS/replan.sh" content > "$T/cn" 2> "$T/out" || fail 'replan.sh content failed'; git hash-object "$T/cn" | cut -c1-12; }
analyse 'the first'
P=.vid/next/proposal; cp "$P/content" "$T/out"
grep -q "^at BASELINE.md${TB}[0-9a-f]\{12\}\$" "$P/content" && ! grep -q "^at forms/issue.md${TB}" "$P/content" ||
  fail 'the first analysis keeps no `at` line for BASELINE.md, an export source, or keeps one for the issue form'
F0=$(fp)
printf '\n## A later note\n\nthe toy owner chose one more thing\n' >> BASELINE.md; g commit -qam 'BASELINE.md changed alone'
analyse 'BASELINE.md changed'; F1=$(fp)
[ "$F1" != "$F0" ] || fail "a change to BASELINE.md at a new target leaves the fingerprint as it was ($F0)"
printf '\nThe toy team adds one line to its form.\n' >> forms/issue.md; g commit -qam 'the issue form changed alone'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
sh "$CHECKS/replan.sh" ready > "$T/rd" 2>&1 || { cp "$T/rd" "$T/out"; fail 'replan.sh ready failed'; }; cp "$T/rd" "$T/out"
grep -q "^apply${TB}analyse${TB}.*the files the proposal reads at HEAD changed.*this may change the proposal" "$T/rd" || fail 'a change to the issue form alone does not make the proposal stale naming the files it reads'
! grep -q 'your yes stands' "$T/rd" || fail 'a change to the issue form alone says the yes stands'
exit 0
