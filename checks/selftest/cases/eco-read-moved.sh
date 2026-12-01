#!/bin/sh
# Purpose: selftest case — EC-3.3, EC-3.4 (ECOSYSTEM): the read when the hub's main moved. On the made-up hub
# (fixtures/eco-hub.sh), Shop in GitHub manual with join's baseline: a merge changing an interface, adding a decision and a page
# makes the read fetch once, write .vid/round/hub with the changed files and their differences (the interface and the decision,
# never `pages/`), and print `hub-changed <main>`; the line stands at every read until `ecosystem.sh judged <main>`, after which
# the read prints nothing and the log holds one judged record. A second merge is listed from the judged commit on alone.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-read-moved: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode manual || fail 'the scene is wrong: GitHub manual could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
fetches() { grep -c '^acme-eco/hub url$' "$FAKEGH/reads" 2>/dev/null || true; }

sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
rd; [ ! -s "$T/out" ] || fail 'the first read after the baseline prints something'
eco_hub_show interfaces/I-07/interface.md | sed 's/^contract: .*/contract: https:\/\/github.com\/acme-eco\/orders\/blob\/0123456789abcdef0123456789abcdef01234567\/docs\/contract-I-07.md/' > "$T/i"
printf '# E-002: a retired version is served a month\n\nA retired version answers for thirty days after its date.\n' > "$T/e2"
printf '<p>the proposal page</p>\n' > "$T/p"
M2=$(eco_hub_merge 'I-07 v1: a new contract; E-002' interfaces/I-07/interface.md "$T/i" decisions/E-002.md "$T/e2" pages/vid-eco-orders-1.html "$T/p") || fail 'the scene is wrong: the hub change could not be merged'
f0=$(fetches); rd
[ "$(fetches)" = $((f0 + 1)) ] || fail 'the read after a merge did not fetch once'
grep -qx "hub-changed $M2" "$T/out" || fail "the read does not print hub-changed $M2"
[ -f .vid/round/hub ] || fail 'the read after a merge did not write .vid/round/hub'
grep -q 'interfaces/I-07/interface.md' .vid/round/hub && grep -q 'decisions/E-002.md' .vid/round/hub || fail '.vid/round/hub does not list the changed files'
grep -q '0123456789abcdef0123456789abcdef01234567' .vid/round/hub || fail '.vid/round/hub does not hold the changes'"'"' differences'
! grep -q 'pages/' .vid/round/hub || fail '.vid/round/hub lists pages/, which it leaves out'
! grep -q 'systems/shop/index.md\|outside/billing.md' .vid/round/hub || fail '.vid/round/hub lists a file the merge did not change'
rd; grep -qx "hub-changed $M2" "$T/out" || fail 'the unjudged hub-changed stops showing'
sh "$E" judged "$M2" > "$T/out" 2>&1 || fail 'judged was refused'
[ "$(grep -c "	judged	$M2\$" .vid/hub/log)" = 1 ] || fail 'the log does not hold one judged record for the main'
rd; [ ! -s "$T/out" ] || fail 'a judged change still prints a line'
sh "$E" judged "$M2" > "$T/out" 2>&1 || :; [ "$(grep -c "	judged	$M2\$" .vid/hub/log)" = 1 ] || fail 'a change judged twice has two judged records'

# a second merge: listed from the judged commit on
printf '# E-003: a third rule\n\nWords.\n' > "$T/e3"
M3=$(eco_hub_merge 'E-003' decisions/E-003.md "$T/e3") || fail 'the scene is wrong: the second change could not be merged'
rd; grep -qx "hub-changed $M3" "$T/out" || fail 'the second merge is not hub-changed'
grep -q 'decisions/E-003.md' .vid/round/hub && ! grep -q 'decisions/E-002.md' .vid/round/hub || fail '.vid/round/hub does not list from the judged commit on alone'
exit 0
