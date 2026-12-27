#!/bin/sh
# Purpose: selftest case — BL2-1 D1, DevAgent posts on its notes branch what it keeps only on its machine, on the fake gh and the fixture project.
# run.sh writes run.txt (ask or here, started, and at its end ended, exit and report) on a pushed run, a failed one and a --here run. In a conversation
# (agents: conversation): the save list holds live.txt and runs.txt; the ended runs are appended once, a folder with no run.txt (an older run, a grade
# folder) never; a step with nothing changed makes no commit; `working` after start and on the notes branch before done, `waiting` after done; a live
# agent and a live run are listed, an ended one is not; a run with a pid and stamp, a dead process and no end is not listed as going and is appended
# as `gone`; run.sh wait retiring a run gone with no exit posts it ended at once; dm.sh live waits for the notes lock a live process holds,
# then reads the run folders afresh, and a stop written while it waits stands; a conversation step's save waits for it the same way; run.sh wait
# retiring a gone run under the lock writes no exit file before its end is posted; a lock left by a dead process is taken over, and so is one over a
# minute old that names nobody (no pid, or an empty one), while a young one, and an old one whose holder lives, are kept; run.sh start,
# a foreground run's start and the run's end each post the run (going, then in runs.txt); at `dm.sh stopped` live.txt is stopped with its words and
# lists nothing going, and a run ending after it is appended at the next step; runs.txt past 2,000 runs folds the oldest into `before`, the total
# kept, under 1 MB. In the loop (agents: command): `working` in a pass, `waiting` at the tick that finds it ended; an idle tick with an agent ending
# makes a save, one with nothing changed no commit; `stopped` with the words at halt and at haltq, nothing going, and a run ending after the halt
# appended at the next start. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; RUN=$RT/devagent/test-manager/run.sh
T=$(cd "$(mktemp -d)" && pwd -P); PS=''; LP=''
# what the case started is stopped by its recorded pid alone
trap 'for p in $PS $LP; do kill -9 "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-live-notes: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t'); ISO='[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z'
code() { git init -q --bare "$1"; git -C "$1" symbolic-ref HEAD refs/heads/main; git -C "$T/s" push -q "$1" HEAD:refs/heads/main; }
git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; code "$T/code.git"
gh_fake; sp_project; g() { gh "$@" > /dev/null; }
W=$T/work; S=$W/dev-setup.txt; H=$(printf %s "$SP_C" | cut -c1-12); CG=$T/code.git
rf() { d=''; for f in "$W"/runs/*/run.txt; do [ "$(sed -n 1p "$f")" != "ask $1" ] || d=${f%/run.txt}; done; echo "$d"; }
rtx() { sed -n "s/^$2 //p" "$1/run.txt"; }
nb() { git -C "$CG" show "refs/heads/vid-dev/notes:$1" 2>/dev/null || true; }
ncount() { git -C "$CG" rev-list --count refs/heads/vid-dev/notes 2>/dev/null || echo 0; }
st() { nb live.txt | sed -n 1p | cut -f2; }
# run.txt: a pushed run, a failed one (its commit not on origin), a --here run
RC=0; sh "$RUN" run --setup "$S" --ask "pr-1-$H" --commit "$SP_C" --select ROW-001 --engines alpha > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "a pushed run ($RC)"
D1=$(rf "pr-1-$H"); [ -n "$D1" ] || fail 'a pushed run wrote no run.txt'
[ "$(rtx "$D1" exit)" = 0 ] && [ "$(rtx "$D1" report)" = "pr-1-$H-1" ] && rtx "$D1" started | grep -Eqx "$ISO" && rtx "$D1" ended | grep -Eqx "$ISO" || fail "a pushed run's run.txt: $(cat "$D1/run.txt")"
Z=0123456789abcdef0123456789abcdef01234567; RC=0; sh "$RUN" run --setup "$S" --ask req-5-p1c1 --commit "$Z" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "a run of a commit not on origin ($RC)"
D2=$(rf req-5-p1c1); [ -n "$D2" ] && [ "$(rtx "$D2" exit)" = 1 ] && [ "$(rtx "$D2" report)" = - ] && rtx "$D2" ended | grep -Eqx "$ISO" || fail "a failed run's run.txt: $(cat "$D2/run.txt" 2>/dev/null)"
git clone -q "$T/origin.git" "$W/bu"; sed 's|^repo: .*|repo: /nowhere|' "$S" > "$W/e.txt"; echo 'entry: the product line of start:' >> "$W/e.txt"
RC=0; sh "$RUN" run --setup "$W/e.txt" --here "$W/bu" --select ROW-001 > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "a --here run ($RC)"
D3=$(rf here); [ -n "$D3" ] && [ "$(rtx "$D3" exit)" = 0 ] && [ "$(rtx "$D3" report)" = - ] || fail "a --here run's run.txt: $(cat "$D3/run.txt" 2>/dev/null)"
# folders with no run.txt: an older run (dead, no exit) and a grade folder
mkdir -p "$W/runs/old-1" "$W/runs/grade-9"; sh -c 'exit 0' & p=$!; wait "$p" || true; echo "$p" > "$W/runs/old-1/pid"
# a conversation: the first step posts both records, the ended runs once
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$T/note"
RC=0; sh "$DM" here "$T/note" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here ($RC)"; DM_WORK=$W; export DM_WORK
step() { RC=0; sh "$DM" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "dm.sh $* ($RC)"; }
step next; git -C "$CG" ls-tree --name-only refs/heads/vid-dev/notes | grep -qx live.txt && git -C "$CG" ls-tree --name-only refs/heads/vid-dev/notes | grep -qx runs.txt || fail 'the notes hold no live.txt or no runs.txt'
nb live.txt | sed -n 1p | grep -Eqx "state${TAB}waiting${TAB}${ISO}${TAB}-${TAB}[0-9a-f]{16}" || fail "a conversation with no agent is not waiting: $(nb live.txt)"
[ "$(nb live.txt | wc -l | tr -d ' ')" = 1 ] || fail "live.txt lists something going: $(nb live.txt)"
nb runs.txt | grep -Eqx "${D1##*/}${TAB}pr-1-$H${TAB}pr-1-$H-1${TAB}${ISO}${TAB}${ISO}${TAB}[0-9]+${TAB}0${TAB}$(cat "$D1/measure")" && [ "$(nb runs.txt | grep "^${D1##*/}$TAB" | awk -F'\t' '{ print NF }')" = 22 ] || fail "runs.txt lacks the pushed run: $(nb runs.txt)"
nb runs.txt | grep -Eqx "${D2##*/}${TAB}req-5-p1c1${TAB}-${TAB}${ISO}${TAB}${ISO}${TAB}[0-9]+${TAB}1(${TAB}-){13}${TAB}0${TAB}0" || fail "runs.txt lacks the failed run: $(nb runs.txt)"
nb runs.txt | grep -Eqx "${D3##*/}${TAB}here${TAB}-${TAB}.*${TAB}0${TAB}$(cat "$D3/measure")" || fail "runs.txt lacks the --here run: $(nb runs.txt)"
! nb runs.txt | grep -Eq "^(old-1|grade-9)$TAB" && ! nb live.txt | grep -Eq "(old-1|grade-9)" || fail 'a folder with no run.txt was posted'
C0=$(ncount); step next; [ "$(ncount)" = "$C0" ] || fail 'a step with nothing changed made a commit'; [ "$(nb runs.txt | wc -l | tr -d ' ')" = 3 ] || fail "an ended run was appended twice: $(nb runs.txt)"
# an agent of the conversation: working, on the notes branch before done; waiting after done
mkdir -p "$W/clones/c1"; printf 'ticket: 7\nrows: none\nthe job\n' > "$W/job"; step start test-author "$W/job" "$W/clones/c1"; ID=$(sed -n 1p "$T/out")
[ "$(st)" = working ] && nb live.txt | grep -Eqx "agent${TAB}TA${TAB}7${TAB}${ISO}" || fail "after start, the notes do not say working with the agent: $(nb live.txt)"
step done "$ID" 5; [ "$(st)" = waiting ] && ! nb live.txt | grep -q '^agent' || fail "after done, the notes do not say waiting with no agent: $(nb live.txt)"
# an agent by its pid, a live run, a run whose process died with no end, a run ended: the live ones listed, the dead one gone, the ended one once
lv() { sleep 120 & p=$!; PS="$PS $p"; echo "$p" > "$1/pid"; sh "$RUN" stamp "$p" > "$1/lstart"; }
A=$W/agents/builder-9; mkdir -p "$A"; echo BU > "$A/role"; echo 3 > "$A/ticket"; date +%s > "$A/start"; echo "$W/clones/c9" > "$A/clone"; : > "$A/log"; lv "$A"; AP=$p
R1=$W/runs/r-live; mkdir -p "$R1"; printf 'ask req-9-p1c1\nstarted 2026-12-04T10:00:00Z\n' > "$R1/run.txt"; lv "$R1"; RP=$p
R2=$W/runs/r-dead; mkdir -p "$R2"; printf 'ask req-9-p2c1\nstarted 2026-12-04T10:00:00Z\n' > "$R2/run.txt"; lv "$R2"; kill "$p"; wait "$p" 2>/dev/null || true
R3=$W/runs/r-ended; mkdir -p "$R3"; printf 'ask req-9-p3c1\nstarted 2026-12-04T10:00:00Z\nended 2026-12-04T10:01:30Z\nexit 0\nreport req-9-p3c1-1\n' > "$R3/run.txt"; echo 1 > "$R3/pid"; echo 0 > "$R3/exit"
step next; nb live.txt | grep -Eqx "agent${TAB}BU${TAB}3${TAB}${ISO}" || fail "a live agent is not listed: $(nb live.txt)"
nb live.txt | grep -qx "run${TAB}r-live${TAB}req-9-p1c1${TAB}2026-12-04T10:00:00Z" || fail "a live run is not listed: $(nb live.txt)"
! nb live.txt | grep -Eq 'r-dead|r-ended' || fail "a dead or ended run is listed going: $(nb live.txt)"
nb runs.txt | grep -Eqx "r-dead${TAB}req-9-p2c1${TAB}-${TAB}2026-12-04T10:00:00Z${TAB}${ISO}${TAB}[0-9]+${TAB}gone${TAB}-" || fail "a run dead with no end is not appended gone: $(nb runs.txt)"
nb runs.txt | grep -qx "r-ended${TAB}req-9-p3c1${TAB}req-9-p3c1-1${TAB}2026-12-04T10:00:00Z${TAB}2026-12-04T10:01:30Z${TAB}90${TAB}0${TAB}-" || fail "an ended run is not appended with its seconds: $(nb runs.txt)"
kill "$AP" "$RP"; wait "$AP" "$RP" 2>/dev/null || true; step next
! nb live.txt | grep -Eq '^(agent|run)' || fail "an ended agent or run is still listed: $(nb live.txt)"
[ "$(nb runs.txt | grep -c "^r-ended$TAB")" = 1 ] && [ "$(nb runs.txt | grep -c "^r-dead$TAB")" = 1 ] || fail "a run was appended twice: $(nb runs.txt)"
# a run whose supervisor died with no exit: run.sh wait retires it (3), and the notes as GitHub holds them have it ended at once
R4=$W/runs/r-gone; mkdir -p "$R4"; printf 'ask req-9-p4c1\nstarted 2026-12-04T10:00:00Z\n' > "$R4/run.txt"; lv "$R4"; GP=$p
step next; nb live.txt | grep -q "^run${TAB}r-gone${TAB}" || fail "a live run is not listed: $(nb live.txt)"
kill "$GP"; wait "$GP" 2>/dev/null || true; RC=0; sh "$RUN" wait "$R4" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] || fail "run.sh wait on a run gone with no exit ($RC)"
! nb live.txt | grep -q "r-gone" || fail "a run retired by run.sh wait is still posted going: $(nb live.txt)"
nb runs.txt | grep -Eqx "r-gone${TAB}req-9-p4c1${TAB}-${TAB}2026-12-04T10:00:00Z${TAB}${ISO}${TAB}[0-9]+${TAB}3${TAB}-" || fail "a run retired by run.sh wait is not posted in runs.txt: $(nb runs.txt)"
# the notes lock held by a live process: dm.sh live waits for it, then reads the run folders afresh (a run that ended meanwhile is posted
# ended, not going); a stop written while it waits stands once the lock is freed, nothing going
hold() { sleep 120 & q=$!; PS="$PS $q"; mkdir "$W/.notes.lock"; echo "$q" > "$W/.notes.lock/pid"; sh "$RUN" stamp "$q" > "$W/.notes.lock/at"; }
unhold() { rm -rf "$W/.notes.lock"; kill "$q"; wait "$q" 2>/dev/null || true; }
R5=$W/runs/r-lock; mkdir -p "$R5"; printf 'ask req-9-p5c1\nstarted 2026-12-04T10:00:00Z\n' > "$R5/run.txt"; lv "$R5"; LKP=$p
step next; nb live.txt | grep -q "^run${TAB}r-lock${TAB}" || fail "a live run is not listed: $(nb live.txt)"
hold; sh "$DM" live > "$T/out" 2>&1 & LV=$!; PS="$PS $LV"; sleep 2
kill "$LKP"; wait "$LKP" 2>/dev/null || true; printf 'ended 2026-12-04T10:02:00Z\nexit 0\nreport -\n' >> "$R5/run.txt"; echo 0 > "$R5/exit"
unhold; RC=0; wait "$LV" || RC=$?; [ "$RC" = 0 ] || fail "dm.sh live after the lock ($RC)"
! nb live.txt | grep -q "r-lock" && nb runs.txt | grep -q "^r-lock${TAB}req-9-p5c1${TAB}" || fail "a run that ended while dm.sh live waited for the lock was posted from a stale read: $(nb live.txt) / $(nb runs.txt | grep r-lock)"
SL="state${TAB}stopped${TAB}2026-12-04T11:00:00Z${TAB}the user's stop"; R6=$W/runs/r-lock2; mkdir -p "$R6"; printf 'ask req-9-p6c1\nstarted 2026-12-04T10:00:00Z\n' > "$R6/run.txt"; lv "$R6"; LKP=$p
hold; sh "$DM" live > "$T/out" 2>&1 & LV=$!; PS="$PS $LV"; sleep 2; printf '%s\n' "$SL" > "$W/live.txt"
unhold; RC=0; wait "$LV" || RC=$?; [ "$RC" = 0 ] || fail "dm.sh live after the lock ($RC)"
[ "$(cat "$W/live.txt")" = "$SL" ] || fail "a stop written while dm.sh live waited for the lock did not stand: $(cat "$W/live.txt")"
kill "$LKP"; wait "$LKP" 2>/dev/null || true; rm -rf "$R6"; step next
# a conversation step's save (notes_save) waits for the lock the same way: a run that ended while it waited is posted ended, not going.
# atlock: the step is in the lock's wait (its one-second sleep a child of its pid)
atlock() { n=0; until ps -A -o ppid= -o command= | awk -v p="$LV" '$1 == p && $2 == "sleep" && $3 == "1" { f = 1 } END { exit !f }'; do n=$((n + 1)); [ "$n" -lt 150 ] || fail 'the step never waited for the notes lock'; sleep 0.2; done; }
R7=$W/runs/r-lock3; mkdir -p "$R7"; printf 'ask req-9-p7c1\nstarted 2026-12-04T10:00:00Z\n' > "$R7/run.txt"; lv "$R7"; LKP=$p
step next; nb live.txt | grep -q "^run${TAB}r-lock3${TAB}" || fail "a live run is not listed: $(nb live.txt)"
hold; sh "$DM" next > "$T/out" 2>&1 & LV=$!; PS="$PS $LV"; atlock
kill "$LKP"; wait "$LKP" 2>/dev/null || true; printf 'ended 2026-12-04T10:03:00Z\nexit 0\nreport -\n' >> "$R7/run.txt"; echo 0 > "$R7/exit"
unhold; RC=0; wait "$LV" || RC=$?; [ "$RC" = 0 ] || fail "dm.sh next after the lock ($RC)"
! nb live.txt | grep -q "r-lock3" && nb runs.txt | grep -q "^r-lock3${TAB}req-9-p7c1${TAB}" || fail "a run that ended while a step's save waited for the lock was posted from a stale read: $(nb live.txt) / $(nb runs.txt | grep r-lock3)"
# run.sh wait retiring a gone run while the lock is held: its end in run.txt, and no exit file until the lock is freed and that end is
# on the notes branch (a waiter returns after the post)
R8=$W/runs/r-gone2; mkdir -p "$R8"; printf 'ask req-9-p8c1\nstarted 2026-12-04T10:00:00Z\n' > "$R8/run.txt"; lv "$R8"; kill "$p"; wait "$p" 2>/dev/null || true
hold; sh "$RUN" wait "$R8" > "$T/out" 2>&1 & LV=$!; PS="$PS $LV"
n=0; until grep -q '^ended ' "$R8/run.txt"; do n=$((n + 1)); [ "$n" -lt 150 ] || fail "run.sh wait did not write a gone run's end"; sleep 0.2; done
sleep 1; [ ! -f "$R8/exit" ] || fail "run.sh wait wrote a gone run's exit file before its end was posted"
unhold; n=0; until [ -f "$R8/exit" ]; do n=$((n + 1)); [ "$n" -lt 600 ] || fail 'run.sh wait wrote no exit file once the lock was freed'; sleep 0.2; done
nb runs.txt | grep -Eqx "r-gone2${TAB}req-9-p8c1${TAB}-${TAB}2026-12-04T10:00:00Z${TAB}${ISO}${TAB}[0-9]+${TAB}3${TAB}-" || fail "a gone run's exit file came before its end was on the notes branch: $(nb runs.txt)"
RC=0; wait "$LV" || RC=$?; [ "$RC" = 3 ] || fail "run.sh wait on a gone run under the lock ($RC)"
# a lock left by a dead process: the next save takes it over and posts the records
R9=$W/runs/r-dead2; mkdir -p "$R9"; printf 'ask req-9-p9c1\nstarted 2026-12-04T10:00:00Z\nended 2026-12-04T10:04:00Z\nexit 0\nreport -\n' > "$R9/run.txt"; echo 0 > "$R9/exit"
sh -c 'echo $$ > "$1"' sh "$T/deadpid"; mkdir "$W/.notes.lock"; cp "$T/deadpid" "$W/.notes.lock/pid"; sh "$RUN" stamp "$(cat "$T/deadpid")" > "$W/.notes.lock/at" 2>/dev/null || true
step next; nb runs.txt | grep -qx "r-dead2${TAB}req-9-p9c1${TAB}-${TAB}2026-12-04T10:00:00Z${TAB}2026-12-04T10:04:00Z${TAB}240${TAB}0${TAB}-" || fail "a save did not take over a lock left by a dead process: $(nb runs.txt | tail -n 3)"
[ ! -d "$W/.notes.lock" ] || fail 'the save left the lock it took over'
# a lock that names nobody, over a minute old, is taken over by the next save, whole at its first try. aged: the lock's folder set back three
# minutes, after its files are written, as each renews it; endrun <name> <ask>: an ended run for that save to post
aged() { touch -t "$(date -v-3M '+%Y%m%d%H%M.%S' 2>/dev/null || date -d '3 minutes ago' '+%Y%m%d%H%M.%S')" "$W/.notes.lock"; }
endrun() { mkdir -p "$W/runs/$1"; printf 'ask %s\nstarted 2026-12-04T10:00:00Z\nended 2026-12-04T10:04:00Z\nexit 0\nreport -\n' "$2" > "$W/runs/$1/run.txt"; echo 0 > "$W/runs/$1/exit"; }
skipped() { grep -q 'the notes save was skipped' "$T/out"; }
for k in none empty; do endrun "r-$k" "req-9-$k"; mkdir "$W/.notes.lock"; sh "$RUN" stamp "$(cat "$T/deadpid")" > "$W/.notes.lock/at" 2>/dev/null || true
  [ "$k" = none ] || : > "$W/.notes.lock/pid"; aged; step next; nb runs.txt | grep -q "^r-$k${TAB}req-9-$k${TAB}" && ! skipped || fail "a save did not take over an old lock that names nobody (pid: $k)"
  [ ! -d "$W/.notes.lock" ] || fail "the save left the lock it took over (pid: $k)"; done
