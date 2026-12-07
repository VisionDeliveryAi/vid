#!/bin/sh
# Purpose: selftest case — CONTRACTS-1 E.1 to E.4, the provider row. Ticket mode, on the planner's toy (fixtures/planner-toy.sh),
# its ARCHITECTURE.md given a vid-ecosystem block providing `I-07 v1 — REQ-001` and its vid-contract block (examples EX-1, EX-2):
# `planner.sh check` flags `provides I-07 v1` while no row tests the block's examples; a row naming EX-1 alone, the ids flag; the
# full row (`… Each example EX-1, EX-2 of contract I-07 v1 (ARCHITECTURE.md) is answered as stated … | REQ-001 | owed: spec-only —
# ticket | origin: plan provides I-07 v1`), placed in a step, leaves the plan clean; a second such row is flagged; v1's provides:
# line removed, the row is flagged to retire. Develop, a made-up project providing I-07 v1 with its block: `incorporate.sh check`
# takes the full row as the door appends it, and refuses one naming a version not provided, one missing an example id, and a
# second full row beside an unchanged first one, and beside a first one carrying `| proved-red: <sha>` after its origin; a line
# naming the origin outside the vid-inventory block is no row.
# vid-plan's skill names the row (read only where skills/ is there). Made-up data only. Env: CHECKS.
# selftest-reads: the files skills/vid-plan/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "contract-provider-row: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
contract() { printf '```vid-contract\ninterface: I-07 v1\noperation place-order — places an order\n  in: the items; out: its number\nmessage order-placed — sent when an order is kept\nexample EX-1 | place-order\n  in: SKU-9; out: N-1\nexample EX-2 | order-placed\n  after EX-1: N-1\n```\n'; }
eco() { printf '```vid-ecosystem\necosystem: acme-eco/hub\nsystem: %s\n' "$1"; [ -z "${2:-}" ] || printf 'provides: I-07 v1 — REQ-001\n'; printf '```\n'; }
row() { # <id> <example ids, comma-separated> [<version>]
  printf '%s | behavior | I-07 %s | (process) | n/a | Each example %s of contract I-07 %s (ARCHITECTURE.md) is answered as stated, through the system'"'"'s real surface. Fails if an example'"'"'s answer, or the message it says is sent, differs from what the example states. | REQ-001 | owed: spec-only — ticket | origin: plan provides I-07 %s\n' "$1" "${3:-v1}" "$2" "${3:-v1}" "${3:-v1}"; }
