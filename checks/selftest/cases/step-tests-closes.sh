#!/bin/sh
# Purpose: selftest case — a ticket with two lists of older tests (docs/specs/STEP-TESTS-SPEC.md, R1 to R3), the closes: every row under
# `## Left to the closes` is asked by the step's close, the stage's full run and the staging run, as one of `## Regression rows` is, on the
# closes toy (fixtures/closes.sh) and the fake gh: each close asks the same rows from tickets with two lists as from the same tickets with
# their one whole list, an old ticket's form; and a task merged after the stage's candidate that leaves a row makes a new candidate due (R5). Then R8: a step's close
# leaves out no row for being red at another close or held in another open ticket; red, it holds the step until it is green. An older test that
# this step's change broke, from start to end: its ticket merges, the close finds it, the step stays open, the fix lands, the step closes. Then a chain on the writer's toy: tickets written and amended while an older
# row is red leave it to the closes, and each close they lead to waits for its one fix. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/closes.sh — the toy and its helpers
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "step-tests-closes: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# onelist <file>: the ticket in the old form, its left rows among its regression rows, one whole list
onelist() { awk '/^## / { s = substr($0, 4) } FNR == NR { if (s == "Left to the closes" && /^- [A-Z]+-[0-9]/) L = L $0 "\n"; next } s == "Left to the closes" { next } { print } $0 == "## Regression rows" { printf "\n%s", L }' "$1" "$1"; }
rowsof() { cut -d' ' -f1 "$1" | sort | paste -sd ' ' -; }
CL_NOASK=1; cl_toy
# part 1, tickets made by hand: S02's ticket (#3) leaves to the closes ROW-012 and ROW-006, which no other ticket of S02 or S01 names, and
# ROW-003, a golden-path row the skeleton's own ticket no longer names
grep -v 'ROW-003' .vid/tw/out/issue-2.md > "$T/i"; cat "$T/i" > .vid/tw/out/issue-2.md
printf -- '- ROW-004\n\n## Left to the closes\n\nNot run on this ticket.\n\n- ROW-012\n- ROW-006\n- ROW-003\n\n## Faulted rows\n\nnone\n' >> .vid/tw/out/issue-3.md
tw_hand 'row ROW-012 accepted'
# asks <folder>: the rows each close asks, S02's, the stage's and the staging's, each asked on a copy of the project and of GitHub
asks() { cp -R "$T/toy" "$T/toy0"; cp -R "$T/gh" "$T/gh0"; mkdir -p "$1"
  [ -z "${ONE:-}" ] || for f in .vid/tw/out/issue-*.md; do onelist "$f" > "$T/i"; cat "$T/i" > "$f"; done
  fetch; cs ask S02; [ "$RC" = 0 ] || fail "S02's close was not asked"; rowsof .vid/decide/close/S02/1/rows > "$1/step"; rm -rf .vid/decide/close/S02
  cs ask --stage 1; [ "$RC" = 0 ] || fail "the stage's full run was not asked"; rowsof .vid/decide/stage/1/1/rows > "$1/stage"
  X=$(cat .vid/decide/stage/1/1/commit); K=.vid/decide/stage/1/1; N=$(sed -n "s/^issue$TAB//p" $K/ask); C3N=$N; ROWS=$(awk -F'\t' '$1 == "chunk" && $2 == "p1c1" { print $4 }' $K/ask)
  cl_c3; cl_d1; cs ask --cs 1; ok '^asked [0-9]* cs stage-1$'; rowsof $K/cs/rows > "$1/staging"
  [ -n "${ONE:-}" ] || latetask
  cd "$T"; rm -rf "$T/toy" "$T/gh"; mv "$T/toy0" "$T/toy"; mv "$T/gh0" "$T/gh"; cd "$T/toy"; }
# latetask (R5): a task of the stage merged after the candidate's full run, which leaves a row to the closes: no run read that row since, so a new candidate is due and
# the stage does not close at this one; not while the task is not merged, and not for a task that leaves none
latetask() { nt task none none; TK=.vid/tw/out/issue-$TN.md; { printf '# t\n\n## Header\n\n- number: %s\n- kind: task\n- stage: 1\n\n## Regression rows\n\nnone\n\n## Left to the closes\n\nNot run.\n\n- ROW-006\n' "$TN"; } > "$TK"
  sed "s/^published $TN .*/published $TN kind=task key=t1 serves=stage-1 to=- at=2026-11-09T10:00:00Z/" .vid/tw/log > "$T/l"; cat "$T/l" > .vid/tw/log; fetch; cs owed; no '^stage 1$'; cs conds 1; no '^2 task'
  cp "$TK" "$T/tk1"; sed 's/^- ROW-006$/none/' "$T/tk1" > "$TK"; mg 40 "$TN"; fetch; cs owed; no '^stage 1$'; cs conds 1; no '^2 task'
  cat "$T/tk1" > "$TK"; cs owed; ok '^stage 1$'; cs conds 1; ok "^2 ticket #$TN merged after its full run"; }
