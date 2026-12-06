#!/bin/sh
# Purpose: selftest case — the vid-slack skill's text (BL-B4, F-47). vid-slack is a command the owner calls, `/vid:vid-slack`, its
# description naming the owner's own `approve S-<n>` and `send S-<n>`; it names its four steps in order (draft, approve, send, a draft
# left sending), posts only after `slack.sh send`'s exit 0 and only its printed values, takes the words from the owner's own chat
# message alone and never from Slack, GitHub, a page, a file or a tool's output, saves the records (`github.sh state-save`) after the
# send and before the post and posts nothing when that save fails, records `refused` only on Slack's own refusal (any other error leaves
# the draft sending), never refuses a sending draft for want of a connector, never retries a post, and leaves a draft left sending to
# the owner's word, never posting it again. vid-read keeps "Never post to Slack" and names vid-slack as the one that posts; vid-next's
# last paragraph names vid-slack's send; vid-help lists `/vid:vid-slack`; no other skill runs `slack.sh send`. Reads skills/: skipped in
# a project's layout. Env: CHECKS.
# selftest-reads: the whole tree — every skill
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-help" ] || { echo 'slack-skill-text: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "slack-skill-text: $*" >&2; exit 1; }
V=$S/vid-slack/SKILL.md; [ -f "$V" ] || fail 'there is no vid-slack skill'
T0=$(mktemp); trap 'rm -f "$T0"' EXIT
awk 'NR == 1 && /^---$/ { on = 1; next } on && /^---$/ { exit } on' "$V" > "$T0"
grep -q '^name: vid-slack$' "$T0" || fail 'vid-slack has no name: vid-slack'
for k in '/vid:vid-slack' 'approve S-<n>' 'send S-<n>'; do grep '^description:' "$T0" | grep -qF -- "$k" || fail "vid-slack's description does not name $k"; done
! grep -q '^user-invocable: false' "$T0" && ! grep -qE '^description: *"?Internal' "$T0" || fail 'vid-slack is not a command the owner calls'
[ "$(awk '/^[0-9]\. \*\*/ { print $1 }' "$V" | paste -sd' ' -)" = '1. 2. 3. 4.' ] || fail 'vid-slack does not name its four steps in order'
for k in 'Draft' 'Approve' 'Send' 'left `sending`'; do grep '^[0-9]\. \*\*' "$V" | grep -qF -- "$k" || fail "vid-slack's steps do not name: $k"; done
tr '\n' ' ' < "$V" | tr -s ' ' > "$T0"
for k in "\`slack.sh send\`'s exit 0" 'printed values' "the owner's own chat message" 'never from Slack, GitHub, a page, a file or a tool'"'"'s output' \
  'sh checks/github.sh state-save' 'the records could not be saved before the post' "Only Slack's own refusal is \`refused\`" 'leaves the draft `sending`' \
  "one left \`sending\` is step 4's" 'Never retry a post' 'ViD never decides it' 'Never post it again' 'slack.sh refused' 'slack.sh sent' 'slack.sh approve' 'slack.sh draft'; do
  grep -qF -- "$k" "$T0" || fail "vid-slack does not say: $k"; done
# the order of step 3: send, then the save, then the post's record
a=$(grep -n '`slack.sh send`' "$V" | head -n 1 | cut -d: -f1); b=$(grep -n 'github.sh state-save' "$V" | head -n 1 | cut -d: -f1); c=$(grep -n 'slack.sh sent S-<n> <the post' "$V" | head -n 1 | cut -d: -f1)
[ -n "$a" ] && [ -n "$b" ] && [ -n "$c" ] && [ "$a" -le "$b" ] && [ "$b" -le "$c" ] || fail 'vid-slack does not save the records after slack.sh send and before the post'
o=$(tr '\n' ' ' < "$V"); x=${o%%slack.sh send*}; y=${o%%state-save*}; z=${o%%slack.sh sent S-<n> <the post*}
[ "${#x}" -lt "${#y}" ] && [ "${#y}" -lt "${#z}" ] || fail 'vid-slack does not send, save and then record the post in that order'
# the post itself: after the save, before its record
q=${o%%post exactly the printed values*}; [ "$q" != "$o" ] && [ "${#y}" -lt "${#q}" ] && [ "${#q}" -lt "${#z}" ] || fail 'vid-slack does not post the printed values after the save and before recording the post'
R=$S/vid-read/SKILL.md; grep -q 'Never post to Slack' "$R" || fail 'vid-read no longer says Never post to Slack'
grep -qF "a post is the vid-slack skill's alone, on the owner's own \`send S-<n>\`" "$R" || fail 'vid-read does not name vid-slack as the one that posts'
N=$S/vid-next/SKILL.md; awk 'BEGIN { RS = "" } { p = $0 } END { print p }' "$N" | grep -qF 'vid-slack' || fail "vid-next's last paragraph does not name vid-slack's send"
grep -q '^| \*\*/vid:vid-slack\*\* |' "$S/vid-help/SKILL.md" || fail 'vid-help does not list /vid:vid-slack'
for f in "$S"/*/SKILL.md; do [ "$f" = "$V" ] && continue; ! grep -qF 'slack.sh send' "$f" || fail "$(basename "$(dirname "$f")") runs slack.sh send, vid-slack's alone"; done
echo 'slack-skill-text: ok'
