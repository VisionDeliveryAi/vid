#!/bin/sh
# Purpose: selftest case — a write in the call (BL2-2 R1, R3, its case next-keep-write). On the form fixture's toy (fixtures/form.sh)
# in GitHub manual, S02 posted as #N2, then ROW-012 reworded and committed (a reset in #N2, nothing that adds a test), on the fake gh,
# inside calls (connect.sh start and end): the call's lines kept (next.sh triggers); then a move that writes a record
# (next-move.sh call implement-replan: the own proposal made and shown) and the call's lines made again equal a --full run's in the
# same call; writer.sh due --why under VID_WRITER_AT (as replan.sh's owned_ reads it), beneath a read entry where due's parts were
# kept at the applied commit, prints what it prints with nothing kept; replan.sh apply (the write path: the amendment posted and
# recorded) neither keeps nor reuses anything: the call's note and the kept folder are as they were; and the lines made after it
# equal a --full run's. Then the lines' key: inside one call, after vid-triggers' run, an answer (queue.sh answer to ViD's own
# question, which writes only the owner's queue, RUN-STATE.md's questions, the events and the panel, none of them in the base): the
# lines made again are worked out under a new key, and equal a --full run's; and two calls with nothing changed between them
# (opened and closed through lib.sh's kcall alone): the second call's run works the lines out again and reuses none. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_WRITER_AT VID_WRITER_CLOSED 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "next-keep-write: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
printf 'none\n' > "$T/none"
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
! git diff --quiet -- INVENTORY.md || fail 'ROW-012 could not be reworded'; g commit -qam 'ROW-012 reworded'
HOME=$T/home; export HOME; mkdir -p "$HOME"
CLAUDE_CODE_SESSION_ID=keep-write-case; export CLAUDE_CODE_SESSION_ID
K=$(cd "$(git rev-parse --git-dir)" && pwd -P)/vid-cache; A0=$(cat .vid/tw/applied)
start() { sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail "$1: connect.sh start failed"; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "$1: next.sh read failed"; }
end() { sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail "$1: connect.sh end failed"; }
trig() { sh "$CHECKS/next.sh" triggers > "$T/$2" 2> "$T/out" || fail "$1: next.sh triggers failed"; }
# same <what>: the lines made now (a plain run, then next.sh full and a run that works every part out again) are the same; it ends the call
same() { trig "$1" a; sh "$CHECKS/next.sh" full > "$T/out" 2>&1 || fail "$1: next.sh full failed"; trig "$1" b; end "$1"
  cmp -s "$T/a" "$T/b" || { diff "$T/a" "$T/b" > "$T/out" || :; fail "$1: the lines differ from the --full run's (above)"; }; }
# snap: the kept folder's results, each with the time it was worked out
snap() { find "$K" -name done -path '*/vid-cache/*' | LC_ALL=C sort | while IFS= read -r d; do printf '%s %s\n' "$d" "$(cat "$(dirname "$d")/at")"; done; }
start 'the first call'; trig 'the first call' t0
[ -s "$K/call" ] && grep -q "^worked${TB}" "$K/call" || { cp "$K/call" "$T/out" 2>/dev/null || :; fail 'nothing was kept (no part counted in the call note)'; }
# a move that writes a record: the own proposal made, once the call's listing asked for it
sh "$CHECKS/next-move.sh" call > "$T/out" 2>&1 && grep -q '^proposal due: ' "$T/out" || fail 'the call did not list the own proposal as due'
RC=0; sh "$CHECKS/next-move.sh" call implement-replan 'Yes, apply the reset' --review "$T/none" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && [ -f .vid/next/proposal/target ] || fail "implement-replan did not make the own proposal ($RC)"
same 'after the proposal was made'
# due under VID_WRITER_AT, beneath a read entry that kept due at the applied commit
start 'the writer call'; trig 'the writer call' t1; H=$(git rev-parse HEAD); [ "$H" != "$A0" ] || fail 'HEAD is the applied commit'
VID_WRITER_AT=$H sh "$CHECKS/writer.sh" due --why > "$T/w0" 2> "$T/out" || fail 'writer.sh due --why at HEAD failed with nothing kept'
( HERE=$CHECKS; . "$CHECKS/lib.sh"; keepstart; [ -n "${VIDK_BASE:-}" ] || exit 3; sh "$CHECKS/writer.sh" due --why > /dev/null
  VID_WRITER_AT=$H sh "$CHECKS/writer.sh" due --why ) > "$T/w1" 2> "$T/out" || fail 'writer.sh due --why beneath a read entry failed'
