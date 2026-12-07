#!/bin/sh
# Purpose: selftest case — CONTRACTS-1 F, a published example is kept. On the made-up hub (fixtures/eco-hub.sh), its main holding
# I-07 v1 published with Orders' vid-contract block and v2 drafted with a block of its own, Shop in develop reading its clone:
# `ecosystem.sh check <candidate folder>` refuses a candidate that changes EX-1's text (`example I-07 v1 EX-1 changed — …`) or
# removes EX-2 (`… removed — …`), one line each, exit 1; an added example (EX-3), v2's own different EX-1, and a drafted version's
# example changed each pass, nothing printed; v1 retired is refused for its pin alone, as today, with no example line. Offline: the
# fake gh's calls and writes logs are unchanged across these runs. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "contract-kept: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh; P=interfaces/I-07/interface.md; D=$T/d; mkdir -p "$D"
# head <version line…>: the interface's head, the provider, v1 published with its defined-at:, contract: and rows
v1() { printf 'provider: orders\nv1 | published 2026-10-01\ndefined-at: %s REQ-101 REQ-102\ncontract: https://github.com/acme-eco/orders/blob/%s/contract/I-07.md\n' "$ECO_ORDERS" "$ECO_ORDERS"
  sed -n '/^REQ-10[12] /p' "$T/orders/PRD.md"; }
v2() { printf 'v2 | drafted\ndefined-at: %s REQ-101 REQ-102\n' "$ECO_ORDERS"; sed "s/^interface: I-07 v1$/interface: I-07 v2/; s/order number N-1/order number N-2/" "$1"; }
{ v1; cat "$ECO_CONTRACT"; v2 "$ECO_CONTRACT"; } > "$D/main"
eco_hub_merge 'I-07 v2 drafted, with its block' "$P" "$D/main" > /dev/null || fail 'the scene is wrong: the hub could not be moved'
eco_mode develop || fail 'the scene is wrong: develop could not be set'
G0=$(cat "$FAKEGH/log" 2>/dev/null | wc -l); W0=$(cat "$FAKEGH/writes" 2>/dev/null | wc -l)
cand() { rm -rf "$T/c"; mkdir -p "$T/c/interfaces/I-07"; cp "$1" "$T/c/$P"; }
ck() { _rc=0; sh "$E" check "$T/c" > "$T/out" 2>&1 || _rc=$?; }
refused() { # <what> <line count> <line fragment>…
  _w=$1; _n=$2; shift 2; ck; [ "$_rc" -ne 0 ] || fail "$_w: passed"
  [ "$(grep -c . "$T/out")" = "$_n" ] || fail "$_w: not $_n line(s)"
  for _x; do grep -qF -- "$_x" "$T/out" || fail "$_w: no line says '$_x'"; done; }
passes() { ck; [ "$_rc" -eq 0 ] || fail "$1: refused"; [ ! -s "$T/out" ] || fail "$1: printed something"; }
cp "$D/main" "$D/x"; cand "$D/x"; passes 'the interface as main holds it'
# EX-1's text changed
sed 's/^  in: buyer B-1, one item SKU-9; out: order number N-1$/  in: buyer B-1, two items SKU-9; out: order number N-1/' "$D/main" > "$D/x"
grep -q 'two items' "$D/x" || fail 'the scene is wrong: EX-1 did not change'
cand "$D/x"; refused 'EX-1 changed' 1 'example I-07 v1 EX-1 changed — a published example is kept; a changed promise is a new version'
# EX-2 removed (EX-3 takes its message, so the block keeps its form)
{ v1; sed 's/^example EX-2 | order-placed$/example EX-3 | order-placed/' "$ECO_CONTRACT"; v2 "$ECO_CONTRACT"; } > "$D/x"
cand "$D/x"; refused 'EX-2 removed' 1 'example I-07 v1 EX-2 removed — a published example is kept; a changed promise is a new version'
# EX-3 added
{ v1; sed '$d' "$ECO_CONTRACT"; printf 'example EX-3 | place-order\n  in: buyer B-2, no item; out: refused, the order is empty\n```\n'; v2 "$ECO_CONTRACT"; } > "$D/x"
cand "$D/x"; passes 'an example added to v1'
# a new version, v3, with an EX-1 of its own that differs from v1's
{ cat "$D/main"; printf 'v3 | drafted\ndefined-at: %s REQ-101 REQ-102\n' "$ECO_ORDERS"; sed 's/^interface: I-07 v1$/interface: I-07 v3/; s/order number N-1/order number N-3/' "$ECO_CONTRACT"; } > "$D/x"
cand "$D/x"; passes 'a new version with its own EX-1'
# the drafted v2's example changed
sed '/^v2 | drafted$/,$ s/order number N-2/order number N-22/' "$D/main" > "$D/x"; grep -q 'N-22' "$D/x" || fail 'the scene is wrong: v2'"'"'s example did not change'
cand "$D/x"; passes 'a drafted version'"'"'s example changed'
# v1 retired: today's refusal for its pin, no example line
{ printf 'provider: orders\nv1 | retired 2026-12-01\n'; v2 "$ECO_CONTRACT"; } > "$D/x"
cand "$D/x"; refused 'v1 retired' 1 'retire I-07 v1'
[ "$(cat "$FAKEGH/log" 2>/dev/null | wc -l)" = "$G0" ] || fail 'check made a gh call'
[ "$(cat "$FAKEGH/writes" 2>/dev/null | wc -l)" = "$W0" ] || fail 'check wrote through the fake gh'
exit 0
