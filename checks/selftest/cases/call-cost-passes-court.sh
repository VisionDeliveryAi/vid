#!/bin/sh
# Purpose: selftest case — R12-SPEED's passes give what the ways they replaced gave, to the byte (§6). The old side is a copy of
# checks/ with the old bodies put back (fixtures/call-cost-old-passes.sh); the new side is checks/ itself. Both run the same commands on
# one generated project at one path under one fixed clock, the call's kept parts off, and their output, errors and exit are equal, on the
# project as generated and on each plant of it. Each side writes nothing under .vid/, so neither sees the other. A plant that shows
# nothing proves nothing: each names the lines the old side must print for it (shows), or must not where nothing is owed (hides).
# Part A, GitHub manual (cc_size 2: 8 tickets, 6 open): next.sh triggers, its --short, without replan.sh ready, changes and differ of
# each ticket; writer.sh due, due --why, at the applied commit, at HEAD and with a ticket named as closed, handovers and pending;
# plan.sh warnings; planner.sh rows, steps and teams. The plants: the team's changes and their answers; times; every ground writer.sh's
# due1 and amendset owe on; every ground a test joins a ticket on; tickets no longer open; a commit that cannot be read. GitHub auto
# (cc_ga 1): next.sh triggers and changes, with an aged ticket. Part B, on that project: plan.sh ready due, its --states, and admit of a
# step that may start and of one that may not; the plants: a prerequisite closed with a failing test, not closed, not closed with every test
# owed, paid, held or a known limit, closed, reset, tests a started step held, a hardening step under breadth first. The new side is there a
# copy of checks/ that also writes rd_blk's list out: never empty, and no step on it one the old side admits; empty in GitHub manual, which
# has no hold, and where the handed records cannot be read. Then a writing or an inventory that cannot be read, or an awk or a git
# that fails, ends the command by its own failure, never with an answer (P9-3). Last, the case is shown to fail: a new side with ownc's last resort changed
# from the applied commit to the one asked about, one whose mquiet reads the whole log for the closed-outside one, and two whose rd_blk
# forgets a state rule B lets pass, and the tests a started step held, are each named.
# To compare with a whole checks/ of another version: CC_OLD_CHECKS=<its path> sh <this case>. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/call-cost-old-passes.sh — the old side's bodies, put into a copy of checks/
# selftest-limit: 3600 s
set -eu
TOP=$(mktemp -d); trap 'chmod -R u+rw "$TOP" 2>/dev/null; rm -rf "$TOP"' EXIT
unset VIDM_OFF VIDM_DIR VID_COUNT_D VID_CALLER VID_WRITER_AT VID_WRITER_CLOSED VID_NEXT_NOREADY CLAUDE_CODE_SESSION_ID 2>/dev/null || :
fail() { echo "call-cost-passes-court: $*" >&2; exit 1; }
VIDD_OFF=1; export VIDD_OFF
# the fixed clock, as call-cost-parts-court's: 2026-12-10T09:00:00Z unless date is asked for another time; git's commits dated the same
mkdir -p "$TOP/clock"; cat > "$TOP/clock/date" <<'CLOCK'
#!/bin/sh
for a; do case $a in -j|-r|-d|-f|--date*|-v*) exec /bin/date "$@" ;; esac; done
if /bin/date -r 0 > /dev/null 2>&1; then exec /bin/date -r 1796893200 "$@"; else exec /bin/date -d @1796893200 "$@"; fi
CLOCK
chmod +x "$TOP/clock/date"; [ -x /bin/date ] || fail 'no /bin/date to fix the clock with'
GIT_COMMITTER_DATE='2026-12-10T09:00:00Z'; GIT_AUTHOR_DATE='2026-12-10T09:00:00Z'; GIT_CONFIG_GLOBAL=/dev/null; export GIT_COMMITTER_DATE GIT_AUTHOR_DATE GIT_CONFIG_GLOBAL
TB=$(printf '\t')
# side <folder>: the scripts of checks/ copied there, with what they read beside them, not the self-test
side() { cp -R "$CHECKS" "$1"; rm -rf "$1/selftest"; }
# old <folder>: each section of the fixture put in just before the last `case` at the start of a line of the script it names
old() { OP=$CHECKS/selftest/fixtures/call-cost-old-passes.sh
  for _s in $(sed -n 's/^#@ //p' "$OP"); do awk -v s="$_s" '/^#@ / { on = ($2 == s); next } on' "$OP" > "$TOP/sec"
    _l=$(grep -n '^case ' "$1/$_s" | tail -n 1 | cut -d: -f1); [ -n "$_l" ] || fail "$_s has no case to put the old bodies before"
    { sed "$((_l - 1))q" "$1/$_s"; cat "$TOP/sec"; sed -n "$_l,\$p" "$1/$_s"; } > "$TOP/x"; cat "$TOP/x" > "$1/$_s"; sh -n "$1/$_s" || fail "the old side's $_s does not parse"; done; }
