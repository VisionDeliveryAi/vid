#!/bin/sh
# Purpose: selftest case — every input in the key (BL2-2 R1, its case next-keep-inputs). On the re-plan toy (fixtures/manual.sh's
# mn_replan_toy: pending changes, #N2 and #N3 open), on the fake gh, a first call keeps the parts (connect.sh start, next.sh read,
# next.sh triggers, connect.sh end). Then one change at a time, each followed by a call that makes the call's lines twice: a plain
# run, then `next.sh full` and a run that works every part out again; the two runs' lines are byte for byte the same. After the first,
# a call is opened and closed through lib.sh's kcall alone (no connect.sh, whose refresh of checks/ would only add time). The changes:
# a row restated in the working tree; a commit of PLAN.md; a staged PLAN.md whose working tree matches HEAD; a new applied commit;
# the handed record; the log; a recorded writing; a merge recorded outside ViD (.vid/decide/merges); a team answer;
# VID_WRITER_AT and VID_WRITER_CLOSED set, as the analysis sets them; then on GitHub alone #N2's body, a pull request naming #N2,
# and #N3's comment and sub-issue: after each of these, the plain run works out no part but those of the ticket changed (and the call's lines). Then
# next.sh differ with a branch that moves: the moved branch is compared again, as a --full run compares it. Then an untracked
# nested repository and a dangling symlink: two calls print nothing of git's on standard error, and the second reuses. Then
# planner.sh steps --block <file> --plan-md <file> beneath a read entry, the files outside the project at one path each: run again
# with the same content it reuses; with the block's content changed at the same path it works the table out again, equal to a run
# with keeping off. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_WRITER_AT VID_WRITER_CLOSED 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-keep-inputs: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
TB=$(printf '\t')
mn_replan_toy "$T/toy" || { cp "$T/mr" "$T/out"; fail 'the re-plan toy could not be made'; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
CLAUDE_CODE_SESSION_ID=keep-inputs-case; export CLAUDE_CODE_SESSION_ID
K=$(cd "$(git rev-parse --git-dir)" && pwd -P)/vid-cache
# stamp: every issue, pull request and comment on the fake given a time of its own where it has none, as GitHub gives each one
# (the fake's default is the time it is read, which would change the read at every call)
stamp() { for _d in "$FAKEGH"/issues/* "$FAKEGH"/prs/*; do [ -d "$_d" ] || continue; [ -f "$_d/updated" ] || echo 2026-11-20T09:00:00Z > "$_d/updated"
    for _c in $(ls "$_d/comments" 2>/dev/null); do mkdir -p "$_d/cat"; [ -f "$_d/cat/$_c" ] || echo 2026-11-20T09:00:00Z > "$_d/cat/$_c"; done; done; }
start() { sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail "$1: connect.sh start failed"; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "$1: next.sh read failed"; }
end() { sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail "$1: connect.sh end failed"; }
trig() { sh "$CHECKS/next.sh" triggers > "$T/$2" 2> "$T/out" || fail "$1: next.sh triggers failed"; }
# kc start|end: the call's note opened or closed, as connect.sh start and end do (where lib.sh has no kcall, no note is written,
# and check names that)
kc() { sh -c 'HERE=$CHECKS; . "$CHECKS/lib.sh"; kcall "$1"' x "$1" > /dev/null 2>&1 || :; }
# check <what> [<ticket>]: a call after the change, the plain run's lines equal the --full run's; with a ticket, the plain run worked
# out no part but the ticket's
check() { stamp; kc start; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "$1: next.sh read failed"; trig "$1" a; [ -f "$K/call" ] || fail "$1: nothing is counted (no call note in the kept folder)"; cp "$K/call" "$T/na"
  sh "$CHECKS/next.sh" full > "$T/out" 2>&1 || fail "$1: next.sh full failed"; trig "$1" b; kc end
  cmp -s "$T/a" "$T/b" || { diff "$T/a" "$T/b" > "$T/out" || :; fail "$1: the lines differ from the --full run's (above)"; }
  if [ -n "${2:-}" ]; then awk -F'\t' -v n="$2" '$1 == "worked" && $2 != "lines" && $3 != n { print $2 " " $3 }' "$T/na" | sort -u > "$T/out"
    [ ! -s "$T/out" ] || fail "$1: the plain run worked out parts not of #$2 (above)"
    grep -q "^reused${TB}" "$T/na" || { cp "$T/na" "$T/out"; fail "$1: the plain run reused nothing"; }; fi; }
stamp; start first; trig first a; end first
# the records and the spec
sed 's/at the stated size of 20,000 active jobs/at the stated size of 20,000 active saved jobs/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
! git diff --quiet -- INVENTORY.md || fail 'the row could not be restated'
check 'a row restated in the working tree'
printf '\n<!-- a note on the plan -->\n' >> PLAN.md; g add PLAN.md; g commit -qm 'a note on the plan'
check 'a commit of PLAN.md'
cp PLAN.md "$T/plan.md"; printf '\n<!-- a staged note -->\n' >> PLAN.md; g add PLAN.md; cp "$T/plan.md" PLAN.md
check 'a staged PLAN.md whose working tree matches HEAD'
g reset -q -- PLAN.md; g add INVENTORY.md; g commit -qm 'the row restated'; git rev-parse HEAD > .vid/tw/applied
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
VID_WRITER_AT=$(git rev-parse HEAD~1); VID_WRITER_CLOSED=$MN_N3; export VID_WRITER_AT VID_WRITER_CLOSED
check 'VID_WRITER_AT and VID_WRITER_CLOSED set'
unset VID_WRITER_AT VID_WRITER_CLOSED
check 'the writer variables unset again'
# GitHub alone
printf '\nThe team adds a line naming ROW-012.\n' >> "$FAKEGH/issues/$MN_N2/body"; printf '2026-11-21T08:00:00Z\n' > "$FAKEGH/issues/$MN_N2/updated"
check "#$MN_N2's body" "$MN_N2"
P=$FAKEGH/prs/70; mkdir -p "$P"; printf 'The digest size' > "$P/title"; printf 'ticket: #%s\n' "$MN_N2" > "$P/body"; echo size > "$P/head"; echo OPEN > "$P/state"; echo false > "$P/draft"; git rev-parse HEAD > "$P/headoid"
check "a pull request naming #$MN_N2" "$MN_N2"
C=$FAKEGH/issues/$MN_N3; mkdir -p "$C/comments" "$C/cat"; k=$(( $(ls "$C/comments" | grep -c . || true) + 1 ))
printf 'A note from the team.\n' > "$C/comments/$k"; printf '2026-11-21T09:00:00Z\n' > "$C/cat/$k"; printf '2026-11-21T09:00:00Z\n' > "$C/updated"
S=$(gh_issue 'A piece of the digest day'); gh_sub "$S" "$MN_N3"
check "#$MN_N3's comment and sub-issue" "$MN_N3"
# a commit named by a branch that then moves: next.sh differ <n> <branch> compares the commit the branch names now, never the
# comparison kept for the commit it named before; its lines equal a --full run's, and the two commits give lines that differ
dif() { sh "$CHECKS/next.sh" differ "$MN_N2" keep-other > "$T/$2" 2> "$T/out" || fail "$1: next.sh differ failed"; }
# (the branch moves to a commit on top of HEAD whose INVENTORY.md holds no rows, so every row the ticket quotes differs there; HEAD,
# the index and the working tree stay as they are)
g branch -f keep-other HEAD; kc start; dif 'a branch' d1; kc end
B=$(printf '# Inventory\n' | git hash-object -w --stdin); GIT_INDEX_FILE=$T/ix git read-tree HEAD
GIT_INDEX_FILE=$T/ix git update-index --cacheinfo "100644,$B,INVENTORY.md"; B=$(GIT_INDEX_FILE=$T/ix git write-tree)
B=$(g commit-tree "$B" -p HEAD -m 'the rows gone'); g branch -f keep-other "$B"
kc start; dif 'the branch moved' d2
sh "$CHECKS/next.sh" full > "$T/out" 2>&1 || fail 'the branch moved: next.sh full failed'; dif 'the branch moved, --full' d3; kc end
! cmp -s "$T/d1" "$T/d3" || { cp "$T/d1" "$T/out"; fail "the two commits give the same differ lines for #$MN_N2 (above), so the move shows nothing"; }
cmp -s "$T/d2" "$T/d3" || { diff "$T/d2" "$T/d3" > "$T/out" || :; fail 'differ after the branch moved reused the comparison of the commit it named before (above)'; }
# untracked entries that are no readable file: a nested repository (git lists it as a folder) and a dangling symlink. Two calls
# that change nothing: neither prints anything of git's on standard error, and the second reuses its parts
mkdir nested; git -C nested init -q; ln -s no-such-target dangling
for w in 1 2; do kc start; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "nested $w: next.sh read failed"; trig "nested $w" a
  cp "$T/out" "$T/e$w"; [ -f "$K/call" ] && cp "$K/call" "$T/n$w" || : > "$T/n$w"; kc end
  ! grep -q 'fatal:' "$T/e$w" || { cp "$T/e$w" "$T/out"; fail "a nested repository and a dangling symlink: git's error on standard error, call $w (above)"; }; done
grep -q "^reused${TB}" "$T/n2" || { cp "$T/n2" "$T/out"; fail 'a nested repository and a dangling symlink: the second call reused nothing (its note above)'; }
# the content of a file a planner argument names: the plan block and PLAN.md copied outside the project, at one path each
awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md > "$T/kb"; cp PLAN.md "$T/km"
grep -q '^step S05 ' "$T/kb" || { cp "$T/kb" "$T/out"; fail 'the plan block holds no step S05 (above)'; }
# pst <file>: planner.sh steps on the two files beneath a read entry, its table in $T/<file>; lc: the lines of the running call's note
pst() { ( HERE=$CHECKS; . "$CHECKS/lib.sh"; keepstart; [ -n "${VIDK_BASE:-}" ] || exit 3; sh "$CHECKS/planner.sh" steps --block "$T/kb" --plan-md "$T/km" ) > "$T/$1" 2> "$T/out" || fail "planner.sh steps --block beneath a read entry failed ($1)"; }
lc() { wc -l < "$K/call" | tr -d ' '; }
# blk <from line>: the note's planner lines for the block's table since that line
blk() { sed -n "$1,\$p" "$K/call" | awk -F'\t' '$2 == "planner" && $3 ~ /^steps --block /'; }
kc start; pst b1; m=$(( $(lc) + 1 )); pst b2
blk "$m" | grep -q "^reused${TB}" || { cp "$K/call" "$T/out"; fail 'the same block and PLAN.md at the same paths: the table was not reused (the note above)'; }
cmp -s "$T/b1" "$T/b2" || { diff "$T/b1" "$T/b2" > "$T/out" || :; fail 'the reused table differs (above)'; }
sed 's/^step S05 | name: [^|]*|/step S05 | name: synonym-aware search, its second pass |/' "$T/kb" > "$T/kb2" && cat "$T/kb2" > "$T/kb"
m=$(( $(lc) + 1 )); pst b3
blk "$m" | grep -q "^worked${TB}" && ! blk "$m" | grep -q "^reused${TB}" || { cp "$K/call" "$T/out"; fail "the block's content changed at the same path: the table was not worked out again (the note above)"; }
( VIDK_OFF=1; export VIDK_OFF; sh "$CHECKS/planner.sh" steps --block "$T/kb" --plan-md "$T/km" ) > "$T/b4" 2> "$T/out" || fail 'planner.sh steps with keeping off failed'
cmp -s "$T/b3" "$T/b4" || { diff "$T/b3" "$T/b4" > "$T/out" || :; fail 'the table worked out again differs from a run with keeping off (above)'; }
! cmp -s "$T/b1" "$T/b3" || fail 'the changed block gives the same table, so the change shows nothing'
kc end
echo 'next-keep-inputs: ok'
