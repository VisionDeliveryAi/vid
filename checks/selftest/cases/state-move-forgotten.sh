#!/bin/sh
# Purpose: selftest case — a folder left behind by the move of the records writes nothing back (RECORDS-REPO R2, §3.3). On
# fixtures/records.sh's project in GitHub auto, a second folder of it keeping the old setting, at each state of the move from the old
# lock dated ahead on (each push after it made, and the move ended): its start, its save and a post of its own are refused, the start
# naming the records' new place and what to run, and no branch changes at either place; `state-restore <old>` in an empty folder says where they went.
# A folder that holds a move's line for another name is refused too. In an approved project planner.sh setup state-repo is refused,
# whether the folder ever saved or not, naming state-move. Named by the owner there, the new place brings the folder up to date. And on the scripts of
# version 0.26.12.10.1 (its tag; without it, this part is skipped) the forgotten folder's start and save write nothing. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-move-forgotten: ${K:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state; SAY="the records moved to $NEW: run /vid:vid-run $NEW in an empty folder. This folder is left as it is; anything in it that was never saved is here alone"
all() { for _r in $OLD $NEW; do echo "$_r"; git --git-dir="$(rr_at $_r)" for-each-ref; done; }
P() { RC=0; sh "$CHECKS/planner.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
rr_project "$T/p"; printf 'published 1 step=S01 at=2026-11-03T12:00:00Z\n' >> .vid/tw/log; gh_issue 'Skeleton' > /dev/null
P setup state-repo $NEW --words 'there'; [ "$RC" = 1 ] && grep -q 'state-move' "$T/out" && ! grep -q '^state-repo:' .vid/tw/settings || fail 'an approved project that never saved took the setting past the records'
rr_saved || fail 'the toy could not save'; P setup state-repo $NEW --words 'there'; [ "$RC" = 1 ] && grep -q 'state-move' "$T/out" || fail 'an approved project that saved took the setting past the records'
cd "$T"; cp -Rp p p0; cp -Rp gh gh0; rr_stopper
# refused <checks folder> <what>: the folder's start, save and post refused, no branch changed at either place
refused() { all > "$T/r1"; cp -R "$T/f" "$T/f1"; cd "$T/f1"; RC=0; sh "$1/connect.sh" start > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && ! grep -qx 'connect: ready' "$T/out" || fail "$2: the forgotten folder started"
  [ "$1" != "$CHECKS" ] || grep -qF "$SAY" "$T/out" || fail "$2: its start does not say where the records are"
  for a in state-save 'tw-tell 1'; do RC=0; sh "$1/github.sh" $a > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] || fail "$2: $a passed in the forgotten folder"; done
  all | cmp -s - "$T/r1" || fail "$2: the forgotten folder changed a branch"; cd "$T"; rm -rf "$T/f1"; }
V=''; R=$(cd "$CHECKS/.." && pwd -P); if [ "$(git -C "$R" rev-parse --show-toplevel 2>/dev/null)" = "$R" ] && git -C "$R" rev-parse -q --verify 'v0.26.12.10.1^{commit}' > /dev/null; then
  mkdir "$T/v"; git -C "$R" archive v0.26.12.10.1 checks | tar -x -C "$T/v"; V=$T/v/checks; fi
K=0; while :; do K=$((K + 1)); cd "$T"; rm -rf p f gh; cp -Rp p0 p; cp -Rp p0 f; cp -Rp gh0 gh; cd p; rr_stop after "$K"; G state-move $NEW --words 'yes, move them'
  case "$(rr_lock $OLD)" in the-records-moved-to-*) ;; *) [ "$K" -lt 20 ] || fail 'the old lock is never dated ahead'; continue ;; esac
  H=''; [ -s "$T/stop.hit" ] || H=1; rr_stop; refused "$CHECKS" 'this version'; [ -z "$V" ] || VID_LOCK_COLD=0 refused "$V" 'version 0.26.12.10.1'
  [ -z "$H" ] || break; done
[ "$(git --git-dir="$(rr_at $NEW)" show "$(rr_head $NEW):tell/ana.md")" = 'a note on a person' ] || fail 'the records at the new place changed'
mkdir "$T/x"; cd "$T/x"; G state-restore $OLD; [ "$RC" = 1 ] && grep -q "the records moved to $NEW" "$T/out" || fail 'a restore from the old place does not say where they went'
# a line for another name in a forgotten folder
cp -R "$T/f" "$T/f2"; cd "$T/f2"; printf 'state-move to=owner/another from=%s words="that" at=2026-11-03T12:00:00Z\n' $OLD >> .vid/tw/log; C start; [ "$RC" != 0 ] && grep -qF "$SAY" "$T/out" && [ ! -d "$(rr_at owner/another)" ] || fail 'a folder with a line for another name went on'
# the owner names the new place in the forgotten folder: brought up to date
cd "$T/p"; printf 'later\n' > .vid/tell/later.md; C start; C end; cd "$T/f"; G state-move $NEW --words 'yes, there'; [ "$RC" = 0 ] && [ -f .vid/tell/later.md ] && [ "$(cat .vid/state-at)" = "$(rr_head $NEW)" ] || fail 'the owner'"'"'s naming of the new place did not bring the folder up to date'
C start; [ "$RC" = 0 ] && ! grep -q 'records-move' "$T/out" || fail 'the folder brought up to date does not start'; C end
P setup state-repo owner/another --words 'there'; [ "$RC" = 1 ] && grep -q "already in their own repository, $NEW" "$T/out" || fail 'the setting was changed past records that have their own place'
{ grep -v '^layout:' .vid/tw/settings; echo 'layout: one'; } > "$T/s"; cp .vid/tw/settings "$T/s0"; cat "$T/s" > .vid/tw/settings; P setup state-repo $OLD --words 'there'; [ "$RC" = 1 ] && grep -q "already in their own repository, $NEW" "$T/out" && grep -qx "state-repo: $NEW" .vid/tw/settings || fail 'with one repository the setting was put back on the spec repository'; cat "$T/s0" > .vid/tw/settings
[ -n "$V" ] || echo 'state-move-forgotten: the version 0.26.12.10.1 is not at hand: its part was not run'
echo 'state-move-forgotten: ok'
