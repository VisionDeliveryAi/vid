#!/bin/sh
# Purpose: selftest case — ViD's local records (.vid/) are kept out of a project's commits. (a) `eol.sh write` in a fresh repository
# whose .gitignore holds a line of its own adds `.vid/` after it, every other line kept, so `git add -A` stages no .vid/ path; again,
# it adds no second line; a .gitignore that already ignores .vid/ by a line of its own (`/.vid`) is left byte for byte; with no
# .gitignore, one is written holding `.vid/`; a line ignoring one file under .vid/ alone gets `.vid/` after it; in a folder git does
# not hold yet, the same. (b) `connect.sh start` on an existing
# project (GitHub manual's toy) whose .gitignore does not ignore .vid/: ready, `.vid/` in the repository's info/exclude, .gitignore
# unchanged and in no commit the start made, and `git add -A` stages no .vid/ path; a second start adds no second exclude line, nor
# a third once .gitignore un-ignores .vid/ (a line of the team's, left as it is).
# Env: CHECKS.
# selftest-reads: its fixture alone — runs eol.sh and connect.sh on scratch repositories
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "vid-ignored: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
staged() { git add -A > /dev/null 2>&1; git diff --cached --name-only | grep '^\.vid/' > "$T/out" && return 0; return 1; }
# (a) eol.sh write
mkdir "$T/a"; cd "$T/a"; git init -q; printf 'node_modules/\n# the team'"'"'s own\n' > .gitignore; mkdir .vid; echo x > .vid/rec
sh "$CHECKS/eol.sh" write > "$T/out" 2>&1 || fail 'eol.sh write failed'
[ "$(cat .gitignore)" = "$(printf 'node_modules/\n# the team'"'"'s own\n.vid/')" ] || { cat .gitignore > "$T/out"; fail '.gitignore is not its own lines and .vid/'; }
! staged || fail 'git add -A stages a .vid/ path after eol.sh write'
sh "$CHECKS/eol.sh" write > "$T/out" 2>&1 || fail 'eol.sh write failed again'; [ "$(grep -c '^\.vid/$' .gitignore)" = 1 ] || fail 'a second .vid/ line was added'
mkdir "$T/a2"; cd "$T/a2"; git init -q; printf 'dist\n/.vid\n' > .gitignore; cp .gitignore "$T/gi0"
sh "$CHECKS/eol.sh" write > "$T/out" 2>&1 || fail 'eol.sh write failed (/.vid)'; cmp -s .gitignore "$T/gi0" || fail 'a .gitignore that ignores .vid/ already was changed'
mkdir "$T/a3"; cd "$T/a3"; git init -q; sh "$CHECKS/eol.sh" write > "$T/out" 2>&1 || fail 'eol.sh write failed (no .gitignore)'
[ "$(cat .gitignore 2>/dev/null)" = '.vid/' ] || fail 'with no .gitignore, none holding .vid/ was written'
mkdir "$T/a5"; cd "$T/a5"; git init -q; printf '.vid/x\n' > .gitignore; mkdir .vid; echo x > .vid/rec; sh "$CHECKS/eol.sh" write > "$T/out" 2>&1 || fail 'eol.sh write failed (.vid/x)'
[ "$(cat .gitignore)" = "$(printf '.vid/x\n.vid/')" ] && ! staged || fail 'a line ignoring one file under .vid/ was taken for .vid/ itself'
mkdir "$T/a4"; cd "$T/a4"; printf 'build/\n' > .gitignore; sh "$CHECKS/eol.sh" write > "$T/out" 2>&1 || fail 'eol.sh write failed outside git'
[ "$(cat .gitignore)" = "$(printf 'build/\n.vid/')" ] || fail 'outside git the .vid/ line was not added'
# (b) connect.sh start on an existing project without the line
( . "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
  mn_project "$T/b" > /dev/null 2>&1; printf 'mode: tickets\nplan: required\nrun: waiting\n' > .vid/RUN-STATE.md
  printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup
  gh repo create owner/vid-state --private > /dev/null
  printf 'node_modules/\n' > .gitignore; git add .gitignore; git -c core.hooksPath=/dev/null commit -qm 'the project, made before ViD kept its records out'
  cp .gitignore "$T/gi1"; H0=$(git rev-parse HEAD); EX=$(git rev-parse --git-path info/exclude)
  RC=0; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx 'connect: ready' "$T/out" || fail "(b) the start did not end ready ($RC)"
  sh "$CHECKS/connect.sh" end > /dev/null 2>&1 || :
  cmp -s .gitignore "$T/gi1" || fail '(b) connect changed .gitignore'
  [ -z "$(git log --format=%H "$H0..HEAD" -- .gitignore)" ] || fail '(b) a commit of the start touches .gitignore'
  grep -qx '\.vid/' "$EX" 2>/dev/null || fail '(b) .vid/ is not in info/exclude after connect'
  ! staged || fail '(b) git add -A stages a .vid/ path after connect'
  git reset -q; RC=0; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "(b) the second start failed ($RC)"; sh "$CHECKS/connect.sh" end > /dev/null 2>&1 || :
  [ "$(grep -cx '\.vid/' "$EX")" = 1 ] || fail '(b) a second start added a second exclude line'
  printf '!.vid/\n' >> .gitignore; cp .gitignore "$T/gi2"; RC=0; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "(b) the third start failed ($RC)"; sh "$CHECKS/connect.sh" end > /dev/null 2>&1 || :
  [ "$(grep -cx '\.vid/' "$EX")" = 1 ] && cmp -s .gitignore "$T/gi2" || fail '(b) a .gitignore that un-ignores .vid/ got a second exclude line or was changed' ) || exit 1
exit 0
