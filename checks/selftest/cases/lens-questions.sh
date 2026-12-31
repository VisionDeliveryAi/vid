#!/bin/sh
# Purpose: selftest case — what the review of the criteria asks (part J). Convicts unless the lens, passes/counterexample-lens.md, asks of
# each row, before the open question, which right product it would refuse, by the three readings of skills/vid-criteria's eighth step, word
# for word, what a finding names, the repair that keeps the harm, and the question of a row or case with `added:`; its first closed question
# gives a limit nobody set to the caller's table; rows that disagree are read with their cases and failures; the table pass asks each feature
# once which wrong product would pass, and the known mistakes last; it receives ARCHITECTURE.md, BASELINE.md and DECISIONS.md whole, in
# every mode, and never templates/PATTERNS.md or NOTES.md; and unless the two later readers, the review of ViD's own rows and the whole-set
# review's delta, with the skill that spawns the first, are handed those three files, the lens and seed/mistakes.md, and ask its questions in
# the same sitting, the steps of fewer than ten rows with them. Each check is run against the shipped tree and against a copy with one planted
# fault, which must be convicted. The same texts serve every mode. Plugin repository only. Env: CHECKS.
# selftest-reads: the files skills/vid-criteria/SKILL.md, skills/vid-test-inventory/passes/counterexample-lens.md, skills/vid-test-inventory/SKILL.md, skills/vid-plan/passes/row-review.md, skills/vid-create-prd/passes/whole-set-review.md, skills/vid-row-review/SKILL.md, skills/vid-fix/SKILL.md — the texts it reads by name
set -eu
R=$(cd "$CHECKS/.." && pwd); [ -d "$R/skills" ] || { echo 'needs skills/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "lens-questions: $*" >&2; exit 1; }
L=vid-test-inventory/passes/counterexample-lens.md; W=vid-plan/passes/row-review.md; D=vid-create-prd/passes/whole-set-review.md; C=vid-criteria/SKILL.md; K=vid-row-review/SKILL.md; I=vid-test-inventory/SKILL.md; F=vid-fix/SKILL.md
one() { tr '\n' ' ' | tr -s ' '; }
# readings <file>: the three readings, their indent dropped
readings() { awk '/- \*\*Every number, limit, name and order has a source:\*\*/ { on = 1 } on && /^[ \t]*$/ { exit } on' "$1" | one | sed 's/^ //; s/ $//'; }
shape() {
  bad=0; v() { echo "$1"; bad=1; }; S=$1/skills
  one < "$S/$L" > "$T/l"; for q in 'of each row, its cases and its numbered failures: *Which right product would this row refuse?*' 'A finding names that product and quotes the words that make it right, or says that the record does not settle the point. A means or a limit the record settled is no finding.' \
    'and never drops the harm' '*can it be seen at a sensible cost, and does it prevent the harm it names?*' 'itself or with its control sibling: a limit the record sets. One nobody set that guards a harm, in a row with no open `OQ-<n>` for it, nor an `A-` row of the same change that names it, is a finding, and goes to the caller'"'"'s table of limits' \
    'the reader makes none up. A number that only makes the test possible is none, unless it could be disputed.' 'Read their cases and numbered failures as well: two that no one product can pass together.' 'refuses no right product and already fails'; do grep -qF -- "$q" "$T/l" || v "the lens lacks: $q"; done
  grep -qF 'Read them three ways:' "$T/l" && [ -n "$(readings "$S/$L")" ] && [ "$(readings "$S/$L")" = "$(readings "$S/$C")" ] || v 'the three readings are not the same words in the lens and in vid-criteria'
  awk '/^Then, of each row, its cases/ { a = NR } /^Then ask: \*what believable wrong product/ { b = NR } /^7\. \*\*What the design gives it/ { c = NR } /^\*\*Over the whole table/ { d = NR } END { exit !(c && c < a && a < b && b < d) }' "$S/$L" || v 'which right product is not asked per row, after the seventh question and before the open one'
  awk '/^\*\*Over the whole table/ { on = 1 } /^\*\*Mode `plan`/ { on = 0 } on' "$S/$L" | one > "$T/tp"
  for q in '*Which wrong product would pass all of its rows? One that does nothing, one that does too much, one that breaks where two rules meet.*' 'Read `seed/mistakes.md`, and ask of each: *could the same kind of mistake happen here, and would a row catch it? Most may not apply.*'; do grep -qF -- "$q" "$T/tp" || v "the table pass lacks: $q"; done
  awk '/^\*\*Over the whole table/ { on = 1 } /^\*\*Mode `plan`/ { on = 0 } on && /^- \*\*/ { l = $0 } END { exit !(index(l, "- **The known mistakes, last.**") == 1) }' "$S/$L" || v "the known mistakes are not the table pass's last question"
  grep '^receives: ' "$S/$L" | grep -qF 'ARCHITECTURE.md, BASELINE.md and DECISIONS.md, whole, in every mode' || v 'the lens does not receive the three whole files in every mode'
  grep '^must not receive: ' "$S/$L" | grep -qF '`templates/PATTERNS.md` and NOTES.md' || v 'the lens may receive the patterns or the notes'
  for p in "$W" "$D"; do r=$(grep '^receives: ' "$S/$p"); for q in 'ARCHITECTURE.md, BASELINE.md and DECISIONS.md, whole' 'skills/vid-test-inventory/passes/counterexample-lens.md' 'seed/mistakes.md' 'fewer than ten'; do case "$r" in *"$q"*) ;; *) v "$p does not receive: $q" ;; esac; done
    one < "$S/$p" > "$T/p"; for q in 'its per-row questions of each of these rows, then its table pass'"'"'s question of each feature they belong to' 'and the known mistakes of `seed/mistakes.md` last' 'whether it can be shown in its step' 'Ten or more rows in steps go to the placement review'; do grep -qF -- "$q" "$T/p" || v "$p lacks: $q"; done; done
  r=$(grep 'Spawn a fresh agent' "$S/$K"); for q in 'ARCHITECTURE.md, BASELINE.md and DECISIONS.md whole' 'passes/counterexample-lens.md' 'seed/mistakes.md' 'fewer than ten'; do case "$r" in *"$q"*) ;; *) v "$K does not hand over: $q" ;; esac; done
  one < "$S/$F" | grep -qF 'with what the brief hands over for such rows (ARCHITECTURE.md, BASELINE.md and DECISIONS.md whole, the strength questions, the known mistakes, the steps of fewer than ten)' || v 'the door does not hand the delta review those files'
  one < "$S/$I" > "$T/i"; for q in 'ARCHITECTURE.md, BASELINE.md and DECISIONS.md whole' '`templates/PATTERNS.md`; NOTES.md; this session' 'Each finding becomes a row, a case, a question or `none: <why>`, with a note'; do grep -qF -- "$q" "$T/i" || v "vid-test-inventory lacks: $q"; done
  return $bad
}
shape "$R" > "$T/out" || fail "$(cat "$T/out")"
plant() { rm -rf "$T/t"; mkdir "$T/t"; cp -R "$R/skills" "$T/t/skills"; f=$T/t/skills/$2; sed "$3" "$f" > "$T/x"; ! cmp -s "$T/x" "$f" || fail "the plant changes nothing: $1"; cp "$T/x" "$f"
  ! shape "$T/t" > "$T/out" || fail "a planted fault is not convicted: $1"; }
