#!/bin/sh
# Purpose: selftest case — two steps named in one call go out in it past the ticket limit (MAN-FIRST). On the form fixture's toy
# (fixtures/form.sh) in GitHub manual, one ticket out and open-tickets: 1, the listing warns S02 and S03 past the limit alike; then
# `publish S02 … -- publish S03 …` does both, though the first one's ticket changed the count in the second's warning, and the line kept
# with S03's yes holds the count as it was then. The limit itself changed since the listing is still shown again. A step whose warning
# is new in the call is manual-move-changed's. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "manual-publish-two-over: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
CLAUDE_CODE_SESSION_ID=two-over-case; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
HOME=$T/home; export HOME; mkdir -p "$HOME"; FAKEGH_CREATED_NOW=1; export FAKEGH_CREATED_NOW
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the call exited $RC"; }
steps() { awk '$1 == "published" { for (i = 3; i <= NF; i++) if ($i ~ /^step=/) print substr($i, 6) }' .vid/tw/log | paste -sd ' ' -; }
lim() { sed "s/^open-tickets:.*/open-tickets: $1/" .vid/tw/settings > "$T/set" && cat "$T/set" > .vid/tw/settings; grep -qx "open-tickets: $1" .vid/tw/settings || fail 'the limit was not set'; }
call; call publish S01 'Yes, publish the skeleton'; [ "$(steps)" = S01 ] || fail 'S01 was not published'
lim 1; call
for s in S02 S03; do grep -q "^warning${TB}publish${TB}$s${TB}limit${TB}1 open tickets, 2 with this one, over open-tickets: 1" .vid/next/lines || fail "the listing does not warn $s past the limit"; done
call publish S02 'Yes, publish both' -- publish S03 'Yes, publish both'
grep -q '^done publish S02' "$T/out" && grep -q '^done publish S03' "$T/out" || fail 'two steps named past the limit did not both go out in the one call'
[ "$(steps)" = 'S01 S02 S03' ] || fail "the tickets published are '$(steps)'"
awk -F'\t' '$2 == "S03" && index($3, "limit 2 open tickets, 3 with this one, over open-tickets: 1") { f = 1 } END { exit !f }' .vid/next/published || fail "S03's kept warning does not hold the count at its publish"
lim 2; call publish S04 'Yes, publish S04'
grep -q '^again publish S04' "$T/out" && [ "$(steps)" = 'S01 S02 S03' ] || fail 'S04, its limit changed since the listing, was not shown again'
echo 'manual-publish-two-over: ok'
