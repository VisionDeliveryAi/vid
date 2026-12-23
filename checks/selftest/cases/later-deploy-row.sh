#!/bin/sh
# Purpose: selftest case — a part of a row that only a deploy gate can show gets a deploy-owed row, landed without a question (the testing
# strategy, part K), in GitHub auto and in GitHub manual, on the ticket writer's toy. The draft `--for later:<row>:<parts>`, its one new row
# owed to a deploy gate, lands at ViD's own yes with no word given: no question is asked, no words of the owner's are written, the first row's
# line is as it was and no reset of it is said; then `plan.sh later <row>:<parts> <new row>` is carried, and holds neither a ticket nor the
# stage. A draft of a row no gate pays, one that changes a row, resets one, touches another file, one whose review found something, and one
# for a key that names no part, are asked. Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
TB=$(printf '\t'); QS=$CHECKS/queue.sh; LS=$CHECKS/land.sh; QD=.vid/decide/queue; DRS=.vid/decide/drafts; MODE=''; T=$T0
fail() { echo "later-deploy-row${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }
row() { printf '%s | behavior | REQ-001 | anonymous | n/a | %s | REQ-001 | %s | origin: REQ-001' "$1" "$2" "$3"; }
GATE='owed: paid by /vid deploy gate 2 — the mail service of the test site, asked twice'
for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T"; cd "$T0"; : > "$T/out"
tw_toy "$T/toy"
awk -F'|' -v OFS='|' '$1 == "ROW-001 " { $6 = " Each saved search gets one digest a day. Fails if (1) a job appears again in a later digest; (2) one search gets two digests on the same day. "; $0 = $0 " | cases: [1] two days in a row; [2] the mail service sends one digest twice" } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; git commit -qam 'ROW-001, its failures and cases'; tw_ratify 'Yes, so' || fail 'the toy could not be ratified again'
sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
[ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
printf 'none\n' > "$T/rv"; mkdir -p .vid/round .vid/decide .vid/results
draft() { _wy=$1; shift; [ "$MODE" = manual ] || set -- "$@" --plan "$T/blk"; RC=0; sh "$LS" draft --review "$T/rv" --why "$_wy" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "a draft was refused: $_wy"; DN=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); }
change() { awk -v l="$1" '{ print } index($0, "ROW-020 ") == 1 { print l }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
  _r=${1%% *}; sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed "s/^\(step S04 .*rows: ROW-002 \)/\1$_r /; s/^needs ROW-002 /needs ROW-002 $_r /" > "$T/blk"; }
# landed by ViD, the part named by its key alone
K='later:ROW-001:(2)[2]'; L1=$(grep '^ROW-001 ' INVENTORY.md)
change "$(row ROW-021 'One search gets one digest a day from the mail service itself. Fails if the service sends it twice.' "$GATE")"
draft 'the mail service of the toy sends nothing twice; only the test site shows it (ViD)' --for "$K"; D1=$DN; H0=$(git rev-parse HEAD); wc -l < .vid/metrics-events > "$T/m0"; cp -R "$DRS/$D1" "$T/d1"
qs sync; ! grep -q "^draft:$D1	" "$QD/items" || fail 'the draft is asked before ViD read it'
qs answer "draft:$D1" --by RM yes; [ "$RC" = 0 ] && [ -f "$DRS/$D1/landed" ] || fail 'the draft did not land at ViD'"'"'s yes'
git log --format=%B "$H0..HEAD" > "$T/msg"; sed -n "$(($(cat "$T/m0") + 1)),\$p" .vid/metrics-events > "$T/ev"; ! grep -q 'Owner: \|The owner.s yes' "$T/msg" || { cp "$T/msg" "$T/out"; fail 'the landing holds words of the owner'; }
[ "$(git show HEAD:INVENTORY.md | grep '^ROW-001 ')" = "$L1" ] || fail 'the first row changed'; git show HEAD:INVENTORY.md | grep -q '^ROW-021 ' || fail 'the new row is not in'
! cat "$T/msg" "$T/ev" | grep -i reset | grep -q ROW-001 && ! grep -qs '^row ROW-001 ' .vid/tw/handed || fail 'the first row is reset'
[ "$MODE" = auto ] || git rev-parse HEAD > .vid/tw/applied
grep -q "${TB}draft:$D1${TB}yes${TB}${TB}RM${TB}landed\$" "$QD/answers" || { cp "$QD/answers" "$T/out"; fail 'the landing is not an answer of ViD'; }
# carried, by the new row; a row no gate pays takes nothing
RC=0; sh "$CHECKS/plan.sh" later 'ROW-001:(2)[2]' ROW-002 'why' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'ROW-002 is neither a step' "$T/out" || fail 'a row no gate pays was taken'
sh "$CHECKS/plan.sh" later 'ROW-001:(2)[2]' ROW-021 'only the test site shows it' > "$T/out" 2>&1 || fail 'the item is not carried'
grep -qxF "$(printf 'ROW-001\t(2)[2]\tROW-021\tcarried\tonly the test site shows it\t-')" .vid/plan/later || fail "the record: $(cat .vid/plan/later)"
sh "$QS" blockers --stage 1 --steps 'S01 S02 S03 S04' > "$T/out" 2>&1 || fail 'blockers failed'; ! grep -q 'later:' "$T/out" || fail 'a carried part holds the stage'
# asked: each planted from the first
H1=$(git rev-parse HEAD); n=$D1
plant() { n=$((n + 1)); X=$DRS/$n; cp -R "$T/d1" "$X"; echo "$H1" > "$X/base"; git show HEAD:INVENTORY.md > "$X/files/INVENTORY.md"; NR=$(row ROW-022 'A digest is sent before noon. Fails if one is sent later.' "${1:-$GATE}")
  awk -v l="$NR" '{ print } index($0, "ROW-021 ") == 1 { print l }' "$X/files/INVENTORY.md" > "$T/i" && cat "$T/i" > "$X/files/INVENTORY.md"; printf 'added\tROW-022\n' > "$X/sets"; }
asked() { qs answer "draft:$n" --by RM yes; [ "$RC" != 0 ] && grep -q "owner's" "$T/out" || fail "ViD's yes was taken: $1"; [ -f "$X/asked" ] && [ ! -f "$X/landed" ] && [ "$(git rev-parse HEAD)" = "$H1" ] || fail "not asked, or landed: $1"; grep -q "^draft:$n	" "$QD/items" || fail "no line for the owner: $1"; : > "$X/declined"; }
plant 'owed: spec-only — ticket'; asked 'a row no gate pays'
plant; sed 's/^\(ROW-001 .*\)one digest a day/\1one digest a week/' "$X/files/INVENTORY.md" > "$T/i"; cat "$T/i" > "$X/files/INVENTORY.md"; asked 'a row changed'
plant; printf 'reset\tROW-001\n' >> "$X/sets"; asked 'a row reset'
plant; cp PRD.md "$X/files/PRD.md"; asked 'another file'
plant; printf 'finding ROW-022 | it repeats ROW-001\n' > "$X/review"; asked 'a review with a finding'
plant; printf 'later:ROW-001\n' > "$X/for"; asked 'a key that names no part'
done
echo 'later-deploy-row: ok'