plant 'which right product out' "$L" '/^Then, of each row, its cases/,/^product would this row/d'
plant 'a reading in other words' "$L" 's/stays, as a limit nobody set\./stays./'
plant 'a reading out of the skill' "$C" '/\*\*"Every", "only", "never"/d'
plant 'the harm dropped' "$L" 's/, and never drops the harm//'
plant 'the added question out' "$L" '/^a sensible cost, and does it prevent/d'
plant "the draft's own answer is no answer" "$L" 's/, nor an `A-` row of the same change that names it//'
plant 'a limit nobody set is made up' "$L" 's/ the reader$//'
plant 'disagreeing cases unread' "$L" '/^  their cases and numbered failures as well/d'
plant 'the question of each feature out' "$L" '/^- \*\*Each feature, once/,/^  rules meet/d'
plant 'the known mistakes out' "$L" '/^- \*\*The known mistakes, last/,/^  Most may not/d'
plant 'the lens not given the decisions' "$L" 's/^\(receives: .*\)BASELINE.md and DECISIONS.md, whole, in every mode/\1BASELINE.md/'
plant 'the lens given the patterns' "$L" 's/ `templates\/PATTERNS.md` and NOTES.md (so the pass can find what they miss);//'
plant 'the row review not handed the lens' "$W" '/^receives: /s/ `skills\/vid-test-inventory\/passes\/counterexample-lens.md` and//'
plant 'the delta review not given the whole files' "$D" '/^receives: /s/ ARCHITECTURE.md, BASELINE.md and DECISIONS.md, whole,//'
plant 'the delta review asks no known mistake' "$D" 's/, and the known mistakes of `seed\/mistakes.md` last//'
plant 'the spawn hands over no known mistake' "$K" 's/ seed\/mistakes.md,//'
echo 'lens-questions: ok'
