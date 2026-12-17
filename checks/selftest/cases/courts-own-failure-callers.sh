#!/bin/sh
# Purpose: selftest case — where a check could not answer, its caller does not go on (P9-3). On a copy of checks/, one script at a time
# made to answer one of its calls as a broken script does (2 and its line, or 1 with no line). GitHub manual: a re-plan's own proposal is
# refused where planner.sh check could not read the plan; an apply whose writer.sh due could not answer says each
# amendment and follow-up owed, exit 3, none `not owed now`; an amendment whose quotes next.sh could not compare is not written; a change's
# count whose Fail-ifs prd.sh could not read fails; a unit's description whose Decisions section could not be read holds its ticket. GitHub
# auto: a decision is refused for it; a step's close is not asked, and says why, where writer.sh could not say what it owes, nor is the
# stage's candidate named, the stage's line saying it. Each, the script mended, goes on as before. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
B=$(mktemp -d); trap 'rm -rf "$B"' EXIT; T=$B/m; mkdir "$T" "$B/home"; HOME=$B/home; export HOME
fail() { echo "courts-own-failure-callers: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
go() { RC=0; "$@" > "$T/out" 2>&1 < /dev/null || RC=$?; }; has() { grep -q -- "$1" "$T/out"; }
REAL=$CHECKS; K=$B/ck; cp -R "$REAL" "$K"; CHECKS=$K; export CHECKS
# breaks <script> <call> [<status>]: that call of it answers as a broken script, every other as before; mend <script>
breaks() { cp "$REAL/$1.sh" "$K/$1-real.sh"; { echo '#!/bin/sh'; if [ "${3:-2}" = 2 ]; then echo "[ \"\${1:-}\" != $2 ] || { echo '$1.sh: could not run: its own script failed (the error above)' >&2; exit 2; }"; else echo "[ \"\${1:-}\" != $2 ] || exit $3"; fi
  echo "exec sh \"\$(dirname \"\$0\")/$1-real.sh\" \"\$@\""; } > "$K/$1.sh"; }
mend() { cp "$REAL/$1.sh" "$K/$1.sh"; rm -f "$K/$1-real.sh"; }

# GitHub manual
. "$K/selftest/fixtures/form.sh"; . "$K/selftest/fixtures/amend.sh"; TB=$(printf '\t'); fm_toy "$T/toy" || fail 'the toy could not be made'; printf 'none\n' > "$T/none"
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted'; }; N=$FM_N
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md; g commit -qam 'ROW-012 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
for w in 2 1; do breaks planner check $w; go sh "$K/replan.sh" own; [ "$RC" != 0 ] && has 'planner.sh check could not read the candidate' && [ ! -f .vid/next/proposal/block ] || fail "planner.sh check ending $w: the re-plan's own proposal exited $RC, or was made"; done; mend planner
go sh "$K/replan.sh" own; [ "$RC" = 0 ] && [ -f .vid/next/proposal/block ] || fail "the planner mended, the own proposal exited $RC"
breaks writer due; go sh "$K/replan.sh" apply --review "$T/none" --words 'Yes, apply it'; [ "$RC" = 3 ] && has "^owed amend #$N: what is owed could not be read (writer.sh due): writer.sh: could not run" && ! has 'not owed now' || fail "writer.sh due broken: the apply exited $RC, or does not say #$N's amendment is owed"
mend writer; sh "$K/writer.sh" due > "$T/out" 2>&1; has "^amend $N\$" || fail "the writer mended, #$N's amendment is not owed"
am_take_over "$N"; n=$(grep -c "^amended $N " .vid/tw/log || true)
breaks next differ; ! am_amend "$N" 'Yes, amend it' || fail 'next.sh differ broken: the amendment went out'; cp "$T/post" "$T/out"; has "the rows #$N quotes could not be read against the spec" && [ "$(grep -c "^amended $N " .vid/tw/log || true)" = "$n" ] || fail 'next.sh differ broken: the writing is not refused in its words'
mend next; am_amend "$N" 'Yes, amend it' || { cp "$T/post" "$T/out"; fail 'next.sh mended, the amendment is refused'; }
# the count of a change to a Fail-if
sed 's/fail-if: a feed outage or re-poll loses a saved search or resets its/fail-if: a feed outage or re-poll loses a saved search, or resets or moves its/' PRD.md > "$T/prd.new"; ! cmp -s PRD.md "$T/prd.new" || fail "the toy's Fail-if is not changed"
go sh "$K/inventory.sh" impact --tickets --prd "$T/prd.new"; cp "$T/out" "$T/im"; [ "$RC" = 0 ] && ! grep -qx 'reached -' "$T/im" || fail "a changed Fail-if reaches no row, or the count exited $RC"
breaks prd --failifs; go sh "$K/inventory.sh" impact --tickets --prd "$T/prd.new"; [ "$RC" != 0 ] && has "the PRD's Fail-ifs could not be read" || fail "prd.sh --failifs broken: the count exited $RC, not failing in its words"; mend prd
# a unit's description
T=$B/u; mkdir "$T"; . "$K/selftest/fixtures/accept.sh"; ac_project "$T/p" > "$T/out" 2>&1 || fail 'the acceptance toy could not be made'
ac_unit unit-1 "$(printf 'ticket: #%s\n\n## Decisions\n\nnone\n' "$AC_N")"; ac_good "$AC_M"; ac_ask "$AC_M"
breaks decisions section; ac_round accept "$AC_N"; has "the Decisions section of pull request $AC_P's description could not be read" || fail 'decisions.sh section broken: the unit passes unsaid'; mend decisions

# GitHub auto
T=$B/a; mkdir "$T"; cd "$T"; . "$K/selftest/fixtures/tickets.sh"; . "$K/selftest/fixtures/results-reports.sh"; rr_hold > "$T/out" 2>&1 || fail 'the results toy could not be made'; rr_good
sh "$K/results.sh" read --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || fail 'the results could not be read'
breaks decisions section; go sh "$K/decide.sh" decide --ticket 3 --pr 4 --head "$RR_H"; [ "$RC" != 0 ] && has "the description's Decisions section could not be read" || fail "decisions.sh section broken: the decision exited $RC"; mend decisions
go sh "$K/decide.sh" decide --ticket 3 --pr 4 --head "$RR_H"; [ "$RC" = 0 ] || fail "decisions.sh mended, the decision exited $RC"
T=$B/c; mkdir "$T"; . "$K/selftest/fixtures/tw-toy.sh"; . "$K/selftest/fixtures/closes.sh"; CL_NOASK=1; cl_toy; fetch
for w in pending due; do breaks writer $w; cs owed; no '^close S\|^stage 1'; cs why; ok "^1: no candidate yet.*step S0[1-4]: what the ticket writer owes could not be read (writer.sh $w: writer.sh: could not run"
  cs step S02; [ "$RC" != 0 ] || fail "writer.sh $w broken: S02's close was asked"; ok "what the ticket writer owes could not be read (writer.sh $w: "; done; mend writer
cs owed; ok '^stage 1$'
exit 0
