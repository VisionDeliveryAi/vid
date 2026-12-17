#!/bin/sh
# Purpose: selftest case — in GitHub manual, a done-when line of a task changed after the task's acceptance is not closed as done unsaid when its
# pull request merges (P9-7), on the messages' toy and the fake gh. Accepted at the head of its own pull request and merged, never amended: on record
# and closed, as before. Amended, then merged: nothing recorded, the ticket open, said to the owner; results sent after the change and a new ask at
# a commit of main accept it. Amended, asked again and not accepted, merged: not recorded. Amended, sent again, accepted and merged: recorded and closed. No task
# is made in this mode. GitHub auto's: task-amended-merged. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true; unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; mkdir -p "$T/r"
fail() { echo "task-amended-merged-manual: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/task.sh"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
CO=.vid/decide/changed-owed; rows='ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass ROW-004=pass'
said() { grep -qxF -- "$1" "$T/out" || fail "not said: $1"; }; unsaid() { ! grep -q -- "$1" "$T/out" || fail "said: $1"; }
wait1() { sleep 1; }   # a run after an amendment is one of a later second
tk_toy "$T/toy"; te_manual; printf 'owner-questions: all\n' >> .vid/tw/settings; rd read; sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 || fail 'the export failed'
# mstart <key> <task>: the task, its own pull request $P, its results and ViD's review at the head, accepted there; mam <its second line>: amended
mstart() { K=$1; J=${1#t}; tk_file "$K" none "$2" 'A deploy finishes.' 'A deploy that stops says where.'; tk_ok tw-hand task "$K" --words 'yes, ask them'; N=$(tk_n "$K"); AC_N=$N
  ap_pull "own$J" "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; H=$AP_H; h=$AP_h; ac_grade "$H" "TASK-$J-1 kept — seen" "TASK-$J-2 kept — seen"; mask 1 pass; grep -q "^decided #$N $h ticket: accepted" "$T/out" || fail "the fixture: $K is not accepted at its head"; }
mask() { ap_rep "$P" "$H" "$1" "TASK-$J-1=pass" "TASK-$J-2=$2" $rows; ap_ask "$P" "$H"; mstep; ac_round accept "$N" "$H"; [ "$RC" = 0 ] || fail "$K: accept exited $RC"; }
mstep() { ac_round step; [ "$RC" = 0 ] || fail "$K: the step exited $RC"; }
mam() { wait1; tk_file "$K" none "$(sed -n 's/^task: //p' ".vid/tw/tasks/$K.md")" 'A deploy finishes.' "$1"; tk_ok tw-hand amend "$N" --words 'and this'; wait1; }
rec() { cat .vid/decide/merges 2> /dev/null | cut -f2 | grep -cx "$N" || true; }
open_() { [ "$(rec)" = 0 ] && [ "$(cat "$G/issues/$N/state")" = OPEN ] && [ ! -e "$CO" ] || fail "$K: $1"; unsaid "^accepted #$N \|^ticket-closed #$N"; }
done_() { [ "$(rec)" = 1 ] && [ "$(cat "$G/issues/$N/state")" = CLOSED ] || fail "$K: $1"; grep -q "^accepted #$N " "$T/out" && grep -qx "ticket-closed #$N" "$T/out" || fail "$K: not said accepted and closed"; }
# maccept: results sent after the change and a new ask, at main's commit
maccept() { C=$AP_M; ac_grade "$C" "TASK-$J-1 kept — seen" "TASK-$J-2 kept — seen"; ac_report "main-$J" 'A. Person' "$C" "u.xml=TASK-$J-1=pass TASK-$J-2=pass $rows"; ac_ask "$C"; mstep; ac_round accept "$N"; [ "$RC" = 0 ] || fail "$K: accept exited $RC"; done_ 'not accepted by results after the change'; }
und="accepted at that head and merged; TASK-2-2 changed since: results sent after the change, and a new ask, decide it"
mstart t1 'Make the deploy finish'; ap_merge "$P"; mstep; done_ 'never amended, and not recorded at its merge'; unsaid '^undecided'
mstart t2 'Make the deploy say more'; mam 'A stopped deploy can be started again.'; ap_merge "$P"; mstep; said "undecided #$N $h — $und"; open_ 'amended, and recorded at its merge'; maccept
mstart t3 'Make the deploy tool say more'; mam 'The tool says which host it stopped at.'; mask 2 fail:no; ap_merge "$P"; mstep; open_ 'amended, asked again and not accepted, and recorded at its merge'
mstart t4 'Make the deploy say who'; mam 'A stopped deploy says who started it.'; mask 2 pass; grep -q "^decided #$N $h ticket: accepted" "$T/out" || fail 'the fixture: t4 is not accepted again'; ap_merge "$P"; mstep; done_ 'sent again and accepted, and not recorded at its merge'; unsaid '^undecided'
[ "$(grep -c '^published [0-9]* kind=task ' .vid/tw/log)" = 4 ] || fail 'a task was made'
echo 'task-amended-merged-manual: ok'
