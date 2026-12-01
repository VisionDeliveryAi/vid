#!/bin/sh
# Purpose: selftest case — EC-3.2 (ECOSYSTEM): the quiet read. On the made-up hub (fixtures/eco-hub.sh), Shop in GitHub auto, its
# baseline recorded as join records it (`ecosystem.sh baseline`): the first read fetches the hub into .vid/hub.git and prints
# nothing (nothing moved since the baseline, no standing line); a second read with the listing unchanged makes the two GETs alone
# (the hub's main, its open pull requests), fetches nothing, does not write .vid/round/hub and prints nothing. After a merge that
# makes I-07 v1 due (served-until ten days away), the read fetches once and prints `hub-changed <main>` and `eco-due`; the next
# quiet read fetches nothing and still prints both, the change being unjudged and the version due. The wait's tick, `github.sh
# hub-list --main`, makes one GET and prints the main alone.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-read-quiet: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
fetches() { grep -c '^acme-eco/hub url$' "$FAKEGH/reads" 2>/dev/null || true; }
gets() { grep -c '^acme-eco/hub GET ' "$FAKEGH/reads" 2>/dev/null || true; }
# day <n>: the UTC date n days from today, YYYY-MM-DD
day() { awk -v n="$1" -v t="$(date -u +%s)" 'BEGIN { z = int(t / 86400) + n + 719468; e = int(z / 146097); d0 = z - e * 146097
  y0 = int((d0 - int(d0 / 1460) + int(d0 / 36524) - int(d0 / 146096)) / 365); y = y0 + e * 400; dy = d0 - (365 * y0 + int(y0 / 4) - int(y0 / 100))
  mp = int((5 * dy + 2) / 153); d = dy - int((153 * mp + 2) / 5) + 1; m = mp < 10 ? mp + 3 : mp - 9; if (m <= 2) y++; printf "%04d-%02d-%02d\n", y, m, d }'; }

sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline (join'"'"'s record of the hub'"'"'s main) was refused'
grep -q "	baseline	$ECO_MAIN\$" .vid/hub/log || fail 'the baseline is not recorded in .vid/hub/log at the hub'"'"'s main'
rd; [ ! -s "$T/out" ] || fail 'the first read after the baseline prints something, with nothing moved and no standing line'
[ "$(fetches)" -ge 1 ] && git --git-dir=.vid/hub.git cat-file -e "$ECO_MAIN^{commit}" || fail 'the first read did not fetch the hub into .vid/hub.git'
grep -qx "main	$ECO_MAIN" .vid/hub/seen || fail '.vid/hub/seen does not hold the hub'"'"'s main'

# quiet: the listing unchanged — two GETs, no fetch, .vid/round/hub not written, nothing printed
rm -f .vid/round/hub; f0=$(fetches); g0=$(gets); rd
[ ! -s "$T/out" ] || fail 'a quiet read prints something, with no standing line'
[ "$(fetches)" = "$f0" ] || fail 'a quiet read fetched the hub'
[ "$(gets)" = $((g0 + 2)) ] || fail "a quiet read made $(( $(gets) - g0 )) GETs on the hub, not two (its main, its open pull requests)"
[ ! -e .vid/round/hub ] || fail 'a quiet read wrote .vid/round/hub'

# a merge making I-07 v1 due: fetched once, hub-changed and eco-due; then quiet, both still printed
D=$(day 10); eco_hub_show interfaces/I-07/interface.md | sed "s/^v1 | published 2026-10-01\$/v1 | published 2026-10-01 | served-until $D/" > "$T/i"
grep -q "served-until $D" "$T/i" || fail 'the scene is wrong: the interface could not be changed'
M2=$(eco_hub_merge 'I-07 v1 served until soon' interfaces/I-07/interface.md "$T/i") || fail 'the scene is wrong: the hub change could not be merged'
f0=$(fetches); rd
[ "$(fetches)" = $((f0 + 1)) ] || fail 'the read after a merge did not fetch the hub once'
grep -qx "hub-changed $M2" "$T/out" || fail "the read after a merge does not print hub-changed $M2"
grep -qx "eco-due I-07 v1 $D" "$T/out" || fail "the read does not print eco-due I-07 v1 $D for a version served until ten days away"
rm -f .vid/round/hub; f0=$(fetches); g0=$(gets); rd
[ "$(fetches)" = "$f0" ] && [ "$(gets)" = $((g0 + 2)) ] && [ ! -e .vid/round/hub ] || fail 'the second read after the merge was not quiet (a fetch, or .vid/round/hub written, or not two GETs)'
grep -qx "hub-changed $M2" "$T/out" || fail 'a quiet read drops the unjudged hub-changed line'
grep -qx "eco-due I-07 v1 $D" "$T/out" || fail 'a quiet read drops the standing eco-due line'

# the wait's tick: one GET, the main alone
g0=$(gets); sh "$CHECKS/github.sh" hub-list --main > "$T/out" 2>&1 || fail 'github.sh hub-list --main failed'
[ "$(gets)" = $((g0 + 1)) ] || fail "the tick's listing made $(( $(gets) - g0 )) GETs, not one"
[ "$(cat "$T/out")" = "main	$M2" ] || fail 'the tick'"'"'s listing does not print the hub'"'"'s main alone'
exit 0
