#!/bin/sh
# Purpose: selftest case — vid-accept-step's entry for a ticket accepted outside ViD runs ViD's own review first in GitHub manual, in
# the plugin repository: its paragraph shows a recorded review whatever its commit, a pending sort finished first; with none recorded,
# makes it by "The review"'s steps, before the `--outside` entry it then runs; names the `none-step` exception (no merged pull request,
# nothing to review); says the review's findings never prevent the record; and leaves the `--rows` form and GitHub auto as they are.
# The reports are fetched first. The outcome table names `request not met`, read from the decision file, as `accept` prints no line of it.
# In a project ViD's skills are not beside checks/ and the case proves nothing. Env: CHECKS.
# selftest-reads: the files skills/vid-accept-step/SKILL.md — the skill text it reads by name
set -eu
A="$CHECKS/../skills/vid-accept-step/SKILL.md"
[ -f "$A" ] || { echo 'needs skills/vid-accept-step/SKILL.md'; exit 77; }
BAD=''
no() { BAD="$BAD
accept-outside-review-text: $*"; }
# the outside entry's paragraph: from the line that opens it to the next bullet or heading, on one line
P=$(awk 'on && (/^- / || /^#/ || /^$/) { exit } on { print } !on && index($0, "**ViD'"'"'s own review first**") { on = 1; print }' "$A" | tr '\n' ' ' | tr -s ' ')
[ -n "$P" ] || no "no paragraph opening with **ViD's own review first**"
has() { printf '%s' "$P" | grep -qF -- "$1"; }
at() { printf '%s\n' "$P" | awk -v k="$1" '{ print index($0, k) }'; }
for _t in 'GitHub manual' 'a recorded review' 'at whatever commit' 'breached or unclear' 'sort' 'sh checks/review.sh due' \
  '"The review"' 'none-step-<n>' 'nothing to review' 'never prevent' '`--rows`' 'GitHub auto' 'sh checks/github.sh results-fetch'; do
  has "$_t" || no "the paragraph does not name $_t"; done
# the review's steps come before the outside entry the paragraph runs after them
S=$(at '"The review"'); O=$(at '--outside'); if [ "$S" = 0 ] || [ "$O" = 0 ] || [ "$S" -ge "$O" ]; then no 'the review'"'"'s steps do not come before the `--outside` entry'; fi
# it sits with the outside entry of a ticket
L1=$(grep -n '^- `/vid:vid-accept-step <ticket> <commit> accepted "<words>"`' "$A" | head -n 1 | cut -d: -f1)
L2=$(grep -n "\*\*ViD's own review first\*\*" "$A" | head -n 1 | cut -d: -f1)
L3=$(grep -n '^- `/vid:vid-accept-step rows <ids> accepted "<words>"`' "$A" | head -n 1 | cut -d: -f1)
if [ -z "$L1" ] || [ -z "$L2" ] || [ -z "$L3" ] || [ "$L2" -le "$L1" ] || [ "$L2" -ge "$L3" ]; then no 'the paragraph is not part of the outside entry of a ticket'; fi
# the decision's line that accept does not print is read from the decision itself
grep -F '| `request not met — <row>: no test was added since <c12> (<words>)` |' "$A" | grep -qF '.vid/decide/step-<n>-<c12>.txt' \
  || no 'the outcome table does not name request not met, read from the decision file'
if [ -n "$BAD" ]; then printf '%s\n' "$BAD" >&2; exit 1; fi
exit 0
