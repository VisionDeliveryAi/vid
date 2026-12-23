#!/bin/sh
# Purpose: selftest case — a door draft's review record names what the review pass may target (checks/land.sh draft --review), on
# the writer's toy and the fake gh. A finding's target is one id or several, comma-separated; each is a row of the draft's set, or
# an id the draft's PRD.md defines (the draft's copy, else the base's): an item, a mechanism, a dimension or an answer. Accepted:
# an answer of the base's PRD alone; an item and an answer together; a row, a mechanism and a dimension together; an answer the
# draft's own PRD copy adds; an answer whose PRD row is indented. Refused with today's words, no draft made: a row defined
# nowhere, an answer defined nowhere, and a list whose one id is defined nowhere; a draft with no review, its refusal naming the form. Each accepted review is kept with its draft byte for byte. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "land-review-targets: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
LS=$CHECKS/land.sh
for i in A-003 REQ-001 A-002 MECH-01 DIM-feed-trust; do grep -q "^$i |" PRD.md || fail "the toy's PRD.md does not define $i"; done
grep -q '^A-010 ' PRD.md && fail "the toy's PRD.md defines A-010 already"
# chg: the change in the working tree, ROW-005 reset (a row of the draft's set), unless a refused draft left it there
chg() { [ -z "$(git status --porcelain -- INVENTORY.md)" ] || return 0
  awk '/^ROW-005 \|/ { sub(/the job stored once/, "the job stored once and dated") } { print }' INVENTORY.md > "$T/i" && cp "$T/i" INVENTORY.md
  [ -n "$(git status --porcelain -- INVENTORY.md)" ] || fail 'ROW-005 was not changed'; }
# dr <review text> <want rc>: a draft with that review; on 0 the review must be kept with it, byte for byte
dr() { chg; printf '%s' "$1" > "$T/rv"; RC=0; sh "$LS" draft --review "$T/rv" --why 'seen: the old words ; right: ROW-005 dated ; stays: the rest' > "$T/out" 2>&1 || RC=$?
  [ "$RC" = "$2" ] || fail "the review '$1' gave $RC, not $2"
  if [ "$RC" = 0 ]; then n=$(sed -n 's/^draft \([0-9][0-9]*\)$/\1/p' "$T/out"); [ -n "$n" ] || fail 'no draft number'
    cmp -s "$T/rv" ".vid/decide/drafts/$n/review" || fail "the review '$1' is not kept with draft $n byte for byte"; fi; }
# accepted: an answer alone; an item and an answer; a row, a mechanism and a dimension (no space after one comma, a tab in the why)
dr 'finding A-003 | the answer the change rests on is stale
' 0
dr 'finding REQ-001, A-002 | the requirement and its answer disagree
' 0
dr 'finding ROW-005,MECH-01, DIM-feed-trust | the dated job	is not in the mechanism
' 0
# refused, no draft made, today's words: a row defined nowhere, an answer defined nowhere, and a list whose one id is
# no review at all: the refusal names the form, ids comma-separated
chg; RC=0; sh "$LS" draft --why 'seen: the old words ; right: ROW-005 dated ; stays: the rest' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "a draft with no --review gave $RC"
grep -qF 'finding <id>[, <id>…] | <why>' "$T/out" || fail 'the refusal of no --review does not name the form'
n0=$(ls .vid/decide/drafts | grep -c '^[0-9]*$' || :)
dr 'finding ROW-999 | not a row of the draft
' 1; grep -q 'names ROW-999, no row of the draft' "$T/out" || fail 'ROW-999 was refused without its words'
dr 'finding A-999 | no such answer
' 1; grep -q 'names A-999, no row of the draft' "$T/out" || fail 'A-999 was refused without its words'
dr 'finding REQ-001, A-999 | one side defined nowhere
' 1; grep -q 'names A-999, no row of the draft' "$T/out" || fail 'a list holding A-999 was refused without its words'
[ "$(ls .vid/decide/drafts | grep -c '^[0-9]*$' || :)" = "$n0" ] || fail 'a refused review made a draft'
# an answer the draft's own PRD copy adds: defined there, not in the base's; and a row that copy writes with leading blanks
git checkout -q -- INVENTORY.md
{ sed 's/^A-004 |/  A-004 |/' PRD.md; printf '\n### 2026-11-09 (the self-test)\n\n```vid-prd\n'; grep '^REQ-001 |' PRD.md | sed 's/^REQ-001 |/REQ-001 AMENDED |/; s/arrive in one day/arrive in one day, or one is sent before eight/'
  printf '```\n\n```vid-prd-answers\nA-010 | human | 2026-11-09 | Q: may one be sent before eight? | A: yes, before eight | settles: REQ-001\n```\n'; } > "$T/p" && cp "$T/p" PRD.md
grep -q '^  A-004 |' "$T/p" || fail 'A-004 was not indented'
dr 'finding A-010, A-004 | the new answer is too loose, and the indented one with it
' 0
exit 0
