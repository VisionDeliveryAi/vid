#!/bin/sh
# Purpose: selftest case — the one refresh (v0.26.10.26.7, R1, W-1), checks/refresh.sh. A folder with no checks/ is refreshed and its
# commit holds checks/ alone; a second run says current. A committed checks/ whose records version is this one's but whose files differ
# is not current, and is refreshed. A local edit committed since the last refresh is listed and waits for the yes (exit 3, nothing
# copied); --yes copies. A project's own added case is never compared, listed or removed. BL-B6 (B-22): `--check` on a current
# project prints `refresh: current`, exit 0; on a stale one it prints the stale paths, exits 5 and leaves checks/, the index and
# HEAD as they were; a project whose HEAD matches the plugin but whose working tree holds an older file is stale to both forms,
# and the refresh, its yes given to the listed edit, leaves that file as the plugin's. Env: CHECKS.
# selftest-reads: its fixture alone — reads checks/ to compare what refresh copied into its scratch project
# selftest-reads: the files checks/records-version, checks/land.sh, checks/queue.sh — the files it reads by name, against their copies
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "refresh: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b
RF=$CHECKS/refresh.sh; [ -f "$RF" ] || fail 'no checks/refresh.sh'
rf() { RC=0; sh "$RF" "$@" > "$T/out" 2>&1 || RC=$?; }
# the plugin's files a project carries: all but ViD's own cases, the files of selftest/cases/ that selftest/shipped names (call-cost §6.1)
same() { ( cd "$CHECKS" && find . -type f ) | awk -v s="$CHECKS/selftest/shipped" 'BEGIN { while ((getline x < s) > 0) S[x] = 1 }
  !(substr($0, 1, 17) == "./selftest/cases/" && (substr($0, 18) in S))' | while IFS= read -r f; do cmp -s "$CHECKS/$f" "checks/$f" || { echo "$f"; break; }; done; }
# no checks/ at all
mkdir "$T/p1"; cd "$T/p1"; git init -q; echo x > PRD.md; git add PRD.md; git commit -qm init
mkdir -p "$T/hk"; cp "$CHECKS/hooks/commit-msg" "$T/hk/commit-msg"; chmod +x "$T/hk/commit-msg"; git config core.hooksPath "$T/hk"   # ViD's commit-msg court, as in a project
rf; [ "$RC" = 0 ] || fail "no checks/: exit $RC"; grep -q '^refresh: refreshed ' "$T/out" || fail 'no checks/: not refreshed'
[ -z "$(same)" ] || fail "no checks/: $(same) differs after the refresh"
git log -1 --format=%s | grep -q '^Refresh checks/ to VID ' || fail "the subject: $(git log -1 --format=%s)"
[ -z "$(git show --name-only --format= HEAD | grep -v '^checks/')" ] || fail 'the refresh commit holds more than checks/'
[ -f checks/planner.sh ] && [ -f checks/records-version ] || fail 'the planner is not there to plan with'
rf; [ "$RC" = 0 ] && grep -qx 'refresh: current' "$T/out" || fail 'a refreshed checks/ is not current'
# a stale checks/ at the same records version
mkdir "$T/p2"; cd "$T/p2"; git init -q; mkdir checks; ( cd "$CHECKS" && tar cf - . ) | ( cd checks && tar xf - )
printf '#!/bin/sh\necho "ViD land: unknown"; exit 2\n' > checks/land.sh; git add -A; git commit -qm init
[ "$(grep '^records: ' checks/records-version)" = "$(grep '^records: ' "$CHECKS/records-version")" ] || fail 'the stale copy is not at the plugin records version'
rf; [ "$RC" = 0 ] || fail "stale: exit $RC"; grep -qx 'stale land.sh' "$T/out" || fail 'stale: land.sh not named'
grep -q '^refresh: refreshed ' "$T/out" || fail 'stale: not refreshed'; cmp -s checks/land.sh "$CHECKS/land.sh" || fail 'stale: land.sh not copied'
mkdir -p .vid; printf 'mode: tickets\n' > .vid/RUN-STATE.md; : > INVENTORY.md; RC=0; sh checks/land.sh draft --review "$T/none" > "$T/out" 2>&1 || RC=$?   # the refreshed land.sh knows --review (R5)
grep -q 'unknown' "$T/out" && fail 'the refreshed land.sh does not know --review'; grep -q -- "--review $T/none: no review output there" "$T/out" || fail "land.sh draft --review: $(cat "$T/out")"; rm -rf .vid INVENTORY.md
# a local edit since the last refresh, and the project's own case
mkdir -p checks/selftest/cases; echo 'echo own' > checks/selftest/cases/zz-own-case.sh; echo '# local' >> checks/queue.sh
git add -A; git commit -qm 'a local edit'; H=$(git rev-parse HEAD)
rf; [ "$RC" = 3 ] || fail "a local edit: exit $RC, not 3"; grep -q "^refresh: waits for the owner's yes" "$T/out" || fail 'a local edit: no wait'
grep -q '^commit [0-9a-f]* a local edit$' "$T/out" || fail 'a local edit: not listed'; grep -q 'zz-own-case' "$T/out" && fail 'the own case is compared'
[ "$(git rev-parse HEAD)" = "$H" ] && tail -n 1 checks/queue.sh | grep -qx '# local' || fail 'a local edit: copied before the yes'
rf --yes; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" || fail "--yes: not refreshed ($RC)"
cmp -s checks/queue.sh "$CHECKS/queue.sh" || fail '--yes: queue.sh not copied'; [ -f checks/selftest/cases/zz-own-case.sh ] || fail 'the own case was removed'
rf; grep -qx 'refresh: current' "$T/out" || fail 'with the own case kept, not current'
# a refused commit: the copy is left uncommitted and unstaged, and the next run still sees it as not committed (8.1b's real test)
mkdir "$T/p3"; cd "$T/p3"; git init -q; echo x > PRD.md; git add PRD.md; git commit -qm init
mkdir -p "$T/hk3"; printf '#!/bin/sh\necho "a stub court refuses" >&2; exit 1\n' > "$T/hk3/commit-msg"; chmod +x "$T/hk3/commit-msg"; git config core.hooksPath "$T/hk3"
rf; [ "$RC" = 4 ] && grep -q '^refresh: the commit was refused' "$T/out" || fail "a refused commit: exit $RC"; [ -z "$(git diff --cached --name-only)" ] && [ ! -e checks ] && [ -z "$(git status --porcelain)" ] || fail 'the refused copy was left in the tree'
git config core.hooksPath "$T/hk"; rf; [ "$RC" = 0 ] && grep -q '^refresh: refreshed ' "$T/out" || fail "after a refused commit, the next run: $(tail -n 1 "$T/out") ($RC)"
git log -1 --format=%B | grep -qx 'REQs: none' && git log -1 --format=%B | grep -qx 'Seams: none' && git log -1 --format=%B | grep -q '^Decisions: none' || fail "the refresh commit's template: $(git log -1 --format=%B)"
# --check (BL-B6, B-22): read-only; current says so, stale names the files, exits 5 and changes nothing
cd "$T/p1"; rf --check; [ "$RC" = 0 ] && grep -qx 'refresh: current' "$T/out" || fail "--check on a current project: exit $RC"
printf '#!/bin/sh\necho old\n' > checks/land.sh; git add checks/land.sh; git -c core.hooksPath=/dev/null commit -qm 'an older land.sh'
H=$(git rev-parse HEAD); IX=$(git write-tree); WT=$(git status --porcelain)
rf --check; [ "$RC" = 5 ] || fail "--check on a stale project: exit $RC, not 5"; grep -qx 'stale land.sh' "$T/out" || fail '--check: land.sh not named'
tail -n 1 "$T/out" | grep -q "^refresh: the project's checks/ differs from the installed plugin's" || fail "--check: the last line is $(tail -n 1 "$T/out")"
[ "$(git rev-parse HEAD)" = "$H" ] && [ "$(git write-tree)" = "$IX" ] && [ "$(git status --porcelain)" = "$WT" ] || fail '--check changed HEAD, the index or the tree'
grep -qx 'echo old' checks/land.sh || fail '--check copied land.sh'
git reset -q --hard HEAD~1; rf --check; [ "$RC" = 0 ] || fail "--check after the reset: exit $RC"
# HEAD matches the plugin, the working tree holds an older file: stale to both forms; the refresh, on its yes, puts it back
printf '#!/bin/sh\necho old\n' > checks/land.sh; H=$(git rev-parse HEAD)
rf --check; [ "$RC" = 5 ] && grep -qx 'stale land.sh' "$T/out" || fail "--check on a working-tree-only difference: exit $RC"
rf; [ "$RC" = 3 ] || fail "a working-tree-only difference: exit $RC, not 3"; grep -q '^uncommitted .*checks/land.sh' "$T/out" || fail 'the working-tree edit is not listed'
grep -qx 'echo old' checks/land.sh || fail 'the edit was overwritten before the yes'
rf --yes; [ "$RC" = 0 ] || fail "--yes on a working-tree-only difference: exit $RC"; cmp -s checks/land.sh "$CHECKS/land.sh" || fail '--yes left the older land.sh'
[ "$(git rev-parse HEAD)" = "$H" ] && [ -z "$(git status --porcelain)" ] || fail 'the working-tree repair left a change or a commit'
rf --check; [ "$RC" = 0 ] || fail "--check after the repair: exit $RC"
echo 'refresh: ok'
