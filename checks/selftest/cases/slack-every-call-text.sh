#!/bin/sh
# Purpose: selftest case — Slack read at every call, not only by /vid next. vid-connect's Slack step, which every call runs, says first
# how long ago Slack was last read, from the newest `slack-read` event; it reads each named channel since its mark and the messages
# there that mention the owner, by vid-read's steps, and writes the `slack-read channels=<k> messages=<m>` event with checks/event.sh;
# it no longer reads a channel's newest message alone. vid-read keeps its steps, says the connect runs them, and makes a mention of
# the owner a line for the owner. vid-run's update row runs the same Slack read. Slack still never stops a call. Env: CHECKS.
# selftest-reads: the files skills/vid-connect/SKILL.md, skills/vid-read/SKILL.md, skills/vid-run/SKILL.md — the skill texts it reads by name
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-connect" ] || { echo 'slack-every-call-text: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "slack-every-call-text: $*" >&2; exit 1; }
C=$S/vid-connect/SKILL.md; R=$S/vid-read/SKILL.md; U=$S/vid-run/SKILL.md
# vid-connect's Slack step, its numbered item whole
CS=$(awk '/^2\. \*\*Slack\.\*\*/ { on = 1 } on && /^## / { exit } on && /^[0-9]+\. / && !/^2\. / { exit } on' "$C" | tr '\n' ' ' | tr -s ' ')
[ -n "$CS" ] || fail 'vid-connect has no Slack step'
for p in 'since its mark' 'mention the owner' 'Slack: last read <time> ago' 'slack-read channels=<k> messages=<m>' 'sh checks/event.sh' 'the `vid-read` skill' 'Slack never stops a call'; do
  printf '%s' "$CS" | grep -qF -- "$p" || fail "vid-connect's Slack step does not say: $p"; done
! grep -qF 'newest message alone' "$C" || fail 'vid-connect still reads only the newest message'
# the age line comes first in the step, before any channel is read
a=$(printf '%s' "$CS" | awk '{ print index($0, "Slack: last read <time> ago") }'); b=$(printf '%s' "$CS" | awk '{ print index($0, "since its mark") }')
[ "$a" -gt 0 ] && [ "$a" -lt "$b" ] || fail 'the age line is not said first'
# vid-read keeps the steps, says the connect runs them, and the owner's mentions are owner lines
RS=$(awk '/^## Slack, for context alone/ { on = 1; next } on && /^## / { exit } on && /^\*\*The watch read\*\*/ { exit } on' "$R" | tr '\n' ' ' | tr -s ' ')
for p in 'vid-connect' 'mention the owner' 'so no message is read twice' 'slack-read channels=<k> messages=<m>'; do
  printf '%s' "$RS" | grep -qF -- "$p" || fail "vid-read's Slack steps do not say: $p"; done
printf '%s' "$RS" | grep -qiF 'mentions the owner, is a line for the owner' || fail "vid-read does not make a mention of the owner a line for the owner"
# vid-run's update row runs the Slack read
UR=$(grep -F '| `update` |' "$U" || true); [ "$(printf '%s\n' "$UR" | grep -c .)" = 1 ] || fail 'vid-run has not one update row'
printf '%s' "$UR" | grep -qF 'Slack' && printf '%s' "$UR" | grep -qF 'vid-connect' || fail "vid-run's update row does not run the Slack read: $UR"
exit 0
