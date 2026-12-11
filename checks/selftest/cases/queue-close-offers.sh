#!/bin/sh
# Purpose: selftest case — the owner's list offers only the close answers the answer takes, checks/queue.sh on the writer's toy and the
# fake gh: a stage's full run with one chunk red, then a close item of each kind in its folders. The red chunk is offered limit alone,
# and again on it is still refused in its words, recording nothing; D1 failed, the rehearsal lost, D2 reconciled, the rest chunk lost
# and S1 lost are offered again alone; a lost chunk and a row red again after its fix again or limit; a walk refused twice again alone,
# and one not done for want of a browser again or close without the walk. vid-answer's close line names the same. Env: CHECKS.
# selftest-reads: the files skills/vid-answer/SKILL.md — the skill it reads by name
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "queue-close-offers: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cl_toy; N=$C3N; cl_s1; rq p1c1-1 "$X" alpha $(allof pass ROW-006=fail:x); rq p2c1-1 "$X" beta $(allof pass); rq p1cx-1 "$X" alpha test_other=pass; fetch; cs decide --stage 1; ok '^close-fix stage-1 ROW-006$'
# an item of each kind, in the candidate's folders
printf 'lost s1 #1\nlost p1cx #1\nlost p2c1 #1\ntwice ROW-001 now: x · before: y\n' >> "$K/items"
for d in d1 rh d2 w1; do mkdir -p "$K/$d"; done
echo 'failed d1 at migrate' > "$K/d1/items"; echo 'lost rh' > "$K/rh/items"; echo 'production of 0123456789ab reconciled at ba9876543210: again re-arms its okay #1000' > "$K/d2/items"
printf 'refused walk twice: it said; or, yours alone, close without the walk: the stage closes #1\nnot done — browser: none #1\n' > "$K/w1/items"
sh "$QS" list > "$T/l" 2>&1 || { cat "$T/l" > "$T/out"; fail 'list failed'; }
# offer <key pattern> <answers>: the list's answers for the one key matching
offer() { a=$(awk -F'\t' -v p="$1" '$2 ~ p { print $3 }' "$T/l"); [ "$(printf '%s\n' "$a" | grep -c .)" = 1 ] || { cat "$T/l" > "$T/out"; fail "not one item for $1: $a"; }
  [ "$a" = "$2" ] || fail "the list offers $a for $1, not $2"; }
offer ':red:p1c1$' 'limit "<words>"'
offer '/d1:failed:d1$' 'again "<words>"'; offer '/rh:lost:rh$' 'again "<words>"'; offer '/d2:production:' 'again "<words>"'
offer ':lost:s1:1$' 'again "<words>"'; offer ':lost:p1cx:1$' 'again "<words>"'
offer ':lost:p2c1:1$' 'again|limit "<words>"'; offer ':twice:ROW-001$' 'again|limit "<words>"'
offer '/w1:refused:' 'again "<words>"'; offer '/w1:not:' 'again "<words>" | close without the walk'
# again on the red chunk: still refused, nothing recorded
QN=$(awk -F'\t' '$2 ~ /:red:p1c1$/ { print $1 }' "$T/l"); [ -n "$QN" ] || fail 'the red chunk has no Q number'
A0=$(cat .vid/decide/queue/answers 2>/dev/null | wc -l | tr -d ' '); RC=0; sh "$QS" answer "$QN" again 'both' > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'again is for a lost chunk or a row red again after its fix; a red one has its fix ticket, or a limit' "$T/out" || fail "again on a red chunk was not refused ($RC)"
[ "$(cat .vid/decide/queue/answers 2>/dev/null | wc -l | tr -d ' ')" = "$A0" ] || fail 'a refused again was recorded'
# the skill names the same
SK=$CHECKS/../skills/vid-answer/SKILL.md
if [ -f "$SK" ]; then L=$(grep -m 1 '^- a close: ' "$SK"); case $L in *'a red chunk `limit`'*'`again` or `limit`'*'the rest chunk or S1 lost `again`'*) ;; *) fail "vid-answer's close line: $L" ;; esac
else echo 'queue-close-offers: no skills/ here: the skill line is not read'; fi
echo 'queue-close-offers: ok'
