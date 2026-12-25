#!/bin/sh
# Purpose: selftest case — another person plans from the spec's home (SPEC-ON-GITHUB R4). home-open in an empty folder: the project at the home's main, no
# remote kept, the copy and the login set, the person in charge; its first save goes on in that home. Refused, the folder left empty: no words, a folder that
# is not empty, a public repository, one with no PRD.md, ViD's records' repository, a home whose delivery runs. Opened by someone else: exit 3 and
# the question last, then taken over, by another login and by the same one in a second folder. Of two openings at once one is refused. The folder of
# whoever is no longer in charge: copy held names who is, and copy push sends nothing and names what was not sent; GitHub out of reach is exit 1, and
# a push that fails; no copy, or a project whose records are saved, says nothing and makes no call. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"; . "$CHECKS/selftest/fixtures/home.sh"
fail() { echo "home-open-plan: ${m:-}: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
m=
hm_checks; hm_project "$T/src"; HR=$T/gh/repos/$(printf %s "$HOM" | tr / %)/remote.git; no() { [ "$RC" = 1 ] && grep -q "$2" "$T/out" || fail "$1: not refused as '$2' (exit $RC)"; [ -z "$(ls -A)" ] || fail "$1: the empty folder is not empty any more"; }
open() { mkdir -p "$1"; cd "$1"; shift; G home-open "$@"; }
# the first writer's folder: the spec, no records saved, its early copy the home
git clone -q "$T/src" "$T/w" 2>/dev/null; cd "$T/w"; git remote remove origin; G copy held; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'with no copy, held says something'
hm_zero; G copy held; [ ! -s "$T/gh/log" ] || fail 'a project with no copy made a call'; G copy set $HOM --words 'yes, there'; [ "$RC" = 0 ] && [ "$(git config vid.login)" = toy ] || fail 'the copy was not made, or the login not kept'; G copy held; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'a home nobody opened is held'
# refusals
mkdir "$T/e"; cd "$T/e"; G home-open $HOM; [ "$RC" = 2 ] && [ -z "$(ls -A)" ] || fail 'opened without words'; G home-open $STR --words 'open it'; no 'the state repository' "ViD's records are there: /vid:vid-run $STR goes on with that delivery"
gh repo create owner/empty --private > /dev/null; G home-open owner/empty --words 'open it'; no 'an empty one' 'has no PRD.md'; echo false > "$(dirname "$HR")/private"; G home-open $HOM --words 'open it'; no 'a public one' 'is not a private repository'; echo true > "$(dirname "$HR")/private"; echo x > x; G home-open $HOM --words 'open it'; [ "$RC" = 1 ] && [ "$(ls -A)" = x ] || fail 'a folder that is not empty was taken'
# opened by ben, planned, saved
FAKE_GH_LOGIN=ben; export FAKE_GH_LOGIN; open "$T/b" $HOM --words 'open the spec'; [ "$RC" = 0 ] && [ "$(tail -n 1 "$T/out")" = "ViD github: the spec opened from $HOM; in charge: ben" ] || fail "not opened (exit $RC)"
[ "$(git rev-parse HEAD)" = "$(hm_h)" ] && [ "$(git symbolic-ref --short HEAD)" = main ] && [ -z "$(git status --porcelain)" ] && [ "$(git config vid.copy) $(git config remote.vid-copy.url) $(git config vid.login) $(git config core.longpaths)" = "$HOM $HR ben true" ] && [ "$(git remote)" = vid-copy ] && [ -z "$(git for-each-ref refs/remotes)" ] || fail 'the opened folder is not the home'"'"'s project'
grep -q '^in-charge ben since=.* by=ben words="open the spec"$' .vid/tw/in-charge && ! git --git-dir="$HR" show vid/in-charge:in-charge | grep -q 'words=\|state-repo' || fail 'who is in charge is not kept, or its words went to the home'
G copy held; [ "$RC" = 0 ] && [ ! -s "$T/out" ] || fail 'the one in charge is held'; unset FAKE_GH_LOGIN
# the first writer stops
cd "$T/w"; X=$(hm_ls); G copy held; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = "held ben $(sed -n 's/^in-charge ben since=\([^ ]*\).*/\1/p' "$T/b/.vid/tw/in-charge")" ] || fail 'the first writer is not held'; hm_edit 'a text approved here'; G copy push; [ "$RC" = 0 ] && grep -q 'the spec is planned from another folder since [0-9-]*, ben in charge. Nothing is approved here any more: make this change in an empty folder, with /vid:vid-fix [^ ]*/[^ ]*, and ben is asked for the yes' "$T/out" && grep -q "not sent, so not in the spec: $(git rev-parse --short HEAD) a text approved here" "$T/out" && [ "$(hm_ls)" = "$X" ] || fail 'the first writer still sends, or what was not sent is not named'
mv "$HR" "$HR.away"; VID_NET_WAIT=0; export VID_NET_WAIT; G copy held; [ "$RC" = 1 ] && ! grep -q '^held' "$T/out" || fail 'out of reach is not unread'; G copy push; [ "$RC" = 0 ] && grep -q 'was not brought up to date' "$T/out" || fail 'a push out of reach is not one line at exit 0'; mv "$HR.away" "$HR"; unset VID_NET_WAIT
mkdir -p .vid; echo 0 > .vid/state-at; hm_zero; G copy held; [ "$RC" = 0 ] && [ ! -s "$T/out" ] && [ ! -s "$T/gh/log" ] || fail 'a project whose records are saved is stopped by its old copy'; rm .vid/state-at
# ben is gone: taken over, asked first; then the same login in a second folder
cd "$T"; rm -rf e; open "$T/c" $HOM --words 'I plan it'; [ "$RC" = 3 ] && tail -n 1 "$T/out" | grep -q '^ben opened the spec since [0-9-]* to plan it. Do you take it over? What they planned and did not send stays on their machine.$' && [ -z "$(ls -A)" ] && [ "$(hm_ls)" = "$X" ] || fail "a home someone opened is not a question (exit $RC)"
G home-open $HOM --words 'I plan it' --take-over 'yes, take it over'; [ "$RC" = 0 ] && [ "$(grep -c '^in-charge ' .vid/tw/in-charge)" = 2 ] && tail -n 1 .vid/tw/in-charge | grep -q '^in-charge toy .* words="yes, take it over"$' || fail "not taken over (exit $RC)"; [ ! -e .vid/home-claim ] || fail 'the claim taken over is still open'
cd "$T/b"; hm_edit 'planned by ben'; G copy held; grep -q '^held toy ' "$T/out" || fail 'the one taken over from is not held'; G copy push; grep -q 'Nothing is approved here any more' "$T/out" || fail 'the one taken over from still sends'
sleep 1; open "$T/d" $HOM --words 'here now'; [ "$RC" = 3 ] || fail 'the same login in a second folder is not asked'; G home-open $HOM --words 'here now' --take-over 'yes'; [ "$RC" = 0 ] || fail 'the second folder could not take it over'; cd "$T/c"; G copy held; grep -q '^held toy ' "$T/out" || fail 'the first folder of one login goes on beside the second'
# two at once
hm_git; mkdir "$T/x" "$T/y"; printf '[ "$1" != 1 ] || { cd "%s"; FAKE_GH_LOGIN=eva sh "%s/github.sh" home-open %s --words mine --take-over yes; }\n' "$T/y" "$CHECKS" $HOM > "$T/onpush"; hm_zero; sleep 1; cd "$T/x"; G home-open $HOM --words mine --take-over yes; no 'the second of two at once' 'was not opened'; rm -f "$T/onpush"
git --git-dir="$HR" show vid/in-charge:in-charge | grep '^in-charge ' | tail -n 1 | grep -q '^in-charge eva ' && [ -d "$T/y/.git" ] || fail 'the first of two at once is not in charge'
# eva plans and saves in the same home; then the delivery runs, and nobody opens it
cd "$T/y"; FAKE_GH_LOGIN=eva; export FAKE_GH_LOGIN; cp "$T/src/.vid/RUN-STATE.md" .vid/; cp -R "$T/src/.vid/plan" .vid/plan; sed 's#^state-repo: .*#state-repo: owner/eva-state#' "$T/src/.vid/tw/settings" > .vid/tw/settings; gh repo create owner/eva-state --private > /dev/null; echo 'state-repo owner/eva-state exists at=2026-12-20T10:00:00Z' >> .vid/tw/log
for k in repo spec-repo; do grep "^$k " "$T/src/.vid/tw/log" >> .vid/tw/log || :; done; hm_name; [ "$RC" = 0 ] || fail 'the opened home was refused as spec-home:'; hm_edit planned; G lock-take s1; G state-save; [ "$RC" = 0 ] && [ "$(hm_h)" = "$(git rev-parse HEAD)" ] && ! grep -q vid-kept "$T/out" && [ -n "$(rr_head owner/eva-state)" ] || fail "the first save from an opened folder (exit $RC)"
git --git-dir="$HR" show vid/in-charge:in-charge | grep -qx 'state-repo: owner/eva-state' || fail 'the home does not say where the records are'; unset FAKE_GH_LOGIN; open "$T/z" $HOM --words 'open it' --take-over yes; no 'a delivery that runs' 'eva runs the delivery since [0-9-]*: ask them for your change, or go on with it by /vid:vid-run owner/eva-state'
# the commit checks (connect.sh hooks): run on what was opened before they are switched on; one that refuses leaves them off, and is said
unset FAKE_GH_LOGIN; gh repo create owner/hk --private > /dev/null; HK=$T/gh/repos/owner%hk/remote.git; git clone -q "$T/src" "$T/hk" 2>/dev/null; cd "$T/hk"; git rm -rq --ignore-unmatch checks > /dev/null; mkdir -p checks/hooks
hk() { printf '#!/bin/sh\n%s\n' "$1" > checks/prd.sh; echo '#!/bin/sh' > checks/hooks/pre-commit; git add -A checks; git -c core.hooksPath=/dev/null commit -qm "$1"; git push -q "$HK" HEAD:refs/heads/main; }
hk 'echo "no gap allowed" >&2; exit 1'; open "$T/k1" owner/hk --words 'open it'; [ "$RC" = 0 ] && [ -z "$(git config core.hooksPath || true)" ] && grep -q '^connect hooks: the commit checks are off — refused by prd: no gap allowed$' "$T/out" || fail "a court that refuses the opened spec: the checks were switched on, or it is not said (exit $RC)"
tail -n 1 "$T/out" | grep -q '^ViD github: the spec opened from owner/hk; in charge: ' || fail 'the last line is not who is in charge'
cd "$T/hk"; hk 'exit 0'; sleep 1; open "$T/k2" owner/hk --words 'open it' --take-over yes; [ "$RC" = 0 ] && [ "$(git config core.hooksPath)" = checks/hooks ] && grep -q '^connect hooks: the commit checks are on' "$T/out" || fail "every court passing, the commit checks are not on (exit $RC)"
echo 'home-open-plan: ok'
