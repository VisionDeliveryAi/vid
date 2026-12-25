#!/bin/sh
# Purpose: selftest case — DevAgent's side of PD-5 (PT-22), on the fake gh: `dm.sh next` counts a message of ViD's as taken when either
# line ends in a carriage return, and names the ticket's work once for a message not taken. Skips where devagent/ is absent (a
# project's layout). Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "dm-carriage-return: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
gh_fake; g() { gh "$@" > /dev/null; }; CR=$(printf '\r'); BAD=0
W=$T/w; mkdir -p "$W/tickets"; printf 'repo: owner/code\nlabels-prefix: vid:\nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$W/dm-note.txt"
cm() { printf '%s\n' "$2" "by: x$CR" > "$T/b"; g issue comment "$1" -R owner/code --body-file "$T/b"; }
is() { RC=0; DM_WORK=$W sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next failed ($RC)"; [ "$(cat "$T/out")" = "$1" ] || { echo "$2: wanted $1, printed $(cat "$T/out")" >&2; BAD=1; }; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main HEAD:refs/heads/t-1; }
H=$(git -C "$T/s" rev-parse HEAD); g issue create -R owner/code --title t1 --body x --label vid:ticket; cm 1 'vid: claimed'
g pr create -R owner/code --head t-1 --base main --title x --body 'ticket: #1'; cm 2 "vid: decide $H"; is 'wait 1' 'no message'
cm 1 'vid: tell 4 — go'; is 'work 1' 'a message not taken'; cm 1 'DM: taken "vid: tell 4 — go"'; is 'wait 1' 'taken, no line end'
cm 1 "vid: tell 5 — go$CR"; is 'work 1' 'a message with a line end, not taken'; cm 1 'DM: taken "vid: tell 5 — go"'; is 'wait 1' 'the message has a line end'
cm 1 'vid: tell 6 — note'; cm 1 "DM: taken \"vid: tell 6 — note\"$CR"; is 'wait 1' 'the taking has a line end'
Q='Question: may the list be longer?'; cm 1 "$Q$CR"; cm 1 "RM: $Q$CR"; is 'work 1' 'an answer not taken'; cm 1 "DM: taken \"RM: $Q\""; is 'wait 1' 'the answer has a line end'
[ "$BAD" = 0 ] || fail 'a line end changes what is taken'
exit 0
