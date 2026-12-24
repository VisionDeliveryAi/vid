#!/bin/sh
# Purpose: selftest case — the skills say the life of a question on the architecture (ADR-1b, part C). vid-accept-step has one row for the
# `decisions architecture` lines, the one test, its three rules and every step's command (read, land, keep, undo); vid-run's first row lists the
# line among vid-accept-step's; vid-next does it with own work on, and runs `architecture.sh owed --answered` with own work off; vid-answer lists
# the kind, its three answers, the form and who may not answer; vid-fix's ticket-mode branch drafts the correction and asks with `ask decision`,
# naming --for, --review, --plan, --ends and --at; vid-sort has its three choices; vid-stage-close says each state and offers the
# vid-incorporate command for a decision never read alone. Every command named exists in its script's usage. Skipped with no skills/. Env: CHECKS.
# selftest-reads: the files skills/vid-accept-step/SKILL.md, skills/vid-run/SKILL.md, skills/vid-next/SKILL.md, skills/vid-answer/SKILL.md, skills/vid-fix/SKILL.md, skills/vid-plan/PLACING.md, skills/vid-sort/SKILL.md, skills/vid-stage-close/SKILL.md, checks/architecture.sh, checks/queue.sh — the skill texts and the scripts it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
S=$CHECKS/../skills; [ -d "$S/vid-accept-step" ] || exit 77
fail() { echo "arch-skill-text: $*" >&2; exit 1; }
in_() { tr '\n' ' ' < "$S/$1/SKILL.md" | tr -s ' ' > "$T/s"; _k=$1; shift; for _w; do grep -qF -- "$_w" "$T/s" || fail "$_k does not say: $_w"; done; }
[ "$(grep -c '^| `decisions architecture read <ids>' "$S/vid-accept-step/SKILL.md")" = 1 ] || fail 'vid-accept-step has no one row for the line'
in_ vid-accept-step 'now false, or missing a > part it lists all of?' "The team's own mark decides nothing" 'Already said is read, not asked' 'In doubt, not asked' 'architecture.sh read <id>' 'architecture.sh land own:<id>' 'architecture.sh keep own:<id> "' 'architecture.sh undo own:<id> "' 'draft it again'
grep '`decisions recorded pr=<p>' "$S/vid-run/SKILL.md" | grep -F 'vid-accept-step' | grep -qF '`decisions architecture …`' || fail "vid-run's table does not give the line to vid-accept-step"
in_ vid-next 'architecture.sh" owed --answered'; grep -F 'round.sh" step' "$S/vid-next/SKILL.md" | grep -F 'vid-accept-step' | grep -qF '`decisions architecture` line' || fail 'vid-next does not bring the line to vid-accept-step'
in_ vid-answer 'yes|no|leave "<words>"' '--form <n>' 'never `--by RM` or `--by stand-in`'
in_ vid-fix '**A correction of the architecture**' 'queue.sh ask decision "' '--for <ids> --review' 'in GitHub auto its place' '--ends <ids>' '--at own:<id>'
grep -F 'sh checks/queue.sh ask decision' "$S/vid-plan/PLACING.md" | grep -qF -- '--plan <the block file>' || fail "the planner's PLACING.md does not hand a correction its plan block"
in_ vid-sort 'Yes, the architecture says so from now on' 'No, the team puts it back' 'Leave it out of the architecture' 'form <n>'
in_ vid-stage-close 'in the architecture since <date>' 'asked to be put back, task #<n>' 'not sent yet' 'put back, task #<n>' 'left out of the architecture, your answer' 'waits for your answer, Q<n>' 'your yes is not in yet' 'was never read against the architecture, and it alone ends with the command'
for c in owed read ask land keep undo; do grep "^usage()" "$CHECKS/architecture.sh" | grep -qF "$c" || fail "architecture.sh has no $c"; done; grep -qF '"${1:-}" = decision' "$CHECKS/queue.sh" || fail 'queue.sh has no ask decision'
exit 0
