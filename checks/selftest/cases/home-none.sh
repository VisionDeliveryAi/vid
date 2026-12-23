#!/bin/sh
# Purpose: selftest case — a project with no spec-home: is as before (SPEC-ON-GITHUB R8), in GitHub auto and manual, with separate repositories and
# with one. Its saves hold the packed copy and home.head and no file of a home's, reuse the packed copy while nothing changed, and make 1 gh call,
# 1 read and 1 push of the records (GitHub auto one more push, its console); its restores bring the project from the packed copy, a folder ahead
# left as it is, one beside refused; home-save says and does nothing. home-place names where the records are, with no call. With HOME_BASE naming an
# older ViD's checks/, each act is run by both on the same state, and what they print, the records' files and the folder are compared byte for byte. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "home-none: ${m:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
m=
hm_checks
# act <folder> <github.sh's arguments>: run; with HOME_BASE by the older one first, on a copy of the same state, and the two compared
tree() { ( cd "$1" && find . -type f ! -path './.git/*' ! -path './.vid/code/*' ! -path './.vid/spec.git/*' ! -path './.vid/replaced/*' ! -name home.bundle ! -name plan.cache ! -name lock-at ! -name state-at ! -name console.json ! -name console-at ! -name metrics-events ! -name log | sort | while read -r f; do cksum "$f"; done; git rev-parse HEAD; git for-each-ref ); }
said() { sed -E 's/[0-9a-f]{40}/<commit>/g; s/[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:-]*Z(-[0-9]*)?/<time>/g; s#/[^ ]*/tmp\.[A-Za-z0-9.]*#<tmp>#g' "$1"; }
snap() { tree "$1" > "$2.tree"; said "$T/out" > "$2.said"; echo "$RC" > "$2.rc"; said "$T/gh/log" > "$2.log"; cut -d' ' -f1-3 "$T/gh/writes" > "$2.writes"; git --git-dir="$(rr_at $STR)" ls-tree -r vid-state/records | grep -v '	home.bundle$\|	metrics-events$' > "$2.rec"; git --git-dir="$(rr_at $STR)" show vid-state/records:home.bundle > "$2.bun" 2>/dev/null && git bundle list-heads "$2.bun" > "$2.heads"; rm -f "$2.bun"; }
act() { D=$1; shift; cd "$D"; hm_zero
  if [ -n "${HOME_BASE:-}" ]; then rm -rf "$T/keep"; mkdir "$T/keep"; cp -Rp "$D" "$T/keep/p"; cp -Rp "$T/gh" "$T/keep/gh"; RC=0; sh "$HOME_BASE/github.sh" "$@" > "$T/out" 2>&1 || RC=$?; snap "$D" "$T/old"
    cd "$T"; rm -rf "$D" "$T/gh"; cp -Rp "$T/keep/p" "$D"; cp -Rp "$T/keep/gh" "$T/gh"; cd "$D"; hm_zero; G "$@"; snap "$D" "$T/new"
    for x in tree said rc log writes rec heads; do cmp -s "$T/old.$x" "$T/new.$x" || { diff "$T/old.$x" "$T/new.$x" >&2 || :; fail "$1: not as the older ViD's ($x)"; }; done
  else G "$@"; fi; }
for m in 'auto separate' 'auto one' 'manual separate' 'manual one'; do cd "$T"; rm -rf "$T/a" "$T/b" "$T/c" "$T/gh/repos"; hm_project "$T/a" ${m% *} ${m#* }
  F=$(git --git-dir="$(rr_at $STR)" ls-tree -r --name-only vid-state/records); printf '%s\n' "$F" | grep -qx home.bundle && ! printf '%s\n' "$F" | grep -q 'home-first\|in-charge\|home-at' && [ ! -e .vid/home-at ] || fail 'the first save is not as before'
  hm_zero; G home-place; [ "$RC" = 0 ] && [ ! -s "$T/gh/log" ] && [ "$(cat "$T/out")" = "the spec is kept with ViD's private records in $STR, where whoever writes the spec would read those too. To give it a home of its own, name a private repository (for example owner/code-vid-home)." ] || fail 'home-place is not its one line'
  G home-save; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/gh/log" ] || fail 'home-save did something'
  hm_edit one; hm_ref applied/1 'taken over'; act "$T/a" state-save; [ "$RC" = 0 ] && grep -qx "ViD github: the records saved to $STR" "$T/out" || fail 'the save was refused'
  [ "$(grep -c '^gh repo view' "$T/gh/log")" = 1 ] && [ "$(grep -c "$STR push refs/heads/vid-state/records" "$T/gh/writes")" = 1 ] && ! grep -v "^$STR push refs/heads/vid-state/" "$T/gh/writes" > /dev/null || { cat "$T/gh/log" "$T/gh/writes" >&2; fail 'the save made other calls'; }
  B=$(git --git-dir="$(rr_at $STR)" rev-parse vid-state/records:home.bundle); echo b >> .vid/tell/ana.md; act "$T/a" state-save; [ "$(git --git-dir="$(rr_at $STR)" rev-parse vid-state/records:home.bundle)" = "$B" ] || fail 'the packed copy was not reused'
  act "$T/a" state-save; grep -qx 'ViD github: the records are as saved' "$T/out" || fail 'a save with nothing new was not told so'
  mkdir "$T/b"; act "$T/b" state-restore $STR; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD refs/vid/applied/1)" = "$(git -C "$T/a" rev-parse HEAD refs/vid/applied/1)" ] && [ ! -e .vid/home-at ] || fail 'the restore is not as before'
  act "$T/b" state-restore; grep -q 'the records are current' "$T/out" || fail 'a current folder was restored'
  cp -R "$T/b" "$T/c"; cd "$T/a"; echo c >> .vid/tell/ana.md; act "$T/a" state-save; cd "$T/c"; hm_edit ahead; H=$(git rev-parse HEAD); act "$T/c" state-restore; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD)" = "$H" ] || fail 'a folder ahead is not left as it is'
  cd "$T/a"; hm_edit two; act "$T/a" state-save; cd "$T/b"; act "$T/b" state-restore; [ "$RC" = 0 ] && [ "$(git rev-parse HEAD)" = "$(git -C "$T/a" rev-parse HEAD)" ] || fail 'a folder behind did not catch up'
  cd "$T/c"; act "$T/c" state-restore; [ "$RC" = 1 ] && grep -q 'the project is not behind the saved one' "$T/out" && [ "$(git rev-parse HEAD)" = "$H" ] || fail 'a folder beside was not refused as before'; done
echo 'home-none: ok'
