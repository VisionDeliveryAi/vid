#!/bin/sh
# Purpose: selftest case — ViD's records move to a repository of their own (RECORDS-REPO R2, §3.1). On fixtures/records.sh's project in
# GitHub auto, its records saved twice at the spec repository: github.sh state-move <new> --words "<yes>" inside the run's lock makes
# the new repository, private, and leaves there the whole line of records, .vid/tell/ and .vid/next/papers/ among them, every file as
# it was, its settings naming it, the words kept; the old records branch is gone, the old lock dated ahead under the name of the new
# place, the spec repository's main untouched, the run's lock held at the new place and saves going there; an empty folder starts from it
# alone. Outside a run it takes the lock and frees it. Refused, with nothing made, pushed or written: another session's live lock, a
# name that cannot be used, no words, a stopped landing, records that have their own place already. With nothing saved yet no
# record goes to the spec repository, and the first ones go to the new. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-move: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state
moved() { H=$(rr_head $NEW); [ -n "$H" ] || fail "$1: no records at the new place"
  [ "$(gh repo view $NEW --json isPrivate --jq .isPrivate)" = true ] || fail "$1: the new place is not private"
  [ -z "$(rr_head $OLD)" ] || fail "$1: the old records branch is still there"
  [ "$(rr_lock $OLD)" = "the-records-moved-to-$NEW" ] || fail "$1: the old lock does not say where they went"
  [ "$(git --git-dir="$(rr_at $OLD)" show refs/heads/vid-state/lock:lock | sed -n 's/^at: //p')" -gt 4000000000 ] || fail "$1: the old lock is not dated ahead"
  git --git-dir="$(rr_at $NEW)" show "$H:tw/settings" | grep -qx "state-repo: $NEW" || fail "$1: the settings saved there do not name it"
  [ "$(git --git-dir="$(rr_at $NEW)" symbolic-ref HEAD)" = refs/heads/main ] && [ -n "$(rr_head $NEW main)" ] || fail "$1: the new place's default branch is one of ViD's two"
  for l in "state-move to=$NEW from=$OLD words=\"yes, move them\" at=" "state-moved to=$NEW from=$OLD head=" "state-cleared from=$OLD at="; do git --git-dir="$(rr_at $NEW)" show "$H:tw/log" | grep -q "^$l" || fail "$1: its log has no line '$l…'"; done; }
# inside the run's lock
rr_project "$T/p"; rr_saved || fail 'the toy could not save'; printf 'a second note\n' > .vid/tell/ben.md; rr_saved || fail 'the toy could not save again'
C start; [ "$RC" = 0 ] || fail 'the start failed'; S=$(cat .vid/lock-session); G state-save; [ "$RC" = 0 ] || fail 'the run could not save'   # the start may commit the refresh
H0=$(rr_head $OLD); M0=$(rr_head $OLD main); rr_files $OLD "$T/before"; gh_wclear
G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail "the move exited $RC"; moved 'in a run'
grep -q "The records are now in $NEW, private. Their branch is removed from $OLD. To go on from another folder: /vid:vid-run $NEW" "$T/out" || fail 'the move does not end with what the owner sees'
git --git-dir="$(rr_at $NEW)" merge-base --is-ancestor "$H0" "$H" || fail 'the new place does not hold the whole line of records'
rr_files $NEW "$T/after"; D=$(rr_same "$T/before" "$T/after"); [ -z "$D" ] || fail "the records are not as before the move: $D"
[ -f "$T/after/tell/ben.md" ] && [ -f "$T/after/next/papers/draft.md" ] || fail 'the notes or the papers did not move'
grep -q "^setup-answered key=state-repo value=\"$NEW\" words=\"yes, move them\"" .vid/plan/setup || fail 'the owner'"'"'s words are not in the setup'"'"'s record'
[ "$(rr_head $OLD main)" = "$M0" ] || fail 'the spec repository'"'"'s main changed'
[ "$(rr_lock $NEW)" = "$S" ] || fail 'the run'"'"'s lock is not held at the new place'
printf 'after the move\n' > .vid/tell/carl.md; C end; [ "$RC" = 0 ] || fail 'the end after the move failed'; [ -z "$(rr_lock $NEW)" ] || fail 'the end did not free the lock at the new place'
git --git-dir="$(rr_at $NEW)" cat-file -e "$(rr_head $NEW):tell/carl.md" 2>/dev/null && [ -z "$(rr_head $OLD)" ] || fail 'a save after the move did not go to the new place alone'
# an empty folder from the new place alone; and the moved folder's next start, with no move left
mkdir "$T/e"; cd "$T/e"; C start --state $NEW; [ "$RC" = 0 ] && [ -f .vid/tell/carl.md ] || fail 'an empty folder did not start from the new place'; C end; cd "$T/p"; C start; [ "$RC" = 0 ] && ! grep -q 'records-\(move\|place\)' "$T/out" || fail 'the next start speaks of a move or of the old place'; C end
gh_wclear; G state-move owner/another --words 'again'; [ "$RC" = 1 ] && grep -q "already in their own repository, $NEW" "$T/out" && [ ! -s "$T/gh/writes" ] || fail 'a second move was not refused'
# outside a run: the lock taken and freed; what a move refuses first
rm -rf "$T/gh/repos"; rr_project "$T/q"; rr_saved || fail 'the toy could not save'; H0=$(rr_head $OLD)
none() { [ "$RC" = 1 ] || fail "$1 exited $RC, not 1"; [ ! -d "$(rr_at $NEW)" ] && ! grep -q '^state-move ' .vid/tw/log && [ "$(rr_head $OLD)" = "$H0" ] || fail "$1: something was made or written"; }
G state-move $NEW; none 'a move with no words'; mkdir .vid/landing; G state-move $NEW --words 'yes'; none 'a move beside a stopped landing'; rmdir .vid/landing
CLAUDE_CODE_SESSION_ID=other sh "$CHECKS/github.sh" lock-take > /dev/null 2>&1; rm -f .vid/lock-session .vid/lock-at; G state-move $NEW --words 'yes'; none 'a move beside a live run'; grep -q 'the run is open in another session' "$T/out" || fail 'a live run is not named'; rr_free $OLD
gh repo create owner/public > /dev/null; G state-move owner/public --words 'yes'; none 'a public repository'; G state-move $OLD --words 'yes'; none 'the spec repository itself'; G state-move owner/code --words 'yes'; none 'the code repository'
G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail "outside a run the move exited $RC"; moved 'outside a run'; [ -z "$(rr_lock $NEW)" ] && [ ! -s .vid/lock-session ] || fail 'the lock the move took was not freed'
# nothing saved yet
rm -rf "$T/gh/repos"; rr_project "$T/z"; gh_wclear; G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail "with nothing saved the move exited $RC"; moved 'with nothing saved'
! grep -q "^$OLD push refs/heads/vid-state/records" "$T/gh/writes" || fail 'with nothing saved a record went to the spec repository'
# in GitHub manual the records have their place already
printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T12:00:00Z\n' >> .vid/plan/setup; G state-move owner/another --words 'yes'; [ "$RC" = 1 ] || fail 'in GitHub manual a move was taken'
echo 'state-move: ok'
