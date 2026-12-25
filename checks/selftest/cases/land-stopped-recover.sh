#!/bin/sh
# Purpose: selftest case — a landing ended from outside is rolled back before anything else (FP-P2 OW-5). On the writer's toy in GitHub auto
# (fixtures/tw-toy.sh, the skeleton round, S02 and S03 closed, S04 started) a draft makes two commits (the law, then PLAN.md); a pre-commit hook
# waits only in the live repository (not in the dry run's scratch copy) at the second commit; the landing is started and stopped with KILL (the
# landing, its git and the hook) there. Then: github.sh state-save refuses, naming .vid/landing; round.sh read recovers first (`land
# recovered: …`): HEAD is the base, .vid/decide, .vid/tw/handed, .vid/tw/log, .vid/metrics-events (but the land-recovered line) and
# RUN-STATE's plan block, stage: and beside: as before (one a re-cut had taken out put back once), no index.lock, no .vid/landing; the same landing then lands. Also, on marks written as a
# landing writes them: one whose h is this live shell is left alone; one with no ready is removed with nothing else touched; one made in
# GitHub manual (bk-withdrawn), with .vid/next/withdrawn changed after it, is recovered with withdrawn as before; queue.sh answer, queue.sh
# control beside and github.sh tw-hand recover first, before reading anything (and land.sh draft, land.sh <n>, next-move.sh call and connect.sh start,
# each printing the recovery's line first); a queue.sh answer whose landing child alone is stopped recovers before its
# sync; a commit made by hand after a kill runs its hooks without any recovery, and the next recovery refuses, naming that commit, and
# keeps .vid/landing. VID_LAND_QUIET=1 (the quiet wait, in seconds). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_SAVE_AT 2>/dev/null || true
T=$(mktemp -d); trap 'rm -f "$T/hold"; rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
VID_LAND_QUIET=1; export VID_LAND_QUIET
fail() { echo "land-stopped-recover: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
: > "$T/out"; LS=$CHECKS/land.sh
. "$CHECKS/selftest/fixtures/tw-toy.sh"
HERE=$CHECKS; . "$CHECKS/lib.sh"
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
LIVE=$(pwd -P)
printf 'none\n' > "$T/rv"; sed "s/^open-tickets: 2$/open-tickets: 9/" .vid/tw/settings > "$T/st" && cp "$T/st" .vid/tw/settings
tw_start S02 || fail "S02 was refused: $(cat "$T/start")"; tw_start S03 || fail "S03 was refused: $(cat "$T/start")"
tw_closed S02; tw_closed S03; tw_start S04 || fail "S04 was refused: $(cat "$T/start")"
# the hook: in the live repository alone, the second commit waits while $T/hold exists
mkdir -p "$T/hooks"; cat > "$T/hooks/pre-commit" <<EOF
#!/bin/sh
[ "\$(cd "\$(git rev-parse --show-toplevel)" && pwd -P)" = "$LIVE" ] || exit 0
n=\$((\$(cat "$T/n" 2>/dev/null || echo 0) + 1)); echo "\$n" > "$T/n"
[ "\$n" = 2 ] && [ -f "$T/hold" ] || exit 0
echo \$\$ > "$T/waiting"; while [ -f "$T/hold" ]; do sleep 0.2; done
EOF
chmod +x "$T/hooks/pre-commit"; git config core.hooksPath "$T/hooks"
# the draft: ROW-021 in S04 (the law commit) and a line of PLAN.md (the plan file's commit)
draft_() { # <row> <why> <PLAN.md line>
  awk -v r="$1" '/^ROW-020 \|/ { print; print r " | behavior | REQ-001 | (process) | n/a | A job read twice in a day is listed once with its first read time. Fails if a second read moves its time. | REQ-001 | owed: spec-only — ticket"; next } { print }' INVENTORY.md > "$T/inv" && cp "$T/inv" INVENTORY.md
  sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' | sed "s/^\(step S04 .*rows: [^|]*RULE-004\) /\1 $1 /; s/^\(needs ROW-002 .*RULE-004\) /\1 $1 /" > "$T/plan"
  printf '\n%s\n' "$3" >> PLAN.md
  sh "$LS" draft --review "$T/rv" --why "$2" --plan "$T/plan" > "$T/out" 2>&1; }
draft_ ROW-021 'ROW-021 added to S04' 'A note for the reader: the digest keeps its order.' || fail 'draft 1 was refused'; grep -qx 'draft 1' "$T/out" || fail 'no draft 1'
B=$(git rev-parse HEAD)
snap() { rm -rf "$T/s"; mkdir -p "$T/s"; cp -R .vid/decide "$T/s/decide"; for f in .vid/tw/handed .vid/tw/log .vid/metrics-events; do cp "$f" "$T/s/$(basename "$f")"; done
  plan_block > "$T/s/planblk"; grep -e '^stage:' -e '^beside:' .vid/RUN-STATE.md > "$T/s/stage" || :; }
same() { # <what>: the records as snapped, metrics-events a prefix followed by the land-recovered line
  diff -r "$T/s/decide" .vid/decide > "$T/out" 2>&1 || fail "$1: .vid/decide is not as before"
  for f in handed log; do cmp -s "$T/s/$f" ".vid/tw/$f" || { diff "$T/s/$f" ".vid/tw/$f" > "$T/out" 2>&1 || :; fail "$1: .vid/tw/$f is not as before"; }; done
  k=$(wc -l < "$T/s/metrics-events" | tr -d ' '); head -n "$k" .vid/metrics-events | cmp -s - "$T/s/metrics-events" || fail "$1: .vid/metrics-events is not as before"
  sed -n "$((k + 1))p" .vid/metrics-events | grep -q "^land-recovered draft=$2 base=" || { tail -n 3 .vid/metrics-events > "$T/out"; fail "$1: no land-recovered line right after the events as before"; }
  plan_block | cmp -s - "$T/s/planblk" || fail "$1: RUN-STATE's plan block is not as before"
  [ "$(grep -e '^stage:' -e '^beside:' .vid/RUN-STATE.md || :)" = "$(cat "$T/s/stage")" ] || fail "$1: RUN-STATE's stage: or beside: is not as before"; }
kids() { ps -Ao pid=,ppid= | awk -v r="$1" '{ P[$1] = $2 } END { K[r] = 1; do { c = 0; for (p in P) if (!(p in K) && (P[p] in K)) { K[p] = 1; c = 1 } } while (c); for (p in K) print p }'; }
waitfor() { # <file> <pid of the background job>: until the hook waits (at most 240 s)
  _w=0; until [ -f "$1" ]; do kill -0 "$2" 2>/dev/null || return 1; _w=$((_w + 1)); [ "$_w" -lt 1200 ] || return 1; sleep 0.2; done; }
killland() { # the landing (its pid in .vid/landing/h), its git and the hook, with KILL
  lp=$(cut -d' ' -f1 .vid/landing/h 2>/dev/null || true); [ -n "$lp" ] || fail 'the landing wrote no .vid/landing/h before its commits'
  kill -STOP "$lp" 2>/dev/null || :; for p in $(kids "$lp"); do kill -KILL "$p" 2>/dev/null || :; done; }
sed 's/^run:.*/&\
beside: 0/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md; grep -qx 'beside: 0' .vid/RUN-STATE.md || fail 'the scene is wrong: no beside line'
snap; rm -f "$T/n"; touch "$T/hold"
( sh "$LS" 1 --words 'Yes, land it' > "$T/land1" 2>&1 ) & J=$!
waitfor "$T/waiting" "$J" || { for p in $(kids "$J"); do kill -KILL "$p" 2>/dev/null || :; done; cp "$T/land1" "$T/out"; fail 'the landing did not reach its second commit'; }
[ -d .vid/landing ] || { for p in $(kids "$J"); do kill -KILL "$p" 2>/dev/null || :; done; fail 'the landing made no .vid/landing before its records (the base keeps none: after a kill its records and commits stand)'; }
killland; wait "$J" 2>/dev/null || :; rm -f "$T/hold"
[ "$(git rev-list "$B..HEAD" | wc -l | tr -d ' ')" = 1 ] || fail 'the kill did not stop the landing between its two commits'
# a save refuses, naming the landing
RC=0; sh "$CHECKS/github.sh" state-save > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'a landing stopped before it ended (.vid/landing): run sh checks/land.sh recover first' "$T/out" || fail 'state-save did not refuse while a stopped landing is marked'
# round.sh read recovers first
sh "$CHECKS/round.sh" read > "$T/rr" 2>&1 || :
grep -q "^land recovered: the landing of draft 1 stopped before it ended; rolled back to $(printf %.12s "$B"), nothing landed" "$T/rr" || { cp "$T/rr" "$T/out"; fail 'round.sh read did not recover the stopped landing'; }
[ "$(git rev-parse HEAD)" = "$B" ] || fail 'after the recovery HEAD is not the base'
[ -z "$(git status --porcelain -- INVENTORY.md PLAN.md)" ] || fail 'after the recovery a spec file is not the base'"'"'s'
[ ! -e "$(git rev-parse --git-dir)/index.lock" ] && [ ! -e .vid/landing ] || fail 'after the recovery index.lock or .vid/landing is left'
same 'after the recovery' 1
# the same landing then lands
sh "$LS" 1 --words 'Yes, land it' > "$T/out" 2>&1 || fail 'the same landing did not land after the recovery'
grep -q '^landed 1 at ' "$T/out" && [ ! -e .vid/landing ] || fail 'no landed line, or the mark left after a landing'
[ "$(git rev-list "$B..HEAD" | wc -l | tr -d ' ')" = 2 ] || fail 'the landing did not make its two commits'
# marks written as a landing writes them: mark <h line> [ready] [manual]
mark() { rm -rf .vid/landing; mkdir .vid/landing; M=.vid/landing; echo "$1" > "$M/h"; git rev-parse HEAD > "$M/base"; echo 9 > "$M/draft"; cp -R .vid/decide "$M/bk-decide"
  for f in .vid/tw/handed .vid/tw/log .vid/RUN-STATE.md .vid/metrics-events; do cp "$f" "$M/bk-$(basename "$f")"; done; cp -R .vid/plans "$M/bk-plans"; cp -R .vid/plan "$M/bk-plan"
  plan_block > "$M/bk-planblk"; sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md | head -n 1 > "$M/bk-stage"
  [ "${3:-}" != manual ] || { if [ -f .vid/next/withdrawn ]; then cp .vid/next/withdrawn "$M/bk-withdrawn"; else : > "$M/bk-withdrawn-none"; fi; }
  [ "${2:-}" != ready ] || : > "$M/ready"; }
deadpid() { sh -c 'echo $$'; }
DP="$(deadpid) 1"
mark "$$ $(pstamp $$)" ready; sh "$LS" recover > "$T/out" 2>&1 || fail 'a recovery with a live landing failed'
[ -f .vid/landing/ready ] || fail 'a mark whose h is a live process was recovered'
H=$(git rev-parse HEAD); cp .vid/tw/log "$T/log0"; mark "$DP"; echo 'a line after the mark' >> .vid/tw/log
sh "$LS" recover > "$T/out" 2>&1 || fail 'a recovery of a mark with no ready failed'
[ ! -e .vid/landing ] && [ "$(git rev-parse HEAD)" = "$H" ] && grep -q 'a line after the mark' .vid/tw/log || fail 'a mark with no ready was not removed, or something else was touched'
cp "$T/log0" .vid/tw/log
mkdir -p .vid/next; printf '7\tabc\t2026-12-01T00:00:00Z\ta withdrawn ask\n' > .vid/next/withdrawn; cp .vid/next/withdrawn "$T/wd0"
mark "$DP" ready manual; printf '8\tdef\t2026-12-01T00:00:01Z\tanother\n' >> .vid/next/withdrawn
sh "$LS" recover > "$T/out" 2>&1 || fail 'a manual mark was not recovered'
cmp -s .vid/next/withdrawn "$T/wd0" && [ ! -e .vid/landing ] || fail 'a manual mark recovered without .vid/next/withdrawn as before'
for e in 'queue.sh answer' 'github.sh tw-hand'; do cp .vid/tw/log "$T/log0"; mark "$DP" ready; echo 'a line after the mark' >> .vid/tw/log
  sh "$CHECKS/${e% *}" ${e#* } > "$T/out" 2>&1 || :
  grep -q '^land recovered: the landing of draft 9' "$T/out" && [ ! -e .vid/landing ] && cmp -s .vid/tw/log "$T/log0" || fail "$e did not recover first"; done
# a re-cut killed past its stage move: the yes it ended and the offer it closed are back, the line once; the owner's word then said recovers first
printf '1\t2026-11-09T09:00:00Z\tnothing\tThe next stage?\tbeside:0\n' > .vid/decide/queue/own; snap; mark "$DP" ready; sed '/^beside:/d; s/^stage:.*/stage: 1/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md; printf '1\t2026-11-09T09:00:00Z\tnothing\tThe next stage?\tbeside:cut\n' > .vid/decide/queue/own
cp -Rp .vid "$T/vidk"; sh "$LS" recover > "$T/out" 2>&1 || fail 'a re-cut killed past its stage move was not recovered'; same 'a re-cut killed past its stage move' 9; [ "$(grep -n '^beside: 0$' .vid/RUN-STATE.md | cut -d: -f1)" = "$(($(grep -n '^run:' .vid/RUN-STATE.md | cut -d: -f1) + 1))" ] || fail 'the beside line is not back once, after run:'
rm -rf .vid; cp -Rp "$T/vidk" .vid; sh "$CHECKS/queue.sh" control beside off 'Not now' > "$T/out" 2>&1 || :; head -n 1 "$T/out" | grep -q '^land recovered: ' && [ ! -e .vid/landing ] && ! grep -q '^beside:' .vid/RUN-STATE.md || fail 'the word on two stages at once did not recover first, or was undone'
rm -rf .vid; cp -Rp "$T/vidk" .vid; sh "$LS" recover > "$T/out" 2>&1 || fail 'the same mark was not recovered again'; rm -f .vid/decide/queue/own
# a queue.sh answer whose landing child alone is stopped recovers before its sync
B2=$(git rev-parse HEAD); draft_ ROW-022 'ROW-022 added to S04' 'A second note for the reader.' || fail 'draft 2 was refused'; grep -qx 'draft 2' "$T/out" || fail 'no draft 2'
sh "$CHECKS/queue.sh" ask draft 2 > "$T/out" 2>&1 || fail 'draft 2 could not be asked on the queue'
snap; rm -f "$T/n" "$T/waiting"; touch "$T/hold"
( sh "$CHECKS/queue.sh" answer draft:2 yes 'Yes, land it' > "$T/qa" 2>&1 ) & J=$!
waitfor "$T/waiting" "$J" || { for p in $(kids "$J"); do kill -KILL "$p" 2>/dev/null || :; done; cp "$T/qa" "$T/out"; fail 'the answer did not reach the landing'"'"'s second commit'; }
killland; rm -f "$T/hold"; wait "$J" 2>/dev/null || :
grep -q '^land recovered: the landing of draft 2' "$T/qa" || { cp "$T/qa" "$T/out"; fail 'queue.sh answer did not recover after its landing child was stopped'; }
[ "$(git rev-parse HEAD)" = "$B2" ] && [ ! -e .vid/landing ] || fail 'after the answer HEAD is not the base, or the mark is left'
# a commit by hand after a kill: its hooks run with no recovery; the next recovery refuses, naming it, and keeps the mark
H=$(git rev-parse HEAD); mark "$DP" ready; git commit -q --allow-empty -m 'a commit made by hand' || fail 'the hand commit failed'
[ -f .vid/landing/ready ] || fail 'a hand commit recovered the landing'
C=$(git rev-parse HEAD); RC=0; sh "$LS" recover > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q "commit $(printf %.12s "$C") (a commit made by hand)" "$T/out" && [ -f .vid/landing/ready ] && [ "$(git rev-parse HEAD)" = "$C" ] || fail 'a recovery rolled back over a commit not the landing'"'"'s, or did not name it'
# the other named entries (FP-P2 OW-5 §4.4) recover first, their first line the recovery's: land.sh draft and <n>, next-move.sh call,
# connect.sh start (last: its start goes on to restore, take the lock and refresh checks/)
rm -rf .vid/landing; git reset -q --soft "$H"; BAD=''
for e in 'land.sh draft' 'land.sh 9' 'next-move.sh call' 'connect.sh start'; do mark "$DP" ready
  sh "$CHECKS/${e% *}" ${e#* } > "$T/out" 2>&1 < /dev/null || :
  head -n 1 "$T/out" | grep -q '^land recovered: the landing of draft 9' && [ ! -e .vid/landing ] || { BAD="$BAD, $e ($(head -n 1 "$T/out" | cut -c1-80))"; rm -rf .vid/landing; }; done
[ -z "$BAD" ] || fail "these entries did not recover first: ${BAD#, }"
exit 0
