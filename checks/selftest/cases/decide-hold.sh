#!/bin/sh
# Purpose: selftest case — the hold, the queue and the owner's answers (v0.26.10.24.6 R3, R4). A second run adds no count; a wait adds none; failing at two heads
# holds; missing in two reports holds; a failing row with evidence missing counts once; acceptance starts a row not held again; a held row stays held at a new
# head that passes, and in another ticket; more twice, its row going failing. accept refused on a failing row and on a row not held; each answer recorded;
# a ruled row's line, its evidence still missing, adding no count, and the ticket accepted with it; a failed test at a later head undoing accept. The queue.
# A journey's hold freed by more on its transitions. The scenes that each start from an empty record are decide-hold-scenes.sh. Env: CHECKS.
# selftest-limit: 720 s — 235 s (plugin) and 224 s (project) at a load near 13, its first measured runs (the runner's rule, ×3)
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-hold: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
rr_hold
# these scenes count a ticket's heads for its holds alone: each decision starts with no trend and no stop (a step's convergence: decide-stop.sh)
printf '#!/bin/sh\nrm -f .vid/decide/trend .vid/decide/stops\nexec sh "%s" "$@"\n' "$DS" > "$T/ds"; DS=$T/ds
# fresh: these rounds read each head on its own; KEEP=1 keeps the earlier set
fresh() { [ -n "${KEEP:-}" ] && return 0; for f in .vid/decide/pr-*.rows; do [ -f "$f" ] && awk -F'\t' -v OFS='\t' '{ $10 = 0; print }' "$f" > "$T/rw" && cat "$T/rw" > "$f"; done; return 0; }
dc() { fresh; sh "$RS" read --ticket 3 --pr 4 --head "$1" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr 4 --head "$1" > "$T/out" 2>&1 || fail 'decide failed'; }
is() { grep -q "^$1 $2" "$T/out" || fail "no line: $1 $2"; }
n() { awk -v r="$1" '$1 == r { c++ } END { print c + 0 }' .vid/decide/counts; }
# head <commit> <row=result…>: a report, every row passing but those named, with the faults proven; WK names a row whose own fault is not proven
head_() { c=$1; shift; h=$(printf %s "$c" | cut -c1-12); A=pr-4-$h-1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2\n%s' "$c" "${RL:-}")"; rr_put "$A" cases-alpha.xml "$(rr_cases "$@")"; if [ -n "${WK:-}" ]; then rr_put "$A" faults/$WK/control.txt ROW-009; rr_put "$A" faults/$WK/cases-alpha.xml "$(rr_cases "$WK=pass" ROW-009=pass)"; fi
  rr_put "$A" faults/ROW-002-T1/control.txt ROW-009; rr_put "$A" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-009=pass)"; rr_put "$A" faults/HOS-001/control.txt ROW-009; rr_put "$A" faults/HOS-001/cases-alpha.xml "$(rr_cases 'HOS-001=fail:x&#10;vid-forbidden-effect: HOS-001' ROW-009=pass)"; rr_send "$A"; }
