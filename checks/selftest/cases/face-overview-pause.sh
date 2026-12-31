#!/bin/sh
# Purpose: selftest case — pause 2 with the overview (INIT-PHASES R10, R11, R12, section 7). Where the page can be made, the section `plain` holds the critical trade-offs in full, by feature, and each
# requirement with no current choice; one line says how many more are on the page, and the closing line claims no more than was shown. Where it cannot be made, or there is no OVERVIEW.md, the sitting
# holds every sentence and today's closing line. The interview asks the big decisions first; the sittings `architecture` and `product` are written, for the panel and, in Codex, as a page; and `steps`
# prints after each the work that comes next, the holding text of the design before the system's step. The six phases on the page while a corrected drawing is asked at stop 9 and while the tidied requirements
# are asked at stop 8: the phase asked is the sitting's, and no settled phase is taken back (INIT-FIXES-5 F3). Env: CHECKS.
# selftest-reads: the files skills/vid-create-prd/SKILL.md — the item of pause 2 that says how the features stand in the chat
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; cd "$T"
unset VID_CALLER CODEX_THREAD_ID CLAUDECODE 2>/dev/null || true
. "$CHECKS/selftest/fixtures/face.sh"
fail() { echo "face-overview-pause: $*" >&2; printf '%s\n' "${OUT:-}" >&2; exit 1; }
[ -d "$CHECKS/../templates/overview-page" ] && ln -s "$CHECKS/../templates" "$T/templates" || { mkdir -p .vid/pages/overview; for f in index.html app.js app.css; do echo page > .vid/pages/overview/$f; done; }
ITEMS='[s for s in d["sections"] if s["id"]=="plain"][0]["items"]'
every() { [ "$RC" = 0 ] || fail "$1: the sitting is not written"; [ "$(fc_json 'd["closing"]')" = 'With these rulings, I approve the plain sentences.' ] || fail "$1: not today's closing line"; [ "$(fc_json "len($ITEMS)")" = 11 ] || fail "$1: not every sentence"; }
# the big decisions come first, each asked by itself
printf 'section big\nitem D1 | Who pays?\ndetail | ViD plans: the reader\nrecommend | The reader\nchoice | The reader\nchoice | The advertiser\n' > l; grep -v '^empty big' lines.interview >> l; fc_run write interview l
[ "$RC" = 0 ] && [ "$(fc_json 'd["sections"][0]["id"]+" "+d["sections"][0]["kind"]')" = 'big alone' ] || fail 'the big decisions are not first'
grep -v '^empty big' lines.interview > l; fc_run write interview l; [ "$RC" != 0 ] || fail 'an interview without a word on the big decisions is written'
fc_run write pause-2 lines.pause-2; every 'no OVERVIEW.md'
trade() { printf '\n## choice %s\nkind: trade\nquestion: %s\nplanned: P%s\ngives: G%s\nother: O%s\nbetter: B%s\nwrong: W%s\nharm: %s\nundo: no\noften: daily\nreaders: %s\nof: %s\n' "$1" "$2" "$3" "$3" "$3" "$3" "$3" "$4" "$5" "${1%% *}"; }
clear() { for i; do printf '\n## choice %s\nkind: clear\nof: %s\n' "$i" "$i"; done; }
{ printf '# Digest — the texts for people\n\n## product\nname: Digest\nline: One mail a day.\n\n## feature F1\nname: The daily mail\nsays: New jobs each day.\nof: FEAT-01\n\n## feature F2\nname: Finding and leaving\nsays: You find, and you leave.\nof: FEAT-02\nof: FEAT-03\n'
  trade REQ-003 'Do we read \"synonyms\" at all?' 3 serious one; trade REQ-001 'One mail for each search?' 1 serious both; trade 'REQ-001 #2' 'Only new jobs?' 2 annoying both
  trade REQ-010 'How old may a backup be?' 4 small both; clear REQ-002 REQ-006 REQ-011 REQ-012 INV-001; } > OVERVIEW.md
