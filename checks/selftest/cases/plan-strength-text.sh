#!/bin/sh
# Purpose: selftest case — the plan's tests read for strength (phase 4, part 2: §3.1 to §3.4 of its spec), as text. The strength
# lens's brief asks six closed questions, in order, before its open question (a closed population with the generator and a
# threshold's values, by the row or its control sibling; which refusal; the effect observed; a control; time; the item as it
# reads now, a row carrying one part of its item no finding), has a third mode, `plan` (the per-row batches alone, each row with
# its step or the plan's reason it has none, and its own output sentence: no pass, no tier routing, nothing refused);
# vid-test-inventory §3 names that mode; vid-plan runs it last, over the rows changed since their last pass, once the row and placement reviews have closed, again after a
# change on the rows it touches, its findings under "How strong the tests are", refusing nothing. The placement reader has no cap
# ("The worst first.") and may give a split as a better place (`split:`), which step 5 of the placement-review skill keeps the
# owner's, naming the owner's two ways, and vid-plan and vid-replan's two placement paragraphs set apart; vid-plan's later-stage
# listing lists never-rows with their words, a kept one not binding its stage's close, and offers the split among the answers.
# The genus floor holds shapes 24 to 28 after shape 23, with no (P) or (E). A text check, gated on ViD's own skills beside
# checks/ (a project keeps no copy). Env: CHECKS.
# selftest-reads: the files skills/vid-test-inventory/passes/counterexample-lens.md, skills/vid-test-inventory/passes/genus-lens.md, skills/vid-test-inventory/SKILL.md, skills/vid-plan/SKILL.md, skills/vid-placement-review/passes/reader.md, skills/vid-placement-review/SKILL.md, skills/vid-replan/SKILL.md — the skill texts it reads by name
set -eu
S=$CHECKS/../skills
[ -f "$S/vid-test-inventory/SKILL.md" ] && [ -f "$S/vid-plan/SKILL.md" ] || { echo 'plan-strength-text: no skills/ beside checks/ (a project layout)'; exit 77; }
BAD=''
no() { BAD="$BAD
plan-strength-text: $*"; }
flat() { tr '\n' ' ' | tr -s ' '; }
# para <file> <opening words>: the paragraph (blank-line bounded) holding the words, joined
para() { awk -v RS= -v h="$2" 'index($0, h) { print; exit }' "$1" | flat; }
has() { printf '%s' "$1" | grep -qF -- "$2" || no "$3 lacks: $2"; }
L=$S/vid-test-inventory/passes/counterexample-lens.md
G=$S/vid-test-inventory/passes/genus-lens.md
I=$S/vid-test-inventory/SKILL.md
P=$S/vid-plan/SKILL.md
R=$S/vid-placement-review/passes/reader.md
K=$S/vid-placement-review/SKILL.md
V=$S/vid-replan/SKILL.md

# §3.1 the lens: six closed questions, in order, before the open question
B=$(flat < "$L")
printf '%s' "$B" | awk '{ q[1] = "**A closed population.**"; q[2] = "**Which refusal.**"; q[3] = "**The effect observed.**"; q[4] = "**A control.**"
    q[5] = "**Time.**"; q[6] = "**The item as it reads now.**"; q[7] = "*what believable wrong product would still pass this?*"
    at = 0; for (i = 1; i <= 7; i++) { j = index($0, q[i]); if (!j || j < at) exit 1; at = j } }' ||
  no 'the lens brief does not ask the six closed questions, in order, before the open question'
for t in 'or a generator with its range' 'names the value at it and one step either side, itself or with its control sibling' \
  'refused as what, for which reason' 'and not only in the product'"'"'s own record of it' 'has its control sibling (vid-test-inventory §4.4)' \
  'names the test clock or a real-time bound' 'after every `AMENDED` line' 'because it carries one part of it' \
  'a "no" is a finding, its evidence the wrong product it lets pass'; do has "$B" "$t" 'the lens brief'; done
grep -qxF 'mode: whole | delta | plan' "$L" || no 'the lens brief has no mode line `mode: whole | delta | plan`'
# plan mode: the per-row batches alone, a step or the plan's reason, its own output sentence
Q=$(para "$L" '**Mode `plan`')
for t in 'in the per-row batches alone' 'the table pass does not run' 'its step from the plan block' 'the plan'"'"'s reason it has none' \
  'what the step can show of the row'; do has "$Q" "$t" 'the lens brief'"'"'s plan mode'; done
