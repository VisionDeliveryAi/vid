#!/bin/sh
# Purpose: selftest case — ViD's face R4 (0.26.10.29): vid-create-prd presents each sitting exactly as before and
# writes the sitting whether or not a panel is there. A text check, like create-prd-sentences.sh, gated on ViD's own
# skills beside checks/. Convicts unless: the skill, its added face paragraphs (each opening "**The face (0.26.10.29)")
# taken out, is byte for byte the skill of 0.26.10.28.9 (cksum 218076248 41748; a later release that changes the
# skill on purpose sets the new sum here; 0.26.10.29.3 lane A: R1's 7a, R2's "The owner's words", R3's 7b, R4's
# raised questions; lane C: R9's seed with its own headings at the import door, and the standalone hand-back's
# SEED.md; lane B: R6's standalone WSL question; phase 2 lane F: R1's converging reviews, R2's line, R5's second reader, R6's
# record, R7's wait, R8's running passes; 0.26.10.29.4 phase 3 lane I: R1's pass strength in the findings record, in
# "Reviews converge" and "The second reader", and the whole-set review's --arms input; R7's cut feature line; phase 4 lane L:
# R4's size sentence at pauses 2 and 3, no size number before pause 2, and the scorecard's count line scoped;
# 0.26.10.29.6 lane K1: S1's sitting in each pause's own step and consolidation's sitting, S2's items asked on their
# own, recommendations and blanket yes, S4's changed-since section and repairs in two groups, S5's research request,
# S6's priority marks after answers are written, S7's plain words and counted numbers, S10's where to look, S11's wait
# parts and drafts; the join of its lanes: consolidation's section ids as face.sh takes them; 0.26.11.1.2: R3's foreground sentence, R7's rule, R13's numbered parts;
# 0.26.11.1.3: R2's WSL notice in place of the standalone WSL question, its comment naming the version; 0.26.11.2.1: B-14's
# trigger naming init's spec commit and 7a's plugin copy at init);
# the added paragraphs are exactly two, writing the interview and each pause and ending each; and no line of them makes anything depend on a panel being present.
# 0.26.10.29.6 (S1): also convicts unless each of the six skills that owns a sitting of stops 6 to 9 carries the
# `face.sh" write <sitting>` call for each, and names each section id face.sh's table holds for that sitting
# (`section <id>` or `empty <id>`), the ids read from the table in checks/face.sh. Convicts too while face.sh's table holds a
# sitting asking who makes the design (design-who), or a skill writes one: the design conversation draws. Convicts too unless
# the skills say what the script now does (INIT-FIXES-5 F1 to F4): the tidying has a sitting of its own, the yes to the whole
# product asks nothing else, a corrected design is asked by its sitting, and each drawing is named by its link or full path,
# with the word to type and no window or button; and unless the sentences these replaced are gone. Env: CHECKS.
# selftest-reads: the whole tree — every skill
set -eu
F="$CHECKS/../skills/vid-create-prd/SKILL.md"
[ -f "$F" ] || { echo 'needs skills/vid-create-prd/SKILL.md'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "face-r4-skill: $*" >&2; exit 1; }
awk '/^\*\*The face \(0\.26\.10\.29\)/ { skip = 1 } skip && /^$/ { skip = 0; next } !skip { print }' "$F" > "$T/base"
# FB-1 A2: the PRD writer's sentence, five times, word for word, is taken out too; the rest is the skill as before
A2S='Write the rulings as an edits file and apply it with `sh "${CLAUDE_PLUGIN_ROOT}/checks/prd-apply.sh" PRD.md <file>`; never edit the machine blocks by hand or with a script of your own. '
awk -v s="$A2S" 'BEGIN { c = 0 } { l = $0; out = ""; while ((i = index(l, s)) > 0) { out = out substr(l, 1, i - 1); l = substr(l, i + length(s)); c++ } print out l } END { print c > "/dev/stderr" }' "$T/base" > "$T/base2" 2> "$T/a2n"
[ "$(cat "$T/a2n")" = 5 ] || fail "the PRD writer's sentence is not in the skill five times (FB-1 A2)"
# BL-B6 (B-21): the helper sentence's new words, twice, changed on purpose; then the promise-against-mechanism door run in the
# pass table, "Reviews converge" and "The second reader"; the testing strategy's part G: NOTES.md, the notes first, the patterns, every finding judged; SPEC-ON-GITHUB: who is in charge of the spec, Said-by:; SPEC-DETAIL-SPEC: the mode, the list and its score; SPEC-ON-CODEX: the line for Codex, the words saved first, the import door's seed;
# TIDY-UP-LOSES: 7a's questions, once, an amended mechanism's first words, and what to do at its stop; INIT-PHASES R9, R10, R16, R17: the big decisions first, the features and their choices with their reader, pause 2 from the overview, its texts and their commit, one page handed over; then their commit said in vid-view's TEXTS.md; INIT-TRY-FIXES T5: each critical trade-off with its four parts, and the closing at the message's end;
# INIT-FIXES-5 F1: the tidying's sitting of its own, both commits quoting its yes, and the chat only where `face.sh write` wrote nothing
# INIT-FIXES-6: the readers' folder in a PRD made alone, an exception beside its rule, a text held against what was approved, a repair with its effect, each question kept, "As recommended:", the narration's words, at most ten features, what voids no reader
# INIT-FIXES-UNASKED: the critic's findings sorted before the sitting, its questions at pause 2 behind the features, the mark `alone <OQ-id>`, no hash in a message and a page's address once
# PA3-FIXES D1: a message that arrives while ViD works is a remark, no answer; R2, R9: pause 3 lists what is new after pause 2's commit by itself; the size sentence without batches; a judged number compared with a person's judgement
# REQUIRED-STEPS: the script writes each reader's brief, the question put to every requirement, each approval asks for its readings; the critic's findings put off to the features; REVIEW-END: the strength pass ends as its own text says; RUN-FIXES-22: the owner's messages void no reader, said in "The brief as written" too; LAST-FIXES-22, 7: what a changed decision was is what the owner had said, never a draft of ViD's; FINISHED-22, 6: the genus statement written for the contract readers, said in "Pass mechanics" too
[ "$(cksum < "$T/base2" | awk '{ print $1, $2 }')" = '731784908 93452' ] || { cksum < "$T/base2" >&2; fail 'the skill changed beyond its face paragraphs'; }
awk '/^\*\*The face \(0\.26\.10\.29\)/ { on = 1 } on && /^$/ { on = 0 } on' "$F" > "$T/face"
[ "$(grep -c '^\*\*The face (0\.26\.10\.29)' "$F")" = 2 ] || fail 'the face paragraphs are not two'
for c in 'face.sh" write interview' 'face.sh" end interview' 'face.sh" write pause-N' 'face.sh" end pause-N'; do
  tr '\n' ' ' < "$T/face" | grep -qF "$c" || fail "no face instruction '$c'"; done
