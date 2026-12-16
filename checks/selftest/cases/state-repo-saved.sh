#!/bin/sh
# Purpose: selftest case — a project saved before its plan was approved is no new one (RECORDS-REPO §2): its records have one place. On
# fixtures/records.sh's project with no approved plan. (1) saved at the spec repository, one folder: its start goes on there, with the line
# that names the move; setup state-repo is refused naming state-move; state-move takes the records with it. (2) two folders, the plan
# approved in one: the other's start restores and goes on at the same place, and its setup is refused. (3) after the move ended, the folder
# left behind, plan not approved: its start is told where the records went, and nothing is written back. (4) a folder that never saved, the
# old place holding records: with no name set its start goes on there; with a name set (nothing in that folder says the project was saved) the
# start is refused before anything is saved at the new name, the repository not made, and state-move moves the records; so in GitHub manual. (5) the
# old place read only where it decides: unread, by git or by GitHub, refused, nothing written. (6) nothing at the old place: a new project, as before.
# Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-repo-saved: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state
P() { RC=0; sh "$CHECKS/planner.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
ratify() { printf 'ratified hash=0123456789ab plan=0123456789ab at=2026-11-03T11:00:00Z words=Yes, publish it\n' > .vid/plan/ratified; }
none() { [ ! -d "$(rr_at $NEW)" ] || fail "$1: the new repository was made"; }
told() { [ "$RC" = 1 ] && grep -q 'state-move' "$T/out" || fail "$1: setup state-repo is not refused naming state-move (exit $RC)"; [ -z "$(sed -n 's/^state-repo://p' .vid/tw/settings)" ] || fail "$1: the setting was written"; }
moved() { [ "$RC" = 0 ] || fail "$1: the move exited $RC"; [ -z "$(rr_head $OLD)" ] && [ "$(rr_lock $OLD)" = "the-records-moved-to-$NEW" ] || fail "$1: the old place is still open"
  git --git-dir="$(rr_at $NEW)" merge-base --is-ancestor "$2" "$(rr_head $NEW)" || fail "$1: the new place has not the records from before"; }
# saved, not approved, as a folder of the release before: its records at the spec repository
rr_project "$T/p" not; rr_saved || fail 'the toy could not save'; H0=$(rr_head $OLD); cd "$T"; cp -Rp p p0; cp -Rp gh gh0
reset() { cd "$T"; rm -rf p q gh; cp -Rp p0 p; cp -Rp gh0 gh; cd p; }
# 1. one folder
reset; C start; [ "$RC" = 0 ] && grep -qx 'connect: ready' "$T/out" && grep -q "^connect records-place: .*$OLD" "$T/out" || fail "1: a saved project with no approved plan did not start as one from before (exit $RC)"
C end; [ "$RC" = 0 ] || fail '1: its end failed'; P setup state-repo $NEW --words there; told 1; none 1; H=$(rr_head $OLD); G state-move $NEW --words 'yes, move them'; moved 1 "$H"
C start; [ "$RC" = 0 ] && ! grep -q 'records-place' "$T/out" || fail "1: the start after the move exited $RC"; C end
# 2. two folders, approved in the one
reset; cp -Rp "$T/p" "$T/q"; C start; ratify; printf 'from p\n' > .vid/tell/p.md; C end; [ "$RC" = 0 ] || fail '2: the first folder did not save'
cd "$T/q"; P setup state-repo $NEW --words there; told 2; C start; [ "$RC" = 0 ] && [ -f .vid/tell/p.md ] || fail "2: the second folder did not go on with the first's records (exit $RC)"; C end; none 2
# 3. after a finished move elsewhere
reset; cp -Rp "$T/p" "$T/q"; G state-move $NEW --words 'yes, move them'; moved 3 "$H0"; cd "$T/q"; C start
[ "$RC" = 1 ] && grep -q "the records moved to $NEW: run /vid:vid-run $NEW in an empty folder" "$T/out" || fail "3: the folder left behind is not told where the records went (exit $RC)"
P setup state-repo owner/third --words there; told 3; [ -z "$(rr_head $OLD)" ] && [ ! -d "$(rr_at owner/third)" ] || fail '3: the folder left behind wrote back'
# 4. a folder that never saved
unsaved() { reset; rm -rf .vid/state-at .vid/lock-at .vid/lock-session "$(git rev-parse --absolute-git-dir)/vid-records.git"; }
unsaved; C start; [ "$RC" = 0 ] && [ "$(cat .vid/state-at)" = "$H0" ] || fail "4: with no name set the start did not take the records saved at the old place (exit $RC)"; C end
for M in auto manual; do unsaved; [ "$M" = auto ] || printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T12:00:00Z\n' >> .vid/plan/setup
  P setup state-repo $NEW --words there; [ "$RC" = 0 ] || fail "4 $M: a name was not taken where nothing says the project was saved (exit $RC)"
  C start; [ "$RC" = 1 ] && grep -q "state-move $NEW" "$T/out" && [ "$(rr_head $OLD)" = "$H0" ] || fail "4 $M: the start went on at the new name past the records at $OLD (exit $RC)"; none "4 $M"
  G state-move $NEW --words 'yes, move them'; moved "4 $M" "$H0"; C start; [ "$RC" = 0 ] || fail "4 $M: the start after the move exited $RC"; C end; done
# 5. unread
rr_stopper; unsaved; mkdir "$T/lsbin"; R=$(command -v git); printf '#!/bin/sh\ncase " $* " in *" ls-remote "*code-spec*) echo "fatal: unable to access it" >&2; exit 128 ;; esac\nexec "%s" "$@"\n' "$R" > "$T/lsbin/git"; chmod +x "$T/lsbin/git"
OP=$PATH; PATH="$T/lsbin:$PATH"; C start; [ "$RC" = 1 ] && grep -q "$OLD.*could not be read" "$T/out" || fail "5: with the old place unread the start did not say so (exit $RC)"
P setup state-repo $NEW --words there; C start; [ "$RC" = 1 ] && grep -q "$OLD.*could not be read" "$T/out" || fail "5: with the old place unread and a name set the start did not say so (exit $RC)"; none 5
printf '#!/bin/sh\nexec "%s" "$@"\n' "$R" > "$T/lsbin/git"; printf '#!/bin/sh\ncase "$*" in "repo view %s "*) echo "HTTP 503: Service Unavailable" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' $OLD "$T/bin/gh" > "$T/lsbin/gh"; chmod +x "$T/lsbin/gh"
unsaved; C start; [ "$RC" = 1 ] && grep -q "$OLD.*could not be read" "$T/out" || fail "5: GitHub failing on the old place was taken for a new project (exit $RC)"; PATH=$OP
# 6. a new project, its repositories with nothing of ViD's
reset; git --git-dir="$(rr_at $OLD)" update-ref -d refs/heads/vid-state/records; git --git-dir="$(rr_at $OLD)" update-ref -d refs/heads/vid-state/lock; rr_project "$T/n" not; C start; [ "$RC" = 1 ] && grep -q 'setup state-repo' "$T/out" || fail "6: a new project is not asked for its records' place (exit $RC)"
P setup state-repo $NEW --words there; C start; [ "$RC" = 0 ] || fail "6: a new project with its name did not start (exit $RC)"; C end; [ -n "$(rr_head $NEW)" ] && [ -z "$(rr_head $OLD)" ] || fail '6: its records are not at the new name'
echo 'state-repo-saved: ok'
