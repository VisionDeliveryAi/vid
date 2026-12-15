#!/bin/sh
# Purpose: selftest case — the call's last line (call-cost design §4.5; parts 4 and 6). On GitHub manual's toy after a switch, on
# the fake gh: connect.sh start (the call's start time in the call's folder, `start <seconds>`), the call's parts (next.sh read,
# then next.sh triggers twice), then connect.sh end: the end's last line is `call: took <m> min <s> s; <g> GitHub calls` (g the
# call's GitHub calls, at least one; case call-folder holds it to the calls counted), one such line, and no parts reused or differing
# named (BL2-2's kept results are cut); a call whose move was refused (next-move.sh call with a move that is none) prints it too,
# last; a second start, another session's, refused at the lock, leaves the running call's start time as it was, and the running
# call ends with its line; in GitHub auto the end prints no such line. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-call-line: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
HOME=$T/home; export HOME; mkdir -p "$HOME"   # cases-own-home: the call runs with the case's own HOME
P=$(git rev-parse --absolute-git-dir)/vid-call
CLAUDE_CODE_SESSION_ID=call-line-case; export CLAUDE_CODE_SESSION_ID
start() { sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed'; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; }
trig() { sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'next.sh triggers failed'; }
end() { sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || { cp "$T/end" "$T/out"; fail 'connect.sh end failed'; }; }
# a call: its start time in the call's folder while it runs; its line last, once
start; grep -Eqx 'start [0-9]+' "$P/start" 2>/dev/null || fail "the call's folder holds no start time: $(cat "$P/start" 2>/dev/null || echo none)"
trig; trig; end
L=$(tail -n 1 "$T/end"); cp "$T/end" "$T/out"
printf '%s\n' "$L" | grep -Eq '^call: took [0-9]+ min [0-9]+ s; [0-9]+ GitHub calls$' || fail "the end's last line is not the call's line: $L"
case $L in *'; 0 GitHub calls') fail "the call counted no GitHub call: $L" ;; esac
[ "$(grep -c '^call: ' "$T/end")" = 1 ] || fail 'the end printed more than one call line'
[ ! -e "$P" ] || fail "the end left the call's folder in place"
# a call whose move was refused: the line too, last
start; RC=0; sh "$CHECKS/next-move.sh" call no-such-move > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail 'a move that is none was not refused'
end; L=$(tail -n 1 "$T/end"); cp "$T/end" "$T/out"
printf '%s\n' "$L" | grep -Eq '^call: took [0-9]+ min [0-9]+ s; [0-9]+ GitHub calls$' || fail "a call whose move was refused ended with no call line: $L"
# a second start, another session's, refused at the lock: the running call's start time unchanged
start; trig; cp "$P/start" "$T/s0"
RC=0; CLAUDE_CODE_SESSION_ID=another-session sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q '^connect lock: not taken' "$T/out" || fail "a start under the call's lock was not refused at the lock ($RC)"
cmp -s "$P/start" "$T/s0" || fail "a start refused at the lock changed the running call's start time"
end; tail -n 1 "$T/end" | grep -q '^call: took ' || { cp "$T/end" "$T/out"; fail 'the running call ended with no call line'; }
# GitHub auto: no such line
printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || :; sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || :
! grep -q '^call: ' "$T/end" || { cp "$T/end" "$T/out"; fail 'in GitHub auto the end printed a call line'; }
echo 'next-call-line: ok'
