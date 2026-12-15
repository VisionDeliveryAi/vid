#!/bin/sh
# Purpose: selftest case — a project carries the plugin's checks/ less ViD's own cases (call-cost §6.1, part 3, cause K2; the
# owner's answer to §13 Q1). ViD's own cases are the files of checks/selftest/cases/ that checks/selftest/shipped names. A project
# an older ViD refreshed (the whole checks/, ViD's cases in it) with a case of its own: `refresh.sh --check` names the carried
# cases in one `carried <n>` line and exits 5; the refresh removes them in its ordinary commit (`Refresh checks/ to VID …`, checks/
# alone), keeps the project's own case as it was, and keeps the runner, the shipped list and the fixtures; then it is current.
# A copy left by an older refresh's commit is removed at the next refresh; one in HEAD alone (deleted in the working tree) is
# carried and its deletion committed with the yes; a committed link at a case's path leading nowhere is carried and removed;
# one put there by hand and not committed is listed as
# a local edit, waits for the yes, and goes with it. A refresh into a folder with no checks/ copies none of ViD's cases.
# vid-init's step 6 copies checks/ less them, and the vid-connect skill says the refresh leaves them out (where skills/ is beside).
# Env: CHECKS.
# selftest-reads: the files checks/selftest/shipped, skills/vid-init/SKILL.md, skills/vid-connect/SKILL.md — the names it counts, the skills' text
set -eu
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "refresh-own-cases: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b GIT_CONFIG_GLOBAL=/dev/null
RF=$CHECKS/refresh.sh; rf() { RC=0; sh "$RF" "$@" > "$T/out" 2>&1 || RC=$?; }
grep -v '^#' "$CHECKS/selftest/shipped" | grep . > "$T/names"; NV=$(wc -l < "$T/names" | tr -d ' ')
[ "$NV" -gt 0 ] || fail 'the shipped list names no case'
# vidcases: ViD's own cases the project holds, in HEAD and in the working tree
vidcases() { { git ls-tree -r --name-only HEAD -- checks/selftest/cases/ 2>/dev/null || :; find checks/selftest/cases -type f 2>/dev/null || :; } |
  sed 's|^checks/selftest/cases/||' | grep -xF -f "$T/names" | sort -u || :; }
