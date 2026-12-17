#!/bin/sh
# Purpose: selftest case — the records go into no repository that holds things of others (RECORDS-REPO R1, §2 "Whose repository"). In
# GitHub auto and in GitHub manual, at the first use of a name, the start is refused, naming what it found, with nothing pushed there and
# no line of the name in .vid/tw/log (so a second start checks again): a public repository, one with a branch of another name, one with a tag, one whose main holds files that
# are not the project's, one with another project's records. Taken: an empty one, one with an empty main, one whose main is a commit of this project
# (the early copy), and the project's own records with its lock and ViD's posted console beside them, also where the log has no line of the name (LIVE-PANELS §4). In GitHub manual with one repository the old spec
# repository passes without the check (FB-3 B2). Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "state-repo-content: $m: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
refs() { git --git-dir="$(rr_at "$1")" for-each-ref; }
mk() { gh repo create "owner/$1" --private > /dev/null; }
put1() { git -C "$T/other" push -q "$(rr_at "owner/$1")" "HEAD:$2"; }   # the other project's commit at a ref there
use() { grep -v '^state-repo:' .vid/tw/settings > "$T/s" || :; echo "state-repo: owner/$1" >> "$T/s"; cat "$T/s" > .vid/tw/settings; }
no() { use "$1"; refs "owner/$1" > "$T/r1"; for _k in 1 2; do C start; [ "$RC" = 1 ] && grep -q "$2" "$T/out" || fail "owner/$1 was not refused as '$2' (start $_k, exit $RC)"; done
  refs "owner/$1" | cmp -s - "$T/r1" || fail "something was pushed to owner/$1"; ! grep -q "^state-repo owner/$1 " .vid/tw/log || fail "the refused owner/$1 has its line in .vid/tw/log"; }
yes_() { use "$1"; C start; [ "$RC" = 0 ] || fail "owner/$1 was refused"; C end; [ "$RC" = 0 ] && [ -n "$(rr_head "owner/$1")" ] || fail "the records did not go to owner/$1"; }
git init -q "$T/other"; echo theirs > "$T/other/notes"; git -C "$T/other" add -A; g -C "$T/other" commit -qm 'theirs'
for m in auto manual; do rm -rf "$T/gh/repos"; rr_project "$T/$m"
  [ "$m" = auto ] || printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T12:00:00Z\n' >> .vid/plan/setup
  gh repo create owner/public > /dev/null; no public 'not private'
  mk draft; put1 draft refs/heads/draft; no draft 'holds things that are not ViD.s (branch draft)'
  mk tagged; put1 tagged refs/heads/one; put1 tagged refs/heads/two; put1 tagged refs/heads/two-b; put1 tagged refs/tags/v1; no tagged 'are not ViD.s (branch one, branch two, branch two-b and 1 more)'
  mk files; put1 files refs/heads/main; no files 'are not ViD.s (branch main)'
  mk theirs; put1 theirs refs/heads/vid-state/records; put1 theirs refs/heads/vid-state/lock; put1 theirs refs/heads/vid-state/console; no theirs 'are not ViD.s (branch vid-state/console, branch vid-state/lock, branch vid-state/records)'
  mk empty; yes_ empty
  # a name used already is not read again: the records branch there is the project's
  N=$(grep -c '^state-repo ' .vid/tw/log); C start; [ "$RC" = 0 ] && [ "$(grep -c '^state-repo ' .vid/tw/log)" = "$N" ] || fail 'a name with its line was checked again'; C end
  # the project's own records, its line lost: in its history, so taken, ViD's posted console beside them
  git push -qf "$(rr_at owner/empty)" HEAD:refs/heads/vid-state/console
  grep -v '^state-repo ' .vid/tw/log > "$T/l"; cat "$T/l" > .vid/tw/log; C start; [ "$RC" = 0 ] || fail 'the project'"'"'s own records were refused'; C end
  rm -f .vid/state-at; mk mained; E=$(git -C "$T/other" commit-tree "$(git -C "$T/other" hash-object -w -t tree /dev/null)" -m 'an empty main' 2>/dev/null || g -C "$T/other" commit-tree "$(git -C "$T/other" hash-object -w -t tree /dev/null)" -m 'an empty main'); git -C "$T/other" push -q "$(rr_at owner/mained)" "$E:refs/heads/main"; yes_ mained
  rm -f .vid/state-at; mk copied; git push -q "$(rr_at owner/copied)" "HEAD:refs/heads/main"; yes_ copied
  cd "$T"; done
m=one; rm -rf "$T/gh/repos"; rr_project "$T/one"; mk code-spec 2>/dev/null || :; put1 code-spec refs/heads/main
sed 's/^layout: .*/layout: one/' .vid/tw/settings > "$T/s"; cat "$T/s" > .vid/tw/settings; printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-03T12:00:00Z\n' >> .vid/plan/setup
yes_ code-spec
echo 'state-repo-content: ok'
