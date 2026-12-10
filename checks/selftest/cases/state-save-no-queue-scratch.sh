#!/bin/sh
# Purpose: selftest case — the saved records carry none of the files the owner's list rebuilds at each call. On TW's toy, an own
# question asked, a working file an earlier version left in .vid/decide/queue (plr0), then queue.sh status, cost and sync, then
# github.sh state-save: no queue.sh call leaves a scratch folder under
# .vid/decide, and the records restored in an empty folder hold .vid/decide/queue/ids, answers, questions and own as they were, and none
# of the files queue.sh rebuilds at each call (plr0, plr, hd, ds, rst, tix, steps, open, tixs, ord, dl, eo, evd, tw, ct, cpa, aa, cost,
# rg). Env: CHECKS.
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
sh "$GS" state-save > "$T/out" 2>&1 || fail 'state-save failed'
mkdir "$T/new"; cd "$T/new"; sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail 'state-restore failed'
for f in ids answers questions own; do cmp -s "$T/keep/$f" "$Q/$f" || fail "decide/queue/$f did not come back as it was saved"; done
x=''; for f in plr0 plr hd ds rst tix steps open tixs ord dl eo evd tw ct cpa aa cost rg; do [ ! -e "$Q/$f" ] || x="$x $f"; done
[ -z "$x" ] || fail "the saved records carry the list's scratch files:$x"
exit 0
