#!/bin/sh
# Purpose: selftest case — in an open init the stages go in only as the plan the owner picked has them (docs/specs/YES-ASKED-22-SPEC.md, 1c and 1d), under the real hook. Convicts unless the stages'
# commit, and the event of one stage with stage 0 answered, are refused without the yes; unless, of two plans shown, the picked one goes in as it was, also with a stage 0 added, and is refused with a
# requirement in the other one's stage, in the index too, by PRD.md alone, and when STAGES.md is removed, the way on said each time and shown whole; unless with no folder named each plan shown passes
# whole and a mix is refused; unless an end is refused for a plan changed since it was shown, though the page was made anew, or for one never shown, and taken with the owner's words, also after the end,
# the older plan then refused; and unless tests that moved alone pass, with both rows of figures. Without `yeses=1` none of it is asked. A folder with a space in its path. Env: CHECKS.
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "yes-commit: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/yes-asked.sh"
A1='STAGE-1 | the digest | features: FEAT-01 FEAT-03' A2='STAGE-2 | the search | features: FEAT-02'; B1='STAGE-1 | the digest alone | features: FEAT-01' B2='STAGE-2 | the rest | features: FEAT-02 FEAT-03' B2R='row: ROW-004 -> STAGE-2'
W='these stand in another stage than in the plan the owner picked: ' N='Next: put them back as that plan has them; or pages.sh cuts again, write stages, ask, end your turn, after the answer face.sh end stages '
cuts() { sh "$CHECKS/pages.sh" cuts "$@" > "$T/out" 2>&1 && [ "$(grep -c '^plan ' .vid/pages/cuts-tests)" = $# ] || fail "the plans of $*"; }
use() { cp ".vid/tmp/$1/STAGES.md" .; }
back() { git reset -q --hard "$H"; }
no() { [ "$RC" = 1 ] && grep -qF "ViD face: refused — $1" "$T/out" && ! grep -q '^steps: ' "$T/out" && cmp -s "$T/ag" .vid/face/agreed || fail "$2: not refused as it should be (rc $RC)"; }

ya_tree "$T/a b"; ask product; hook 'the spec' yes; H=$(git rev-parse HEAD); plan a "$A1" "$A2"; plan b "$B1" "$B2"
# without the yes: the stages' commit, and the event of one stage
use a; hook 'the stages' "the stages were never put to the owner. Next: face.sh write stages <file>, ask, end your turn; after the answer face.sh end stages <the picked plan's folder>, then this commit"; back
cp .vid/metrics-events "$T/ev"; sed 's/ yeses=1/ readings=1 yeses=1/' "$T/ev" > .vid/metrics-events; echo 'stage-0 answer=no words="no"' >> .vid/metrics-events
RC=0; sh checks/event.sh 'stage-cut n=1 answer=A-1' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'the stages were never put to the owner.*, then this call$' "$T/out" && ! grep -q '^stage-cut' .vid/metrics-events || fail 'the event of one stage without the yes'; cat "$T/ev" > .vid/metrics-events

# two plans shown, the first picked
cuts .vid/tmp/a .vid/tmp/b; put stages; cp .vid/face/agreed "$T/ag"
# the page made anew with a requirement moved, while the sitting waits; then as it was
cp -R .vid/tmp/a "$T/keep"; plan a "$A1" "$A2" 'split: REQ-012 -> STAGE-2'; cuts .vid/tmp/a .vid/tmp/b
fa end stages .vid/tmp/a; no 'this is not the plan you showed: REQ-012, stage 1 to 2. Next: pages.sh cuts again, write stages, ask, end your turn. Where the owner'"'"'s own words asked for exactly this: face.sh end stages .vid/tmp/a "<those words>"' 'a plan changed since it was shown'
plan c "$A1" "$A2"; fa end stages .vid/tmp/c; no 'the plan in .vid/tmp/c is none of those you showed: ' 'a plan never shown'; fa end stages .vid/tmp/zz; no 'there is no folder .vid/tmp/zz' 'no folder'
rm -rf .vid/tmp/a; cp -R "$T/keep" .vid/tmp/a; fa end stages .vid/tmp/a; [ "$RC" = 0 ] && grep -q '^steps: ' "$T/out" && [ "$(grep -c '^plan ' .vid/face/agreed)" = 1 ] || fail 'the plan picked, as it was shown'
sh "$CHECKS/face.sh" standing 2> /dev/null | grep -q '"n":9,.*"agreed":""' || fail 'the map reads a plan as an agreed line'
fa end stages; [ "$RC" = 0 ] && [ "$(grep -c '^plan ' .vid/face/agreed)" = 1 ] || fail 'a second end, with no folder, lets in the plan not picked'
use b; hook 'the other plan' "${W}REQ-002, REQ-010, REQ-012, stage 1 to 2. ${N}<the picked plan's folder>, then this commit. Where the owner's own words asked for exactly this: face.sh end stages <folder> \"<those words>\", then this commit"; back
plan d "$A1" "$A2" 'split: REQ-012 -> STAGE-2'; use d; git add STAGES.md; use a; RC=0; VID_ROLE=fix g commit -q -m "$(so_msg 'the index' 'Owner: A-001 as asked')" > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && grep -qF "${W}REQ-012, stage 1 to 2." "$T/out" || fail 'wrong in the index, right in the working tree'; back
use a; hook 'the stages' yes; ! grep -q 'tell the owner' "$T/out" || fail 'no test moved, and it is told'; back
plan s 'STAGE-0 | the skeleton | technical' "$A1" "$A2" 'row: ROW-004 -> STAGE-0'; use s; hook 'with a stage 0' yes; ! grep -q 'tell the owner' "$T/out" || fail 'stage 0 is told as tests that moved'
# after it: PRD.md alone, a requirement given to a feature of another stage; STAGES.md removed
sed '/^REQ-012 /s/feature: FEAT-03/feature: FEAT-02/' PRD.md > "$T/x"; cat "$T/x" > PRD.md; hook 'the PRD alone' "${W}REQ-012, stage 1 to 2."; back; use a; hook 'the stages again' yes; H2=$(git rev-parse HEAD); rm STAGES.md; hook 'no stages any more' "${W}REQ-003, stage 2 to 1."; git reset -q --hard "$H2"
# the tests alone
plan t "$A1" "$A2" 'row: ROW-004 -> STAGE-2'; use t; hook 'the tests alone' yes; grep '^ViD: tell the owner: ' "$T/out" | grep -qF '"Tests by stage are now 5, 2; in the plan you picked they were 6, 1. No requirement changed its stage."' || fail 'both rows of figures'

# "yes, but": after the end, with the owner's words; the older plan is then refused
back; plan a "$A1" "$A2" 'split: REQ-012 -> STAGE-2'; cp .vid/face/agreed "$T/ag"; fa end stages .vid/tmp/a; no 'this is not the plan you showed: REQ-012, stage 1 to 2.' 'a change without the words'; fa end stages .vid/tmp/a ''; [ "$RC" = 2 ] || fail 'empty words'
use a; hook 'the change, before the words' "${W}REQ-012, stage 1 to 2."; back; fa end stages .vid/tmp/a 'yes, but the footer later'; [ "$RC" = 0 ] && grep -q '^9	The stages: changed as you asked, agreed ' .vid/face/agreed || fail 'the change with the words'
cp -R "$T/keep/." .vid/tmp/c; use c; hook 'the older plan' "${W}REQ-012, stage 2 to 1."; back; use a; hook 'the changed plan' yes; back
fa end stages .vid/tmp/a; [ "$RC" = 0 ] || fail 'the changed plan, ended once more'
# the same while the sitting waits; and no folder named: each plan shown whole, no mix
rm -rf .vid/tmp/a; cp -R "$T/keep" .vid/tmp/a; cuts .vid/tmp/a .vid/tmp/b; ask stages .vid/tmp/d 'yes, but the footer later'; use d; hook 'yes, but' yes; back; ask stages; [ "$(grep -c '^plan ' .vid/face/agreed)" = 2 ] || fail 'no folder: not all plans shown'
use a; hook 'the first' yes; back; use b; hook 'the second' yes; back; use d; hook 'a mix' "${W}REQ-012, stage 1 to 2."; back
# one stage, picked: its event
plan one; cuts .vid/tmp/one .vid/tmp/a; ask stages .vid/tmp/one; sh checks/event.sh 'stage-cut n=1 answer=A-1' > "$T/out" 2>&1 || fail 'the event of one stage, picked'
ask stages .vid/tmp/a; RC=0; sh checks/event.sh 'stage-cut n=1 answer=A-1' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -qF "${W}REQ-003, stage 2 to 1." "$T/out" || fail 'one stage, where two were picked'

# a test placed by hand in the plan picked, which stage 0 then took: no test is told as moved
plan h "$A1" "$A2" 'row: ROW-004 -> STAGE-2'; cuts .vid/tmp/h; ask stages .vid/tmp/h; plan h0 'STAGE-0 | the skeleton | technical' "$A1" "$A2" 'row: ROW-004 -> STAGE-0'; use h0; hook 'a stage 0 with a test placed by hand' yes; ! grep -q 'tell the owner' "$T/out" || fail 'a test that stage 0 took is told as moved'; back
# a PRD whose requirements have no feature: the one stage can be picked beside another plan
sed 's/ *| feature: FEAT-[0-9]*//' PRD.md > "$T/x"; cat "$T/x" > PRD.md; plan one; plan a "$A1" "$A2" 'split: REQ-003 -> STAGE-2'; cuts .vid/tmp/one .vid/tmp/a; ask stages .vid/tmp/one; grep -q '^plan .*/one	REQ-001=1 ' .vid/face/agreed || fail 'one stage, with no feature'; ask stages .vid/tmp/one 'one stage'; back

# an init begun by an older ViD
ya_tree "$T/old" readings=0; hook 'the spec' yes; plan a "$A1" "$A2"; sh "$CHECKS/pages.sh" cuts .vid/tmp/a > /dev/null 2>&1; ! grep -q '^plan ' .vid/pages/cuts-tests || fail 'an older init: a plan is noted'; use a; hook 'the stages' yes; rm STAGES.md; hook 'no stages' yes; sh checks/event.sh 'stage-cut n=1 answer=A-1' || fail 'an older init: the event'
exit 0
