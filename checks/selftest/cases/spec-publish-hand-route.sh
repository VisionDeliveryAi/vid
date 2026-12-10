#!/bin/sh
# Purpose: selftest case — a team whose own branch rule, stamp form or standing publish pull request ViD's own publish breaks is
# pointed to `spec-publish: hand`. vid-mode's rules sitting (a branch rule recorded unfollowed with layout: one, or the owner saying
# the team keeps its own stamp form or one standing publish pull request), vid-spec-publish's paragraph on the team's own process and
# vid-plan's spec-publish question each say what ViD's own publish does (the branch `vid-spec/<12 hex>`, a stamp holding the export's
# commit alone, a new pull request each export) and that the team publishes by its own process instead with `spec-publish: hand`, in
# GitHub manual, with the command that sets it; vid-spec-publish's says it of the team's own branch, its stamp form and one standing
# pull request ViD never replaces, in its paragraph on the team's own process; vid-mode's is in its rules sitting. Reads skills/:
# skipped in a project's layout. Env: CHECKS.
# selftest-reads: the files skills/vid-mode/SKILL.md, skills/vid-spec-publish/SKILL.md, skills/vid-plan/SKILL.md — the skill texts it reads by name
set -eu
S=$CHECKS/../skills; [ -d "$S/vid-mode" ] || { echo 'spec-publish-hand-route: no skills/ beside checks/ (a project layout)'; exit 77; }
fail() { echo "spec-publish-hand-route: $*" >&2; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# the words every one of the three holds, each line's breaks read as spaces
for k in vid-mode vid-spec-publish vid-plan; do tr '\n' ' ' < "$S/$k/SKILL.md" | tr -s ' ' > "$T/$k"
  for w in 'a team with its own branch rule, its own stamp form or one standing publish pull request' \
      'publishes by its own process instead with `spec-publish: hand`, in GitHub manual' '`vid-spec/<12 hex>`' \
      "the export's commit alone" 'a new pull request each export' 'sh checks/planner.sh setup spec-publish hand --words "<their words>"'; do
    grep -qF -- "$w" "$T/$k" || fail "$k does not say: $w"; done; done
# vid-spec-publish: in its paragraph on the team's own process, the branch, the stamp and the standing pull request ViD never replaces
awk -v RS= '/^\*\*When the team publishes by its own process\*\*/' "$S/vid-spec-publish/SKILL.md" | tr '\n' ' ' | tr -s ' ' > "$T/h"
for w in 'its own branch' 'its own stamp form (ViD does not read the stamp)' 'one standing pull request ViD never replaces' 'a team with its own branch rule'; do
  grep -qF -- "$w" "$T/h" || fail "vid-spec-publish's paragraph on the team's own process does not say: $w"; done
# vid-mode: in its rules sitting, for a branch rule recorded unfollowed with one repository, or the owner's stamp form or standing pull request
awk '/^\*\*The team.s rules for ViD.s posts\*\*/ { f = 1 } f && /^## / { exit } f' "$S/vid-mode/SKILL.md" | tr '\n' ' ' | tr -s ' ' > "$T/r"
for w in '`layout: one`' 'a branch rule `unfollowed`' 'its own stamp form or one standing publish pull request' 'publishes by its own process instead with `spec-publish: hand`'; do
  grep -qF -- "$w" "$T/r" || fail "vid-mode's rules sitting does not say: $w"; done
# vid-plan: in its spec-publish question
awk 'index($0, "`spec-publish: vid|hand`") { f = 1 } f && /^   - \*\*/ { exit } f' "$S/vid-plan/SKILL.md" | tr '\n' ' ' | tr -s ' ' > "$T/p"
grep -qF '`hand` is the pick for a team with its own branch rule' "$T/p" || fail "vid-plan's spec-publish question does not say when to pick hand"
# never that hand works in GitHub auto
for k in vid-mode vid-spec-publish vid-plan; do ! grep -qiE 'hand`?,? in GitHub auto|hand works in GitHub auto' "$T/$k" || fail "$k says hand works in GitHub auto"; done
echo 'spec-publish-hand-route: ok'
