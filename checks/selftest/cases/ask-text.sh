#!/bin/sh
# Purpose: selftest case — the texts of a request to who writes the spec (docs/specs/THREE-LAYERS-2-SPEC.md, R2 and R9). The same one sentence opens the ticket-mode parts of vid-fix, vid-stage and
# vid-incorporate, before any of their work: the delivery itself with a `spec-writer:` line goes to vid-answer/ASKING.md, a person who typed the verb goes on there; the three hold no more of it. How a request is
# written, and what is always done here, stands in ASKING.md alone; its fields are the ones checks/ask.sh takes, and each line that ask.sh prints has its row there, vid-run's table naming those of the
# round. vid-answer, vid-run, vid-next and vid-tech-design point to it. Help, both tutorials of the GitHub modes and RECORDS.md name the setting. Env: CHECKS.
# selftest-reads: the whole tree — the skills' texts, help, the tutorials and RECORDS.md
set -eu
fail() { echo "ask-text: $*" >&2; exit 1; }
R=$CHECKS/..; K=$R/skills; [ -f "$K/vid-answer/SKILL.md" ] || { echo 'ask-text: needs the skills beside checks/'; exit 77; }
A=$K/vid-answer/ASKING.md; [ -f "$A" ] || fail 'there is no vid-answer/ASKING.md'; one() { tr '\n' ' ' < "$1" | tr -s ' '; }
S=''; for k in vid-fix vid-stage vid-incorporate; do f=$K/$k/SKILL.md; [ "$(grep -c 'spec-writer\|ASKING\.md' "$f")" = 1 ] || fail "$k has no one sentence on it"; l=$(grep 'ASKING\.md' "$f"); [ -z "$S" ] || [ "$l" = "$S" ] || fail "$k says it in other words"; S=$l
  n=$(grep -n 'ASKING\.md' "$f" | cut -d: -f1); case $k in vid-fix) b='^\*\*Ticket mode (v0\.26\.10\.25\.5, R1)' ;; vid-stage) b='^\*\*Ticket mode (0\.26\.10\.29\.2, R2)' ;; *) b='^\*\*Work kept before\*\*' ;; esac; [ "$(grep -n "$b" "$f" | head -n 1 | cut -d: -f1)" = $((n + 2)) ] || fail "$k: it does not open the ticket-mode part"; done
for w in '`.vid/tw/settings` has a `spec-writer:` line' 'nobody having typed the verb in this folder' 'in place of all that follows' 'when a person typed it here, go on here'; do printf '%s' "$S" | grep -qF -- "$w" || fail "the sentence does not say: $w"; done
one "$A" > "${TMPDIR:-/tmp}/ask-text.$$"; O=${TMPDIR:-/tmp}/ask-text.$$; trap 'rm -f "$O"' EXIT; X=$(sed -n '/^\*\*Always done here/,/^## /p' "$A" | tr '\n' ' ' | tr -s ' ')
for w in 'a correction of ARCHITECTURE.md that a decision of the team' 'working out a technical design' 'Taking one in is a request, verb `incorporate`' 'a design of screens' "the planner's own marked lines" 'whose record is a link'; do printf '%s' "$X" | grep -qF -- "$w" || fail "what is always done here does not hold: $w"; done
for f in want verb item for words because touches stays record; do grep -q "^| \`$f:\` | " "$A" || fail "no field $f"; grep -q '(want|verb|item|for|words|because|touches|stays|record)' "$CHECKS/ask.sh" || fail 'ask.sh takes other fields'; done
for l in ask-due ask-ready ask-question ask-nothing ask-review ask-place ask-stale; do grep -q "^| \`$l <K>" "$A" || fail "ASKING.md has no row $l"; grep '^| `ask-due <K>' "$K/vid-run/SKILL.md" | grep -qF "\`$l <K>" || fail "vid-run does not name $l"; grep -qF "$l \$" "$CHECKS/ask.sh" || fail "ask.sh prints no $l"; done
for l in ask-back ask-failed; do grep '^| `ask-back <K>' "$A" | grep -qF "\`$l <K>" || fail "ASKING.md has no row $l"; done
for c in new open run take reviewed waits again here end; do grep -qF "sh checks/ask.sh $c" "$O" || fail "ASKING.md never runs ask.sh $c"; done
for w in 'and nothing else: the folder' 'run_in_background: true' 'claude-opus-5-5' 'Tell it nothing of the plan' 'one line when the request goes out' 'propose to the owner once' 'settle it by their answer, never by yours'; do grep -qF -- "$w" "$O" || fail "ASKING.md does not say: $w"; done
for k in vid-answer vid-run vid-next vid-tech-design; do grep -qF 'skills/vid-answer/ASKING.md' "$K/$k/SKILL.md" || fail "$k does not point to it"; done; grep '^| `ask-due <K>' "$K/vid-run/SKILL.md" | grep -qF 'One line to the owner when a request goes out, and one when its draft is asked' || fail 'vid-run does not say what the owner is told'
N4=$(awk '/^4\. / { on = 1 } on && /^5\. / { exit } on' "$K/vid-next/SKILL.md" | tr '\n' ' '); printf '%s' "$N4" | grep -qF 'context ask-…' || fail "vid-next's step 4 does not say its lines"
for f in skills/vid-help/SKILL.md docs/tutorials/TUTORIAL-GITHUB-AUTO.md docs/tutorials/TUTORIAL-GITHUB-MANUAL.md RECORDS.md; do grep -q 'spec-writer' "$R/$f" || fail "$f does not name the setting"; done; grep 'spec-writer' "$K/vid-help/SKILL.md" | grep -qF 'not proven on another tool' || fail 'help does not say it is not proven'
for w in '.vid/tw/asks/log' '.vid/tw/asks/<K>/' '.vid/ask.lock' 'asked: <K>'; do grep -qF -- "$w" "$R/RECORDS.md" || fail "RECORDS.md does not hold $w"; done
# a request in the spec's home (THREE-LAYERS-3, R9): the setting, where it goes out, its lines, and that there is nothing to start
for w in 'or `home`, whoever opens the spec' '**`home`:** each request goes out at once' 'There is nothing to start, to wait for or to take' 'answer change #<c> first' 'it was closed on GitHub'; do grep -qF -- "$w" "$O" || fail "ASKING.md does not say: $w"; done
for l in ask-sent ask-out; do grep -q "^| \`$l <K> #<n>" "$A" || fail "ASKING.md has no row $l"; grep -qF "$l \$" "$CHECKS/ask.sh" || fail "ask.sh prints no $l"; done; grep -qF 'answer change #$' "$CHECKS/ask.sh" || fail 'ask.sh does not refuse beside a change'
grep 'spec-writer' "$K/vid-help/SKILL.md" | grep -qF '`home`, whoever opens the spec' || fail 'help does not name home'; for f in AUTO MANUAL; do grep -qF '`spec-writer: home`' "$R/docs/tutorials/TUTORIAL-GITHUB-$f.md" || fail "the $f tutorial does not name home"; done
for w in '| `.vid/tw/asks/issues`' 'writer=home issue=<n> sent=<k>' '| `.vid/asks-read`'; do grep -qF -- "$w" "$R/RECORDS.md" || fail "RECORDS.md does not hold $w"; done
echo 'ask-text: ok'
