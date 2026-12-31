#!/bin/sh
# Purpose: selftest case — the owner's word that a part needs a technical design, the vid-tech-design skill's text. Its rule is the text that
# was tried, word for word (its hash, the last paragraph with it); the word is enough, recorded first and by hand; the line kept in BASELINE.md, by when it is said;
# local develop keeps a hint alone; the one message and, where a ticket is out, the one question, both before any work on the design; the stop message of each GitHub mode, the go
# that follows and `go-owed`. Every caller names the part in one same sentence and holds nothing of its work; vid-plan's commits take the
# kept line; vid-next says each go-owed with its move. The three messages, a step's name put in, pass the message's word check
# (`writer.sh words`). And vid-design's own rules on the drawings an owner brings. Reads skills/: skipped in a project's layout. Env: CHECKS.
# selftest-reads: the files skills/vid-tech-design/SKILL.md, skills/vid-init/SKILL.md, skills/vid-plan/SKILL.md, skills/vid-add/SKILL.md, skills/vid-incorporate/SKILL.md, skills/vid-stage/SKILL.md, skills/vid-next/SKILL.md, skills/vid-design/SKILL.md, skills/vid-design/passes/consistency.md — the skill texts it reads by name
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-plan" ] || { echo 'design-owner-text: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "design-owner-text: $*" >&2; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
[ -f "$S/vid-tech-design/SKILL.md" ] || fail 'there is no vid-tech-design skill'
awk '$0 == "## The owner'"'"'s word" { on = 1; next } on && /^## / { exit } on' "$S/vid-tech-design/SKILL.md" > "$T/pt"; [ -s "$T/pt" ] || fail "the skill has no part The owner's word"
# the rule: from its first line to the kept line's
awk '/^The owner says a sentence/ { on = 1 } on { print } /^The step is the first of them/ { exit }' "$T/pt" > "$T/rule"
H=$(if command -v shasum > /dev/null 2>&1; then shasum -a 256; else sha256sum; fi < "$T/rule" | cut -d' ' -f1)
[ "$H" = 1eee68d728f9a07f39f2c238e8b11e03ff7f84123f985935ca8848d7e80e4efe ] || fail "the rule is not the text that was tried ($H)"
one "$T/pt" > "$T/p"
for p in 'designs read --hand <file>' 'ViD never drops it and never argues it' 'said again as <the new k>' "end the older one's wait the same way" 'Kept as a line, it is worked out only once the plan has marked it' 'answer draft:<n> no' 'vid-init works, from the architecture question to the stage cut' 'the line, in the same draft or commit' "until vid-plan's own commits" 'In local develop the line is kept as a hint' 'no mark, no command of this skill' \
  'Noted: "<the step'"'"'s name>" gets a technical design.' 'It and what builds on it wait until you have said yes to the design' 'Nothing waits by itself' 'I kept your words' 'Say "build it without" to take this back' '`design-due`' 'unless the owner says the team does it' 'the line is taken out' \
  'published in `.vid/tw/log`' '`.vid/decide/merges`' 'Should it stop until the design is settled, or go on?' '**Tell the owner** straight after, before anything else is done for it' 'then, in the same message and before any work on the design, ask one question' 'once that message is out' 'With no answer it goes on' 'No ticket is withdrawn for a design' 'neither answered nor passed to the owner while a mark of its step is not settled' 'answer <n>:<k> --by RM' '`go-owed <n>`' 'Nothing is reopened'; do
  grep -qF -- "$p" "$T/p" || fail "the owner's word lacks: $p"; done
# the callers
W='The owner says that a part needs a technical design: the `vid-tech-design` skill, "The owner'"'"'s word".'
for k in vid-init vid-plan vid-add vid-incorporate vid-stage vid-next; do one "$S/$k/SKILL.md" > "$T/k"; [ "$(grep -oF -- "$W" "$T/k" | grep -c .)" = 1 ] || fail "$k does not name the part, once, in the one sentence"
  ! grep -qE 'designs read|Needs a technical design:' "$T/k" || fail "$k holds the part's own work"; done
