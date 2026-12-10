#!/bin/sh
# Purpose: selftest case — the status block reads well to a new user (0.26.10.28.5, R3), on TW's toy, a made-up record set early in the run with
# nothing open: no field is a bare colon or a name with nothing after it — "steps waiting", "steps closed", "closes out", "open questions", "flags",
# the delegated answers — each says none in words; the end line reads "end: not yet, stage <n> of <m>" while the final stage has no candidate, not a
# count of unmet conditions; the findings page is named by what it is, not as a path inside ViD's folder. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "status-words: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round .vid/decide/queue; sh "$GS" round-read > .vid/round/read 2> "$T/out" || fail 'round-read failed'
grep -q '^stage:' .vid/RUN-STATE.md || sed -i.b '1a\
stage: 1' .vid/RUN-STATE.md
VID_STATUS_KEEP=1 sh "$CHECKS/queue.sh" status > "$T/out" 2>&1 || fail "status failed: $(tail -n 2 "$T/out")"
grep -q '^== where things stand' "$T/out" || fail 'no status block'
B=$(grep -nE ':[[:space:]]*$|:[[:space:]]+·|·[[:space:]]*$|[[:space:]]{2,}·| steps waiting[[:space:]]*($|·)' "$T/out" || true); [ -z "$B" ] || fail "a bare field: $B"
grep -q '^tickets: open 0 · merged 0 · items for the owner 0 · steps waiting none$' "$T/out" && grep -q '^steps closed: none · closes out: none$' "$T/out" && grep -q '^open questions: none$' "$T/out" && grep -q '^flags: no flags$' "$T/out" || fail 'an empty field does not say so in words'
grep -q '^delegated answers since the last update: none$' "$T/out" || fail 'no delegated answers is not said'
grep -qE '^end: not yet, stage [0-9]+ of [0-9]+$' "$T/out" && ! grep -q 'conditions unmet' "$T/out" || fail "the end line before the final stage's candidate: $(grep '^end:' "$T/out")"
! grep -q '\.vid/decide/queue.html' "$T/out" && grep -q '^the findings page: one page of the held rows with their records; ask to open it in your browser$' "$T/out" || fail "the findings page: $(grep 'findings page' "$T/out")"
# an open item: its count with its Q number; a stage's candidate: its line's codes with one legend, right after the stage lines
sh "$CHECKS/queue.sh" ask own 'Which colour is the footer?' > "$T/out" 2>&1 || fail 'ask own failed'; QO=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); [ -n "$QO" ] || fail 'no Q number for the item'
mkdir -p .vid/decide/stage/1/1; : > .vid/decide/stage/1/1/ask; : > .vid/decide/stage/1/1/named; echo 0123456789ab0123456789ab0123456789ab0123 > .vid/decide/stage/1/1/commit
VID_STATUS_KEEP=1 sh "$CHECKS/queue.sh" status > "$T/out" 2>&1 || fail "status failed: $(tail -n 2 "$T/out")"
grep -q "^tickets: open 0 · merged 0 · items for the owner 1 ($QO) · steps waiting none$" "$T/out" || fail "the owner's items without their Q numbers: $(grep '^tickets:' "$T/out")"
grep -q '^stage 1: candidate 1 at 0123456789ab · C3 out · ' "$T/out" || fail 'no stage line'
LG="(C3 the stage's full run · S1 its grade · D1 the staging deploy · CS the staging run · W1 the walk)"
[ "$(grep -cxF "$LG" "$T/out")" = 1 ] || fail "the stage line's codes have no legend, once: $(grep -c 'C3 the' "$T/out")"
[ "$(awk -v L="$LG" 'p ~ /^stage [0-9]+: candidate / && $0 == L { f = 1 } { p = $0 } END { print f + 0 }' "$T/out")" = 1 ] || fail 'the legend is not right after the stage lines'
echo 'status-words: ok'
