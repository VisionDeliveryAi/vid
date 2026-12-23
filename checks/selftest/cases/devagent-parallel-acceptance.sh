#!/bin/sh
# Purpose: selftest case — the acceptance test of PARALLEL-DEVAGENTS (§10): two lanes, two DevAgents and a stage holder on the stand-in
# GitHub, through two stages of two steps each, ViD's round (checks/round.sh step and next, the registry issue, the label pass and the
# publishing in turn) and each DevAgent's dm.sh (here, next, mark, stopped) the built code, the dev managers' judgement replaced by fixed
# hand-backs (each `next` line acted on as dev-manager.md says, a merge a stand-in record as close-stage's, a passed
# close run its issue closed and its closed lines handed). On TW's toy: lanes x and y
# (teams of one), S01 the skeleton (x), stage 1 S02 (x) and S03 (y), stage 2 S04 and S05 (y); DevAgents jd-b (y), jd-a (x) and jd-s, the
# stage holder. Each line convicts on its own: the switch from a nameless DevAgent with the skeleton in flight, its bare mark the stage
# holder's; the stage holder's line alone until it declares, then every line; a DevAgent started before the registry issue waits for it;
# declarations on an empty repository push no branch and the skeleton's base stays none; both lanes busy at once; an old install's bare
# mark flagged once; one DevAgent stopped and named; one folder lost and restored from its notes; a claim and a relabel interleaved; lane y
# moved with S04 in flight, which finishes with jd-b while jd-s gets S05 at once, within the limit; stage 1 closing while stage 2's tickets
# are open; a fix ticket due at the limit, published as today, for the closing step's lane's holder; three DevAgents fed in turn; each
# ticket worked by exactly one DevAgent. Skips where devagent/ is absent. Env: CHECKS.
# selftest-limit: 1440 s — 171 and 203 s alone, its two green runs (the runner's rule, ×3 under the suite)
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-parallel-acceptance: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
setl() { sed "$1" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; }
refs() { git -C "$T/code.git" for-each-ref --format='%(refname)' refs/; }
labs() { grep -x 'dev-.*' "$T/gh/issues/$1/labels" 2>/dev/null | paste -sd ' ' - || true; }
# each DevAgent's folder: dv <who> <dm.sh args…>, its output in $T/out and kept, by who, in $T/lines (S's folder is the nameless one's, switched)
dv() { w=$1; shift; RC=0; (cd "$T/w$w" && DM_WORK=$T/w$w sh "$DM" "$@") > "$T/out" 2>&1 || RC=$?; sed "s/^/$w /" "$T/out" >> "$T/lines"; }
nx() { dv "$1" next; [ "$RC" = 0 ] || fail "$1's next failed ($RC)"; }
mk() { dv "$1" mark "$2" "$3"; }
cm() { printf '%s\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
# a merge's stand-in (close-stage's mg): a new commit of main, the merge on ViD's record, the ticket's issue closed, its step's rows accepted
mg() { ( cd "$T/dev" && g commit -q --allow-empty -m "m$1" && git push -q origin main 2>/dev/null ); MC=$(git --git-dir="$T/code.git" rev-parse main); echo "$1" >> .vid/decide/merged-prs
  printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$MC" "$MC" >> .vid/decide/merges; tw_close "$2"; [ -z "${3:-}" ] || accrows "$3"; }
accrows() { sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' -v s="$1" '$1 == "row" && $3 == s { print $2 }' | while read -r r; do tw_hand "row $r accepted"; done; }
pubn() { sed -n "s/^published \([0-9]*\) .*step=$1 .*/\1/p" .vid/tw/log | head -n 1; }
open_() { [ "$(cat "$T/gh/issues/$1/state")" = OPEN ] || fail "#$1 is not open ($2)"; }
# --- the toy: lanes x and y, the plan in two stages of two steps each after the skeleton; the code repository empty ---
tw_toy "$T/p"; sh "$CHECKS/planner.sh" setup github-mode auto --words 'our own DevAgent' > "$T/out" 2>&1 || fail 'github-mode auto was refused'
pt_teams 'x | the pages | strict | 1' 'y | the mail | core | 1'; mkdir -p checks; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/   # the stage rule reads them at the home
cat > "$T/blk" <<'B'
step S01 | name: save a search and read the first digest | modules: web digest | builds-on: - | rows: ROW-003 ROW-004 | lane: x | kind: skeleton
step S02 | name: new jobs only, each listed once | modules: ingest digest | builds-on: S01 | rows: ROW-001 ROW-005 ROW-008 ROW-012 ROW-013 ROW-015 ROW-016 HOS-001 SEAM-002 DIF-002 RULE-005 ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | lane: x
step S03 | name: the footer, unsubscribe and the mail provider | modules: web mail | builds-on: S01 | rows: ROW-006 ROW-007 ROW-010 ROW-014 RULE-001..RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | lane: y
step S04 | name: the support address | modules: mail | builds-on: S02 | rows: ROW-019 | lane: y
step S05 | name: synonym-aware search | modules: search | builds-on: S03 | rows: ROW-017 | lane: y
needs ROW-003 ROW-004 | -
needs ROW-001 ROW-005 ROW-008 ROW-012 ROW-013 ROW-015 ROW-016 HOS-001 SEAM-002 DIF-002 RULE-005 ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | -
needs ROW-006 ROW-007 ROW-010 ROW-014 RULE-001 RULE-002 RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | -
needs ROW-019 | -
needs ROW-017 | -
shared: web
B
awk -v B="$T/blk" '/^```vid-plan/ { print; while ((getline l < B) > 0) print l; s = 1; next } s && /^```/ { s = 0 } !s' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
sed 's/^row: ROW-004 -> STAGE-0$/&\
row: ROW-019 -> STAGE-2/' STAGES.md > "$T/st" && cat "$T/st" > STAGES.md && g add STAGES.md && g commit -qm 'ROW-019 in stage 2'
sh "$CHECKS/plan.sh" change other 'two lanes, two stages' --trigger scope-change --evidence step:S02 --expect 'two lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/planner.sh" rows | awk -F'\t' '$1 == "ROW-019" { print $5 }' | grep -qx 2 || fail 'ROW-019 is not of stage 2'
git -C "$T/code.git" update-ref -d refs/heads/main; [ -z "$(refs)" ] || fail 'the code repository is not empty'
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
# --- the nameless era: the job note's DevAgent, agents: conversation, takes the skeleton on an empty repository ---
sh "$CHECKS/devagent-start.sh" > "$T/start" 2>&1 || fail 'devagent-start.sh failed with no registry'
mkdir -p "$T/ws"; awk '/^```$/ { f = !f; next } f' "$T/start" | sed "s#^work: .*#work: $T/ws#" > "$T/note"; echo 'agents: conversation' >> "$T/note"
grep -qx 'repo: owner/code' "$T/note" || fail "no job note printed with no registry: $(cat "$T/start")"
dv s here "$T/note"; [ "$RC" = 0 ] || fail "here with the job note failed ($RC)"
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; N1=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1); [ -n "$N1" ] || fail 'the skeleton was not published'
grep -qx -- '- base: none' ".vid/tw/out/issue-$N1.md" || fail "the skeleton's base is not none: $(grep -- '- base:' ".vid/tw/out/issue-$N1.md")"
nx s; [ "$(cat "$T/out")" = "claim $N1" ] || fail "the nameless DevAgent does not read claim $N1"; mk s "$N1" claimed; [ "$(cat "$T/out")" = mine ] || fail 'the nameless claim did not read mine'
nx s; grep -qx "work $N1" "$T/out" || fail 'the nameless DevAgent does not work the skeleton'; mk s "$N1" started
[ -z "$(refs)" ] || fail "the nameless DevAgent pushed to an empty repository: $(refs | tr '\n' ' ')"
# --- the registry given with the skeleton in flight: the stage holder's line alone; jd-a started before the registry issue waits ---
sh "$CHECKS/planner.sh" setup devagent 'jd-b | lanes: y | engineer: e-b
jd-a | lanes: x | engineer: e-a
jd-s | lanes: - | stage | engineer: e-s' --words 'three DevAgents' > "$T/out" 2>&1 || fail 'the registry was refused'
sh "$CHECKS/devagent-start.sh" > "$T/start" 2>&1 || fail 'devagent-start.sh failed'
grep -qF "/vid:vid-devagent owner/code 'jd-s'" "$T/start" && ! grep -qF "'jd-a'" "$T/start" && ! grep -qF "'jd-b'" "$T/start" || fail "before the stage holder declared, the lines are not its alone: $(cat "$T/start")"
mkdir -p "$T/wa"; dv a here owner/code jd-a; [ "$RC" = 0 ] || fail "jd-a's here failed ($RC)"; nx a; [ "$(cat "$T/out")" = 'wait registry' ] || fail "jd-a started before the registry issue does not wait for it: $(cat "$T/out")"
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'; ! grep -q '^routing ' .vid/tw/log || fail 'routing began before the stage holder declared'
nx a; [ "$(cat "$T/out")" = none ] || fail "jd-a, the registry issue made: $(cat "$T/out")"
# the switch in the same folder: the conversation closed, jd-s typed there
dv s here owner/code jd-s; [ "$RC" = 0 ] || fail "the switch to jd-s in the nameless folder failed ($RC)"; nx s
rd step; grep -q "^routing stage=jd-s before=$N1 " .vid/tw/log || fail "routing did not begin at jd-s's declaration, before #$N1: $(grep '^routing' .vid/tw/log)"
[ "$(labs "$N1")" = dev-jd-s ] || fail "the skeleton in flight is not the stage holder's by its bare mark: '$(labs "$N1")'"
sh "$CHECKS/devagent-start.sh" > "$T/start" 2>&1; grep -qF "/vid:vid-devagent owner/code 'jd-a'" "$T/start" && grep -qF "/vid:vid-devagent owner/code 'jd-b'" "$T/start" || fail "once jd-s declared, not every line: $(cat "$T/start")"
nx s; grep -qx "work $N1" "$T/out" || fail "jd-s does not work the skeleton it took nameless: $(cat "$T/out")"
mkdir -p "$T/wb"; dv b here owner/code jd-b; nx b; nx a
[ -z "$(refs)" ] || fail "a declaration on an empty repository pushed: $(refs | tr '\n' ' ')"
rd step; [ "$(cat .vid/round/code-main)" = none ] || fail "the round reads the code repository's main as $(cat .vid/round/code-main), not none"
grep -qx -- '- base: none' ".vid/tw/out/issue-$N1.md" || fail "the skeleton's base did not stay none"
# --- the skeleton merged, jd-s's hand-back, and its close and stage 0's stood in (tw_skel's records) ---
mkdir -p .vid/decide; mg 901 "$N1" S01; tw_hand 'closed S01'; tw_hand 'engines chromium firefox'; tw_hand 'candidate 0'; tw_hand 'staged 0'; tw_hand "stage-closed 0 | stand-in: RM at $(printf %.12s "$MC") candidate 1"; pt_rs 's/^stage: 0$/stage: 1/'
# --- stage 1: S02 and S03 published in turn, both lanes busy at once ---
rd next; N2=$(pubn S02); N3=$(pubn S03); [ -n "$N2" ] && [ -n "$N3" ] || fail "S02 and S03 not both published: $(grep '^published' .vid/tw/log)"
[ "$N3" -lt "$N2" ] || fail "S02 went out before S03: not in turn (jd-b, first in the registry, holds none, as jd-a does)"
[ "$(labs "$N2")" = dev-jd-a ] && [ "$(labs "$N3")" = dev-jd-b ] || fail "stage 1's tickets are labelled '$(labs "$N2")' and '$(labs "$N3")'"
for w in b:$N3 a:$N2; do x=${w%%:*}; n=${w#*:}; nx "$x"; grep -qx "claim $n" "$T/out" || fail "jd-$x does not read claim $n"; mk "$x" "$n" claimed; [ "$(cat "$T/out")" = mine ] || fail "jd-$x's claim on #$n"; mk "$x" "$n" started; done
nx a; grep -qx "work $N2" "$T/out" && ! grep -q " $N3$" "$T/out" || fail "jd-a: $(cat "$T/out")"; nx b; grep -qx "work $N3" "$T/out" && ! grep -q " $N2$" "$T/out" || fail "jd-b: $(cat "$T/out")"
open_ "$N2" 'both lanes busy'; open_ "$N3" 'both lanes busy'; nx s; ! grep -qE " ($N2|$N3)$" "$T/out" || fail "the stage holder lists stage 1's tickets: $(cat "$T/out")"
# an old install's bare mark after the switch, flagged once; jd-b stopped, flagged by its name
cm "$N2" 'vid: started'; dv b stopped "the engineer's stop"; [ "$RC" = 0 ] || fail "jd-b's stop failed ($RC)"
refs | grep -qx refs/heads/vid-results/stopped-jd-b-1 || fail "jd-b's stopped report is not stopped-jd-b-1: $(refs | tr '\n' ' ')"
rd step; ok "^flag bare-mark $N2"; ok "^flag devagent-stopped jd-b stopped-jd-b-1: the engineer's stop"; [ "$(grep -c '^flag devagent-stopped' "$T/out")" = 1 ] || fail 'another DevAgent read as stopped'
rd step; no '^flag bare-mark'; no '^flag devagent-stopped'
dv b here owner/code jd-b; nx b; grep -qx "work $N3" "$T/out" || fail "jd-b, restarted, does not work #$N3"
# jd-a's folder lost: a new empty folder, its notes brought back from vid-dev/notes-jd-a
mkdir -p "$T/wa/tickets"; echo "claimed: #$N2, built on main" > "$T/wa/tickets/$N2.txt"; nx a; refs | grep -qx refs/heads/vid-dev/notes-jd-a || fail 'no vid-dev/notes-jd-a'
rm -rf "$T/wa"; mkdir -p "$T/wa2"; dv a2 here owner/code jd-a 'the first folder is lost'; [ "$RC" = 0 ] || fail "here in a new folder failed ($RC)"
grep -qx "claimed: #$N2, built on main" "$T/wa2/tickets/$N2.txt" 2>/dev/null || fail 'the lost folder did not come back from its notes'; nx a2; grep -qx "work $N2" "$T/out" || fail "jd-a, its folder back, does not work #$N2: $(cat "$T/out")"
# --- S02 merged: its close run asked, its lane's holder's; jd-a works it; its close stood in ---
mg 902 "$N2" S02; rd step; rd next; C2=$(sed -n 's/^asked \([0-9]*\) close S02$/\1/p' "$T/out"); [ -n "$C2" ] || fail "S02's close was not asked: $(cat "$T/out")"
[ "$(labs "$C2")" = dev-jd-a ] || fail "S02's close run is labelled '$(labs "$C2")', not its lane's holder's"
nx a2; grep -qx "work $C2" "$T/out" || fail "jd-a does not work S02's close run: $(cat "$T/out")"; mk a2 "$C2" started; [ "$(cat "$T/out")" = mine ] || fail "jd-a's start mark on #$C2"
tw_close "$C2"; tw_hand 'closed S02'; [ -z "$(pubn S04)" ] || fail "S04, of stage 2, went out before stage 1's candidate"
# --- S03 merged: stage 1's candidate and full run asked, the stage holder's; stage 2 opens: S04 for jd-b, S05 held by rule B ---
mg 903 "$N3" S03; rd step; rd next; C3=$(sed -n 's/^asked \([0-9]*\) close stage-1$/\1/p' "$T/out"); [ -n "$C3" ] || fail "stage 1's full run was not asked: $(cat "$T/out")"
G3=$(sed -n 's/^asked \([0-9]*\) grade stage-1$/\1/p' "$T/out"); [ "$(labs "$C3")" = dev-jd-s ] && [ "$(labs "$G3")" = dev-jd-s ] || fail "stage 1's full run and grade are labelled '$(labs "$C3")' and '$(labs "$G3")', not the stage holder's"
N4=$(pubn S04); [ -n "$N4" ] || fail "S04 was not published: $(grep '^published' .vid/tw/log)"; [ -z "$(pubn S05)" ] || fail 'S05 was published before S03 closed'
[ "$(labs "$N4")" = dev-jd-b ] || fail "S04 is labelled '$(labs "$N4")', not jd-b's"
nx s; grep -qx "work $C3" "$T/out" && grep -qx "work $G3" "$T/out" || fail "the stage holder does not work stage 1's full run and grade: $(cat "$T/out")"; mk s "$C3" started; mk s "$G3" started
# --- a claim and a relabel interleaved: jd-b reads claim #N4; lane y moves to jd-s, the pass relabels #N4; jd-b's claim, then jd-s's ---
nx b; grep -qx "claim $N4" "$T/out" || fail "jd-b does not read claim $N4: $(cat "$T/out")"
sh "$CHECKS/planner.sh" setup devagent 'jd-b | lanes: - | engineer: e-b
jd-a | lanes: x | engineer: e-a
jd-s | lanes: y | stage | engineer: e-s' --words 'lane y to jd-s' > "$T/out" 2>&1 || fail "the lane's move was refused: $(cat "$T/out")"
rd step; [ "$(labs "$N4")" = dev-jd-s ] || fail "the untaken #$N4 did not move with its lane: '$(labs "$N4")'"; grep -q "^holder $N4 jd-s at=" .vid/decide/holders || fail 'the move is not recorded'
nx s; grep -qx "claim $N4" "$T/out" || fail "jd-s does not read claim $N4 once relabelled: $(cat "$T/out")"
mk b "$N4" claimed; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = mine ] || fail "jd-b's claim, posted after the relabel, does not read mine ($RC): $(cat "$T/out")"
mk s "$N4" claimed; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = 'taken jd-b' ] || fail "jd-s's claim after jd-b's does not read taken jd-b ($RC): $(cat "$T/out")"
nx s; ! grep -qx "work $N4" "$T/out" || fail 'jd-s works the ticket jd-b took'
rd step; [ "$(labs "$N4")" = dev-jd-b ] || fail "#$N4, taken by jd-b after the move, is labelled '$(labs "$N4")'"
nx b; grep -qx "work $N4" "$T/out" || fail "jd-b does not work #$N4, its claim made: $(cat "$T/out")"; mk b "$N4" started
# --- stage 1 closes while stage 2's ticket is open (its full run passed, stood in); S05 goes to lane y's new holder at once, within the limit ---
tw_close "$C3"; tw_close "$G3"; tw_hand 'closed S03'; tw_hand "stage-closed 1 | stand-in: RM at $(printf %.12s "$MC") candidate 1"; pt_rs 's/^stage: 1$/stage: 2/'
open_ "$N4" 'stage 1 closing'; rd next; N5=$(pubn S05); [ -n "$N5" ] || fail "S05 was not published once S03 closed: $(cat "$T/out")"
open_ "$N4" 'S05 published'; o=0; for n in $(sed -n 's/^published \([0-9]*\) .*/\1/p' .vid/tw/log); do [ "$(cat "$T/gh/issues/$n/state")" != OPEN ] || o=$((o + 1)); done; [ "$o" -le 2 ] || fail "$o tickets open past open-tickets: 2"
[ "$(labs "$N5")" = dev-jd-s ] && [ "$(labs "$N4")" = dev-jd-b ] || fail "S05 is '$(labs "$N5")' and S04 '$(labs "$N4")'"
nx s; grep -qx "claim $N5" "$T/out" || fail "jd-s does not read claim $N5: $(cat "$T/out")"; mk s "$N5" claimed; mk s "$N5" started; nx s; grep -qx "work $N5" "$T/out" || fail "jd-s does not work #$N5: $(cat "$T/out")"
# --- a fix ticket due at the limit (S03's close found ROW-006 red, stood in), published as today, for the closing step's lane's holder ---
tw_hand "fix ROW-006 | ROW-006: ROW-006 in chromium | close #$C3 of S03: req-$C3-p1c1-1"; rd next; NF=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1)
[ -n "$NF" ] && grep -q "^published $NF kind=fix " .vid/tw/log || fail "the fix ticket was not published at the limit: $(cat "$T/out")"; [ "$(labs "$NF")" = dev-jd-s ] || fail "the fix ticket is labelled '$(labs "$NF")', not lane y's holder's"
nx s; grep -qx "claim $NF" "$T/out" || fail "jd-s does not read claim $NF"; mk s "$NF" claimed; mk s "$NF" started; nx s; grep -qx "work $NF" "$T/out" || fail "jd-s does not work the fix #$NF: $(cat "$T/out")"; nx b; ! grep -q " $NF$" "$T/out" || fail 'jd-b lists the fix ticket'
# --- the rest merged: S04 with jd-b, S05 and the fix with jd-s ---
mg 904 "$N4" S04; mg 905 "$N5" S05; mg 906 "$NF"; rd step
# --- each ticket worked by exactly one DevAgent: the folders whose next read `work` for it (jd-s's folder the nameless one's), and its start marks ---
who() { case $1 in s) echo jd-s ;; a|a2) echo jd-a ;; b) echo jd-b ;; esac; }
for e in "$N1:jd-s" "$N2:jd-a" "$N3:jd-b" "$N4:jd-b" "$N5:jd-s" "$NF:jd-s"; do n=${e%%:*}; h=${e#*:}
  w=$(awk -v n="$n" '$2 == "work" && $3 == n { print $1 }' "$T/lines" | sort -u | while read -r f; do who "$f"; done | sort -u | paste -sd ' ' -)
  [ "$w" = "$h" ] || fail "#$n was worked by '$w', not by $h alone"
  m=$(for k in $(ls "$T/gh/issues/$n/comments"); do head -n 1 "$T/gh/issues/$n/comments/$k"; done | awk -v n="$n" -v n1="$N1" -v n2="$N2" '$1 == "vid:" && $2 == "started" { if (NF == 3) print $3; else if (n == n1) print "jd-s"; else if (n != n2) print "bare" }' | sort -u | paste -sd ' ' -)   # a bare start: the bare-mark token's on the skeleton; on #N2 the old install's, flagged above
  [ "$m" = "$h" ] || fail "#$n carries the start marks of '$m', not of $h alone"; done
# --- three DevAgents fed in turn: each step's first holder, in the order published ---
f=$(for x in S03 S02 S04 S05; do n=$(pubn "$x"); printf '%s:%s ' "$x" "$(awk -v n="$n" '$2 == n { print $3; exit }' .vid/decide/holders)"; done)
[ "$f" = 'S03:jd-b S02:jd-a S04:jd-b S05:jd-s ' ] || fail "the steps were not fed in turn to the three: $f"
ct_posts auto   # each message left on GitHub has its form in the contract
exit 0
