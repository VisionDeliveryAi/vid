#!/bin/sh
# Purpose: selftest case — every row checked against what the tests need from the design, before any code (phase 5, part 2:
# §3.1 and §3.2 of its spec), as text. vid-test-inventory's enumeration-join table holds a `test-only doors` category right
# after `divergences` (that row unchanged): one row per `Test-only door:` line, deploy-owed at gate 3, judged by what the door
# controls, derived from the security floor item, with its control sibling, and the rule that a door line no row names derives
# its row and control at every sitting, one added during a sitting in the same write; vid-fix's "Per correction" writes a door's
# row and control by that category. The strength lens receives `## What the tests need`, and so do vid-test-inventory §3's and
# "Pass mechanics"' lists of what it is handed; it asks a seventh closed question, "What the design gives it", after the six and
# before the open question (the four needs by the section's five openers, `design:` evidence, the host-side split, the known
# limit, the far side the table pass's but asked in plan mode, not asked with no section); the stand-in table question gains the
# split as its repair; the output paragraph routes a `design:` finding (`fix_from_record` or `needs_owner`); §3 "The repairs"
# repairs one only while the row is unratified or ARCHITECTURE.md is init's uncommitted draft. A text check, gated on ViD's own
# skills beside checks/ (a project keeps no copy). Env: CHECKS.
# selftest-reads: the files skills/vid-test-inventory/passes/counterexample-lens.md, skills/vid-test-inventory/SKILL.md, skills/vid-fix/SKILL.md — the skill texts it reads by name
set -eu
S=$CHECKS/../skills
[ -f "$S/vid-test-inventory/SKILL.md" ] && [ -f "$S/vid-fix/SKILL.md" ] || { echo 'testability-check-text: no skills/ beside checks/ (a project layout)'; exit 77; }
BAD=''
no() { BAD="$BAD
testability-check-text: $*"; }
flat() { tr '\n' ' ' | tr -s ' '; }
# para <file> <opening words>: the paragraph (blank-line bounded) holding the words, joined
para() { awk -v RS= -v h="$2" 'index($0, h) { print; exit }' "$1" | flat; }
# between <text> <from> <to>: the text from the first words up to the second (empty when either is missing)
between() { printf '%s' "$1" | awk -v a="$2" -v b="$3" '{ i = index($0, a); if (!i) exit; r = substr($0, i); j = index(r, b); if (!j) exit; print substr(r, 1, j - 1) }'; }
has() { printf '%s' "$1" | grep -qF -- "$2" || no "$3 lacks: $2"; }
L=$S/vid-test-inventory/passes/counterexample-lens.md
I=$S/vid-test-inventory/SKILL.md
F=$S/vid-fix/SKILL.md
NEED='`## What the tests need`'

# §3.1 the door rows: one category after `divergences`, the `divergences` row as it was
DIV='| divergences | every knob the harness substitutes — provider fakes, engine stand-ins, thresholds, toggles | the harness'"'"'s own configuration, at materialisation | one `difference` row per fake: every fake is a divergence by construction, derived, never waited for |'
grep -qxF -- "$DIV" "$I" || no 'the enumeration-join table'"'"'s `divergences` row changed'
awk -v d="$DIV" '$0 == d { a = NR } /^\| test-only doors \|/ { b = NR } END { exit !(a && b == a + 1) }' "$I" ||
  no 'the enumeration-join table has no `test-only doors` row right after `divergences`'
T=$(grep '^| test-only doors |' "$I" || true)
for t in '| each `Test-only door:` line of ARCHITECTURE.md'"'"'s "What the tests need" |' '| production, at deploy gate 3 |' \
  'one ROW per door, deploy-owed' 'paid by /vid deploy gate 3' 'the door used on production as the tests use it, and what it controls left as it was' \
  'never by an address or an answer' 'the effective item whose `covers:` names DIM-nfr-security, the lowest id when several do' \
  'with none, the sitting asks the owner which item, `needs_owner`' \
  'with its control sibling (§4.4): the same use in the test environment changes what it controls' \
  'At every sitting of this skill (init, re-derivation, append), a `Test-only door:` line that no row names derives its row and its control' \
  'derives both in the same write' 'a planner sitting derives none'; do
  has "$T" "$t" 'the `test-only doors` category'; done
# vid-fix: one item after item 4 of "Per correction"
P=$(awk '/^## Per correction/ { on = 1 } on && /^### The forked protocol/ { exit } on' "$F")
printf '%s\n' "$P" | awk '/^4\. A row the correction writes/ { a = NR } /^5\. / { b = NR } END { exit !(a && b > a) }' ||
  no 'vid-fix'"'"'s "Per correction" has no item 5 after item 4'
P5=$(printf '%s\n' "$P" | awk '/^5\. / { on = 1 } on && /^$/ { exit } on' | flat)
for t in 'adds a `Test-only door:` line' 'writes that door'"'"'s row and its control' 'vid-test-inventory'"'"'s `test-only doors` category' \
  'in the same draft (ticket mode) or the same correction (develop)'; do has "$P5" "$t" 'vid-fix'"'"'s "Per correction" item 5'; done

# §3.2 the lens receives the section, and both lists of what it is handed name it
R=$(grep '^receives:' "$L" || true)
has "$R" "ARCHITECTURE.md's seam rows (the stand-in question) and its $NEED (the design question)" 'the lens brief'"'"'s `receives:`'
has "$(para "$I" '**How it is spawned.**')" "ARCHITECTURE.md's seam rows and its $NEED" 'vid-test-inventory §3, "How it is spawned"'
has "$(grep '^| Counterexample lens, the strength pass' "$I" || true)" "ARCHITECTURE.md's seam rows and its $NEED" 'the strength pass'"'"'s row of "Pass mechanics"'
# the seventh closed question: after the six, before the open question
B=$(flat < "$L")
printf '%s' "$B" | awk '{ q[1] = "**The item as it reads now.**"; q[2] = "**What the design gives it.**"; q[3] = "*what believable wrong product would still pass this?*"
    at = 0; for (i = 1; i <= 3; i++) { j = index($0, q[i]); if (!j || j < at) exit 1; at = j } }' ||
  no 'the lens brief does not ask "What the design gives it" after the six closed questions and before the open question'
