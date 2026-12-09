#!/bin/sh
# Purpose: selftest case — the hub's interface rows are the rows in force (ECOSYSTEM EC-5.2, EC-3.6). On the made-up hub
# (fixtures/eco-hub.sh), Orders in develop providing I-07 v1 (REQ-101 REQ-102). Orders' PRD.md comes to hold REQ-102 three
# times: a line of its Sources section, the base row and an AMENDED row in an append, the row in force being the one `prd.sh
# --effective` prints. The read's eco-provides: a commit touching only the Sources line and prose raises nothing; the AMENDED
# row raises `eco-provides I-07 v1`; the interface merged at that commit with the rows in force clears it; a later edit of the
# superseded base row raises nothing. `ecosystem.sh check` on a candidate interface.md of I-07 (an interface Orders' block
# provides): the rows in force written as `--effective` prints them pass; the superseded base row and the Sources line copied
# are each refused `row REQ-102 v1 — not the row in force at <c12>`; the AMENDED line copied verbatim and a line of prose
# (neither a row to the form's reader) leave REQ-102 `missing`; a version whose defined-at commit Orders does not hold is not
# checked so. Then in GitHub auto, eco-propose on a candidate whose check refuses a row opens nothing, with or without the
# owner's words naming a hard break beside it. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-rows-in-force: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
cd "$T/orders"; eco_mode develop || fail 'the scene is wrong: develop could not be set in Orders'
E=$CHECKS/ecosystem.sh; IF=interfaces/I-07/interface.md
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
sh "$E" baseline > "$T/out" 2>&1 || fail 'the baseline was refused'
rd; [ ! -s "$T/out" ] || fail 'the read prints something with the rows as the interface defines them'
BASE=$(grep '^REQ-102 |' PRD.md)
SRC='REQ-102 | from the buyers'"'"' interview: they check an order'"'"'s state before calling'
# 1. a Sources line and prose naming REQ-102, committed: no row in force changed
{ cat PRD.md; printf '\n## Sources\n\n%s\n\nREQ-102 is read most often by the other systems.\n' "$SRC"; } > "$T/p"; cp "$T/p" PRD.md
eco_g commit -qam 'Orders: the sources' || fail 'the scene is wrong: the sources could not be committed'
rd; ! grep -q '^eco-provides' "$T/out" || fail 'a commit touching only a Sources line and prose raised eco-provides'
# 2. REQ-102 amended in an append
AMD='REQ-102 AMENDED | functional | T1 | another system reads an order'"'"'s state and its history through I-07 | fail-if: a read state differs from the kept one | serves: ordering | phase: pilot | feature: FEAT-01'
INF='REQ-102 | functional | T1 | another system reads an order'"'"'s state and its history through I-07 | fail-if: a read state differs from the kept one | serves: ordering | phase: pilot | feature: FEAT-01'
printf '\n## Appends\n\n```vid-prd\n%s\n```\n' "$AMD" >> PRD.md
eco_g commit -qam 'Orders: REQ-102 reads the history too' || fail 'the scene is wrong: the amendment could not be committed'
[ "$(sh "$CHECKS/prd.sh" --effective PRD.md | grep '^REQ-102 ')" = "$INF" ] || fail 'the scene is wrong: prd.sh --effective does not print the amended row in force'
rd; grep -qx 'eco-provides I-07 v1' "$T/out" || fail 'a new AMENDED row of REQ-102 does not raise eco-provides I-07 v1'
C=$(git rev-parse HEAD); C12=$(printf %.12s "$C")
# the interface at that commit, the rows in force, clears it
iface() { # <REQ-102's line> [<more version lines>]: I-07's interface.md, v1 defined at $C
  printf 'provider: orders\nv1 | published 2026-10-01\ndefined-at: %s REQ-101 REQ-102\ncontract: https://github.com/acme-eco/orders/blob/%s/contract/I-07.md\n' "$C" "$C"
  sh "$CHECKS/prd.sh" --effective PRD.md | grep '^REQ-101 '; [ -z "$1" ] || printf '%s\n' "$1"; printf '\n'; sh "$E" parse contract I-07 v1 ARCHITECTURE.md
  [ -z "${2:-}" ] || printf '%s\n' "$2"; }