OLD=$TOP/old; side "$OLD"; old "$OLD"; NEW=$CHECKS; [ -z "${CC_OLD_CHECKS:-}" ] || OLD=$CC_OLD_CHECKS
# gen <gm|ga> <size>: the project made in $TOP/<gm|ga>, kept whole in $TOP/<gm|ga>.0
gen() ( W=$TOP/$1; T=$W/t; HOME=$W/home; mkdir -p "$T" "$HOME"; export T HOME; PATH="$TOP/clock:$PATH"; export PATH
  . "$CHECKS/selftest/fixtures/call-cost.sh"; if [ "$1" = gm ]; then cc_size "$2"; cc_gen "$W/proj"; else cc_ga "$2" && pwd > "$W/where"; fi )
# ---- the comparison ----
K=''; P=''; n=0
# plant <gm|ga> <name>: the project as generated, again, to change; its records read after the change by run
plant() { K=$2; W=$TOP/$1; rm -rf "$W"; cp -Rp "$W.0" "$W"; T=$W/t; HOME=$W/home; FAKEGH=$T/gh; export T HOME FAKEGH
  if [ "$1" = gm ]; then P=$W/proj; else P=$(cat "$W/where"); fi; cd "$P"; mkdir -p .vid/next; R=$TOP/r/$K; mkdir -p "$R/old" "$R/new"; j=0; }
recs() { find .vid -type f ! -path '*/objects/*' 2>/dev/null | LC_ALL=C sort | while IFS= read -r _r; do printf '%s ' "$_r"; { cksum < "$_r"; } 2>/dev/null || echo; done; }
# on <side> <checks> <script> <argument>…: the command on that side, what it prints, its errors and its exit, its own path left out
on() { _o=$R/$1/$j; _c=$2; _s=$3; shift 3; _e=0; PATH="$TOP/clock:$T/bin:$PATH" sh "$_c/$_s" "$@" > "$_o.out" 2> "$_o.err" < /dev/null || _e=$?
  { cat "$_o.out"; echo "-- errors"; cat "$_o.err"; echo "-- exit $_e"; } | sed "s#$_c/#checks/#g" > "$_o"; rm -f "$_o.out" "$_o.err"; }
# both <script> <argument>…: on both sides, equal
both() { j=$((j + 1)); n=$((n + 1)); recs > "$TOP/rec0"; on old "$OLD" "$@"; recs > "$TOP/rec1"; on new "$NEW" "$@"; recs > "$TOP/rec2"
  cmp -s "$TOP/rec0" "$TOP/rec1" && cmp -s "$TOP/rec1" "$TOP/rec2" || { diff "$TOP/rec0" "$TOP/rec2" | head -n 6 >&2; fail "$K: $* wrote a record"; }
  cmp -s "$R/old/$j" "$R/new/$j" || { diff "$R/old/$j" "$R/new/$j" | head -n 20 >&2; fail "$K: \`$*\`${VID_WRITER_AT:+ at $VID_WRITER_AT}${VID_WRITER_CLOSED:+ with #$VID_WRITER_CLOSED closed} differs (above, < old, > new)"; }; }
