#!/bin/sh
# Purpose: selftest case — a refusal told once for each reason (FP-P4 §7 step 2), checks/round.sh's next on the ticket writer's toy and the
# fake gh. S02 held by rule B (S01 not closed), the refusal key changed twice by a new commit on the code repository's main: one
# `round-refused what=start-S02 why=<the reason>` event, though the round tried it three times. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-refused-once: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
mv0() { git -C "$T/dev" -c user.name=a -c user.email=a@b commit -q --allow-empty -m "$1"; git -C "$T/dev" push -q origin main 2>/dev/null; }
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; grep -q '^published 1$' "$T/out" && grep -q '^refused start S02' "$T/out" || fail 'S01 not published, or S02 not refused'
for i in 1 2; do mv0 "main moves $i"; rd next; grep -q '^refused start S02' "$T/out" || fail "the key changed ($i), S02 was not tried again"; done
n=$(grep -c '^round-refused what=start-S02 ' .vid/metrics-events || true); [ "$n" = 1 ] || fail "$n round-refused events for S02, not 1: $(grep '^round-refused what=start-S02 ' .vid/metrics-events)"
grep -q '^round-refused what=start-S02 why=[^ ]' .vid/metrics-events || fail 'the event names no reason'
! grep -q '^round-refused what=start-S02 why=not-ready' .vid/metrics-events || fail 'S02 was refused for readiness, not for its own reason (rule B)'
exit 0
