#!/bin/sh
# Purpose: selftest case — the round says that a part's technical design is ViD's turn (TECH-DESIGN §8), checks/round.sh from a copy of checks/
# on the ticket writer's toy and the fake gh, in GitHub auto. S02 to S05 wait for the owner, S01 is ready but for a mark in .vid/plan/ready.
# (a) no mark: no `plan.sh designs` call, and nothing-left once S01 waits for the owner too. (b) the mark open: `design-due S01 <k> write` at
# every step, never nothing-left, and `ready-due S01`, which lacks only that, once. (c) its question asked: silent, nothing-left; answered:
# `design-due S01 <k> answer own:<id>`. (d) paused: silent and idle, never nothing-left; continued: said again. (e) the list unread:
# `error designs: …`, and no nothing-left. (f) waiting for a task's result: silent, and idle, never nothing-left; (a2) so too for a step accepted already. (g) settled `none` with no ticket open: next publishes
# S01. (h) a mark on S01, started: said, the readiness lines as before. (i) GitHub manual: nothing said, no `designs` call. The copy's plan.sh logs its calls;
# while the shipped one has no `designs`, a stand-in answers it, and `ready`, on the record's forms. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export T
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "design-due-round: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; CK=$T/ck; mkdir "$CK"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$CK/"; done; mv "$CK/plan.sh" "$CK/plan-real.sh"
GS=$CK/github.sh; P=$CK/plan.sh
cat > "$P" <<'S'
#!/bin/sh
# Purpose: plan.sh, its calls logged; the marks of .vid/plan/ready answered here while the real one has no `designs`
echo "$*" >> "$T/log"; R=$(dirname "$0")/plan-real.sh; F=.vid/plan/ready; A=.vid/decide/queue/answers; W=$T/pw.$$
[ ! -f "$T/bad" ] || [ "$1 ${2:-}" != 'designs due' ] || { echo 'ViD plan: refused — line 1 is no mark' >&2; exit 1; }
if grep -q '^designs_()' "$R" || { [ "$1" != designs ] && [ "$1" != ready ]; } || [ ! -f $F ]; then exec sh "$R" "$@"; fi
# a mark a line: step, number, tests, open|waiting, what (due) or what it waits for
awk -v A="$A" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); N[x[2]] = 1 } }
  $1 == "finding" && $4 == "design" { k = $2 "\t" $3; h = $0; sub(/ *[|].*/, "", h); split(h, w, " "); I[k] = w[5]; O[++n] = k } $1 == "settled" { H[$2 "\t" $3] = $4; V[$2 "\t" $3] = $5 }
  END { for (i = 1; i <= n; i++) { k = O[i]; if (H[k] == "none") continue
    if (H[k] == "") print k "\t" I[k] "\topen\twrite"; else if (H[k] == "question" && (V[k] in N)) print k "\t" I[k] "\topen\tanswer " V[k]
    else print k "\t" I[k] "\twaiting\t" (H[k] == "task" ? "task:" : "") V[k] } }' $F > "$W.m"