rr_good
# a failing row: once a head, however often decided; a wait adds none; acceptance starts it again
OK='ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass'
head_ "$RR_H" ROW-001=fail:no $OK; dc "$RR_H"; dc "$RR_H"; [ "$(n ROW-001)" = 1 ] || fail 'a second run added a count'; is ROW-001 'failing, a product failure'
echo blocked > "$T/gh/issues/3/labels"; head_ "$RR_H2" ROW-001=pass $OK; dc "$RR_H2"; is ROW-001 'question open'; [ "$(n ROW-001)" = 1 ] || fail 'a wait added a count'; : > "$T/gh/issues/3/labels"
head_ "$C3" ROW-001=pass $OK; dc "$C3"; is ROW-001 'accepted$'; [ "$(n ROW-001)" = 0 ] || fail 'acceptance did not start the row again'
# failing at two heads holds; it stays held at a head that passes, and in another ticket; a failing row with evidence missing counts once
WK=ROW-001; head_ "$C4" ROW-001=pass $OK; WK=''; dc "$C4"; is ROW-001 'failing'; WK=ROW-001; head_ "$C5" ROW-001=pass $OK; WK=''; dc "$C5"; is ROW-001 'held — failing, a weak test'; grep -qx 'row ROW-001 held | stand-in: decision' .vid/tw/handed || fail 'no held line'; [ "$(n ROW-001)" = 2 ] || fail 'a row with evidence missing counted twice'
head_ "$C6" ROW-001=pass $OK; dc "$C6"; is ROW-001 'held — it passes'; is 'ticket:' 'not yet'
sed 's/- rows: x/- rows: x/' .vid/tw/out/issue-3.md > .vid/tw/out/issue-5.md; sh "$RS" read --ticket 5 --pr 4 --head "$C6" > /dev/null; sh "$DS" decide --ticket 5 --pr 4 --head "$C6" > "$T/out" 2>&1; is ROW-001 'held'; dc "$C6"
# the queue
sh "$DS" queue > "$T/q" 2>&1 || fail 'no queue'; grep -q 'ROW-001' .vid/decide/queue.md && grep -q 'accept it by ruling' .vid/decide/queue.md && grep -q 'a stray route\|Findings' .vid/decide/queue.md && [ -f .vid/decide/queue.html ] || fail 'the queue page'
# accept refused on a row held for a failure, and on a row not held; more twice; limit; amend recorded
RC=0; sh "$DS" rule ROW-001 accept > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail 'accept on a row that passes with no evidence missing'; RC=0; sh "$DS" rule ROW-009 accept > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'is not held' "$T/out" || fail 'accept on a row not held'
sh "$DS" rule ROW-001 more 1 --by the-owner > "$T/out"; grep -qx 'row ROW-001 failing | stand-in: decision' .vid/tw/handed || fail 'more wrote no failing line'; grep -q 'more	1	the-owner' .vid/decide/rulings || fail 'more not recorded'; dc "$C6"; is ROW-001 'accepted$'; [ "$(n ROW-001)" = 0 ] || fail 'acceptance after more'; grep -q '^row ROW-001 ' .vid/tw/handed && fail 'an unmerged row left on the handed record'
WK=ROW-001; head_ "$C7" ROW-001=pass $OK; WK=''; dc "$C7"; is ROW-001 failing; [ "$(n ROW-001)" = 1 ] || fail 'the count after more'
WK=ROW-001; rr_git -C "$T/w" commit -q --allow-empty -m m1; M1=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; head_ "$M1" ROW-001=pass $OK; WK=''; dc "$M1"; is ROW-001 'held'; sh "$DS" rule ROW-001 more 2 > "$T/out"; [ "$(awk '$1 == "ROW-001" { print $2 }' .vid/decide/limits)" = 4 ] || fail 'a second more: its count now plus n'; sh "$DS" rule ROW-001 more 1 > "$T/out" 2>&1 && fail 'more on a row not held'
# missing in two reports holds; accept on it, a ruled row adding no count, the ticket accepted with it; a later failed test undoes it; limit; answer
A=pr-4-$(printf %s "$C7" | cut -c1-12); rm -rf "$T/r/$A-1/faults/HOS-001" "$T/r/$A-1/faults/ROW-001"; echo 'retested: HOS-001' >> "$T/r/$A-1/results.txt"; rr_send "$A-1"; dc "$C7"; is HOS-001 'evidence missing'; [ "$(n HOS-001)" = 1 ] || fail 'one report, one count'
mkdir -p "$T/r/$A-2"; cp -R "$T/r/$A-1/." "$T/r/$A-2/"; rr_send "$A-2"; dc "$C7"; is HOS-001 'held — evidence missing'
sh "$DS" rule HOS-001 accept --by the-owner > "$T/out" || fail 'accept refused'; dc "$C7"; is HOS-001 'accepted by ruling'; [ "$(n HOS-001)" = 0 ] || fail 'a ruled row counted'; grep -q '^row HOS-001 ' .vid/tw/handed && fail "a ruling's word on an unmerged ticket"
dc "$C7"; is 'ticket:' accepted; sh "$DS" merged --pr 4 > /dev/null; grep -q 'row HOS-001 accepted-by-ruling' .vid/tw/handed || fail 'no ruling on the record at the merge'
rr_git -C "$T/w" commit -q --allow-empty -m n8; C8=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; head_ "$C8" ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=fail:broke RULE-001=pass ROW-009=pass; dc "$C8"; is HOS-001 'failing'; grep -q 'row HOS-001 failing' .vid/tw/handed || fail 'a later failure did not undo accept'
sh "$RS" read --ticket 3 --pr 4 --head "$C8" > /dev/null; rr_git -C "$T/w" commit -q --allow-empty -m n9; C9=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; head_ "$C9" ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=fail:broke RULE-001=pass ROW-009=pass; dc "$C9"; is HOS-001 held
sh "$DS" rule HOS-001 limit > "$T/out"; dc "$C9"; is HOS-001 'known limit'; sh "$DS" rule SEAM-001 limit > "$T/out" 2>&1 || fail 'limit refused on a row a decision has read'; sh "$DS" rule ROW-777 limit > "$T/out" 2>&1 && fail 'limit on an id no decision holds'; sh "$DS" rule SEAM-001 accept > "$T/out" 2>&1 && fail 'accept on a row not held'
# accept wants a test that passed: a head report refused twice holds a row with no T3, and accept is refused
rr_git -C "$T/w" commit -q --allow-empty -m m2; M2=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; m=$(printf %s "$M2" | cut -c1-12); rr_put "pr-4-$m-1" results.txt "$(printf 'by: TM\ncommit: %s' "$M2")"; rr_send "pr-4-$m-1"; dc "$M2"; rr_put "pr-4-$m-2" results.txt "$(printf 'by: TM\ncommit: %s' "$M2")"; rr_send "pr-4-$m-2"; dc "$M2"; is ROW-009 'held — evidence missing'
RC=0; sh "$DS" rule ROW-009 accept > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail 'accept with no test seen to pass'
rr_git -C "$T/w" commit -q --allow-empty -m m6; M6=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; head_ "$M6" ROW-001=pass $OK
# a journey's hold: more on each held transition frees a count on the journey; more on a row held by a transition frees it; a transition ruled a limit holds no row of its journey
printf 'ROW-002 a\nROW-002 b\n' >> .vid/decide/counts; dc "$M6"; is ROW-002-T1 held; sh "$DS" rule ROW-002-T1 more 1 > /dev/null; sh "$DS" rule ROW-002-T2 more 1 > /dev/null; dc "$M6"; is ROW-002-T1 accepted; is ROW-002-T2 accepted
printf 'ROW-009-T1 a\nROW-009-T1 b\n' >> .vid/decide/counts; dc "$M6"; is ROW-009 held; sh "$DS" rule ROW-009 more 1 > /dev/null; dc "$M6"; is ROW-009 passing; printf 'ROW-009-T2 a\nROW-009-T2 b\n' >> .vid/decide/counts; dc "$M6"; is ROW-009 held; printf 't\tROW-009-T2\tlimit\t\tx\t\n' >> .vid/decide/rulings; dc "$M6"; is ROW-009 passing
exit 0
