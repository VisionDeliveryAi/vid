#!/bin/sh
# Purpose: selftest case — the contract's number on a change (SPEC-ON-GITHUB part 2, section 4), each side knowing its own and the one before: a change one apart either way is checked, one two
# apart is sent back, the newer side named to wait for and the older to update; one with no number is sent back. A spec folder writes the smaller of the two. Env: CHECKS.
# selftest-reads: the files checks/lib.sh — copied into its scratch folder with another number of the contract
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-number: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'
mkdir "$T/ck"; cp -R "$CHECKS/." "$T/ck/"; num_() { sed "s/^SPECCONTRACT=[0-9]*/SPECCONTRACT=$1/" "$CHECKS0/lib.sh" > "$T/ck/lib.sh"; }; CHECKS0=$CHECKS; num_ 4; CHECKS=$T/ck; export CHECKS
ch_project auto; H=$(dirname "$HOMR"); git --git-dir="$HOMR" show vid/in-charge:in-charge | grep -q '^spec-contract: 4$' || fail 'the planner'"'"'s number'
one_() { num_ "$1"; ch_open "$T/w$1" ben; ch_row 'with no sign-in' "at once ($1), with no sign-in"; ch_draft "$W"; CH hand-in $DN; [ "$RC" = 0 ] && grep -q "^spec-contract: $2$" "$H/prs/$3/body" || fail "a spec folder of $1 does not write $2 (exit $RC)"; num_ 4; ch_p; }
one_ 3 3 1; one_ 5 4 2; one_ 4 4 3; CH read; CH check 1; [ "$(cat "$T/out")" = 'asked 1' ] || fail 'one of 3 is not read by 4'; CH check 2; [ "$(cat "$T/out")" = 'asked 2' ] || fail 'one written 4 is not read by 4'
nb() { rm -rf .vid/tw/changes; rm -f "$H/prs/3/comments/"*; sed "$1" "$H/prs/3/body" > "$T/b"; cp "$T/b" "$H/prs/3/body"; CH read; CH check 3; [ "$RC" = 0 ] && grep -q "$2" "$T/out" || fail "$1: not '$2' (exit $RC)"; }
nb 's/^spec-contract: .*/spec-contract: 5/' '^asked 3$'; nb 's/^spec-contract: .*/spec-contract: 6/' "^change-back 3 — .*the delivery's ViD is updated first"; nb 's/^spec-contract: .*/spec-contract: 2/' '^change-back 3 — .*update the plugin'; nb '/^spec-contract: /d' '^change-back 3 — .*no spec-contract'
