#!/bin/sh
# Purpose: selftest case — `/vid grade --mistakes` (the testing strategy, part P), checks/grade.sh and review.sh on the toys and the fake
# gh. In GitHub auto the ask posted holds the known mistakes of the plugin's seed/mistakes.md and the project's own lessons, those of
# .vid/test-lessons.md and the handed record's, and asks for what is confirmed alone; without the option neither, the ask as today's; in a
# project with no lesson it says none yet. A long list keeps its newest and says how many it left out. In GitHub manual the grader's brief
# holds them, only with the option. And, when the plugin's skills are beside checks/, /vid grade's text gives local develop's graders the
# same two files. Env: CHECKS.
# selftest-reads: the files skills/vid-grade/SKILL.md skills/vid-accept-step/passes/review.md — the texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"   # a home of the case's own
T=$T0; fail() { echo "grade-mistakes: $*" >&2; tail -n 40 "$T/out" >&2 2>/dev/null || :; exit 1; }
. "$CHECKS/selftest/fixtures/tw-toy.sh"
ga() { RC=0; sh "$CHECKS/grade.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "grade.sh $1 exited $RC"; G=$(sed -n 's/^asked \([0-9]*\) grade ask-.*/\1/p' "$T/out"); [ -n "$G" ] || fail 'no ask number'; }
# the plugin's file, planted with a line of its own
PR=$T0/plugin; mkdir -p "$PR/seed"; printf '# The known mistakes\n\n- The same call was repeated zplantz.\n' > "$PR/seed/mistakes.md"
[ ! -d "$CHECKS/../skills" ] || ln -s "$(cd "$CHECKS/.." && pwd)/skills" "$PR/skills"
CLAUDE_PLUGIN_ROOT=$PR; export CLAUDE_PLUGIN_ROOT
T=$T0/auto; mkdir -p "$T"; cd "$T0"; tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round
X=$(git --git-dir="$T/code.git" rev-parse main)
ga ask --commit "$X" --mistakes; B=$T/gh/issues/$G/body; cp "$B" "$T/out"; grep -q 'zplantz' "$B" || fail 'the ask lacks the known mistakes'; grep -q '^none yet$' "$B" || fail 'a project with no lesson is not told so'
tw_hand 'lesson ROW-001,ROW-002 | refused a right product: zfirstz | stand-in: RM'; printf '# Lessons\n\n## L-1 zthirdz\nrules: RULE-001\nbad: one\nwhy: two\ngood: three\n' > .vid/test-lessons.md
ga ask --commit "$X" --mistakes; B=$T/gh/issues/$G/body; cp "$B" "$T/out"; for w in zplantz '^- ROW-001,ROW-002: refused a right product: zfirstz$' '^## L-1 zthirdz$' 'finished tests included' 'confirmed'; do grep -q -- "$w" "$B" || fail "the ask lacks: $w"; done
! grep -q 'none yet' "$B" && ! grep -q 'stand-in' "$B" || fail 'the lessons as ViD keeps them, or none yet beside them'; [ "$(sed -n 1p "$B")" = "grade: ask-$G" ] || fail 'the ask has lost its head'
ga ask --commit "$X"; B=$T/gh/issues/$G/body; cp "$B" "$T/out"; for w in zplantz zfirstz zthirdz mistakes; do ! grep -q "$w" "$B" || fail "without the option the ask holds: $w"; done
# a long list: the newest kept, the rest counted
awk 'BEGIN { for (i = 1; i <= 700; i++) printf "lesson ROW-%d | the case looked at one sample of a list and no more than that | stand-in: RM\n", i }' >> .vid/tw/handed
ga ask --commit "$X" --mistakes; B=$T/gh/issues/$G/body; cp "$B" "$T/out"; grep -q '^- ROW-700: ' "$B" && ! grep -q '^- ROW-1: ' "$B" && grep -q '^[0-9]* older lines left out$' "$B" && [ "$(wc -c < "$B")" -lt 60000 ] || fail 'a long list is not cut to its newest'
# GitHub manual: the grader's brief, its ask quoted in it
if [ -f "$CHECKS/../skills/vid-accept-step/passes/review.md" ]; then T=$T0/manual; mkdir -p "$T"; cd "$T0"
. "$CHECKS/selftest/fixtures/accept.sh"; . "$CHECKS/selftest/fixtures/review.sh"
ac_project "$T/p" || fail 'the manual toy could not be made'; rv_pr merge b1 "ticket: #$AC_N" app/one.txt 'zcodezz one'; C=$RV_M
sh "$CHECKS/github.sh" results-fetch > "$T/out" 2>&1 && sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the fetch failed'; tw_hand 'lesson ROW-001 | zfirstz | stand-in: RM'
br() { ga ask --reqs REQ-001 --commit "$C" "$@"; sh "$CHECKS/review.sh" prepare "$G" > "$T/out" 2>&1 || fail 'no brief was made'; cp ".vid/round/review/$G/brief.md" "$T/out"; }
br --mistakes; grep -q '^> .*zplantz' "$T/out" && grep -q '^> - ROW-001: zfirstz$' "$T/out" || fail 'in GitHub manual the brief lacks them'
br; ! grep -q 'zplantz\|zfirstz' "$T/out" || fail 'in GitHub manual the brief holds them without the option'; fi
S=$CHECKS/../skills/vid-grade/SKILL.md; [ ! -f "$S" ] || { tr '\n' ' ' < "$S" | sed 's/  */ /g' > "$T/out"; for l in '[--mistakes]' '${CLAUDE_PLUGIN_ROOT}/seed/mistakes.md` and the project'"'"'s own lessons, `.vid/test-lessons.md`, whole' 'finished tests included' 'only what is confirmed is repaired'; do grep -qF -- "$l" "$T/out" || fail "/vid grade does not say: $l"; done; }
echo 'grade-mistakes: ok'
