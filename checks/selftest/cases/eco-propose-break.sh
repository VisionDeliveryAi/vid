#!/bin/sh
# Purpose: selftest case — EC-6.1 (ECOSYSTEM): a break opens nothing without the owner's words naming it. Orders, in GitHub auto, on
# the made-up hub (fixtures/eco-hub.sh). A hard break, I-07 v1 retired while Shop pins it (flagged by impact's own check of EC-5.2,
# EC-7.1): with words not naming I-07 v1 nothing is written to the hub (no git data call, no branch, no pull request); with words
# naming it, the pull request opens. A judged break (`--breaks "<why>"`, Orders' own judgement of its payload; REQ-101 reworded in
# Orders' spec and committed, the candidate defined at that commit): with words not naming Orders nothing opens; with words
# naming it, it opens. The real check runs. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-propose-break: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
G=$CHECKS/github.sh
IF=interfaces/I-07/interface.md; B=$ECO_BARE
cand() { _c=$T/$1; shift; rm -rf "$_c"; mkdir -p "$_c"; while [ $# -ge 2 ]; do mkdir -p "$_c/$(dirname "$1")"; cp "$2" "$_c/$1"; shift 2; done; }
nprs() { ls "$ECO_HD/prs" 2>/dev/null | grep -c . || true; }
nwrites() { grep -c 'acme-eco/hub git' "$FAKEGH/writes" 2>/dev/null || true; }
nbr() { git --git-dir="$B" for-each-ref refs/heads/vid-eco/ | grep -c . || true; }
held() { _p=$(nprs); _w=$(nwrites); _b=$(nbr); if sh "$G" eco-propose "$@" > "$T/out" 2>&1; then fail "eco-propose opened a break without the owner's words naming it ($*)"; fi
  [ "$(nprs)" = "$_p" ] && [ "$(nwrites)" = "$_w" ] && [ "$(nbr)" = "$_b" ] || fail 'a held break wrote to the hub'; }
eco_hub_show "$IF" > "$T/i0"
cd "$T/orders"; eco_mode auto || fail 'the scene is wrong: Orders could not be put in GitHub auto'

# the hard break
sed 's/^v1 | published 2026-10-01$/v1 | retired 2026-11-30/' "$T/i0" > "$T/i1"; cand c1 "$IF" "$T/i1"
held "$T/c1" 'Retire the old version'
grep -q 'I-07 v1' "$T/out" || fail 'the refusal does not name the break, I-07 v1'
sh "$G" eco-propose "$T/c1" 'Retire I-07 v1: Shop moves off it first' > "$T/out" 2>&1 || fail 'the hard break with the words naming it did not open'
git --git-dir="$B" rev-parse -q --verify refs/heads/vid-eco/orders-1 > /dev/null || fail 'the named hard break did not open its branch'
P1=$(nprs)

# the judged break, Orders' own: REQ-101 reworded in Orders' spec and committed, the candidate defined at that commit (its row in force)
sed 's/places an order through I-07/places an order, with its lines, through I-07/' PRD.md > "$T/p" && cp "$T/p" PRD.md && eco_g commit -qam 'Orders: REQ-101 keeps the lines' || fail 'the scene is wrong: REQ-101 could not be reworded'
C2=$(git rev-parse HEAD)
sed -e 's/places an order through I-07/places an order, with its lines, through I-07/' -e "s/^defined-at: $ECO_ORDERS /defined-at: $C2 /" "$T/i0" > "$T/i2"; cand c2 "$IF" "$T/i2"
held --breaks "the order lines because a line is kept twice" "$T/c2" 'Propose the new words of REQ-101'
sh "$G" eco-propose --breaks "the order lines because a line is kept twice" "$T/c2" 'Propose it, though it breaks orders, which fixes its reads next' > "$T/out" 2>&1 ||
  fail 'the judged break with the words naming it did not open'
[ "$(nprs)" = "$((P1 + 1))" ] || fail 'the named judged break did not open one pull request'
exit 0
