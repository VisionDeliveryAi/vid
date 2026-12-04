#!/bin/sh
# Purpose: selftest case — a failed read of the saved records' head is an error (BL-B2 R4, REC-3), checks/github.sh state-restore on
# the writer's toy and the fake gh. A readable state repository with no records branch: `no records saved yet`, exit 0. The state
# repository unreadable (its remote moved away, VID_NET_WAIT=0): exit 1, `refused — the saved records' head could not be read from
# owner/code-spec: nothing restored` last, the read's error lines above it, indented, git's `fatal:` line among them: every
# error line of a direct `git ls-remote` of the moved-away repository, each once in its order (gn's retry writes them twice); and .vid/
# (state-at among it) unchanged. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_SAVE_AT VID_LOCK_COLD 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "state-restore-unread: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/a"; GS=$CHECKS/github.sh; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
SR=$T/gh/repos/owner%code-spec/remote.git; [ -d "$SR" ] || fail "no state repository at $SR"
# readable, no records branch
RC=0; sh "$GS" state-restore > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -qx 'ViD github: no records saved yet' "$T/out" || fail "a readable repository with no records: exit $RC, not 0 with no records saved yet"
# unreadable: refused, nothing written
echo 'a saved head' > .vid/state-at; find .vid -type f -exec cksum {} + | sort > "$T/before"; cksum .vid/state-at > "$T/sa0"
U=$(cat "${SR%/remote.git}/remote"); mv "$SR" "$SR.off"; RC=0; VID_NET_WAIT=0 sh "$GS" state-restore > "$T/out" 2>&1 || RC=$?
git ls-remote "$U" refs/heads/vid-state/records > /dev/null 2> "$T/lse" || :; mv "$SR.off" "$SR"
[ "$RC" = 1 ] || fail "an unreadable state repository exited $RC, not 1"
tail -n 1 "$T/out" | grep -qx "ViD github: refused — the saved records' head could not be read from owner/code-spec: nothing restored" || fail 'the refusal line is not last'
! grep -q 'no records saved yet' "$T/out" || fail 'an unreadable state repository said no records saved yet'
sed '$d' "$T/out" | grep -q '^    fatal: ' || fail "git's fatal: line is not shown indented above the refusal"
! sed '$d' "$T/out" | grep -qv '^    ' || fail 'a line above the refusal is not indented'
sed '$d' "$T/out" | sed 's/^    //' > "$T/shown"; awk '!s[$0]++' "$T/lse" | cmp -s - "$T/shown" || fail "the lines above the refusal are not git ls-remote's error lines, each once in order: $(paste -sd '|' - < "$T/lse")"
find .vid -type f -exec cksum {} + | sort > "$T/after"; cmp -s "$T/before" "$T/after" || fail '.vid/ changed'
cksum .vid/state-at | cmp -s - "$T/sa0" || fail '.vid/state-at changed'
exit 0
