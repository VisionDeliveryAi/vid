#!/bin/sh
# Purpose: selftest case — each slow command says first how long it should take (BL-B1 R7). lib.sh's one helper, took: with no
# .vid/tw/took, `took say` prints `expected: no earlier one to go by`; `took add analysis 125` keeps `analysis TAB 125 TAB <at>`, and
# `took say analysis 1` then prints `expected: about 3 min (the last one took 125 s)`; an amendment of three tickets at 50 s each
# says its total, about 3 min; a count of 0 prints nothing. On the form fixture's toy (fixtures/form.sh), S02 posted: `github.sh
# tw-hand publish S03` says first it has no earlier one to go by and keeps a `publish` line; a re-plan analysis says its line first;
# with ROW-012 reworded, `replan.sh own` says first it has no earlier one, keeps an `own` line and writes no .vid/next/proposal/took;
# with ROW-013 reworded, the next own proposal's first line gives the seconds the last one took. The call's `proposal due` line
# (next-move.sh duep) reads .vid/tw/took's newest own line: `took add own 373` makes it say 373 seconds. BL-B1 line check (R7): an
# analysis records its own time: with ROW-021 added, an analysis whose candidate puts it in a new step S06 keeps its proposal and
# an `analysis TAB <seconds> TAB <at>` line in .vid/tw/took. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "took-expected: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
# lib.sh's helper, in a folder of its own
mkdir -p "$T/u"; tk() { ( cd "$T/u" && HERE=$CHECKS && . "$CHECKS/lib.sh" && took "$@" ); }
[ "$(tk say analysis 1)" = 'expected: no earlier one to go by' ] || fail "with no record, took say does not say it has no earlier one: $(tk say analysis 1)"
tk add analysis 125; grep -Eq "^analysis${TB}125${TB}[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z\$" "$T/u/.vid/tw/took" || { cat "$T/u/.vid/tw/took" > "$T/out"; fail 'took add keeps no `analysis TAB 125 TAB <at>` line'; }
[ "$(tk say analysis 1)" = 'expected: about 3 min (the last one took 125 s)' ] || fail "after one run, took say does not give its time: $(tk say analysis 1)"
tk add amend 50; [ "$(tk say amend 3)" = 'expected: about 3 min (the last one took 50 s)' ] || fail "an amendment of three tickets does not say its total: $(tk say amend 3)"
[ -z "$(tk say amend 0)" ] || fail 'a count of 0 prints a line'
# the toy
fm_toy "$T/toy" || fail 'the toy could not be made'; printf 'none\n' > "$T/none"
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
RC=0; CLAUDE_CODE_SESSION_ID=took-case sh "$CHECKS/github.sh" tw-hand publish S03 --words 'Yes, publish S03' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "tw-hand publish S03 exited $RC"
[ "$(sed -n 1p "$T/out")" = 'expected: no earlier one to go by' ] || fail 'a publish does not say first it has no earlier one to go by'
grep -q "^publish$TB[0-9][0-9]*$TB" .vid/tw/took || fail 'the publish kept no publish line in .vid/tw/took'
mkdir -p "$T/nc"; RC=0; sh "$CHECKS/replan.sh" analyse --candidate "$T/nc" > "$T/out" 2>&1 || RC=$?
[ "$(sed -n 1p "$T/out")" = 'expected: no earlier one to go by' ] || fail "the analysis does not say first what it should take"
reword() { sed "s/$1/$2/" INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md; ! git diff --quiet -- INVENTORY.md || fail "the row could not be reworded ($1)"; g commit -qam "$3"; }
reword 'at the stated size of 10,000 active jobs' 'at the stated size of 20,000 active jobs' 'ROW-012 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail "the apply's own proposal could not be made"
[ "$(sed -n 1p "$T/out")" = 'expected: no earlier one to go by' ] || fail 'the first own proposal does not say first it has no earlier one to go by'
S=$(awk -F'\t' '$1 == "own" { s = $2 } END { print s }' .vid/tw/took); [ -n "$S" ] || fail 'the own proposal kept no own line in .vid/tw/took'
[ ! -e .vid/next/proposal/took ] || fail 'the retired .vid/next/proposal/took is still written'
reword 'leaves the listings as one read does' 'leaves the listings just as one read does' 'ROW-013 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed after ROW-013'; }
sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail "the second own proposal could not be made"
sed -n 1p "$T/out" | grep -Eqx "expected: about [0-9]+ min \\(the last one took $S s\\)" || fail "the second own proposal does not say first what the last one took ($S s)"
# duep: the call's question reads the newest own line
reword 'at the stated size of 20,000 active jobs' 'at the stated size of 30,000 active jobs' 'ROW-012 reworded again'
printf 'own\t373\t%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/tw/took
CLAUDE_CODE_SESSION_ID=took-case; export CLAUDE_CODE_SESSION_ID; HOME=$T/home; export HOME; mkdir -p "$HOME"
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
RC=0; sh "$CHECKS/next-move.sh" call > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the call exited $RC"
grep '^proposal due' "$T/out" | grep -q 'the last one took 373 seconds' || fail "the call's proposal due line does not read .vid/tw/took's newest own line"
# R7: an analysis that keeps its proposal records its own time
awk '{ print } /^ROW-020 / && !d { print "ROW-021 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day. | REQ-001 | owed: spec-only — first stage | origin: REQ-001"; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-021 landed'; SL=$(git rev-parse --short HEAD)
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed before the analysis'
C=$T/cand; mkdir -p "$C"
awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md |
  sed -e '/^step S05 /{p;s/.*/step S06 | name: the day of the last digest | modules: digest | builds-on: S02 | rows: ROW-021 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-021 | -/;}' > "$C/block"
printf 'S06\tscope-change\tcommit:%s\tROW-021 is built and tested in a step of its own\n' "$SL" > "$C/changes"
printf 'trigger\tnot-taken #%s\tthe team takes it in its own time; no plan change helps it\n' "$N2" > "$C/left"
printf 'none\n' > "$C/review"; pt_placed "$C/placement"
NA=$(grep -c "^analysis$TB" .vid/tw/took || :)
sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis of ROW-021 in S06 was refused'
[ -s .vid/next/proposal/target ] || fail 'the analysis kept no proposal'
[ "$(grep -Ec "^analysis$TB[0-9]+$TB[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z\$" .vid/tw/took)" = $((NA + 1)) ] || { cat .vid/tw/took > "$T/out"; fail 'the analysis kept no analysis line of its own in .vid/tw/took'; }
exit 0
