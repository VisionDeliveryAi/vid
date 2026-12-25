#!/bin/sh
# Purpose: selftest case — the check of a change (SPEC-ON-GITHUB part 2, R13). Asked: the count, the kept draft and the question; the planner's files, index, HEAD and records but the changes'
# own are as before, and a save beside it holds. Sent back with S-6, nothing run and nothing landed: a file no change may hold (code, checks/, PLAN.md, a git file under
# design/), a link, a mode other than plain, a base outside the history, more than one commit, no review, a row that is none, a draft the spec's checks refuse (here for its review), the same words. Since
# its base only the planner's own lines (a decision of the dev side's, a label, a replaced-by mark, a row of the plan's, PLAN.md, checks/): asked, whoever committed
# them, a decision that names something it changes put into the question. Any other line of the spec: a fresh review, and its findings are S-6, its `none` the
# question. A check that failed by itself sends nobody back. A pin without its own row, or with one of another release: sent back, as the landing in GitHub
# auto would refuse it; with its row, asked. With the project's commit checks on, its hooks and courts whole: a change one of them refuses (a test owed for no known reason) is
# sent back with the court's own words before anybody is asked, and one they take is asked. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder and runs it there
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID FAKE_GH_LOGIN 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "change-check: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
for f in planner-toy tickets manual records home change; do . "$CHECKS/selftest/fixtures/$f.sh"; done
W='/vid fix: seen: the old words ; right: at once ; stays: the rest'
ch_project auto; H=$(dirname "$HOMR"); ch_open "$T/w" ben; B=$(git rev-parse HEAD); ch_row 'with no sign-in' 'at once, with no sign-in'; ch_draft "$W"; CH hand-in $DN; [ "$RC" = 0 ] || fail 'not handed in'; HD=$(ch_head 1); ch_p
R() { CH read; [ "$RC" = 0 ] || fail 'read'; }; R; snap() { git status --porcelain; git rev-parse HEAD; git ls-files -s | cksum; find .vid -type f ! -path '.vid/tw/changes/*' | sort | xargs cksum; }; snap > "$T/s0"
CH check 1; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'asked 1' ] || fail "not asked (exit $RC)"; snap | cmp -s - "$T/s0" || fail 'the check changed something of the planner'"'"'s'; K=.vid/tw/changes/1/$HD
[ "$(cat "$K/count")" = '1 0 0' ] && [ "$(cat "$K/draft/base")" = "$B" ] && [ "$(cat "$K/at")" = "$B" ] && [ -f "$K/draft/files/INVENTORY.md" ] && [ ! -e .vid/change-1.new.lock ] && printf 'change: #1 by ben\nwhy: %s\ncount: 1 changed, 0 added, 0 reached\n' "$W" | cmp -s - "$K/question" || fail "its result is other: $(cat "$K/question")"
R; [ ! -s "$T/out" ] || fail 'an asked change is named again'; G state-save; [ "$RC" = 0 ] || fail 'a save after it'
# a check that fails by itself: GitHub away
mv "$HOMR" "$HOMR.away"; VID_NET_WAIT=0; export VID_NET_WAIT; CH check 1; [ "$RC" = 1 ] && grep -q 'is to be repeated' "$T/err" && [ "$(ch_state 1)" = asked ] && [ -z "$(ch_last 1)" ] || fail "a failed check sends back (exit $RC)"; [ -e .vid/change-1.failed.lock ] && [ ! -e .vid/change-1.lock ] || fail 'a failed check leaves no sign'; mv "$HOMR.away" "$HOMR"; unset VID_NET_WAIT
CH check 1; [ "$RC" = 0 ] && [ ! -e .vid/change-1.failed.lock ] || fail "the check repeated leaves the sign (exit $RC)"
# what the branch may not hold: <words> <a command in a tree of the change>
bad() { rm -rf "$T/z"; git clone -q "$HOMR" "$T/z" 2>/dev/null; ( cd "$T/z"; git checkout -q "$HD"; eval "$2" > /dev/null 2>&1; git add -A -f; git commit -q --amend -m x; [ -z "${3:-}" ] || { echo y >> PRD.md; git commit -qam y; }; git push -qf origin "HEAD:$(cat "$H/prs/1/head")" ); c=$(ch_head 1); sed "s/^commit: .*/commit: $c/${4:+;$4}" "$T/body0" > "$H/prs/1/body"
  R; grep -q '^change-due 1$' "$T/out" || fail "$1: not due"; CH check 1; [ "$RC" = 0 ] && grep -q "^change-back 1 — .*$1" "$T/out" || fail "$1: not sent back (exit $RC)"; [ "$(ch_state 1)" = back ] && ch_last 1 | head -n 1 | grep -q "^vid: back $c — .*$1" && [ "$(cat "$H/prs/1/state")" = OPEN ] || fail "$1: not said on the pull request"; }
