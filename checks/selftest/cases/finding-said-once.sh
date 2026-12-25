#!/bin/sh
# Purpose: selftest case — a finding's line is said once, with its ticket (PD-10, F-085, F-087), checks/queue.sh on the ticket writer's toy and the fake
# gh: once its pull request has merged and left what ViD reads, a sync says no finding of it again, and none with an empty ticket.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "finding-said-once: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code; sync() { sh "$CHECKS/queue.sh" sync > "$T/out" 2>&1 || fail 'sync failed'; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
N=$(gh issue create -R $R --title t --body b --label ticket | sed 's/.*\///'); H=0123456789ab0123456789ab0123456789ab0123; h=0123456789ab
mkdir -p .vid/round .vid/decide .vid/results; sh "$GS" round-read > .vid/round/read 2> "$T/out" || fail 'round-read failed'; cp .vid/round/read "$T/rd"
printf 'open\t4\t%s\t%s\tfalse\t\t1\t1\t2026-11-09T10:00:00Z\t\n' "$N" "$H" >> .vid/round/read
printf 'ROW-003\taccepted\taccepted\t4\t%s\t2026-11-09T10:00:00Z\n' "$h" > .vid/decide/state
printf 'ROW-003\tROW-003\taccepted\taccepted\t\taccepted\t0\tpassed\t\t0\t\n' > .vid/decide/pr-4-$h.rows
printf 'ticket %s, pull request 4, head %s\nfinding: bug high — the list leaks — the page — open it twice\n' "$N" "$H" > .vid/results/pr-4-$h.txt
printf 'published %s kind=step step=S02 rows=ROW-003 at=2026-11-09T09:00:00Z\n' "$N" >> .vid/tw/log
sync; grep -q "^finding $N high the list leaks" "$T/out" || fail 'the finding was not said: nothing is proved'
cp "$T/rd" .vid/round/read; sync; ! grep -q '^finding ' "$T/out" || fail 'the finding is said again after its pull request left the read'
exit 0
