#!/bin/sh
# Purpose: selftest case — EC-11.2, develop's pin row (docs/specs/ECOSYSTEM.md, EC-11). In develop the door that adds a pin
# appends its row: a made-up project whose ARCHITECTURE.md gains a vid-ecosystem block consuming `I-07 v1 >= orders-client
# 1.2.0 via SEAM-001` lands the pin's decision, then the row `ROW-003 … The release of orders-client installed … is at least
# 1.2.0 … | SEAM-001 | owed: spec-only — ticket | origin: plan pin orders-client`. `incorporate.sh check` takes that origin for
# that row, and nothing wider: refused for a package no consumes: line pins, a row not naming the pin's lowest release, a
# row not naming its package, an origin with more after the package, and a kind other than a ROW; a row with no origin is
# refused as before. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/p"; cd "$T/p"
fail() { echo "eco-pin-row-develop: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
H=$CHECKS/incorporate.sh
L="https://github.com/acme-eco/hub/blob/0123456789abcdef0123456789abcdef01234567/interfaces/I-07/interface.md"
git init -q
printf '.vid/\n' > .gitignore
printf '# PRD\n\n```vid-prd\nREQ-001 | functional | T1 | an order is shown once\n```\n' > PRD.md
printf '# Inventory\n\n```vid-inventory\ngrammar: 0.9.3\nROW-001 | behavior | orders | (process) | n/a | an order is shown once | REQ-001 | owed: spec-only — ticket\nseam | SEAM-001 | orders-client | I-07 v1 | owed: spec-only — ticket\n```\n' > INVENTORY.md
printf '# Architecture\n\n| Module | Owns |\n|---|---|\n| `shop/orders` | the orders shown |\n' > ARCHITECTURE.md
printf '# DECISIONS\n\n## Log\n\n- **D-001** orders are read through one client | why: one reader | enforced: convention | applies-to: REQ-001\n' > DECISIONS.md
mkdir records; printf '# Orders client\n\nDecided: Shop reads orders through orders-client 1.2.0 or later.\n' > records/orders-client.md
g add -A && g commit -qm toy
B=$(git rev-parse HEAD)
C=$(sh "$H" cite records/orders-client.md 2> "$T/out") || fail 'cite was refused'
# the pin and its decision: the spec text
printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\nconsumes: I-07 v1 >= orders-client 1.2.0 via SEAM-001 — %s\n```\n' "$L" >> ARCHITECTURE.md
printf -- '- **D-002** Shop pins I-07 v1 at orders-client 1.2.0 or later | why: the pin, %s | enforced: convention | applies-to: REQ-001\n' "$C" >> DECISIONS.md
g add -A && g commit -qm 'the pin'
ROW='ROW-003 | behavior | orders-client | (process) | n/a | The release of orders-client installed in the system'"'"'s own environment is at least 1.2.0. Fails if the installed release of orders-client is lower than 1.2.0. | SEAM-001 | owed: spec-only — ticket | origin: plan pin orders-client'
row() { awk -v r="$1" '/^```$/ && !d { print r; d = 1 } { print }' "$T/inv0" > INVENTORY.md; }
cp INVENTORY.md "$T/inv0"
cat > "$T/map" <<'X'
ARCHITECTURE.md | vid-ecosystem | today: none | change: Shop consumes I-07 v1 at orders-client 1.2.0 or later | record: "orders-client 1.2.0 or later"
DECISIONS.md | D-002 | today: none | change: the pin | record: "orders-client 1.2.0 or later"
INVENTORY.md | ROW-003 | today: none | change: the pin row, EC-11 | record: "orders-client 1.2.0 or later"
left: DECISIONS.md | D-002 | the pin's row is EC-11's, its origin the pin
X
row "$ROW"
sh "$H" check "$T/map" --record "$C" --base "$B" > "$T/out" 2>&1 || fail "check refused develop's pin row, origin: plan pin orders-client"
# nothing wider
refused() { row "$2"; if sh "$H" check "${4:-$T/map}" --record "$C" --base "$B" > "$T/out" 2>&1; then fail "check passed $1"; fi; grep -qF "${3:-ROW-003}" "$T/out" || fail "the refusal of $1 does not name ${3:-ROW-003}"; }
refused 'a pin row for a package no consumes: line pins' "$(printf '%s\n' "$ROW" | sed 's/orders-client/billing-client/g')"
refused "a pin row not naming the pin's lowest release" "$(printf '%s\n' "$ROW" | sed 's/1\.2\.0/1.1.0/g')"
refused 'a pin row not naming its package' "$(printf '%s\n' "$ROW" | sed 's/The release of orders-client installed/The release installed/; s/release of orders-client is/release is/')"
refused 'a pin origin with more after the package' "$ROW D-002"
refused 'a pin row with no origin' "${ROW% | origin:*}"
sed 's/^INVENTORY.md | ROW-003 |/INVENTORY.md | RULE-001 |/' "$T/map" > "$T/mr"
refused 'a plan pin origin on a row of another kind' 'rule | RULE-001 | orders-client 1.2.0 or later | grep -c 1.2.0 | 1 | owed: spec-only — ticket | origin: plan pin orders-client' RULE-001 "$T/mr"
row "$ROW"; sh "$H" check "$T/map" --record "$C" --base "$B" > "$T/out" 2>&1 || fail 'check refused the pin row once restored'
echo 'eco-pin-row-develop: ok'
