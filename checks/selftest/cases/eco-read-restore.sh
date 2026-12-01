#!/bin/sh
# Purpose: selftest case — EC-3.2, EC-3.3 (ECOSYSTEM): the read after the records are restored. On the made-up hub
# (fixtures/eco-hub.sh), Shop in GitHub auto with join's baseline, then a change merged and read but not judged. Its records
# (.vid/hub/seen, .vid/hub/log, as state-save keeps them; never the mirror) put into an empty folder holding Shop's repository:
# with the hub unchanged the listing equals what was seen, yet the mirror lacks the seen main, so the read fetches it, lists the
# change merged after the baseline in .vid/round/hub and prints `hub-changed`; a second read fetches nothing and judges nothing
# again. With no baseline at all (a system joined by hand), the first read takes the hub's main as its baseline, prints
# `hub-baseline <main12>` once and lists nothing on main; the next read prints no hub-baseline.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-read-restore: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
fetches() { grep -c '^acme-eco/hub url$' "$FAKEGH/reads" 2>/dev/null || true; }

sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
printf '# Desk\n\nThe help desk: it reads orders.\n' > "$T/desk"
M2=$(eco_hub_merge 'Desk is described' systems/desk/system.md "$T/desk") || fail 'the scene is wrong: the hub change could not be merged'
rd; grep -qx "hub-changed $M2" "$T/out" || fail 'the read after the merge does not print hub-changed'

# the records restored into an empty folder: the mirror fetched, the change since the baseline listed
mkdir "$T/home2"; git clone -q "$T/shop" "$T/home2/shop" || fail 'the scene is wrong: Shop could not be cloned'
cp -R .vid "$T/v"; rm -rf "$T/v/hub.git" "$T/v/round"; cp -R "$T/v" "$T/home2/shop/.vid"; cd "$T/home2/shop"
[ ! -e .vid/hub.git ] || fail 'the scene is wrong: the restored folder holds a mirror'
f0=$(fetches); rd
[ "$(fetches)" = $((f0 + 1)) ] || fail 'the read in the restored folder did not fetch the hub, though the mirror lacks the seen main'
git --git-dir=.vid/hub.git cat-file -e "$M2^{commit}" || fail 'the restored folder'"'"'s mirror does not hold the hub'"'"'s main after the read'
grep -qx "hub-changed $M2" "$T/out" || fail 'the restored read does not print the unjudged hub-changed'
[ -f .vid/round/hub ] && grep -q 'systems/desk/system.md' .vid/round/hub || fail 'the change merged after the baseline is not listed in .vid/round/hub'
! grep -q 'interfaces/I-07/interface.md' .vid/round/hub || fail '.vid/round/hub lists a file that did not change after the baseline'
! grep -q '^hub-baseline' "$T/out" || fail 'a restored read with a baseline prints hub-baseline'
cp .vid/hub/log "$T/log0"; f0=$(fetches); rd
[ "$(fetches)" = "$f0" ] || fail 'a second read in one call fetched again'
cmp -s .vid/hub/log "$T/log0" || fail 'a second read wrote to .vid/hub/log (judged again)'
grep -qx "hub-changed $M2" "$T/out" || fail 'the second read drops the unjudged hub-changed'

# no baseline at all: hub-baseline once, nothing listed on main
mkdir "$T/home3"; git clone -q "$T/shop" "$T/home3/shop" || fail 'the scene is wrong: Shop could not be cloned'
cd "$T/home3/shop"; mkdir .vid; cp "$T/shop/.vid/RUN-STATE.md" .vid/; cp -R "$T/shop/.vid/plan" "$T/shop/.vid/tw" .vid/
rd; [ "$(grep -c '^hub-baseline ' "$T/out")" = 1 ] && grep -qx "hub-baseline $(printf %.12s "$M2")" "$T/out" || fail 'a read with no baseline at all does not print hub-baseline <main12> once'
! grep -q '^hub-changed' "$T/out" || fail 'a read that takes its baseline prints hub-changed'
grep -q "	baseline	$M2\$" .vid/hub/log || fail 'the read with no baseline did not record the hub'"'"'s main as the baseline'
! grep -q 'systems/desk/system.md\|interfaces/' .vid/round/hub 2>/dev/null || fail 'a read that takes its baseline lists files on main'
rd; ! grep -q '^hub-baseline' "$T/out" || fail 'hub-baseline is printed a second time'
[ ! -s "$T/out" ] || fail 'the read after the baseline prints something, with nothing moved'
exit 0
