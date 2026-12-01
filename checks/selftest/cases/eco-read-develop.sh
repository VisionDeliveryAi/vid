#!/bin/sh
# Purpose: selftest case — EC-3.2, EC-3.3 (ECOSYSTEM): develop's read, from the owner's clone named in .vid/ecosystem, with no
# network call. On the made-up hub (fixtures/eco-hub.sh), Shop in develop: the read reads the clone's main alone (no gh call at
# all, no .vid/hub.git); a merge on the hub the clone has not taken is not seen; after the owner's refresh the read lists the
# change in .vid/round/hub and prints `hub-changed <main>` until judged; an open pull request on the hub is never listed (the clone
# holds none). With no clone: named, the read is refused, saying so, and calls nothing. A project with no block and no
# .vid/ecosystem prints nothing.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-read-develop: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode develop || fail 'the scene is wrong: develop could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
calls() { cat "$FAKEGH/log" 2>/dev/null | grep -c . || true; }
c0=$(calls)

sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
grep -q "	baseline	$ECO_MAIN\$" .vid/hub/log || fail 'develop'"'"'s baseline is not the clone'"'"'s main'
rd; [ ! -s "$T/out" ] || fail 'the read prints something, with nothing moved'
printf '# E-002\n\nWords.\n' > "$T/e2"; M2=$(eco_hub_merge 'E-002' decisions/E-002.md "$T/e2") || fail 'the scene is wrong: the hub change could not be merged'
N=$(eco_hub_pr vid-eco/orders-2 'a proposal' decisions/E-003.md "$T/e2") || fail 'the scene is wrong: the pull request could not be made'
rd; [ ! -s "$T/out" ] || fail 'develop saw a merge the clone has not taken'
eco_clone_sync || fail 'the scene is wrong: the clone could not be refreshed'
rd; grep -qx "hub-changed $M2" "$T/out" || fail 'after the refresh the read does not print hub-changed'
! grep -q '^hub-proposal' "$T/out" || fail 'develop listed a pull request'
grep -q 'decisions/E-002.md' .vid/round/hub || fail '.vid/round/hub does not list the change'
! grep -q 'E-003' .vid/round/hub || fail '.vid/round/hub lists the pull request'"'"'s file'
rd; grep -qx "hub-changed $M2" "$T/out" || fail 'the unjudged hub-changed stops showing'
sh "$E" judged "$M2" > "$T/out" 2>&1 || fail 'judged was refused in develop'
rd; [ ! -s "$T/out" ] || fail 'the judged change still prints a line'
[ "$(calls)" = "$c0" ] || fail "develop's read made $(( $(calls) - c0 )) gh calls, not none"
[ ! -e .vid/hub.git ] || fail 'develop'"'"'s read made .vid/hub.git'

# no clone named: refused, nothing called
mv .vid/ecosystem "$T/eco"; if sh "$E" read > "$T/out" 2>&1; then fail 'a develop read with no clone: was not refused'; fi
grep -q 'clone:' "$T/out" || fail 'the refusal does not name clone:'; mv "$T/eco" .vid/ecosystem
[ "$(calls)" = "$c0" ] || fail 'the refused read made a gh call'

# a project with no block and no .vid/ecosystem: nothing printed, nothing called
mkdir "$T/plain"; cd "$T/plain"; git init -q; printf '# Plain\n' > ARCHITECTURE.md; eco_g add -A; eco_g commit -qm plain
sh "$E" read > "$T/out" 2>&1 || fail 'the read failed in a project with no block'
[ ! -s "$T/out" ] && [ ! -e .vid ] && [ "$(calls)" = "$c0" ] || fail 'a project with no block prints, writes or calls something'
exit 0
