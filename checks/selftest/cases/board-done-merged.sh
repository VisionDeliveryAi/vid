#!/bin/sh
# Purpose: selftest case — the board's done list says when a ticket was accepted, not only that it was published (PD-10), checks/next-page.sh
# on the ticket writer's toy, in GitHub auto and GitHub manual: a ticket published and accepted has both lines, the older first; one published alone has
# one. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "board-done-merged: $*" >&2; grep '^done:' "$T/b" >&2 || :; exit 1; }
tw_toy "$T/toy"; mkdir -p .vid/decide
mode() { printf 'setup-answered key=github-mode value="%s" words="the toy, %s" at=2026-12-01T09:00:00Z\n' "$1" "$1" >> .vid/plan/setup; }
mode auto; tw_skel || fail 'the skeleton round failed'; git rev-parse HEAD > .vid/tw/applied
printf 'published 81 kind=step step=S02 rows=ROW-001 at=2026-12-02T09:00:00Z\npublished 82 kind=step step=S03 rows=ROW-006 at=2026-12-02T10:00:00Z\n' >> .vid/tw/log
printf '91\t81\t%040d\t%040d\n' 7 7 >> .vid/decide/merges; echo '91 81 000000000000 at=2026-12-02T11:00:00Z' >> .vid/decide/accepted-at
for m in auto manual; do mode "$m"; sh "$CHECKS/next-page.sh" board > "$T/b" 2> "$T/e" || { cat "$T/e" >&2; fail "no board ($m)"; }
  grep -q '^done: 2026-12-02T09:00:00Z | ticket #81 published for S02$' "$T/b" || fail "no published line: nothing is proved ($m)"
  grep -q '^done: 2026-12-02T11:00:00Z | ticket #81 accepted for S02$' "$T/b" || fail "an accepted ticket reads as published only ($m)"
  [ "$(grep -c '^done: .*ticket #82 ' "$T/b")" = 1 ] || fail "a ticket published alone has another line ($m)"
  grep '^done:' "$T/b" | cut -d' ' -f2 > "$T/d"; sort -c "$T/d" 2>/dev/null || fail "the done list is not oldest first ($m)"; done
exit 0
