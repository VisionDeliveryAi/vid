#!/bin/sh
# Purpose: selftest case — the cases ViD published and later removed, which checks/selftest/retired names with each published form,
# leave a project at its refresh (0.26.12.10.1). A plugin of its own is made, its retired list naming two cases, and a project an
# older ViD refreshed: an unchanged one, of either form, is named in one `retired <n>` line, makes --check exit 5, and goes without a yes;
# a case the project made itself under a retired name is kept, current, also where ViD's own was there once and was deleted; one the project
# edited is listed and waits for the yes (exit 3), by the `edited` line too when the edit is older than the last refresh; one in HEAD
# alone goes with the yes, and one put there by hand and never committed goes with it, no commit made. Env: CHECKS.
# selftest-reads: its fixture alone — reads only the plugin and the projects it makes in its scratch folder
set -eu
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "refresh-retired: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@b GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@b GIT_CONFIG_GLOBAL=/dev/null
P=$T/plug; mkdir -p "$P/checks/selftest/cases"
cp "$CHECKS/refresh.sh" "$CHECKS/lib.sh" "$CHECKS/local-changes.sh" "$CHECKS/records-version" "$P/checks/"
printf '#!/bin/sh\necho kept\n' > "$P/checks/selftest/cases/vid-now.sh"; echo vid-now.sh > "$P/checks/selftest/shipped"
printf 'form one\n' > "$T/f1"; printf 'form two\n' > "$T/f2"; printf 'another\n' > "$T/f3"
{ echo '# Purpose: the retired cases.'; echo "old-a.sh $(git hash-object "$T/f1")"; echo "old-a.sh $(git hash-object "$T/f2")"; echo "old-b.sh $(git hash-object "$T/f3")"; } > "$P/checks/selftest/retired"
C=checks/selftest/cases
rf() { RC=0; sh "$P/checks/refresh.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
save() { git add -A; git commit -qm "$1"; }
# proj <name>: a project current with the plugin, a case of its own in it
proj() { mkdir "$T/$1"; cd "$T/$1"; git init -q; echo x > PRD.md; save init; rf; [ "$RC" = 0 ] || fail "$1: not refreshed"; mkdir -p $C; echo own > $C/own.sh; save 'Refresh checks/ to VID 1'; }
named() { grep -q "^retired $1 case(s) ViD published and has since removed, in checks/selftest/cases/: $2 — the refresh removes them\$" "$T/out"; }
gone() { [ ! -e "$C/$1" ] && ! git cat-file -e "HEAD:$C/$1" 2>/dev/null; }
proj p; cp "$T/f1" $C/old-a.sh; cp "$T/f3" $C/old-b.sh; save 'Refresh checks/ to VID 2'
rf --check; [ "$RC" = 5 ] && named 2 'old-a.sh old-b.sh' || fail "unchanged, --check: exit $RC, or not named"
rf; [ "$RC" = 0 ] && named 2 'old-a.sh old-b.sh' && grep -q '^refresh: refreshed ' "$T/out" || fail "unchanged: exit $RC, or not named"
gone old-a.sh && gone old-b.sh || fail 'unchanged: left in the project'
[ "$(cat $C/own.sh)" = own ] || fail "the project's own case was removed"
rf; [ "$RC" = 0 ] && grep -qx 'refresh: current' "$T/out" || fail 'unchanged: then not current'
cp "$T/f2" $C/old-a.sh; save 'Refresh checks/ to VID 3'; rf; [ "$RC" = 0 ] && named 1 old-a.sh && gone old-a.sh || fail "the other published form: exit $RC, or left"
# the project's own under a retired name, after ViD's was deleted there, and in a project ViD's never reached
echo mine > $C/old-a.sh; save 'a case of ours'; rf --check; [ "$RC" = 0 ] && [ "$(cat $C/old-a.sh)" = mine ] || fail "the project's own after ViD's was deleted: exit $RC, or changed"
proj q; echo mine > $C/old-b.sh; save 'a case of ours'; rf; [ "$RC" = 0 ] && grep -qx 'refresh: current' "$T/out" && [ "$(cat $C/old-b.sh)" = mine ] || fail "the project's own under a retired name: exit $RC, or changed"
cp "$T/f1" $C/old-a.sh; save 'Refresh checks/ to VID 2'; rf; [ "$RC" = 0 ] && named 1 old-a.sh && gone old-a.sh && [ "$(cat $C/old-b.sh)" = mine ] || fail "the project's own beside a retired one: exit $RC, or the wrong one removed"
# edited by the project: since the last refresh, then before it
proj e; cp "$T/f1" $C/old-a.sh; save 'Refresh checks/ to VID 2'; echo edit >> $C/old-a.sh; save 'our edit'; H=$(git rev-parse HEAD)
rf; [ "$RC" = 3 ] && grep -q '^commit .* our edit$' "$T/out" && grep -qx "edited $C/old-a.sh" "$T/out" || fail "edited: exit $RC, or not listed"
[ -f $C/old-a.sh ] && [ "$(git rev-parse HEAD)" = "$H" ] || fail 'edited: removed before the yes'
git commit -q --allow-empty -m 'Refresh checks/ to VID 3'; echo x > $C/x; save 'Refresh checks/ to VID 3'
rf; [ "$RC" = 3 ] && grep -qx "edited $C/old-a.sh" "$T/out" && ! grep -q '^commit ' "$T/out" || fail "edited before the last refresh: exit $RC, or not listed"
rf --yes; [ "$RC" = 0 ] && gone old-a.sh && [ -f $C/x ] || fail "edited, --yes: exit $RC, or left"
# brought in by a merge commit itself, then edited
proj m; M=$(git rev-parse --abbrev-ref HEAD); git checkout -q -b side; echo s > s; save side; git checkout -q "$M"; echo t > t; save main
git merge -q --no-ff --no-commit side > /dev/null 2>&1; cp "$T/f1" $C/old-a.sh; save 'a merge'; git commit -q --allow-empty -m 'Refresh checks/ to VID 3'; echo edit >> $C/old-a.sh; save 'our edit'
rf; [ "$RC" = 3 ] && grep -qx "edited $C/old-a.sh" "$T/out" || fail "brought in by a merge, edited: exit $RC, or not listed"
rf --yes; [ "$RC" = 0 ] && gone old-a.sh || fail "brought in by a merge, edited, --yes: exit $RC, or left"
cd "$T/e"
# in HEAD alone, and by hand, never committed
cp "$T/f1" $C/old-a.sh; save 'Refresh checks/ to VID 4'; rm $C/old-a.sh; rf; [ "$RC" = 3 ] || fail "in HEAD alone: exit $RC, not 3"
rf --yes; [ "$RC" = 0 ] && gone old-a.sh && [ -z "$(git status --porcelain)" ] || fail "in HEAD alone, --yes: exit $RC, or left"
cp "$T/f1" $C/old-a.sh; H=$(git rev-parse HEAD); rf; [ "$RC" = 3 ] && [ -f $C/old-a.sh ] || fail "by hand: exit $RC, or removed before the yes"
rf --yes; [ "$RC" = 0 ] && gone old-a.sh && [ "$(git rev-parse HEAD)" = "$H" ] || fail "by hand, --yes: exit $RC, or left"
echo 'refresh-retired: ok'
