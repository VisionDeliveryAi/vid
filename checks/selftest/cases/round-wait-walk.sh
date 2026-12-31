#!/bin/sh
# Purpose: selftest case — the end of a walk ends the wait (RUN-FIXES-22, 7), checks/round.sh wait on the toy and the fake gh, in GitHub auto. A walker that still runs
# ends no wait; one that ends beside the wait ends it `new` at the next tick, and ends no second one; one the step has named ends none; a second start of the same stage,
# its walker gone, ends another; and no wait closes an issue on GitHub, with a staging run's issue still to close, which the step then does.
# `walk.sh ended` with no stage lists each such walk, `<stage> <candidate> <start>`, and writes nothing. Env: CHECKS.
# selftest-reads: its fixtures alone — TW's toy, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID CLAUDE_PID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); WP=''; SP=''; trap 'for _p in $WP $SP; do kill "$_p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-wait-walk: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
sed 's/^run:.*/run: active/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md
gh issue create -R $R --title t0 --body b > /dev/null; CI=$(gh issue create -R $R --title 'the staging run' --body b | sed 's/.*[/]//')
X=$(git --git-dir="$T/code.git" rev-parse main); SD=.vid/decide/stage; W1=$SD/1/1/w1
# stage 1's candidate, its staging run passed, its walk's first start out: a process of its own, as walk.sh start records it
mkdir -p "$SD/1/1/cs" "$W1/1" "$T/b1" "$T/b2"; echo "$X" > "$SD/1/1/commit"; : > "$SD/1/1/named"; printf 'issue\t9\ncommit\t%s\n' "$X" > "$SD/1/1/ask"; : > "$SD/1/1/cs/passed"
walker() { sleep 600 & SP=$!; echo "$SP" > "$W1/$1/pid"; ps -o lstart= -p "$SP" > "$W1/$1/lstart"; echo "$T/b$1" > "$W1/$1/folder"; }
over() { kill "$SP"; wait "$SP" 2>/dev/null || true; SP=''; }
walker 1
step() { sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'; }
waits() { VID_WAIT_MAX=$1 VID_WAIT_TICK=2 sh "$CHECKS/round.sh" wait > "$T/out" 2>&1 || fail 'the wait failed'; E=$(tail -n 1 "$T/out"); }
step; ! grep -q '^walk-read' "$T/out" || fail 'the step names a walk that still runs'
# an older stage's staging run, its walk over and its issue still to close: pending's work, never the wait's
mkdir -p "$SD/0/1/cs" "$SD/0/1/w1"; echo "$X" > "$SD/0/1/commit"; : > "$SD/0/1/named"; : > "$SD/0/1/cs/passed"; printf 'issue\t%s\n' "$CI" > "$SD/0/1/cs/ask"; : > "$SD/0/1/w1/done"
open_() { [ "$(cat "$T/gh/issues/$CI/state")" = OPEN ] && [ ! -f "$SD/0/1/cs/issue-closed" ] || fail 'a tick of the wait closed an issue on GitHub'; }
waits 8; [ "$E" = timeout ] || fail "a walk that still runs ended the wait: $E"
# it ends beside the wait
VID_WAIT_MAX=60 VID_WAIT_TICK=2 sh "$CHECKS/round.sh" wait > "$T/out" 2>&1 & WP=$!; sleep 6; kill -0 "$WP" 2>/dev/null || fail 'the wait ended before the walk'; t0=$(date +%s); over
wait "$WP" || fail 'the wait failed'; WP=''; [ "$(tail -n 1 "$T/out")" = new ] && [ $(($(date +%s) - t0)) -lt 40 ] || fail "a walk that ended beside the wait did not end it: $(tail -n 1 "$T/out") after $(($(date +%s) - t0)) s"
open_; [ "$(cat .vid/round/walk-told)" = '1 1 1' ] || fail "the walk is not kept as told: $(cat .vid/round/walk-told 2>&1)"
waits 8; [ "$E" = timeout ] || fail "one walk ended two waits: $E"; open_
# the step names it, and closes the issue as before; the wait after it is not ended by it, also with nothing kept before the step
rm -f .vid/round/walk-told; step; grep -q '^walk-read 1$' "$T/out" || fail 'the step does not name the walk that ended'; [ "$(cat "$T/gh/issues/$CI/state")" = CLOSED ] || fail 'the step no longer closes the staging run'"'"'s issue'
waits 8; [ "$E" = timeout ] || fail "a walk the step has named ended the wait: $E"
# the first one refused, and a second start of the same stage, gone
printf 'refused\tno walk.txt\n' > "$W1/1/read"; mkdir "$W1/2"; walker 2; waits 8; [ "$E" = timeout ] || fail "the second start still runs, and ended the wait: $E"; over
find .vid -type f -exec cksum {} + | sort > "$T/f1"; [ "$(sh "$CHECKS/walk.sh" ended)" = '1 1 2' ] || fail "walk.sh ended lists: $(sh "$CHECKS/walk.sh" ended)"; find .vid -type f -exec cksum {} + | sort > "$T/f2"; cmp -s "$T/f1" "$T/f2" || fail 'walk.sh ended wrote something'
waits 60; [ "$E" = new ] || fail "a second walk of the same stage did not end the wait: $E"; waits 8; [ "$E" = timeout ] || fail "and it ended two: $E"
# one that ends while the step works, just before its walks are read: the step names it, and the wait after it is not ended by it
printf 'refused\tno walk.txt\n' > "$W1/2/read"; mkdir "$W1/3" "$T/b3" "$T/near"; walker 3; printf '#!/bin/sh\ncase "$1:$2" in */walk.sh:pending) kill %s; while kill -0 %s 2>/dev/null; do sleep 1; done ;; esac\nexec /bin/sh "$@"\n' "$SP" "$SP" > "$T/near/sh"; chmod +x "$T/near/sh"
P0=$PATH; PATH=$T/near:$PATH; step; PATH=$P0; wait "$SP" 2>/dev/null || true; SP=''; grep -q '^walk-read 1$' "$T/out" || fail 'the step does not name the walk that ended beside it'
[ "$(cat .vid/round/walk-told)" = '1 1 3' ] || fail "told is not what the step printed: $(cat .vid/round/walk-told)"; waits 8; [ "$E" = timeout ] || fail "a walk the step has printed ended the wait: $E"
echo 'round-wait-walk: ok'
