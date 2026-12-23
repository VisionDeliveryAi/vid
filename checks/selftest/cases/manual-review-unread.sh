#!/bin/sh
# Purpose: selftest case — ViD's own review of a ticket tells "no pull request" from "not looked", and asks nothing more of a ticket accepted
# outside ViD, on GitHub manual's toy and the fake gh (fixtures/accept.sh, review.sh). `review.sh prepare` with no read of GitHub's, or one that
# failed, is refused, naming the read, and keeps no none-step (R12-c); with the read, a ticket no pull request names is said so, and one its
# merged pull request names gets its brief. `review.sh due` lists the ticket with no pull request until the owner accepts it outside ViD, and not
# after (R12-d). Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
[ -f "$CHECKS/../skills/vid-accept-step/passes/review.md" ] || exit 77
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/accept.sh"; . "$CHECKS/selftest/fixtures/review.sh"
fail() { echo "manual-review-unread: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; V=.vid/decide/review; h=$(printf %.12s "$AC_C")
sh "$CHECKS/github.sh" results-fetch > "$T/out" 2>&1 || fail 'the fetch failed'
pre() { RC=0; sh "$CHECKS/review.sh" prepare "step-$AC_N" "$1" > "$T/out" 2>&1 || RC=$?; }
due() { sh "$CHECKS/review.sh" due > "$T/out" 2>&1 || fail 'due failed'; }
rm -f .vid/round/read; pre "$h"; [ "$RC" != 0 ] && grep -q 'GitHub was not read: sh checks/round.sh read' "$T/out" && [ ! -f "$V/none-step-$AC_N" ] || fail "with no read of GitHub it says there is no pull request ($RC)"
mkdir -p .vid/round; printf 'unread\tround\tno answer\n' > .vid/round/read; pre "$h"; [ "$RC" != 0 ] && [ ! -f "$V/none-step-$AC_N" ] || fail "with a read that failed it says there is no pull request ($RC)"
sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the read failed'; pre "$h"; [ "$RC" = 0 ] && grep -qx "review #$AC_N: no pull request of this ticket was found" "$T/out" && [ -f "$V/none-step-$AC_N" ] || fail "with the read, a ticket no pull request names ($RC)"
due; grep -qx "review #$AC_N $h" "$T/out" || fail 'due does not list the ticket that has no pull request'
ac_round accept "$AC_N" "$h" --outside 'accepted by hand'; grep -q "^accepted #$AC_N $h, outside ViD" "$T/out" || fail 'it was not recorded as accepted outside ViD'
due; ! grep -q "#$AC_N " "$T/out" || fail 'due still lists a ticket accepted outside ViD'
# its merged pull request, found only through the read
rv_pr merge named "ticket: #$AC_N" app/named.txt a; h=$(printf %.12s "$RV_M"); rm -f .vid/round/read; sh "$CHECKS/github.sh" results-fetch > "$T/out" 2>&1 && sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the second read failed'
pre "$h"; [ "$RC" = 0 ] && grep -q '^brief ' "$T/out" || fail "a merged pull request the read holds is not found ($RC)"
exit 0
