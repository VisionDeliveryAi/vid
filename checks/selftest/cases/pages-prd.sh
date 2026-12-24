#!/bin/sh
# Purpose: selftest case — the PRD as a page (usability, B2). On the pages' toy, with an append that amends A-001 and
# adds a ViD answer never shown: `pages.sh prd` writes .vid/pages/PRD.md whose head line carries six of `prd.sh
# --report`'s figures, each equal; parts 2 to 6 (the summary, the qualities, the features, the decisions, the open
# questions) hold every effective item of `prd.sh --effective` by id, each requirement's ways to fail from
# `--failifs` word for word and in order, a point for each numbered part or semicolon and never a cut at an "or", "Must never break" on each T0 item and "Rests on a ViD decision" on each provisional one,
# each feature headed with its counts from `--pause`; REQ-002 and A-001 only in their latest wording; the owner's answers
# under "Yours" and ViD's under "ViD's", each marked seen or not; the open questions; every quality, the one ruled out
# last; the append as history under its warning, and the summary said to be as first approved, and the ratification lines. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/prd-known-good.md — the fixture it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "pages-prd: $*" >&2; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"
pg_toy "$T/toy"
cat >> PRD.md <<'MD'

### 2026-08-30 (owner answer)

```vid-prd-answers
A-001 AMENDED | human | 2026-08-30 | Q: one digest per search or one combined? | A: per search, always | settles: REQ-001
A-010 | model_proposed | 2026-08-30 | Q: which hour by default? | A: seven in the morning | settles: REQ-020
```
MD
sh "$CHECKS/pages.sh" prd > "$T/out" 2>&1 || { cat "$T/out" >&2; fail 'prd failed'; }
M=.vid/pages/PRD.md; [ -f "$M" ] || fail 'no page'
sec() { awk -v h="## $1" '$0 == h { on = 1; next } on && /^## / { exit } on' "$M"; }
body=$(awk '/^## The summary$/ { on = 1 } /^## History/ { on = 0 } on' "$M")
# the head: six figures of --report, each equal
R=$(sh "$CHECKS/prd.sh" PRD.md --report 2>/dev/null | grep '^prd:' || true)
fig() { printf '%s\n' "$R" | tr ' ' '\n' | sed -n "s/^$1=//p" | head -n 1; }
head=$(awk '/^## /{exit} /^Requirements: /' "$M")
[ "$head" = "Requirements: $(fig demand) · Features: $(fig features) · Open questions: $(fig open-OQs) · Answers of yours: $(printf '%s\n' "$R" | sed -n 's/.*(human=\([0-9]*\).*/\1/p') · Answers of ViD's: $(printf '%s\n' "$R" | sed -n 's/.* model=\([0-9]*\)).*/\1/p') · Findings: $(fig findings)" ] || fail "the head differs from --report: $head"
# every effective item, by id, in parts 2 to 6
sh "$CHECKS/prd.sh" --effective PRD.md | cut -d'|' -f1 | tr -d ' ' > "$T/ids"
[ "$(grep -c . "$T/ids")" = 13 ] || fail 'the fixture does not hold 13 effective items'
while IFS= read -r i; do printf '%s\n' "$body" | grep -qF "{id: $i}" || fail "$i is on none of parts 2 to 6"; done < "$T/ids"
# the latest wording only
printf '%s\n' "$body" | grep -qF 'stops all digests for that address within one day.' || fail "REQ-002's amended wording is not shown"
printf '%s\n' "$body" | grep -qF 'stops all digests for that address.' && fail "REQ-002's replaced wording is shown"
printf '%s\n' "$body" | grep -qF 'per search, always' || fail "A-001's latest answer is not shown"
printf '%s\n' "$body" | grep -qF 'combined digests bury the niche searches' && fail "A-001's replaced answer is shown"
# the ways to fail, word for word, in the requirement's entry; none here holds a number or a semicolon, so each stands whole
points() { awk -v a="{at: $(printf '%s' "$1" | tr 'A-Z' 'a-z')}" '$0 == a { on = 1; next } on && (/^\{at: / || /^(::: |## )/) { exit } on && /^It fails if:$/ { f = 1; next } f && /^- / { p = 1; print; next } p { exit }' "$M"; }
sh "$CHECKS/prd.sh" --failifs PRD.md > "$T/fi"; [ -s "$T/fi" ] || fail 'the fixture holds no way to fail'
while IFS="$(printf '\t')" read -r i f; do [ "$(points "$i")" = "- $f" ] || { points "$i" >&2; fail "$i: its way to fail does not stand whole, word for word"; }; done < "$T/fi"
# marks: must never break on the T0 items, a ViD decision on the provisional ones
[ "$(printf '%s\n' "$body" | grep -cx 'Must never break')" = 2 ] || fail 'not two "Must never break"'
[ "$(printf '%s\n' "$body" | grep -cx 'Rests on a ViD decision')" = 3 ] || fail 'not three "Rests on a ViD decision"'
for i in inv-001 inv-002; do printf '%s\n' "$body" | awk -v a="{at: $i}" '$0 == a { on = 1; next } on && /^\{at: / { exit } on' | grep -qx 'Must never break' || fail "$i is not marked must never break"; done
for i in req-003 req-006 inv-002; do printf '%s\n' "$body" | awk -v a="{at: $i}" '$0 == a { on = 1; next } on && /^\{at: / { exit } on' | grep -qx 'Rests on a ViD decision' || fail "$i is not marked as resting on a ViD decision"; done
# the features, each with its --pause counts
sh "$CHECKS/prd.sh" PRD.md --pause 2>/dev/null | grep -E '^  FEAT-[0-9]+ \|' > "$T/fe" || true
[ "$(grep -c . "$T/fe")" = 3 ] || fail 'the fixture does not have three features'
while IFS='|' read -r id g n pd t0; do n=$(echo $n); pd=$(echo $pd | sed 's/pilot demand //'); t0=$(echo $t0 | sed 's/T0 //')
  w=requirements; [ "$pd" = 1 ] && w=requirement
  sec 'The features' | grep -qxF "::: fold $n — $pd $w in the first version, $t0 must never break {id: $(echo $id)}" || fail "the feature $n is not headed with its counts"; done < "$T/fe"
