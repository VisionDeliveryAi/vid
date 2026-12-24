#!/bin/sh
# Purpose: selftest case — the pages an outside team reviews (SPEC-ON-GITHUB part 2, R2). `spec-review.sh pages` writes README.md, product.md, stages.md
# and architecture.md, from the last commit, and prints each path and size. A sentence planted in each forbidden place (an answer's words, a decision's
# why, a hint, a finding, the hosting block and its part's prose, an HTML comment of one line and of many in each document, what the owner alone must do
# in a stage's card, a path of this machine) is on none of them; every requirement's and invariant's id is on product.md after its words; no mark that
# only page.sh reads is left. Outside .vid/tw/reviews/ nothing changes and no call is made. An unclosed comment, no word to look at, and a spec folder
# are refused; --without leaves a page out; a page over 500 KB is named with it. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN SPC 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT; export HOME="$T/home" VID_NET_WAIT=0; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "review-pages: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/pages-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/spec-review.sh"
sr_project "$T/toy"
cat > ARCHITECTURE.md <<'MD'
# JobDigest — ARCHITECTURE

Import court: enforce
<!-- PLANTED-arch-comment -->
<!-- a longer one
PLANTED-arch-long
with `a mark` --> 

| Module | Responsibility |
|---|---|
| app/digest | the daily digest |

VID-QUESTION: (OQ-9) PLANTED-question?

## Where it runs

PLANTED-prose on the platform.

```vid-hosting
# PLANTED-hosting-comment
platform: PLANTED-hosting
```

### Staging

PLANTED-staging-part

## Laws

- a module has a row <!-- PLANTED-inline --> here

```vid-hosting
production: PLANTED-second-block
```
MD
awk '{ print } /^### Subscriber$/ { print "<!-- PLANTED-prd-comment"; print "PLANTED-prd-long -->"; print "RESOLVED: (OQ-8) PLANTED-resolved" }
  /^```vid-prd-answers/ { print "A-777 | Q: why | A: PLANTED-answer | 2026-08-01" } /^```vid-prd-findings/ { print "F-77 | strength | blocking | REQ-001 | | evidence: PLANTED-finding" }' PRD.md > "$T/x"; cat "$T/x" > PRD.md
