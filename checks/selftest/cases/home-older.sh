#!/bin/sh
# Purpose: selftest case — an older ViD saves after the home is named (SPEC-ON-GITHUB R8). It leaves the home and writes a packed copy, an empty one when the
# spec did not change. Then a save by this ViD goes on in the same folder, and a restore in another folder takes the project, from the packed
# copy where the home lacks the commit; the next save fills the home and drops the packed copy. The older ViD is this script with no home known to it,
# whose save is the one of a project with none (home-none); or, with HOME_OLD naming an older ViD's checks/, that one. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/'s scripts into its scratch folder, for the older ViD's stand-in
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "home-older: ${m:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
m=
hm_checks; if [ -z "${HOME_OLD:-}" ]; then mkdir "$T/oldck"; cp "$CHECKS"/*.* "$T/oldck/"; cp -R "$CHECKS/lib" "$T/oldck/"; mv "$T/oldck/github.sh" "$T/gh.sh"; sed 's/^homeof() {/homeof() { HM=""; return 1;/' "$T/gh.sh" > "$T/oldck/github.sh"; ! cmp -s "$T/oldck/github.sh" "$T/gh.sh" || fail 'no stand-in for the older ViD'; HOME_OLD=$T/oldck; fi
old() { RC=0; sh "$HOME_OLD/github.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the older ViD's $1 failed"; }
size() { git --git-dir="$(rr_at $STR)" cat-file -s vid-state/records:home.bundle 2>/dev/null || echo none; }
hm_project "$T/a"; hm_ref export 'an export'; hm_home; [ "$(size)" = none ] || fail 'the save to the home holds a packed copy'
# the spec unchanged
echo a >> .vid/tell/ana.md; old state-save; [ "$(size)" = 0 ] || fail "the older ViD's save with no change is not the empty packed copy ($(size))"
mkdir "$T/b"; cd "$T/b"; G state-restore $STR; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD)" = "$(git -C "$T/a" rev-parse HEAD)" ] || fail 'a restore after it was refused'
cd "$T/a"; hm_zero; G state-save; [ "$RC" = 0 ] && [ "$(size)" = none ] && [ "$(hm_calls)" = 0 ] || fail 'the next save kept the empty packed copy, or called the home'
# the spec changed
hm_edit one; hm_ref export 'the next export'; O=$(hm_h); old state-save; [ "$(size)" -gt 0 ] && [ "$(hm_h)" = "$O" ] || fail 'the older ViD left no packed copy, or changed the home'
mkdir "$T/c"; cd "$T/c"; G state-restore $STR; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD)" = "$(git -C "$T/a" rev-parse HEAD)" ] && [ "$(git rev-parse refs/vid/export)" = "$(git -C "$T/a" rev-parse refs/vid/export)" ] || fail 'the project did not come from the packed copy'
cd "$T/b"; G state-restore; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD)" = "$(git -C "$T/a" rev-parse HEAD)" ] || fail 'a folder behind was not brought forward from the packed copy'
cd "$T/c"; G lock-take s1; G state-save; [ "$RC" = 0 ] && [ "$(size)" = none ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] && [ "$(hm_h vid/export)" = "$(git rev-parse refs/vid/export)" ] && ! hm_ls | grep -q vid-kept/ || fail 'the next save did not fill the home and drop the packed copy'
cd "$T/a"; G state-restore; [ "$RC" = 0 ] || fail 'the first folder could not go on'; hm_edit two; old state-save; G state-save; [ "$RC" = 0 ] && [ "$(size)" = none ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] || fail 'the same folder did not go on after the older ViD'
echo 'home-older: ok'
