#!/bin/sh
# Purpose: selftest case — an amendment through the door keeps ARCHITECTURE.md and the inventory's seam rows true. A text check:
# vid-fix's ticket-mode door, its step 2, names ARCHITECTURE.md and the inventory's seam rows among what the draft amends when the
# change amends an item or adds or replaces a decision; the whole-set review's `receives:` gives delta mode ARCHITECTURE.md and the
# seam rows once both ARCHITECTURE.md and INVENTORY.md exist at HEAD, and mode whole's inputs stay as they were; the pass states a
# staleness lens for delta mode, a stale line a blocking finding targeting the changed item or answer, its evidence the line.
# Skips where skills/ is absent. Env: CHECKS.
# selftest-reads: the files skills/vid-fix/SKILL.md, skills/vid-create-prd/passes/whole-set-review.md — the skill texts it reads by name
set -eu
VF=$CHECKS/../skills/vid-fix/SKILL.md; WS=$CHECKS/../skills/vid-create-prd/passes/whole-set-review.md
[ -f "$VF" ] && [ -f "$WS" ] || { echo 'needs skills/vid-fix/ and skills/vid-create-prd/'; exit 77; }
fail() { echo "door-keeps-architecture: $*" >&2; exit 1; }
# the door's step 2, from its number to step 3
S2=$(awk '/^\*\*Ticket mode/ { on = 1 } on && /^2\. \*\*The change/ { p = 1 } p && /^3\. / { exit } p' "$VF" | tr '\n' ' ')
[ -n "$S2" ] || fail 'no step 2 in the ticket-mode door'
printf '%s' "$S2" | grep -qF 'ARCHITECTURE.md' || fail "the door's step 2 does not name ARCHITECTURE.md"
printf '%s' "$S2" | grep -qiF 'seam rows' || fail "the door's step 2 does not name the inventory's seam rows"
printf '%s' "$S2" | grep -qF 'amends an item or adds or replaces a decision' || fail "the door's step 2 does not say when they are amended"
# receives: delta mode names both, once both files exist; mode whole as it was
R=$(grep '^receives:' "$WS")
[ "$(printf '%s\n' "$R" | grep -c .)" = 1 ] || fail 'not one receives: line'
WH=$(printf '%s' "$R" | sed 's/.*mode whole — //; s/; mode delta — .*//')
[ "$WH" = 'the entire effective set with seed, sources, ledger, contract (at consolidation, 7b: the consolidated file plus the arm ledger `.vid/consolidation-arms-<date>.md`)' ] || fail "mode whole's inputs changed: $WH"
DL=$(printf '%s' "$R" | sed 's/.*; mode delta — //')
printf '%s' "$DL" | grep -qF 'ARCHITECTURE.md' || fail "delta mode's receives: does not name ARCHITECTURE.md"
printf '%s' "$DL" | grep -qiF 'seam rows' || fail "delta mode's receives: does not name the inventory's seam rows"
printf '%s' "$DL" | grep -qF 'INVENTORY.md exist at HEAD' || fail "delta mode's receives: does not say they come only once ARCHITECTURE.md and INVENTORY.md exist at HEAD"
# the staleness lens: stated, its severity and its target
L=$(awk '/\*\*Staleness/ { on = 1 } on { print } on && /^$/ { exit }' "$WS" | tr '\n' ' ')
[ -n "$L" ] || fail 'no staleness lens in the pass'
printf '%s' "$L" | grep -qF '`blocking`' || fail 'the staleness lens does not make a stale line blocking'
printf '%s' "$L" | grep -qF 'its target the changed item or answer' || fail "the staleness lens does not name its target"
printf '%s' "$L" | grep -qF 'its evidence the line' || fail "the staleness lens does not name its evidence"
printf '%s' "$L" | grep -qF 'delta mode' || fail 'the staleness lens is not tied to delta mode'
exit 0
