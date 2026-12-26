#!/bin/sh
# Purpose: selftest case — the early reader beside the builder (the testing strategy, part N), GitHub auto's dev side, on a fake claude and
# a code repository of its own. start: the role test-reader, TR, once a ticket, beside a builder that still works. doubts <n>: `none` with
# no reader, or one that returns none; the doubts it returns, for one test author's pass, a line out of form said and left out. doubts <n>
# settle: refused while the builder works; at once, and with no git call, where there is no doubt; the pass's commit merged into the ticket's
# branch, so untouched.sh passes; each doubt repaired, standing with its reason, or open, one with no answer and a repair with no commit
# among them; a row's first open doubt of a wrong product a break's, every other the graders'; said again the same; past its limit from the
# builder's end the pass, or the reader, is stopped, nothing merged and its doubts open. run.sh grade --doubts: a grade that leaves one
# unanswered refused, nothing pushed; answered by either reader, or by the row's breached test line, pushed, grade.txt as ViD reads it and
# the answers beside it. wait gives a builder's notes while it works, each once. A ticket with no two graders has no early reader; a break line ends once its break has run. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh, devagent/test-manager/run.sh, devagent/test-manager/untouched.sh — the scripts it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; RUN=$RT/devagent/test-manager/run.sh
T=$(cd "$(mktemp -d)" && pwd -P)
# an agent a failure left is stopped by its recorded pid alone
trap 'for p in "$T"/work/agents/*/pid; do [ ! -f "$p" ] || kill -TERM "$(cat "$p")" 2>/dev/null || true; done; rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME" "$T/bin"
fail() { echo "devagent-test-reader: $*" >&2; sed 's/^/  | /' "$T/out" >&2 2>/dev/null || true; exit 1; }
gc() { _d=$1; shift; git -C "$_d" -c user.email=a@b -c user.name=a commit -q "$@"; }
git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main
git init -q "$T/s"; mkdir "$T/s/t"; echo product > "$T/s/app"; git -C "$T/s" add -A; gc "$T/s" -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main
for n in 7 8 9 10 11 12; do git -C "$T/s" checkout -q -B "ticket-$n" 2>/dev/null; echo weak > "$T/s/t/one.$n"; git -C "$T/s" add -A; gc "$T/s" -m tests -m 'Role: TA'; git -C "$T/s" push -q "$T/code.git" "HEAD:refs/heads/ticket-$n"; done
W=$T/work; mkdir -p "$W/clones" "$W/tickets"; DM_WORK=$W; export DM_WORK
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$W/dm-note.txt"; printf 'repo: %s\n' "$T/code.git" > "$W/dev-setup.txt"
for n in 7 8 9 10 11 12; do printf -- '- kind: step\n- rows: ROW-001\n\n- T5 (GR, SR): two fresh GRs, each in its own blind copy\n' > "$W/tickets/$n-plain.md"; done   # each asks the two graders
# the fake claude: what it does in its clone, how long it works and what it hands back, by its role's name: do-<role>, for-<role>, say-<role>
cat > "$T/bin/claude" <<C
#!/bin/sh
r=\$(printf '%s\n' "\$2" | sed 's|.*/agents/\([a-z-]*\)\.md whole.*|\1|'); A=\$(printf '%s\n' "\$2" | sed 's|.*job note, \(.*\)/note, and do.*|\1|'); export A
printf '{"type":"system","subtype":"init","model":"%s"}\n' "$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM")"
[ ! -f "$T/do-\$r" ] || sh "$T/do-\$r" > /dev/null 2>&1
sleep "\$(cat "$T/for-\$r" 2>/dev/null || echo 0)"
printf '{"type":"result","subtype":"success","is_error":false,"duration_ms":1000,"num_turns":1,"result":"%s"}\n' "\$(sed 's/"/\\\\"/g' "$T/say-\$r" 2>/dev/null | awk '{ printf "%s%s", (NR > 1 ? "\\\\n" : ""), \$0 }')"
C
chmod +x "$T/bin/claude"; DM_AGENT_CLAUDE=$T/bin/claude; export DM_AGENT_CLAUDE
printf '#!/bin/sh\nexit 0\n' > "$T/bin/gh"; chmod +x "$T/bin/gh"; PATH=$T/bin:$PATH; export PATH   # a GitHub with no comment there: start reads the ticket's (PT-20)
echo 'done' > "$T/say-builder"
# st <role> <n> [<more of the job note>]: ID, the agent started on ticket n in a clone of its own; its branch is checked out there
st() { _k=$(ls "$W/clones" | wc -l | tr -d ' '); C1=$W/clones/$1-$2-$_k; git clone -q -b "ticket-$2" "$T/code.git" "$C1" 2>/dev/null || fail "no clone for $1"; printf 'ticket: %s\nrows: none\n%s\n' "$2" "${3:-the job}" > "$W/job"; ID=$(sh "$DM" start "$1" "$W/job" "$C1" 2> "$T/out") || return 1; }
d() { RC=0; sh "$DM" doubts "$@" > "$T/out" 2>&1 || RC=$?; }
is() { [ "$RC" = "$1" ] && [ "$(cat "$T/out")" = "$2" ] || fail "$3: exit $RC, wanted $1 and: $2"; }
head_() { git -C "$T/code.git" rev-parse "refs/heads/ticket-$1"; }
DC=$W/clones/dm; git clone -q "$T/code.git" "$DC"
# no reader at all, as in a project of today, and a reader that returns none: nothing waits, beside a builder at work or after it
st builder 7 || fail 'a builder did not start'; sh "$DM" wait "$ID" > /dev/null 2>&1; d 7; is 0 none 'a ticket with no reader'; d 7 settle "$DC"; is 0 none 'the head run of a ticket with no reader'
echo 300 > "$T/for-builder"; echo none > "$T/say-test-reader"; st builder 7; B=$ID; st test-reader 7 || fail 'the early reader did not start beside the builder'; R7=$ID
[ "$(cat "$W/agents/$R7/role")" = TR ] || fail "the reader's role is $(cat "$W/agents/$R7/role")"; sh "$DM" wait "$R7" > /dev/null 2>&1 || fail 'the reader did not hand back'
sh "$DM" list > "$T/out"; grep -q "^alive $B " "$T/out" || fail 'the builder was not at work beside the reader'; d 7; is 0 none 'a reader that returns none'
if st test-reader 7; then fail 'a second early reader on one ticket'; fi; grep -q 'one a ticket' "$T/out" || fail 'a second early reader: no reason'
sh "$DM" stop "$B" > /dev/null; s=$(date +%s); mv "$T/code.git" "$T/gone.git"; d 7 settle "$DC"; mv "$T/gone.git" "$T/code.git"; is 0 none 'the head run of a ticket without doubts'   # the repository gone: no git call of it
[ $(($(date +%s) - s)) -le 5 ] && [ ! -e "$W/doubts-7.txt" ] || fail 'a ticket without doubts waited, or left a file'
# no graders, no early reader: a follow-up, a task's one grader, or a ticket not read yet
printf -- '- kind: step\n- follows: #7\n\n- T3 (TM): run every row\n' > "$W/tickets/13-plain.md"; printf -- '- kind: task\n\n- T5 (GR, SR): GR grades each line\n' > "$W/tickets/14-plain.md"
mkdir "$T/c13"; git init -q "$T/c13"; for n in 13 14 15; do printf 'ticket: %s\nrows: none\nthe job\n' "$n" > "$W/job"; ! sh "$DM" start test-reader "$W/job" "$T/c13" > "$T/out" 2>&1 && grep -q "ticket #$n asks no grade by two readers" "$T/out" || fail "an early reader on ticket $n, which has no two graders"; done
# doubts, judged while the builder works; a reader still reading says so
D1='doubt ROW-001 [1] | wrong: a product that never writes the file | look for the file'; D2='doubt ROW-002 (2) | right: one that answers in another order | compare as a set'
D3='doubt ROW-003 [1] | wrong: a product that keeps the old value | read it again'; D4='doubt ROW-003 [+2] | wrong: one that tells nobody | read the outbox'; D5='doubt ROW-004 [1] | wrong: one that says "saved" too soon | read the store'
printf 'I read them.\n- %s\n%s\n%s\n%s\n%s\ndoubt ROW-005 | it looks weak\n' "$D1" "$D2" "$D3" "$D4" "$D5" > "$T/say-test-reader"; echo 3 > "$T/for-test-reader"
echo 'echo made > app; git add -A; git -c user.name=a -c user.email=a@b commit -qm product -m "Role: BU"; git push -q origin HEAD:refs/heads/ticket-8; [ -f "'"$T"'/go" ] || while [ ! -f "'"$T"'/go" ]; do sleep 1; done' > "$T/do-builder"; echo 0 > "$T/for-builder"
st builder 8; B=$ID; st test-reader 8; R8=$ID; d 8; is 75 reading 'a reader still reading'; sh "$DM" wait "$R8" > /dev/null 2>&1; d 8
[ "$RC" = 0 ] && [ "$(sed -n '/^judge 5$/,$p' "$T/out")" = "judge 5
doubts:
$D1
$D2
$D3
$D4
$D5" ] && grep -q 'no doubt in its form: doubt ROW-005 | it looks weak' "$T/out" || fail "the doubts for the author's pass ($RC)"
echo 'echo strong > t/one.8; git add -A; git -c user.name=a -c user.email=a@b commit -qm repair -m "Role: TA"' > "$T/do-test-author"
printf '%s\n' 'doubt ROW-001 [1] repaired' '- doubt ROW-002 (2) stands — the row names the order' 'doubt ROW-003 [1] open' 'doubt ROW-004 [1] stands' > "$T/say-test-author"
st test-author 8 "beside: the builder
$(sed -n '/^doubts:/,$p' "$T/out")"; A8=$ID; sh "$DM" wait "$A8" > /dev/null 2>&1; d 8; is 0 "judged $A8" "the author's pass ended"
H0=$(head_ 8); d 8 settle "$DC"; [ "$RC" = 1 ] && grep -q 'has not handed back' "$T/out" && [ "$(head_ 8)" = "$H0" ] || fail "settled while the builder works ($RC)"
: > "$T/go"; sh "$DM" wait "$B" > /dev/null 2>&1 || fail 'the builder did not hand back'; d 8 settle "$DC"; H=$(head_ 8)
[ "$H" != "$H0" ] && git -C "$T/code.git" merge-base --is-ancestor "$H0" "$H" && [ "$(git -C "$T/code.git" show "$H:t/one.8")" = strong ] && [ "$(git -C "$T/code.git" show "$H:app")" = made ] || fail 'the repaired test is not on the branch beside the product'
git -C "$T/code.git" log -1 --format=%B "$H" | grep -qx 'Role: DM' || fail 'the merge names no role'
WANT="settled 8: 1 repaired, 1 stands, 3 open
head $H
retested: ROW-001
break ROW-003 | a product that keeps the old value
break ROW-004 | one that says \"saved\" too soon
doubts:
$D4"
is 0 "$WANT" 'the doubts settled'; git -C "$DC" fetch -q origin; sh "$RT/devagent/test-manager/untouched.sh" "$DC" "$H" > "$T/out" 2>&1 || fail 'the check names the repaired test'
WANT=$(printf '%s\n' "$WANT" | grep -v '^head '); d 8 settle "$DC"; is 0 "$WANT" 'settled, said again'; d 8; is 0 "$WANT" 'the doubts of a settled ticket'; [ "$(head_ 8)" = "$H" ] || fail 'said again, it moved the branch'
# a break asked is asked once: its line stands while its patch has no run of that row's fault after it, one that could not run, one stopped, or one of another ticket, and no longer
mkdir -p "$W/faults/8" "$W/runs/r1/faults/ROW-003" "$W/runs/r2/faults/ROW-003"; echo x > "$W/runs/r1/faults/ROW-003/cases-alpha.xml"; touch -t 202001010000 "$W/runs/r1/faults/ROW-003/cases-alpha.xml"; echo p > "$W/faults/8/ROW-003.patch"; touch -t 202001020000 "$W/faults/8/ROW-003.patch"
echo 'the patch did not apply' > "$W/runs/r2/faults/ROW-003/inconclusive.txt"; printf 'ROW-003\tfaults/9/ROW-003.patch\t\t\n' > "$W/runs/r2/list"
d 8; is 0 "$WANT" 'a break with no run yet'; echo x > "$W/runs/r2/faults/ROW-003/cases-alpha.xml"; d 8; is 0 "$WANT" "a break of another ticket's run"; printf 'ROW-003\t%s/faults/8/ROW-003.patch\t\t\n' "$W" > "$W/runs/r2/list"
echo 3 > "$W/runs/r2/exit"; d 8; is 0 "$WANT" 'a break whose run was stopped'; echo 0 > "$W/runs/r2/exit"
d 8; is 0 "$(printf '%s\n' "$WANT" | grep -v '^break ROW-003')" 'a break run once'; rm -r "$W/runs/r1" "$W/runs/r2" "$W/faults/8"
# a deploy-owed row takes no break: its doubt is the graders'; a repair with no commit is open. Past the limit from the builder's end the pass is stopped, nothing of it merged
rm -f "$T/do-builder" "$T/for-test-reader"; printf '%s\n%s\n' "$D1" "$D3" > "$T/say-test-reader"; printf -- '- ROW-003 marks: owed-staging\n' >> "$W/tickets/9-plain.md"; rm -f "$T/do-test-author"
printf '%s\n' 'doubt ROW-001 [1] repaired' 'doubt ROW-003 [1] open — it needs the service' > "$T/say-test-author"
st builder 9; B=$ID; st test-reader 9; sh "$DM" wait "$ID" > /dev/null 2>&1; sh "$DM" wait "$B" > /dev/null 2>&1; d 9 settle "$DC"; [ "$RC" = 4 ] && grep -qx 'judge 2' "$T/out" || fail "doubts with no author's pass, the time not over ($RC)"
st test-author 9 'beside: the builder
doubts:'; H0=$(head_ 9); d 9 settle "$DC"
is 0 "settled 9: 0 repaired, 0 stand, 2 open
break ROW-001 | a product that never writes the file
doubts:
$D3" 'a repair with no commit, and a deploy-owed row'; [ "$(head_ 9)" = "$H0" ] || fail 'a pass with no commit moved the branch'
echo 'echo late > t/one.10; git add -A; git -c user.name=a -c user.email=a@b commit -qm late -m "Role: TA"' > "$T/do-test-author"; echo 300 > "$T/for-test-author"
st builder 10; B=$ID; st test-reader 10; sh "$DM" wait "$ID" > /dev/null 2>&1; st test-author 10 'beside: the builder
doubts:'; A10=$ID; sh "$DM" wait "$B" > /dev/null 2>&1; H0=$(head_ 10); RC=0; DM_WAIT=1 sh "$DM" doubts 10 settle "$DC" > "$T/out" 2>&1 || RC=$?; is 75 running "the author's pass at work, the time not over"
s=$(date +%s); RC=0; DM_DOUBTS=3 sh "$DM" doubts 10 settle "$DC" > "$T/out" 2>&1 || RC=$?; [ $(($(date +%s) - s)) -le 20 ] || fail 'the head run was held past its limit'
is 0 "settled 10: 0 repaired, 0 stand, 2 open
break ROW-001 | a product that never writes the file
break ROW-003 | a product that keeps the old value" "the author's pass past the limit"; [ "$(head_ 10)" = "$H0" ] || fail 'a stopped pass was merged'
! kill -0 "$(cat "$W/agents/$A10/pid")" 2>/dev/null || fail 'the pass past the limit still runs'; grep -q "stopped $A10" "$W/dm-report.txt" || fail 'the stopped pass is not in the report'
echo 300 > "$T/for-test-reader"; st builder 11; B=$ID; st test-reader 11; R11=$ID; sh "$DM" wait "$B" > /dev/null 2>&1; RC=0; DM_DOUBTS=2 sh "$DM" doubts 11 settle "$DC" > "$T/out" 2>&1 || RC=$?; is 0 none 'a reader past the limit'
! kill -0 "$(cat "$W/agents/$R11/pid")" 2>/dev/null || fail 'the reader past the limit still runs'
# the graders' answers
f12=$(printf %s "$H" | cut -c1-12); gr() { printf 'by: GR\ncommit: %s\n' "$H"; cat; }
G1=$T/g1.txt; G2=$T/g2.txt; printf 'ROW-001 kept\nROW-003 kept\n' | gr > "$G1"; cp "$G1" "$G2"
gd() { RC=0; sh "$RUN" grade --setup "$W/dev-setup.txt" --ask "grade-pr-5-$f12" --file "$G1" --second "$G2" --doubts "$W/doubts-8.txt" > "$T/out" 2>&1 || RC=$?; }
gd; [ "$RC" = 1 ] && grep -qF "no answer to: $D4" "$T/out" && [ -z "$(git -C "$T/code.git" for-each-ref 'refs/heads/vid-results/*')" ] || fail "a grade that leaves a doubt unanswered ($RC)"
echo 'doubt ROW-003 [+2] answered — its test reads the outbox' >> "$G2"; gd; [ "$RC" = 0 ] || fail "a grade that answers ($RC)"; P=refs/heads/vid-results/grade-pr-5-$f12-1:grade-pr-5-$f12-1
[ "$(git -C "$T/code.git" show "$P/grade.txt")" = "$(cat "$G1")" ] || fail 'the grade ViD reads holds more than its rows'; git -C "$T/code.git" show "$P/doubts.txt" > "$T/out"; grep -qx 'doubt ROW-003 \[+2\] answered — its test reads the outbox' "$T/out" || fail 'the answer is not beside the grade'
sed -i.bak '/^doubt /d; s/^ROW-003 kept/ROW-003 breached test — nothing reads the outbox/' "$G1" "$G2"; gd; [ "$RC" = 0 ] || fail "a breached test line as the answer ($RC)"
sed -i.bak 's/^ROW-003 breached/ROW-003-T2 breached/' "$G1" "$G2"; gd; [ "$RC" = 0 ] || fail "a transition's breached test line as the answer ($RC)"
sed -i.bak 's/^ROW-003.*/ROW-003-T2 breached product — it tells nobody/' "$G1"; gd; [ "$RC" = 0 ] || fail "one reader's breached test line, the other's breached product ($RC)"
# the builder sent back after a head run says a test refuses a right product: that later pass is merged too, its row retested; one on a ticket with no doubt the same
echo 'echo right > t/two; git add -A; git -c user.name=a -c user.email=a@b commit -qm two -m "Role: TA"' > "$T/do-test-author"; printf 'refuses ROW-006 [1] repaired\n' > "$T/say-test-author"; rm -f "$T/for-test-author" "$T/do-builder" "$T/for-builder"
st builder 8; sh "$DM" wait "$ID" > /dev/null 2>&1; st test-author 8 'beside: the builder
refuses: ROW-006 [1] — it answers in minutes — the row says soon'; d 8 settle "$DC"; H=$(head_ 8); grep -qx "head $H" "$T/out" && grep -qx 'retested: ROW-001 ROW-006' "$T/out" && grep -qx 'settled 8: 1 repaired, 1 stands, 3 open' "$T/out" && [ "$(git -C "$T/code.git" show "$H:t/two")" = right ] || fail 'a later pass is not merged'
st test-author 7 'beside: the builder
refuses: ROW-006 [1] — the same'; d 7 settle "$DC"; is 0 "settled 7: 0 repaired, 0 stand, 0 open
head $(head_ 7)
retested: ROW-006" 'a pass with no doubt'
# a builder's notes while it works, each once
printf '%s\n' 'echo "fact: the clock jumps at the hour | touches: ROW-001" > "$A/up"' > "$T/do-builder"; echo 300 > "$T/for-builder"; st builder 8; n=0; while [ ! -s "$W/agents/$ID/up" ] && [ "$n" -lt 10 ]; do sleep 1; n=$((n + 1)); done
RC=0; DM_WAIT=2 sh "$DM" wait "$ID" > "$T/out" 2>&1 || RC=$?; is 75 'note: fact: the clock jumps at the hour | touches: ROW-001
running' "a builder's note"; RC=0; DM_WAIT=2 sh "$DM" wait "$ID" > "$T/out" 2>&1 || RC=$?; is 75 running "a builder's note, said again"; sh "$DM" stop "$ID" > /dev/null
# the same in DevAgent's own conversation, where a helper's end is its hand-back
printf 'agents: conversation\n' >> "$W/dm-note.txt"; hb() { ID=$(printf '%s\n' "$ID" | head -n 1); printf '%s\n' "$1" > "$W/agents/$ID/handback"; sh "$DM" done "$ID" 5 > /dev/null 2> "$T/out" || fail 'a helper was not written up'; }
st builder 12; ID=$(printf '%s\n' "$ID" | head -n 1); echo 'fact: it rounds down | touches: ROW-001' > "$W/agents/$ID/up"; RC=0; sh "$DM" wait "$ID" > "$T/out" 2>&1 || RC=$?; is 75 'note: fact: it rounds down | touches: ROW-001
running' "a helper's note"; hb 'done'; st test-reader 12; d 12; is 75 reading 'a helper still reading'; hb "$D1"; d 12 settle "$DC"; [ "$RC" = 4 ] && grep -qx 'judge 1' "$T/out" || fail "the doubts of a helper ($RC)"
st test-author 12 'beside: the builder
doubts:'; hb 'doubt ROW-001 [1] stands — the row names the file'; d 12 settle "$DC"; is 0 'settled 12: 0 repaired, 1 stands, 0 open' "a helper's pass"
echo 'devagent-test-reader: ok'
