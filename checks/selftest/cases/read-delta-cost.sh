#!/bin/sh
# Purpose: selftest case — what the read of what changed costs (READ-DELTA). On GitHub manual's toy and the fake gh: 80 open tickets with
# 30 comments each and 40 tickets closed and accepted, each with a sub-issue. github.sh round-read --bodies reads whole first, then, after
# one new comment on one ticket, reads what changed: that read makes at most 6 GitHub calls (each gh call and each page past a call's
# first; git ls-remote, one in each read, counted apart), fewer than the whole read's, asks GitHub for at most 6 items where the whole
# read asks for 120 or more, lists no open issues or pull requests and asks for none of the closed and accepted tickets. Prints both
# reads' calls, items and seconds (the seconds are not checked: they follow the machine's load). Env: CHECKS.
# selftest-reads: the files checks/github.sh, checks/selftest/fixtures/fake-gh — the read and the fake GitHub it reads
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_READ_TICKETS VID_READ_WHOLE_EVERY 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "read-delta-cost: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mn_project "$T/p"; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; printf 'gql1 same 1 2026-12-01T09:00:00Z\n' > .vid/tw/read-form
mkdir -p .vid/decide; : > .vid/tw/log; : > .vid/decide/merges
mk() { d=$FAKEGH/issues/$1; mkdir -p "$d/comments"; printf 'Ticket %s' "$1" > "$d/title"; printf 'The work of %s.\n' "$1" > "$d/body"; echo OPEN > "$d/state"; echo toy > "$d/author"
  echo 2026-11-01T09:00:00Z > "$d/updated"; [ -z "${2:-}" ] || printf '%s' "$2" > "$d/parent"; }
i=1; while [ "$i" -le 80 ]; do mk "$i"; j=1; while [ "$j" -le 30 ]; do printf 'Comment %s\n' "$j" > "$FAKEGH/issues/$i/comments/$j"; j=$((j + 1)); done
  printf 'published %s kind=step step=S%s rows=ROW-001 at=2026-11-01T09:00:00Z\n' "$i" "$i" >> .vid/tw/log; i=$((i + 1)); done
while [ "$i" -le 120 ]; do mk "$i"; echo CLOSED > "$FAKEGH/issues/$i/state"; mk $((i + 100)) "$i"; echo CLOSED > "$FAKEGH/issues/$((i + 100))/state"
  printf 'published %s kind=step step=S%s rows=ROW-001 at=2026-11-01T09:00:00Z\n' "$i" "$i" >> .vid/tw/log; printf '%s\t%s\t0123456789abcdef0123456789abcdef01234567\t2026-11-02T09:00:00Z\n' $((i + 300)) "$i" >> .vid/decide/merges; i=$((i + 1)); done
echo 220 > "$FAKEGH/next"; at() { echo "$2" > "$FAKEGH/issues/$1/updated"; }; at 1 2026-12-01T09:00:00Z
FAKEGH_PAGES=$T/pages; export FAKEGH_PAGES
# rd <out>: the read; C its GitHub calls, S its seconds
rd() { : > "$FAKEGH/log"; : > "$FAKEGH/gql-aliases"; : > "$T/pages"; s=$(date +%s); sh "$CHECKS/github.sh" round-read --bodies > "$1" 2> "$T/err" || { cp "$T/err" "$T/out"; fail "round-read exited $?"; }
  S=$(( $(date +%s) - s )); cp "$FAKEGH/log" "$1.log"; C=$(( $(grep -c . "$FAKEGH/log" || true) + $(awk '{ k += $1 } END { print k + 0 }' "$T/pages") )); tr ' ' '\n' < "$FAKEGH/gql-aliases" | grep . | sort -u > "$1.al" || :; }
rd "$T/w"; CW=$C; SW=$S; IW=$(grep -c . "$T/w.al" || true); echo "read-delta-cost: whole read: $CW GitHub calls, $IW items asked, $SW s"
printf 'One more\n' > "$FAKEGH/issues/40/comments/31"; at 40 2026-12-02T09:00:00Z
rd "$T/d"; CD=$C; SD=$S; ID=$(grep -c . "$T/d.al" || true); echo "read-delta-cost: read of what changed: $CD GitHub calls, $ID items asked, $SD s"
[ "$CD" -le 6 ] && [ "$CD" -lt "$CW" ] || { cp "$T/d.log" "$T/out"; fail "the read of what changed made $CD calls (the whole read $CW)"; }
[ "$ID" -le 6 ] && [ "$IW" -ge 120 ] || { cp "$T/d.al" "$T/out"; fail "the read of what changed asked for $ID items (the whole read $IW)"; }
! grep -qE '^gh (issue list -R owner/code --state open|pr list -R owner/code --state open --limit 200)' "$T/d.log" || fail 'the read of what changed listed the open items'
! grep -qE '^[a-z](8[1-9]|9[0-9]|1[01][0-9]|120|18[1-9]|19[0-9]|2[01][0-9]|220)$' "$T/d.al" || { cp "$T/d.al" "$T/out"; fail 'the read asked for a closed and accepted ticket or its sub-issue'; }
grep -q "^ticket	40	" "$T/d" && grep -q "^ticket	100	CLOSED" "$T/d" || fail 'the read lacks a ticket'"'"'s lines'
echo 'read-delta-cost: ok'
