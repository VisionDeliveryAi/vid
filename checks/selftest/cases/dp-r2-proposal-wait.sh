#!/bin/sh
# Purpose: selftest case — nothing recorded while an analysis's proposal is fresh (GM-4 E4, GM-3 U4; decisions.sh record), beside
# dp-r2-draft-wait's draft. With .vid/next/proposal/target naming HEAD, `decisions.sh record` prints `decisions wait proposal`, reads
# no description, commits nothing, leaves DECISIONS.md as it was and records no event, as a commit would make the proposal stale. With
# the target another commit, in GitHub auto, the next record records the merge's line. In GitHub manual (P9-5), on the form fixture's toy, the
# apply's own proposal made and then a file it does not read committed: record waits the same, nothing committed; a spec file committed: the
# merge's line is recorded. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/dp-record.sh"
fail() { echo "dp-r2-proposal-wait: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
H0=$(git rev-parse HEAD); cp DECISIONS.md "$T/d0"
mkdir -p .vid/next/proposal; echo "$H0" > .vid/next/proposal/target
dpr_pr 5 3 'ticket: #3

Decisions:
- pages hold 20 items | why: the list fits'
dpr_rec; [ "$RC" = 0 ] || fail "record exited $RC"
grep -qx 'decisions wait proposal' "$T/out" || fail 'no line decisions wait proposal'
[ "$(git rev-parse HEAD)" = "$H0" ] || fail 'a commit while the proposal targets HEAD'
cmp -s "$T/d0" DECISIONS.md || fail 'DECISIONS.md changed while the proposal targets HEAD'
[ "$(dpr_reads 5)" = 0 ] || fail 'the description was read while the proposal targets HEAD'
! grep -q '^decisions-recorded ' .vid/metrics-events 2>/dev/null || fail 'an event while the proposal targets HEAD'
git rev-parse HEAD~1 > .vid/next/proposal/target 2>/dev/null || echo 0123456789abcdef0123456789abcdef01234567 > .vid/next/proposal/target
dpr_rec; [ "$RC" = 0 ] || fail "record with the target moved off HEAD exited $RC"
! grep -q 'decisions wait proposal' "$T/out" || fail 'record still waits with the target moved off HEAD'
grep -q '^- \*\*D-002\*\* pages hold 20 items | why: the list fits | enforced: ticket 3 |' DECISIONS.md || fail 'the line was not recorded once the target moved off HEAD'
grep -q '^decisions-recorded pr=5 n=1 at=' .vid/metrics-events || fail 'no event once the target moved off HEAD'
# GitHub manual
T0=$T; T=$T0/m; mkdir "$T"; . "$CHECKS/selftest/fixtures/form.sh"; fm_toy "$T/toy" > "$T/out" 2>&1 || fail 'the manual toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md; g commit -qam 'ROW-012 reworded'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 && sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail "the apply's own proposal could not be made"
mkdir -p .vid/decide "$T/gh/prs/90"; printf 'ticket: #%s\n\nDecisions:\n- pages hold 20 items | why: the list fits\n' "$FM_N" > "$T/gh/prs/90/body"; echo MERGED > "$T/gh/prs/90/state"
printf '90\t%s\t%s\t%s\n' "$FM_N" 0123456789abcdef0123456789abcdef01234567 fedcba9876543210fedcba9876543210fedcba98 > .vid/decide/unit-merges
mrec() { RC=0; sh "$CHECKS/decisions.sh" record > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "GitHub manual: record exited $RC"; }
printf 'a note\n' > NOTES.txt; g add NOTES.txt; g commit -qm 'a note outside the spec'; H0=$(git rev-parse HEAD)
mrec; grep -qx 'decisions wait proposal' "$T/out" && [ "$(git rev-parse HEAD)" = "$H0" ] || fail 'GitHub manual: with the proposal fresh over another commit, record does not wait'
printf '\nA line of the PRD.\n' >> PRD.md; g commit -qam 'a spec file'
mrec; ! grep -q 'decisions wait proposal' "$T/out" && grep -q '^decisions recorded pr=90 n=1 ' "$T/out" || fail 'GitHub manual: with a spec file changed since, the line is not recorded'
T=$T0; exit 0
