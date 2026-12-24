#!/bin/sh
# Purpose: selftest case — news in the spec's home ends the planner's wait (SPEC-ON-GITHUB part 2, R15), checks/round.sh wait in GitHub auto on a project whose home is in
# use, and the fake gh. A change handed in from a spec folder while the wait stands ends it within a tick or two, `new`, with `change-due`; so does the yes given
# there, with `change-yes`. An idle tick asks the home one thing, once; a comment that is no answer costs one read of the changes and ends no wait. With no home named
# no call names one. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder and runs it there
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN VID_WAIT_TICK VID_WAIT_MAX 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); T0=$T; BG=''; trap '[ -z "$BG" ] || wait "$BG" 2>/dev/null || true; rm -rf "$T0"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-wake: $*" >&2; cat "$T/w.out" "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
ch_landing auto; H=$(dirname "$HOMR")
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/w.out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* (exit $RC)"; }
# dated: every item has a time, as GitHub's stays while nothing changes; bump <n>: that change's is another
dated() { for d in "$T"/gh/issues/* "$T"/gh/prs/* "$H"/issues/* "$H"/prs/*; do [ ! -f "$d/state" ] || [ -f "$d/updated" ] || echo 2026-12-01T10:00:00Z > "$d/updated"; done; }
bump() { _b=$((${_b:-10} + 1)); echo "2026-12-01T$_b:00:00Z" > "$H/prs/$1/updated"; }
wl() { dated; rm -f .vid/decide/queue/unsaid; t0=$(date +%s); VID_WAIT_TICK=2 VID_WAIT_MAX=${1:-180} rd wait; TK=$(($(date +%s) - t0)); }
early() { [ "$TK" -lt 90 ] && [ "$(tail -n 1 "$T/w.out")" = new ] && grep -q "$2" "$T/w.out" || fail "$1 did not end the wait ($TK s)"; }
ch_open "$T/w" toy; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft '/vid fix: seen: the old words ; right: at once ; stays: the rest'; ch_p; rd step; rd step
# nothing new: the home is asked once a tick, and the changes read once at the first and once at the wait's end
hm_zero; VID_WAIT_TICK=1 VID_WAIT_MAX=0 rd wait; [ "$(tail -n 1 "$T/w.out")" = timeout ] || fail 'an idle wait ended new'; hm_zero; VID_WAIT_TICK=1 VID_WAIT_MAX=0 rd wait
[ "$(grep -c "repos/$HOM/issues?" "$T/gh/log")" = 1 ] && [ "$(grep -c 'api graphql.*query=@' "$T/gh/log")" = 1 ] || fail "an idle tick's calls to the home: $(cat "$T/gh/log")"
# handed in while the wait stands
( sleep 6; cd "$T/w" && sh "$CHECKS/change.sh" hand-in "$DN" > "$T/hand" 2>&1 ) & BG=$!; wl; wait "$BG" || { cat "$T/hand" >&2; fail 'not handed in'; }; BG=''; early 'a change handed in' '^change-due 1$'
CH check 1; [ "$(cat "$T/out")" = 'asked 1' ] || fail 'not asked'; dated; rd step
# a comment that answers nothing: one read, no end
wl 6; hm_zero; ( sleep 3; ch_say 1 eva 'I like it'; bump 1 ) & BG=$!; wl 16; wait "$BG"; BG=''; [ "$TK" -ge 12 ] && [ "$(tail -n 1 "$T/w.out")" = timeout ] || fail "a comment ended the wait ($TK s)"
[ "$(grep -c 'api graphql.*query=@' "$T/gh/log")" = 2 ] || fail "one comment had the changes read other than once, and once at the end: $(grep -c 'api graphql' "$T/gh/log")"
# the yes, in the spec folder
_b=20; ( sleep 6; cd "$T/w" && sh "$CHECKS/change.sh" yes 1 'yes, take it' > "$T/hand" 2>&1 && bump 1 ) & BG=$!; wl; wait "$BG" || { cat "$T/hand" >&2; fail 'no yes'; }; BG=''; early 'the yes' '^change-yes 1$'
# no home named: no call to one
grep -v '^spec-home:' .vid/tw/settings > "$T/s"; cp "$T/s" .vid/tw/settings; hm_zero; wl 4; [ "$(hm_calls)" = 0 ] || fail 'a project with no home asked for one'
echo 'change-wake: ok'
