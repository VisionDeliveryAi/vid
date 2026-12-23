#!/bin/sh
# Purpose: selftest case — the evening of a staging deploy that fails on the release's own script, whole, in GitHub manual (docs/specs/
# DEVAGENT-COMMS-DESIGN.md §10, part 6, and §8), on the toy and the fake gh, each of ViD's turns a call's own entries (round.sh read, step, accept, asks)
# and the owner's words, the team's reports written by hand. The deploy fails at the release's check and is reported tooling, in a report no comment
# announces; the okay is closed, and the task is written and waits on the owner: their list says it is theirs to do, as its first words and `next`
# say, and nothing is posted. On their words it goes out; the team builds it, sends its results and asks; with ViD's own review it is accepted and
# closed; a new candidate, its full run, a new okay; the deploy passes with a real check not done, said on the okay in a plain comment; the owner
# answers, the team reports again and it passes. At the end one task, no comment twice, no message of ViD's form, no open okay, and the task's
# own test is no question to the owner. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "comms-evening-manual: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/evening.sh"
call() { : > "$T/o2"; for _v in read step; do rd "$_v"; cat "$T/out" >> "$T/o2"; done; for _a in $(sed -n 's/^decide #\([0-9]*\) \([0-9a-f]*\).*/\1:\2/p' "$T/o2"); do rd accept "${_a%:*}" "${_a#*:}"; cat "$T/out" >> "$T/o2"; done; rd asks; cat "$T/out" >> "$T/o2"; cp "$T/o2" "$T/out"; }
bl() { sh "$CHECKS/queue.sh" sync > /dev/null 2>&1; sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1 || fail 'the backlog'; }
ev_toy; te_manual; printf 'owner-questions: all\n' >> .vid/tw/settings
call; ok '^asked [0-9]* okay stage-0$'; O1=$(sed -n 's/^asked \([0-9]*\) okay stage-0$/\1/p' "$T/out")
# the okay is all the team reads: it names the third word a failed deploy's report may say, and how a check its own script stopped is said
grep -q 'in their place `change: tooling`' "$G/issues/$O1/body" && grep -q 'its why begun `tooling:`' "$G/issues/$O1/body" || { cat "$G/issues/$O1/body" > "$T/out"; fail 'the okay does not tell the team how its own tooling is reported'; }
# the deploy fails at the release's check, and the report is pushed with no comment
X=$EV_M; DU=''; dep "$O1" 1 'outcome: failed start
change: tooling
The release check read the page signed out.'; n0=$(ls "$G/issues" | grep -c .); call; ok '^d1-tooling 0 start held$'; [ "$(cat "$G/issues/$O1/state")" = CLOSED ] || fail 'the failed okay stands'
last "$O1" > "$T/out"; ok '^vid: failed at start$'; ok 'It needs a tooling fix, by your report'; [ "$(ls "$G/issues" | grep -c .)" = "$n0" ] || fail 'something was posted with no words of the owner'
# the task is the owner's to send, and their list says so
bl; awk '/^1 My to do/ { w = 1 } /^2 Waiting/ { w = 0 } w' "$T/out" > "$T/td"; grep -q '^1 My to do (1)$' "$T/td" && grep -q 'ViD wrote task t1 for the team' "$T/td" && grep -q 'the move task t1 "<your words>"' "$T/td" || fail 'the task is not under My to do'; ok '^2 Waiting: none$'
grep '^next: ' "$T/out" | grep -q 'ViD wrote task t1' || fail 'next: names not the task'
sh "$CHECKS/next-move.sh" call task t1 'yes, send it' > "$T/out" 2>&1 || fail 'the move'; N=$(tk_n t1); [ -n "$N" ] && ok "^done task t1: #$N" || fail 'the task was not sent'; grep -q "^published $N kind=task .*words=\"yes, send it\"" .vid/tw/log || fail 'the words are not on its line'
bl; ok "^  - the team: ViD asked the team to fix the tooling that stopped the staging deploy.*#$N"
# the team builds it, sends its results by hand and asks; ViD's own review is due, then it is accepted and closed
( cd "$T/dev" && git fetch -q origin && git checkout -q -b fix-check origin/main ); ev_code fix-check BU release/check.sh 'exit 0'
P=$(gh pr create -R "$R" --head fix-check --base main --title 'The release check signs in' --body "$(printf 'ticket: #%s\n\nDecisions: none' "$N")" | sed 's#.*/##'); gh pr merge "$P" -R "$R" --merge --match-head-commit "$EV_H" > /dev/null
M=$(git --git-dir="$T/code.git" rev-parse main); m=$(printf %.12s "$M"); J='ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass'
rp "unit-$N-1" results.txt "$(printf 'by: A. Person\ncommit: %s' "$M")" unit.xml "$(rr_cases TASK-1-1=pass $J)"; hc "$N" "vid: decide $M" 'A. Person'
call; ok "^review #$N $m"; no "^accepted #$N"
if [ -f "$CHECKS/../skills/vid-accept-step/passes/review.md" ]; then CLAUDE_PLUGIN_ROOT=$CHECKS/.. sh "$CHECKS/review.sh" prepare "step-$N" "$M" > "$T/out" 2>&1 || fail 'the review could not be prepared'
  echo 'TASK-1-1 kept — seen' > "$T/g"; sh "$CHECKS/review.sh" record "step-$N-$m" "$T/g" > "$T/out" 2>&1 || fail 'the review was refused'
