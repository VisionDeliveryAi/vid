#!/bin/sh
# Purpose: selftest case — EC-8.4, EC-5.2 (ECOSYSTEM): `accept` refuses a hard break until the pull request changes. On the made-up
# hub (fixtures/eco-hub.sh), from the ecosystem folder (develop: the owner's clone of the hub, no block, .vid/ecosystem's `hub:`
# and `clone: .`), two hub pull requests while Shop's index pins I-07 v1: one retires v1, one deletes interfaces/I-07/interface.md.
# For each, the page shows check's refusal (a hard break) and no line to authorize it; the owner's words at its head are refused,
# nothing merged, nothing posted, no `accepted` line. Develop's accept fetches into .vid/hub.git, never into the owner's clone. The
# real check and impact run. Env: CHECKS.
# selftest-reads: the files checks/ecosystem.sh — the script it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-accept-break: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
git clone -q "$ECO_BARE" "$T/hub-clone" 2>/dev/null && cd "$T/hub-clone" || fail 'the scene is wrong: no clone'
mkdir -p .vid; printf 'hub: %s\nclone: .\n' "$ECO_HUB" > .vid/ecosystem
CL0=$(git -C "$T/hub-clone" for-each-ref --format='%(objectname) %(refname)' | cksum)
E=$CHECKS/ecosystem.sh
[ -f "$E" ] && grep -q '^  accept)' "$E" || fail 'there is no ecosystem.sh accept'
acc() { RC=0; sh "$E" accept "$@" > "$T/out" 2>&1 || RC=$?; }
M0=$(eco_bg rev-parse refs/heads/main)
# brk <n> <what>: the page shows the refusal and no authorize line; the words at its head are refused; nothing merged or recorded
brk() { H12=$(printf %.12s "$(eco_bg rev-parse "refs/pull/$1/head")"); k=$(ls "$ECO_HD/prs/$1/comments" 2>/dev/null | grep -c . || true)
  acc "#$1"; grep -qF "accept #$1 at $H12" "$T/out" && grep -i 'check' "$T/out" | grep -qi 'refused' || fail "$2: the page at $H12 does not show check's refusal"
  ! grep -qF "/vid:vid-ecosystem accept #$1 $H12 \"<your words>\"" "$T/out" || fail "$2: the page offers to authorize a hard break"
  acc "#$1" "$H12" 'Yes, accept it'; [ "$RC" != 0 ] || fail "$2: the owner's words merged a hard break"
  [ "$(eco_bg rev-parse refs/heads/main)" = "$M0" ] && ! grep -q 'pr merge' "$FAKEGH/writes" 2>/dev/null || fail "$2: merged"
  [ "$(ls "$ECO_HD/prs/$1/comments" 2>/dev/null | grep -c . || true)" = "$k" ] || fail "$2: a comment was posted"
  ! grep -q accepted .vid/hub/log 2>/dev/null || fail "$2: accepted was recorded"; }
eco_hub_show interfaces/I-07/interface.md | sed 's/^v1 | published 2026-10-01$/v1 | retired 2026-11-30/' > "$T/ret"
grep -q '^v1 | retired' "$T/ret" || fail 'the scene is wrong: v1 not retired'
N1=$(eco_hub_pr vid-eco/orders-1 'I-07 v1 retired' interfaces/I-07/interface.md "$T/ret") || fail 'the scene is wrong: no pull request'
brk "$N1" 'v1 retired while Shop pins it'
N2=$(eco_hub_pr vid-eco/orders-2 'I-07 removed' interfaces/I-07/interface.md -) || fail 'the scene is wrong: no second pull request'
brk "$N2" 'the interface file deleted while Shop pins it'
[ -d .vid/hub.git ] && git --git-dir=.vid/hub.git rev-parse -q --verify "refs/hub/pr/$N2" > /dev/null || fail 'develop'"'"'s accept did not fetch into .vid/hub.git'
[ "$(git -C "$T/hub-clone" for-each-ref --format='%(objectname) %(refname)' | cksum)" = "$CL0" ] || fail "accept wrote into the owner's clone"
# EC-5.2: I-09, which no index on main pins, deleted by a pull request that adds Desk's index pinning it: the candidate's pins count too
eco_hub_show interfaces/I-07/interface.md > "$T/i9"
M0=$(eco_hub_merge 'I-09 published' interfaces/I-09/interface.md "$T/i9") || fail 'the scene is wrong: I-09 could not be merged'
eco_hub_show systems/shop/index.md | sed 's/generated from shop /generated from desk /; s/^system: shop$/system: desk/; s/I-07/I-09/g' > "$T/dx"
grep -q '^consumes: I-09 v1 ' "$T/dx" && grep -q '^system: desk$' "$T/dx" || fail 'the scene is wrong: Desk'"'"'s index does not pin I-09 v1'
N3=$(eco_hub_pr vid-eco/desk-1 'Desk joins; I-09 removed' interfaces/I-09/interface.md - systems/desk/index.md "$T/dx") || fail 'the scene is wrong: no third pull request'
brk "$N3" 'I-09 deleted while the same pull request adds an index pinning it'
echo 'eco-accept-break: ok'