# shows, hides <extended pattern>: a line of the newest command's old side, or none of it
shows() { grep -qE -- "$1" "$R/old/$j" || { cat "$R/old/$j" >&2; fail "$K: the plant shows no \`$1\`, so it proves nothing"; }; }
hides() { ! grep -qE -- "$1" "$R/old/$j" || { cat "$R/old/$j" >&2; fail "$K: \`$1\` is said, where nothing is owed"; }; }
athead() { VID_WRITER_AT=HEAD; export VID_WRITER_AT; both writer.sh due --why; unset VID_WRITER_AT; }
closed() { VID_WRITER_CLOSED=$1; export VID_WRITER_CLOSED; both writer.sh due --why; unset VID_WRITER_CLOSED; }
differs() { for _n in $(awk '$1 == "published" { print $2 }' .vid/tw/log | sort -un); do both next.sh differ "$_n" "$@"; done; }
# refused <text> <script> <argument>…: the new side alone, its own failure, the text on standard error and no line of an answer
refused() { _t=$1 _s=$2; shift 2; n=$((n + 1)); _e=0; PATH="$TOP/clock:$PATH" sh "$NEW/$_s" "$@" > "$TOP/o" 2> "$TOP/e" < /dev/null || _e=$?
  [ "$_e" != 0 ] && [ ! -s "$TOP/o" ] && grep -qF "$_t" "$TOP/e" || { cat "$TOP/o" "$TOP/e" >&2; fail "$K: $_s $* ended $_e, without \`$_t\` alone"; }; }
# broken <name> <script> <sed script>: a new side with that one fault; found <script> <argument>…: the newest comparison's command gives another
# answer on it than the old side gave
broken() { side "$TOP/mut-$1"; sed "$3" "$TOP/mut-$1/$2" > "$TOP/x"; ! cmp -s "$TOP/x" "$TOP/mut-$1/$2" || fail "the fault $1 changes nothing in $2"; cat "$TOP/x" > "$TOP/mut-$1/$2"; K=fault-$1; mkdir -p "$TOP/r/$K/new"; }
found() { _was=$R; _j=$j; R=$TOP/r/$K; on new "$TOP/mut-${K#fault-}" "$@"; R=$_was; ! cmp -s "$R/old/$_j" "$TOP/r/$K/new/$_j" || fail "the fault ${K#fault-} is not found: \`$*\` gives the same"; n=$((n + 1)); }
# the records' edits: lg <sed script>, the ticket log; hand <line>; body <n> <sed script>, a ticket's lines of the read; rows <n> <rows,>,
# what every line of a ticket holds; log <line>, a line added
lg() { sed "$1" .vid/tw/log > "$TOP/x"; ! cmp -s "$TOP/x" .vid/tw/log || fail "$K: the log is not changed by $1"; cat "$TOP/x" > .vid/tw/log; }
log() { printf '%s\n' "$1" >> .vid/tw/log; }
hand() { printf '%s | stand-in: the self-test\n' "$1" >> .vid/tw/handed; }
body() { sed "/^body$TB$1$TB/{
$2
}" .vid/round/read > "$TOP/x"; ! cmp -s "$TOP/x" .vid/round/read || fail "$K: the body of #$1 is not changed by $2"; cat "$TOP/x" > .vid/round/read; }
rows() { lg "s/^\(published $1 .* rows=\)[^ ]*/\1$2/"; }
ticket() { log "published $1 kind=step step=$2 rows=$3 reached= rulings= fix=- qhash=- plan=- base=$(git rev-parse HEAD) export=- parts=1 at=${4:-2026-12-10T09:00:00Z}"; }
# recut <sed script>: the plan block changed and recorded, as plan.sh change records it
recut() { sed "$1" .vid/RUN-STATE.md > "$TOP/x"; ! cmp -s "$TOP/x" .vid/RUN-STATE.md || fail "$K: the plan is not changed by $1"; cat "$TOP/x" > .vid/RUN-STATE.md
  awk '/^```vid-plan/ { on = 1; next } on && /^```/ { exit } on' .vid/RUN-STATE.md > "$TOP/x"; _h=$(git hash-object "$TOP/x" | cut -c1-12); cat "$TOP/x" > ".vid/plans/$_h.plan"
  printf 'plan-change what=rows hash=%s decision=20261210T090000Z-%s why="the plant" at=2026-12-10T09:00:00Z\n' "$_h" "$_h" >> .vid/metrics-events; }
