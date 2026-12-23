#!/bin/sh
# Purpose: selftest case — how a criterion is written, one home (skills/vid-criteria/SKILL.md, an internal skill). Convicts unless it
# holds, once in all of skills/, the five texts moved there from vid-test-inventory (the compound promise, the actor, §4.3 hostility
# rows, §4.4 positive controls, §4.5 property-form rows), each leaving its heading or its name there with one pointer to the skill; the
# order of work's eight steps, the three readings of the eighth, the seven known wording mistakes, each with a bad and a good example, the
# rule over 6 failures, and the limits nobody set with their waiting form; and unless every caller invokes it: vid-test-inventory §1 and its
# append mode, vid-fix's "Per correction", vid-plan's "The rows" and vid-replan. Each check is run against the shipped tree and against a
# copy with one planted fault, which must be convicted. The same texts serve every mode. Plugin repository only. Env: CHECKS.
# selftest-reads: the whole tree — every SKILL.md of skills/
set -eu
R=$(cd "$CHECKS/.." && pwd); [ -d "$R/skills" ] || { echo 'needs skills/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "criteria-skill-home: $*" >&2; exit 1; }
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
# part <file> <heading's start> <end's start>: the lines from one to before the other, joined
part() { awk -v a="$2" -v b="$3" '!on && index($0, a) == 1 { on = 1; print; next } on && index($0, b) == 1 { exit } on' "$1" | tr '\n' ' ' | tr -s ' '; }
# shape <root>: one line per violation; 1 on any
shape() {
  bad=0; v() { echo "$1"; bad=1; }; C=$1/skills/vid-criteria/SKILL.md; I=$1/skills/vid-test-inventory/SKILL.md
  [ -f "$C" ] || { echo 'there is no skills/vid-criteria/SKILL.md'; return 1; }
  grep -qx 'name: vid-criteria' "$C" && grep -qx 'user-invocable: false' "$C" || v 'vid-criteria is no internal skill of that name'
  one "$C" > "$T/c"; c() { grep -qF -- "$1" "$T/c" || v "vid-criteria lacks: $1"; }
  # the moved texts: there, and in no other skill
  while IFS= read -r p; do n=$(for f in "$1"/skills/*/SKILL.md; do one "$f" | grep -qF -- "$p" && echo "$f"; done | grep -c . || true)
    [ "$n" = 1 ] || v "in $n skills, not one: $p"; c "$p"; done <<'P'
A demand item that bundles independently breakable promises gets one row PER PROMISE
A row's actor is a role only when its obligation depends on who acts
A Tier-0 **demand item** derives one row per fail-if arm
Every guard/never row derives its **control sibling**
Interior depth lands as many-input datasets through the public surface
P
  one "$I" > "$T/i"
  while IFS= read -r p; do grep -qF -- "$p" "$T/i" || v "vid-test-inventory leaves no pointer: $p"; done <<'P'
**Compound-promise decomposition — the ROW is the atomic unit:** the `vid-criteria` skill's "How many rows".
**The actor — a role only where the behaviour depends on who acts:** the `vid-criteria` skill's "Who acts".
### 4.3 Hostility rows — the must-never-happen list The `vid-criteria` skill's "4.3 Hostility rows".
### 4.4 Positive-control siblings The `vid-criteria` skill's "4.4 Positive-control siblings".
### 4.5 Property-form rows The `vid-criteria` skill's "4.5 Property-form rows".
P
  # the order of work
  W=$(part "$C" '## The order of work' '## '); w() { case "$W" in *"$1"*) ;; *) v "the order of work lacks: $1" ;; esac; }
  [ "$(awk '/^## The order of work/ { on = 1; next } on && /^## / { exit } on && /^[0-9]+\. /' "$C" | cut -d. -f1 | tr '\n' ' ')" = '1 2 3 4 5 6 7 8 ' ] || v 'the order of work is not eight steps'
  for p in 'how could this still be broken? Save them.' 'A recipe is a checklist, never a quota' '**One row for each thing that can break alone.**' "A recipe's line is tried at one way in." \
    'Each row says where it starts, what happens and what can be seen' '**Every note gets its end,**' '`| added: <the harm it prevents>`' '**Would it refuse a right product?** Read each row, case and numbered failure three ways:' \
    '**Every number, limit, name and order has a source:**' '**The failure names the harm, not one way to prevent it.**' '**"Every", "only", "never", "nothing", "unchanged" are held against the other items and rows.**' 'Loosen the fewest words, in the one case that is too strict. The harm stays tested.'; do w "$p"; done
  # the mistakes, each with both examples
  awk '/^## The known wording mistakes/ { on = 1; next } on && /^## / { exit } on && /^- / { if (l != "") print l; l = $0; next } on { l = l " " $0 } END { print l }' "$C" | tr -s ' ' > "$T/m"
  for p in 'A promise with no observable effect' 'A mechanism in place of the harm' '"Every" with no list' 'A number nobody set' 'An attack that attacks nothing' 'A fail-if that repeats the promise' 'A circumstance lost'; do
    grep -F -- "**$p.**" "$T/m" | grep -F 'Bad: ' | grep -qF 'Good: ' || v "the mistakes lack, or show no bad and good example of: $p"; done
  # the rule over 6, and the limits nobody set
  c 'Split when one of them can be repaired while another stays broken; keep together only what stands or falls together.'
  c '`| together: <why one repair mends them all>`'
  for p in 'go to the owner together, as one question' 'One yes approves them all; the owner may change any line.' 'never `limit: A-NNN`' '`owed: owner-decision — OQ-<n> pending`, one carrier for the whole table' 'A draft that holds such a limit is always asked' 'the draft carries its own answer, one `A-` row of PRD.md' 'with no `owed: owner-decision` and no open question' 'that one yes answers both'; do
    case "$(part "$C" '## The limits nobody set' '## ')" in *"$p"*) ;; *) v "the limits nobody set lack: $p" ;; esac; done
  # every caller
  k() { case "$2" in *'`vid-criteria` skill'*nvoke*|*nvoke*'`vid-criteria` skill'*|*'`vid-criteria` skill is invoked'*) ;; *) v "$1 does not invoke the vid-criteria skill" ;; esac; }
  k 'vid-test-inventory §1' "$(part "$I" '## 1. Derive' 'Derive INVENTORY.md')"
  k 'append mode' "$(part "$I" '- **append mode**' '  **An incorporation')"
  k 'vid-fix, per correction' "$(part "$1/skills/vid-fix/SKILL.md" '## Per correction' '### ')"
  k 'vid-plan, the rows' "$(part "$1/skills/vid-plan/SKILL.md" '## The rows' '- **Protection rows')"
  k 'vid-replan' "$(part "$1/skills/vid-replan/SKILL.md" '**A row ViD adds' '## ')"
  return $bad
}
shape "$R" > "$T/out" || fail "$(cat "$T/out")"
# planted: <what> <file> <sed script>, convicted
plant() { rm -rf "$T/t"; mkdir "$T/t"; cp -R "$R/skills" "$T/t/skills"; f=$T/t/skills/$2; sed "$3" "$f" > "$T/x"; ! cmp -s "$T/x" "$f" || fail "the plant changes nothing: $1"; cp "$T/x" "$f"
  ! shape "$T/t" > "$T/out" || fail "a planted fault is not convicted: $1"; }
K=vid-criteria/SKILL.md
plant 'the second reading out' $K '/The failure names the harm, not one way/d'
plant 'a step out' $K '/^6\. \*\*Every note/d'
plant 'a mistake with no good example' $K 's/^  works again after its user was removed\."//; s/Good: "Fails if a link$//'
plant 'the one yes out' $K 's/One yes approves them all/One yes each/'
plant "the draft's own answer out" $K '/^  answer, one `A-` row of PRD.md/d'
plant 'a moved text copied back' vid-test-inventory/SKILL.md 's/^### 4\.6 Golden sets/Every guard\/never row derives its **control sibling**\
&/'
plant 'a pointer out' vid-test-inventory/SKILL.md '/"4\.4 Positive-control siblings"/d'
plant 'a caller that names it no more' vid-replan/SKILL.md '/^\*\*A row ViD adds/d'
plant 'append mode names it no more' vid-test-inventory/SKILL.md '/vid-criteria. skill is invoked first, as in/d'
echo 'criteria-skill-home: ok'