printf '%s\n' "$body" | grep -qxF '::: fold Beyond the features' || fail 'the items under no feature have no block'
# the decisions: yours and ViD's, never mixed
Y=$(sec Decisions | awk '/^### Yours$/ { on = 1; next } /^### / { on = 0 } on'); V=$(sec Decisions | awk "/^### ViD's\$/ { on = 1; next } /^### / { on = 0 } on")
for a in A-001 A-002 A-003 A-004 A-006 A-008 A-009; do printf '%s\n' "$Y" | grep -qF "{id: $a}" || fail "$a is not under Yours"; printf '%s\n' "$V" | grep -qF "{id: $a}" && fail "$a is under ViD's"; done
for a in A-005 A-007 A-010; do printf '%s\n' "$V" | grep -qF "{id: $a}" || fail "$a is not under ViD's"; printf '%s\n' "$Y" | grep -qF "{id: $a}" && fail "$a is under Yours"; done
printf '%s\n' "$V" | grep -F '{id: A-005}' | grep -q 'you have seen this' && printf '%s\n' "$V" | grep -F '{id: A-010}' | grep -q 'not shown to you yet' || fail "ViD's answers are not marked seen or not"
# the open questions; the qualities, the one ruled out last
O=$(sec 'Open questions'); printf '%s\n' "$O" | grep -qF '{id: OQ-1}' && printf '%s\n' "$O" | grep -qF '{id: OQ-3}' || fail 'an open question is missing'
printf '%s\n' "$O" | grep -qF 'OQ-2' && fail 'a resolved question is listed as open'
Q=$(sec 'The qualities it must have' | grep '^- ')
[ "$(printf '%s\n' "$Q" | grep -c .)" = 6 ] || fail 'not six qualities'
printf '%s\n' "$Q" | tail -n 1 | grep -q 'Technical SEO contract.*Not needed (your ruling)' || fail 'the quality ruled out is not last, as not needed'
[ "$(printf '%s\n' "$Q" | grep -c 'Needs it')" = 5 ] || fail 'not five qualities needed'
# the summary as written; history under its warning; the ratification lines
sec 'The summary' | grep -qF 'JobDigest merges two job feeds into one deduplicated listing store' || fail 'the summary is not as written'
# an append since: the summary, which is frozen, opens by saying so, above the requirements, on this page and the team's; none, no such line
SF='This summary is the text as first approved. Where a requirement below says otherwise, the requirement holds.'
first() { awk '/^## The summary/ { on = 1; next } on && NF { print; exit }' "$1"; }
[ "$(first "$M")" = "$SF" ] || fail 'the summary does not open by saying it is the text as first approved'
[ "$(awk -v s="$SF" '$0 == s { on = 1 } on && /^\{at: req-/ { print "yes"; exit }' "$M")" = yes ] || fail 'no requirement stands below that line'
mkdir "$T/none"; ( cd "$T/none"; mkdir .vid; sed '/^## Appends$/,$d' "$T/toy/PRD.md" > PRD.md; for p in prd spec; do sh "$CHECKS/pages.sh" $p; done ) > "$T/out" 2>&1 || fail 'the pages with no append failed'
[ -n "$(first "$T/none/$M")" ] && ! grep -qF 'as first approved' "$T/none/.vid/pages/PRD.md" "$T/none/.vid/pages/SPEC.md" || fail 'with no append the summary is said to be replaced'
H=$(sec 'History: what changed after the final wording was agreed')
printf '%s\n' "$H" | grep -qxF 'Wording here may have been replaced since. Parts 2 to 6 show what holds now.' || fail 'the history has no warning'
printf '%s\n' "$H" | grep -qxF '::: fold 2026-08-29 (owner answer)' && printf '%s\n' "$H" | grep -qxF '::: fold 2026-08-30 (owner answer)' || fail 'an append is not its own block'
[ "$(sec 'When it was agreed' | grep -c '^- 2026-08-2')" = 3 ] || fail 'the ratification lines are not shown'
[ -f .vid/pages/PRD.html ] || fail 'no html'
# a ViD answer revised since it was shown is not said to be seen: its shown: sum no longer matches its words
sed 's/A: cap at ten saved searches per subscriber for MVP/A: cap at twelve saved searches per subscriber for MVP/' PRD.md > P.x && mv P.x PRD.md
sh "$CHECKS/pages.sh" prd > "$T/out" 2>&1 || fail 'prd with a revised answer failed'
grep -F '{id: A-005}' "$M" | grep -qF 'twelve' || fail 'the revised answer is not shown'
grep -F '{id: A-005}' "$M" | grep -qF 'you have seen this' && fail 'an answer revised since it was shown is said to be seen'
grep -F '{id: A-007}' "$M" | grep -qF 'you have seen this' || fail 'an answer shown as it stands is not said to be seen'
# a fail-if in points: at its numbers, else at its semicolons; never at an "or", at a "(n)" in a sentence or inside brackets
cat > "$T/w1" <<'TXT'
(1) a matching job is missing;
(2) a search misses a job, one whose employer or location holds it included; or its count is wrong, as in (1);
(3) a sign (a comma; (4) a dash; or a dot) stops the search, or the page is empty, as in (2) or worse
TXT
cat > "$T/w2" <<'TXT'
a digest repeats a job, or loses one;
or two digests (one early; one late) arrive in a day;
the hour [the owner's; the reader's] is wrong or ignored
TXT
for w in w1 w2; do f=$(tr '\n' ' ' < "$T/$w" | sed 's/ $//')
  awk -v f="$f" '/^REQ-003 \| / { sub(/fail-if: [^|]*[^| ]/, "fail-if: " f) } { print }' PRD.md > P.x && mv P.x PRD.md
  [ "$(sh "$CHECKS/prd.sh" --failifs PRD.md | sed -n 's/^REQ-003[[:space:]]//p')" = "$f" ] || fail "$w was not put in"
  sh "$CHECKS/pages.sh" prd > "$T/out" 2>&1 || fail "prd with $w failed"
  points REQ-003 > "$T/pt"; [ "$(sed 's/^- //' "$T/pt" | tr '\n' ' ' | sed 's/ $//')" = "$f" ] || { cat "$T/pt" >&2; fail "$w: a word of the way to fail is lost or moved"; }
  sed 's/^- //' "$T/pt" | cmp -s - "$T/$w" || { cat "$T/pt" >&2; fail "$w: the points are not those of the text"; }; done
# the older grammar: five positions (the priority column), the header line under the seed, read as prd.sh reads it
mkdir "$T/old"; cd "$T/old"; mkdir .vid
awk '{ print } /^## Seed$/ { print ""; print "grammar: 0.9.4" }' "$CHECKS/selftest/fixtures/prd-known-good.md" > PRD.md
sh "$CHECKS/pages.sh" prd > "$T/out" 2>&1 || fail 'prd in the older grammar failed'
grep -qE '^\*\*P[0-9]\*\* ' "$M" && fail 'a requirement shows its priority in place of its words'
sh "$CHECKS/prd.sh" --effective PRD.md | awk -F'|' '$1 ~ /^(REQ|INV)-/ { s = $5; gsub(/^ +| +$/, "", s); print s }' > "$T/st"
[ -s "$T/st" ] || fail 'the older fixture holds no requirement'
while IFS= read -r s; do grep -qxF "**$s** {id: $(grep -F "| $s |" PRD.md | head -n 1 | cut -d' ' -f1)}" "$M" || fail "a requirement in the older grammar is not shown by its words: $s"; done < "$T/st"
exit 0