# spec <sed script>: the inventory changed and committed; applied <commit>: the version the team has
spec() { sed "$1" INVENTORY.md > "$TOP/x"; ! cmp -s "$TOP/x" INVENTORY.md || fail "$K: the spec is not changed by $1"; cat "$TOP/x" > INVENTORY.md; git -c user.email=vid@selftest -c user.name=vid commit -qam 'the plant'; }
restate() { for _x; do spec "s/^\\($_x |[^|]*|[^|]*|[^|]*|[^|]*| \\)/\\1Each week: /"; done; }
applied() { printf '%s\n' "$1" > .vid/tw/applied; }

# list: a new side that also writes rd_blk's list to $TOP/blk. due: ready due on the old side and on that one, with --states and without, its list
# not empty, and the old side's admission holding each step it names; may, maynot <step> [<why>]: admit of it on both sides, ok or held
list() { side "$TOP/list"; sed 's#rd_blk > "$TMPD/rblk".*|| : > "$TMPD/rblk"$#&; cp "$TMPD/rblk" "'"$TOP"'/blk"#' "$TOP/list/plan.sh" > "$TOP/x"; ! cmp -s "$TOP/x" "$TOP/list/plan.sh" || fail "plan.sh's list is not read"; cat "$TOP/x" > "$TOP/list/plan.sh"; }
dues() { NEW=$TOP/list; rm -f "$TOP/blk"; both plan.sh ready due --states S05 S109; both plan.sh ready due; shows '^-- exit 0$'; NEW=$CHECKS; [ -f "$TOP/blk" ] || fail "$K: rd_blk was not run"; }
due() { dues; [ -s "$TOP/blk" ] || fail "$K: rd_blk names no step, so it is not tried"; _k=$j; for _x in $(cat "$TOP/blk"); do j=$((j + 1)); on old "$OLD" plan.sh admit "$_x"; n=$((n + 1)); shows "^admit$TB$_x${TB}held$TB"; done; j=$_k; }
# spared <pattern>: the newest command again on that side, the first awk whose arguments hold the pattern failing, with no word: one read that
# fails takes the list away, and no answer changes
spared() { _was=$R; _j=$j; R=$TOP/r/spared; mkdir -p "$TOP/bad" "$R/new"; rm -f "$TOP/blk" "$TOP/once"; _pa=$PATH
  printf '#!/bin/sh\ncase "$*" in %s) [ -e "%s" ] || { : > "%s"; exit 2; } ;; esac; exec %s "$@"\n' "$1" "$TOP/once" "$TOP/once" "$(command -v awk)" > "$TOP/bad/awk"; chmod +x "$TOP/bad/awk"
  PATH=$TOP/bad:$PATH; on new "$TOP/list" plan.sh ready due; PATH=$_pa; rm "$TOP/bad/awk"; R=$_was; n=$((n + 1)); [ -e "$TOP/once" ] || fail "$K: no awk holds $1"
  [ -f "$TOP/blk" ] && [ ! -s "$TOP/blk" ] && cmp -s "$R/old/$_j" "$TOP/r/spared/new/$_j" || { diff "$R/old/$_j" "$TOP/r/spared/new/$_j" >&2 || :; fail "$K: a read that failed once ($1) changes ready due, or leaves a list"; }; }
may() { both plan.sh admit "$1"; shows "^admit$TB$1${TB}ok$TB"; }
maynot() { both plan.sh admit "$1"; shows "^admit$TB$1${TB}held$TB.*$2"; }

# at <n> <time>: ticket n's line dated so; its own commit is the one applied then
at() { lg "/^published $1 /s/ at=[^ ]*/ at=$2/"; }
all() { both next.sh triggers; both next.sh changes; both writer.sh due --why; }

