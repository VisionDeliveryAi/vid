#!/bin/sh
# Purpose: selftest case — what is still open stands, counted, beside the owner's approvals, and the two questions of the stages are not forgotten (docs/specs/REQUIRED-STEPS-SPEC.md, rule 5).
# On a toy init convicts unless the sittings `tests`, `product` and `stages` show the open questions, the readers' findings that wait for the owner, the tests that wait for a decision and the
# choices ViD marked as its own, one more of each counted, one answered not; unless STAGES.md is committed, and a cut to one stage recorded, only with the answer on stage 0, a No too; and unless
# init ends with two stages, stage 0 counted, only with the answer on the test site, and with one stage without it. In an init begun by an older ViD, and after init, nothing of it. The tests
# changed after their last reading (docs/specs/REVIEW-END-SPEC.md) are counted on `tests` and `product`, asked to be rewritten by nobody, and the line is printed for the chat. Env: CHECKS.
# The choices are said to be listed on the project's page only while that page reads the same PRD.md and INVENTORY.md as stand here (APP-SAYS-22-SPEC, 6).
# selftest-reads: the files checks/hooks/pre-commit — whether the hook asks for the answer on stage 0
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDECODE CODEX_THREAD_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); T=$(cd "$T" && pwd -P); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "open-counted: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/required.sh"
[ -d "$CHECKS/../skills" ] || exit 77
rq_toy "$T/toy"; upto product
CLAUDE_CODE_SESSION_ID=s; export CLAUDE_CODE_SESSION_ID
lines() { case $1 in tests) printf 'section counted\nitem all | Tests\nvalue | 20\nempty look\nempty kinds | none\nempty alone | none\n' ;; product) printf 'section product\nitem yes | This is the product. Shall ViD record it?\ndetail | The rest is settled\nrecommend | Yes\n' ;;
  stages) printf 'section cuts\nitem one | One stage\nvalue | 20\nsection stages\nitem s | All of it\nempty which | one\nempty open | none\nempty findings | none\n' ;; esac; }
shown() { rm -f .vid/face/sitting.json; lines $1 | sh "$CHECKS/face.sh" write $1 - > "$T/out" 2>&1 || fail "$1 is not written"; [ -f .vid/face/sitting.json ] || fail "$1: no sitting"; grep -o '[0-9]* open question[^"\\]*as its own' .vid/face/sitting.json | sed 's/[^0-9]*\([0-9][0-9]*\)[^0-9]*/\1 /g; s/ $//'; }
a=$(shown tests); [ -n "$a" ] && [ "$(shown product)" = "$a" ] && [ "$(shown stages)" = "$a" ] || fail "the three sittings do not show the same counts ($a)"
set -- $a; q=$1 f=$2 w=$3 c=$4
awk '{ print } /^```vid-prd-answers/ && !d { d = 1; print "A-902 | model_proposed | 2026-01-02 | Q: which size? | A: large | settles: contract" } /^## Open decisions/ { print "\nVID-QUESTION: (OQ-901) which colour?" }' PRD.md > "$T/p"; cat "$T/p" > PRD.md; grep -q 'OQ-901' PRD.md || printf '\n## Open decisions\n\nVID-QUESTION: (OQ-901) which colour?\n' >> PRD.md
awk '{ print } /^ROW-003 / { print "ROW-399 | behavior | REQ-003 | anonymous | n/a | A thing. Fails if (1) not. | REQ-003 | owed: owner-decision — OQ-901 | origin: domain"; print "ROW-398 | behavior | REQ-003 | anonymous | n/a | A thing (ViD'"'"'s choice: your spec does not say). Fails if (1) not. | REQ-003 | owed: spec-only — first stage | origin: domain" }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md
upto product; r=$(ls .vid/reviews/final-review-*-1-r1-agent.md | sed -n 1p); printf '%s\nREQ-005 | blocking | needs_owner | it says two things\n' "$(sed -n 1p "$r")" > "$r"
[ "$(shown tests)" = "$((q + 1)) $((f + 1)) $((w + 1)) $((c + 2))" ] || fail "one more of each is not counted: $a, then $(shown tests)"
printf '\n## Findings\n\n```vid-prd-findings\nF-90 | final | blocking | REQ-005 | repaired | evidence: settled\n```\n' >> PRD.md; [ "$(shown tests | cut -d' ' -f2)" = "$f" ] || fail 'an answered finding is still counted'

