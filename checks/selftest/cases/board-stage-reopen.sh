#!/bin/sh
# Purpose: selftest case — a stage reopened by a newer candidate is not closed on the board (BL2-1 D4). On the ticket writer's toy,
# `next-page.sh board`: stage 1 at rung 5 when candidate 1's own grade is read; closed at candidate 1 shows `closed`, rung 6, counted in `stages closed`; candidate 2 then asked, the
# stage shows `closing` with candidate 2's rung (rung 1 though the first close's stage-level grade stays; rung 5 at its CS passed when it
# owes no stage grade) and is not counted; closed again at candidate 2, `closed`, rung 6, counted; a newer
# candidate named with no ask yet leaves it closed. A `stage-closed` line with no candidate part closes nothing. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "board-stage-reopen: $*" >&2; grep -E '^(counts|stage):' "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
X=$(git --git-dir="$T/code.git" rev-parse main | cut -c1-12); SD=.vid/decide/stage
bd() { sh "$CHECKS/next-page.sh" board > "$T/out" 2>&1 || fail "next-page.sh board failed: $(sed -n 1p "$T/out")"; }
# cand <stage> <c> [ask]: a candidate named, and asked when the third word is given
cand() { mkdir -p "$SD/$1/$2"; echo "$X" > "$SD/$1/$2/commit"; : > "$SD/$1/$2/named"; [ -z "${3:-}" ] || printf 'issue\t9\ncommit\t%s\n' "$X" > "$SD/$1/$2/ask"; }
closeat() { printf 'stage-closed %s | stand-in: RM at %s candidate %s\n' "$1" "$X" "$2" >> .vid/tw/handed; }
st() { grep "^stage: $1 | " "$T/out" | awk -F' [|] ' '{ print $3 " " $4 }'; }
sc() { sed -n 's/^counts: .* | stages closed \([0-9]*\) of .*/\1/p' "$T/out"; }
mkdir -p .vid/tw; touch .vid/tw/handed
# candidate 1's own grade read: rung 5; closed at candidate 1, the first close's stage-level grade kept
cand 1 1 ask; : > "$SD/1/1/passed"; : > "$SD/1/1/s1done"; printf 'ROW-1\tpass\t1\n' > "$SD/1/s1"; bd
[ "$(st 1 | cut -d' ' -f2)" = 5 ] || fail "stage 1 with candidate 1's grade read is not at rung 5: '$(st 1)'"
closeat 1 1; bd
[ "$(st 1)" = 'closed 6' ] && [ "$(sc)" = 1 ] || fail "stage 1 closed at candidate 1 is not closed, rung 6, counted: '$(st 1)', $(sc)"
# reopened: candidate 2 asked after the close, the stage's grade from candidate 1 still there
cand 1 2 ask; bd
[ "$(st 1)" = 'closing 1' ] || fail "stage 1 reopened by candidate 2 is not closing at candidate 2's rung: '$(st 1)'"
[ "$(sc)" = 0 ] || fail "stage 1 reopened is counted in stages closed: $(sc)"
: > "$SD/1/2/passed"; bd; [ "$(st 1)" = 'closing 2' ] || fail "stage 1 reopened does not follow candidate 2's rung: '$(st 1)'"
# candidate 2's CS passed: rung 4 while its stage grade is asked and not read; rung 5 when it owes none (no s1ask)
mkdir -p "$SD/1/2/d1" "$SD/1/2/cs"; : > "$SD/1/2/d1/passed"; : > "$SD/1/2/cs/passed"; printf 'issue\t11\n' > "$SD/1/2/s1ask"; bd
[ "$(st 1)" = 'closing 4' ] || fail "stage 1 reopened, candidate 2's grade asked and not read, is not closing at rung 4: '$(st 1)'"
rm -f "$SD/1/2/s1ask"; bd; [ "$(st 1)" = 'closing 5' ] || fail "stage 1 reopened, candidate 2 owing no stage grade, is not closing at rung 5: '$(st 1)'"
# closed again at candidate 2
closeat 1 2; bd
[ "$(st 1)" = 'closed 6' ] && [ "$(sc)" = 1 ] || fail "stage 1 closed again at candidate 2 is not closed, rung 6, counted: '$(st 1)', $(sc)"
# a newer candidate named, no ask yet: the close at the newest asked candidate stands
cand 1 3; bd
[ "$(st 1)" = 'closed 6' ] && [ "$(sc)" = 1 ] || fail "a candidate named with no ask reopened stage 1: '$(st 1)', $(sc)"
# a stage-closed line with no candidate part closes nothing
cand 2 1 ask; printf 'stage-closed 2 | stand-in: the self-test\n' >> .vid/tw/handed; bd
case $(st 2) in closed*|*' 6') fail "a stage-closed line with no candidate part closed stage 2: '$(st 2)'" ;; esac
[ "$(sc)" = 1 ] || fail "a stage-closed line with no candidate part is counted: $(sc)"
exit 0
