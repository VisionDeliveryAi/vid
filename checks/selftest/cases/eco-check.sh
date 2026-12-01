#!/bin/sh
# Purpose: selftest case — EC-5.2, `ecosystem.sh check <candidate folder>` (docs/specs/ECOSYSTEM.md, eco-check). On the
# made-up hub (fixtures/eco-hub.sh), Shop in develop reading its clone: Shop's index on the hub's main pins I-07 v1. A
# candidate folder (hub paths) that retires I-07 v1, removes it, or moves its served-until earlier (main serving it until
# 2027-06-30) is refused, one line per reason, exit non-zero; I-09 v1, which no index pins, retires, is removed and is
# shortened freely, nothing printed; the same retirement of I-09 v1 beside a new index in the payload (Desk's, pinning
# I-09 v1) is refused; a later served-until of a pinned version passes; a line of EC-1's forms in the payload that does not
# parse is refused with its place (`unread <path>:<line> — <why>`), alone and beside a retirement (two lines); a payload path
# no form names (pages/) is not read. Offline: no gh call is made. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-check: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh
# I-07 v1 served until 2027-06-30 and an unpinned I-09 v1 on the hub's main, then the clone refreshed
D=$T/d; mkdir -p "$D"
iface() { # <provider> <version lines…>: an interface.md, each version line with its defined-at: and the Orders rows
  _p=$1; shift; printf 'provider: %s\n' "$_p"
  for _v; do printf '%s\n' "$_v"; case $_v in *'| drafted'*) ;; *) printf 'defined-at: %s REQ-101 REQ-102\ncontract: https://github.com/acme-eco/orders/blob/%s/contract/I-07.md\n' "$ECO_ORDERS" "$ECO_ORDERS"
    sed -n '/^REQ-10[12] /p' "$T/orders/PRD.md" ;; esac; done; }
iface orders 'v1 | published 2026-10-01 | served-until 2027-06-30' > "$D/i07"
iface orders 'v1 | published 2026-10-15' > "$D/i09"
eco_hub_merge 'I-07 v1 served until mid-2027; I-09 v1 published' interfaces/I-07/interface.md "$D/i07" interfaces/I-09/interface.md "$D/i09" > /dev/null || fail 'the hub could not be moved'
eco_mode develop || fail 'develop could not be set up'
G0=$(cat "$FAKEGH/log" 2>/dev/null | wc -l)
cand() { rm -rf "$T/c"; mkdir -p "$T/c"; while [ $# -ge 2 ]; do mkdir -p "$T/c/$(dirname "$1")"; cat "$2" > "$T/c/$1"; shift 2; done; }
ck() { _rc=0; sh "$E" check "$T/c" > "$T/out" 2>&1 || _rc=$?; }
refused() { # <what> <line count> <line fragment>…
  _w=$1; _n=$2; shift 2; ck; [ "$_rc" -ne 0 ] || fail "$_w: passed"
  [ "$(grep -c . "$T/out")" = "$_n" ] || fail "$_w: not $_n line(s)"
  for _x; do grep -qF -- "$_x" "$T/out" || fail "$_w: no line says '$_x'"; done; }
passes() { ck; [ "$_rc" -eq 0 ] || fail "$1: refused"; [ ! -s "$T/out" ] || fail "$1: printed something"; }
# the pinned I-07 v1
iface orders 'v1 | retired 2026-12-01' > "$D/x"; cand interfaces/I-07/interface.md "$D/x"
refused 'a pinned version retired' 1 'retire I-07 v1' 'systems/shop/index.md'
iface orders 'v2 | drafted | due 2027-01-31' > "$D/x"; cand interfaces/I-07/interface.md "$D/x"
refused 'a pinned version removed' 1 'remove I-07 v1' 'systems/shop/index.md'
iface orders 'v1 | published 2026-10-01 | served-until 2027-03-31' > "$D/x"; cand interfaces/I-07/interface.md "$D/x"
refused 'a pinned served-until moved earlier' 1 'served-until I-07 v1' '2027-06-30' '2027-03-31' 'systems/shop/index.md'
iface orders 'v1 | published 2026-10-01 | served-until 2027-12-31' 'v2 | drafted' > "$D/x"; cand interfaces/I-07/interface.md "$D/x"
passes 'a pinned served-until moved later, a v2 drafted'
# the unpinned I-09 v1
iface orders 'v1 | retired 2026-12-01' > "$D/x"; cand interfaces/I-09/interface.md "$D/x"; passes 'an unpinned version retired'
iface orders 'v2 | drafted' > "$D/x"; cand interfaces/I-09/interface.md "$D/x"; passes 'an unpinned version removed'
iface orders 'v1 | published 2026-10-15 | served-until 2027-01-31' > "$D/x"; cand interfaces/I-09/interface.md "$D/x"; passes 'an unpinned version shortened'
# pinned in the payload itself: Desk's new index pins I-09 v1
{ printf '<!-- vid: generated from desk at %s; do not edit -->\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: desk\n' "$ECO_ORDERS"
  printf 'consumes: I-09 v1 >= desk-orders 2.0.0 via SEAM-001 — %s\n```\n' "$(eco_link interfaces/I-09/interface.md)"; } > "$D/desk"
iface orders 'v1 | retired 2026-12-01' > "$D/x"; cand interfaces/I-09/interface.md "$D/x" systems/desk/index.md "$D/desk"
refused 'a version retired that an index in the same payload pins' 1 'retire I-09 v1' 'systems/desk/index.md'
cand systems/desk/index.md "$D/desk"; passes 'a new index alone'
# a line of the forms that does not parse
iface orders 'v1 | published 2026-10-01 | served-until 2027-06-30' 'v2 | drafted | due someday' > "$D/x"; cand interfaces/I-07/interface.md "$D/x"
refused 'a bad line' 1 'unread interfaces/I-07/interface.md:'
n=$(grep -n 'due someday' "$D/x" | cut -d: -f1); grep -qF "interfaces/I-07/interface.md:$n — " "$T/out" || fail 'the bad line is not named at its place'
printf 'gate | G-2 | due someday | open\n' > "$D/g"; iface orders 'v1 | retired 2026-12-01' > "$D/x"
cand interfaces/I-07/interface.md "$D/x" systems/orders/system.md "$D/g"
refused 'a retirement beside a bad gate line' 2 'retire I-07 v1' 'unread systems/orders/system.md:1'
printf '<html>not a form</html>\n' > "$D/p"; cand pages/vid-eco-orders-1.html "$D/p"; passes 'a page alone'
[ "$(cat "$FAKEGH/log" 2>/dev/null | wc -l)" = "$G0" ] || fail 'check made a gh call'
exit 0
