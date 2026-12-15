#!/bin/sh
# Purpose: selftest case — the spec model's equivalence court (call-cost design §10.3, part 5): every part lib.sh's model keeps is
# byte-equal, exit code too, to the part worked out fresh (VIDM_OFF), over scenarios that change each input in turn, and each change
# works the parts that read it out again (VID_COUNT_D names them) where a part kept from before would be stale. On the planner's toy
# (fixtures/planner-toy.sh), committed: the effective PRD (model prd, of the working tree and of HEAD), the stage table (model stages)
# and stages.sh's scope, scope --each, stage-of and counts read from it, planner.sh check and rows (the inventory rows and the pass, its
# flags), and every step's readiness fingerprint (model inputs), which is first matched, step by step, with writer.sh inputs <step>
# --hash run alone. The inputs changed: PRD.md, STAGES.md, INVENTORY.md (committed), PLAN.md, ARCHITECTURE.md, RUN-STATE's plan block,
# .vid/tw/settings, .vid/budget, .vid/plan/setup, a step-start event, a recorded plan change, a staged copy of PRD.md, and the
# working tree's INVENTORY.md against HEAD's (P1). Env: CHECKS.
# selftest-reads: the files checks/lib.sh, checks/stages.sh, checks/planner.sh, checks/writer.sh, checks/selftest/fixtures/prd-094-good.md — the scripts whose parts it compares, and the PRD it checks was edited
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
unset VIDM_DIR VIDM_OFF VID_COUNT_D 2>/dev/null || :
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "spec-model-court: $*" >&2; exit 1; }
cm() { git -c user.email=vid@selftest -c user.name=vid add -A && git -c user.email=vid@selftest -c user.name=vid commit -qm "$1"; }
pt_toy "$T/toy"; git init -q; printf '.vid/\n' > .gitignore; cm 'the spec'
pt_record
# part <name> <command…>: the part worked out fresh, then kept twice (the first works it out and keeps it, the second reads it); the
# three byte-equal, exit codes too; the warm reading counts nothing. Its count of the first kept reading in $T/c.<name>
part() { _n=$1; shift; _r=0; VIDM_OFF=1 "$@" > "$T/f" 2>&1 || _r=$?; echo "rc $_r" >> "$T/f"
  : > "$T/c.$_n"; _r=0; VID_COUNT_D=$T/c.$_n "$@" > "$T/k1" 2>&1 || _r=$?; echo "rc $_r" >> "$T/k1"
  : > "$T/cw"; _r=0; VID_COUNT_D=$T/cw "$@" > "$T/k2" 2>&1 || _r=$?; echo "rc $_r" >> "$T/k2"
  cmp -s "$T/f" "$T/k1" || { diff "$T/f" "$T/k1" | head -n 10 >&2; fail "$SC: $_n worked out and kept differs from fresh"; }
  cmp -s "$T/f" "$T/k2" || { diff "$T/f" "$T/k2" | head -n 10 >&2; fail "$SC: $_n read from the keep differs from fresh"; }
  [ ! -s "$T/cw" ] || fail "$SC: $_n read a second time worked out $(paste -sd ';' - < "$T/cw")"; cp "$T/k2" "$T/o.$_n"; }
L=$CHECKS/lib.sh
every() { part prd sh "$L" model prd; part prdhead sh "$L" model prd HEAD; part stages sh "$L" model stages
  part scope sh "$CHECKS/stages.sh" scope --upto 2 --reqs; part each sh "$CHECKS/stages.sh" scope --each '0 1 2' --reqs
  part stageof sh "$CHECKS/stages.sh" stage-of ROW-003; part counts sh "$CHECKS/stages.sh" counts
  part check sh "$CHECKS/planner.sh" check; part rows sh "$CHECKS/planner.sh" rows; part inputs sh "$L" model inputs; }
# again <part> <model part>: the part was worked out again in this scenario (its key changed)
again() { _p=$1; shift; for _w; do grep -q "^model $_w " "$T/c.$_p" || fail "$SC: $_p was not worked out again after the change (its key kept the stale part)"; done; }
SC='the toy'; every
# model inputs is writer.sh inputs <step> --hash of every step, each run alone
sh "$L" model inputs > "$T/all"; [ "$(grep -c . "$T/all")" -ge 5 ] || fail "model inputs gave $(grep -c . "$T/all") steps, not the plan's five"
while IFS='	' read -r s h; do o=$(sh "$CHECKS/writer.sh" inputs "$s" --hash 2>/dev/null | tail -n 1); [ "$o" = "$h" ] || fail "step $s: model inputs gives '$h', writer.sh inputs --hash '$o'"; done < "$T/all"
[ "$(sh "$L" model inputs S02)" = "$(sh "$CHECKS/writer.sh" inputs S02 --hash | tail -n 1)" ] || fail 'model inputs S02 is not the step'"'"'s hash'
# each input in turn
SC='PRD.md'; sed -i.bak 's/^\(REQ-00[1-9] .*\)fail-if:/\1fail-if: (changed)/' PRD.md; rm -f PRD.md.bak; cmp -s PRD.md "$CHECKS/selftest/fixtures/prd-094-good.md" && fail 'the PRD edit changed nothing'
every; again prd prd; again stages stages; again check plan; again rows plan
SC='PRD.md committed'; cm prd; every; again prdhead prd; again inputs inputs
SC='STAGES.md'; sed -i.bak 's/^\(STAGE-2[[:space:]]*|[[:space:]]*\)[^|]*|/\1Search by synonyms |/' STAGES.md; rm -f STAGES.md.bak; every; again stages stages; again check plan
SC='INVENTORY.md, uncommitted (P1)'; echo '<!-- a note -->' >> INVENTORY.md; every; again check plan; grep -q 'changed since HEAD' "$T/o.check" || fail 'P1: the uncommitted inventory is not flagged'
SC='INVENTORY.md committed'; cm inventory; every; again check plan; again inputs inputs
SC='PLAN.md'; echo '<!-- a plan note -->' >> PLAN.md; every; again check plan
SC='ARCHITECTURE.md'; echo '<!-- an architecture note -->' >> ARCHITECTURE.md; every; again check plan
SC='the plan block'; pt_rs 's/^\(step S05 | name:\) synonym-aware search/\1 synonym search/'; every; again check plan
SC='the plan recorded'; pt_record; every; again inputs inputs
SC='.vid/tw/settings'; pt_teams 'gamma | the mail | core | 2'; every; again check plan
SC='.vid/budget'; printf 'unverified-rows=4\n' > .vid/budget; every; again check plan
SC='.vid/plan/setup'; mkdir -p .vid/plan; printf 'setup-answered key=split value="unit" words="x" at=2026-12-01T09:00:00Z\n' >> .vid/plan/setup; every; again check plan
SC='a step-start event'; echo 'step-start step=S01 at=2026-12-01T09:00:00Z' >> .vid/metrics-events; every; again check plan; again inputs inputs
SC='a staged PRD.md'; cp PRD.md "$T/p0"; printf '\n<!-- staged -->\n' >> PRD.md; git add PRD.md; cp "$T/p0" PRD.md; every; again prd prd; again stages stages; git reset -q PRD.md
SC='the end'; every
echo 'spec-model-court: ok'
