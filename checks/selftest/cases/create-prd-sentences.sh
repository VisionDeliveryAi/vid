#!/bin/sh
# Purpose: selftest case — the two create-prd sentences (v0.9.5 spec 3.16,
# 3.17; R14, R15; §7 case 27). A text check, like passes.sh, gated on ViD's
# own skills beside checks/ (a project keeps no copy, so there it proves
# nothing). Convicts unless vid-create-prd holds exactly two copies of the
# one-writer rule, identical, each carrying §3.16's sentence word for word,
# and §6 (item authoring) carries §3.17's sentence word for word. Convicts too
# unless the texts say what INIT-FIXES-6 made of them, and the sentences these
# replaced are gone: an exception stands beside its rule at pause 1, a text is
# not made to follow a requirement that departs from what was approved, a
# repair is told with its effect (part 2); an answer opens "As recommended:"
# and keeps its question (part 6); the narration is in the owner's words, the
# owner's messages void no reader, and the grading list is ViD's (part 8).
# Env: CHECKS.
# selftest-reads: the files skills/vid-create-prd/SKILL.md, skills/vid-test-inventory/SKILL.md, skills/vid-init/SKILL.md, templates/PRD.md, templates/GRADING-CHECKLIST.md — the texts it reads by name
set -eu
F="$CHECKS/../skills/vid-create-prd/SKILL.md"
[ -f "$F" ] || { echo 'needs skills/vid-create-prd/SKILL.md'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "create-prd-sentences: $*" >&2; exit 1; }
awk -v d="$T" '/^> \*\*One writer per step\*\*/ { n++; on = 1 } on && !/^>/ { on = 0 } on { print > (d "/copy" n) }' "$F"
[ -f "$T/copy1" ] && [ -f "$T/copy2" ] && [ ! -f "$T/copy3" ] || fail 'not exactly two copies of the one-writer rule'
cmp -s "$T/copy1" "$T/copy2" || fail 'the two copies differ'
S16='The one writer writes PRD.md in several appends, each in its own response, never the whole set in one: a response has an output cap, and its thinking counts against it. The appends are one agent'"'"'s writes in sequence, over the whole input it has read; they are not a split of the work.'
for c in 1 2; do sed 's/^> *//' "$T/copy$c" | tr '\n' ' ' | tr -s ' ' | grep -qF "$S16" || fail "copy $c lacks the several-appends sentence"; done
S17='A human answer that a T0 item rests on — one the item cites, one whose `settles:` names it, or one that resolves a question it routes to — carries `importance: priority`. When an item you write makes that true, add the label to the answer as you write the item, and list the answers you marked in your output. The owner may lower any of them at pause 2.'
awk '/^### 6\. Item authoring/ { on = 1; next } on && /^### / { exit } on' "$F" | sed 's/^[[:space:]]*> *//' | tr '\n' ' ' | tr -s ' ' | grep -qF "$S17" || fail '§6 lacks the importance sentence'
# INIT-FIXES-6
R=$CHECKS/..; has() { sed 's/^> *//' "$R/$1" | tr '\n' ' ' | tr -s ' ' | grep -qF -- "$2"; }; says() { has "$1" "$2" || fail "$1 does not say: $2"; }; gone() { ! has "$1" "$2" || fail "$1 still says: $2"; }
C=skills/vid-create-prd/SKILL.md; I=skills/vid-test-inventory/SKILL.md
says $C 'One sitting: the thesis, with each exception a mechanism makes to it, the contract and the features presented;'
says $C 'Correct the text, or the requirement where the text says what the owner approved; it reads the corrected ones again, once.'; gone $C 'Correct each; it reads'
says $C 'under "On ViD'"'"'s own judgement", each with what it changes for the user, not the rule alone.'
says $C 'its `A:` the value decided, opening "As recommended:" where the owner only took ViD'"'"'s recommendation, because values are traced against `A:` texts.'; says $C '(their questions and labels ride their rows)'; says $C '(which keeps each `Q:`)'
says templates/PRD.md 'opening "As recommended:" where the owner only took'
for x in $C templates/PRD.md; do gone $x 'accepted as recommended: 30 days'; gone $x 'consolidation drops'; done
says $C 'position updates in the owner'"'"'s words ("writing the requirements", "checking them"), never approval-seeking and never about ViD'"'"'s own checks and records.'
says $I 'in the owner'"'"'s words ("writing the tests", "checking them, round 2")'; says skills/vid-init/SKILL.md '("your answers are in; the requirements come next")'; says skills/vid-init/SKILL.md 'and tell the owner only what it changes for them'
gone $C 'running the court")'; gone $I 'lens 3 of 6'; gone skills/vid-init/SKILL.md 'scaffolding the stack next'
says $C 'ratified at pause 1. At most ten.'; gone $C 'No count is mandated'
says $C "nothing else but the line on its scratch files, which voids nothing."; says $C "VOID and re-spawned; the owner's messages, which Claude Code itself hands to every agent, void nothing)"
says templates/GRADING-CHECKLIST.md 'Kept by ViD; no line goes without the owner.'; gone $I 'owner-curated'
exit 0
