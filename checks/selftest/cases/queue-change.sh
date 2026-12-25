#!/bin/sh
# Purpose: selftest case — a change to the spec somebody handed in on the owner's list (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, R17). checks/queue.sh on the
# toy, change.sh a stand-in (change-stub.sh). A change that asks is one item, `change:<n>`, gating nothing, told once, and again when it asks something else, or in its turn where another question is out; a yes
# or a no is the owner's alone, never RM's or a stand-in's, and to the question as they were last shown it, else nothing is recorded and nothing goes
# in; yes runs the landing with their words, and one that did not land keeps the yes, the item gone; no runs the no with their words; the item goes with a
# change that ended by itself. `changes` says each one that waits. With no change on record there is no item. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/change-stub.sh"
fail() { echo "queue-change: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ch_stub; tw_toy "$T/toy"; grep -q '^spec-home:' .vid/tw/settings || echo 'spec-home: owner/shop-vid-home' >> .vid/tw/settings; TAB=$(printf '\t'); A=.vid/decide/queue/answers
qs() { RC=0; sh "$CHECKS/queue.sh" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
asks() { mkdir -p ".vid/tw/changes/$1/$2"; printf '%s\n' "$3" > ".vid/tw/changes/$1/$2/question"; ch_open "$1" "$2"; ch_state asked "$1" "$2"; }
item() { grep "^- Q[0-9]* .* · change #$1 to the spec: " .vid/RUN-STATE.md; }; qn() { item "$1" | sed 's/^- \(Q[0-9]*\) .*/\1/'; }
nothing() { [ "$(ch_calls '^land\|^no ')" = "$K" ] || fail "$1: change.sh was run"; [ "$(grep -c "${TAB}change:" "$A" || :)" = "$KA" ] || fail "$1: an answer was recorded"; [ -n "$(item 7)" ] || fail "$1: the item went"; }
qs sync --say; ! grep -q 'change #' .vid/RUN-STATE.md || fail 'an item with no change on record'; qs changes; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'changes said something with none'
mkdir -p .vid/tw/changes; ch_state seen 6 bbbb; ch_state checked 6 bbbb; qs sync --say; [ -z "$(item 6)" ] || fail 'a change that asks nothing is an item'
asks 7 aaaa "mia: the digest at eight.
It changes 1 row."; K=0; KA=0; qs sync   # listed, not said to the owner
[ "$(item 7 | grep -c 'gates nothing · change #7 to the spec: mia: the digest at eight. · It changes 1 row. · answer yes to take it in, or no')" = 1 ] || fail "the item: $(item 7)"
Q7=$(qn 7); qs keys; ok "^change:7$TAB"; qs changes; ok "^6${TAB}seen\|^6${TAB}checked${TAB}handed in, to be checked"; ok "^7${TAB}asked${TAB}mia: the digest at eight"
for b in RM stand-in; do qs answer "$Q7" --by "$b" yes 'fine'; [ "$RC" != 0 ] || fail "a yes by $b was taken"; ok "never\|owner's alone"; nothing "by $b"; done
qs answer "$Q7" maybe 'x'; [ "$RC" != 0 ] || fail 'an answer that is neither yes nor no was taken'; nothing 'neither'
# told once; then an answer to what it no longer asks
qs sync --say; ok "^say to the owner now, as text: $Q7: change #7 "; qs sync --say; no '^say to the owner now'
sleep 1; asks 7 cccc 'mia: the digest at eight. It changes 4 rows.'; qs sync; qs answer "$Q7" yes 'Yes, one row'; [ "$RC" != 0 ] || fail 'a yes to one row took in four'; ok 'asked now: change #7 .*changes 4 rows'; nothing 'a yes to the older words'
qs answer "$Q7" yes 'Yes, one row'; [ "$RC" != 0 ] || fail 'the same yes, given again before the new question was shown, took it in'; nothing 'the same yes again'
sed '/^spec-home:/d' .vid/tw/settings > "$T/s0"; cp .vid/tw/settings "$T/s1"; cat "$T/s0" > .vid/tw/settings; qs changes; [ ! -s "$T/out" ] || fail 'changes said something with no home named'; qs answer change:7 yes 'Yes'; [ "$RC" != 0 ] && [ "$(ch_calls '^land')" = 0 ] || fail 'a change was taken in with no home named'; cat "$T/s1" > .vid/tw/settings
sleep 1; asks 7 dddd 'mia: the digest at nine. It changes 2 rows.'; qs sync --say; ok "^say to the owner now, as text: $Q7: change #7 .*changes 2 rows"; [ "$(qn 7)" = "$Q7" ] || fail 'the question got another number'
# yes: the landing with their words; one that did not land keeps the yes
echo 3 > "$T/ch/land"; qs answer "$Q7" yes 'Yes, take it in'; [ "$RC" = 3 ] || fail "the landing's exit is not the answer's ($RC)"; ok '^the stand-in: not landed'; [ "$(ch_calls '^land 7 --words Yes, take it in$')" = 1 ] || { cat "$T/ch/calls" >&2; fail 'the landing was not called with their words'; }
[ -z "$(item 7)" ] || fail 'a change with its yes still asks'; grep -q "${TAB}change:7${TAB}yes${TAB}.*${TAB}owner${TAB}not in yet" "$A" || fail "the yes is not on record: $(cat "$A")"; qs changes; ok "^7${TAB}yes${TAB}has its yes and is not in yet"; rm "$T/ch/land"
asks 8 eeee 'ben: a new limit'; qs sync --say; qs answer change:8 --by delegate yes 'as they said'; [ "$RC" != 0 ] && [ "$(ch_calls '^land 8')" = 0 ] || fail 'a yes in the owner'"'"'s place was taken, automated mode off'; qs control auto on 'decide for me'; ok '^Automated mode is on'
qs answer change:8 --by delegate yes 'as they said'; [ "$RC" != 0 ] && [ "$(ch_calls '^land 8')" = 0 ] || fail 'a yes in the owner'"'"'s place was taken, automated mode on'; qs answer change:8 yes 'as they said'; [ "$RC" = 0 ] || fail 'the yes failed'; ok '^landed 1 at '; ok '^change-in 8 '; [ "$(ch_calls '^land 8 --words as they said$')" = 1 ] || fail 'the landing was not called with their words'
[ -z "$(item 8)" ] && grep -q "${TAB}change:8${TAB}yes${TAB}.*${TAB}owner${TAB}landed" "$A" || fail 'the landed change is not on record, or still asks'
asks 9 ffff 'ben: the colours'; qs sync --say; no '^say to the owner now'; qs turn; [ "$(sed -n 1p "$T/out")" = "$(qn 9)" ] || fail 'automated mode on: the wait does not name the change'; qs answer change:9 no 'Not now'; [ "$RC" = 0 ] || fail 'a no failed'; [ "$(ch_calls '^no 9 Not now$')" = 1 ] && [ "$(ch_calls '^land 9')" = 0 ] || fail 'the no was not called with their words'; [ -z "$(item 9)" ] || fail 'a declined change still asks'
qs answer change:9 yes 'Yes after all'; [ "$RC" != 0 ] && [ "$(ch_calls '^land 9')" = 0 ] || fail 'a change that ended was taken in'
qs control auto off 'I am back'; asks 10 abcd 'ben: the footer'; qs sync --say; [ -n "$(item 10)" ] || fail 'no item'; ch_state gone 10 abcd; qs sync; [ -z "$(item 10)" ] || fail 'the item stays after the change ended'
# one kept while another question is out: said to wait, and named by the wait once the place is free, which is as they were shown it
qs ask own 'Which colour is it?'; QO=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); ok "^say to the owner now, as text: $QO: "; asks 11 abce 'ben: the header'; qs sync --say; no '^say to the owner now'; Q11=$(qn 11); ok "^wait their turn (1): $Q11\$"; qs answer change:11 yes 'Yes'; [ "$RC" != 0 ] || fail 'a yes to a change kept back was taken'
qs answer "$QO" blue Blue; qs turn; [ "$(cat "$T/out")" = "$Q11" ] || fail 'the wait does not name the change in its turn'; qs answer change:11 yes 'Yes'; [ "$RC" = 0 ] && [ "$(ch_calls '^land 11 ')" = 1 ] || fail 'a yes to a change the wait named was refused'
echo 'queue-change: ok'
