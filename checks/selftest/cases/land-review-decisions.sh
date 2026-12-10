#!/bin/sh
# Purpose: selftest case — a door draft's review record may name a decision line (checks/land.sh draft --review), on the
# writer's toy and the fake gh. A finding's ids may hold a `D-NNN` that the draft's DECISIONS.md holds (its copy, else the
# base's), a line `- **D-NNN** …`. Drafted: a draft that changes only DECISIONS.md (one line added) and PRD.md's `## Findings`
# (a promise-against-mechanism heading with its block and review line), its review naming an item and the new decision line;
# the same change with a review naming the item alone and ARCHITECTURE.md first in the evidence; a review naming a decision
# line the base holds and the draft leaves alone; a draft of the record alone, DECISIONS.md as HEAD holds it, naming a decision
# line the base holds (read from the base's copy). Refused with today's words, no draft made: a review naming a decision line
# held nowhere; a draft with no review, its refusal naming the form with `D-NNN`. Each drafted review is kept with its draft byte for byte. Env: CHECKS.
# selftest-reads: its fixture alone — builds the writer's toy in its scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-review-decisions: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
LS=$CHECKS/land.sh
grep -q '^REQ-001 |' PRD.md || fail "the toy's PRD.md does not define REQ-001"
grep -q '^- \*\*D-002\*\* ' DECISIONS.md || fail "the toy's DECISIONS.md does not hold D-002"
grep -q '^## Findings$' PRD.md && grep -q '^## Ratifications$' PRD.md || fail "the toy's PRD.md has no ## Findings before ## Ratifications"
for i in D-005 D-999; do grep -q "\*\*$i\*\*" DECISIONS.md && fail "the toy's DECISIONS.md holds $i already"; done
# chg: the mechanism-only change in the working tree: D-005 added to DECISIONS.md, and the lens's record under ## Findings
chg() { [ -z "$(git status --porcelain -- DECISIONS.md PRD.md)" ] || return 0
  printf -- '- **D-005** digests are read from the shared mail store once a day | why: one read | enforced: convention | applies-to: REQ-001\n' >> DECISIONS.md
  awk '/^## Ratifications$/ { print "### 2026-12-09 — promise against mechanism, run 1"; print ""
      print "```vid-prd-findings"; print "F-90 | final | blocking | REQ-001, DECISIONS.md:D-005 | repaired | evidence: a daily read of the shared store misses a change written and removed within the day"; print "```"; print ""
      print "review: final, round 1, 1 finding, read: PRD.md ARCHITECTURE.md DECISIONS.md INVENTORY.md"; print "" } { print }' PRD.md > "$T/p" && cp "$T/p" PRD.md
  [ -n "$(git status --porcelain -- DECISIONS.md)" ] && [ -n "$(git status --porcelain -- PRD.md)" ] || fail 'the change was not made'
  [ -z "$(git status --porcelain -- INVENTORY.md)" ] || fail 'the change touched INVENTORY.md'; }
# dr <review text> <want rc>: a draft with that review; on 0 the review must be kept with it, byte for byte
dr() { chg; printf '%s' "$1" > "$T/rv"; RC=0; sh "$LS" draft --review "$T/rv" --why 'D-005 the daily read' > "$T/out" 2>&1 || RC=$?
  [ "$RC" = "$2" ] || fail "the review '$1' gave $RC, not $2"
  if [ "$RC" = 0 ]; then n=$(sed -n 's/^draft \([0-9][0-9]*\)$/\1/p' "$T/out"); [ -n "$n" ] || fail 'no draft number'
    cmp -s "$T/rv" ".vid/decide/drafts/$n/review" || fail "the review '$1' is not kept with draft $n byte for byte"; fi; }
# drafted: the item and the decision line the draft adds
dr 'finding REQ-001, D-005 | final: blocking — a daily read of the shared store misses a change written and removed within the day
' 0
# drafted: the item alone, the architecture named first in the evidence
dr 'finding REQ-001 | final: blocking — ARCHITECTURE.md: the read named there covers one source of the two the promise names
' 0
# drafted: a decision line the base holds and the draft leaves alone
dr 'finding REQ-002, D-002 | final: blocking — the one-click unsubscribe is not carried to the shared store
' 0
# drafted: the record alone, DECISIONS.md as HEAD holds it, its review naming a decision line the base holds (the base's copy read)
awk '/^## Ratifications$/ { print "### 2026-12-09 — promise against mechanism, run 2"; print ""
    print "```vid-prd-findings"; print "F-91 | final | blocking | REQ-002, DECISIONS.md:D-002 | repaired | evidence: the unsubscribe is not carried to the shared store"; print "```"; print ""
    print "review: final, round 1, 1 finding, read: PRD.md ARCHITECTURE.md DECISIONS.md INVENTORY.md"; print "" } { print }' PRD.md > "$T/p" && cp "$T/p" PRD.md
[ -z "$(git status --porcelain -- DECISIONS.md INVENTORY.md)" ] || fail 'the record-alone change touched DECISIONS.md or INVENTORY.md'
printf 'finding REQ-002, D-002 | final: blocking — the unsubscribe is not carried to the shared store\n' > "$T/rv"; RC=0
sh "$LS" draft --review "$T/rv" --why 'the lens record alone' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "a record-alone draft naming the base's D-002 gave $RC"
n=$(sed -n 's/^draft \([0-9][0-9]*\)$/\1/p' "$T/out"); [ -n "$n" ] && [ ! -f ".vid/decide/drafts/$n/files/DECISIONS.md" ] || fail 'the record-alone draft carried DECISIONS.md, or has no number'
cmp -s "$T/rv" ".vid/decide/drafts/$n/review" || fail "the record-alone review is not kept with draft $n byte for byte"
# no review at all: the refusal names the form, and the decision line's id beside the PRD's
chg; RC=0; sh "$LS" draft --why 'D-005 the daily read' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "a draft with no --review gave $RC"
grep -qF 'finding <id>[, <id>…] | <why>' "$T/out" && grep -qF 'D-NNN' "$T/out" || fail 'the refusal of no --review does not name the form with D-NNN'
# refused, no draft made, today's words: a decision line held nowhere
n0=$(ls .vid/decide/drafts | grep -c '^[0-9]*$' || :)
dr 'finding REQ-001, D-999 | final: blocking — no such decision
' 1; grep -q 'names D-999, no row of the draft' "$T/out" || fail 'D-999 was refused without its words'
[ "$(ls .vid/decide/drafts | grep -c '^[0-9]*$' || :)" = "$n0" ] || fail 'a refused review made a draft'
exit 0
