#!/bin/sh
# Purpose: selftest case — CONTRACTS-1 B.1, B.2, the contract on the hub. On the made-up hub (fixtures/eco-hub.sh), whose
# interfaces/I-07/interface.md holds Orders' vid-contract block under v1: `ecosystem.sh parse` reads the block whole, its `vc-`
# records and no unread line, none of its lines taken for an interface.md line; a block line that would be an interface.md line if
# read alone (`v2 | drafted`) is unread with the contract's why, never read as a version; a block before its version's defined-at:
# line, one naming another version, and a second block under one version are each unread; the interface without a block (as every
# hub written before this release) parses as before, no vc- record and no unread line. `parse contract I-07 v1 @<commit>` (the
# mirror, develop's clone), `parse contract I-07 v1 ARCHITECTURE.md` (Shop's copy, Orders' own) and `parse contract I-07 v1
# <an interface.md>` print the block verbatim, fences included; a version with none prints nothing, exit 1. Made-up data only.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "contract-hub-form: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh; TB=$(printf '\t'); P=interfaces/I-07/interface.md
has() { grep -qxF "$1" "$T/out" || fail "the parse does not give: $1"; }
parsed() { sh "$E" parse "$P" "$1" > "$T/out" 2>&1 || fail "parse $P failed"; }
eco_hub_show "$P" > "$T/i0"
grep -q '^```vid-contract' "$T/i0" || fail 'the scene is wrong: the hub'"'"'s interface holds no vid-contract block'
# the block read whole: its records, no unread line, none of its lines an interface.md line
parsed "$T/i0"; ! grep -q '^unread ' "$T/out" || fail 'the interface with its block has an unread line'
has "vc-interface${TB}I-07${TB}v1"; has "vc-operation${TB}I-07${TB}v1${TB}place-order"; has "vc-message${TB}I-07${TB}v1${TB}order-placed"
has "vc-example${TB}I-07${TB}v1${TB}EX-1${TB}place-order"; has "vc-example${TB}I-07${TB}v1${TB}EX-2${TB}order-placed"
[ "$(grep -vc '^vc-' "$T/out")" = 6 ] || fail 'the interface gives other records than its provider, version, defined-at, contract, two rows and the block'"'"'s'
# without the block: as before
sed '/^```vid-contract/,$d' "$T/i0" > "$T/nob"; parsed "$T/nob"
! grep -q '^unread \|^vc-' "$T/out" || fail 'the interface without a block gives an unread line or a vc- record'
[ "$(grep -c . "$T/out")" = 6 ] || fail 'the interface without a block does not parse as before'
# a block line that would be an interface.md line read alone
awk '{ print } /^interface: I-07 v1$/ { print "v2 | drafted" }' "$T/i0" > "$T/x"; parsed "$T/x"
n=$(grep -n '^v2 | drafted$' "$T/x" | cut -d: -f1)
grep -q "^unread $P:$n — not a line of the vid-contract block" "$T/out" || fail 'a v2 line inside the block is not unread with the contract'"'"'s why'
! grep -q "^version${TB}v2" "$T/out" || fail 'a line of the block was read as a version'
# placement: before defined-at:, naming another version, a second block under one version
{ sed -n '1,2p' "$T/nob"; cat "$ECO_CONTRACT"; sed -n '3,$p' "$T/nob"; } > "$T/x"; parsed "$T/x"
grep -q "^unread $P:3 — .*defined-at" "$T/out" || fail 'a block before its version'"'"'s defined-at: line is not unread there'
! grep -q '^vc-' "$T/out" || fail 'a block before defined-at: still gives its records'
{ cat "$T/nob"; sed 's/^interface: I-07 v1$/interface: I-07 v2/' "$ECO_CONTRACT"; } > "$T/x"; parsed "$T/x"
n=$(grep -n '^```vid-contract' "$T/x" | cut -d: -f1)
grep -q "^unread $P:$n — .*I-07 v2" "$T/out" || fail 'a block naming I-07 v2 under v1 is not unread'
{ cat "$T/i0"; printf '\n'; cat "$ECO_CONTRACT"; } > "$T/x"; parsed "$T/x"
n=$(grep -n '^```vid-contract' "$T/x" | sed -n 2p | cut -d: -f1)
[ "$(grep -c '^unread ' "$T/out")" -ge 1 ] && grep -q "^unread $P:$n — .*second" "$T/out" || fail 'a second block under v1 is not unread at its place'
# parse contract: verbatim, fences included; nothing and exit 1 for a version with none
eco_mode develop || fail 'the scene is wrong: develop could not be set'
pc() { _rc=0; sh "$E" parse contract "$@" > "$T/out" 2> "$T/err" || _rc=$?; }
pc I-07 v1 "@$ECO_C1"; [ "$_rc" = 0 ] && cmp -s "$T/out" "$ECO_CONTRACT" || { cat "$T/err" >> "$T/out"; fail 'parse contract I-07 v1 @<commit> does not print the hub'"'"'s block verbatim'; }
pc I-07 v1 ARCHITECTURE.md; [ "$_rc" = 0 ] && cmp -s "$T/out" "$ECO_CONTRACT" || fail 'parse contract I-07 v1 ARCHITECTURE.md does not print Shop'"'"'s copy verbatim'
( cd "$T/orders" && sh "$E" parse contract I-07 v1 ARCHITECTURE.md ) > "$T/out" 2>&1 && cmp -s "$T/out" "$ECO_CONTRACT" || fail 'parse contract does not print Orders'"'"' own block verbatim'
cp "$T/i0" "$T/interface.md"; pc I-07 v1 "$T/interface.md"; [ "$_rc" = 0 ] && cmp -s "$T/out" "$ECO_CONTRACT" || fail 'parse contract I-07 v1 <interface.md> does not print the block under v1'
pc I-07 v2 ARCHITECTURE.md; [ "$_rc" = 1 ] && [ ! -s "$T/out" ] || fail 'a version with no block in ARCHITECTURE.md did not print nothing and exit 1'
pc I-07 v2 "@$ECO_C1"; [ "$_rc" = 1 ] && [ ! -s "$T/out" ] || fail 'a version with no block on the hub did not print nothing and exit 1'
pc I-07 v1 "$T/nob"; [ "$_rc" = 1 ] && [ ! -s "$T/out" ] || fail 'a file with no block did not print nothing and exit 1'
exit 0
