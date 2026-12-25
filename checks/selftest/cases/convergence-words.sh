#!/bin/sh
# Purpose: selftest case — a step's convergence in words (R3 to R8). The vid-accept-step skill's `stopped` line: the brief by
# decide.sh stop-brief, one fresh vid:test-analyst with the brief alone, each row's recommendation, one plain message, and its pass file
# with the causes and the row line; vid-run naming the line; vid-answer's held answer e and the severity; the planner's PLACING.md and the
# re-plan (vid-replan) placing a finding ruled `row` in its ticket's own step and what waited in the next stage (PD-11); the dev manager's stopped line first; the severity scale
# against the product's promise in the contract and both graders. Env: CHECKS.
# selftest-reads: the files skills/vid-accept-step/SKILL.md, skills/vid-accept-step/passes/stop.md, skills/vid-run/SKILL.md, skills/vid-answer/SKILL.md, skills/vid-plan/PLACING.md, skills/vid-replan/SKILL.md, devagent/agents/dev-manager.md, devagent/agents/grader.md, devagent/agents/stage-grader.md, contract/CONTRACT.md — the texts it reads by name
set -eu
R=$CHECKS/..; [ -f "$R/skills/vid-accept-step/SKILL.md" ] || { echo 'convergence-words: no skills beside checks (project layout)' >&2; exit 77; }
fail() { echo "convergence-words: $*" >&2; exit 1; }
has() { grep -qF -- "$2" "$R/$1" || fail "$1 does not say: $2"; }
S=skills/vid-accept-step/SKILL.md
has $S '| `stopped <#n or pull request> <head 12> — <why>` |'
has $S 'CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/decide.sh stop-brief <#n or pull request>'
has $S 'spawn one fresh `vid:test-analyst`'; has $S 'that brief file alone'; has $S '`sh checks/queue.sh recommend Q<n> <letter> "<why>"`'
has $S 'tell the owner in one plain message'; has $S '`e` a follow-up'
P=skills/vid-accept-step/passes/stop.md
for c in 'weak tests reopened by stronger ones' 'rows not ready or contradictory' 'the step too large' 'findings growing the scope' 'a product fault the builder cannot fix'; do has $P "\`$c\`"; done
has $P 'row <id> <high|medium|low> <a|b|c|d|e> — <why, in one sentence>'; has $P 'cause: <one of the causes above>'
has skills/vid-run/SKILL.md '`stopped <#n or pull request> <head 12> — <why>` | The vid-accept-step skill'
has skills/vid-answer/SKILL.md '`e` a follow-up (the row a known limit of its ticket'; has skills/vid-answer/SKILL.md '`medium` for a product failure and `low` for a weak test or missing evidence'
has skills/vid-plan/PLACING.md "**A ticket's finding ruled \`row\`:** in that ticket's own step, never a new step"; has skills/vid-plan/PLACING.md "**Findings chosen at a stage's end, or a held row's follow-up,**"
has skills/vid-replan/SKILL.md "finding ruled \`row\` is placed in its ticket's own step, never a new step"; has skills/vid-replan/SKILL.md 'is placed in a step of the next stage'
has $P 'the next stage, in the last stage into its own step; never for a `high` one'
# PD-11: after acceptance, harm or a broken promise now, the rest waits; the owner's word wins
A=skills/vid-answer/SKILL.md; has $A '**A finding on accepted work waits for the next stage**'; has $A 'does the product do real harm (to data, money, safety or access), or break a promise that stands?'
has $A 'A test that is weak or missing, with no fault of the product shown, is neither.'; has $A '**"Do it now"** wins at any time'
has devagent/agents/dev-manager.md 'A decision with a `stopped —` line comes before every route'
F=contract/CONTRACT.md
has $F '`high`, a user meets real'; has $F '`medium`, the product breaks a promise without that harm'; has $F '`low`, only a test or a wording is wrong'
has devagent/agents/grader.md "measured against the product's promise"; has devagent/agents/stage-grader.md "measured against the product's promise"
exit 0
