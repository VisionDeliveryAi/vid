#!/bin/sh
# Purpose: selftest case — EC-3.6 (ECOSYSTEM): `eco-due <id> v<n> <date>`, the critical standing line. On the made-up hub
# (fixtures/eco-hub.sh), Shop in develop pinning I-07 v1, read from the owner's clone: no line while v1 is published with no
# served-until or one more than 30 days away; `eco-due I-07 v1 <date>` while its served-until is at most 30 days away (today's
# included) and while v1 is retired (the retired date). A version no pin names (v2) retired raises nothing. The line stands at
# every read, after the change is judged too.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-due: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode develop || fail 'the scene is wrong: develop could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
day() { awk -v n="$1" -v t="$(date -u +%s)" 'BEGIN { z = int(t / 86400) + n + 719468; e = int(z / 146097); d0 = z - e * 146097
  y0 = int((d0 - int(d0 / 1460) + int(d0 / 36524) - int(d0 / 146096)) / 365); y = y0 + e * 400; dy = d0 - (365 * y0 + int(y0 / 4) - int(y0 / 100))
  mp = int((5 * dy + 2) / 153); d = dy - int((153 * mp + 2) / 5) + 1; m = mp < 10 ? mp + 3 : mp - 9; if (m <= 2) y++; printf "%04d-%02d-%02d\n", y, m, d }'; }
# v1line <the version line>: I-07's interface with v1's line replaced, and a retired v2 under it; merged, the clone refreshed, read
v1line() { eco_hub_show interfaces/I-07/interface.md "$ECO_C1" | sed "s/^v1 | .*/$1/" > "$T/i"
  printf 'v2 | retired %s\n' "$(day 2)" >> "$T/i"; M=$(eco_hub_merge "I-07: $1" interfaces/I-07/interface.md "$T/i") && eco_clone_sync || fail 'the scene is wrong: the hub change could not be merged'
  sh "$E" judged "$M" > /dev/null 2>&1 || :; rd; }

rd; ! grep -q '^eco-due' "$T/out" || fail 'a version published with no served-until is due'
v1line "v1 | published 2026-10-01 | served-until $(day 45)"; ! grep -q '^eco-due' "$T/out" || fail 'a served-until 45 days away is due'
D=$(day 30); v1line "v1 | published 2026-10-01 | served-until $D"; grep -qx "eco-due I-07 v1 $D" "$T/out" || fail 'a served-until 30 days away is not due'
D=$(day 0); v1line "v1 | published 2026-10-01 | served-until $D"; grep -qx "eco-due I-07 v1 $D" "$T/out" || fail 'a served-until today is not due'
D=$(day 31); v1line "v1 | published 2026-10-01 | served-until $D"; ! grep -q '^eco-due' "$T/out" || fail 'a served-until 31 days away is due'
v1line 'v1 | retired 2026-11-01'; grep -qx 'eco-due I-07 v1 2026-11-01' "$T/out" || fail 'a retired version a pin names is not due'
[ "$(grep -c '^eco-due' "$T/out")" = 1 ] || fail 'the retired v2, which no pin names, is due too'
rd; grep -qx 'eco-due I-07 v1 2026-11-01' "$T/out" || fail 'the eco-due line does not stand at the next read'
exit 0
