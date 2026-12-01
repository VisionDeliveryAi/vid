#!/bin/sh
# Purpose: selftest case — EC-3.7 (ECOSYSTEM): replan.sh takes the hub read's standing lines as trigger kinds, a subject of two
# words passed as one argument. On the toy in GitHub manual (fixtures/form.sh), .vid/round/eco holding `eco-due I-07 v1 <date>` as
# round.sh read leaves it: next.sh triggers raises `eco-due` of `I-07 v1`, and `replan.sh scope eco-due "I-07 v1"` takes it in;
# with the line gone from .vid/round/eco, the same scope is refused, `no trigger is raised now of eco-due I-07 v1`. Made-up data
# only. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "eco-replan-kinds: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
mkdir -p .vid/round; printf 'eco-due I-07 v1 2026-12-10\n' > .vid/round/eco
sh "$CHECKS/next.sh" triggers > "$T/L" 2> "$T/out" || fail 'next.sh triggers failed'
grep -q "^trigger${TB}critical${TB}eco-due${TB}I-07 v1${TB}" "$T/L" || { cp "$T/L" "$T/out"; fail 'the scene is wrong: next.sh does not raise eco-due of I-07 v1'; }
sh "$CHECKS/replan.sh" scope eco-due 'I-07 v1' > "$T/sc" 2> "$T/out" || fail 'replan.sh scope eco-due "I-07 v1" was refused while next.sh raises it'
grep -q "^trigger${TB}critical${TB}eco-due${TB}I-07 v1${TB}" "$T/sc" || { cp "$T/sc" "$T/out"; fail 'the scope does not take in eco-due of I-07 v1'; }
: > .vid/round/eco
RC=0; sh "$CHECKS/replan.sh" scope eco-due 'I-07 v1' > "$T/sc" 2> "$T/out" || RC=$?
[ "$RC" != 0 ] || fail 'replan.sh scope eco-due "I-07 v1" passed with nothing raised'
grep -qF 'no trigger is raised now of eco-due I-07 v1' "$T/out" || fail 'the refusal does not say no trigger is raised now of eco-due I-07 v1'
exit 0