# ---- GitHub manual ----
gen gm 2 > "$TOP/gen.out" 2>&1 || { tail -n 20 "$TOP/gen.out" >&2; fail 'the GitHub manual project could not be generated'; }; mv "$TOP/gm" "$TOP/gm.0"
# as generated: tickets 2 and 3 (S01, S02) closed and accepted, 4 to 9 (S03 to S08) open, #6's test restated after it was written
plant gm generated
both next.sh triggers; shows "^counted${TB}restated${TB}ROW-017${TB}quoted differently in #6"; both next.sh triggers --short; both next.sh changes; for _n in 2 3 4 5 6 7 8 9 99; do both next.sh differ "$_n"; [ "$_n" != 6 ] || shows "^differ${TB}6${TB}ROW-017\$"; done
both next.sh differ 6 HEAD; both next.sh differ 6 "$(cat .vid/tw/applied)"; both next.sh differ 6 none; shows 'names no commit'
VID_NEXT_NOREADY=1; export VID_NEXT_NOREADY; both next.sh triggers; unset VID_NEXT_NOREADY
both writer.sh due; hides '^(amend|withdraw|new)'; athead; both writer.sh handovers; both writer.sh pending
both plan.sh warnings S09 S10 S11; shows '^warning'; both planner.sh rows; both planner.sh steps; both planner.sh teams
list; dues; [ ! -s "$TOP/blk" ] || fail "rd_blk names $(paste -sd' ' "$TOP/blk") in GitHub manual, which has no hold"

# the team's changes: #4 a test dropped, #5 one added, #6 reworded, #7 a test dropped and no kept body, #8 no recorded writing, #9 neither
plant gm team
body 4 's/ROW-006, //g'; body 5 's/ROW-002/ROW-002, ROW-050/'; body 6 's/one line/some lines/'; body 7 's/ROW-021, //g'; rm .vid/tw/body/issue-7 .vid/tw/out/issue-8.md .vid/tw/out/issue-9.md .vid/tw/body/issue-9
both next.sh changes; for _l in "dropped${TB}4${TB}ROW-006" "added${TB}5${TB}ROW-050" "dropped${TB}7${TB}ROW-021" "unread${TB}writing${TB}8"; do shows "^$_l"; done; both next.sh triggers; both next.sh differ 8; shows 'no recorded writing'
# answered: the dropped one by its evidence, #7's in the form from before BL-B1 (the whole body's hash), the added one; then one ViD moved
awk -F'\t' -v OFS='\t' '$1 == "added" || $1 == "dropped" { print $2, $1, $3, $5, "no", "2026-12-10T09:00:00Z", "ours" }' "$R/old/1" | awk -F'\t' -v OFS='\t' -v h="$(awk -F'\t' '$1 == "body" && $2 == 7 { print substr($0, 8) }' .vid/round/read | git hash-object --stdin)" '$1 == 7 { $4 = h } { print }' > .vid/next/team-answers
all; both next.sh changes; hides "^(added|dropped)"
: > .vid/next/team-answers; printf '4\tmoved\tROW-006\t-\t-\t2026-12-10T09:00:00Z\tours\n' > .vid/next/team-answers; both next.sh changes; hides "^dropped${TB}4"; shows "^dropped${TB}7"

# time: three accepted step tickets, two to four days each, and the others nine days out
plant gm time
for _n in 3 4 5 6 7; do at "$_n" 2026-12-01T09:00:00Z; done; { printf 'step-3 3 c at=2026-12-03T09:00:00Z\nstep-4 4 c at=2026-12-04T09:00:00Z\nstep-5 5 c at=2026-12-05T10:30:00Z\n'; } > .vid/decide/accepted-at
both next.sh triggers; shows 'step-slow.*#6'; hides 'step-slow.*#8'

