#!/bin/sh
# Purpose: selftest case — a note's new regression row holds its ticket (the testing strategy, part K), in GitHub auto, where notes are; GitHub
# manual posts none, its amendment is the ticket's text (fixtures/life.sh, each ticket the real writer's). S04's ticket is out when ROW-001's
# case [3] is put on S04: the note says it under *Also shown here*; a failing test of ROW-001 then holds the ticket
# as one of its regression rows; a row the new writing lists no more, which the note does not tell, is still one of them. The item taken back by the owner and its note posted, the row is none
# of them again and the ticket is accepted. Env: CHECKS.
# selftest-reads: its fixture alone — TW's toy, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; M=auto
. "$CHECKS/selftest/fixtures/life.sh"
fail() { echo "note-row-holds: $*" >&2; cat "$T/out" "$T/werr" "$T/post" 2> /dev/null | tail -n 40 >&2; exit 1; }
later() { sh "$CHECKS/plan.sh" later "$@" > "$T/out" 2>&1 || fail "refused: later $*"; }
told() { { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > /dev/null 2>&1 || fail 'no export'; sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || fail 'due failed'; grep -qx "note $N" "$T/out" || fail "no note is owed: $1"
  sh "$CHECKS/github.sh" tw-act note "$N" > "$T/out" 2>&1 || fail "no note: $1"; }
regl() { sed -n '/^## Regression rows/,/^## L/s/^- \([A-Z]*-[0-9]*\).*/\1/p' "$1" | paste -sd ' ' -; }
regs() { lf_commit; lf_report "$@"; lf_decide; awk -F'\t' '$2 == "regression" { print $1 }' "$T/ev" | paste -sd ' ' - > "$T/regs"; }
lf_toy "$T0/t"; tw_closed S02; tw_closed S03; lf_ticket S04; R0=$(regl ".vid/tw/out/issue-$N.md"); [ -n "$R0" ] && case " $R0 " in *' ROW-001 '*) false ;; *' RULE-003 '*) ;; *) false ;; esac || fail "the scene: the ticket's regression rows are $R0"
later 'ROW-001:[3]' S04 'only the failure log sees it'; tw_hand 'row RULE-003 failing'; told 'the item'; [ "$(regl ".vid/tw/out/noted-$N.md")" != "$R0 ROW-001" ] || fail 'the scene: the noted writing lists the other rows as before'
regs ROW-001_case_3=fail:twice; [ "$(cat "$T/regs")" = "$R0 ROW-001" ] || { cp "$T/ev" "$T/out"; fail 'the new regression row is none of the ticket'"'"'s, or another row is'; }
grep -q '^ROW-001 failing' "$T/out" && [ "$(sed -n 2p "$T/out")" = 'ticket: not yet' ] || fail 'its failing test does not hold the ticket'
later ruled 'ROW-001:[3]' --words 'we take that risk'; told 'the item taken back'; regs; [ "$(cat "$T/regs")" = "$R0" ] || { cp "$T/ev" "$T/out"; fail 'the row is still one of the ticket'"'"'s'; }
[ "$(sed -n 2p "$T/out")" = 'ticket: accepted' ] || fail 'the ticket is not accepted without the row'
echo 'note-row-holds: ok'
