#!/bin/sh
# Purpose: selftest case — the re-plan page names exactly the posts the apply makes (BL-B1 R2.5, R2.10, R4.4; the page's part of
# manual-quoted-no-amend). On the form fixture's toy (fixtures/form.sh) in GitHub manual, S02 and S03 posted; then a decision S03's
# ticket quotes changes, and ROW-012 of S02 is reworded, nothing adding a test. The apply's own proposal (`replan.sh own`) writes its
# page: what applying does names each ticket it posts to and each new ticket, and each ticket's card says whether the apply posts to it.
# The apply (`replan.sh apply`, the review given) posts to exactly the tickets the page named, no other and none fewer, and each card
# saying it posts names one of them. Env: CHECKS.
# selftest-limit: 1500 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-page-posts: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
P=.vid/next/proposal; M=$P/REPLAN-PAGE.md
HOME=$T/home; export HOME; mkdir -p "$HOME"
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N3=$FM_N
grep -q 'D-004' ".vid/tw/out/issue-$N3.md" || { cp ".vid/tw/out/issue-$N3.md" "$T/out"; fail "#$N3 quotes no D-004: the scene is wrong"; }
sed 's/^\(- \*\*D-004\*\* RULE-001 footers name the support address in\) plain words/\1 short, plain words/' DECISIONS.md > "$T/x" && cat "$T/x" > DECISIONS.md
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/x" && cat "$T/x" > INVENTORY.md
! git diff --quiet -- DECISIONS.md INVENTORY.md || fail 'the decision or the row could not be changed'; g commit -qam 'D-004 and ROW-012 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail 'the apply'"'"'s own proposal could not be made'; cp "$M" "$T/page"; cp "$M" "$T/out"
# the page's posts: what applying does, and the cards that say the apply posts or publishes
awk '/^## What applying does$/ { f = 1; next } /^## / { f = 0 } f' "$T/page" > "$T/ap"; [ -s "$T/ap" ] || fail 'the page has no part on what applying does'
{ sed -n 's/^[0-9]*\. The ticket .*(#ticket-\([0-9]*\)).* gets its update\.$/amend \1/p' "$T/ap"; sed -n 's/^[0-9]*\. A [a-z-]* ticket is published for .*{ref: \([A-Z0-9]*\)}\.$/publish \1/p' "$T/ap"; } | sort > "$T/pp"
awk '/^\{at: / { k = $2; sub(/\}$/, "", k) } /^- The apply (posts to|publishes) this ticket\.$/ { if (k ~ /^ticket-/) { sub(/^ticket-/, "", k); print "amend " k } else { sub(/^(step|followup)-/, "", k); print "publish " k } }' "$T/page" | sort > "$T/pc"
cmp -s "$T/pp" "$T/pc" || { { echo 'what applying does:'; cat "$T/pp"; echo 'the cards:'; cat "$T/pc"; } > "$T/out"; fail 'the cards and what applying does name different posts'; }
grep -qx "amend $N2" "$T/pp" || { cp "$T/pp" "$T/out"; fail "the page does not post to #$N2, whose test was reworded"; }
# the apply's posts
printf 'none\n' > "$T/none"; RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, apply it' --review "$T/none" > "$T/ao" 2>&1 || RC=$?; cp "$T/ao" "$T/out"
[ "$RC" = 0 ] || [ "$RC" = 3 ] || fail "the apply exited $RC"
sed -nE 's/^(done|owed) (amend) #([0-9]+)( .*)?$/\2 \3/p; s/^(done|owed) (publish) ([A-Z0-9]+)( .*)?$/\2 \3/p' "$T/ao" | sort -u > "$T/pa"
cmp -s "$T/pp" "$T/pa" || { { echo 'the page:'; cat "$T/pp"; echo 'the apply:'; cat "$T/pa"; echo; cat "$T/ao"; } > "$T/out"; fail "the apply's posts are not the page's"; }
exit 0
