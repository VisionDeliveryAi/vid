#!/bin/sh
# Purpose: selftest case — one number for the tests and one for the requirements (INIT-TRY-FIXES T1, T2). In a product with an outside service, a difference, an exception, a requirement put off until later
# (its test, and an attack on it) and a standing rule, the test list says as many tests as `stages.sh counts` gives in `tests=` over its stages, and as the overview says; the service and the put-off tests stand in
# a sentence each, and only where there are any; `rows=` is what `scope` gives, as before. The page of the stages has the same numbers. A planned step that proves a difference and a service counts its tests alone,
# and still stands in the stage of the difference. An `order` line without `tests=` shows its `rows=`. The page counts the requirements of `counts`, not the standing rule, which stands in its feature. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-one-number: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"; S=$CHECKS/pages.sh; ov_toy "$T/toy"
sum() { awk -v k="$1=" '/^stage / { for (i = 1; i <= NF; i++) if (index($i, k) == 1) n += substr($i, length(k) + 1) } END { print n + 0 }' "$T/c"; }
counts() { sh "$CHECKS/stages.sh" counts > "$T/c" 2> "$T/err" || fail 'counts'; }
list() { sh "$S" tests > "$T/out" 2>&1 || fail 'the test list'; sed -n 's/^This list has \([0-9]*\) tests\..*/\1/p' .vid/pages/TESTS.md; }
# without a service and with nothing put off: no sentence on them
cp INVENTORY.md "$T/inv"; grep -v '^ROW-005' "$T/inv" > INVENTORY.md; list > "$T/n"; ! grep -q 'outside service\|put off' .vid/pages/TESTS.md || fail 'a sentence on what is not there'; cp "$T/inv" INVENTORY.md
# the product of this case
awk '/^```$/ && !d { d = 1; print "exception | EXC-001 | the footer | RULE-001 | it writes nothing"; print "seam | SEAM-001 | the mail provider | a letter | chosen: D-001 | credentials: not-yet | probe: owed | evidence: owed | quirks: none yet"
  print "hostility | HOS-003 | read the group as a stranger | protects: REQ-005 | disable: drop the group check | tests/invariants/test_hos1.py" } { print }' "$T/inv" > INVENTORY.md
for f in PRD.md PRD-HISTORY-2026-03-10.md; do awk '{ print } /^REQ-004 / { print "INV-001 | invariant | T0 | no note is ever shown to a stranger | fail-if: one is | plain: Strangers see nothing. | serves: sharing | phase: pilot | feature: FEAT-03" }' $f > "$T/n"; cp "$T/n" $f; done
printf 'run: active\n\n## The plan\n\n```vid-plan\nstage 1 | the basics\n  step S01 | name: the frame | modules: app/pages | builds-on: - | rows: ROW-001 HOS-002 RULE-001 DIF-001 SEAM-001\nstage 2 | sharing\n  step S02 | name: sharing | modules: app/share | builds-on: S01 | rows: ROW-003 ROW-004\n  step S03 | name: letters | modules: app/share | builds-on: S02 | rows: DIF-001 SEAM-001\n```\n' > .vid/RUN-STATE.md
sed '/^split:/a\
row: DIF-001 -> STAGE-2' STAGES.md > "$T/n"; cp "$T/n" STAGES.md; g add -A; g commit -qm 'the product'
counts; t=$(sum tests); r=$(sum rows); n=$(list)
[ "$t" = 8 ] || fail "tests= adds up to $t, not to the 5 rows, 1 rule and 2 attacks that are not put off"
[ "$r" = "$(sh "$CHECKS/stages.sh" scope --upto 2 | grep -c .)" ] && [ "$r" = 10 ] || fail "rows= is $r, no longer what scope gives"
[ "$n" = "$t" ] || fail "the test list has $n tests, counts $t"; M=.vid/pages/TESTS.md
grep -qxF 'It also names 1 outside service whose answers ViD checks. 2 more tests are put off until later, with their requirements.' $M || fail 'the service and the put-off tests are not said'
[ "$(grep -c '^::: fold Outside services — 1$' $M)$(grep -c '^::: fold Put off until later — 2$' $M)" = 11 ] || fail 'the service and the put-off tests have no place of their own'
for i in row-005 hos-003 seam-001 row-001; do [ "$(grep -cxF "{at: $i}" $M)" = 1 ] || fail "$i does not stand once in the list"; done
ov page; ov_flat || fail 'the data'; [ "$(ov_get parts.0.tests.total)" = "$t" ] || fail "the page has $(ov_get parts.0.tests.total) tests, not $t"
[ "$(ov_get parts.0.tests.ROW) $(ov_get parts.0.tests.RULE) $(ov_get parts.0.tests.HOS)$(ov_get parts.0.tests.DIF)$(ov_get parts.0.tests.EXC)" = '5 1 2' ] || fail 'the kinds are not the tests'
i=0; while read -r l; do [ "tests=$(ov_get parts.0.stages.$i.tests)" = "$(printf '%s\n' "$l" | grep -o 'tests=[0-9]*')" ] || fail "stage $((i + 1)): not the tests of counts"; i=$((i + 1)); done <<X
$(grep '^stage ' "$T/c")
X
sh "$S" stages > "$T/out" 2>&1 || fail 'the page of the stages'; grep -q "^| | All stages | $(sum requirements) | $t |$" .vid/pages/STAGES.md || fail 'the page of the stages has another sum'
# the steps: tests alone, and the stage by every id
[ "$(ov_get parts.0.steps.list.0.tests) $(ov_get parts.0.steps.list.1.tests) $(ov_get parts.0.steps.list.2.tests)" = '3 2 0' ] || fail 'a step counts what is no test'
[ "$(ov_get parts.0.steps.list.2.stage)" = 2 ] || fail 'a step with no test has lost its stage'
# an order written before
[ "$(ov_get parts.0.others.0.stages.1.tests)" = 7 ] || fail 'an order without tests= does not show its rows='
sed 's/^stage: stage 2 requirements=4 rows=7 journeys=1 |/stage: stage 2 requirements=4 rows=7 journeys=1 tests=6 |/' OVERVIEW.md > "$T/n"; cp "$T/n" OVERVIEW.md; ov check; ! grep -q 'stage: is' "$T/out" || fail 'a line of counts is refused'; ov page; ov_flat; [ "$(ov_get parts.0.others.0.stages.1.tests)" = 6 ] || fail 'an order does not show tests='
# the requirements
[ "$(ov_get parts.0.first.requirements)" = 4 ] || fail "version 1 has $(ov_get parts.0.first.requirements) requirements, not 4"
[ "$(sum requirements)" = 5 ] || fail 'the toy'; [ -z "$JS" ] || { ov_draw summary; grep -q '5</b> requirements\|5 requirements' "$T/html" || { tr '<' '\n' < "$T/html" | grep -i requirement >&2; fail 'the page counts something else than the requirements of counts'; }
  ov_draw features/1; grep -q 'Strangers see nothing' "$T/html" || fail 'the standing rule is on no page'; }
exit 0
