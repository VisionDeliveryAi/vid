#!/bin/sh
# Purpose: selftest case — the owner's pause with nothing out (PLANNER-BUGS-SPEC P3), checks/round.sh step in GitHub auto on the ticket writer's toy, the fake gh and a stand-in for change.sh. `control pause` names the
# step to run before any wait. While a ticket is out the paused step is idle; its late result is decided; accepted alone it is still out, and with its merge recorded the last line is `paused: nothing is out: …`, with no `idle`
# and no `nothing-left`, though steps are left. So it stays with an answer given, which ends no pause, a request for the spec not sent, a change that waits on the owner and a grade ask lost. Out are: a task held for its
# DevAgent's form, one published in that very step, a request sent and not answered, its reader at work, a change to check, under check or to review, a grade ask, a read of the changes that failed. A run not paused never says it.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); CP=''; trap '[ -z "$CP" ] || kill "$CP" 2>/dev/null || true; rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; for v in AUTHOR COMMITTER; do export "GIT_${v}_NAME=selftest" "GIT_${v}_EMAIL=selftest@example.invalid"; done
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; . "$CHECKS/selftest/fixtures/change-stub.sh"
fail() { echo "round-pause: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ch_stub; tw_toy "$T/toy"; R=owner/code; QS=$CHECKS/queue.sh
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* (exit $RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
LN='paused: nothing is out: sort, save, free the lock, and end with no wait'
# over <what>: the step's last line ends the run; out <what>: it does not, and the step after it, with nothing new, is idle
over() { rd step; [ "$(tail -n 1 "$T/out")" = "$LN" ] || fail "$1: the last line does not end the run"; no '^idle'; no '^nothing-left'; no '^retry '; }
out() { rd step; no '^paused:'; no '^nothing-left'; rd step; no '^paused:'; ok "${2:-^idle\$}"; }
sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_hand 'candidate 1'; tw_ready || fail 'the steps were not made ready'; rd next; ok '^published 1$'
sh "$QS" control pause 'stop for now' > "$T/out" 2>&1 || fail 'no pause'; ok '^run: stopped owner asked to pause$'; [ "$(tail -n 1 "$T/out")" = 'next: sh checks/round.sh step, before any wait' ] || fail 'the pause does not name the step'
rs() { grep -q '^run: stopped owner asked to pause$' .vid/RUN-STATE.md || fail "$1 ended the pause"; }
out 'a ticket out'
# its late result, accepted, then merged
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main; git -C "$W" commit -q --allow-empty -m t; git -C "$W" push -q origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///')
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
Q=pr-$P-$h-1; rr_put "$Q" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
rr_put "$Q" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "$Q"; rr_put "grade-$Q" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-$Q"
printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null
rd step; ok "^decided $P $h ticket: accepted"; no '^paused:'; out 'accepted alone'
gh pr ready "$P" -R $R; gh pr merge "$P" -R $R --merge --match-head-commit "$H" --body 'Role: MR' > /dev/null; over 'the merge recorded'; ok "^merged $P"; over 'once more'; rs 'a step'
rd next; ok 'nothing is published'
# an answer ends no pause
sh "$QS" ask own 'May the digest be green?' --gates S04 > "$T/out" 2>&1 || fail 'no question'; O=$(sed -n 's/^asked \(Q[0-9]*\).*/\1/p' "$T/out"); [ -n "$O" ] || fail 'no question asked'; over 'a question to the owner'; sh "$QS" answer "$O" 'Yes, green' > "$T/out" 2>&1 || fail 'the answer was refused'; rs 'an answer'; over 'the answer recorded'
# a task held for the DevAgent's form, then published by the step that finds it released
mkdir -p .vid/tell .vid/tw/tasks; echo 'held t1 why=form at=2026-12-29T10:00:00Z' >> .vid/tell/log; out 'a task held'; echo 'task-dropped t1 words="no" at=2026-12-29T10:01:00Z' >> .vid/tw/log; over 'a held task dropped'; sed '/^task-dropped t1 /d' .vid/tw/log > "$T/l"; cat "$T/l" > .vid/tw/log
printf 'task: Let a deploy name its host\nserves: stage 1\nwhy:\n> the deploy said: no host\ndone when:\n- A deploy names its host.\n' > .vid/tw/tasks/t1.md; printf 'taken 1 at=2026-12-29T10:02:00Z\nreleased t1 at=2026-12-29T10:02:00Z\n' >> .vid/tell/log
rd step; ok '^published [0-9]*$'; no '^paused:'; N=$(sed -n 's/^published //p' "$T/out"); out 'a task out'; printf 'withdrawn %s decision=self-test at=2026-12-29T10:03:00Z\n' "$N" >> .vid/tw/log; gh issue close "$N" -R $R; over 'the task gone'
# a request for the spec
echo 'spec-writer: helper' >> .vid/tw/settings; AL=.vid/tw/asks/log; { echo 'want: the digest is green'; echo 'verb: fix'; echo 'item: own:77'; echo 'for:'; echo 'words: "green" (the owner, now)'; echo 'because: it was asked'; echo 'touches: ROW-007'; echo 'stays: the rest'; } > "$T/rq"
as() { sh "$CHECKS/ask.sh" "$@" > "$T/out" 2>&1 || fail "ask.sh $*"; }; ag() { echo "agent-$1 session=t agent=h1 type=general-purpose transcript=- at=2026-12-29T10:00:00Z" >> .vid/metrics-events; }
TMPDIR=$T/tmp; export TMPDIR; mkdir -p "$TMPDIR"; as new "$T/rq"; over 'a request not sent'; as open 1; F=$(sed -n 's/^ask-folder 1 //p' "$T/out"); out 'a request sent'
cp $AL "$T/al"; sed '/^out 1 /s/ at=[^ ]*/ at=2026-12-01T10:00:00Z/' "$T/al" > $AL; over 'a helper of hours ago, no agent at work'; ag start; out 'a helper of hours ago, still at work'; ag stop; cat "$T/al" > $AL
echo 'nothing REQ-1 so' > "$F/.vid/asked/answer"; over 'a request answered'; printf '%s 1 at=2026-12-29T10:04:00Z\n' review >> $AL; over 'a reading nobody makes'; ag start; out 'its reader at work'; ag stop; echo 'done 1 at=2026-12-29T10:05:00Z why="over"' >> $AL; chmod 000 $AL; if [ ! -r $AL ]; then rd step; no '^paused:'; fi; chmod 644 $AL; over 'a request over'
# a change somebody handed in: to check, under check, waiting on the owner; a read that fails
echo 'spec-home: owner/shop-vid-home' >> .vid/tw/settings; ch_open 7 aaaa1111; echo 'mia: the digest at eight. It changes 1 row.' > "$T/ch/ask"; out 'a change to check' '^change-due 7$'
: > "$T/ch/hold"; sh "$CHECKS/change.sh" check 7 > "$T/ck1" 2>&1 & CP=$!
i=0; while [ ! -f "$T/ch/running" ] && [ "$i" -lt 600 ]; do sleep 0.1; i=$((i + 1)); done; [ -f "$T/ch/running" ] || fail 'the check did not start'
out 'a change under check'; rm -f "$T/ch/hold"; wait "$CP" || fail 'the check failed'; CP=''; over 'a change that waits on the owner'
echo 'GitHub did not answer' > "$T/ch/fail"; out 'the changes not read'; rm "$T/ch/fail"; over 'the changes read again'
# a grade asked, and one lost, which waits on the owner
{ grep -v '^close-wait-minutes:' .vid/tw/settings; echo 'close-wait-minutes: 600'; } > "$T/st"; cat "$T/st" > .vid/tw/settings; sh "$CHECKS/grade.sh" ask > "$T/out" 2>&1 || fail 'the grade ask failed'; out 'a grade asked'
sed 's/^close-wait-minutes:.*/close-wait-minutes: 0/' .vid/tw/settings > "$T/st"; cat "$T/st" > .vid/tw/settings; rd step; ok '^grade-again '; no '^paused:'; over 'a grade ask lost'
# continue: as ever
rs 'all this'; sh "$QS" control continue 'go on' > "$T/out" 2>&1 || fail 'no continue'; ok '^run: active$'; no '^next: '; rd step; no '^paused:'; rd next; no 'nothing is published'
echo 'round-pause: ok'
