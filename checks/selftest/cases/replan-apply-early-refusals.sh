#!/bin/sh
# Purpose: selftest case — the re-plan's apply says what refuses it early, and a change to the issue form alone keeps the owner's
# yes (SP-F69 hotfix). On the form fixture's toy (fixtures/form.sh) in GitHub manual: S02 posted as #N2 (open), S03 as #N3, taken over
# and closed; ROW-007 (the closed #N3's) reworded and committed, so the apply's own proposal publishes a follow-up of S03; the owner's
# own follow-up of S03 posted by hand as #K, an open sub-issue of #N2 titled with S03; the title rule `^feat: `, which the issue
# form's title `{step}: {name}` breaks for every step. Asks 1 and 4: `replan.sh ready` gives a `title` line for each step's title the
# rule does not match and a `dup` line naming S03 and #K, and the listing's implement-replan line names both, the move still listed.
# Ask 3: with the proposal's block holding ROW-017 in two steps, `replan.sh apply` refuses once (exit 1), nothing applied, its last
# line naming the re-plan rules broken (its steps 1 to 5 not tried) and the titles the issue form breaks, each title named above it;
# with the proposal as made, it refuses once naming the dry run refused at the ratification and the titles. Ask 2: the proposal put back and listed (its content kept), the form's title
# made `feat: {name} ({step})` and committed: `/vid next implement-replan "<words>" --review <file>` takes the yes ("what it does
# is the same") and applies it, the follow-up of S03 published as listed. P9-11: an analysis of the same plan prints, last, each
# title the rule breaks, and is made all the same; with the rule gone, none. Convicts: a title break or a likely duplicate the
# listing does not name; an apply refusal naming one reason; the form's change alone showing the move again. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-apply-early-refusals: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
fm_toy "$T/toy" || fail 'the toy could not be made'
printf 'none\n' > "$T/none"   # the fresh agent's review of the rows ViD adds, as the apply's skill step makes it
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N3=$FM_N
am_take_over "$N3"; echo CLOSED > "$FAKEGH/issues/$N3/state"
sed 's/opens the unsubscribe page with no sign-in/opens the unsubscribe page at once, with no sign-in/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-007 reworded'
K=$(gh_issue 'S03 follow-up: the footer again'); echo "$N2" > "$FAKEGH/issues/$K/parent"   # the owner's own follow-up, by hand
printf 'title-rule: ^feat: \n' >> .vid/tw/settings
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail "the apply's own proposal could not be made"
grep -qx "S03${TB}ROW-007" .vid/next/proposal/followup || { cp .vid/next/proposal/followup "$T/out"; fail 'the own proposal publishes no follow-up of S03'; }
# asks 1 and 4: ready says each title break and the likely duplicate
sh "$CHECKS/replan.sh" ready > "$T/out" 2>&1 || fail 'replan.sh ready failed'
grep -q "^apply${TB}own${TB}" "$T/out" || fail 'ready does not give the apply its own proposal'
[ "$(grep -c "^title${TB}S0[1-5]'s title \"S0[1-5]: .*\" does not match the rule ^feat:" "$T/out")" = 5 ] || fail 'ready does not name each of the five titles the rule breaks'
grep -qx "dup${TB}S03${TB}#$K${TB}S03 follow-up: the footer again" "$T/out" || fail "ready does not flag #$K as a likely duplicate of S03's follow-up"
! grep -q "^dup${TB}.*#$N3${TB}\|^dup${TB}.*#$N2${TB}" "$T/out" || fail 'ready flags a ticket the log publishes'
# P9-11: the analysis says each title too, refusing nothing
cp -R .vid/next/proposal "$T/prop0"; mkdir "$T/c"; cp "$T/prop0/block" "$T/c/block"; : > "$T/c/changes"; printf 'none\n' > "$T/c/review"; pt_placed "$T/c/placement"
sh "$CHECKS/replan.sh" analyse --candidate "$T/c" > "$T/out" 2>&1 || fail 'an analysis was refused over the titles'
[ "$(sed -n '/^page /,$p' "$T/out" | grep -c "^title${TB}S0[1-5]'s title \"S0[1-5]: .*\" does not match the rule ^feat:")" = 5 ] || fail 'the analysis does not say, after its page, each title the rule breaks'
rm -rf .vid/next/proposal; cp -R "$T/prop0" .vid/next/proposal
# ask 3: a block with ROW-017 in two steps: one refusal names every reason, nothing applied
cp -R .vid/next/proposal "$T/prop"; A0=$(cat .vid/tw/applied)
sed 's/^\(step S04 .*rows: ROW-002\) /\1 ROW-017 /' "$T/prop/block" > .vid/next/proposal/block
grep -q '^step S04 .*ROW-017' .vid/next/proposal/block || fail 'the block was not given ROW-017 in S04'
RC=0; sh "$CHECKS/replan.sh" apply --review "$T/none" --words 'Yes, apply it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && [ "$(cat .vid/tw/applied)" = "$A0" ] || fail "the apply of a block breaking the rules exited $RC, or applied"
L=$(grep -v '^[[:space:]]*$' "$T/out" | tail -n 1)
case $L in "ViD replan: refused — the proposal breaks "*" re-plan rule(s), so its steps 1 to 5 were not tried on a scratch copy; the issue form's title breaks the team's title rules for 5 step(s) (above): nothing applied") ;;
  *) fail "the refusal does not name every reason in one line: $L" ;; esac
