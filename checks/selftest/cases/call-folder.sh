#!/bin/sh
# Purpose: selftest case — the call's folder (call-cost design §4.4, C5, C6, K7, K8, K19, K21; part 4). On GitHub manual's toy after a
# switch, on the fake gh, its GitHub calls counted by the counting shims (fixtures/call-cost.sh: cc_run's G, each gh call and each git
# ls-remote, fetch, push or clone with the fake's repositories): connect.sh start signs in once (one gh auth status), reads the state
# repository's address once, its heads once (one git ls-remote, no fetch) and takes the lock with one push, and leaves the call's folder,
# <git dir>/vid-call; inside the call each github.sh reads no sign-in and no address again (a call of three more processes still makes
# one gh auth status and one view of the state repository); a save with records changed is 2 GitHub calls (the heads' read and the
# push), one with nothing changed 1, one whose saved head is not kept locally (vid-records.git) 3 (a fetch more), each saving; a
# renewal and a free of the lock this folder pushed are 1 call each (the push), and a renewal whose lease is refused (.vid/lock-at
# naming another commit) reads the lock and renews it still; GitHub manual's read (next.sh read, through round.sh) checks no sign-in
# and its calls are the call's; a sign-in lost mid-call (the fake's signed-out) refuses the next call with
# gh's words and auth()'s line, the folder's sign-in dropped, and once signed in again the next call checks the sign-in anew; access
# with the sign-in lost is not ok and says gh's words; a save that reaches GitHub through git alone, its git call failing with the
# sign-in lost, is refused as a sign-in, with gh's words; the
# end's last line is `call: took <m> min <s> s; <g> GitHub calls`, g the calls the call's processes made (the shims' G summed, from the
# start to the lock's free), and the end leaves no call's folder; a second start of another session refused at the lock leaves the
# running call's folder as it was; the saved records' head is no ref of the project. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_CALL_DIR 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
. "$CHECKS/selftest/fixtures/call-cost.sh"
fail() { echo "call-folder: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
HOME=$T/home; export HOME; mkdir -p "$HOME"   # cases-own-home: the call runs with the case's own HOME
GD=$(git rev-parse --absolute-git-dir); CF=$GD/vid-call
CLAUDE_CODE_SESSION_ID=call-folder-case; export CLAUDE_CODE_SESSION_ID
cc_shims "$T/shims"; SUM=0; SR=$(mn_state); lk() { git ls-remote "$SR" refs/heads/vid-state/lock | cut -f1; }   # the state repository read by the case itself before the counting
# run <label> <command…>: cc_run, its output kept in $T/out, its G added to SUM (the calls of the running call)
run() { cc_run "$@" > "$T/line"; cat "$T/cc.out" "$T/cc.err" > "$T/out"; G=$(cc_get G "$(cat "$T/line")"); SUM=$((SUM + G)); }
gl() { grep -c "^g	git $1" "$T/cc.log" || true; }
GS=checks/github.sh
# a call's start: one sign-in, one address, one read of the heads, the lock taken by one push
: > "$FAKEGH/log"; run start sh "$CHECKS/connect.sh" start; [ "$CC_RC" = 0 ] || fail "connect.sh start exited $CC_RC"
[ "$(grep -c '^gh auth status' "$FAKEGH/log")" = 1 ] || fail "the start checked the sign-in $(grep -c '^gh auth status' "$FAKEGH/log") times, not once"
[ "$(grep -c '^gh repo view owner/vid-state' "$FAKEGH/log")" = 1 ] || fail "the start read the state repository $(grep -c '^gh repo view owner/vid-state' "$FAKEGH/log") times, not once"
[ "$(gl ls-remote)" = 1 ] && [ "$(gl fetch)" = 0 ] && [ "$(gl push)" = 1 ] || fail "the start's git calls: $(gl ls-remote) ls-remote, $(gl fetch) fetch, $(gl push) push (1, 0 and 1 wanted)"
[ -s "$CF/session" ] && [ "$(cat "$CF/session")" = call-folder-case ] && [ -s "$CF/auth" ] || fail "the start left no call's folder of this session holding the sign-in"
[ -f "$GD/vid-records.git/HEAD" ] && [ -z "$(git for-each-ref | grep records || :)" ] || fail 'the saved records head is not kept apart from the project'
# inside the call: no sign-in, no address read again
run access sh "$GS" access; grep -qx 'access: ok' "$T/out" || fail 'access is not ok inside the call'
[ "$(grep -c '^gh auth status' "$FAKEGH/log")" = 1 ] || fail 'a process inside the call checked the sign-in again'
# a save with records changed: 2 calls; with nothing changed: 1; its saved head not kept locally: 3
echo "a finding of the case's" >> .vid/VID-FINDINGS.md
run save sh "$GS" state-save; grep -q '^ViD github: the records saved to owner/vid-state$' "$T/out" || fail 'the save did not save'; [ "$G" = 2 ] || fail "a save made $G GitHub calls, not 2"
run same sh "$GS" state-save; grep -q '^ViD github: the records are as saved$' "$T/out" || fail 'a save of the same records did not say so'; [ "$G" = 1 ] || fail "a save of the same records made $G GitHub calls, not 1"
rm -rf "$GD/vid-records.git"; echo "another finding" >> .vid/VID-FINDINGS.md
run fetch sh "$GS" state-save; grep -q '^ViD github: the records saved to owner/vid-state$' "$T/out" || fail 'the save with no kept head did not save'; [ "$G" = 3 ] || fail "a save with no kept head made $G GitHub calls, not 3"
[ "$(git -C "$SR" rev-parse refs/heads/vid-state/records)" = "$(cat .vid/state-at)" ] || fail 'the saved head is not state-at'
[ "$(grep -c '^gh repo view owner/vid-state' "$FAKEGH/log")" = 1 ] || { grep -n '^gh ' "$FAKEGH/log" > "$T/out"; fail 'a process inside the call read the state repository again (the calls above)'; }
# a renewal: one push; a renewal whose lease is refused still renews (lock-at, which it rewrites, names the lock)
run renew sh "$GS" lock-renew; grep -q '^ViD github: the lock renewed$' "$T/out" || fail 'the lock was not renewed'; [ "$G" = 1 ] || fail "a renewal made $G GitHub calls, not 1"
printf '%s call-folder-case\n' "$AP" > .vid/lock-at
run renew2 sh "$GS" lock-renew; grep -q '^ViD github: the lock renewed$' "$T/out" || fail 'a renewal whose lease was refused did not renew'
[ "$(cut -d' ' -f1 .vid/lock-at)" != "$AP" ] && [ "$(cut -d' ' -f1 .vid/lock-at)" = "$(lk)" ] || fail 'the renewal after the refused lease left the lock or lock-at behind'
# GitHub manual's read (round.sh, its processes marked VID_CALLER=round) is the call's: no sign-in again, its calls counted below
run read sh "$CHECKS/next.sh" read; [ "$CC_RC" = 0 ] || fail "next.sh read exited $CC_RC"; [ "$G" -gt 0 ] || fail 'the read made no GitHub call'
[ "$(grep -c '^gh auth status' "$FAKEGH/log")" = 1 ] || fail "the call's read checked the sign-in again"
# another session's start, refused at the lock, leaves the running call's folder as it is
cp -R "$CF" "$T/cf0"; RC=0; CLAUDE_CODE_SESSION_ID=another-session sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q '^connect lock: not taken' "$T/out" || fail "a start under the call's lock was not refused at the lock ($RC)"
diff -r "$T/cf0" "$CF" > "$T/out" 2>&1 || fail "a start refused at the lock changed the running call's folder (above)"
# the end: the last line counts the calls the call made
SUM=$((SUM + 0)); run end sh "$CHECKS/connect.sh" end; [ "$CC_RC" = 0 ] || fail "connect.sh end exited $CC_RC"
L=$(tail -n 1 "$T/cc.out"); printf '%s\n' "$L" | grep -Eq '^call: took [0-9]+ min [0-9]+ s; [0-9]+ GitHub calls$' || fail "the end's last line is not the call's: $L"
case $L in *"; $SUM GitHub calls") ;; *) fail "the line counts other than the $SUM calls the call made: $L" ;; esac
[ ! -d "$CF" ] && [ -z "$(ls -d "$GD"/vid-call.* 2>/dev/null || :)" ] || fail 'the end left a call folder'
[ -z "$(lk)" ] || fail 'the end did not free the lock'
# a free: one push
run start2 sh "$CHECKS/connect.sh" start; [ "$CC_RC" = 0 ] || fail "the second start exited $CC_RC"
run free sh "$GS" lock-free; grep -q '^ViD github: the lock freed$' "$T/out" || fail 'the lock was not freed'; [ "$G" = 1 ] || fail "a free made $G GitHub calls, not 1"
run take sh "$GS" lock-take; grep -q "^ViD github: the lock is call-folder-case's$" "$T/out" || fail 'the lock was not taken again'
# a sign-in lost mid-call: the next call refused with gh's words and auth()'s line; signed in again, checked anew
touch "$FAKEGH/signed-out"; : > "$FAKEGH/log"; RC=0; sh "$GS" tw-sync > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] || fail "a call with the sign-in lost exited $RC"
grep -q 'You are not logged into any GitHub hosts' "$T/out" || fail "the refusal does not give gh's words"
grep -q '^ViD github: refused — gh auth status fails — log in with gh auth login (ViD never handles a token)$' "$T/out" || fail "the refusal is not the sign-in's"
[ ! -f "$CF/auth" ] || fail "the call's folder kept the lost sign-in"
rm -f "$FAKEGH/signed-out"; : > "$FAKEGH/log"; sh "$GS" access > "$T/out" 2>&1; grep -qx 'access: ok' "$T/out" || fail 'access is not ok once signed in again'
[ "$(grep -c '^gh auth status' "$FAKEGH/log")" = 1 ] && [ -s "$CF/auth" ] || fail 'signed in again, the sign-in was not checked anew and kept'
# the sign-in lost while every view access makes but one is kept: access is not ok, gh's words said
touch "$FAKEGH/signed-out"; sh "$GS" access > "$T/out" 2>&1 || fail 'access exited non-zero with the sign-in lost'
! grep -qx 'access: ok' "$T/out" && grep -q '^access gh — not signed in: You are not logged into any GitHub hosts' "$T/out" || fail 'access with the sign-in lost did not say so'
rm -f "$FAKEGH/signed-out"; sh "$GS" access > "$T/out" 2>&1; grep -qx 'access: ok' "$T/out" || fail 'access is not ok once signed in again (2)'
# the sign-in lost where the process reaches GitHub through git alone (a save: the sign-in and address kept): refused as a sign-in
touch "$FAKEGH/signed-out"; mv "$SR" "$SR.away"; echo "a third finding" >> .vid/VID-FINDINGS.md; RC=0; sh "$GS" state-save > "$T/out" 2>&1 || RC=$?
mv "$SR.away" "$SR"; rm -f "$FAKEGH/signed-out"
[ "$RC" = 1 ] && grep -q 'You are not logged into any GitHub hosts' "$T/out" && grep -q '^ViD github: refused — gh auth status fails — log in with gh auth login (ViD never handles a token)$' "$T/out" || fail "a save whose git call failed with the sign-in lost was not refused as a sign-in ($RC)"
sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail 'the last end failed'
echo 'call-folder: ok'