grep -inE 'if (a|the) panel|when (a|the) panel|unless (a|the) panel|panel (is )?(open|present|shown)' "$T/face" && fail 'a face instruction depends on a panel'
grep -q 'whether or not a panel is there' "$T/face" || fail 'the face instructions do not say they hold with or without a panel'
# 0.26.10.29.6 (S1): the skills that carry a call for the sittings of stops 6 to 9, and the sections they name
S=$CHECKS/../skills
ids() { awk -F'\t' -v s="$1" '$1 == "sitting" { on = ($2 == s); next } on && $1 == "section" && $4 == "session" { print $2 }' "$CHECKS/face.sh"; }
for pair in vid-create-prd:consolidation vid-init:technical vid-init:architecture vid-init:product vid-staging-setup:technical \
    vid-design:design-gaps vid-design:design-lines vid-design:design-approval vid-test-inventory:tests \
    vid-test-inventory:tests-review vid-stage:stages vid-stage:stages-own; do
  k=${pair%%:*}; st=${pair#*:}; K=$S/$k/SKILL.md
  [ -f "$K" ] || fail "no skills/$k/SKILL.md"
  tr '\n' ' ' < "$K" | tr -s ' ' > "$T/flat"
  grep -qF "face.sh\" write $st " "$T/flat" || fail "$k does not write the $st sitting (face.sh\" write $st)"
  n=0; for id in $(ids "$st"); do n=$((n + 1))
    grep -qE "\`(section|empty) $id( |\`)" "$T/flat" || fail "$k does not name the $st sitting's section $id"; done
  [ "$n" -gt 0 ] || fail "face.sh's table holds no section of $st"
done
# INIT-FIXES-5 F1 to F4: the new sentences, and the old ones gone
says() { tr '\n' ' ' < "$S/$1/SKILL.md" | tr -s ' ' | grep -qF -- "$2" || fail "$1 does not say: $2"; }
gone() { ! tr '\n' ' ' < "$S/$1/SKILL.md" | tr -s ' ' | grep -qF -- "$2" || fail "$1 still says: $2"; }
says vid-create-prd 'The owner ratifies 7a and 7b in one sitting of their own, and each of the two commits quotes that yes in its `Owner:` line.'
says vid-create-prd '**Where `face.sh write` says that it wrote nothing,** ask in the chat as below, with the page, item by item.'
says vid-create-prd 'After init (vid-fix) the write writes nothing: ask in the chat, item by item, with the page.'
gone vid-init 'face.sh" write settings'; gone vid-init 'host-settings'; gone vid-create-prd 'A stop the map has passed'; gone vid-create-prd 'as two commits after one diff sitting'
says vid-init '`detail` lines for what ViD settled in the final review, what is still open and which serious risks were accepted'
says vid-init 'What the review still asks is answered before it is written: its message asks nothing else. Give the page first, then ask in the chat; its counts stand on the page alone.'
says vid-design 'After init the script writes nothing and says so in one line: ask in the chat all the same, item by item, with the page.'
says vid-design 'the message names each drawing changed since the last yes by its link or full path'
says vid-design 'give the owner one line per screen drawn, beginning with its own link, or with no canvas its full path, and say once that the product fills in what stands in `{{ }}`.'
says vid-design "The person types \`/vid:vid-design draw\`: in ViD's app (\`VID_APP\` is \`1\`) in the same chat, elsewhere in a new conversation in the project's folder."
says vid-test-inventory '2. give the owner the overview, and beside it the page of the tests: each its link, or its path;'; gone vid-test-inventory 'the one page the script hands over first'
says vid-design 'else it gives the owner the word to type, `reconcile` for ViD, `redraw` for the design, and names no window or button.'
says vid-design 'until "done", each named by its full path.'
gone vid-design 'a design repair the final review sends back'; gone vid-design 'types one word in the other'; gone vid-design 'link and one line per screen drawn'
# no sitting asks who makes the design
awk -F'\t' '$1 == "sitting" && $2 == "design-who" { f = 1 } END { exit !f }' "$CHECKS/face.sh" && fail "face.sh's table still holds the sitting design-who"
for K in "$S"/*/SKILL.md; do tr '\n' ' ' < "$K" | tr -s ' ' | grep -qF 'face.sh" write design-who' && fail "${K#"$S"/} still writes the sitting design-who"; done
exit 0