if [ "$1" = designs ] && [ $# = 1 ]; then awk -F'\t' '{ print "design " $1 " " $2 " " ($4 == "open" ? "open" : "waiting " $5) " | a question" }' "$W.m"; exit 0; fi
if [ "$1" = designs ]; then awk -F'\t' '$4 == "open" { print "design-due " $1 " " $2 " " $5 }' "$W.m"; exit 0; fi
if [ "${3:-}" = settle ] && grep -q "^finding $2 $4 design " $F; then if [ "$5" = none ]; then set -- "$2" "$4" none - "$6"; else set -- "$2" "$4" "$5" "$6" "$7"; fi; echo "settled $1 $2 $3 $4 at=x | $5" >> $F; exit 0; fi
case ${3:-} in read|settle) exec sh "$R" "$@" ;; esac
cp $F "$W.f"; awk '$1 == "finding" && $4 == "design" { D[$2, $3] = 1; next } $1 == "settled" && (($2, $3) in D) { next } { print }' "$W.f" > $F
rc=0; sh "$R" "$@" > "$W.o" || rc=$?; cat "$W.f" > $F
awk -F'\t' '{ print $1 "\t" ($4 == "open" ? "open " $1 ":" $2 " design " $3 : "waiting " $1 ":" $2 " " $5) }' "$W.m" > "$W.l"
case $2 in
  due|--states) awk -F'\t' -v M="$W.l" 'BEGIN { while ((getline l < M) > 0) { split(l, x, "\t"); L[x[1]] = L[x[1]] x[2] "\n" } }
      function fl(   i) { for (i = 1; i <= nd; i++) print "ready-due " ND[i]; nd = 0 }
      $1 == "state" && ($2 in L) { if (!($2 in G)) { G[$2] = 1; c = split(L[$2], x, "\n"); for (i = 1; i < c; i++) print "state\t" $2 "\t3\t" x[i]; if ($3 == 0) ND[++nd] = $2 } if ($3 != 0) print; next }
      /^ready-due / { fl() } { print } END { fl() }' "$W.o"; exit $rc ;;
  *) if cut -f1 "$W.l" | grep -qx "$2"; then [ "$rc" = 0 ] || cat "$W.o"; awk -F'\t' -v s="$2" '$1 == s { print $2 }' "$W.l"; exit 3; fi; cat "$W.o"; exit $rc ;;
