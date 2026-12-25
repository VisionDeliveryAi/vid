#!/bin/sh
# Purpose: selftest case — a task in GitHub manual (the DevAgent communication design §4.5, §8), on the messages' toy switched to it. Without the
# owner's words it is refused, nothing posted; with them it goes out with no form asked and no holder label, the words on its log line; /vid next's move
# `task <key> "<words>"` posts one too. Decided at a commit of main by the team's own results and ViD's own review: with the results in and no
# review, the review is due, its brief listing the TASK- lines; with it made and its lines TASK-, accepted, its issue closed once; a done-when
# case that fails, not yet; a line held is changed by the owner's amendment, which clears it, and needs results sent after it. Its body asks no grade of the team. The task of
# a stage leaves its two older tests to the stage's full run, and its decision says so; the task of no stage runs them itself. Amended and withdrawn only on the owner's words. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true; unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
older() { awk -v s="$2" '/^## / { on = ($0 == "## " s); next } on && /^- [A-Z]+-[0-9]/ { print $2 }' "$1" | paste -sd ' ' -; }
fail() { echo "task-manual: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
. "$CHECKS/selftest/fixtures/accept.sh"
tk_toy "$T/toy"; te_manual; printf 'owner-questions: all\n' >> .vid/tw/settings; mkdir -p "$T/r"; rd read; sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 || fail 'the export failed'; m0=$(grep -c '^gh issue create' "$G/log")
tk_file t1 'stage 1' 'Make the deploy finish its second step' 'A deploy of the staging site finishes every step.' 'A deploy that stops says which step stopped it.'
tk_do tw-hand task t1; [ "$RC" != 0 ] && grep -q "owner's words" "$T/out" && [ "$(grep -c '^gh issue create' "$G/log")" = "$m0" ] || fail 'a task went out without the owner'"'"'s words'
tk_ok tw-hand task t1 --words 'yes, ask them'; N=$(tk_n t1); [ -n "$N" ] && grep -q "^published $N kind=task key=t1 serves=stage-1 to=- .* words=\"yes, ask them\"" .vid/tw/log && [ "$(tk_lab "$N")" = ticket ] || fail 'the post with the words'
F=.vid/tw/out/issue-$N.md; [ "$(older "$F" 'Regression rows')/$(older "$F" 'Left to the closes')" = '/ROW-003 ROW-004' ] || { cat "$F" > "$T/out"; fail 'the task of a stage whose full run is to come does not leave its older tests to it'; }; ! grep -qi 'two graders\|GR ' "$F" && grep -q 'own review' "$F" || { cat "$F" > "$T/out"; fail 'the writing asks a grade of the team, or does not say who reviews'; }
tk_file t2 none 'Name the host' 'A deploy names its host.'; RC=0; sh "$CHECKS/next-move.sh" call task t2 'ask this too' > "$T/out" 2>&1 || RC=$?; M=$(tk_n t2); [ "$(older ".vid/tw/out/issue-$M.md" 'Regression rows')" = 'ROW-003 ROW-004' ] || fail 'the task of no stage does not run its older tests itself'; [ "$RC" = 0 ] && [ -n "$M" ] && grep -q "^done task t2: #$M" "$T/out" || fail 'the move'
# decided: the results in and no review; then the review; then a failing case
tk_dev() { ( cd "$T/dev" && git pull -q origin main 2>/dev/null; echo "$1" > main.txt && git add main.txt && g commit -q -m "$1" && git push -q origin main 2>/dev/null && git rev-parse HEAD ); }
AC_N=$N; ac_unit host "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; C=$AC_M; c12=$(printf %.12s "$C"); ok='TASK-1-1=pass TASK-1-2=pass ROW-003=pass ROW-004=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass'
ac_report unit-1 'A. Person' "$C" "u.xml=$ok"; ac_ask "$C"; ac_round step; ac_round accept "$N"; [ "$RC" = 0 ] && grep -qx "review #$N $c12" "$T/out" && ! grep -q '^accepted' "$T/out" || fail 'the review is not due'
if [ -f "$CHECKS/../skills/vid-accept-step/passes/review.md" ]; then CLAUDE_PLUGIN_ROOT=$CHECKS/.. sh "$CHECKS/review.sh" prepare "step-$N" "$C" > "$T/out" 2>&1 || fail 'the review could not be prepared'; B=.vid/round/review/step-$N-$c12; grep -q 'TASK-1-2' "$B/brief.md" && grep -q '^> TASK-1-1 ' "$B/ticket.md" || fail 'the brief names not the task'"'"'s lines'
  printf 'TASK-1-1 kept — seen\nTASK-1-2 kept — seen\n' > "$T/g"; sh "$CHECKS/review.sh" record "step-$N-$c12" "$T/g" > "$T/out" 2>&1 || fail 'the review'"'"'s lines were refused'
else ac_grade "$C" 'TASK-1-1 kept — seen' 'TASK-1-2 kept — seen'; fi
ac_round accept "$N"; [ "$RC" = 0 ] && grep -qx "accepted #$N $c12" "$T/out" || fail 'not accepted'; ac_last > "$T/l"; grep -qx 'TASK-1-1 passing' "$T/l" && ! grep -q '^ROW-' "$T/l" && grep -qx 'left to the closes — 2 older tests, not run at this ticket' "$T/l" || { cp "$T/l" "$T/out"; fail 'the decision'; }; ! grep -q TASK .vid/tw/handed || fail 'a TASK- line is in the handed record'
[ "$(cat "$G/issues/$N/state")" = CLOSED ] && grep -qx "ticket-closed #$N" "$T/out" || fail 'the accepted task was left open'; k0=$(grep -c "^gh issue close $N " "$G/log"); ac_round step; [ "$(grep -c "^gh issue close $N " "$G/log")" = "$k0" ] || fail 'closed a second time'
AC_N=$M; D=$(tk_dev later); d12=$(printf %.12s "$D"); ac_report unit-2 'A. Person' "$D" "u.xml=TASK-2-1=fail:no_host ROW-003=pass ROW-004=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass"; ac_ask "$D"; ac_round step; ac_round accept "$M"
grep -qx "decided #$M $d12 ticket: not yet" "$T/out" && ac_last | grep -q '^TASK-2-1 failing' && ac_last | grep -qx 'ROW-003 passing' || fail 'a failing case'
# changed and withdrawn
# failing at a second commit it is held: the owner's list offers a change of the task, and the answer names the amendment with the words it needs
E1=$(tk_dev later1); ac_report unit-5 'A. Person' "$E1" "u.xml=TASK-2-1=fail:no_host ROW-003=pass ROW-004=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass"; ac_ask "$E1"; ac_round step; ac_round accept "$M"; ac_last | grep -q '^TASK-2-1 held' || fail 'the fixture: not held'
IT=.vid/decide/queue/items; sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail 'the sync failed'; grep '^held:TASK-2-1' "$IT" > "$T/out" && grep -q '(c) a known limit (d) change what the task asks · ' "$T/out" || fail 'the held line on the list'
sh "$CHECKS/queue.sh" answer held:TASK-2-1 d 'and the port' > "$T/out" 2>&1 && grep -q "^task: .*\.vid/tw/tasks/t2\.md.*tw-hand amend $M --words " "$T/out" && ! grep -q 'door:' "$T/out" || fail 'the answer names not the amendment'
E2=$(tk_dev later2); e12=$(printf %.12s "$E2"); u2='ROW-003=pass ROW-004=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass'; ac_report unit-3 'A. Person' "$E2" "u.xml=TASK-2-1=pass $u2"; sleep 1
tk_file t2 none 'Name the host' 'A deploy names its host and its port.'; tk_do tw-hand amend "$M"; [ "$RC" != 0 ] || fail 'amended without words'; tk_ok tw-hand amend "$M" --words 'and the port'; grep -q "^amended $M kind=task key=t2 .* restated=TASK-2-1" .vid/tw/log || fail 'the amendment names not the line it restated'
! cat .vid/decide/counts .vid/decide/state | grep -q 'TASK-2-1' || fail 'the amendment left its count or its state'; sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail 'the sync failed'; ! grep -q '^held:TASK-2-1' "$IT" || fail 'it is still on the list after its amendment'
ac_ask "$E2"; ac_round step; ac_round accept "$M"; ac_last > "$T/l"; grep -q "^decided #$M $e12 ticket: not yet" "$T/out" && grep -q '^TASK-2-1 evidence missing — no case in results sent since its amendment' "$T/l" || { cat "$T/l" >> "$T/out"; fail 'results from before the amendment count'; }
sleep 1; ac_report unit-4 'A. Person' "$E2" "u.xml=TASK-2-1=pass $u2"; ac_ask "$E2"; ac_round step; ac_round accept "$M"; ! ac_last | grep -q '^TASK-2-1 evidence missing' && grep -q "^review #$M \|^accepted #$M " "$T/out" || fail 'results after the amendment do not count'
tk_ok tw-hand withdraw "$M" --words 'no longer needed'; [ "$(cat "$G/issues/$M/state")" = CLOSED ] && grep -q "^withdrawn $M decision=none .*words=\"no longer needed\"" .vid/tw/log || fail 'the withdrawal'
ct_posts manual   # each message left on GitHub has its form in the contract
echo 'task-manual: ok'
