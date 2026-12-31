#!/bin/sh
# Purpose: selftest case — sentences of ViD's texts that a run showed missing (PA3-FIXES R3, R8, R9, D1, D3). Convicts unless: vid-design, in its part
# on the brief, keeps how the product is tested while it is built out of the drawings and the brief; skills/CODEX.md has what needs the
# person's permission run as the plain command; vid-create-prd's size sentence says how many requirements ViD reviews well, and names no
# batches; it gives a judged number its comparison with a person's judgement in those words; it says of a message
# that arrives during the work that it is a remark; vid-stage tries smaller stages than it recommends; and a sitting shows no figure of batches, and
# the scorecard's counted figures in words, without the empty ones. Env: CHECKS.
# selftest-reads: the files skills/vid-design/SKILL.md, skills/CODEX.md, skills/vid-create-prd/SKILL.md, skills/vid-stage/SKILL.md — the texts it reads by name
set -eu
fail() { echo "run-learned-texts: $*" >&2; exit 1; }
S=$CHECKS/../skills; [ -f "$S/CODEX.md" ] || { echo 'needs the skills beside checks/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
flat() { tr '\n' ' ' | sed 's/ > / /g' | tr -s ' '; }
awk '/^## 1\. /{ o = 1; next } /^## /{ o = 0 } o' "$S/vid-design/SKILL.md" | flat | grep -qF 'How the product is tested while it is built (imitations, test log-ins, live checks, what testing may cost) is never drawn and never goes into the brief; what the product itself does is.' || fail 'vid-design does not keep the tests out of the brief'
grep -qF "What needs the person's permission is run as the plain command, never through a script you wrote." "$S/CODEX.md" || fail 'CODEX.md does not say how a command that needs a permission is run'
flat < "$S/vid-create-prd/SKILL.md" > c; grep -qF 'This PRD holds N requirements. ViD reviews up to about 60 well at a time. Past that,' c && ! grep -qF 'N/30' c || fail 'the size sentence begins otherwise'
grep -qF "\"matched a person's judgement in 12 of 17\"" c && grep -qF "\"not yet compared with a person's\"" c || fail 'a judged number is compared in other words'
M="In ViD's app a message can reach you while you work. It is a remark, never an answer or an approval of what you ask in that turn."; grep -qF "$M" c || fail 'a remark during the work is not told from an answer'
flat < "$S/vid-stage/SKILL.md" | grep -qF 'One of them always has smaller stages than the recommended one, tried and counted; where no stage can be split, the recommended card names the constraint that stops it.' || fail 'vid-stage need not try smaller stages'
. "$CHECKS/selftest/fixtures/face.sh"; fc_run write pause-2 lines.pause-2; [ "$RC" = 0 ] || fail "pause 2 refused: $OUT"
[ "$(fc_json "[i['id'] for x in d['sections'] if x['id']=='size' for i in x['items']]")" = "['demand', 'pilot', 'features', 'largest']" ] || fail "the size shows: $(fc_json "[i['text'] for x in d['sections'] if x['id']=='size' for i in x['items']]")"
V=$(fc_json "' / '.join(i['text'] + ': ' + i['value'] for x in d['sections'] if x['id']=='scorecard' for i in x['items'] if i['id'] != 'product-level')")   # a judged line is the session's own words
case $V in *=*|*'demand item'*|*fail-if*|*' -'*) fail "the scorecard shows raw or empty figures: $V" ;; esac; case $V in *'honest: ViD decisions '*'requirements 9'*) ;; *) fail "the scorecard has lost a figure: $V" ;; esac
cp PRD.md .vid/scorecard-previous.md; rm .vid/face/sitting.json; fc_run write pause-2 lines.pause-2; fc_json "[i['value'] for x in d['sections'] if x['id']=='scorecard' for i in x['items'] if i['id']=='faithful'][0]" | grep -qF 'your answers since the previous version: added 0, confirmed 0, changed 0' || fail 'with a previous version, what changed since is not said in words'
echo 'run-learned-texts: ok'
