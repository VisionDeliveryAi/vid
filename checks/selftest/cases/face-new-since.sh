#!/bin/sh
# Purpose: selftest case — what is new since the last approval (PA3-FIXES R2). The fixture's PRD is committed and its ratification
# recorded with that commit; then requirements are added and reworded, and the session names none of them. Convicts unless pause 3 lists
# each with what it rests on: first the one no answer of the person's says, called ViD's own judgement (an answer ViD proposed, or gave under
# a delegation, is none), then the new, then the changed; the answers as ViD restated them, said to be ViD's words and in no quotation marks (LAST-FIXES-22, 6), two at most and how many more, the answers since the last
# approval first; unless a rule from an answer, and one from the person's own description, is never called ViD's judgement; unless a rule not
# reworded stays out, one the session names comes last, once; unless a new mark on the answer a reworded rule cites silences nothing; and
# unless a last approval whose commit is gone is said. Env: CHECKS.
# selftest-reads: the files skills/vid-create-prd/SKILL.md, skills/vid-view/TEXTS.md — the two texts, where skills/ is there
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "face-new-since: $*" >&2; exit 1; }
. "$CHECKS/selftest/fixtures/face.sh"
git add PRD.md && git commit -qm 'the PRD as approved'; sha=$(git rev-parse --short=12 HEAD)
w() { rm -f .vid/face/sitting.json; fc_run write pause-3 l; [ "$RC" = 0 ] || fail "$1 refused: $OUT"; }
P="[i for x in d['sections'] if x['id']=='plain' for i in x['items']]"; ids() { fc_json "' '.join(i['id'] for i in $P)"; }; note() { fc_json "[i['detail'][0] for i in $P if i['id']=='$1'][0]"; }
is() { [ "$(note "$1")" = "$2" ] || fail "$1 says: $(note "$1")"; }
sed 's/^plain-changed .*/plain-changed none/' lines.pause-3 > l
awk -v l="- 2026-11-16 — gap answers — $sha" '
  /^## Ratifications/ { print; print ""; print l; next }
  /^REQ-006 / { sub(/up to ten saved searches/, "up to ten saved searches at once") }
  /^REQ-010 / { sub(/source: thesis/, "source: thesis, A-001, A-003, A-010"); sub(/backed up daily/, "backed up every day") }
  /^REQ-011 / { sub(/serves: operators/, "serves: the operators") }
  /^A-003 / { $0 = $0 " | importance: priority" }
  { print }
  /^REQ-020 / { t = " | functional | T1 | "; u = " | fail-if: it does not | serves: trust | authority: authoritative | source: "; v = " | phase: pilot | feature: FEAT-01 | plain: "
    print "REQ-030" t "A paused search sends nothing." u "§9 table, A-010" v "A search that is paused sends no mail."
    print "REQ-031" t "A digest is kept thirty days." u "A-011" v "A digest stays readable for 30 days."
    print "REQ-032" t "A digest names its search." u "seed" v "Each mail says which search it is for."
    print "REQ-033" t "A digest opens in under a second." u "A-012, SRC-DATA-010" v "A mail opens quickly." }
  /^A-009 / { print "A-010 | human | 2026-11-17 | Q: may a search be paused? | A: yes, and it then sends nothing | settles: REQ-030"
    print "A-011 | model_proposed | 2026-11-17 | Q: how long is a digest kept? | A: thirty days | settles: REQ-031"
    print "A-012 | human | 2026-11-17 | Q: how fast? | A: as ViD thinks | settles: REQ-033 | delegated: yes" }' PRD.md > X; mv X PRD.md
w 'pause 3'
[ "$(ids)" = 'REQ-031 REQ-033 REQ-006 REQ-030 REQ-032 REQ-010' ] || fail "listed, in this order: $(ids)"
is REQ-030 "New since your last approval. ViD wrote it from your answer, here in ViD's words: yes, and it then sends nothing"
for r in REQ-031 REQ-033; do is $r "New since your last approval. ViD's own judgement: no answer of yours says this."; done
is REQ-006 "Changed since your last approval. ViD's own judgement: no answer of yours says this."
is REQ-032 'New since your last approval. ViD wrote it from your own description.'
is REQ-010 "Changed since your last approval. ViD wrote it from your answers, here in ViD's words: yes, and it then sends nothing; per search — combined digests bury the niche searches; and 1 more"
[ "$(fc_json "[len(i['detail']) for i in $P]")" = '[2, 2, 2, 2, 2, 2]' ] && fc_json "$P[3]['detail'][1]" | grep -q '^The rule: A paused search sends nothing' || fail 'the rule does not stand under each'
sed 's/^plain-changed .*/plain-changed REQ-005 REQ-010/' lines.pause-3 > l; w 'with two named'
[ "$(ids)" = 'REQ-031 REQ-033 REQ-006 REQ-030 REQ-032 REQ-010 REQ-005' ] || fail "with two named: $(ids)"
# a table is part of the statement: changed alone, it is listed and shown; an answer with a tab in it stands whole
git reset -q --hard; awk '/^grammar:/ { print; print "detail: normal"; next } /^REQ-010 / { $0 = $0 " | table: a store is lost -> the last copy is used" } { print }' PRD.md > X; mv X PRD.md; git commit -qam 'with a table'; sha=$(git rev-parse --short=12 HEAD); tab=$(printf '\t')
awk -v l="- 2026-11-18 — gap answers — $sha" -v t="$tab" '/^## Ratifications/ { print; print ""; print l; next } /^REQ-010 / { sub(/last copy is used/, "loss is told"); sub(/source: thesis/, "source: A-001") } /^A-001 / { sub(/A: per search — /, "A: per search," t "but ") } { print }' PRD.md > X; mv X PRD.md
sed 's/^plain-changed .*/plain-changed none/' lines.pause-3 > l; w 'a table'; [ "$(ids)" = REQ-010 ] && fc_json "$P[0]['text']" | grep -q 'table: a store is lost -> the loss is told$' || fail "a changed table is not listed, or not shown: $(ids) $(fc_json "$P")"
is REQ-010 "Changed since your last approval. ViD wrote it from your answer, here in ViD's words: per search, but combined digests bury the niche searches"
sed 's/^plain-changed .*/plain-changed REQ-005 REQ-010/' lines.pause-3 > l; sed "s/$sha/0123456789ab/" PRD.md > X; mv X PRD.md; w 'its commit gone'; [ "$(ids)" = 'REQ-005 REQ-010' ] || fail "its commit gone: $(ids)"
printf '%s' "$OUT" | grep -q 'what is new since the last approval is not listed: ' || fail "nothing says that it is not listed: $OUT"
# LAST-FIXES-22, 7: what a changed decision was is what the owner had said or agreed, in both texts that have it written
S=$CHECKS/../skills; [ ! -d "$S/vid-create-prd" ] || for f in vid-create-prd/SKILL.md vid-view/TEXTS.md; do tr '\n' ' ' < "$S/$f" | tr -s ' ' | grep -qF "what the owner had said or agreed, never a draft of ViD's" || fail "$f lets a draft of ViD's stand as what it was"; done
echo 'face-new-since: ok'
