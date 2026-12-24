#!/bin/sh
# Purpose: selftest case — what the skills say of a change to the spec somebody handed in (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, R15 to R17). Every line that
# checks/round.sh passes on from change.sh has its row in the vid-answer skill's section, for both GitHub modes, and is named by vid-run's table, which sends it
# there; the check is a command in the background, under no timeout, one at a time, beside the round in /vid run and waited for in /vid next; its landing is
# waited for by step 3's rule; the yes is the owner's or their delegate's, to the question as shown; vid-next does the lines of its read before the triggers, own work
# on or off, and vid-triggers says the line of a change that waits. Needs the skills beside checks/ (exit 77 without them). Env: CHECKS.
# selftest-reads: the files skills/vid-answer/SKILL.md, skills/vid-next/SKILL.md, skills/vid-run/SKILL.md, skills/vid-triggers/SKILL.md — the skill texts it reads by name
set -eu
fail() { echo "change-skills: $*" >&2; exit 1; }
K=$CHECKS/../skills; [ -f "$K/vid-answer/SKILL.md" ] || { echo 'change-skills: needs the skills beside checks/'; exit 77; }
flat() { tr '\n' ' ' | tr -s ' '; }
S=$(awk '/^## A change somebody handed in/ { o = 1; next } o && /^## / { exit } o' "$K/vid-answer/SKILL.md"); [ -n "$S" ] || fail 'vid-answer has no section on a change somebody handed in'
R=$(grep '^| `change-due <n>`' "$K/vid-run/SKILL.md") || fail 'vid-run has no row for a change'
printf '%s' "$R" | grep -qF "The vid-answer skill's line for it" && printf '%s' "$R" | grep -qF 'beside the round' || fail 'vid-run does not send a change to vid-answer'
row() { printf '%s\n' "$S" | grep "^| \`$1[ \`]" || :; }
for l in change-due change-review change-yes change-place change-back change-in change-gone change-other 'changes unread'; do [ -n "$(row "$l")" ] || fail "vid-answer has no row for $l"; printf '%s' "$R" | grep -qF "\`$l " || fail "vid-run does not name $l"; done
D=$(row change-due); for w in 'sh checks/change.sh check <n>' 'run_in_background: true' 'under no `timeout`' 'one at a time' 'go on with the round at once' 'In /vid next wait until its task ends'; do printf '%s' "$D" | grep -qF -- "$w" || fail "the check's row does not say: $w"; done
for l in change-yes change-place; do row $l | grep -qF 'sh checks/change.sh land <n>' || fail "$l lands nothing"; done; row change-yes | grep -qF 'as step 3 says of a landing' || fail 'the landing of a kept yes is not waited for by the rule'
row change-back | grep -qF 'Tell the owner in one line, always' || fail 'a change sent back is not always said'; row change-review | grep -qF 'only while that folder is still there' || fail 'a review of an older version may be used'; row change-review | grep -qF 'A fresh agent' || fail 'the review is not a fresh agent'"'"'s'
A3=$(awk '/^3\. \*\*The answer\.\*\*/ { on = 1 } on && /^4\. / { exit } on' "$K/vid-answer/SKILL.md" | flat); printf '%s' "$A3" | grep -qF 'or of a change somebody handed in' || fail 'step 3 does not hold for a change'
I=$(awk '/^- a change to the spec somebody handed in/ { o = 1; print; next } o && /^- / { exit } o' "$K/vid-answer/SKILL.md" | flat); for w in 'yes "<their words>"' 'no "<their words>"' 'never `--by RM` or `--by stand-in`'; do printf '%s' "$I" | grep -qF -- "$w" || fail "the item does not say: $w"; done
printf '%s' "$S" | flat | grep -qF 'The owner'"'"'s yes is to the question as they were shown it' || fail 'the yes is not to what was shown'
N3=$(awk '/^3\. / { on = 1 } on && /^4\. / { exit } on' "$K/vid-next/SKILL.md" | flat); for w in 'change-' 'Invoke the `vid-answer` skill (the Skill tool)' 'own work on or off, before step 4' 'one at a time'; do printf '%s' "$N3" | grep -qF -- "$w" || fail "vid-next's step 3 does not say: $w"; done
N6=$(awk '/^6\. / { on = 1 } on && /^7\. / { exit } on' "$K/vid-next/SKILL.md" | flat); printf '%s' "$N6" | grep -qF 'takes in a change' || fail "vid-next's step 6 leaves the landing of a change to a time limit"
grep -qF 'answer change:<n> yes|no "<words>"' "$K/vid-answer/SKILL.md" || fail "the call's move is not given"; grep -qF 'context change #<n>' "$K/vid-triggers/SKILL.md" || fail 'vid-triggers does not say its line'
echo 'change-skills: ok'