# where the choices are listed (APP-SAYS 6): with a page that reads the texts that stand here; with none, or with one that reads an older commit, the count alone
L=' choices ViD made and marked as its own'; ON=', listed on the project’s page under Summary, “How sure is it?”'; line() { sh "$CHECKS/readings.sh" open; }
( cp -R . "$T/o"; cd "$T/o"; rm -f OVERVIEW.md; case $(line) in *"$L") ;; *) fail "with no page: $(line)" ;; esac; printf '# Toy\n\n## product\nname: Toy\nline: A toy.\n' > OVERVIEW.md
  mkdir -p .vid/pages/overview; echo x > .vid/pages/overview/index.html; case $(line) in *"$L$ON") ;; *) fail "with a page: $(line)" ;; esac; shown tests > /dev/null; grep -q 'under Summary, “How sure is it' .vid/face/sitting.json || fail 'the sitting does not say where'; ! grep -q 'plain words —' "$T/out" || fail 'its own line is to be rewritten'
  sh "$CHECKS/overview.sh" same || fail 'same, in an open init'; : > .vid/spec-folder; git add -f PRD.md INVENTORY.md OVERVIEW.md; git commit -qm x --no-verify; sh "$CHECKS/overview.sh" same && case $(line) in *"$L$ON") ;; *) false ;; esac || fail "the page reads the commit, which holds the same: $(line)"
  sed '/^ROW-398 /{p;s/ROW-398/ROW-397/;}' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; ! sh "$CHECKS/overview.sh" same || fail 'a row that the commit lacks: the same'; case $(line) in *"$L") ;; *) fail "a row that the page does not hold: $(line)" ;; esac ) || exit 1

