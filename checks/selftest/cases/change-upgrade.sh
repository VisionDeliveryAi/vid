#!/bin/sh
# Purpose: selftest case — a project with a home updated to the version that takes changes (SPEC-ON-GITHUB part 2, section 10). Before, its file of who is in charge has no number, and no spec
# folder opens: `it is updated first`. The first save after moves that file and nothing else on GitHub, and asks nothing; then a folder opens, and a change handed in is
# read. The older ViD goes on once more: its save writes the file without the lines, no folder opens, and the change waits for the next session of this version. Taken over on another
# machine after a save of the older one, the project is restored and the file names the new person, with the number.
# The older ViD is this script with the two lines taken out. Env: CHECKS.
# selftest-reads: the files checks/github.sh — copied into its scratch folder as the older ViD's stand-in
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); T0=$T; trap 'rm -rf "$T0"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-upgrade: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'
NEW=$CHECKS; mkdir "$T/old"; cp -R "$CHECKS/." "$T/old/"; rm "$T/old/change.sh"; sed '/^hwho() {/s/; echo "spec-contract: .*"; }/; }/' "$NEW/github.sh" > "$T/old/github.sh"; ! cmp -s "$T/old/github.sh" "$NEW/github.sh" || fail 'no stand-in for the older ViD'
CHECKS=$T/old; ch_project auto; ff() { git --git-dir="$HOMR" show vid/in-charge:in-charge; }; ! ff | grep -q '^spec-contract' || fail 'the older one writes the number'; CHECKS=$NEW
shut() { rm -rf "$T/e"; mkdir "$T/e"; cd "$T/e"; G change-open $HOM; [ "$RC" = 1 ] && grep -q "the delivery's ViD cannot take changes yet; it is updated first" "$T/out" && [ -z "$(ls -A)" ] || fail "$1: a spec folder opens (exit $RC)"; ch_p; }
shut 'before the update'; hm_ls | grep -v ' vid/in-charge$' > "$T/l0"; G state-save; [ "$RC" = 0 ] && ! grep -q '?' "$T/out" || fail 'the first save asks, or fails'; hm_ls | grep -v ' vid/in-charge$' | cmp -s - "$T/l0" && ff | grep -q '^spec-contract: ' || fail 'the update moved more than the file, or not that'
ch_open "$T/w" ben; ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"; CH hand-in $DN; [ "$RC" = 0 ] || fail 'not handed in'; ch_p; echo 'stage-closed 1 | at=2026-12-01' >> .vid/tw/handed; hm_edit 'the older one goes on'; CHECKS=$T/old; G state-save; CHECKS=$NEW; [ "$RC" = 0 ] || fail 'the older one cannot save'; ! ff | grep -q '^spec-contract' || fail 'the older one keeps the number'; shut 'the older one again'
CH read; [ "$(cat "$T/out")" = 'change-due 1' ] || fail 'the change that waited is not found'; G state-save; ff | grep -q '^stages-closed: 1$' || fail 'the next session does not write the file'
# the delivery taken over on another machine by this version, after a save of the older one: restored with no word but its own, and the file then holds every line of it, the new one and the number
hm_edit 'the older one, last'; CHECKS=$T/old; G state-save; [ "$RC" = 0 ] || fail 'the older one cannot save again'; G lock-free; CHECKS=$NEW; ff > "$T/f0"; mkdir "$T/m"; cd "$T/m"; FAKE_GH_LOGIN=ben; export FAKE_GH_LOGIN
G state-restore "$STR"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "ViD github: the records restored from $STR" ] || fail 'the restore over an older file fails, or says something else'; G in-charge; grep -q '^other toy ' "$T/out" || fail 'who is in charge is not read from the older one'
G lock-take s9; G in-charge --take 'I go on with it'; [ "$RC" = 0 ] && G state-save && [ "$RC" = 0 ] || fail 'the delivery was not taken over'; ff > "$T/f1"; ! grep '^in-charge ' "$T/f0" | grep -vxFf "$T/f1" && grep '^in-charge ' "$T/f1" | tail -n 1 | grep -q '^in-charge ben ' && grep -qx "state-repo: $STR" "$T/f1" && grep -q '^spec-contract: ' "$T/f1" || fail 'the home does not say who took it over'
