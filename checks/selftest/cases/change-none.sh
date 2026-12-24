#!/bin/sh
# Purpose: selftest case — the planner's read where no home of the spec is in use (SPEC-ON-GITHUB part 2, R12), in both GitHub modes, with none named and with one named and not made: no word, no call, no
# file and exit 0; a save makes the calls and holds the records it did. In a spec folder it is not the planner's and says so. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-none: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
for m in auto manual; do hm_project "$T/$m" $m; for k in none named; do [ $k = none ] || echo "spec-home: $HOM" >> .vid/tw/settings
    find .vid -type f | sort | xargs cksum > "$T/s0"; hm_zero; CH read; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/err" ] && [ ! -s "$T/gh/log" ] || fail "$m, $k: a word or a call (exit $RC)"; find .vid -type f | sort | xargs cksum | cmp -s - "$T/s0" || fail "$m, $k: a file changed"; done
  CH check 1; [ "$RC" = 1 ] && grep -q 'with a home of the spec in use' "$T/err" || fail "$m: check"; CH land 1 --words yes; [ "$RC" = 1 ] || fail "$m: land"; rm -rf "${T:?}/gh"; cd "$T"; done
