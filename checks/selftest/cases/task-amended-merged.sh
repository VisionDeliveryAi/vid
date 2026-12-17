#!/bin/sh
# Purpose: selftest case — a done-when line of a task changed after the task's acceptance is not closed as done unsaid when its pull request
# merges (P9-7), on the messages' toy and the fake gh. GitHub auto: a task never amended, merged: closed, nothing more asked; amended and merged:
# the merge recorded and the issue closed as before, then one new task of the changed lines alone, serving the old one; amended, asked again
# and held, merged: the same, its `tooling:` line kept; amended, sent again, accepted and merged: none; nor one the owner accepted outside ViD since. The new task refused: said
# once, the line still owed at each step and an unmet condition of the project's end, the next step that can issues it; a round stopped before
# the merge was written down issues no second one, and writes one `merges` line. GitHub
# manual's: task-amended-merged-manual. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true; unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; mkdir -p "$T/r"
fail() { echo "task-amended-merged: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/task.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
CO=.vid/decide/changed-owed; rows='ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass ROW-004=pass'
said() { grep -qxF -- "$1" "$T/out" || fail "not said: $1"; }; unsaid() { ! grep -q -- "$1" "$T/out" || fail "said: $1"; }
ends() { sh "$CHECKS/close.sh" endconds > "$T/ends" 2> /dev/null || :; }
tasks() { grep -c '^published [0-9]* kind=task ' .vid/tw/log || true; }
wait1() { sleep 1; }   # a run after an amendment is one of a later second

W=$T/w2
# start <key> <task>: the task of two lines published, $N its ticket, its branch and pull request $P; res <attempt> <TASK-j-2's case>
start() { K=$1; J=${1#t}; tk_file "$K" none "$2" 'A deploy finishes.' 'A deploy that stops says where.'; [ -z "${TOOL:-}" ] || { sed 's/^serves: .*/&\
tooling: yes/' ".vid/tw/tasks/$K.md" > "$T/tf" && cat "$T/tf" > ".vid/tw/tasks/$K.md"; }; tk_ok tw-hand task "$K"; N=$(tk_n "$K"); git -C "$W" fetch -q origin; git -C "$W" checkout -q -B "host$J" origin/main; hd one
  printf 'ticket: #%s\n\nDecisions: none\n' "$N" > "$T/pb"; P=$(gh pr create -R "$R" --head "host$J" --base main --title t --body-file "$T/pb" | sed 's/.*\///'); }
hd() { echo "$1" > "$W/host$J.txt"; git -C "$W" add -A; g -C "$W" commit -q -m "$J $1"; git -C "$W" push -q -f origin "host$J" 2>/dev/null; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H"); }
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; g -C "$T/x" commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
res() { _i=pr-$P-$h-$1; rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nengines: chromium firefox\nenvironments: 2' "$H")"; for e in chromium firefox; do rr_put "$_i" "cases-$e.xml" "$(rr_cases "TASK-$J-1=pass" "TASK-$J-2=$2" $rows)"; done; send "$_i"; }
ask() { printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R "$R" --body-file "$T/c" > /dev/null; rd step; }
post() { cat ".vid/decide/posted-pr-$P-$h"; }
good() { res 1 pass; rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nTASK-%s-1 kept — seen\nTASK-%s-2 kept — seen' "$H" "$J" "$J")"; send "grade-pr-$P-$h-1"; ask; post | grep -qx 'ticket: accepted' || fail "the fixture: $K is not accepted"; }
am() { wait1; tk_file "$K" none "$(sed -n 's/^task: //p' ".vid/tw/tasks/$K.md")" 'A deploy finishes.' "$1"; [ -z "${TOOL:-}" ] || { sed 's/^serves: .*/&\
tooling: yes/' ".vid/tw/tasks/$K.md" > "$T/tf" && cat "$T/tf" > ".vid/tw/tasks/$K.md"; }; tk_ok tw-hand amend "$N"; wait1; }
merge() { gh pr merge "$P" -R "$R" --merge --match-head-commit "$H" > /dev/null; }
# closed_: the merge recorded, once, and the issue closed, as before. follow <its ids' words>: one new task, $F its ticket, serving #$N, of those lines
closed_() { grep -qx "merged $P" "$T/out" && [ "$(cat "$G/issues/$N/state")" = CLOSED ] && grep -qx "$P" .vid/decide/merged-prs && [ "$(grep -c "^$P$TB$N$TB" .vid/decide/merges)" = 1 ] || fail "$K: its merge is not recorded once, or its issue is open"; }
none() { [ "$(tasks)" = "$k0" ] && [ ! -s "$CO" ] || fail "$K: $1"; unsaid '^published '; }
follow() { [ "$(tasks)" = $((k0 + 1)) ] || fail "$K: not one new task"; F=$(awk '$1 == "published" && $3 == "kind=task" { n = $2 } END { print n }' .vid/tw/log); said "published $F"; _f=.vid/tw/out/issue-$F.md
  grep -qx -- "- serves: #$N" "$_f" && [ "$(sed -n 's/^> TASK-[0-9]*-[0-9]* | //p' "$_f")" = "$1" ] && [ "$(cat "$G/issues/$F/state")" = OPEN ] && grep -q "^> .*#$P .*TASK-$J-2" "$_f" || { cat "$_f" > "$T/out"; fail "$K: the new task"; }
  [ ! -s "$CO" ] || { cat "$CO" > "$T/out"; fail "$K: its line is still owed"; }; gh issue close "$F" -R "$R" > /dev/null; tk_do tw-hand withdraw "$F"; }   # out of the next scene's way

tk_toy "$T/toy"; tk_proved; git clone -q "$T/code.git" "$W" 2>/dev/null
start t1 'Make the deploy finish'; good; k0=$(tasks); merge; rd step; closed_; none 'never amended, and a task is made'
start t2 'Make the deploy say more'; good; am 'A stopped deploy can be started again.'; k0=$(tasks); merge; rd step; closed_; grep -q "^# Task ticket t[0-9]*: A stopped deploy can be started again — the lines changed after its acceptance$" ".vid/tw/out/issue-$(awk '$1 == "published" { n = $2 } END { print n }' .vid/tw/log).md" || fail 'the new task: its title'
follow 'A stopped deploy can be started again.'; k0=$(tasks); rd step; none 'a second task at the next step'
TOOL=1; start t4 'Make the deploy tool say more'; good; am 'The tool says which host it stopped at.'; res 2 fail:no; ask; post | grep -q "^TASK-$J-2 failing" || fail 'the fixture: t4 does not fail'; hd two; res 1 fail:no; ask; post | grep -q "^TASK-$J-2 held" || fail 'the fixture: t4 is not held'
k0=$(tasks); merge; rd step; closed_; follow 'The tool says which host it stopped at.'; grep -qx -- '- tooling: yes' "$_f" || fail 'the new task lost its tooling: line'; TOOL=''
start t6 'Make the deploy say who'; good; am 'A stopped deploy says who started it.'; res 2 pass; ask; post | grep -qx 'ticket: accepted' || fail 'the fixture: t6 is not accepted again'; k0=$(tasks); merge; rd step; closed_; none 'sent again and accepted, and a task is made'
# accepted outside ViD by the owner's words, at the merge, before the round saw it
start t7 'Make the deploy say when'; good; am 'A stopped deploy says when it stopped.'; merge; k0=$(tasks); rd accept "$N" "$(git -C "$T/code.git" rev-parse main)" --outside 'it is fine as it is'; grep -q "^accepted #$N .* outside ViD" "$T/out" || fail 'the fixture: t7 is not accepted outside ViD'; rd step; none 'accepted by the owner since the change, and a task is made'
# the new task refused; then issued; then the round stopped before the merge was written down
start t8 'Make the deploy say why'; good; am 'A stopped deploy says why it stopped.'; cp .vid/tw/settings "$T/set"; k0=$(tasks); merge; { grep -v '^open-tickets:' "$T/set"; echo 'open-tickets: 0'; } > .vid/tw/settings
rd step; closed_; [ "$(grep -c "^refused a task for TASK-8-2, changed in #$N after its acceptance: .*open-tickets.*; it stays owed$" "$T/out")" = 1 ] || fail 'the refusal is not said'; grep -qxE "$P$TB$N${TB}TASK-8-2${TB}t[0-9]+" "$CO" && [ "$(grep -c . "$CO")" = 1 ] || fail 'the line is not owed, or names not its task'
ends; grep -qx "4 TASK-8-2, changed in #$N after its acceptance, has no task yet" "$T/ends" || { cat "$T/ends" > "$T/out"; fail 'the end does not wait for the line'; }
rd step; unsaid '^refused a task'; [ -s "$CO" ] && [ "$(tasks)" = "$k0" ] || fail 'the line is owed no more, with no task'
cat "$T/set" > .vid/tw/settings; rd step; _m=$(awk '$1 == "published" { n = $2 } END { print n }' .vid/tw/log); ends; ! grep -q 'has no task yet' "$T/ends" && grep -qx "4 ticket #$_m open" "$T/ends" || { rd step; ends; grep -qx "4 ticket #$_m open" "$T/ends" && ! grep -q 'has no task yet' "$T/ends" || { cat "$T/ends" > "$T/out"; fail 'the end does not wait for the new task'; }; }
[ "$(tasks)" = $((k0 + 1)) ] && [ ! -s "$CO" ] || fail 'not issued at the next step that could'
grep -vx "$P" .vid/decide/merged-prs > "$T/mp"; cat "$T/mp" > .vid/decide/merged-prs; rd step; [ "$(tasks)" = $((k0 + 1)) ] && [ ! -s "$CO" ] || fail 'the round stopped before the merge was written down: a second task'; closed_
echo 'task-amended-merged: ok'
