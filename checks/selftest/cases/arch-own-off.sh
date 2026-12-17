#!/bin/sh
# Purpose: selftest case — a yes or a no is the owner's, not ViD's own work (ADR-1b §4), in GitHub manual alone. On the manual toy of fixtures/arch.sh: a
# yes held back by a fresh re-plan proposal, the own-work switch then turned off; with the proposal gone, architecture.sh owed --answered, which
# /vid next runs with own work off, names the yes to land and never a reading owed, and architecture.sh land lands it. With own work off an
# answer's own call does its step all the same: a yes lands in it, a no's first step is named by it, and keep and undo run. Nothing is written
# to GitHub. Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "arch-own-off: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/arch.sh"
askd() { sed -n 's/^asked \(Q[0-9]*\) own.*/\1/p' "$T/out"; }
ar_toy manual; ar_merge 11 'one | why: a' 'two | why: b' 'three | why: c' 'four | why: d'; ar_rec; set -- $(sed -n 's/^decisions recorded pr=11 n=4 //p' "$T/out" | tr ',' ' '); [ $# = 4 ] || fail "the toy's decisions"
ar_move digest mail; ar_ask "$1"; Q=$(askd); gh_wclear
mkdir -p .vid/next/proposal; git rev-parse HEAD > .vid/next/proposal/target; ar q answer "$Q" yes 'go'; [ "$RC" = 0 ] || fail 'the yes was refused'; has 'it waits for the re-plan proposal'
printf 'setup-answered key=own-work value="off" words="off for now" at=%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> .vid/plan/setup
ar a owed --answered; [ ! -s "$T/out" ] || fail 'a yes that waits is offered'; rm -rf .vid/next/proposal
ar a owed --answered; [ "$(cat "$T/out")" = 'decisions architecture yes own:1: land it' ] || fail 'not the yes alone'
ar a land own:1; [ "$RC" = 0 ] && [ "$(ar_doc)" = mail ] || fail 'it did not land'; ar a owed --answered; [ ! -s "$T/out" ] || fail 'a landed yes left a line'
ar_move mail web; ar_ask "$2"; Q=$(askd); ar q answer "$Q" yes 'go'; [ "$RC" = 0 ] && [ "$(ar_doc)" = web ] || fail "the answer's own call did not land it"; tail -n 1 "$T/out" | grep -q "^answered $Q · .*landed " || fail "the answer's last line does not say it landed"
ar_move web digest; ar_ask "$3"; Q=$(askd); ar q answer "$Q" no 'keep it'; tail -n 1 "$T/out" | grep -qF "answered $Q · decisions architecture no own:3: the decision that replaces $3" || fail "the answer's last line does not name the no's step"
ar a keep own:3 'the web module owns them'; [ "$RC" = 0 ] || fail 'the keep was refused'; ar a undo own:3 'Put them back' 'why' 'done'; [ "$RC" = 0 ] || fail 'the undo was refused'
ar a owed --answered; [ ! -s "$T/out" ] || fail 'a no that is done left a line'; ar_rec; [ "$(cat "$T/out")" = "decisions architecture read $4" ] || fail 'the reading left'
[ ! -s "$FAKEGH/writes" ] || { cp "$FAKEGH/writes" "$T/out"; fail 'something was written to GitHub'; }
exit 0