mkdir -p "$T/hk"; cp "$CHECKS/hooks/commit-msg" "$T/hk/commit-msg"; chmod +x "$T/hk/commit-msg"   # ViD's commit-msg court, as in a project
# a project an older ViD refreshed: the whole checks/, ViD's cases in it, and a case of its own
mkdir "$T/p"; cd "$T/p"; git init -q; git config core.hooksPath "$T/hk"; echo x > PRD.md
mkdir checks; cp -R "$CHECKS/." checks/; printf '#!/bin/sh\necho own\n' > checks/selftest/cases/zz-own-case.sh
grep -qxF zz-own-case.sh "$T/names" && fail 'the own case is named in the shipped list'
git add -A; git -c core.hooksPath=/dev/null commit -qm 'Refresh checks/ to VID 0.26.12.8.0'
[ "$(vidcases | wc -l | tr -d ' ')" = "$NV" ] || fail 'the older copy does not hold every case the shipped list names'
H=$(git rev-parse HEAD)
rf --check; [ "$RC" = 5 ] || fail "--check on a project carrying ViD's cases: exit $RC, not 5"
grep -qx "carried $NV of ViD's own cases in checks/selftest/cases/, which the plugin keeps: the refresh removes them" "$T/out" || fail '--check: no carried line'
grep -q '^stale ' "$T/out" && fail '--check: a file the project carries is stale'
[ "$(git rev-parse HEAD)" = "$H" ] && [ -z "$(git status --porcelain)" ] || fail '--check changed HEAD or the tree'
rf; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" || fail "the refresh: exit $RC"
grep -qx "carried $NV of ViD's own cases in checks/selftest/cases/, which the plugin keeps: the refresh removes them" "$T/out" || fail 'the refresh: no carried line'
[ -z "$(vidcases)" ] || fail "the refresh left ViD's own cases: $(vidcases | head -n 3 | tr '\n' ' ')"
git log -1 --format=%s | grep -q '^Refresh checks/ to VID ' || fail "the subject: $(git log -1 --format=%s)"
[ "$(git rev-list --count "$H..HEAD")" = 1 ] || fail 'the refresh made more than one commit'
[ -z "$(git show --name-only --format= HEAD | grep -v '^checks/selftest/cases/')" ] || fail 'the removal commit holds more than the cases'
[ "$(git show --name-status --format= HEAD | grep -c '^D')" = "$NV" ] || fail "the removal commit does not delete the $NV cases"
printf '#!/bin/sh\necho own\n' | cmp -s - checks/selftest/cases/zz-own-case.sh && git ls-files --error-unmatch checks/selftest/cases/zz-own-case.sh > /dev/null 2>&1 || fail "the project's own case was changed or removed"
for f in selftest/run.sh selftest/shipped selftest/fixtures/prd-known-good.md refresh.sh; do cmp -s "$CHECKS/$f" "checks/$f" || fail "checks/$f is not the plugin's"; done
rf; [ "$RC" = 0 ] && grep -qx 'refresh: current' "$T/out" || fail 'after the removal, not current'
rf --check; [ "$RC" = 0 ] || fail "--check after the removal: exit $RC"
# a copy an older refresh left: removed at the next refresh, without a yes
C1=$(sed -n 1p "$T/names"); C2=$(sed -n 2p "$T/names")
cp "$CHECKS/selftest/cases/$C1" "$CHECKS/selftest/cases/$C2" checks/selftest/cases/; git add -A
git -c core.hooksPath=/dev/null commit -qm 'Refresh checks/ to VID 0.26.12.7.0'
rf; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" || fail "an older refresh's copy: exit $RC"
grep -qx "carried 2 of ViD's own cases in checks/selftest/cases/, which the plugin keeps: the refresh removes them" "$T/out" || fail "an older refresh's copy: not 2 carried"
[ -z "$(vidcases)" ] || fail "an older refresh's copy was left"
# one in HEAD alone (deleted in the working tree, not committed): carried, and its deletion committed with the yes
cp "$CHECKS/selftest/cases/$C1" checks/selftest/cases/; git add -A; git -c core.hooksPath=/dev/null commit -qm 'Refresh checks/ to VID 0.26.12.6.0'
rm "checks/selftest/cases/$C1"; rf --check; [ "$RC" = 5 ] && grep -qx "carried 1 of ViD's own cases in checks/selftest/cases/, which the plugin keeps: the refresh removes them" "$T/out" || fail "a case in HEAD alone: --check exit $RC, or not carried"
rf --yes; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" || fail "a case in HEAD alone, --yes: exit $RC"
[ -z "$(vidcases)" ] && [ -z "$(git status --porcelain)" ] || fail 'a case in HEAD alone: left in HEAD'
# a link at one of ViD's own cases' paths, leading nowhere, committed: carried, and removed
ln -s "$T/nowhere" "checks/selftest/cases/$C2"; git add -A; git -c core.hooksPath=/dev/null commit -qm 'Refresh checks/ to VID 0.26.12.5.0'
rf; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" && grep -q '^carried 1 ' "$T/out" || fail "a link leading nowhere: exit $RC, or not carried"
[ ! -e "checks/selftest/cases/$C2" ] && [ ! -h "checks/selftest/cases/$C2" ] && [ -z "$(vidcases)" ] || fail 'a link leading nowhere was left'
# one put there by hand, not committed: a local edit, listed; with the yes it goes
cp "$CHECKS/selftest/cases/$C1" checks/selftest/cases/; H=$(git rev-parse HEAD)
rf; [ "$RC" = 3 ] && grep -q "^uncommitted .*checks/selftest/cases/$C1" "$T/out" || fail "a hand copy: exit $RC, or not listed"
[ -f "checks/selftest/cases/$C1" ] && [ "$(git rev-parse HEAD)" = "$H" ] || fail 'a hand copy: removed before the yes'
rf --yes; [ "$RC" = 0 ] && grep -qx 'refresh: current' "$T/out" || fail "a hand copy, --yes: exit $RC"
[ -z "$(vidcases)" ] && [ "$(git rev-parse HEAD)" = "$H" ] && [ -z "$(git status --porcelain)" ] || fail 'a hand copy, --yes: not removed, or a commit made'
# a folder with no checks/: none of ViD's cases copied
mkdir "$T/n"; cd "$T/n"; git init -q; git config core.hooksPath "$T/hk"; echo x > PRD.md; git add PRD.md; git -c core.hooksPath=/dev/null commit -qm init
rf; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" || fail "no checks/: exit $RC"
grep -q '^carried ' "$T/out" && fail 'no checks/: a carried line'
[ -z "$(vidcases)" ] || fail "no checks/: ViD's own cases copied"
[ -f checks/selftest/run.sh ] && [ -f checks/selftest/shipped ] && [ -d checks/selftest/fixtures ] || fail 'no checks/: the runner, the shipped list or the fixtures missing'
# the skills, where skills/ is beside
K=$CHECKS/../skills
if [ -f "$K/vid-init/SKILL.md" ]; then
  S6=$(awk '/^## 6\. / { on = 1; next } on && /^## 6b\. / { exit } on' "$K/vid-init/SKILL.md" | tr '\n' ' ' | tr -s ' ')
  printf '%s' "$S6" | grep -qF "less ViD's own cases, every file of \`checks/selftest/cases/\` that \`checks/selftest/shipped\` names" || fail "vid-init's step 6 does not copy checks/ less ViD's own cases"
  printf '%s' "$S6" | grep -qF 'checks/selftest/cases/*.sh' && fail "vid-init's step 6 still makes ViD's own cases executable"
  printf '%s' "$S6" | grep -qF 'directory, verbatim' && fail "vid-init's step 6 still copies the whole self-test"
  tr '\n' ' ' < "$K/vid-connect/SKILL.md" | tr -s ' ' | grep -qF "copies the plugin's \`checks/\` less ViD's own cases" || fail "vid-connect's refresh line does not leave ViD's own cases out"
fi
echo 'refresh-own-cases: ok'
