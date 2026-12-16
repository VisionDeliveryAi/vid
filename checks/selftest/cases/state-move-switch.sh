#!/bin/sh
# Purpose: selftest case — the switch to GitHub manual moves the records with it (RECORDS-REPO R2, §3.3). On fixtures/records.sh's
# project in GitHub auto, its records at the spec repository: mode.sh manual asks state-repo, and planner.sh setup refuses the answer,
# naming state-move; state-move with the owner's answer moves the records and records the answer, and the switch goes on, asking it
# no more, its lock and records at the new place. With the move stopped after its line, the switch does not ask, and its own start ends the move first.
# With one repository the answer may still be the spec repository itself, where nothing moves (FB-3 B2). Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-move-switch: $*" >&2; cat "$T/out" "$T/mo" >&2 2>/dev/null; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state
toy() { rm -rf "$T/gh/repos"; rr_project "$1"; { printf 'run: active\nsession: S1\nmode: tickets\nplan: required\nstage: 0\n\n## The plan\n\n```vid-plan\n'; cat "$T/plan.blk"; printf '```\n'; } > .vid/RUN-STATE.md
  N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"; rr_saved || fail 'the toy could not save'; gh_wclear; }
sw() { mn_switch --applied "$AP" --devagent 'DevAgent is stopped, I stopped it' --words 'yes, ratify'; }
ended() { [ "$MN_RC" = 0 ] || fail "$1: the switch exited $MN_RC"; [ -n "$(rr_head $NEW)" ] && [ -z "$(rr_head $OLD)" ] && [ "$(rr_lock $OLD)" = "the-records-moved-to-$NEW" ] || fail "$1: the records did not move with the switch"
  git --git-dir="$(rr_at $NEW)" cat-file -e "$(rr_head $NEW):tell/ana.md" || fail "$1: a note did not move"; [ "$(sh -c '. "$1/lib.sh"; ghmode' x "$CHECKS")" = manual ] || fail "$1: the mode is not manual"; }
toy "$T/p"; sw; [ "$MN_RC" = 3 ] && grep -qx 'ask state-repo' "$T/mo" || fail "the switch did not ask state-repo (exit $MN_RC)"
RC=0; sh "$CHECKS/planner.sh" setup state-repo $NEW --words 'there' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'state-move' "$T/out" || fail 'the answer was taken past the records'
G state-move $NEW --words 'there, move them'; [ "$RC" = 0 ] || fail "the move exited $RC"; sw; ended 'the move made first'
# stopped after its line: not asked again
toy "$T/q"; rr_stopper; K=1; while :; do rr_stop after "$K"; G state-move $NEW --words 'there, move them'; ! grep -q '^state-move ' .vid/tw/log || break; K=$((K + 1)); [ "$K" -lt 9 ] || fail 'the move never writes its line'; export VID_LOCK_COLD=0; done; rr_stop
export VID_LOCK_COLD=0; sw; ! grep -q '^ask ' "$T/mo" || fail 'with a move under way the switch asks again'; ended 'the move under way'; unset VID_LOCK_COLD
# one repository: the spec repository itself
toy "$T/o"; RC=0; sh "$CHECKS/planner.sh" setup layout one --words 'one' > "$T/out" 2>&1 && sh "$CHECKS/planner.sh" setup state-repo $OLD --words 'the same' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx "state-repo: $OLD" .vid/tw/settings || fail 'with one repository the old spec repository was refused'
echo 'state-move-switch: ok'
