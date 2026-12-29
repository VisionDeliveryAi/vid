#!/bin/sh
# Purpose: selftest case — the tidy-up of the requirements loses nothing and doubles nothing (TIDY-UP-LOSES). R1: a section below
# `## Items` that checks/prd-consolidate.sh does not write ends the run by name, nothing written: an unknown one at the end, one
# between ViD's five, `## Mechanisms`, one that holds a new answer, a heading quoted in an append; moved or indented as the line
# says, the run is green and the words are kept. R2: a question in the thesis, the prose of Items, Findings, Appends before its
# first part or the comment that is kept stays there, once; one in the seed goes under `## Open decisions`; `prd-apply.sh resolve`
# finds the one that stayed. R3: a source above with a heading of ViD's five is not copied, and `prd-apply.sh append`, `findings`
# and `ratified` write into the real section below. R4: the remark "No open decisions" stands once, with the template's comment and
# without, goes when a question is appended, and never stands beside an open one. R5: the history keeps an amended mechanism's first
# words, the amendment being all there is to keep. An answer amended in the base, with nothing else to keep: the history holds the row it replaces. Each run a second time changes nothing. Three PRDs with none of these give the
# same bytes each time, PRD.md, SEED.md, the history and the arm ledger. Env: CHECKS.
# selftest-reads: the files checks/prd-consolidate.sh, checks/prd-apply.sh, checks/prd.sh, checks/selftest/fixtures/prd-known-good.md, checks/selftest/fixtures/prd-094-good.md — the two writers, their court and the fixtures it reads by name
set -eu
S=$CHECKS/prd-consolidate.sh; FX=$CHECKS/selftest/fixtures; K=$FX/prd-known-good.md
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
bad=0; no() { echo "prd-consolidate-keeps: $*" >&2; bad=1; }
# the appends amend no row, so that a source with an `## Appends` of its own passes prd.sh
awk '/^## Appends$/ { exit } { print }' "$K" > in.md
printf '## Appends\n\n<!-- what came after the ratification -->\n\n### 2026-08-28 (owner remark)\n\nThe first readers are roofers.\n' >> in.md
court() { sh "$CHECKS/prd.sh" "$1/PRD.md" > out 2>&1 || { cat out >&2; no "$1: the input does not pass prd.sh"; return 1; }; }
# run <folder>: the court passes the PRD there, the tidy-up takes it, and a second run a day later changes nothing
run() { court "$1" || return 1
  sh "$S" "$1/PRD.md" --date 2026-09-21 > "$1.out" 2>&1 || { cat "$1.out" >&2; no "$1: refused"; return 1; }; again "$1"; }
again() { cp "$1/PRD.md" first; sh "$S" "$1/PRD.md" --date 2026-09-23 > out 2>&1 || { cat out >&2; no "$1: the second run is refused"; return 1; }
  cmp -s first "$1/PRD.md" && [ ! -f "$1/PRD-HISTORY-2026-09-23.md" ] || { diff first "$1/PRD.md" | head -n 6 >&2; no "$1: a second run changes its output"; }; }
# put <folder> <line> <text>: in.md with the text before the line given
put() { mkdir "$1"; W=$3 awk -v l="$2" '$0 == l { print ENVIRON["W"] "\n" } { print }' in.md > "$1/PRD.md"; }
once() { [ "$(grep -cF "$2" "$1/PRD.md")" = 1 ] || no "$1: PRD.md holds \"$2\" $(grep -cF "$2" "$1/PRD.md") times, not once"; }
sec() { awk -v h="## $2" '/^## / { on = ($0 == h) } on' "$1/PRD.md"; }

# --- R1: a section below the requirements stops the run
stops() { court "$1" || return 0; cp "$1/PRD.md" first
  if sh "$S" "$1/PRD.md" --date 2026-09-21 > out 2>&1; then no "$1: '$2' stands below the requirements and the run went on"; return 0; fi
  grep -qF "\`$2\` stands below the requirements and would be lost." out || { cat out >&2; no "$1: the refusal does not name '$2'"; }
  cmp -s first "$1/PRD.md" && [ "$(ls -A "$1")" = PRD.md ] || no "$1: the refused run wrote something"; }
W1='## Words of my own

