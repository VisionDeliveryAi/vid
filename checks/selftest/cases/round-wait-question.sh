#!/bin/sh
# Purpose: selftest case — `round.sh wait` wakes on a dev-side question, and its tick can be set. checks/round.sh on the toy and the fake
# gh: during a wait of one-second ticks, a `Question:` comment posted on an open ticket after the wait's first read makes the wait print
# `new` before its limit; the environment's tick wins over a `wait-tick:` setting. Then with `wait-tick: 1` in .vid/tw/settings and no
# tick in the environment, a new ask posted after the first read makes the wait print `new` before its limit; a setting longer than the
# wait's limit still waits, its tick cut to the wait's end, and wakes on a question. A `DM: left:` comment on an open ticket and a DevAgent's
# declaration on the registry issue wake it too, as a `DM: done "` does (F-006) and a `DM: taken "` does not; with none new, it runs out. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_WAIT_TICK VID_WAIT_MAX 2>/dev/null || true
T=$(mktemp -d); WP=''; trap '[ -z "$WP" ] || kill "$WP" 2>/dev/null || true; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-wait-question: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_hand 'candidate 1'; tw_ready || fail 'the steps were not made ready'
rd next; [ "$RC" = 0 ] || fail 'next failed'; N=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1); [ -n "$N" ] || fail 'no ticket went out'
rd step; [ "$RC" = 0 ] || fail 'the step failed'   # the round's seen record, so a wait waits
# bg <env…>: a wait in the background, returned from once its first read is done (the round's now record); the run has said
# the questions it was given, so none is named first (say-lines, PT-14)
bg() { rm -f .vid/round/now .vid/decide/queue/unsaid; env "$@" sh "$CHECKS/round.sh" wait > "$T/w" 2>&1 & WP=$!; i=0; while [ ! -f .vid/round/now ] && [ "$i" -lt 600 ]; do sleep 0.1; i=$((i + 1)); done; [ -f .vid/round/now ] || fail 'the wait made no read'; }
fin() { wait "$WP" || fail "the wait failed: $(cat "$T/w")"; WP=''; cat "$T/w" > "$T/out"; }
# a Question: comment on the open ticket wakes the wait
bg VID_WAIT_TICK=1 VID_WAIT_MAX=10; printf 'Question: which port does the service listen on?\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null
fin; grep -qx 'new' "$T/out" || fail "a Question: comment did not wake the wait: $(cat "$T/out")"
# the environment's tick wins over the setting: with `wait-tick: 600`, a one-second tick still wakes on a second question
rd step; echo 'wait-tick: 600' >> .vid/tw/settings
bg VID_WAIT_TICK=1 VID_WAIT_MAX=10; printf 'Question: and which host?\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null
fin; grep -qx 'new' "$T/out" || fail "the environment's tick did not win over the setting: $(cat "$T/out")"
# the setting: wait-tick: 1, no tick in the environment; a new ask after the first read wakes the wait before its limit
rd step; grep -v '^wait-tick:' .vid/tw/settings > "$T/st"; echo 'wait-tick: 1' >> "$T/st"; cat "$T/st" > .vid/tw/settings
W=$T/wk; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B "ticket-$N" origin/main 2>/dev/null; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin "ticket-$N"; H=$(git -C "$W" rev-parse HEAD)
P=$(gh pr create -R $R --head "ticket-$N" --base main --title t --body "$(printf 'ticket: #%s\n\nDecisions: none' "$N")" | sed 's/.*\///')
bg VID_WAIT_MAX=50; printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null
fin; grep -qx 'new' "$T/out" || fail "the wait-tick setting was not the wait's tick: $(cat "$T/out")"
# a setting longer than the wait's limit: the wait still waits, its one tick cut to its end, and a question in it wakes it
rd step; grep -v '^wait-tick:' .vid/tw/settings > "$T/st"; echo 'wait-tick: 600' >> "$T/st"; cat "$T/st" > .vid/tw/settings
bg VID_WAIT_MAX=10; printf 'Question: and which port for the admin?\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null
fin; grep -qx 'new' "$T/out" || fail "a tick longer than the wait ended it at its first read: $(cat "$T/out")"
# a wait that is to wake ends at the news, so its limit of 50 costs nothing; under 60, the tick with no setting, and room for a busy machine
# a ticket left, and a DevAgent's first declaration on the registry issue, each wake the wait: the dev side can do nothing until ViD acts on them
rd step; grep -v '^wait-tick:' .vid/tw/settings > "$T/st"; printf 'devagent: s | lanes: devagent | stage | engineer: eng-s\n' >> "$T/st"; cat "$T/st" > .vid/tw/settings
bg VID_WAIT_TICK=1 VID_WAIT_MAX=50; printf 'DM: left: no report, twice\nby: DM\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null
fin; grep -qx 'new' "$T/out" || fail "a ticket left did not wake the wait: $(cat "$T/out")"
# a message the DevAgent says it has done wakes it (AUTO-START, F-006), one it says it has taken does not
rd step; rd step; bg VID_WAIT_TICK=1 VID_WAIT_MAX=4; printf 'DM: taken "vid: tell 1 — do"\nby: DM\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null; fin; grep -qx 'timeout' "$T/out" || fail "a message taken woke the wait: $(cat "$T/out")"
bg VID_WAIT_TICK=1 VID_WAIT_MAX=50; printf 'DM: done "vid: tell 1 — do"\nby: DM\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null; fin; grep -qx 'new' "$T/out" || fail "a message done did not wake the wait: $(cat "$T/out")"
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'; rd step
bg VID_WAIT_TICK=1 VID_WAIT_MAX=4; fin; grep -qx 'timeout' "$T/out" || fail "nothing new, and the wait did not run out: $(cat "$T/out")"
bg VID_WAIT_TICK=1 VID_WAIT_MAX=50; printf 'vid: devagent s | engineer: eng-s\nby: DM\n' > "$T/c"; gh issue comment "$RN" -R $R --body-file "$T/c" > /dev/null
fin; grep -qx 'new' "$T/out" || fail "a declaration did not wake the wait: $(cat "$T/out")"
exit 0
