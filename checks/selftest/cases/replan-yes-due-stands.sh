#!/bin/sh
# Purpose: selftest case — the owner's yes stands when the issue form alone changed after the listing (BL-B1 R5.3, R3.2: the yes met by the due
# line). On the form fixture's toy (fixtures/form.sh) in GitHub manual, S02 posted as #N2, then ROW-012 reworded and committed (a reset,
# nothing that adds a test). implement-replan named makes the apply's own proposal and shows it; the call's lines then list it as
# applying that proposal, and .vid/next/listed-content keeps its content. A commit of the issue form lands (P9-5: one of a file the proposal does not read stales nothing), so the own proposal is
# stale and the next listing shows implement-replan as due (BL-B1: a listing-only call shows the due context, and
# .vid/next/listed-content is kept as it was). `/vid next implement-replan "<words>" --review <file>` with no analysis between: the move makes the proposal again, its content the listed one, so the yes is taken with one line, "the proposal
# was made again; what it does is the same, so your yes stands", and applied in the same move: the applied commit is HEAD and #N2
# amended once. BL-B1: the words the owner is told say so. With no content kept, the due move and the
# `proposal due:` line say the yes applies nothing; with the content kept (the listing after the issue form commit), each says
# the yes applies the proposal if, made again, it does the same as what was listed, and otherwise shows it and applies nothing.
# Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-yes-due-stands: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
printf 'none\n' > "$T/none"   # the fresh agent's review of the rows ViD's planner adds, as the call makes it
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
sed 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-012 reworded'
CLAUDE_CODE_SESSION_ID=yes-due-case; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
HOME=$T/home; export HOME; mkdir -p "$HOME"
A0=$(cat .vid/tw/applied)
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; }
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
# named, the own proposal is made and shown; the lines then list it applying that proposal, its content kept
call; [ "$RC" = 0 ] || fail "the listing exited $RC"
# no content kept: the yes applies nothing, in the move and in the question
NO='applies nothing; named again, it applies what was shown'; IF='applies it if it does the same as what was listed'
[ ! -e .vid/next/listed-content ] || fail 'a content is kept before any proposal was listed'
grep "^move${TB}implement-replan${TB}" .vid/next/lines > "$T/mv" || fail 'the first listing shows no implement-replan'
grep -qF "shows its page and $NO" "$T/mv" && ! grep -qF "$IF" "$T/mv" || { cp "$T/mv" "$T/out"; fail 'with no content kept, the due move does not say the yes applies nothing'; }
grep '^proposal due: ' "$T/out" > "$T/pd" || fail 'the first listing asks no proposal due'
grep -qF "makes it and shows it, and $NO" "$T/pd" && ! grep -qF "$IF" "$T/pd" || { cp "$T/pd" "$T/out"; fail 'with no content kept, the proposal due line does not say the yes applies nothing'; }
call implement-replan 'Yes, make it'
[ "$RC" = 0 ] && grep -q "^again implement-replan -: the apply's own proposal is made and its page written" "$T/out" || fail 'implement-replan did not make and show the own proposal'
grep -q "^move${TB}implement-replan${TB}-${TB}[0-9a-f]*${TB}applies the pending changes with its own proposal " .vid/next/lines && [ -s .vid/next/listed-content ] ||
  { cp .vid/next/lines "$T/out"; fail "the lines do not list the own proposal's apply, or keep no listed content"; }
cp .vid/next/listed-content "$T/lc0"
# a commit of the issue form alone, in no listed content: the own proposal stale, implement-replan due; the yes, with no analysis between, stands
printf '\nA last line of the toy form.\n' >> forms/issue.md; g commit -qam 'the issue form'
# the listing after it: the content kept, the yes said to apply the proposal if, made again, it does the same, else to apply nothing
call; [ "$RC" = 0 ] || fail "the listing after the issue form commit exited $RC"
grep -q "^context${TB}proposal${TB}due${TB}" .vid/next/lines || { cp .vid/next/lines "$T/out"; fail 'the listing after the issue form commit shows no due context'; }
cmp -s "$T/lc0" .vid/next/listed-content || { diff "$T/lc0" .vid/next/listed-content > "$T/out" 2>&1 || :; fail 'the due listing did not keep the listed content as it was'; }
grep "^move${TB}implement-replan${TB}" .vid/next/lines > "$T/mv" || fail 'the listing after the issue form commit shows no implement-replan'
grep -qF "$IF, else shows its page and applies nothing; named again, it applies what was shown" "$T/mv" ||
  { cp "$T/mv" "$T/out"; fail 'with the content kept, the due move does not say the yes applies the proposal if it does the same as listed'; }
grep '^proposal due: ' "$T/out" > "$T/pd" || fail 'the listing after the issue form commit asks no proposal due'
grep -qF "makes it again and $IF, else shows it and applies nothing; named again, it applies what was shown" "$T/pd" ||
  { cp "$T/pd" "$T/out"; fail 'with the content kept, the proposal due line does not say the yes applies the proposal if it does the same as listed'; }
call implement-replan 'Yes, apply the reset' --review "$T/none"
[ "$RC" = 0 ] || fail "the call exited $RC"
grep -qx 'implement-replan -: the proposal was made again; what it does is the same, so your yes stands' "$T/out" || fail 'the yes met by the due line, the content the listed one, is not taken in its one line'
grep -q "^done implement-replan -: applied in the owner's words" "$T/out" || fail 'the yes that stands was not applied in the same move'
[ "$(cat .vid/tw/applied)" = "$(git rev-parse HEAD)" ] && [ "$(cat .vid/tw/applied)" != "$A0" ] || fail 'the applied commit is not HEAD'
[ "$(grep -c "^amended $N2 " .vid/tw/log)" = 1 ] || fail "#$N2 was not amended once"
exit 0
