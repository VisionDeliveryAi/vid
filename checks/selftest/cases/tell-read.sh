#!/bin/sh
# Purpose: selftest case — what came of ViD's messages, read from the round's own read (checks/tell.sh read, round.sh step; the DevAgent
# communication design §3.3, §3.4), on the ticket writer's toy in GitHub auto and the fake gh. `taken`, `done` and `asked` are written once each
# from the comments' first lines, in the comments' own form; a reply to another message's number is none of it; a `Question:` naming a message is
# its `asked`; an issue gone from a whole read is `ended`, and from a read in part it is not. tell.sh read makes no call of GitHub at all, and a
# step over it makes the calls it made before any message. A `DM: taken "vid: tell …` line is no note; a `DM: done "` is one, said once
# (AUTO-START, F-006), so that a wait ends at it; a
# step with nothing new prints nothing of messages. With no message sent and no blocked issue, the step keeps no record of messages. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-read: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tell.sh"
te_toy "$T/toy"; A=$(mk 'a staging okay' deploy); rd step; rd step; g0=$(gl); rd step; n0=$(($(gl) - g0)); [ ! -d .vid/tell ] || fail 'a project with no message keeps a record of messages'
ev() { grep -q "^$1 at=20[0-9-]*T[0-9:]*Z\$" "$LG" || { cp "$LG" "$T/out"; fail "no line: $1"; }; }
for x in "$A go" "$A do" '1 note' "$A do"; do words 'One thing to say.'; tl_ok post ${x% *} ${x#* } --file "$T/w"; done
say "$A" 'DM: taken "vid: tell 1 — go"'; say "$A" 'DM: taken "vid: tell 2 — do"'; say "$A" 'DM: taken "vid: tell 12 — do"'; say "$A" 'Question: vid: tell 4 — which of the two sites is meant?'
rd step; ev 'taken 1'; ev 'taken 2'; ev "asked 4 #$A"; ! grep -qE '^(taken|done) [34] |^done 2 ' "$LG" || { cp "$LG" "$T/out"; fail 'a message not answered is taken or done'; }
! grep -q '^note ' "$T/out" || fail 'a message taken is a note for the owner'; ! grep -q '^tell-' "$T/out" || fail 'a step said something of messages with nothing to say'
say "$A" 'DM: done "vid: tell 2 — do"'; say 1 'DM: taken "vid: tell 3 — note"'; rd step; ev 'done 2'; ev 'taken 3'; grep -q "^note #$A .*DM: done \"vid: tell 2" "$T/out" || fail 'a message done is not said'; [ "$(grep -c '^note ' "$T/out")" = 1 ] || fail 'more than the message done is a note'; rd step; ! grep -q '^note ' "$T/out" || fail 'a message done is said twice'
# each once, and nothing fetched: no call by the read itself, none more by the step
c0=$(grep -c . "$LG"); rd read; g0=$(gl); tl_ok read; [ "$(gl)" = "$g0" ] || { tail -n 3 "$G/log" > "$T/out"; fail 'tell.sh read called GitHub'; }; [ ! -s "$T/out" ] || fail 'tell.sh read said something with nothing new'
rd step; rd step; g0=$(gl); rd step; [ "$(($(gl) - g0))" = "$n0" ] || fail "a step made $(($(gl) - g0)) calls of GitHub, $n0 before any message"; [ "$(grep -c . "$LG")" = "$c0" ] || { cp "$LG" "$T/out"; fail 'an event was written twice'; }
# an issue closed before its message was taken: ended, by a whole read alone
B=$(mk 'another okay' deploy); words 'Deploy again.'; tl_ok post "$B" do --file "$T/w"; K=$(sed -n 's/^told \([0-9]*\) .*/\1/p' "$LG" | tail -n 1); rd step; echo CLOSED > "$G/issues/$B/state"
rd read; { cat .vid/round/read; printf 'unread\tround\t-\ta part failed\n'; } > "$T/r"; cp "$T/r" .vid/round/read; tl_ok read; ! grep -q "^ended $K " "$LG" || fail 'a read in part ended a message'
rd step; ev "ended $K"; ! grep -q "^ended [1-4] " "$LG" || { cp "$LG" "$T/out"; fail 'a message on an open issue ended'; }
echo 'tell-read: ok'
