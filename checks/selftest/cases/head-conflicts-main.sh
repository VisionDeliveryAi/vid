#!/bin/sh
# Purpose: selftest case — a head that conflicts with main is found before its full run and at the ask (WAITS-SPEC, part 1), on the fixture project with a local
# bare repository as origin. The first run of a head that clashes does not run: exit 1, the files named, no environment taken, nothing pushed. A head only
# behind main runs, and so does one of a repository with no main, and a repeat run at a head that has its report, clash or not, with no word of it. Main moved
# into a clash during a first run: the report is pushed, exit 0, and the clash is said under it. `ready` gives `gap ticket — conflicts with main: <paths>`, one
# line, and none once main is merged in, nor for a head only behind, nor with no main. Skips where devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
git merge-tree -h 2>&1 | grep -q write-tree || { echo 'this git cannot try a merge'; exit 77; }
R=$CHECKS/../devagent/test-manager/run.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "head-conflicts-main: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
DEVAGENT_ENVIRONMENTS=$T/envs; export DEVAGENT_ENVIRONMENTS; sp_project; cd "$T"; S=$T/work/dev-setup.txt; O="git -C $T/origin.git"; D=$T/dev
mkdir -p "$T/work/tickets"; printf '# A ticket\n\n## Header\n\n- kind: step\n\n## Engines\n\n- primary: alpha\n\n## Rows\n\n> ROW-001 | behavior | a | b | n/a | x | REQ-001 | origin: REQ-001\n- ROW-001 marks: none\n' > "$T/work/tickets/3-plain.md"
h() { git -C "$D" rev-parse "$1"; }; h12() { h "$1" | cut -c1-12; }
# save <branch> <file> <text>: a commit of it on the branch, pushed
save() { git -C "$D" checkout -q "$1"; echo "$3" > "$D/$2"; git -C "$D" add -A; sp_git -C "$D" commit -qm "$2 is $3"; git -C "$D" push -q origin "$1"; }
run() { RC=0; sh "$R" run --setup "$S" --ask "pr-$1-$(h12 "$2")" --commit "$(h "$2")" --select "${3:-ROW-001}" --engines alpha --no-product > "$T/out" 2>&1 || RC=$?; }
ready() { RC=0; sh "$R" ready --setup "$S" --ticket 3 --pr "$1" --head "$(h "$2")" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "ready exited $RC"; }
has() { $O rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; }
printf 'if [ -f "$SP_T/moves" ]; then sh "$SP_T/moves"; rm "$SP_T/moves"; fi\nexit 0\n' > "$D/tests/cases/ROW-007-moves.sh"; save main README base
for b in clash side late; do git -C "$D" branch "$b" main; done
save clash product.txt ours; save clash 'two words.txt' ours; save side new.txt ours; save late late.txt ours; save main product.txt theirs; save main 'two words.txt' theirs
# a clash: not run
run 1 clash; [ "$RC" = 1 ] && [ "$(grep -c '^not run: the head conflicts with main: ' "$T/out")" = 1 ] || fail "a head that clashes was run ($RC)"
grep -qx 'not run: the head conflicts with main: product.txt, two words.txt' "$T/out" || fail 'the clashing files are not named'
! has "pr-1-$(h12 clash)-1" || fail 'a report was pushed'; ! grep -rqs '^== alpha' "$T/work/runs" || fail 'the runner started'; [ -z "$(ls "$T/envs" 2>/dev/null | grep -v lock || true)" ] || fail "an environment was taken: $(ls "$T/envs")"
# only behind main: runs, with no word of main
run 2 side; [ "$RC" = 0 ] && has "pr-2-$(h12 side)-1" && ! grep -q 'conflicts with main' "$T/out" || fail "a head only behind main did not run ($RC)"
# ready, and after the merge
ready 1 clash; [ "$(grep -c 'conflicts with main' "$T/out")" = 1 ] && grep -qx 'gap ticket — conflicts with main: product.txt, two words.txt' "$T/out" || fail 'ready does not name the clash'
ready 2 side; ! grep -q 'conflicts with main' "$T/out" || fail 'ready names a clash of a head only behind main'
git -C "$D" checkout -q clash; sp_git -C "$D" merge -q -X ours -m 'main merged in' main; git -C "$D" push -q origin clash
ready 1 clash; ! grep -q 'conflicts with main' "$T/out" || fail 'ready names a clash after main was merged in'; run 1 clash; [ "$RC" = 0 ] || fail "the head with main in did not run ($RC)"
# main moves into a clash while a first run goes on: its report stands, the clash under it; a repeat there runs, silent, and moves nothing
git clone -q "$T/origin.git" "$T/other"; printf 'cd "%s/other" && echo theirs > late.txt && git add -A && git -c user.email=o@x -c user.name=o commit -qm late && git push -q origin main\n' "$T" > "$T/moves"
run 4 late 'ROW-00[17]'; K=pr-4-$(h12 late); [ "$RC" = 0 ] && has "$K-1" && grep -qx "pushed vid-results/$K-1" "$T/out" || fail "the run beside which main moved ($RC)"
grep -qx 'the head conflicts with main now: late.txt' "$T/out" || fail 'the clash that came during the run is not said'
run 4 late; [ "$RC" = 0 ] && has "$K-2" && ! grep -q 'conflicts with main' "$T/out" || fail "a repeat at a head with a report ($RC)"
# no main yet
$O update-ref refs/heads/other refs/heads/main; $O symbolic-ref HEAD refs/heads/other; $O update-ref -d refs/heads/main
save side new.txt again; run 2 side; [ "$RC" = 0 ] && ! grep -q 'conflicts with main' "$T/out" || fail "with no main the head did not run ($RC)"
ready 2 side; ! grep -q 'conflicts with main' "$T/out" || fail 'ready names a clash with no main'
echo 'head-conflicts-main: ok'
