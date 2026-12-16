#!/bin/sh
# Purpose: selftest case — a pull request that names no ticket while the one unnamed DevAgent has not shown that it reads messages (the DevAgent
# communication design §4.1 way 3, §6.4; round.sh adopt_, tasks1_), on the messages' toy. It names a staging okay and asks: its task is written and
# held, one note on that okay says a task is coming, no ticket is made and nothing is decided. A step with nothing new posts and
# issues nothing. The note taken, the next step publishes the task and posts its one `do`. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "task-adopt-held: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
tk_toy "$T/toy"; A=$(mk 'a staging okay' deploy); rd step
W=$T/w2; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -b host; echo one > "$W/host.txt"; git -C "$W" add -A; g -C "$W" commit -q -m one; git -C "$W" push -q origin host 2>/dev/null; H=$(git -C "$W" rev-parse HEAD)
printf 'ticket: #%s\n\nThe deploy now finds its host.\n\nDecisions: none\n' "$A" > "$T/pb"; P=$(gh pr create -R "$R" --head host --base main --title t --body-file "$T/pb" | sed 's/.*\///'); printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R "$R" --body-file "$T/c" > /dev/null
m0=$(grep -c '^gh issue create' "$G/log"); rd step; grep -q '^held t1 why=form at=' "$LG" && [ -z "$(tk_n t1)" ] && [ "$(grep -c '^gh issue create' "$G/log")" = "$m0" ] && [ "$(ncom "$A")" = 1 ] || fail 'the task is not held, or not told of'
grep -qx "adopts: #$P" .vid/tw/tasks/t1.md && [ ! -f ".vid/decide/posted-pr-$P-$(printf %.12s "$H")" ] || fail 'its file, or a decision'
rd step; [ "$(ncom "$A")" = 1 ] && [ "$(ls .vid/tw/tasks | grep -c .)" = 1 ] || fail 'a quiet step posted or issued again'
! grep -qE '^(published|told|not decided)' "$T/out" || fail 'a quiet step says something new'
say "$A" 'DM: taken "vid: tell 1 — note"'; rd step; N=$(tk_n t1); [ -n "$N" ] && grep -qx "published $N" "$T/out" || fail 'the held task did not go out'
[ "$(ncom "$N")" = 1 ] && last "$N" | grep -qF "make its first line \"ticket: #$N\"" || fail 'no do on the task'
rd step; [ "$(ncom "$N")" = 1 ] || fail 'the do was posted twice'
echo 'task-adopt-held: ok'
