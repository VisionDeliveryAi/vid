#!/bin/sh
# Purpose: selftest case — rule A with several DevAgents, a warning, not a ceiling (PARALLEL-DEVAGENTS §6), checks/plan.sh's admission and
# rule-a, checks/round.sh's alarms and checks/results.sh's declare, on TW's toy (its plan cut into six lanes) and the fake gh, at a ceiling
# the owner set by a recorded change (7, the toy's largest step, so its rows reach it and no step is over it). Three DevAgents each under it: every step admitted, even past where
# rule A refused, no flag; one over it: admitted, `flag rule-a <it>` once, the others nothing; its lanes moved to another with its two
# taken tickets, its rows stay its own and the other raises nothing; a budget a head report wrote (stacks=2, unverified-rows=120, no
# owner's word) reads as 60; with a registry a head report's environments: leave .vid/budget as it was. (No registry: plan-admit-tickets,
# unchanged.) Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-rule-a-warn: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
setl() { sed "$1" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; }
pub() { sed -n 's/^published [0-9]* .*step=\([^ ]*\).*/\1/p' .vid/tw/log | paste -sd ' ' -; }
ra() { sh "$CHECKS/plan.sh" rule-a 2>/dev/null | awk -F'\t' -v t="$1" 'NF == 4 && $1 == t { print $2 " " $3 }'; }
tw_toy "$T/toy"; pt_teams 'a | the pages | strict | 2' 'b | the feeds | core | 2' 'c | the mail | core | 2'
cat > "$T/blk" <<'B'
step S01 | name: save a search and read the first digest | modules: web digest | builds-on: - | rows: ROW-003 ROW-004 | lane: a-1 | kind: skeleton
step S02 | name: new jobs only | modules: ingest | builds-on: S01 | rows: ROW-001 ROW-005 ROW-008 | lane: a-1
step S03 | name: each listed once | modules: digest | builds-on: S01 | rows: ROW-012 ROW-013 ROW-015 | lane: a-2
step S06 | name: the feeds kept | modules: ingest | builds-on: S01 | rows: ROW-016 HOS-001 SEAM-002 | lane: b-1
step S07 | name: the rules of the digest | modules: digest | builds-on: S01 | rows: DIF-002 RULE-005 ROW-006 | lane: b-2
step S08 | name: the footer | modules: web mail | builds-on: S01 | rows: ROW-007 ROW-010 ROW-014 ROW-019 | lane: c-1
step S09 | name: unsubscribe and the mail provider | modules: mail | builds-on: S01 | rows: RULE-001..RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | lane: c-2
step S04 | name: limits, backups, failures and the data move | modules: digest ingest | builds-on: S02 S03 | rows: ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | lane: a-1
step S05 | name: synonym-aware search | modules: search | builds-on: S02 | rows: ROW-017 | lane: b-1
needs ROW-003 ROW-004 | -
needs ROW-001 ROW-005 ROW-008 | -
needs ROW-012 ROW-013 ROW-015 | -
needs ROW-016 HOS-001 SEAM-002 | -
needs DIF-002 RULE-005 ROW-006 | -
needs ROW-007 ROW-010 ROW-014 ROW-019 | -
needs RULE-001 RULE-002 RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | -
needs ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | -
needs ROW-017 | -
shared: web
B
awk -v B="$T/blk" '/^```vid-plan/ { print; while ((getline l < B) > 0) print l; s = 1; next } s && /^```/ { s = 0 } !s' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
sh "$CHECKS/plan.sh" change other 'six lanes' --trigger scope-change --evidence step:S02 --expect 'six lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges
# the owner's ceiling, 7, by a recorded change
printf 'unverified-rows=7\n' > .vid/budget; PH=$(grep '^plan-change ' .vid/metrics-events | tail -n 1 | sed 's/.* hash=\([^ ]*\).*/\1/')
printf 'plan-change what=other hash=%s decision=d-owner why="the owner sets the work in flight to unverified-rows=7" at=%s\n' "$PH" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/metrics-events
setl 's/^open-tickets:.*/open-tickets: 3/'; printf 'devagent: A | lanes: a-1 a-2 | stage | engineer: e-a\ndevagent: B | lanes: b-1 b-2 | engineer: e-b\ndevagent: C | lanes: c-1 c-2 | engineer: e-c\n' >> .vid/tw/settings
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); for x in a b c; do say "$RN" "vid: devagent $x | engineer: e-$x"; done
# three under the ceiling: every step admitted (rule A, at 7, would refuse the third), no flag
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; [ "$(pub)" = 'S01 S02 S06 S08' ] || fail "not every step admitted: $(pub)"; no 'rule A'; rd step; no '^flag rule-a'
[ "$(ra a)" = '3 7' ] && [ "$(ra b)" = '3 7' ] && [ "$(ra c)" = '4 7' ] || fail "rule-a reads a $(ra a), b $(ra b), c $(ra c)"
# one over: admitted, flagged once, alone
setl 's/^open-tickets:.*/open-tickets: 6/'; rd next; [ "$(pub)" = 'S01 S02 S06 S08 S03 S07 S09' ] || fail "not admitted in turn: $(pub)"; rd step; ok '^flag rule-a c: C holds 11 rows'; no '^flag rule-a [ab]'; rd step; no '^flag rule-a'
# its lanes moved to B with its two tickets taken: the rows stay C's, B raises nothing
for s in S08 S09; do n=$(sed -n "s/^published \([0-9]*\) .*step=$s .*/\1/p" .vid/tw/log); say "$n" 'vid: claimed c'; done
setl 's/^devagent: C | lanes: c-1 c-2 /devagent: C | lanes: - /; s/^devagent: B | lanes: b-1 b-2 /devagent: B | lanes: b-1 b-2 c-1 c-2 /'; rd step; no '^flag rule-a'
grep -qx 'rule-a c' .vid/decide/flags || fail "C's warning cleared when its lanes moved"; [ "$(ra c)" = '11 7' ] && [ "$(ra b)" = '6 7' ] || fail "after the move rule-a reads c $(ra c), b $(ra b)"
# a budget a head report wrote, with no owner's word: 60
printf 'stacks=2\nunverified-rows=120\n' > .vid/budget; [ "$(ra c)" = '11 60' ] || fail "a head report's budget is not read as 60: $(ra c)"
# a head report's environments: leave the budget as it was
rm -rf "$T/x"; h=$(printf %.12s "$M"); mkdir -p "$T/x/pr-77-$h-1"; printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 3\n' "$M" > "$T/x/pr-77-$h-1/results.txt"
git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm r; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/pr-77-$h-1" 2>/dev/null
sh "$GS" results-fetch > "$T/out" 2>&1 || fail 'results-fetch failed'; cp .vid/budget "$T/b0"; sh "$CHECKS/results.sh" declare --pr 77 --head "$M" > "$T/out" 2>&1 || fail 'declare failed'
ok 'environments=3'; cmp -s "$T/b0" .vid/budget || fail "a head report rewrote .vid/budget with a registry: $(cat .vid/budget)"
exit 0
