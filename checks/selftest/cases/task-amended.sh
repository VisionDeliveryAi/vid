#!/bin/sh
# Purpose: selftest case — a done-when line of a task changed by an amendment needs a run after it (the DevAgent communication design §4.5), end to
# end in GitHub auto, on the messages' toy. A head accepted, then the task amended: the round decides that head again by itself, the changed line
# evidence missing for want of results since its amendment, no count spent on it, the other line passing; the same head's new report accepts it. A
# line that fails at two heads is held; the amendment clears its count, its hold and its place on the
# owner's list, and so does one that takes the line out. The breaks sent for the line before its amendment, in the folder of its name and in one
# of its name and more words (SP-F73), do not count after it, and another line's do; the same in GitHub manual, whose other scenes are task-manual's.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "task-amended: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
toy() { tk_toy "$T/toy"; tk_proved; mkdir -p "$T/r"
  tk_file t1 none 'Make the deploy finish' 'A deploy finishes.' 'A deploy that stops says where.'; tk_ok tw-hand task t1; N=$(tk_n t1)
  W2=$T/w2; git clone -q "$T/code.git" "$W2" 2>/dev/null; git -C "$W2" checkout -q -B host origin/main; }
hd() { echo "$1" > "$W2/host.txt"; git -C "$W2" add -A; g -C "$W2" commit -q -m "$1"; git -C "$W2" push -q -f origin host 2>/dev/null; H=$(git -C "$W2" rev-parse HEAD); h=$(printf %.12s "$H"); }
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; g -C "$T/x" commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
# res <attempt> <TASK-1-2's case>: the head's report, the rest passing; ask: the pull request asks at the head; dl: its newest decision
res() { _i=pr-$P-$h-$1; rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nengines: chromium firefox\nenvironments: 2' "$H")"; for e in chromium firefox; do rr_put "$_i" "cases-$e.xml" "$(rr_cases TASK-1-1=pass "TASK-1-2=$2" ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass ROW-004=pass)"; done; send "$_i"; }
ask() { printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R "$R" --body-file "$T/c" > /dev/null; rd step; cp ".vid/decide/posted-pr-$P-$h" "$T/out" 2>/dev/null || fail 'nothing was decided'; }
dl() { cp ".vid/decide/posted-pr-$P-$h" "$T/out"; }
am() { sleep 1; tk_file t1 none 'Make the deploy finish' 'A deploy finishes.' "$1"; tk_ok tw-hand amend "$N"; sleep 1; }
pr_() { printf 'ticket: #%s\n\nDecisions: none\n' "$N" > "$T/pb"; P=$(gh pr create -R "$R" --head host --base main --title t --body-file "$T/pb" | sed 's/.*\///'); }
toy; hd one; pr_
res 1 pass; rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nTASK-1-1 kept — seen\nTASK-1-2 kept — seen' "$H")"; send "grade-pr-$P-$h-1"; ask; grep -qx 'ticket: accepted' "$T/out" || fail 'the fixture: not accepted'
am 'A stopped deploy can be started again.'; grep -q "^amended $N kind=task key=t1 .* restated=TASK-1-2\$" .vid/tw/log || { tail -n 2 .vid/tw/log > "$T/out"; fail 'the amendment names not the line it changed'; }
rd step; dl; grep -qx 'ticket: not yet' "$T/out" && grep -q '^TASK-1-2 evidence missing — no case in results sent since its amendment' "$T/out" && grep -qx 'TASK-1-1 passing' "$T/out" || fail 'a line was accepted on results from before its amendment'
! grep -q '^TASK-1-2 ' .vid/decide/counts || fail 'a count was spent on a line not run yet'
res 2 pass; ask; grep -qx 'ticket: accepted' "$T/out" && grep -qx 'TASK-1-2 passing' "$T/out" || fail 'a run after the amendment does not count'
# held, then amended
hd two; res 1 fail:no; ask; hd three; res 1 fail:no; ask; grep -q '^TASK-1-2 held' "$T/out" || fail 'the fixture: not held'; grep -q '^held:TASK-1-2' .vid/decide/queue/items || fail 'the fixture: not on the list'
am 'A stopped deploy says what to do next.'; ! cat .vid/decide/counts .vid/decide/halted .vid/decide/state | grep -q 'TASK-1-2' || fail 'the amendment left its count or its hold'
rd step; dl; grep -q '^TASK-1-2 evidence missing — no case in results sent since' "$T/out" && ! grep -q '^held:TASK-1-2' .vid/decide/queue/items || fail 'it stays held after the amendment'
hd four; res 1 pass; ask; grep -qx 'TASK-1-2 passing' "$T/out" && grep -qx 'ticket: accepted' "$T/out" || fail 'it passes and is not accepted'
# held, then taken out of the task
hd five; res 1 fail:no; ask; hd six; res 1 fail:no; ask; grep -q '^held:TASK-1-2' .vid/decide/queue/items || fail 'the fixture: not held again'
sleep 1; tk_file t1 none 'Make the deploy finish' 'A deploy finishes.'; tk_ok tw-hand amend "$N"; ! grep -q '^amended .* restated=TASK-1-2$' "$T/out" && ! tail -n 1 .vid/tw/log | grep -q 'restated=' || fail 'a line taken out is asked to be run'
rd step; dl; grep -qx 'ticket: accepted' "$T/out" && ! grep -q 'TASK-1-2' "$T/out" && ! grep -q '^held:TASK-1-2' .vid/decide/queue/items || fail 'a line taken out of the task still holds it'
# the breaks of the line, missed in both its folders, and one of the other line: the amended line's go with its cases, the other's stays
brk() { rr_put "$1" "faults/$2/control.txt" ROW-003; rr_put "$1" "faults/$2/cases-chromium.xml" "$(rr_cases "$3" ROW-003=pass)"; }
fv() { awk -F'\t' -v r="$1" -v f="$2" -v w="${3:-}" 'NF == 6 && $1 == r && index($5, f) == 1 && (w == "" || index($6, w)) { x = 1 } END { exit !x }' "$EV" || { cp "$EV" "$T/out"; fail "$4: $1 is not read with its break $2 $3"; }; }
brks() { for _d in TASK-1-2 TASK-1-2-no-host; do brk "$1" "$_d" TASK-1-2=pass; done; brk "$1" TASK-1-1-no-host TASK-1-1=pass; }
gone() { fv TASK-1-1 not-proven faults/TASK-1-1-no-host "$1"; ! grep -q 'TASK-1-2-no-host\|^fault folder for no row' "$EV" && awk -F'\t' 'NF == 6 && $1 == "TASK-1-2" { x = ($4 == "missing" && $5 !~ /proven/) } END { exit !x }' "$EV" || { cp "$EV" "$T/out"; fail "$1: the line's cases or breaks from before its amendment count"; }; }
# in a ticket of its own, the budget of another's decisions not in its way
( T=$T/a; mkdir -p "$T"; toy; hd breaks; pr_; EV=.vid/results/pr-$P-$h.txt; brks "pr-$P-$h-1"; res 1 pass; ask; fv TASK-1-2 not-proven '' 'GitHub auto, before'; fv TASK-1-1 not-proven faults/TASK-1-1-no-host 'GitHub auto, before'
  am 'A stopped deploy says which host it stopped at.'; rd step; dl; gone 'GitHub auto'; grep -q '^TASK-1-2 evidence missing — no case in results sent since' "$T/out" && grep -q '^TASK-1-1 failing' "$T/out" || fail 'GitHub auto: the decision after the amendment'
  brk "pr-$P-$h-2" TASK-1-2-no-host TASK-1-2=fail:no_host; res 2 pass; ask; fv TASK-1-2 proven '' 'GitHub auto, sent after it'; grep -qx 'TASK-1-2 passing' "$T/out" && grep -qx 'TASK-1-1 passing' "$T/out" || fail 'GitHub auto: the results and the break sent after the amendment do not count' )
# GitHub manual: the same breaks in the team's own report at a commit of main, in a toy of its own
( T=$T/m; mkdir -p "$T/r"; . "$CHECKS/selftest/fixtures/accept.sh"; tk_toy "$T/toy"; te_manual; printf 'owner-questions: all\n' >> .vid/tw/settings; rd read; sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 || fail 'the export failed'
  tk_file t1 none 'Make the deploy finish' 'A deploy finishes.' 'A deploy that stops says where.'; tk_ok tw-hand task t1 --words 'yes, ask them'; N=$(tk_n t1); AC_N=$N; ac_unit host "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; C=$AC_M; EV=.vid/results/step-$N-$(printf %.12s "$C").txt
  ok='TASK-1-1=pass TASK-1-2=pass ROW-003=pass ROW-004=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass'; rd_() { ac_ask "$C"; ac_round step; ac_round accept "$N"; [ -f "$EV" ] || fail 'GitHub manual: nothing was read'; ac_last > "$T/l"; }
  put() { rr_put "$1" results.txt "$(printf 'by: A. Person\ncommit: %s' "$C")"; rr_put "$1" cases-chromium.xml "$(rr_cases $ok)"; ac_send "$1"; }
  brks unit-1; put unit-1; rd_; fv TASK-1-2 not-proven '' 'GitHub manual, before'; fv TASK-1-1 not-proven faults/TASK-1-1-no-host 'GitHub manual, before'
  sleep 1; tk_file t1 none 'Make the deploy finish' 'A deploy finishes.' 'A stopped deploy says which host it stopped at.'; tk_ok tw-hand amend "$N" --words 'and the host'; sleep 1; rd_; gone 'GitHub manual'
  grep -q '^TASK-1-2 evidence missing — no case in results sent since its amendment' "$T/l" && grep -q '^TASK-1-1 failing' "$T/l" || { cp "$T/l" "$T/out"; fail 'GitHub manual: the decision after the amendment'; }
  brk unit-2 TASK-1-2-no-host TASK-1-2=fail:no_host; put unit-2; rd_; fv TASK-1-2 proven '' 'GitHub manual, sent after it'; fv TASK-1-1 not-proven faults/TASK-1-1-no-host 'GitHub manual, sent after it' )
echo 'task-amended: ok'
