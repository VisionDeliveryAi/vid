#!/bin/sh
# Purpose: selftest case — the two create-prd sentences (v0.9.5 spec 3.16,
# 3.17; R14, R15; §7 case 27). A text check, like passes.sh, gated on ViD's
# own skills beside checks/ (a project keeps no copy, so there it proves
# nothing). Convicts unless vid-create-prd holds the one-writer rule, once
# (REQUIRED-STEPS: a reader's part is the script's), carrying §3.16's sentence word for word,
# and §6 (item authoring) carries §3.17's sentence word for word. Convicts too
# unless the texts say what INIT-FIXES-6 made of them, and the sentences these
# replaced are gone: an exception stands beside its rule at pause 1, a text is
# not made to follow a requirement that departs from what was approved, a
# repair is told with its effect (part 2); an answer opens "As recommended:"
# and keeps its question (part 6); the narration is in the owner's words, the
# owner's messages void no reader, and the grading list is ViD's (part 8).
# And unless the critic's findings are sorted before the sitting, what ViD repairs, what it never sets, what is asked and where, and a question put
# off is asked at pause 2 with the features, which stand first; and no message holds a commit's hash, a page's address once.
# Env: CHECKS.
# selftest-reads: the files skills/vid-create-prd/SKILL.md, skills/vid-create-prd/passes/thesis-red-team.md, skills/vid-test-inventory/SKILL.md, skills/vid-init/SKILL.md, templates/PRD.md, templates/GRADING-CHECKLIST.md — the texts it reads by name
set -eu
F="$CHECKS/../skills/vid-create-prd/SKILL.md"
[ -f "$F" ] || { echo 'needs skills/vid-create-prd/SKILL.md'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "create-prd-sentences: $*" >&2; exit 1; }
awk -v d="$T" '/^> \*\*One writer per step\*\*/ { n++; on = 1 } on && !/^>/ { on = 0 } on { print > (d "/copy" n) }' "$F"
[ -f "$T/copy1" ] && [ ! -f "$T/copy2" ] || fail 'the one-writer rule does not stand once'
S16='The one writer writes PRD.md in several appends, each in its own response, never the whole set in one: a response has an output cap, and its thinking counts against it. The appends are one agent'"'"'s writes in sequence, over the whole input it has read; they are not a split of the work.'
for c in 1; do sed 's/^> *//' "$T/copy$c" | tr '\n' ' ' | tr -s ' ' | grep -qF "$S16" || fail "copy $c lacks the several-appends sentence"; done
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
says $C "nothing else but the line on its scratch files, which voids nothing."; says $C "VOID and re-spawned; the owner's messages, which Claude Code itself hands to every agent, void nothing)"; says $C "What the program itself adds (memory, Git status, a list of tools, the owner's messages) voids nothing."
says templates/GRADING-CHECKLIST.md 'Kept by ViD; no line goes without the owner.'; gone $I 'owner-curated'
# the critic's findings, sorted before the sitting
says $C "the red-team's findings, sorted as below;"; gone $C 'adjudicated (fix, or'; says $C 'refuses to commit pause 1 with an unadjudicated blocking finding'
says $C "*ViD repairs* one that the owner's words already settle, or that has one sensible answer. A repair never changes what the owner said, and never sets or changes a limit or another number, a price or a refund, a promise to somebody, who may do what, or the scope, nor gives the owner work. *All others are the owner's,* and so is one in doubt; one finding with both is two rows."
says $C 'What ViD decided in it is a `model_proposed` row, new or restated, so it stands under "Decided for you".'; says $C "the finding's one row written \`overruled A-NNN\` instead of \`repaired\`."
says $C '`VID-QUESTION: (OQ-n) A-NNN — <the question>`, the finding `routed OQ-n`. The summary names each in one line, with what ViD assumes until then, and asks nothing. It is asked at pause 2 and nowhere before, also after an interruption.'
says $C 'only one whose answer would change a big decision or the list of features.'; says $C '`empty findings | what was put right, and what comes with the features, stands in the summary`; no count.'
says $C 'each critic finding asked at pause 1 ('; says $C "(one of the critic's put off to the features: at pause 2, §5)"; says $C '`alone <OQ-id>`'; says skills/vid-create-prd/passes/thesis-red-team.md 'dispositioned by the sitting.'
says $C "the features (6) first, then in this order"; says $C "1. the questions: the critic's that \`--pause\` lists, each under its \`OQ-n\`, the audit's gaps, then the must-never-break questions"; says $C 'A gap on a point that waits there is that question, under its id'
says $C "An answer other than ViD's recommendation: the \`human\` row and the closed question as below; the requirements that rest on it change in this pause's commit, named at pause 3 under \`plain-changed\`; what changes after that commit pause 3 lists by itself; the lines of the thesis and the mechanisms right after that commit, before §9, so that pause 3 shows them under \"Changed since you agreed it\"."
says $C "An answered must-never-break question, and an answered one of the critic's, also one answered as recommended, restates its ViD decision \`human\` under the same id, the first with \`importance: priority\`, its carrier is rewritten"; says $C 'waits for this same question; a second is never opened for one decision.'; gone $C 'names both files'; says $C '**Who may do or see what in the product is a permission:** such a question, and one that makes a check weaker, is asked on its own, with no answer chosen beforehand: `alone` under it in `gaps`, `alone <OQ-id>` where the script writes it;'; gone $C '| the gaps | Writing'
for x in $C skills/vid-init/SKILL.md; do says $x "No message holds a commit's hash. A page's address stands once, where the page is handed over; another file is named only where the person must open or edit it."; done
exit 0
