#!/bin/sh
# Purpose: selftest case — an amendment of a merged ticket is refused in plain words (SC-4). On TW's toy in GitHub auto, S02's
# ticket is closed as its merge leaves it. `github.sh tw-hand amend <n>` with no words, as GitHub auto allows, exits 1 with the
# writer's refusal, which names the ways what it lacks goes out (a task ticket or a fix), prints no error about a missing temporary
# file, and amends nothing. On the form fixture's toy in GitHub manual, the same with the owner's words. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "tw-hand-amend-merged: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
refused() { # <mode> <n> [<args>…]
  _m=$1; _n=$2; shift 2; RC=0; CLAUDE_CODE_SESSION_ID=amend-merged sh "$CHECKS/github.sh" tw-hand amend "$_n" "$@" > "$T/out" 2>&1 || RC=$?
  [ "$RC" = 1 ] || fail "$_m: the amendment of the merged #$_n exited $RC"
  grep -qF "#$_n is not open: a merged or closed ticket is never changed; what it lacks goes out as a task ticket (tw-hand task) or a fix" "$T/out" || fail "$_m: the refusal does not name the ways out"
  ! grep -q 'No such file' "$T/out" || fail "$_m: the refusal carries an error about a missing temporary file"
  ! grep -q "^amended $_n " .vid/tw/log || fail "$_m: the merged #$_n was amended"; }
{ tw_toy "$T/toy" && printf 'state-repo: owner/vid-state\n' >> .vid/tw/settings && gh repo create owner/vid-state --private && tw_skel && tw_start S02 && tw_post step S02; } > "$T/out" 2>&1 || fail 'the toy in GitHub auto could not be made'
N=$TW_N
tw_close "$N"; refused 'GitHub auto' "$N"
T0=$T; T=$T0/m; mkdir "$T"
fm_toy "$T/toy" > "$T/out" 2>&1 || fail 'the toy in GitHub manual could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N=$FM_N
tw_close "$N"; refused 'GitHub manual' "$N" --words 'Yes, amend it'
T=$T0; exit 0
