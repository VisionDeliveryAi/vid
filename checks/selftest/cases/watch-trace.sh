#!/bin/sh
# Purpose: selftest case — ENGINEERS-WATCH EW-2, from a card to a choice: on watch-cards' fixture (fixtures/watch-project.sh),
# `watch.sh trace D-004` gives the chain from the DECISIONS.md line through its commit and Role:, its pull request and its ticket to
# the later tickets and the unpublished step that build on it, each link with its source, and `missing` for the link the fixture
# leaves out (what it rests on); `trace D-001` finds the answer it rests on and says its commit and pull request are missing; `trace
# <commit>` starts at that commit; `reach` counts the rows, the stand-ins, the merged dependents, the steps to come and the modules
# depending exactly. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "watch-trace: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
WS=$CHECKS/watch.sh; [ -f "$WS" ] || fail 'there is no checks/watch.sh'
. "$CHECKS/selftest/fixtures/watch-project.sh"; HOME=$T/home; mkdir -p "$HOME"; export HOME
wp_build
ws() { RC=0; ( cd "$T/w" && FAKE_GH_LOGIN=$(sed -n 's/^login: //p' watch-note.txt) sh "$WS" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
ws refresh; [ "$RC" = 0 ] || fail "refresh exited $RC"
H4=$(printf '%s' "$WP_H4" | cut -c1-12); C1=$(printf '%s' "$WP_C1" | cut -c1-12)
ws trace D-004; [ "$RC" = 0 ] || fail "trace D-004 exited $RC"
has() { grep -q "$1" "$T/out" || fail "trace $2 lacks the link $1"; }
has '^decision: D-004 serve pages from one process — DECISIONS\.md' D-004
has "^commit: $H4 Role: BU — the commits of #4\$" D-004
has '^pull request: #4 merged.* — #4' D-004
has '^ticket: #3 S0\.1.* — ticket #3' D-004
has '^rests on: missing$' D-004
for x in '#6 S1\.0' '#10 S1\.1' '#12 S1\.2'; do has "^→ $x.* — " D-004; done
has '^→ S1\.3 (not published) — the board' D-004
! grep -q '^→ #3 \|^→ #4 ' "$T/out" || fail 'trace D-004 says its own ticket builds on it'
awk '!/^(decision|commit|pull request|ticket|rests on|↔|→)/ { exit 1 }' "$T/out" || fail 'trace D-004 printed a line that is no link'
awk '!/: missing$/ && !/ — [^ ]/ { exit 1 }' "$T/out" || fail 'a link of trace D-004 names no source'
ws trace D-001; has '^rests on: A-001 .* — ticket #10' D-001; has '^commit: missing$' D-001; has '^pull request: missing$' D-001
ws trace "$WP_C1"; [ "$RC" = 0 ] || fail "trace <commit> exited $RC"
[ "$(sed -n 1p "$T/out")" = "commit: $C1 Role: BU — the commits of #11" ] || fail "trace <commit> does not start at that commit: $(sed -n 1p "$T/out")"
grep -q '^pull request: #11 open' "$T/out" && grep -q '^ticket: #10 S1\.1' "$T/out" || fail 'trace <commit> does not go on to its pull request and ticket'
ws reach 'si ROW-1@#4'; [ "$(sed -n 1p "$T/out")" = 'rows 1 (on a stand-in 1) · merged on it 1 · steps to come 3 · modules depending 2' ] || fail "reach si ROW-1@#4 counts $(sed -n 1p "$T/out")"
ws reach S1.1; [ "$(sed -n 1p "$T/out")" = 'rows 2 (on a stand-in 0) · merged on it 0 · steps to come 2 · modules depending 1' ] || fail "reach S1.1 counts $(sed -n 1p "$T/out")"
ws reach D-003; [ "$(sed -n 1p "$T/out")" = 'rows 0 (on a stand-in 0) · merged on it 0 · steps to come 0 · modules depending 0' ] || fail "reach D-003 counts $(sed -n 1p "$T/out")"
ws trace D-999; [ "$RC" != 0 ] || fail 'trace of an unknown id did not refuse'
echo 'watch-trace: ok'
