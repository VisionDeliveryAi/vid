#!/bin/sh
# Purpose: selftest case — BL2-1 D2: the DevAgent console shows what DevAgent posts of its own machine, on watch-cards' fixture
# (fixtures/watch-project.sh). A notes branch without live.txt and runs.txt gives the base's view (no row going, no minutes, no state
# line); with them, the agents and runs going now come first (min `running`), each report's minutes come from runs.txt (one decimal),
# testMinutes sums every runs.txt line (its `before` fold and its oldest line, past the 400 lines the other records are cut to), and
# the state is the first line of Happening now; under `state stopped`, nothing is drawn as going. Needs jq (skips without it). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'watch-live: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-live: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "$T/w" && FAKE_GH_LOGIN=ana-eng sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
J=$T/w/.vid-watch/console.json; q() { jq -r "$1" "$J"; }
C2S=$(printf '%s' "$WP_C2" | cut -c1-12)
# the base's view: notes with neither file
ws refresh; [ "$RC" = 0 ] || fail "refresh exited $RC"
[ "$(q '.agents | length')" = 3 ] && [ "$(q '[.agents[] | select(.min == "running")] | length')" = 0 ] || fail "the base's agents are not agents.txt's three, none going: $(q .agents)"
[ "$(q '[.runs[] | select(.min != "")] | length')" = 0 ] && [ "$(q .counts.testMinutes)" = 0 ] || fail "with no runs.txt a run has minutes: $(q .runs) $(q .counts)"
if q '.now[]' | grep -q '^DevAgent '; then fail 'with no live.txt, Happening now has a state line'; fi
NR0=$(q .counts.runs); NOW0=$(q '.now | length')
# notes <live.txt, printf's form> <time>: one more commit on DevAgent s's notes, with live.txt and runs.txt (452 runs and a fold)
notes() { "$WP_GIT" -C "$T/dev" checkout -q vid-dev/notes-s
  printf "$1" > "$T/dev/live.txt"
  { printf 'before\t5\t600\n'
    printf '20261117T080000Z-111\tred-10\tred-10-1\t2026-11-17T08:00:00Z\t2026-11-17T08:04:30Z\t270\t0\n'
    i=1; while [ $i -le 450 ]; do printf '20261117T09%04dZ-%d\there\t-\t2026-11-17T09:00:00Z\t2026-11-17T09:01:00Z\t60\t0\n' "$i" "$i"; i=$((i + 1)); done
    printf '20261117T120000Z-333\tpr-11-%s\tpr-11-%s-1\t2026-11-17T12:00:00Z\t2026-11-17T12:02:30Z\t150\t0\n' "$C2S" "$C2S"; } > "$T/dev/runs.txt"
  "$WP_GIT" -C "$T/dev" add live.txt runs.txt; wpc "$2" -m 'dev notes'; "$WP_GIT" -C "$T/dev" push -q origin vid-dev/notes-s 2>/dev/null; "$WP_GIT" -C "$T/dev" checkout -q -f main; }
notes 'state\tworking\t2026-11-18T12:30:00Z\t-\nagent\tBU\t10\t2026-11-18T12:31:00Z\nrun\t20261118T123200Z-222\tpr-11-'"$C2S"'\t2026-11-18T12:32:00Z\n' 2026-11-18T12:33:00Z
ws refresh; [ "$RC" = 0 ] || fail "refresh with the two records exited $RC"
[ "$(q '.agents | length')" = 4 ] && [ "$(q .counts.agents)" = 4 ] || fail "the going agent is not added to the three ended: $(q .agents) $(q .counts.agents)"
[ "$(q '.agents[0] | [.ticket, .job, .min, .outcome] | map(tostring) | join("|")')" = '10|#10 builder|running|started 12:31' ] || fail "the going agent is not first, running: $(q '.agents[0]')"
[ "$(q '[.agents[1:][] | select(.min == "running")] | length')" = 0 ] || fail 'an ended agent is drawn running'
[ "$(q '.runs[0] | [.report, .min, .result] | join("|")')" = '20261118T123200Z-222|running|running since 12:32' ] || fail "the going run is not first, running: $(q '.runs[0]')"
[ "$(q '.runs[0].kind')" = '#10 head run' ] || fail "the going run's kind is not its ask's: $(q '.runs[0].kind')"
[ "$(q .counts.runs)" = $((NR0 + 1)) ] || fail "counts.runs does not count the going run: $(q .counts.runs), was $NR0"
[ "$(q '.runs[] | select(.report == "red-10-1") | .min')" = 4.5 ] || fail "the oldest run's report (line 2 of 453) has not its minutes: $(q '.runs')"
[ "$(q '.runs[] | select(.report == "pr-11-'"$C2S"'-1") | .min')" = 2.5 ] || fail "a head report has not its minutes from runs.txt: $(q '.runs')"
# 600 + 270 + 450 x 60 + 150 seconds = 28020 seconds, 467 minutes
[ "$(q .counts.testMinutes)" = 467 ] || fail "testMinutes is not every runs.txt line's seconds (the fold and the oldest kept): $(q .counts.testMinutes)"
[ "$(q '.now[0]')" = 'DevAgent working since 18 Nov 12:30' ] || fail "Happening now does not open with the state: $(q .now)"
[ "$(q '.now | length')" = $((NOW0 + 1)) ] || fail 'the tickets of Happening now are not kept after the state'
# stopped: nothing going, the stop's words
notes 'state\tstopped\t2026-11-18T13:00:00Z\tits time limit was reached\nagent\tBU\t10\t2026-11-18T12:31:00Z\nrun\t20261118T123200Z-222\tpr-11-'"$C2S"'\t2026-11-18T12:32:00Z\n' 2026-11-18T13:01:00Z
ws refresh; [ "$RC" = 0 ] || fail "refresh with a stop exited $RC"
[ "$(q '[.agents[] | select(.min == "running")] | length')" = 0 ] && [ "$(q '[.runs[] | select(.min == "running")] | length')" = 0 ] || fail 'under state stopped, a row is drawn going'
[ "$(q .counts.agents)" = 3 ] && [ "$(q .counts.runs)" = "$NR0" ] || fail "under state stopped, the counts count a going row: $(q .counts)"
[ "$(q '.now[0]')" = 'DevAgent stopped at 18 Nov 13:00: its time limit was reached' ] || fail "the stop is not the first line of Happening now: $(q .now)"
# waiting: the state alone
notes 'state\twaiting\t2026-11-18T13:10:00Z\t-\n' 2026-11-18T13:11:00Z
ws refresh; [ "$(q '.now[0]')" = 'DevAgent waiting since 18 Nov 13:10' ] || fail "the waiting state is not said: $(q .now)"
echo 'watch-live: ok'
