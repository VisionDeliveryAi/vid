#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH §13, the engineers' three skills (a text case): skills/vid-watch, vid-watch-trace and
# vid-watch-act exist, each a command of its own, none an owner's verb, each calling checks/watch.sh through the plugin root; vid-watch
# names the watch note, refresh, the console and every line the console sends, the text views outside the desktop app, and EW-5's
# access words; vid-watch-trace names trace, reach, the family's questions, the choice and the experiment's six lines before any
# probe; vid-watch-act names the four actions and their forms, T1 to T5, the routes R-O, R-A and R-D, and Decide only on an open
# ticket of the engineer's own DevAgent; vid-help lists the three as the engineers' commands. Reads skills/: skipped in a project's
# layout. Env: CHECKS.
# selftest-reads: the files skills/vid-help/SKILL.md, skills/vid-watch/SKILL.md, skills/vid-watch-trace/SKILL.md, skills/vid-watch-act/SKILL.md — the skill texts it reads by name
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-help" ] || { echo 'watch-texts: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "watch-texts: $*" >&2; exit 1; }
H=$S/vid-help/SKILL.md
for k in vid-watch vid-watch-trace vid-watch-act; do F=$S/$k/SKILL.md; [ -f "$F" ] || fail "there is no $k skill"
  sed -n 2p "$F" | grep -qx "name: $k" || fail "$k's frontmatter does not name it"
  grep -qF "/vid:$k" "$F" || fail "$k does not name its command /vid:$k"
  grep -qF 'sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh"' "$F" || fail "$k does not call checks/watch.sh through the plugin root"
  grep -q "^| \*\*/vid:$k\*\* |" "$H" || fail "vid-help does not list /vid:$k"; done
grep -qi "the engineers' commands" "$H" || fail "vid-help does not name the engineers' commands"
inx() { F=$S/$1/SKILL.md; shift; for w in "$@"; do tr '\n' ' ' < "$F" | tr -s ' ' | grep -qF -- "$w" || fail "$(basename "$(dirname "$F")") does not say: $w"; done; }
inx vid-watch 'watch-note.txt' 'repo:' 'login:' 'devagent:' 'environment:' 'watch.sh" refresh' '.vid-watch/console.json' \
  'watch fine' 'watch doubt' 'watch ask' 'watch probe' 'watch decide' 'watch draft' 'watch check' 'watch open-issue' 'watch refresh' \
  'outside the desktop app' 'triage role' 'no push' 'vid-results/*' "ViD's state repository" 'never staging, production or production data' 'machine accounts' \
  'a folder holding .vid or PRD.md' 'split them by the id forms'
inx vid-watch-trace 'watch.sh" trace' 'watch.sh" reach' 'claim:' 'conditions:' 'refutes:' 'confirms:' 'control:' 'budget:' 'before any probe' \
  'Is the default what a user would expect?' 'Is there evidence the owner lacks for this ruling?' 'log `fine`' '**Ask**' '**Probe**' '**Decide**' '**Raise**' 'log `doubt`' \
  "never the project's staging or production"
inx vid-watch-act 'watch.sh" post checked' 'watch.sh" post probe' 'watch.sh" post finding' 'watch.sh" check' 'watch.sh" post decision' \
  'vid: watch finding' 'vid: probe' 'observed:' 'EN: decision' 'T1' 'T2' 'T3' 'T4' 'T5' 'R-O' 'R-A' 'R-D' 'answer:' 'unanswered:' \
  "an open ticket of the engineer's own DevAgent" 'scope: project' 'Question: architecture —'
echo 'watch-texts: ok'
