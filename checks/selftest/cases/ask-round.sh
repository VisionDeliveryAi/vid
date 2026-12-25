#!/bin/sh
# Purpose: selftest case — a request never holds up the run, and the run never forgets it (docs/specs/THREE-LAYERS-2-SPEC.md, R8), in GitHub auto on the ticket writer's toy with the fake GitHub. A step names what is due, each time, and is not idle; while a writer works a step names nothing of it, sends the next tickets out and lands a draft of ViD's own, and never says
# nothing-left; a wait begun then ends `new` with `ask-ready <K>` as soon as the answer is there, whatever its tick, as it does when the writer's command fails or a reading is written, and one with no answer runs to its end; a paused run says nothing; with the request over the step is as before. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-round: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
as_toy auto; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'; rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* (exit $RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
wt() { rm -f .vid/decide/queue/unsaid; VID_WAIT_TICK=${2:-1} VID_WAIT_MAX=${1:-1} rd wait; }
# wl <what>: a wait whose tick is two minutes ends well before it
wl() { t0=$(date +%s); wt 240 120; [ $(($(date +%s) - t0)) -lt 60 ] && [ "$(tail -n 1 "$T/out")" = new ] || fail "the wait went on past $1 ($(($(date +%s) - t0)) s)"; }
rd step; no 'ask-'; as_rq fix a; AS new "$T/rq"; for i in 1 2; do rd step; ok '^ask-due 1 — fix what the item says$'; no '^idle'; no '^nothing-left'; done; K=1; as_folder; rd step; no 'ask-'; no '^nothing-left'; wt; no 'ask-'; [ "$(tail -n 1 "$T/out")" = timeout ] || fail 'a wait ends new for a writer at work'
# a landing beside it
sed 's/^| web | the pages |/| web | the pages and the operator pages |/' ARCHITECTURE.md > "$T/a"; cp "$T/a" ARCHITECTURE.md; sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'the operator pages' > "$T/out" 2>&1 || fail 'the draft failed'; N=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); sh "$CHECKS/queue.sh" ask draft "$N" > /dev/null 2>&1; sh "$CHECKS/queue.sh" answer "draft:$N" yes yes > "$T/out" 2>&1 || fail 'a landing beside a writer'; ok "^landed $N at "; rd step; no 'refused'
# its helper stops with no answer: the wait ends, and take says it failed; then it is sent again
ag() { echo "agent-$1 session=t agent=h1 type=general-purpose transcript=- at=2026-12-20T10:00:00Z" >> .vid/metrics-events; }
ag start; ( sleep 5; ag stop ) & BG=$!; wl 'the end of a helper that left nothing'; wait "$BG"; no 'ask-'; AS take 1; [ "$RC" = 1 ] && grep -q '^ask-failed 1 1' "$T/out" || fail 'a helper with no answer is not a failure'; as_folder
# the answer comes while the wait stands
( sleep 5; echo 'nothing REQ-1 so' > "$F/.vid/asked/answer" ) & BG=$!; wl 'the answer'; wait "$BG"; ok '^ask-ready 1$'; 
rd step; ok '^ask-ready 1$'; cp .vid/RUN-STATE.md "$T/rs"; sed 's/^run:.*/run: stopped owner asked to pause/' "$T/rs" > .vid/RUN-STATE.md; rd step; no 'ask-'; no '^nothing-left'; cp "$T/rs" .vid/RUN-STATE.md
AS take 1; rd step; ok '^ask-nothing 1 — REQ-1 so$'; AS end 1 'the spec says it' || :; AS here 1 || :; rd step; no 'ask-'
# a writer's command that fails, and a reading, each beside a wait; the plugin's folder a stand-in, as checks/ may stand alone
mkdir -p "$T/plug/skills/vid-connect"; echo '## Asked by the delivery' > "$T/plug/skills/vid-connect/SPEC-FOLDER.md"
as_noset; echo 'spec-writer: command: sleep 8; exit 1' >> .vid/tw/settings; as_open fix b; rd step; no 'ask-'; VID_PLUGIN=$T/plug sh "$CHECKS/ask.sh" run "$K" > "$T/run" 2>&1 & BG=$!; wl 'the failure of the command'; ! wait "$BG" || fail 'the command did not fail'; grep -q "^ask-failed $K 1" "$T/run" || fail 'no failure'
rd step; ok "^ask-due $K — "; wt 8; [ "$(tail -n 1 "$T/out")" = timeout ] || fail 'one failure ended two waits'
as_folder; as_does "ch_row 'the unsubscribe page' 'the page to unsubscribe'" "$W"; AS take "$K"; [ "$RC" = 3 ] || fail "no reading is due (exit $RC)"; rd step; ok "^ask-review $K "; ( sleep 8; echo none > ".vid/tw/asks/$K/answer" ) & wl 'the reading'; rd step; wt 8; [ "$(tail -n 1 "$T/out")" = timeout ] || fail 'one reading ended two waits'
AS reviewed "$K" ".vid/tw/asks/$K/answer"; [ "$RC" = 0 ] && [ ! -e ".vid/tw/asks/$K/answer" ] || fail 'a reading taken stays'
