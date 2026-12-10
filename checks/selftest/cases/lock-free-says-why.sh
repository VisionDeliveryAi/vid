#!/bin/sh
# Purpose: selftest case — a call that cannot free the lock it took says why, in lock-free's own words. On TW's toy (fixtures/tw-toy.sh),
# the skeleton's round done, S02 admitted, the records saved, no session of its own: tw-hand write step S02 takes the run's lock, and a
# gh that, at the ticket's issue create, hands the lock to another session (its take with VID_LOCK_COLD=0, this folder's lock-session
# kept as it was) leaves the call unable to free it: the call ends refused, and its line that the lock could not be freed ends with
# lock-free's reason, that the lock is the other session's, not this session's. Then, the lock freed by that session and S03 admitted,
# tw-hand write step S03 posts and saves, and a gh that hands the lock away once the records are saved (at its first repo view after
# .vid/state-at moved) leaves the call refused with `posted and saved, but the lock this call took could not be freed: ` and the same
# reason. Env: CHECKS.
# selftest-reads: its fixture alone — the toy, the fake gh and the lock it moves
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_LOCK_COLD 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "lock-free-says-why: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
tw_skel || fail 'the skeleton round failed'; tw_start S02 && tw_start S03 || fail 'S02 or S03 was refused'
sh "$GS" state-save > "$T/out" 2>&1 || fail 'the save failed'
# a gh that, once, gives the lock to the session `other`: at an issue create, or (WHEN=saved) at a repo view once the records are saved
mkdir -p "$T/shim"; cat > "$T/shim/gh" <<SHIM
#!/bin/sh
if [ "\${WHEN:-}" = saved ]; then [ "\$1 \$2" = "repo view" ] && ! cmp -s .vid/state-at "$T/sa0"; else [ "\$1 \$2" = "issue create" ]; fi && [ ! -f "$T/shim/moved" ] && { : > "$T/shim/moved"; cp .vid/lock-session "$T/shim/ls"
  VID_LOCK_COLD=0 CLAUDE_CODE_SESSION_ID=other PATH="$T/bin:\$PATH" sh "$GS" lock-take other > "$T/shim/take" 2>&1 || :; cp "$T/shim/ls" .vid/lock-session; }
exec "$T/bin/gh" "\$@"
SHIM
chmod +x "$T/shim/gh"
RC=0; PATH="$T/shim:$PATH" sh "$GS" tw-hand write step S02 > "$T/out" 2>&1 || RC=$?
[ -f "$T/shim/moved" ] && grep -q 'the lock is other' "$T/shim/take" || { cat "$T/shim/take" >> "$T/out" 2>/dev/null; fail 'the lock was not handed to another session during the call'; }
[ "$RC" != 0 ] || fail 'the call ended 0 with the lock lost'
grep -q "could not be freed: .*not this session's" "$T/out" || fail "the call does not say why the lock could not be freed: $(grep 'could not be freed' "$T/out")"
# the lock lost after the post and the save
CLAUDE_CODE_SESSION_ID=other sh "$GS" lock-free > "$T/out" 2>&1 || fail 'the other session could not free the lock'
rm -f "$T/shim/moved" "$T/shim/take"; cp .vid/state-at "$T/sa0"
RC=0; WHEN=saved PATH="$T/shim:$PATH" sh "$GS" tw-hand write step S03 > "$T/out" 2>&1 || RC=$?
[ -f "$T/shim/moved" ] && grep -q 'the lock is other' "$T/shim/take" || { cat "$T/shim/take" >> "$T/out" 2>/dev/null; fail 'the lock was not handed to another session after the save'; }
[ "$RC" != 0 ] || fail 'the call ended 0 with the lock lost after the save'
grep -q "posted and saved, but the lock this call took could not be freed: .*not this session's" "$T/out" || fail "the call does not say why the lock could not be freed after the save: $(grep 'could not be freed' "$T/out")"
exit 0
