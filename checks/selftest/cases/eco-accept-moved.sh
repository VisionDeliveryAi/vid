#!/bin/sh
# Purpose: selftest case — EC-8.4 (ECOSYSTEM): `accept` merges at the head the owner named and over the main it checked, or not at
# all. On the made-up hub (fixtures/eco-hub.sh), from Shop's folder in GitHub manual, a hub pull request adds I-07 v2. The head
# moves after the owner read the page: `accept #<n> <old head12> "<words>"` is refused and the page shown again with the new head
# in its line, nothing merged, nothing recorded. Then the hub's main moves between the check and the merge (a stand-in gh moves
# it at the second GET of the hub's main, the one `hub-list --main` makes right before the merge): refused, the page shown again,
# nothing merged, no `accepted` line. With neither moved, the same words merge. The real check and impact run. Env: CHECKS.
# selftest-reads: the files checks/ecosystem.sh — the script it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-accept-moved: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode manual || fail 'the scene is wrong: GitHub manual could not be set'
E=$CHECKS/ecosystem.sh
[ -f "$E" ] && grep -q '^  accept)' "$E" || fail 'there is no ecosystem.sh accept'
acc() { RC=0; sh "$E" accept "$@" > "$T/out" 2>&1 || RC=$?; }
none() { [ "$(eco_bg rev-parse refs/heads/main)" = "$1" ] && ! grep -q 'pr merge' "$FAKEGH/writes" 2>/dev/null && ! grep -q 'accepted' .vid/hub/log 2>/dev/null || fail "$2: something was merged or recorded"; }
# a stand-in gh: at the hub main's GET numbered in $T/at, the hub's main moves to $T/to first
mv "$T/bin/gh" "$T/bin/gh-fake"; cat > "$T/bin/gh" <<EOD
#!/bin/sh
case " \$* " in *" repos/$ECO_HUB/commits/main "*) n=\$((\$(cat "$T/n" 2>/dev/null || echo 0) + 1)); echo \$n > "$T/n"
  [ ! -s "$T/to" ] || [ "\$n" != "\$(cat "$T/at")" ] || git --git-dir="$ECO_BARE" update-ref refs/heads/main "\$(cat "$T/to")" ;; esac
exec "$T/bin/gh-fake" "\$@"
EOD
chmod +x "$T/bin/gh"

eco_hub_show interfaces/I-07/interface.md > "$T/i2"; printf 'v2 | drafted | due 2027-02-01\n' >> "$T/i2"
N=$(eco_hub_pr vid-eco/orders-1 'I-07 v2' interfaces/I-07/interface.md "$T/i2") || fail 'the scene is wrong: no pull request'
A=$(eco_bg rev-parse "refs/pull/$N/head"); A12=$(printf %.12s "$A"); M0=$(eco_bg rev-parse refs/heads/main)
acc "#$N"; [ "$RC" = 0 ] && grep -qF "accept #$N $A12 " "$T/out" || fail "the page at the first head was not shown ($RC)"

# the head moves after the page: refused, shown again with the new head
printf '# I-07 2.0\n\nThe order state gains a value.\n' > "$T/ch"
B=$(eco_hub_move "$N" 'the schema difference' interfaces/I-07/changes/2.0.md "$T/ch") || fail 'the scene is wrong: the head did not move'; B12=$(printf %.12s "$B")
acc "#$N" "$A12" 'Yes, accept I-07 v2'; [ "$RC" != 0 ] || fail 'a moved head was merged'
grep -qF "/vid:vid-ecosystem accept #$N $B12 \"<your words>\"" "$T/out" || fail 'the page was not shown again with the new head'
none "$M0" 'a moved head'

# the hub's main moves between the check and the merge: refused, shown again
printf '# Desk\n\nThe help desk.\n\ngate | G-9 | due 2027-03-01 | open\n' > "$T/desk"
S=$(eco_commit "$M0" 'Desk: a gate' systems/desk/system.md "$T/desk") && TR=$(eco_bg rev-parse "$S^{tree}") && M2=$(eco_bg commit-tree "$TR" -p "$M0" -p "$S" -m 'Merge: Desk') || fail 'the scene is wrong: no later main'
echo "$M2" > "$T/to"; echo 2 > "$T/at"; rm -f "$T/n"
acc "#$N" "$B12" 'Yes, accept I-07 v2'; [ "$RC" != 0 ] || fail 'a main moved since the check was merged over'
[ "$(eco_bg rev-parse refs/heads/main)" = "$M2" ] || fail 'the scene is wrong: the stand-in did not move the main at the second GET'
grep -qiE 'main.*moved|moved.*main' "$T/out" || fail 'the refusal does not say the hub'"'"'s main moved'
grep -qF "/vid:vid-ecosystem accept #$N $B12 \"<your words>\"" "$T/out" || fail 'the page was not shown again after the main moved'
none "$M2" 'a moved main'

# neither moved: the same words merge
: > "$T/to"; acc "#$N" "$B12" 'Yes, accept I-07 v2'; [ "$RC" = 0 ] || fail "with nothing moved the words did not merge ($RC)"
[ "$(eco_bg rev-parse "$(eco_bg rev-parse refs/heads/main)^2")" = "$B" ] || fail 'the merge is not at the named head'
echo 'eco-accept-moved: ok'
