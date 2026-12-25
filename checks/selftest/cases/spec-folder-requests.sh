#!/bin/sh
# Purpose: selftest case — the planner's requests as the spec side meets them (THREE-LAYERS-3, R5): `change.sh requests`, `request`, `hand-in --answers`, `answer`. Each open request is named with its want; its text is given once the spec here holds
# what it was written from; a change for it names its issue and the count read. One change stands for one request: while it does, the request is shown to nobody and another change for it is refused; sent back, it is among the open ones again,
# and its writer hands in again with it, or somebody else does. Closed, not read here, or added to since: refused. An answer S-13 is said for the text read here, and the request is then shown no more. What was answered to a change handed in from here is
# told once. `--wait` ends on a line, or at its time with none. A change's writer is said by `tool:`. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN VID_WAIT_TICK VID_WAIT_MAX 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "spec-folder-requests: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask-home.sh"
ah_toy auto; q_() { CH requests; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "$1" ] || fail "the requests are not '$1': $2"; }; no_() { [ "$RC" = 1 ] && grep -qF -- "$1" "$T/err" || fail "not refused as '$1': $2 (exit $RC)"; }; w='fix what the item says'
ah_w a ben; q_ '' 'none'; ch_p; echo 'one line' >> NOTES.md; git add NOTES.md; ch_quick 'a note'; ah_ask fix a; A=$I; tm() { sed -n "s/^request: $1 //p" "$HH/issues/$2/body"; }; RA="request #$A $(tm 1 "$A") — $w"
mkdir -p "$HH/issues/90/comments"; ah_body "$A" > "$HH/issues/90/body"; echo t > "$HH/issues/90/title"; echo OPEN > "$HH/issues/90/state"; echo eva > "$HH/issues/90/author"
ah_w a ben; q_ "$RA" 'one'; CH request "$A"; no_ 'is older than' 'a later spec'; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'start'; CH request "$A"; [ "$RC" = 0 ] && cmp -s "$T/out" "$T/rq" || fail "its text (exit $RC)"; CH request 90; no_ 'is no request' 'a stranger'"'"'s'
ah_w b eva; ch_row 'with no sign-in' 'soon, with no sign-in'; ch_draft "$W"; DE=$DN; CH hand-in "$DE" --answers "$A"; no_ 'was not read here' 'not read'; CH answer "$A" question 'x?'; no_ 'was not read here' 'not read'; CH request "$A"; [ "$RC" = 0 ] || fail 'eva cannot read it'
# handed in: it names the request, nobody is shown it, nobody else hands one in
ah_w a ben; ah_change 'with no sign-in' 'at once, with no sign-in' "$A"; C1=$C; sed '/^$/q' "$HH/prs/$C1/body" > "$T/hd"; grep -qx "answers: #$A 1" "$T/hd" && grep -qx 'tool: claude-code' "$T/hd" || fail "the change does not name it: $(cat "$T/hd")"
q_ '' 'one a change stands for'; ah_w b eva; q_ '' 'to nobody'; CH request "$A"; no_ "change #$C1 stands for" 'read again'; CH hand-in "$DE" --answers "$A"; no_ "change #$C1 stands for request #$A" 'a second change'; CH answer "$A" nothing 'REQ-1: x'; no_ "change #$C1" 'answered beside a change'
# sent back: open again for everybody; told once; the writer again, with the request kept
back_() { ch_say "$1" toy "vid: back $(ch_head "$1") — $2"; }; back_ "$C1" 'too short'; q_ "$RA" 'sent back'; ah_w a ben; CH requests; grep -qx "answered #$C1 vid: back $(ch_head "$C1") — too short" "$T/out" && grep -qx "$RA" "$T/out" || fail 'what was answered is not told'; q_ "$RA" 'told twice'
ch_row 'with no sign-in' 'now, with no sign-in'; ch_draft "$W"; D2=$DN; CH hand-in "$D2" --again "$C1"; [ "$RC" = 0 ] && grep -qx "answers: #$A 1" "$HH/prs/$C1/body" || fail "again lost the request (exit $RC)"; git checkout -q -- .; q_ '' 'again'
# sent back, and another person's instead; the first writer is then refused
back_ "$C1" 'no'; ah_w b eva; CH hand-in "$DE" --answers "$A"; [ "$RC" = 0 ] || fail "another person's (exit $RC)"; C2=$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out"); CH hand-in "$DE" --answers "$A"; no_ 'handed in already' 'twice'
ah_w a ben; ch_row 'with no sign-in' 'late, with no sign-in'; ch_draft "$W"; CH hand-in "$DN" --again "$C1"; no_ "change #$C2 stands for" 'the first writer'; git checkout -q -- .
# words added since it was read
ch_say "$C2" toy "vid: no $(ch_head "$C2") — not so"; echo CLOSED > "$HH/prs/$C2/state"; ch_p; AS again 1 'and in bold'; K=1; ah_send; ah_w a ben; CH hand-in "$DN" --answers "$A"; no_ 'words were added' 'an older text'; CH hand-in "$DN" --again "$C1"; no_ 'words were added' 'again, an older text'; CH answer "$A" question 'x?'; no_ 'words were added' 'answered, an older text'
CH request "$A"; tail -n 1 "$T/out" | grep -qx 'and in bold' || fail 'the words added are not given'; CH hand-in "$DN" --again "$C1"; [ "$RC" = 0 ] && grep -qx "answers: #$A 2" "$HH/prs/$C1/body" || fail "not taken over with the newest count (exit $RC)"
# answers with no change
ch_p; ah_ask fix b; B=$I; ah_w a ben; CH request "$B"; CH answer "$B" nothing 'it is there'; no_ '<id>: <its words>' 'no id'; CH answer "$B" question 'May it be
green?'; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "said on request #$B" ] && [ "$(cat "$HH/issues/$B/comments/1")" = "$(printf 'vid: answer question — May it be green?\nto: 1')" ] || fail "the question (exit $RC)"; q_ '' 'answered'; CH request "$B"; no_ 'is answered' 'read again'
# over
echo CLOSED > "$HH/issues/$B/state"; CH request "$B"; no_ 'is over' 'closed'; ch_row 'with no sign-in' 'here, with no sign-in'; ch_draft "$W"; CH hand-in "$DN" --answers "$B"; no_ 'is over' 'handed in for a closed one'; git checkout -q -- .
# the wait; another tool
t0=$(date +%s); VID_WAIT_TICK=1; VID_WAIT_MAX=3; export VID_WAIT_TICK VID_WAIT_MAX; CH requests --wait; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ $(($(date +%s) - t0)) -ge 2 ] || fail "the wait (exit $RC)"; VID_WAIT_MAX=300; ( sleep 4; cd "$P"; unset FAKE_GH_LOGIN; as_rq fix c; sh "$CHECKS/ask.sh" new "$T/rq"; sh "$CHECKS/ask.sh" open 3 ) > /dev/null 2>&1 & CH requests --wait; grep -q '^request #[0-9]* .* — fix what the item says$' "$T/out" || fail 'the wait does not end on one'; wait
I=$(sed -n 's/^request #\([0-9]*\) .*/\1/p' "$T/out"); CH request "$I"; ch_row 'opens the unsubscribe' 'shows the unsubscribe'; ch_draft "$W"; unset CLAUDECODE; CH hand-in "$DN" --answers "$I"; grep -qx 'tool: other' "$HH/prs/$(sed -n 's/^change #\([0-9]*\) .*/\1/p' "$T/out")/body" || fail 'another tool is not said'
rm -rf "$HH/issues/90"; ch_posts; echo 'spec-folder-requests: ok'
