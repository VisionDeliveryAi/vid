#!/bin/sh
# Purpose: selftest case — a close's decide stopped part way leaves no work undone for good: each mark is written after the work it
# guards, so a redo finishes the work once. checks/close.sh on the toy and the fake gh, a close of three chunks: a scratch copy of
# checks/ whose plan.sh kills its caller when asked `change` stops the decide that writes a red row's fix line there; the redo with the
# real checks/ records one plan change, the fix line and its fixes record once, the row failing with one count and lined. A second
# stop, then a late chunk red on another row: the redo makes the stopped line's plan change and gives the new row a line of its own,
# never a second fix line for one red. The windows with no outside call to stop at are read in the scripts' text: the row's failing line before its acted mark; the fix line's two writes each guarded by
# its own record, both before the plan change, and that before the lined marks; a stage's passed and done marks after its steps' closed
# lines; a reopened step's withdrawn mark before its closed line is dropped. Env: CHECKS.
# selftest-reads: the whole tree — a scratch copy of checks/ (selftest/ left out) for the stopped decide; and the order in checks/close-decide.sh, checks/close-candidate.sh, checks/round.sh
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "close-fix-stopped: $*" >&2; cat "$T/out" 2>/dev/null >&2; exit 1; }
# the text-order checks, read at the end
pos() { awk -v s="$2" 'BEGIN { RS = "\001" } { print index($0, s); exit }' "$1"; }
before() { a=$(pos "$1" "$2"); b=$(pos "$1" "$3"); [ "$a" -gt 0 ] && [ "$b" -gt 0 ] && [ "$a" -lt "$b" ] || fail "$(basename "$1"): '$2' is not before '$3'"; }
# the toy: S01's ticket merged, its close asked in three chunks
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code; mkdir -p "$T/r"
cs() { RC=0; sh "$1/close.sh" decide S01 > "$T/out" 2>&1 || RC=$?; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; gh issue create -R $R --title t --body b --label ticket > /dev/null; tw_close 1
sh "$GS" tw-sync > /dev/null 2>&1; tw_start S01 || fail 'S01 was refused'; mkdir -p .vid/round .vid/decide .vid/tw/out
M=$(git --git-dir="$T/code.git" rev-parse main); printf 'close-chunk-minutes: 1\nclose-wait-minutes: 0\n' >> .vid/tw/settings
printf '# t\n\n## Header\n\n- number: 1\n- kind: skeleton\n\n## Rows\n\n> ROW-003 | behavior | a | b | n/a | x | REQ-001 | o\n- ROW-003 marks: none\n> ROW-004 | journey | j | b | n/a | x transitions: 1. a 2. b | REQ-001 | o\n- ROW-004 marks: journey\n\n## Regression rows\n\n- ROW-001\n- ROW-002\n- ROW-005\n- ROW-006\n' > .vid/tw/out/issue-1.md
printf 'published 1 kind=skeleton step=S01 rows=ROW-003,ROW-004 at=2026-11-09T10:00:00Z\n' >> .vid/tw/log; echo 2 > .vid/decide/merged-prs; printf '2\t1\t%s\t%s\n' "$M" "$M" > .vid/decide/merges
for r in ROW-003 ROW-004 ROW-001 ROW-002 ROW-005 ROW-006; do tw_hand "row $r accepted"; done; tw_hand 'engines alpha'; tw_hand 'candidate 1'
sh "$GS" tw-sync > /dev/null 2>&1
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
rep() { Q=req-$N-$1; shift; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s' "$M")"; rr_put "$Q" cases-alpha.xml "$(rr_cases "$@")"; send "$Q"; sh "$GS" results-fetch > /dev/null 2>&1; sh "$GS" round-read > .vid/round/read 2>/dev/null; }
sh "$CHECKS/close.sh" ask S01 > "$T/out" 2>&1 || fail 'the ask failed'; N=$(sed -n 's/^asked \([0-9]*\) close.*/\1/p' "$T/out"); [ -n "$N" ] || fail 'no ask'
K=.vid/decide/close/S01/1; [ "$(grep -c '^chunk' "$K/ask")" = 3 ] || fail "the close is not three chunks: $(cat "$K/ask")"
pcs() { grep -c '^plan-change what=other ' .vid/metrics-events 2>/dev/null || true; }
fl() { printf 'fix %s | %s: %s in alpha | close #%s of S01: req-%s-%s' "$1" "$1" "$1" "$N" "$N" "$2"; }
one() { [ "$(awk -v r="$1" '/^fix / { x = $0; sub(/ [|].*/, "", x); if (index(x " ", " " r " ")) n++ } END { print n + 0 }' .vid/tw/handed)" = 1 ] || fail "$1 is not in one fix line: $(grep '^fix ' .vid/tw/handed)"; grep -qxF "$1" "$K/lined" || fail "$1 is not lined"
  [ "$(grep -cxF "$1 close#$N" .vid/decide/counts)" = 1 ] || fail "$1 has not one count"; grep -qxF "row $1 failing | stand-in: close #$N" .vid/tw/handed || fail "$1 does not read failing"; }
# a scratch checks/ whose plan.sh kills its caller when asked `change`, before the change
mkdir "$T/ck"; for f in "$CHECKS"/* "$CHECKS"/.[!.]*; do [ -e "$f" ] || continue; [ "$(basename "$f")" = selftest ] || cp -R "$f" "$T/ck/"; done
printf '#!/bin/sh\n[ "${1:-}" != change ] || { kill -KILL "$PPID"; exit 1; }\nexec sh "%s/plan.sh" "$@"\n' "$CHECKS" > "$T/ck/plan.sh"
# p1c1 red on ROW-003, the other two chunks out: asked again; then lost, and the decide that writes ROW-003's fix line is stopped
rep p1c1-1 ROW-003=fail:broke ROW-004-T1=pass ROW-004-T2=pass; cs "$CHECKS"; grep -q '^close-again S01 p1c2' "$T/out" || fail 'the chunks out were not asked again'
cs "$T/ck"; [ "$RC" != 0 ] || fail 'the stub did not stop the decide'
grep -qxF "row ROW-003 failing | stand-in: close #$N" .vid/tw/handed || fail 'the stopped decide did not mark ROW-003 failing'
grep -qxF "$(fl ROW-003 p1c1-1) | stand-in: RM" .vid/tw/handed || fail "the stopped decide handed no fix line: $(grep '^fix ' .vid/tw/handed)"
[ "$(pcs)" = 0 ] || fail 'a plan change was recorded by the stopped decide'
# the redo, with the real checks/: the plan change made once, the fix line and its fixes record once, the row lined
cs "$CHECKS"; [ "$RC" = 0 ] || fail "the redo failed (exit $RC)"
[ "$(pcs)" = 1 ] || fail "the redo made $(pcs) plan changes, not one"; ! grep -q '^plan-refused' "$T/out" || fail 'the plan change was refused'
[ "$(grep -c '^fix ' .vid/tw/handed)" = 1 ] && [ "$(grep -c . "$K/fixes")" = 1 ] || fail "the fix line or its record is not there once: $(grep '^fix ' .vid/tw/handed)"; one ROW-003
# p1c2's late report red on ROW-001: its decide stopped in the plan change; then p1c3's late report red on ROW-005: the redo makes
# ROW-001's plan change and gives ROW-005 a line of its own, never a second line for ROW-001
rep p1c2-2 ROW-001=fail:gone ROW-002=pass; cs "$T/ck"; [ "$RC" != 0 ] || fail 'the stub did not stop the second decide'
grep -qxF "$(fl ROW-001 p1c2-2) | stand-in: RM" .vid/tw/handed || fail "the second stopped decide handed no fix line: $(grep '^fix ' .vid/tw/handed)"
rep p1c3-2 ROW-005=fail:lost ROW-006=pass; cs "$CHECKS"; [ "$RC" = 0 ] || fail "the second redo failed (exit $RC)"
[ "$(pcs)" = 3 ] || fail "the second redo left $(pcs) plan changes, not three"; [ "$(grep -c '^fix ' .vid/tw/handed)" = 3 ] && [ "$(grep -c . "$K/fixes")" = 3 ] || fail "not three fix lines: $(grep '^fix ' .vid/tw/handed)"
for r in ROW-003 ROW-001 ROW-005; do one "$r"; done
# a decide again changes nothing
cs "$CHECKS"; [ "$(pcs)" = 3 ] && [ "$(grep -c '^fix ' .vid/tw/handed)" = 3 ] || fail 'a read again acted again'
# the windows with no outside call: the order in the scripts' text
CD=$CHECKS/close-decide.sh; CC=$CHECKS/close-candidate.sh; RS=$CHECKS/round.sh
before "$CD" 'hfail "$r"' '>> "$K/acted"'
awk '/^decide_k\(\)/ { on = 1 } on { print }' "$CD" > "$T/dk"; awk '/^fixplan\(\)/ { on = 1 } on { print } on && /^decide_k\(\)/ { exit }' "$CD" > "$T/fp"
before "$T/dk" 'fixplan " $u"' 'while IFS=$TAB read -r r w cs'
before "$T/dk" 'grep -qxF "$l | stand-in: RM" "$HAND" || echo "$l | stand-in: RM" >> "$HAND"' 'fixplan "$new"'
before "$T/dk" 'grep -q "^$f$TAB" "$K/fixes" 2>/dev/null || printf' 'fixplan "$new"'
before "$T/fp" '"$HERE/plan.sh" change' '>> "$K/lined"'
before "$CC" 'echo "closed $x"' ': > "$K/passed"'; before "$CC" 'echo "closed $x"' ': > "$K/done"'
awk '/^reopen_\(\)/ { on = 1 } on { print } on && /^# / { exit }' "$RS" > "$T/reopen"; [ -s "$T/reopen" ] || fail 'round.sh has no reopen_'
before "$T/reopen" '> "$D/close/$s/$k/withdrawn"' 'put "$HAND" < "$L/h"'
before "$T/reopen" '> "$D/close/$s/withdrawn"' 'put "$HAND" < "$L/h"'
exit 0