else mkdir -p ".vid/decide/review/grade-step-$N-$m-1"; printf 'by: GR\ncommit: %s\nTASK-1-1 kept — seen\n' "$M" > ".vid/decide/review/grade-step-$N-$m-1/grade.txt"; fi
call; ok "^accepted #$N $m\$"; ok "^ticket-closed #$N\$"; [ "$(cat "$G/issues/$N/state")" = CLOSED ] || fail 'the accepted task is open'
# a new candidate that holds the fix, its full run, then a new okay
ok '^candidate 0 2$'; ok '^asked [0-9]* close stage-0$'; C3=$(sed -n 's/^asked \([0-9]*\) close stage-0$/\1/p' "$T/out"); grep -qx "commit: $M" "$G/issues/$C3/body" || fail 'the full run is at another commit'
for c in p1c1:chromium p2c1:firefox p1cx:chromium; do k=${c%:*}; x=$J; [ "$k" != p1cx ] || x='TASK-1-1=pass'; rp "req-$C3-$k-1" results.txt "$(printf 'by: A. Person\ncommit: %s' "$M")" "cases-${c#*:}.xml" "$(rr_cases $x)"; hc "$C3" "vid: reported $k-1" 'A. Person'; done
call; ok '^stage-c3 0 passed$'; ok '^asked [0-9]* okay stage-0$'; O2=$(sed -n 's/^asked \([0-9]*\) okay stage-0$/\1/p' "$T/out"); ! grep -q 'TASK-' .vid/decide/queue/items || fail 'the task'"'"'s own test is a question to the owner'
# it deploys; the real check is not done, and that waits on the owner; they answer, and it is reported again
X=$M; dep "$O2" 1 'outcome: passed' "$ST
real: #$O2-1 not done — the mail account is not made yet"; call; ok '^d1-item 0 notreal 1 '; [ "$(ncom "$O2")" = 1 ] || fail 'not one comment'; last "$O2" > "$T/out"; ok '^Read d1-1: a real check is not done.$'; ok "It waits on the owner's ruling"; no 'vid: tell'
call; [ "$(ncom "$O2")" = 1 ] || fail 'said twice'; bl; Q=$(awk -F'\t' '$2 ~ /d1:notreal/ && $3 == "to do" { print $1 }' .vid/decide/queue/backlog); [ -n "$Q" ] || fail 'the owner was not asked'; grep -q 'once it is fixed, for the team to report again;' .vid/decide/queue/items && ! grep -q 'for DevAgent to report again' .vid/decide/queue/items || fail 'the item names DevAgent where the team works'
sh "$CHECKS/queue.sh" answer "$Q" again 'the account is made' > "$T/out" 2>&1 || fail 'the answer'; call; ok '^d1-refused 0 1$'; last "$O2" > "$T/out"; ok '^vid: refused d1-1$'
dep "$O2" 2 'outcome: passed' "$ST
real: #$O2-1 done — the journey, on the host"; call; ok '^d1 0 passed$'; ok '^staged 0$'
# the end
[ "$(grep -c '^published .* kind=task ' .vid/tw/log)" = 1 ] && [ "$(ls .vid/tw/tasks | grep -c .)" = 1 ] || fail 'not one task'; [ ! -s "$LG" ] || { cat "$LG" > "$T/out"; fail 'a message of ViD'"'"'s was sent'; }
for n in $(ls "$G/issues"); do case " $(labs "$n") " in *' deploy '*) [ "$(cat "$G/issues/$n/state")" = CLOSED ] || fail "okay #$n is open" ;; esac; [ -d "$G/issues/$n/comments" ] || continue
  d=$(for f in "$G/issues/$n/comments"/*; do [ -f "$f" ] && cksum < "$f"; done | sort | uniq -d); [ -z "$d" ] || fail "a comment stands twice on #$n"; done
echo 'comms-evening-manual: ok'