printf -- '- **Setting staging up still needs from you:** PLANTED-account\n  PLANTED-account-more\n\n  PLANTED-account-paragraph\n- **Why this order:** PLANTED-why-order\n- **In:** the digest. <!-- PLANTED-card -->\n' >> STAGES.md
printf '\n"PLANTED-hint"\n' >> BASELINE.md; printf -- '- **D-009** a queue | why: PLANTED-why | enforced: convention\n' >> DECISIONS.md
git add -A; git commit -qm planted; [ "$(cat ./*.md | grep -c PLANTED-)" -ge 18 ] || fail 'the toy does not hold the planted sentences'
echo "Is the digest right? See $HOME/notes and $T/toy/PRD.md" > "$T/look"
tree() { find . -type f ! -path './.git/*' ! -path './.vid/tw/reviews/*' | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(cksum < "$f")" "$f"; done; git status --porcelain -- . ':!.vid'; }
tree > "$T/before"; S pages --look-at "$T/look"; [ "$RC" = 0 ] || fail 'the pages were not made'
tree > "$T/after"; cmp -s "$T/before" "$T/after" || { diff "$T/before" "$T/after" > "$T/out" || :; fail 'something outside .vid/tw/reviews changed'; }
[ ! -s "$T/gh/log" ] && [ ! -s "$T/gh/writes" ] || fail 'the pages made a call'
P=.vid/tw/reviews/1/pages; [ "$(ls $P | tr '\n' ' ')" = 'README.md architecture.md product.md stages.md ' ] || fail "the pages are $(ls $P)"
for n in README product stages architecture; do grep -q "^  $T/toy/$P/$n.md ([0-9]* KB)$" "$T/out" || fail "the path and size of $n.md are not printed"; done
grep -rn PLANTED $P > "$T/out" && fail 'a planted sentence is on a page'
grep -n "$T\|$HOME" $P/*.md > "$T/out" && fail 'a path of this machine is on a page'
for w in 'the daily digest' 'a module has a row  here' 'Import court'; do grep -qF -- "$w" $P/architecture.md || fail "architecture.md lost: $w"; done
grep -qF 'In:** the digest.' $P/stages.md && grep -qF 'one digest a day' $P/stages.md || fail "stages.md lost a card's line"
awk '/This summary is the text as first approved\. Where a requirement below says otherwise, the requirement holds\.$/ { on = 1 } on && /\(REQ-001\)/ { f = 1 } END { exit !f }' $P/product.md || fail 'product.md does not say, above the requirements, that its summary is as first approved'
grep -qF 'Is the digest right?' $P/README.md && grep -q 'Files changed' $P/README.md && grep -q "date in the pull request's title" $P/README.md || fail 'README.md does not say what, how or until when'
sh "$CHECKS/prd.sh" --effective PRD.md | grep -E '^(REQ|INV)-' | cut -d'|' -f1 | tr -d ' ' > "$T/ids"; [ "$(grep -c . "$T/ids")" = 11 ] || fail 'the toy does not hold 11 ids'
while IFS= read -r i; do grep -qE "[A-Za-z0-9.*] ?\($i\)" $P/product.md || fail "$i is not on product.md after its words"; done < "$T/ids"
grep -nE '\{(id|ref|at|tags|chapter|!)|^:::|\[\[contents|\]\(#|As of [0-9]|<!--' $P/*.md > "$T/out" && fail 'a mark that only page.sh reads is left'
# made again, one left out; what is not committed is said and not shown
echo 'PLANTED-uncommitted' >> ARCHITECTURE.md; S pages --look-at "$T/look" --without stages; [ "$RC" = 0 ] && [ ! -e $P/stages.md ] && [ ! -e .vid/tw/reviews/2 ] || fail 'the pages were not made again without the stages'
grep -q '^not in the pages: .*ARCHITECTURE.md' "$T/out" && ! grep -rq PLANTED $P && ! grep -q stages.md $P/README.md || fail 'what is not committed is not told, or shown'
git checkout -q ARCHITECTURE.md
# refused
cp -R $P "$T/kept"; echo '<!-- never closed PLANTED-open' >> ARCHITECTURE.md; git commit -qam open; S pages --look-at "$T/look"; [ "$RC" = 1 ] && grep -q 'ARCHITECTURE.md: an HTML comment .* is not closed' "$T/out" && diff -r $P "$T/kept" > /dev/null || fail 'an unclosed comment was not refused'
git reset -q --hard HEAD^; : > "$T/none"; S pages --look-at "$T/none"; [ "$RC" = 1 ] || fail 'nothing to look at was not refused'
printf 'in-charge ana since=2026-12-01T00:00:00Z by=ana\n' > .vid/spec-folder; S pages --look-at "$T/look"; [ "$RC" = 1 ] && grep -q 'ask ana' "$T/out" || fail 'a spec folder was not refused, naming who is in charge'; rm .vid/spec-folder
awk 'BEGIN { for (i = 0; i < 9000; i++) print "- a law of the modules, number " i ", which holds for every one of them" }' >> ARCHITECTURE.md; git commit -qam big; S pages --look-at "$T/look"; grep -q 'architecture.md (.* KB): over 500 KB; leave it out with --without architecture$' "$T/out" || fail 'a page over 500 KB is not named'
S open --repo "$RV" --until 2099-01-31 --words yes; [ "$RC" = 1 ] && grep -q -- '--without architecture' "$T/out" && [ ! -s "$T/gh/writes" ] || fail 'a page over 500 KB was opened'
echo 'review-pages: ok'