nope() { grep -q '^provides ' "$T/out" && fail "$1"; return 0; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
cd "$T"; pt_toy "$T/toy"; pt_check; [ "$PT_RC" -eq 0 ] || fail 'the toy is not clean to begin with'
sed '/^```vid-ecosystem/,$d' ARCHITECTURE.md > "$T/arch0"
arch() { { cat "$T/arch0"; printf '\n'; eco jobdigest "${1:-}"; printf '\n'; contract; } > ARCHITECTURE.md; }
arch provides; pt_check
pt_has 'provides I-07 v1 — no row tests its contract'"'"'s examples'; [ "$PT_RC" -ne 0 ] || fail 'check passed with a provided version and no provider row'
# a row naming EX-1 alone
pt_after ROW-020 "$(row ROW-021 EX-1)"; pt_rs 's/^\(step S03 .*\) HOS-005 /\1 HOS-005 ROW-021 /'; pt_after 'step S05' 'needs ROW-021 | -'
pt_check; pt_has 'provides ROW-021 — its example ids EX-1 are not the block'"'"'s EX-1 EX-2'
# the full row: clean
pt_set ROW-021 "$(row ROW-021 'EX-1, EX-2')"; pt_check
nope 'the full provider row is there and provides is still flagged'; [ "$PT_RC" -eq 0 ] || fail 'the plan with the provider row is not clean'
# a second row
pt_after ROW-021 "$(row ROW-022 'EX-1, EX-2')"; pt_rs 's/^\(step S03 .*\) ROW-021 /\1 ROW-021 ROW-022 /'; pt_after 'step S05' 'needs ROW-022 | -'
pt_check; pt_has 'provides ROW-022 — I-07 v1 already has a provider row, ROW-021'
pt_del ROW-022; pt_rs 's/ ROW-022 / /'; pt_check; nope 'the second row gone, provides is still flagged'
# v1 no longer provided: the row retires
arch; pt_check; pt_has 'provides ROW-021 — no provides: line of ARCHITECTURE.md'"'"'s vid-ecosystem block names I-07 v1'
[ "$PT_RC" -ne 0 ] || fail 'check passed with a provider row whose version is no longer provided'
S=$CHECKS/../skills/vid-plan/SKILL.md
if [ -f "$S" ]; then grep -q 'origin: plan provides <id> v<n>' "$S" || fail 'skills/vid-plan/SKILL.md does not name the provider row'; fi
# develop: incorporate.sh check takes the door's provider row, and nothing wider
mkdir "$T/p"; cd "$T/p"
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
H=$CHECKS/incorporate.sh
git init -q; printf '.vid/\n' > .gitignore
printf '# PRD\n\n```vid-prd\nREQ-001 | functional | T1 | another system places an order\n```\n' > PRD.md
printf '# Inventory\n\n```vid-inventory\ngrammar: 0.9.3\nROW-001 | behavior | orders | (process) | n/a | an order is placed once | REQ-001 | owed: spec-only — ticket\n```\n' > INVENTORY.md
{ printf '# Architecture\n\n| Module | Owns |\n|---|---|\n| `orders` | the orders |\n\n'; eco orders provides; printf '\n'; contract; } > ARCHITECTURE.md
printf '# DECISIONS\n\n## Log\n\n- **D-001** orders are placed through I-07 | why: one door | enforced: convention | applies-to: REQ-001\n' > DECISIONS.md
mkdir records; printf '# The contract\n\nDecided: each example of contract I-07 v1 is tested.\n' > records/contract.md
g add -A && g commit -qm toy; B=$(git rev-parse HEAD)
C=$(sh "$H" cite records/contract.md 2> "$T/out") || fail 'cite was refused'
cp INVENTORY.md "$T/inv0"
put() { awk -v r="$1" '/^```$/ && !d { print r; d = 1 } { print }' "$T/inv0" > INVENTORY.md; }
map() { printf 'INVENTORY.md | %s | today: none | change: the provider row | record: "each example of contract I-07 v1 is tested"\n' "$1" > "$T/map"; }
map ROW-003; put "$(row ROW-003 'EX-1, EX-2')"
sh "$H" check "$T/map" --record "$C" --base "$B" > "$T/out" 2>&1 || fail "check refused develop's provider row, origin: plan provides I-07 v1"
refused() { put "$2"; if sh "$H" check "$T/map" --record "$C" --base "${3:-$B}" > "$T/out" 2>&1; then fail "check passed $1"; fi; grep -qF "${4:-ROW-003}" "$T/out" || fail "the refusal of $1 does not name ${4:-ROW-003}"; }
refused 'a provider row for a version no provides: line names' "$(row ROW-003 'EX-1, EX-2' v2)"
refused 'a provider row missing an example id' "$(row ROW-003 EX-1)"
# a line naming the origin outside the vid-inventory block is no row: the one provider row is still taken
printf '\nA provider row ends | origin: plan provides I-07 v1\n' >> "$T/inv0"; cp "$T/inv0" INVENTORY.md
g add INVENTORY.md && g commit -qm 'a note naming the origin' && BN=$(git rev-parse HEAD)
put "$(row ROW-003 'EX-1, EX-2')"
sh "$H" check "$T/map" --record "$C" --base "$BN" > "$T/out" 2>&1 || fail 'check refused the one provider row beside a line naming its origin outside the block'
put "$(row ROW-003 'EX-1, EX-2')"; g add INVENTORY.md && g commit -qm 'the provider row' && B2=$(git rev-parse HEAD); cp INVENTORY.md "$T/inv0"
map ROW-004; refused 'a second provider row beside an unchanged first one' "$(row ROW-004 'EX-1, EX-2')" "$B2" ROW-004
# the first row proved, `| proved-red: <sha>` after its origin: a second full row is still refused
cp "$T/inv0" INVENTORY.md; awk -v b="$B2" '/origin: plan provides I-07 v1$/ { $0 = $0 " | proved-red: " b } { print }' "$T/inv0" > INVENTORY.md
g add INVENTORY.md && g commit -qm 'the provider row proved' && B3=$(git rev-parse HEAD); cp INVENTORY.md "$T/inv0"
grep -q 'origin: plan provides I-07 v1 | proved-red: ' INVENTORY.md || fail 'the toy row carries no proved-red'
refused 'a second provider row beside a proved first one' "$(row ROW-004 'EX-1, EX-2')" "$B3" ROW-004
exit 0
