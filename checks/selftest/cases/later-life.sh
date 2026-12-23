#!/bin/sh
# Purpose: selftest case — the whole life of an item across the plan's and the ticket's halves (the testing strategy, part K), in GitHub auto and
# GitHub manual, each ticket the real writer's (fixtures/life.sh). ROW-001's case [3] is put on step S04 by `plan.sh later`; S02's ticket says it
# under *Not shown here* and is accepted without it, nothing asked; S04's says it under *Also shown here*, with the row's line, the name its test
# carries, and the row among its regression rows; with every other case green and none by that name it is not accepted, the missing test named (a number in brackets that does not follow the row's id is no such name); and the stage, every other
# condition met, does not close over it; a green case by that name, `case 3` or, right after the row's id, `[3]` as the row's line writes it (PT-16), makes it `shown`, at that head, the ticket is accepted and the stage may close. The
# writer reads nothing from the caller's own input while it writes a first ticket with an item on record. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; M=''
. "$CHECKS/selftest/fixtures/life.sh"
TB=$(printf '\t'); fail() { echo "later-life: $M: $*" >&2; cat "$T/out" "$T/werr" "$T/post" 2> /dev/null | tail -n 40 >&2; exit 1; }
item() { [ "$(cat .vid/plan/later)" = "$(printf 'ROW-001\t[3]\tS04\t%s\tonly the failure log sees it\t%s' "$1" "$2")" ] || { cp .vid/plan/later "$T/out"; fail "the record is not $1"; }; }
# conds: the unmet conditions of stage 1's close, in $T/out, on a copy of the project where every other one is met
conds() { rm -rf "$T/st"; cp -R . "$T/st"; ( cd "$T/st"; X=$(git --git-dir="$T/code.git" rev-parse main); F=.vid/decide/stage/1/1; mkdir -p "$F/d1" "$F/cs" "$F/w1"; echo "$X" > "$F/commit"; for x in named passed done d1/passed cs/passed cs/ask w1/none; do : > "$F/$x"; done; printf 'issue\t90\ncommit\t%s\nasked\t2026-11-19T10:00:00Z\n' "$X" > "$F/ask"
    sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" { print $2 }' | sort -u | while read -r r; do tw_hand "row $r paid"; done
    for q in $(sh "$CHECKS/stages.sh" scope --upto 1 --reqs 2>/dev/null | grep '^REQ-'); do printf '%s\tpass\t1\n' "$q"; done > .vid/decide/stage/1/s1; sh "$CHECKS/close.sh" conds 1 ) > "$T/out" 2>/dev/null || :; }
for M in auto manual; do lf_toy "$T0/$M"
  sh "$CHECKS/plan.sh" later 'ROW-001:[3]' S04 'only the failure log sees it' > "$T/out" 2>&1 || fail 'the item was refused'; item open -
  # the first ticket; its writing leaves the line waiting on its input alone
  sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 && tw_start S02 || fail 'S02 was not started'; l=''; printf 'mine\n' | { sh "$CHECKS/writer.sh" write step S02 > /dev/null 2> "$T/out" || fail 'S02 was not written'; read -r l || :; [ "$l" = mine ]; } || fail "the writer read its caller's input"
  lf_ticket S02; B=.vid/tw/out/issue-$N.md; N2=$N
  [ "$(lf_part "$B" 'Not shown here')" = '- ROW-001 [3], the mail service sends one digest twice: only the failure log sees it. Shown at step S04.' ] && ! grep -q 'Also shown here' "$B" || { cp "$B" "$T/out"; fail "the first ticket does not say what it does not show"; }
  lf_commit; lf_report; lf_decide; [ "$(sed -n 2p "$T/out")" = 'ticket: accepted' ] && ! grep -q '^request\|\[3\]' "$T/out" || fail 'the first ticket is not accepted without the item'; item open -
  tw_close "$N2"; tw_closed S02; tw_closed S03
  # the step named
  lf_ticket S04; B=.vid/tw/out/issue-$N.md; lf_part "$B" 'Also shown here' > "$T/also"
  grep -qxF -- '- ROW-001 [3], the mail service sends one digest twice: only the failure log sees it. The name of its test holds ROW-001 and case 3; ROW-001 is one of this ticket'"'"'s regression rows.' "$T/also" && grep -q '^> ROW-001 | .*\[3\] the mail service' "$T/also" && grep -qx -- '- ROW-001' "$B" && ! grep -q 'Not shown here' "$B" || { cp "$B" "$T/out"; fail 'the second ticket does not say what it is to show'; }
  lf_commit; lf_report 'ROW-001 sends one digest [3]=pass' 'ROW-001 [2] a job held over a day=pass' 'ROW-006 [3] another row=pass'; lf_decide; [ "$(sed -n 2p "$T/out")" = 'ticket: not yet' ] && grep -qF 'request ROW-001 [3] — to be shown by this ticket: a test whose name holds ROW-001 and "case 3"' "$T/out" || fail 'the ticket is accepted with the part not shown'; item open -
  conds; [ "$(cat "$T/out")" = '5 ROW-001 [3] is still to be shown, by a test of a step of this stage' ] || fail 'the stage does not wait for the part, or for something else'
  lf_commit; if [ "$M" = auto ]; then lf_report 'ROW-001 [3] the mail service sends one digest twice=pass'; else lf_report ROW-001_the_mail_case_3=pass; fi; lf_decide; [ "$(sed -n 2p "$T/out")" = 'ticket: accepted' ] && ! grep -q '^request' "$T/out" || fail 'the ticket is not accepted with the part green'
  if [ "$M" = manual ]; then item shown "step-$N-$H"; else item shown "pr-$P-$H"; fi
  conds; [ ! -s "$T/out" ] || fail 'the stage may not close with the part shown'; cd "$T0"; done
echo 'later-life: ok'
