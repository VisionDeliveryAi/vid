#!/bin/sh
# Purpose: selftest case — accepted means merge now (FP-P4 §2). The dev manager's merge, by its words: a `merge` line is worked first in a
# pass, before any wait or hand-back; the ticket's agents and runs are stopped first, each a `stopped at acceptance` line, an ended one's
# hand-back taken and not acted on; the accepted head is merged as it stands, main not merged in first; a new head only when GitHub refuses
# (a conflict to one builder that builds nothing new, then the head report and the ask, a row failing there to one fixer); the `test it`
# lines no test author took, or added no test for, are not built there: ViD makes a fix ticket of each, and no comment holds them. The old words, which
# brought the branch up to date and sent those lines to a test author, are gone; an engineer's decision at an accepted head is still taken.
# dm.sh's calls(), the line the loop and `next --wait` act on, takes a `merge` line before the others. The test manager's sort step sends its
# `test it` lines to no test author at acceptance: they come back as a fix ticket. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, devagent/dev-manager/dm.sh, devagent/test-manager/SKILL.md — the script and the documents it reads by name
set -eu
R=$CHECKS/..; DMA=$R/devagent/agents/dev-manager.md; DM=$R/devagent/dev-manager/dm.sh
[ -f "$DMA" ] && [ -f "$DM" ] || { echo 'needs devagent/'; exit 77; }
fail() { echo "devagent-merge-now: $*" >&2; exit 1; }
M=$(awk '/^\*\*The merge,\*\*/ { on = 1 } on && /^\*\*A "not yet"\*\*/ { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
[ -n "$M" ] || fail 'dev-manager.md has no merge paragraph'
for w in 'if origin/main is not in the head, bring the branch up to date' 'to one test author in one job' 'the ticket goes back to asking: it merges only on the decision of that head'; do
  ! printf '%s' "$M" | grep -qiF -- "$w" || fail "the merge still holds: $w"; done
for w in '**Stop the ticket'"'"'s work, first.**' '`stopped at acceptance <id>`' 'is taken (`sh dm.sh take <id>`) and not acted on' \
  '**Merge the accepted head now:**' 'gh pr merge <p> -R <repo> --merge --match-head-commit <the head> --body "Role: MR"' 'without merging main in first' \
  '**A new head only when GitHub refuses:**' 'Then "A head that conflicts with main", above' 'the head report at the new head, and the ask' \
  "one fixer, whose job note says so, and nothing else" \
  '**The `test it` lines no test author has taken,**' 'are not built after acceptance' 'nothing is said of them on the ticket' 'ViD makes a fix ticket of each' 'or took and added no test for' "ViD's first decision waited on them once" \
  'still taken and built'; do
  printf '%s' "$M" | grep -qF -- "$w" || fail "the merge lacks: $w"; done
# a head that conflicts with main (WAITS-SPEC, R4): what is done, when, and the texts that name it
Q=$(awk '/^\*\*A head that conflicts with main\.\*\*/ { on = 1 } on && /^\*\*The merge,\*\*/ { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
for w in 'Merge main into the branch with a commit ending `Role: MR`.' 'the conflicting files alone: resolve them, build nothing new, ask nothing' 'Only on a clash' 'before any break, grade or sort at that head' 'Before this ask at a head that has no grade, once in its round' 'At the graded head: the ask goes out as it is'; do
  printf '%s' "$Q" | grep -qF -- "$w" || fail "a head that conflicts with main lacks: $w"; done
[ "$(grep -cF 'the dev manager'"'"'s "A head that conflicts with main"' "$R/devagent/test-manager/SKILL.md")" = 3 ] || fail 'the test manager does not name it at the run and at ready'
# the four steps in their order
o=0; for w in '1. **Stop' '2. **Merge' '3. **A new head' '4. **The `test it`'; do i=$(printf '%s' "$M" | awk -v w="$w" '{ print index($0, w) }'); [ "$i" -gt "$o" ] || fail "the merge's steps are out of order at: $w"; o=$i; done
# a pass works a merge line first, before step 2
P=$(awk '/^## A pass/ { on = 1; next } on && /^## / { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
printf '%s' "$P" | grep -qF 'A `merge <n>` line is worked first of all, before step 2: before any wait, hand-back or other line' || fail 'a pass does not work a merge line first'
# calls(): a merge line before an earlier calling line
C=$(sed -n 's/^calls() { \(.*\) }$/\1/p' "$DM"); C=${C%;}; [ -n "$C" ] || fail 'dm.sh has no one-line calls()'
x=$(sh -c "calls() { $C; }; calls \"\$1\"" sh "$(printf 'wait 1\nclaim 2\nmerge 3\nwork 4')"); [ "$x" = 'merge 3' ] || fail "calls() took '$x', not the merge line"
x=$(sh -c "calls() { $C; }; calls \"\$1\"" sh "$(printf 'wait 1\nclaim 2\nwork 4')"); [ "$x" = 'claim 2' ] || fail "calls() took '$x' with no merge line"
# the test manager's sort step (step 6): its `test it` lines go to no test author at acceptance
TM=$R/devagent/test-manager/SKILL.md; [ -f "$TM" ] || fail 'no devagent/test-manager/SKILL.md'
S=$(grep '^[0-9][0-9]*\. \*\*The sort,\*\*' "$TM" || true); [ -n "$S" ] || fail 'the test manager has no sort step'
! printf '%s' "$S" | grep -qF 'or the merge'"'"'s)' || fail "the sort step still sends its test it lines to the merge's test author"
! grep -qF 'not taken at acceptance' "$TM" "$DMA" || fail 'a confirmed problem still ends as a comment'
for w in 'At `ticket: accepted` they go to no test author' 'come back as a fix ticket of ViD'"'"'s' 'those no test was added for'; do
  printf '%s' "$S" | grep -qF -- "$w" || fail "the sort step lacks: $w"; done
echo 'devagent-merge-now: ok'