[ "$(grep -c "^    the issue form: S0[1-5]'s title " "$T/out")" = 5 ] || fail 'the refusal does not name each title above it'
# the proposal as made: the dry run reaches the ratification, which refuses; the one refusal names it and the titles
rm -rf .vid/next/proposal; cp -R "$T/prop" .vid/next/proposal
RC=0; sh "$CHECKS/replan.sh" apply --review "$T/none" --words 'Yes, apply it' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 1 ] && [ "$(cat .vid/tw/applied)" = "$A0" ] || fail "the apply with the titles broken exited $RC, or applied"
L=$(grep -v '^[[:space:]]*$' "$T/out" | tail -n 1)
case $L in "ViD replan: refused — the dry run of the apply's steps 1 to 5 refused: the ratification was refused (the lines above); the issue form's title breaks the team's title rules for 5 step(s) (above): nothing applied") ;;
  *) fail "the refusal at the ratification does not name the titles in one line: $L" ;; esac
# ask 2: the proposal put back and listed, the form's title fixed alone: the yes stands and applies, the follow-up published as listed
rm -rf .vid/next/proposal; cp -R "$T/prop" .vid/next/proposal
CLAUDE_CODE_SESSION_ID=early-refusals-case; export CLAUDE_CODE_SESSION_ID
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
HOME=$T/home; export HOME; mkdir -p "$HOME"
call() { sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; RC=0; sh "$CHECKS/next-move.sh" call "$@" > "$T/out" 2>&1 || RC=$?; }
call; [ "$RC" = 0 ] || fail "the listing exited $RC"
grep "^move${TB}implement-replan${TB}" .vid/next/lines > "$T/mv" || { cp .vid/next/lines "$T/out"; fail 'the listing shows no implement-replan'; }
grep -qF "applies the pending changes with its own proposal" "$T/mv" && [ -s .vid/next/listed-content ] || { cp "$T/mv" "$T/out"; fail "the listing does not list the own proposal's apply, or keeps no content"; }
grep -qF "the issue form's title breaks the team's title rules for 5 steps, so the apply refuses until the form is fixed: S01's title" "$T/mv" && grep -qF '; and 2 more' "$T/mv" ||
  { cp "$T/mv" "$T/out"; fail 'the listed move does not name the title breaks'; }
grep -qF "follow-up S03 is likely a duplicate: open #$K \"S03 follow-up: the footer again\" holds its id" "$T/mv" || { cp "$T/mv" "$T/out"; fail 'the listed move does not flag the likely duplicate'; }
sed '1s/.*/# feat: {name} ({step})/' forms/issue.md > "$T/f" && cat "$T/f" > forms/issue.md; g commit -qam 'the issue form titled by the team rule'
NP=$(grep -c "^published [0-9]* .*step=S03 " .vid/tw/log)
call implement-replan 'Yes, apply it' --review "$T/none"
[ "$RC" = 0 ] || fail "the call exited $RC"
! grep -q '^again implement-replan' "$T/out" || fail 'a change to the issue form alone showed the move again'
grep -qx 'implement-replan -: the proposal was made again; what it does is the same, so your yes stands' "$T/out" && grep -q "^done implement-replan -: applied in the owner's words" "$T/out" ||
  fail 'the yes, the form alone changed, was not taken and applied'
[ "$(grep -c "^published [0-9]* .*step=S03 " .vid/tw/log)" = $((NP + 1)) ] || fail "S03's follow-up was not published as listed"
exit 0