# kept: a young one with no pid, and an old one whose holder lives; a save at a short limit is left out, and says so
kept() { RC=0; DM_SAVE=3 sh "$DM" next > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next beside $1 ($RC)"; [ -d "$W/.notes.lock" ] || fail "$1 was taken over"; skipped || fail "the save left out beside $1 is not said"; ! nb runs.txt | grep -q '^r-kept' || fail "a save was made beside $1"; }
endrun r-kept req-9-kept; mkdir "$W/.notes.lock"; : > "$W/.notes.lock/at"; kept 'a young lock with no pid'; rm -rf "$W/.notes.lock"
hold; aged; kept 'an old lock whose holder lives'; [ "$(cat "$W/.notes.lock/pid")" = "$q" ] || fail "a living holder's lock was taken over"; unhold
step next; nb runs.txt | grep -q '^r-kept' || fail 'the save after a kept lock is not whole'
# run.sh start and the run's end each post the run, in a conversation
D4=$(sh "$RUN" start --setup "$S" --ask "pr-3-$H" --commit "$SP_C" --select ROW-003 --engines alpha)
n=0; until nb live.txt | grep -Eqx "run${TAB}${D4##*/}${TAB}pr-3-$H${TAB}${ISO}"; do n=$((n + 1)); [ "$n" -lt 50 ] || fail "run.sh start did not post the run going: $(nb live.txt)"; sleep 0.2; done
RC=0; sh "$RUN" wait "$D4" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the started run ($RC)"
nb runs.txt | grep -Eqx "${D4##*/}${TAB}pr-3-$H${TAB}pr-3-$H-1${TAB}${ISO}${TAB}${ISO}${TAB}[0-9]+${TAB}0${TAB}[0-9].*" || fail "the run's end did not post it in runs.txt: $(nb runs.txt)"
! nb live.txt | grep -q '^run' || fail "the ended run is still posted going: $(nb live.txt)"
# a foreground run in a conversation posts itself going at its start, before it ends, with no step in between
sh "$RUN" run --setup "$S" --ask "pr-5-$H" --commit "$SP_C" --select quiet --engines alpha > "$T/fg" 2>&1 & FP=$!; PS="$PS $FP"; n=0; D6=''
until [ -n "$D6" ] && nb live.txt | grep -Eqx "run${TAB}${D6##*/}${TAB}pr-5-$H${TAB}${ISO}"; do D6=$(rf "pr-5-$H")
  { [ -z "$D6" ] || [ -z "$(rtx "$D6" ended)" ]; } && kill -0 "$FP" 2>/dev/null || fail "a foreground run ended before it was posted going: $(nb live.txt)"
  n=$((n + 1)); [ "$n" -lt 300 ] || fail "a foreground run was not posted going: $(nb live.txt)"; sleep 0.2; done
[ -z "$(rtx "$D6" ended)" ] || fail 'a foreground run had ended when it was found posted going'
sh "$RUN" stop "$D6"; wait "$FP" 2>/dev/null || true; ! nb live.txt | grep -q '^run' || fail "the stopped foreground run is still posted going: $(nb live.txt)"
# dm.sh stopped: stopped with its words, nothing going; a run ending after it is appended at the next step
D5=$(sh "$RUN" start --setup "$S" --ask "pr-4-$H" --commit "$SP_C" --select ROW-003 --engines alpha); step stopped "the user's stop"
nb live.txt | sed -n 1p | grep -Eqx "state${TAB}stopped${TAB}${ISO}${TAB}the user's stop${TAB}[0-9a-f]{16}" && [ "$(nb live.txt | wc -l | tr -d ' ')" = 1 ] || fail "at dm.sh stopped, live.txt: $(nb live.txt)"
RC=0; sh "$RUN" wait "$D5" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the run going at the stop ($RC)"
[ "$(st)" = stopped ] && ! nb runs.txt | grep -q "^${D5##*/}$TAB" || fail "a run ending after the stop was posted before the next step: $(nb live.txt)"
step next; nb runs.txt | grep -q "^${D5##*/}${TAB}pr-4-$H${TAB}pr-4-$H-1$TAB" && [ "$(st)" = waiting ] || fail "the next step did not append the run that ended after the stop: $(nb runs.txt)"
# the fold: past 2,000 run lines the oldest go into `before`, the total kept, under 1 MB
awk -v t="$TAB" 'BEGIN { print "before" t 5 t 100; for (i = 1; i <= 2000; i++) printf "f-%04d%sreq-1-p1c1%s-%s2026-12-01T00:00:00Z%s2026-12-01T00:00:10Z%s10%s0\n", i, t, t, t, t, t, t }' > "$W/runs.txt"
for k in 1 2 3; do R=$W/runs/n-$k; mkdir -p "$R"; printf 'ask req-2-p1c1\nstarted 2026-12-04T10:00:00Z\nended 2026-12-04T10:01:00Z\nexit 0\nreport -\n' > "$R/run.txt"; echo 0 > "$R/exit"; done
step next; [ "$(nb runs.txt | sed -n 1p)" = "before${TAB}8${TAB}130" ] || fail "the fold's first line: $(nb runs.txt | sed -n 1p)"
[ "$(nb runs.txt | grep -vc "^before$TAB")" = 2000 ] && nb runs.txt | grep -q "^f-0004$TAB" && ! nb runs.txt | grep -q "^f-0003$TAB" && nb runs.txt | grep -q "^n-3$TAB" || fail 'the fold did not keep the newest 2,000 runs'
[ "$(nb runs.txt | awk -F"$TAB" '$1 == "before" { s += $3; next } { s += $6 } END { print s }')" = 20280 ] || fail 'the fold lost seconds'
[ "$(git -C "$CG" cat-file -s refs/heads/vid-dev/notes:runs.txt)" -lt 1048576 ] || fail 'runs.txt is 1 MB or more'
# the loop (agents: command), on a fake GitHub of its own: working in a pass, waiting at the tick that finds it ended
code "$T/code3.git"; mkdir -p "$T/gh3"; echo owner/code > "$T/gh3/repo"; echo "$T/code3.git" > "$T/gh3/remote"; FAKEGH=$T/gh3; export FAKEGH; CG=$T/code3.git
cat > "$T/bin/claude" <<'C'
#!/bin/sh
printf '{"type":"system","subtype":"init","model":"%s"}\n' "$FC_MODEL"; sleep 4; gh issue edit 1 -R owner/code --add-label blocked > /dev/null
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":1000,"num_turns":1,"result":"done"}\n'
C
chmod +x "$T/bin/claude"; FC_MODEL=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM"); export FC_MODEL
W=$T/w3; mkdir -p "$W/tickets"; DM_WORK=$W; DM_TICK=1; DM_FIRST=5; export DM_WORK DM_TICK DM_FIRST
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 300\nagent-time-limit: 60\nagent-turn-limit: 5\nagents: command\n' "$W" > "$W/note"
g issue create -R owner/code --title t1 --body x --label ticket
until_() { n=0; until eval "$1"; do n=$((n + 1)); [ "$n" -lt "$2" ] || fail "$3: $(nb live.txt)"; sleep 1; done; }
sh "$DM" loop "$W/note" > "$T/out" 2>&1 & LP=$!
until_ '[ "$(st)" = working ] && nb live.txt | grep -Eqx "agent${TAB}DM${TAB}-${TAB}${ISO}"' 30 'the loop did not post working with its dev manager in a pass'
until_ '[ "$(st)" = waiting ]' 30 'the loop did not post waiting once the pass ended'; ! nb live.txt | grep -q '^agent' || fail "an ended dev manager is still listed: $(nb live.txt)"
# an idle tick: an agent starting and ending each makes a save; ticks with nothing changed make no commit
A=$W/agents/builder-1; mkdir -p "$A"; echo BU > "$A/role"; echo 1 > "$A/ticket"; date +%s > "$A/start"; echo "$W/clones/b1" > "$A/clone"; : > "$A/log"; lv "$A"; AP=$p
until_ 'nb live.txt | grep -q "^agent${TAB}BU"' 15 'an idle tick did not post an agent alive'
C0=$(ncount); sleep 4; [ "$(ncount)" = "$C0" ] || fail 'idle ticks with nothing changed made a commit'
kill "$AP"; wait "$AP" 2>/dev/null || true; until_ '! nb live.txt | grep -q "^agent"' 15 'an idle tick did not post the agent ended'
# a run going at the halt, which outlives the halt's stop: stopped with the words, nothing going; then appended at the next start
R=$W/runs/r-halt; mkdir -p "$R"; printf 'ask req-6-p1c1\nstarted 2026-12-04T10:00:00Z\n' > "$R/run.txt"
sh -c 'trap "" TERM; while :; do sleep 1; done' & p=$!; PS="$PS $p"; echo "$p" > "$R/pid"; sh "$RUN" stamp "$p" > "$R/lstart"
until_ 'nb live.txt | grep -q "^run${TAB}r-halt${TAB}"' 15 'the loop did not post a run going'
echo enough > "$W/dm-stop"; wait "$LP" || true; LP=''; rm -f "$W/dm-stop"
nb live.txt | sed -n 1p | grep -Eqx "state${TAB}stopped${TAB}${ISO}${TAB}the stop file: enough${TAB}[0-9a-f]{16}" && [ "$(nb live.txt | wc -l | tr -d ' ')" = 1 ] || fail "at the halt, live.txt: $(nb live.txt)"
kill -9 "$p"; wait "$p" 2>/dev/null || true; printf 'ended 2026-12-04T10:05:00Z\nexit 3\nreport -\n' >> "$R/run.txt"; echo 3 > "$R/exit"
! nb runs.txt | grep -q "^r-halt$TAB" || fail 'a run going at the halt was posted ended'
# haltq: a job note's start where a registry issue is; its first tick appends the run that ended after the halt
g issue create -R owner/code --title registry --body 'vid: registry'; RC=0; sh "$DM" loop "$W/note" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the loop's end ($RC)"
grep -q 'the loop stopped: this project has a DevAgent registry' "$W/dm-report.txt" || fail 'the loop did not end on the registry'
nb live.txt | sed -n 1p | grep -Eqx "state${TAB}stopped${TAB}${ISO}${TAB}this project has a DevAgent registry: start with owner/code <name>${TAB}[0-9a-f]{16}" && [ "$(nb live.txt | wc -l | tr -d ' ')" = 1 ] || fail "at haltq, live.txt: $(nb live.txt)"
nb runs.txt | grep -qx "r-halt${TAB}req-6-p1c1${TAB}-${TAB}2026-12-04T10:00:00Z${TAB}2026-12-04T10:05:00Z${TAB}300${TAB}3${TAB}-" || fail "the run that ended after the halt was not appended at the next start: $(nb runs.txt)"
echo 'devagent-live-notes: ok'
