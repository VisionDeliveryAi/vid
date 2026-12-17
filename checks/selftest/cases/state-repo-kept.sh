#!/bin/sh
# Purpose: selftest case — ViD's records are never left behind by a change of the setup (P9-6). On fixtures/records.sh's project in GitHub
# manual: before this folder has saved, `planner.sh setup state-repo` takes another name, as before. Saved there, another name is
# refused naming where the records are, the settings and the setup's record unchanged; the same name in another case passes. The same
# refusal in GitHub auto, as before. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-repo-kept: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
P() { RC=0; sh "$CHECKS/planner.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
at() { sed -n 's/^state-repo: //p' .vid/tw/settings; }
for M in manual auto; do rr_project "$T/$M"; printf 'setup-answered key=github-mode value="%s" words="the toy" at=2026-11-03T12:00:00Z\n' "$M" >> .vid/plan/setup
  printf 'state-repo: owner/first\n' >> .vid/tw/settings
  P setup state-repo owner/second --words 'that one'; [ "$RC" = 0 ] && [ "$(at)" = owner/second ] || fail "$M: before a first save another name was not taken (exit $RC)"
  gh repo create owner/second --private > /dev/null 2>&1 || :; rr_saved || fail "$M: the toy could not save"
  [ -f .vid/state-at ] && [ -n "$(rr_head owner/second)" ] || fail "$M: the records are not at owner/second"
  cp .vid/tw/settings "$T/s0"; cp .vid/plan/setup "$T/u0"
  P setup state-repo owner/third --words 'another'; [ "$RC" = 1 ] || fail "$M: with records saved, another name was taken (exit $RC)"
  grep -q "setup state-repo: ViD's records are already in their own repository, owner/second" "$T/out" || fail "$M: the refusal does not name where the records are"
  cmp -s .vid/tw/settings "$T/s0" && cmp -s .vid/plan/setup "$T/u0" || fail "$M: a refused name changed the settings or the setup's record"
  P setup state-repo Owner/Second --words 'the same'; [ "$RC" = 0 ] || fail "$M: the same name in another case was refused (exit $RC)"
  cd "$T"; rm -rf "$T/gh"; done
echo 'state-repo-kept: ok'
