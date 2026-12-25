#!/bin/sh
# Purpose: selftest case — in GitHub manual the owner drops a stage's full run (PD-6), checks/close.sh and review.sh on the writer's toy and the
# fake gh: the full run's issue is told `vid: withdrawn` with their words and closed, ViD's own grade is due no more, no candidate of the same
# work comes; taken back, one is due. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
[ -f "$CHECKS/../skills/vid-accept-step/passes/review.md" ] || exit 77
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "manual-stage-run-dropped: $*" >&2; tail -n 30 "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
cs() { RC=0; sh "$CHECKS/close.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
fetch() { sh "$GS" results-fetch > "$T/out" 2>&1 || fail 'the fetch failed'; sh "$GS" round-read > .vid/round/read 2>/dev/null || fail 'the read failed'; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round .vid/decide .vid/tw/out; tw_hand 'stage-closed 0 | stand-in: RM at 000000000000 candidate 1'; tw_hand 'engines alpha'
printf 'setup-answered key=github-mode value="manual" words="manual, the self-test" at=2026-11-09T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied
gh issue create -R $R --title t0 --body b > /dev/null; tw_close 1
for r in $(sh "$CHECKS/planner.sh" rows 2>/dev/null | awk -F'\t' '$5 == 0 || $5 == 1 { print $1 }'); do tw_hand "row $r accepted-by-ruling"; done; fetch
cs ask --stage 1; N=$(sed -n 's/^asked \([0-9]*\) close stage-1$/\1/p' "$T/out"); [ -n "$N" ] || fail 'the full run was not asked'; fetch
sh "$CHECKS/review.sh" due > "$T/out" 2>&1; ok '^review stage-1 '
cs drop 1 'the next stage runs them'; [ "$RC" = 0 ] || fail 'the run could not be dropped'
grep -q '^CLOSED' "$FAKEGH/issues/$N/state" && grep -rq '^vid: withdrawn\. .*the next stage runs them' "$FAKEGH/issues/$N/comments" || fail 'its issue is open, or not told why'
sh "$CHECKS/review.sh" due > "$T/out" 2>&1; no 'stage-1'; cs owed; no '^stage 1$'; cs out; no 'stage-1'
cs drop 1 off; cs owed; ok '^stage 1$'
exit 0
