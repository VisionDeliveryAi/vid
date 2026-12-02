#!/bin/sh
# Purpose: selftest case — ViD's technical decision for a readiness gap (FP-P3 R7.4), `decisions.sh add <step> [--replaces <D-m>]
# "<what>" "<why>" <ids>`. On the dev-side record's toy (fixtures/dp-record.sh) with a hostility row HOS-001 added: an add naming
# ROW-001 and HOS-001 appends `- **D-002** <what> (ROW-001, HOS-001) | why: <why> | enforced: readiness S01 | applies-to: ROW-001 |
# origin: vid`, numbered by `next`, the hostility id named in the text and left out of the label, in one commit of DECISIONS.md
# alone, and prints `decision D-002`; the spec repository is exported at once. An add naming HOS-001 alone takes the step's modules
# as its label (app/login, app/notes: app/gone is no module of the architecture). An add with `--replaces D-002` marks D-002
# `replaced-by: D-004` in the same one commit. An id no row of the inventory, or an unknown D-m, is refused and writes nothing: no
# commit, no change, no number reserved. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/dp-record.sh"
fail() { echo "decisions-add: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cp "$CHECKS/incorporate.sh" checks/
printf 'hostility | HOS-001 | sign in with a stolen cookie; expect refusal | protects: ROW-001 | disable: drop the cookie check\n' > "$T/hos"
awk -v H="$T/hos" '/^```$/ && !d { while ((getline l < H) > 0) print l; d = 1 } { print }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g add INVENTORY.md checks/incorporate.sh && g -c core.hooksPath=/dev/null commit -qm 'a hostility row' || fail 'the fixture commit failed'
add() { RC=0; sh checks/decisions.sh add "$@" > "$T/out" 2>&1 || RC=$?; }
# 1. refusals first: nothing written
H0=$(git rev-parse HEAD); cp DECISIONS.md "$T/d0"; cp .vid/decision-ids "$T/ids0" 2>/dev/null || : > "$T/ids0"
add S01 'pages hold 20 items' 'the list fits' ROW-001 ROW-777
[ "$RC" = 1 ] || fail "an id no row of the inventory was not refused (exit $RC)"
grep -q 'ROW-777' "$T/out" || fail 'the refusal does not name ROW-777'
add S01 --replaces D-099 'pages hold 20 items' 'the list fits' ROW-001
[ "$RC" = 1 ] || fail "an unknown D-m was not refused (exit $RC)"
grep -q 'D-099' "$T/out" || fail 'the refusal does not name D-099'
[ "$(git rev-parse HEAD)" = "$H0" ] || fail 'a refused add committed'
cmp -s DECISIONS.md "$T/d0" || fail 'a refused add changed DECISIONS.md'
cmp -s .vid/decision-ids "$T/ids0" 2>/dev/null || [ ! -s .vid/decision-ids ] || fail 'a refused add reserved a number'
# 2. an add naming a row and a hostility id
add S01 'pages hold 20 items' 'the list fits on one screen' ROW-001 HOS-001
[ "$RC" = 0 ] || fail "the add exited $RC"
grep -qx 'decision D-002' "$T/out" || fail "the add did not print decision D-002"
grep -qxF -- '- **D-002** pages hold 20 items (ROW-001, HOS-001) | why: the list fits on one screen | enforced: readiness S01 | applies-to: ROW-001 | origin: vid' DECISIONS.md || fail "D-002 is not written as it should be: $(grep 'D-002' DECISIONS.md || echo none)"
[ "$(git rev-list --count "$H0..HEAD")" = 1 ] || fail 'not one commit'
[ "$(git diff --name-only "$H0" HEAD)" = DECISIONS.md ] || fail 'the commit holds more than DECISIONS.md'
git status --porcelain DECISIONS.md | grep -q . && fail 'DECISIONS.md is left uncommitted'
grep -q '^D-002	' .vid/decision-ids || fail 'D-002 was not taken through decisions.sh next'
[ "$(dpr_spec)" = "$(git show HEAD:DECISIONS.md)" ] || fail 'the spec repository was not exported at once'
# 3. no joinable id: the step's modules
add S01 'a stolen cookie is refused with 403' 'the attack row needs one answer' HOS-001
[ "$RC" = 0 ] || fail "the modules add exited $RC"
grep -qxF -- '- **D-003** a stolen cookie is refused with 403 (HOS-001) | why: the attack row needs one answer | enforced: readiness S01 | applies-to: app/login, app/notes | origin: vid' DECISIONS.md || fail "D-003 does not carry the step's modules: $(grep 'D-003' DECISIONS.md || echo none)"
# 4. --replaces: the mark in the same commit
H1=$(git rev-parse HEAD)
add S01 --replaces D-002 'pages hold 25 items' 'the wider screen' ROW-001
[ "$RC" = 0 ] || fail "the replacing add exited $RC"
grep -qx 'decision D-004' "$T/out" || fail 'the replacing add did not print decision D-004'
grep -q '^- \*\*D-002\*\* pages hold 20 items (ROW-001, HOS-001) | replaced-by: D-004 | why: ' DECISIONS.md || fail "D-002 is not marked replaced by D-004: $(grep 'D-002' DECISIONS.md)"
grep -qxF -- '- **D-004** pages hold 25 items (ROW-001) | why: the wider screen | enforced: readiness S01 | applies-to: ROW-001 | origin: vid' DECISIONS.md || fail "D-004 is not written as it should be: $(grep 'D-004' DECISIONS.md || echo none)"
[ "$(git rev-list --count "$H1..HEAD")" = 1 ] || fail 'the replacement and its mark are not one commit'
[ "$(git diff --name-only "$H1" HEAD)" = DECISIONS.md ] || fail 'the replacing commit holds more than DECISIONS.md'
git status --porcelain DECISIONS.md | grep -q . && fail 'DECISIONS.md is left uncommitted after the replacement'
exit 0
