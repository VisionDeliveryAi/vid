#!/bin/sh
# Purpose: selftest case — the evening of a staging deploy that fails on the release's own script, whole, in GitHub auto (docs/specs/
# DEVAGENT-COMMS-DESIGN.md §10, part 6), on the toy and the fake gh, ViD by its own entries and the dev side by dm.sh and deploy.sh wherever a script
# does the work; a DevAgent agent's own comments and reports are written as its role file tells it. ViD asks for the deploy; the deploy fails at
# the release's check and is reported tooling; the okay is closed, the DevAgent told that a task is coming and, its message taken, the task is
# issued; it is claimed, built, graded, asked, accepted and merged; a new candidate, its full run, a new okay; the deploy passes with a real check
# not done, the DevAgent is told that it waits on the owner; the owner answers; the deploy is reported again and passes. At each step one side alone
# is to move: never both waiting, and ViD never says that nothing is left. At the end one task, no comment twice, no open okay and no open message,
# and the task's own test, seen in the full run, is no question to the owner. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md, devagent/agents/deployer.md — the comments and reports the case writes are theirs
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
[ -d "$CHECKS/../devagent" ] || { echo 'comms-evening: needs devagent/, skipped' >&2; exit 77; }
command -v nc > /dev/null 2>&1 || { echo 'comms-evening: no nc, skipped' >&2; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); HOME=$T/home; export HOME; mkdir -p "$HOME"; O2=''
DP=$(cd "$CHECKS/../devagent" && pwd -P)/deployer/deploy.sh; DEVAGENT_ENVIRONMENTS=$T/envs; DP_PORT=48700; export DEVAGENT_ENVIRONMENTS DP_PORT; S=$T/dmw/dev-setup.txt
trap '[ -z "$O2" ] || sh "$DP" stop --setup "$S" --ask "deploy-$O2" > /dev/null 2>&1 || true; rm -rf "${T:?}"' EXIT
fail() { echo "comms-evening: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/evening.sh"
ds() { RC=0; sh "$DP" deploy --setup "$S" --ask "deploy-$1" --target staging --commit "$2" ${3:+--product-change "$3"} > "$T/out" 2>&1 || RC=$?; }   # the deployer's one script
ev_toy
printf '%s\n' "repo: $T/code.git" 'engines: chromium firefox' 'environments: 1' 'case-limit: 30' 'ready-seconds: 20' 'run: true' \
  "start: sh release/check.sh || exit 3; nc -lk 127.0.0.1 \"\$PORT\" > /dev/null 2>&1 & " > "$S"
# ViD asks for the deploy
it; ok '^asked [0-9]* okay stage-0$'; O1=$(sed -n 's/^asked \([0-9]*\) okay stage-0$/\1/p' "$T/out"); mv_ dev work "$O1"
# the deploy fails at the release's check, and is reported tooling
sh "$DMS" mark "$O1" started DP > "$T/out" 2>&1 || fail 'the mark'; ds "$O1" "$EV_M"; [ "$RC" = 4 ] && ok 'failed start, nothing pushed' || fail 'the deploy did not stop at the check'
ds "$O1" "$EV_M" tooling; [ "$RC" = 0 ] && ok "^pushed vid-results/deploy-$O1-1\$" || fail 'the report was not pushed'; hc "$O1" 'vid: reported d1-1' DP; mv_ vid 'the report'
# the okay is closed; the DevAgent has shown no message read yet, so the task is held and it is told that one is coming
it; ok '^d1-tooling 0 start held$'; [ "$(cat "$G/issues/$O1/state")" = CLOSED ] || fail 'the failed okay stands'; last "$O1" > "$T/out"; ok '^vid: failed at start$'; ok 'It needs a tooling fix, by your report'
BD=$(awk '{ print $2 }' .vid/tell/boards); last "$BD" > "$T/out"; ok '^vid: tell 1 — note$'; mv_ dev work "$BD"
hc "$BD" 'DM: taken "vid: tell 1 — note"' DM; mv_ taken
# the task is issued, claimed, built by its roles, graded at its first head, asked and accepted
it; ok '^tell-form t1 proved$'; ok '^published [0-9]*$'; N=$(tk_n t1); [ -n "$N" ] || fail 'no task ticket'; mv_ dev claim "$N"; sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1 || fail 'the backlog'
awk '/^2 Waiting/ { w = 1; next } /^[0-9] / { w = 0 } w' "$T/out" | grep -q "fix the tooling that stopped the staging deploy.*#$N" || fail 'the task is not on the owner'"'"'s list under Waiting'
sh "$DMS" mark "$N" claimed > "$T/out" 2>&1 && ok '^mine$' || fail 'the claim'; mv_ dev work "$N"
( cd "$T/dev" && git fetch -q origin && git checkout -q -b "ticket-$N" "$(sed -n 's/^- base: //p' "$T/toy/.vid/tw/out/issue-$N.md")" && g commit -q --allow-empty -m 'the ticket opened

Role: DM' && git push -q origin "ticket-$N" 2>/dev/null )
P=$(gh pr create -R "$R" --draft --head "ticket-$N" --base main --title 'The release check signs in first' --body "ticket: #$N" | sed 's#.*/##'); sh "$DMS" mark "$N" started > "$T/out" 2>&1 || fail 'the start'
ev_code "ticket-$N" TA tests/TASK-1-1.sh 'sh release/check.sh'; ev_code "ticket-$N" BU release/check.sh 'exit 0'; H=$EV_H; h=$(printf %.12s "$H")
J='ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass'
rp "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 1' "$H")" cases-chromium.xml "$(rr_cases TASK-1-1=pass $J)"
rp "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nTASK-1-1 kept — the deploy gets past the check' "$H")"; rp "sort-pr-$P-$h-1" sorted.txt "$(printf 'by: SR\ncommit: %s' "$H")"
gh pr edit "$P" -R "$R" --body "$(printf 'ticket: #%s\n\nDecisions:\n- the check signs in as the seeded account | why: the page is for signed-in people' "$N")" > /dev/null; gh pr ready "$P" -R "$R" > /dev/null
printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R "$R" --body-file "$T/c" > /dev/null; mv_ vid 'the ask'
it; ok "^decided $P $h ticket: accepted\$"; mv_ dev merge "$N"
gh pr merge "$P" -R "$R" --merge --match-head-commit "$H" --body 'Role: MR' > /dev/null; M2=$(git --git-dir="$T/code.git" rev-parse main); mv_ vid 'the merge'
# a new candidate that holds the fix, its full run, then a new okay
it; ok "^merged $P\$"; ok '^candidate 0 2$'; ok '^asked [0-9]* close stage-0$'; C3=$(sed -n 's/^asked \([0-9]*\) close stage-0$/\1/p' "$T/out"); mv_ dev work "$C3"
sh "$DMS" mark "$C3" started > "$T/out" 2>&1 || fail 'the run'"'"'s start'; grep -qx "commit: $M2" "$G/issues/$C3/body" || fail 'the full run is at another commit'
for c in p1c1:chromium p2c1:firefox p1cx:chromium; do k=${c%:*}; e=${c#*:}; x=$J; [ "$k" != p1cx ] || x='TASK-1-1=pass'; grep -q "^- chunk $k, $e: " "$G/issues/$C3/body" || { cat "$G/issues/$C3/body" > "$T/out"; fail "no chunk $k"; }
  rp "req-$C3-$k-1" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 1' "$M2")" "cases-$e.xml" "$(rr_cases $x)"; hc "$C3" "vid: reported $k-1" DM; done; mv_ vid 'the full run'
it; ok '^stage-c3 0 passed$'; ok '^asked [0-9]* okay stage-0$'; O2=$(sed -n 's/^asked \([0-9]*\) okay stage-0$/\1/p' "$T/out"); mv_ dev work "$O2"; grep -q 'TASK-' .vid/decide/queue/items && { cat .vid/decide/queue/items > "$T/out"; fail 'the task'"'"'s own test is a question to the owner'; }
# it deploys; the real check is not done, and that waits on the owner
sh "$DMS" mark "$O2" started DP > "$T/out" 2>&1 || fail 'the second mark'; echo "real: #$O2-1 not done — the mail account is not made yet" >> "$S"
ds "$O2" "$M2"; [ "$RC" = 0 ] && ok "^pushed vid-results/deploy-$O2-1\$" || fail 'the second deploy'; hc "$O2" 'vid: reported d1-1' DP; mv_ vid 'the second report'
it; ok '^d1-item 0 notreal 1 '; Q=$(sed -n "s/^say to the owner now, as text: \(Q[0-9]*\): .*the real check #$O2-1 is not done.*/\1/p" "$T/out"); [ -n "$Q" ] || fail 'the owner was not asked'; last "$O2" > "$T/out"; ok '^vid: tell 2 — note$'; ok "It waits on the owner's ruling; nothing to do until ViD's next word."; mv_ dev work "$O2"
hc "$O2" 'DM: taken "vid: tell 2 — note"' DM; mv_ taken; it; mv_ owner "the real check #$O2-1 is not done"
# the owner answers; the DevAgent is told, reports again, and it passes
sh "$CHECKS/queue.sh" answer "$Q" again 'the account is made: run it again' > "$T/out" 2>&1 || fail "the answer to '$Q'"
it; ok '^d1-refused 0 1$'; last "$O2" > "$T/out"; ok '^vid: refused d1-1$'; mv_ dev work "$O2"
sed "s/^real: #$O2-1 .*/real: #$O2-1 done — the journey, on this machine, with the mail account/" "$S" > "$T/s" && cat "$T/s" > "$S"; ds "$O2" "$M2"; [ "$RC" = 0 ] && ok "^pushed vid-results/deploy-$O2-2\$" || fail 'the third deploy'; hc "$O2" 'vid: reported d1-2' DP; mv_ vid 'the third report'
it; ok '^d1 0 passed$'; ok '^staged 0$'; ok '^asked [0-9]* cs stage-0$'; mv_ dev work "$(sed -n 's/^asked \([0-9]*\) cs stage-0$/\1/p' "$T/o2")"
# the end: one task, nothing twice, no open okay, no open message
[ "$(grep -c '^published .* kind=task ' .vid/tw/log)" = 1 ] && [ "$(ls .vid/tw/tasks | grep -c .)" = 1 ] || { grep kind=task .vid/tw/log > "$T/out"; fail 'not one task'; }
[ "$(grep -l '^okay: staging$' "$G"/issues/*/body | grep -c .)" = 2 ] || fail 'not two okays'
for n in $(ls "$G/issues"); do case " $(labs "$n") " in *' deploy '*) [ "$(cat "$G/issues/$n/state")" = CLOSED ] || fail "okay #$n is open" ;; esac; [ -d "$G/issues/$n/comments" ] || continue
  d=$(for f in "$G/issues/$n/comments"/*; do [ -f "$f" ] && cksum < "$f"; done | sort | uniq -d); [ -z "$d" ] || fail "a comment stands twice on #$n"; done
tl_ok text; ok '^Messages: none open$'; [ "$(grep -c '^  - ~~DevAgent: ' "$T/out")" = 2 ] || fail 'the history is not the two messages'; ! grep -E '^(held|told)' "$LG" | grep -v '^told [12] \|^held t1 ' > "$T/out" || fail 'more was said'
echo 'comms-evening: ok'
