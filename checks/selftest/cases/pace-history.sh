#!/bin/sh
# Purpose: selftest case — the days of a project's tests (docs/specs/PACE-TAB-SPEC.md §3, §7): checks/lib/pace.awk on records the real scripts made
# on known days, plan.sh, decide.sh (its decisions, merges, rulings and acceptances outside ViD), close.sh, land.sh's records and a staging run's
# payments, in GitHub auto and GitHub manual. Each line of the history against what was done that day, the word of each test in the handed record
# beside it; the last line against the handed record; the same records, the same bytes; nothing published, nothing. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
. "$CHECKS/selftest/fixtures/pace.sh"
fail() { echo "pace-history${PCM:+ ($PCM)}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
[ -f "$CHECKS/lib/pace.awk" ] || fail 'no program at checks/lib/pace.awk'
# days <p|n>: the project's day lines, or release n's, one a line; are <p|n> <what>: they are the lines on standard input, each with why it is there
days() { if [ "$1" = p ]; then sed 's/.*"days":\[\(.*\)\],"releases".*/\1/' "$T/p"; else tr '{' '\n' < "$T/p" | sed -n "s/^\"n\":$1,\"days\":\[\([^}]*\)\]}.*/\1/p"; fi | sed 's/\],\[/@/g' | tr '@' '\n' | tr -d '"[]'; }
are() { sed 's/ *#.*//' > "$T/want"; days "$1" > "$T/got"; cmp -s "$T/want" "$T/got" || { diff "$T/want" "$T/got" > "$T/out" || :; fail "$2 are not as they were made (< made, > told)"; }; }
rule() { sh "$CHECKS/decide.sh" rule "$@" > "$T/out" 2>&1 || fail "the ruling $* was refused"; }
outside() { sh "$CHECKS/decide.sh" outside "$@" > "$T/out" 2>&1 || fail 'the acceptance outside ViD was not recorded'; }
A20='ROW-001 ROW-005 ROW-008 ROW-012 ROW-013 ROW-015 ROW-016 HOS-001 SEAM-002 DIF-002 RULE-005 ROW-006 ROW-007 ROW-010 ROW-014 RULE-001 RULE-002 RULE-003 HOS-002'   # and ROW-019
each() { for _r in $A20; do printf '%s=%s ' "$_r" "$1"; done; }
history() { PCM=''; rm -rf "$T/toy" "$T/code.git" "$T/dev" "$T/gh" "$T/r"; pc_shim; pc_toy "$1" || fail 'the toy could not be made'
  [ -z "$(pace)" ] || fail 'nothing is published, and there is a history'
  on 2026-11-03; tw_hand 'row ROW-017 accepted'; pub 2 S01 ROW-003 ROW-004   # ROW-017: on the record with nothing that says when
  on 2026-11-04; dec 2 ROW-003=pass ROW-004=pass; mrg 2; word ROW-003 accepted
  on 2026-11-05; pub 3 S02 $A20 ROW-019; dec 3 $(each pass) ROW-019=miss; grep -qx 'ticket: not yet' "$T/out" || fail 'ticket 3 is not a "not yet"'
  # a journey, one part failing; then whole
  on 2026-11-06; pub 4 S04 ROW-002:2 ROW-009; dec 4 ROW-002-T1=pass ROW-002-T2=fail ROW-009=miss
  on 2026-11-09; dec 4 ROW-002-T1=pass ROW-002-T2=pass ROW-009=pass; mrg 4; word ROW-002 accepted
  # a head accepted and never merged: in GitHub manual, one of the ticket's own pull request
  on 2026-11-10; pub 5 S04 ROW-018; own 5 ROW-018=pass; grep -qx 'ticket: accepted' "$T/out" || fail 'ticket 5 is not accepted'; word ROW-018 ''
  # red at its step's close; another ticket's passing run leaves it; its own fix puts it back
  on 2026-11-11; tw_hand 'candidate 1'; sh "$GS" results-fetch > /dev/null 2>&1; sh "$GS" tw-sync > /dev/null 2>&1; fetch; cs ask S01; ok '^asked [0-9]* close S01$'; N=$(sed -n 's/^asked \([0-9]*\) close.*/\1/p' "$T/out"); C=$(sed -n 's/^commit	//p' .vid/decide/close/S01/1/ask)
  rq p1c1-1 "$C" alpha ROW-003=fail:broke ROW-004=pass; fetch; cs decide S01; word ROW-003 failing
  on 2026-11-12; pub 7 S04 ROW-011; dec 7 ROW-011=pass ROW-003=reg; mrg 7; word ROW-011 accepted; word ROW-003 failing
  on 2026-11-13; FOL=2 pub 8 S01 ROW-003; dec 8 ROW-003=pass; mrg 8; word ROW-003 accepted
  # failing in a later ticket's decision and back in one day; then failing, held the day after, and the owner's known limit
  on 2026-11-16; pub 9 S04 HOS-003; dec 9 HOS-003=miss ROW-011=regf; word ROW-011 failing; on 2026-11-16 12:00:00; dec 9 HOS-003=miss ROW-011=reg; word ROW-011 accepted
  on 2026-11-17; pub 10 S04 DIF-001; dec 10 DIF-001=owed ROW-011=regf; word ROW-011 failing
  on 2026-11-18; dec 10 DIF-001=owed ROW-011=regf; word ROW-011 held
  on 2026-11-19; rule ROW-011 limit; word ROW-011 known-limit
  # the owner's yes to a held test, before it is on the record (its day is its ticket's) and after
  on 2026-11-20; dec 9 HOS-003=miss; word HOS-003 held; rule HOS-003 accept; word HOS-003 ''; pub 11 S04 RULE-004 ROW-009; for i in 1 2 3; do dec 11 RULE-004=pass ROW-009=miss; done; word ROW-009 held; 
  on 2026-11-23; dec 9 HOS-003=miss; mrg 9; word HOS-003 accepted-by-ruling
  # accepted outside ViD, a ticket's and tests of none, one of them owed to a deploy; the same day the owner's yes to a held test
  on 2026-11-24; pub 12 S03 HOS-004 HOS-005; H=$(pc_head); outside --ticket 12 --at "$H" --words 'We accepted it at=noon, by hand'; h=$(printf %.12s "$H"); echo "step-12-$h" >> .vid/decide/merged-prs; printf 'step-12-%s\t12\t%s\t%s\n' "$h" "$H" "$H" >> .vid/decide/merges
  echo 'withdrawn 5 at=2026-11-24T09:10:00Z' >> .vid/tw/log; outside --rows 'SEAM-001 ROW-018' --words 'Seen at the demo'; rule ROW-009 accept; for r in HOS-004 HOS-005 ROW-018 ROW-009; do word $r accepted-by-ruling; done; word SEAM-001 owed
  # three weeks after its first decision, the ticket of 20
  on 2026-11-26; dec 3 $(each pass) ROW-019=pass; mrg 3; word ROW-001 accepted
  # in one release one accepted and one opened again by a landing; then a decision from before a landing, merged after it
  on 2026-11-27; landed ROW-006; word ROW-006 ''; dec 11 RULE-004=pass ROW-009=pass; mrg 11; word RULE-004 accepted
  on 2026-11-30; pub 13 S03 ROW-014; own 13 ROW-014=pass; landed ROW-014; on 2026-12-01; mrg 13; word ROW-014 ''
  # tests taken out and put back, the words of the change holding ` at=`; two plans in one day; one to a later release
  on 2026-12-02; plan drop 'ROW-010 waits, see the note at=2026-01-01T00:00:00Z' 's/ ROW-010 / /' 's/^step S02 /  step S02 /'
  printf 'ROW-010\tr1\nROW-017\tr1\n' > .vid/tw/to-place; pace | grep -q '"toPlace":1,' || fail 'of two tests to place, one in a step, not one is counted'
  on 2026-12-03; plan add 'ROW-010 again' 's/ ROW-014 / ROW-010 ROW-014 /'; plan rows 'ROW-012 out' 's/ ROW-012 / /'; on 2026-12-03 15:00:00; plan rows 'ROW-012 back' 's/ ROW-013 / ROW-012 ROW-013 /'
  # nothing moved but the plan, so no day of the project; the test is drawn in the release it is in now, all along
  pace > "$T/p"; [ "$(days 2)" = 2026-11-03,1,1,0 ] && [ "$(days 1 | head -n 1)" = 2026-11-03,0,30,0 ] || fail "ROW-017 is not in release 2: $(days 2)"
  on 2026-12-04; plan merge 'ROW-017 comes sooner' '/^step S05 /d' 's/ROW-018 HOS-003/ROW-017 ROW-018 HOS-003/' '/^needs ROW-017 /d'
  pace > "$T/p"; pace > "$T/p2"; cmp -s "$T/p" "$T/p2" || fail 'the same records gave other bytes'
  grep -q '^"pace":{"from":"2026-11-03","noDay":1,"toPlace":0,"days":\[\[' "$T/p" && [ "$(wc -l < "$T/p" | tr -d ' ')" = 1 ] || { cp "$T/p" "$T/out"; fail 'the line is not in its form'; }
  # the day, accepted by its end, in the plan at its end; accepted that day, outside ViD, added, taken out, opened again
  are p 'the days' <<'D'
2026-11-03,1,33,0,0,0,0,0   # the first ticket out; ROW-017, accepted with no day
2026-11-04,3,33,2,0,0,0,0   # ticket 2
2026-11-09,5,33,2,0,0,0,0   # the journey whole, not on the 6th, and ROW-009
2026-11-11,4,33,0,0,0,0,1   # ROW-003 red at its step's close
2026-11-12,5,33,1,0,0,0,0   # ROW-011; ROW-003 passing in its ticket is no fix
2026-11-13,6,33,1,0,0,0,0   # ROW-003's fix
2026-11-17,5,33,0,0,0,0,1   # ROW-011 failing in another ticket's decision; on the 16th it was back the same day, on the 18th held, still open
2026-11-19,6,33,1,0,0,0,0   # its known limit
2026-11-20,5,33,0,0,0,0,1   # ROW-009 held; HOS-003's yes is not on the record yet
2026-11-23,6,33,1,0,0,0,0   # HOS-003, by its ruling
2026-11-24,10,33,1,3,0,0,0   # three outside ViD, and ROW-009 by the owner's yes
2026-11-26,30,33,20,0,0,0,0   # the ticket of 20, decided "not yet" on the 5th with 19 of them accepted
2026-11-27,30,33,1,0,0,0,1   # RULE-004 accepted, ROW-006 landed
2026-11-30,29,33,0,0,0,0,1   # ROW-014 landed, and not put back by a decision from before it
2026-12-02,28,32,0,0,0,1,0   # ROW-010 out
2026-12-03,29,33,0,0,1,0,0   # and back; ROW-012 out and back within the day
D
  are 0 "release 0's days" <<'D'
2026-11-03,0,2,0
2026-11-04,2,2,2
2026-11-11,1,2,0
2026-11-13,2,2,1
D
  are 1 "release 1's days" <<'D'
2026-11-03,1,31,0
2026-11-09,3,31,2
2026-11-12,4,31,1
2026-11-17,3,31,0
2026-11-19,4,31,1
2026-11-20,3,31,0
2026-11-23,4,31,1
2026-11-24,8,31,1   # accepted that day: no outside one
2026-11-26,28,31,20
2026-11-27,28,31,1   # one came and one went
2026-11-30,27,31,0
2026-12-02,26,30,0
2026-12-03,27,31,0
D
  [ -z "$(days 2)" ] || fail 'a release with no test left has days'; ends
  # failing, then passing at the head of a pull request not merged: GitHub auto puts it back at once, GitHub manual at the merge alone, also while
  # a later head's ask has taken the place of that one's
  W=failing; [ "$1" = manual ] || W=accepted; on 2026-12-07; pub 14 S04 ROW-015; own 14 ROW-015=fail; word ROW-015 failing; on 2026-12-08; own 14 ROW-015=pass; word ROW-015 $W
  on 2026-12-09; own 14 ROW-015=fail; word ROW-015 held; rule ROW-015 more 3; last3; on 2026-12-10; own 14 ROW-015=pass; mrg 14; word ROW-015 accepted; last3 2026-12-10,29,33,1,0,0,0,0; ends; }
last3() { pace > "$T/p"; { echo 2026-12-07,28,33,0,0,0,0,1; [ "$PCM" = manual ] || printf '2026-12-08,29,33,1,0,0,0,0\n2026-12-09,28,33,0,0,0,0,1\n'; for _d; do echo "$_d"; done; } > "$T/want"
  days p | sed -n '/^2026-12-0[7-9]/,$p' > "$T/got"; cmp -s "$T/want" "$T/got" || { diff "$T/want" "$T/got" > "$T/out" || :; fail 'a pull request not merged: its days are not as they were made (< made, > told)'; }; }
# ends: the last day's count is the handed record's, of the plan's tests
ends() { n=$(sh "$CHECKS/planner.sh" steps | cut -f4 | tr ' ' '\n' | awk 'FILENAME == ARGV[1] { if ($1 == "row") S[$2] = $3; next } S[$1] ~ /^(accepted|accepted-by-ruling|paid|known-limit)$/ { n++ } END { print n + 0 }' .vid/tw/handed -)
  [ "$(days p | tail -n 1 | cut -d, -f2)" = "$n" ] || fail "the last day says $(days p | tail -n 1), the record $n"; }
history auto; history manual
# a staging run's payments, and tests accepted with nothing that says when (GitHub auto; a payment is written the same in both)
PCM='a deploy'; rm -rf "$T/toy" "$T/code.git" "$T/dev" "$T/gh" "$T/r"; pc_shim; CL_NOASK=1; cl_toy; on 2026-11-12; cl_ask; cl_c3; on 2026-11-13; cl_d1; cl_cs; on 2026-11-16; csr 1 pass; ok '^paid DIF-001$'; pace > "$T/p"
are p 'the days' <<'D'
2026-11-09,4,33,0,0,0,0,0
2026-11-16,8,33,4,0,0,0,0   # ROW-007, DIF-001, SEAM-001 and SEAM-002, owed until then
D
grep -q '"noDay":4,' "$T/p" || fail 'not the four tests with no day'; ends
exit 0
