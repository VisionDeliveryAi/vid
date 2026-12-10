#!/bin/sh
# Purpose: selftest case — a re-plan moves a test off a published ticket on the owner's own words. On the form fixture's toy
# (fixtures/form.sh) in GitHub manual, S02 posted as #N (ROW-012 and ROW-013 among its tests), S03 as #M and S05 as #K (ROW-017 alone);
# ROW-012 reworded and committed, so a change is pending. The candidate moves ROW-013 from S02 to S03, with its changes. With no
# `without`, the analysis refuses it under rule 2. Named `without #N ROW-013` but kept in S02 by the candidate, it is a rule-2 line.
# A candidate that also moves ROW-017 out of #K, named `without #K ROW-017`, leaves #K with no test: refused, nothing written,
# naming the ticket writer's withdrawal; with a retired test its log line keeps (retired=), or with ROW-018 topped up into S05 in its place, #K keeps a test and nothing says it is emptied.
# `replan.sh check` judges rule 2 as the analysis does: a rule-2 line for ROW-013 alone, none with `without #N ROW-013`; `scope`
# with it prints `owner-out #N ROW-013`. Then `replan.sh analyse without #N ROW-013` exits 0 with no rule-2 line; the
# proposal's amend holds `N dropped ROW-013` and `M added ROW-013`, its posts amend both, and its page shows both tickets. The apply,
# in the owner's words, records the yes to the drop in .vid/next/team-answers (`N dropped ROW-013 <the drop's evidence> yes <at>
# <words>`, the evidence the one next.sh changes gives a drop), amends #N without ROW-013 and #M with it, exits 0; read again,
# `next.sh changes` lists no drop of ROW-013. Env: CHECKS.
# selftest-limit: 1800 s
# selftest-reads: its fixtures alone — the form toy, the amend and planner fixtures and the fake gh
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-move-published-row: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; M=$FM_N
fm_post S05 || { cp "$T/post" "$T/out"; fail 'S05 was not posted in manual'; }; K=$FM_N
grep "^published $N .* rows=[^ ]*ROW-013" .vid/tw/log > /dev/null && grep "^published $K .* rows=ROW-017 " .vid/tw/log > /dev/null || fail "#$N does not hold ROW-013, or #$K ROW-017 alone"
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
! git diff --quiet -- INVENTORY.md || fail 'ROW-012 could not be reworded'; g commit -qam 'ROW-012 reworded'
CLAUDE_CODE_SESSION_ID=move-published-row-case; export CLAUDE_CODE_SESSION_ID; HOME=$T/home; export HOME; mkdir -p "$HOME"
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
H=$(git rev-parse --short HEAD)
# cand <dir> <sed script> [<step> <why>]…: a candidate, the plan as ratified through the sed, a change line for each step named
cand() { _d=$1; mkdir -p "$_d"; blk | sed -e "$2" > "$_d/block"; shift 2; : > "$_d/changes"
  while [ $# -ge 2 ]; do printf '%s\tscope-change\tcommit:%s\t%s\n' "$1" "$H" "$2" >> "$_d/changes"; shift 2; done
  printf 'none\n' > "$_d/review"; pt_placed "$_d/placement"; }
mv13='s/^\(step S02 .*\) ROW-013 /\1 /; s/^\(step S03 .*rows:\) /\1 ROW-013 /'
an() { _c=$1; shift; RC=0; sh "$CHECKS/replan.sh" analyse --candidate "$_c" "$@" > "$T/out" 2>&1 || RC=$?; }
cand "$T/move" "$mv13" S02 'ROW-013 leaves S02 for S03' S03 'ROW-013 is built with the footer'
# no without: rule 2, as before
an "$T/move"; [ "$RC" = 1 ] && grep -q '^rule-2 ROW-013 ' "$T/out" || fail "a published row moved with no without exited $RC, or named no rule-2 line"
[ ! -e .vid/next/proposal ] || fail 'a refused analysis kept a proposal'
# named without, yet kept in S02: rule 2
cand "$T/kept" 's/^$//'
an "$T/kept" without "#$N" ROW-013; [ "$RC" = 1 ] && grep -q '^rule-2 ROW-013 ' "$T/out" || fail "a row named out of #$N but kept in S02 exited $RC, or named no rule-2 line"
# a move that empties #K: refused, nothing written, naming the withdrawal
cand "$T/empty" "$mv13; s/^\(step S05 .*rows:\) ROW-017 /\1 /; s/^\(step S04 .*rows:\) /\1 ROW-017 /" S02 'ROW-013 leaves S02' S03 'ROW-013 joins S03' S04 'ROW-017 joins S04' S05 'ROW-017 leaves S05'
an "$T/empty" without "#$N" ROW-013 without "#$K" ROW-017
[ "$RC" = 1 ] && grep -q "#$K" "$T/out" && grep -qi 'withdraw' "$T/out" || fail "a move emptying #$K exited $RC, or did not name the withdrawal"
[ ! -e .vid/next/proposal ] || fail 'the refused move emptying a ticket kept a proposal'
# the same move with a retired test #K's log line keeps (retired=): the amendment keeps it, so nothing says #K is emptied
cp .vid/tw/log "$T/log0"; sed "s/^\(published $K .*\) at=/\1 retired=ROW-099 at=/" "$T/log0" > .vid/tw/log; grep -q "^published $K .* retired=ROW-099 " .vid/tw/log || fail 'the retired test could not be put on the log line'
an "$T/empty" without "#$N" ROW-013 without "#$K" ROW-017; ! grep -q "withdraw it first" "$T/out" || fail "a move out of #$K, whose log line keeps a retired test, is refused as emptying it"; cp "$T/log0" .vid/tw/log
# the same move out of #K with ROW-018 topped up into S05 in its place: #K keeps a test, so nothing says it is emptied
cand "$T/swap" "$mv13; s/^\(step S05 .*rows:\) ROW-017 /\1 ROW-018 /; s/^\(step S04 .*\) ROW-018 /\1 /; s/^\(step S04 .*rows:\) /\1 ROW-017 /" S02 'ROW-013 leaves S02' S03 'ROW-013 joins S03' S04 'ROW-017 and ROW-018 change places' S05 'ROW-018 in place of ROW-017'
an "$T/swap" without "#$N" ROW-013 without "#$K" ROW-017; ! grep -q "withdraw it first" "$T/out" || fail "a move out of #$K that tops it up in its place is refused as emptying it"
# the preliminary check: the same rule 2 with the owner's without as the analysis has it
RC=0; sh "$CHECKS/replan.sh" check "$T/move/block" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q '^rule-2 ROW-013 ' "$T/out" || fail "check with no without exited $RC, or named no rule-2 line"
RC=0; sh "$CHECKS/replan.sh" check "$T/move/block" without "#$N" ROW-013 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && ! grep -q '^rule-2' "$T/out" || fail "check without #N ROW-013 exited $RC, or printed a rule-2 line"
RC=0; sh "$CHECKS/replan.sh" scope without "#$N" ROW-013 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx "owner-out${TB}#$N${TB}ROW-013" "$T/out" || fail "scope without #N ROW-013 exited $RC, or printed no owner-out line"
# the move, on the owner's words
an "$T/move" without "#$N" ROW-013; [ "$RC" = 0 ] || fail "the analysis without #$N ROW-013 exited $RC"
! grep -q '^rule-2' "$T/out" || fail 'the analysis printed a rule-2 line'
P=.vid/next/proposal
grep -qx "$N${TB}dropped${TB}ROW-013" "$P/amend" && grep -qx "$M${TB}added${TB}ROW-013" "$P/amend" || { cp "$P/amend" "$T/out"; fail "the proposal's amend does not drop ROW-013 from #$N and add it to #$M"; }
grep -qx "amend${TB}#$N" "$P/posts" && grep -qx "amend${TB}#$M" "$P/posts" || { cp "$P/posts" "$T/out"; fail 'the proposal does not post to both tickets'; }
grep -qF "#$N · S02" "$P/REPLAN-PAGE.md" && grep -qF "#$M · S03" "$P/REPLAN-PAGE.md" || { cp "$P/REPLAN-PAGE.md" "$T/out"; fail 'the page does not show both tickets'; }
awk '/^### Ticket: .*#'"$N"' · S02/ { f = 1; next } /^### / { f = 0 } f' "$P/REPLAN-PAGE.md" | grep '^- Taken out, in your words: .*ROW-013.* it moves to .*S03' > /dev/null ||
  { cp "$P/REPLAN-PAGE.md" "$T/out"; fail "the page's card of #$N does not say ROW-013 is taken out in the owner's words and moves to S03"; }
printf 'none\n' > "$T/none"; A0=$(wc -l < .vid/tw/log | tr -d ' ')
RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, move it' --review "$T/none" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the apply exited $RC"
EV=$(printf 'dropped\t%s\t%s' "$N" ROW-013 | git hash-object --stdin | cut -c1-12)
awk -F'\t' -v n="$N" -v e="$EV" '$1 == n && $2 == "dropped" && $3 == "ROW-013" && $4 == e && $5 == "yes" && $7 == "Yes, move it" { f = 1 } END { exit !f }' .vid/next/team-answers 2>/dev/null ||
  { cat .vid/next/team-answers > "$T/out" 2>&1; fail "the apply recorded no yes to the drop of ROW-013 from #$N with its evidence and the owner's words"; }
sed "1,${A0}d" .vid/tw/log > "$T/new"
grep "^amended $N " "$T/new" | tail -n 1 > "$T/an"; grep "^amended $M " "$T/new" | tail -n 1 > "$T/am"
[ -s "$T/an" ] && ! grep -q 'rows=[^ ]*ROW-013' "$T/an" || { cp "$T/new" "$T/out"; fail "#$N was not amended without ROW-013"; }
[ -s "$T/am" ] && grep -q 'rows=[^ ]*ROW-013' "$T/am" || { cp "$T/new" "$T/out"; fail "#$M was not amended with ROW-013"; }
# the amendment's own `moved` line also covers the id: without it, only the apply's yes to the drop keeps it from the team's changes
awk -F'\t' -v n="$N" '!($1 == n && $2 == "moved" && $3 == "ROW-013")' .vid/next/team-answers > "$T/ta" && cp "$T/ta" .vid/next/team-answers
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed after the apply'
sh "$CHECKS/next.sh" changes > "$T/ch" 2> "$T/out" || fail 'next.sh changes failed after the apply'
! grep -q "^dropped${TB}$N${TB}ROW-013" "$T/ch" || { cp "$T/ch" "$T/out"; fail "next.sh changes lists the drop of ROW-013 from #$N as the team's change"; }
echo 'replan-move-published-row: ok'
