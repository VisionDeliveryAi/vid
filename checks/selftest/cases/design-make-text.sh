#!/bin/sh
# Purpose: selftest case — a technical design worked out, in words (TECH-DESIGN sections 2 and 4). The two briefs, design maker and design
# check, are the approved bytes behind the independence header (their sums here). The vid-tech-design skill's "Working one out" holds each
# <what> of the round's design-due line with its end, fresh agents given the briefs alone, one repair and no second check, the lock
# renewed, the taken: line, tests and decisions worked out by the vid-incorporate skill with no number reserved, a task only where the
# means needs a figure, the page and the question word for word, and a design with no mark, which ends as a file. "The answer" holds
# each answer the owner can give, its settlement, and that ViD and a stand-in never say yes. The two briefs are named by that skill
# alone; vid-accept-step's stopped and held rows send a wrong means to it. Skipped where skills/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the whole tree — every skill's text
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-plan" ] || { echo 'design-make-text: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "design-make-text: $*" >&2; exit 1; }
K=$S/vid-tech-design; V=$K/SKILL.md; [ -f "$V" ] || fail 'there is no skills/vid-tech-design/SKILL.md'
# the briefs: from the title on, the approved bytes
sum() { awk '/^# design / { on = 1 } on' "$K/passes/$1.md" 2>/dev/null | cksum; }
[ "$(sum maker)" = '1815080152 2014' ] || fail "passes/maker.md is not the approved brief: $(sum maker)"
[ "$(sum check)" = '2734044575 879' ] || fail "passes/check.md is not the approved brief: $(sum check)"
# part <heading>: that part of the skill, its lines joined; has <part> <words>…
part() { awk -v h="## $1" '/^## / { on = ($0 == h) } on' "$V" | tr '\n' ' ' | tr -s ' '; }
has() { P=$(part "$1"); [ -n "$P" ] || fail "the skill has no part \"$1\""; n=$1; shift; for w; do printf '%s' "$P" | grep -qF -- "$w" || fail "\"$n\" lacks: $w"; done; }
has 'Working one out' 'design-due <step> <k> <what>' '| `write` |' '| `check` |' '| `ask` |' '| `answer own:<id>` |' '| `measured <key>` |' '| `declined <n>` |' \
  'one piece; after a piece the round runs on' 'committed alone' 'skills/vid-tech-design/passes/maker.md' 'skills/vid-tech-design/passes/check.md' \
  'one repair, by a fresh maker given the proposal and the findings; no second check' 'lock-renew' 'run_in_background: false' 'no model override' \
  "ViD reads and runs no code of the team's" 'taken: <own:<id>|task:<key>|draft:<n>>' "drops ViD's two parts" '## What still stands against it' '## Tests and decisions' \
  'without their ratification and with no number reserved' 'A new test or line carries no number' 'settle <k> task <key>' 'skills/vid-tickets/TASK.md' \
  '.vid/pages/DESIGN-<step>-<k>.md' 'ask own "<question>" --gates' 'settle <k> question own:<id>' \
  "How should we do this: <the step's name>? <one sentence: the means>. Yes takes it into the spec, with <t> tests and <d> decisions. Or say what you want otherwise, or \"build it without\"." \
  'Yes also tells the team to go on with ticket #<n>, once the change is in it.' '**Without a mark**' '`proposals/<name>.md`' 'its tests stay sentences' 'no question is asked, and it ends there'
has 'The answer' "the owner's, or their delegate's" 'nor does a stand-in' '--for own:<id>' 'answer draft:<n> yes "<their words>"' '--by delegate' 'The draft is never asked' \
  'Only once it has landed: `settle <k> door <n> "shown by <rows> — <words>"`' 'is used, not made again' '--replaces <n>' '**Build it without,**' 'settle <k> none "<their words>"' \
  'it is first recorded as the question' 'A draft of the design still waiting is declined first' '**I have one:**' "the maker's seven points" 'another way, or build it without' \
  '**To a product choice**' 'sh checks/round.sh next'
# one home: no other skill holds the briefs, nor how a design is made
for f in "$S"/*/SKILL.md; do [ "$f" != "$V" ] || continue; ! grep -qE 'vid-tech-design/passes/(maker|check)|design maker|design check' "$f" || fail "${f#"$S/"} holds how a design is made"; done
A=$S/vid-accept-step/SKILL.md
for r in '| `held <row>` |' '| `stopped <#n or pull request>'; do grep -F -- "$r" "$A" | grep -qF 'Where the cause is the way it is built: the vid-tech-design skill, "A mark by hand".' || fail "vid-accept-step's row $r does not send a wrong means to the skill"; done
echo 'design-make-text: ok'
