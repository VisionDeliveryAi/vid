#!/bin/sh
# Purpose: selftest case — EC-11, the pin row (docs/specs/ECOSYSTEM.md, eco-pin-row). On the planner's toy
# (fixtures/planner-toy.sh), its ARCHITECTURE.md given a vid-ecosystem block that consumes `I-07 v1 >= orders-client 1.2.0`
# and an outside system (no package): `planner.sh check` flags `pin orders-client`, and nothing for the outside pin; the row
# the planner appends (a ROW in the schema's form, `owed: spec-only — ticket`, `| origin: plan pin orders-client` last,
# asserting the installed release is at least 1.2.0), placed in a step, leaves the plan clean; a second pin of the same
# package (I-08 v1) asks for no second row, and a second row for it is flagged; the pin moved to 1.3.0 is flagged until the
# row's text is amended to name it. A toy without the block is flagged nothing new. vid-plan's skill says the planner appends
# the row beside the protection rows (read only where skills/ is there). Made-up data only. Env: CHECKS.
# selftest-reads: the files skills/vid-plan/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "eco-pin-row: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
H=0123456789abcdef0123456789abcdef01234567
L="https://github.com/acme-eco/hub/blob/$H/interfaces/I-07/interface.md"; L8="https://github.com/acme-eco/hub/blob/$H/interfaces/I-08/interface.md"
LB="https://github.com/acme-eco/hub/blob/$H/outside/billing.md"
nopin() { grep -q '^pin ' "$T/out" && fail "$1"; return 0; }
cd "$T"; pt_toy "$T/toy"; pt_check; nopin 'a toy with no vid-ecosystem block is flagged pin'; [ "$PT_RC" -eq 0 ] || fail 'the toy is not clean to begin with'
block() { # <lowest release> [<extra consumes line>]
  { sed '/^```vid-ecosystem/,$d' ARCHITECTURE.md; printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: jobdigest\nconsumes: I-07 v1 >= orders-client %s via SEAM-001 — %s\nconsumes: outside/billing via SEAM-002 — %s\n' "$1" "$L" "$LB"
    [ -z "${2:-}" ] || printf '%s\n' "$2"; printf '```\n'; } > A.x && mv A.x ARCHITECTURE.md; }
block 1.2.0; pt_check
pt_has 'pin orders-client'
[ "$(grep -c '^pin ' "$T/out")" = 1 ] || fail 'not one pin flag: the outside pin, which names no package, was flagged too'
[ "$PT_RC" -ne 0 ] || fail 'check passed with a consumed package and no row'
ROW="ROW-021 | behavior | orders-client | (process) | n/a | The release of orders-client installed in the system's own environment is at least 1.2.0. Fails if the installed release of orders-client is lower than 1.2.0. | SEAM-001 | owed: spec-only — ticket | origin: plan pin orders-client"
pt_after ROW-020 "$ROW"; pt_rs 's/^\(step S03 .*\) HOS-005 /\1 HOS-005 ROW-021 /'; pt_after 'step S05' 'needs ROW-021 | -'
pt_check; nopin 'the pin row is there and orders-client is still flagged'; [ "$PT_RC" -eq 0 ] || fail 'the plan with the pin row is not clean'
# a second pin of the same package: no second row asked; a second row is flagged
block 1.2.0 "consumes: I-08 v1 >= orders-client 1.2.0 via SEAM-001 — $L8"; pt_check
nopin 'a second pin of orders-client asks for a second row'; [ "$PT_RC" -eq 0 ] || fail 'a second pin of the same package made the plan unclean'
pt_after ROW-021 "$(printf '%s\n' "$ROW" | sed 's/^ROW-021 /ROW-022 /')"; pt_rs 's/^\(step S03 .*\) ROW-021 /\1 ROW-021 ROW-022 /'; pt_after 'step S05' 'needs ROW-022 | -'
pt_check; pt_has 'pin ROW-022 — orders-client already has a pin row, ROW-021'
pt_del ROW-022; pt_rs 's/ ROW-022 / /'
# the pin moved to 1.3.0: flagged until the row names it
block 1.3.0 "consumes: I-08 v1 >= orders-client 1.3.0 via SEAM-001 — $L8"; pt_check
pt_has 'pin orders-client — ROW-021 does not name its lowest release 1.3.0'
pt_set ROW-021 "$(printf '%s\n' "$ROW" | sed 's/1\.2\.0/1.3.0/g')"; pt_check
nopin 'the amended row is still flagged'; [ "$PT_RC" -eq 0 ] || fail 'the plan with the amended row is not clean'
# EC-11.3: a pin removed retires its row: with ROW-021 left, its package's consumes: line gone, then the whole block gone, it is flagged
{ sed '/^```vid-ecosystem/,$d' ARCHITECTURE.md; printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: jobdigest\nconsumes: outside/billing via SEAM-002 — %s\n```\n' "$LB"; } > A.x && mv A.x ARCHITECTURE.md
pt_check; pt_has 'pin ROW-021 — no consumes: line'; [ "$PT_RC" -ne 0 ] || fail 'check passed with a pin row whose package no consumes: line pins'
sed '/^```vid-ecosystem/,$d' ARCHITECTURE.md > A.x && mv A.x ARCHITECTURE.md; ! grep -q 'vid-ecosystem' ARCHITECTURE.md || fail 'the scene is wrong: the block is still there'
pt_check; pt_has 'pin ROW-021 — no consumes: line'; [ "$PT_RC" -ne 0 ] || fail 'check passed with a pin row and no vid-ecosystem block'
# the skill says so, where skills/ is there
S=$CHECKS/../skills/vid-plan/SKILL.md
if [ -f "$S" ]; then grep -q 'origin: plan pin <package>' "$S" || fail 'skills/vid-plan/SKILL.md does not say the planner appends the pin row'; fi
exit 0
