#!/bin/sh
# Purpose: selftest case — what ViD wrote itself is not told as a person's words (DEC-2, checks/look.sh; lib.sh's OWNF), on GitHub manual's toy and
# the fake gh (fixtures/accept.sh), where ViD posts with the owner's sign-in. The owner's login alone: a ticket's parts, `RM:` answers, a request;
# no look. Then a second person's question on a ticket, answered by ViD, and a word typed by the owner on another: the text holds the question, one line
# of the answer, and no part of a ticket; what only the owner wrote on is counted, not shown, at a first look. At a later look the owner's words are there, those too that open
# nearly as a form of ViD's do; a draft of ViD's sent in chat is named so, and with it alone no look; an answer of ViD's is looked at while an item of a look is open.
# And, where the contract is, each of its examples that ViD writes in an issue or a comment is ViD's, and none of the others is, the protocol's lines aside.
# Env: CHECKS.
# selftest-reads: the whole tree — contract/CONTRACT.md and the messages of contract/examples/
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "look-own-posts: $*" >&2; cut -c1-300 "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; F=$FAKEGH; X=.vid/none; NOW0=$(date +%s)
at() { date -u -r $((NOW0 - $1)) '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$((NOW0 - $1))" '+%Y-%m-%dT%H:%M:%SZ'; }
say() { _d=$F/issues/$1; mkdir -p "$_d/comments" "$_d/cby" "$_d/cat"; _k=$(($(ls "$_d/comments" | sort -n | tail -n 1) + 1)); printf '%s\n' "$4" > "$_d/comments/$_k"; echo "$2" > "$_d/cby/$_k"; at "$3" > "$_d/cat/$_k"; at "$3" > "$_d/updated"; }
rd() { RC=0; sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1: the read exited $RC"; X=$(sed -n 's/^look due — .* in chat: //p' "$T/out"); X=${X:-.vid/none}; }
has() { grep -qF -- "$1" "$X" || { cp "$X" "$T/out"; fail "the words lack: $1"; }; }; no() { ! grep -qF -- "$1" "$X" || { cp "$X" "$T/out"; fail "the text holds: $1"; }; }
done_() { n=${X##*/}; n=${n%.md}; printf '%s\n' "$@" > ".vid/round/look/answer-$n"; sh "$CHECKS/look.sh" done "$n" > "$T/out" 2>&1 || fail 'the answer is refused'; }
for _d in "$F"/issues/* "$F"/prs/*; do [ ! -d "$_d" ] || at 900000 > "$_d/updated"; done; B=$(gh_issue 'A part'); echo "$AC_N" > "$F/issues/$B/parent"; at 900000 > "$F/issues/$B/updated"
Q='Question: ROW-001 — which page comes first?'; PART="Ticket #$AC_N, part 2 of 2, writing 0123456789ab.

$(awk 'BEGIN { for (i = 0; i < 900; i++) print "a line of the ticket, as ViD wrote it" }')"
# the owner's login alone, all of it ViD's
say "$AC_N" toy 800 "$PART"; say "$AC_N" toy 790 "RM: $Q

The first one."; say "$AC_N" toy 780 'request ROW-001 — the case is not in the report'; rm -rf .vid/next/look .vid/round/look .vid/round/said; rd alone
! grep -q '^look' "$T/out" || { cat "$X" >> "$T/out" 2>/dev/null; fail "ViD's own posts ask for a look"; }
# a second person, ViD's answer, the owner by hand; a first look
say "$AC_N" ana 700 "$Q"; say "$AC_N" toy 690 "RM: $Q

The first one, as D-001 says."; say "$B" toy 680 'I will look at this part on Monday.'; rm -rf .vid/next/look .vid/round/look .vid/round/said; rd first
[ "$(wc -c < "$X")" -lt 3000 ] || { cp "$X" "$T/out"; fail 'the words of a first look hold what ViD wrote'; }
grep -q '^look due — 1 on GitHub, 0 in chat' "$T/out" || fail 'the first look counts more than the one word of a person'; has "ana, "; has ", ViD, "; has "    RM: $Q"; has 'this is the first look'
has '1 item on which nobody but the owner wrote since'; no 'a line of the ticket'; no 'as D-001 says'; no 'on Monday'; no 'request ROW-001'
done_ "waits — $(sed -n 's/^- .*, ana, //p' "$X") — Ana asks which page"
# a later look: the owner's own words, whatever they open like; ViD's answer alone while an item is open
say "$AC_N" toy 500 "RM: $Q

Again, the first."; rd answered; grep -q '^look due' "$T/out" || fail "ViD's answer is not looked at while an item of a look is open"; has "    RM: $Q"; done_ 'settled — B1 — answered'
say "$B" toy 400 'Read this before Monday, please.'; say "$B" toy 395 'vid: please do the smaller page first'; say "$B" toy 390 'RM: no, I meant the other page'; say "$B" toy 385 'close: not yet, wait for me'; say "$B" toy 383 'vid: decide 4f1c0b7d2a9e

and tell me how you read it'; say "$B" ana 380 'Understood.'; say "$B" toy 375 "$PART"; rd later
grep -q '^look due — 6 on GitHub' "$T/out" || { cat "$X" >> "$T/out"; fail 'words of a person are lost, or ViD'"'"'s are among them'; }
for w in 'Read this before' 'vid: please do' 'RM: no, I meant' 'close: not yet' 'how you read it' 'Understood.'; do has "$w"; done; no 'a line of the ticket'; done_ nothing
# chat: a draft of ViD's, sent on the owner's word
C=https://acme-test.slack.com/archives/C0TEAM001; mkdir -p .vid/round/look .vid/next/slack-send; printf '%s\tS-1\tsent https://acme-test.slack.com/archives/C0TEAM001/p1764583320000001\n' "$(at 300)" >> .vid/next/slack-send/log
ch() { printf -- '- %s, #team, %s, %s/%s\n    %s\n' "$(at 300)" "$1" "$C" "$2" "$3" >> .vid/round/look/chat; }
ch toy 'p1764583320000001?thread_ts=1' 'Answered on the ticket.'; rd sent; ! grep -q '^look' "$T/out" || fail "a draft of ViD's alone asks for a look"
mkdir -p .vid/round/look; ch toy 'p1764583320000001?thread_ts=1' 'Answered on the ticket.'; ch toy p1764583320000002 'And I will be there.'; rd chat
grep -q '^look due — 0 on GitHub, 1 in chat' "$T/out" && has "sent on the owner's word)" && has 'And I will be there.' || fail "ViD's draft in chat is told as the owner's words, or theirs are lost"; done_ nothing
# the one list, held to the contract
K=$CHECKS/../contract; [ -f "$K/CONTRACT.md" ] || { echo 'look-own-posts: ok'; exit 0; }
. "$CHECKS/lib.sh"; m=0
awk -F'\t' '/^```contract-messages/ { on = 1; next } on && /^```/ { exit } on && $1 ~ /^M-/ && $5 ~ /issue|comment/ && $11 == "-" { print $1 "\t" $2 }' "$K/CONTRACT.md" > "$T/ms"; [ -s "$T/ms" ] || fail 'the contract lists no message'
while IFS="$(printf '\t')" read -r i w; do for e in "$K/examples/$i"-*/message; do [ -f "$e" ] || continue; l=$(sed -n 1p "$e"); o=$(printf '%s\n' "$l" | awk "$QUESF $OWNF"'{ print ownf($0) + 0 }'); echo "$i $w $l" > "$T/out"; m=$((m + 1))
  case $w:$o:$l in vid:1:*|dev:1:vid:\ *|eng:1:vid:\ *|team:1:vid:\ *|dev:0:*|team:0:*|eng:0:*) ;; vid:0:*) [ "$i" = M-4 ] || fail "a message ViD writes is told as a person's" ;; *) fail "another side's message is told as ViD's" ;; esac; done; done < "$T/ms"
[ "$m" -gt 40 ] || fail "only $m examples were read"
echo 'look-own-posts: ok'
