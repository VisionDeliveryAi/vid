#!/bin/sh
# Purpose: selftest case — a re-ratification on its own opens the writer's gate (SC-5), on TW's toy in GitHub auto (GitHub manual
# asks no publish-approved event, manual-writer-gate.sh). A change to a ratified file committed, `planner.sh reratify` alone in
# new words, with no publish-approved event of its own: `writer.sh gate` passes, as that ratification (its base= and to=) carries
# the owner's yes to the landing. Then a sitting's ratification in other words than the newest publish-approved event shuts
# it, named, though its words speak of base= and to=; and its own publish-approved event opens it again. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "gate-after-reratify: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
gate() { RC=0; sh "$CHECKS/writer.sh" gate > "$T/out" 2>&1 || RC=$?; }
tw_toy "$T/toy"; gate; [ "$RC" = 0 ] || fail 'the gate refuses the clean toy'
B=$(git rev-parse HEAD); printf '\n' >> GRADING-CHECKLIST.md; g add GRADING-CHECKLIST.md && g commit -qm 'a follow-up'; L=$(git rev-parse HEAD)
gate; [ "$RC" = 1 ] && grep -q 'the plan is not ratified' "$T/out" || fail 'the gate is open before the change is ratified'
sh "$CHECKS/planner.sh" reratify --words 'Yes, the follow-up too' --base "$B" --to "$L" --held GRADING-CHECKLIST.md > "$T/out" 2>&1 || fail 'reratify was refused'
! grep -q '^publish-approved words="Yes, the follow-up too"' .vid/metrics-events || fail 'reratify wrote the event, so the case shows nothing'
gate; [ "$RC" = 0 ] || fail 'the gate is shut after a re-ratification'
W='Yes, ratify it from base=a to=b words=again'; printf '\n' >> GRADING-CHECKLIST.md; g add GRADING-CHECKLIST.md && g commit -qm 'another'
printf 'none\n' > "$T/none"; { sh "$CHECKS/planner.sh" review --in "$T/none" && sh "$CHECKS/planner.sh" page && sh "$CHECKS/planner.sh" ratify --words "$W"; } > "$T/out" 2>&1 || fail 'the sitting was refused'
gate; [ "$RC" = 1 ] && grep -q "the newest publish-approved event's words (\"Yes, publish it\") are not the newest ratification's" "$T/out" || fail "a sitting's ratification passed on the old approval"
tw_ratify 'Yes, all of it'; gate; [ "$RC" = 0 ] || fail 'the gate is shut after a sitting and its go'
exit 0
