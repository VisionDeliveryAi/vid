#!/bin/sh
# Purpose: selftest case — DevAgent's look for a new version of ViD (SELF-UPDATE-SPEC R7), devagent/dev-manager/dm.sh on the fake gh and the stand-ins of
# fixtures/update.sh. In a conversation, `next` looks at a pass's start and says it before its own lines; the quiet wait answers at once when the look
# says something, with next's lines after it, and waits its time when it says nothing; a repository that cannot be read then neither loses nor delays the line. With agents: command
# `next` looks for nothing. `up` looks, and is handed once, with its own words, to the newer folder the list shows whole, and to none when an install stayed behind.
# A time limit above 14 days is said. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh, checks/update.sh — the scripts it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/update.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "update-devagent: $*" >&2; cat "$T/out" "$T/err" "$T/calls" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; W=$T/work; mkdir -p "$W/tickets"
note() { printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: %s\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: %s\n' "$W" "$2" "$1" > "$3"; }
new() { up_new; up_in user 16.0; cp -R "$CHECKS/../devagent" "$UC/$(up_v 16.0)/devagent"; DM=$UC/$(up_v 16.0)/devagent/dev-manager/dm.sh; up_tags 16.0 17.0; up_offer 17.0; mkdir -p "$T/offer/devagent/dev-manager"
  printf '#!/bin/sh\necho "handed ${DM_HANDED:-} to $0: $*"\n' > "$T/offer/devagent/dev-manager/dm.sh"; mkdir -p "$UU"; printf 'on\tx\tyes\n' > "$UU/answer"; up_at 2026-12-25T12:00; }
NEW="update: $(up_v 17.0) is installed; this conversation goes on with $(up_v 16.0)."
dm() { RC=0; s=$(date +%s); (cd "$W" && DM_WORK=$W sh "$DM" "$@") > "$T/out" 2> "$T/err" || RC=$?; SEC=$(($(date +%s) - s)); }
DM_TICK=1; export DM_TICK
# a pass's start
note conversation 3600 "$W/dm-note.txt"; new; dm next; [ "$RC" = 0 ] && [ "$(wc -l < "$T/out" | tr -d ' ')" = 2 ] && case $(sed -n 1p "$T/out") in "$NEW"*) ;; *) false ;; esac && [ "$(sed -n 2p "$T/out")" = none ] || fail "next at a pass's start ($RC)"
dm next; [ "$(cat "$T/out")" = none ] || fail 'next, looked already today'
# the wait: at once with what the look says, its time when it says nothing
DM_SELFTEST_NEXT=60; export DM_SELFTEST_NEXT; new; dm next --wait; [ "$RC" = 0 ] && grep -qF "$NEW" "$T/out" && [ "$(tail -n 1 "$T/out")" = none ] && [ "$SEC" -le 40 ] || fail "the wait did not answer at once ($RC, $SEC s)"
DM_SELFTEST_NEXT=5; dm next --wait; [ "$(cat "$T/out")" = none ] && [ "$SEC" -ge 5 ] || fail "the wait with nothing said ($SEC s)"
# the repository unread at that moment: the line still comes
new; mv "$T/bin/gh" "$T/bin/gh.away"; printf '#!/bin/sh\nexit 1\n' > "$T/bin/gh"; chmod +x "$T/bin/gh"; DM_SELFTEST_NEXT=60; dm next --wait; [ "$RC" = 1 ] && [ "$SEC" -le 40 ] && grep -qF "$NEW" "$T/out" || fail "an unread repository lost or held back the line ($RC, $SEC s)"; mv "$T/bin/gh.away" "$T/bin/gh"; unset DM_SELFTEST_NEXT
# agents: command: next looks for nothing
note command 3600 "$W/dm-note.txt"; new; dm next; [ "$(cat "$T/out")" = none ] && [ ! -s "$T/calls" ] || fail 'next with agents: command looked'
# up: handed once, its words as given, to a newer whole install alone
note command 3600 "$T/n o"; new; dm up "$T/n o"; [ "$RC" = 0 ] && grep -qF "$NEW" "$T/out" && [ "$(tail -n 1 "$T/out")" = "handed 1 to $UC/$(up_v 17.0)/devagent/dev-manager/dm.sh: up $T/n o" ] || fail "up was not handed over ($RC)"
dm up "$T/n o"; grep -q '^handed 1 ' "$T/out" || fail 'up again, looked already today, was not handed to the installed version'
( DM_HANDED=1; export DM_HANDED; cd "$W" && sh "$DM" up "$T/none" ) > "$T/out" 2>&1 && fail 'up on no note was taken'; ! grep -q '^handed' "$T/out" || fail 'up was handed over twice'
new; echo user > "$T/stay"; ( cd "$W" && sh "$DM" up "$T/none" ) > "$T/out" 2>&1 && fail 'up on no note was taken'; grep -q 'could not be installed' "$T/out" && ! grep -q '^handed' "$T/out" || fail 'up was handed over with an install left behind'
grep -qF '[ "${u_t:-0}" -le 1209600 ] || echo "note: time-limit: is above 14 days' "$DM" || fail 'up says nothing of a limit above 14 days'
echo 'update-devagent: ok'
