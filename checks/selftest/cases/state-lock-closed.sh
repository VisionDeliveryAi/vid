#!/bin/sh
# Purpose: selftest case — a conversation closed without a stop does not keep the next one out (RUN-CLOSED). On the GitHub manual toy
# (fixtures/manual.sh), a stand-in conversation (a process named claude) starts a call and keeps the lock: (1) while it lives, a new
# conversation's start is refused, naming its process, and the owner's word does not open it; (2) ended while a command of its still runs,
# the same; (3) both ended, the new start takes the warm lock at once, and the old session can neither renew nor free it; (4) with nothing
# known of the processes, or known of another start of a computer of this name, the start is refused, naming the word, and lock-free --closed opens it, the words kept in the log; (5) the same lock
# seen from another folder, or held from another computer, is refused as before and no word opens it. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); CP=''; KP=''
trap 'set +e; for _p in $CP $KP; do kill "$_p" 2>/dev/null; done; cd /; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "state-lock-closed: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh
mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; gh repo create owner/vid-state --private > /dev/null
mkdir "$T/cb"; ln -s /bin/sh "$T/cb/claude"
# conv <session> [<keep>]: the stand-in conversation: its command starts a call there, then ends, or with keep stays; it lives until killed
cat > "$T/conv.sh" <<'E'
if [ -n "$3" ]; then sh -c 'CLAUDE_CODE_SESSION_ID=$1 sh "$2/connect.sh" start > "$3/c.out" 2>&1; echo $? > "$3/c.rc"; echo $$ > "$3/c.kid"; while :; do sleep 1; done' k "$1" "$CHECKS" "$2" &
else sh -c 'CLAUDE_CODE_SESSION_ID=$1 sh "$2/connect.sh" start > "$3/c.out" 2>&1; echo $? > "$3/c.rc"; exit 0' k "$1" "$CHECKS" "$2"; fi
while :; do sleep 1; done
E
conv() { rm -f "$T/c.rc" "$T/c.kid"; "$T/cb/claude" "$T/conv.sh" "$1" "$T" "${2:-}" & CP=$!; _n=0
  until [ -s "$T/c.rc" ] && { [ -z "${2:-}" ] || [ -s "$T/c.kid" ]; }; do _n=$((_n + 1)); [ "$_n" -lt 1200 ] || fail 'the stand-in conversation did not start'; sleep 0.2; done
  KP=$(cat "$T/c.kid" 2>/dev/null || true); [ "$(cat "$T/c.rc")" = 0 ] || { cp "$T/c.out" "$T/out"; fail 'the stand-in conversation could not start a call'; }; }
endp() { kill "$1" 2>/dev/null || :; wait "$1" 2>/dev/null || :; _n=0; while kill -0 "$1" 2>/dev/null; do _n=$((_n + 1)); [ "$_n" -lt 150 ] || fail "process $1 did not end"; sleep 0.2; done; }
as() { RC=0; _s=$1; shift; CLAUDE_CODE_SESSION_ID=$_s sh "$@" > "$T/out" 2>&1 || RC=$?; }
held() { git ls-remote "$(mn_state)" refs/heads/vid-state/lock | cut -f1; }

conv old; L0=$(held); [ -n "$L0" ] || fail 'no lock was taken'
as new "$CHECKS/connect.sh" start; [ "$RC" != 0 ] && grep -q "still runs on this computer (process $CP)" "$T/out" || fail '1: the new start was not refused naming the process'
as new "$GS" lock-free --closed 'I closed it'; [ "$RC" != 0 ] && grep -q 'it is not closed' "$T/out" || fail '1: the word opened the lock of a conversation that runs'
[ "$(held)" = "$L0" ] || fail '1: the lock moved'
as old "$CHECKS/connect.sh" end; [ "$RC" = 0 ] || fail 'the old end failed'; endp "$CP"

conv old keep; endp "$CP"; CP=''; L0=$(held)
as new "$CHECKS/connect.sh" start; [ "$RC" != 0 ] && grep -q "still runs on this computer (process $KP)" "$T/out" || fail '2: the new start was not refused while a command of the old one runs'
as new "$GS" lock-free --closed 'I closed it'; [ "$RC" != 0 ] && [ "$(held)" = "$L0" ] || fail '2: the word opened it'
endp "$KP"; KP=''

cp -R "$T/p" "$T/q"
as new "$CHECKS/connect.sh" start; [ "$RC" = 0 ] && grep -q '^connect lock: .*the lock is new' "$T/out" || fail '3: the new conversation did not start at once'
L1=$(held); as old "$GS" lock-renew; [ "$RC" = 3 ] || fail "3: the old session renewed the lock (exit $RC)"
as old "$GS" lock-free; [ "$RC" != 0 ] && [ "$(held)" = "$L1" ] || fail '3: the old session freed it'

printf '%s\t%s\t999998\tx\t999999\tx\n' "$L1" "$(hostname)/another-start" > .vid/round/lock-proc
as third "$GS" lock-take; [ "$RC" != 0 ] && [ "$(held)" = "$L1" ] && grep -q 'is not known' "$T/out" || fail '4: processes of another computer of this name, or from before a restart, were taken for ended'
rm -f .vid/round/lock-proc
as third "$CHECKS/connect.sh" start; [ "$RC" != 0 ] && grep -q "the owner's word that they closed it" "$T/out" && grep -q 'it may be taken in' "$T/out" || fail '4: with nothing known, the start was not refused naming the word'
as third "$GS" lock-free --closed ' '; [ "$RC" = 2 ] && [ "$(held)" = "$L1" ] || fail '4: no words opened it'
( cd "$T/q"; rc=0; sh "$GS" lock-free --closed 'I closed it' > "$T/out" 2>&1 || rc=$?; [ "$rc" != 0 ] && grep -q 'does not open it' "$T/out" ) && [ "$(held)" = "$L1" ] || fail '5: a word given in another folder opened it'
mkdir "$T/hb"; printf '#!/bin/sh\necho another-computer\n' > "$T/hb/hostname"; chmod +x "$T/hb/hostname"; P0=$PATH
PATH=$T/hb:$PATH; as third "$GS" lock-take; [ "$RC" != 0 ] && grep -q 'it may be taken in' "$T/out" && ! grep -q "owner's word" "$T/out" || fail '5: a lock from another computer was not refused as before'
as third "$GS" lock-free --closed 'I closed it'; PATH=$P0; [ "$RC" != 0 ] && [ "$(held)" = "$L1" ] || fail '5: a word opened a lock held from another computer'
as third "$GS" lock-free --closed 'I "closed" it'; [ "$RC" = 0 ] && [ -z "$(held)" ] || fail '4: the word did not open it'
grep -q "^lock-closed session=new words=\"I 'closed' it\" at=" .vid/tw/log || fail '4: the words are not kept'
as third "$CHECKS/connect.sh" start; [ "$RC" = 0 ] || fail '4: the start after the word failed'
as third "$CHECKS/connect.sh" end; [ "$RC" = 0 ] || fail 'the last end failed'
echo 'state-lock-closed: ok'
