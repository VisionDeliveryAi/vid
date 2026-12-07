#!/bin/sh
# Purpose: selftest case — CONTRACTS-1 B.4 and D, the read's new eco-seam lines. On the made-up hub (fixtures/eco-hub.sh), Shop in
# develop reading its clone: none on the scene (its copy of I-07 v1's block equal to the hub's at the pin's commit, each seam row
# naming its peer). The copy: edited, one `eco-seam SEAM-001 contract copy of I-07 v1 differs from the hub at <pin12>`; removed,
# one `… is missing; the hub at <pin12> holds one`; a second pin of I-07 v1 (another package) citing a hub commit whose block
# differs, one `… differs …` line at that commit; no block on either side (the pin moved to a hub commit holding none), none. The
# peers: no `peer:` on either seam row, a `names no peer:` line each; a second seam to Orders (`peer: orders`) no pin names, one
# `reaches member orders; no pin of its interfaces names it`; pinned by the via, its purpose naming I-07 v1, none; SEAM-001's peer
# written `billing`, its two lines (neither a member nor outside; I-07 is provided by orders); the outside pin's seam with `peer:
# orders`, its two lines (a member seam no pin names; outside/billing is an outside system). Orders' seam whose purpose names its
# own I-07 v1, `peer: shop`, none. The inventory court says the same with or without a `peer:` field; the fake gh's calls and
# writes logs are unchanged across the reads. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "contract-seam: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode develop || fail 'the scene is wrong: develop could not be set'
E=$CHECKS/ecosystem.sh; P=interfaces/I-07/interface.md
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; grep '^eco-seam ' "$T/out" > "$T/s" || :; }
none() { rd; [ ! -s "$T/s" ] || { cp "$T/s" "$T/out"; fail "$1: an eco-seam line"; }; }
only() { # <what> <eco-seam line>…: exactly those eco-seam lines
  _w=$1; shift; rd; [ "$(grep -c . "$T/s")" = $# ] || { cp "$T/s" "$T/out"; fail "$_w: not $# eco-seam line(s)"; }
  for _x; do grep -qxF -- "$_x" "$T/s" || { cp "$T/s" "$T/out"; fail "$_w: no line $_x"; }; done; }
cp ARCHITECTURE.md "$T/a0"; cp INVENTORY.md "$T/n0"
back() { cp "$T/a0" ARCHITECTURE.md; cp "$T/n0" INVENTORY.md; }
sh "$E" baseline > /dev/null 2>&1 || fail 'the baseline was refused'
G0=$(cat "$FAKEGH/log" 2>/dev/null | wc -l); W0=$(cat "$FAKEGH/writes" 2>/dev/null | wc -l)
C12=$(printf %.12s "$ECO_C1")
none 'the scene'
# the copy edited, then removed
sed 's/^  in: buyer B-1, one item SKU-9; out: order number N-1$/  in: buyer B-1, one item SKU-9; out: order number N-9/' "$T/a0" > ARCHITECTURE.md
grep -q 'N-9' ARCHITECTURE.md || fail 'the scene is wrong: the copy did not change'
only 'the copy edited' "eco-seam SEAM-001 contract copy of I-07 v1 differs from the hub at $C12"
sed '/^```vid-contract/,$d' "$T/a0" > ARCHITECTURE.md
only 'the copy removed' "eco-seam SEAM-001 contract copy of I-07 v1 is missing; the hub at $C12 holds one"
back
# a second pin of I-07 v1, another package, citing a hub commit whose block differs
eco_hub_show "$P" | sed 's/order number N-1$/order number N-1, its total/' > "$T/i2"
M2=$(eco_hub_merge 'I-07 v1: EX-1 states the total' "$P" "$T/i2") && eco_clone_sync || fail 'the scene is wrong: the hub could not be moved'
awk -v l="consumes: I-07 v1 >= orders-feed 2.0.0 via SEAM-001 — $(eco_link "$P" "$M2")" '{ print } /^consumes: I-07 v1 >= orders-client / { print l }' "$T/a0" > ARCHITECTURE.md
only 'a second pin at a commit whose block differs' "eco-seam SEAM-001 contract copy of I-07 v1 differs from the hub at $(printf %.12s "$M2")"
back
# no block on either side: the pin at a hub commit holding none, the copy gone
sed '/^```vid-contract/,$d' "$T/i2" > "$T/i3"
M3=$(eco_hub_merge 'I-07 v1 with no block' "$P" "$T/i3") && eco_clone_sync || fail 'the scene is wrong: the hub could not be moved'
sed -e '/^```vid-contract/,$d' -e "s#/blob/$ECO_C1/interfaces/I-07/#/blob/$M3/interfaces/I-07/#" "$T/a0" > ARCHITECTURE.md
grep -q "$M3" ARCHITECTURE.md || fail 'the scene is wrong: the pin did not move'
none 'no block on either side'
back
# the peers (the walk's D0 to D4)
sed 's/ | peer: [a-z]*$//' "$T/n0" > INVENTORY.md
only 'no peer: on either seam' 'eco-seam SEAM-001 names no peer:' 'eco-seam SEAM-002 names no peer:'
s3='seam | SEAM-003 | the order service | reads order events from the orders feed | chosen: D-001 | credentials: held | probe: owed | evidence: owed | quirks: none yet | peer: orders'
awk -v l="$s3" '{ print } /^seam \| SEAM-002 / { print l }' "$T/n0" > "$T/n3"; cp "$T/n3" INVENTORY.md
only 'a second seam to Orders no pin names' 'eco-seam SEAM-003 reaches member orders; no pin of its interfaces names it'
sed 's/reads order events from the orders feed/reads order events through I-07 v1/' "$T/n3" > INVENTORY.md
sed 's/ via SEAM-001 — / via SEAM-001 SEAM-003 — /' "$T/a0" > ARCHITECTURE.md
none 'the second seam pinned by the via'
back
sed 's/^\(seam | SEAM-001 .*\) | peer: orders$/\1 | peer: billing/' "$T/n0" > INVENTORY.md
only 'SEAM-001'"'"'s peer written billing' 'eco-seam SEAM-001 peer: billing is neither a member nor outside' 'eco-seam SEAM-001 its peer is billing, but I-07 is provided by orders'
sed 's/^\(seam | SEAM-002 .*\) | peer: outside$/\1 | peer: orders/' "$T/n0" > INVENTORY.md
only 'the outside pin'"'"'s seam with peer: orders' 'eco-seam SEAM-002 reaches member orders; no pin of its interfaces names it' 'eco-seam SEAM-002 its peer is orders, but outside/billing is an outside system'
back; none 'the files put back'
[ "$(cat "$FAKEGH/log" 2>/dev/null | wc -l)" = "$G0" ] || fail 'a develop read made a gh call'
[ "$(cat "$FAKEGH/writes" 2>/dev/null | wc -l)" = "$W0" ] || fail 'a read wrote through the fake gh'
# the inventory court raises nothing for a peer: field
ic() { _r=0; sh "$CHECKS/inventory.sh" --report > "$1" 2>&1 || _r=$?; echo "exit $_r" >> "$1"; }
ic "$T/ic1"; sed 's/ | peer: [a-z]*$//' "$T/n0" > INVENTORY.md; ic "$T/ic0"; back
cmp -s "$T/ic0" "$T/ic1" || { diff "$T/ic0" "$T/ic1" > "$T/out" || :; fail 'the inventory court says something else for a peer: field'; }
# Orders' seam whose purpose names its own I-07 v1, peer: shop
cd "$T/orders"; eco_mode develop || fail 'the scene is wrong: develop could not be set in Orders'
printf '# Orders — TEST INVENTORY\n\n```vid-inventory\ngrammar: 0.9.3\nseam | SEAM-001 | the shop | sends order-placed messages of I-07 v1 to the shop | chosen: D-001 | credentials: not-yet | probe: unreachable-risk(credentials not-yet) | evidence: owed | quirks: none yet | peer: shop\n```\n' > INVENTORY.md
none 'Orders'"'"' seam carrying its own I-07 v1'
exit 0
