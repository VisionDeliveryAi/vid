#!/bin/sh
# Purpose: selftest case — the place an answer led to (LOCAL-APP-SPEC R7, case 13). Each kind of change is made in the spec's files and turned into the page's data by ViD's own script;
# the page, inside the app, compares the plan before and after the answer and tells the window around it one place: a requirement its feature, an answer its decision, a drawing its place in the walk, a module or
# a technical decision the architecture, the tests alone the architecture while the final product is still coming, and the final product after, the stages and their steps the stages; several of one part that part; several parts none, or the page of what ViD asks. Nothing, a text written again, numbers
# that follow from another change, and two answers before one comparison: none. Without the app it tells nothing. Env: CHECKS.
# selftest-reads: the files templates/overview-page/app.js — the page's own script, run on a stand-in for a browser
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-place: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in overview-toy overview-live; do . "$CHECKS/selftest/fixtures/$f.sh"; done; [ -n "$JS" ] || { echo 'overview-place: nothing here runs the page' >&2; exit 77; }
ov_toy "$T/toy"; O=.vid/pages/overview
printf '<section data-state="default">in</section>\n' > 'design/screens/S01 Home.dc.html'; printf '<section data-state="notes">list</section>\n' > 'design/screens/S01 Notes.dc.html'; g add -A; g commit -qm 'two drawings'; ov_fill; g commit -qam 'texts for people'; ov page; cp -R $O "$T/first"
printf 'run: active\n\n## The plan\n\n```vid-plan\nstage 1 | the basics\n  step S01 | name: the frame | modules: app/pages | builds-on: - | rows: ROW-001 ROW-002\n```\n' > "$T/block"
# step <name> <place|-> <words> <updated>: the page made now, what it must say after the answer
: > "$T/steps"; sub() { sed "$2" "$1" > "$T/x"; ! cmp -s "$T/x" "$1" || fail "nothing to change in $1: $2"; cat "$T/x" > "$1"; }
step() { g add -A; g commit -q --allow-empty -m "$1"; ov page; [ "$RC" = 0 ] || fail "$1: no page"; mkdir -p "$T/s/$1"; cp $O/data.js $O/stamp.js "$T/s/$1/"; printf 'step("%s", %s, "%s", %s);\n' "$1" "$([ "$2" = - ] && echo null || echo "\"$2\"")" "$3" "$4" >> "$T/steps"; }
none() { step "$1" - '' false; }; again() { ov owed; ! grep -q ' | of: .* [0-9a-f]\{12\}$' "$T/out" || ov_fill; [ -s OVERVIEW.md ] || fail "$1: the texts are gone"; none "$1"; }
none nothing
sub PRD.md '/^REQ-003 /s/up to three tags/up to four tags/'; step requirement features/1 'Product features › Notes' true; again described
sub PRD.md 's/with a password, and nothing else/with a password alone/'; step answer decisions/0 'Big decisions › How do people sign in?' true; again 'decision described'
awk '/^## decision D2/ { d = 1 } { print } d && /^of: A-003/ { print "of: A-005"; d = 0 }' OVERVIEW.md > "$T/x"; cat "$T/x" > OVERVIEW.md; ov_fill; step 'one more answer behind it' decisions/1 'Big decisions › Do older texts stay?' true
echo '<!-- x -->' >> 'design/screens/S01 Notes.dc.html'; step drawing design/walk/1 'Design › Your notes' true; again 'drawing described'
p=$(sed -n 's/^picture S01 \/ notes | .* | //p' "$T/out"); [ -n "$p" ] || { ov page; p=$(sed -n 's/^picture S01 \/ notes | .* | //p' "$T/out"); }; echo png > "$p"; none 'its picture is made'
echo '<!-- y -->' >> 'design/screens/S01 Notes.dc.html'; g commit -qam y; ov_fill; step 'drawn and described in one answer' design/walk/1 'Design › Your notes' true
sub OVERVIEW.md 's/^text: You type your password\.$/text: You type it once./'; step 'the text of a place' design/walk/0 'Design › The way in' true
sub ARCHITECTURE.md 's/| who may |/| who may read |/'; step module architecture Architecture true; again 'module described'
sub DECISIONS.md 's/why: speed/why: it is faster/'; step technical architecture Architecture true; again 'technical described'
sub INVENTORY.md '/^ROW-002 /{p;s/ROW-002/ROW-007/;}'; step tests final 'Final product' true
sub INVENTORY.md '/^ROW-002 /{p;s/ROW-002/ROW-009/;}'; step 'tests, the final product still coming' architecture Architecture true; sub "$T/s/tests, the final product still coming/data.js" 's/"phases":\["done","done","done","done","done","done"\]/"phases":["done","done","done","asks","coming","coming"]/'
sub STAGES.md 's/^STAGE-2 | sharing/STAGE-2 | sharing with a friend/'; step stage stages Stages true; again 'stage described'
cat "$T/block" > .vid/RUN-STATE.md; step steps stages Stages true
sub PRD.md '/^REQ-003 /s/four tags/five tags/;/^REQ-001 /s/twelve/ten/'; step 'two features' features 'Product features' true; again 'both described'
sub INVENTORY.md '/^ROW-003 /{p;s/ROW-003/ROW-008/;}'; sub PRD.md '/^REQ-003 /s/five tags/six tags/'; step 'a requirement and its tests' features/1 'Product features › Notes' true; again 'and described'
sub PRD.md '/^REQ-003 /s/six tags/seven tags/'; sub STAGES.md 's/with a friend/with one friend/'; none 'two parts'; again 'two parts described'
# a second change before the first is described; a feature whose words went out of date, its drawing as it was; a requirement in another stage; a new feature no stage holds, then its stage
sub DECISIONS.md 's/it is faster/it is much faster/'; step 'technical once more' architecture Architecture true; sub DECISIONS.md 's/made on the server/made on one server/'; step 'and again' architecture Architecture true; again 'both technical described'
sub PRD.md 's/^FEAT-01 | G1 | signing in$/& by mail/'; none 'words of a feature'; again 'words described'
sub STAGES.md '/^split: /d'; step 'another stage' stages Stages true; again 'other stage described'
sub PRD.md 's/^FEAT-03 | G2 | sharing$/&\nFEAT-04 | G2 | printing/; /^REQ-006 /s/FEAT-02/FEAT-04/'; none 'a feature in no stage'; [ "$(ov_flat && ov_get parts.0.unread)" = 1 ] || fail 'the stages are read all the same'; again 'no stage described'; sub STAGES.md '/^STAGE-2 |/s/FEAT-03/FEAT-03 FEAT-04/'; step 'its stage' stages Stages true; again 'its stage described'
# what waits on the person is set in the page's data, as a sitting would
sub PRD.md '/^REQ-003 /s/seven tags/eight tags/'; sub STAGES.md 's/with one friend/with a friend/'; step 'two parts, asked' stages Stages true; again x; mkdir "$T/s/asked"; cp $O/stamp.js "$T/s/asked/"
for d in 'two parts, asked' asked; do [ -f "$T/s/$d/data.js" ] || cp "$T/s/x/data.js" "$T/s/$d/data.js"; done; q=6; for d in 'two parts, asked' asked; do sed "s/\"phases\":\[/\"ask\":{\"title\":\"A sitting\",\"count\":1,\"phase\":$q},&/" "$T/s/$d/data.js" > "$T/x"; cat "$T/x" > "$T/s/$d/data.js"; q=5; done
s=$(($(ov_flat && ov_get made.stamp) + 9)); sed "s/\"stamp\":[0-9]*/\"stamp\":$s/" "$T/s/asked/data.js" > "$T/x"; cat "$T/x" > "$T/s/asked/data.js"; printf 'window.OVERVIEW_STAMP={"version":4,"stamp":%s};\n' "$s" > "$T/s/asked/stamp.js"; echo 'step("asked", "final", "Final product", false);' >> "$T/steps"
rm -rf "$O"; cp -R "$T/first" $O
D="const S = '$T/s/'; let n = 0; const step = (d, place, words, updated) => { DIR = S + d; GOT.length = 0; const at = location.hash; send({vid: 'look'}); send({vid: 'ended', answer: 'a' + ++n}); eq(d, GOT, [{vid: 'place', answer: 'a' + n, place, words, updated}]); eq(d + ', the page stays', location.hash, at); };"
ov_live "$D
$(cat "$T/steps")
send({vid: 'go', place: 'design/walk/1'}); eq('go', [location.hash, \$('h1').textContent], ['#design/walk/1', 'Your notes']); send({vid: 'go', place: 'decisions/9'}); eq('a place that is gone', \$('h1').textContent.trim(), 'Big decisions');
send({vid: 'go', place: 'constructor'}); eq('no place at all', \$('h1').textContent, 'Toy Notes'); GOT.length = 0; fire('message', {data: {vid: 'ended', answer: 'z'}, source: {}, origin: 'http://else.test'}); tick(); eq('another window', GOT, []);
// how things stand in the chat (APP-WORKING-SPEC W8): from the app alone, only what is shown, and the page tells nothing
const was = \$('.rail').textContent; fire('message', {data: {vid: 'now', is: 'still'}, source: {}, origin: 'http://else.test'}); send({vid: 'now', is: 'odd'}); eq('nobody else says how things stand', \$('.rail').textContent, was); send({vid: 'now', is: 'still'}); eq('the app does', [/ViD asks you|ViD is working on it/.test(\$('.rail').textContent), GOT.length], [false, 0]); send({vid: 'go', place: ''}); eq('nor at Home', /ViD asks you/.test(\$('main').textContent), false);" '?app#features'
# two answers before one comparison: the second ends while the page still waits on an enlarged picture. The picture itself stands in the data
mkdir "$T/s/two"; cp "$T/s/requirement/stamp.js" "$T/s/two/"; for d in "$T/first:$O" "$T/s/requirement:$T/s/two"; do sed 's/"screen":{"name":"S01 \/ default"/&,"img":"img\/x.png"/g' "${d%%:*}/data.js" > "${d#*:}/data.js"; done
ov_live "press('[data-zoom]'); DIR = '$T/s/two'; send({vid: 'ended', answer: 'a'}); eq('a picture is enlarged', GOT, []); send({vid: 'ended', answer: 'b'}); press('[data-close]'); eq('two answers', GOT, [{vid: 'place', answer: 'b', place: null, words: '', updated: false}]);" '?app#design/walk/0'
# a picture that is not in the walk: its feature's words alone went out of date, then its drawing
sed 's/"walk":\[.*\],"screens"/"walk":[],"screens"/' "$T/first/data.js" > $O/data.js; ov_live "let n = 0; const go = (d, f, x) => { const o = JSON.parse(JSON.stringify(DATA || OVERVIEW)); f(o.parts[0].features[0]); o.made.stamp += 9; DATA = o; GOT.length = 0; send({vid: 'ended', answer: ++n}); eq(d, GOT.map(g => g.place), [x]); };
go('the words', f => { f.stale = 1; f.noteAgain = 1; delete f.note; }, null); go('described', f => { delete f.stale; delete f.noteAgain; f.note = 'Seen first.'; }, null); go('the drawing', f => { f.noteAgain = 1; delete f.note; }, 'design/0');" '?app#design'
cp "$T/first/data.js" $O/data.js; ov_live "DIR = '$T/s/requirement'; send({vid: 'ended', answer: 'a'}); eq('without the app', GOT, []); front(); eq('it comes by itself', \$\$('.rail .just').length, 1);" '#features'
exit 0
