#!/bin/sh
# Purpose: selftest case — EC-3.4, EC-3.6 (ECOSYSTEM): a relevant merged change stands as one `hub-pending <main12> <path>` line.
# On the made-up hub (fixtures/eco-hub.sh), Shop in GitHub auto with join's baseline: a merge changes I-07's interface and
# Billing's notices; `ecosystem.sh judged <main> --pending <path> …` records the change judged and each path pending, citing the
# blob at that main. Each stands as one hub-pending line at every read (quiet ones too) until `judged <main> --answered <path>`
# (vid-incorporate's landing) or `--drop <path> "<words>"` (the owner's words, kept in the log); a path not pending is refused.
# A path the change deleted, by a merge that took a branch's deletion, is cited at main's own last blob: the first parent of
# the merge, along main's first-parent history.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-pending: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode auto || fail 'the scene is wrong: GitHub auto could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
P1=interfaces/I-07/interface.md; P2=outside/billing.md

sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
eco_hub_show "$P1" | sed 's/^contract: .*/contract: https:\/\/github.com\/acme-eco\/orders\/blob\/0123456789abcdef0123456789abcdef01234567\/docs\/c.md/' > "$T/i"
eco_hub_show "$P2" > "$T/b"; printf 'notice | 2026-11-25 | receipts carry a tax line | 2027-02-01 | https://billing.example.invalid/notices/13\n' >> "$T/b"
M2=$(eco_hub_merge 'I-07 contract; a billing notice' "$P1" "$T/i" "$P2" "$T/b") || fail 'the scene is wrong: the hub change could not be merged'
rd; grep -qx "hub-changed $M2" "$T/out" || fail 'the merge is not hub-changed'
sh "$E" judged "$M2" --pending "$P1" --pending "$P2" > "$T/out" 2>&1 || fail 'judged with two pending paths was refused'
grep -q "	pending	$M2	$P1	$M2\$" .vid/hub/log && grep -q "	pending	$M2	$P2	$M2\$" .vid/hub/log || fail 'the pending records do not cite each path at the main'
m12=$(printf %.12s "$M2")
rd; [ "$(grep -c '^hub-pending ' "$T/out")" = 2 ] && grep -qx "hub-pending $m12 $P1" "$T/out" && grep -qx "hub-pending $m12 $P2" "$T/out" || fail 'each pending path does not stand as one hub-pending line'
! grep -q '^hub-changed' "$T/out" || fail 'a judged change still prints hub-changed'
rd; [ "$(grep -c '^hub-pending ' "$T/out")" = 2 ] || fail 'the hub-pending lines do not stand at a quiet read'

# closed by --answered, by --drop; a path not pending refused
sh "$E" judged "$M2" --answered "$P1" > "$T/out" 2>&1 || fail 'judged --answered was refused'
rd; ! grep -q "^hub-pending $m12 $P1\$" "$T/out" && grep -qx "hub-pending $m12 $P2" "$T/out" || fail 'the answered path still stands, or the other one went'
if sh "$E" judged "$M2" --answered decisions/E-001.md > "$T/out" 2>&1; then fail 'an answer for a path not pending was taken'; fi
if sh "$E" judged "$M2" --drop "$P2" '' > "$T/out" 2>&1; then fail 'a drop without the owner'"'"'s words was taken'; fi
sh "$E" judged "$M2" --drop "$P2" 'Shop prints no tax line yet' > "$T/out" 2>&1 || fail 'judged --drop was refused'
grep -q "	drop	$M2	$P2	Shop prints no tax line yet\$" .vid/hub/log || fail 'the drop does not keep the owner'"'"'s words'
rd; ! grep -q '^hub-pending' "$T/out" || fail 'a dropped path still stands'

# a deleted path: cited at main's own last blob
M3=$(eco_hub_merge 'Billing leaves the hub' "$P2" -) || fail 'the scene is wrong: the deletion could not be merged'
rd; grep -qx "hub-changed $M3" "$T/out" || fail 'the deletion is not hub-changed'
sh "$E" judged "$M3" --pending "$P2" > "$T/out" 2>&1 || fail 'judged --pending of a deleted path was refused'
grep -q "	pending	$M3	$P2	$M2\$" .vid/hub/log || fail 'the deleted path is not cited at the merge'"'"'s first parent, main'"'"'s own last blob'
git --git-dir=.vid/hub.git cat-file -e "$M2:$P2" || fail 'the cited commit does not hold the blob'
rd; grep -qx "hub-pending $(printf %.12s "$M3") $P2" "$T/out" || fail 'the deleted path does not stand as hub-pending'
if sh "$E" judged "$M3" --pending no/such/file.md > "$T/out" 2>&1; then fail 'a path the hub never held was taken as pending'; fi
exit 0