sh "$CHECKS/overview.sh" owed > owed; sed -n 's/.* | of: \(.*\) \([0-9a-f]\{12\}\)$/\1	\2/p' owed | sort -u > of
awk -F'\t' 'NR == FNR { h[$1] = $2; next } /^of: / && (substr($0, 5) in h) { print $0 " " h[substr($0, 5)]; next } { print }' of OVERVIEW.md > o; mv o OVERVIEW.md
# REQ-005 and INV-002 have no choice; REQ-020 waits on an open question
fc_run write pause-2 lines.pause-2; [ "$RC" = 0 ] || fail 'the sitting is not written with an overview'
[ "$(fc_json "' '.join(i['id'] for i in $ITEMS)")" = 'REQ-001 REQ-003 REQ-005 INV-002 REQ-020 on-the-page' ] || fail "the items: $(fc_json "' '.join(i['id'] for i in $ITEMS)")"
fc_json "json.dumps($ITEMS)" > items; for w in 'Feature: The daily mail' 'ViD plans: P1' 'Gives up: G1' 'Another way: O1' 'Better at: B1' 'If the plan is wrong for you: W1' 'cannot be undone' 'one of two readers calls it critical'; do grep -qF "$w" items || fail "a critical trade-off without: $w"; done
[ "$(fc_json "$ITEMS[-1]['text']")" = '2 more trade-offs, 5 clear decisions, on the page' ] || fail "how many more: $(fc_json "$ITEMS[-1]['text']")"
[ "$(fc_json 'd["closing"]')" = 'I approve the features as shown. 2 choices were put in front of me; the other 7 are on the page.' ] || fail "the closing line: $(fc_json 'd["closing"]')"
# a page that cannot be made: every sentence
rm -rf .vid/pages/overview; mkdir -p .vid/pages; echo x > .vid/pages/overview; fc_run write pause-2 lines.pause-2; every 'a page that cannot be made'; printf '%s\n' "$OUT" | grep -q 'the overview was not made' || fail 'the failure is not said'; rm -f .vid/pages/overview
# what the script itself says under a choice and under a sensitive requirement, with no name of ViD's (RUN-FIXES-22, repair 4). A choice under two items that must never break and one more, one
# under one that must never break alone, one under two others, one under nothing; a sensitive requirement that rests on a choice; a risk accepted
( mkdir n; cp PRD.md n/; cp lines.pause-2 n/; cp -R .face-checks n/; cd n; git init -q .; mkdir -p .vid; FC=$PWD/.face-checks
  printf '%s\n' '#!/bin/sh' 'case " $* " in *" --pause "*) sh "'"$CHECKS"'/prd.sh" "$@" | awk '"'"'/^new ViD decisions/ { print "new ViD decisions (not yet shown): 4"' \
    'print "  A-101 | s | grounds T0 2 · T1 1 · T2 0 (items INV-001 INV-002 REQ-001) | A: first"; print "  A-102 (revised) | s | grounds T0 1 · T1 0 · T2 0 (items INV-001) | A: second"' \
    'print "  A-103 | s | grounds T0 0 · T1 2 · T2 0 (items REQ-001 REQ-002) | A: third"; print "  A-104 | s | grounds T0 0 · T1 0 · T2 0 (items none) | A: fourth"; skip = 1; next }' \
    '/^sensitive / { print "sensitive (x): 1"; print "  REQ-006 | T2 | DIM-consent, DIM-data-integrity | rests on A-101, A-102"; skip = 1; next } /^[^ ]/ { skip = 0 } !skip { print }' \
    'END { print "serious risks the owner accepted: 1"; print "  N-1 | REQ-001 | the machine stops -> a mail is lost | A-120 (both)" }'"'"' ;; *) exec sh "'"$CHECKS"'/prd.sh" "$@" ;; esac' > prd-named; rm -f .face-checks/prd.sh; cp prd-named .face-checks/prd.sh
  fc_run write pause-2 lines.pause-2; [ "$RC" = 0 ] || fail 'the sitting with the four choices is not written'
  dt() { fc_json "' / '.join([i for s in d['sections'] if s['id']=='$1' for i in s['items'] if i['id']=='$2'][0]['detail'])"; }
  eqd() { [ "$(dt "$1" "$2")" = "$3" ] || fail "$2: $(dt "$1" "$2")"; }
  eqd decisions A-101 '3 requirements rest on it, 2 of them must never break'; eqd decisions A-102 '1 requirement rests on it, and it must never break / revised since it was shown'
  eqd decisions A-103 '2 requirements rest on it'; eqd decisions A-104 ''; eqd sensitive REQ-006 "Rests on a choice of ViD's, not on an answer of yours"; eqd sensitive N-1 'A serious risk you accepted'
  ! fc_json "'\n'.join(l for s in d['sections'] if s['id'] in ('decisions','sensitive') for i in s['items'] for l in i['detail'])" | grep -E '(^|[^A-Za-z])(A-|T[0-2]|DIM-|REQ-|INV-)' >&2 || fail 'a name of ViD in a detail line' ) || exit 1
# the two new sittings, for the panel and as a page
printf 'section choices\nitem T1 | Where are the pages made?\ndetail | ViD plans: on the server\nrecommend | On the server\nchoice | On the server\nchoice | In the browser\nempty findings | nothing changed\n' > lines.architecture
printf 'section product\nitem P1 | This is the product. Shall ViD record it?\nrecommend | Yes\n' > lines.product
for s in architecture product; do for h in panel codex; do set +e
    if [ $h = codex ]; then OUT=$(env -u CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID=th-A sh "$FC/face.sh" write $s lines.$s 2>&1); else OUT=$(CLAUDE_CODE_SESSION_ID=sess-A sh "$FC/face.sh" write $s lines.$s 2>&1); fi; RC=$?; set -e
    [ "$RC" = 0 ] && [ "$(fc_json 'd["sitting"]')" = $s ] || fail "$s is not written ($h)"
    [ $h = panel ] || [ ! -d "$CHECKS/../templates/overview-page" ] || grep -q 'Shall ViD record it\|Where are the pages made' .vid/face/page.html || fail "$s has no page in Codex"; done; done
