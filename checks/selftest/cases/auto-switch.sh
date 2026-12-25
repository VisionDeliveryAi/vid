#!/bin/sh
# Purpose: selftest case — automated mode's switch and its list (checks/queue.sh control auto). GitHub auto, fixtures/auto-scene.sh. `control auto on
# "<words>"` writes `answers: auto <UTC>` in RUN-STATE, a control:auto line with the owner's words and an event, and says what it decides,
# what stays the owner's and what waits; it is refused with no words, with a --by, a second time, and in GitHub manual in one line, nothing
# recorded; a sync, a pause and a continue leave it on, and none of them turns it on. The status says it while it is on. `list` and `off` say the
# answers given in the owner's place since it was switched on, numbered, with their keys and what rests on what, none of the owner's own or of
# an earlier time, and what is left. off takes the line out; a second off is refused. The scripts that read RUN-STATE keep the line. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "auto-switch: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/auto-scene.sh"; au_scene "$T/toy"; RS=.vid/RUN-STATE.md
line() { grep -c '^answers: auto 20[0-9-]*T[0-9:]*Z$' "$RS" || :; }
stays() { [ "$(line)" = 0 ] && ! grep -q "${TB}control:auto${TB}" "$QD/answers" || fail "switched on: $1"; }
# the owner's words, and theirs alone
qs control auto on; [ "$RC" != 0 ] || fail 'on with no words'; ok "the owner's words"; stays 'no words'
qs control auto on '  '; [ "$RC" != 0 ] || fail 'on with empty words'; stays 'empty words'
qs control auto on --by RM 'go on'; [ "$RC" != 0 ] || fail 'on by RM'; ok "the owner's alone"; stays 'by RM'
qs control auto on 'go on' --by delegate; [ "$RC" != 0 ] || fail 'on by a delegate'; stays 'by a delegate'
qs control auto off 'stop'; [ "$RC" != 0 ] || fail 'off while it is off'; ok 'off already'
qs control auto list; [ "$RC" = 0 ] || fail 'the list was refused'; ok 'Automated mode is off.'
qs control continue 'go on'; stays 'a continue'; cp .vid/plan/setup "$T/setup"
printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; qs control auto on 'Decide for me'; [ "$RC" != 0 ] || fail 'on in GitHub manual'; ok "GitHub auto's alone"; [ "$(grep -c . "$T/out")" = 1 ] || fail 'the refusal in GitHub manual is not one line'; stays 'GitHub manual'; cat "$T/setup" > .vid/plan/setup
# on
printf '2026-11-01T00:00:00Z\town:9\t-\tan earlier answer\tdelegate\tanswered\n' >> "$QD/answers"
qs control auto on 'Decide for me until I am back'; [ "$RC" = 0 ] || fail 'on was refused'; [ "$(line)" = 1 ] || fail 'no answers: line in RUN-STATE'
ok 'Automated mode is on.'; ok 'going live, taking a site down, publishing, money and accounts, new repositories, deleting data, running two stages at once'; ok 'Waiting now: 6 questions'; ok 'Say "automated mode off" at any time.'; [ "$(ans control:auto)" = 'on owner' ] || fail 'the switch is not on record'
grep -q "${TB}Decide for me until I am back${TB}owner" "$QD/answers" || fail "the owner's words are not on record"; grep -q '^auto-answers state=on by=owner' .vid/metrics-events || fail 'no event'
qs control auto on 'again'; [ "$RC" != 0 ] || fail 'on twice'; ok 'on already'
qs sync; qs control pause 'a break'; qs control continue 'back'; [ "$(line)" = 1 ] || fail 'a sync, a pause or a continue took the mode off'
qs answer own:1 --by delegate 'Monday, by REQ-001'; [ "$RC" = 0 ] || fail 'an answer in the owner'"'"'s place was refused while the mode is on'
qs answer "$(qof findings:7)" --by delegate 2 known 'the feature works, only the test is thin; rests on own:1'; [ "$RC" = 0 ] || fail 'a finding ruled in the owner'"'"'s place was refused'
qs answer own:2 'Yes, both languages'; [ "$RC" = 0 ] || fail 'the owner'"'"'s own answer was refused'
VID_STATUS_KEEP=1 qs status; grep -q '^automated mode: on since 20[0-9TZ:-]*, 2 answers given for you$' "$T/out" || fail 'the status does not say the mode'
# the list, then off
qs control auto list; [ "$RC" = 0 ] || fail 'the list was refused'; ok 'Automated mode is on.'; cp "$T/out" "$T/l1"; [ "$(line)" = 1 ] || fail 'the list took the mode off'
qs control auto off 'I am back'; [ "$RC" = 0 ] || fail 'off was refused'; [ "$(line)" = 0 ] || fail 'the line is still in RUN-STATE'
ok 'Automated mode is off. It was on for '; for f in "$T/out" "$T/l1"; do cp "$f" "$T/out2"; mv "$T/out2" "$T/out"; ok 'Decided for you: 2'; grep -q '^1\. Monday, by REQ-001 .*\[own:1\].*Rests on this: number 2\.$' "$T/out" || fail 'number 1 is not said, or not what rests on it'; grep -q '^2\. the feature works, only the test is thin.* — a known limit .*\[finding:7:2\]$' "$T/out" || fail 'number 2 is not said'; no 'an earlier answer'; no 'both languages'; ok 'To take one back, say "not number '; ok 'Left for you: '; grep -q "^- Q[0-9]*: held ROW-002" "$T/out" || fail 'what is left is not said'; done
[ "$(ans control:auto)" = 'off owner' ] && grep -q '^auto-answers state=off by=owner' .vid/metrics-events || fail 'off is not on record'
VID_STATUS_KEEP=1 qs status; no 'automated mode:'; qs control auto off 'again'; [ "$RC" != 0 ] || fail 'off twice'
# a new time starts a new list
au_on; qs control auto list; ok 'Decided for you: nothing'
echo 'auto-switch: ok'