cmp -s "$T/w0" "$T/w1" || { diff "$T/w0" "$T/w1" > "$T/out" || :; fail 'due under VID_WRITER_AT beneath a read entry differs from due with nothing kept (above)'; }
grep -q "amend $N2\|^why $N2 " "$T/w0" || { cp "$T/w0" "$T/out"; fail "due at HEAD owes #$N2 nothing: the check proves nothing"; }
end 'the writer call'
# the apply: a write path, nothing kept or reused
start 'the apply call'; trig 'the apply call' t2; wc -l < "$K/call" > "$T/c0"; snap > "$T/s0"
RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, apply the reset' --review "$T/none" > "$T/ap" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q "^amended $N2 " .vid/tw/log || { cp "$T/ap" "$T/out"; fail "replan.sh apply did not amend #$N2 ($RC)"; }
wc -l < "$K/call" > "$T/c1"; snap > "$T/s1"
cmp -s "$T/c0" "$T/c1" || { cp "$K/call" "$T/out"; fail 'replan.sh apply counted parts kept or reused in the call note'; }
cmp -s "$T/s0" "$T/s1" || { diff "$T/s0" "$T/s1" > "$T/out" || :; fail 'replan.sh apply kept a result (above)'; }
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read after the apply failed'
same 'after the apply'
# lkeys: the keys under which the running call's note counts the lines worked out
lkeys() { awk -F'\t' '$1 == "worked" && $2 == "lines" { print $4 }' "$K/call" 2>/dev/null; }
# an answer inside the call: the lines worked out again under a new key, equal to a --full run's
sh "$CHECKS/queue.sh" ask own 'Should the digest go out on Sundays too?' > "$T/out" 2>&1 || fail 'ViD could not ask its own question'
QI=$(cut -f1 .vid/decide/queue/own | tail -n 1); [ -n "$QI" ] || fail 'the own question has no id'
start 'the answer call'; trig 'the answer call' t3; K1=$(lkeys); [ -n "$K1" ] || { cp "$K/call" "$T/out"; fail "vid-triggers' run worked out no lines (the note above)"; }
sh "$CHECKS/queue.sh" answer "own:$QI" 'Yes, Sundays too' > "$T/out" 2>&1 || fail 'the answer to the own question was refused'
trig 'after the answer' a; lkeys | grep -vx "$K1" > "$T/out" || { cp "$K/call" "$T/out"; fail 'after an answer in the call the lines were not worked out again under a new key (the note above)'; }
sh "$CHECKS/next.sh" full > "$T/out" 2>&1 || fail 'after the answer: next.sh full failed'; trig 'after the answer, --full' b; end 'the answer call'
cmp -s "$T/a" "$T/b" || { diff "$T/a" "$T/b" > "$T/out" || :; fail "after the answer: the lines differ from the --full run's (above)"; }
# two calls, nothing changed between them: the second works the lines out again and reuses none
kc() { sh -c 'HERE=$CHECKS; . "$CHECKS/lib.sh"; kcall "$1"' x "$1" > /dev/null 2>&1 || :; }
kc start; trig 'a call' t4; kc end; kc start; trig 'the next call' t5
grep -q "^worked${TB}lines${TB}" "$K/call" && ! grep -q "^reused${TB}lines${TB}" "$K/call" || { cp "$K/call" "$T/out"; fail "the next call reused the lines of the call before (the note above)"; }
kc end
echo 'next-keep-write: ok'