one "$S/vid-plan/SKILL.md" | grep -qF "A line this sitting put in BASELINE.md's Owner hints goes in the first of them, beside INVENTORY.md, or alone where the plan added no row" || fail "vid-plan's commits leave the kept line out"
one "$S/vid-next/SKILL.md" > "$T/k"; grep -qF 'Each `go-owed <n>` that' "$T/k" && grep -qF '`tell "#<n>" go`' "$T/k" || fail 'vid-next does not say go-owed with its move'
# the messages
awk '/^  > (Stop the work|The way <the part>)/ { print substr($0, 5) }' "$T/pt" > "$T/ms"; [ "$(grep -c . "$T/ms")" = 3 ] || fail 'the skill does not hold the two stop messages and the go'
grep -q 'Post one question here that asks whether the work may go on, with the blocked label, and wait for its answer\.$' "$T/ms" && grep -q 'We tell you here when it may go on\.$' "$T/ms" || fail 'a stop message is not its mode'"'"'s'
HOME=$T/home; export HOME; mkdir -p "$HOME"; . "$CHECKS/selftest/fixtures/tw-toy.sh"; tw_toy "$T/toy" > "$T/o" 2>&1 || { cat "$T/o" >&2; fail 'the toy could not be made'; }
i=0; while IFS= read -r l; do i=$((i + 1)); printf '%s\n' "$l" | sed 's/<the part>/the import of the feeds, first part/g' > "$T/m$i"; ! grep -q '[<>]' "$T/m$i" || fail "message $i keeps a place to fill"
  sh "$CHECKS/writer.sh" words "$T/m$i" > "$T/o" 2>&1 || { cat "$T/m$i" "$T/o" >&2; fail "message $i is refused by the word check"; }; done < "$T/ms"
# the owner's drawings (INIT-FIXES-6, part 3): what one can do there is asked about before it is left out, the list of changes is
# committed with them, and an action whose result no row gives is a line, in the skill and in its reader's brief alike
one "$S/vid-design/SKILL.md" > "$T/k"; for p in 'Where they ask ViD to adapt it, what a person can do in their drawings, given by no requirement and struck by no answer, is a `design-only` gap (§3) before it is left out; the list of changes is `design/CHANGES.md`, committed with the drawings.' \
  'That line is an item of the `design-gaps` sitting'"'"'s `design-only`, not of `design-lines`' 'Adopt it is `design wins`, with a new requirement, Drop it `PRD wins`' 'an action no row explains, `design-gaps`)' 'and a number after it where a marker has more than one row'; do grep -qF -- "$p" "$T/k" || fail "vid-design lacks: $p"; done
one "$S/vid-design/passes/consistency.md" > "$T/c"; for f in "$T/k" "$T/c"; do
  grep -qF 'A canvas supplying a detail the PRD does not state is not a disagreement**, except an action whose result no row gives' "$f" && grep -qF 'all the effective rows' "$f" && grep -qF '`<marker> · none · canvas says … · no row`' "$f" || fail "an action no row explains is no line in $f"; done
# where the design conversation is, vid-design alone says: ViD's app holds it in the same chat
one "$S/vid-init/SKILL.md" > "$T/k"; [ "$(grep -oF 'the design conversation, opened as vid-design §2 says' "$T/k" | grep -c .)" = 2 ] && ! grep -qF 'second conversation' "$T/k" || fail 'vid-init still speaks of a second conversation'
# the join lets the list of changes be, beside the screens and in a pack without the folder screens
mkdir -p "$T/d/design/screens"; cd "$T/d"; printf '# brief\n```vid-design-manifest\nP01 | default | REQ-001\n```\n' > DESIGN-BRIEF.md; printf '<!-- @screen P01 state=default reqs=REQ-001 -->\n<section>{{ title }}</section>\n' > design/screens/p01.html
printf '# What changed\n\n- <!-- @screen P09 state=x reqs=REQ-009 --> the button Reject is gone\n' > design/CHANGES.md
sh "$CHECKS/design-join.sh" > "$T/o" 2>&1 || { cat "$T/o" >&2; fail 'the join stops at design/CHANGES.md'; }; mv design/screens/p01.html design/; rmdir design/screens; sh "$CHECKS/design-join.sh" > "$T/o" 2>&1 || { cat "$T/o" >&2; fail 'the join of a flat pack stops at design/CHANGES.md'; }
echo 'design-owner-text: ok'
