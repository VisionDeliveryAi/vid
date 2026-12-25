#!/bin/sh
# Purpose: selftest case — the round's long wait, checks/round.sh wait --long, beside which a run's turn ends. On the ticket writer's toy
# and the fake gh, shortened: its limit is 1800 seconds and a wait's without the word 540; its record names its process from the start, so
# the watcher and the panel find it; it renews the records' lock on its way, not only at its end; a second one beside it is `busy` at once
# and never waits behind it, and a step is `busy` too; stopped, it holds no step up.
# Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy, in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDE_PID 2>/dev/null || true
T=$(mktemp -d); P=''; trap '[ -z "$P" ] || kill "$P" 2>/dev/null || true; rm -rf "${T:?}"' EXIT
HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-wait-long: $*" >&2; cat "$T/out" "$T/w1" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round'; rd next; rd step; [ "$RC" = 0 ] || fail "step: $RC"
rec() { n=0; until [ -s .vid/round/wait ]; do n=$((n + 1)); [ "$n" -lt 100 ] || fail "$1: the wait wrote no record"; sleep 0.2; done; }
lk() { git --git-dir="$1" for-each-ref --format='%(objectname)' refs/heads/vid-state/lock 2>/dev/null; }
S=''; for g in $(find "$T" -name '*.git' -type d); do [ -z "$(lk "$g")" ] || S=$g; done; [ -n "$S" ] || fail "the scene has no records' lock"
# the short one, as a foreground command may take
( VID_WAIT_TICK=1 exec sh "$CHECKS/round.sh" wait ) > "$T/w1" 2>&1 < /dev/null & P=$!; rec wait; m=$(sed -n 's/^max=//p' .vid/round/wait); [ "$m" -gt 500 ] && [ "$m" -le 540 ] || fail "a wait's limit is $m, not 540"
kill "$P"; wait "$P" 2>/dev/null || true; P=''; rm -f .vid/round/wait
# the long one
a=$(lk "$S"); ( VID_WAIT_TICK=1 VID_WAIT_RENEW=4 exec sh "$CHECKS/round.sh" wait --long ) > "$T/w1" 2>&1 < /dev/null & P=$!; rec 'wait --long'
m=$(sed -n 's/^max=//p' .vid/round/wait); [ "$m" -gt 1700 ] && [ "$m" -le 1800 ] || fail "the long wait's limit is $m, not 1800"
[ "$(sed -n 's/^pid=//p' .vid/round/wait)" = "$P" ] || fail "its record does not name its process"
s=$(date +%s); rd wait --long; [ "$RC" = 5 ] && grep -q '^busy: round.sh wait, ' "$T/out" && [ $(($(date +%s) - s)) -lt 30 ] || fail "a second long wait ($RC) is not busy at once"
rd step; [ "$RC" = 5 ] && grep -q '^busy: round.sh wait, ' "$T/out" || fail "a step beside the wait ($RC) is not busy"
grep -qx 'claude=' .vid/round/wait || fail 'its record does not name the conversation it wakes'
n=0; until [ "$(lk "$S")" != "$a" ]; do n=$((n + 1)); [ "$n" -lt 60 ] || fail 'the long wait did not renew the lock on its way: another session may take it after 15 minutes'; kill -0 "$P" 2>/dev/null || fail 'the long wait ended'; sleep 1; done
kill -0 "$P" 2>/dev/null || fail 'the long wait ended by itself'
kill "$P"; wait "$P" 2>/dev/null || true; P=''; rd step; [ "$RC" = 0 ] || fail "a step after the wait was stopped: $RC"
# it ends with the conversation it wakes: one opened again takes the round
sleep 300 & C=$!; ( CLAUDE_PID=$C; export CLAUDE_PID; VID_WAIT_TICK=1 exec sh "$CHECKS/round.sh" wait --long ) > "$T/w1" 2>&1 < /dev/null & P=$!; rec "a conversation's wait"
kill "$C"; wait "$C" 2>/dev/null || true; n=0; while kill -0 "$P" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt 60 ] || fail 'a long wait outlives the conversation it wakes, and holds the round'; sleep 1; done; wait "$P" 2>/dev/null || true; P=''
echo 'round-wait-long: ok'
