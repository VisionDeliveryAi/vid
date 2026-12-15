#!/bin/sh
# Purpose: selftest case — any write drops every part, and what is never kept (call-cost design §4.3, §4.5; part 6). On the form
# fixture's toy (fixtures/form.sh) in GitHub manual, S02 posted as #N2, then ROW-012 reworded and committed (a reset in #N2), on
# the fake gh, inside calls (connect.sh start and end): the call's lines kept (next.sh triggers); a move that writes a record
# (next-move.sh call implement-replan: the own proposal made and shown) drops every part (the call's log says `dropped`), and the
# lines made again equal a run with the parts off (VIDD_OFF, VIDM_OFF); writer.sh due --why under VID_WRITER_AT (as replan.sh's
# owned_ reads it), after due was kept at the applied commit, prints what it prints with the parts off, and so does it at a branch
# that moves within the call (due at the commit the branch names now); replan.sh apply (the
# amendment posted and recorded) drops them, and the lines after it equal the parts off; an answer in the call (queue.sh answer to
# ViD's own question, a write of the owner's queue alone) drops them, and the lines equal the parts off. What is never kept: a part
# whose helper fails (worked out at each run), the due of a ticket whose amendment cannot be worked out (its keep-not), every part
# while a file in the project cannot be read (nothing on standard error, the lines of the parts off), a copy of the scripts that
# differs (another code key), and every part of GitHub auto's round (no call's folder there until the round has one). Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_WRITER_AT VID_WRITER_CLOSED VIDD_OFF VIDM_OFF 2>/dev/null || true
T=$(mktemp -d); trap 'chmod 644 "$T"/toy/locked.txt 2>/dev/null || :; rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "next-parts-write: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
printf 'none\n' > "$T/none"
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
! git diff --quiet -- INVENTORY.md || fail 'ROW-012 could not be reworded'; g commit -qam 'ROW-012 reworded'
HOME=$T/home; export HOME; mkdir -p "$HOME"
CLAUDE_CODE_SESSION_ID=parts-write-case; export CLAUDE_CODE_SESSION_ID
P=$(git rev-parse --absolute-git-dir)/vid-call; A0=$(cat .vid/tw/applied)
start() { sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail "$1: connect.sh start failed"; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "$1: next.sh read failed"; }
end() { sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail "$1: connect.sh end failed"; }
trig() { sh "$CHECKS/next.sh" triggers > "$T/$2" 2> "$T/out" || fail "$1: next.sh triggers failed"; }
# off <what> <file>: the lines with the parts off into $T/<file>
off() { ( VIDD_OFF=1; VIDM_OFF=1; export VIDD_OFF VIDM_OFF; sh "$CHECKS/next.sh" triggers ) > "$T/$2" 2> "$T/out" || fail "$1: next.sh triggers with the parts off failed"; }
# mark: the log's length now; since <what>: the log's lines after the mark
mark() { M=$(( $(cat "$P/plog" 2>/dev/null | wc -l) + 1 )); }
since() { sed -n "$M,\$p" "$P/plog" 2>/dev/null; }
# dropped <what>: since the mark the parts were dropped, the lines worked out again and equal to the parts off
dropped() { trig "$1" a; since | grep -qx dropped && since | grep -q '^worked lines ' || { since > "$T/out"; fail "$1: the parts were not dropped and worked out again (the log since, above)"; }
  off "$1" b; cmp -s "$T/a" "$T/b" || { diff "$T/b" "$T/a" > "$T/out" || :; fail "$1: the lines differ from the parts off (above, < off)"; }; }
