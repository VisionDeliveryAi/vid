#!/bin/sh
# Purpose: selftest case — ViD's messages in ViD's console (the DevAgent communication design §3.8), on the ticket writer's toy and the
# fake gh. In GitHub auto the panel draws .vid/face/console.json once it is there, so next-page.sh console writes the same messages the
# owner's list holds, from checks/tell.sh alone: with none sent the file has no such field and is, but for its times, what it was; after a
# `post` and after a `read` that wrote a line the file is made again with no call by the case, its messages the list's word for word, whole
# JSON, and the read calls no GitHub; a read that wrote nothing leaves it byte for byte. In GitHub manual, which has no console, a post
# writes none and the list alone has the message. tell-many.sh lays the console too when asked. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "tell-console: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
CJ=.vid/face/console.json; LJ=.vid/face/list.json
con() { sh "$CHECKS/next-page.sh" console > "$T/out" 2>&1 || fail 'next-page.sh console failed'; }
plain() { sed -e 's/"written":"[^"]*"//' -e 's/"asOf":"[^"]*"//' "$CJ"; }
# same <when>: the console's messages are the list's, word for word
same() { grep '^"messages"' "$LJ" | sed 's/,$//' > "$T/m"; [ -s "$T/m" ] || fail "$1: the list has no messages"; [ -f "$CJ" ] && grep -qF -f "$T/m" "$CJ" || fail "$1: the console does not hold the list's messages"
  ! command -v python3 > /dev/null 2>&1 || python3 -c 'import json, sys; json.load(open(sys.argv[1]))' "$CJ" 2> "$T/out" || fail "$1: the console is not whole JSON"; }
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-12-01T09:00:00Z\n' >> .vid/plan/setup; rd step
# none sent: no such field, and an empty log changes nothing
con; ! grep -q '"messages"' "$CJ" || fail 'a project with no message has the field'; plain > "$T/a"; mkdir -p .vid/tell; : > .vid/tell/log; con; plain > "$T/b"; cmp -s "$T/a" "$T/b" || fail 'an empty log changes the console'
# a post: the console again, by tell.sh itself
words 'It says "go on", and no more. A second sentence.'; tl_ok post "$A" do --file "$T/w"; same 'after a post'; grep -qF '"state":"not read yet","open":true' "$CJ" || fail 'the message posted is not open in the console'
# a read that wrote a line, then one that did not
say "$A" 'DM: taken "vid: tell 1 — do"'; say "$A" 'DM: done "vid: tell 1 — do"'; rd read; g0=$(gl); tl_ok read; [ "$(gl)" = "$g0" ] || fail 'the read called GitHub'; same 'after a read'; grep -qF '"state":"done","open":false' "$CJ" || fail 'the message done is still open in the console'
cp "$CJ" "$T/c"; tl_ok read; cmp -s "$CJ" "$T/c" || fail 'a read that wrote nothing wrote the console'
# GitHub manual: the list alone
rm -f "$CJ"; te_manual; tl_ok post "$A" note --file "$T/w" --words 'tell them'; grep -q '"k":2,' "$LJ" && [ ! -e "$CJ" ] && [ ! -e .vid/console.failed ] || fail 'GitHub manual: a console was written, or the list lacks the message'
# the folder a person looks at the panel with: the console when asked, else none
sh "$CHECKS/selftest/fixtures/tell-many.sh" "$T/many" 300 console > "$T/out" 2>&1 && [ "$(grep -o '"k":' "$T/many/$CJ" | grep -c .)" = 300 ] || fail 'tell-many.sh did not lay the console with 300'
sh "$CHECKS/selftest/fixtures/tell-many.sh" "$T/few" 5 > "$T/out" 2>&1 && [ ! -e "$T/few/$CJ" ] && [ -f "$T/few/$LJ" ] || fail 'tell-many.sh laid a console unasked'
echo 'tell-console: ok'
