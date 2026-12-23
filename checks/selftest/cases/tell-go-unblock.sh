#!/bin/sh
# Purpose: selftest case — a go and the blocked label (the DevAgent communication design §3.5), on the ticket writer's toy in GitHub auto and
# the fake gh. A go takes the blocked label off when no `Question:` on its issue is unanswered, and leaves it while one is; a do and a note
# leave it. A label GitHub would not take off is tried again by the next round's read, with no new message, not even one asking what the
# issue waits on, until it is off; so is the label of a go whose post GitHub's lost answer left unknown, once a read shows the go there, in both modes. An answer still
# takes it off as before (queue.sh answer). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-go-unblock: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); words 'It may go on.'; bl() { gh issue edit "$A" -R "$R" --add-label blocked > /dev/null; }
gh label create blocked -R "$R" --force > /dev/null; say "$A" 'Question: which site?'; bl; rd step; Q=$(awk -F'\t' -v n="$A" '$2 == n { print $1 }' .vid/decide/queue/questions); [ -n "$Q" ] || fail 'the question is not in the queue: nothing is proved'
tl_ok post "$A" go --file "$T/w"; [ "$(labs "$A")" = 'blocked deploy' ] || fail "a go with a question unanswered took the label off: $(labs "$A")"
sh "$CHECKS/queue.sh" answer "$Q" --by RM 'The test site, a new choice.' > "$T/out" 2>&1 || fail 'the answer'; [ "$(labs "$A")" = deploy ] || fail 'an answer no longer takes the label off'
bl; tl_ok post "$A" note --file "$T/w"; tl_ok post "$A" do --file "$T/w"; [ "$(labs "$A")" = 'blocked deploy' ] || fail 'a note or a do took the label off'
tl_ok post "$A" go --file "$T/w"; [ "$(labs "$A")" = deploy ] || fail "a go with every question answered left the label: $(labs "$A")"
# GitHub refuses the edit once: the next read tries again, and no message is posted for it
bl; RG=$(command -v gh); mkdir -p "$T/shim"; printf '#!/bin/sh\ncase "$*" in *--remove-label*) echo "HTTP 502" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$RG" > "$T/shim/gh"; chmod +x "$T/shim/gh"
RC=0; PATH="$T/shim:$PATH" sh "$TL" post "$A" go --file "$T/w" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(labs "$A")" = 'blocked deploy' ] || fail 'the refused edit failed the message, or was not refused'
c0=$(ncom "$A"); rd read; tl_ok read; [ "$(labs "$A")" = deploy ] || fail 'the next read does not try the label again'; [ "$(ncom "$A")" = "$c0" ] || fail 'the next read posted something'
rd step; g0=$(grep -c 'remove-label' "$G/log" || true); rd step; [ "$(grep -c 'remove-label' "$G/log" || true)" = "$g0" ] || fail 'a label taken off is tried again'
# the same on an issue with no question at all: the round owes the label, it does not ask what the issue waits on
B=$(mk 'another okay' deploy); bb() { gh issue edit "$B" -R "$R" --add-label blocked > /dev/null; }; nodo() { ! grep -q "#$B do " "$LG" && [ ! -s .vid/tell/blocked ] || { cp "$LG" "$T/out"; fail "$1: ViD asks what #$B waits on"; }; }
bb; RC=0; PATH="$T/shim:$PATH" sh "$TL" post "$B" go --file "$T/w" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(labs "$B")" = 'blocked deploy' ] || fail 'the second refused edit'
rd step; nodo 'a label owed'; [ "$(labs "$B")" = deploy ] || fail 'the round leaves a label it owes'
bb; RC=0; PATH="$T/shim:$PATH" sh "$TL" post "$B" go --file "$T/w" > "$T/out" 2>&1 || RC=$?; rd read; PATH="$T/shim:$PATH" sh "$TL" read > "$T/out" 2>&1 || fail 'the read'; nodo 'a label GitHub refuses again'; rd step; nodo 'the round after'; [ "$(labs "$B")" = deploy ] || fail 'a label refused twice is not tried a third time'
# the go's own answer lost: GitHub took it, ViD does not know. The read that finds it takes the label off; in GitHub manual too
mkdir -p "$T/s2"; printf '#!/bin/sh\ncase "$*" in "issue comment"*) "%s" "$@" > /dev/null; echo "HTTP 504" >&2; exit 1 ;; "issue view"*comments*) echo "HTTP 504" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$RG" "$RG" > "$T/s2/gh"; chmod +x "$T/s2/gh"
lost() { bb; n0=$(ncom "$B"); RC=0; PATH="$T/s2:$PATH" sh "$TL" post "$B" go --file "$T/w" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && [ "$(ncom "$B")" = $((n0 + 1)) ] && [ "$(labs "$B")" = 'blocked deploy' ] && [ -s .vid/tell/pending ] || fail 'the go whose answer was lost: nothing is proved'; sleep 1; }
lost; rd step; nodo 'a go found by the read'; [ ! -s .vid/tell/pending ] && [ "$(labs "$B")" = deploy ] && [ "$(ncom "$B")" = $((n0 + 1)) ] || fail 'the read records the go and leaves its label'
te_manual; lost --words 'go on'; rd read; [ ! -s .vid/tell/pending ] && [ "$(labs "$B")" = deploy ] && [ "$(ncom "$B")" = $((n0 + 1)) ] || { labs "$B" > "$T/out"; fail 'GitHub manual: the read records the go and leaves its label'; }
echo 'tell-go-unblock: ok'
