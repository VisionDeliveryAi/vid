#!/bin/sh
# Purpose: selftest case — the product specification as a page for the team. On the pages' toy (its PRD holds a pilot and a
# later phase, the owner's and ViD's answers, open questions, findings, an append and the ratifications) with a STAGES.md of
# two stages: `pages.sh spec` writes .vid/pages/SPEC.md and SPEC.html and its index line; the page holds the summary and the
# goals, the users and their journeys (each actor's heading and phases), the scope by phase, and every requirement and
# invariant by feature, each drawn with `data-stage`, `data-phase` and `data-tier` (the stage from STAGES.md, `later` for a
# later item), with a filter for each of the three and a side rail for the contents; none of the owner's material: no
# answer's words, no `OQ-` (a question under the journeys too), no decisions, findings, history (`History`) or ratifications (`When it was agreed`), no source
# conflicts; a page with no tags (the PRD's) carries no filter. `pages.sh all` does not make it, and the run export (export.sh)
# leaves it out, a copy inside a share's bundle too. Nothing is written outside .vid/pages/ and .vid/pagelinks.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "pages-spec: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"
pg_toy "$T/toy"
# with no STAGES.md, one stage
sh "$CHECKS/pages.sh" spec > "$T/out" 2>&1 || fail 'pages.sh spec failed with no STAGES.md'
grep -q 'class="tagged" data-stage="1" data-phase="pilot" data-tier="T1">' .vid/pages/SPEC.html || fail 'with no STAGES.md the pilot items are not stage 1'
grep -q 'data-stage="2"' .vid/pages/SPEC.html && fail 'with no STAGES.md an item is in stage 2'
rm -rf .vid/pages .vid/pagelinks
printf '# JobDigest — STAGES\n\n```vid-stages\nSTAGE-1 | the digest and search | features: FEAT-01 FEAT-02\nSTAGE-2 | care and exit | features: FEAT-03\n```\n' > STAGES.md
awk '{ print } /^### Subscriber$/ { print "VID-QUESTION: (OQ-9) Does a subscriber confirm by a link or by a code?"; print "RESOLVED: (OQ-8) A-099 — kept private"; print "1. VID-QUESTION: (OQ-7) Should each subscriber be approved by hand?"
  print "<!-- a note of the owner"; print "over two lines -->"; print "A subscriber keeps every saved search. <!-- an inline note of the owner -->" }' PRD.md > "$T/prd" && cat "$T/prd" > PRD.md
grep -q '^VID-QUESTION: (OQ-9)' PRD.md || fail 'the toy did not take the question under its journeys'
git add STAGES.md PRD.md; git commit -qm stages
pg_snap > "$T/before"
sh "$CHECKS/pages.sh" spec > "$T/out" 2>&1 || fail 'pages.sh spec failed'
pg_snap > "$T/after"; cmp -s "$T/before" "$T/after" || { diff "$T/before" "$T/after" > "$T/out" || true; fail 'pages.sh spec wrote outside .vid/pages/ and .vid/pagelinks'; }
M=.vid/pages/SPEC.md; H=.vid/pages/SPEC.html
[ -f "$M" ] && [ -f "$H" ] || fail 'no SPEC.md or SPEC.html'
grep -q "^page: .* | $(pwd -P)/$H | " "$T/out" || fail 'the call does not print the page line'
awk -F'\t' -v h="$(pwd -P)/$H" '$1 == "spec" && $3 == h' .vid/pages/index | grep -q . || fail 'the index has no spec line'
# the parts
for h in '## The summary and the goals' '## The users and their journeys' '### Subscriber' '## The scope by phase' '## The requirements by feature'; do
  grep -qxF "$h" "$M" || fail "the page has no heading $h"; done
