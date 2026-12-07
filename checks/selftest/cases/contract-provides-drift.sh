#!/bin/sh
# Purpose: selftest case — CONTRACTS-1 E.5, the provider's eco-provides reasons. On the made-up hub (fixtures/eco-hub.sh), Orders
# in develop reading its clone, providing I-07 v1 with its vid-contract block equal to the hub's copy under v1: none on the scene.
# Its block edited, `eco-provides I-07 v1 its contract block differs from the hub's copy at <main12>`; its provides: line removed
# while the hub serves v1 for it, `eco-provides I-07 v1 the hub serves it for orders; no provides: line names it`; its block
# removed, `eco-provides I-07 v1 no vid-contract block in ARCHITECTURE.md`; a committed change to REQ-102 keeps today's bare line,
# `eco-provides I-07 v1`, alone. On the planner's toy in GitHub manual, .vid/round/eco holding those four lines: `next.sh
# triggers` shows today's words for the bare one and each new reason's why. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "contract-provides-drift: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
cd "$T/orders"; eco_mode develop || fail 'the scene is wrong: develop could not be set in Orders'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; grep '^eco-provides' "$T/out" > "$T/p" || :; }
only() { rd; [ "$(grep -c . "$T/p")" = 1 ] && grep -qxF -- "$2" "$T/p" || { cp "$T/p" "$T/out"; fail "$1: not the one line $2"; }; cat "$T/p" >> "$T/all"; }
sh "$E" baseline > /dev/null 2>&1 || fail 'the baseline was refused'
M12=$(git -C "$T/hub-clone" rev-parse refs/heads/main | cut -c1-12)
cp ARCHITECTURE.md "$T/a0"; : > "$T/all"
rd; [ ! -s "$T/p" ] || { cp "$T/p" "$T/out"; fail 'an eco-provides line on the scene'; }
sed 's/^  in: buyer B-1, one item SKU-9; out: order number N-1$/  in: buyer B-1, one item SKU-9; out: order number N-7/' "$T/a0" > ARCHITECTURE.md
grep -q 'N-7' ARCHITECTURE.md || fail 'the scene is wrong: the block did not change'
only 'the block edited' "eco-provides I-07 v1 its contract block differs from the hub's copy at $M12"
sed '/^provides: I-07 v1 /d' "$T/a0" > ARCHITECTURE.md
only 'the provides: line removed' 'eco-provides I-07 v1 the hub serves it for orders; no provides: line names it'
sed '/^```vid-contract/,$d' "$T/a0" > ARCHITECTURE.md
only 'the block removed' 'eco-provides I-07 v1 no vid-contract block in ARCHITECTURE.md'
cp "$T/a0" ARCHITECTURE.md
sed 's/^REQ-102 | functional | T1 | another system reads an order'"'"'s state through I-07 |/REQ-102 | functional | T1 | another system reads an order'"'"'s state and its history through I-07 |/' PRD.md > "$T/x"; cp "$T/x" PRD.md
eco_g commit -qam 'Orders: REQ-102 reads the history too' || fail 'the scene is wrong: the change could not be committed'
only 'REQ-102 changed and committed' 'eco-provides I-07 v1'
# next.sh triggers: today's words for the bare line, each new reason's why
. "$CHECKS/selftest/fixtures/planner-toy.sh"
TB=$(printf '\t')
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore; eco_g add -A; eco_g commit -qm 'the spec'
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
mkdir -p .vid/round .vid/tw/out; git rev-parse HEAD > .vid/tw/applied; : > .vid/round/read
cp "$T/all" .vid/round/eco
sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'next.sh triggers failed'
for w in "its contract block differs from the hub's copy at $M12" 'the hub serves it for orders; no provides: line names it' 'no vid-contract block in ARCHITECTURE.md' 'a REQ row it names differs from its defined-at commit'; do
  grep -qF "${TB}eco-provides${TB}I-07 v1${TB}$w" "$T/out" || fail "next.sh triggers does not show eco-provides I-07 v1 with: $w"; done
exit 0
