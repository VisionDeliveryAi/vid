#!/bin/sh
# Purpose: selftest case — a finding against a replaced requirement (FP-P4 §13). DevAgent's grader reads a requirement restated
# `<id> AMENDED` as replacing its earlier text, a finding resting on the text in force alone; the door's delta review (vid-fix,
# step 2) is given the effective set and the owner's answers beside the change and names a new row that contradicts an answer,
# no longer the change and the rows alone; vid-answer's findings read a finding against the effective text and the owner's
# answers before recommending `row` or `fix`, and recommend `no` for one on replaced text or against an answer. Skips where
# devagent/ or skills/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files skills/vid-fix/SKILL.md, skills/vid-answer/SKILL.md — the skill texts it reads by name
set -eu
R=$CHECKS/..; [ -d "$R/devagent" ] && [ -d "$R/skills" ] || { echo 'needs devagent/ and skills/'; exit 77; }
fail() { echo "vid-fix-door-effective: $*" >&2; exit 1; }
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
one "$R/devagent/agents/grader.md" | grep -qF 'A requirement restated `<id> AMENDED` further down PRD.md replaces its earlier text: a finding rests on the text in force, never on a replaced one' \
  || fail 'the grader is not told an AMENDED row replaces its base'
S2=$(grep '^2\. \*\*The change, in the working tree, uncommitted:\*\*' "$R/skills/vid-fix/SKILL.md" || true)
[ -n "$S2" ] || fail "vid-fix has no step 2"
printf '%s' "$S2" | grep -qF 'given the change and the rows alone' && fail "the door's review still gets the change and the rows alone"
for w in 'the effective set (`sh checks/prd.sh --effective PRD.md`)' "the owner's answers" 'names any new row that contradicts an answer'; do
  printf '%s' "$S2" | grep -qF -- "$w" || fail "vid-fix's step 2 lacks: $w"; done
F=$(grep '^- findings: `<finding> fix|row|known|no`' "$R/skills/vid-answer/SKILL.md" || true)
[ -n "$F" ] || fail "vid-answer has no findings line"
for w in 'Before recommending `row` or `fix`, read the finding against the effective text' "and the owner's answers" \
  'one resting on a replaced text, or against an answer, is recommended `no`, naming the amendment or the answer'; do
  printf '%s' "$F" | grep -qF -- "$w" || fail "vid-answer's findings lack: $w"; done
echo 'vid-fix-door-effective: ok'
