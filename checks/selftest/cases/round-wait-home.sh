#!/bin/sh
# Purpose: selftest case — the round's wait and a request in the spec's home (THREE-LAYERS-3, R4), GitHub auto. An answer given there ends a wait `new` at the tick that sees the home move, and the next step says it; it ends no second wait. A request
# just posted is news of the planner's own: read once, and no wait ends on it. An idle tick with a request out makes no GitHub call more than with none, and the wait never says that nothing is left. Env: CHECKS.
# selftest-reads: its fixture alone — the toy's records and the fake gh's log
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN VID_WAIT_TICK VID_WAIT_MAX 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "round-wait-home: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
ah_toy auto; rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; rm -f .vid/decide/queue/unsaid
sh "$CHECKS/event.sh" 'stage name=run state=start session=s1 records=29'; up_() { echo "$1" > "$HH/issues/$I/updated"; }; fix() { for d in "$T"/gh/issues/* "$T"/gh/prs/* "$HH"/issues/* "$HH"/prs/*; do [ -d "$d" ] && [ ! -f "$d/updated" ] && echo 2026-12-01T10:00:00Z > "$d/updated"; done; rm -f .vid/decide/queue/unsaid; :; }
wt() { rm -f .vid/decide/queue/unsaid; : > "$T/gh/log"; t0=$(date +%s); VID_WAIT_TICK=${2:-1} VID_WAIT_MAX=${1:-0} rd wait; [ "$RC" = 0 ] || fail 'the wait failed'; E=$(tail -n 1 "$T/out"); N=$(grep -c . "$T/gh/log" || :); }
fix; rd step; [ "$RC" = 0 ] || fail 'the step failed'; fix; rd step; wt; wt; [ "$E" = timeout ] || fail 'the toy does not come to rest'; N0=$N
ah_ask fix a; up_ 2026-12-01T10:01:00Z; wt 3; [ "$E" = timeout ] || fail 'the planner'"'"'s own post ended a wait'; wt; [ "$E $N" = "timeout $N0" ] || fail "an idle tick with a request out makes $N calls, not $N0: $(cat "$T/gh/log")"; rd step; ! grep -q nothing-left "$T/out" || fail 'nothing is left, it says'; fix; wt; [ "$E" = timeout ] || fail 'not at rest'
printf 'vid: answer question — May it be green?\nto: 1\n' > "$T/say"; FAKE_GH_LOGIN=ben gh issue comment "$I" -R "$HOM" --body-file "$T/say" > /dev/null; up_ 2026-12-01T10:05:00Z; wt 60 2; [ "$E" = new ] && [ $(($(date +%s) - t0)) -lt 55 ] || fail "an answer in the home did not end the wait: $E"
rd step; grep -qx 'ask-question 1 — May it be green?' "$T/out" || fail 'the step does not say it'; fix; wt; [ "$E" = timeout ] || fail 'the same answer ended a second wait'
echo 'round-wait-home: ok'
