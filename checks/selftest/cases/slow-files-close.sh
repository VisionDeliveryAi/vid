#!/bin/sh
# Purpose: selftest case — the task for slow test files at a step's close (docs/specs/SLOW-TESTS-SPEC.md, R3, R5, R6 and section 4), checks/close.sh decide, on stage 1's toy and the
# fake gh. A step's green close raises, one task into the next stage; the next close, while that task is open, does not, and the one after its merge does. A ticket the writer refuses, and one
# that cannot be posted: the step closes, nothing is on record, the next close raises. In the last stage: its own task while a step of it has no ticket yet, none after that. An own question that
# gates `nothing` is no condition of the stage. GitHub manual: the task is written and held, nothing posted, a line on the owner's list; a declined one frees the next; after a switch to
# GitHub auto the held one goes out. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/closes.sh and slow-files.sh — the toy and its reports
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "${T:?}.k"' EXIT
fail() { echo "slow-files-close: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/okay.sh"
HOME=$T/home; export HOME; mkdir -p "$HOME"; . "$CHECKS/selftest/fixtures/closes.sh"; CL_NOASK=1; cl_toy; TL=$CHECKS/tell.sh; PX=''; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
. "$CHECKS/selftest/fixtures/slow-files.sh"; SFP=1; G=$T/gh; SF=.vid/decide/slow-files
ni() { ls "$G/issues" | grep -c .; }; rec() { if [ -f "$SF" ]; then grep -c . "$SF" || :; else echo 0; fi; }
# asks <step>: its close asked, every row's report sent green. shut <step> <file> <seconds>: that file slow in this close's run and in one before it, and the step decided; again a decided
# step is taken back first
asks() { fetch; cs ask "$1"; ok "^asked [0-9]* close $1\$"; N=$(sed -n "s/^asked \([0-9]*\) close $1\$/\1/p" "$T/out"); KS=.vid/decide/close/$1/1; X=$(sed -n "s/^commit$TAB//p" "$KS/ask"); ROWS=$(awk -F'\t' '$1 == "chunk" && $2 == "p1c1" { print $4 }' "$KS/ask"); rq p1c1-1 "$X" alpha $(allof pass); rq p2c1-1 "$X" beta $(allof pass); }
shut() { { grep -v "^closed $1 " .vid/tw/handed || :; } > "$T/h"; cat "$T/h" > .vid/tw/handed; KS=.vid/decide/close/$1/1; N=$(sed -n "s/^issue$TAB//p" "$KS/ask"); X=$(sed -n "s/^commit$TAB//p" "$KS/ask"); _r=$(awk -F'\t' '$1 == "chunk" { split($4, a, " "); print a[1]; exit }' "$KS/ask")
  NA=$((${NA:-1} + 1)); sf "req-$N-p1c1-$NA" alpha "$2|$_r again|$3"; sf "pr-70-aaaaaaaaaaaa-$NA" alpha "$2|$_r again|$(($3 + 1))"; fetch; cs decide "$1"; [ "$RC" = 0 ] || fail "decide exited $RC"; ok "^closed $1\$"; }
for s in S02 S03 S04; do asks "$s"; done; proved "$N"; keep; n0=$(ni)
# raised once at a step's close, none beside an open task, and the next once it is merged
shut S02 a.spec.js 400; ok '^slow-tests S02 1 files #[0-9]*$'; m=$(sed -n 's/^slow-tests S02 1 files #//p' "$T/out"); ok "^published $m\$"; B=$G/issues/$m/body; [ "$(ni)" = $((n0 + 1)) ] || fail 'not one ticket'
grep -qx -- '- serves: stage 2' "$B" && grep -q '^> a.spec.js: 6.67 minutes now' "$B" && grep -q ', the close of step S02, ' "$B" || { cp "$B" "$T/out"; fail 'the ticket'; }; [ "$(cut -f1-3 "$SF")" = "a.spec.js${TAB}400${TAB}t1" ] || fail 'the record'
grep -q "^slow-tests step=S02 files=1 task=t1:#$m " .vid/metrics-events || fail 'no event'
shut S03 b.spec.js 500; no '^slow-tests'; [ "$(rec)" = 1 ] && [ "$(ni)" = $((n0 + 1)) ] || fail 'raised beside an open task'
mt "$m"; shut S04 c.spec.js 500; ok '^slow-tests S04 1 files #'; [ "$(rec)" = 2 ] || fail 'the next close did not raise'
# a question on a file that stays slow holds no stage
sh "$QS" ask own 'Keep c.spec.js as it is, or split its criterion?' --gates nothing > "$T/out" 2>&1 || fail 'the question was refused'; cs conds 1; no '^6 own:'; back_
# refused by the writer; not posted: each said, the step closed, nothing on record, and the next close raises
{ grep -v '^engines ' .vid/tw/handed || :; } > "$T/h0"; grep '^engines ' .vid/tw/handed > "$T/en"; cat "$T/h0" > .vid/tw/handed; shut S02 a.spec.js 400; ok '^slow-tests S02 refused: '; [ "$(rec)" = 0 ] && [ "$(ni)" = "$n0" ] || fail 'a refused ticket'
cat "$T/en" >> .vid/tw/handed; mkdir -p "$T/b1"; printf '#!/bin/sh\n[ "$1 $2" != "issue create" ] || { echo "gh: no answer" >&2; exit 1; }\nexec %s "$@"\n' "'$(command -v gh)'" > "$T/b1/gh"; chmod +x "$T/b1/gh"; P0=$PATH; PATH=$T/b1:$PATH
shut S02 a.spec.js 400; PATH=$P0; ok '^slow-tests S02 not sent: '; [ "$(rec)" = 0 ] && [ "$(ni)" = "$n0" ] || fail 'a ticket not posted'; shut S03 a.spec.js 400; ok '^slow-tests S03 1 files #'; [ "$(rec)" = 1 ] || fail 'the next close did not raise it'; back_
# the last stage: none once each of its steps has a ticket, its own task before that
cp STAGES.md "$T/st0"; awk '/^STAGE-0*1[ |]/ { l = $0; next } { print } /^STAGE-0*2[ |]/ { print l }' "$T/st0" > "$T/st"; cat "$T/st" > STAGES.md   # stage 1's line last
shut S02 a.spec.js 400; no '^slow-tests'; [ "$(rec)" = 0 ] || fail 'raised in the last stage'; cp .vid/tw/log "$T/lg"; { grep -v ' step=S04 ' "$T/lg" || :; } > .vid/tw/log; shut S02 a.spec.js 400; ok '^slow-tests S02 1 files #'
m=$(sed -n 's/^slow-tests S02 1 files #//p' "$T/out"); grep -qx -- '- serves: stage 1' "$G/issues/$m/body" || fail "the last stage's task is not its own"; back_
# GitHub manual: written and held; none beside it; dropped in the owner's words, the next close raises the next file
cp .vid/plan/setup "$T/su" 2>/dev/null || : > "$T/su"; mkdir -p .vid/plan; printf 'setup-answered key=github-mode value="manual" words="the toy" at=2026-11-24T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied
shut S02 a.spec.js 400; ok '^slow-tests S02 1 files held$'; no '^published'; [ "$(ni)" = "$n0" ] && [ "$(rec)" = 1 ] && [ -f .vid/tw/tasks/t1.md ] || fail 'GitHub manual: not written and held'
sh "$QS" sync > /dev/null 2>&1 || fail 'the list'; grep 'tell-post:t1	' .vid/decide/queue/backlog > "$T/out" 2>/dev/null || :; ok 'to make slow test files faster: a.spec.js; it goes out on your word: the move task t1 '
shut S03 b.spec.js 500; no '^slow-tests'; [ "$(rec)" = 1 ] || fail 'raised beside a held task'; rm -rf "$T.m"; cp -pR "$T" "$T.m"
sh "$GS" tw-hand withdraw t1 --words 'leave it slow' > "$T/out" 2>&1 || fail 'the task was not dropped'; shut S04 b.spec.js 500; ok '^slow-tests S04 1 files held$'; [ "$(cut -f3 "$SF" | tail -n 1)" = t2 ] || fail 'a dropped task holds the next'
# back in GitHub auto, the held one goes out at the next close, and no other is made
cd /; rm -rf "$T"; mv "$T.m" "$T"; cd "$T/toy"; cat "$T/su" > .vid/plan/setup; shut S04 b.spec.js 500; ok '^slow-tests S04 1 files #[0-9]*$'; [ "$(rec)" = 1 ] && [ "$(ni)" = $((n0 + 1)) ] || fail 'the held task did not go out'
echo 'slow-files-close: ok'