start 'the first call'; trig 'the first call' t0
grep -q '^worked lines ' "$P/plog" 2>/dev/null || { cat "$P/plog" > "$T/out" 2>/dev/null || :; fail 'nothing was kept (no lines worked out in the call log)'; }
# a move that writes a record: the own proposal made, once the call's listing asked for it
sh "$CHECKS/next-move.sh" call > "$T/out" 2>&1 && grep -q '^proposal due: ' "$T/out" || fail 'the call did not list the own proposal as due'
mark; RC=0; sh "$CHECKS/next-move.sh" call implement-replan 'Yes, apply the reset' --review "$T/none" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] && [ -f .vid/next/proposal/target ] || fail "implement-replan did not make the own proposal ($RC)"
dropped 'after the proposal was made'; end 'the first call'
# due under VID_WRITER_AT, after due was kept at the applied commit
start 'the writer call'; trig 'the writer call' t1; H=$(git rev-parse HEAD); [ "$H" != "$A0" ] || fail 'HEAD is the applied commit'
( VIDD_OFF=1; VIDM_OFF=1; export VIDD_OFF VIDM_OFF; VID_WRITER_AT=$H sh "$CHECKS/writer.sh" due --why ) > "$T/w0" 2> "$T/out" || fail 'writer.sh due --why at HEAD failed with the parts off'
sh "$CHECKS/writer.sh" due --why > /dev/null 2> "$T/out" || fail 'writer.sh due --why failed'; mark
VID_WRITER_AT=$H sh "$CHECKS/writer.sh" due --why > "$T/w1" 2> "$T/out" || fail 'writer.sh due --why at HEAD failed'
since | grep -q '^worked due --why' || { since > "$T/out"; fail 'due under VID_WRITER_AT reused the due kept at the applied commit (the log since, above)'; }
cmp -s "$T/w0" "$T/w1" || { diff "$T/w0" "$T/w1" > "$T/out" || :; fail 'due under VID_WRITER_AT differs from the parts off (above)'; }
# a branch named by VID_WRITER_AT that moves within the call: due at the commit it names now
g branch -f cand "$A0"; VID_WRITER_AT=cand sh "$CHECKS/writer.sh" due --why > /dev/null 2> "$T/out" || fail 'writer.sh due --why at a branch failed'
g branch -f cand "$H"; VID_WRITER_AT=cand sh "$CHECKS/writer.sh" due --why > "$T/w2" 2> "$T/out" || fail 'writer.sh due --why at the moved branch failed'
cmp -s "$T/w0" "$T/w2" || { diff "$T/w0" "$T/w2" > "$T/out" || :; fail 'due at a branch that moved reused what it owed at the commit the branch named before (above)'; }
grep -q "amend $N2\|^why $N2 " "$T/w0" || { cp "$T/w0" "$T/out"; fail "due at HEAD owes #$N2 nothing: the check proves nothing"; }
end 'the writer call'
# the apply: a write path; the lines after it equal the parts off
start 'the apply call'; trig 'the apply call' t2; mark
RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, apply the reset' --review "$T/none" > "$T/ap" 2>&1 || RC=$?
[ "$RC" = 0 ] && grep -q "^amended $N2 " .vid/tw/log || { cp "$T/ap" "$T/out"; fail "replan.sh apply did not amend #$N2 ($RC)"; }
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read after the apply failed'
dropped 'after the apply'; end 'the apply call'
# an answer inside the call: a write of the owner's queue alone
sh "$CHECKS/queue.sh" ask own 'Should the digest go out on Sundays too?' > "$T/out" 2>&1 || fail 'ViD could not ask its own question'
QI=$(cut -f1 .vid/decide/queue/own | tail -n 1); [ -n "$QI" ] || fail 'the own question has no id'
start 'the answer call'; trig 'the answer call' t3; mark
sh "$CHECKS/queue.sh" answer "own:$QI" 'Yes, Sundays too' > "$T/out" 2>&1 || fail 'the answer to the own question was refused'
dropped 'after the answer'
# never kept: a part whose helper fails, worked out at each run
cp -R "$CHECKS" "$T/c3"; printf '#!/bin/sh\necho "the impact failed" >&2\nexit 1\n' > "$T/c3/inventory.sh"; mark
for i in 1 2; do sh "$T/c3/next.sh" pending > "$T/out" 2>&1 && fail 'pending did not fail with its impact helper failing'; done
[ "$(since | grep -c '^worked pending')" = 2 ] && ! since | grep -q '^reused pending' || { since > "$T/out"; fail 'a part whose helper failed was kept (the log since, above)'; }
# a copy of the scripts that differs: another code key, nothing reused
sh "$CHECKS/next.sh" pending > "$T/p1" 2> "$T/out" || fail 'next.sh pending failed'
cp -R "$CHECKS" "$T/c2"; echo '# a change' >> "$T/c2/next.sh"; mark
sh "$T/c2/next.sh" pending > "$T/p2" 2> "$T/out" || fail 'the changed copy: next.sh pending failed'
! since | grep -q '^reused' || { since > "$T/out"; fail 'a changed copy of the scripts reused a part (the log since, above)'; }
# the due of a ticket whose amendment cannot be worked out: open in the log, never published by the writer
cp .vid/tw/log "$T/log0"; printf 'sync main=%s open=%s,99 at=2026-11-21T09:00:00Z\n' "$(git rev-parse HEAD)" "$N2" >> .vid/tw/log
sh "$CHECKS/writer.sh" due > "$T/d0" 2> "$T/out" || :; mark
for i in 1 2; do sh "$CHECKS/writer.sh" due > "$T/d$i" 2> "$T/out" || :; done
! since | grep -q '^reused due' || { since > "$T/out"; fail 'the due of a ticket whose amendment failed was kept and reused (the log since, above)'; }
cmp -s "$T/d1" "$T/d2" || { diff "$T/d1" "$T/d2" > "$T/out" || :; fail 'the two runs of due differ (above)'; }
cat "$T/log0" > .vid/tw/log
# a file that cannot be read: nothing on standard error, nothing kept, the lines of the parts off
printf 'a note no one may read\n' > locked.txt; chmod 000 locked.txt; mark
sh "$CHECKS/next.sh" triggers > "$T/l7" 2> "$T/e7" || { cp "$T/e7" "$T/out"; chmod 644 locked.txt; fail 'next.sh triggers failed with a file that cannot be read'; }
( VIDD_OFF=1; VIDM_OFF=1; export VIDD_OFF VIDM_OFF; sh "$CHECKS/next.sh" triggers ) > "$T/l8" 2> "$T/out" || { chmod 644 locked.txt; fail 'next.sh triggers with the parts off failed'; }
chmod 644 locked.txt; rm -f locked.txt
[ ! -s "$T/e7" ] || { cp "$T/e7" "$T/out"; fail 'a file that cannot be read printed on standard error (above)'; }
[ -z "$(since)" ] || { since > "$T/out"; fail 'with a file that cannot be read a part was kept or counted (the log since, above)'; }
cmp -s "$T/l7" "$T/l8" || { diff "$T/l8" "$T/l7" > "$T/out" || :; fail 'with a file that cannot be read the lines differ from the parts off (above)'; }
end 'the answer call'
# GitHub auto's round: no call's folder, nothing kept
printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
rm -rf "$P"; VID_CALLER=round sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || :; VID_CALLER=round sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || :
[ ! -e "$P/parts" ] && [ ! -e "$P/plog" ] || { ls -R "$P" > "$T/out" 2>&1 || :; fail "GitHub auto's round kept a part"; }
echo 'next-parts-write: ok'
