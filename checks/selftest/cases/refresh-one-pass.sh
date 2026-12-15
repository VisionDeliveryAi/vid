#!/bin/sh
# Purpose: selftest case — "current" decided in one pass (call-cost §6.2, part 3, cause K1), with BL-B6's rule (B-22) unchanged.
# A plugin of its own is made (checks/refresh.sh, lib.sh, local-changes.sh and records-version, a shipped list naming ViD's own
# cases, those cases, and filler files), and a project is refreshed from it. Then BL-B6's four cases, each answered by
# `refresh.sh --check` and by the old per-file rule (each carried file against `git show HEAD:checks/<f>` and the working-tree
# copy, by cmp), and the two answers must be the same and the one expected: a file changed in the working tree alone is stale; a
# file committed differently (the working tree as the plugin's) is stale; a file staged differently with HEAD and the working
# tree both the plugin's is current (the index is never read); a file missing in the working tree, or in HEAD, is stale. Then (a
# review's findings) a working-tree file swapped for a link to the same bytes is current, as cmp found it, and an unreadable one is
# stale alone, both rules alike; and a plugin whose folder name holds a backslash still finds its files. And the
# refresh's process starts, counted through a PATH shim folder, are the same with 10 and with 100 filler files and 5 and 50 of
# ViD's own cases, current and --check stale alike, and at most 6 when current. Env: CHECKS.
# selftest-reads: its fixture alone — reads only the plugin and the projects it makes in its scratch folder
set -eu
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "refresh-one-pass: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b GIT_CONFIG_GLOBAL=/dev/null
# plug <dir> <filler files> <ViD's own cases>: a plugin of that size, its checks/ at <dir>/checks
plug() { mkdir -p "$1/checks/selftest/cases" "$1/checks/selftest/fixtures/fill" "$1/checks/hooks"
  cp "$CHECKS/refresh.sh" "$CHECKS/lib.sh" "$CHECKS/local-changes.sh" "$CHECKS/records-version" "$1/checks/"
  printf '#!/bin/sh\necho runner\n' > "$1/checks/selftest/run.sh"; printf '#!/bin/sh\nexit 0\n' > "$1/checks/hooks/commit-msg"
  printf '# Purpose: the cases the plugin ships.\n' > "$1/checks/selftest/shipped"
  i=1; while [ "$i" -le "$2" ]; do printf 'filler %s\n' "$i" > "$1/checks/selftest/fixtures/fill/f$i.txt"; i=$((i + 1)); done
  i=1; while [ "$i" -le "$3" ]; do printf '#!/bin/sh\necho vid case %s\n' "$i" > "$1/checks/selftest/cases/vid-$i.sh"; echo "vid-$i.sh" >> "$1/checks/selftest/shipped"; i=$((i + 1)); done
  for f in a b c d e; do printf '#!/bin/sh\necho %s\n' "$f" > "$1/checks/$f.sh"; done; }
# proj <dir> <plugin>: a repository refreshed from the plugin, current
proj() { mkdir -p "$1"; ( cd "$1" && git init -q && echo x > PRD.md && git add PRD.md && git commit -qm init && sh "$2/checks/refresh.sh" > "$T/out" 2>&1 ) || fail "the project at $1 was not refreshed"
  ( cd "$1" && sh "$2/checks/refresh.sh" --check > "$T/out" 2>&1 ) || fail "the refreshed project at $1 is not current"; }
# old <plugin>: the old rule's answer (refresh.sh before call-cost part 3, per file), over the files a project carries
old() { ( cd "$1/checks" && find . -type f | sed 's|^\./||' | LC_ALL=C sort ) | awk -v s="$1/checks/selftest/shipped" 'BEGIN { while ((getline x < s) > 0) S[x] = 1 }
    !(substr($0, 1, 15) == "selftest/cases/" && (substr($0, 16) in S))' | while IFS= read -r f; do
    { git show "HEAD:checks/$f" 2>/dev/null | cmp -s "$1/checks/$f" - && cmp -s "$1/checks/$f" "checks/$f"; } || echo "stale $f"; done; }
# both <scene> <expected stale lines>: the old rule and the new (refresh.sh --check's stale lines) the same, and the one expected
both() { o=$(old "$P"); RC=0; sh "$P/checks/refresh.sh" --check > "$T/out" 2>&1 || RC=$?; n=$(grep '^stale ' "$T/out" || :)
  [ "$o" = "$n" ] || fail "$1: the old rule says [$o], the new [$n]"
  [ "$n" = "$2" ] || fail "$1: [$n], not [$2]"
  if [ -n "$2" ]; then [ "$RC" = 5 ] || fail "$1: --check exit $RC, not 5"; else [ "$RC" = 0 ] && grep -qx 'refresh: current' "$T/out" || fail "$1: --check exit $RC, not current"; fi; }
