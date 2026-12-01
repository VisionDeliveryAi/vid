#!/bin/sh
# Purpose: selftest case — EC-3.6 (ECOSYSTEM): `eco-index`, a system's own stale index. On the made-up hub
# (fixtures/eco-hub.sh), Shop in GitHub auto: no line while the hub's systems/shop/index.md equals what `ecosystem.sh index`
# generates from Shop's HEAD; a commit changing an outside: line makes them differ and the read prints `eco-index` (a working-tree
# change alone does not: the index is generated from HEAD); the regenerated index merged into the hub clears it. A hand-written
# copy on the hub differs from the generated one and is eco-index too. Orders' index, another system's, is never compared.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-index: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'

rd; ! grep -q '^eco-index' "$T/out" || fail 'eco-index with the hub'"'"'s index equal to the generated one'
sed "s|^outside: STAGE-2 needs gate orders/G-1 met — .*|outside: STAGE-2 needs gate orders/G-1 met — $(eco_link systems/orders/system.md)|" STAGES.md > "$T/st"; cp "$T/st" STAGES.md
rd; ! grep -q '^eco-index' "$T/out" || fail 'a working-tree change alone raised eco-index (the index is generated from HEAD)'
eco_g commit -qam 'Shop: STAGE-2'"'"'s cite at the newer main' || fail 'the scene is wrong: the change could not be committed'
rd; grep -qx 'eco-index' "$T/out" || fail 'a committed change to an outside: line does not raise eco-index'
sh "$E" index > "$T/ix" 2> "$T/err" || fail 'ecosystem.sh index failed'
M2=$(eco_hub_merge 'Shop'"'"'s index' systems/shop/index.md "$T/ix") || fail 'the scene is wrong: the index could not be merged'
sh "$E" read > /dev/null 2>&1 || fail 'the read failed'; sh "$E" judged "$M2" > /dev/null 2>&1 || fail 'judged was refused'
rd; [ ! -s "$T/out" ] || fail 'the regenerated index merged into the hub still raises a line'

# a hand-written copy differs from the generated one; another system's index is not this system's
{ echo '<!-- vid: written by hand -->'; sed 1d "$T/ix"; } > "$T/hand"
{ echo '<!-- vid: written by hand -->'; eco_hub_show systems/orders/index.md | sed 1d; } > "$T/oh"
M3=$(eco_hub_merge 'hand copies' systems/shop/index.md "$T/hand" systems/orders/index.md "$T/oh") || fail 'the scene is wrong: the hand copies could not be merged'
sh "$E" read > /dev/null 2>&1 || fail 'the read failed'; sh "$E" judged "$M3" > /dev/null 2>&1 || fail 'judged was refused'
rd; [ "$(cat "$T/out")" = eco-index ] || fail 'a hand-written copy of Shop'"'"'s index is not the one eco-index line'

# EC-1.3: an indented outside: line (STAGES.md allows it) is copied verbatim into the index and read back from it
sed 's|^outside: STAGE-1 |  outside: STAGE-1 |' STAGES.md > "$T/st"; cp "$T/st" STAGES.md
grep -q '^  outside: STAGE-1 ' STAGES.md || fail 'the scene is wrong: no indented outside: line'
eco_g commit -qam 'Shop: an indented outside: line' || fail 'the scene is wrong: the change could not be committed'
sh "$E" index > "$T/ix2" 2> "$T/err" || fail 'ecosystem.sh index failed with an indented outside: line'
grep -q '^  outside: STAGE-1 ' "$T/ix2" || fail 'the index does not copy the indented outside: line verbatim'
sh "$E" parse systems/shop/index.md "$T/ix2" > "$T/out" 2>&1 || fail 'the generated index could not be parsed'
! grep -q '^unread ' "$T/out" || fail 'an indented outside: line of a generated index is read as unread'
[ "$(grep -c '^outside' "$T/out")" = 2 ] || fail 'the generated index does not read as its two outside: lines'
exit 0
