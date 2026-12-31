#!/bin/sh
# Purpose: selftest case — usability 3 (0.26.10.29.6, S1, S2): the eleven sittings of stops 6 to 9 (INIT-PHASES R11, R12: with `architecture` and `product`; R13: the plan first, then its stages, then which). Each is written
# from fixture lines, in the order of its stop, with no PRD needed; convicts unless each holds exactly the spec's
# sections (id, kind, title), their buttons in order, its stop and the last line of the message (none where the spec
# gives none), and its end closes no stop; unless what is asked on its own is so in the sitting written (every item
# of an alone section; a gap recommended "Leave it out"; an entry of "Look here first" recommended "Remove it"), the
# question of stages-own answered Yes or No, the access item carrying its fixed line; unless a figure the
# session writes carries its value (`value |`), and a choice under an alone item is kept; and unless stages-own
# takes one item at a writing; and unless, with stages-own on disk, a write of design-lines writes nothing. Convicts too
# while a sitting asking who makes the design (design-who) is still taken: the design conversation draws, and no
# one is asked, and while a section rule the header of face.sh lists is carried by no section of its table, or its parser
# takes a rule the header does not list, or the reverse. In an open init (INIT-FIXES-5 F1, F2) convicts unless the whole
# product's sitting is refused, saying what to do, while the newest PRD-HISTORY file has had no yes (no agreed line of
# the consolidation, no `Owner:` line in that file's last commit); and unless outside an init, and as a
# draft, it is written as ever. A sitting `settings` of an older ViD that still waits is put away by `waiting`, its end or the
# next write, exit 0, and no answer is recorded (INIT-FIXES-6). Env: CHECKS.
# selftest-reads: the files checks/face.sh — the script it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "face-stops-6-9: $*" >&2; exit 1; }
. "$CHECKS/selftest/fixtures/face.sh"
mv PRD.md PRD.away   # none of these sittings reads the PRD
# the spec's table, one line a sitting: name, stop, last line ("-" for none), then id:kind:title:buttons a section
want() { case $1 in
  technical) echo '6|-|hints:questions:Your hints on design and technology:In my own words,You pick,Skip|where:questions:Where it runs:Choose,In my own words|access:alone:Asked on its own:In my own words' ;;
  design-gaps) echo "7|With these rulings, the design's gaps are settled.|brief-only:list:In the brief, not in the design:Draw it,Leave it out,Owe it|design-only:list:In the design, not in the brief:Adopt it,Drop it,Fence it off|unknown:list:ViD cannot tell what this is:ViD's guess is right,Name it" ;;
  design-lines) echo '7|I have ruled every line.|lines:objections:Where the drawings and the requirements disagree:As drawn,As the requirement says,Both change,Not a disagreement' ;;
  design-approval) echo '7|I approve the design.|decides:text:What the design decides:|findings:objections:Findings on the changes:Fix it,Leave it|alone:alone:Asked on their own:Choose,In my own words' ;;
  architecture) echo '8|I approve the system.|choices:questions:The technical trade-offs:Choose,In my own words,You pick|findings:objections:Findings on the changes:Fix it,Leave it' ;;
  product) echo '9|-|product:alone:The whole product:Choose,What to change' ;;
  tests) echo '8|I approve the test list. I have not read it line by line.|counted:figures:The test list, counted:|look:list:Look here first:Keep it,Remove it,Change it|kinds:list:Kinds of failure ViD proposes to test for:Keep it,Drop it|alone:alone:Asked on their own:Choose,In my own words' ;;
  tests-review) echo '8|With these rulings, I approve the changes to the test list.|findings:objections:Findings on the changes:Fix it,Leave it|alone:alone:Asked on their own:Choose,In my own words' ;;
  consolidation) echo '8|I approve these changes.|changes:list:What consolidation changed in the PRD:Fine,Change|alone:alone:Asked on their own:Choose,In my own words' ;;
  stages) echo '9|With these answers, I approve the stages.|cuts:figures:The recommended plan, counted:|stages:text:Its stages, and why in this order:|which:questions:Which plan:Choose|open:questions:Product choices left open:Choose,In my own words|findings:objections:Findings on the changes the cut needs:Fix it,Leave it' ;;
  stages-own) echo '9|-|alone:alone:Asked on its own:Choose' ;;
