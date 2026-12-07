#!/bin/sh
# Purpose: selftest case — EC-2.4, EC-2.3 (ECOSYSTEM): `eco-seam <id> <why>`, the checks across files at the read, offline, from
# the local files. On the made-up hub (fixtures/eco-hub.sh), Shop in develop: none with its block, seam rows and outside: lines
# agreeing. A `via` naming no seam row of INVENTORY.md; a pin moved to I-07 v2 while SEAM-001's purpose still names I-07 v1; a
# seam row of an outside pin whose purpose does not name outside/billing; an outside: line needing a version no consumes: line
# pins (keyed by its stage): each one eco-seam line. The door's amendment (the purpose naming I-07 v2, the outside: line moved
# with it, the probe back to owed) leaves the row unpaid and raises none; vid-incorporate says so (plugin layout).
# Env: CHECKS.
# selftest-reads: the files skills/vid-incorporate/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-seam: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
eco_world || fail 'the scene is wrong: the made-up hub could not be made'
eco_mode develop || fail 'the scene is wrong: develop could not be set'
E=$CHECKS/ecosystem.sh
rd() { sh "$E" read > "$T/out" 2> "$T/err" || { cat "$T/err" >> "$T/out"; fail "the read failed: $(head -n 1 "$T/err")"; }; }
seams() { grep '^eco-seam ' "$T/out" > "$T/s" || :; }
cp ARCHITECTURE.md "$T/a0"; cp INVENTORY.md "$T/n0"; cp STAGES.md "$T/st0"
back() { cp "$T/a0" ARCHITECTURE.md; cp "$T/n0" INVENTORY.md; cp "$T/st0" STAGES.md; }
sed_to() { sed "$2" "$1" > "$T/x" && cp "$T/x" "$1"; cmp -s "$1" "$3" && fail "the scene is wrong: $1 did not change"; :; }

sh "$E" baseline > /dev/null 2>&1 || fail 'the baseline was refused'
rd; seams; [ ! -s "$T/s" ] || { cp "$T/s" "$T/out"; fail 'eco-seam with the block, the seam rows and the outside: lines agreeing'; }

# a via naming no seam row
sed_to ARCHITECTURE.md 's/ via SEAM-001 — / via SEAM-001 SEAM-009 — /' "$T/a0"
rd; seams; [ "$(grep -c . "$T/s")" = 1 ] && grep -q '^eco-seam SEAM-009 .' "$T/s" || fail 'a via naming no seam row is not one eco-seam SEAM-009 line'
back

# the pin moved to v2, the row and the outside: line left on v1
sed_to ARCHITECTURE.md 's/^consumes: I-07 v1 >= /consumes: I-07 v2 >= /' "$T/a0"
rd; seams; grep -q '^eco-seam SEAM-001 .*I-07 v2' "$T/s" || fail 'SEAM-001 not naming the moved pin'"'"'s I-07 v2 raises no eco-seam line'
grep -q '^eco-seam STAGE-1 .*I-07 v1' "$T/s" || fail 'an outside: line on I-07 v1, which no consumes: line pins now, raises no eco-seam line'
[ "$(grep -c . "$T/s")" = 2 ] || fail 'the moved pin raises other eco-seam lines than its row'"'"'s and its outside: line'"'"'s'

# the door's amendment: the purpose names v2, the outside: line moves with it, the probe back to owed — no line
sed_to INVENTORY.md 's/^seam | SEAM-001 | the order service | places and reads orders through I-07 v1 | \(.*\) | probe: [^|]* |/seam | SEAM-001 | the order service | places and reads orders through I-07 v2 | \1 | probe: owed |/' "$T/n0"
sed_to STAGES.md 's/^outside: STAGE-1 needs I-07 v1 published/outside: STAGE-1 needs I-07 v2 published/' "$T/st0"
rd; seams; [ ! -s "$T/s" ] || { cp "$T/s" "$T/out"; fail 'the door'"'"'s amendment still raises eco-seam'; }
grep -q '^seam | SEAM-001 | .* | probe: owed |' INVENTORY.md || fail 'the scene is wrong: the amended row is not unpaid'
back

# an outside pin's row not naming outside/billing
sed_to INVENTORY.md 's/issues receipts through outside\/billing/issues receipts/' "$T/n0"
rd; seams; [ "$(grep -c . "$T/s")" = 1 ] && grep -q '^eco-seam SEAM-002 .*outside/billing' "$T/s" || fail 'SEAM-002 not naming outside/billing is not one eco-seam line'
back

# an outside: line on a version no consumes: line pins
sed_to STAGES.md 's/^outside: STAGE-2 needs gate orders\/G-1 met — /outside: STAGE-2 needs I-07 v3 published — /' "$T/st0"
rd; seams; [ "$(grep -c . "$T/s")" = 1 ] && grep -q '^eco-seam STAGE-2 .*I-07 v3' "$T/s" || fail 'an outside: line on I-07 v3, which no consumes: line pins, is not one eco-seam line'
back
rd; seams; [ ! -s "$T/s" ] || fail 'eco-seam stands with the files put back'

# vid-incorporate's door leaves a moved pin's rows unpaid
S=$CHECKS/../skills/vid-incorporate/SKILL.md
if [ -f "$S" ]; then grep -q 'unreachable-risk(credentials not-yet)' "$S" && grep -q '`probe:` back to `owed`' "$S" || fail 'vid-incorporate does not send a moved pin'"'"'s seam rows back to unpaid'; fi
exit 0
