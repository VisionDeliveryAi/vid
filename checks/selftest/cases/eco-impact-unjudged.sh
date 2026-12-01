#!/bin/sh
# Purpose: selftest case — EC-7.2 (ECOSYSTEM): in `impact #<n>`, each system's verdict is read from the pull request's comments that
# name its current head; a system with none there is `not judged`, never `fine`. Shop, in GitHub auto, on a made-up hub pull request
# changing I-07 v1's rows (fixtures/eco-hub.sh): with no comment, Shop is not judged; Shop's `fine` at a head since moved does not
# count; a verdict at the head (Orders', which judged the change relevant though no pin names it) is shown as given. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-impact-unjudged: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh
eco_mode auto || fail 'the scene is wrong: Shop could not be put in GitHub auto'
IF=interfaces/I-07/interface.md
impact() { sh "$E" impact "#$N" > "$T/out" 2>&1 || fail "impact #$N failed"; }
nofine() { ! grep -q '^verdict shop fine' "$T/out" || fail "Shop is shown fine, with no verdict of its own at $1"; }
# say <author> <text>: a comment on the pull request, as the fake gh keeps it
say() { _d=$ECO_HD/prs/$N; mkdir -p "$_d/comments" "$_d/cby"; _k=$(( $(ls "$_d/comments" | grep -c . || true) + 1 )); printf '%s\n' "$2" > "$_d/comments/$_k"; printf '%s\n' "$1" > "$_d/cby/$_k"; }
eco_hub_show "$IF" > "$T/i0"; sed 's/places an order through I-07/places an order, with its lines, through I-07/' "$T/i0" > "$T/i1"
N=$(eco_hub_pr i07-rows "I-07 v1: a row's words" "$IF" "$T/i1") || fail 'the scene is wrong: the pull request could not be made'
H1=$(git --git-dir="$ECO_BARE" rev-parse "refs/pull/$N/head" | cut -c1-12)

impact; grep -qxF 'verdict shop not judged' "$T/out" || fail 'with no comment, Shop is not shown not judged'; nofine 'any head'
say dev 'Looks fine to me.'
impact; grep -qxF 'verdict shop not judged' "$T/out" || fail 'a comment that is no verdict was read as one'; nofine 'any head'

# Shop's fine at the first head; the head moves: it no longer counts
say shop-pm "ViD shop at $H1: fine"
impact; grep -qxF 'verdict shop fine' "$T/out" || fail "Shop's fine at the head $H1 is not shown"
sed 's/reads an order'"'"'s state through I-07/reads an order'"'"'s state and its lines through I-07/' "$T/i1" > "$T/i2"
H2=$(eco_hub_move "$N" 'I-07 v1: a second row' "$IF" "$T/i2" | cut -c1-12) || fail 'the scene is wrong: the head could not be moved'
impact; grep -q "^impact #$N at $H2 " "$T/out" || fail "the result is not at the moved head $H2"
grep -qxF 'verdict shop not judged' "$T/out" || fail "Shop's verdict at the old head $H1 is still counted at $H2"; nofine "$H2"

# Orders judges the head: its verdict shown as given, Shop still not judged
say orders-pm "ViD orders at $H2: breaks the order lines' count because a line is now kept twice"
impact; grep -qxF "verdict orders breaks — the order lines' count because a line is now kept twice" "$T/out" || fail "Orders' verdict at $H2 is not shown as given"
grep -qxF 'verdict shop not judged' "$T/out" || fail 'Shop is not shown not judged beside Orders'; nofine "$H2"
exit 0
