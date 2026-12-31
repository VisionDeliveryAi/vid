#!/bin/sh
# Purpose: selftest case — the page's files (INIT-PHASES R4, R6, R7, R8, R14; checks/overview.sh page). The page, its data and its code hold no address of the network and
# load nothing but the files beside them; `--if-changed` makes it only when something it shows changed, without a word; a page that cannot be made is one line with its path, said
# once, exit 1, and the old page stays; a picture put where the `picture` line says is shown, asked for no more, and gone when its screen changed. The steps: not planned yet;
# planned, but not known in this folder; the steps, from the plan block. The small sentences that were wrong at their moment, each drawn. While init runs a kept cut is the plan shown, until its folder goes. Two sentences are true for a product that exists already (INIT-FIXES-5 F9). Env: CHECKS.
# selftest-reads: the files templates/overview-page/index.html, templates/overview-page/app.js, templates/overview-page/app.css — the page's files, compared by name; checks/ copied into its scratch folder
set -eu
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
fail() { echo "overview-page: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/overview-toy.sh"
O=.vid/pages/overview; TP=$CHECKS/../templates/overview-page
ov_toy "$T/toy"; ov page; [ "$RC" = 0 ] || fail 'the page'
net() { ! grep -nE '(https?|wss?|ftp)://|//[a-z0-9-]+\.[a-z]|@import|url\(|fetch\(|XMLHttpRequest|sendBeacon|WebSocket|EventSource|import\(' "$@"; }
if [ -d "$TP" ]; then net $O/index.html $O/app.js $O/app.css $O/data.js $O/stamp.js > "$T/net" || { cat "$T/net" >&2; fail 'an address of the network'; }
  for f in index.html app.js app.css; do cmp -s "$TP/$f" $O/$f || fail "$f is not the plugin's"; done; [ "$(grep -o '\(src\|href\)="[^"]*"' $O/index.html | tr '\n' ' ')" = 'href="app.css" src="data.js" src="app.js" ' ] || fail 'the page loads something else'
  for s in 'Not planned yet.' 'Planned. The steps are not known in this folder.' 'Steps as of '; do grep -qF "$s" $O/app.js || fail "the page does not say: $s"; done
  # INIT-LOOK-FIXES L5, L6, by the style sheet: the arrow to what is outside starts from a line as high as the system, both hidden on a narrow window; Close over a picture has a ground, under the pointer too
  css() { tr '}' '\n' < $O/app.css | sed 's/^@media([^)]*){//' | grep -F "$1" | grep -qF "$2" || fail "app.css: no $2 for $1"; }
  css '.sys>div+div::before{' 'top:0;bottom:0'; css '.sys>div+div{position' relative; grep '^@media(max-width:1199px)' $O/app.css | grep -F '.sys>div+div::before' | grep -q 'display:none' || fail 'the line of the arrow stays on a narrow window'
  css 'dialog .btn.two,dialog .btn.two:hover{' 'background:var(--paper);opacity:1'
  echo 'x = "https://a.example"' > "$T/plant"; ! net "$T/plant" > /dev/null || fail 'a planted address is not seen'; fi
sed -n 's/^window\.OVERVIEW_STAMP={"version":4,"stamp":\([0-9]*\)};$/\1/p' $O/stamp.js > "$T/st"; ov_flat || fail 'the data'; [ -s "$T/st" ] && [ "$(cat "$T/st")" = "$(ov_get made.stamp)" ] || fail 'the stamp is not the data'"'"'s'
# made again only when something changed, each time with a newer stamp
q() { cp $O/stamp.js "$T/s1"; ov page --if-changed; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "a call says something: $1"; }
q same; cmp -s $O/stamp.js "$T/s1" || fail 'made again for nothing'; g commit -q --allow-empty -m x; q commit; ! cmp -s $O/stamp.js "$T/s1" || fail 'not made again after a commit'
# the steps
[ "$(ov_get parts.0.steps.state)" = none ] || fail 'steps before any plan'; printf '# PLAN\n' > PLAN.md; g add PLAN.md; g commit -qm plan; q plan; ov_flat; [ "$(ov_get parts.0.steps.state)" = elsewhere ] || fail 'a plan whose steps this folder has not'
printf 'run: active\n\n## The plan\n\n```vid-plan\nstage 1 | the basics\n  step S01 | name: the frame | modules: app/pages | builds-on: - | rows: ROW-001 ROW-002\n  step S02 | name: writing | modules: app/store | builds-on: S01 | rows: ROW-003\nstage 2 | sharing\n  step S03 | name: sharing | modules: app/share | builds-on: S02 | rows: ROW-004\n```\n' > .vid/RUN-STATE.md
q block; ov_flat; [ "$(ov_get parts.0.steps.state) $(ov_get parts.0.steps.list.0.name) $(ov_get parts.0.steps.list.0.tests) $(ov_get parts.0.steps.list.2.stage)" = 'known the frame 2 2' ] || fail 'the steps of the plan block'
ov owed; grep -q '^owed version — no version says steps: planned' "$T/out" || fail 'the plan'"'"'s version is not owed'
# the small sentences, each at its moment (INIT-TRY-FIXES T7): the phases are set in the page's data, and the page drawn
if [ -n "$JS" ]; then cp $O/data.js "$T/data"; ph() { awk -v p="$1" -v a="${2:-}" '{ i = index($0, "\"phases\":["); s = substr($0, i); j = index(s, "]"); print substr($0, 1, i - 1) "\"phases\":[" p "]" a substr(s, j + 1) }' "$T/data" > $O/data.js; }
  no() { ! grep -q "$2" "$T/html" || fail "$1: the page says: $2"; }; yes() { grep -q "$2" "$T/html" || fail "$1: the page does not say: $2"; }
  ph '"asks","coming","coming","coming","coming","coming"' ',"ask":{"title":"The interview","count":4713,"phase":1}'; ov_draw ''; no 'while more is asked' 'everything else'; yes 'while more is asked' 'Two big decisions so far\.'; no 'the question' '4713\|points'; yes 'the question' 'ViD asks you: The interview\.'; ov_draw decisions; no 'the question, on its phase' '4713\|points'
  ph '"done","done","done","work","coming","coming"'; ov_draw ''; yes 'after the system' 'ViD is working on the architecture and the tests\.'; no 'after the system' 'ViD is drawing the architecture'; yes 'phase 1 is done' 'Two decisions shape everything else\.'
  sed 's/"walk":\[.*\],"screens"/"walk":[],"screens"/; s/"screen":{[^}]*},*//g' "$T/data" > "$T/data2"; mv "$T/data" "$T/data1"; cp "$T/data2" "$T/data"; ph '"done","done","asks","coming","coming","coming"'; ov_draw design; no 'the drawings are there' 'Whether there are screens'; ph '"done","asks","coming","coming","coming","coming"'; ov_draw design; yes 'the design is still coming' 'Whether there are screens'
  sed 's/"came":"a question of yours"/"came":"A question of yours."/' "$T/data1" > $O/data.js; ov_draw summary/versions; yes 'the versions' 'Came from: a question of yours\. '; no 'the versions' 'yours\.\.'; cp "$T/data1" $O/data.js; ov_draw summary/versions; yes 'the versions, no stop in the text' 'Came from: a question of yours\. '
  # LAST-FIXES-22, 7: in the Summary's line each mark of a changed decision begins with its short name; on the decision's own page it need not
  sed 's/"short":"\([^"]*\)"/"short":"\1","was":{"text":"Something else.","date":"2026-03-09","by":"you"}/g' "$T/data1" > $O/data.js; ov_draw summary/state; ov_draw summary; tr '>' '\n' < "$T/html" | sed -n 's/.*data-tip="\([^"]*\)Changed on .*, by you\. Before: Something else\..*/\1/p' | sort -u > "$T/names"; grep -o '"short":"[^"]*"' "$T/data1" | sed 's/^"short":"//; s/\.*"$/: /' | sort -u > "$T/shorts"
  [ "$(grep -c . "$T/shorts")" = 2 ] && cmp -s "$T/names" "$T/shorts" || { cat "$T/names" "$T/shorts" >&2; fail 'a mark in the Summary does not name its decision'; }; ov_draw decisions; yes 'the marks under the decisions' 'data-tip="Changed on 9 March, by you\.'; cp "$T/data1" $O/data.js
  # INIT-FIXES-6 part 7: before version 1 the summary is the plan so far, and says that the short summary asked about first is in the chat; versions that no answer led to are not said to follow from any
  sed 's/"version":[0-9]*,/"version":null,/; s/"first":{[^}]*},//' "$T/data1" > $O/data.js; ov_draw ''; yes 'before version 1' 'The plan so far'; no 'before version 1' 'No version yet'; ov_draw summary; yes 'before version 1' 'The short summary that ViD asks you to approve first stands in the chat\. Version 1 exists once you have approved the final wording\.'; no 'before version 1' 'There is no version yet\.'
  cp "$T/data1" $O/data.js; ov_draw summary/state; yes 'versions from answers' 'after it follow from [1-9]'; sed 's/"answers":\[{"id":[^]]*\]/"answers":[]/g' "$T/data1" > $O/data.js; ov_draw summary/state; no 'versions from no answer' 'answer'; yes 'versions from no answer' 'You approved version 1'; cp "$T/data1" $O/data.js
  # a clear decision is ViD's reading, and the page says so
  for p in features/0 features/1 features/2; do ov_draw $p; no 'a clear decision' 'sensibly'; cat "$T/html"; done > "$T/all"; grep -q 'ViD saw no trade-off that matters\.' "$T/all" || fail 'a clear decision is not said to be what ViD saw'
  # the small sentences of the second look (INIT-LOOK-FIXES)
  ov_draw final; yes L7 'ViD has also planned [0-9]* tests that check it\.'; no L7 'also written'
  ov_draw stages/0; yes L10 "Small, by ViD’s estimate\. [0-9]* requirement"; sed 's/"size":"S"/"size":"S to M"/' "$T/data1" > $O/data.js; ov_draw stages/0; yes 'L10, another text' 'S to M\. [0-9]* requirement'; cp "$T/data1" $O/data.js
  # sentences true for a product that exists already too (INIT-FIXES-5 F9): the menu's page, and the design where no screen is drawn
  for p in '' final summary; do ov_draw "$p"; no "F9 at '$p'" 'before it is built'; done
  sed 's/"walk":\[.*\],"screens"/"walk":[],"screens"/; s/"screens":[0-9]*/"screens":0/; s/"screen":{[^}]*},*//g' "$T/data1" > "$T/data"; ph '"done","done","done","done","done","done"'; for p in '' design; do ov_draw "$p"; no "F9 at '$p'" 'has no screens'; no "F9 at '$p'" 'before it is built'; done; yes 'F9, no screen drawn' 'No screen is drawn\.'; cp "$T/data1" "$T/data"; cp "$T/data1" $O/data.js
  ov_draw features; yes L11 'changed along the way\. Open it to see when\.'; no L11 'Point at it'
  ph '"done","asks","coming","coming","coming","coming"' ',"ask":{"title":"The features","count":3,"phase":2}'; for p in '' features; do ov_draw "$p"; no "L14 at '$p'" 'the panel'; yes "L14 at '$p'" 'nswer in the chat\.'; done; cp "$T/data1" $O/data.js
fi
# a picture
ov page; P=$(sed -n 's/^picture S01 \/ notes | .* | //p' "$T/out"); [ -n "$P" ] || fail 'no picture is asked for'; echo png > "$P"; echo '1 2 30 4' > "${P%.png}.at"; ov page; ! grep -q '^picture S01 / notes' "$T/out" || fail 'a picture made is asked for'
ov_flat; [ "$(ov_get parts.0.walk.0.list.1.screen.img)" = "img/${P##*/}" ] && [ "$(grep -c '^parts\.0\.walk\.0\.list\.1\.screen\..*at' "$T/flat")" -ge 1 ] || fail 'the picture is not shown'
echo '<!-- new -->' >> 'design/screens/S01 Home.dc.html'; g commit -qam 'the screen'; ov page; [ ! -e "$P" ] && [ ! -e "${P%.png}.at" ] && grep -q '^picture S01 / notes' "$T/out" || fail 'an old picture is kept'
# not made: one line, once; the old page stays
cp $O/data.js "$T/old"; cp -R "$CHECKS" "$T/c"; printf '#!/bin/sh\nexit 1\n' > "$T/c/prd.sh"; g commit -q --allow-empty -m y
RC=0; sh "$T/c/overview.sh" page --if-changed > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && [ "$(grep -c . "$T/out")" = 1 ] && grep -qF "$PWD/$O/index.html" "$T/out" || fail "not one line with the path (exit $RC)"
RC=0; sh "$T/c/overview.sh" page --if-changed > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && [ ! -s "$T/out" ] && cmp -s $O/data.js "$T/old" || fail 'said twice, or the old page is gone'; ov page; [ "$RC" = 0 ] || fail 'the page'
# a folder that is a link to another place: nothing is deleted there
mkdir "$T/else"; echo mine > "$T/else/notes.txt"; mv $O/img "$T/img"; ln -s "$T/else" $O/img; ov page; [ "$RC" = 1 ] && [ -f "$T/else/notes.txt" ] || fail 'a file elsewhere is deleted'; rm $O/img; mv "$T/img" $O/img
# the cuts to choose from, while init runs
mkdir "$T/a" "$T/b"; for d in a b; do cp STAGES.md PRD.md INVENTORY.md "$T/$d/"; done; sed 's/^STAGE-1 | the basics/STAGE-1 | the small one/' STAGES.md > "$T/a/STAGES.md"; ov page "$T/a" "$T/b"; ov_flat; [ "$(ov_get parts.0.stages.0.name)" = 'the small one' ] && [ -d $O/cuts/2 ] || fail 'the recommended cut is not shown'
rm -rf "$O/cuts"; ov page; ov_flat; [ "$(ov_get parts.0.stages.0.name)" = 'the basics' ] || fail 'the cut is shown for good'
# the points of the design's two rulings, which stand on no other page, under what ViD asks (APP-SAYS 4): as many as the sitting has, word for word; an empty section, another sitting and an ended one give none
[ -n "$JS" ] || exit 0
printf 'stage name=init state=start session=x at=2026-01-01T00:00:00Z\nstage name=design state=end session=x at=2026-01-01T00:00:01Z\n' > .vid/metrics-events; cp OVERVIEW.md "$T/ov"
sit() { CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/face.sh" write "$1" "$T/l" > "$T/out" 2>&1 || fail "the sitting $1 is not written"; }
pts() { ov page; ov_draw "$2"; n=$(grep -o 'class="qa"' "$T/html" | grep -c . || :); [ "$n" = "$3" ] || fail "$1: $n points at '$2', not $3"; }
i=0; echo 'section lines' > "$T/l"; while [ $i -lt 18 ]; do i=$((i + 1)); printf 'item L-%s | Space "%s" <b>between</b> the \\ cards\ndetail | The PRD sets 12: "all \\ screens".\n' $i $i; [ $i = 3 ] && echo 'recommend | none' || echo 'recommend | As the requirement says'; done >> "$T/l"
sit design-lines; pts 'the lines' design 18; for w in 'ViD asks you: Where the drawings and the requirements disagree\.' 'Answer in the chat\.' 'Space &quot;18&quot; &lt;b&gt;between&lt;/b&gt; the \\ cards' 'The PRD sets 12: &quot;all \\ screens&quot;\.'; do yes 'the lines' "$w"; done
[ "$(grep -o 'ViD recommends: <b>As the requirement says</b>' "$T/html" | grep -c .)" = 17 ] || fail 'the recommendations'; cp .vid/face/sitting.json "$T/sitting"
sed 's/As the requirement says/PRD wins/g' "$T/sitting" > .vid/face/sitting.json; pts 'a sitting saved before the new words' design 18; [ "$(grep -o 'ViD recommends: <b>PRD wins</b>' "$T/html" | grep -c .)" = 17 ] || fail 'a saved sitting: not as it stands'; cp "$T/sitting" .vid/face/sitting.json
grep -v '^screen:' "$T/ov" > OVERVIEW.md; pts 'no drawing on the page yet' design 18; cp "$T/ov" OVERVIEW.md
sed 's/"sitting":"design-lines"/"sitting":"design-approval"/' "$T/sitting" > .vid/face/sitting.json; ov page; ov_flat; [ "$(ov_get parts.0.ask.phase)" = 3 ] && ! grep -q '^parts\.0\.ask\.points' "$T/flat" || fail 'another sitting: its points too'
cp "$T/sitting" .vid/face/sitting.json; CLAUDE_CODE_SESSION_ID=s sh "$CHECKS/face.sh" end design-lines > "$T/out" 2>&1 || fail 'the sitting is not ended'; pts 'ended' design 0
printf 'empty brief-only | the design draws every one\nempty unknown | none\nsection design-only\nitem D1 | A second button\nrecommend | Drop it\n' > "$T/l"; sit design-gaps; pts 'the gaps' design 1; yes 'the gaps' 'In the design, not in the brief'; no 'an empty section' 'In the brief, not in the design'
exit 0
