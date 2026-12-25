#!/bin/sh
# Purpose: selftest case — a close report that lacks rows (PH-2), checks/results.sh, close.sh and queue.sh on the writer's toy and the fake gh, in
# GitHub auto and GitHub manual. A step's close whose chunk report has no case of a row, or of a journey's transition: no failure and no
# question, one `vid: again <chunk>` whose why: names them, and none at the next step before a new report; then whole: closed; or short of
# the same row again: red for it, as before. A row that failed beside one with no case: red at once, its fix line the failed row's alone;
# the failed row ruled a known limit, the close is owed again, whole (a stage's staging run, its ask still open, goes on by one again). Beside a row that could not run: asked again, as before. A loss, then
# a short report: the owner's question at once. A red chunk's question goes once its newest report is green while another chunk is
# out, and gives way when other rows are red. A stage's run that passed shows no chunk, twice or shrink question left in its items; its
# grade's stays, and the file is not changed. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; MD=auto
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "close-short-report: $MD: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
step() { cd "$T"; rm -rf "$T"/*; mkdir -p "$T/r"; tw_toy "$T/$MD"; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round .vid/decide .vid/tw/out
  [ "$MD" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual, the self-test" at=2026-11-09T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
  X=$(git --git-dir="$T/code.git" rev-parse main); printf 'close-chunk-minutes: 20\nclose-wait-minutes: 600\n' >> .vid/tw/settings
  printf '# t\n\n## Header\n\n- number: 1\n- kind: skeleton\n\n## Rows\n\n> ROW-003 | behavior | a | b | n/a | x | REQ-001 | o\n- ROW-003 marks: none\n> ROW-004 | journey | j | b | n/a | x transitions: 1. a 2. b | REQ-001 | o\n- ROW-004 marks: journey\n\n## Regression rows\n\n- ROW-001\n' > .vid/tw/out/issue-1.md
  printf 'published 1 kind=skeleton step=S01 rows=ROW-003,ROW-004 at=2026-11-09T10:00:00Z\n' >> .vid/tw/log; gh issue create -R $R --title t --body b > /dev/null
  printf 'step-1-x\n2\n' > .vid/decide/merged-prs; printf '2\t1\t%s\t%s\n' "$X" "$X" > .vid/decide/merges; printf 'engines alpha beta | stand-in: results reader\n' >> .vid/tw/handed
  cs ask S01; N=$(sed -n 's/^asked \([0-9]*\) close.*/\1/p' "$T/out"); [ -n "$N" ] || fail 'no ask'; K=.vid/decide/close/S01/1; B=$T/gh/issues/$N
  grep -q '^chunk	p1c1	alpha	ROW-003 ROW-004 ROW-001$' $K/ask && grep -q '^chunk	p2c1	beta	' $K/ask && [ "$(grep -c '^chunk' $K/ask)" = 2 ] || fail "the toy's chunks: $(cat $K/ask)"
  rm -rf "$T/keep"; mkdir "$T/keep"; cp -Rp "$T/$MD" "$T/keep/p"; cp -Rp "$T/gh" "$T/keep/gh"; cp -Rp "$T/code.git" "$T/keep/code"; }
