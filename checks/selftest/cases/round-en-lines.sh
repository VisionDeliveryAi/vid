#!/bin/sh
# Purpose: selftest case — ViD reads an engineer's `EN:` lines as the engineer's (ENGINEERS-WATCH DR-5). On the ticket writer's toy and
# the fake gh, a published ticket and the dev side quiet past quiet-hours: an `EN: decision` comment on the ticket is no note and no sign,
# so devagent-quiet still rises; the dev manager's `DM: taken`, `DM: not taken` and `DM: decision from` replies are no notes, and a
# `DM: taken` reply stays the dev side's sign; a `fact:` line is no note, and wakes a waiting run. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-en-lines: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; [ "$RC" = 0 ] || fail "next failed: $RC"; grep -q '^published 1$' "$T/out" || fail 'the ticket was not published'
rd step; [ "$RC" = 0 ] || fail "the step failed: $RC"
OLD=2020-01-01T00:00:00Z; back() { awk -F'\t' -v OFS='\t' -v u="$OLD" 'NR == 1 { $1 = u } { print }' .vid/round/dev > "$T/dv"; cat "$T/dv" > .vid/round/dev; }
cm() { printf '%s\n' "$@" > "$T/c"; gh issue comment 1 -R $R --body-file "$T/c" > /dev/null; }
# an engineer's decision: no note, and no sign, so the quiet alarm rises
cm 'EN: decision eng-2026-11-28T06:12:41Z' 'the retries stay at three | why: the provider limits us' 'by: eng'
back; rd step; [ "$RC" = 0 ] || fail "the step failed: $RC"
! grep -q '^note #1 ' "$T/out" || fail "an EN: decision is read as the dev side's note"
grep -q '^flag devagent-quiet #1: no sign since' "$T/out" || fail "an EN: decision hid the quiet dev side (it counts as a sign)"
# the dev manager's replies: no notes; its DM: taken is its sign
cm 'DM: taken "EN: decision eng-2026-11-28T06:12:41Z"'; cm 'DM: not taken "EN: decision other-2026-11-28T06:13:00Z"' 'other is not this DevAgent'"'"'s engineer'
cm 'DM: decision from eng, given in the conversation' 'the page size is fifty | why: one screen' 'by: eng'
rd step; [ "$RC" = 0 ] || fail "the step failed: $RC"
! grep -qE '^note #1 [0-9]+ DM: (taken|not taken|decision from) ' "$T/out" || fail "a DM: reply to a decision is read as a note"
grep -q 'flag-cleared word=devagent-quiet on=#1' .vid/metrics-events || fail "the dev manager's DM: taken is no sign of the dev side"
# an ordinary note is still a note
cm 'DM: the build waits on the mail stand-in'; rd step; grep -q '^note #1 [0-9]* DM: the build waits on the mail stand-in$' "$T/out" || fail 'an ordinary DM: note is no longer read'
# a fact (the testing strategy, part O): no note, and in what a wait compares, so that it wakes for it
cm 'fact: the feed answers at most 60 times a minute | touches: ROW-001'; rd step; ! grep -q '^note #1 [0-9]* fact:' "$T/out" && grep -q '^fact #1 [0-9]* fact: the feed answers' .vid/round/seen || fail 'a fact wakes no wait'
exit 0
