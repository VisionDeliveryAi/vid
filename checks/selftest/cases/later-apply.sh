#!/bin/sh
# Purpose: selftest case — a re-plan applied in GitHub manual while `.vid/plan/later` holds an item (the testing strategy, part K), on the
# form fixture's toy (fixtures/form.sh). The re-plan makes two new steps: each is published, though the writer runs inside the loop that
# reads the list of them, and what is published is said for each. The apply's loops hold by themselves: what they call is given no input,
# shown by a github.sh that takes all it is given before it posts. Convicts: a step of the list eaten, so never published, without a word.
# Env: CHECKS.
# selftest-reads: its fixtures alone — the toy, the fake gh and the records it writes
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "later-apply: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }
sed -e "s/in the operator's log with that day's count/in the operator's log with the day's count/" -e 's/survive the move unchanged/survive the move, unchanged/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-009 and ROW-018 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
printf 'ROW-012\t(1)\tS05\topen\tanother row and step\t-\n' > .vid/plan/later
C=$T/cand; mkdir -p "$C"; printf 'none\n' > "$C/review"
S6='step S06 | name: the failure log | modules: digest | builds-on: S02 | rows: ROW-018 | lane: devagent'; S7='step S07 | name: the move of the saved data | modules: digest | builds-on: S02 | rows: ROW-009 | lane: devagent'
awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md |
  sed -e 's/^\(step S04 .*\) ROW-018 /\1 /' -e 's/^\(step S04 .*\) ROW-009 /\1 /' -e "/^step S05 /{p;s/.*/$S6/;p;s/.*/$S7/;}" > "$C/block"
CM=$(git rev-parse --short HEAD); for s in S04 S06 S07; do printf '%s\tscope-change\tcommit:%s\ta step of its own\n' $s "$CM"; done > "$C/changes"
pt_placed "$C/placement"; sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis was refused'
[ "$(paste -sd ' ' .vid/next/proposal/publish)" = 'S06 S07' ] || { cp .vid/next/proposal/publish "$T/out"; fail 'the proposal does not publish two steps'; }
cp -R "$CHECKS" "$T/ck"; mv "$T/ck/github.sh" "$T/ck/github-real.sh"   # a github.sh that reads all it is given
printf '%s\n' '#!/bin/sh' '[ "${1:-}" != tw-hand ] || cat > /dev/null' 'exec sh "$(dirname "$0")/github-real.sh" "$@"' > "$T/ck/github.sh"
RC=0; sh "$T/ck/replan.sh" apply --words 'Yes, apply the re-plan' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "the apply exited $RC"
for s in S06 S07; do grep -qx "done publish $s" "$T/out" && grep -q "^published [0-9]* .*step=$s " .vid/tw/log || fail "$s is not published, or not said so"; done
echo 'later-apply: ok'
