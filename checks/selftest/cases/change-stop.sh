#!/bin/sh
# Purpose: selftest case — a landing of a change cut off (SPEC-ON-GITHUB part 2, R14): killed after each of its seven steps, then read again. After the yes, the second read, the check, the
# plan's place, the draft placed, and in the middle of the landing itself: nothing is in, HEAD, the tree and the drafts are as before, and the read names the yes
# again. Killed once it is in, before anything is recorded and before its writer is told: the read tells the writer, once. In the end each change is in once,
# with one S-8, and none was told it was not taken. Env: CHECKS.
# selftest-reads: the files checks/change.sh — copied into its scratch folder with a stop between a landing's steps
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); T0=$T; trap 'rm -rf "$T0"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-stop: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'
mkdir "$T/ck"; cp -R "$CHECKS/." "$T/ck/"; CK0=$CHECKS
awk '/^cmd_land\(\)/ { L = 1 } L && /^  # [2-7]\. / { k = substr($0, 5, 1) - 1; print "  [ \"${CH_STOP:-}\" != " k " ] || kill -9 $$" } /^  R=0; \{ \[ -z "\$PF" \]/ { print "  [ \"${CH_STOP:-}\" != placed ] || kill -9 $$" } /^told\(\) / { sub(/; sayin /, "; [ \"${CH_STOP:-}\" != told ] || kill -9 $$; sayin ") } { print }' "$CK0/change.sh" > "$T/ck/change.sh"
awk '/^  LR=\$\(tail -n 1 "\$T\/shas2"\)/ { print "  [ \"${CH_STOP:-}\" != landing ] || kill -9 $PPID $$" } { print }' "$CK0/land.sh" > "$T/ck/land.sh"; [ "$(grep -c CH_STOP "$T/ck/change.sh")" = 8 ] && [ "$(grep -c CH_STOP "$T/ck/land.sh")" = 1 ] || fail 'the stops are not between the steps'; CHECKS=$T/ck; export CHECKS
ch_landing manual; H=$(dirname "$HOMR"); H0=$(git rev-parse HEAD); ch_open "$T/w" ben; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"; CH hand-in $DN; [ "$RC" = 0 ] || fail 'not handed in'; ch_p; CH read; CH check 1; [ "$(cat "$T/out")" = 'asked 1' ] || fail 'not asked'
dr() { ls -A .vid/decide/drafts 2>/dev/null | paste -sd ' ' -; }; D0=$(dr); stop() { CH_STOP=$1; export CH_STOP; CH land "$2" --words 'yes, take it'; unset CH_STOP; [ "$RC" = 137 ] || fail "$1: not stopped (exit $RC)"; }
for k in 1 2 3 4 placed landing 5; do stop $k 1; CH read; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'change-yes 1' ] || fail "stopped at $k: the yes is not named again"; [ "$(git rev-parse HEAD)" = "$H0" ] && [ -z "$(git status --porcelain)" ] && [ "$(dr)" = "$D0" ] && [ ! -e .vid/landing ] && [ -z "$(ch_last 1)" ] || fail "stopped at $k: something is left: $(git status --porcelain) [$(dr)]"; [ $k != landing ] || break; done
stop 6 1; C=$(git rev-parse HEAD); [ "$C" != "$H0" ] || fail 'not in at the sixth'; CH read; [ "$(cat "$T/out")" = "change-in 1 $(printf %.12s "$C")" ] || fail 'in, and its writer is not told'; CH read; [ ! -s "$T/out" ] || fail 'told again'
ch_open "$T/v" ben; ch_row 'opens the unsubscribe' 'shows the unsubscribe'; ch_draft "$W"; CH hand-in $DN; [ "$RC" = 0 ] || fail 'the second is not handed in'; ch_p; CH read; CH check 2; [ "$(cat "$T/out")" = 'asked 2' ] || fail 'the second is not asked'; stop told 2; CH read; grep -q '^change-in 2 ' "$T/out" || fail 'recorded, and its writer is not told'; CH land 2 --words again; [ "$RC" = 0 ] || fail 'the same call again'
for n in 1 2; do [ "$(git log --grep="^Change: #$n " --format=%s | grep -c 'the law')" = 1 ] && [ "$(cat "$H/prs/$n/comments/"* | grep -c '^vid: in at ')" = 1 ] && ! grep -q '^vid: \(back\|no\)' "$H/prs/$n/comments/"* && [ "$(cat "$H/prs/$n/state")" = CLOSED ] || fail "#$n is in twice, or was told a wrong end"; done