fresh() { cd "$T"; rm -rf "$T/$MD" "$T/gh" "$T/code.git" "$T/r"; cp -Rp "$T/keep/p" "$T/$MD"; cp -Rp "$T/keep/gh" "$T/gh"; cp -Rp "$T/keep/code" "$T/code.git"; mkdir "$T/r"; cd "$T/$MD"; }
rd() { fetch; cs decide S01; [ "$RC" = 0 ] || fail "decide failed ($RC)"; }
a1() { k1=$1; shift; rq "p1c1-$k1" "$X" alpha "$@"; }
whole() { rq "$1" "$X" "$2" ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-001=pass; }
agains() { grep -lx 'vid: again p1c1' "$B"/comments/* 2>/dev/null | grep -c . || true; }
lastsays() { l=$(ls "$B/comments" | sort -n | tail -n 1); grep -qxF "$1" "$B/comments/$l" || { cp "$B/comments/$l" "$T/out"; fail "the again does not say: $1"; }; }
its() { [ "$(cat $K/items)" = "$1" ] || { cp $K/items "$T/out"; fail "the items are not: $1"; }; }
fixl() { grep '^fix ' .vid/tw/handed || true; }
steps() { step
  # a report short of a row and of a transition: asked again once, saying which; nothing at the next step; then whole, closed
  whole p2c1-1 beta; a1 1 ROW-003=pass ROW-004-T1=pass; rd; ok '^close-again S01 p1c1$'; no '^close-red'; no '^failing '; lastsays 'why: the report holds no case of ROW-004-T2, ROW-001; the next report may hold those rows alone'; its ''; [ -z "$(fixl)" ] || fail 'a fix line for a short report'
  rd; no '^close-'; [ "$(agains)" = 1 ] || fail "asked again $(agains) times"; whole p1c1-2 alpha; rd; ok '^closed S01$'
  # short of the same row again: red for it, as before; the transition the second report holds is not
  fresh; whole p2c1-1 beta; a1 1 ROW-003=pass ROW-004-T1=pass; rd; a1 2 ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass; rd; ok '^close-red S01 p1c1 alpha:ROW-001$'; ok '^failing ROW-001$'; its 'red p1c1 alpha:ROW-001'; fixl | grep -q '^fix ROW-001 | ' || fail 'no fix line for the row missing twice'
  # a failed row beside one with no case: red at once, the failed one alone; it ruled a known limit, the close is owed again, whole
  fresh; whole p2c1-1 beta; a1 1 ROW-003=fail:broke ROW-004-T1=pass ROW-004-T2=pass; rd; ok '^close-red S01 p1c1 alpha:ROW-003$'; no '^close-again'; no '^failing ROW-001$'; its 'red p1c1 alpha:ROW-003'; fixl | grep -q '^fix ROW-003 | ' && ! fixl | grep -q ROW-001 || fail "the fix line: $(fixl)"
  ok '^close-done S01$'; limit ROW-003 2; rd; no '^close-again'; no '^closed'; [ "$(agains)" = 0 ] || fail 'asked again on an ask that ended'; cs owed; ok '^close S01$'
  # beside a row that could not run: asked again, as before
  fresh; whole p2c1-1 beta; a1 1 ROW-003=fail:broke ROW-004-T1=err:setup:\ no\ door ROW-004-T2=pass; rd; ok '^close-again S01 p1c1$'; no '^close-red'
  # a loss, then a short report: the owner's question at once
  fresh; whole p2c1-1 beta; printf 'vid: lost p1c1 0\nby: DM\n' > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null; rd; ok '^close-again S01 p1c1$'; a1 1 ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass; rd; ok '^close-lost S01 p1c1$'; its 'lost p1c1 ROW-001 #1'; [ "$(agains)" = 1 ] || fail 'a second again'
  # a red chunk's question, another chunk still out: gives way to the rows red now, and goes once the chunk is green
  fresh; a1 1 ROW-003=fail:broke ROW-004-T1=pass ROW-004-T2=pass ROW-001=pass; rd; its 'red p1c1 alpha:ROW-003'; [ -n "$(qn 'chunk p1c1, failing')" ] || fail 'no question for a red chunk'
  a1 2 ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-001=fail:broke; rd; its 'red p1c1 alpha:ROW-001'
  whole p1c1-3 alpha; rd; its ''; [ -z "$(qn 'chunk p1c1, failing')" ] || fail 'a green chunk keeps its question'; no '^closed'; }
steps; MD=manual; steps
MD=stage; cd "$T"; rm -rf "$T"/*; cl_toy; cl_c3; ok '^stage-c3 1 passed$'
# the staging run: a failed row beside one with no case, the failed one ruled a known limit: its ask, open still, goes on, and passes once whole
cl_d1; cl_cs; set -- $CSR; [ $# -ge 2 ] || fail "the toy's staging rows: $CSR"; F1=$1; shift 2; ROWS="$F1 $*"; csr 1 pass "$F1=fail:broke"; ok "^close-red staging-1 p1c1 alpha:$F1\$"; [ -f $K/cs/done ] || fail 'the red staging run is not done'
limit "$F1" "$C3N"; cs decide --stage 1; ok '^close-again staging-1 p1c1$'; [ ! -f $K/cs/done ] || fail 'the run asked again still reads done'; ROWS=$CSR; csr 2 pass; [ -f $K/cs/passed ] || fail 'the whole staging run did not pass'
# both runs passed: no question of their chunks, the grade's own stays, the files unchanged
printf 'red p1c1 alpha:ROW-001\ntwice ROW-006 now: its test in alpha · before: its test in alpha\nshrink 1@ROW-001 ROW-001 · before: ROW-006\nlost p2c1 ROW-002 #1\n' > "$T/old"; cp "$T/old" $K/cs/items; { cat "$T/old"; echo 'lost s1 #1'; } > $K/items; c0=$(cksum $K/items $K/cs/items)
lines() { sh "$QS" sync > "$T/out" 2>&1 || fail 'the sync failed'; grep -E 'the close of (stage-1|staging-1|stage-1/)' .vid/RUN-STATE.md > "$T/out" || true; }
for MD in 'stage, auto' 'stage, manual'; do rm -f $K/passed $K/cs/passed; lines; [ "$(grep -c . "$T/out")" -ge 7 ] || fail 'the toy questions are not there while the runs are out'
  : > $K/passed; : > $K/cs/passed; lines; [ "$(grep -c . "$T/out")" = 1 ] && grep -q 'its grade S1' "$T/out" || fail 'a run that passed keeps a question'; [ "$(cksum $K/items $K/cs/items)" = "$c0" ] || fail 'a record was rewritten'
  printf 'setup-answered key=github-mode value="manual" words="manual, the self-test" at=2026-11-09T09:00:00Z\n' >> .vid/plan/setup; done
exit 0