iface "$INF" > "$T/i"
M2=$(eco_hub_merge 'I-07 v1: REQ-102 reads the history' "$IF" "$T/i") && eco_clone_sync || fail 'the scene is wrong: the interface could not be merged'
sh "$E" judged "$M2" > /dev/null 2>&1 || fail 'judged was refused'
rd; ! grep -q '^eco-provides' "$T/out" || fail 'the interface defined with the rows in force still raises eco-provides'
# 3. the superseded base row edited, committed: no row in force changed
sed 's/^REQ-102 | functional | T1 | another system reads an order'"'"'s state through I-07 |/REQ-102 | functional | T1 | another system reads an order'"'"'s kept state through I-07 |/' PRD.md > "$T/p"; cp "$T/p" PRD.md
grep -q "^REQ-102 | functional | T1 | another system reads an order's kept state" PRD.md || fail 'the scene is wrong: the base row could not be edited'
eco_g commit -qam 'Orders: the old REQ-102 reworded' || fail 'the scene is wrong: the edit could not be committed'
rd; ! grep -q '^eco-provides' "$T/out" || fail 'an edit of the superseded base row raised eco-provides'

# check: a candidate interface.md, one variant at a time
cand() { rm -rf "$T/c"; mkdir -p "$T/c/interfaces/I-07"; cat > "$T/c/$IF"; }
ck() { _rc=0; sh "$E" check "$T/c" > "$T/out" 2>&1 || _rc=$?; }
iface "$INF" | cand; ck; [ "$_rc" = 0 ] && [ ! -s "$T/out" ] || fail 'check refuses the rows in force written as prd.sh --effective prints them'
iface "$BASE" | cand; ck; [ "$_rc" != 0 ] || fail 'check passes the superseded base row'
grep -qxF "row REQ-102 v1 — not the row in force at $C12" "$T/out" || fail 'the superseded base row is not refused as not the row in force'
iface "$SRC" | cand; ck; [ "$_rc" != 0 ] && grep -qxF "row REQ-102 v1 — not the row in force at $C12" "$T/out" || fail 'the Sources line copied is not refused as not the row in force'
iface "$AMD" | cand; ck; [ "$_rc" != 0 ] && grep -qxF 'row REQ-102 v1 — missing' "$T/out" || fail 'the AMENDED line copied verbatim does not leave REQ-102 missing'
iface 'REQ-102 is read most often by the other systems.' | cand; ck; [ "$_rc" != 0 ] && grep -qxF 'row REQ-102 v1 — missing' "$T/out" || fail 'a line of prose does not leave REQ-102 missing'
[ "$(grep -c . "$T/out")" = 1 ] || fail 'the prose candidate is refused for more than REQ-102 missing'
# a version defined at a commit Orders does not hold is not checked so
X=0123456789abcdef0123456789abcdef01234567
iface "$INF" "$(printf 'v2 | drafted\ndefined-at: %s REQ-101\nREQ-101 | words found nowhere' "$X")" | cand; ck
[ "$_rc" = 0 ] && [ ! -s "$T/out" ] || fail 'a version defined at a commit Orders does not hold was checked for its rows'

# eco-propose in GitHub auto: a row refusal opens nothing, whatever the words
eco_mode auto || fail 'the scene is wrong: Orders could not be put in GitHub auto'
nprs() { ls "$ECO_HD/prs" 2>/dev/null | grep -c . || true; }
nwrites() { grep -c 'acme-eco/hub git' "$FAKEGH/writes" 2>/dev/null || true; }
P0=$(nprs); W0=$(nwrites)
iface "$BASE" | cand
if sh "$CHECKS/github.sh" eco-propose "$T/c" 'Propose the history read' > "$T/out" 2>&1; then fail 'eco-propose opened a candidate whose check refuses a row'; fi
grep -qF 'row REQ-102 v1' "$T/out" || fail 'the refusal does not name the row'
iface "$BASE" | sed 's/^v1 | published 2026-10-01$/v1 | retired 2026-11-30/' | cand
if sh "$CHECKS/github.sh" eco-propose "$T/c" 'Retire I-07 v1: Shop moves off it first' > "$T/out" 2>&1; then fail 'eco-propose opened a row refusal beside a hard break the words name'; fi
grep -qF 'row REQ-102 v1' "$T/out" || fail 'the refusal beside the named hard break does not name the row'
[ "$(nprs)" = "$P0" ] && [ "$(nwrites)" = "$W0" ] || fail 'a refused proposal wrote to the hub'
exit 0
