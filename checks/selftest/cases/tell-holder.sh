#!/bin/sh
# Purpose: selftest case — who a message is said to wait for, once an issue changed hands (checks/tell.sh post and read, lib.sh HOLDF), on the
# messages' toy with DevAgents a, b and s. On an issue a claimed and released and b claimed, a post names b, with no holder label on it and with
# a's still there, as it is until the next label pass; one a claimed names a until the read that shows its release and b's claim; a release
# with no claim after it names the label's holder. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
fail() { echo "tell-holder: $*" >&2; cat "$T/out" .vid/tell/who >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/task.sh"
te_toy "$T/toy"; tk_names; words 'A word.'
who() { grep -qx "$1$TB$2" .vid/tell/who || fail "$3"; }
A=$(mk 'a staging okay' deploy); for x in 'claimed a' 'released a' 'claimed b'; do say "$A" "vid: $x"; done; rd read; gh issue edit "$A" -R "$R" --remove-label dev-a --remove-label dev-b --remove-label dev-s > /dev/null 2>&1 || :
tl_ok post "$A" note --file "$T/w"; who 1 b 'the post names the DevAgent that released it'
gh issue edit "$A" -R "$R" --add-label dev-a > /dev/null; tl_ok post "$A" note --file "$T/w"; who 2 b 'the post goes by the label of the one that released it'; rd read; tl_ok read; who 1 b 'the read changed it'; who 2 b 'the read goes by the label of the one that released it'
B=$(mk 'another okay' deploy); say "$B" 'vid: claimed a'; rd read; tl_ok post "$B" note --file "$T/w"; who 3 a 'the post does not name who claimed it'
say "$B" 'vid: released a'; say "$B" 'vid: claimed b'; rd read; tl_ok read; who 3 b 'the read still names the DevAgent that released it'
C=$(mk 'a third' deploy); say "$C" 'vid: claimed a'; say "$C" 'vid: released a'; gh issue edit "$C" -R "$R" --add-label dev-s > /dev/null; rd read; tl_ok post "$C" note --file "$T/w"; who 4 s 'released and not taken again, it is not its label'"'"'s'
echo 'tell-holder: ok'
