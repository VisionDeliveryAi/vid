#!/bin/sh
# Purpose: selftest case — a finding of the critic put off to the features (the critic's findings, sorted before the sitting). prd.sh --pause lists each open
# question a finding of the critic is routed to, with ViD's recommendation, one a must-never-break rule waits for in that rule's list alone. Convicts unless
# face.sh refuses pause 2 while a question of that list is no item of `gaps`, by its id, nothing written, and writes it with it, asked once; one under a
# must-never-break rule stands in that section alone; the line `alone <OQ-id>` makes that question start without an answer, and an id that is none of those is refused;
# answered, neither list holds it and no item is owed; the features stand first, then the questions, under their names; and the summary is written with none asked. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "face-put-off: $*" >&2; printf '%s\n' "${OUT:-}" >&2; exit 1; }
. "$CHECKS/selftest/fixtures/face.sh"
lst() { sh "$CHECKS/prd.sh" PRD.md --pause 2>/dev/null | awk -v h="$1" 'index($0, h) == 1 { on = 1; print "n=" $NF; next } on && /^  / { print substr($0, 3); next } on { exit }'; }
critic() { lst 'questions of the critic (put off to the features): '; }; never() { lst 'questions (must-never-break, '; }
item() { fc_json "json.dumps([i for x in d['sections'] if x['id']=='$1' for i in x['items'] if i['id']=='$2'])"; }
# the summary: what was put right is said there, nothing is asked
sed '/^section findings/,$d' lines.pause-1 > l; echo 'empty findings | what was put right, and what comes with the features, stands in the summary' >> l
fc_run write pause-1 l; [ "$RC" = 0 ] || fail 'the summary with none asked is refused'
# routed: listed, with what ViD recommends where the question names its decision
[ "$(critic)" = "$(printf 'n=1\nOQ-1 — Should the send hour be configurable per subscriber, and if so what is the default hour?')" ] || fail "the list: $(critic)"
sed 's/^F-02 .*/F-02 | red-team | advisory | REQ-006 | routed OQ-7 | evidence: the cap may be wrong for the first users/; s/^VID-QUESTION: (OQ-1) .*/&\
\
VID-QUESTION: (OQ-7) A-005 — How many searches may one subscriber hold?/' PRD.md > p; mv p PRD.md
critic | grep -qxF 'OQ-7 A-005 — How many searches may one subscriber hold? | recommended: cap at ten saved searches per subscriber for MVP' && [ "$(critic | head -n 1)" = n=2 ] || fail "ViD's recommendation is not in the list: $(critic)"
# a question another pass raised is not the critic's
sed 's/^\(F-02 | \)red-team/\1audit/' PRD.md > p; cp PRD.md keep; mv p PRD.md; ! critic | grep -q OQ-7 || fail 'a question of the audit stands in the list of the critic'; mv keep PRD.md
# pause 2 without one of them: refused by its id, nothing written
rm -f .vid/face/sitting.json; fc_run write pause-2 lines.pause-2; [ "$RC" != 0 ] && [ ! -f .vid/face/sitting.json ] || fail 'pause 2 is written without a question put off'
printf '%s\n' "$OUT" | grep -q 'refused — OQ-7, a question of the critic' || fail 'the refusal does not name the question'
echo 'empty gaps | none' > l; fc_run write pause-2 l; [ "$RC" != 0 ] || fail 'pause 2 is written with its questions declared empty'
sed 's/^section gaps/&\
item OQ-7 | How many searches may one subscriber hold?\
recommend | Ten\
choice | Ten\
choice | No limit/' lines.pause-2 > l7
fc_run write pause-2 l7; [ "$RC" = 0 ] || fail 'pause 2 with every question put off is refused'
[ "$(fc_json "sum(i['id'] == 'OQ-7' for x in d['sections'] for i in x['items'])")" = 1 ] || fail 'the question is not asked once'
item gaps OQ-7 | grep -q '"preset": "choose:Ten"' || fail 'the question does not start at the recommendation'
# the features first, then the questions; the names
[ "$(fc_json "' '.join(x['id'] for x in d['sections'][:3])")" = 'plain gaps never' ] || fail 'the features are not first'
[ "$(fc_json "'/'.join([d['title'], d['ready'], d['sections'][1]['title'], d['closing']])")" = 'The features, and your questions/Your features are ready/Questions for you/With these rulings, I approve the plain sentences.' ] || fail 'the names of the step'
[ "$(fc_stand "[s['name'] for s in d['stops'] if s['n'] == 4][0]")" = 'Product features: the proposal' ] || fail 'the name of the stop'
# a must-never-break rule waits for it: in that list and that section alone
sed 's/^F-02 .*/F-02 | red-team | advisory | INV-002 | routed OQ-3 | evidence: who may receive an address is not said/' PRD.md > p; mv p PRD.md
! critic | grep -q OQ-3 && never | grep -q '^OQ-3 ' || fail 'a question a must-never-break rule waits for stands in the list of the critic too'
fc_run write pause-2 lines.pause-2; [ "$RC" = 0 ] || fail 'pause 2 wants that question among the gaps'
cp .vid/face/sitting.json was; sed 's/^item OQ-1 /item OQ-3 | Who may receive an address?\
&/' lines.pause-2 > l; fc_run write pause-2 l; [ "$RC" != 0 ] && printf '%s\n' "$OUT" | grep -q 'OQ-3 stands under' && cmp -s was .vid/face/sitting.json || fail 'the same question is asked in two sections'
[ "$(item gaps OQ-3)" = '[]' ] && item never OQ-3 | grep -q '"preset": "choose:never' || fail 'it is not in the section of the must-never-break rules alone'
# a permission among them starts without an answer; an id that is no such question is refused
{ cat lines.pause-2; echo 'alone OQ-3'; } > l; fc_run write pause-2 l; [ "$RC" = 0 ] || fail 'alone <OQ-id> is refused'
item never OQ-3 | grep -q '"preset": "", "presetBy": "", "alone": true' || fail "it starts with an answer: $(item never OQ-3)"
item gaps G1 | grep -q '"alone": false' || fail 'the mark went to the item above it'
for i in OQ-9 OQ-1; do cp .vid/face/sitting.json was; { cat lines.pause-2; echo "alone $i"; } > l; fc_run write pause-2 l; [ "$RC" != 0 ] && printf '%s\n' "$OUT" | grep -q "alone names $i" && cmp -s was .vid/face/sitting.json || fail "alone $i, which is no such question, is not refused"; done
# a draft may hold the line, though its question is not drawn yet
{ cat lines.pause-2; echo 'alone OQ-3'; } > l; fc_run draft pause-2 l; [ "$RC" = 0 ] || fail 'a draft with alone <OQ-id> is refused'
# a mention of the marker, in a comment above or in evidence, is no question and takes no question's place
awk '/^## Open decisions/ { print; print "<!-- VID-QUESTION: (OQ-1) is how an open one looks -->"; next } /^F-01 / { $0 = $0 ", see VID-QUESTION: (OQ-1)" } 1' PRD.md > p; mv p PRD.md
{ echo 'RESOLVED: (OQ-1) A-001 — an example in the seed'; } > ins; awk '/^## Thesis/ { while ((getline l < "ins") > 0) print l; print "" } 1' PRD.md > p; cp PRD.md keep; mv p PRD.md; critic | grep -q '^OQ-1 ' || fail 'an example in the seed hides an open question'; mv keep PRD.md
critic | grep -qxF 'OQ-1 — Should the send hour be configurable per subscriber, and if so what is the default hour?' || fail "a mention stands for the question: $(critic)"
# answered: neither list holds it, and nothing is owed
sed 's/^VID-QUESTION: (OQ-1) .*/RESOLVED: (OQ-1) A-001 — Should the send hour be configurable?/; s/owner-decision OQ-1/owner-decision/; s/^VID-QUESTION: (OQ-3) A-007/RESOLVED: (OQ-3) A-007/' PRD.md > p; mv p PRD.md
[ "$(critic)" = n=0 ] && [ "$(never)" = n=0 ] || fail "an answered question is still listed: $(critic) $(never)"
grep -v '^item OQ-1\|^choice | \(Yes\|No\)$' lines.pause-2 > l; fc_run write pause-2 l; [ "$RC" = 0 ] || fail 'an answered question is still wanted'
echo 'face-put-off: ok'
