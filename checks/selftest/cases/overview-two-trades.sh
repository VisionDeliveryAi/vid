#!/bin/sh
# Purpose: selftest case — a requirement that holds two trade-offs has two entries, `choice <id>` and `choice <id> #2` (INIT-PHASES R1, R3): `check` takes
# them, the page shows both, the requirement counts once, and a change of it makes both old. A `clear` beside a trade-off of the same requirement is refused, whichever comes first, and so is a clear `#2`. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-two-trades: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
ov_toy "$T/toy"; ov check; [ "$RC" = 0 ] || fail 'two trade-offs are refused'; ov page; ov_flat || fail 'the data'
n() { grep -c "^parts\.0\.features\.1\.$1.*=REQ-003\$" "$T/flat" || :; }
[ "$(n 'trade\.[0-9]*\.req')" = 2 ] && [ "$(n clear)" = 0 ] && [ "$(n again)" = 0 ] || fail 'the page does not show both'
[ "$(sed -n 's/^parts\.0\.features\.[0-9]*\.\(trade\|clear\|again\).*=\(REQ-[0-9]*\)$/\2/p; s/^parts\.0\.features\.[0-9]*\.trade\.[0-9]*\.req=\(.*\)/\1/p; s/^parts\.0\.features\.[0-9]*\.clear\.[0-9]*\.req=\(.*\)/\1/p' "$T/flat" | sort -u | grep -c .)" = 5 ] || fail 'a requirement is counted twice, or missing'
cp OVERVIEW.md "$T/good"; no() { ov check; [ "$RC" = 1 ] && grep -q "$1: a clear one stands alone, and REQ-00[0-9] has more than one entry\|$1.*a clear one stands alone" "$T/out" || fail "not refused: $2"; cp "$T/good" OVERVIEW.md; }
awk '/^## choice REQ-003$/ { print; print "kind: clear"; s = 1; next } /^## / { s = 0 } !s || /^of: |^$/ { print }' "$T/good" > OVERVIEW.md; no 'choice REQ-003 (line' 'a clear first, a trade-off after it'
awk '/^## choice REQ-003 #2$/ { print; print "kind: clear"; s = 1; next } /^## / { s = 0 } !s || /^of: |^$/ { print }' "$T/good" > OVERVIEW.md; no 'choice REQ-003 #2 (line' 'a clear second'
sed 's/a person gives a note up to three tags/a person gives a note up to nine tags/' PRD.md > "$T/n"; cp "$T/n" PRD.md; g commit -qam x; ov page; ov_flat || fail 'the data'; [ "$(n trade)" = 0 ] && [ "$(n again)" = 1 ] || fail 'one of the two is shown as current'
exit 0
