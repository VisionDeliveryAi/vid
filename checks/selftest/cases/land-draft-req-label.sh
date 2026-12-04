#!/bin/sh
# Purpose: selftest case — a decision labelled with a requirement the same draft adds lands (BL-B2 R3, FP-P2 §11.2 for REQ labels),
# checks/land.sh on the writer's toy in GitHub auto and the fake gh, with the real pre-commit hook and stand-in courts (as
# fixtures/stub-courts.sh writes them). A draft adds a made-up REQ-030 to PRD.md, a row ROW-078 derived from it (placed in S04) and a
# decision labelled `applies-to: REQ-030`: it is drafted with no refusal and lands, and the decision line is in HEAD's DECISIONS.md.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-draft-req-label: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"; LS=$CHECKS/land.sh
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
sed "s/^open-tickets: 2$/open-tickets: 9/" .vid/tw/settings > "$T/st" && cp "$T/st" .vid/tw/settings
tw_start S02 || fail "S02 was refused: $(cat "$T/start")"; tw_start S03 || fail "S03 was refused: $(cat "$T/start")"
tw_closed S02; tw_closed S03; tw_start S04 || fail "S04 was refused: $(cat "$T/start")"
# the real commit check, its courts stood in for, switched on
mkdir -p checks/hooks .ran .fail
for c in placement conformance imports seams inventory census design-cite prd harness; do
  printf '#!/bin/sh\n# Purpose: stub court %s\nmkdir -p .ran; : > .ran/%s\nif [ -f .fail/%s ]; then echo "%s refuses" >&2; exit 1; fi\necho "%s ok"\n' "$c" "$c" "$c" "$c" "$c" > "checks/$c.sh"; done
cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" checks/labels.sh; printf '# stub lawfiles\n' > checks/lawfiles
printf '.ran/\n.fail/\n' >> .gitignore; g add -A && g commit -qm 'the commit check and its stand-in courts' || fail 'the hook could not be committed'
git config core.hooksPath checks/hooks
# the draft: REQ-030 added, ROW-078 derived from it and placed in S04, and a decision labelled with the requirement
awk '/^REQ-012 \|/ { print; print "REQ-030 | functional | T2 | A digest names the day it covers. | fail-if: a digest names no day | serves: a reader knows what it holds | phase: pilot | feature: FEAT-01"; next } { print }' PRD.md > "$T/prd" && cp "$T/prd" PRD.md
grep -q '^REQ-030 |' PRD.md || fail 'REQ-030 was not added to PRD.md'
awk '/^ROW-020 \|/ { print; print "ROW-078 | behavior | REQ-030 | (process) | n/a | A digest names the day it covers. Fails if a digest names no day. | REQ-030 | owed: spec-only — ticket"; next } { print }' INVENTORY.md > "$T/inv" && cp "$T/inv" INVENTORY.md
sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed 's/^\(step S04 .*rows: [^|]*RULE-004\) /\1 ROW-078 /; s/^\(needs ROW-002 .*RULE-004\) /\1 ROW-078 /' > "$T/plan"
grep -q 'RULE-004 ROW-078 |' "$T/plan" || fail 'the plan block does not place ROW-078 in S04'
printf -- '- **D-005** a digest names its day | why: a reader skims it | enforced: convention | applies-to: REQ-030\n' >> DECISIONS.md
printf 'none\n' > "$T/rv"
sh "$LS" draft --review "$T/rv" --why 'REQ-030 added with its row and decision' --plan "$T/plan" > "$T/out" 2>&1 || fail 'the draft was refused'
grep -qx 'draft 1' "$T/out" || fail 'no draft 1'
! grep -q 'refused' "$T/out" || fail 'the draft printed a refusal'
sh "$LS" 1 --words 'Yes, land it' > "$T/out" 2>&1 || fail 'the landing was refused'
grep -q '^landed 1 at ' "$T/out" || fail 'no landed line'
git show HEAD:DECISIONS.md | grep -q '^- \*\*D-005\*\* .*| applies-to: REQ-030$' || fail "the decision is not in HEAD's DECISIONS.md"
git show HEAD:PRD.md | grep -q '^REQ-030 |' || fail "REQ-030 is not in HEAD's PRD.md"
exit 0
