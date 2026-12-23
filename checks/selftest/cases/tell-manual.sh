#!/bin/sh
# Purpose: selftest case — the messages in GitHub manual (the DevAgent communication design §8; checks/tell.sh, /vid next's move `tell`), on the
# manual toy and the fake gh. A post without the owner's words is refused, nothing posted; with them it is posted in the one form, kept with its
# `told` line and the owner's words; no board is made; the move `tell #<n> <kind> <file> "<words>"` posts one and says it. No reply is read: a
# `DM: taken` line writes nothing, a message old enough raises nothing on the list, and a go still takes the blocked label off when no
# question is unanswered; one GitHub refused is tried again at the next post. The panel's list and its text show what was sent in the past day
# and how many there are, nothing open, nothing crossed out. Each `told` line says mode=manual, so after a switch to GitHub auto such a message is still sent, never open or
# unread, its replies not read; one GitHub auto posted, after a switch to GitHub manual, is never open there, keeps what was done, and is open again back in auto. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "tell-manual: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); gh label create blocked -R "$R" --force > /dev/null; te_manual; sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the call'"'"'s read failed'
words 'The staging site may be used.'; tl post "$A" go --file "$T/w"; [ "$RC" = 1 ] && [ "$(ncom "$A")" = 0 ] && ! grep -q '^told' "$LG" 2>/dev/null || fail 'a message was posted without the owner'"'"'s words'
tl_ok post "$A" go --file "$T/w" --words 'tell them it is fine'; last "$A" > "$T/out"; [ "$(cat "$T/out")" = "$(printf 'vid: tell 1 — go\nThe staging site may be used.\nby: RM')" ] || fail 'not in the one form'
grep -q "^told 1 #$A go mode=manual at=" "$LG" && [ "$(cat .vid/tell/1.owner)" = 'tell them it is fine' ] || fail 'not on record, or without the owner'"'"'s words'
tl post board - note --file "$T/w" --words 'say it'; [ "$RC" = 1 ] && [ ! -s .vid/tell/boards ] || fail 'GitHub manual has a board'
# the move
words 'Send the newest report.'; RC=0; sh "$CHECKS/next-move.sh" call tell "#$A" do "$T/w" 'ask for the report' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -q "^done tell #$A: told 2 #$A " "$T/out" && [ "$(ncom "$A")" = 2 ] || fail 'the move tell'
RC=0; sh "$CHECKS/next-move.sh" call tell "#$A" shout "$T/w" 'x' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] && [ "$(ncom "$A")" = 2 ] || fail 'a kind that is none was taken'
ct_posts manual   # the messages stand in the contract, in this mode
# no reply read, nothing raised
say "$A" 'DM: taken "vid: tell 2 — do"'; back 1 told 600; back 2 told 600; cp "$LG" "$T/lg"; rd read; tl_ok read; sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail sync; cmp -s "$LG" "$T/lg" || { diff "$T/lg" "$LG" > "$T/out" || :; fail 'GitHub manual read a reply'; }
! awk -F'\t' '$2 ~ /^tell/ { f = 1 } END { exit !f }' .vid/decide/queue/backlog || fail 'a message of GitHub manual is on the list as unread'
# the label: a go takes it off; one refused is tried at the next post
bl() { gh issue edit "$A" -R "$R" --add-label blocked > /dev/null; rd read; }; bl; words 'Go on.'; tl_ok post "$A" go --file "$T/w" --words 'go on'; [ "$(labs "$A")" = deploy ] || fail 'a go left the label'
bl; RG=$(command -v gh); mkdir -p "$T/shim"; printf '#!/bin/sh\ncase "$*" in *--remove-label*) echo "HTTP 502" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$RG" > "$T/shim/gh"; chmod +x "$T/shim/gh"
RC=0; PATH="$T/shim:$PATH" sh "$TL" post "$A" go --file "$T/w" --words 'go on' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(labs "$A")" = 'blocked deploy' ] || fail 'the refused edit'; tl_ok post "$A" note --file "$T/w" --words 'say it'; [ "$(labs "$A")" = deploy ] || fail 'a label not taken off is not tried again at the next post'
# a post GitHub took and the read-back did not show: on record from the call's next read
printf '#!/bin/sh\ncase "$*" in "issue view"*comments*) echo "HTTP 502" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$RG" > "$T/shim/gh"; words 'One more.'; RC=0; PATH="$T/shim:$PATH" sh "$TL" post "$A" note --file "$T/w" --words 'say it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && ! grep -q '^told 6 ' "$LG" || fail 'a post not read back is on record, or failed'; sleep 1; rd read; grep -q "^told 6 #$A note mode=manual at=.* url=https" "$LG" && [ ! -s .vid/tell/pending ] || { cat .vid/tell/pending "$LG" > "$T/out"; fail 'the read does not put it on record'; }
# the list: what was sent, and all
back 3 told 3000; list; grep -q '^"messages":{"manual":true,"all":\[' .vid/face/list.json || fail 'the panel'"'"'s list has no messages'; ! grep '^"messages"' .vid/face/list.json | grep -qE '"open":true|"state":"(read|not read yet)' || fail 'the panel'"'"'s list has one open, or read'
sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1; awk '/^4 Messages/ { on = 1 } /^5 The rest/ { on = 0 } on' "$T/out" > "$T/m"; grep -qx '4 Messages' "$T/m" && [ "$(grep -c '^  - ' "$T/m")" = 5 ] && grep -qx '  All messages (6): sh checks/tell.sh list' "$T/m" && ! grep -qE '~~|not read yet|open' "$T/m" || { cp "$T/m" "$T/out"; fail 'the text form'; }
# a switch to GitHub auto: what GitHub manual posted is sent, whatever its age; nothing is said of it, no reply of it is read
sw() { printf 'setup-answered key=github-mode value="%s" words="the toy, %s" at=2026-12-0%sT09:00:00Z\n' "$1" "$1" "$2" >> .vid/plan/setup; }; ms() { list; grep '^"messages"' .vid/face/list.json | sed 's/{"k":/\n&/g' | grep "^{\"k\":$1,"; }
sw auto 1; back 1 told 600; back 2 told 600; cp "$LG" "$T/lg"; rd read; tl_ok read; cmp -s "$LG" "$T/lg" && ! grep -q '^tell-' "$T/out" || { diff "$T/lg" "$LG" >> "$T/out" || :; fail 'GitHub auto judges a message GitHub manual posted'; }
tl_ok items; [ ! -s "$T/out" ] || fail 'GitHub auto raises a message GitHub manual posted'; for k in 1 2 5; do ms "$k" | grep -q '"state":"sent","open":false' || { ms "$k" > "$T/out"; fail "in GitHub auto message $k of GitHub manual is not sent"; }; done
sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1; awk '/^4 Messages/ { on = 1 } /^5 The rest/ { on = 0 } on' "$T/out" > "$T/m"; grep -qx '4 Messages: none open' "$T/m" && ! grep -q '~~' "$T/m" || { cp "$T/m" "$T/out"; fail 'the text form after the switch'; }
# the other way: GitHub auto's own, one done and one not read, then GitHub manual, then GitHub auto again
words 'Push it.'; tl_ok post "$A" do --file "$T/w"; tl_ok post "$A" do --file "$T/w"; grep -q "^told 7 #$A do at=" "$LG" || fail 'a message of GitHub auto says another mode'; say "$A" 'DM: taken "vid: tell 7 — do"'; say "$A" 'DM: done "vid: tell 7 — do"'; rd read; tl_ok read; ms 8 | grep -q '"state":"not read yet","open":true' || fail 'a message of GitHub auto is not open'
sw manual 2; ms 8 | grep -q '"state":"sent","open":false' && ms 7 | grep -q '"state":"done","open":false' || { ms 7 > "$T/out"; ms 8 >> "$T/out"; fail 'in GitHub manual, a message of GitHub auto is open, or what was done is lost'; }; back 8 told 600; rd read; tl_ok read; [ ! -s "$T/out" ] && ! grep -q '^unread' "$LG" || fail 'GitHub manual says a message is unread'
sw auto 3; ms 8 | grep -q '"open":true' && tl_ok read && grep -q "^tell-unread 8 #$A " "$T/out" && ! grep -qE '^tell-unread [1-6] ' "$T/out" || fail 'back in GitHub auto its own unread message is not said, or one of GitHub manual is'
echo 'tell-manual: ok'
