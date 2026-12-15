#!/bin/sh
# Purpose: selftest case — the ecosystem hub read once a call (call-cost part 8, CALL-COST §8.2 "The ecosystem hub"), checks/round.sh
# on the made-up hub (fixtures/eco-hub.sh), Shop in GitHub manual with join's baseline and a hub merge since. In a call (its folder,
# VID_CALL_DIR), two of the call's entries that read the hub (round.sh read twice, as step and the read are in one GitHub manual call)
# read its main and its pull requests once, the hub fetched once, and both leave `hub-changed <main>` in .vid/round/eco; each of
# those GitHub calls a line of the call's count. Outside a call, each read reads the hub as before. Made-up data only. Env: CHECKS.
# selftest-reads: its fixture alone — it runs the scripts and reads only what they write and the fake gh's logs
set -eu
unset VID_CALL_DIR VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-hub-once: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode manual || fail 'the scene is wrong: GitHub manual could not be set'
sh "$CHECKS/ecosystem.sh" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
printf '# E-003: a third rule\n\nWords.\n' > "$T/e3"; M3=$(eco_hub_merge 'E-003' decisions/E-003.md "$T/e3") || fail 'the scene is wrong: the hub change could not be merged'
fetches() { grep -c '^acme-eco/hub url$' "$FAKEGH/reads" 2>/dev/null || true; }
mains() { sed -n "$(($1 + 1)),\$p" "$FAKEGH/log" | grep -c '^gh api repos/acme-eco/hub/commits/main ' || true; }
rd() { sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail "round.sh read failed ($1)"; grep -qx "hub-changed $M3" .vid/round/eco || { cp .vid/round/eco "$T/out"; fail "$1: .vid/round/eco holds no hub-changed $M3"; }; }
# in a call: the hub read once
mkdir -p "$T/vcf"; VID_CALL_DIR=$T/vcf; export VID_CALL_DIR
f0=$(fetches); g0=$(grep -c . "$FAKEGH/log"); rd 'the call'"'"'s first read'; rd 'the call'"'"'s second read'
[ "$(mains "$g0")" = 1 ] || fail "the call read the hub's main $(mains "$g0") times, not once"
[ "$(fetches)" = $((f0 + 1)) ] || fail "the call fetched the hub $(( $(fetches) - f0 )) times, not once"
k=$(sed -n "$((g0 + 1)),\$p" "$FAKEGH/log" | grep -c '^gh api repos/acme-eco/hub/' || true); [ "$k" -ge 2 ] && [ "$(grep -c '^gh api repos/acme-eco/hub/' "$T/vcf/count")" = "$k" ] || { cat "$T/vcf/count" > "$T/out"; fail "the hub's $k reads are not each a line of the call's count"; }
# outside a call: each read reads the hub, as before
unset VID_CALL_DIR; g0=$(grep -c . "$FAKEGH/log"); rd 'a read outside a call'; rd 'a second read outside a call'
[ "$(mains "$g0")" = 2 ] || fail "two reads outside a call read the hub's main $(mains "$g0") times, not twice"
exit 0
