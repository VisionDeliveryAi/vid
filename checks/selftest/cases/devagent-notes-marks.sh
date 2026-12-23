#!/bin/sh
# Purpose: selftest case — three faults of DevAgent's saved notes and marks, on the fake gh, a conversation's work folder. A file over 1 MB is
# left out of every save, said in dm-report.txt once while it stands, so saves with nothing new make no commit; after a whole save it is said again
# (R12-f). A corrupt index in .notes.git, as an older version could leave, does not stop the save (R12-g). A ticket marked `asked` and then
# released is no longer asked about: come back to the same DevAgent, its own line is back, and another ticket's question stays (R12-h).
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-notes-marks: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; NB=refs/heads/vid-dev/notes; W=$T/w; mkdir -p "$W/tickets"
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 3600\nagent-time-limit: 600\nagent-turn-limit: 40\nagents: conversation\n' "$W" > "$T/note"
RC=0; sh "$DM" here "$T/note" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "here ($RC)"
dm() { RC=0; DM_WORK=$W sh "$DM" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1 failed ($RC)"; }
big() { awk 'BEGIN { for (i = 0; i < 15000; i++) printf "ROW-%05d a known limit, written out at some length to pass a megabyte in all\n", i }' > "$W/known-limits.txt"; }
head_() { git -C "$T/code.git" rev-parse -q --verify "$NB"; }; lo() { grep -c 'could not be saved: left out: known-limits.txt' "$W/dm-report.txt" || true; }
gh issue create -R owner/code --title t1 --body x --label ticket > /dev/null; gh issue create -R owner/code --title t2 --body x --label ticket > /dev/null
# R12-f
big; dm next; dm next; h=$(head_); dm next; dm next; [ "$(head_)" = "$h" ] && [ "$(lo)" = 1 ] || fail "a save with nothing new made a commit, or said the file left out again ($(lo) lines)"
echo small > "$W/known-limits.txt"; dm next; big; dm next; [ "$(lo)" = 2 ] || fail "left out again after a whole save, it is said $(lo) times in all, not 2"; echo small > "$W/known-limits.txt"; dm next
# R12-g
printf 'DIRC not an index' > "$W/.notes.git/index"; echo 'built: x' > "$W/tickets/1.txt"; dm next
git -C "$T/code.git" show "$NB:tickets/1.txt" 2>/dev/null | grep -qx 'built: x' || fail "a corrupt index stopped the save: $(tail -n 1 "$W/dm-report.txt")"
# R12-h
dm mark 1 claimed; dm asked 1 'sign in to the host'; dm asked 2 'and to the mail'; dm next; grep -qx 'asked 1 sign in to the host' "$T/out" || fail 'the asked line is not shown'
dm mark 1 released; dm next; grep -qx 'work 1' "$T/out" && grep -qx 'asked 2 and to the mail' "$T/out" || fail 'a released ticket that came back still waits on its old question, or the other question went'
exit 0
