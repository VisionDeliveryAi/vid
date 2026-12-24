#!/bin/sh
# Purpose: selftest case — a spec folder opened (SPEC-ON-GITHUB part 2, R9): the home's main, in GitHub manual's form, the closed stages as the delivery's, the login kept, no copy, no hook,
# no lock and no word of being in charge, and nothing on GitHub changed. Refused, the folder left empty: not empty, a public home, nobody in charge, a file
# with no number, a number two apart either way, no such repository, one that holds no spec; a number one apart opens. Read again, change-who says who is in charge,
# the number and main, brings main's new commit, and refuses once the numbers are too far apart. Env: CHECKS.
# selftest-reads: the files checks/lib.sh — the number of the contract between the spec side and the planner
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-open: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
ch_project auto; echo 'stage-closed 1 | at=2026-12-01' >> .vid/tw/handed; G state-save; [ "$RC" = 0 ] || fail 'not saved'; all() { hm_ls | cksum; hm_ls "$STR" | cksum; }; A=$(all); SC=$(sed -n 's/^SPECCONTRACT=\([0-9]*\).*/\1/p' "$CHECKS/lib.sh")
hm_zero; ch_open "$T/w" ben; [ "$(git rev-parse HEAD)" = "$(hm_h)" ] && [ "$(git symbolic-ref --short HEAD)" = main ] && [ -z "$(git status --porcelain)" ] || fail 'not the home'"'"'s main'
[ "$(cat .vid/RUN-STATE.md)" = 'mode: tickets' ] && grep -q 'key=github-mode value="manual"' .vid/plan/setup || fail 'not in GitHub manual'"'"'s form'; printf 'home: %s\naddress: %s\nlogin: ben\nspec-contract: %s\nin-charge toy since=2026-11-19T09:00:00Z by=toy\n' "$HOM" "$HOMR" "$SC" | cmp -s - .vid/spec-folder || fail "spec-folder is other: $(cat .vid/spec-folder)"
grep -q '^stage-closed 1 ' .vid/tw/handed && [ "$(git config vid.login)" = ben ] && [ -z "$(git config vid.copy || :)$(git config core.hooksPath || :)$(git remote)" ] || fail 'the stage, the login, a copy, the hooks or a remote is wrong'
[ -z "$(find .vid -name 'in-charge*' -o -name 'lock*' -o -name state-at -o -name home-at)" ] || fail 'it holds what is the delivery'"'"'s'; [ "$(all)" = "$A" ] && [ ! -s "$T/gh/writes" ] || fail 'something on GitHub changed'
no() { cd "$T"; rm -rf e; mkdir e; cd e; G change-open "${3:-$HOM}"; [ "$RC" = 1 ] && grep -q "$2" "$T/out" && [ -z "$(ls -A)" ] || fail "$1: not refused as '$2', or not left empty (exit $RC)"; }
put_() { rm -rf "$T/o"; git init -q "$T/o"; cp "$1" "$T/o/in-charge"; ( cd "$T/o"; git add in-charge; git commit -qm x; git push -qf "$HOMR" HEAD:vid/in-charge ); }
G change-open $HOM; [ "$RC" = 1 ] && [ -f .vid/spec-folder ] || fail 'a folder that is not empty was opened'
echo false > "$(dirname "$HOMR")/private"; no 'a public home' 'is not a private repository'; echo true > "$(dirname "$HOMR")/private"; no 'no such repository' 'could not be read' owner/nowhere; gh repo create owner/empty --private > /dev/null; no 'one with no spec' 'holds no spec' owner/empty
git --git-dir="$HOMR" show vid/in-charge:in-charge > "$T/f0"
grep -v '^spec-contract' "$T/f0" > "$T/f"; put_ "$T/f"; no 'no number' "the delivery's ViD cannot take changes yet; it is updated first"
n_() { sed "s/^spec-contract: .*/spec-contract: $1/" "$T/f0" > "$T/f"; put_ "$T/f"; }
n_ $((SC + 2)); no 'a newer planner' 'update the plugin'; [ $((SC - 2)) -lt 0 ] || { n_ $((SC - 2)); no 'an older planner' "the delivery's ViD is updated first"; }
n_ $((SC + 1)); cd "$T"; rm -rf e; mkdir e; cd e; G change-open $HOM; [ "$RC" = 0 ] && grep -q "^spec-contract: $((SC + 1))$" .vid/spec-folder || fail 'one apart does not open'
git --git-dir="$HOMR" update-ref -d refs/heads/vid/in-charge; no 'nobody in charge' 'nobody is in charge'; put_ "$T/f0"
# read again
ch_p; hm_edit 'one more'; echo 'stage-closed 2 | at=2026-12-02' >> .vid/tw/handed; G state-save; cd "$T/w"; H0=$(git rev-parse HEAD); as ben G change-who; [ "$RC" = 0 ] && printf 'in-charge toy\nspec-contract %s\nmain %s\n' "$SC" "$(hm_h)" | cmp -s - "$T/out" || fail "change-who (exit $RC)"
[ "$(git rev-parse HEAD)" = "$H0" ] && [ "$(git rev-parse refs/spec-home/main)" = "$(hm_h)" ] && grep -q '^stage-closed 2 ' .vid/tw/handed && [ "$(grep -c '^stage-closed 1 ' .vid/tw/handed)" = 1 ] || fail 'main or the closed stages were not brought'
git --git-dir="$HOMR" show vid/in-charge:in-charge > "$T/f0"; n_ $((SC + 2)); as ben G change-who; [ "$RC" = 1 ] && grep -q 'update the plugin' "$T/out" || fail 'too far apart later is not refused'