Q=$(between "$B" '**What the design gives it.**' 'Then ask: *what believable')
for t in '`Starting state:`' '`Observed at:`' '`Faults planted in:`' '`Time and outside services:`' '`Test-only door:`' \
  'a checklist line apart), in every mode' 'A need no line meets is a finding, whatever the six found' 'without the behaviour it tests, through the paths production uses, the clock and the fakes' 'its effect observed where the section says' \
  'its fault plantable in a module of the module table' 'moved and answered through the section'"'"'s clock and fakes' \
  'A need no line meets is a finding' 'its evidence opens `design:`' 'an inconclusive fault or a `setup:` error with the product running' \
  'is no finding when it is deploy-owed' 'asks for the split: the part a module carries stays a row, its fault planted in that module, and the part the host carries becomes the deploy-owed row' 'a known limit (`limit: A-NNN`), or the item reworded' \
  'the same case is the table pass'"'"'s' 'except in mode `plan`, which has no table pass: there this question asks it too' \
  'With no `## What the tests need` in ARCHITECTURE.md this question is not asked, and the batch says nothing of it' \
  'Not this question'"'"'s: whether the row says where its effect is observed, which clock it uses or whether it has a control' \
  'in mode `plan`, what the row'"'"'s step can show of it' 'A row whose four needs are met draws no finding'; do
  has "$Q" "$t" 'the lens'"'"'s design question'; done
# the stand-in table question gains the split as its repair
X=$(between "$B" '**Rows the stand-in cannot test.**' '**Censuses that cannot reach.**')
for t in 'Its repair is the executor routing'"'"'s split' 'the part its module carries kept as a row, its fault planted there, against the fake' \
  'the part beyond the service a deploy-owed row or the seam row'"'"'s own proof' 'A deploy-owed row or a seam row is no finding here.'; do
  has "$X" "$t" 'the stand-in table question'; done
# the output sentence: a design finding's two triage classes, plan mode as phase 4 routes it
O=$(para "$L" '**Your output is finding rows**')
for t in 'A `design:` finding' 'its triage is `fix_from_record` when the repair is the executor routing'"'"'s split of a row not yet ratified, or a line added to an ARCHITECTURE.md init has not yet committed, and `needs_owner` otherwise' \
  'in mode `plan` it goes to the caller as that mode'"'"'s findings do'; do has "$O" "$t" 'the lens'"'"'s output paragraph'; done
# §3 "The repairs": ViD repairs only an unratified row or init's uncommitted draft
W=$(para "$I" '**The repairs.**')
for t in 'A `design:` finding' 'only while the row is unratified' 'its deploy-owed part a new row continuing the id sequence' 'init'"'"'s uncommitted draft' \
  'derives its row and its control in the same write' 'the next round reading what changed' \
  'the owner'"'"'s question at the sitting'; do has "$W" "$t" 'vid-test-inventory §3, "The repairs"'; done

[ -z "$BAD" ] || { printf '%s\n' "$BAD" | sed '/^$/d' >&2; exit 1; }
echo 'testability-check-text: ok'
