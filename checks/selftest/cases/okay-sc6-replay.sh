#!/bin/sh
# Purpose: selftest case — the evening a pushed deploy report was not read (SC-6, the DevAgent communication design §1, §5.1), replayed on the
# messages' toy in GitHub auto. The staging okay of the skeleton's stage is started and labelled blocked; the report comes as a branch alone,
# passed, its one real check not done, with no comment that it is there. Nothing of it was said: no line to the owner, no comment, DevAgent's own
# loop waiting on nothing it could see. Now a report no comment says is there is read once it has stood ten minutes, in a wait too: one line to
# the owner, and one message on the okay that DevAgent's loop takes though the okay is blocked. Read again, neither comes twice. The owner's
# again posts the comment that follows. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "okay-sc6-replay: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
te_toy "$T/toy"; tw_hand 'engines chromium firefox'; ok_plant 0; ok_okay 0; rd step; rd step
say "$O" 'vid: started'; gh issue edit "$O" -R "$R" --add-label blocked > /dev/null; say "$O" 'Question: may the staging site take the checks now?'; rd step
n0=$(ncom "$O"); dmis "$O" blocked 'before the report'
dep "$O" 1 'outcome: passed' "$ST
real: #$O-1 not done — the sign-in page did not answer the check"
rd step; no "real check #$O-1"; unsaid 11
RC=0; rm -f .vid/decide/queue/unsaid; VID_WAIT_TICK=1 VID_WAIT_MAX=8 sh "$CHECKS/round.sh" wait > "$T/out" 2>&1 || RC=$?; grep -qx new "$T/out" || fail 'the wait did not end on a report pushed eleven minutes ago'   # the questions given are said (say-lines, PT-14)
rd step; [ "$(grep -c "^d1-item 0 notreal 1 the real check #$O-1 is not done: the sign-in page did not answer the check" "$T/out")" = 1 ] || fail 'the owner is not told of the report, in one line'
[ "$(ncom "$O")" = $((n0 + 1)) ] || fail "the okay has $(ncom "$O") comments, not one more than $n0"; last "$O" > "$T/out"
grep -q '^vid: tell [0-9]* — do$' "$T/out" && grep -q '^Read d1-1: a real check is not done' "$T/out" && grep -q "^> the real check #$O-1 is not done: the sign-in page did not answer the check\$" "$T/out" && grep -q "It waits on the owner's ruling; nothing to deploy until ViD's next word" "$T/out" || fail 'the words on the okay'
grep -qxF '> vid: reported d1-1' "$T/out" || fail 'the missing comment is not asked for'
dmis "$O" work 'the message on a blocked okay'
rd step; no '^d1-item'; [ "$(ncom "$O")" = $((n0 + 1)) ] || fail 'said a second time'
# the owner's again: the comment that follows, which DevAgent's loop takes
H=$(sed -n '1p' "$G/issues/$O/comments/$(ls "$G/issues/$O/comments" | sort -n | tail -n 1)"); say "$O" "DM: taken \"$H\""; say "$O" 'vid: reported d1-1'; say "$O" "DM: done \"$H\""; gh issue edit "$O" -R "$R" --remove-label blocked > /dev/null; rd step; dmis "$O" wait 'the message done'
sh "$CHECKS/queue.sh" sync > /dev/null 2>&1; Q1=$(sed -n "s/^- \\(Q[0-9]*\\) · .*the real check #$O-1 is not done.*/\\1/p" .vid/RUN-STATE.md | head -n 1); [ -n "$Q1" ] || fail 'no line of the owner'"'"'s for it'
sh "$CHECKS/queue.sh" answer "$Q1" again 'the page answers now, run it again' > "$T/out" 2>&1 || fail 'the answer was refused'; rd step; last "$O" | grep -q '^vid: refused d1-1' || { last "$O" > "$T/out"; fail 'the ruling posted nothing'; }; dmis "$O" work 'the ruling'
echo 'okay-sc6-replay: ok'
