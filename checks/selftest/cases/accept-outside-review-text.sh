#!/bin/sh
# Purpose: selftest case — vid-accept-step's entry for a ticket accepted outside ViD runs ViD's own review first in GitHub manual, in
# the plugin repository: its paragraph shows a recorded review whatever its commit, a pending sort finished first; with none recorded,
# makes it by "The review"'s steps, before the `--outside` entry it then runs; names the `none-step` exception (no merged pull request,
# nothing to review); says the review's findings never prevent the record; and leaves the `--rows` form and GitHub auto as they are.
# The reports are fetched first. The outcome table names `request not met`, read from the decision file, as `accept` prints no line of it.
# P8-8: several tickets taken at once, vid-mode's list of those that look accepted and the several-tickets entry: each says, a ticket at a
# time and before the one question, whether ViD's own review of it is on record and which of its lines read broken or unclear; the question
# offers the two ways, accept as they are or ViD reviews the unreviewed first by the one-ticket form's own review and shows the list
# again; nothing is reviewed unasked, and a finding never refuses. The commands the entry names read the records review.sh writes: run here on
# three tickets, one reviewed and sorted, one not reviewed, one whose number only begins the same.
# In a project ViD's skills are not beside checks/ and the case proves nothing. Env: CHECKS.
# selftest-reads: the files skills/vid-accept-step/SKILL.md, skills/vid-mode/SKILL.md — the skill texts it reads by name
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
# R12-b: GitHub is read before the review looks for the ticket's pull requests
S=$(at 'sh checks/round.sh read'); O=$(at '"The review"'); if [ "$S" = 0 ] || [ "$O" = 0 ] || [ "$S" -ge "$O" ]; then no 'the one-ticket entry does not read GitHub before the review'; fi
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
# several tickets at once (P8-8): the entry's bullet, and vid-mode's paragraph, each on one line
M="$CHECKS/../skills/vid-mode/SKILL.md"; [ -f "$M" ] || { echo 'needs skills/vid-mode/SKILL.md'; exit 77; }
PB=$(awk 'on && (/^- / || /^#/ || /^$/) { exit } index($0, "- Several tickets at once") == 1 { on = 1 } on { print }' "$A"); P=$(printf '%s\n' "$PB" | tr '\n' ' ' | tr -s ' ')
for _t in 'sh checks/round.sh accept --tickets' 'GitHub manual' 'one-ticket form' 'ViD has not reviewed it' 'breached or unclear' 'before the owner is asked' 'accept them as they are' \
  'reviews those first' 'show the list again' 'never refuses' 'GitHub auto' '"The review"' 'refs/heads/main' '.vid/decide/review/grade-step-' 'sh checks/github.sh results-fetch' 'sh checks/round.sh read' 'no `accept` between'; do
  has "$_t" || no "the several-tickets entry does not name $_t"; done
S=$(at 'ViD has not reviewed it'); O=$(at 'accept them as they are'); if [ "$S" = 0 ] || [ "$O" = 0 ] || [ "$S" -ge "$O" ]; then no 'the several-tickets entry does not say what is reviewed before its question'; fi
# the review finds the ticket's pull requests in the round's read, which a take-stock leaves unmade: the read comes before it
S=$(at 'sh checks/round.sh read'); O=$(at '"The review"'); if [ "$S" = 0 ] || [ "$O" = 0 ] || [ "$S" -ge "$O" ]; then no 'the several-tickets entry does not read GitHub before the review'; fi
P=$(awk 'on && /^$/ { exit } index($0, "**Stories already accepted**") == 1 { on = 1 } on { print }' "$M" | tr '\n' ' ' | tr -s ' ')
for _t in '.vid/decide/review/grade-step-<n>-' 'broken or unclear' 'ViD has not reviewed it' 'no test evidence' 'accept them as they are' 'reviews those first' 'shows the list again' 'never refuses' \
  'none of them unasked' 'vid-accept-step' 'accept --tickets'; do has "$_t" || no "vid-mode's list does not say $_t"; done
S=$(at 'ViD has not reviewed it'); O=$(at 'accept them as they are'); if [ "$S" = 0 ] || [ "$O" = 0 ] || [ "$S" -ge "$O" ]; then no "vid-mode's list does not say what is reviewed before its question"; fi
# the entry's own read of the records, taken out of the skill and run
C=$(printf '%s\n' "$PB" | sed -n 's/^ *//; /^# what ViD reviewed$/,/^```$/p' | sed '/^```$/d')
if [ -z "$C" ]; then no 'the several-tickets entry holds no command `# what ViD reviewed`'; else
  T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; R="$T/.vid/decide/review"; mkdir -p "$R/grade-step-7-aaaaaaaaaaaa-1" "$R/sort-step-7-aaaaaaaaaaaa-1" "$R/grade-step-71-bbbbbbbbbbbb-1" "$T/.vid/tw/out"
  printf 'by: GR\ncommit: a\nROW-001 kept — seen\nROW-002 breached test — it checks nothing\nROW-003 unclear — which page\nfinding: bug — a page breached\n' > "$R/grade-step-7-aaaaaaaaaaaa-1/grade.txt"
  printf 'by: SR\ncommit: a\nROW-002 note it — a note — ROW-002 breached test — it checks nothing\nROW-003 drop it — no — ROW-003 unclear — which page\n' > "$R/sort-step-7-aaaaaaaaaaaa-1/sorted.txt"
  printf 'by: GR\ncommit: b\nROW-009 kept — seen\n' > "$R/grade-step-71-bbbbbbbbbbbb-1/grade.txt"; echo b > "$R/none-step-8"; printf -- '- kind: step\n- follows: 7\n' > "$T/.vid/tw/out/issue-9.md"; for _n in 7 71 8; do echo '- kind: step' > "$T/.vid/tw/out/issue-$_n.md"; done
  W='7 reviewed at aaaaaaaaaaaa
7 ROW-002 breached test — it checks nothing
7 ROW-003 unclear — which page
7 sorted ROW-002 note it — a note — ROW-002 breached test — it checks nothing
7 sorted ROW-003 drop it — no — ROW-003 unclear — which page
71 reviewed at bbbbbbbbbbbb
8 not reviewed
9 no review of its own'
  C=$(printf '%s\n' "$C" | sed 's/<the numbers>/7 71 8 9/'); G=$(cd "$T" && sh -c "$C" 2>&1) || no "the entry's command failed"; [ "$G" = "$W" ] || no "the entry's command does not read the records as they are: $G"
fi
if [ -n "$BAD" ]; then printf '%s\n' "$BAD" >&2; exit 1; fi
exit 0
