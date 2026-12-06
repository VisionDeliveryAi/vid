#!/bin/sh
# Purpose: selftest case — the call's last line (BL2-2 R6, its case next-call-line). On GitHub manual's toy after a switch, on the
# fake gh: connect.sh start, the call's parts (next.sh read, then next.sh triggers twice, the second reusing what the first worked
# out), then connect.sh end: the end's last line is `call: took <m> min <s> s; <r> of <n> parts reused`, its counts those of the
# call's note (the kept folder's call.last: r its reused parts, n its reused and worked ones), r at least one, and the line worked out
# before the lock is freed (the note already set aside when lock-free runs); a call whose move was
# refused (next-move.sh call with a move that is none) prints it too, last; a second start, another session's, refused at the lock
# while a call runs, leaves the running call's note as it was; in GitHub auto the end prints no such line. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-call-line: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
HOME=$T/home; export HOME; mkdir -p "$HOME"   # cases-own-home: the call runs with the case's own HOME
K=$(cd "$(git rev-parse --git-dir)" && pwd -P)/vid-cache
CLAUDE_CODE_SESSION_ID=call-line-case; export CLAUDE_CODE_SESSION_ID
start() { sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed'; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; }
trig() { sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'next.sh triggers failed'; }
end() { sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || { cp "$T/end" "$T/out"; fail 'connect.sh end failed'; }; }
# counts: the line the note in call.last gives, `<r> of <n> parts reused`
counts() { awk -F'\t' '$1 == "reused" { r++ } $1 == "reused" || $1 == "worked" { n++ } END { printf "%d of %d parts reused\n", r, n }' "$K/call.last"; }
# wrap: the project's github.sh wrapped, so its lock-free first records whether the call's note is still in place (held) or
# already set aside (gone); unwrap puts it back
wrap() { [ -f checks/github.sh ] || fail "the start left no checks/github.sh in the project"; mv checks/github.sh checks/github.real.sh
  printf '[ "${1:-}" != lock-free ] || { if [ -f "%s/call" ]; then echo held; else echo gone; fi; } >> "%s/lockfree"\nexec sh "$(dirname "$0")/github.real.sh" "$@"\n' "$K" "$T" > checks/github.sh; }
unwrap() { mv checks/github.real.sh checks/github.sh; }
# a call: two runs of the call's lines, the second reusing the first's parts; the line worked out while the lock is held, so its
# note is set aside before the lock is freed and another session's start cannot slip its own note in between
start; trig; trig; wrap; end; unwrap
[ "$(cat "$T/lockfree" 2>/dev/null)" = gone ] || { cp "$T/end" "$T/out"; fail "the lock was freed before the call's line was worked out (the note at lock-free: $(cat "$T/lockfree" 2>/dev/null || echo 'no lock-free seen'))"; }
L=$(tail -n 1 "$T/end"); cp "$T/end" "$T/out"
printf '%s\n' "$L" | grep -Eq '^call: took [0-9]+ min [0-9]+ s; [0-9]+ of [0-9]+ parts reused$' || fail "the end's last line is not the call's line: $L"
[ -f "$K/call.last" ] || fail 'the call left no note in the kept folder'
C=$(counts); case $L in *"; $C") ;; *) fail "the line's counts are not the call's note's ($C): $L" ;; esac
case $C in 0\ of*) fail "the call reused no part: $C" ;; esac
[ "$(grep -c '^call: ' "$T/end")" = 1 ] || fail 'the end printed more than one call line'
# a call whose move was refused: the line too, last
start; RC=0; sh "$CHECKS/next-move.sh" call no-such-move > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail 'a move that is none was not refused'
end; L=$(tail -n 1 "$T/end"); cp "$T/end" "$T/out"
printf '%s\n' "$L" | grep -Eq '^call: took [0-9]+ min [0-9]+ s; [0-9]+ of [0-9]+ parts reused' || fail "a call whose move was refused ended with no call line: $L"
# a second start, another session's, refused at the lock: the running call's note unchanged
start; trig; cp "$K/call" "$T/note0"
RC=0; CLAUDE_CODE_SESSION_ID=another-session sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q '^connect lock: not taken' "$T/out" || fail "a start under the call's lock was not refused at the lock ($RC)"
cmp -s "$K/call" "$T/note0" || { diff "$T/note0" "$K/call" > "$T/out" || :; fail "a start refused at the lock changed the running call's note (above)"; }
end; tail -n 1 "$T/end" | grep -q '^call: took ' || { cp "$T/end" "$T/out"; fail 'the running call ended with no call line'; }
# GitHub auto: no such line
printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
rm -f "$K/call" "$K/call.last"; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || :; sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || :
! grep -q '^call: ' "$T/end" || { cp "$T/end" "$T/out"; fail 'in GitHub auto the end printed a call line'; }
[ ! -f "$K/call" ] && [ ! -f "$K/call.last" ] || fail 'in GitHub auto the call wrote a note'
echo 'next-call-line: ok'