cp "$H/prs/1/body" "$T/body0"; bad 'checks/x.sh' 'mkdir -p checks; echo "touch $T/ran" > checks/x.sh'; bad 'PLAN.md' 'echo x >> PLAN.md'; bad 'design/.gitattributes' 'mkdir -p design; echo "* x" > design/.gitattributes'; bad 'mode 120000' 'mkdir -p design; ln -s /etc/hosts design/l'; bad 'mode 100755' 'mkdir -p design; echo x > design/x.html; chmod +x design/x.html'; bad 'src/a.txt' 'mkdir src; echo x > src/a.txt'
bad 'not one commit on its base' : two; bad 'no review' 'rm vid-change/review'; bad 'is no commit of the spec' : '' "s,^base: .*,base: $(git commit-tree 'HEAD^{tree}' -m elsewhere),"; bad 'fewer than its eight fields' "sed 's/^ROW-007 .*/ROW-007 | what/' INVENTORY.md > i; cat i > INVENTORY.md; rm i"; bad 'does not pass the spec' 'echo "finding ROW-999 | words" > vid-change/review'
# a rule's census is run by the courts: no command comes in by it, bare, behind an empty field, or by a path that leaves checks/extractors/
cen() { printf 'rule | RULE-090 | x | %s | 1 | owed: spec-only — first stage | origin: REQ-002\n' "$1" > "$T/row"; bad 'it holds a command' "mkdir -p design; echo 'touch $T/ran' > design/x.html; awk -v f='$T/row' '{ print } /^ROW-007 / { getline l < f; print l }' INVENTORY.md > '$T/i'; cat '$T/i' > INVENTORY.md"; }
cen "touch $T/ran"; cen "| :: touch $T/ran"; cen 'checks/extractors/../../design/x.html'
[ ! -e "$T/ran" ] && [ "$(git rev-parse HEAD)" = "$B" ] || fail 'something of the branch ran, or HEAD moved'
# the planner's own lines since: asked, the decision about it in the question
again() { ( cd "$T/z"; git push -qf origin "$HD:$(cat "$H/prs/1/head")" ); cp "$T/body0" "$H/prs/1/body"; rm -f "$H/prs/1/comments/"*; rm -rf .vid/tw/changes; R; grep -q '^change-due 1$' "$T/out" || fail 'the first one is not due again'; CH check 1; [ "$RC" = 0 ] || fail "$1 (exit $RC)"; }
D1=$(grep -m 1 '^- \*\*D-' DECISIONS.md || :); [ -n "$D1" ] || { echo '- **D-801** an old one | why: x | enforced: own' >> DECISIONS.md; ch_quick 'an old decision'; D1=$(grep -m 1 '^- \*\*D-' DECISIONS.md); git push -q "$HOMR" HEAD:main; ( cd "$T/z"; git fetch -q "$T/p" HEAD; git checkout -qf "$HD"; T_=$(git write-tree); git checkout -q --detach FETCH_HEAD; git checkout -q "$HD" -- INVENTORY.md vid-change; git commit -qm x; git rev-parse HEAD > "$T/hd" ); B=$(git rev-parse HEAD); HD=$(cat "$T/hd"); sed "s/^commit: .*/commit: $HD/;s/^base: .*/base: $B/" "$T/body0" > "$T/b1"; cp "$T/b1" "$T/body0"; }
sed 's/^\(- \*\*D-801.*\) | why: x\(.*\)$/\1 | replaced-by: D-802 | why: x\2 | scope: project/' DECISIONS.md > "$T/d"; cat "$T/d" > DECISIONS.md; printf -- '- **D-802** the page of ROW-007 | why: y | enforced: ticket 4 | scope: project | origin: dev-side\n- **D-803** elsewhere, ROW-0070 | why: y | enforced: ticket 4 | scope: project | origin: vid\n' >> DECISIONS.md; echo '# more' >> PLAN.md; mkdir -p checks; echo x > checks/note.txt; git add -A checks PLAN.md; ch_quick 'the dev side'"'"'s'
again own; [ "$(cat "$T/out")" = 'asked 1' ] && [ "$(grep -c '^decision: ' .vid/tw/changes/1/*/question)" = 1 ] && grep -q '^decision: \*\*D-802\*\* ' .vid/tw/changes/1/*/question || fail 'the planner'"'"'s own lines are not told from others'
# another line of the spec, committed by the planner too: a fresh review; none, then findings
echo '- **D-804** the owner'"'"'s | why: z | enforced: own' >> DECISIONS.md; ch_quick 'ViD: records'; again other; [ "$(cat "$T/out")" = "change-review 1 .vid/tw/changes/1/$HD" ] || fail 'other text of the spec needs no review'; R; grep -q '^change-review 1 ' "$T/out" || fail 'a review that waits is not named'
printf 'words\n' > "$T/rf"; CH reviewed 1 "$T/rf"; [ "$RC" = 1 ] && [ "$(ch_state 1)" = review ] || fail 'a review out of form'; cp "$T/rv" "$T/rf"; CH reviewed 1 "$T/rf" .vid/tw/changes/1/1111111111111111111111111111111111111111; [ "$RC" = 1 ] && [ "$(ch_state 1)" = review ] || fail 'a review of another version is taken'; CH reviewed 1 "$T/rf" ".vid/tw/changes/1/$HD"; [ "$(cat "$T/out")" = 'asked 1' ] || fail "none is not asked (exit $RC)"
again other; printf 'finding ROW-007, D-804 | the two speak against each other\n' > "$T/rf"; CH reviewed 1 "$T/rf"; grep -q '^change-back 1 — .*speak against each other' "$T/out" && ch_last 1 | tail -n 1 | grep -q '^ROW-007, D-804 | the two' || fail 'findings are not S-6'
# the same words
ch_row 'with no sign-in' 'slowly, with no sign-in'; ch_quick 'the same row'; again same; grep -q "^change-back 1 — .*INVENTORY.md:[0-9]* $(git rev-parse --short=12 HEAD)" "$T/out" || fail 'the same words are not S-6 with their place'
# a pin with no row of its own, one whose row names another release, then with its row
pn() { rm -rf "$T/y"; ch_open "$T/y" ben; eval "$2"; ch_draft '/vid add: a pin'; CH hand-in $DN; [ "$RC" = 0 ] || fail 'the pin is not handed in'; ch_p; CH read; CH check $1; }
G state-save; [ "$RC" = 0 ] || fail 'not saved'
pn 2 'ch_eco 1.2.0'; grep -q '^change-back 2 — .*pin orders-client — a consumed package with no row' "$T/out" && ch_last 2 | tail -n 1 | grep -q '^pin orders-client ' || fail "a pin with no row passes (exit $RC)"
pn 3 'ch_eco 1.3.0; ch_pinrow 1.2.0'; grep -q '^change-back 3 — .*does not name its lowest release 1.3.0' "$T/out" || fail "a row of another release passes (exit $RC)"
pn 4 'ch_eco 1.2.0; ch_pinrow 1.2.0'; grep -qx 'asked 4' "$T/out" || fail "a pin with its row is not asked (exit $RC)"
# the project's own commit checks on: they refuse before the person in charge is asked
mkdir -p checks tests/invariants; for f in "$CHECKS"/*; do case $f in */selftest) ;; *) cp -R "$f" checks/ ;; esac; done; echo x | tee tests/invariants/test_feed_repeat.py > tests/invariants/test_hostility_dupes.py
printf '# BASELINE\n\n```vid-allowed-extensions\npy sh md tsv\n```\n' > BASELINE.md; sed '/^seam | SEAM-001/s/probe: owed[^|]*/probe: unreachable-risk(credentials not-yet) /' INVENTORY.md > "$T/ri"; cat "$T/ri" > INVENTORY.md
git add -A -f checks tests BASELINE.md; ch_quick 'the checks'; git push -q "$HOMR" HEAD:main; git config core.hooksPath checks/hooks
pn 5 "sed '/^ROW-007 /s/owed: spec-only — first stage/owed: later/' INVENTORY.md > '$T/ri'; cat '$T/ri' > INVENTORY.md"; grep -q "^change-back 5 — it does not pass the spec's checks: " "$T/out" && [ "$(ch_state 5)" = back ] && ch_last 5 | grep -q "GAP  ROW-007 .*unclassed deferral 'owed: later'" && ch_last 5 | grep -q 'refused by: inventory$' || fail "a change the commit checks refuse is not sent back (exit $RC)"
pn 6 "ch_row 'with no sign-in' 'soon, with no sign-in'"; grep -qx 'asked 6' "$T/out" || fail "a change the commit checks take is not asked (exit $RC)"
ch_posts