P=$T/plug; plug "$P" 4 3; proj "$T/p" "$P"; cd "$T/p"; B=$(git rev-parse HEAD)
both 'refreshed' ''
[ ! -e checks/selftest/cases/vid-1.sh ] || fail "the refresh copied ViD's own case vid-1.sh"
# (1) a file changed in the working tree alone
echo '# local' >> checks/a.sh; both 'the working tree alone' 'stale a.sh'; git checkout -q -- checks
# (2) committed differently, the working tree as the plugin's
echo '# old' >> checks/b.sh; git add checks/b.sh; git commit -qm 'an older b.sh'; cp "$P/checks/b.sh" checks/b.sh
both 'committed differently' 'stale b.sh'; git reset -q --hard "$B"
# (3) staged differently, HEAD and the working tree both the plugin's: current (the index is never read)
echo '# staged' >> checks/c.sh; git add checks/c.sh; cp "$P/checks/c.sh" checks/c.sh
[ -n "$(git diff --cached --name-only -- checks/c.sh)" ] || fail 'staged differently: the index holds no difference'
both 'staged differently' ''; git reset -q --hard "$B"
# (4) missing: in the working tree alone; then in HEAD alone
rm checks/d.sh; both 'missing in the working tree' 'stale d.sh'; git checkout -q -- checks
git rm -q checks/e.sh; git commit -qm 'e.sh gone'; cp "$P/checks/e.sh" checks/e.sh
both 'missing in HEAD' 'stale e.sh'; git reset -q --hard "$B"
both 'put back' ''
# a working-tree file swapped for a link to the same bytes is current, as cmp found it; an unreadable one is stale alone
mv checks/a.sh "$T/a-same.sh"; ln -s "$T/a-same.sh" checks/a.sh; both 'a link to the same bytes' ''; rm checks/a.sh; git checkout -q -- checks
if [ "$(id -u)" != 0 ]; then chmod 000 checks/b.sh; both 'an unreadable file' 'stale b.sh'; chmod 644 checks/b.sh; fi
both 'put back again' ''
# a plugin folder whose name holds a backslash: its files are still found, so a project without them is not current
BP="$T/back\\tslash"; plug "$BP" 2 2; mkdir "$T/pb"; ( cd "$T/pb" && git init -q && echo x > PRD.md && git add PRD.md && git commit -qm init
  RC=0; sh "$BP/checks/refresh.sh" --check > "$T/out" 2>&1 || RC=$?; [ "$RC" = 5 ] && grep -qx 'stale a.sh' "$T/out" ) || fail 'a plugin folder named with a backslash: the project without checks/ is called current'
# the process starts, at two sizes: the same, current and --check stale; at most 6 when current
mkdir -p "$T/shim"; RS=$(command -v sh)
for c in git awk sed grep cat sort find cmp head tail tr paste mktemp rm cp mv tar xargs wc dirname basename mkdir date cut uniq comm env expr ls sh; do
  p=$(command -v "$c" 2>/dev/null || true); case "$p" in /*) ;; *) continue ;; esac
  printf '#!/bin/sh\nprintf "%%s\\n" %s >> "$SHIMLOG"\nexec "%s" "$@"\n' "$c" "$p" > "$T/shim/$c"; chmod +x "$T/shim/$c"; done
# count <plugin> <project> <label> [--check]: the refresh's process starts there, into $T/n-<label>
count() { ( cd "$2" && : > "$T/log" && SHIMLOG=$T/log PATH="$T/shim:$PATH" "$RS" "$1/checks/refresh.sh" ${4:-} > "$T/out" 2>&1 ) || :; wc -l < "$T/log" | tr -d ' ' > "$T/n-$3"; sort "$T/log" | uniq -c > "$T/w-$3"; }
for z in 1 2; do
  case $z in 1) plug "$T/s$z" 10 5 ;; *) plug "$T/s$z" 100 50 ;; esac; proj "$T/q$z" "$T/s$z"
  count "$T/s$z" "$T/q$z" "cur$z"; grep -qx 'refresh: current' "$T/out" || fail "size $z: not current"
  echo '# local' >> "$T/q$z/checks/a.sh"; count "$T/s$z" "$T/q$z" "chk$z" --check; grep -qx 'stale a.sh' "$T/out" || fail "size $z: a.sh not stale"; done
for k in cur chk; do [ "$(cat "$T/n-${k}1")" = "$(cat "$T/n-${k}2")" ] || {
  echo "the $k counts by program, small then large:" > "$T/out"; cat "$T/w-${k}1" "$T/w-${k}2" >> "$T/out"
  fail "the refresh ($k) starts $(cat "$T/n-${k}1") processes with 10 files and $(cat "$T/n-${k}2") with 100: it grows with the file count"; }; done
[ "$(cat "$T/n-cur2")" -le 6 ] || { cp "$T/w-cur2" "$T/out"; fail "a current refresh starts $(cat "$T/n-cur2") processes, more than 6"; }
echo "refresh-one-pass: ok ($(cat "$T/n-cur1") processes current, $(cat "$T/n-chk1") --check stale, at both sizes)"
