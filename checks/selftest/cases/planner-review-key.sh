#!/bin/sh
# Purpose: selftest case — the plan's row review is tied to what its reviewer reads, PRD.md, PLAN.md and the rows ViD added
# (`origin: plan`), not to every spec file (planner.sh review, answer, page, ratify, reviewed). On the planner's toy (fixtures/planner-toy.sh):
# (a) a review recorded with a finding on RULE-004, then STAGES.md, ARCHITECTURE.md and an inventory row ViD did not add (ROW-012)
# changed: `planner.sh reviewed` says yes, the finding is still answered, the page shows no "no review of this plan", and ratify is accepted; the review line keeps
# `hash=` (the spec files' hash when it was recorded) and holds `key=` before its `at=`; the ratified line's hash is the spec files'
# hash now. (b) A review, then an added row's text (HOS-005's) changed: `reviewed` says no, ratify is refused, "no review has this plan's hash";
# (c) likewise after PRD.md changed. (d) Two reviews of one finding each close the rounds; after an ARCHITECTURE.md change the
# page's closed note does not say the changes are not reviewed, after a PRD.md change it does. Env: CHECKS.
# selftest-reads: its fixture alone — the planner's toy, built in a scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "planner-review-key: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fresh() { cd "$T"; rm -rf toy; pt_toy "$T/toy"; }
PN=$CHECKS/planner.sh
pl() { RC=0; sh "$PN" "$@" > "$T/out" 2>&1 || RC=$?; }
printf 'none\n' > "$T/none"; printf 'finding RULE-004 | 1: vague\n' > "$T/hit"
# (a) the spec changed outside what the reviewer reads: the review stands
fresh; H0=$(sh "$PN" hash); pl review --in "$T/hit"; [ "$RC" = 0 ] || fail "(a) the review was refused ($RC)"
printf '\n' >> STAGES.md; printf '\n' >> ARCHITECTURE.md
sed 's/^\(ROW-012 | .*\)show the newest first on every page/\1show the newest job first on every page/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^ROW-012 .*newest job first' INVENTORY.md || fail '(a) ROW-012 was not changed'
[ "$(sh "$PN" hash)" != "$H0" ] || fail "(a) the spec files' hash did not change"
[ "$(sh "$PN" reviewed)" = yes ] || fail "(a) planner.sh reviewed, the take-stock's lookup, says no after STAGES.md changed"
pl answer 1 keep --words 'keep it as written'; [ "$RC" = 0 ] || fail "(a) the finding could not be answered after STAGES.md changed ($RC)"
pl page; [ "$RC" = 0 ] || fail "(a) the page failed ($RC)"
awk '$0 == "## Flags" { on = 1; next } on && /^## / { exit } on' .vid/plan/PLAN-PAGE.md > "$T/fl"; ! grep -q 'no review of this plan' "$T/fl" || fail "(a) the page says no review: $(cat "$T/fl")"
pl ratify --words 'yes'; [ "$RC" = 0 ] || fail "(a) ratify was refused after a change the reviewer does not read ($RC)"
H1=$(sh "$PN" hash); grep -q "^ratified hash=$H1 plan=[0-9a-f]* at=" .vid/plan/ratified || fail "(a) the ratified line's hash is not the spec files' hash $H1: $(cat .vid/plan/ratified)"
pl ratified; [ "$RC" = 0 ] || fail '(a) ratified does not hold after the ratification'
R=1; L=$(grep "^review $R " .vid/plan/review); case "$L" in "review $R hash=$H0 findings=1 key="*" at="*) ;; *) fail "(a) the first review's line is not of the form review <r> hash=<the spec hash> findings=1 key=<k> at=<t>: $L" ;; esac
grep -q "^finding 1 review=1 hash=$H0 key=[0-9a-f]* | RULE-004 | " .vid/plan/review || fail "(a) the finding line has no key= after its hash=: $(grep '^finding ' .vid/plan/review)"
# (b) an added row changed: the review is owed again
fresh; pl review --in "$T/none"; pl page
sed 's/^\(hostility | HOS-005 | \)Have the product send/\1Make the product send/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^hostility | HOS-005 | Make the product send' INVENTORY.md || fail '(b) HOS-005 was not changed'
[ "$(sh "$PN" reviewed)" = no ] || fail "(b) planner.sh reviewed says yes after an added row changed"
pl ratify --words 'yes'; [ "$RC" = 1 ] && grep -qF "no review has this plan's hash" "$T/out" || fail "(b) ratify passed after an added row changed ($RC)"
# (c) PRD.md changed: owed again
fresh; pl review --in "$T/none"; pl page; printf '\n' >> PRD.md
pl ratify --words 'yes'; [ "$RC" = 1 ] && grep -qF "no review has this plan's hash" "$T/out" || fail "(c) ratify passed after PRD.md changed ($RC)"
# (d) the rounds closed (two reviews of one finding each), then ARCHITECTURE.md changed: the page's closed note does not say the
# changes are not reviewed; after a PRD.md change it does
nt() { awk '$0 == "## Notes" { on = 1; next } on && /^## / { exit } on' .vid/plan/PLAN-PAGE.md; }
fresh; pl review --in "$T/hit"; pl review --in "$T/hit"; printf '\n' >> ARCHITECTURE.md; pl page
nt | grep -q 'the rounds of review are closed after review number 2' || fail "(d) the page lacks the closed note: $(nt)"
! nt | grep -q 'not reviewed' || fail "(d) after an ARCHITECTURE.md change the page says the changes are not reviewed: $(nt)"
printf '\n' >> PRD.md; pl page; nt | grep -q 'not reviewed' || fail "(d) after a PRD.md change the page does not say so: $(nt)"
exit 0
