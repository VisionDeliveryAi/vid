#!/bin/sh
# Purpose: selftest case — the spec's home named and made (SPEC-ON-GITHUB R1). spec-home: is asked before the plan is approved, is <owner>/<name>, and none of
# the code's, the spec copy's and ViD's records' repositories, whatever the letter case and whichever is named second; the records' move refuses its name
# before anything is written. home-setup makes it private, its first branch main, then says who is in charge; its line in .vid/tw/log is its last, so a
# call whose home was named in the middle still saves as before. Refused: a public one, one holding others' content, one
# someone else opened, their file kept, and taken once it is taken over; used: one holding this project's earlier commits, and, its line not yet written, one
# its own state repository's name is on. Once the spec was saved there another name is refused. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "home-setup-names: ${m:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
m=
hm_checks; hm_project "$T/a" auto separate not; no() { [ "$RC" != 0 ] && grep -q "$2" "$T/out" || fail "$1: not refused as '$2' (exit $RC)"; }
set_() { RC=0; sh "$CHECKS/planner.sh" setup "$@" --words 'yes' > "$T/out" 2>&1 || RC=$?; }
grep -v 'key=spec-home ' .vid/plan/setup > "$T/s"; cat "$T/s" > .vid/plan/setup
RC=0; sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || RC=$?; grep -q 'spec-home' "$T/out" || fail 'a plan not approved yet is not asked for spec-home'
set_ spec-home nope; no 'a name that is none' 'is not owner/name'; set_ spec-home 'not yet'; no 'not yet' 'is not owner/name'
for r in owner/code owner/code-spec "$STR"; do for n in "$r" "$(printf %s "$r" | tr a-z A-Z)"; do set_ spec-home "$n"; no "spec-home $n" "the spec's home is a repository of its own"; done; done; ! grep -q '^spec-home:' .vid/tw/settings || fail 'a refused name was kept'
set_ spec-home $HOM; [ "$RC" = 0 ] && grep -qx "spec-home: $HOM" .vid/tw/settings || fail 'the name was refused'
for k in repo spec-repo state-repo; do for n in $HOM "$HOM " "$(printf %s "$HOM" | tr a-z A-Z)"; do set_ "$k" "$n"; no "$k $n" 'the spec'"'"'s own repository'; done; done
cksum .vid/tw/settings .vid/tw/log > "$T/k1"; R0=$(rr_head $STR); G state-move "$(printf %s "$HOM" | tr a-z A-Z)" --words 'yes'; no 'the records'"'"' move' "is the spec's home"; cksum .vid/tw/settings .vid/tw/log | cmp -s - "$T/k1" && [ "$(rr_head $STR)" = "$R0" ] && [ ! -d "$(rr_at $HOM)" ] || fail 'the refused move wrote something'
# named in the middle of a call: not in use, so the call's save is as before
echo m >> .vid/tell/ana.md; G state-save; [ "$RC" = 0 ] && git --git-dir="$(rr_at $STR)" cat-file -e vid-state/records:home.bundle && [ ! -d "$(rr_at $HOM)" ] || fail 'a home named and not set up is saved to, or stops the save'
G home-save; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'home-save of a home not set up does something'
for k in repo spec-repo state-repo; do cp .vid/tw/settings "$T/set"; sed "s#^$k: .*#$k: OWNER/shop-vid-HOME#" "$T/set" > .vid/tw/settings; G home-setup; [ "$RC" = 1 ] && [ ! -d "$(rr_at $HOM)" ] || fail "home-setup took the $k: as the home"; cat "$T/set" > .vid/tw/settings; done
D=$(dirname "$(rr_at $HOM)"); again() { grep -v '^spec-home ' .vid/tw/log > "$T/s" || :; cat "$T/s" > .vid/tw/log; rm -f .vid/home-at .vid/home-claim; }
gh repo create $HOM > /dev/null; G home-setup; no 'a public one' 'is not private'; rm -rf "$D"; gh repo create $HOM --private > /dev/null
git init -q "$T/other"; echo theirs > "$T/other/notes"; git -C "$T/other" add -A; git -C "$T/other" commit -qm theirs; git -C "$T/other" push -q "$(rr_at $HOM)" HEAD:refs/heads/main 2>/dev/null; X=$(hm_ls); G home-setup; [ "$RC" = 1 ] && [ "$(hm_ls)" = "$X" ] && ! grep -q '^spec-home ' .vid/tw/log || fail 'a repository of others was taken'
git --git-dir="$(rr_at $HOM)" update-ref refs/heads/theirs main; git --git-dir="$(rr_at $HOM)" update-ref -d refs/heads/main; G home-setup; [ "$RC" = 1 ] || fail 'a repository with a branch of others was taken'; rm -rf "$D"
# made
G home-setup; [ "$RC" = 0 ] && [ "$(tail -n 1 "$T/out")" = "ViD github: the spec's home $HOM made, private" ] || fail "the home was not made (exit $RC)"; [ "$(cat "$D/private")" = true ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] && [ "$(hm_ls | cut -d' ' -f2 | tr '\n' ' ')" = 'main vid/in-charge ' ] || fail 'the home made is not private, or holds other branches'
tail -n 1 .vid/tw/log | grep -q "^spec-home $HOM made at=" || fail 'its line is not the last of the log'; [ ! -e .vid/tw/home-first ] || fail 'home-first is there before the first save'
G state-save; [ "$RC" = 0 ] && grep -q "^$HOM at=" .vid/tw/home-first || fail 'the first save was refused, or .vid/tw/home-first is not there'
set_ spec-home owner/another; no 'another name' "the spec's home is $HOM already"; set_ spec-home "$(printf %s "$HOM" | tr a-z A-Z)"; [ "$RC" = 0 ] || fail 'its own name in capitals was refused'; set_ spec-home $HOM
# again: this project's, its line lost; an earlier copy of the project
again; hm_edit one; G home-setup; [ "$RC" = 0 ] && [ "$(tail -n 1 "$T/out")" = "ViD github: the spec's home $HOM exists (private)" ] || fail 'its own home was refused the second time'; G state-save; [ "$RC" = 0 ] && ! grep -q vid-kept "$T/out" && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] || fail 'the save after it did not bring the home forward'
again; git -C "$T/other" push -qf "$(rr_at $HOM)" HEAD:refs/heads/main 2>/dev/null; G home-setup; [ "$RC" = 0 ] || fail 'its own home, a commit by hand on it, was refused'; G state-save; [ "$RC" = 0 ] && hm_ls | grep -q "^$(git -C "$T/other" rev-parse HEAD) vid-kept/" || fail 'the commit by hand is on no branch'
again; rm -rf "$D"; rm -f .vid/tw/in-charge; gh repo create $HOM --private > /dev/null; git push -q "$(rr_at $HOM)" HEAD~1:refs/heads/main 2>/dev/null; G home-setup; [ "$RC" = 0 ] || fail 'an earlier copy of the project was refused'; G state-save; [ "$RC" = 0 ] && ! hm_ls | grep -q vid-kept/ || fail 'the earlier copy was put aside'
# someone else opens it while it is being set up
hm_git; again; rm -rf "$D"; gh repo create $HOM --private > /dev/null; git push -q "$(rr_at $HOM)" HEAD:refs/heads/main 2>/dev/null; mkdir "$T/m"; printf 'cd "%s"; FAKE_GH_LOGIN=eva sh "%s/github.sh" home-open %s --words mine\n' "$T/m" "$CHECKS" $HOM > "$T/onls"
G home-setup; [ -d "$T/m/.git" ] || { cat "$T/onls.out" >&2; fail 'the stand-in did not open it meanwhile'; }; [ "$RC" = 1 ] && grep -q 'eva opened the spec' "$T/out" && git --git-dir="$(rr_at $HOM)" show vid/in-charge:in-charge | grep -q '^in-charge eva ' || fail 'a home opened meanwhile was taken'
# someone else opened it to plan
again; rm -rf "$D"; gh repo create $HOM --private > /dev/null; git push -q "$(rr_at $HOM)" HEAD:refs/heads/main 2>/dev/null; mkdir "$T/b"; cd "$T/b"; as ben sh "$CHECKS/github.sh" home-open $HOM --words 'open it' > "$T/out" 2>&1 || fail 'the toy could not open it'; cd "$T/a"; X=$(hm_ls)
G home-setup; [ "$RC" = 1 ] && grep -q "ben opened the spec since [0-9-]* to plan it. Do you take it over? What they planned and did not send stays on their machine." "$T/out" && [ "$(hm_ls)" = "$X" ] && grep -q '^in-charge ben ' .vid/home-claim && ! grep -q '^spec-home ' .vid/tw/log || fail 'a home someone else opened was taken'
G in-charge --take 'yes, I take it'; [ "$RC" = 0 ] || fail 'the toy could not take it over'; G home-setup; [ "$RC" = 0 ] && G state-save && [ "$RC" = 0 ] || fail 'the home taken over was refused'; git --git-dir="$(rr_at $HOM)" show vid/in-charge:in-charge > "$T/ic"; grep -q '^in-charge ben ' "$T/ic" && [ "$(tail -n 1 "$T/ic")" = "state-repo: $STR" ] && grep '^in-charge ' "$T/ic" | tail -n 1 | grep -q '^in-charge toy ' || fail 'the home does not say who took it over'
echo 'home-setup-names: ok'