O=$(para "$L" '**In mode `plan`, your output')
for t in 'How strong the tests are' 'written as no pass' 'no tier routing' 'refuse nothing'; do has "$O" "$t" 'plan mode'"'"'s output sentence'; done
for t in '`mode: plan`' 'each with its step or the plan'"'"'s reason it has none'; do has "$(para "$I" '**How it is spawned.**')" "$t" 'vid-test-inventory §3, "How it is spawned"'; done
# vid-plan runs it last, after the two reviews close, and again on the rows a change touches
W=$(para "$P" '**How strong the tests are**')
for t in 'counterexample-lens.md' '`mode: plan`' 'the rows and checklist lines changed since their last strength pass, or all of a list that never had one; nothing listed, no reader runs' 'once the row review'"'"'s rounds and the placement review'"'"'s rounds have closed' \
  'the rows added, moved or reworded since that run' 'the rows whose effective item changed' \
  'the rows of a step whose builds-on or modules changed' 'and only those' 'under the heading "How strong the tests are"' \
  'refuse nothing' 'runs no lens'; do has "$W" "$t" 'vid-plan, "How strong the tests are"'; done
awk '/^\*\*Where the tests go\*\*/ { w = NR } /^\*\*How strong the tests are\*\*/ { h = NR } /^## The page$/ { p = NR }
  END { exit !(w && h && p && w < h && h < p) }' "$P" || no 'vid-plan does not run the lens after "Where the tests go" and before the page'

# §3.2 the placement reader: no cap
RB=$(flat < "$R")
has "$RB" 'The worst first.' 'the placement reader'
printf '%s' "$RB" | grep -qF 'At most' && no 'the placement reader still caps its findings'
# §3.3 a split as a better place, the owner's; never-rows listed
has "$RB" 'or a split' 'the placement reader'"'"'s better place'
has "$RB" '`split: <part> -> <step>; <part> -> <step>`' 'the placement reader'"'"'s return form'
F=$(awk '/^5\. \*\*One second round/ { on = 1 } on && (/^$/ || /^[0-9]+\. / && !/^5\. /) { exit } on' "$K" | flat)
for t in 'never applied by the caller' '`/vid test-inventory` within a stage' '`/vid stage` across stages' 'ratified again'; do
  has "$F" "$t" 'the placement-review skill'"'"'s step 5'; done
C='a split finding apart, which is the owner'"'"'s (the vid-placement-review skill, step 5)'
has "$(para "$P" '**Where the tests go**')" "$C" 'vid-plan, "Where the tests go"'
has "$(para "$V" '**Re-plan** when a line calls for it')" "$C" 'vid-replan'"'"'s GitHub auto placement paragraph'
has "$(awk '/^## GitHub manual/ { m = 1 } m && /\*\*Where the tests go\*\*/ { on = 1 } on && /^[0-9]+\. / { exit } on' "$V" | flat)" "$C" 'vid-replan'"'"'s GitHub manual placement paragraph'
X=$(para "$P" '**Rows provable only at a later stage**')
printf '%s' "$X" | grep -qF 'passes honestly now' && no 'vid-plan still leaves a never-row out of its later-stage listing'
for t in 'a never-row: it passes now only because the surface is not there' 'its stage'"'"'s close is not bound to the surface' \
  'or split it by its parts, each to the stage that builds its surface, through `/vid stage`'; do
  has "$X" "$t" 'vid-plan, "Rows provable only at a later stage"'; done

# §3.4 the genus floor: shapes 24 to 28 after shape 23, no (P) or (E)
awk '/^23\. / { t = NR } /^24\. / { a = NR } /^25\. / { b = NR } /^26\. / { c = NR } /^27\. / { d = NR } /^28\. / { e = NR } /^29\. / { x = 1 }
  END { exit !(t && t < a && a < b && b < c && c < d && d < e && !x) }' "$G" || no 'the genus floor does not hold shapes 24 to 28 after shape 23'
N=$(awk '/^24\. / { on = 1 } on && /^$/ { exit } on' "$G" | flat)
for t in '24. Values that are equal or just touch (two ranges sharing an end, two periods meeting at one moment, two equal scores) are kept apart, joined or refused as the PRD says, at the touching point itself.' \
  '25. Where items rank equal, the order shown is the one the PRD states, and the same on every view of the same data.' \
  '26. Every computed amount has a stated rounding, a tie included, and a stated result past its largest value.' \
  '27. An action, a job or an import run again on the same input leaves what one run leaves, or is refused as done already.' \
  '28. Two changes to the same record at the same time: neither is lost without the person who made it being told.'; do
  has "$N" "$t" 'the genus floor'; done
printf '%s' "$N" | grep -qE '\((P|E|P, E)\)' && no 'a new genus shape carries (P) or (E)'

[ -z "$BAD" ] || { printf '%s\n' "$BAD" | sed '/^$/d' >&2; exit 1; }
echo 'plan-strength-text: ok'
