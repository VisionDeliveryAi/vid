#!/bin/sh
# Purpose: selftest case — a restore never drops records without keeping them and saying so (FP-P2 REC-2). On the self-test's fake GitHub,
# folders A and B of one project: A writes a line to .vid/next/ after its last save; B saves; A's restore, without and then with the repository
# argument, puts B's records in, prints `this folder's records before the restore are kept in .vid/replaced/<time>`, and that folder holds A's line;
# six restores keep five copies; a restore whose results fetch fails leaves state-at at the restored commit, and A's next save passes; a restore
# while .vid/landing/ exists is refused, nothing replaced. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_SAVE_AT VID_LOCK_COLD 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "state-restore-keeps: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/a"; GS=$CHECKS/github.sh; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
SR=$T/gh/repos/owner%code-spec/remote.git; head_() { git -C "$SR" rev-parse -q --verify refs/heads/vid-state/records 2>/dev/null || true; }
A=$T/a; B=$T/b
sh "$GS" state-save > "$T/out" 2>&1 || fail "A's first save failed"
mkdir "$B"; (cd "$B" && sh "$GS" state-restore owner/code-spec) > "$T/out" 2>&1 || fail 'B could not restore'
bsave() { (cd "$B" && sh "$GS" state-restore > /dev/null && mkdir -p .vid/decide && printf 'B answer %s\n' "$1" >> .vid/decide/b-answers && sh "$GS" state-save) > "$T/out" 2>&1 || fail "B's save $1 failed"; }
kept() { ls .vid/replaced 2>/dev/null | wc -l | tr -d ' '; }
# without the repository argument
mkdir -p .vid/next; printf 'a line A made after its last save\n' > .vid/next/a-made; bsave 1
sh "$GS" state-restore > "$T/out" 2>&1 || fail "A's restore failed"
grep -qx 'B answer 1' .vid/decide/b-answers 2>/dev/null || fail "the restore did not put B's records in"
[ -d .vid/replaced ] || fail "A's line is gone and no copy of A's records was kept (.vid/replaced/ does not exist)"
K=$(sed -n "s|^ViD github: this folder's records before the restore are kept in \(\.vid/replaced/[^ ]*\) (records not saved from here are there)$|\1|p" "$T/out")
[ -n "$K" ] && [ -d "$K" ] || fail "the restore did not say where it kept A's records"
grep -qx 'a line A made after its last save' "$K/next/a-made" 2>/dev/null || fail "the kept copy does not hold A's line"
[ ! -e .vid/next/a-made ] || fail "A's line is still in .vid/next/ (the restore did not replace the records)"
[ "$(cat .vid/state-at)" = "$(head_)" ] || fail 'state-at does not name the restored commit'
# with the repository argument, into the existing project
mkdir -p .vid/next; printf 'a second line\n' > .vid/next/a-made2; bsave 2
sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail "A's restore with the repository argument failed"
K2=$(sed -n "s|^ViD github: this folder's records before the restore are kept in \(\.vid/replaced/[^ ]*\) (records not saved from here are there)$|\1|p" "$T/out")
[ -n "$K2" ] && [ "$K2" != "$K" ] && grep -qx 'a second line' "$K2/next/a-made2" 2>/dev/null || fail 'a restore with the repository argument did not keep and name the records it replaced'
# six restores keep five copies
for i in 3 4 5 6; do bsave "$i"; sh "$GS" state-restore > "$T/out" 2>&1 || fail "restore $i failed"; done
[ "$(kept)" = 5 ] || fail "six restores keep $(kept) copies, not five"
[ ! -d "$K" ] && [ -d "$K2" ] || fail 'the oldest copy was not the one removed'
# a restore whose results fetch fails: state-at still names the restored commit, and the next save passes
bsave 7; mv "$T/code.git" "$T/code.off"; RC=0; sh "$GS" state-restore > "$T/out" 2>&1 || RC=$?; mv "$T/code.off" "$T/code.git"
[ "$RC" != 0 ] || fail 'the restore did not fail at its results fetch'
[ "$(cat .vid/state-at)" = "$(head_)" ] || fail "after a failed results fetch, state-at ($(cat .vid/state-at)) does not name the restored commit ($(head_))"
mkdir -p .vid/next; printf 'after the failed fetch\n' > .vid/next/a-after; sh "$GS" state-save > "$T/out" 2>&1 || fail "A's save after a restore that failed at its fetch was refused"
# a restore while a landing is marked is refused, nothing replaced
bsave 8; mkdir -p .vid/landing .vid/next; printf 'kept here\n' > .vid/next/a-landing; N0=$(kept); S0=$(cat .vid/state-at)
RC=0; sh "$GS" state-restore > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && grep -q 'refused — a landing stopped before it ended (.vid/landing): run sh checks/land.sh recover first' "$T/out" || fail 'a restore ran while .vid/landing/ exists'
[ -f .vid/next/a-landing ] && [ "$(kept)" = "$N0" ] && [ "$(cat .vid/state-at)" = "$S0" ] || fail 'the refused restore replaced something'
exit 0
