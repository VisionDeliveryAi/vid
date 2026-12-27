#!/bin/sh
# Purpose: selftest case — a screen whose looks no test can compare is named (SPEC-ON-CODEX R10). The per-screen fixture's pack: it names
# no element, and design-join.sh says nothing. One of its screens with a named element whose looks stand in a style block:
# clean still, exit 0, one note naming that screen and no other, the counts of styled elements without it. One named element with a style of
# its own is enough for no note. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
. "$CHECKS/selftest/fixtures/per-screen.sh"
fail() { echo "design-looks-note: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ps_pack; F='design/screens/P01 Home.dc.html'; cp "$F" "$T/f"
note() { grep -c '^note: no named element of ' "$T/out" || :; }
add() { awk -v h="$1" '{ print } /@screen P01 / && !d { d = 1; print "<section>" h "</section>" }' "$T/f" > "$F"; }
join; [ "$JR" = 0 ] && [ "$(note)" = 0 ] || fail 'a pack that names no element gets the note'
add '<style>.a { color: #111 }</style><p class="a" data-element="lead-text">x</p>'
join; [ "$JR" = 0 ] || fail 'a screen with a style block is refused: a note is no refusal'
[ "$(note)" = 1 ] && grep -q '^note: no named element of P01 has a style of its own' "$T/out" || fail 'the screen is not named, or another one is'
add '<p class="a" data-element="lead-text">x</p><p data-element="second-text" style="color: #111">y</p>'
join; [ "$JR" = 0 ] && [ "$(note)" = 0 ] || fail 'one element with a style of its own still gets the note'
echo 'design-looks-note: ok'