grep -qF 'Saves a search and confirms the address' "$M" || fail "the subscriber's journey is not on the page"
grep -qF 'G1: A subscriber receives a daily digest' "$M" || fail 'the goals are not on the page'
# every requirement and invariant, tagged
sh "$CHECKS/prd.sh" --effective PRD.md | cut -d'|' -f1 | tr -d ' ' | grep -E '^(REQ|INV)-' > "$T/ids"
[ "$(grep -c . "$T/ids")" = 11 ] || fail 'the toy does not hold 11 requirements and invariants'
tagof() { awk -v id="$1" '$0 == "</div>" { cur = ""; next } match($0, /<div class="tagged"[^>]*>/) { cur = substr($0, RSTART, RLENGTH) }
  cur != "" && index($0, "class=\"vid-id\">" id "<") { print cur; exit }' "$H"; }
while IFS= read -r i; do t=$(tagof "$i"); printf '%s\n' "$t" | grep -q 'data-stage="[^"]*" data-phase="[^"]*" data-tier="[^"]*"' || fail "$i is not drawn with its stage, phase and tier: $t"; done < "$T/ids"
[ "$(tagof REQ-001)" = '<div class="tagged" data-stage="1" data-phase="pilot" data-tier="T1">' ] || fail "REQ-001's tags: $(tagof REQ-001)"
[ "$(tagof REQ-002)" = '<div class="tagged" data-stage="2" data-phase="pilot" data-tier="T1">' ] || fail "REQ-002's tags: $(tagof REQ-002)"
[ "$(tagof REQ-020)" = '<div class="tagged" data-stage="later" data-phase="later" data-tier="T1">' ] || fail "REQ-020's tags: $(tagof REQ-020)"
[ "$(tagof INV-001)" = '<div class="tagged" data-stage="1" data-phase="pilot" data-tier="T0">' ] || fail "INV-001's tags: $(tagof INV-001)"
# the scope by phase: the later item under its phase
awk '/^## The scope by phase$/ { on = 1; next } on && /^## / { exit } on' "$M" > "$T/scope"
awk '/^### / { h = $0 } index($0, "{id: REQ-020}") { print h }' "$T/scope" | grep -qi 'later' || fail 'REQ-020 is not under the later phase'
awk '/^### / { h = $0 } index($0, "{id: REQ-001}") { print h }' "$T/scope" | grep -qi 'first version' || fail 'REQ-001 is not under the first version'
# the filters and the side rail
for k in stage phase tier; do grep -q "<select data-filter=\"$k\"" "$H" || fail "no filter for $k"; done
grep -q 'nav.contents { position: fixed' "$H" || fail 'no side rail for the contents'
# none of the owner's material
grep -qF 'A subscriber keeps every saved search.' "$M" || fail 'the line around a comment is lost'
for w in 'OQ-8' 'OQ-7' 'A-099' 'a note of the owner' 'over two lines' 'an inline note'; do grep -qF -- "$w" "$M" && fail "the page carries a question or a comment: $w"; done
# each tagged entry closed before a heading, a fold's edge or the end
awk '/<div class="tagged"/ { if (on) { print "nested"; exit } on = 1; next } on && /^<\/div>$/ { on = 0; next } on && /<h[1-4]|<details|<\/details>|<\/main>/ { print "open at: " $0; exit }' "$H" > "$T/open"
[ -s "$T/open" ] && { cp "$T/open" "$T/out"; fail 'a tagged entry is not closed before what ends it'; }
grep -qF "querySelectorAll('select[data-filter]')" "$H" || fail 'the page has no filter script'
sed -n '/^```vid-prd-answers/,/^```/p' PRD.md | sed -n 's/.*| A: \([^|]*[^| ]\) *|.*/\1/p' > "$T/answers"
[ "$(grep -c . "$T/answers")" -ge 9 ] || fail 'the toy holds fewer than nine answers'
while IFS= read -r a; do grep -qF -- "$a" "$M" && fail "an answer's words are on the page: $a"; done < "$T/answers"
for w in 'OQ-' 'History' 'When it was agreed' '## Decisions' '## Open questions' 'relevance rests on an answer' 'No source conflicts' 'Answers of yours' 'Rests on a ViD decision'; do
  grep -qF -- "$w" "$M" && fail "the page carries owner material: $w"; grep -qF -- "$w" "$H" && fail "the html carries owner material: $w"; done
# made by name alone, never by all; never put in the run export
mv "$M" "$T/spec.md"; mv "$H" "$T/spec.html"
sh "$CHECKS/pages.sh" all > "$T/out" 2>&1 || fail 'pages.sh all failed'
[ ! -e "$M" ] && [ ! -e "$H" ] || fail 'pages.sh all made the specification page'
mv "$T/spec.md" "$M"; mv "$T/spec.html" "$H"
mkdir -p .vid/shares/review/records/.vid/pages; cp "$H" .vid/shares/review/records/.vid/pages/
sh "$CHECKS/export.sh" > "$T/out" 2>&1 || fail 'the export failed'
find .vid/exports -name 'SPEC.*' > "$T/hits"; [ -s "$T/hits" ] && { cp "$T/hits" "$T/out"; fail 'the specification page is in the run export'; }
find .vid/exports -name 'PRD.html' | grep -q . || fail 'the export lost the other pages'
# a page with no tags has no filter and no rail
sh "$CHECKS/pages.sh" prd > "$T/out" 2>&1 || fail 'pages.sh prd failed'
grep -q 'data-filter\|class="tagged"\|nav.contents { position: fixed' .vid/pages/PRD.html && fail 'the PRD page gained the filter or the rail'
exit 0
