#!/bin/sh
# Purpose: selftest case — EC-1 (ECOSYSTEM): the six forms of the hub ViD reads, on the made-up hub (fixtures/eco-hub.sh). Each
# form is parsed by `ecosystem.sh parse <path> <file>` into its records (ECOSYSTEM.md's person lines, an interface's provider,
# version, defined-at, contract and rows, a system's gate, an index's head, block and outside: lines, an outside system's steward
# and notice, a decision); a line of a form that does not parse is one `unread <path>:<line> — <why>` line at its place, and every
# other record of the file is still read. Read from the mirror too (develop's clone, `parse <path>` and `parse --all`), where a bad
# line merged into the hub is unread and the rest read; a hub path no form names (roadmap/, pages/, outside/legacy/) is refused.
# The block's and STAGES.md's outside: lines' parsers, lane 0's too, read Shop's lines (the block's four records, then its copy of
# I-07 v1's vid-contract block, five vc- records) and put a stage the block lacks unread.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-forms: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh
[ -f "$E" ] || fail 'there is no checks/ecosystem.sh, so no form of the hub is read'
TB=$(printf '\t')
# has <line>: the parse's output holds that line whole
has() { grep -qxF "$1" "$T/out" || fail "the parse does not give: $1"; }
# parsed <path> [<file>]: the form at the hub's main (or that file) parsed into $T/out
parsed() { if [ -n "${2:-}" ]; then _f=$2; else _f=$T/form; eco_hub_show "$1" > "$_f"; fi; sh "$E" parse "$1" "$_f" > "$T/out" 2>&1 || fail "parse $1 failed"; }
clean() { ! grep -q '^unread ' "$T/out" || fail "a good $1 has an unread line"; }
recs() { grep -vc '^unread ' "$T/out" || true; }
L1=$(eco_link interfaces/I-07/interface.md "$ECO_C1"); L2=$(eco_link outside/billing.md "$ECO_C1"); L3=$(eco_link systems/orders/system.md "$ECO_C1")

# each form, good
parsed ECOSYSTEM.md; clean ECOSYSTEM.md; has "person${TB}ecosystem owner${TB}orders shop"; has "person${TB}product manager${TB}shop"
[ "$(recs)" = 2 ] || fail 'ECOSYSTEM.md gives more than its two person lines (its other lines are the rules in words)'
parsed interfaces/I-07/interface.md; clean interface.md; has "provider${TB}orders"; has "version${TB}v1${TB}published${TB}2026-10-01${TB}-${TB}-"
has "defined-at${TB}v1${TB}$ECO_ORDERS${TB}REQ-101 REQ-102"; has "contract${TB}v1${TB}https://github.com/acme-eco/orders/blob/$ECO_ORDERS/contract/I-07.md"
for r in REQ-101 REQ-102; do has "row${TB}v1${TB}$(grep "^$r " "$T/orders/PRD.md")"; done
parsed systems/orders/system.md; clean system.md; has "gate${TB}G-1${TB}2026-12-15${TB}open${TB}-${TB}-"; [ "$(recs)" = 1 ] || fail 'system.md gives more than its gate (its other lines are free text)'
parsed systems/shop/index.md; clean index.md; has "index${TB}shop${TB}$(git -C "$T/shop" rev-parse HEAD)"; has "ecosystem${TB}acme-eco/hub"; has "system${TB}shop"
has "consumes${TB}I-07${TB}v1${TB}orders-client${TB}1.2.0${TB}SEAM-001${TB}$L1"; has "consumes-outside${TB}billing${TB}SEAM-002${TB}$L2"
has "outside${TB}1${TB}version${TB}I-07${TB}v1${TB}$L1"; has "outside${TB}2${TB}gate${TB}orders${TB}G-1${TB}$L3"
parsed systems/orders/index.md; clean 'Orders index.md'; has "provides${TB}I-07${TB}v1${TB}REQ-101 REQ-102"
parsed outside/billing.md; clean billing.md; has "steward${TB}core"; has "notice${TB}2026-11-20${TB}the receipt call moves to a new address${TB}2027-01-15${TB}https://billing.example.invalid/notices/12"
parsed decisions/E-001.md; clean E-001.md; has "decision${TB}E-001"
printf '<!-- vid: written by hand -->\n' > "$T/hand"; eco_hub_show systems/shop/index.md | sed 1d >> "$T/hand"; parsed systems/shop/index.md "$T/hand"; clean 'hand index'; has "index${TB}-${TB}hand"; has "system${TB}shop"

# a bad line in each: one unread line at its place, the rest read
# bad <path> <line number> <the bad line>: that line put in at that number; its unread line, and every good record still read
bad() { eco_hub_show "$1" > "$T/good"; sh "$E" parse "$1" "$T/good" > "$T/g" 2>&1 || fail "parse $1 failed"
  awk -v n="$2" -v l="$3" 'NR == n { print l } { print } END { if (NR < n) print l }' "$T/good" > "$T/bad"; parsed "$1" "$T/bad"
  [ "$(grep -c '^unread ' "$T/out")" = 1 ] || fail "$1 with a bad line at $2 does not give one unread line"
  grep -q "^unread $1:$2 — ." "$T/out" || fail "$1's bad line is not unread at its place, $1:$2"
  grep -v '^unread ' "$T/out" | cmp -s - "$T/g" || fail "$1 with a bad line at $2 does not read the rest as it was"; }