# two applied commits, tickets written at each: at the second, tests restated (one of them a closed ticket's) and one retired
plant gm applied
A=$(cat .vid/tw/applied); restate ROW-001 ROW-006 ROW-017 ROW-028; spec '/^ROW-022 /d'; applied "$(git rev-parse HEAD)"
printf '%s\t%s\n' "$A" 2026-12-01T00:00:00Z "$(git rev-parse HEAD)" 2026-12-09T00:00:00Z > .vid/tw/applied.log; for _n in 3 4 5 6 7; do at "$_n" 2026-12-05T00:00:00Z; done
all; for _l in 'amend 4' 'why 4 reset ROW-006' 'amend 6' 'amend 7' 'why 7 retired ROW-022' 'new step S02' 'followup S02 ROW-001'; do shows "^$_l\$"; done; hides '(amend|why) (5|8)( |$)'
both writer.sh handovers; both writer.sh handovers 4 5; closed 4; hides '^amend 4'; closed '4 6 7'; both next.sh triggers --short
# then one test moved between steps, one out of the plan, and a step started that no ticket holds
recut '/^step S07 /s/ROW-027 //; /^step S05 /s/ROW-017/ROW-017 ROW-027/; /^step S08 /s/ROW-033 //'; printf 'step-start step=S09 plan=- base=- at=2026-12-10T09:00:00Z\n' >> .vid/metrics-events
K=plan; all; for _l in 'amend 8' 'amend 9' 'new step S09'; do shows "^$_l\$"; done; both writer.sh handovers; shows "^9${TB}a${TB}ROW-033"; closed '8 9'; both plan.sh warnings S09
# no applied.log: a ticket's commit is the applied one, whatever commit is asked about
plant gm nolog
restate ROW-006; both writer.sh due --why; hides '^(amend|why)'; athead; shows '^amend 4$'; shows '^why 4 reset ROW-006$'
# a commit the log names that is no commit owes nothing; a spec impact cannot read is said, for each ticket it is asked for
printf '%s\t%s\n' 1111111111111111111111111111111111111111 2026-12-01T00:00:00Z > .vid/tw/applied.log; athead; hides '^(amend|why)'
rm .vid/tw/applied.log; { echo '[ "$1" != --failifs ] || { echo "prd.sh: refused" >&2; exit 1; }'; cat checks/prd.sh; } > "$TOP/x"; cat "$TOP/x" > checks/prd.sh; K=unread; athead; shows 'could not be read'

# what a ticket is withdrawn for: its step gone from the plan (#8), no row left in it (#7), retired= alone (#6), a fix ticket's every test a
# known limit (#40); and a reached ticket beside them
plant gm withdrawn
recut '/^step S07 /d; /^step S06 /s/rows: [^|]*/rows: /; /^step S05 /s/ROW-017/ROW-017 ROW-021 ROW-022 ROW-023 ROW-024 ROW-025 ROW-026/'; lg '/^published 6 /s/ rows=ROW-017 / rows=- retired=ROW-017 /'
log 'published 40 kind=fix step=S03 rows=ROW-006 reached= rulings= fix=K1 qhash=- plan=- base=none export=- parts=1 at=2026-12-10T09:00:00Z'; hand 'row ROW-006 known-limit'
log 'published 41 kind=reached step=- rows=ROW-002 reached=ROW-002 rulings= fix=- qhash=- plan=- base=none export=- parts=1 at=2026-12-10T09:00:00Z'
all; for _l in '6 retired=ROW-017$' '7 ' '8 ' '40 limits=ROW-006$'; do shows "^withdraw $_l"; done; both writer.sh handovers

# what a test joins: #4 closed outside and #5 withdrawn with its step kept, each beside a newer ticket of its step, owed what only they held
plant gm joins
log 'withdrawn 4 decision=closed-outside at=2026-12-10T09:00:00Z'; log 'withdrawn 5 decision=20261210T090000Z-000000000000 what=rows kept=S04 at=2026-12-10T09:00:00Z'
ticket 31 S03 ROW-006,ROW-007; ticket 32 S04 ROW-002,ROW-009; ticket 33 S05 -; lg 's/^\(published 33 .* rows=\)- /\1ROW-017 /'
all; shows '^amend 31$'; shows '^amend 32$'; hides '(amend|withdraw|why) (4|5|6|33)( |$)'
# a test joins two open tickets' step: the newest takes it, the other when the newest is closed; none when it is accepted, a known limit, or of the class
# later (ROW-020)
recut '/^step S05 /s/ROW-017/ROW-017 ROW-039/; /^step S09 /s/ROW-039 //'; K=newest; all; shows '^amend 33$'; hides '^amend 6$'; closed 33; shows '^amend 6$'
hand 'row ROW-039 accepted'; K=accepted; both writer.sh due; hides '^amend (6|33)$'; hand 'row ROW-039 known-limit'; recut '/^step S05 /s/ROW-039/ROW-039 ROW-020/'; K=limit; both writer.sh due; hides '^amend (6|33)$'; shows '^amend 31$'

