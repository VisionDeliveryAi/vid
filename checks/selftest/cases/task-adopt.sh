#!/bin/sh
# Purpose: selftest case — a pull request that asks for ViD's decision while its first line names an issue that is no ticket (the DevAgent
# communication design §4.1 way 3; round.sh), in GitHub auto with DevAgents a and b and s the stage holder. One naming a staging okay b claimed:
# the round issues one task to b, its header `adopts: #<p>` and `serves:` that okay, its why the pull request's own words, and posts on the
# task one `do` that names the pull request and the task; nothing is decided. The next step posts nothing; a new head asked posts the `do` again and
# makes no second task. Its first line made the task's, the ask is decided as a ticket's and accepted; merged, its issue is closed, nothing is
# owed for it, and the owner's list shows it under Changed, once. A pull request naming an issue that is not ViD's own gets no task. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "task-adopt: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
tk_toy "$T/toy"; tk_names; A=$(mk 'a staging okay' deploy); say "$A" 'vid: claimed b'; rd step; mkdir -p "$T/r"
W=$T/w2; git clone -q "$T/code.git" "$W" 2>/dev/null; br() { git -C "$W" checkout -q -B "$1" origin/main 2>/dev/null; echo "$1 $2" > "$W/$1.txt"; git -C "$W" add -A; g -C "$W" commit -q -m "$1 $2"; git -C "$W" push -q -f origin "$1" 2>/dev/null; git -C "$W" rev-parse HEAD; }
bod() { printf 'ticket: #%s\n\nThe deploy now finds its host.\nIt changes deploy/web/host.sh alone.\n\nDecisions: none\n' "$1" > "$T/pb"; }
pr() { bod "$2"; gh pr create -R "$R" --head "$1" --base main --title t --body-file "$T/pb" | sed 's/.*\///'; }
ask() { printf 'vid: decide %s\nby: MR\n' "$2" > "$T/c"; gh pr comment "$1" -R "$R" --body-file "$T/c" > /dev/null; }
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; g -C "$T/x" commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
dos() { for _f in "$G/issues/$1/comments"/*; do head -n 1 "$_f"; done 2>/dev/null | grep -c '^vid: tell [0-9]* — do$' || true; }
H=$(br host one); P=$(pr host "$A"); ask "$P" "$H"; rd step; N=$(tk_n t1); [ -n "$N" ] || fail 'no task was issued'
grep -q "^published $N kind=task key=t1 serves=#$A to=b adopts=$P " .vid/tw/log && [ "$(tk_lab "$N")" = 'dev-b ticket' ] || { grep " $N " .vid/tw/log > "$T/out"; tk_lab "$N" >> "$T/out"; fail 'not to the DevAgent that holds the okay'; }
F=.vid/tw/out/issue-$N.md; grep -qxF -- "- adopts: #$P" "$F" && grep -qxF -- "- serves: #$A" "$F" && grep -qxF '> The deploy now finds its host.' "$F" || { cat "$F" > "$T/out"; fail 'its header, or its why'; }
[ "$(dos "$N")" = 1 ] || fail 'not one do on the task'; last "$N" > "$T/l"; grep -qF "Pull request #$P is this task's: make its first line \"ticket: #$N\" and ask again." "$T/l" || { cat "$T/l" > "$T/out"; fail 'the words of the do'; }
[ ! -f ".vid/decide/posted-pr-$P-$(printf %.12s "$H")" ] || fail 'the pull request was decided'
rd step; [ "$(dos "$N")" = 1 ] && [ "$(grep -c ' kind=task ' .vid/tw/log)" = 1 ] || fail 'posted or issued twice'
H=$(br host two); ask "$P" "$H"; rd step; [ "$(dos "$N")" = 2 ] && [ "$(grep -c ' kind=task ' .vid/tw/log)" = 1 ] || fail 'a new head asked: not one more do, or a second task'
# an issue that is not ViD's own
X=$(mk 'a note of the team' -); H9=$(br other one); P9=$(pr other "$X"); ask "$P9" "$H9"; rd step; [ "$(grep -c ' kind=task ' .vid/tw/log)" = 1 ] || fail 'a task for an issue that is not ViD'"'"'s'; gh pr close "$P9" -R "$R" > /dev/null
# its first line made the task's: decided as a ticket, merged, closed
bod "$N"; cp "$T/pb" "$G/prs/$P/body"; h=$(printf %.12s "$H"); C=''; for x in $(sed -n 's/^> \(TASK-[0-9-]*\) .*/\1/p' "$F") ROW-003 ROW-004-T1 ROW-004-T2 ROW-004-T3 ROW-004; do C="$C $x=pass"; done
rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: chromium firefox\nenvironments: 2' "$H")"; for e in chromium firefox; do rr_put "pr-$P-$h-1" cases-$e.xml "$(rr_cases $C)"; done; send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nTASK-1-1 kept — seen' "$H")"; send "grade-pr-$P-$h-1"
ask "$P" "$H"; rd step; grep -q "^decided $P $h ticket: accepted" "$T/out" || { cat ".vid/decide/posted-pr-$P-$h" >> "$T/out" 2>/dev/null; fail 'not decided as a ticket'; }
gh pr merge "$P" -R "$R" --merge --match-head-commit "$H" > /dev/null; rd step; grep -q "^merged $P" "$T/out" && [ "$(cat "$G/issues/$N/state")" = CLOSED ] || fail 'the merge did not close the task'; ! grep -q TASK .vid/tw/handed || fail 'a TASK- line is in the handed record'
sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || fail due; ! grep -qE "(^| )$N( |\$)" "$T/out" || fail 'something is owed for a merged task'
sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail sync; sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1; c() { awk '/^3 Changed/ { on = 1 } /^4 / { on = 0 } on' "$T/out" | grep -c "#$N" || true; }
[ "$(c)" = 1 ] || fail 'its merge is not under Changed, once'; ! awk '/^2 Waiting/ { on = 1 } /^3 Changed/ { on = 0 } on' "$T/out" | grep -q "ViD asked .*#$N" || fail 'a merged task still waits'
echo 'task-adopt: ok'