esac; }
L() { printf '%s\n' "$@" > "lines.$S"; }
S=technical; L 'section hints' 'item H1 | Any hint on how it should look?' 'section where' 'item W1 | Where should it run?' 'choice | A small rented server' 'choice | Your own machine' 'recommend | A small rented server' 'section access' 'item X1 | How does ViD get access to the server?'
S=design-gaps; L 'section brief-only' 'item S-04 | The empty inbox screen' 'recommend | Leave it out' 'item S-05 | The error banner' 'recommend | Draw it' 'section design-only' 'item E-01 | A help corner' 'recommend | Fence it off' 'section unknown' 'item U-01 | A grey box on the settings screen' 'recommend | none'
S=design-lines; L 'section lines' 'item L1 | Button spacing: 8 in the design, 12 in the PRD' 'detail | The design is newer.' 'recommend | As drawn'
S=design-approval; L 'section decides' 'item P1 | The design decides' 'detail | Two screens and their states.' 'section findings' 'item F-01 | The empty state has no words' 'recommend | Fix it' 'section alone' 'item A1 | Fence off the help corner?' 'choice | Yes' 'choice | No'
S=architecture; L 'section choices' 'item T1 | Where are the pages made?' 'detail | On the server, so they open fast.' 'choice | On the server' 'choice | In the browser' 'recommend | On the server' 'empty findings | nothing changed'
S=product; L 'section product' 'item P1 | This is the product. Shall ViD record it?' 'recommend | Yes'
S=tests; L 'section counted' 'item rows | Tests in the list' 'value | 214' 'section look' 'item ROW-0007 | The unsubscribe test waits on your decision' 'recommend | Keep it' 'item ROW-0009 | An owed test with no class' 'recommend | Remove it: the rule it tested is gone' 'section kinds' 'item K1 | A digest sent twice' 'detail | Then: the second one is not sent' 'section alone' 'item W1 | Two failure clauses are narrowed' 'detail | REQ-003, clause 2: narrowed'
S=tests-review; L 'section findings' 'item F-02 | A row has no fail-if' 'recommend | Fix it' 'empty alone | none this time'
S=consolidation; L 'section changes' 'item C1 | Two requirements merged' 'section alone' 'item C2 | A clause dropped' 'detail | It was the second clause of the rule on digests'
S=stages; L 'section cuts' 'item rung-1 | Three stages' 'value | 3 stages, 41 tests in the first' 'section which' 'item which | Which cut?' 'choice | Three stages' 'choice | One stage' 'recommend | Three stages' 'section stages' 'item s1 | Stage 1' 'detail | Subscribe and get the digest.' 'empty open | none' 'empty findings | none'
S=stages-own; L 'section alone' 'item stage-0 | Build stage 0, the walking skeleton, first?' 'recommend | Yes'
for S in technical design-gaps design-lines design-approval architecture tests tests-review consolidation product stages stages-own; do
  fc_run write "$S" "lines.$S"; [ "$RC" = 0 ] || fail "$S refused its lines: $OUT"
  w=$(want "$S"); stop=${w%%|*}; rest=${w#*|}; close=${rest%%|*}; secs=${rest#*|}
  [ "$(fc_json "d['sitting'], d['stop'], d['state']" | tr -d "(),'")" = "$S $stop waiting" ] || fail "$S: $(fc_json "d['sitting'], d['stop'], d['state']")"
  [ "$close" = - ] && close=''
  [ "$(fc_json "d['closing']")" = "$close" ] || fail "$S ends '$(fc_json "d['closing']")', not '$close'"
  got=$(fc_json "'|'.join(x['id']+':'+x['kind']+':'+x['title']+':'+','.join(a['label'] for a in x['acts']) for x in d['sections'])")
  [ "$got" = "$secs" ] || fail "$S holds
  $got
not the spec's
  $secs"
  [ -n "$(fc_json "d['ready']")" ] || fail "$S has no ready phrase"
  case $S in design-lines) r='The points where the drawings and the requirements disagree are ready' ;; consolidation) r='The changes to the requirements are ready' ;; stages-own) r='A question about the stages is ready' ;; *) r='' ;; esac; [ -z "$r" ] || [ "$(fc_json "d['ready']")" = "$r" ] || fail "$S is ready as: $(fc_json "d['ready']")"
  nalone=$(fc_json "sum(1 for x in d['sections'] if x['kind']=='alone' for i in x['items'] if not i['alone'])"); [ "$nalone" = 0 ] || fail "$S: $nalone items of an alone section not asked on their own"
  fc_run end "$S"; [ "$RC" = 0 ] || fail "end $S refused: $OUT"
  [ "$(fc_stand "d['stops'][$stop - 1]['state']")" = here ] || fail "ending $S closed stop $stop"
  [ "$(fc_stand "d['stops'][$stop - 1]['sitting']")" = True ] || fail "the standing says stop $stop has no sitting"
  cp ".vid/face/sitting.json" "sit.$S"
