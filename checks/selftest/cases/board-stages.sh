#!/bin/sh
# Purpose: selftest case — the board shows every stage under way (LIVE-PANELS §8). On TW's toy, in GitHub auto and in GitHub manual:
# stage 0 closing with step S02 of stage 1 published is `closing` and `building`, stage 2 `later` (before, stage 1 read `later`, for
# RUN-STATE names one stage alone); a stage whose one ticket was withdrawn stays `later`, also with that ticket the only one its step
# had; posted again it is `building`, and so is a stage whose one step is closed with no ticket on record. A stage whose name is no
# number (`later`, the name a misread plan gave: put in the plan cache, whose key still holds) has `"n":null` in the console's file with
# its steps, never 0, while stage 0 keeps its 0; the engineers' console (`watch.sh refresh`, the same parse) gives null for it too.
# The board's `done:` lines hold each stage's close (RUN-FIXES-22, 9), at its own time and in its place among the others, in both modes.
# Needs jq (skips without it). Env: CHECKS.
# selftest-reads: its fixtures alone — TW's toy and the watch fixture, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'board-stages: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/pace.sh"
fail() { echo "board-stages: $*" >&2; [ ! -f "$T/b" ] || grep -E '^(counts|stage):' "$T/b" >&2; [ ! -f "$T/out" ] || sed -n 1,10p "$T/out" >&2; exit 1; }
tw_toy "$T/toy"; NP=$CHECKS/next-page.sh; J=.vid/face/console.json
mode() { printf 'setup-answered key=github-mode value="%s" words="the toy, %s" at=2026-12-01T09:00:00Z\n' "$1" "$1" >> .vid/plan/setup; }
mode auto
tw_skel || fail 'the skeleton round failed'
tw_start S02 || fail 'S02 was refused'; tw_post step S02 || fail "S02's ticket was refused"
git rev-parse HEAD > .vid/tw/applied   # GitHub manual reads the applied spec
bd() { sh "$NP" board > "$T/b" 2> "$T/out" || fail "next-page.sh board failed ($M)"; }
st() { sed -n "s/^stage: $1 | [^|]* | \([a-z]*\) | .*/\1/p" "$T/b"; }
are() { bd; [ "$(st 0) $(st 1) $(st 2)" = "$1" ] || fail "$2 ($M): stages 0, 1 and 2 read '$(st 0) $(st 1) $(st 2)', not '$1'"; }
cp .vid/tw/log "$T/log"; cp .vid/tw/handed "$T/handed"
for M in auto manual; do mode "$M"; cp "$T/log" .vid/tw/log; cp "$T/handed" .vid/tw/handed
  grep -q '^stage: 0' .vid/RUN-STATE.md || fail 'the toy is not at stage 0: nothing is proved'
  are 'closing building later' 'stage 0 closing while a step of stage 1 has its ticket'
  # stage 2: a ticket withdrawn alone starts nothing; posted again, it does
  printf 'published 90 kind=step step=S05 at=2026-12-02T09:00:00Z\nwithdrawn 90 decision=none at=2026-12-02T10:00:00Z\n' >> .vid/tw/log
  are 'closing building later' 'a withdrawn ticket alone'
  printf 'published 91 kind=step step=S05 at=2026-12-02T11:00:00Z\n' >> .vid/tw/log
  are 'closing building building' 'a ticket posted after a withdrawn one'
  # a step closed, its ticket on no record
  cp "$T/log" .vid/tw/log; tw_hand 'closed S05'; are 'closing building building' 'a closed step with no ticket'
  # a stage's close is among what was done, each time it closed, in the order of time (RUN-FIXES-22, 9)
  cp .vid/metrics-events "$T/ev" 2>/dev/null || : > "$T/ev"; printf 'published 95 kind=step step=S05 at=2026-12-03T10:00:00Z\n' >> .vid/tw/log; printf 'stage-closed n=0 sha=0123456789ab ready rows=4 debt=0 at=2026-12-03T09:00:00Z\nstage-closed n=0 sha=1123456789ab ready rows=4 debt=0 at=2026-12-03T11:00:00Z\n' >> .vid/metrics-events; bd
  [ "$(grep '^done: 2026-12-03' "$T/b" | tr '\n' '+')" = 'done: 2026-12-03T09:00:00Z | stage 0 closed+done: 2026-12-03T10:00:00Z | ticket #95 published for S05+done: 2026-12-03T11:00:00Z | stage 0 closed+' ] || fail "($M) the stage's close is not among what was done: $(grep '^done:' "$T/b" | tail -n 4)"
  cp "$T/ev" .vid/metrics-events; cp "$T/log" .vid/tw/log
  # rows accepted: the plan's tests alone, as the Progress tab counts them; one that left the plan is not among them
  n=$(pf_done); tw_hand 'row ROW-999 accepted'; tw_hand 'row ROW-017 paid'; bd; [ "$(pf_done)" = $((n + 1)) ] || fail 'the toy has no such test: nothing is proved'
  grep -q "^counts: .* | rows accepted $((n + 1)) | " "$T/b" || fail "($M) the board counts other than the plan's $((n + 1)) accepted tests"; done

# a stage whose name is no number
mode auto; cp "$T/log" .vid/tw/log; cp "$T/handed" .vid/tw/handed; M=auto
sh "$NP" console > "$T/out" 2>&1 || fail 'the console was not written'
q() { jq -c "$1" "$J"; }
[ "$(q '[.board.stages[] | [.n, .state]]')" = '[[0,"closing"],[1,"building"],[2,"later"]]' ] || fail "the console's stages: $(q '[.board.stages[] | [.n, .state]]')"
awk -F'\t' -v OFS='\t' '$1 == "S" && $2 == "S05" { $4 = "later" } { print }' .vid/face/plan.cache > "$T/pc"; cmp -s "$T/pc" .vid/face/plan.cache && fail 'the plan cache did not change'
cat "$T/pc" > .vid/face/plan.cache; sh "$NP" console > "$T/out" 2>&1 || fail 'the console was not written with a stage named later'
bd; grep -q '^stage: later | ' "$T/b" || fail 'the board has no stage named later: nothing is proved'
[ "$(q '[.board.stages[] | [.n, .steps, [.waves[].steps[].id]]]')" = '[[0,1,["S01"]],[1,3,["S02","S03","S04"]],[null,1,["S05"]]]' ] || fail "a stage named later is not null with its steps: $(q '[.board.stages[] | [.n, .steps, [.waves[].steps[].id]]]')"

# the engineers' console, through the same parse
( T=$T/wp; mkdir -p "$T"; HOME=$T/home; mkdir -p "$HOME"; export HOME; . "$CHECKS/selftest/fixtures/watch-project.sh"; wp_build
  { cat "$T/gh/issues/2/body"; echo 'stage: later | Stage later | later | 0 | steps 0 of 0 closed'; } > "$T/b2" && cp "$T/b2" "$T/gh/issues/2/body"
  ( cd "$T/w" && FAKE_GH_LOGIN=ana-eng sh "$CHECKS/watch.sh" refresh ) > "$T/out" 2>&1 < /dev/null || { cat "$T/out" >&2; exit 1; }
  n=$(jq -c '[.board.stages[].n]' "$T/w/.vid-watch/console.json"); [ "$n" = '[0,1,null]' ] || { echo "the engineers' console: $n" >&2; exit 1; } ) || fail "the engineers' console does not give a stage named later as null"
exit 0
