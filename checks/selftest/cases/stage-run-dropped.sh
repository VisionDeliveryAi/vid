#!/bin/sh
# Purpose: selftest case — the owner drops a stage's full run (PD-6), checks/close.sh on the writer's toy and the fake gh, GitHub auto, a step of the
# next stage being built. Its run is out: `close.sh drop 1 "<words>"` closes its run and grade issues, each told `vid: withdrawn` with the owner's
# words; the run is out no more, a late red report of it opens nothing and asks nothing again, no candidate of the same work comes, nor when the
# next stage's step or a fix of the runs' tools merges; the next stage waits and says for what. The stage is not closed; the board, the status's line and the stage's own refusal
# each say the drop in one line. The folder lost and its records restored, all of it stands. A step of the stage merges: a new candidate is due, asked as any. Dropped while its
# deploy's okay is out, that okay is closed too; taken back (`off`), a candidate is due at once. Without words, with a delegate's name, twice, taken
# back twice, or once the test site carries the candidate, it is refused and nothing is written. Env: CHECKS.
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "stage-run-dropped: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
WD='its rows run with "the next" stage, 100% sure'
refd() { c0=$(ls -R "$K" | cksum); cs drop "$@"; [ "$RC" = 1 ] && grep -q '^refused stage 1: ' "$T/out" && [ "$(ls -R "$K" | cksum)" = "$c0" ] || fail "not refused: drop $*"; }
told() { for i in "$@"; do grep -q '^CLOSED' "$FAKEGH/issues/$i/state" || fail "#$i is still open"; [ "$(cat "$FAKEGH/issues/$i/comments"/* | grep -cF "$WD")" = 1 ] && grep -rqF 'vid: withdrawn. The owner dropped ' "$FAKEGH/issues/$i/comments" || fail "#$i is not told why, once"; done; }
board() { sh "$CHECKS/next-page.sh" board > "$T/out" 2>&1 || fail 'no board'; }
iss() { sed -n "s/^issue$TAB//p" "$1"; }
cl_toy; nt step S05 ROW-017; S5=$TN; fetch; cs out; ok '^out stage-1$'
board; ok '^stage: 1 | .* closed$'; no 'dropped'
refd 1; refd 1 ' '; refd 1 "$WD" --by RM; refd 1 --by RM; refd 1 off
cs drop 9 "$WD"; [ "$RC" = 1 ] || fail 'a stage with no run was dropped'; ok '^refused stage 9: no candidate'
cs drop 1 "$WD"; [ "$RC" = 0 ] || fail 'the run could not be dropped'; ok '^dropped 1 1$'
G=$(iss "$K/s1ask"); told "$N" "$G"
still() { cs out; no '^out stage-1$'; cs owed; no '^stage 1$'; no 'staging 1$'; no '^close-stage'; told "$N" "$G"; cs conds 1; ok "withdrawn on the owner's word$"
  cs why; ok "^1: its full run dropped on the owner's word, not closed"; board; [ "$(grep -c "^stage: 1 | .* | 0 | .*; its full run dropped on the owner's word, not closed$" "$T/out")" = 1 ] || fail 'the board does not say the drop in the stage'"'"'s line'; }
still
rq p1c1-1 "$X" alpha $(allof fail:no); fetch; cp .vid/tw/handed "$T/h"; cs decide --stage 1; no '^close-again'; cmp -s "$T/h" .vid/tw/handed || fail 'a late report of a dropped run changed the records'
refd 1 again
# the next stage's step merges: neither stage has a candidate, and each says why
mg 40 "$S5"; tw_hand 'row ROW-017 accepted'; fetch; still; cs stage 1; [ "$RC" = 1 ] || fail 'the stage went on'; ok "dropped on the owner's word\|withdrawn on the owner's word"; cs stage 2; [ "$RC" = 1 ]; ok 'stage 1 not closed'
# a fix of the runs' tools alone merges: the drop stands
mkdir -p .vid/tw/tasks; printf 'task: the run tool\nserves: stage 1\ntooling: yes\nwhy:\n> x\n' > .vid/tw/tasks/t1.md; nt task - -; sed "s/^published $TN .*/published $TN kind=task key=t1 serves=none to=- tooling=yes at=2026-11-09T10:00:00Z/" .vid/tw/log > "$T/l"; cat "$T/l" > .vid/tw/log
cs why; ok 'tooling tasks open 1'; mg 42 "$TN"; fetch; still
# the folder lost, the records restored
echo "state-repo: owner/vid-state" >> .vid/tw/settings; sh "$GS" state-setup > "$T/out" 2>&1 || fail 'no state repository'; sh "$GS" lock-take ac > "$T/out" 2>&1 || fail 'no lock'; sh "$GS" state-save > "$T/out" 2>&1 || fail 'not saved'; sh "$GS" lock-free > "$T/out" 2>&1 || fail 'the lock was kept'
cp .vid/round/read "$T/rd"; mkdir "$T/back"; cd "$T/back"; sh "$GS" state-restore owner/vid-state > "$T/out" 2>&1 || fail 'the restore failed'; sh "$GS" lock-take ac > "$T/out" 2>&1 || fail 'no lock in the restored project'
sh "$GS" results-fetch > "$T/out" 2>&1 || fail 'the restored folder could not read'; mkdir -p .vid/round; fetch; still
# a step of the stage merges: a new candidate, with a run and grade of its own; its deploy's okay out, dropped too
nt fix S02 ROW-001; mg 41 "$TN"; tw_hand 'row ROW-001 accepted'; fetch; cs why; no "its full run dropped"; cs owed; ok '^stage 1$'
cl_ask; [ "$CN" = 2 ] || fail "the new candidate is $CN"; board; no 'dropped'; cl_c3; cs okay --stage 1; O=$(sed -n 's/^asked \([0-9]*\) okay stage-1$/\1/p' "$T/out"); [ -n "$O" ] || fail 'no okay went out'
fetch; cs drop 1 "$WD"; [ "$RC" = 0 ] || fail 'not dropped with its okay out'; told "$O"; cs out; no '^out stage-1$'; cs owed; no '^stage 1$'; no '^okay staging'
# taken back: a candidate at once, of the same work
cs drop 1 off; ok '^drop-off 1 2$'; [ "$RC" = 0 ] || fail 'not taken back'; refd 1 off; cs owed; ok '^stage 1$'; cl_ask; [ "$CN" = 3 ] || fail "the candidate after the drop was taken back is $CN"
cl_c3; cl_d1; refd 1 "$WD"; ok 'the test site carries'; [ ! -f "$K/withdrawn" ] || fail 'dropped with the test site carrying it'
exit 0
