#!/bin/sh
# Purpose: selftest case — a member seam's value is a legal exit to the scripts (CONTRACTS-2 A.5). On the made-up hub
# (fixtures/eco-hub.sh), Shop in develop: SEAM-001 (`peer: orders`) set to `probe: unreachable-risk(contract I-07 v1 at <pin12>)`,
# <pin12> the first 12 hex digits of the commit Shop's pin of I-07 v1 cites; a staged client line matching its tokens passes
# checks/seams.sh (exit 0), the hub read raises no eco-seam line for SEAM-001, and the fake gh's call and write logs are unchanged.
# The control: the same row as `probe: owed` has the same line refused, exit 1, "Probe first". Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "stand-in-member-seam: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode develop || fail 'the scene is wrong: develop could not be set'
sh "$CHECKS/ecosystem.sh" baseline > /dev/null 2>&1 || fail 'the baseline was refused'
G0=$(cat "$FAKEGH/log" 2>/dev/null | wc -l); W0=$(cat "$FAKEGH/writes" 2>/dev/null | wc -l)
P12=$(sed -n 's#^consumes: I-07 v1 >= .* via SEAM-001 — https://github.com/[^ ]*/blob/\([0-9a-f]\{12\}\)[0-9a-f]\{28\}/.*#\1#p' ARCHITECTURE.md | head -n 1)
[ -n "$P12" ] || fail 'the scene is wrong: no pin of I-07 v1 via SEAM-001'
seam() { sed "s/^\(seam | SEAM-001 | .*\) | probe: [^|]* |/\1 | probe: $1 |/" INVENTORY.md > "$T/x" && cp "$T/x" INVENTORY.md
  grep -qF "| probe: $1 |" INVENTORY.md && grep -q '^seam | SEAM-001 .* | peer: orders$' INVENTORY.md || fail "the scene is wrong: SEAM-001 is not a member seam with probe: $1"; }
client() { mkdir -p app; printf 'import orders-client\nplace(buyer, items)\n' > app/checkout.src; git add app/checkout.src; }
# the value: the client line passes, no eco-seam line, nothing sent
seam "unreachable-risk(contract I-07 v1 at $P12)"; client
rc=0; sh "$CHECKS/seams.sh" > "$T/out" 2> "$T/err" || rc=$?
[ "$rc" = 0 ] || fail "seams.sh refused the client line of a member seam with the contract value (exit $rc)"
sh "$CHECKS/ecosystem.sh" read > "$T/out" 2> "$T/err" || fail 'the read failed'
! grep -q '^eco-seam SEAM-001 ' "$T/out" || fail 'the contract value raises an eco-seam line for SEAM-001'
[ "$(cat "$FAKEGH/log" 2>/dev/null | wc -l)" = "$G0" ] || fail 'a develop read made a gh call'
[ "$(cat "$FAKEGH/writes" 2>/dev/null | wc -l)" = "$W0" ] || fail 'a read wrote through the fake gh'
# the control: the same row owed, the same line refused
seam owed; client
rc=0; sh "$CHECKS/seams.sh" > "$T/out" 2> "$T/err" || rc=$?
[ "$rc" = 1 ] && grep -q 'Probe first' "$T/err" || fail "seams.sh did not refuse the client line of the owed seam with Probe first (exit $rc)"
exit 0