esac
S
rd() { : > "$T/log"; RC=0; sh "$CK/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$*: exit $RC"; }; ok() { grep -q "$2" "$T/out" || fail "$1: no line: $2"; }; no() { ! grep -q "$2" "$T/out" || fail "$1: a line: $2"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CK/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
CHECKS_=$CHECKS; CHECKS=$CK; tw_ready || fail 'the steps were not made ready'; CHECKS=$CHECKS_
Q=.vid/decide/queue; mkdir -p "$Q"; RF=.vid/plan/ready
# asked <n> <step>: a finding of the step asked of the owner, all it lacks
nk() { awk -v s="$1" '$1 == "finding" && $2 == s && $3 > m { m = $3 } END { print m + 1 }' $RF; }
rowof() { sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$1" '$1 == "row" && $3 == s { print $2; exit }'; }
asked() { r=$(rowof "$2"); k=$(nk "$2"); echo "finding $2 $k number $r | product | a value the spec does not give" >> $RF; own "$1" "$r"; echo "settled $2 $k question own:$1 at=2026-12-01T00:00:00Z | asked" >> $RF; }
own() { printf '%s\t2026-12-01T00:00:00Z\t%s\tWhich value?\n' "$1" "$2" >> "$Q/own"; }
ans() { printf '2026-12-01T01:00:00Z\town:%s\t-\tit is so\towner\tanswered\n' "$1" >> "$Q/answers"; }
mark() { K=$(nk "$1"); echo "finding $1 $K design $(rowof "$1") | once | \"nothing is sent twice\" (REQ-001) | none | S02 | how is a mail sent once?" >> $RF; }
asked 2 S02; asked 3 S03; asked 4 S04; asked 5 S05
# (a) no mark: nothing asked of the designs
asked 1 S01; rd step; ok a '^nothing-left$'; no a '^design-due'; ! grep -q '^designs' "$T/log" || fail 'a: plan.sh designs is called with no mark'
# (a2) a step accepted already: nothing-left with no mark on it, and never while its design waits for a task's result
for f in metrics-events tw/handed tw/log decide/merges plan/ready; do cp ".vid/$f" "$T/bk-${f##*/}" 2> /dev/null || : > "$T/bk-${f##*/}"; done
printf 'step-start plan=x step=S05 at=2026-12-02T00:00:00Z\n' >> .vid/metrics-events; R5=$(sh "$P" parse 2>/dev/null | awk -F'\t' '$1 == "row" && $3 == "S05" { print $2 }'); for r in $R5; do tw_hand "row $r known-limit"; done; tw_hand 'closed S05'
echo "published 9 kind=step step=S05 rows=$(echo $R5 | tr ' ' ,) at=2026-12-02T00:00:00Z" >> .vid/tw/log; echo 'sync main=- open=- at=2026-12-02T00:00:01Z' >> .vid/tw/log; printf 'step-9-000000000001\t9\t%040d\t%040d\n' 1 1 > .vid/decide/merges
rd step; rd step; ok a2 '^nothing-left$'
mkdir -p .vid/tw/tasks; printf '# Measure how long one pass takes\n' > .vid/tw/tasks/t1.md; mark S05; sh "$P" ready S05 settle "$K" task t1 'its figure first' > "$T/out" 2>&1 || fail 'a2: the mark was not settled to its task'
rd step; no a2 '^design-due'; no a2 '^nothing-left'; ok a2 '^idle$'
for f in metrics-events tw/handed tw/log decide/merges plan/ready; do cat "$T/bk-${f##*/}" > ".vid/$f"; done; rm .vid/tw/tasks/t1.md
ans 1; sh "$P" ready S01 settle "$(($(nk S01) - 1))" none 'as answered' > "$T/out" 2>&1 || fail 'a: the question was not settled'; sh "$P" ready S01 > "$T/out" 2>&1 || fail 'a: S01 is not ready'
# (b) open: said at every step; the step's own line once
mark S01; rd step; ok b1 "^design-due S01 $K write\$"; ok b1 '^ready-due S01$'; no b1 '^nothing-left'; no b1 '^idle'
rd step; ok b2 "^design-due S01 $K write\$"; no b2 '^ready-due S01$'; no b2 '^nothing-left'
rd next; ok b3 '^refused start, not ready: .* S01 '; no b3 '^published'
# (c) asked of the owner: silent, and nothing is left but theirs; answered: said again
own 11 "$(rowof S01)"; sh "$P" ready S01 settle "$K" question own:11 asked > "$T/out" 2>&1 || fail 'c: the mark was not settled to its question'
rd step; no c1 '^design-due'; ok c1 '^nothing-left$'
ans 11; rd step; ok c2 "^design-due S01 $K answer own:11\$"; no c2 '^nothing-left'
# (d) paused: nothing is said, and with nothing out the run ends there
sh "$CK/queue.sh" control pause 'wait a little' > "$T/out" 2>&1 || fail 'd: no pause'
rd step; no d1 '^design-due'; no d1 '^nothing-left'; ok d1 '^paused: nothing is out: '
sh "$CK/queue.sh" control continue 'go on' > "$T/out" 2>&1 || fail 'd: no continue'
rd step; ok d2 "^design-due S01 $K answer own:11\$"
# (e) a list that could not be read
: > "$T/bad"; rd step; ok e '^error designs: ViD plan: refused — line 1 is no mark$'; no e '^nothing-left'; rm "$T/bad"
# (f) a task's result is waited for
mkdir -p .vid/tw/tasks; printf '# Measure how long one pass takes\n' > .vid/tw/tasks/t1.md
sh "$P" ready S01 settle "$K" task t1 'its figure first' > "$T/out" 2>&1 || fail 'f: the mark was not settled to its task'; rd step; rd step; no f '^design-due'; no f '^nothing-left'; ok f '^idle$'
# (g) build it without, with no ticket open: the step goes out
sh "$P" ready S01 settle "$K" none 'build it without' > "$T/out" 2>&1 || fail 'g: the mark was not settled'; rd next; ok g '^published 1$'
# (h) a step that started: its design is worked out all the same
mark S01; rd step; ok h "^design-due S01 $K write\$"; no h '^ready-due S01$'
# (i) GitHub manual: the round says nothing of it
printf 'setup-answered key=github-mode value="manual" words="by hand, from now on" at=2026-12-02T10:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied
rd step; no i '^design-due'; ! grep -q '^designs' "$T/log" || fail 'i: GitHub manual asks for the designs due'
echo 'design-due-round: ok'
