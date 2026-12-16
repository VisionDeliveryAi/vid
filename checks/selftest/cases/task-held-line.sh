#!/bin/sh
# Purpose: selftest case — a held line of a task on the owner's list (checks/queue.sh, the DevAgent communication design §4.5). It offers more rounds
# a known limit and a change of what the task asks, never a draft of the spec's rows through /vid fix; a follow-up is refused, nothing recorded; a held
# regression row of the same ticket is offered both, as ever. d names the task's own amendment, on the answer and then on the list; the amendment
# (decide.sh amended, which github.sh's post runs) clears the line, off the list, its count new, and a later hold is asked afresh. c makes it a known
# limit, and the next decision accepts the ticket. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/task-reports.sh"
fail() { echo "task-held-line: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
QU=$CHECKS/queue.sh; IT=.vid/decide/queue/items; TB=$(printf '\t')
tr_task; tr_head "$RR_H" TASK-1-1=pass TASK-1-2=pass ROW-009=pass; tr_grade "$RR_H" 'TASK-1-1 kept — seen' 'TASK-1-2 kept — seen'; dc "$RR_H"
tr_head "$RR_H2" TASK-1-1=pass TASK-1-2=fail:no ROW-009=fail:no; dc "$RR_H2"; is TASK-1-2 'held'; is ROW-009 'held'
mkdir -p .vid/round; printf 'open\t4\t9\t%s\t-\t-\t0\t1\n' "$RR_H2" > .vid/round/read; sh "$QU" sync > "$T/out" 2>&1 || fail 'the sync failed'
grep "^held:" "$IT" > "$T/out" || fail 'nothing is held on the list'; L=$(grep "^held:TASK-1-2$TB" "$IT"); case $L in *'(b) N more rounds (c) a known limit (d) change what the task asks · recommended: b '*) ;; *) fail 'its line offers not what fits a task' ;; esac
grep "^held:ROW-009$TB" "$IT" | grep -q '(d) amend (e) a follow-up · recommended: ' || fail 'a held test lost its answers'
RC=0; sh "$QU" answer held:TASK-1-2 e 'say it otherwise' > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && ! grep -q 'door:' "$T/out" && ! grep -q "${TB}held:TASK-1-2$TB" .vid/decide/queue/answers 2>/dev/null || fail 'a follow-up of a task line was taken'
# d: the task's own amendment, said on the answer and on the list; made, it clears the line
sh "$QU" answer held:TASK-1-2 d 'say it otherwise' > "$T/out" 2>&1 || fail 'the change was refused'; grep -q '^task: .*\.vid/tw/tasks/t1\.md.*tw-hand amend 9' "$T/out" && ! grep -q 'door:' "$T/out" || fail 'the answer names not the task'"'"'s amendment'
sh "$QU" sync > "$T/out" 2>&1 || fail 'the sync failed'; grep "^held:TASK-1-2$TB" "$IT" > "$T/out" && grep -q 'tw-hand amend 9' "$T/out" && ! grep -q '/vid fix' "$T/out" || fail 'the list says not what clears it'
sh "$DS" amended 9 TASK-1-2 > "$T/out" 2>&1 || fail 'the amendment was not taken'; ! cat .vid/decide/counts .vid/decide/halted .vid/decide/state | grep -q 'TASK-1-2' && grep -q '^ROW-009 ' .vid/decide/counts || fail 'its count, hold or state stands'
sh "$QU" sync > "$T/out" 2>&1 || fail 'the sync failed'; ! grep -q "^held:TASK-1-2$TB" "$IT" && grep -q "^held:ROW-009$TB" "$IT" || fail 'it is still on the list'
dc "$RR_H2"; is TASK-1-2 'failing'; tr_head "$C3" TASK-1-1=pass TASK-1-2=fail:no ROW-009=pass; dc "$C3"; is TASK-1-2 'held'
printf 'open\t4\t9\t%s\t-\t-\t0\t1\n' "$C3" > .vid/round/read; sh "$QU" sync > "$T/out" 2>&1 || fail 'the sync failed'; grep "^held:TASK-1-2$TB" "$IT" | grep -q '(b) N more rounds' || fail 'held again, it is not asked afresh'
sh "$QU" answer held:TASK-1-2 c 'fine as it is' > "$T/out" 2>&1 && sh "$QU" answer held:ROW-009 c 'fine too' > "$T/out" 2>&1 || fail 'a known limit was refused'; dc "$C3"; is 'ticket:' 'accepted$'; is TASK-1-2 'known limit'
echo 'task-held-line: ok'
