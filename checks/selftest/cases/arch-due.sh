#!/bin/sh
# Purpose: selftest case — a team decision is owed one reading against the architecture (ADR-1b §2.1). In GitHub auto and GitHub manual, on the toys
# of fixtures/arch.sh: a decision recorded before the project knew of this (its line in DECISIONS.md, its decisions-recorded event, no
# architecture-due) is never printed. A merge with two decisions: decisions.sh record records both, writes `architecture-due ids=D-a,D-b` and
# ends with `decisions architecture read D-a,D-b`; the next record prints the line again and records nothing. A deploy report's decision comes
# with them, and is owed on its own. architecture.sh read settles one with its why, refuses it a second time, an id that is not due and an empty
# why, and the others stay. While a draft of the door waits record says so and the line still comes; the same while a re-plan proposal is fresh.
# Read all, record prints no line of it. Stopped right after its commit, record still owes the decision; one whose commit is refused is owed none.
# Env: CHECKS.
set -eu
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0
fail() { echo "arch-due: $*" >&2; cat "$T/out" >&2 2> /dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/arch.sh"
for M in auto manual; do ar_toy "$M"
  printf -- '- **D-009** the job id is a number | why: short | enforced: ticket 1 | scope: project | origin: dev-side\n' >> DECISIONS.md; git add DECISIONS.md; g commit -qm 'an old one'; printf 'decisions-recorded pr=3 n=1 at=2026-11-01T00:00:00Z\n' >> .vid/metrics-events
  ar_merge 11 'the mail module keeps the saved searches | why: the mail needs them' 'a short name for the job card | why: it fits'
  ar_rec; [ "$RC" = 0 ] || fail "$M: record exited $RC"; has 'decisions recorded pr=11 n=2 D-010,D-011'
  grep -q '^architecture-due ids=D-010,D-011 at=' .vid/metrics-events || fail "$M: no event architecture-due: $(tail -n 3 .vid/metrics-events)"
  [ "$(tail -n 1 "$T/out")" = 'decisions architecture read D-010,D-011' ] || fail "$M: the last line is not the reading owed"; hasno D-009
  ar_rec; [ "$(cat "$T/out")" = 'decisions architecture read D-010,D-011' ] || fail "$M: the next record does not print the line alone"
  ar_deploy 1 21 'sessions live in the data store | why: one store'
  ar_rec; has 'decisions architecture read D-010,D-011,D-012'; grep -q '^architecture-due ids=D-012 at=' .vid/metrics-events || fail "$M: a deploy's decision is not due"
  ar a read D-011 ''; [ "$RC" = 1 ] || fail "$M: a reading with no why was taken"
  ar a read D-011 'a name on a card: the "architecture" says nothing of it'; [ "$RC" = 0 ] || fail "$M: the reading was refused"
  grep -q "^architecture-read ids=D-011 why=\"a name on a card: the 'architecture' says nothing of it\" at=" .vid/metrics-events || fail "$M: the reading's event: $(tail -n 1 .vid/metrics-events)"
  ar a read D-011 again; [ "$RC" = 1 ] || fail "$M: one read twice"; has 'D-011 is read already'
  ar a read D-009 'an old one'; [ "$RC" = 1 ] || fail "$M: one not due was read"; has 'D-009 is not due a reading'
  ar a read D-010,D-009 'both'; [ "$RC" = 1 ] || fail "$M: one not due was read beside one that is"
  ar_rec; [ "$(cat "$T/out")" = 'decisions architecture read D-010,D-012' ] || fail "$M: the line after one reading"
  mkdir -p .vid/decide/drafts/9; git rev-parse HEAD > .vid/decide/drafts/9/base; ar_rec; has 'decisions wait draft=9'; has 'decisions architecture read D-010,D-012' 'with a draft waiting the line does not come'; rm -rf .vid/decide/drafts/9
  mkdir -p .vid/next/proposal; git rev-parse HEAD > .vid/next/proposal/target; ar_rec; has 'decisions wait proposal'; has 'decisions architecture read D-010,D-012' 'with a proposal waiting the line does not come'; rm -rf .vid/next/proposal
  ar a read D-010,D-012 'the document says both'; [ "$RC" = 0 ] || fail "$M: the second reading was refused"
  ar_rec; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail "$M: record prints a line with nothing owed"; ar_clean 'the reading'
  # stopped right after its commit, a decision is still owed; one whose commit was refused is not
  mkdir -p "$T/gb"; GT=$(command -v git); printf '#!/bin/sh\n[ "$1" != commit ] || { "%s" "$@"; kill -9 $PPID; exit 0; }\nexec "%s" "$@"\n' "$GT" "$GT" > "$T/gb/git"; chmod +x "$T/gb/git"
  ar_deploy 1 22 'the names are kept in full | why: they asked'; PATH=$T/gb:$PATH; ar_rec; PATH=${PATH#*:}; git show HEAD:DECISIONS.md | grep -q 'D-013.*the names are kept in full' || fail "$M: the toy's stop came before the commit"; ! grep -q 'deploy=deploy-22-1 ' .vid/metrics-events || fail "$M: the toy's stop came too late"
  ar_rec; [ "$(tail -n 1 "$T/out")" = 'decisions architecture read D-013' ] || fail "$M: a decision committed by a stopped call is owed no reading"; ar a read D-013 'the document says nothing of names'
  printf '#!/bin/sh\n[ "$1" != commit ] || exit 1\nexec "%s" "$@"\n' "$GT" > "$T/gb/git"; ar_deploy 1 23 'the jobs run at night | why: they are slow'; PATH=$T/gb:$PATH; ar_rec; PATH=${PATH#*:}; has 'decisions refused'; hasno 'decisions architecture' 'a decision never committed is owed a reading'
done
exit 0
