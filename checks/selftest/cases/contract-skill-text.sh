#!/bin/sh
# Purpose: selftest case — CONTRACTS-1's skill and template text (reads skills/ and templates/; a project's layout has neither, exit
# 77). vid-ecosystem names the copy at join (`parse contract <id> v<n> @<the pin's commit>`), the block put into interface.md by
# `parse contract <id> v<n> ARCHITECTURE.md` at propose, and join's list as the read's eco-seam lines; vid-incorporate names the copy
# landing with the pin, `peer:`, and develop's provider row (`origin: plan provides <id> v<n>`); vid-plan and vid-replan name the
# provider row and the `provides` flag; vid-run names the read's line `eco-provides <id> v<n> [<why>]`; templates/INVENTORY.md names
# the seam row's `peer:`; templates/ARCHITECTURE.md holds the block's form (interface:, operation, message, example) and no
# vid-contract fence line, so no project carries a block it did not write; templates/PLAN.md holds the provider row's form. Env: CHECKS.
# selftest-reads: the files skills/vid-ecosystem/SKILL.md, skills/vid-incorporate/SKILL.md, skills/vid-plan/SKILL.md, skills/vid-replan/SKILL.md, skills/vid-run/SKILL.md, templates/ARCHITECTURE.md, templates/INVENTORY.md, templates/PLAN.md — the skill texts and templates it reads by name
set -eu
R=$CHECKS/..; S=$R/skills
[ -d "$S/vid-ecosystem" ] && [ -d "$R/templates" ] || { echo 'contract-skill-text: no skills/ or templates/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "contract-skill-text: $*" >&2; exit 1; }
has() { grep -qF -- "$2" "$1" || fail "$(basename "$(dirname "$1")")/$(basename "$1") does not say: $2"; }
SE=$S/vid-ecosystem/SKILL.md; SI=$S/vid-incorporate/SKILL.md; SP=$S/vid-plan/SKILL.md; SR=$S/vid-replan/SKILL.md; SN=$S/vid-run/SKILL.md
has "$SE" 'parse contract <id> v<n> @<the pin'"'"'s commit>'
has "$SE" 'parse contract <id> v<n> ARCHITECTURE.md'
has "$SE" 'the read'"'"'s `eco-seam` lines'
has "$SE" '```vid-contract'
has "$SI" 'parse contract <id> v<n> @<the pin'"'"'s commit>'
has "$SI" 'peer:'
has "$SI" 'origin: plan provides <id> v<n>'
has "$SP" 'origin: plan provides <id> v<n>'
has "$SP" '`provides <id> v<n>`'
has "$SR" 'origin: plan provides <id> v<n>'
has "$SR" '`provides <id> v<n>`'
has "$SN" 'eco-provides <id> v<n> [<why>]'
TI=$R/templates/INVENTORY.md; TA=$R/templates/ARCHITECTURE.md; TP=$R/templates/PLAN.md
has "$TI" '[| peer: <member>|outside]'
has "$TI" 'peer:'
for l in 'interface: <id> v<n>' 'operation <name>' 'message <name>' 'example EX-<n> | <name>'; do has "$TA" "$l"; done
! grep -q '```vid-contract' "$TA" || fail 'templates/ARCHITECTURE.md holds a vid-contract fence line'
has "$TP" 'origin: plan provides <id> v<n>'
exit 0