The roofers come first.'
mkdir end; { cat in.md; printf '\n%s\n' "$W1"; } > end/PRD.md; stops end '## Words of my own'
put between '## Findings' "$W1"; stops between '## Words of my own'
put up '## Items' "$W1"; run up && once up 'The roofers come first.'
mkdir two; { cat between/PRD.md; printf '\n## A second one\n\nText.\n'; } > two/PRD.md; stops two '## Words of my own'; stops two '## A second one'
mkdir mech; awk '/^## / { mv = ($0 == "## Mechanisms") } mv { u = u $0 "\n"; next } $0 == "## Findings" { printf "%s", u } { print }' in.md > mech/PRD.md
cmp -s in.md mech/PRD.md && exit 1; stops mech '## Mechanisms'
A10='```vid-prd-answers
A-010 | human | 2026-08-30 | Q: who reads first? | A: roofers read first | settles: REQ-001
```'
put answer '## Ratifications' "## Late answers

$A10"; stops answer '## Late answers'
mkdir answer-up; { cat in.md; printf '\n### Late answers\n\n%s\n' "$A10"; } > answer-up/PRD.md
run answer-up && { once answer-up 'A-010 | human | 2026-08-30 | Q: who reads first? | A: roofers read first'; grep -q 'Q: who reads first?' answer-up/PRD-HISTORY-2026-09-21.md || no 'answer-up: the history lost the words'; }
mkdir quote; { cat in.md; printf '\nThe brief says:\n\n## Thesis\n\nand no more.\n\n### 2026-08-29 (owner remark)\n\nThe last words.\n'; } > quote/PRD.md; stops quote '## Thesis'
mkdir quote-in; sed '/^The brief says:$/,$s/^## Thesis$/    &/' quote/PRD.md > quote-in/PRD.md
run quote-in && { sed -n '/^## Appends$/,$p' quote-in/PRD-HISTORY-2026-09-21.md | grep -qx 'The last words.' || no 'quote-in: the history lost what follows the quoted heading'; }

# --- R2: a question is written under ## Open decisions only when the text around it leaves PRD.md
Q='VID-QUESTION: (OQ-9) Do roofers want one digest a week?'
stays() { run "$1" || return 0; once "$1" "$Q"; ! sec "$1" 'Open decisions' | grep -qF "$Q" || no "$1: the question was carried to ## Open decisions"
  grep -q 'carriers open=2 resolved=1 ' "$1.out" || no "$1: the count does not hold the question that stays"; }
put thesis '### Primary users' "$Q"; stays thesis
mkdir items; W=$Q awk '{ print } $0 == "## Items" { print "\n" ENVIRON["W"] }' in.md > items/PRD.md; stays items
put findings '## Ratifications' "$Q"; stays findings
put appends '### 2026-08-28 (owner remark)' "$Q"; stays appends
put seed '## Thesis' "$Q"
run seed && { once seed "$Q"; sec seed 'Open decisions' | grep -qxF "$Q" || no 'seed: the question of the seed is not under ## Open decisions'; grep -qxF "$Q" seed/SEED.md || no 'seed: SEED.md lost it'; }
mkdir comment; W=$Q awk '{ print } $0 == "## Open decisions" { print "\n<!-- what is asked\n" ENVIRON["W"] "\n-->" }' in.md > comment/PRD.md
run comment && { once comment "$Q"; grep -q 'carriers open=2 resolved=1 ' comment.out || no 'comment: the count does not hold the question in the comment'; }
printf 'append "owner answer"\nrow A-010 | human | 2026-09-24 | Q: one digest a week? | A: no | settles: REQ-001\nend\nresolve OQ-9 A-010\n' > e
sh "$CHECKS/prd-apply.sh" thesis/PRD.md e --date 2026-09-24 > out 2>&1 || { cat out >&2; no 'thesis: resolve is refused'; }
once thesis 'RESOLVED: (OQ-9) A-010 — Do roofers want one digest a week?'

# --- R3: the five are read below the requirements, by both writers
source_of() { awk -v h="$1" '/^## Thesis$/ { print "## Sources\n\nThe brief, word for word:\n\n## " h "\n\nTwo of three readers left.\n" } { print }' "$2"; }
above() { awk '/^## Items$/ { exit } /^## Sources$/ { on = 1 } on' "$1"; }
for n in 'Answer ledger' 'Open decisions' Findings Ratifications Appends; do
  d=source-$(printf '%s' "$n" | tr ' ' -); mkdir "$d"; source_of "$n" in.md > "$d/PRD.md"; want=$(above "$d/PRD.md")
  run "$d" || continue
  once "$d" 'Two of three readers left.'; [ "$(above "$d/PRD.md")" = "$want" ] || no "$d: the source is not where and as it stood"
done
F6='F-06 | review | advisory | REQ-001 | noted | evidence: no hour is named'
printf 'append "owner answer"\nrow A-010 | human | 2026-08-30 | Q: who reads first? | A: roofers | settles: REQ-001\nend\n' > e-Appends
printf 'findings "2026-08-30 — a look"\nrow %s\nend\n' "$F6" > e-Findings; printf 'ratified a look 4444444\n' > e-Ratifications
for n in Appends Findings Ratifications; do
  cp in.md plain.md; source_of "$n" in.md > src.md
  for f in plain.md src.md; do sh "$CHECKS/prd-apply.sh" "$f" "e-$n" --date 2026-08-30 > out 2>&1 || { cat out >&2; no "apply $n: $f is refused"; }; done
  ! cmp -s in.md plain.md || no "apply $n: nothing was written"
  source_of "$n" plain.md | cmp -s - src.md || { source_of "$n" plain.md | diff - src.md | head -n 8 >&2; no "apply $n: with a source that has '## $n', the real section below is not the one written"; }
done

# --- R4: the remark is the script's own
R='<!-- No open decisions. -->'
none() { sed '/^REQ-020 /d; /^VID-QUESTION: /d; /^RESOLVED: /d; s/routed OQ-1/accepted A-002/; s/routed OQ-2/accepted A-005/' in.md; }
C='<!-- Blocking product questions, each with a carrier id:
     `VID-QUESTION: (OQ-1) …`. The literal token
     `VID-QUESTION:` is what is counted. -->'
mkdir none none-comment none-else; none > none/PRD.md
none | C=$C awk '{ print } $0 == "## Open decisions" { print "\n" ENVIRON["C"] }' > none-comment/PRD.md
none | W=$Q awk '$0 == "### Primary users" { print ENVIRON["W"] "\n" } { print }' > none-else/PRD.md
printf 'append "owner question"\ncarrier %s\nend\n' "$Q" > e
for d in none none-comment; do
  run "$d" || continue
  once "$d" "$R"; [ "$d" = none ] || once "$d" 'Blocking product questions'
  sh "$CHECKS/prd-apply.sh" "$d/PRD.md" e --date 2026-09-22 > out 2>&1 || { cat out >&2; no "$d: the question is refused"; }
  sh "$S" "$d/PRD.md" --date 2026-09-22 > out 2>&1 || { cat out >&2; no "$d: refused with the question"; }
  once "$d" "$Q"; ! grep -qxF "$R" "$d/PRD.md" || no "$d: the remark stands beside an open question"
  [ "$d" = none ] || once "$d" 'Blocking product questions'
  again "$d"
done
run none-else && { once none-else "$Q"; ! grep -qxF "$R" none-else/PRD.md || no 'none-else: the remark stands though a question is open elsewhere'; }

# --- R5: an amended mechanism's first words, with nothing else to keep
mkdir first-words; cp in.md first-words/PRD.md
if run first-words; then
  printf 'append "owner answer"\nrow MECH-01 AMENDED | G1 | Feeds are read every hour. | stated: answer A-001\nend\n' > e
  sh "$CHECKS/prd-apply.sh" first-words/PRD.md e --date 2026-09-22 > out 2>&1 || { cat out >&2; no 'first-words: the amendment is refused'; }
  sh "$S" first-words/PRD.md --date 2026-09-22 > out 2>&1 || { cat out >&2; no 'first-words: refused'; }
  H=first-words/PRD-HISTORY-2026-09-22.md
  grep -q '^MECH-01 | G1 | Feeds are polled on a schedule' "$H" || no "first-words: the mechanism's first words are in no file"
  [ "$(grep '^## ' "$H" | tr '\n' ',')" = '## Base — Items as ratified,## Base — Answer ledger as ratified,## Base — Open decisions as ratified,## Base — Mechanisms as ratified,## Appends,' ] || no 'first-words: the blocks do not stand between the open decisions and the appends'
  grep -q '^## Base — Mechanisms' first-words/PRD-HISTORY-2026-09-21.md && no 'first-words: a history with no amended mechanism holds the blocks'
  again first-words
fi

# --- an answer amended in the base, no append: the replaced row is in the history (INIT-FIXES-6 part 6)
mkdir amended; awk '/^## Appends$/ { print; exit } { print } /^A-001 \|/ { r = $0; sub(/^A-001/, "A-001 AMENDED", r); sub(/\| A: /, "| A: once more, ", r); print r }' "$K" > amended/PRD.md
if run amended; then grep -q '^A-001 | .*| A: once more, ' amended/PRD.md || no 'amended: the later answer does not stand'
  OLD=$(grep '^A-001 |' "$K"); grep -qF -- "$OLD" amended/PRD-HISTORY-2026-09-21.md 2>/dev/null || no 'amended: the replaced answer is in no file'; fi

# --- nothing amended and no append, yet the tidying changes the document: it is kept as it was, since face.sh knows a tidied PRD by its history
mkdir plain; awk '/^## Appends$/ { print; exit } { print }' "$FX/prd-094-good.md" > plain/PRD.md
if run plain; then [ -f plain/PRD-HISTORY-2026-09-21.md ] || no 'plain: a tidied PRD has no history'; fi

# --- none of the five: the same bytes each time
awk '/^## Open decisions$/ { print; print "\n<!-- the open questions, VID-QUESTION: (OQ-n) each -->"; next }
  /^VID-QUESTION: \(OQ-1\)/ { print "VID-QUESTION: (OQ-1) Should the send hour be configurable,\n  and if so what is the default hour?\n\nThe owner reads this on Monday."; next } { print }' "$FX/prd-094-good.md" > third.md
same() { mkdir "$1"; cp "$2" "$1/PRD.md"; run "$1" || return 0
  c=$(cat "$1/PRD.md" "$1/SEED.md" "$1/PRD-HISTORY-2026-09-21.md" "$1/.vid/consolidation-arms-2026-09-21.md" | cksum); [ "$c" = "$3" ] || no "$1: other bytes than before: $c"; }
same known-good "$K" '33624080 17814'; same good-094 "$FX/prd-094-good.md" '3705615837 20375'; same third third.md '1803822544 20492'
[ "$bad" = 1 ] || echo 'prd-consolidate-keeps: ok'
exit $bad
