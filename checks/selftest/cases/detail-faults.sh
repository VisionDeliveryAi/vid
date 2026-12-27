#!/bin/sh
# Purpose: selftest case — a merged row is proven when each test it was before the merge is (docs/specs/SPEC-DETAIL-SPEC.md, R8), in develop. Under PRD.md's
# `detail:` `inventory.sh notes --faults` names, of each merged row, the cases that each owe a planted fault: a serious one, one of a T0 item or of an attack
# row; a known limit is none, a control is marked; the lines of one former test (`with N-<n>`) ask one. The court: an attack row whose `disable:` has no toggle for one of them, or whose `proved-red:` has no commit for a
# toggle, or one at which no test names that case, is a GAP, and the row it protects still owes it. metrics.sh: a proof names its case and its target is a test of it;
# test-state reads proven only when each case is, a weak one, a missing one or an inconclusive one keeps the row from it, whatever another case's newer proof says. The
# grader's brief: a line, a target and a patch path for each such case, at most one for a row with none. Without detail: all of it reads as before. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'set +e; rm -rf "$T" 2>/dev/null' EXIT
. "$CHECKS/selftest/fixtures/gated-run.sh"
. "$CHECKS/selftest/fixtures/plan-run.sh"
. "$CHECKS/selftest/fixtures/brief-write.sh"
. "$CHECKS/selftest/fixtures/proof.sh"
fail() { echo "detail-faults: $*" >&2; head -n 12 "$T/out" >&2 2>/dev/null; exit 1; }
# --- the list and the court
mkdir -p "$T/i/app" "$T/i/tests/invariants"; cd "$T/i"; git init -q .; printf '```vid-placement\napp/\n```\n' > CLAUDE.md; c() { git add -A; git -c user.email=vid@selftest -c user.name=vid commit -qm x; git rev-parse HEAD; }
prd() { printf '# PRD\n%s\n## Items\n\n```vid-prd\nREQ-001 | functional | T0 | links | fail-if: (1) read by another\nREQ-002 | functional | T1 | mail | fail-if: (1) lost\n```\n' "$1" > PRD.md; }
D='detail: normal
'; prd "$D"; F=tests/invariants/test_hos_001.py; sc=' | score: annoying/annoying, 2 a year | end:'
tst() { printf '# Purpose: the attacks of HOS-001\n'; for n; do printf 'def test_HOS_001_case_%s(): assert False\n' "$n"; done; }
tst 1 2 > $F; TWO=$(c); { tst 1 2; echo 'def test_HOS_001_case_1_user(): assert not permissions[3]'; echo 'def test_ROW_007_case_3(): assert False'; } > $F; OTHER=$(c); { echo 'describe("HOS-001 the link of another", () => {'; for n in 1 2 3 4; do echo "  it(\"case $n: an attack\", async () => {});"; done; } > $F; BLOCK=$(c)
{ echo 'describe("HOS-001 the link of another", () => {'; echo '  // as ROW-007 does'; echo '  const list = "#row-42 .hos-9", of = "ROW-008";'; for n in 1 2 3 4; do echo "  it(\"case $n: an attack on REQ-001\", async () => {});"; done; } > $F; SEL=$(c)
{ echo '# Purpose: HOS-001, its case 3 too'; echo 'def test_HOS_001_case_1(): pass'; echo 'def test_ROW_007():'; echo '    """ case 3 """'; } > $F; HEADC=$(c); { tst 1 2 4; echo 'def test_ROW_008_case_3(): assert False'; } > $F; PROT=$(c)
{ echo 'describe("HOS-001 the link", () => {'; for n in 1 2 4; do echo "  it(\"case $n: an attack\", async () => {});"; done; echo '});'; echo 'describe("ROW-008 opens", () => {'; echo '  it("case 3: twice", async () => {});'; } > $F; PROTB=$(c); tst 1 2 3 4 > $F; ALL=$(c)
inv() { printf '# toy\n```vid-inventory\nROW-007 | behavior | mail | user | n/a | one mail. Fails if (1) it is lost | REQ-002 | owed: spec-only — first stage | cases: [1] a stop; [2] twice; [3] control: once -> one mail\nROW-008 | behavior | link | user | n/a | it opens. Fails if (1) shut | REQ-001 | owed: spec-only — first stage\nhostility | HOS-001 | open the link of another | protects: ROW-008 | disable: %s | cases: [1] an old one; [2] a changed one; [3] one twice; [4] control: the own one -> it opens | %s\n```\n' "$1" "$2" > INVENTORY.md; git add -A; }
cat > NOTES.md <<N
N-1 | REQ-001 | an old link -> shut$sc HOS-001 [1]
N-2 | REQ-001 | a changed link -> shut$sc HOS-001 [2]
N-3 | REQ-001 | one link twice -> shut$sc HOS-001 [3], REQ-001
N-4 | REQ-001 | the own link -> opens$sc HOS-001 [4]
N-5 | REQ-002 | the machine stops -> one mail | score: serious/annoying, once | end: ROW-007 [1], REQ-002
N-6 | REQ-002 | sent twice -> one mail$sc ROW-007 [2]
N-7 | REQ-002 | sent once -> one mail$sc ROW-007 [3]
N-8 | REQ-002 | a rare thing -> nothing | score: small/small | end: none: left out, rare
N
G3='[1] no age check; [2] no signature check; [3] no used mark; [4] the own link refused'; inv "$G3" 'owed: spec-only — first stage'
fl() { sh "$CHECKS/inventory.sh" notes --faults "$@" > "$T/out" 2>&1; }
fl; printf 'HOS-001 [%s] | N-%s | protected\n' 1 1 2 2 3 3 > "$T/want"; printf 'HOS-001 [4] | N-4 | protected, control\nROW-007 [1] | N-5 | serious\nROW-007 [2] | N-6 | other\nROW-007 [3] | N-7 | other, control\n' >> "$T/want"
cmp -s "$T/want" "$T/out" || fail 'the cases that owe a fault are not these'
sed -i.b '/^ROW-007 /s/| REQ-002 |/| REQ-002, REQ-001 |/' INVENTORY.md; fl ROW-007; [ "$(grep -c '| protected' "$T/out")" = 2 ] || fail 'a row that derives from a must-never-break item too has cases that owe nothing'; mv INVENTORY.md.b INVENTORY.md
fl ROW-007; [ "$(grep -c . "$T/out")" = 3 ] || fail 'one row asked for'; printf 'ROW-007 | limit: A-001 [1]\n' > PLAN.md; fl ROW-007; ! grep -qF 'ROW-007 [1]' "$T/out" || fail 'a known limit owes a fault'; rm PLAN.md
# a former test of several lines asks one fault, at its first serious case, no control; a way in of an attack is one by itself, unless it says otherwise
cp NOTES.md "$T/notes"; sed -i.b 's/^\(N-6 .*\)annoying\/annoying, 2 a year\(.*\)$/\1serious\/small\2/; s/^\(N-7 .*\)annoying\/annoying, 2 a year\(.*\)$/\1serious\/small\2, with N-6/; s/^\(N-[23] .*\)$/\1, with N-1/' NOTES.md; rm -f NOTES.md.b; fl
printf 'HOS-001 [1] | N-1 | protected\nHOS-001 [2] | N-1 | other\nHOS-001 [3] | N-1 | other\nHOS-001 [4] | N-4 | protected, control\nROW-007 [1] | N-5 | serious\nROW-007 [2] | N-6 | serious\nROW-007 [3] | N-6 | other, control\n' > "$T/want"; cmp -s "$T/want" "$T/out" || fail 'the cases of one former test owe a fault each'
fl ROW-007 '-ROW-007[2]'; printf 'ROW-007 [1] | N-5 | serious\nROW-007 [3] | N-6 | serious, control\n' > "$T/want"; cmp -s "$T/want" "$T/out" || fail 'with its first case given up, a former test asks no fault though it has another'
sh "$CHECKS/inventory.sh" notes > "$T/out" 2>&1 || :; ! grep -q 'with N-\|dangling' "$T/out" || fail 'the mark of a former test is refused'
sed 's/^\(N-4 .*\)$/\1, with N-3/' NOTES.md > x; cat x > NOTES.md; if sh "$CHECKS/inventory.sh" notes > "$T/out" 2>&1; then fail 'a line may be a case of one that began no test'; fi; grep -q '^GAP  N-4 .* with N-3: ' "$T/out" || fail 'the wrong mark is not named'
sed 's/with N-3$/with N-77/' NOTES.md > x; cat x > NOTES.md; rm x; if sh "$CHECKS/inventory.sh" notes > "$T/out" 2>&1; then fail 'a line may be a case of one that is not there'; fi
sed 's/^\(N-1 .*\)HOS-001 \[1\]$/\1HOS-001 [1], HOS-001 [2]/; s/^\(N-5 .*\)ROW-007 \[1\]/\1ROW-007 [1], ROW-007 [2]/' "$T/notes" > NOTES.md; fl
[ "$(grep -c '^HOS-001 \[[12]\] | N-1 | protected' "$T/out")" = 2 ] || fail 'a line that names two ways in of an attack asks one fault'; grep -qx 'ROW-007 \[2\] | N-5 | other' "$T/out" || fail 'one test at two cases of a row asks two faults'; cat "$T/notes" > NOTES.md
prd ''; fl; [ ! -s "$T/out" ] || fail 'an old project has cases that owe a fault'; prd "$D"
ct() { RC=0; sh "$CHECKS/inventory.sh" > "$T/out" 2>&1 || RC=$?; }
no() { ct; [ "$RC" != 0 ] && grep -qF "$1" "$T/out" || fail "passes the court: $1"; }
ct; [ "$RC" = 0 ] || fail 'a toggle for each, the test owed, are refused'
inv '[1] no age check; [2] no signature check' 'owed: spec-only — first stage'; no "no toggle of its own in 'disable:' for [3] [4]"
inv 'no check at all' 'owed: spec-only — first stage'; no "no toggle of its own in 'disable:' for [1] [2] [3] [4]"
c > /dev/null; ct; [ "$RC" = 0 ] && grep -q '^NOTE  HOS-001 .*one toggle for all' "$T/out" || fail 'an attack row that was never merged is refused once the project has a mode'
inv 'no check at all' "$F | proved-red: $ALL"; ct; [ "$RC" = 0 ] || fail 'an attack row that was never merged cannot be stamped once the project has a mode'
inv 'none of the checks' "$F | proved-red: $ALL"; no "no toggle of its own in 'disable:' for [1] [2] [3] [4]"
inv '[1] no age check; [2] none; [3] no used mark; [4] refused' 'owed: spec-only — first stage'; no 'its case [2] has no usable toggle'
inv "$G3; [5] no" 'owed: spec-only — first stage'; no "names a case [5] that its 'cases:' does not have"
pay() { sh "$CHECKS/inventory.sh" protected | grep -q '^owed ROW-008 by=HOS-001$' && echo owed || echo paid; }
inv "$G3" "$F | proved-red: [1] $ALL; [2] $ALL; [4] $ALL"; no 'not proven: no red was seen of its case [3] by its own fault'; [ "$(pay)" = owed ] || fail 'the row an attack protects is paid while one of its faults is not proven'
inv "$G3" "$F | proved-red: $ALL"; no 'no red was seen of its case [1] [2] [3] [4]'; [ "$(pay)" = owed ] || fail 'one commit for all faults pays'
inv "$G3" "$F | proved-red: [1] $ALL; [2] $ALL; [3] $TWO; [4] $ALL"; no "has no test of its case [3]"
inv "$G3" "$F | proved-red: [1] $ALL; [2] $ALL; [3] $OTHER; [4] $ALL"; no "has no test of its case [3]"
inv "$G3" "$F | proved-red: [1] $BLOCK; [2] $BLOCK; [3] $BLOCK; [4] $BLOCK"; ct; [ "$RC" = 0 ] || fail 'the cases of a block that names the row are not its own'
inv "$G3" "$F | proved-red: [1] $SEL; [2] $SEL; [3] $SEL; [4] $SEL"; ct; [ "$RC" = 0 ] || fail 'a selector, a comment or an id the row protects ends its block'
for x in "$HEADC" "$PROT" "$PROTB"; do inv "$G3" "$F | proved-red: [1] $ALL; [2] $ALL; [3] $x; [4] $ALL"; no "has no test of its case [3]"; done
inv '[1] no age check; [2] no signature check; [4] refused' "$F | proved-red: [1] $ALL; [2] $ALL; [3] $ALL; [4] $ALL"; ct; [ "$RC" != 0 ] && [ "$(pay)" = owed ] || fail 'a stamp for a fault nobody named pays'
inv '[1] no age check; [2] no signature check' "$F | proved-red: [1] $ALL; [2] $ALL"; no "no toggle of its own in 'disable:' for [3] [4]"; [ "$(pay)" = owed ] || fail 'a fault that has no toggle is no debt'
inv "$G3" "$F | proved-red: [1] $ALL; [2] $TWO; [3] $ALL; [4] $ALL"; ct; [ "$RC" = 0 ] || fail 'the faults, each seen red, are refused'; [ "$(pay)" = paid ] || fail 'three proven faults do not pay'
inv 'no check at all' "$F | proved-red: $ALL"; c > /dev/null; ct; [ "$RC" = 0 ] && [ "$(pay)" = paid ] || fail 'a proven attack row that was never merged owes again once the project has a mode'
prd ''; inv 'no check at all' "$F | proved-red: $ALL"; ct; [ "$RC" = 0 ] || fail 'without detail: one toggle for a row is refused'
inv '[1] remove the guard' "$F | proved-red: $ALL"; ct; [ "$RC" = 0 ] && [ "$(pay)" = paid ] || fail 'without detail: a number in disable: asks something new'
# --- the proof, each case by itself
bw_plugin; pf_repo "$T/repo"; cp "$CHECKS/inventory.sh" checks/; F=tests/invariants/test_s1.py
awk '/^ROW-001 / { sub(/[ \t]*$/, ""); $0 = $0 " | cases: [1] a stop; [2] twice; [3] late; [4] once" } { print }' INVENTORY.md > "$T/x" && cat "$T/x" > INVENTORY.md; grep -q '^ROW-001 .*cases: ' INVENTORY.md || fail 'the toy row has no cases'
printf '# PRD\ndetail: normal\n\n## Items\n\n```vid-prd\nREQ-001 | functional | T1 | mail | fail-if: (1) lost\n```\n' > PRD.md
for n in 1 2 3; do printf 'N-%s | REQ-001 | thing %s -> one mail | score: serious/small | end: ROW-001 [%s], REQ-001\n' $n $n $n; done > NOTES.md; echo "N-4 | REQ-001 | once -> one mail$sc ROW-001 [4]" >> NOTES.md
printf '# CLAUDE.md\n\n## Placement rules\n\n- p\n\n## Ledger and docs laws\n\n- l\n\n## Import law\n\n- i\n\n## Law-change rule\n\n- c\n' > CLAUDE.md; printf '# DECISIONS\n' > DECISIONS.md
commit_all 'a merged row'; Q=$(git rev-parse HEAD); printf 'role: grader    slice: 1\nquoted-at: %s\n' "$Q" > "$T/grader.md"
FT=$(pf_fault); H=$(git rev-parse --short=12 HEAD); C="$H.proof.sel-1.run-c.xml"; n=0
tg() { printf '%s::test_ROW_001_case_%s' "$F" "$1"; }
rc_() { { for k in 1 2 3 4; do printf 'case %s %s\n' "$(tg $k)" "$(case " $2 " in (*" $k "*) echo failed ;; (*) echo passed ;; esac)"; done; echo "case $CTL passed"; } > ".vid/ledger-results/$1.cases"; }
pf_rcpt "$C" HEAD inline ROW-001=passed ROW-002=passed; rc_ "$C" ''
# pv <the case the proof is for> <the cases that failed under the fault>
pv() { n=$((n + 1)); R="$H.proof.sel-2.run-$n.xml"; pf_rcpt "$R" "$FT" inline ROW-001=failed ROW-002=passed; rc_ "$R" "$2"; sh checks/metrics.sh proof --row "ROW-001 [$1]" --brief "$T/grader.md" --fault "$T/fault.patch" --target "$(tg "${3:-$1}")" --control "$CTL" --clean "$C" --red "$R" > "$T/out" 2>&1; }
st() { printf 'ROW-001\tpass\tr\n' > "$T/states"; VID_EVIDENCE_STATES=$T/states sh checks/metrics.sh test-state --rows ROW-001 | sed -n 's/^test-state row=ROW-001 .* proven=\([a-z]*\).*/\1/p'; }
is() { [ "$(st)" = "$1" ] || fail "the row reads proven=$(st), not $1: $2"; }
if pv 1 1 2; then fail 'a target of another case proves this one'; fi; grep -q 'is no test of ROW-001 \[1\]' "$T/out" || fail 'the refusal does not say why'
for x in "$F::test_ROW_002_case_3" "tests/invariants/test_ROW_001.py::test_ROW_002_case_3"; do if sh checks/metrics.sh proof --row 'ROW-001 [3]' --brief "$T/grader.md" --fault "$T/fault.patch" --target "$x" --control "$CTL" --clean "$C" --red none > "$T/out" 2>&1; then fail "case 3 of another row proves case 3 of this one: $x"; fi; done
if sh checks/metrics.sh proof --row ROW-001 --brief "$T/grader.md" --fault "$T/fault.patch" --target "$(tg 1)" --control "$CTL" --clean "$C" --red none > "$T/out" 2>&1; then fail 'a proof of a merged row without its case is taken'; fi; grep -qF 'of [1] [2] [3]' "$T/out" || fail 'the refusal does not name the cases'
is no 'nothing yet'; pv 1 1 || fail 'the first proof'; grep -q '^test-proven row=ROW-001 variant=\[1\] result=proven ' .vid/metrics-events || fail 'the record does not name the case'; is no 'one of three'
pv 2 2; is no 'two of three'; pv 3 '3 1'; is yes 'all three'
pv 3 1; grep -q '^verdict .* row=ROW-001 result=BREACHED class=test .* variant=\[3\] ' .vid/metrics-events || fail 'the weak case is not named in the verdict'; is failed 'the test of [3] passes under its fault though [1] failed'
pv 1 1; is failed 'a newer proof of another case hides it'; pv 3 3; is yes 'repaired'
sh checks/metrics.sh proof --row 'ROW-001 [2]' --brief "$T/grader.md" --fault "$T/fault.patch" --target "$(tg 2)" --control "$CTL" --clean "$C" --red none > /dev/null; pv 1 1; is inconclusive 'one left inconclusive'
# --- the grader's brief: the row is protected (the plan's protected: line)
mkdir -p .vid/ledger-results; printf '<report/>\n' > .vid/ledger-results/r.xml
br() { CLAUDE_PLUGIN_ROOT=$P sh checks/brief.sh write --role grader --slice 1 --rows ROW-001,ROW-002 --receipt r.xml > "$T/out" 2>&1 || fail 'the grader brief was refused'; B=$(sed -n 's/^ViD brief write: //p' "$T/out" | head -n 1); awk '/^### Fault proof/ { on = 1; next } on && /^## / { exit } on' "$B" > "$T/fp"; }
br; [ "$(grep '^ROW-001' "$T/fp")" = "$(printf 'ROW-001 [%s] protected\n' 1 2 3)" ] || { cp "$T/fp" "$T/out"; fail 'not one line for each former test'; }
grep -qF "/<ROW-id>.<n>.patch" "$T/fp" || fail 'no patch path for each case'
sed 's/serious/annoying, once/; s/, once\/small/\/small, once/' NOTES.md > x; mv x NOTES.md; commit_all 'none serious'; br
[ "$(grep '^ROW-001' "$T/fp")" = 'ROW-001 protected' ] && ! grep -qF '.<n>.patch' "$T/fp" || { cp "$T/fp" "$T/out"; fail 'a merged row with no such case takes more than one fault'; }
# drawn alone: a weak case is asked again, the others keep their draw, and a case that owes nothing asks none of a row that has one that does
sed 's/| REQ-001 |/| REQ-009 |/' INVENTORY.md > x; mv x INVENTORY.md; sh checks/plan.sh parse > /dev/null 2>&1 || :; sed '/^protected:/d' .vid/RUN-STATE.md > x; cat x > .vid/RUN-STATE.md; rm x
sed 's/^\(N-1 .*\)annoying, once\/small/\1serious\/small/; s/^\(N-3 .*\)annoying, once\/small/\1serious\/small/; s/^\(N-[13] .*score: \)[^|]*|/\1serious\/small |/' NOTES.md > x; mv x NOTES.md; commit_all 'drawn'
# drawn <N->: empty commits until the draw, the cksum of the line's id and the commit, takes that line; then the brief
drawn() { k=0; until [ $(( $(printf '%s %s' "$1" "$(git rev-parse HEAD)" | cksum | cut -d' ' -f1) % 10 )) = 0 ]; do k=$((k + 1)); [ "$k" -lt 400 ] || fail "no commit draws $1"; git -c user.email=vid@selftest -c user.name=vid commit -q --allow-empty -m "$1 $k"; done; br; cp "$T/fp" "$T/out"; }
drawn N-1; grep -qx 'ROW-001 \[1\] sample' "$T/fp" || fail 'beside a weak case the others draw nothing'; grep -qx 'ROW-001 \[3\] repaired' "$T/fp" || fail 'the weak case is not asked again'
drawn N-4; ! grep -qx 'ROW-001 sample' "$T/fp" || fail 'a line with no case is asked of a row whose proof needs one'
echo 'detail-faults: ok'