# tickets no longer open: #9 withdrawn and #8 closed, each of whose rows left its step
plant gm notopen
recut '/^step S07 /s/ROW-027 //; /^step S08 /s/ROW-033 //'; log 'withdrawn 9 decision=- what=rows at=2026-12-10T09:00:00Z'; both writer.sh due; shows '^amend 8$'; hides ' 9$'; closed 8; hides ' 8$'

# ---- GitHub auto ----
gen ga 1 > "$TOP/gen.out" 2>&1 || { tail -n 20 "$TOP/gen.out" >&2; fail 'the GitHub auto project could not be generated'; }; mv "$TOP/ga" "$TOP/ga.0"
plant ga auto; both next.sh triggers; both next.sh changes; both writer.sh due
# three accepted tickets and an open one nine days out, its body naming a test its writing does not
for _n in 3 4 5; do at "$_n" 2026-12-01T09:00:00Z; done; printf 'step-3 3 c at=2026-12-03T09:00:00Z\nstep-4 4 c at=2026-12-04T09:00:00Z\nstep-5 5 c at=2026-12-05T10:30:00Z\n' > .vid/decide/accepted-at
ticket 20 S105 ROW-1100 2026-12-01T09:00:00Z; sed -e 's/ROW-[0-9]*/ROW-1100/g' -e 's/#5/#20/g' .vid/tw/out/issue-5.md > .vid/tw/out/issue-20.md
printf 'issue\t20\tticket\t\t2026-12-01T00:00:00Z\nticket\t20\tOPEN\t-\t2026-12-01T09:00:00Z\nbody\t20\tROW-1100, ROW-1101\n' >> .vid/round/read
K=aged; both next.sh triggers; shows 'step-slow.*#20'; both next.sh changes; shows "^added${TB}20${TB}ROW-1101"; both next.sh differ 20; both plan.sh warnings S105

# part B, the steps ready due asks the admission about: S100 builds on S04, S04 on S02 and S03, S101 to S109 each on the one before
plant ga ready; due; may S02; maynot S04 'S02, which is not closed'; maynot S101 'S100, which is closed, but its rows'
steprows() { sh "$OLD/plan.sh" parse 2>/dev/null | awk -F'\t' -v s=" $* " '$1 == "row" && index(s, " " $3 " ") { print $2 }'; }
for _r in $(steprows S01 S02 S03 S04 S100 S101 S102 S103); do hand "row $_r accepted"; done; for _s in S01 S02 S03; do hand "closed $_s"; done
K=notclosed; due; shows '^ready-due S05$'; shows '^ready-due S101$'; maynot S100 'S04, which is not closed'
_i=0; for _r in $(steprows S04); do _i=$((_i + 1)); hand "row $_r $(echo 'owed paid held' | cut -d' ' -f"$_i")"; done; [ "$_i" = 3 ] || fail "S04 holds $_i tests, not 3"
K=owed; due; may S100; both plan.sh ready due; broken state plan.sh '/^rd_blk() /,/^ready_() /s/(owed|paid|held|/(paid|held|/'; found plan.sh ready due
hand 'row ROW-009 known-limit'; K=limit; due; may S100; hand 'row ROW-009 accepted'; hand 'row DIF-001 accepted-by-ruling'; hand 'closed S04'; K=closed; due; may S100
hand 'row ROW-009 reset'; K=reset; due; maynot S100 'S04, which is closed, but its rows ROW-009 '
if chmod 000 .vid/tw/handed && ! cat .vid/tw/handed > /dev/null 2>&1; then K=unreadable; dues; [ ! -s "$TOP/blk" ] || fail 'rd_blk names steps by handed records it could not read'; fi; chmod 644 .vid/tw/handed
# S04 started, and its ROW-009 the one test of S105, which builds on S104, not settled: neither rule is asked of it; S109 named S.4, which
# is itself, never S04 read by a pattern: held
printf 'step-start step=S04 plan=%s base=- at=2026-12-10T09:00:00Z\n' "$(sed -n 's/^plan-change .* hash=\([0-9a-f]*\) .*/\1/p' .vid/metrics-events | tail -n 1)" >> .vid/metrics-events
recut '/^step S04 /s/ROW-009 //; /^step S105 /s/rows: [^|]*/rows: ROW-009 /; s/^step S109 /step S.4 /'; K=charged; due; may S105; maynot S.4 'S108, which is not closed'; maynot S106 'S105, which is not closed'
both plan.sh ready due; broken charged plan.sh '/^rd_blk() /,/^ready_() /s/if (!($2 in CH)) NEW/NEW/'; found plan.sh ready due
K=charged; spared "*'\"step-start\" || \$1 == \"plan-change\"'*"; spared "*'(closed|row)'*"
# breadth first: S05, on a closed step, and S105, its test a started step's, are hardening steps
awk '{ print } /^plan:/ { print "strategy: breadth-first" }' .vid/RUN-STATE.md > "$TOP/x"; cat "$TOP/x" > .vid/RUN-STATE.md
recut '/^step S05 /s/$/ | kind: hardening/; /^step S105 /s/$/ | kind: hardening/; /^step S107 /s/$/ | kind: hardening/'; K=hardening; due; may S05; maynot S105 'the graded gate'; maynot S107 'the graded gate'

