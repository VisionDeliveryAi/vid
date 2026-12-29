#!/bin/sh
# Purpose: selftest case — every input in the call's state (call-cost design §4.3; part 6). On the re-plan toy (fixtures/manual.sh's
# mn_replan_toy: pending changes, #N2 and #N3 open), on the fake gh, inside one call (its folder put in place through lib.sh's vcall
# alone: no connect.sh, whose refresh of checks/ would only add time), the call's lines made once (next.sh read, next.sh triggers).
# Then one change at a time, and the lines made again with no read between: every part dropped (the call's log says `dropped`) and
# the lines equal a run with the parts off (VIDD_OFF, VIDM_OFF). The changes: a row restated in the working tree; a commit of
# PLAN.md; a staged PLAN.md whose working tree matches HEAD; a new applied commit; the handed record; the log; a recorded writing; a
# merge recorded outside ViD (.vid/decide/merges); a team answer; an untracked file outside .vid/. Then VID_WRITER_AT and
# VID_WRITER_CLOSED set, as the analysis sets them: no state changed, the lines worked out under another key, equal to the parts
# off. Then on GitHub alone #N2's body, a pull request naming #N2, and #N3's comment and sub-issue, each read (next.sh read): the
# read's write drops every part. Then next.sh differ with a branch that moves: the moved branch is compared again, as the parts off
# compare it. Then an untracked nested repository and a dangling symlink: two runs print nothing of git's on standard error, and the
# second reuses; a helper's scratch files under .vid/tmp/ drop nothing. Then planner.sh steps --block <file> --plan-md <file> beneath a read entry, the files outside the project at one
# path each: run again with the same content it reuses; with the block's content changed at the same path it works the table out
# again, equal to the parts off. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_WRITER_AT VID_WRITER_CLOSED VIDD_OFF VIDM_OFF 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-parts-inputs: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
mn_replan_toy "$T/toy" || { cp "$T/mr" "$T/out"; fail 'the re-plan toy could not be made'; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
CLAUDE_CODE_SESSION_ID=parts-inputs-case; export CLAUDE_CODE_SESSION_ID
P=$(git rev-parse --absolute-git-dir)/vid-call
# stamp: every issue, pull request and comment on the fake given a time of its own where it has none, as GitHub gives each one
stamp() { for _d in "$FAKEGH"/issues/* "$FAKEGH"/prs/*; do [ -d "$_d" ] || continue; [ -f "$_d/updated" ] || echo 2026-11-20T09:00:00Z > "$_d/updated"
    for _c in $(ls "$_d/comments" 2>/dev/null); do mkdir -p "$_d/cat"; [ -f "$_d/cat/$_c" ] || echo 2026-11-20T09:00:00Z > "$_d/cat/$_c"; done; done; }
trig() { sh "$CHECKS/next.sh" triggers > "$T/$2" 2> "$T/out" || fail "$1: next.sh triggers failed"; }
off() { ( VIDD_OFF=1; VIDM_OFF=1; export VIDD_OFF VIDM_OFF; "$@" ); }
mark() { M=$(( $(cat "$P/plog" 2>/dev/null | wc -l) + 1 )); }
since() { sed -n "$M,\$p" "$P/plog" 2>/dev/null; }
# check <what> [var]: the lines made now: the parts dropped since the mark (with var: worked out under another key, no state
# changed), and the lines equal the parts off
check() { stamp; trig "$1" a
  if [ -z "${2:-}" ]; then since | grep -qx dropped || { since > "$T/out"; fail "$1: the parts were not dropped (the log since the change, above)"; }
  else ! since | grep -qx dropped && since | grep -q '^worked lines ' || { since > "$T/out"; fail "$1: the lines were not worked out under another key, or the state changed (the log since, above)"; }; fi
  off sh "$CHECKS/next.sh" triggers > "$T/b" 2> "$T/out" || fail "$1: next.sh triggers with the parts off failed"
  cmp -s "$T/a" "$T/b" || { diff "$T/b" "$T/a" > "$T/out" || :; fail "$1: the lines differ from the parts off (above, < off)"; }; mark; }
mkdir "$T/cf"; sh -c 'HERE=$CHECKS; . "$CHECKS/lib.sh"; vcall start "$1"' x "$T/cf" || fail 'the call could not be opened (lib.sh vcall start)'
stamp; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; trig first t0
grep -q '^worked lines ' "$P/plog" 2>/dev/null || fail 'the first lines kept nothing in the call'; mark
# the records and the spec
sed 's/at the stated size of 20,000 active jobs/at the stated size of 20,000 active saved jobs/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
! git diff --quiet -- INVENTORY.md || fail 'the row could not be restated'
check 'a row restated in the working tree'
printf '\n<!-- a note on the plan -->\n' >> PLAN.md; g add PLAN.md; g commit -qm 'a note on the plan'
check 'a commit of PLAN.md'
cp PLAN.md "$T/plan.md"; printf '\n<!-- a staged note -->\n' >> PLAN.md; g add PLAN.md; cp "$T/plan.md" PLAN.md
check 'a staged PLAN.md whose working tree matches HEAD'
g reset -q -- PLAN.md; g add INVENTORY.md; g commit -qm 'the row restated'; check 'the row committed'
git rev-parse HEAD > .vid/tw/applied
check 'a new applied commit'
printf 'row ROW-005 owed | stand-in\n' >> .vid/tw/handed
check 'the handed record'
printf 'sync main=%s at=2026-11-21T09:00:00Z\n' "$(git rev-parse HEAD)" >> .vid/tw/log
check 'the log'
printf '\nA line the writer added.\n' >> ".vid/tw/out/issue-$MN_N2.md"
check 'a recorded writing'
mkdir -p .vid/decide; printf '71\t%s\t%s\t%s\n' "$MN_N3" "$(git rev-parse HEAD)" "$(git rev-parse HEAD)" >> .vid/decide/merges
check 'a merge recorded outside ViD'
mkdir -p .vid/next; printf '%s\tadded\tROW-012\t000000000000\tyes\t2026-11-21T09:00:00Z\tthe team keeps it\n' "$MN_N2" >> .vid/next/team-answers
check 'a team answer'
printf 'a note of the team\n' > NOTES.txt
check 'an untracked file outside .vid/'
VID_WRITER_AT=$(git rev-parse HEAD~1); VID_WRITER_CLOSED=$MN_N3; export VID_WRITER_AT VID_WRITER_CLOSED
check 'VID_WRITER_AT and VID_WRITER_CLOSED set' var
unset VID_WRITER_AT VID_WRITER_CLOSED
# GitHub alone, then the read
rd() { stamp; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "$1: next.sh read failed"; check "$1"; }
printf '\nThe team adds a line naming ROW-012.\n' >> "$FAKEGH/issues/$MN_N2/body"; printf '2026-11-21T08:00:00Z\n' > "$FAKEGH/issues/$MN_N2/updated"
rd "#$MN_N2's body"
PR=$FAKEGH/prs/70; mkdir -p "$PR"; printf 'The digest size' > "$PR/title"; printf 'ticket: #%s\n' "$MN_N2" > "$PR/body"; echo size > "$PR/head"; echo OPEN > "$PR/state"; echo false > "$PR/draft"; git rev-parse HEAD > "$PR/headoid"
rd "a pull request naming #$MN_N2"
C=$FAKEGH/issues/$MN_N3; mkdir -p "$C/comments" "$C/cat"; k=$(( $(ls "$C/comments" | grep -c . || true) + 1 ))
printf 'A note from the team.\n' > "$C/comments/$k"; printf '2026-11-21T09:00:00Z\n' > "$C/cat/$k"; printf '2026-11-21T09:00:00Z\n' > "$C/updated"
S=$(gh_issue 'A piece of the digest day'); gh_sub "$S" "$MN_N3"
rd "#$MN_N3's comment and sub-issue"
# a commit named by a branch that then moves: next.sh differ <n> <branch> compares the commit the branch names now
dif() { sh "$CHECKS/next.sh" differ "$MN_N2" keep-other > "$T/$2" 2> "$T/out" || fail "$1: next.sh differ failed"; }
g branch -f keep-other HEAD; dif 'a branch' d1
B=$(printf '# Inventory\n' | git hash-object -w --stdin); GIT_INDEX_FILE=$T/ix git read-tree HEAD
GIT_INDEX_FILE=$T/ix git update-index --cacheinfo "100644,$B,INVENTORY.md"; B=$(GIT_INDEX_FILE=$T/ix git write-tree)
B=$(g commit-tree "$B" -p HEAD -m 'the rows gone'); g branch -f keep-other "$B"
dif 'the branch moved' d2; off sh "$CHECKS/next.sh" differ "$MN_N2" keep-other > "$T/d3" 2> "$T/out" || fail 'the branch moved: next.sh differ with the parts off failed'
! cmp -s "$T/d1" "$T/d3" || { cp "$T/d1" "$T/out"; fail "the two commits give the same differ lines for #$MN_N2 (above), so the move shows nothing"; }
cmp -s "$T/d2" "$T/d3" || { diff "$T/d2" "$T/d3" > "$T/out" || :; fail 'differ after the branch moved reused the comparison of the commit it named before (above)'; }
# untracked entries that are no readable file: a nested repository and a dangling symlink; two runs, the second reuses
mkdir nested; git -C nested init -q; ln -s no-such-target dangling; mark
for w in 1 2; do sh "$CHECKS/next.sh" triggers > "$T/out" 2> "$T/e$w" || fail "nested $w: next.sh triggers failed"
  ! grep -q 'fatal:' "$T/e$w" || { cp "$T/e$w" "$T/out"; fail "a nested repository and a dangling symlink: git's error on standard error, run $w (above)"; }; done
since | grep -q '^reused lines ' || { since > "$T/out"; fail 'a nested repository and a dangling symlink: the second run reused nothing (the log since, above)'; }
# the helpers' scratch files, .vid/tmp/, a repository of one's own among them (INIT-FIXES-6): in no state
mkdir -p .vid/tmp/a1; git -C .vid/tmp/a1 init -q; echo scratch > .vid/tmp/a1/s.txt; mark; trig 'a scratch file' a
! since | grep -qx dropped && since | grep -q '^reused lines ' || { since > "$T/out"; fail "a helper's scratch file dropped the parts (the log since, above)"; }
# the content of a file a planner argument names: the plan block and PLAN.md copied outside the project, at one path each
awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md > "$T/kb"; cp PLAN.md "$T/km"
grep -q '^step S05 ' "$T/kb" || { cp "$T/kb" "$T/out"; fail 'the plan block holds no step S05 (above)'; }
# pst <file>: planner.sh steps on the two files beneath a read entry, its table in $T/<file>
pst() { ( HERE=$CHECKS; . "$CHECKS/lib.sh"; dstart; [ -n "${VIDD_STATE:-}" ] || exit 3; sh "$CHECKS/planner.sh" steps --block "$T/kb" --plan-md "$T/km" ) > "$T/$1" 2> "$T/out" || fail "planner.sh steps --block beneath a read entry failed ($1)"; }
blk() { since | awk '$2 == "planner" && $3 == "steps" && $4 == "--block"'; }
pst b1; mark; pst b2
blk | grep -q '^reused ' || { since > "$T/out"; fail 'the same block and PLAN.md at the same paths: the table was not reused (the log since, above)'; }
cmp -s "$T/b1" "$T/b2" || { diff "$T/b1" "$T/b2" > "$T/out" || :; fail 'the reused table differs (above)'; }
sed 's/^step S05 | name: [^|]*|/step S05 | name: synonym-aware search, its second pass |/' "$T/kb" > "$T/kb2" && cat "$T/kb2" > "$T/kb"
mark; pst b3
blk | grep -q '^worked ' && ! blk | grep -q '^reused ' || { since > "$T/out"; fail "the block's content changed at the same path: the table was not worked out again (the log since, above)"; }
off sh "$CHECKS/planner.sh" steps --block "$T/kb" --plan-md "$T/km" > "$T/b4" 2> "$T/out" || fail 'planner.sh steps with the parts off failed'
cmp -s "$T/b3" "$T/b4" || { diff "$T/b3" "$T/b4" > "$T/out" || :; fail 'the table worked out again differs from the parts off (above)'; }
! cmp -s "$T/b1" "$T/b3" || fail 'the changed block gives the same table, so the change shows nothing'
rm -rf "$P"
echo 'next-parts-inputs: ok'
