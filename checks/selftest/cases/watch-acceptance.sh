#!/bin/sh
# Purpose: selftest case — the acceptance test of ENGINEERS-WATCH (§14), on the stand-in GitHub: two DevAgents (jd-a, lane x and the
# stage holder; jd-b, lane y), their engineers e-a and e-b, and one stage of two steps (S02 of x, S03 of y) after the skeleton, as
# devagent-parallel-acceptance's toy; ViD's round (checks/round.sh step and next), each DevAgent's dm.sh (here, next, mark) and each
# engineer's checks/watch.sh the built code, the dev managers' judgement replaced by fixed hand-backs (each `next` line acted on as
# dev-manager.md says; stage 1's merges, the closes and the staging payment stood in, as close-stage's and end-watch's). Each line
# convicts on its own: zero participation (no watcher: line: no board, no watch label, no watch issue, no watch read, the registry issue
# the one other issue made and its body the registry's alone, the stage's blockers, the completion and the status without a watch line);
# the skeleton's real head holding its merge on an architecture question until the owner answers and DevAgent takes the answer, and on
# e-a's EN: decision (posted by watch.sh) until DevAgent takes it, merged and recorded in DECISIONS.md "decided by e-a"; a crowded read
# (1,100 open watch issues newer than S03's ticket, each with a Question: comment: the blocked ticket's question still read, jd-b still
# lists its ticket, the quiet alarm still raised, no watch issue's comment a question); a repeat read (one item); a same-as (shown on
# the item it names); a watch issue with a Question: comment no scan and no DevAgent takes; a hold through the owner's gate
# (watch-hold once, ViD's own question replacing the item and holding stage 1's close until answered, the answer posted as RM:);
# evidence on an item ViD already holds (its own question); a notes save with a 101 MB sparse file off the list and a 2 MB sparse listed
# record (left out, said once on S03's open ticket, then `vid: notes saved` once); a late finding at stage 1's met close (counted in the
# status, the summary's facts and the completion report, holding nothing); a card of each family from the recorded fixture
# (fixtures/watch-project.sh), each field filled or `not found`, and the merged EN: decision's line, as ViD recorded it, a card
# "decided by e-a". Made-up data alone; no network. Skips where devagent/ is absent. Env: CHECKS.
# selftest-limit: 1440 s — 286 and 413 s alone, its runs at 35c5fab6 and 707f4ec9 (the runner's rule, ×3 under the suite)
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "watch-acceptance: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; CS=$CHECKS/close.sh; R=owner/code; TB=$(printf '\t')
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; cat "$T/out" >> "$T/rounds"; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
labs() { grep -x 'dev-.*' "$T/gh/issues/$1/labels" 2>/dev/null | paste -sd ' ' - || true; }
dv() { w=$1; shift; RC=0; (cd "$T/w$w" && DM_WORK=$T/w$w sh "$DM" "$@") > "$T/out" 2>&1 || RC=$?; }
nx() { dv "$1" next; [ "$RC" = 0 ] || fail "jd-$1's next failed ($RC)"; }
mk() { dv "$1" mark "$2" "$3"; }
cm() { _w=$1; _n=$2; shift 2; printf '%s\n' "$@" > "$T/c"; gh "$_w" comment "$_n" -R $R --body-file "$T/c" > /dev/null; }
pubn() { sed -n "s/^published \([0-9]*\) .*step=$1 .*/\1/p" .vid/tw/log | head -n 1; }
heads() { d=$FAKEGH/issues/$1; [ -d "$d" ] || d=$FAKEGH/prs/$1; for k in $(ls "$d/comments" 2>/dev/null | sort -n); do head -n 1 "$d/comments/$k"; done; }
li() { sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; }
# --- the toy: lanes x and y; S01 the skeleton, stage 1 S02 (x) and S03 (y), stage 2 S04 and S05 (y), as devagent-parallel-acceptance's ---
tw_toy "$T/p"; sh "$CHECKS/planner.sh" setup github-mode auto --words 'our own DevAgents' > "$T/out" 2>&1 || fail 'github-mode auto was refused'
pt_teams 'x | the pages | strict | 1' 'y | the mail | core | 1'; mkdir -p checks; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/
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
sh "$CHECKS/plan.sh" change other 'two lanes, one stage of two steps' --trigger scope-change --evidence step:S02 --expect 'two lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/planner.sh" setup devagent 'jd-a | lanes: x | stage | engineer: e-a
jd-b | lanes: y | engineer: e-b' --words 'two DevAgents' > "$T/out" 2>&1 || fail 'the registry was refused'
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
# --- the run with no watcher: line: the registry issue, both DevAgents declared, the skeleton, stage 1's two tickets ---
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'
mkdir -p "$T/wa" "$T/wb"; dv a here owner/code jd-a; [ "$RC" = 0 ] || fail "jd-a's here failed ($RC)"; nx a
# jd-b's start is an old one, by its claim's own time, so that its silence below counts from no fresh start
GIT_COMMITTER_DATE=2020-01-01T00:00:00Z; export GIT_COMMITTER_DATE; dv b here owner/code jd-b; unset GIT_COMMITTER_DATE; [ "$RC" = 0 ] || fail "jd-b's here failed ($RC)"; nx b
rd step; grep -q '^routing stage=jd-a ' .vid/tw/log || fail "routing did not begin: $(grep '^routing' .vid/tw/log)"
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; N1=$(pubn S01); [ -n "$N1" ] || fail 'the skeleton was not published'; [ "$(labs "$N1")" = dev-jd-a ] || fail "the skeleton is labelled '$(labs "$N1")'"
nx a; grep -qx "claim $N1" "$T/out" || fail "jd-a does not read claim $N1: $(cat "$T/out")"; mk a "$N1" claimed; mk a "$N1" started
# --- zero participation: no watcher: line, so no board, no watch label, no watch issue, no watch read; the registry issue the one made
# beside the tickets, its body the registry's alone; the stage close's conditions, the completion and the status without a watch line ---
boards() { for d in "$FAKEGH"/issues/*; do [ "$(head -n 1 "$d/body" 2>/dev/null)" = 'vid: watch board' ] && echo "${d##*/}"; done; return 0; }
[ -z "$(boards)" ] || fail 'with no watcher: line a watch board was made'
[ ! -e "$FAKEGH/labels/watch" ] || fail 'with no watcher: line the watch label was made'
for d in "$FAKEGH"/issues/*; do ! grep -qx watch "$d/labels" 2>/dev/null && ! head -n 1 "$d/body" 2>/dev/null | grep -q '^vid: watch ' || fail "with no watcher: line #${d##*/} is a watch issue"; done
! grep -q 'issues?labels=' "$FAKEGH/log" || fail "with no watcher: line the round read the watch issues: $(grep 'issues?labels=' "$FAKEGH/log" | head -n 1)"
[ ! -s .vid/round/watch ] || fail 'with no watcher: line the round wrote a watch read'
! grep -qE '^(watch|board|watch-unregistered|watch-hold)[ -]' "$T/rounds" || fail "with no watcher: line the round said a watch line: $(grep -E '^(watch|board)' "$T/rounds" | head -n 1)"
[ "$(grep -c 'issue create' "$FAKEGH/writes")" = 2 ] || fail "with no watcher: line the round made other issues than the registry and the skeleton: $(grep 'issue create' "$FAKEGH/writes" | paste -sd ';' -)"
! grep -qi 'watch' "$FAKEGH/issues/$RN/body" || fail "with no watcher: line the registry issue's body changed: $(cat "$FAKEGH/issues/$RN/body")"
grep -c '^devagent: ' "$FAKEGH/issues/$RN/body" | grep -qx 2 || fail "the registry issue's body does not hold the two DevAgents: $(cat "$FAKEGH/issues/$RN/body")"
sh "$QS" blockers --stage 1 > "$T/out" 2>&1 || :; ! grep -qi 'watch' "$T/out" || fail 'with no watcher: line the stage close names the watch'
sh "$CS" endconds > "$T/out" 2>&1 || :; ! grep -qi 'watch' "$T/out" || fail 'with no watcher: line the completion names the watch'
sh "$CHECKS/end.sh" complete > "$T/out" 2>&1 || :; [ -s .vid/decide/completion.md ] || fail 'no completion report was written'; ! grep -qi 'watch' .vid/decide/completion.md || fail 'with no watcher: line the completion report has a watch line'
sh "$QS" status > "$T/out" 2>&1 || fail 'the status failed'; no '^watch:'
: > "$T/rounds"
# --- the watchers: e-a watches jd-a, e-b watches jd-b; the step makes the board once, and the watch label with it ---
sh "$CHECKS/planner.sh" setup watcher 'e-a | devagent: jd-a | modules: web digest ingest
e-b | devagent: jd-b | modules: mail search' --words 'each engineer watches the DevAgent they keep' > "$T/out" 2>&1 || fail "setup watcher was refused: $(cat "$T/out")"
rd step; ok '^board #[0-9]* made$'; BD=$(boards); [ "$(printf '%s\n' "$BD" | grep -c .)" = 1 ] || fail "not one board: $BD"
# the engineers' watch folders
wnote() { mkdir -p "$T/e$1"; printf 'repo: owner/code\nlogin: e-%s\ndevagent: jd-%s\nenvironment: the toy stack, started by hand\n' "$1" "$1" > "$T/e$1/watch-note.txt"; }
ws() { _e=$1; shift; RC=0; ( cd "$T/e$_e" && FAKE_GH_LOGIN=e-$_e sh "$CHECKS/watch.sh" "$@" ) > "$T/out" 2>&1 < /dev/null || RC=$?; }
wnote a; wnote b
# --- the skeleton's head, decided for real: an architecture question and e-a's EN: decision on it, each holding the merge ---
nx a; grep -qx "work $N1" "$T/out" || fail "jd-a does not work the skeleton: $(cat "$T/out")"
W=$T/bu; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B "t-$N1" origin/main 2>/dev/null; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m skeleton
git -C "$W" push -q -f origin "t-$N1" 2>/dev/null; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
P=$(gh pr create -R $R --head "t-$N1" --base main --title skeleton --body "$(printf 'ticket: #%s\n\nDecisions: none' "$N1")" | sed 's/.*\///')
mkdir -p "$T/r"; send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
rr_put "pr-$P-$h-1" faults/ROW-003/cases-alpha.xml "$(rr_cases ROW-003=fail:gone)"; rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"
AQ='Question: architecture — the digest splits into a module of its own? Default: it stays in the digest module.'
cm issue "$N1" "$AQ" 'by: DM'; AK=$N1:$(ls "$FAKEGH/issues/$N1/comments" | grep -c .)
ws a refresh; [ "$RC" = 0 ] || fail "e-a's refresh failed ($RC)"
ws a post decision "$N1" 'one digest run a morning' 'one run is simpler to watch'; [ "$RC" = 0 ] || fail "e-a's EN: decision was refused: $(cat "$T/out")"
EK=$(sed -n 's/^posted EN: decision \([^ ]*\) on .*/\1/p' "$T/out"); [ -n "$EK" ] || fail 'the EN: decision posted no key'
heads "$P" | grep -qx "EN: decision $EK" || fail "the EN: decision is not on the skeleton's pull request #$P"
cm pr "$P" "vid: decide $H" 'by: MR'
rd step; ok "^decided $P $h ticket: not yet"; DF=.vid/decide/pr-$P-$h.txt
grep -qx "question open — $AK: its answer waits" "$DF" || { cp "$DF" "$T/out"; fail "the architecture question does not hold the skeleton's head"; }
nx a; ! grep -q "^merge $N1\$" "$T/out" || fail 'jd-a merges with the architecture question open'
# the EN: decision taken, as dev-manager.md says: the Decisions line "decided by", DM: taken quoting its first line
printf 'ticket: #%s\n\nDecisions:\n- one digest run a morning | why: one run is simpler to watch — decided by e-a\n' "$N1" > "$T/pb"; gh pr edit "$P" -R $R --body-file "$T/pb" > /dev/null
nx a; ! grep -q "^merge $N1\$" "$T/out" || fail 'jd-a merges before the owner answers the architecture question'
cm pr "$P" "DM: taken \"EN: decision $EK\""
# the owner answers: the head accepted; DevAgent works until it takes the answer, then merges
li; AQN=$(awk -F'\t' -v k="question:$AK" '$2 == k { print $1; exit }' "$T/ql"); [ -n "$AQN" ] || { cp "$T/ql" "$T/out"; fail 'the architecture question is no Q line'; }
sh "$QS" answer "$AQN" 'Keep it in the digest module' > "$T/out" 2>&1 || fail "the architecture answer was refused: $(cat "$T/out")"
rd step; ok "^decided $P $h ticket: accepted"
nx a; ! grep -q "^merge $N1\$" "$T/out" || fail 'jd-a merges before it takes the architecture answer'
RL=$(heads "$N1" | grep '^RM: Question: architecture —' | head -n 1); [ -n "$RL" ] || fail "the architecture answer was not posted on #$N1: $(heads "$N1" | paste -sd ';' -)"
cm issue "$N1" "DM: taken \"$RL\""
nx a; grep -qx "merge $N1" "$T/out" || fail "jd-a does not merge the skeleton once both are taken: $(cat "$T/out")"
gh pr merge "$P" -R $R --merge --match-head-commit "$H" --body 'Role: MR' > /dev/null || fail 'the merge was refused'
rd step; rd step; grep -q "^$P$TB$N1$TB" .vid/decide/merges || fail "the skeleton's merge is not recorded: $(cat .vid/decide/merges 2>/dev/null)"
grep -q 'one digest run a morning.*decided by e-a.*origin: dev-side' DECISIONS.md || fail "the merged EN: decision is not a dev-side line \"decided by e-a\": $(tail -n 2 DECISIONS.md)"
# --- the skeleton's closes and stage 0's stood in (close-stage's records); stage 1: S02 for jd-a, S03 for jd-b ---
tw_closed S01; tw_hand 'closed S01'; tw_hand 'engines alpha'; tw_hand 'candidate 0'; tw_hand 'staged 0'; MC=$(git --git-dir="$T/code.git" rev-parse main)
tw_hand "stage-closed 0 | stand-in: RM at $(printf %.12s "$MC") candidate 1"; pt_rs 's/^stage: 0$/stage: 1/'; tw_close "$N1"
rd next; N2=$(pubn S02); N3=$(pubn S03); [ -n "$N2" ] && [ -n "$N3" ] || fail "S02 and S03 not both published: $(grep '^published' .vid/tw/log)"
[ "$(labs "$N2")" = dev-jd-a ] && [ "$(labs "$N3")" = dev-jd-b ] || fail "stage 1's tickets are labelled '$(labs "$N2")' and '$(labs "$N3")'"
for w in a:$N2 b:$N3; do x=${w%%:*}; n=${w#*:}; nx "$x"; grep -qx "claim $n" "$T/out" || fail "jd-$x does not read claim $n: $(cat "$T/out")"; mk "$x" "$n" claimed; mk "$x" "$n" started; done
# wf <login> <kind> <promise> [<field: value>…]: a finding opened by that login with the watch label, its number in WN
wf() { _a=$1; _k=$2; _p=$3; shift 3; { printf 'vid: watch finding\nkind: %s\nstage: 1\nabout: #%s\npromise: %s\nbreaks-if: the subscriber is misled\nsaw: %s seen\nwhere: -\nevidence: -\nproposal: -\nsame-as: none\nhold: no\n' "$_k" "$N2" "$_p" "$_p"; } > "$T/fb"
  for _f; do _k=${_f%%:*}; awk -v k="$_k" -v l="$_f" 'index($0, k ":") == 1 { print l; next } { print }' "$T/fb" > "$T/fb2"; mv "$T/fb2" "$T/fb"; done
  WN=$(FAKE_GH_LOGIN=$_a gh issue create -R $R --title 'a finding' --body-file "$T/fb" --label watch | sed 's/.*\///'); }
items() { li; grep -c "${TB}watch:$1$TB" "$T/ql" || true; }
# --- a crowded read: S03's ticket blocked on jd-b's question, behind 1,100 newer open watch issues, each with a Question: comment ---
cm issue "$N3" 'Question: S03 — may the footer name the team? Default: it names the product alone.' 'by: DM'; QK=$N3:$(ls "$FAKEGH/issues/$N3/comments" | grep -c .)
i=$(( $(cat "$FAKEGH/next") + 1 )); C0=$i; while [ "$i" -lt $((C0 + 1100)) ]; do d=$FAKEGH/issues/$i; mkdir -p "$d/comments"; printf 'a log\n' > "$d/title"; printf 'vid: watch log zed stage 1\n' > "$d/body"; echo OPEN > "$d/state"; echo watch > "$d/labels"; echo zed > "$d/author"
  printf 'Question: is this a watch question %s?\n' "$i" > "$d/comments/1"; i=$((i + 1)); done; echo $((i - 1)) > "$FAKEGH/next"
rd step; awk -F'\t' -v k="$QK" '$1 == k { f = 1 } END { exit !f }' .vid/decide/queue/questions 2>/dev/null || fail "behind 1,100 watch issues, the blocked ticket's question $QK was not read"
! awk -F'\t' -v c="$C0" '{ split($1, x, ":") } x[1] + 0 >= c + 0 { f = 1 } END { exit !f }' .vid/decide/queue/questions 2>/dev/null || fail "a watch issue's Question: comment was read as a question"
nx b; grep -qx "work $N3" "$T/out" || fail "behind 1,100 watch issues, jd-b does not list its ticket: $(cat "$T/out")"
awk -F'\t' -v OFS='\t' 'NR == 1 { $1 = "2020-01-01T00:00:00Z" } { print }' .vid/round/dev-jd-b > "$T/dv" && cat "$T/dv" > .vid/round/dev-jd-b || fail 'no sign file for jd-b'
rd step; ok "^flag devagent-quiet jd-b #$N3"
i=$C0; while [ "$i" -lt $((C0 + 1100)) ]; do echo CLOSED > "$FAKEGH/issues/$i/state"; i=$((i + 1)); done
# --- a repeat read: one finding read at two steps is one item ---
wf e-a defect 'each saved search gets one digest a day'; A=$WN; rd step; rd step
[ "$(items "$A")" = 1 ] || { cp "$T/ql" "$T/out"; fail "the finding #$A read at two steps is $(items "$A") items, not one"; }
[ "$(awk -F'\t' -v n="$A" '$1 == "watch" && $2 == n' .vid/round/watch | grep -c .)" = 1 ] || fail "the watch read holds #$A more than once"
# --- a same-as: e-b's double of it, no item of its own, shown on #A's item ---
wf e-b defect 'one digest a day for each saved search' "same-as: watch #$A"; S=$WN; rd step
[ "$(items "$S")" = 0 ] || fail "the same-as finding #$S is an item of its own"; grep "^[^$TB]*${TB}watch:$A$TB" "$T/ql" | grep -q "evidence:.*#$S" || { cp "$T/ql" "$T/out"; fail "the same-as finding #$S is not shown on #$A's item"; }
# --- a watch issue with a Question: comment: no scan takes it, no DevAgent works it ---
cm issue "$A" 'Question: may a digest be empty?'; rd step
! awk -F'\t' -v n="$A" '{ split($1, x, ":") } x[1] == n { f = 1 } END { exit !f }' .vid/decide/queue/questions 2>/dev/null || fail "the Question: comment on watch issue #$A was read as a question"
no "^question $A "
for x in a b; do nx "$x"; ! grep -q " $A$" "$T/out" || fail "jd-$x lists the watch issue #$A: $(cat "$T/out")"; done
! heads "$A" | grep -q '^DM: ' || fail "a DevAgent answered on the watch issue #$A"
# --- a hold through the owner's gate: watch-hold once, ViD's own question gating stage 1's rows replaces the item, holding the close until answered ---
wf e-a defect 'every digest names its date' 'hold: asked for stage 1'; HN=$WN; rd step; ok "^watch-hold $HN 1$"; rd step; no '^watch-hold'
SR=$(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" && ($3 == "S02" || $3 == "S03") { print $2 }' | paste -sd ' ' -)
sh "$QS" ask own 'every digest names its date' --gates "$SR" --for "watch:$HN" > "$T/out" 2>&1 || fail "ask own --for was refused: $(cat "$T/out")"; OQ=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out"); [ -n "$OQ" ] || fail 'the own question has no Q number'
[ "$(items "$HN")" = 0 ] || fail "the held finding #$HN stays an item beside its own question"
# --- evidence on an item ViD already holds (its own question, gating the close): shown on that question's line, no item of its own ---
wf e-b evidence 'the date is in the subject line' "about: $OQ"; E=$WN; rd step
[ "$(items "$E")" = 0 ] || fail "the evidence #$E on ViD's question $OQ is an item of its own"
grep "^$OQ$TB" "$T/ql" | grep -q "evidence:.*#$E" || { cp "$T/ql" "$T/out"; fail "the evidence #$E is not shown on the question $OQ it is about"; }
printf '%s\n' $SR > "$T/rf"; bk() { sh "$QS" blockers --stage 1 --rows "$T/rf" > "$T/bk" 2>&1 || :; }
bk; grep -q '^6 own:' "$T/bk" || { cp "$T/bk" "$T/out"; fail "the owner's gate $OQ does not hold stage 1's close"; }
sh "$QS" answer "$OQ" 'Yes, every digest names its date' > "$T/out" 2>&1 || fail "the own answer was refused: $(cat "$T/out")"
bk; ! grep -q '^6 own:' "$T/bk" || { cp "$T/bk" "$T/out"; fail "the owner's gate $OQ still holds stage 1's close once answered"; }
heads "$HN" | grep -q '^RM: ' || fail "the gated answer was not posted on the watch issue #$HN"
# --- a notes save with over-large files: a 101 MB sparse file off the list and a listed record of 2 MB (sparse), on S03's open ticket ---
NB=refs/heads/vid-dev/notes-jd-b; on() { git -C "$T/code.git" ls-tree -r --name-only "$NB" 2>/dev/null | grep -qxF "$1"; }
cnt() { heads "$1" | grep -c "^$2" || true; }
dd if=/dev/null of="$T/wb/big.bin" bs=1 seek=105906176 2> /dev/null || fail 'the 101 MB sparse file could not be made'
dd if=/dev/null of="$T/wb/known-limits.txt" bs=1 seek=2097152 2> /dev/null || fail 'the 2 MB sparse record could not be made'
mkdir -p "$T/wb/tickets"; echo 'claimed: the footer' > "$T/wb/tickets/$N3.txt"; nx b
on "tickets/$N3.txt" || fail "jd-b's notes were not saved beside the over-large files: $(tail -n 3 "$T/wb/dm-report.txt" 2>/dev/null)"
! on big.bin || fail 'the 101 MB file reached the notes branch'; ! on known-limits.txt || fail 'the listed record over 1 MB reached the notes branch'
git -C "$T/code.git" log -1 --format=%s "$NB" | grep -q '^dev notes — left out: known-limits\.txt' || fail "the save's message does not name the record left out: $(git -C "$T/code.git" log -1 --format=%s "$NB")"
[ "$(cnt "$N3" 'vid: notes not saved jd-b — ')" = 1 ] || fail "S03's open ticket got $(cnt "$N3" 'vid: notes not saved') vid: notes not saved comments, not 1"
heads "$N3" | grep '^vid: notes not saved' | grep -qF known-limits.txt || fail 'the notes not saved comment does not name the record left out'
echo 'a known limit' > "$T/wb/known-limits.txt"; nx b; [ "$(cnt "$N3" 'vid: notes saved jd-b')" = 1 ] || fail "the whole save posted $(cnt "$N3" 'vid: notes saved') vid: notes saved comments, not 1"
on known-limits.txt || fail 'the shrunk record was not saved'
# --- stage 1 merged (stood in, as devagent-parallel-acceptance's), its close's records met (close-stage's and end-watch's) ---
mg() { ( cd "$T/dev" && git pull -q origin main 2>/dev/null; g commit -q --allow-empty -m "m$1" && git push -q origin main 2>/dev/null ); MC=$(git --git-dir="$T/code.git" rev-parse main); echo "$1" >> .vid/decide/merged-prs
  printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$MC" "$MC" >> .vid/decide/merges; tw_close "$2"; }
mg 902 "$N2"; mg 903 "$N3"; tw_closed S02; tw_closed S03; tw_hand 'closed S02'; tw_hand 'closed S03'
rd step; X=$(git --git-dir="$T/code.git" rev-parse main); F1=.vid/decide/stage/1/1; mkdir -p "$F1/d1" "$F1/cs" "$F1/w1"; echo "$X" > "$F1/commit"; : > "$F1/named"; : > "$F1/passed"; : > "$F1/d1/passed"; : > "$F1/cs/passed"; : > "$F1/w1/done"
printf 'issue\t90\ncommit\t%s\nasked\t2026-11-10T10:00:00Z\n' "$X" > "$F1/ask"
sh "$CS" conds 1 > "$T/cc" 2>&1 || :; sed -n 's/^3 \(REQ-[0-9]*\) not graded$/\1	pass	1/p' "$T/cc" > .vid/decide/stage/1/s1
sed -n 's/^1 \([A-Z]*-[0-9]*\) accepted, not paid at staging$/\1/p' "$T/cc" | while read -r r; do tw_hand "row $r paid"; done   # the staging deploy stood in
sh "$CS" conds 1 > "$T/cc" 2>&1 || :
[ ! -s "$T/cc" ] || { cp "$T/cc" "$T/out"; fail "stage 1's close is not met with its records stood in"; }
# --- a late finding at the close: counted in the status, the summary and the completion report, holding nothing ---
fnd() { sh "$QS" watchline 2>/dev/null | sed -n 's/.*; findings \([0-9]*\) — .*/\1/p'; }
rd step; sh "$CS" endconds > "$T/e0" 2>&1 || :; F0=$(fnd);   # a step with nothing new first: the watch read drops what closed before it (the evidence closed with Q4) [ -n "$F0" ] || fail 'the watch line is missing while watchers stand'
sh "$CHECKS/end.sh" complete > /dev/null 2>&1 || :; W0=$(sed -n 's/^- the watch: \([0-9]*\) open, .*/\1/p' .vid/decide/completion.md); [ -n "$W0" ] || fail 'the completion report has no watch line while watchers stand'
wf e-b gap 'a digest says when the next one comes' 'stage: 1'; L=$WN; rd step
sh "$CS" conds 1 > "$T/cc" 2>&1 || :; [ ! -s "$T/cc" ] || { cp "$T/cc" "$T/out"; fail "the late finding #$L holds stage 1's close"; }
sh "$CS" endconds > "$T/e1" 2>&1 || :; cmp -s "$T/e0" "$T/e1" || { diff "$T/e0" "$T/e1" > "$T/out" || :; fail "the late finding #$L changed the completion's conditions"; }
[ "$(fnd)" = $((F0 + 1)) ] || fail "the status's watch line counts $(fnd) findings, not $((F0 + 1)), with the late one"
sh "$CS" summary 1 > "$T/out" 2>&1 || fail "stage 1's summary facts were refused: $(cat "$T/out")"
grep -q "^watch$TB.*findings $((F0 + 1)) " "$F1/facts.txt" || { cp "$F1/facts.txt" "$T/out"; fail "stage 1's summary does not count the late finding"; }
sh "$CHECKS/end.sh" complete > /dev/null 2>&1 || :; grep -q "^- the watch: $((W0 + 1)) open, " .vid/decide/completion.md || { grep 'the watch' .vid/decide/completion.md > "$T/out" || :; fail 'the completion report does not count the late finding open'; }
DL=$(grep 'decided by e-a' DECISIONS.md | head -n 1)
# --- a card for each family from the recorded fixture (fixtures/watch-project.sh), each field filled or `not found`; the merged
# EN: decision's line, as ViD recorded it, the card of a dev-side decision "decided by" e-a ---
( T=$T/wp; mkdir -p "$T"; . "$CHECKS/selftest/fixtures/watch-project.sh"; wp_build
  wpg 2026-11-19T09:00:00Z checkout -q main; printf '%s\n' "$DL" >> "$T/dev/spec/DECISIONS.md"; wpg 2026-11-19T09:00:00Z add spec/DECISIONS.md; wpc 2026-11-19T09:00:00Z -m 'the export'; "$WP_GIT" -C "$T/dev" push -q origin main 2>/dev/null
  wx() { ( cd "$T/w" && FAKE_GH_LOGIN=ana-eng sh "$CHECKS/watch.sh" "$@" ) > "$T/o" 2>&1 < /dev/null; }
  wx refresh || { echo "the fixture's refresh failed: $(head -n 3 "$T/o")"; exit 1; }; wx list --all || { echo 'the fixture'"'"'s list failed'; exit 1; }; cp "$T/o" "$T/all"
  for f in P B T A O; do grep -q "^[0-9]*\. [^|]* | $f |" "$T/all" || { echo "the fixture makes no card of family $f"; exit 1; }; done
  sed -n 's/^[0-9]*\. \([^|]*[^| ]\) |.*/\1/p' "$T/all" > "$T/ids"; while IFS= read -r id; do wx card "$id" || { echo "card $id failed"; exit 1; }
    for k in what who why when binds 'held by' undo moved overlaps struggle checked; do v=$(sed -n "s/^$k: //p" "$T/o" | head -n 1); [ -n "$v" ] || { echo "the card $id has no $k (filled or not found)"; exit 1; }; done; done < "$T/ids"
  d=$(printf '%s\n' "$DL" | sed -n 's/^- \*\*\(D-[0-9]*\)\*\* .*/\1/p'); wx card "$d" || { echo "no card $d for the merged EN: decision"; exit 1; }
  grep -qx "who: e-a (decided by), the dev side" "$T/o" && grep -q '^family: B' "$T/o" || { echo "the merged EN: decision's card does not say decided by e-a, the dev side's: $(grep -E '^(who|family):' "$T/o" | paste -sd ';' -)"; exit 1; }
) > "$T/out" 2>&1 || fail "$(tail -n 1 "$T/out")"
exit 0
