#!/bin/sh
# Purpose: selftest case — a mark for a technical design holds the step its tests stand in, `plan.sh ready`, on the ticket writer's toy in
# GitHub auto. A step with a mark open or waiting is not ready and is said by `ready due`; every other step stays ready. Two marks of a
# step each hold it, and it is ready once both are settled. A marked test moved to another step takes the hold with it, and the step it left is
# ready of it. The step gone from the plan: its mark is listed last, holds where its test went, and can still be settled. The readiness reader is
# given no mark (`settled`), and no text hash is recorded for one. Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy and the fake gh
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "design-hold: $*" >&2; cat "$T/out" >&2 2>/dev/null; grep design .vid/plan/ready >&2; exit 1; }
tw_toy "$T/toy"; P=$CHECKS/plan.sh; RF=.vid/plan/ready
sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; tw_ready || fail 'the toy is not ready'
R() { RC=0; sh "$P" ready "$@" > "$T/out" 2>&1 || RC=$?; }
is() { s=$1; shift; R "$s"; printf '%s\n' "$@" | cmp -s - "$T/out" || fail "$s is not: $*"; }
mark() { printf 'design %s | once | tests: %s | quote: "%s" (REQ-001) | looked for: x | reaches: y | question: %s?\n' "$@" > "$T/l"; sh "$P" designs read --hand "$T/l" > "$T/out" 2>&1 || fail 'not marked'; }
change() { sh "$P" change other "$1" --trigger initial --expect 'the plan is read again' > "$T/out" 2>&1 || fail "the plan change failed: $1"; }
for s in S02 S03 S04 S05; do is $s "ready $s"; done
mark S02 'ROW-001 ROW-008' first one; K=$(awk '$4 == "design" { print $3 }' "$RF")
is S02 "open S02:$K design ROW-001 ROW-008"; [ "$RC" = 3 ] || fail "a step with an open mark exited $RC, not 3"; for s in S03 S04 S05; do is $s "ready $s"; done
R due; grep -qx 'ready-due S02' "$T/out" && ! grep -q 'S0[345]' "$T/out" || fail 'ready due does not say S02 alone of S02 to S05'
R due --states S03; awk -F'\t' -v k="$K" '$2 == "S02" && $3 == 3 && $4 == "open S02:" k " design ROW-001 ROW-008" { a = 1 } $2 == "S03" && $3 == 0 { b = 1 } END { exit !(a && b) }' "$T/out" || fail 'the states of S02 and S03 are not the held and the ready one'
# two marks of the step, one waiting
mark S02 ROW-005 second two; K2=$((K + 1)); mkdir -p .vid/decide/queue; printf '1\tt\tROW-001\tHow?\n' > .vid/decide/queue/own; R S02 settle "$K" question own:1 'asked'; [ "$RC" = 0 ] || fail 'the question was not recorded'
is S02 "waiting S02:$K own:1" "open S02:$K2 design ROW-005"; R S02 settle "$K2" none 'build it without'; [ "$RC" = 0 ] || fail 'not settled none'; is S02 "waiting S02:$K own:1"
! grep -q '^texts S02 .*REQ-001' "$RF" || fail 'a text hash was recorded for a mark'; R S02 settled; ! grep -q design "$T/out" || fail 'the readiness reader is given a mark'
# a test moved: the hold goes with it (here the mark has a test in two steps)
rdy_of() { R "$1"; grep "design\|S02:" "$T/out" > "$T/o2" || :; [ "$(cat "$T/o2")" = "$2" ] || fail "$1's marks are not: $2"; }
sed -n '/^step S02 /p' .vid/RUN-STATE.md | grep -q 'ROW-001 ROW-005' || fail "the toy's S02 is another"
pt_rs '/^step S02 /s/rows: ROW-001 /rows: /'; pt_rs '/^step S03 /s/rows: /rows: ROW-001 /'; change 'ROW-001 goes to S03'; rdy_of S03 "waiting S02:$K own:1"; rdy_of S02 "waiting S02:$K own:1"; rdy_of S04 ''
pt_rs '/^step S02 /s/ ROW-008//'; pt_rs '/^step S03 /s/rows: /rows: ROW-008 /'; change 'ROW-008 too'; rdy_of S03 "waiting S02:$K own:1"; rdy_of S02 ''
# the step gone, its rows in another under a new name: the mark listed last, held where its tests are, settled still
pt_rs 's/^step S02 /step S07 /; /^step /s/builds-on: \([^|]*\)S02/builds-on: \1S07/'; change 'S02 is S07 now'; mark S05 ROW-017 third three
sh "$P" designs > "$T/out" 2>&1 || fail 'designs failed'; [ "$(cut -d' ' -f2 "$T/out" | paste -sd ' ' -)" = 'S05 S02 S02' ] || fail 'a step the plan lacks is not last'; rdy_of S03 "waiting S02:$K own:1"
printf 't\town:1\tno\towner\t-\n' >> .vid/decide/queue/answers; rdy_of S03 "open S02:$K design ROW-001 ROW-008"
R S02 settle "$K" none 'build it without'; [ "$RC" = 0 ] || fail "a mark of a step that is gone cannot be settled ($RC)"; rdy_of S03 ''; R S02; [ "$RC" = 1 ] || fail 'a step that is gone reads'
exit 0
