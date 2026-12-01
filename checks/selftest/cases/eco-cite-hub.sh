#!/bin/sh
# Purpose: selftest case — EC-3.5 (ECOSYSTEM): `incorporate.sh cite` takes a hub file as the record. On the made-up hub
# (fixtures/eco-hub.sh), Shop in GitHub auto after a read: a blob link into the hub the block names, at a 40-hex commit the mirror
# (.vid/hub.git) holds, with the path there, is cited as itself; a branch link, a link into another repository, a commit the
# mirror does not hold, a path the commit lacks and a folder are refused. In develop the mirror is the owner's clone: a commit it
# holds cites, one merged after its refresh is refused. A committed path of ViD's repository still cites as `<path>@<12 hex>`.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-cite-hub: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
E=$CHECKS/ecosystem.sh; H=$CHECKS/incorporate.sh
sh "$E" read > "$T/out" 2>&1 || fail 'the read failed'
P=interfaces/I-07/interface.md; L=$(eco_link "$P")
C=$(sh "$H" cite "$L" 2> "$T/out") || fail 'a hub link at a commit the mirror holds was refused'
[ "$C" = "$L" ] || fail "the cite of a hub link is not the link itself: $C"
no() { if sh "$H" cite "$1" > "$T/out" 2>&1; then fail "$2 was cited"; fi; grep -q 'refused' "$T/out" || fail "$2 was not refused with its reason"; }
no "https://github.com/acme-eco/hub/blob/main/$P" 'a branch link'
no "https://github.com/acme-eco/other/blob/$ECO_MAIN/$P" 'a link into another repository'
no "https://github.com/acme-eco/hub/blob/0123456789abcdef0123456789abcdef01234567/$P" 'a commit the mirror does not hold'
no "$(eco_link interfaces/I-99/interface.md)" 'a path the commit lacks'
no "$(eco_link interfaces/I-07)" 'a folder'
printf '# E-004\n\nWords.\n' > "$T/e4"; M2=$(eco_hub_merge 'E-004' decisions/E-004.md "$T/e4") || fail 'the scene is wrong: the hub change could not be merged'
no "$(eco_link decisions/E-004.md "$M2")" 'a commit merged after the read (not yet in the mirror)'
sh "$E" read > "$T/out" 2>&1 || fail 'the second read failed'
C=$(sh "$H" cite "$(eco_link decisions/E-004.md "$M2")" 2> "$T/out") || fail 'a hub link at the newly fetched main was refused'

# develop: the owner's clone
eco_mode develop || fail 'the scene is wrong: develop could not be set'
C=$(sh "$H" cite "$(eco_link decisions/E-004.md "$M2")" 2> "$T/out") || fail 'in develop, a hub link at a commit the clone holds was refused'
printf '# E-005\n\nWords.\n' > "$T/e5"; M3=$(eco_hub_merge 'E-005' decisions/E-005.md "$T/e5") || fail 'the scene is wrong: the hub change could not be merged'
no "$(eco_link decisions/E-005.md "$M3")" 'in develop, a commit the clone does not hold'

# the path form is unchanged
mkdir -p records; printf '# a record\n' > records/r.md; eco_g add records/r.md && eco_g commit -qm 'a record' || fail 'the scene is wrong: a record could not be committed'
C=$(sh "$H" cite records/r.md 2> "$T/out") || fail 'a committed path was refused'
[ "$C" = "records/r.md@$(git rev-parse HEAD | cut -c1-12)" ] || fail "the path's cite changed: $C"
exit 0
