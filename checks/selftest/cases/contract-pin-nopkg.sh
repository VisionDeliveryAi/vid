#!/bin/sh
# Purpose: selftest case — CONTRACTS-1 C, a pin without a package. `consumes: I-07 v1 via SEAM-001 — <hub link>` passes the
# court (`ecosystem.sh court <file>`, offline) and parses as `consumes I-07 v1 - - SEAM-001 <link>`, the field places kept; a
# package part with no lowest release is still refused. On the planner's toy (fixtures/planner-toy.sh), ticket mode, its
# ARCHITECTURE.md given a block holding that pin and an outside pin: `planner.sh check` gives no `pin` flag, the plan as clean as
# before. Develop: a made-up project whose door lands that pin and its decision, no row, the decision `left:` on the map:
# `incorporate.sh check` takes it. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "contract-pin-nopkg: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
H=0123456789abcdef0123456789abcdef01234567
L="https://github.com/acme-eco/hub/blob/$H/interfaces/I-07/interface.md"; LB="https://github.com/acme-eco/hub/blob/$H/outside/billing.md"
TB=$(printf '\t')
blk() { printf '```vid-ecosystem\necosystem: acme-eco/hub\nsystem: %s\nconsumes: I-07 v1 via SEAM-001 — %s\nconsumes: outside/billing via SEAM-002 — %s\n```\n' "$1" "$L" "$LB"; }
{ printf '# Shop — ARCHITECTURE\n\n'; blk shop; } > "$T/a.md"
( cd "$T" && sh "$CHECKS/ecosystem.sh" court "$T/a.md" ) > "$T/out" 2>&1 || fail 'the court refused a pin with no package'
[ ! -s "$T/out" ] || fail 'the court spoke on a pin with no package'
( cd "$T" && sh "$CHECKS/ecosystem.sh" parse block "$T/a.md" ) > "$T/out" 2>&1 || fail 'parse block failed'
grep -qxF "consumes${TB}I-07${TB}v1${TB}-${TB}-${TB}SEAM-001${TB}$L" "$T/out" || fail 'the pin with no package does not parse as consumes I-07 v1 - - SEAM-001 <link>'
! grep -q '^unread ' "$T/out" || fail 'a pin with no package is unread'
sed 's/^consumes: I-07 v1 via /consumes: I-07 v1 >= orders-client via /' "$T/a.md" > "$T/b.md"
if ( cd "$T" && sh "$CHECKS/ecosystem.sh" court "$T/b.md" ) > "$T/out" 2>&1; then fail 'a package with no lowest release passed the court'; fi
# ticket mode: no pin flag
. "$CHECKS/selftest/fixtures/planner-toy.sh"
cd "$T"; pt_toy "$T/toy"; pt_check; [ "$PT_RC" -eq 0 ] || fail 'the toy is not clean to begin with'
{ cat ARCHITECTURE.md; printf '\n'; blk jobdigest; } > A.x && mv A.x ARCHITECTURE.md
pt_check; ! grep -q '^pin ' "$T/out" || fail 'planner.sh check flags pin for a pin with no package'
[ "$PT_RC" -eq 0 ] || fail 'the plan is not clean with a pin that names no package'
# develop: the door's change, no pin row
mkdir "$T/p"; cd "$T/p"
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
git init -q; printf '.vid/\n' > .gitignore
printf '# PRD\n\n```vid-prd\nREQ-001 | functional | T1 | an order is shown once\n```\n' > PRD.md
printf '# Inventory\n\n```vid-inventory\ngrammar: 0.9.3\nROW-001 | behavior | orders | (process) | n/a | an order is shown once | REQ-001 | owed: spec-only — ticket\nseam | SEAM-001 | the order service | I-07 v1 | owed: spec-only — ticket\n```\n' > INVENTORY.md
printf '# Architecture\n\n| Module | Owns |\n|---|---|\n| `shop/orders` | the orders shown |\n' > ARCHITECTURE.md
printf '# DECISIONS\n\n## Log\n\n- **D-001** orders are read through one client | why: one reader | enforced: convention | applies-to: REQ-001\n' > DECISIONS.md
mkdir records; printf '# Orders\n\nDecided: Shop reads orders through I-07 v1, the version picked at run time.\n' > records/orders.md
g add -A && g commit -qm toy; B=$(git rev-parse HEAD)
C=$(sh "$CHECKS/incorporate.sh" cite records/orders.md 2> "$T/out") || fail 'cite was refused'
printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\nconsumes: I-07 v1 via SEAM-001 — %s\n```\n' "$L" >> ARCHITECTURE.md
printf -- '- **D-002** Shop pins I-07 v1, the version picked at run time | why: the pin, %s | enforced: convention | applies-to: REQ-001\n' "$C" >> DECISIONS.md
g add -A && g commit -qm 'the pin'
cat > "$T/map" <<'X'
ARCHITECTURE.md | vid-ecosystem | today: none | change: Shop consumes I-07 v1, no package named | record: "the version picked at run time"
DECISIONS.md | D-002 | today: none | change: the pin | record: "the version picked at run time"
left: DECISIONS.md | D-002 | a pin naming no package has no pin row
X
sh "$CHECKS/incorporate.sh" check "$T/map" --record "$C" --base "$B" > "$T/out" 2>&1 || fail 'incorporate.sh check refused the door'"'"'s pin with no package and no row'
exit 0