# a test changed after its last reading (docs/specs/REVIEW-END-SPEC.md): counted for the owner on two of the three sittings, in the chat too; a sitting that waits without the count waits no longer
C='tests* changed after [a-z]* last check, and not checked again'; ready() { sh "$CHECKS/inventory.sh" lens --ready "$1" > "$T/out" 2>&1; }; waits() { sh "$CHECKS/face.sh" waiting | sed -n '1s/	.*//p'; }
chat() { [ "$(sed -n 's/.*word for word: //p' "$T/out")" = "Still open: $(grep -o '[0-9]* open question[^"\\]*' .vid/face/sitting.json | sed -n 1p)" ] || fail "$1: the line is not printed for the chat"; ! grep -q 'plain words —' "$T/out" || fail "$1: its own line is to be rewritten"; }
word() { awk -v w="$1" -v k="$2" 'index($0, k " ") == 1 { n = split($0, a, "|"); a[6] = a[6] w " "; $0 = a[1]; for (i = 2; i <= n; i++) $0 = $0 "|" a[i] } { print }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; }
upto product; shown tests > /dev/null; ! grep -q "$C" .vid/face/sitting.json && [ "$(waits)" = tests ] || fail 'a count with nothing to count'; chat 'without the count'
for x in A. B.; do word $x ROW-003; word $x ROW-005; upto product; done; shown tests > /dev/null; ! grep -q "$C" .vid/face/sitting.json || fail 'a test read in its last words is counted'
word C. ROW-003; ready tests || fail 'the count refuses'; [ -z "$(waits)" ] || fail 'a sitting without the count still waits'; shown tests > /dev/null; grep -q '[^0-9]1 test changed after its last check, and not checked again"' .vid/face/sitting.json && [ "$(waits)" = tests ] || fail 'one test is not counted'; chat 'one test'
word C. ROW-005; [ -z "$(waits)" ] || fail 'a sitting with an older count still waits'; shown tests > /dev/null; grep -q '[^0-9]2 tests changed after their last check, and not checked again"' .vid/face/sitting.json && [ "$(waits)" = tests ] || fail 'two tests are not counted'; chat 'two tests'
shown product > /dev/null; grep -q '[^0-9]2 tests changed after their last check, and not checked again"' .vid/face/sitting.json && [ "$(waits)" = product ] || fail 'not counted on the sitting of the product'; chat 'the product'
for x in A. B.; do word $x ROW-004; sh "$CHECKS/inventory.sh" lens --brief counterexample-lens > /dev/null; reply; done; word C. ROW-004; shown tests > /dev/null; grep -q '[^0-9]3 tests changed after' .vid/face/sitting.json || fail 'the third'; [ -z "$(sh "$CHECKS/face.sh" write product < /dev/null 2> /dev/null)" ] || fail 'the product before its review'
upto product; shown product > /dev/null; grep -q '[^0-9]2 tests changed after' .vid/face/sitting.json || fail 'a test whose last words the last review read is counted'
git add -f PRD.md INVENTORY.md; mkdir -p checks; cp "$CHECKS/inventory.sh" checks/; git add -f checks; git commit -qm spec --no-verify; shown stages > /dev/null; ! grep -q "$C" .vid/face/sitting.json || fail 'counted after the spec commit'; git reset -q --soft HEAD~1; git reset -q; rm -r checks

# stage 0: one stage, then two
ev() { sh "$CHECKS/event.sh" "$@" > "$T/out" 2>&1; }
if ev 'stage-cut n=1 answer=A-901'; then fail 'one stage without the answer on stage 0'; fi; grep -q 'stage-0 yes|no --words' "$T/out" && ! grep -q '^stage-cut' .vid/metrics-events || fail 'its way on'
if sh "$CHECKS/stages.sh" stage-0 perhaps --words x > "$T/out" 2>&1 || sh "$CHECKS/stages.sh" stage-0 yes > "$T/out" 2>&1; then fail 'an answer without its words'; fi
cp .vid/metrics-events "$T/e"; sh "$CHECKS/stages.sh" stage-0 no --words 'no, "thanks"' > "$T/out" 2>&1 || fail 'a No is not taken'; grep -q "^stage-0 answer=no words=\"no, 'thanks'\" at=" .vid/metrics-events || fail 'the record of the answer'
ev 'stage-cut n=1 answer=A-901' || fail 'one stage with a No'; ev 'stage name=init state=end made=spec session=x' || fail 'init ends with one stage'; cp "$T/e" .vid/metrics-events
# the commit that brings STAGES.md, under the hook's own question
printf '```vid-stages\nSTAGE-0 | First | technical\nSTAGE-1 | All | features: FEAT-01\n```\n' > STAGES.md
if sh "$CHECKS/readings.sh" step cut > "$T/out" 2>&1; then fail 'the cut without the answer'; fi; grep -q 'readings.sh step cut' "$CHECKS/hooks/pre-commit" || fail 'the hook does not ask'
sh "$CHECKS/stages.sh" stage-0 yes --words yes > /dev/null; sh "$CHECKS/readings.sh" step cut > "$T/out" 2>&1 || fail 'the cut with a Yes'
upto end; if ev 'stage name=init state=end made=spec session=x'; then fail 'init ends without the test site'; fi; grep -q 'staging-auth on|off --words' "$T/out" || fail 'its way on, the test site'
sh "$CHECKS/stages.sh" staging-auth off --words 'not now' > "$T/out" 2>&1 || fail 'staging-auth'; ev 'stage name=init state=end made=spec session=x' || fail 'init ends with a No to the test site'
[ -z "$(sh "$CHECKS/readings.sh" open)" ] || fail 'counted after init'
sed 's/ readings=1//; /state=end/d; /^stage-0/d; /^staging-auth/d' .vid/metrics-events > "$T/e"; cp "$T/e" .vid/metrics-events; ev 'stage-cut n=1 answer=A-901' && ev 'stage name=init state=end made=spec session=x' || fail 'an older init is stopped'
exit 0
