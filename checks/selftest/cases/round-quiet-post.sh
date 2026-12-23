#!/bin/sh
# Purpose: selftest case — ViD's quiet flag reaches the dev side (FP-P4 §6 step 1), checks/round.sh on the ticket writer's toy and the fake
# gh. A ticket owed with no sign of the dev side past quiet-hours: the step that raises devagent-quiet posts one comment on it, `vid: quiet`,
# then `no sign from the dev side since <UTC>`; the next step, the flag standing, posts none; a sign clears the flag, and a raise after it
# posts again. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-quiet-post: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }; ok() { grep -q "$1" "$T/out" || fail "no line: $1"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; ok '^published 1$'; rd step
OLD=2020-01-01T00:00:00Z; back() { awk -F'\t' -v OFS='\t' -v u="$OLD" 'NR == 1 { $1 = u } { print }' .vid/round/dev > "$T/dv"; cat "$T/dv" > .vid/round/dev; }
qs() { grep -lx 'vid: quiet' "$T/gh/issues/1/comments"/* 2>/dev/null | grep -c . || true; }
[ "$(qs)" = 0 ] || fail 'a vid: quiet comment before any flag'
# raised: one comment, its two lines
back; rd step; ok '^flag devagent-quiet #1: '; [ "$(qs)" = 1 ] || fail "the raise posted $(qs) vid: quiet comments on #1, not 1"
f=$(grep -lx 'vid: quiet' "$T/gh/issues/1/comments"/*); [ "$(sed -n 2p "$f")" = "no sign from the dev side since $OLD" ] || fail "its second line: $(sed -n 2p "$f")"
# standing: none more
rd step; grep -qx 'devagent-quiet #1' .vid/decide/flags || fail 'the flag does not stand'; [ "$(qs)" = 1 ] || fail 'posted again while the flag stands'
# a sign clears it; raised again, posted again
printf 'vid: claimed\nby: DM\n' > "$T/c"; gh issue comment 1 -R $R --body-file "$T/c" > /dev/null; rd step; ! grep -q '^devagent-quiet ' .vid/decide/flags || fail 'a claim did not clear it'
back; rd step; ok '^flag devagent-quiet #1: '; [ "$(qs)" = 2 ] || fail "a second raise left $(qs) vid: quiet comments, not 2"
ct_posts auto   # each message left on GitHub has its form in the contract
exit 0
