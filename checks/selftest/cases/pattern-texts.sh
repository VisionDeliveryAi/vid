#!/bin/sh
# Purpose: selftest case — the texts of the requirements' patterns and review (testing strategy, G). templates/PATTERNS.md is the
# one home of the eleven patterns (its table's head and its eleven rows in no other skill or template) with its three guards,
# named by the texts that use it: vid-create-prd's item authoring, the whole-set review and the writer of criteria's text (that one once
# skills/vid-criteria is there). vid-create-prd §6 opens with the five points, notes before patterns; a question gives an
# example the answers differ on (§1, §8); the review's "Three questions more" holds A, B and C and never takes NOTES.md; "The
# findings record" holds the four questions and the three ends. Each is planted out of a copy and the check convicts it. A
# project keeps no skills: skipped there. Env: CHECKS.
# selftest-reads: the whole tree — skills/ and templates/, for a second copy of the table; and the texts named above
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/skills" ] && [ -d "$R/templates" ] || exit 77
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; fail() { echo "pattern-texts: $*" >&2; exit 1; }
flat() { sed 's/^[[:space:]]*>[[:space:]]*//' | tr '\n' ' ' | tr -s ' '; }
# sec <heading> <file>: that heading's section, up to the next heading of its level or above
sec() { awk -v h="$1" '$0 == h { on = 1; match(h, /^#+/); n = RLENGTH; next } on && match($0, /^#+ /) && RLENGTH - 1 <= n { exit } on' "$2" | flat; }
# look <root>: one line for each thing that does not hold
look() { P=$1/templates/PATTERNS.md; S=$1/skills/vid-create-prd/SKILL.md; W=$1/skills/vid-create-prd/passes/whole-set-review.md
  has() { printf '%s' "$2" | grep -qF -- "$3" || echo "$1 lacks: $3"; }
  [ -f "$P" ] || { echo 'no templates/PATTERNS.md'; return 0; }
  grep -qxF '| Pattern | Example | Step 2 asks | Step 4: the recipe |' "$P" || echo 'the table has not its columns'
  for k in 'Always, never, only, every' 'When' 'While' 'If' 'Where' 'Who may' 'Within, before, after' 'Several conditions' 'The life of a thing' 'A measured limit' 'The same result'; do
    [ "$(grep -cF "| **$k**" "$P")" = 1 ] || echo "the table has not one row for: $k"; _o=$(grep -rlF "| **$k**" "$1/skills" "$1/templates" | grep -vxF "$P" || :); [ -z "$_o" ] || echo "the table is copied: $_o"; done
  _p=$(flat < "$P"); has 'PATTERNS.md' "$_p" 'Notes come first'; has 'PATTERNS.md' "$_p" '"No pattern" is a full answer'; has 'PATTERNS.md' "$_p" "compares with the owner's words"
  _6=$(sec "$(grep -m1 '^### 6\. Item authoring' "$S")" "$S"); for k in '**Notes first,**' 'templates/PATTERNS.md' 'The requirement says only what the owner decides' 'One thought a sentence' 'What ViD decides itself goes into the item' 'NOTES.md' '`table:`'; do has '§6' "$_6" "$k"; done
  printf '%s' "$_6" | awk '{ a = index($0, "**Notes first,**"); b = index($0, "templates/PATTERNS.md"); exit !(a && b && a < b) }' || echo '§6 opens the patterns before the notes'
  for h in '### 1. ' '### 8. '; do _h=$(grep -m1 "^$h" "$S"); has "$_h" "$(sec "$_h" "$S")" 'one example on which the answers differ'; has "$_h" "$(sec "$_h" "$S")" 'two reasonable products would differ for the user'; done
  _w=$(sec '## Three questions more' "$W"); has 'the review' "$_w" 'A. **The form.**'; has 'the review' "$_w" 'B. **Two rules that meet.**'; has 'the review' "$_w" 'C. **Each goal:**'
  has 'the review' "$_w" 'templates/PATTERNS.md'; has 'the review' "$_w" 'never NOTES.md'; has 'the review' "$_w" 'in mode delta for the goals the delta serves'
  _f=$(awk '/The findings record/ && /^#|^\*\*The findings record/ { on = 1 } on' "$S" | flat); has 'the findings record' "$_f" '**Every finding is judged,**'
  for k in 'is it true; is it still true beside the rulings and the other texts; what goes wrong if we do nothing; is the repair the smallest, and in the right place?' 'taken, taken differently or not taken' 'the owner sees those not taken, in one list'; do has 'the findings record' "$_f" "$k"; done
  C=$1/skills/vid-criteria; [ ! -d "$C" ] || grep -rqF 'templates/PATTERNS.md' "$C" || echo 'the writer of criteria does not name templates/PATTERNS.md'; }
look "$R" > "$T/o"; [ ! -s "$T/o" ] || fail "$(head -n 4 "$T/o")"
# each planted out, and convicted
plant() { rm -rf "$T/c"; mkdir -p "$T/c"; cp -R "$R/skills" "$R/templates" "$T/c/"; F=$T/c/$1; perl -0pi -e "$2" "$F"; ! cmp -s "$F" "$R/$1" || fail "the plant did not bite: $2"; look "$T/c" > "$T/o"; grep -qF -- "$3" "$T/o" || fail "not convicted: $3"; }
SK=skills/vid-create-prd/SKILL.md; WS=skills/vid-create-prd/passes/whole-set-review.md
plant templates/PATTERNS.md 's/\| \*\*While\*\*[^\n]*\n//' 'not one row for: While'
plant templates/PATTERNS.md 's/Notes come first/Notes/' 'PATTERNS.md lacks: Notes come first'
plant templates/PATTERNS.md 's/"No pattern" is a full\s+answer/x/' 'is a full answer'
plant templates/PATTERNS.md 's/compares with\s+the\s+owner/looks at the owner/' "compares with the owner's words"
plant "$SK" 's/\*\*Notes first,\*\*/**Then,**/' '§6 lacks: **Notes first,**'
plant "$SK" 's/templates\/PATTERNS\.md/the patterns/g' '§6 lacks: templates/PATTERNS.md'
plant "$SK" 's/one\s+example\s+on\s+which\s+the\s+answers\s+differ/an example/' 'one example on which the answers differ'
plant "$SK" 's/is\s+it\s+still\s+true\s+beside/is it beside/' 'the findings record lacks: is it true'
plant "$WS" 's/A\. \*\*The form\.\*\*/A./' 'the review lacks: A. **The form.**'; plant "$WS" 's/B\. \*\*Two rules that meet\.\*\*/B./' 'the review lacks: B.'; plant "$WS" 's/C\. \*\*Each goal:\*\*/C./' 'the review lacks: C.'
plant "$WS" 's/templates\/PATTERNS\.md/the patterns/g' 'the review lacks: templates/PATTERNS.md'; plant "$WS" 's/never\s+NOTES\.md/and NOTES.md/' 'the review lacks: never NOTES.md'
plant "$WS" 's/\z/\n| **While** a state lasts | x | y | z |\n/' 'the table is copied'
exit 0
