#!/bin/sh
# Purpose: selftest case — the skills' text comes with the step (SPEC-ON-CODEX R6). Each heading in face.sh's table stands once in its
# skill; for every sitting, within an init and outside one, no call prints over 200 lines, each part but the last names the command of the
# next, and the parts joined are the skills' sections, the same in Codex, whose first line names CODEX.md; it needs no .vid/. `end` prints
# the first part, also of a sitting whose stop the map has passed; the first `write` prints "Every pause" and the sitting's section, the
# second not, and a draft not. A SEED.md the approval's commit left out is named, a committed one not. Env: CHECKS.
# selftest-reads: the files checks/face.sh, skills/vid-create-prd/SKILL.md, skills/vid-init/SKILL.md, skills/vid-test-inventory/SKILL.md, skills/vid-design/SKILL.md, skills/vid-stage/SKILL.md — the table and the texts it prints
set -eu
unset CODEX_THREAD_ID CLAUDECODE CLAUDE_CODE_SESSION_ID GIT_DIR GIT_INDEX_FILE 2>/dev/null || true
R=$(cd "$CHECKS/.." && pwd -P); [ -f "$R/skills/vid-create-prd/SKILL.md" ] || { echo 'the skills are not beside checks/'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "face-steps: $*" >&2; head -n 5 "$T/out" >&2 2>/dev/null; exit 1; }
F=$CHECKS/face.sh
sed -n '/^stepstable()/,/^EOF$/p' "$F" | grep "^\(after\|own\)	" | awk -F'\t' '{ n = split($5, h, "|"); for (i = 1; i <= n; i++) print $1 "\t" $2 "\t" $3 "\t" $4 "\t" h[i] }' > tab
[ "$(wc -l < tab)" -gt 40 ] || fail 'the table is not read'
while IFS='	' read -r k s m q h; do [ "$h" = '*' ] && { [ -f "$R/skills/$q/SKILL.md" ] || fail "no skill $q"; continue; }
  [ "$(H=$h awk 'index($0, ENVIRON["H"]) == 1 { n++ } END { print n + 0 }' "$R/skills/$q/SKILL.md")" = 1 ] || fail "'$h' does not stand once in $q ($k $s)"; done < tab
sec() { H=$2 awk 'index($0, ENVIRON["H"]) == 1 { on = 1; print; next } on && /^###? / { exit } on' "$R/skills/$1/SKILL.md"; }
all() { : > got; p=1; while :; do sh "$F" steps "$1" "$p" > out 2>&1 || fail "steps $1 $p failed"; [ "$(wc -l < out)" -le 200 ] || fail "steps $1 $p prints $(wc -l < out) lines"
    grep -v '^steps: ' out >> got || :; grep -q "^steps: end of part $p of .* run it before you go on: sh \".*/face.sh\" steps $1 $((p + 1))\$" out || break; p=$((p + 1)); done
  tail -n 1 out | grep -q "^steps: \(end of part $p of $p\|then read .*\|nothing is printed\)" || fail "steps $1: the last part does not say it is"; }
one() { all "$1"; : > want; [ "$2" = after ] || sec vid-create-prd '**Every pause, ' > want
  while IFS='	' read -r k s m q h; do [ "$k $s" = "$2 ${1#own:}" ] && { [ "$m" = any ] || [ "$m" = "$3" ]; } && [ "$h" != '*' ] || continue; sec "$q" "$h" >> want; done < tab
  cmp -s want got || fail "steps $1 ($3): the parts joined are not the sections"; }
S=$(sed -n 's/^sitting	\([^	]*\)	.*/\1/p' "$F")
for si in $S; do one "$si" after else; one "own:$si" own else; done; [ ! -e .vid ] || fail 'steps made .vid/'
. "$CHECKS/selftest/fixtures/face.sh"
all design-gaps; grep -q '^## 3\. ' got && grep -q '^## 4\. ' got || fail "after the design's gaps, the approval's own section does not come (PA3-FIXES R6)"
echo 'stage name=init state=start session=x at=2026-01-01T00:00:00Z' > .vid/metrics-events; for si in $S; do one "$si" after init; done
cp got g1; CODEX_THREAD_ID=th1 sh "$F" steps pause-1 > cx; sh "$F" steps pause-1 > cc; [ "$(sed -n 1p cx)" = "steps: read $R/skills/CODEX.md whole first, if you do not have it in full" ] && sed 1d cx | cmp -s - cc || fail 'in Codex the text is another, or the first line does not name CODEX.md'
if sh "$F" steps pause-1 9 > out 2>&1 || sh "$F" steps nonesuch > out 2>&1; then fail 'a part or a sitting that is not there'; fi
# write and end; pages.sh beside them makes pages as ever
W() { CLAUDE_CODE_SESSION_ID=sess-A sh "$F" "$@" > out 2>&1 || fail "$1 $2 failed"; }
W draft pause-1 lines.pause-1; ! grep -q '^steps: ' out || fail 'a draft prints the steps'
W write pause-1 lines.pause-1; grep -qF '**Every pause, ' out && grep -q '^### 5\. ' out || fail 'the first writing does not print how the sitting goes'
W write pause-1 lines.pause-1; ! grep -q '^steps: ' out || fail 'the second writing prints it again'
W end pause-1; grep -q '^### 6\. ' out && grep -q '^steps: end of part 1 of 2' out || fail 'the end does not print what follows'
W end interview; grep -q '^### 2\. ' out || fail 'the end of a sitting the map has passed prints nothing'
# the words left out of the commit
awk 'NR == 1 { print; print "Seed: SEED.md (sha256 0)"; next } { print }' PRD.md > p; cat p > PRD.md; echo 'I want.' > SEED.md; git add PRD.md; git commit -qm one
sh "$F" steps pause-1 > out; grep -q '^steps: SEED.md, .* is not in the commit' out || fail 'a seed left out of the commit is not named'
git add SEED.md; git commit -qm two; sh "$F" steps pause-1 > out; ! grep -q 'not in the commit' out || fail 'a committed seed is named'
echo 'face-steps: ok'
