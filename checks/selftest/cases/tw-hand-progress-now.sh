#!/bin/sh
# Purpose: selftest case — a hand-called post shows the words it was handed for its whole post (FP-P1 F-36, tw-hand's part; its case
# tw-hand-progress-now). On TW's toy (fixtures/tw-toy.sh), the skeleton's round done, S02 and S03 admitted, the records saved, and
# the face's wait naming its parts as a call names them ('Reading GitHub', 'Working out what changed'): tw-hand write step S02, with
# VID_PROG_NOW set as replan.sh's apply sets it, holds the wait's `now` line naming those words while its issue is made (a gh that
# copies .vid/face/wait at its issue create), after its inner read has dropped the line; tw-hand write step S03 with no VID_PROG_NOW
# writes no `now` line. Convicts: the handed words missing from the wait while the post is in progress, or a `now` line written
# with none handed. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_PROG_NOW 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "tw-hand-progress-now: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; TB=$(printf '\t')
tw_skel || fail 'the skeleton round failed'; tw_start S02 && tw_start S03 || fail 'S02 or S03 was refused'
sh "$GS" state-save > "$T/out" 2>&1 || fail 'the save failed'
# a gh that copies the face's wait each time an issue is made
mkdir -p "$T/shim"; printf '#!/bin/sh\nif [ "$1 $2" = "issue create" ]; then cp "%s/toy/.vid/face/wait" "%s/wait.$(ls "%s" | grep -c "^wait\\.")" 2>/dev/null || : > "%s/wait.none"; fi\nexec "%s/bin/gh" "$@"\n' "$T" "$T/shim" "$T/shim" "$T/shim" "$T" > "$T/shim/gh"; chmod +x "$T/shim/gh"
parts() { sh "$CHECKS/face.sh" wait parts 'Reading GitHub' 'Working out what changed' > /dev/null 2>&1 && sh "$CHECKS/face.sh" wait on 'Working out what changed' > /dev/null 2>&1 || fail "the wait's parts could not be named"; }
parts; VID_PROG_NOW='Ticket 1 of 2: S02, publishing' PATH="$T/shim:$PATH" sh "$GS" tw-hand write step S02 > "$T/out" 2>&1 || fail 'the hand-call for S02 failed'
[ -f "$T/shim/wait.0" ] || fail 'no issue was made, or the wait was not there while it was'
grep -qx "now${TB}Ticket 1 of 2: S02, publishing" "$T/shim/wait.0" || { cp "$T/shim/wait.0" "$T/out"; fail 'the wait does not hold the handed words while the post is in progress'; }
parts; PATH="$T/shim:$PATH" sh "$GS" tw-hand write step S03 > "$T/out" 2>&1 || fail 'the hand-call for S03 failed'
[ -f "$T/shim/wait.1" ] || fail "S03's issue was not made, or the wait was not there while it was"
! grep -q "^now${TB}" "$T/shim/wait.1" || { cp "$T/shim/wait.1" "$T/out"; fail 'a now line was written with no words handed'; }
exit 0