asks "$T/two"; ONE=1 asks "$T/one"; ONE=''
for w in step stage staging; do cmp -s "$T/two/$w" "$T/one/$w" || fail "the $w's rows from two lists: $(cat "$T/two/$w"); from one whole list: $(cat "$T/one/$w")"; done
has() { w=$1; shift; for r; do grep -qw -- "$r" "$T/one/$w" || fail "the $w's rows lack $r: $(cat "$T/one/$w")"; done; }
has step ROW-003 ROW-012; has stage ROW-003 ROW-006 ROW-012; has staging ROW-003
# part 2 (R8): S02's close leaves out no row for being red or held elsewhere. Its ticket leaves, beside ROW-012, which this step's change broke: ROW-008, red at
# the close of S09, its fix ticket open; ROW-013, in an open reached ticket, red; ROW-015, in an open ticket of S04, green; ROW-016, red at a withdrawn
# ask of S08 that no fix line stands for; and the journey ROW-005, two transitions in its merged ticket and a third in an open one, green at two
part2() { for r in ROW-008 ROW-013 ROW-015 ROW-016 ROW-005; do tw_hand "row $r accepted"; sed "s/^- ROW-012\$/&\\$NL- $r/" .vid/tw/out/issue-3.md > "$T/i"; cat "$T/i" > .vid/tw/out/issue-3.md; done; }
NL='
'
jt() { sed "s/^> ROW-005 .*/> ROW-005 | journey | a | b | n\/a | $1 | REQ-001 | o/" ".vid/tw/out/issue-$TN.md" > "$T/i"; cat "$T/i" > ".vid/tw/out/issue-$TN.md"; }
part2; nt step S03 ROW-005 ROW-005=journey; jt 'x transitions: 1. a 2. b'; mg 30 "$TN"; nt step S05 ROW-005 ROW-005=journey; jt 'x transitions: 1. a 2. b 3. c'; J=$TN
run() { mkdir -p ".vid/decide/close/$1/1"; printf 'issue\t9%s\ncommit\t%s\nasked\t2026-11-09T09:00:00Z\nchunk\tp1c1\talpha\t%s\n' "$3" "$(git --git-dir="$T/code.git" rev-parse main)" "$2" > ".vid/decide/close/$1/1/ask"; printf '%s\tx in alpha\n' "$2" > ".vid/decide/close/$1/1/acted"; }
run S09 ROW-008 7; FL='fix ROW-008 | ROW-008: x in alpha | close #97 of S09: none'; echo "$FL | stand-in: RM" >> .vid/tw/handed; printf '%s\tROW-008\n' "$(printf '%s' "$FL" | cksum | cut -d' ' -f1)" > .vid/decide/close/S09/1/fixes; pubfix ROW-008 S09; F8=$TN
run S08 ROW-016 8; echo '0123456789ab 2026-11-09T09:30:00Z' > .vid/decide/close/S08/1/withdrawn; printf 'issue 98\n' >> .vid/decide/close/S08/1/withdrawn
nt reached S03 ROW-013; F13=$TN; nt step S04 ROW-015; F15=$TN
# ask <k>: S02's close asked, its rows in $ROWS. rep [<row=state>…]: its two reports, the journey's by its two transitions
ask() { fetch; cs owed; ok '^close S02$'; cs ask S02; ok '^asked [0-9]* close S02$'; N=$(sed -n 's/^asked \([0-9]*\) close S02$/\1/p' "$T/out"); K=.vid/decide/close/S02/$1; X=$(sed -n "s/^commit$TAB//p" $K/ask); ROWS=$(awk -F'\t' '$1 == "chunk" && $2 == "p1c1" { print $4 }' $K/ask); }
rep() { A=$(allof pass "$@" | sed 's/^ROW-005=pass$/ROW-005-T1=pass ROW-005-T2=pass/'); rq p1c1-1 "$X" alpha $A; rq p2c1-1 "$X" beta $A; fetch; cs decide S02; [ "$RC" = 0 ] || fail "decide failed ($RC)"; }
ask 1; for r in ROW-012 ROW-008 ROW-013 ROW-015 ROW-016 ROW-005; do case " $ROWS " in *" $r "*) ;; *) fail "S02's close leaves out $r: $ROWS" ;; esac; done
rep ROW-012=fail:a ROW-008=fail:b ROW-013=fail:c ROW-016=fail:d; no '^closed S02'; ok '^close-fix S02 ROW-012 ROW-016$'
ok '^close-waits S02 ROW-008$'; ok '^close-waits S02 ROW-013$'; for r in ROW-005 ROW-012 ROW-015 ROW-016; do no "^close-waits S02 $r\$"; done
awk -F'\t' '$1 == "row" && $4 == "ROW-005" && $5 != "passed" { f = 1 } END { exit f }' $K/read || fail "a transition of an open ticket is asked of an older commit: $(grep ROW-005 $K/read)"
# each fix in turn: the step stays open until every one is in; then a ticket of S04 merges last, which holds ROW-015: the next ask's commit holds it
pubfix 'ROW-012 ROW-016' S02; fetch; cs owed; no '^close S02$'; mg 31 "$TN"; fetch; cs owed; no '^close S02$'; mg 32 "$F8"; fetch; cs owed; no '^close S02$'; mg 33 "$F13"; mg 34 "$F15"
ask 2; [ "$X" = "$(git --git-dir="$T/code.git" rev-parse main)" ] || fail "the second ask's commit does not hold the ticket of S04 that holds a row it asks"
rep; no '^close-waits'; ok '^closed S02$'
# part 3, one chain on tickets the writer makes: S02's close finds its journey ROW-005 red; while it is failing, S03's ticket is amended and a second one of S03
# written, and both leave it to the closes; they merge; S03's close asks it, finds it red and waits, as S06's does, a third step that leaves it; the one fix ticket
# goes out and merges with all three closes open. Red once more, it is on the owner's list from S02's close, which asks, and from the two it holds; then green, all three close
T0=$T; trap 'rm -rf "$T0"' EXIT; T=$T0/c; mkdir -p "$T/r"; cd "$T0"; tw_toy "$T/toy"; tw_skel || { cp "$T/sk" "$T/out"; fail 'the skeleton round failed'; }
W=$CHECKS/writer.sh; mkdir -p .vid/round .vid/decide; sed 's/^open-tickets: .*/open-tickets: 9/' .vid/tw/settings > "$T/i"; { cat "$T/i"; printf 'close-chunk-minutes: 20\nclose-wait-minutes: 600\n'; } > .vid/tw/settings
part() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1" | sed -n 's/^- \([A-Z]*-[0-9]*\).*/\1/p' | paste -sd ' ' -; }
# leaves <file> <what>: ROW-005 stands under the ticket's second list, and not under its first
leaves() { case " $(part "$1" 'Left to the closes') " in *' ROW-005 '*) ;; *) part "$1" 'Left to the closes' > "$T/out"; fail "$2, written while ROW-005 is red, does not leave it to the closes" ;; esac; case " $(part "$1" 'Regression rows') " in *' ROW-005 '*) fail "$2 runs the red ROW-005" ;; esac; }
post() { tw_post "$@" || { cat "$T/werr" "$T/post" > "$T/out" 2>/dev/null; fail "the ticket was refused: $*"; }; }
# in_ <pr> <n>: ticket n merged, each row it holds accepted, or owed where its marks say so
in_() { mg "$1" "$2"; sh "$GS" tw-sync > /dev/null 2>&1; for r in $(sed -n 's/^- rows: //p' ".vid/tw/out/issue-$2.md"); do if grep -qE "^- $r marks: .*(owed-|seam)" ".vid/tw/out/issue-$2.md"; then state "$r" owed; else state "$r" accepted; fi; done; }
# ask3 <step> <k>: its close asked. rep3 <step> <k> [<row=state>…]: its two reports, a journey by its transitions, then decided
ask3() { cs ask "$1"; ok "^asked [0-9]* close $1\$"; }
rep3() { s3=$1; K=.vid/decide/close/$1/$2; shift 2; N=$(sed -n "s/^issue$TAB//p" $K/ask); X=$(sed -n "s/^commit$TAB//p" $K/ask)
  for c3 in $(awk -F'\t' '$1 == "chunk" { print $2 }' $K/ask); do ROWS=$(awk -F'\t' -v c="$c3" '$1 == "chunk" && $2 == c { print $4 }' $K/ask); A=''; for y in $(allof pass "$@"); do n3=$(cat .vid/tw/out/issue-*.md | grep "^> ${y%%=*} .*transitions:" | tail -n 1 | sed 's/.*transitions://' | grep -o ' [0-9][0-9]*\. ' | wc -l | tr -d ' ')
      if [ "$n3" = 0 ]; then A="$A $y"; else i3=1; while [ "$i3" -le "$n3" ]; do A="$A ${y%%=*}-T$i3=${y#*=}"; i3=$((i3 + 1)); done; fi; done
    rq "$c3-1" "$X" "$(awk -F'\t' -v c="$c3" '$1 == "chunk" && $2 == c { print $3 }' $K/ask)" $A; done; fetch; cs decide "$s3"; [ "$RC" = 0 ] || fail "decide failed ($RC)"; }
