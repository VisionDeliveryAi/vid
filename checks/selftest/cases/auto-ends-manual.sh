#!/bin/sh
# Purpose: selftest case — a project switched to GitHub manual ends an automated mode that is on, and says its list. checks/mode.sh manual on the
# planner's toy (fixtures/manual.sh), as mode-switch-from-auto.sh runs it. A switch refused leaves the mode on; the one that records GitHub
# manual takes the line out of RUN-STATE, records it in the switch's own words and prints what was decided for the owner. With the mode off,
# the switch says nothing of it. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; TB=$(printf '\t')
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "auto-ends-manual: $*" >&2; cat "$T/mo" >&2 2>/dev/null; exit 1; }
scene() { mn_project "$T/$1"; printf 'setup-answered key=github-mode value="auto" words="DevAgent works them" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup
  { printf 'run: active\n%ssession: S1\nmode: tickets\nplan: required\nstage: 0\n\n## The plan\n\n```vid-plan\n' "$2"; cat "$T/plan.blk"; printf '```\n'; } > .vid/RUN-STATE.md
  N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"; gh_wclear; }
scene p 'answers: auto 2026-11-09T10:00:00Z
'; Q=.vid/decide/queue; mkdir -p "$Q"
printf '2026-11-09T10:00:00Z\tcontrol:auto\ton\tDecide for me\towner\tdone\n2026-11-09T11:00:00Z\town:1\t-\tMonday, by REQ-001\tdelegate\tanswered\n' > "$Q/answers"
mn_switch --applied "$AP" --devagent 'DevAgent is stopped'; [ "$MN_RC" = 1 ] && grep -q '^answers: auto ' .vid/RUN-STATE.md || fail 'a refused switch ended the mode'
mn_switch --applied "$AP" --devagent 'DevAgent is stopped' --words 'yes, by hand from now'; [ "$MN_RC" = 0 ] || fail "the switch exited $MN_RC"
! grep -q '^answers:' .vid/RUN-STATE.md || fail 'the mode outlived the switch'; grep -q "${TB}control:auto${TB}off${TB}yes, by hand from now${TB}owner" "$Q/answers" || fail 'its end is not on record'
grep -q 'Automated mode is off\.' "$T/mo" && grep -q '1\. Monday, by REQ-001' "$T/mo" || fail 'the list is not said'
mn_switch --applied "$AP" --devagent 'DevAgent is stopped' --words 'the stock again'; [ "$MN_RC" = 0 ] || fail "the switch run again exited $MN_RC"; ! grep -qi 'automated mode' "$T/mo" || fail 'a switch with the mode off speaks of it'
echo 'auto-ends-manual: ok'
