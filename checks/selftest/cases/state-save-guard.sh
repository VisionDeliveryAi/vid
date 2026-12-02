#!/bin/sh
# Purpose: selftest case — a save checks the head it knew and the lock (FP-P2 REC-1). On the self-test's fake GitHub, two folders of one
# project, A and B: (a) A saved last; B restores, records an answer and saves; A's save is refused by rule 1 (`the saved records' head … is
# not the one this folder last restored or saved`, `nothing is saved over its records`) and the saved head still holds B's answer; (b) A,
# at the saved head again, takes the lock, which goes cold (VID_LOCK_COLD=0 for the taker); B takes it; A's save is refused by rule 2,
# naming B, and the saved head is unchanged; (c) a first save with no saved head, and an ordinary save by the lock's holder at its own
# head, both pass; a failed read of the saved head and the lock (git ls-remote) refuses, nothing saved, while B holds the lock
# (FP-P2 REC-1, build review). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_SAVE_AT VID_LOCK_COLD 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "state-save-guard: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/a"; GS=$CHECKS/github.sh; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
SR=$T/gh/repos/owner%code-spec/remote.git; head_() { git -C "$SR" rev-parse -q --verify refs/heads/vid-state/records 2>/dev/null || true; }
A=$T/a; B=$T/b
sh "$GS" state-save > "$T/out" 2>&1 || fail "A's first save failed"; C1=$(head_); [ -n "$C1" ] || fail 'the first save pushed nothing'
# (a) B restores, answers, saves; A's save is refused by rule 1
mkdir "$B"; cd "$B"; sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail 'B could not restore'
mkdir -p .vid/decide; printf 'Q1 answered by the owner in B\n' > .vid/decide/b-answer; sh "$GS" state-save > "$T/out" 2>&1 || fail "B's save failed"
C2=$(head_); [ "$C2" != "$C1" ] || fail "B's save pushed nothing"
cd "$A"; mkdir -p .vid/decide; printf 'a note made in A\n' > .vid/decide/a-note
RC=0; sh "$GS" state-save > "$T/out" 2>&1 || RC=$?
git -C "$SR" show "$(head_):decide/b-answer" > /dev/null 2>&1 || fail "A's save went over B's: the saved head no longer holds B's answer (rule 1 did not refuse)"
[ "$RC" != 0 ] || fail 'A saved from a head that is not the one it last restored or saved'
grep -q "refused — the saved records' head ($C2) is not the one this folder last restored or saved ($C1)" "$T/out" && grep -q 'nothing is saved over its records' "$T/out" || fail "rule 1's refusal does not say so in its words"
[ "$(head_)" = "$C2" ] || fail 'the refused save changed the saved head'
# (b) A restores to the head, takes the lock; it goes cold and B takes it; A's save is refused by rule 2, naming B
sh "$GS" state-restore > "$T/out" 2>&1 || fail 'A could not restore'; [ "$(cat .vid/state-at)" = "$C2" ] || fail 'the restore did not set state-at to the saved head'
sh "$GS" lock-take sess-a > "$T/out" 2>&1 || fail 'A could not take the lock'
cd "$B"; VID_LOCK_COLD=0 sh "$GS" lock-take sess-b > "$T/out" 2>&1 || fail 'B could not take the cold lock'
cd "$A"; printf 'a second note made in A\n' > .vid/decide/a-note2; RC=0; sh "$GS" state-save > "$T/out" 2>&1 || RC=$?
[ "$RC" != 0 ] && [ "$(head_)" = "$C2" ] || fail "A saved while the lock was B's (rule 2 did not refuse)"
grep -q "refused — the lock is sess-b's, not this session's: nothing saved over the records it may save" "$T/out" || fail "rule 2's refusal does not name B's session in its words"
RC=0; CLAUDE_CODE_SESSION_ID=sess-a sh "$GS" state-save > "$T/out" 2>&1 || RC=$?; [ "$RC" != 0 ] && [ "$(head_)" = "$C2" ] || fail "A's session saved while the lock was B's"
# (b2) a failed read of the saved head and the lock (git ls-remote, both tries) refuses, nothing saved, while B holds the lock
RG=$(command -v git); mkdir -p "$T/shim"; printf '#!/bin/sh\nif [ "$1" = ls-remote ] && [ -f "%s/shim/fail-ls" ]; then echo "fake git: ls-remote failed" >&2; exit 128; fi\nexec "%s" "$@"\n' "$T" "$RG" > "$T/shim/git"; chmod +x "$T/shim/git"
: > "$T/shim/fail-ls"; RC=0; PATH="$T/shim:$PATH" VID_NET_WAIT=0 sh "$GS" state-save > "$T/out" 2>&1 || RC=$?; rm -f "$T/shim/fail-ls"
[ "$RC" != 0 ] && [ "$(head_)" = "$C2" ] || fail 'a save whose read of the saved head and the lock failed went on'
grep -q 'could not be read' "$T/out" && grep -q 'nothing saved' "$T/out" || fail "a failed read of the saved head and the lock is not refused as one, nothing saved: $(tail -n 1 "$T/out")"
# (c) B, the holder, saves at its own head; with no saved head at all, a first save passes
cd "$B"; printf 'Q2 answered by the owner in B\n' > .vid/decide/b-answer2; sh "$GS" state-save > "$T/out" 2>&1 || fail "the lock's holder could not save at its own head"
C3=$(head_); [ "$C3" != "$C2" ] && git -C "$SR" show "$C3:decide/b-answer2" > /dev/null 2>&1 || fail "the holder's save did not reach the saved head"
CLAUDE_CODE_SESSION_ID=sess-b sh "$GS" state-save > "$T/out" 2>&1 || fail "the holder's save, its session named, was refused"
sh "$GS" lock-free > "$T/out" 2>&1 || fail 'B could not free the lock'
git -C "$SR" update-ref -d refs/heads/vid-state/records; cd "$A"; sh "$GS" state-save > "$T/out" 2>&1 || fail 'a first save, with no saved head, was refused'
[ -n "$(head_)" ] && [ "$(cat .vid/state-at)" = "$(head_)" ] || fail 'the first save did not push or did not set state-at'
exit 0
