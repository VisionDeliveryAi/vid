#!/bin/sh
# Purpose: selftest case — the old records branch is its repository's default branch, which GitHub never deletes (RECORDS-REPO R2,
# §3.1). On fixtures/records.sh's project, a spec repository whose default branch is vid-state/records: the move leaves that branch at one commit
# with no files, over the head it read, so the records are in no branch there, and says so; the move ends, the next start has nothing left
# to do, and a folder left behind finds no records there and is told where they went. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-move-default: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state
rr_project "$T/p"; rr_saved || fail 'the toy could not save'; H0=$(rr_head $OLD); rr_files $OLD "$T/before"; git --git-dir="$(rr_at $OLD)" symbolic-ref HEAD refs/heads/vid-state/records; cp -R "$T/p" "$T/f"
G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail "the move exited $RC"
O=$(rr_head $OLD); [ -n "$O" ] && [ -z "$(git --git-dir="$(rr_at $OLD)" ls-tree -r "$O")" ] && [ "$(git --git-dir="$(rr_at $OLD)" rev-list --count "$O")" = 1 ] || fail 'the old default branch is not one commit with no files'
grep -q "default branch" "$T/out" || fail 'the move does not say the branch stays, with no files'
git --git-dir="$(rr_at $NEW)" merge-base --is-ancestor "$H0" "$(rr_head $NEW)" || fail 'the new place does not hold the whole line of records'; rr_files $NEW "$T/after"; D=$(rr_same "$T/before" "$T/after"); [ -z "$D" ] || fail "the records are not as before the move: $D"
C start; [ "$RC" = 0 ] && ! grep -q 'records-move' "$T/out" || fail 'the next start still has a move to end'; C end
cd "$T/f"; C start; [ "$RC" = 1 ] && grep -q "the records moved to $NEW" "$T/out" || fail 'a folder left behind is not told where they went'; [ "$(rr_head $OLD)" = "$O" ] || fail 'it wrote at the old place'; [ -f .vid/tell/ana.md ] || fail 'its own records were touched'
mkdir "$T/x"; cd "$T/x"; G state-restore $OLD; [ "$RC" = 1 ] && grep -q "the records moved to $NEW" "$T/out" || fail 'a restore from the old place does not say where they went'
echo 'state-move-default: ok'
