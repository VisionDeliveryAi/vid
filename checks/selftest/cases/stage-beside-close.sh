#!/bin/sh
# Purpose: selftest case — a stage closes while the next one, started beside it on the owner's words, is being built (PD-22), checks/close.sh and
# queue.sh on the writer's toy and the fake gh, GitHub auto. Stage 2's step merges before stage 1's candidate, so that build holds it. Stage 2, all
# in, names no candidate, takes no test site and does not close: `why` says it waits for stage 1. Stage 1's full run, grade, deploy, staging run and
# close are its own, its records hold no word of stage 2's. Closed, the owner's word for the two ends with it and stage 2 is due. The
# owner's production question names stage 2's work in the build, which goes live too; with no such word on record it reads as ever. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "stage-beside-close: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/sign-off.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
CL_NOASK=1; cl_toy; mkdir -p checks; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/
rs() { sed "$1" .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md; }; rs 's/^stage: 0$/stage: 1/'
sh "$QS" control beside on 2 'start the next one beside it' > "$T/out" 2>&1 || fail 'the yes was refused'
nt step S05 ROW-017; mg 40 "$TN"; tw_hand 'row ROW-017 accepted'; S5=$MC; cl_ask; [ "$(cat "$K/commit")" = "$S5" ] || fail "stage 1's candidate does not hold stage 2's work: nothing is proved"
# stage 2 waits for stage 1, and says so
two() { cs owed; no '^stage 2$'; no 'staging 2$'; no '^close-stage 2'; [ ! -d .vid/decide/stage/2 ] || fail 'stage 2 has a candidate'; cs why; ok '^2: no candidate yet · waits for stage 1, which closes first$'; cs stage 2; [ "$RC" = 1 ] || fail 'stage 2 went on'; ok 'stage 1 not closed'; }
two; ! grep -q 'ROW-017' "$K/ask" || fail "stage 1's run asks stage 2's rows"
cl_c3; ok '^stage-c3 1 passed$'; two; cl_d1; cl_cs; csr 1 pass; ok '^stage-cs 1 passed$'; two
mkdir -p "$K/w1"; echo 'no screens' > "$K/w1/none"
so_paid 1; cs conds 1; [ ! -s "$T/out" ] || fail 'a condition of stage 1 is left'; two; sh "$QS" status > "$T/out" 2>&1; ok '^stage 2: in work beside stage 1'
# one more ticket of stage 2 is out and being built: stage 1 closes all the same
nt fix S05 ROW-017; S5B=$TN; fetch; cs summary --stage 1; WN=$(awk -F'\t' '$1 == "walk" { print $2 }' "$K/facts.txt"); W1N=$(awk -F'\t' '$1 == "working" { print $3; exit }' "$K/facts.txt"); DI=$(awk -F'\t' '$1 == "decided" { print $2 }' "$K/facts.txt" | paste -sd ',' -)
printf '**Working now:** %s · **Went back:** nothing · **Decided for you:** %s · %s\n' "$W1N" "${DI:-nothing}" "$WN" > "$K/summary.md"; cs close-stage --stage 1; ok '^stage-closed 1 at [0-9a-f]*$'
grep -qx 'stage: 2' .vid/RUN-STATE.md || fail 'the run did not move to stage 2'; ! grep -q '^beside:' .vid/RUN-STATE.md || fail "the owner's word outlived its stage"
sed '/^## The next stage/,$d' "$K/report.md" > "$T/rp"; ! grep -q 'ROW-017\|S05' "$T/rp" || fail "stage 1's report holds stage 2's work: $(grep 'ROW-017\|S05' "$T/rp")"
sh "$QS" status > "$T/out" 2>&1; no 'beside'; fetch; cs owed; no '^stage 2$'; mg 41 "$S5B"; tw_hand 'row ROW-017 accepted'; fetch; cs owed; ok '^stage 2$'
# the production question
CH=$(printf 'migrates: no\ndrops: none\nservices: none')
reh1() { cs owed; ok '^okay rehearsal 1$'; cs okay --rehearsal 1; H=$(sed -n 's/^asked \([0-9]*\) okay rehearsal-1$/\1/p' "$T/out"); Q=deploy-$H-1; rm -rf "$T/r/$Q"; rr_put "$Q" report.txt "$(printf 'by: DP\ncommit: %s\noutcome: no backup yet\nkept: none — none\ndecisions: none' "$X")"
  rr_put "$Q" change.txt "$CH"; rr_put "$Q" deploy.xml "$(rr_cases boot=pass)"; send "$Q"; fetch; cs decide --stage 1; ok '^production-yes-asked 1 1$'; W=$(cut -f2 "$K/yes"); }
reh1; case $W in *"records kept: none; it also holds finished work of a later stage, which goes live with it: S05 synonym-aware search (stage 2). Deploy to production? yes or no") ;; *) fail "the production question: $W" ;; esac
sed '/control:beside/d' .vid/decide/queue/answers > "$T/a"; cat "$T/a" > .vid/decide/queue/answers; rm -rf "$K/rh" "$K/yes"
reh1; case $W in *'; outside services changing: none; records kept: none. Deploy to production? yes or no') ;; *) fail "the production question changed with no such word: $W" ;; esac
echo 'stage-beside-close: ok'
