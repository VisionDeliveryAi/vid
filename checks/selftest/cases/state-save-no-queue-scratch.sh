#!/bin/sh
# Purpose: selftest case — the saved records carry none of the files the owner's list rebuilds at each call. On TW's toy, an own
# question asked, a working file an earlier version left in .vid/decide/queue (plr0), then queue.sh status, cost and sync, then
# github.sh state-save: no queue.sh call leaves a scratch folder under
# .vid/decide, and the records restored in an empty folder hold .vid/decide/queue/ids, answers, questions and own as they were, and none
# of the files queue.sh rebuilds at each call (plr0, plr, hd, ds, rst, tix, steps, open, tixs, ord, dl, eo, evd, tw, ct, cpa, aa, cost,
# rg). Nor do they carry the first line of a message a Slack draft of an earlier version answers: `first: -` in its head there, its own text whole,
# the draft on this machine as it was. Env: CHECKS.
# selftest-reads: its fixture alone — the toy, the fake gh and the records it saves
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "state-save-no-queue-scratch: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; Q=.vid/decide/queue
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round; sh "$GS" round-read > .vid/round/read 2> "$T/out" || fail 'round-read failed'
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "queue.sh $* exited $RC"; }
qs ask own 'Which colour is the footer?'; : > "$Q/plr0"; qs status; qs cost; qs sync
! ls -d .vid/decide/tmp.* > /dev/null 2>&1 || fail "a queue.sh call left its scratch folder: $(ls -d .vid/decide/tmp.*)"
mkdir "$T/keep"; for f in ids answers questions own; do [ -f "$Q/$f" ] || fail "no $f before the save"; cp "$Q/$f" "$T/keep/$f"; done; grep -q . "$Q/ids" || fail 'the Q line has no id'
SD=.vid/next/slack-send; mkdir -p "$SD"; printf 'kind: message\nauthor: Ana\nat: 10:02\nfirst: said-by-Ana\nfrom: -\ntext:\nfirst: x\ntext:\nfirst: y\n' > "$SD/S-1"; printf 'text\nfirst: z\n' > "$SD/S-1.send"; printf 'kind: message\nfirst: -\ntext:\nfirst: w\n' > "$SD/S-2"; cp -R "$SD" "$T/sd"
sh "$GS" state-save > "$T/out" 2>&1 || fail 'state-save failed'; diff -r "$T/sd" "$SD" > "$T/out" 2>&1 || fail 'the save changed a draft on this machine'
mkdir "$T/new"; cd "$T/new"; sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail 'state-restore failed'
for f in ids answers questions own; do cmp -s "$T/keep/$f" "$Q/$f" || fail "decide/queue/$f did not come back as it was saved"; done
sed 's/^first: said-by-Ana$/first: -/' "$T/sd/S-1" > "$T/sd1"; cat "$T/sd1" > "$T/sd/S-1"; diff -r "$T/sd" "$SD" > "$T/out" 2>&1 || fail "a draft came back with the words of the message it answers, or not whole"
x=''; for f in plr0 plr hd ds rst tix steps open tixs ord dl eo evd tw ct cpa aa cost rg; do [ ! -e "$Q/$f" ] || x="$x $f"; done
[ -z "$x" ] || fail "the saved records carry the list's scratch files:$x"
exit 0
