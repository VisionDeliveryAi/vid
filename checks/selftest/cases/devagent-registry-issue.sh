#!/bin/sh
# Purpose: selftest case — the registry issue (PARALLEL-DEVAGENTS §2.2, §2.6's routing record), checks/github.sh registry-sync run first
# by checks/round.sh step and next, on TW's toy and the fake gh. A registry and no code repository: nothing made; GitHub manual: nothing
# made; once it exists, one round makes one issue, its label and its body exactly, logged `registry <n>`, never published, so neither the
# stray stop nor the open count reads it and the round publishes as before; a second round with no change edits nothing; a changed
# registry rewrites the body; a dropped name stays as `retiring` until its own `vid: retired <token>` comment, then is dropped; the
# stage holder's declaration records routing once and puts `bare-marks:` in the body. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-registry-issue: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
printf 'devagent: Sys-A | lanes: devagent | stage | engineer: eng-a\n' >> .vid/tw/settings
body() { cat "$T/gh/issues/$RN/body"; }
edits() { grep -c "^gh issue edit $RN " "$T/gh/log" || true; }
# no code repository yet: nothing is made
: > "$T/gh/no-code"; : > "$T/gh/writes"; sh "$GS" registry-sync > "$T/out" 2>&1 || fail 'registry-sync failed with no code repository'
! grep -q 'issue create' "$T/gh/writes" && ! grep -q '^registry ' .vid/tw/log || fail 'a registry issue was made with no code repository'; rm -f "$T/gh/no-code"
# GitHub manual: nothing is made
cp .vid/plan/setup "$T/setup"; printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T09:01:00Z\n' >> .vid/plan/setup
sh "$GS" registry-sync > "$T/out" 2>&1 || fail 'registry-sync failed in GitHub manual'; ! grep -q 'issue create' "$T/gh/writes" && ! grep -q '^registry ' .vid/tw/log || fail 'a registry issue was made in GitHub manual'; cp "$T/setup" .vid/plan/setup
# one round makes it: its label, its body, its log line; the skeleton is published as before
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; ok '^published '; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry line in the log'
[ "$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log | grep -c .)" = 1 ] || fail 'the registry is logged twice'
! grep -q "^published $RN " .vid/tw/log || fail 'the registry issue is logged published'
grep -qx registry "$T/gh/issues/$RN/labels" || fail "the registry issue carries no registry label: $(cat "$T/gh/issues/$RN/labels" 2>/dev/null)"
[ "$(cat "$T/gh/issues/$RN/title")" = 'ViD: the DevAgent registry' ] || fail "its title is $(cat "$T/gh/issues/$RN/title")"
printf 'vid: registry\nlabels-prefix:\ndevagent-form: 2\ndevagent: Sys-A | token: sys-a | engineer: eng-a | stage | time-limit: 604800 | agent-time-limit: 10800 | agent-turn-limit: 500\n' > "$T/want"
body > "$T/got"; cmp -s "$T/want" "$T/got" || { diff "$T/want" "$T/got" >&2 || :; fail 'the registry body is not as the spec writes it'; }
N=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1); [ "$N" != "$RN" ] || fail 'the skeleton has the registry issue number'
# the round with it open: no stray stop, not an open ticket; no change, no edit
rd step; no '^stop stray'; ok '^progress: accepted=[0-9]* open=1 '; [ "$(edits)" = 0 ] || fail 'the body was edited with nothing changed'
rd step; [ "$(edits)" = 0 ] || fail 'a second round edited the body'; [ "$(grep -c 'issue create' "$T/gh/writes")" = 2 ] || fail "not one registry issue and one ticket made: $(grep 'issue create' "$T/gh/writes" | paste -sd ';' -)"
# a changed registry rewrites the body
sed 's/engineer: eng-a/engineer: eng-z | model: claude-opus-5-5/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; rd step; [ "$(edits)" = 1 ] || fail 'a changed registry did not rewrite the body once'
grep -qx 'devagent: Sys-A | token: sys-a | engineer: eng-z | stage | time-limit: 604800 | agent-time-limit: 10800 | agent-turn-limit: 500 | model: claude-opus-5-5' "$T/gh/issues/$RN/body" || fail "the rewritten body: $(body)"
# a second name, then dropped: retiring until its own vid: retired, then dropped from the body
printf 'devagent: sys b | lanes: - | engineer: eng-b\n' >> .vid/tw/settings; rd step; grep -q '^devagent: sys b | token: sys-b | engineer: eng-b | time-limit: 604800 ' "$T/gh/issues/$RN/body" || fail "sys b is not in the body: $(body)"
grep -v '^devagent: sys b' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; printf 'sys b\tsys-b\n' >> .vid/tw/devagents-dropped; rd step
grep -q '^devagent: sys b | token: sys-b | engineer: eng-b | retiring | time-limit: 604800 ' "$T/gh/issues/$RN/body" || fail "the dropped name is not retiring in the body: $(body)"
rm .vid/tw/registry-body; rd step; grep -q '^devagent: sys b | token: sys-b | engineer: - | retiring | time-limit: 604800 ' "$T/gh/issues/$RN/body" || fail "a retiring line written afresh: $(body)"
rd step; grep -q '| retiring |' "$T/gh/issues/$RN/body" || fail 'the retiring line left the body before its sign-off'
printf 'vid: retired sys-b\nby: DM\n' > "$T/c"; gh issue comment "$RN" -R $R --body-file "$T/c" > /dev/null; rd step; ! grep -q 'sys-b' "$T/gh/issues/$RN/body" || fail "the retired name stayed in the body: $(body)"
# the stage holder declares: routing recorded once, bare-marks: in the body
! grep -q '^bare-marks:' "$T/gh/issues/$RN/body" || fail 'bare-marks: before routing began'
printf 'vid: devagent sys-a | engineer: eng-z\nby: DM\n' > "$T/c"; gh issue comment "$RN" -R $R --body-file "$T/c" > /dev/null; rd step
grep -q "^routing stage=sys-a before=$N at=" .vid/tw/log || fail "no routing line before #$N: $(grep '^routing' .vid/tw/log)"
sed -n 4p "$T/gh/issues/$RN/body" | grep -qx "bare-marks: sys-a before #$N" || fail "the body's bare-marks line: $(body)"
rd step; rd next; [ "$(grep -c '^routing ' .vid/tw/log)" = 1 ] || fail 'routing recorded more than once'; [ "$(grep -c 'issue create' "$T/gh/writes")" -ge 2 ] && [ "$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log | grep -c .)" = 1 ] || fail 'a second registry issue'
exit 0
