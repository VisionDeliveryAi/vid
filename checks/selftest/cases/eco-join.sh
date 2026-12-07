#!/bin/sh
# Purpose: selftest case — EC-9.2 (ECOSYSTEM): `join`, in a system's own session, what of it is scriptable. On the made-up hub
# (fixtures/eco-hub.sh), Desk, a ViD project in develop with no INVENTORY.md and no STAGES.md, joins: its block lands as an
# architecture change through the door (the block's law commit of ARCHITECTURE.md, then DECISIONS.md's line), and parses clean;
# `ecosystem.sh baseline` records the hub's main it read (the clone's) as `baseline <main>` in .vid/hub/log; the systems/desk/
# folder is proposed by the hand form, develop's (`ecosystem.sh index` into a candidate folder, `ecosystem.sh lay` into a folder
# a person opens the pull request from): the laid index is `index`'s, names desk at the block's commit and parses clean, and no gh
# call is made. Where skills/ is beside checks/, the vid-ecosystem skill's join says the block goes through the mode's door as an
# architecture change, runs `ecosystem.sh baseline` and `ecosystem.sh index`, proposes the systems/<name>/ folder, and lists the
# relevant interface files, seams with no `via`, and a missing STAGES.md or INVENTORY.md. The real baseline and lay run.
# Env: CHECKS.
# selftest-reads: the files skills/vid-ecosystem/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-join: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
E=$CHECKS/ecosystem.sh
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\necho "$*" >> "%s"\nexec "%s" "$@"\n' "$T/calls" "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"
TB=$(printf '\t')

# Desk: a ViD project in develop, no INVENTORY.md, no STAGES.md
mkdir -p "$T/desk" && cd "$T/desk" && git init -q || fail 'the scene is wrong: no Desk'
printf '# Desk — PRD\n\n```vid-prd\nREQ-201 | functional | T1 | an agent sees the order behind a ticket | fail-if: a ticket shows another order | serves: help | phase: pilot | feature: FEAT-01\n```\n' > PRD.md
printf '# Desk — ARCHITECTURE\n\n| Module | Responsibility | Owned tables/data | Public surface | Dependents |\n|---|---|---|---|---|\n| desk | the help desk | none | the pages | none |\n' > ARCHITECTURE.md
printf '# Desk — DECISIONS\n\n- **D-001** the desk reads orders, never writes them | why: the owner | enforced: convention\n' > DECISIONS.md
printf '.vid/\n' > .gitignore; eco_g add -A && eco_g commit -qm 'Desk: the spec' || fail 'the scene is wrong: no commit'
eco_mode develop "$T/desk-clone" || fail 'the scene is wrong: develop could not be set'
CM=$(git -C "$T/desk-clone" rev-parse refs/heads/main)

# the block through the door: ARCHITECTURE.md's law commit, then DECISIONS.md's line
printf '\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: desk\nconsumes: I-07 v1 >= orders-client 1.2.0 via SEAM-001 — %s\n```\n' "$(eco_link interfaces/I-07/interface.md "$ECO_C1")" >> ARCHITECTURE.md
eco_g add ARCHITECTURE.md && eco_g commit -qm 'Desk joins the acme ecosystem: the block' || fail 'the block did not commit'; B=$(git rev-parse HEAD)
printf -- '- **D-002** Desk reads orders through I-07 v1 of the hub (SEAM-001, its row owed) | why: the owner'"'"'s join | enforced: convention\n' >> DECISIONS.md
eco_g add DECISIONS.md && eco_g commit -qm 'Desk joins: the decision' || fail 'the decision did not commit'
sh "$E" parse block > "$T/out" 2>&1 && ! grep -q '^unread ' "$T/out" && grep -q "^system${TB}desk\$" "$T/out" || fail 'the landed block does not parse clean'

# the baseline: the clone's main, recorded
RC=0; sh "$E" baseline > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "baseline failed ($RC)"
grep -q "^[0-9TZ:-]*${TB}baseline${TB}$CM\$" .vid/hub/log || fail "the baseline is not the clone's main: $(cat .vid/hub/log 2>/dev/null)"

# the folder proposed, by the hand form: index into a candidate, laid out, nothing sent
mkdir -p "$T/cand/systems/desk"; sh "$E" index > "$T/cand/systems/desk/index.md" 2> "$T/out" || fail 'index failed'
RC=0; sh "$E" lay "$T/cand" "$T/laid" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "lay failed ($RC)"
cmp -s "$T/cand/systems/desk/index.md" "$T/laid/systems/desk/index.md" || fail 'the laid folder does not hold the index as generated'
sed -n 1p "$T/laid/systems/desk/index.md" | grep -qxF "<!-- vid: generated from desk at $B; do not edit -->" || fail "the index does not name desk at the block's commit"
sh "$E" parse systems/desk/index.md "$T/laid/systems/desk/index.md" > "$T/out" 2>&1 && ! grep -q '^unread ' "$T/out" || fail 'the proposed index does not parse clean'
[ ! -s "$T/calls" ] || fail "develop's join called gh: $(cat "$T/calls")"

S=$CHECKS/../skills; [ -d "$S/vid-help" ] || { echo 'eco-join: ok (no skills/ beside checks/: the skill not read)'; exit 0; }
K=$S/vid-ecosystem/SKILL.md; [ -f "$K" ] || fail 'there is no skills/vid-ecosystem/SKILL.md'
awk '/^## / { on = ($0 ~ /join/) } on' "$K" | tr '\n' ' ' | tr -s ' ' > "$T/j"
for s in 'door' 'architecture change' 'ecosystem.sh baseline' 'ecosystem.sh index' 'systems/<name>/' 'interface files' 'no `via`' 'STAGES.md' 'INVENTORY.md' 'member'; do
  grep -qiF -- "$s" "$T/j" || fail "join's section does not say: $s"; done
echo 'eco-join: ok'
