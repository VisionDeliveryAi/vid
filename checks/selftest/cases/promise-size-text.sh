#!/bin/sh
# Purpose: selftest case — every entrance asks whether a row is one promise or several (part B). Convicts unless the question stands, in
# the same words, in the three briefs a fresh agent runs at an entrance: the lens's table pass (the first list and an add), the review of
# ViD's own rows, where it is the sixth of six and leaves out the rows `origin: plan pin` and `origin: plan provides`, and the whole-set
# review's delta mode, on inventory rows alone, which receives those rows verbatim and may target one as `ROW-n` in the door's review file
# or `INVENTORY.md:ROW-n` in a PRD.md findings block; the door and local develop's two orders hand it the rows, drafted first; and the rule
# itself stands in its home, skills/vid-criteria, vid-fix's harm class saying it sets no number of rows. Each check is run against the
# shipped tree and against a copy with one planted fault, which must be convicted. The same texts serve every mode. Plugin repository only.
# Env: CHECKS.
# selftest-reads: the files skills/vid-criteria/SKILL.md, skills/vid-test-inventory/passes/counterexample-lens.md, skills/vid-plan/passes/row-review.md, skills/vid-create-prd/passes/whole-set-review.md, skills/vid-fix/SKILL.md, skills/vid-develop/SKILL.md — the texts it reads by name
set -eu
R=$(cd "$CHECKS/.." && pwd); [ -d "$R/skills" ] || { echo 'needs skills/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "promise-size-text: $*" >&2; exit 1; }
L=vid-test-inventory/passes/counterexample-lens.md; W=vid-plan/passes/row-review.md; D=vid-create-prd/passes/whole-set-review.md; C=vid-criteria/SKILL.md; F=vid-fix/SKILL.md; V=vid-develop/SKILL.md
shape() {
  bad=0; h() { tr '\n' ' ' < "$1/skills/$2" | tr -d '*' | tr -s ' ' | grep -qF -- "$3" || { echo "$2 lacks: $3"; bad=1; }; }
  Q='this one promise or several?'
  for p in "$L" "$W" "$D"; do for q in "$Q" 'A row holding two failures of which one can be repaired while the other stays broken is a finding, naming the split. So is a `together:` whose reason does not hold. Rows the change does not touch are not asked.'; do h "$1" "$p" "$q"; done; done
  awk '/^\*\*Over the whole table/ { t = 1 } /^\*\*Mode `plan`/ { t = 0 } t && /one promise or several\?/ { f = 1 } END { exit !f }' "$1/skills/$L" || { echo "$L does not ask it in the table pass"; bad=1; }
  grep -q '^6\. \*\*Is this one promise or several?\*\*' "$1/skills/$W" || { echo "$W does not ask it sixth"; bad=1; }
  for q in 'Ask six questions of each:' 'fails one of the six' 'passes all six' 'A row ending `origin: plan pin` or `origin: plan provides` is not asked either'; do h "$1" "$W" "$q"; done
  ! grep -q '\bfive\b' "$1/skills/$W" || { echo "$W still says five"; bad=1; }
  grep '^receives: ' "$1/skills/$D" | grep -qF 'the inventory rows the change adds or rewrites, verbatim' || { echo "$D does not receive the rows"; bad=1; }
  for q in 'For each you receive, and for no requirement:' '`ROW-n` in the door'"'"'s review file' '`INVENTORY.md:ROW-n` in a PRD.md findings block'; do h "$1" "$D" "$q"; done
  h "$1" "$F" 'the inventory rows it adds or rewrites, verbatim'
  h "$1" "$F" 'The text of the inventory rows is drafted now, written and committed where it is below, and handed to the review that follows.'
  h "$1" "$F" 'never how many rows it takes: a row for each failure that can be repaired alone'
  h "$1" "$V" 'the text of the inventory rows the answer adds or rewrites drafted first and handed to it'
  h "$1" "$C" 'Number the failures. Split when one of them can be repaired while another stays broken; keep together only what stands or falls together. Over 6, `inventory.sh` says so: split the row, or end it with `| together: <why one repair mends them all>`.'
  return $bad
}
shape "$R" > "$T/out" || fail "$(cat "$T/out")"
plant() { rm -rf "$T/t"; mkdir "$T/t"; cp -R "$R/skills" "$T/t/skills"; f=$T/t/skills/$2; sed "$3" "$f" > "$T/x"; ! cmp -s "$T/x" "$f" || fail "the plant changes nothing: $1"; cp "$T/x" "$f"
  ! shape "$T/t" > "$T/out" || fail "a planted fault is not convicted: $1"; }
plant 'the question out of the table pass' "$L" '/^- \*\*One promise or several/,/are not asked/d'
plant 'the question out of the row review' "$W" '/^6\. /d'
plant 'a plan pin asked' "$W" 's/ A row ending `origin: plan pin` or$//'
plant 'the question out of the delta review' "$D" '/^\*\*The inventory rows the change adds/,/^$/d'
plant 'the rows not received' "$D" '/^receives: /s/; and the inventory rows the change adds or rewrites, verbatim//'
plant 'the bare target out' "$D" 's/`ROW-n` in the door/a row in the door/'
plant 'the findings target out' "$D" 's/`INVENTORY.md:ROW-n`/a row/'
plant 'the door hands over no row' "$F" 's/ and the inventory rows it adds or rewrites, verbatim//'
plant 'the harm class sets the number of rows' "$F" 's/never how many rows it$/and how many rows it/'
plant 'the rule out of its home' "$C" 's/^repaired while another stays broken; //'
echo 'promise-size-text: ok'
