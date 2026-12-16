#!/bin/sh
# Purpose: selftest case — ViD's decision on a task (the DevAgent communication design §4.5), by the one decision path, on the results reader's
# made-up reports. A head whose done-when cases and regression rows pass, its grade kept, its Decisions section there: accepted, with no
# red run and no fault asked. An open grade line holds it for the sort, and a failing regression row and a failing done-when case at a later
# head than the grade read not yet, a line each in the forms every ticket has; a done-when line with no case is evidence missing; no Decisions
# section, decisions missing. The grade's head is the first alone. On its merge no TASK- line enters the handed record or the rows ViD
# decided. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/task-reports.sh"
fail() { echo "task-decide: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tr_task; H=$RR_H12
# the first head: a regression row and a done-when case fail, a line each; no red run and no fault asked
tr_head "$RR_H" TASK-1-1=pass TASK-1-2=fail:no\ step ROW-009=fail:gone; tr_grade "$RR_H" 'TASK-1-1 kept — seen' 'TASK-1-2 kept — seen'
dc "$RR_H"; is 'ticket:' 'not yet'; is TASK-1-1 'passing$'; is TASK-1-2 "failing, a product failure — its test failed, pr-4-$H-1"; is ROW-009 "failing, a product failure — its test failed, pr-4-$H-1"; ! grep -q 'T2\|fault' "$T/out" || fail 'a red or a fault was asked'
! grep -q '^report T2' ".vid/results/pr-4-$H.txt" || fail 'the evidence says a red run is missing'
# the next head passes: accepted, no grade asked at it
tr_head "$RR_H2" TASK-1-1=pass TASK-1-2=pass ROW-009=pass; dc "$RR_H2"; is 'ticket:' 'accepted$'; is TASK-1-1 'passing$'; is TASK-1-2 'passing$'; is ROW-009 'passing$'; ! grep -q 'T2\|fault\|sort evidence\|grade' "$T/out" || fail 'a red, a fault, a grade or a sort was asked'
# a grade line that stays open: held for the sort, then not
tr_grade "$RR_H" 'TASK-1-1 breached product — it stops early' 'TASK-1-2 kept — seen'; dc "$RR_H2"; is 'ticket:' 'not yet'; is 'sort evidence' 'missing — no sort report'; is TASK-1-1 'passing$'
tr_sort "$RR_H" 'TASK-1-1 note it — it stops early — TASK-1-1 breached product'; dc "$RR_H2"; is 'ticket:' 'accepted$'
# no case of a line; then no Decisions section
tr_head "$C3" TASK-1-1=pass ROW-009=pass; dc "$C3"; is 'ticket:' 'not yet'; is TASK-1-2 'evidence missing — '; is ROW-009 'passing$'
tr_head "$C4" TASK-1-1=pass TASK-1-2=pass ROW-009=pass; touch "$T/nodec"; dc "$C4"; is 'ticket:' 'not yet'; is 'decisions missing' '— '; is TASK-1-2 'passing$'; rm "$T/nodec"; dc "$C4"; is 'ticket:' 'accepted$'
# its merge
printf 'row ROW-009 accepted | stand-in: the self-test\n' > .vid/tw/handed; sh "$DS" merged --pr 4 > "$T/out" 2>&1 || fail 'the merge was refused'
[ "$(cat .vid/tw/handed)" = 'row ROW-009 accepted | stand-in: the self-test' ] && ! grep -q TASK .vid/decide/record || { cat .vid/tw/handed .vid/decide/record > "$T/out"; fail 'a TASK- line entered the records of the plan'"'"'s rows'; }
echo 'task-decide: ok'
