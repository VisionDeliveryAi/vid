#!/bin/sh
# Purpose: selftest case — the blocked label, kept honest every round (the DevAgent communication design §3.6), on the ticket writer's toy in
# GitHub auto and the fake gh. A step takes the label off an open issue whose every `Question:` is answered, and leaves it while one is not. On
# an issue of the dev side's labelled blocked with no `Question:` at all it posts one `do`, "This issue is labelled blocked with no question:
# post what you wait on as a Question: here.", the label left on, once while the label stands, and once more when the label is put on again later.
# A ticket and its pull request are one place: a question unanswered on the pull request keeps the ticket's label though every one on the ticket is
# answered, at a round and at a go, and the last of them answered, on the pull request too, takes it off, at the answer or the next round.
# An issue that is none of the dev side's work gets no message, nor one whose question stands on its ticket's pull request, nor any from a read
# made in part. In GitHub manual nothing of this is done. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-blocked-round: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); B=$(mk 'another okay' deploy); O=$(mk "a person's own" -); gh label create blocked -R "$R" --force > /dev/null; bl() { gh issue edit "$1" -R "$R" --add-label blocked > /dev/null; }
# every question answered: the label off, at a round; one unanswered: it stays
say "$A" 'Question: which site?'; rd step; Q=$(awk -F'\t' -v n="$A" '$2 == n { print $1 }' .vid/decide/queue/questions); bl "$A"; rd step; [ "$(labs "$A")" = 'blocked deploy' ] || fail 'the label went with a question unanswered'
sh "$CHECKS/queue.sh" answer "$Q" --by RM 'The test site, a new choice.' > "$T/out" 2>&1 || fail 'the answer'; bl "$A"; c0=$(ncom "$A"); rd step; [ "$(labs "$A")" = deploy ] && [ "$(ncom "$A")" = "$c0" ] || fail "with every question answered the label is $(labs "$A")"
# no question at all: one do, the label left
bl "$B"; bl "$O"; rd step; W='This issue is labelled blocked with no question: post what you wait on as a Question: here.'
last "$B" > "$T/out"; head -n 1 "$T/out" | grep -Eqx 'vid: tell [0-9]+ — do' && grep -qxF "$W" "$T/out" && [ "$(labs "$B")" = 'blocked deploy' ] || fail 'no do in the design'"'"'s words, or the label went'
grep -q "^told 1 #$B do " "$LG" || { cp "$LG" "$T/out"; fail 'the do is not on record'; }; [ "$(ncom "$O")" = 0 ] || fail 'a message on an issue that is none of the dev side'"'"'s'
rd step; rd step; [ "$(ncom "$B")" = 1 ] || fail 'said again while the label stands'
# a read made in part that does not hold the issue is no sign its label went
rd read; grep -v "^issue$TB$B$TB" .vid/round/read > "$T/r"; printf 'unread\tround\t-\ta part failed\n' >> "$T/r"; cp "$T/r" .vid/round/read; tl_ok read; rd step; [ "$(ncom "$B")" = 1 ] || fail 'said again after a read made in part'
gh issue edit "$B" -R "$R" --remove-label blocked > /dev/null; rd step; bl "$B"; rd step; [ "$(ncom "$B")" = 2 ] || fail 'a label put on again later is not asked about'
# GitHub took the message and its answer was lost: the next read finds it, and nothing is said again; not taken, it is said at the next round
F=$(mk 'a fifth okay' deploy); bl "$F"; RG=$(command -v gh); mkdir -p "$T/shim"; printf '#!/bin/sh\ncase "$*" in "issue comment"*) [ ! -f "%s" ] || "%s" "$@" > /dev/null; echo "HTTP 502" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$T/took" "$RG" "$RG" > "$T/shim/gh"; chmod +x "$T/shim/gh"; P0=$PATH
PATH=$T/shim:$P0; rd step; PATH=$P0; [ "$(ncom "$F")" = 0 ] || fail 'the refused comment was posted: nothing is proved'; sleep 1; rd step; rd step; [ "$(ncom "$F")" = 1 ] || fail "a message GitHub did not take is posted $(ncom "$F") times at the next rounds"
gh issue edit "$F" -R "$R" --remove-label blocked > /dev/null; rd step; bl "$F"; : > "$T/took"; PATH=$T/shim:$P0; rd step; PATH=$P0; [ "$(ncom "$F")" = 2 ] || fail 'the comment whose answer was lost is not there: nothing is proved'; sleep 1; rd step; rd step; [ "$(ncom "$F")" = 2 ] && [ ! -s .vid/tell/pending ] && [ "$(grep -c "^told [0-9]* #$F do " "$LG")" = 2 ] || { cp "$LG" "$T/out"; fail "a message whose answer was lost is said $(ncom "$F") times"; }
# a question on the ticket's own pull request; a read made in part
D=$T/g; git clone -q "$T/code.git" "$D" 2>/dev/null; git -C "$D" checkout -q -b t1; git -C "$D" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$D" push -q origin t1 2>/dev/null
P=$(gh pr create -R "$R" --head t1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///'); printf 'Question: which words?\nby: DM\n' > "$T/c"; gh pr comment "$P" -R "$R" --body-file "$T/c" > /dev/null; n1=$(ncom 1); bl 1; rd step; [ "$(ncom 1)" = "$n1" ] || { last 1 > "$T/out"; fail 'asked for a question that stands on the pull request'; }
# the two judged together: an old question on the ticket answered, the one on its pull request not: the label stays, at a round, at a go and at an answer on
# the ticket; that one answered, it goes, at the answer; put on again with both answered, at a round
qq() { awk -F'\t' -v n="$1" '$2 == n { k = $1 } END { print k }' .vid/decide/queue/questions; }
say 1 'Question: which words here?'; rd step; sh "$CHECKS/queue.sh" answer "$(qq 1)" --by RM 'These, a new choice.' > "$T/out" 2>&1 || fail 'the answer on the ticket'; case $(labs 1) in *blocked*) ;; *) fail 'an answer on the ticket took the label off while its pull request'"'"'s question stands' ;; esac
rd step; case $(labs 1) in *blocked*) ;; *) fail 'a round took the label off while its pull request'"'"'s question stands' ;; esac
words 'It may go on.'; tl_ok post 1 go --file "$T/w"; case $(labs 1) in *blocked*) ;; *) fail 'a go took the label off while its pull request'"'"'s question stands' ;; esac
sh "$CHECKS/queue.sh" answer "$(qq "$P")" --by RM 'Those, a new choice.' > "$T/out" 2>&1 || fail 'the answer on the pull request'; case $(labs 1) in *blocked*) fail 'the pull request'"'"'s question answered, the ticket stays blocked' ;; esac
bl 1; n1=$(ncom 1); rd step; case $(labs 1) in *blocked*) fail 'every question of both answered, a round leaves the label' ;; esac; [ "$(ncom 1)" = "$n1" ] || fail 'a message on a ticket whose questions are answered'
# the only question on the pull request, the ticket with none: answered, a round takes the label off
K=$(mk 'a ticket of its own' ticket); git -C "$D" checkout -q -b t2; git -C "$D" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$D" push -q origin t2 2>/dev/null
P2=$(gh pr create -R "$R" --head t2 --base main --title t --body "$(printf 'ticket: #%s\n\nDecisions: none' "$K")" | sed 's/.*\///'); gh pr comment "$P2" -R "$R" --body-file "$T/c" > /dev/null; rd step; sh "$CHECKS/queue.sh" answer "$(qq "$P2")" --by RM 'Those, a new choice.' > "$T/out" 2>&1 || fail 'the answer on the second pull request'
bl "$K"; rd step; [ "$(labs "$K")" = ticket ] && [ "$(ncom "$K")" = 0 ] || { labs "$K" > "$T/out"; fail 'the only question, on the pull request, is answered: the ticket stays blocked, or is asked what it waits on'; }
E=$(mk 'a third okay' deploy); bl "$E"; rd read; printf 'unread\tround\t-\ta part failed\n' >> .vid/round/read; tl_ok read; [ "$(ncom "$E")" = 0 ] || fail 'a read in part posted a message'
# GitHub manual: none of it
te_manual; rd step; [ "$(ncom "$E")" = 0 ] && [ "$(labs "$E")" = 'blocked deploy' ] || fail 'GitHub manual posted a message by itself, or took a label off'
echo 'tell-blocked-round: ok'
