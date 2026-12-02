#!/bin/sh
# Purpose: selftest case — the declaration and the match, and bare marks after the switch (PARALLEL-DEVAGENTS §2.4, §2.5), checks/round.sh
# and checks/queue.sh on TW's toy and the fake gh. From one registry and the registry issue's comments, read whole: the stage holder
# registered and not declared, `devagent-waiting` once; its declaration begins routing, and a name registered and not declared is
# `devagent-waiting` once; a token declared and not registered is the queue item `devagent-unknown:<token>` with its move; a dropped name
# `devagent-retiring` once, then `devagent-retired` once at its own `vid: retired`, never again, its old declaration raising nothing; taken
# again into the registry it waits until it declares anew, then is live. A bare mark on a ticket published after the switch is
# `flag bare-mark <n>` once; one on work published before it is not. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-declare-match: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges
printf 'devagent: s | lanes: devagent | stage | engineer: eng-s\ndevagent: b | lanes: - | engineer: eng-b\n' >> .vid/tw/settings
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
setl() { sed "$1" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; }
item() { grep -q "^$1	" .vid/decide/queue/items 2>/dev/null; }
SR=$(gh issue create -R $R --title 'a stage run' --body x --label run | sed 's/.*\///'); printf 'asked %s run stage=1 commit=0000000 at=2026-11-03T09:00:00Z\n' "$SR" >> .vid/tw/log
# the stage holder not declared: waiting, once; b waits silently until routing
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'; ok '^flag devagent-waiting s'; no '^flag devagent-waiting b'
rd step; no '^flag devagent-waiting'
# s declares: routing; b registered and not declared, waiting once
say "$RN" 'vid: devagent s | engineer: eng-s'; rd step; grep -q '^routing stage=s ' .vid/tw/log || fail 'routing did not begin'; ok '^flag devagent-waiting b'; no '^flag devagent-waiting s'
grep -q 'word=devagent-waiting on=s' .vid/metrics-events && grep -q 'flag-cleared word=devagent-waiting on=s' .vid/metrics-events || fail 'the waiting flag of s was not raised and cleared'
rd step; no '^flag devagent-waiting'
# declared and not registered: a queue item with its move
say "$RN" 'vid: devagent x | engineer: eng-x'; rd step; item 'devagent-unknown:x' || fail "no queue item devagent-unknown:x: $(cut -f1 .vid/decide/queue/items 2>/dev/null | paste -sd ' ' -)"
grep '^devagent-unknown:x	' .vid/decide/queue/items | grep -q 'planner.sh setup devagent' || fail 'the unknown item does not give its move'
if sh "$CHECKS/queue.sh" answer devagent-unknown:x '"some words"' > "$T/out" 2>&1; then fail 'the unknown item took an answer'; fi
# a dropped name: retiring once, retired once at its own sign-off, never again; its old declaration raises nothing
printf 'devagent: zed | lanes: - | engineer: eng-z\n' >> .vid/tw/settings; say "$RN" 'vid: devagent zed | engineer: eng-z'; rd step; no '^flag devagent-waiting zed'
setl '/^devagent: zed /d'; printf 'zed\tzed\n' >> .vid/tw/devagents-dropped; rd step; ok '^flag devagent-retiring zed'; item 'devagent-unknown:zed' && fail 'a retiring name is unknown'
rd step; no '^flag devagent-retiring'
say "$RN" 'vid: retired zed'; rd step; ok '^flag devagent-retired zed'; no '^flag devagent-retiring'; rd step; no '^flag devagent-retired'; item 'devagent-unknown:zed' && fail 'a retired name is unknown'
# taken into the registry again: it waits until it declares anew, then is live
printf 'devagent: zed | lanes: - | engineer: eng-z\n' >> .vid/tw/settings; rd step; ok '^flag devagent-waiting zed'
say "$RN" 'vid: devagent zed | engineer: eng-z'; rd step; no '^flag devagent-'; grep -q 'flag-cleared word=devagent-waiting on=zed' .vid/metrics-events || fail 'zed did not become live'
# bare marks: on a ticket published after the switch, flagged once; on work published before it, never
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; N=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1); [ -n "$N" ] || fail 'nothing published after the switch'
say "$N" 'vid: claimed'; say "$SR" 'vid: started'; rd step; ok "^flag bare-mark $N"; no "^flag bare-mark $SR"; rd step; no '^flag bare-mark'
exit 0
