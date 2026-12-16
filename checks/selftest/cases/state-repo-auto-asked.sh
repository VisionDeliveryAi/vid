#!/bin/sh
# Purpose: selftest case — ViD's own records repository is asked for in GitHub auto too (RECORDS-REPO R1). On the planner's toy
# (fixtures/planner-toy.sh), in GitHub auto, every other setup key answered and no plan approved yet: planner.sh check names state-repo
# until it is answered, and no "not yet" answers it; answered, check says no more of it and the plan page shows the records' place, with
# no Slack line while none is set. In GitHub manual, both as before. With a plan approved before this release, never asked again.
# Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"
fail() { echo "state-repo-auto-asked: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
P() { RC=0; sh "$CHECKS/planner.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
for m in auto manual; do
  pt_toy "$T/$m"; mkdir -p .vid/tw; printf 'repo: owner/code\nspec-repo: owner/code-spec\n' > .vid/tw/settings
  grep -v 'key=\(state-repo\|github-mode\) ' .vid/plan/setup > "$T/s"; cat "$T/s" > .vid/plan/setup
  printf 'setup-answered key=github-mode value="%s" words="the toy" at=2026-11-03T09:00:00Z\n' "$m" >> .vid/plan/setup
  if [ "$m" = manual ]; then printf '.vid/\n' > .gitignore; git init -q; git add -A; git -c user.name=vid -c user.email=vid@selftest commit -qm 'the spec'; git rev-parse HEAD > .vid/tw/applied; fi   # GitHub manual reads the applied spec
  P check; [ "$RC" = 1 ] && grep -q '^setup state-repo ' "$T/out" || fail "in GitHub $m the check does not name state-repo while it is not answered (exit $RC)"
  [ "$(grep -c '^setup ' "$T/out")" = 1 ] || fail "in GitHub $m the check names another setup key"
  P setup state-repo 'not yet' --words 'later'; [ "$RC" != 0 ] || fail "in GitHub $m state-repo took \"not yet\""
  P setup state-repo owner/vid-state --words 'yes, make that one'; [ "$RC" = 0 ] || fail "in GitHub $m the answer was refused"
  P check; ! grep -q '^setup ' "$T/out" || fail "in GitHub $m the check still names a setup key once state-repo is answered"
  printf 'none\n' > "$T/none"; P review --in "$T/none"; P page; G=$(grep -rl "own records repository" .vid/plan PLAN-PAGE* 2>/dev/null | head -n 1)
  [ -n "$G" ] && grep -q 'ViD.s own records repository:\*\* owner/vid-state' "$G" || fail "in GitHub $m the plan page does not show the records' place"
  if [ "$m" = auto ]; then ! grep -q 'Slack channels read' "$G" || fail 'in GitHub auto, with no Slack channels set, the page has a Slack line'; else grep -q 'Slack channels read' "$G" || fail 'in GitHub manual the page lost its Slack line'; fi
  cd "$T"; done
pt_toy "$T/old"; mkdir -p .vid/tw; printf 'repo: owner/code\nspec-repo: owner/code-spec\n' > .vid/tw/settings
grep -v 'key=state-repo ' .vid/plan/setup > "$T/s"; cat "$T/s" > .vid/plan/setup; printf 'ratified hash=0123456789ab plan=0123456789ab at=2026-11-03T11:00:00Z words=yes\n' > .vid/plan/ratified
P check; ! grep -q '^setup ' "$T/out" || fail 'a plan approved before this release is asked for state-repo'
echo 'state-repo-auto-asked: ok'