[ "$(fc_json 'len(d["sections"][0]["items"])')" = 1 ] || fail 'product: not one item'
# the phases of the page: a corrected drawing at stop 9, the tidied requirements at stop 8 and 9, and the test list at its own stop (INIT-FIXES-5 F3)
phases() { [ -d "$CHECKS/../templates/overview-page" ] || return 0; fc_run write "$2" l; [ "$RC" = 0 ] || fail "$1: $2 is not written"; sh "$CHECKS/overview.sh" page > pg 2>&1 || { cat pg >&2; fail "$1: no page"; }
  got=$(sed -n 's/.*"phases":\[\([^]]*\)\].*"ask":{[^}]*"phase":\([0-9]*\)}.*/\1 \2/p' .vid/pages/overview/data.js | tr -d '"'); [ "$got" = "$3" ] || fail "$1: the phases are $got, not $3"; }
mkdir -p design; touch BASELINE.md ARCHITECTURE.md; rm -f .vid/face/sitting.json
printf 'stage name=init state=start session=x at=2026-01-01T00:00:00Z\nstage name=design state=end session=x at=2026-01-01T00:00:01Z\n' > .vid/metrics-events
printf 'section changes\nitem C1 | Two requirements merged\nempty alone | none\n' > l; phases 'the tidying at stop 8' consolidation 'done,done,done,done,asks,coming 5'
rm -f .vid/face/sitting.json; printf 'section counted\nitem rows | Tests\nvalue | 3\nempty look | none\nempty kinds | none\nempty alone | none\n' > l; phases 'the test list' tests 'done,done,done,asks,coming,coming 4'
echo 'stage name=test-inventory state=end session=x at=2026-01-01T00:00:02Z' >> .vid/metrics-events
printf 'section decides\nitem P1 | The design decides\nempty findings | none\nempty alone | none\n' > l; phases 'a corrected drawing at stop 9' design-approval 'done,done,asks,done,work,coming 3'
printf 'section changes\nitem C1 | Two requirements merged\nempty alone | none\n' > l; phases 'the tidying at stop 9' consolidation 'done,done,done,done,asks,coming 5'
# the yes to the tidying is in: what is worked on next is the whole product, never "coming" (INIT-FIXES-6 part 7)
( sed -i.b '/^stage name=test-inventory/d' .vid/metrics-events; phases 'the tidying asked again' consolidation 'done,done,done,done,asks,coming 5'
  fc_run end consolidation; printf '8\tWhat consolidation changed: 1 item, agreed 27 Dec\n' > .vid/face/agreed; sh "$CHECKS/overview.sh" page > pg 2>&1 || fail 'no page after the yes'
  [ ! -d "$CHECKS/../templates/overview-page" ] || grep -q '"phases":\["done","done","done","done","work","coming"\]' .vid/pages/overview/data.js || fail 'after the yes to the tidying the whole product is not worked on' ) || exit 1
rm -f .vid/face/sitting.json .vid/face/agreed; rm -rf design BASELINE.md ARCHITECTURE.md
[ -d "$CHECKS/../skills" ] || exit 0
# the chat says each critical trade-off whole, and ends with the closing words (INIT-TRY-FIXES T5): the skill names the parts that the sitting holds, above
awk '/^6\. the features, exactly as/ { o = 1 } /^7\. the scorecard/ { o = 0 } o' "$CHECKS/../skills/vid-create-prd/SKILL.md" | tr '\n' ' ' | tr -s ' ' > st
for w in 'each with what is planned, what it gives up, the other way and what that is better at' "ends with the sitting's \`closing\`, word for word"; do grep -qF "$w" st || fail "pause 2 in the chat, without: $w"; done
order() { s=$1; shift; : > st; p=1; while sh "$CHECKS/face.sh" steps "$s" $p > st1 2>&1; do cat st1 >> st; p=$((p + 1)); done; n=0; for h; do m=$(grep -nF "$h" st | head -n 1 | cut -d: -f1); [ -n "$m" ] && [ "$m" -gt "$n" ] || fail "steps $s: '$h' is missing or out of order"; n=$m; done; }
echo 'stage name=init state=start session=x at=2026-01-01T00:00:00Z' > .vid/metrics-events
order technical '## 2. ' '## 3. ' '## 3b. ' '## 4. '
order design-approval '## 3b. '; ! grep -q '^## 4. Phase C' st || fail 'after the design the test list comes before the system'
order architecture '## 4. ' 'vid-test-inventory'; order consolidation '## 6. ' '## 6b. ' '## 6c. ' '### Reviews converge'; ! grep -q '^## 7. ' st || fail 'the spec commit is printed before the yes to the product'
order product '## 7. ' 'vid-stage'
