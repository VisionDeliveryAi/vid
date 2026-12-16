#!/bin/sh
# Purpose: selftest case — the Messages section of the owner's list (the DevAgent communication design §3.8), on the ticket writer's toy in
# GitHub auto and the fake gh: its line of .vid/face/list.json, the second, every message newest first with its number, its issue, its kind,
# who it is to, its first sentence, its state, its times and its address; made again when a post or a read wrote a line, with no call of GitHub
# and no model. Its text (queue.sh backlog): the open ones oldest first, how long each is open and its state, the finished of the past day
# crossed out, newest first, one finished before that in neither, `All messages (<n>)` last; a question of the DevAgent's is its state. It is no
# item of the list's. `tell.sh list` prints every one with its words. With no message sent the list and the text are, byte for byte, what they
# were. A develop project's list has no such line and its text no such section, messages or none. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "tell-list: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); rd step; LJ=.vid/face/list.json; tx() { sh "$CHECKS/queue.sh" backlog > "$T/tx" 2> "$T/out" || fail 'queue.sh backlog failed'; }; ms() { grep '^"messages"' "$LJ" || true; }
list; cp "$LJ" "$T/l0"; tx; cp "$T/tx" "$T/t0"; ! grep -q messages "$LJ" && ! grep -q '^4 Messages' "$T/tx" || fail 'a project with no message has the section'
mkdir -p .vid/tell; : > .vid/tell/log; list; sed 's/"written":"[^"]*"//' "$T/l0" > "$T/a"; sed 's/"written":"[^"]*"//' "$LJ" > "$T/b"; cmp -s "$T/a" "$T/b" || { diff "$T/a" "$T/b" > "$T/out" || :; fail 'an empty log changes the list'; }; tx; cmp -s "$T/tx" "$T/t0" || fail 'an empty log changes the text'
words 'It says "go on", and no more. A second sentence.'; tl_ok post "$A" go --file "$T/w"; ms | grep -qF '{"k":1,"n":'"$A"',"kind":"go","to":"DevAgent","say":"It says \"go on\", and no more.","state":"not read yet","open":true,"sent":"20' || { ms > "$T/out"; fail 'the line of the list after a post'; }
[ "$(sed -n 2p "$LJ" | cut -c1-11)" = '"messages":' ] || fail 'the messages are not the second line'; sed 2d "$LJ" | sed 's/"written":"[^"]*"//' > "$T/b"; cmp -s "$T/a" "$T/b" || { diff "$T/a" "$T/b" > "$T/out" || :; fail 'the rest of the list changed'; }
for x in 'do Send the report.' 'note The site is slow today.' 'do Push it again.' 'note An old one.'; do words "${x#* }"; tl_ok post "$A" "${x%% *}" --file "$T/w"; done
say "$A" 'DM: taken "vid: tell 1 — go"'; say "$A" 'DM: taken "vid: tell 2 — do"'; say "$A" 'Question: vid: tell 4 — which one?'; say "$A" 'DM: taken "vid: tell 5 — note"'; rd read; sh "$CHECKS/queue.sh" scan > /dev/null 2>&1 || :; g0=$(gl); tl_ok read; [ "$(gl)" = "$g0" ] || fail 'the read called GitHub'
for x in '1 read false' '2 read, not done yet true' '3 not read yet true' '4 asked a question true' '5 read false'; do k=${x%% *}; y=${x#* }; ms | sed 's/{"k":/\n&/g' | tr '{' '\n' | grep "^\"k\":$k," | grep -qF "\"state\":\"${y% *}\",\"open\":${y##* }," || { ms > "$T/out"; fail "message $k is not '$y' in the list made by the read"; }; done
ms | grep -q '"all":\[{"k":5,.*{"k":4,.*{"k":3,.*{"k":2,.*{"k":1,' || fail 'not newest first'; ! ms | grep -qi 'vid: tell\|by: RM' || fail 'the form'"'"'s own lines are in the list'
# the text: open oldest first, finished in the past day crossed out, one before it in neither
back 2 told 130; back 5 taken 1500; tx; awk '/^4 Messages/ { on = 1 } /^5 The rest/ { on = 0 } on' "$T/tx" > "$T/m"; cp "$T/m" "$T/out"
sed -n 1p "$T/m" | grep -qx '4 Messages (3 open)' && sed -n 2p "$T/m" | grep -q '^  - DevAgent: Send the report. · 2 hours · read, not done yet · https://' && sed -n 3p "$T/m" | grep -q 'The site is slow today. · [0-9]* min · not read yet · ' && sed -n 4p "$T/m" | grep -q 'Push it again. · [0-9]* min · asked a question · ' &&
  sed -n 5p "$T/m" | grep -q '^  - ~~DevAgent: It says "go on", and no more.~~ · read [0-9]* min ago · https' && [ "$(sed -n 6p "$T/m")" = '  All messages (5): sh checks/tell.sh list' ] && [ "$(grep -c . "$T/m")" = 6 ] || fail 'the text form'
awk '/^3 Changed/ { c = NR } /^4 Messages/ { m = NR } /^5 The rest/ { r = NR } END { exit !(c && c < m && m < r) }' "$T/tx" || { cp "$T/tx" "$T/out"; fail 'not between Changed and The rest'; }
! grep -qs 'Send the report' .vid/decide/queue/backlog || fail 'a message is an item of the owner'"'"'s list'
tl_ok list; [ "$(grep -c '^[0-9]' "$T/out")" = 5 ] && grep -q '^5 note ' "$T/out" && sed -n 1p "$T/out" | grep -q '^5 ' && grep -qx '    A second sentence.\|    It says "go on", and no more. A second sentence.' "$T/out" || fail 'tell.sh list'
# several hundred, from the fixture a person looks at the panel with: one line, whole JSON
sh "$CHECKS/selftest/fixtures/tell-many.sh" "$T/many" 300 > "$T/out" 2>&1 && [ "$(grep -o '"k":' "$T/many/.vid/face/list.json" | grep -c .)" = 300 ] || fail 'tell-many.sh did not make a list of 300'
! command -v python3 > /dev/null 2>&1 || python3 -c 'import json, sys; [json.load(open(f)) for f in sys.argv[1:]]' "$T/many/.vid/face/list.json" "$LJ" 2> "$T/out" || fail 'the list is not whole JSON'
# local develop: no such line, no such section, whatever lies in .vid/tell
mkdir "$T/local"; cd "$T/local"; git init -q .; mkdir -p .vid; printf 'mode: develop\nrun: waiting\n' > .vid/RUN-STATE.md; dv() { rm -f "$LJ"; sh "$CHECKS/next-page.sh" write > "$T/out" 2>&1 || :; cat "$LJ" 2>/dev/null | sed 's/"written":"[^"]*"//'; sh "$CHECKS/queue.sh" backlog 2>&1 || :; }
dv > "$T/d0"; mkdir -p .vid/tell; cp "$T/toy/.vid/tell/"* .vid/tell/; dv > "$T/d1"; cmp -s "$T/d0" "$T/d1" || { diff "$T/d0" "$T/d1" > "$T/out" || :; fail 'a develop project'"'"'s list or text changed'; }; tl post 1 go --file "$T/w"; [ "$RC" = 1 ] || fail 'a develop project posts a message'
echo 'tell-list: ok'
