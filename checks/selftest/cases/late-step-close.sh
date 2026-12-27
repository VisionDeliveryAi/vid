#!/bin/sh
# Purpose: selftest case — which run closes a step (docs/specs/FLOW-WAITS-SPEC.md, part A), on the closes toy (fixtures/closes.sh) and the fake gh:
# a step added after its stage's full run was named gets a close of its own, passes it, and the step that builds on it is admitted with the plan's text
# unchanged. The steps a full run holds get none while it is out, nor after a red one with every ticket in; each does once a red run, or a green one held by a landed
# test, has ended with a step still to come, once the run is called off, taken back or not, and once a later stage's candidate is named. A late step that makes the
# stage whole gets none: the new full run is due. A step a passed run holds and did not close gets its own. A full run that passes leaves open a step whose own or reached ticket merged after its commit. A stage
# does not close over the older tests a ticket merged after the full run left: not a fix ticket's whose step closed at an older commit, nor one's whose step is open; nor while a late step's own close is out. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/closes.sh — the toy and its helpers
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
WH=start; fail() { echo "late-step-close ($WH): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cl_toy; R0=$ROWS
# keep <name>, back <name>: the project, its GitHub and its code repository as they stand, and as they stood
keep() { mkdir -p "$T/k/$1"; for d in toy gh code.git dev; do cp -R "$T/$d" "$T/k/$1/"; done; }
back() { WH=$2; ROWS=$R0; cd "$T"; for d in toy gh code.git dev; do rm -rf "${T:?}/$d"; cp -R "$T/k/$1/$d" "$T/$d"; done; cd "$T/toy"; }
# late: two steps added to stage 1 of tests that were in S04 before, S07 building on S06; one: S06 alone
late() { pt_rs 's/^\(step S04 .*\) ROW-011 ROW-018 /\1 /'; pt_rs '/^step S05 /a\
step S06 | name: the backups | modules: digest | builds-on: S04 | rows: ROW-018 | lane: devagent\
step S07 | name: the failure log | modules: digest | builds-on: S06 | rows: ROW-011 | lane: devagent'
  sh "$CHECKS/plan.sh" change other 'two steps added' --trigger initial --expect 'they are built last' > "$T/out" 2>&1 || fail 'the plan change was refused'; }
owed() { fetch; cs owed; for s in $1; do ok "^close $s\$"; done; for s in $2; do no "^close $s\$"; done; case ${3:-} in due) ok '^stage 1$' ;; *) no '^stage 1$' ;; esac; }
# in6: S06's ticket, published and merged, its test accepted
in6() { nt step S06 ROW-018; mg 40 "$TN"; tw_hand 'row ROW-018 accepted'; }
keep run
# the full run is out: it closes the steps it holds, and not a late one
WH='the run is out'; owed '' 'S02 S03 S04'; late; owed '' 'S02 S03 S04'; in6; owed S06 'S02 S03 S04'
# the full run passed: the late step's own close
back run 'the run passed'; cl_c3; for s in S02 S03 S04; do ok "^closed $s\$"; done; keep passed; late; in6; keep one; owed S06 'S02 S03 S04 S07'
cp .vid/RUN-STATE.md "$T/rs"; ! sh "$CHECKS/plan.sh" admit S07 > "$T/out" 2>&1 || fail 'S07 is admitted before the step it builds on is closed'
cs conds 1; no '^2 close'; cs step S06; ok '^asked [0-9]* close S06$'; cp "$T/out" "$T/asked"; cs conds 1; ok '^2 close S06 out$'; cp "$T/asked" "$T/out"; N=$(sed -n 's/^asked \([0-9]*\) close S06$/\1/p' "$T/out"); K6=.vid/decide/close/S06/1; X6=$(sed -n "s/^commit$TAB//p" $K6/ask)
for c in $(awk -F'\t' '$1 == "chunk" { print $2 }' $K6/ask); do ROWS=$(awk -F'\t' -v c="$c" '$1 == "chunk" && $2 == c { print $4 }' $K6/ask); rq "$c-1" "$X6" "$(awk -F'\t' -v c="$c" '$1 == "chunk" && $2 == c { print $3 }' $K6/ask)" $(allof pass); done
fetch; cs decide S06; ok '^closed S06$'; sh "$CHECKS/plan.sh" admit S07 > "$T/out" 2>&1 || fail 'S07 is not admitted once S06 is closed'; cmp -s .vid/RUN-STATE.md "$T/rs" || { diff "$T/rs" .vid/RUN-STATE.md > "$T/out" || :; fail "the plan's text changed"; }
# it makes the stage whole: the new full run, no close
back one 'the stage is whole'; tw_hand 'row ROW-011 accepted'; owed '' 'S06' due; cs step S06; ok "^refused S06: stage 1's candidate is due or named: its close runs the step's rows"
# C3: a passed run holds the late step's ticket, recorded after it was read, and no step is to come: the step's own close, and no stage run
back passed 'held, not closed'; pt_rs 's/^\(step S04 .*\) ROW-018 /\1 /'; pt_rs '/^step S05 /a\
step S06 | name: the backups | modules: digest | builds-on: S04 | rows: ROW-018 | lane: devagent'
sh "$CHECKS/plan.sh" change other 'one step added' --trigger initial --expect 'it is built last' > "$T/out" 2>&1 || fail 'the plan change was refused'
nt step S06 ROW-018; echo 60 >> .vid/decide/merged-prs; printf '60\t%s\t%s\t%s\n' "$TN" "$X" "$X" >> .vid/decide/merges; tw_close "$TN"; tw_hand 'row ROW-018 accepted'; owed S06 'S02 S03 S04'; cs step S06; ok '^asked [0-9]* close S06$'
# a red full run: nothing with every ticket in; with a step to come, a step it holds, and a late one
back run 'a red run'; cl_c3 ROW-002=fail:a; no '^closed S02'; owed '' 'S02 S03 S04'; late; owed 'S02 S03 S04' S06; in6; owed 'S02 S03 S04 S06' ''
# a green one held by a landed test
back run 'a held run'; land ROW-006; cl_c3; no '^closed S03'; [ -s "$K/held" ] || fail 'the green run is not held'; keep held; G=$(sed -n 's/^closed \(S0[234]\) .*/\1/p' .vid/tw/handed | paste -sd ' ' -)
grep -v '^closed S02 ' .vid/tw/handed > "$T/h"; cat "$T/h" > .vid/tw/handed; owed '' S02; late; owed S02 ''
# called off, and taken back with a step to come; and with nothing to come, the run is due again
back run 'called off'; cs drop 1 'not now'; ok '^dropped 1 '; owed 'S02 S03 S04' ''; keep off; late; cs drop 1 off; owed 'S02 S03 S04' ''
back off 'taken back'; cs drop 1 off; owed '' 'S02 S03 S04' due
# a later stage's candidate named
back run 'a later stage'; tw_hand 'candidate 2'; owed 'S02 S03 S04' ''
# a full run that passes with a ticket of a step merged after its commit
back run 'merged after its commit'; nt step S02 ROW-012; mg 41 "$TN"; tw_hand 'row ROW-012 accepted'; nt reached S03 ROW-014; mg 42 "$TN"; tw_hand 'row ROW-014 accepted'; cl_c3; ok '^closed S04$'; no '^closed S02$'; no '^closed S03$'
# left <kind> <step>: a ticket out that leaves ROW-006 to the closes
left() { nt "$1" "$2" ROW-012; { printf '# t\n\n## Header\n\n- number: %s\n- kind: %s\n- step: %s\n- stage: 1, The daily digest\n\n## Rows\n\n> ROW-012 | behavior | a | b | n/a | x | REQ-001 | o\n- ROW-012 marks: none\n\n## Regression rows\n\nnone\n\n## Left to the closes\n\nNot run.\n\n- ROW-006\n' "$TN" "$1" "$2"; } > ".vid/tw/out/issue-$TN.md"; }
said() { ok "^2 ticket #$TN merged after its full run, whose older tests no run has covered"; }
back passed 'a fix merged after its step closed'; left fix S02; cs conds 1; no '^2 ticket'; mg 43 "$TN"; fetch; cs conds 1; said; tw_hand 'row ROW-012 accepted'; owed '' 'S02 S03 S04' due
C=$(git --git-dir="$T/code.git" rev-parse --short=12 main); sed "s/^closed S02 .*/closed S02 | stand-in: close #9 at $C/" .vid/tw/handed > "$T/h"; cat "$T/h" > .vid/tw/handed; cs conds 1; no '^2 ticket'
back passed 'a step not closed'; late; left step S06; mg 44 "$TN"; fetch; cs conds 1; said; tw_hand 'closed S06'; cs conds 1; no '^2 ticket'
echo 'late-step-close: ok'