done
# a later stop's sitting on disk is never replaced by an earlier stop's (S1)
cp .vid/face/sitting.json last
fc_run write design-lines lines.design-lines; [ "$RC" = 0 ] || fail "a write behind the map did not exit 0: $OUT"
cmp -s last .vid/face/sitting.json || fail 'design-lines replaced the stop-9 sitting on disk'
rm -f .vid/face/sitting.json   # the refusals below in a project with no sitting
j() { python3 -c "import json; d=json.load(open('sit.$1')); print($2)"; }
it() { echo "[i for x in d['sections'] if x['id']=='$1' for i in x['items'] if i['id']=='$2'][0]"; }
# what is asked on its own
[ "$(j design-gaps "$(it brief-only S-04)['alone']")" = True ] || fail 'a gap recommended "Leave it out" is not asked on its own'
[ "$(j design-gaps "$(it brief-only S-05)['alone'], $(it brief-only S-05)['preset']" | tr -d "(),'")" = 'False draw' ] || fail "a gap recommended \"Draw it\": $(j design-gaps "$(it brief-only S-05)")"
[ "$(j tests "$(it look ROW-0009)['alone']")" = True ] || fail 'an entry of "Look here first" recommended "Remove it" is not asked on its own'
[ "$(j tests "$(it look ROW-0007)['alone'], $(it look ROW-0007)['preset']" | tr -d "(),'")" = 'False keep' ] || fail "an entry recommended \"Keep it\": $(j tests "$(it look ROW-0007)")"
[ "$(j tests "$(it kinds K1)['preset']")" = keep ] || fail 'a kind of failure does not start at Keep it'
for s in stages-own; do
  [ "$(j "$s" "[i['choices'] for x in d['sections'] for i in x['items']]")" = "[['Yes', 'No']]" ] || fail "$s is not answered Yes or No: $(j "$s" "[i['choices'] for x in d['sections'] for i in x['items']]")"
done
[ "$(j technical "$(it access X1)['detail']")" = "['Name the way only. Never type a password, a key or a token here.']" ] || fail "the access item does not carry its fixed line: $(j technical "$(it access X1)['detail']")"
# the two line forms
[ "$(j tests "$(it counted rows)['value']")" = 214 ] || fail 'a figure of the session carries no value'
[ "$(j stages "$(it cuts rung-1)['value']")" = '3 stages, 41 tests in the first' ] || fail 'the cut figure carries no value'
[ "$(j design-approval "$(it alone A1)['choices']")" = "['Yes', 'No']" ] || fail 'a choice under an alone item was not kept'
printf 'section cuts\nitem r | One\nvalue | 1\nsection which\nitem w | Which?\nchoice | One\nsection stages\nitem s1 | Stage 1\nvalue | 12\nempty open | none\nempty findings | none\n' > V
fc_run write stages V; [ "$RC" != 0 ] || fail 'a value outside a figures section was taken'
# the panel draws the words of an item asked on its own under the act `own` alone
! grep '^section	[^	]*	alone	' "$CHECKS/face.sh" | cut -f6 | tr ',' '\n' | grep '+' | grep -v '^own=' || fail 'an item asked on its own takes words under an act the panel does not draw'
# one item at a writing
[ "$(j product "$(it product P1)['choices']")" = "['Yes']" ] || fail 'the whole product is not answered Yes, or what to change'
printf 'section product\nitem a | One?\nitem b | Two?\n' > O; fc_run write product O; [ "$RC" != 0 ] || fail 'product took two items in one writing'
printf 'section alone\nitem stage-0 | Build stage 0 first?\nitem perm | May ViD deploy to the test site?\n' > O
fc_run write stages-own O; [ "$RC" != 0 ] || fail 'stages-own took two items in one writing'
# no sitting asks who makes the design
printf 'section who\nitem D1 | Who makes the design?\nchoice | You\nchoice | ViD\n' > W2
fc_run write design-who W2; [ "$RC" != 0 ] || fail 'a sitting asking who makes the design (design-who) was taken'
[ ! -f .vid/face/sitting.json ] || fail 'a design-who sitting was written'
# a gap, a line or an entry of "Look here first" with neither a recommendation nor recommend | none
printf 'section lines\nitem L1 | Spacing\n' > N
fc_run write design-lines N; [ "$RC" != 0 ] || fail 'a disagreement with no recommendation and no "recommend | none" was taken'
# every section rule face.sh's header lists is carried by at least one section of its table, and the rules its parser
# takes (its `fk == "<name>"` branches) are exactly those its header lists
awk -F'\t' '/A section may carry an eighth column/ { h = 1; next } /^# An act/ { h = 0 }
  h && /^#   [a-z]/ { split($0, w, " "); k = w[2]; sub(/=.*/, "", k); R[k] = 1; n++ }
  $1 == "section" && NF >= 8 { m = split($8, x, ";"); for (i = 1; i <= m; i++) { k = x[i]; sub(/=.*/, "", k); C[k] = 1 } }
  { t = $0; while (match(t, /fk == "[a-z]+"/)) { k = substr(t, RSTART + 7, RLENGTH - 8); P[k] = 1; np++; t = substr(t, RSTART + RLENGTH) } }
  END { if (!n) print "(no rule found in the header)"; if (!np) print "(no rule found in the parser)"
    for (k in R) if (!(k in C)) print "carried by no section: " k
    for (k in R) if (!(k in P)) print "listed, not parsed: " k
    for (k in P) if (!(k in R)) print "parsed, not listed: " k }' "$CHECKS/face.sh" > unused
[ ! -s unused ] || fail "a section rule of face.sh: $(paste -sd ';' unused)"
# --- the yes to the whole product comes alone and last (INIT-FIXES-5 F1, F2)
rm -rf .vid/face .vid/metrics-events .claude; P=lines.product
prod() { rm -f .vid/face/sitting.json; if [ "$1" = codex ]; then set +e; OUT=$(env -u CLAUDECODE -u CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID=th-A sh "$FC/face.sh" write product $P 2>&1); RC=$?; set -e; else fc_run write product $P; fi; }
takes() { prod "$1"; [ "$RC" = 0 ] && [ -f .vid/face/sitting.json ] || fail "$2: the product's sitting is refused in $1: $OUT"; }
no() { prod "$1"; [ "$RC" = 1 ] && [ ! -f .vid/face/sitting.json ] || fail "$2: the product's sitting is written in $1 (exit $RC)"
  [ "$(printf '%s\n' "$OUT" | grep -c 'refused')" = "$3" ] || fail "$2: not $3 line(s) in $1: $OUT"
  for x in $4; do printf '%s\n' "$OUT" | grep -q "write the $x sitting" || fail "$2: it does not say to write the $x sitting: $OUT"; done; }
echo tidied > PRD-HISTORY-2026-12-27.md; takes claude 'outside an init'
echo 'stage name=init state=start session=x at=2026-12-27T00:00:00Z' > .vid/metrics-events
no claude 'the tidying unasked' 1 consolidation; no codex 'the tidying unasked' 1 consolidation
fc_run draft product $P; [ "$RC" = 0 ] || fail "a draft of the product's sitting is refused: $OUT"
h() { git add PRD-HISTORY-*; git commit -qm "$1"; }
h 'the tidied requirements

Ratified with the yes to the whole product'; no codex 'committed with no Owner line' 1 consolidation
git commit -q --amend -m 'the tidied requirements

Owner: "yes, these are right"'; takes codex 'the yes quoted in the commit'; takes claude 'the yes quoted in the commit'
# the newest file of a day is the one with the highest number, whatever its name sorts like
for n in 2 10; do echo "tidied $n" > PRD-HISTORY-2026-12-27-$n.md; done; no codex 'a second tidying, not committed' 1 consolidation
git add PRD-HISTORY-2026-12-27-2.md; git commit -qm 'the second

Owner: "yes"'; no codex 'the newest of three not committed' 1 consolidation
mkdir -p .vid/face; printf '8\tWhat consolidation changed: 2 items, agreed 27 Dec\n' > .vid/face/agreed; takes codex 'agreed at its own sitting'; takes claude 'agreed at its own sitting'
rm -f .vid/face/agreed; echo 'stage name=init state=end session=x at=2026-12-27T00:00:02Z' >> .vid/metrics-events
fc_run write product $P; ! printf '%s\n' "$OUT" | grep -q refused || fail "after init's end the product's sitting is refused: $OUT"
# --- a `settings` sitting that waited when ViD was updated (INIT-FIXES-6 part 9): put away by whatever comes first, its end exits 0, and no answer is recorded
old() { rm -rf .vid/face; mkdir -p .vid/face; sed 's/"sitting":"stages-own"/"sitting":"settings"/; s/"state":"ended"/"state":"waiting"/' sit.stages-own > .vid/face/sitting.json; grep -q '"sitting":"settings"' .vid/face/sitting.json || fail 'the old sitting is not planted'; cp .vid/metrics-events ev; }
gone() { [ "$RC" = 0 ] || fail "$1: exit $RC: $OUT"; [ ! -e .vid/face/agreed ] && cmp -s ev .vid/metrics-events || fail "$1: an answer nobody gave is recorded"; ! grep -q '"sitting":"settings"' .vid/face/*.json || fail "$1: the old sitting still waits"; }
old; OUT=$(sh "$FC/face.sh" waiting 2>&1); RC=$?; [ -z "$OUT" ] || fail "waiting still names the old sitting: $OUT"; gone waiting
old; fc_run end settings; gone 'end settings'; old; fc_run write settings lines.stages-own; gone 'write settings'
sed -i.b '/state=end/d' .vid/metrics-events; old; fc_run write stages-own lines.stages-own; gone 'the next write'; [ "$(fc_json "d['sitting']")" = stages-own ] || fail 'the next sitting is not written'
[ "$(fc_json "d['title']")" = 'A question about the stages' ] || fail "the one question on the stages is called '$(fc_json "d['title']")'"   # part 7
exit 0
