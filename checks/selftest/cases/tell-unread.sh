#!/bin/sh
# Purpose: selftest case — a message not read in time is said once (the DevAgent communication design §3.4), on the ticket writer's toy in
# GitHub auto and the fake gh, the waits stepped over by moving the log's times back. Neither taken nor asked about after tell-wait-minutes:
# (default 30; the setting's own number else), its issue open: the step prints `tell-unread <k> #<n> <minutes>` once, the log holds one
# `unread` line, and the owner's list holds it under Waiting by itself, no sort asked, in the design's words, the DevAgent's; nothing is posted
# again. Taken, the item leaves the list. A do taken and not done after quiet-hours: (default 1) is said once the same way; with its question
# unanswered, not; from the answer the hours count again, also when it had
# been said as not done before: the item leaves the list and comes back, said once more, after new quiet hours, its minutes the answer's. A message on a closed issue is never unread. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-unread: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); C=$(mk 'an okay to close' deploy)
words 'The release can start.'; tl_ok post "$A" go --file "$T/w"; tl_ok post "$C" go --file "$T/w"; back 1 told 29; back 2 told 300; echo CLOSED > "$G/issues/$C/state"
rd step; ! grep -q '^tell-' "$T/out" || fail 'said before the wait, or for a closed issue'
back 1 told 31; p0=$(ncom "$A"); rd step; grep -qx "tell-unread 1 #$A 31" "$T/out" || fail 'a message unread for 31 minutes is not said'; ! grep -qx idle "$T/out" || fail 'a step that says one is idle'
[ "$(grep -c '^unread 1 ' "$LG")" = 1 ] && ! grep -q '^unread 2 ' "$LG" || { cp "$LG" "$T/out"; fail 'the unread line'; }
W1="ViD's message on #$A has not been read for 31 minutes: that DevAgent may be stopped, or run an older ViD plugin."
grep -qF "${TB}tell:1${TB}waiting${TB}DevAgent${TB}$W1" .vid/decide/queue/backlog || { cp .vid/decide/queue/backlog "$T/out"; fail 'no item in those words on the list'; }
sh "$CHECKS/queue.sh" sorted > "$T/out" 2>&1; grep -qx "what $W1" "$T/out" && ! grep -q "^unsorted $(awk -F'\t' '$2 == "tell:1" { print $1 }' .vid/decide/queue/backlog)\$" "$T/out" || fail 'the item is not under Waiting by itself'
sh "$CHECKS/queue.sh" open > "$T/out" 2>&1; ! grep -q 'tell:1' "$T/out" || fail 'the sort is asked to judge the item'
sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1; awk '/^2 Waiting/ { on = 1 } /^3 Changed/ { on = 0 } on' "$T/out" | grep -qF "$W1" || fail 'the text form does not hold it under Waiting'
rd step; rd step; ! grep -q '^tell-unread' "$T/out" && [ "$(ncom "$A")" = "$p0" ] || fail 'said twice, or posted again'
# the list sorted: the item still under Waiting by itself, no sort asked for it
sh "$CHECKS/queue.sh" backlog add 'push the branch' > "$T/out" 2>&1 || fail 'backlog add'; sh "$CHECKS/queue.sh" open > "$T/op" 2>&1; printf 'line vid B%s\nwhat Pushes the branch\n' "$(awk -F'\t' '/push the branch/ { sub(/^B/, "", $1); print $1 }' .vid/decide/queue/backlog)" > "$T/so"; sh "$CHECKS/queue.sh" sort "$T/so" > "$T/out" 2>&1 || fail 'the sort refuses a list that holds the item'
sh "$CHECKS/queue.sh" sorted > "$T/out" 2>&1; grep -qx "what $W1" "$T/out" && grep -qx 'what Pushes the branch' "$T/out" && ! grep -q '^unsorted' "$T/out" || fail 'sorted, the item is not under Waiting by itself'; sh "$CHECKS/queue.sh" open > "$T/out" 2>&1; ! grep -q 'tell:1' "$T/out" || fail 'the sort is asked to judge the item'
# taken: the item leaves the list
say "$A" 'DM: taken "vid: tell 1 — go"'; rd step; awk -F'\t' '$2 == "tell:1" && $3 == "done" { f = 1 } END { exit !f }' .vid/decide/queue/backlog || { cp .vid/decide/queue/backlog "$T/out"; fail 'a message taken stays on the list'; }
# a do taken and not done
words 'Push the report again.'; tl_ok post "$A" do --file "$T/w"; say "$A" 'DM: taken "vid: tell 3 — do"'; rd step; back 3 taken 59; rd step; ! grep -q '^tell-' "$T/out" || fail 'said before its quiet hours'
back 3 taken 61; rd step; grep -qx "tell-undone 3 #$A 61" "$T/out" || fail 'a do taken and not done for 61 minutes is not said'; grep -qF "${TB}tell-do:3${TB}waiting${TB}" .vid/decide/queue/backlog || fail 'it is not on the list'
rd step; ! grep -q '^tell-' "$T/out" || fail 'a do not done is said twice'; say "$A" 'DM: done "vid: tell 3 — do"'; rd step; ! awk -F'\t' '$2 == "tell-do:3" && $3 != "done" { f = 1 } END { exit !f }' .vid/decide/queue/backlog || fail 'a do done stays on the list'
# a question naming it unanswered: nothing is said; answered, the hours count from the answer
tl_ok post "$A" do --file "$T/w"; say "$A" 'DM: taken "vid: tell 4 — do"'; say "$A" 'Question: vid: tell 4 — which report?'; rd step; back 4 told 200; back 4 taken 190; back 4 asked 190; rd step; ! grep -q '^tell-' "$T/out" || fail 'said while its question is unanswered'
Q=$(awk -F'\t' '$3 ~ /vid: tell 4 —/ { print $1 }' .vid/decide/queue/questions); sh "$CHECKS/queue.sh" answer "$Q" --by RM 'The newest one, a new choice.' > "$T/out" 2>&1 || fail 'the question could not be answered'; rd step; ! grep -q '^tell-' "$T/out" || fail 'said at once after the answer'
# said as not done, then a question on it answered: off the list, no minutes below none, and said again only after new quiet hours
awk -F'\t' -v OFS='\t' -v k="question:$Q" -v t="$(ago 61)" '$2 == k { $1 = t } { print }' .vid/decide/queue/answers > "$T/an" && cat "$T/an" > .vid/decide/queue/answers; rd step; grep -qx "tell-undone 4 #$A 61" "$T/out" || fail 'not said an hour after the answer'
say "$A" 'Question: vid: tell 4 — and which format?'; rd step; Q=$(awk -F'\t' '$3 ~ /which format/ { print $1 }' .vid/decide/queue/questions); back 4 unread 120; sh "$CHECKS/queue.sh" answer "$Q" --by RM 'Any, a new choice.' > "$T/out" 2>&1 || fail 'the second answer'
tl_ok items; ! grep -q 'tell-do:4' "$T/out" || fail 'still said as not done right after an answer'; rd step; ! grep -q '^tell-' "$T/out" || fail 'said at once after the second answer'; ! awk -F'\t' '$2 == "tell-do:4" && $3 != "done" { f = 1 } END { exit !f }' .vid/decide/queue/backlog || { cp .vid/decide/queue/backlog "$T/out"; fail 'the list still holds it after the second answer'; }
awk -F'\t' -v OFS='\t' -v k="question:$Q" -v t="$(ago 60)" '$2 == k { $1 = t } { print }' .vid/decide/queue/answers > "$T/an" && cat "$T/an" > .vid/decide/queue/answers; rd step; grep -qx "tell-undone 4 #$A 60" "$T/out" || fail 'not said again after new quiet hours'
awk -F'\t' '$2 == "tell-do:4" && $3 != "done" { f = 1 } END { exit !f }' .vid/decide/queue/backlog && grep -F 'tell-do:4' .vid/decide/queue/backlog | grep -q 'is not done after 60 minutes' || { cp .vid/decide/queue/backlog "$T/out"; fail 'said again, it is not on the list'; }; rd step; ! grep -q '^tell-' "$T/out" || fail 'said a third time'
# the setting's own wait
echo 'tell-wait-minutes: 5' >> .vid/tw/settings; tl_ok post "$A" note --file "$T/w"; back 5 told 6; rd step; grep -qx "tell-unread 5 #$A 6" "$T/out" || fail 'tell-wait-minutes: is not read'
echo 'tell-unread: ok'