owes() { fetch; cs owed; for s in $1; do ok "^close $s\$"; done; for s in $2; do no "^close $s\$"; done; }
mg 20 1; tw_start S02 || fail 'S02 was refused'; post step S02; in_ 21 "$TW_N"; tw_start S03 || fail 'S03 was refused'; post step S03; N3=$TW_N; leaves "$TW_F" "S03's ticket"
owes S02 S03; ask3 S02; rep3 S02 1 ROW-005=fail:gone; ok '^close-fix S02 ROW-005$'; no '^closed S02'; grep -q '^row ROW-005 failing' .vid/tw/handed || fail 'the red row is not recorded failing'
sh "$W" name S03 D-003 > "$T/out" 2>&1 || fail 'the decision was not named'; post amend "$N3"; leaves "$TW_F" "S03's amended ticket"; in_ 22 "$N3"
FL='fix ROW-006 | ROW-006: x in chromium | close #90 of S03: none'; tw_hand "$FL"; post fix "$(printf '%s' "$FL" | cksum | cut -d' ' -f1)"; NA=$TW_N; leaves "$TW_F" "S03's second ticket"
nt step S06 ROW-901; printf -- 'none\n\n## Left to the closes\n\nNot run on this ticket.\n\n- ROW-005\n' >> ".vid/tw/out/issue-$TN.md"; in_ 23 "$NA"; mg 24 "$TN"
owes 'S03 S06' S02; for s in S03 S06; do ask3 "$s"; cut -d' ' -f1 ".vid/decide/close/$s/1/rows" | grep -qx ROW-005 || fail "$s's close does not ask the red ROW-005"; rep3 "$s" 1 ROW-005=fail:gone; ok "^close-waits $s ROW-005\$"; no '^close-fix'; no "^closed $s"; done
owes '' 'S02 S03 S06'; [ "$(grep -c '^fix ROW-005 ' .vid/tw/handed)" = 1 ] || fail 'the row has not one fix line'
L2=$(sed -n 's/^\(fix ROW-005 .*\) | stand-in: RM$/\1/p' .vid/tw/handed); post fix "$(printf '%s' "$L2" | cksum | cut -d' ' -f1)"; F5=$TW_N; qn "the close of S03, chunk .*ROW-005 waits on #$F5" | grep -q Q || fail "the owner's list does not say what S03's close waits on"
owes '' 'S02 S03 S06'; in_ 25 "$F5"; owes 'S02 S03 S06' ''
for s in S02 S03 S06; do ask3 "$s"; done; rep3 S02 2 ROW-005=fail:gone; ok '^close-twice S02 ROW-005$'; for s in S03 S06; do rep3 "$s" 2 ROW-005=fail:gone; ok "^close-waits $s ROW-005\$"; no "^closed $s"; done; owes '' 'S02 S03 S06'
for s in S03 S06; do qn "the close of $s, chunk .*ROW-005 waits on" | grep -q Q || fail "the owner's list does not say that $s's close waits on ROW-005"; done
Q3=$(qn 'the close of S02, ROW-005 failed again after its fix'); [ -n "$Q3" ] || fail 'the owner is not asked about the row red again'; sh "$QS" answer "$Q3" again 'one more fix' > "$T/out" 2>&1 || fail 'the answer was refused'
cs decide S02; ok '^close-fix S02 ROW-005$'; L2=$(sed -n 's/^\(fix ROW-005 .*\) | stand-in: RM$/\1/p' .vid/tw/handed | tail -n 1); post fix "$(printf '%s' "$L2" | cksum | cut -d' ' -f1)"; owes '' 'S02 S03 S06'; in_ 26 "$TW_N"; owes 'S02 S03 S06' ''
for s in S02 S03 S06; do ask3 "$s"; rep3 "$s" 3; ok "^closed $s\$"; done
echo 'step-tests-closes: ok'
