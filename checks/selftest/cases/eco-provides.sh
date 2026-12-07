#!/bin/sh
# Purpose: selftest case — EC-3.6 (ECOSYSTEM): `eco-provides <id> v<n>`, the provider's standing line. On the made-up hub
# (fixtures/eco-hub.sh), Orders in develop providing I-07 v1 (REQ-101 REQ-102), the interface's defined-at its spec commit: no
# line while those rows at HEAD equal them at defined-at; a committed change to REQ-102 prints `eco-provides I-07 v1` (an
# uncommitted one does not: local git, HEAD; a new REQ-103 the line does not name does not either); the interface merged with
# defined-at at the new commit, v1's vid-contract block kept under it (taken with `parse contract I-07 v1 ARCHITECTURE.md`), clears it.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-provides: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
cd "$T/orders"; eco_mode develop || fail 'the scene is wrong: develop could not be set in Orders'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }

sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
rd; [ ! -s "$T/out" ] || fail 'Orders'"'"' read prints something with its rows as the interface defines them'
printf 'REQ-103 | functional | T1 | another system cancels an order | fail-if: a cancelled order is kept | serves: ordering | phase: pilot | feature: FEAT-01\n' > "$T/r3"
awk -v f="$T/r3" '{ print } /^REQ-102 / { while ((getline l < f) > 0) print l }' PRD.md > "$T/p"; cp "$T/p" PRD.md
eco_g commit -qam 'Orders: REQ-103' || fail 'the scene is wrong: REQ-103 could not be committed'
rd; ! grep -q '^eco-provides' "$T/out" || fail 'a requirement the provides: line does not name raised eco-provides'
sed 's/^REQ-102 | functional | T1 | another system reads an order'"'"'s state through I-07 |/REQ-102 | functional | T1 | another system reads an order'"'"'s state and its history through I-07 |/' PRD.md > "$T/p"; cp "$T/p" PRD.md
grep -q 'and its history' PRD.md || fail 'the scene is wrong: REQ-102 could not be changed'
rd; ! grep -q '^eco-provides' "$T/out" || fail 'an uncommitted change raised eco-provides (it reads HEAD)'
eco_g commit -qam 'Orders: REQ-102 reads the history too' || fail 'the scene is wrong: the change could not be committed'
rd; grep -qx 'eco-provides I-07 v1' "$T/out" || fail 'a committed change to REQ-102 does not raise eco-provides I-07 v1'
rd; grep -qx 'eco-provides I-07 v1' "$T/out" || fail 'eco-provides does not stand at the next read'

# the hub's interface at the new commit clears it
C=$(git rev-parse HEAD)
{ printf 'provider: orders\nv1 | published 2026-10-01\ndefined-at: %s REQ-101 REQ-102\ncontract: https://github.com/acme-eco/orders/blob/%s/contract/I-07.md\n' "$C" "$C"
  sed -n '/^REQ-10[12] /p' PRD.md; printf '\n'; sh "$E" parse contract I-07 v1 ARCHITECTURE.md; } > "$T/i"
M2=$(eco_hub_merge 'I-07 v1: REQ-102 additive' interfaces/I-07/interface.md "$T/i") && eco_clone_sync || fail 'the scene is wrong: the interface could not be merged'
sh "$E" judged "$M2" > /dev/null 2>&1 || fail 'judged was refused'
rd; [ ! -s "$T/out" ] || fail 'the interface defined at HEAD still raises a line'
exit 0