# ---- a check that breaks never answers as if it passed (P9-3) ----
plant gm broken; both next.sh differ 6; shows "^differ${TB}6"
if chmod 000 .vid/tw/out/issue-6.md && ! cat .vid/tw/out/issue-6.md > /dev/null 2>&1; then _t='issue-6.md cannot be read'
  refused "$_t" next.sh differ 6; both next.sh differ 4; refused "$_t" next.sh triggers; refused "$_t" plan.sh warnings S09; refused "$_t" planner.sh rows
  lg '/^published 6 /s/kind=step/kind=fix/'; refused "$_t" next.sh triggers   # a fix ticket's header, which the planner does not read
  chmod 644 .vid/tw/out/issue-6.md; chmod 000 INVENTORY.md; refused 'INVENTORY.md cannot be read' next.sh differ 6; chmod 644 INVENTORY.md; fi
# bad <program> <pattern>: that program, first on the path, failing where its arguments hold the pattern
bad() { mkdir -p "$TOP/bad"; printf '#!/bin/sh\ncase "$*" in %s) echo "%s: failed" >&2; exit 2 ;; esac; exec %s "$@"\n' "$2" "$1" "$(command -v "$1")" > "$TOP/bad/$1"; chmod +x "$TOP/bad/$1"; }
P0=$PATH; bad awk '*differ*'; PATH="$TOP/bad:$PATH"; refused 'awk: failed' next.sh differ 6; rm "$TOP/bad/awk"; bad git '"show HEAD:INVENTORY.md"'; refused 'INVENTORY.md cannot be read at HEAD' next.sh differ 6 HEAD; PATH=$P0
git rm -q --cached INVENTORY.md; git -c user.email=vid@selftest -c user.name=vid commit -qm 'the plant'; refused 'INVENTORY.md cannot be read at HEAD' next.sh differ 6 HEAD

# ---- the case can fail ----
plant gm ownc; restate ROW-006; athead; shows '^why 4 reset'; broken ownc writer.sh 's/-v APL="$(applied)"/-v APL="$AT"/'; VID_WRITER_AT=HEAD; export VID_WRITER_AT; found writer.sh due --why; unset VID_WRITER_AT
plant gm mquiet; log 'withdrawn 4 decision=closed-outside at=2026-12-10T09:00:00Z'; ticket 31 S03 ROW-006,ROW-007; both writer.sh due; shows '^amend 31$'; broken mquiet writer.sh '/^mquiet() /,/^}/s#-v LC="$T/lgc"#-v LC="$T/./lg"#'; found writer.sh due
echo "call-cost-passes-court: $n comparisons, the new way and the old the same to the byte"
