#!/bin/sh
# Purpose: selftest case — Slack replies the owner approves (BL-B4, F-47), checks/slack.sh's records and gates on a made-up project
# folder; no Slack is reached, the case plays it by passing made-up links to `sent`. (a) a reply draft's card names the channel, the
# target's author, time, first line and link, the tags and the exact text; two drafts get S-1 and S-2. (b) a `@jo` off the name list is
# refused, writing nothing; named, it passes and `send` prints `<@U…>`; an e-mail address is no mention; `<@`, `<!here>` and
# `<!subteam^…>` are refused. (b2) a link whose channel, or `cid`, is not `--channel`'s is refused; `thread_ts` gives the thread, a link
# with no query the message's own ts. (c) the order and the owner's words, so no send before approve, no approve or send on words that are
# not the command alone, the confirmation line, `sending`, one send only, `sent`, `drop`. (d) a replacement's new id, the old one
# unsendable; a name-list change changes no draft; a draft edited after its approval refuses the send. (e) `refused` prints the
# paste-ready text. (f) a reaction. (g) `--from` takes the sorted file's message word for word. (h) `slack-channels: none` refuses.
# (l) the first line of the message answered is on the card `draft` prints and nowhere else: in no file but .vid/round's, whatever the draft goes
# through, nor on a card printed later.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "slack-send: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
mkdir -p "$T/p/.vid/tw" "$T/p/.vid/decide/queue"; cd "$T/p"
printf 'layout: separate\nslack-channels: dev,team\n' > .vid/tw/settings
SL() { sh "$CHECKS/slack.sh" "$@"; }
ok() { SL "$@" > "$T/out" 2>&1 || fail "slack.sh $* was refused"; }
no() { RC=0; SL "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "slack.sh $* was not refused (exit $RC)"; }
st() { awk -F'\t' -v s="$1" '$2 == s { x = $3 } END { print x }' .vid/next/slack-send/log; }
nowhere() { ! grep -rlF -e "$F1" -e 'In the thread' .vid --exclude-dir=round > "$T/out" 2>/dev/null || fail "the message answered is written down $1"; }
txt() { printf '%s\n' "$2" > "$T/$1"; }
D=.vid/next/slack-send; W=https://acme-test.slack.com/archives
L1=$W/C0DEV0001/p1764583320123456; TH="$W/C0DEV0001/p1764583400000200?thread_ts=1764583000.000100&cid=C0DEV0001&utm=x"
RE="--reply $L1 Ana 2026-12-01T10:02Z"; F1='Can someone check the export?'
RC=0; SL > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] || fail "no command is not a usage error (exit $RC)"
ok name kim U0KIM0001 'Kim Lee' --words 'Kim is U0KIM0001'
grep -qx "kim${TB}U0KIM0001${TB}Kim Lee" .vid/next/slack-names || fail "the name list does not hold kim: $(cat .vid/next/slack-names)"
# (a) the card; two drafts, S-1 and S-2
txt t1 'Thanks @kim, the export is fixed in #12.'; txt t2 'A plain note for the channel.'
ok draft --channel '#dev' C0DEV0001 $RE "$F1" --text-file "$T/t1"
for k in 'S-1' '#dev (C0DEV0001)' "Ana's 2026-12-01T10:02Z message" "\"$F1\"" "$L1" 'tags: Kim Lee'; do grep -qF -- "$k" "$T/out" || fail "the card does not say: $k"; done
grep -qxF 'Thanks @kim, the export is fixed in #12.' "$T/out" || fail 'the card does not show the exact text'
nowhere 'by the draft'; ok card S-1; grep -qF "to: Ana's 2026-12-01T10:02Z message $L1" "$T/out" && ! grep -qF "$F1" "$T/out" || fail 'a card printed later does not show the author, the time and the link alone'
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t2"; grep -qF 'S-2' "$T/out" && grep -qF 'a new message in #dev (C0DEV0001)' "$T/out" && grep -qF 'tags: no one' "$T/out" || fail 'the second draft is not S-2, a new message tagging no one'
[ "$(st S-1)" = drafted ] && [ "$(st S-2)" = drafted ] || fail "S-1 and S-2 are not drafted: $(cat $D/log)"
ok card S-1; grep -qxF 'Thanks @kim, the export is fixed in #12.' "$T/out" || fail 'card S-1 does not show the text again'
# (b) mentions real or refused
txt t3 'Ping @jo about it.'; ls $D > "$T/ls0"; cp $D/log "$T/log0"
no draft --channel '#dev' C0DEV0001 --text-file "$T/t3"; grep -qF '@jo is not on your name list' "$T/out" || fail 'a handle off the list is not named'
ls $D | cmp -s - "$T/ls0" && cmp -s $D/log "$T/log0" || fail 'a refused draft wrote something'
ok name jo U0JO00001 'Jo Park' --words 'add Jo'
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t3"; grep -qF 'S-3' "$T/out" && grep -qF 'tags: Jo Park' "$T/out" || fail 'the draft naming @jo did not pass once jo is on the list'
ok approve S-3 --words 'approve S-3'; ok send S-3 --words 'send S-3'; grep -qxF 'Ping <@U0JO00001> about it.' "$T/out" || fail "send does not print jo's real mention"
ok sent S-3 "$W/C0DEV0001/p1764590000000300"
txt t4 'Mail a@b.example for access.'; ok draft --channel '#dev' C0DEV0001 --text-file "$T/t4"; grep -qF 'tags: no one' "$T/out" || fail 'an e-mail address was taken as a mention'
for s in 'Hi <@U1>, look.' '<!here> look.' '<!subteam^S1> look.' 'Hi <#C0DEV0001>.'; do txt t5 "$s"; no draft --channel '#dev' C0DEV0001 --text-file "$T/t5"; grep -qF "the text holds Slack's coded form" "$T/out" || fail "a text holding Slack's coded form was not refused: $s"; done
for h in here channel everyone; do txt t5 "Look @$h"; no draft --channel '#dev' C0DEV0001 --text-file "$T/t5"; grep -qF "@$h is not on your name list" "$T/out" || fail "@$h was not refused"; done
# (b2) the target from its link alone
no draft --channel '#dev' C0DEV0001 --reply "$W/C0OTH0001/p1764583320123456" Ana 10:02 "$F1" --text-file "$T/t2"; grep -qF "the link's channel (C0OTH0001) is not #dev (C0DEV0001)" "$T/out" || fail "a link of another channel is not refused as such"
no draft --channel '#dev' C0DEV0001 --reply "$W/C0DEV0001/p1764583320123456?thread_ts=1764583000.000100&cid=C0OTH0001" Ana 10:02 "$F1" --text-file "$T/t2"; grep -qF "(C0OTH0001) is not #dev (C0DEV0001)" "$T/out" || fail "a link whose cid is another channel's is not refused"
no draft --channel '#dev' C0DEV0001 --reply 'https://acme-test.slack.com/files/x' Ana 10:02 "$F1" --text-file "$T/t2"
no draft --channel '#dev' NOTANID --text-file "$T/t2"
ok draft --channel '#dev' C0DEV0001 --reply "$TH" Bo 2026-12-01T10:05Z 'In the thread' --text-file "$T/t2"; S5=$(sed -n 's/^\(S-[0-9]*\).*/\1/p' "$T/out" | head -n 1); [ "$S5" = S-5 ] || fail "the thread draft is not S-5: $S5"
ok approve S-5 --words 'approve S-5'; ok send S-5 --words 'send S-5'; grep -qx 'thread 1764583000.000100' "$T/out" || fail "the link's thread_ts is not the thread sent"
ok sent S-5 "$W/C0DEV0001/p1764590000000500"
# (c) the order and the owner's words
no send S-1 --words 'send S-1'; grep -qF 'S-1' "$T/out" || fail 'a send before the approval is not refused'
for w in 'approve S-12' "don't approve S-1" 'approve S-1 and send S-1' ''; do no approve S-1 --words "$w"; done
[ "$(st S-1)" = drafted ] || fail 'a refused approve changed S-1'
ok approve S-1 --words '  Approve S-1! '
grep -qxF "Send S-1 to #dev (C0DEV0001), in reply to Ana's 2026-12-01T10:02Z message, tagging Kim Lee? Say \"send S-1\"." "$T/out" || fail 'the confirmation line is not as the protocol writes it'
for w in 'send it' 'send S-2' 'should I send S-1?'; do no send S-1 --words "$w"; grep -qF 'the words are not "send S-1"' "$T/out" || fail "send on the words '$w' was not refused for its words"; done
ok send S-1 --words 'Send S-1.'; cp "$T/out" "$T/s1"
printf 'channel C0DEV0001\nthread 1764583320.123456\ntext\nThanks <@U0KIM0001>, the export is fixed in #12.\n' | cmp -s - "$T/s1" || fail "send does not print the channel, the thread and the text: $(cat "$T/s1")"
cmp -s "$T/s1" $D/S-1.send || fail 'send did not write what it printed beside the draft'
[ "$(st S-1)" = sending ] || fail 'S-1 is not sending'
grep -q "${TB}S-1${TB}sending${TB}Send S-1\.\$" $D/log && grep -q "${TB}S-1${TB}approved${TB}[^ ]* *Approve S-1!" $D/log || fail "the words are not recorded with the steps: $(cat $D/log)"
no send S-1 --words 'send S-1'; ok list; grep -q '^S-1 sending' "$T/out" || fail 'list does not show S-1 sending'
ok sent S-1 "$W/C0DEV0001/p1764590000000100"; [ "$(st S-1)" = sent ] || fail 'S-1 is not sent'
ok list; ! grep -q '^S-1 ' "$T/out" || fail 'list still shows S-1, sent'; grep -q '^S-2 drafted' "$T/out" || fail 'list does not show S-2'
no send S-1 --words 'send S-1'; no sent S-1 "$W/C0DEV0001/p1"
no drop S-2 --words 'drop it'; ok drop S-2 --words 'drop S-2'; [ "$(st S-2)" = dropped ] || fail 'S-2 is not dropped'
no approve S-2 --words 'approve S-2'; no send S-2 --words 'send S-2'
# (d) a replacement, a name-list change, an edit after the approval
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t2"; ok approve S-6 --words 'approve S-6'
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t4" --replaces S-6; grep -qF 'S-7' "$T/out" || fail 'the replacement is not S-7'
[ "$(st S-6)" = replaced ] || fail 'S-6 is not marked replaced'; grep -q "${TB}S-6${TB}replaced${TB}S-7\$" $D/log || fail 'S-6 is not marked replaced S-7'
no send S-6 --words 'send S-6'; no approve S-6 --words 'approve S-6'
no draft --channel '#dev' C0DEV0001 --text-file "$T/t2" --replaces S-1
ok draft --channel '#dev' C0DEV0001 $RE "$F1" --text-file "$T/t1"; grep -qF 'S-8' "$T/out" || fail 'not S-8'; ok card S-8; cp "$T/out" "$T/c8"
ok name kim U0KIM0002 'Kim Lee-Ray' --words "Kim's new id"; [ "$(grep -c '^kim' .vid/next/slack-names)" = 1 ] || fail 'name did not replace kim'
ok card S-8; cmp -s "$T/out" "$T/c8" || fail 'a name-list change changed the card'
ok approve S-8 --words 'approve S-8'; grep -qF 'tagging Kim Lee?' "$T/out" || fail 'the confirmation line does not read the draft'"'"'s tag'
ok send S-8 --words 'send S-8'; grep -qxF 'Thanks <@U0KIM0001>, the export is fixed in #12.' "$T/out" || fail 'a name-list change changed what send prints'
ok sent S-8 "$W/C0DEV0001/p1764590000000800"
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t2"; ok approve S-9 --words 'approve S-9'; printf 'one more line\n' >> $D/S-9
no send S-9 --words 'send S-9'; grep -qF 'S-9 changed after its approval' "$T/out" || fail 'a draft edited after its approval was not refused as such'
[ "$(st S-9)" = approved ] && [ ! -e $D/S-9.send ] || fail 'a refused send changed S-9'
# (e) the paste-ready text, approved and sending
ok draft --channel '#dev' C0DEV0001 $RE "$F1" --text-file "$T/t3"; no refused S-10 'not approved'
ok approve S-10 --words 'approve S-10'; ok refused S-10 'no Slack connector in this session'
grep -qxF "S-10 not sent: no Slack connector in this session. Paste this into #dev (C0DEV0001), in reply to $L1:" "$T/out" || fail "the paste-ready line is not as written: $(head -n 1 "$T/out")"
grep -qxF 'Ping @Jo Park about it.' "$T/out" || fail 'the paste-ready text does not write the mention as the person'"'"'s name'
[ "$(st S-10)" = refused ] || fail 'S-10 is not refused'; no send S-10 --words 'send S-10'
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t2"; ok approve S-11 --words 'approve S-11'; ok send S-11 --words 'send S-11'
ok refused S-11 'channel_not_found'; grep -qF 'S-11 not sent: channel_not_found. Paste this into #dev (C0DEV0001):' "$T/out" || fail 'a new message refused has no paste-ready text'
no sent S-11 "$W/C0DEV0001/p1"; no refused S-11 again
# (f) a reaction
no draft --channel '#dev' C0DEV0001 --react 'Eyes!' "$L1" Ana 2026-12-01T10:02Z "$F1"
ok draft --channel '#dev' C0DEV0001 --react eyes "$L1" Ana 2026-12-01T10:02Z "$F1"; grep -qF 'S-12' "$T/out" && grep -qF ':eyes:' "$T/out" || fail 'the reaction is not S-12 with its emoji'; grep -qF "message \"$F1\" $L1" "$T/out" || fail "a reaction's card does not show the message it answers"
ok approve S-12 --words 'approve S-12'
grep -qxF "React :eyes: to Ana's 2026-12-01T10:02Z message in #dev (C0DEV0001)? Say \"send S-12\"." "$T/out" || fail 'the reaction'"'"'s confirmation line is not as written'
ok send S-12 --words 'send S-12'; grep -qx 'react eyes 1764583320.123456' "$T/out" && grep -qx 'channel C0DEV0001' "$T/out" && ! grep -qx 'text' "$T/out" || fail "the reaction's send is not channel and react: $(cat "$T/out")"
ok sent S-12 "$L1"
# (g) from the panel
printf 'sorted 2026-12-03T09:00:00Z\nraise 1\n\nline todo B1,B2\ntitle Answer the team\ndo Say yes\nwhat The team asked about the limit\nask Tell them ten?\nabout the limit\nmessage Ten is fine, @kim will merge it.\nmessage Twenty is fine too.\nthen they build it\n\nline later B3\nwhat the third\nthen spring\n' > .vid/decide/queue/sorted
ok draft --channel '#dev' C0DEV0001 --from B2; grep -qxF 'Ten is fine, @kim will merge it.' "$T/out" || fail '--from B2 did not take the message word for word'
grep -qx 'from: B2' $D/S-13 && [ "$(sed -n '/^text:$/,$p' $D/S-13 | sed 1d)" = 'Ten is fine, @kim will merge it.' ] || fail "S-13 does not record its source and text: $(cat $D/S-13)"
grep -qx "tag: kim U0KIM0002 Kim Lee-Ray" $D/S-13 || fail 'S-13 does not keep the tag as the list stands'
ok draft --channel '#dev' C0DEV0001 --from B1:2; grep -qxF 'Twenty is fine too.' "$T/out" || fail '--from B1:2 did not take the second message'
no draft --channel '#dev' C0DEV0001 --from B9; no draft --channel '#dev' C0DEV0001 --from B3; no draft --channel '#dev' C0DEV0001 --from B1:3
# ids never reused
ok list; [ "$(ls $D | grep -c '^S-[0-9]*$')" = 14 ] || fail "not 14 drafts: $(ls $D)"
# (i) a draft approved, then dropped: its send refused for the drop
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t2"; ok approve S-15 --words 'approve S-15'; ok drop S-15 --words 'drop S-15'
no send S-15 --words 'send S-15'; grep -qF 'S-15 is dropped' "$T/out" || fail 'an approved draft, then dropped, is not refused for its drop'
# (j) the channel, the target or a tag's member id changed after the approval refuses the send, as the text does
ok draft --channel '#dev' C0DEV0001 $RE "$F1" --text-file "$T/t2"; ok approve S-16 --words 'approve S-16'
sed 's/^channel: .*/channel: #ops C0OPS0001/' $D/S-16 > "$T/e" && cat "$T/e" > $D/S-16
no send S-16 --words 'send S-16'; grep -qF 'S-16 changed after its approval' "$T/out" || fail 'a channel changed after its approval was not refused'
ok draft --channel '#dev' C0DEV0001 $RE "$F1" --text-file "$T/t2"; ok approve S-17 --words 'approve S-17'
sed "s#^reply: .*#reply: $W/C0DEV0001/p1764583999000900 1764583999.000900#" $D/S-17 > "$T/e" && cat "$T/e" > $D/S-17
no send S-17 --words 'send S-17'; grep -qF 'S-17 changed after its approval' "$T/out" || fail 'a target changed after its approval was not refused'
ok draft --channel '#dev' C0DEV0001 --text-file "$T/t1"; ok approve S-18 --words 'approve S-18'
grep -qx 'tag: kim U0KIM0002 Kim Lee-Ray' $D/S-18 || fail "S-18 holds no tag line to change: $(cat $D/S-18)"
sed 's/^tag: kim U0KIM0002 /tag: kim U0OTH0009 /' $D/S-18 > "$T/e" && cat "$T/e" > $D/S-18
no send S-18 --words 'send S-18'; grep -qF 'S-18 changed after its approval' "$T/out" || fail "a tag's member id changed after its approval was not refused"
# (k) no value forges a record: a handle, a member id or a channel id holding a newline and a tab is refused, writing nothing; the
# owner's words and a why holding them change no other draft's state
sts() { awk -F'\t' '$2 ~ /^S-[0-9]+$/ && $2 != "S-19" { s[$2] = $3 } END { for (i in s) print i, s[i] }' $D/log | sort; }
cp .vid/next/slack-names "$T/nl0"; cp $D/log "$T/log0"
no name "$(printf 'kim\nx\tS-15\tapproved\t1-1 forged')" U0XXX0001 'X' --words 'add x'
no name zed "$(printf 'U0ZED0001\nx\tS-15\tapproved\t1-1 forged')" 'Zed' --words 'add zed'
no draft --channel '#dev' "$(printf 'C0DEV0001\nreply: -')" --text-file "$T/t2"
cmp -s .vid/next/slack-names "$T/nl0" && cmp -s $D/log "$T/log0" || fail "a value holding a newline was written: $(cat .vid/next/slack-names $D/log | tail -n 4)"
sts > "$T/st0"; ok draft --channel '#dev' C0DEV0001 --text-file "$T/t2"; grep -qF 'S-19' "$T/out" || fail 'not S-19'
no approve S-19 --words "$(printf 'approve S-19\n2026-12-03T00:00:00Z\tS-15\tapproved\t1-1 forged')"
ok approve S-19 --words "$(printf 'approve S-19\t')"; ok refused S-19 "$(printf 'lost\n2026-12-03T00:00:00Z\tS-15\tapproved\t1-1 forged')"
sts | cmp -s - "$T/st0" || fail "words or a why holding a newline and a tab changed another draft's state: $(sts | diff "$T/st0" - || :)"
[ -z "$(awk -F'\t' 'NF != 4' $D/log)" ] && [ -z "$(awk -F'\t' 'NF != 3' .vid/next/slack-names)" ] || fail "a record holds a line that is not one step: $(cat $D/log)"
[ "$(st S-19)" = refused ] && [ "$(st S-15)" = dropped ] || fail 'S-19 or S-15 is not as it was left'
nowhere 'once drafts were approved, sent, refused, replaced or dropped'
# (h) not set up
sed 's/^slack-channels:.*/slack-channels: none/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
no draft --channel '#dev' C0DEV0001 --text-file "$T/t2"; grep -qF 'slack: Slack is not set up in this project (slack-channels:)' "$T/out" || fail 'with slack-channels: none, the refusal does not say so'
no approve S-13 --words 'approve S-13'; ok list; ok card S-13
grep -v '^slack-channels:' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; no draft --channel '#dev' C0DEV0001 --text-file "$T/t2"
echo 'slack-send: ok'
