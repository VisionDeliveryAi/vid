#!/bin/sh
# Purpose: selftest case — ViD's commit checks can run in the project. A project made where git does not record that a file is a program
# (Git for Windows, core.fileMode false) holds checks/hooks as plain files; on another computer git then passes over them at every commit.
# Such a project is not current: checks/refresh.sh names the hooks, and its commit records them as programs, on disk and in git, where
# core.fileMode is true and where it is false, on a first refresh too; a clone of it then runs the commit-msg check at a plain commit. A second refresh is current.
# Env: CHECKS.
# selftest-reads: its fixture alone — reads checks/ to refresh its scratch project
set -eu
unset CLAUDE_CODE_SESSION_ID GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
fail() { echo "refresh-hooks-run: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b GIT_CONFIG_NOSYSTEM=1
rf() { RC=0; sh "$CHECKS/refresh.sh" > "$T/out" 2>&1 || RC=$?; }
modes() { git ls-files -s -- checks/hooks | grep -vc '^100755 ' || true; }
for fm in true false; do
  p=$T/$fm; mkdir "$p"; cd "$p"; git init -q; git config core.fileMode "$fm"; echo x > PRD.md; git add PRD.md; git commit -qm init
  rf; [ "$RC" = 0 ] || fail "core.fileMode $fm, the first refresh: exit $RC"
  [ "$(modes)" = 0 ] || fail "core.fileMode $fm: the first refresh recorded $(modes) of the commit checks as plain files"
  # as a project made by an older ViD on Windows holds them
  chmod -x checks/hooks/*; git update-index --chmod=-x checks/hooks/*; git -c core.hooksPath=/dev/null commit -q --amend --no-edit
  rf; [ "$RC" = 0 ] || fail "core.fileMode $fm: exit $RC"
  grep -q '^stale hooks/commit-msg' "$T/out" || fail "core.fileMode $fm: commit checks that cannot run are read as current"
  [ "$(modes)" = 0 ] && [ -z "$(git status --porcelain)" ] || fail "core.fileMode $fm: the refresh did not record the commit checks as programs"
  for h in checks/hooks/*; do [ -x "$h" ] || fail "core.fileMode $fm: $h cannot run on disk"; done
  rf; grep -qx 'refresh: current' "$T/out" || fail "core.fileMode $fm: a second refresh is not current"; done
git clone -q "$T/false" "$T/c" 2>/dev/null; cd "$T/c"; git config core.hooksPath checks/hooks; echo y >> PRD.md
if git commit -qam 'no message lines' > "$T/out" 2>&1; then fail 'on another computer a commit with no message lines goes in: the check did not run'; fi
# in the middle of a merge it changes nothing: its commit would end the merge without what it brought in
cd "$T/true"; chmod -x checks/hooks/commit-msg; git add checks/hooks/commit-msg; git commit -q --no-verify --amend --no-edit
b=$(git symbolic-ref --short HEAD); git checkout -q -b other; echo in > in.txt; git add in.txt; git commit -q --no-verify -m other; git checkout -q "$b"
git merge -q --no-ff --no-commit other > "$T/out" 2>&1 || true; git rev-parse -q --verify MERGE_HEAD > /dev/null || fail 'the scene proves nothing: no merge stands'
h=$(git rev-parse HEAD); rf; [ "$RC" = 4 ] && [ "$(git rev-parse HEAD)" = "$h" ] && git rev-parse -q --verify MERGE_HEAD > /dev/null && git diff --cached --name-only | grep -qx in.txt || fail "in the middle of a merge the refresh ($RC) did not leave the merge as it stood"
echo 'refresh-hooks-run: ok'