bad ECOSYSTEM.md 6 'person | ecosystem owner | orders shop'
bad interfaces/I-07/interface.md 7 'v2 | drafted | due soon'
bad systems/orders/system.md 3 'gate | G-2 | due 2026-12-01 | half done'
bad systems/shop/index.md 4 'consumes: I-07 v1 via SEAM-001'
bad outside/billing.md 4 'notice | someday | the receipt call moves | 2027-01-15 | https://billing.example.invalid/notices/13'
bad systems/shop/index.md 9 'outside: STAGE-2 needs gate orders G-1 met — the hub'
: > "$T/empty"; sh "$E" parse decisions/E-002.md "$T/empty" > "$T/out" 2>&1 || fail 'parse of an empty decision failed'
grep -q '^unread decisions/E-002.md:1 — ' "$T/out" || fail 'an empty decision is not unread'

# from the mirror (develop's clone), a bad line merged into the hub: unread there, the rest read
eco_mode develop || fail 'the scene is wrong: develop could not be set'
sh "$E" parse systems/orders/system.md > "$T/out" 2>&1 || fail 'parse from the clone failed'; has "gate${TB}G-1${TB}2026-12-15${TB}open${TB}-${TB}-"
sh "$E" parse --all > "$T/all0" 2>&1 || fail 'parse --all failed'; ! grep -q '^unread ' "$T/all0" || { cp "$T/all0" "$T/out"; fail 'the good hub has an unread line'; }
for p in ECOSYSTEM.md interfaces/I-07/interface.md systems/orders/system.md systems/orders/index.md systems/shop/index.md outside/billing.md decisions/E-001.md; do
  grep -q "^$p$TB" "$T/all0" || { cp "$T/all0" "$T/out"; fail "parse --all leaves out $p"; }; done
eco_hub_show outside/billing.md > "$T/b2"; printf 'notice | 2026-11-31x | a second notice | 2027-02-01 | https://billing.example.invalid/notices/14\n' >> "$T/b2"
mkdir -p "$T/x/roadmap" "$T/x/pages" "$T/x/legacy"; printf 'whatever | the roadmap says\n' > "$T/x/roadmap/2027.md"; printf '<p>a page</p>\n' > "$T/x/pages/p.html"; printf 'notice | bad\n' > "$T/x/legacy/old.md"
eco_hub_merge 'a notice, and files ViD reads no line of' outside/billing.md "$T/b2" roadmap/2027.md "$T/x/roadmap/2027.md" pages/vid-eco-shop-1.html "$T/x/pages/p.html" outside/legacy/old.md "$T/x/legacy/old.md" > /dev/null || fail 'the scene is wrong: the hub change could not be merged'
eco_clone_sync || fail 'the scene is wrong: the clone could not be refreshed'
sh "$E" parse --all > "$T/out" 2>&1 || fail 'parse --all failed after the merge'
[ "$(grep -c '^unread ' "$T/out")" = 1 ] && grep -q '^unread outside/billing.md:5 — ' "$T/out" || fail 'the merged bad notice is not the one unread line, at outside/billing.md:5'
grep -v '^unread ' "$T/out" | cmp -s - "$T/all0" || fail 'the rest of the hub is not read as before the bad line'
for p in roadmap/2027.md pages/vid-eco-shop-1.html outside/legacy/old.md; do ! sh "$E" parse "$p" "$T/x/roadmap/2027.md" > /dev/null 2>&1 || fail "$p, no form ViD reads, was parsed"; done

# the block and the outside: lines (Shop's), lane 0's parsers too
sh "$E" parse block > "$T/out" 2>&1 || fail 'parse block failed'; clean block; [ "$(recs)" = 9 ] || fail 'the block does not give its four records and its copy'"'"'s five vc- records'
[ "$(grep -c '^vc-' "$T/out")" = 5 ] || fail 'Shop'"'"'s copy of the contract block does not give its five vc- records'
has "consumes${TB}I-07${TB}v1${TB}orders-client${TB}1.2.0${TB}SEAM-001${TB}$L1"
sh "$E" parse outside > "$T/out" 2>&1 || fail 'parse outside failed'; clean 'outside: lines'; has "outside${TB}2${TB}gate${TB}orders${TB}G-1${TB}$L3"
sed 's/^outside: STAGE-2 needs gate/outside: STAGE-9 needs gate/' STAGES.md > "$T/st"; sh "$E" parse outside "$T/st" > "$T/out" 2>&1 || fail 'parse outside failed on STAGE-9'
grep -q "^unread $T/st:7 — STAGE-9 is no stage" "$T/out" && [ "$(recs)" = 1 ] || fail 'an outside: line on a stage the block lacks is not unread at its place, the other read'
exit 0
