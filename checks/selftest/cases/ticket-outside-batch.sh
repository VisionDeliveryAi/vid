#!/bin/sh
# Purpose: selftest case — tickets closed outside ViD, batched (call-cost part 8, CALL-COST §5.5): checks/github.sh tw-outside with
# several candidates at once, and checks/round.sh step calling it once for all of a round's, on the toy and the fake gh. One ticket
# closed and merged by a pull request only GitHub's search finds (`merged <n> <p>`, recorded); one closed as not planned (withdrawn
# closed-outside, its line and event); one closed whose search fails (its refusal on stderr alone, nothing else for it: not withdrawn);
# one open (nothing). The lines are today's, each ticket's alone, in the order given, exit 1 for the one failed; GitHub is called
# three times in all (one state query, one search query and that search asked again without the one GitHub failed, as the round
# read's batches are), the sign-in once; with no search failed, twice. A round with two candidates (one closed as not planned, one
# whose search fails): its `closed-outside <n> <step>` line for the first alone, one tw-outside for both. Env: CHECKS.
# selftest-reads: its fixture alone — it runs the scripts and reads only what they write, the fake gh's state and log and the shims' counts
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/call-cost.sh"
fail() { echo "ticket-outside-batch: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_hand 'candidate 1'
# tk <step> <rows>: a ticket as the round publishes one; prints its number
tk() { n=$(gh issue create -R $R --title "t $1" --body b --label ticket | sed 's/.*\///'); printf 'published %s kind=step step=%s rows=%s at=2026-11-10T10:00:00Z\n' "$n" "$1" "$2" >> .vid/tw/log; echo "$n"; }
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null
br() { git -C "$W" checkout -q -B "$1" origin/main 2>/dev/null; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m "$1"; git -C "$W" push -q -f origin "$1"; git -C "$W" rev-parse HEAD; }
pr() { gh pr create -R $R --head "$1" --base main --title t --body "$(printf 'ticket: #%s\n\nDecisions: none' "$2")" | sed 's/.*\///'; }
M=$(tk S02 ROW-001); HM=$(br tk-m); PM=$(pr tk-m "$M"); gh pr ready "$PM" -R $R; gh pr merge "$PM" -R $R --merge --match-head-commit "$HM" --body m > /dev/null; gh issue close "$M" -R $R > /dev/null
N=$(tk S03 ROW-007); gh issue close "$N" -R $R --reason 'not planned' > /dev/null
F=$(tk S04 ROW-002); gh issue close "$F" -R $R > /dev/null; mkdir -p "$FAKEGH/issues/$F"; echo 'Something went wrong while executing your query.' > "$FAKEGH/issues/$F/search-fail"
O=$(tk S05 ROW-017)
# 1. tw-outside with all four, as the round calls it
g0=$(grep -c . "$FAKEGH/log"); RC=0; sh "$GS" tw-outside "$M" "$N" "$F" "$O" > "$T/o1" 2> "$T/e1" || RC=$?
sed -n "$((g0 + 1)),\$p" "$FAKEGH/log" > "$T/g1"; cat "$T/o1" "$T/e1" "$T/g1" > "$T/out"
[ "$RC" = 1 ] || fail "tw-outside exited $RC with a search failed, not 1"
printf 'merged %s %s\nclosed-outside %s\n' "$M" "$PM" "$N" > "$T/want"; cmp -s "$T/want" "$T/o1" || fail "tw-outside's lines are not today's, in order (want: $(cat "$T/want"))"
grep -qx "ViD github: refused — the merged pull requests naming #$F could not be searched" "$T/e1" || fail "no refusal for #$F's search"
[ "$(grep -c 'refused' "$T/e1")" = 1 ] || fail 'a refusal for a ticket whose search did not fail'
grep -q "^$M	$PM\$" .vid/decide/merged-tickets || fail 'the merge the search found is not recorded'
grep -q "^withdrawn $N decision=closed-outside at=" .vid/tw/log && grep -q "^ticket issue=$N state=closed-outside" .vid/metrics-events || fail 'the ticket closed as not planned is not withdrawn closed-outside'
! grep -q "^withdrawn \($M\|$F\|$O\) " .vid/tw/log || fail 'a merged, unsearched or open ticket was withdrawn'
[ "$(grep -c '^gh api graphql ' "$T/g1")" = 3 ] || fail "GitHub was asked $(grep -c '^gh api graphql ' "$T/g1") queries, not 3 (the states, the searches, the searches again without the one failed)"
[ "$(grep -c '^gh auth ' "$T/g1")" -le 1 ] || fail 'the sign-in was checked more than once'
[ "$(grep -vc -e '^gh api graphql ' -e '^gh auth ' "$T/g1")" = 0 ] || fail 'tw-outside made a call besides its two queries and the sign-in'
echo "tw-outside, 4 candidates, 1 search failed: $(grep -c . "$T/g1") gh calls ($(grep -c '^gh api graphql ' "$T/g1") queries, $(grep -c '^gh auth ' "$T/g1") sign-in)"
# the same four with no search failing: two queries
rm -f "$FAKEGH/issues/$F/search-fail"; g0=$(grep -c . "$FAKEGH/log"); sh "$GS" tw-outside "$M" "$F" "$O" > "$T/out" 2>&1 || fail 'tw-outside failed with no search failing'
sed -n "$((g0 + 1)),\$p" "$FAKEGH/log" > "$T/g1"; [ "$(grep -c '^gh api graphql ' "$T/g1")" = 2 ] || { cat "$T/g1" >> "$T/out"; fail 'with no search failing, not two queries'; }
grep -qx "closed-outside $F" "$T/out" && grep -qx "merged $M $PM" "$T/out" || fail 'with no search failing, the lines are not today'"'"'s'
echo "tw-outside, 3 candidates, none failed: $(grep -c . "$T/g1") gh calls ($(grep -c '^gh api graphql ' "$T/g1") queries, $(grep -c '^gh auth ' "$T/g1") sign-in)"
# 2. a round's candidates, one tw-outside for all
N2=$(tk S06 ROW-006); gh issue close "$N2" -R $R --reason 'not planned' > /dev/null
F2=$(tk S07 ROW-003)  # F is withdrawn now; F2 is the round's ticket whose search fails; gh issue close "$F2" -R $R > /dev/null; mkdir -p "$FAKEGH/issues/$F2"; echo 'Something went wrong while executing your query.' > "$FAKEGH/issues/$F2/search-fail"
cc_shims "$T/shims"; cc_run step sh "$CHECKS/round.sh" step > /dev/null; cat "$T/cc.out" "$T/cc.err" > "$T/out"
grep -qx "closed-outside $N2 S06" "$T/cc.out" || fail 'the round did not withdraw the ticket closed as not planned'
! grep -q "^closed-outside $F2" "$T/cc.out" && ! grep -q "^withdrawn $F2 " .vid/tw/log || fail 'the round withdrew the ticket whose search failed'
k=$(grep -c '^x	github.sh	tw-outside	' "$T/cc.log" || true); [ "$k" = 1 ] || fail "the round started tw-outside $k times, not once"
exit 0
