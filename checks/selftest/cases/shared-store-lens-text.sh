#!/bin/sh
# Purpose: selftest case — the promise-against-mechanism lens, in the plugin repository: the final review's pass brief holds
# the lens (its question's words, its gate on a seam row carrying `shared:`), its `when:` line names the door run, its
# `receives:` the difference since the last `review: final` line, stripped of findings and review lines, and its delta section
# the first-mark exception; vid-create-prd's "Reviews converge" names the lens's door run and its record's heading, `, run <k>`,
# and "The second reader" its one exception; vid-fix's door, vid-add's ticket-mode paragraph and vid-incorporate's GitHub auto
# paragraph each name the `final:` lines in the review file; vid-add's §2b, vid-fix's (b) and vid-incorporate's develop steps
# each name the lens's run after the door's rows and before any implementation change; vid-incorporate names the
# mechanism-only run. Then, a guard: checks/prd.sh takes a toy PRD holding, under `## Findings`, a second `###` sub-heading
# `promise against mechanism, run 1` with its block and review line (the record's form needs no script). Commits nothing.
# Every failing check is named, then the case fails. In a project ViD's skills are not beside checks/. Env: CHECKS.
# selftest-reads: the files skills/vid-create-prd/passes/final-review.md, skills/vid-create-prd/SKILL.md, skills/vid-fix/SKILL.md, skills/vid-add/SKILL.md, skills/vid-incorporate/SKILL.md, checks/selftest/fixtures/prd-known-good.md — the skill texts and the fixture it reads by name
set -eu
S="$CHECKS/../skills"
FR="$S/vid-create-prd/passes/final-review.md"; CP="$S/vid-create-prd/SKILL.md"; FX="$S/vid-fix/SKILL.md"
AD="$S/vid-add/SKILL.md"; IN="$S/vid-incorporate/SKILL.md"
[ -f "$FR" ] || { echo 'needs skills/vid-create-prd/passes/final-review.md'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
BAD=''
no() { BAD="$BAD
shared-store-lens-text: $*"; }
# part <file> <start> <end>: the lines from the first starting with <start> to the line before the next starting with <end>,
# joined on one line, runs of blanks made one
part() { awk -v s="$2" -v e="$3" 'on && index($0, e) == 1 { exit } !on && index($0, s) == 1 { on = 1 } on { print }' "$1" | tr '\n' ' ' | tr -s ' '; }
# hold <text> <what> <phrase>…: each phrase is in the text, else the miss is named
hold() { _t=$1; _w=$2; shift 2; for _p in "$@"; do printf '%s' "$_t" | grep -qF -- "$_p" || no "$_w does not name: $_p"; done; }
# the pass brief
hold "$(part "$FR" '## The lenses' '## ')" "final-review.md's lens list" 'Promise against mechanism' 'every backing source' 'shared:' \
  'ordering and completeness' 'durability' "crash between two stores' commits" 'DECISIONS.md:D-NNN'
hold "$(grep '^when:' "$FR")" "final-review.md's when: line" 'the door run' 'shared:'
hold "$(grep '^receives:' "$FR")" "final-review.md's receives: line" 'the door run' 'the difference since the last final review' \
  'review: final' 'less every `## Findings` section' 'every `vid-prd-findings` block' 'every `review:` line'
hold "$(part "$FR" '## Delta mode' '## Your')" "final-review.md's delta section" 'what did not change is not re-judged' 'first mark' \
  'every promise crossing that seam'
# vid-create-prd
hold "$(part "$CP" '### Reviews converge' '### ')" "vid-create-prd's Reviews converge" 'promise-against-mechanism door run' \
  '### <date> — promise against mechanism, run <k>'
hold "$(part "$CP" 'The one rule for every fresh review' '- **Round 1')" "vid-create-prd's Reviews converge, its list of reviews" 'promise-against-mechanism door run'
hold "$(part "$CP" '### The second reader' '### ')" "vid-create-prd's The second reader" \
  'The delta reviews of appends keep one reader, except the promise-against-mechanism door runs'
# the review file's final: lines, at each door that drafts
hold "$(part "$FX" '3. **The draft:**' '4. **The ask:**')" "vid-fix's door, step 3" 'finding <ids> | final: <severity> — <evidence>' 'shared:'
hold "$(part "$AD" '**Ticket mode (v0.26.10.25.5, R1).**' '**A design round')" "vid-add's ticket-mode paragraph" 'final:' 'shared:'
hold "$(part "$IN" '### GitHub auto' '### GitHub manual')" "vid-incorporate's GitHub auto paragraph" 'final:' 'shared:' 'mechanism-only'
# develop: after the door's rows, before any implementation change
for x in "$AD|## 2b.|## 3.|vid-add's §2b" "$FX|- (b) ledger test|- (c)|vid-fix's (b)" "$IN|### develop|### GitHub auto|vid-incorporate's develop steps"; do
  f=${x%%|*}; r=${x#*|}; s=${r%%|*}; r=${r#*|}; e=${r%%|*}; w=${r#*|}
  hold "$(part "$f" "$s" "$e")" "$w" 'promise-against-mechanism' 'after the door'"'"'s rows are committed' 'before any implementation change'; done
hold "$(tr '\n' ' ' < "$IN" | tr -s ' ')" 'vid-incorporate' 'a mechanism-only one included'
# the guard: the record's form, through checks/prd.sh as it stands
cd "$T"
awk '/^## Ratifications$/ { print "### 2026-12-09 — final review"; print ""; print "review: final, round 1, 0 findings, read: PRD.md ARCHITECTURE.md DECISIONS.md BASELINE.md INVENTORY.md GRADING-CHECKLIST.md"; print ""
    print "### 2026-12-09 — promise against mechanism, run 1"; print ""; print "```vid-prd-findings"
    print "F-90 | final | blocking | REQ-010, DECISIONS.md:D-012 | repaired | evidence: the read named for the promise covers one of its two sources"; print "```"; print ""
    print "review: final, round 1, 1 finding, read: PRD.md ARCHITECTURE.md DECISIONS.md INVENTORY.md"; print "" } { print }' \
  "$CHECKS/selftest/fixtures/prd-known-good.md" > PRD.md
grep -q '^### 2026-12-09 — promise against mechanism, run 1$' PRD.md || no 'the toy PRD lacks the lens heading'
sh "$CHECKS/prd.sh" PRD.md > out.txt 2>&1 || no "checks/prd.sh refused the lens's record: $(grep -m 3 GAP out.txt | tr '\n' ' ')"
[ -z "$BAD" ] || { printf '%s\n' "$BAD" >&2; exit 1; }
echo 'shared-store-lens-text: ok'
