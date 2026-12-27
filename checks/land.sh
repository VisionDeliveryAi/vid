#!/bin/sh
# Purpose: ViD's landing of a counted change to the spec during a run (v0.26.10.25.5, R1–R5). /vid fix's and /vid add's
# ticket-mode branch drafts the change and asks the owner once; the owner's yes lands it, here, inside /vid run's session, so
# the run's stage stays the newest and plan.sh stays on. It commits ViD's spec files alone and reads no code. Run at the top
# of ViD's repository.
#   draft --review <file> [--why "<one line>"] [--plan <file>] [--for <item key>[,…]] [--replaces <n>]   (--for, v0.26.10.26.5: the findings it answers, for the stage close) the working tree's uncommitted changes to the spec files become draft <n>,
#       .vid/decide/drafts/<n>/ (base, files/, tool: claude-code or other, what wrote it; plan: the whole new vid-plan block when the change places rows, why, count,
#       sets), and the tree is put back as HEAD holds it: the draft commits nothing. Prints `draft <n>`, then its count.
#       The testing strategy, part P: one that resets a row or amends an item says, in its why, `seen: … ; right: … ; stays: …`, or it is refused, the tree kept (three, below)
#       v0.26.10.26.7 (R4): the landing's dry run first; refused, no draft is made and the tree stays; FP-P2 F-46: every other line
#       the dry run wrote (a refusing hook's) is printed first, indented, under `ViD land: the dry run's checks said:`, the refusal last. --replaces <n> marks
#       draft n replaced (`replaced <n>`), and its Q line closes. --review <file> (R5) is required: the fresh-agent review's
#       output, `none` or `finding <id>[, <id>…] | <why>` lines, each id a row of the draft's, one its PRD.md defines (an item, a
#       mechanism, a dimension or an answer) or a decision line `D-NNN` its DECISIONS.md holds, kept as <n>/review, the file given byte for byte
#       IR I5: --map <file>, an incorporation's map, kept beside the review as <n>/map: required when the why begins
#       `/vid incorporate:` (as /vid add's begins `/vid add:`), refused on any other draft. Its entries, one a line (a blank line
#       or one beginning # skipped): a change `<file> | <where> | today: … | change: … | record: …`, `left: …` or `open: …`
#       BL-B3 R8: every draft carries the design too — DESIGN-BRIEF.md and DESIGN-AMENDMENT-BRIEF.md are spec files like the others
#       (files/), and each file under design/ that differs from HEAD or is untracked is copied, at its path, under <n>/design/; a file
#       under design/ the tree deletes refuses the draft (a design file is removed only by a full design round), unless the why is a
#       full round's, `/vid design round: …`: then each is a line of <n>/deleted, removed in the law commit and restored by the
#       roll-back. The dry run runs checks/design-join.sh on its scratch copy when the draft carries a design file or DESIGN-BRIEF.md,
#       and refuses on its refusal. Once the dry run
#       passes, design/ is put back as HEAD holds it: changed files checked out, the draft's new files removed. Names holding a space
#       are read and written whole
#   count <n>                     the draft's count, and the Q line's words; a draft with a map adds `map: <c> changes, <l> left,
#       <o> open` before its words line, and the words name the same counts
#   <n> --words "<the owner's yes>"   lands draft n. Refused, nothing landed: exit 3 while plan.sh's gate is off, a pause or
#       any stop (it waits for continue); exit 4 when a spec file its checks were judged on, or one it holds,
#       changed between the draft's base and HEAD (stale, SC-11: the files and the commit named, SP redrafts; HEAD moved by anything else,
#       a refresh of checks/, lands it on HEAD); exit 1 when the dry
#       run on a scratch copy refuses (a court, plan.sh change, rule A or B, planner.sh check: SC-10b, only on a flag the draft
#       adds over the recorded plan's, as plan.sh change; the ones it had are said, `flagged before: …`). Then: the records (R4, R5),
#       the commits as develop makes them (IR I5: ARCHITECTURE.md and BASELINE.md first, so a decision labelled with a module the
#       draft adds finds it in the staged module table; then the PRD with GRADING-CHECKLIST.md and NOTES.md (and DESIGN-AMENDMENT-BRIEF.md, BL-B3 R8); one law commit of INVENTORY.md and
#       STAGES.md (BL-B3 R8: and DESIGN-BRIEF.md and the draft's <n>/design/ files, written into place right before it, the commit made
#       with VID_ROLE=fix when it holds a file under design/, the owner's yes sanctioning it); PLAN.md alone; FP-P2 §11.2: DECISIONS.md last, alone, so a decision labelled with a row or a test the draft adds
#       finds it in the staged inventory, as the hook's own order asks; a group the draft holds no file of makes no commit; each with `Decisions: admits <the draft's why> (<its count
#       line>) — the owner's yes`, 0.26.10.29.5, DP-1 R7), the plan change, planner.sh reratify in the owner's
#       words, and last each withdrawn ask's issue closed on GitHub. --by RM after the words (queue.sh answer draft:<n> --by RM yes): a landing
#       ViD makes by the spec, the words the ids the findings break; its commits, plan change (trigger test-evidence) and ratification say so,
#       and none names the owner; refused unless that entry found it ViD's to land (<n>/byspec)
#       --by delegate or stand-in (an answer given in the owner's place, or by a stand-in): the same landing as the owner's yes, its texts saying
#       whose it is; an Owner: line only where the draft adds an owner's answer, its words saying the same
# Records: .vid/decide/landed (`<id> <the landing, 12> <time>`, each reset or added line, a journey's transitions with it);
# for each: its counts, limits, halted, record and state lines gone, a `reset` ruling, its handed row line dropped, every
# unpublished fix line without it; `reached <row> <item> <landing> | stand-in: SP` for a reached row a ticket holds; a
# reopened step's closed line dropped and its newest ask withdrawn (.vid/decide/close/<step>/<k>/withdrawn). v0.26.10.26.7 (R9): a
# reached row a published ticket holds withdraws every newest live close whose rows hold it, recorded in <k>/reached.
# 0.26.10.29.2 (R2): /vid stage's re-cut, a draft whose why begins `/vid stage:`, carries a deleted STAGES.md (<n>/deleted) and the
# owner's answer row (refused without one); the dry run refuses it when it changes a stage closed (its stage-closed line) or deployed
# (a candidate's D1 passed, or a production line covering it) or leaves a stage with no row; its landing withdraws every candidate
# of each stage it changes (.vid/decide/stage/<N>/<c>/withdrawn, with its C3, S1 and D1 okay still out), its plan change is a
# scope-change, RUN-STATE's stage: moves to the new cut's current stage, and it records the stage-cut event.
# GM-3 U2, in GitHub manual (lib.sh's manual): the door drafts and lands again, as a pending change. The draft takes no --plan and
# no PLAN.md change (refused, naming the analysis, /vid next planning-analysis: placing rows and PLAN.md's lines are its); a saved
# draft holding either (a plan block, files/PLAN.md, or PLAN.md in deleted) is refused at the landing too, exit 1. Around
# the draft's dry run and the landing, land.sh opens a `stage name=replan` of its own, unless a stage holds plan.sh's gate on
# already, and ends it on every path. In the dry run and the landing alike: no plan change, no planner.sh reratify, no move of
# RUN-STATE's stage:, no dry-run planner.sh check (the plan stays the applied version's, for the apply); a re-cut's stage left with
# no row is read by planner.sh rows --at <the landing's commit>; no publish-approved event (a landing in GitHub manual approves no
# publish, and the writer's gate there reads none). Nothing is posted: each close ask or stage candidate's ask the landing
# withdraws is recorded as today, its issue neither commented on nor closed, and a line of .vid/next/withdrawn
# (`<issue><TAB><landing, 12><TAB><time><TAB><why>`) for next.sh triggers to list (`withdrawn #<n> <why>`) while the read shows
# the issue open; the landing prints `withdrawn #<n>: <why>` for each. The records and the commits are GitHub auto's.
#   step [--stages <commit>] [--block <file>] [--if-new] --why "<line>" --trigger <t> [--evidence <e>] --expect "<line>" [--plan-only]
#       (--reratify <base> <to> <held> | --review <file> [--had <file>]) --words "<the owner's words>"   GM-4 F9: the one landing step, the stage
#       move, the plan change and the ratification (landstep, below), as GitHub auto's landing makes them; GitHub manual's apply
#       calls it (replan.sh apply), GM M3 holding it there until the apply. Prints `stage <k>`, `plan <hash>`, `answer <k> keep`
#       and `ratified`, each as recorded; exit 1 naming the part refused, 2 on a usage error
#   The dry run's scratch copy takes .vid/ by lib.sh's one list (vid_scratch, FP-P2 F-052): no live lock, share bundle, mark or kept records.
#   recover   FP-P2 OW-5: a landing stopped from outside (a kill, a crash, a power cut) rolled back before anything else. The landing
#       marks itself, right after its dry run passes and before its records, in .vid/landing/ (h, its pid and start as lib.sh's locks
#       write them; base; draft; the backups its roll-back uses, bk-*, RUN-STATE's stage: as it was and in GitHub manual
#       .vid/next/withdrawn or its absence; then ready, written last); every end of the landing that is not a kill removes it (the
#       landing done, after its last local record and before any post; a roll-back done), and a roll-back that fails keeps it.
#       recover, under .vid/landing.lock: no mark, or a mark whose h is a live process, nothing (exit 0); no ready, the mark removed;
#       else, once git's index, its lock files and .vid/metrics-events have been still for VID_LAND_QUIET seconds (60; at most twice
#       that, then refused), and only when every commit between the base and HEAD is the landing's own (`Land draft <n>, …` with its
#       `Decisions: admits` line; another refuses, naming it, the mark kept): git's index.lock and next-index-*.lock removed, HEAD and
#       each spec file put back to the base, each git step checked, then the records; checked, the mark removed, `land-recovered
#       draft=<n> base=<12>` recorded and `land recovered: …` printed; failing, exit 1 naming the step, the mark kept. lib.sh's
#       landing_recover runs it first at the named entries (connect.sh start, round.sh, queue.sh answer, github.sh tw-hand,
#       next-move.sh call, land.sh <n> and draft); github.sh state-save and state-restore refuse while the mark exists
# Usage: sh checks/land.sh draft --review <file> [--why "<…>"] [--plan <file>] [--for <keys>] [--replaces <n>] [--map <file>] | count <n> | <n> --words "<the owner's yes>" [--by RM|delegate|stand-in] | step … | recover
# serves: tickets (0.26.10.28.4, M9)
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
D=.vid/decide; DR=$D/drafts; HAND=.vid/tw/handed; LOG=.vid/tw/log
die() { echo "ViD land: $*" >&2; exit 2; }
ref() { echo "ViD land: refused — $1" >&2; exit "${2:-1}"; }
# putd <folder> <copy>: a folder replaced in four steps — the copy beside it as .put.$$.<name>, the live one aside as .old.$$.<name>,
# the copy in, the old one removed; a step that fails stops it with the live folder whole (v0.26.10.28.1, R6); each rename through mvr (0.26.11.1.4, R6)
# PB-7: a folder rename refused after mvr's tries (a synced folder refuses one while a file in it is open) restores the folder file by
# file instead (putf); only when that fails too is the restore failed
putd() { _q=$(dirname "$1")/.put.$$.$(basename "$1"); _o=$(dirname "$1")/.old.$$.$(basename "$1"); rm -rf "$_q" && cp -R "$2" "$_q" || { rm -rf "$_q"; return 1; }
  if [ -e "$1" ]; then mvr "$1" "$_o" || { rm -rf "$_q"; putf "$1" "$2"; return; }; fi
  mvr "$_q" "$1" || { [ ! -e "$_o" ] || mvr "$_o" "$1"; rm -rf "$_q"; if putf "$1" "$2"; then [ ! -e "$_o" ] || rm -rf "$_o" || true; return 0; fi
    [ ! -e "$_o" ] || rm -rf "$1"; return 1; }; rm -rf "$_o" || true; }   # the old folder not renamed back and the file-by-file restore failed: its partial copy goes, so the next start renames the old one back   # the copy is in: an old folder left behind is no failed restore
# putf <folder> <copy> (PB-7): the folder made the copy file by file: each file of the copy put in place by put's file rename (never a
# copy over a record, lib.sh's rule), then each file the copy lacks removed
putf() { mkdir -p "$1" && ( cd "$2" && find . -type f ) > "$T/pf" && ( cd "$1" && find . -type f ) > "$T/pg" || return 1
  while IFS= read -r _f; do _f=${_f#./}; mkdir -p "$1/$(dirname "$_f")" && put "$1/$_f" < "$2/$_f" || return 1; done < "$T/pf"
  while IFS= read -r _f; do _f=${_f#./}; [ -f "$2/$_f" ] || rm -f "$1/$_f" || return 1; done < "$T/pg"; }
# a roll-back stopped between its two renames left .vid/.old.<pid>.<name> and no live folder: it is renamed back first
for _o in .vid/.old.*.decide .vid/.old.*.plans .vid/.old.*.plan; do [ -d "$_o" ] && [ ! -e ".vid/${_o##*.}" ] || continue; mvr "$_o" ".vid/${_o##*.}"; done
[ -f .vid/RUN-STATE.md ] && [ -f INVENTORY.md ] || die "run it at the top of ViD's repository"
SPEC='PRD.md GRADING-CHECKLIST.md NOTES.md DECISIONS.md INVENTORY.md STAGES.md ARCHITECTURE.md PLAN.md BASELINE.md DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md'   # IR I5: BASELINE.md carried too; BL-B3 R8: the design's two briefs
# BL-B3 R8: dfiles, each file under design/ that differs from HEAD or is untracked, `<M|D><TAB><path>` a line (D: the tree deletes it;
# M: changed or new), read NUL-separated so a name holding a space is whole; dclean, none
dfiles() { { git diff -z --no-renames --name-status HEAD -- design/ 2>/dev/null | tr '\0' '\n' | awk 'NR % 2 { s = substr($0, 1, 1); next } { print (s == "D" ? "D" : "M") "\t" $0 }'
    git ls-files -z --others --exclude-standard -- design/ 2>/dev/null | tr '\0' '\n' | awk 'NF { print "M\t" $0 }'; } | awk '!s[$0]++'; }
dclean() { [ -z "$(dfiles)" ]; }
# dback <commit> <list file>: each path of the list (one a line) put back as <commit> holds it: unstaged, then checked out, or removed
# when the commit holds none
dback() { while IFS= read -r _p; do [ -n "$_p" ] || continue; git reset -q "$1" -- "$_p" > /dev/null 2>&1 || :
    if git cat-file -e "$1:$_p" 2>/dev/null; then git checkout -q "$1" -- "$_p" || return 1; else rm -f -- "$_p" || return 1; fi; done < "$2"; }
# dlist <draft dir>: the draft's design files, their paths under design/, one a line
dlist() { [ -d "$1/design" ] || return 0; ( cd "$1" && find design -type f ) | LC_ALL=C sort; }
# ddel <draft dir>: the design files a full round's draft deletes, one a line
ddel() { grep '^design/' "$1/deleted" 2>/dev/null || :; }
HASHF='PRD.md INVENTORY.md STAGES.md GRADING-CHECKLIST.md ARCHITECTURE.md PLAN.md'
JUDGED="$HASHF DECISIONS.md design"   # SC-11: what a draft's checks were judged on
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
LBY=''; LYES=''   # --by: the words as given, and whose yes it is when not the owner's: RM's, by the spec (queue.sh's dspec), a delegate's in the owner's place, or
# a stand-in's. No commit, plan change or ratification then says the owner's yes, and WORDS says whose they are
# GM-3 U2: MAN, GitHub manual. GM-4 F2 (I4): the landing opens no stage of its own; the call's is vid-connect's (connect.sh start),
# so with the gate off a landing is refused as GitHub auto's is, and a draft by plan.sh's refusal in its dry run
MAN=''; ! manual || { MAN=1; sigend; }
# pblock <file>: the vid-plan block's body
pblock() { sed -n '/^```vid-plan[[:space:]]*$/,/^```[[:space:]]*$/p' "$1" | sed '1d;$d'; }
# stepsof <ids file> <block file>: `<id> <step>` for each id a step's rows hold, ranges expanded
stepsof() { awk -v IDS="$1" "$RNG"' function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s } BEGIN { while ((getline l < IDS) > 0) W[l] = 1 }
  /^[ \t]*step[ \t]/ { n = split($0, f, "|"); id = tr(f[1]); sub(/^step[ \t]+/, "", id)
    for (i = 2; i <= n; i++) { x = tr(f[i]); if (x !~ /^rows:/) continue; m = split(substr(x, 6), t, /[ ,\t]+/)
      for (j = 1; j <= m; j++) { y = t[j]; if (y == "") continue; q = split(rng(y), e, " "); for (k = 1; k <= q; k++) if (e[k] in W) print e[k], id } } }' "$2"; }
# the draft's block: its plan, else RUN-STATE's
dblock() { if [ -s "$1/plan" ]; then cat "$1/plan"; else plan_block; fi; }   # RUN-STATE's by plan.sh's form (lib.sh); a draft's own plan file keeps pblock
# 0.26.10.29.2 (R2): the owner's re-cut of the stages, /vid stage's ticket-mode draft, its why beginning `/vid stage:` (as /vid add's
# begins `/vid add:`). gone <draft dir> <file>: the draft deletes the file; recut <draft dir>: the draft is a re-cut
SD=$D/stage
gone() { grep -qxF "$2" "$1/deleted" 2>/dev/null; }
recut() { head -n 1 "$1/why" 2>/dev/null | grep -q '^/vid stage:'; }
# cutd <draft dir> <base>: each stage the draft's cut changes, one number a line: a stage whose rows or PRD items differ between the base's
# STAGES.md and the draft's (none: one stage), read by stages.sh scope, as every court reads them. 0.26.10.29.4 (phase 4 R5): the base cut
# over the base's PRD.md and INVENTORY.md, the draft cut over the draft's (the base's where the draft carries none), so a requirement the
# draft adds to a closed stage's feature and splits to an open stage changes the open stage alone; a move of an existing one still changes both
cutd() { for s in a b; do rm -rf "$T/c$s"; mkdir -p "$T/c$s"; for f in PRD.md INVENTORY.md; do if [ "$s" = b ] && [ -f "$1/files/$f" ]; then cp "$1/files/$f" "$T/c$s/"; else git show "$2:$f" > "$T/c$s/$f" 2>/dev/null || true; fi; done; done
  git show "$2:STAGES.md" > "$T/ca/STAGES.md" 2>/dev/null || rm -f "$T/ca/STAGES.md"; if [ -f "$1/files/STAGES.md" ]; then cp "$1/files/STAGES.md" "$T/cb/"; elif ! gone "$1" STAGES.md; then cp "$T/ca/STAGES.md" "$T/cb/" 2>/dev/null || true; fi
  for s in a b; do ( cd "$T/c$s" || exit 1; m=1; [ ! -f STAGES.md ] || m=$(sed -n '/^```vid-stages/,/^```$/p' STAGES.md | sed -n 's/^[[:space:]]*STAGE-0*\([0-9][0-9]*\)[[:space:]]*|.*/\1/p' | sort -n | tail -n 1); [ -n "$m" ] || m=1
      k=0; while [ "$k" -le "$m" ]; do lread "$T/q$s" stages scope --upto "$k" --reqs || exit 1; sed "s/\$/ $k/" "$T/q$s"; k=$((k + 1)); done ) > "$T/m0$s" || return 1   # R6: a read that fails is no empty cut
    awk '!s[$1]++' "$T/m0$s" > "$T/m$s"; done
  awk 'FILENAME == ARGV[1] { A[$1] = $2; next } { B[$1] = $2 } END { for (i in A) if (!(i in B) || A[i] != B[i]) { print A[i]; if (i in B) print B[i] } for (i in B) if (!(i in A)) print B[i] }' "$T/ma" "$T/mb" | sort -nu; }
# deployed <N>: any candidate of stage N, not withdrawn by a re-cut, has its D1 passed, or a production line covers stage N; closed <N>: its stage-closed line.
# The `staged <N>` line is no test: only the run's first passed D1 writes one
deployed() { for c in $(ls "$SD/$1" 2>/dev/null | grep -E '^[0-9]+$'); do [ -f "$SD/$1/$c/d1/passed" ] && { [ ! -f "$SD/$1/$c/withdrawn" ] || grep -q '^tooling ' "$SD/$1/$c/withdrawn"; } && return 0; done
  sed -n 's/^production \([0-9][0-9]*\) .*/\1/p' "$HAND" 2>/dev/null | awk -v n="$1" '$1 >= n { f = 1 } END { exit !f }'; }
# BL2-1 §11: closed once (any stage-closed line), not close-end.sh's newest candidate: a re-cut never changes what a close recorded
sclosed_() { grep -q "^stage-closed $1 " "$HAND" 2>/dev/null; }
# cutn <STAGES.md>: its stage numbers, lowest first; none, with no file (one stage: 1)
cutn() { if [ -f "$1" ]; then sed -n '/^```vid-stages/,/^```$/p' "$1" | sed -n 's/^[[:space:]]*STAGE-0*\([0-9][0-9]*\)[[:space:]]*|.*/\1/p' | sort -n; else echo 1; fi; }
# hollow <stages file> [<commit>]: each stage it names that the landed cut holds and that holds no row by its effective stage, planner.sh rows'
# (a PLAN.md `moved:` counted), as close.sh's sstages and admission read it; run where the cut has landed (the dry run's copy)
hollow() { if [ -n "${2:-}" ]; then lread "$T/hr0" planner rows --at "$2" || return 1; else lread "$T/hr0" planner rows || return 1; fi   # GM-3 U2: <commit>, in GitHub manual
  grep -v '^#' "$T/hr0" > "$T/hr"; cutn STAGES.md > "$T/hn"
  for k in $(cat "$1"); do grep -qx "$k" "$T/hn" || continue; awk -F'\t' -v k="$k" '$5 ~ /^[0-9]+$/ && $5 + 0 == k + 0 { f = 1 } END { exit !f }' "$T/hr" || echo "$k"; done; }
# curst <STAGES.md>: the cut's current stage, as close.sh's stage close moves RUN-STATE's stage: on — its lowest stage with no
# stage-closed line, the final one when each is closed
curst() { k=''; for n in $(cutn "$1"); do k=$n; sclosed_ "$n" || break; done; echo "${k:-1}"; }
# stmove <commit>: the landing step's stage move (GM-4 F9): RUN-STATE's stage: moved to the current stage of the cut STAGES.md holds
# at <commit> (none there: one stage), printing `stage <k>` when it moved; run before the step's plan change, so a re-cut's own
# change is judged at the stage it lands in. First of all, whatever the re-cut changed, bsend
# bsend: the owner's yes to two stages at once was given for the cut that ends here: its `beside:` line goes, said in one line; and ViD's own question
# that offers the next stage, with no answer yet, names that cut's steps: its mark is `beside:cut`, so it leaves the list and takes no answer
bsend() { _bn=$(sed -n '/^## /q;s/^beside:[[:space:]]*\([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md | head -n 1)
  if [ -n "$_bn" ]; then rs_edit sed '/^beside:/d' || return 1; ev "stage-beside n=$_bn state=off"
    echo "stage $((_bn + 1)) beside stage $_bn: off · the stages were cut again; to go on with both, the owner says so again"; fi
  [ -f "$D/queue/own" ] || return 0
  awk -F'\t' -v OFS='\t' -v A="$D/queue/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); N[x[2]] = 1 } } $5 ~ /^beside:[0-9]+$/ && !(("own:" $1) in N) { $5 = "beside:cut" } { print }' "$D/queue/own" > "$T/own" || return 1
  cmp -s "$T/own" "$D/queue/own" || put "$D/queue/own" < "$T/own"; }
stmove() { bsend || return 1; git show "$1:STAGES.md" > "$T/stg" 2>/dev/null || rm -f "$T/stg"; k=$(curst "$T/stg"); grep -q '^stage:' .vid/RUN-STATE.md || return 0
  ! grep -q "^stage:[[:space:]]*$k\$" .vid/RUN-STATE.md || return 0; rs_edit sed "s/^stage:[[:space:]]*[0-9][0-9]*/stage: $k/" && echo "stage $k"; }

# three <draft> (the testing strategy, part P): which of a correction's three words its why does not say, as `seen, right and stays`, a word
# with nothing after it among them, or nothing. Asked only when the draft resets a row or amends an item, its why has no other verb's prefix, and
# a key it answers (--for) is none of these: a finding ViD ruled, one the owner chose among a stage's low findings (`act`), a part a
# deploy gate shows (later:), a sign-off received (signoff:<row>: a signature, no correction), an architecture correction agreed (own:<id>.<form>)
three() { case $WHY in '/vid add:'*|'/vid stage:'*|'/vid incorporate:'*|'/vid design:'*|'/vid design round:'*) return 0 ;; esac
  awk -F'\t' '$1 == "reset" && $3 != "transition" { f = 1 } END { exit !f }' "$1/sets" || { [ -f "$1/files/PRD.md" ] && git show "$(cat "$1/base"):PRD.md" 2>/dev/null | diff - "$1/files/PRD.md" | grep -Eq '^> [ \t]*[A-Z][A-Za-z0-9]*-[A-Za-z0-9_-]+ AMENDED[ \t]*[|]'; } || return 0
  if [ -s "$1/for" ] && awk -F'\t' -v A="$D/queue/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); B[x[2]] = x[5]; V[x[2]] = x[3]; W[x[2]] = x[4]; if (x[2] ~ /^stage:.*:lows$/ && x[3] ~ /^act [0-9]/) C[x[4]] = 1 } }
      !NF || /^(later:|signoff:|own:[0-9]+[.][0-9]+$)/ { next } /^(finding|stage):/ && (B[$0] == "RM" || (V[$0] == "row" && (W[$0] in C))) { next } { no = 1; exit } END { exit no }' "$1/for"; then return 0; fi
  printf '%s\n' "$WHY" | awk '{ n = split("seen right stays", w, " "); s = " " $0; for (i = 1; i <= n; i++) { r = ""; if (match(s, "[ ;(]" w[i] ":")) { r = substr(s, RSTART + RLENGTH); sub(/;[ \t]*(seen|right|stays):.*/, "", r); gsub(/[ \t;.]/, "", r) } if (r == "") m[++k] = w[i] }
      for (i = 1; i <= k; i++) o = o (i == 1 ? "" : i == k ? " and " : ", ") m[i]; print o }'; }

# v0.26.10.26.5: --for records the items a draft answers, in <draft>/for
# v0.26.10.26.7 (R4, W-5): the landing's dry run runs at draft time, the re-ratifying in its check-only form (placeholder words, in
# the scratch copy alone); a refused draft is not made, its refusal names the check, and the tree is kept for SP to correct.
# --replaces <n>: once the new draft is made, draft n is marked replaced (<n>/replaced, the new number), its Q line closed
cmd_draft() { WHY=''; PL=''; FOR=''; RPL=''; RV=''; MP=''; while [ $# -ge 2 ]; do case $1 in --why) WHY=$2 ;; --plan) PL=$2 ;; --for) FOR=$2 ;; --replaces) RPL=$2 ;; --review) RV=$2 ;; --map) MP=$2 ;; *) die "unknown $1" ;; esac; shift 2; done
  [ -z "$PL" ] || [ -f "$PL" ] || die "no plan block file at $PL"
  # GM-3 U2: in GitHub manual the draft places no row: the plan block and PLAN.md's lines are the analysis's
  [ -z "$MAN" ] || [ -z "$PL" ] || ref 'GitHub manual: a draft takes no --plan block: placing its rows, and the PLAN.md lines they need, is the analysis'"'"'s (/vid next planning-analysis)'
  # IR I5: an incorporation's draft carries its map; no other draft does
  case $WHY in '/vid incorporate:'*) [ -n "$MP" ] || ref 'no --map: an incorporation drafts with its map, every place the record changes and every place left'; [ -s "$MP" ] || ref "--map $MP: no map there" ;;
    *) [ -z "$MP" ] || ref '--map is an incorporation'"'"'s, whose why begins /vid incorporate:' ;; esac
  [ -n "$RV" ] || ref 'no --review: a fresh agent reviews the change over the rows it touches first, and its output (finding <id>[, <id>…] | <why> lines, or none; each id a row of the draft'"'"'s, an id its PRD.md defines, or a decision line D-NNN its DECISIONS.md holds) is the draft'"'"'s record'
  [ -s "$RV" ] || ref "--review $RV: no review output there"
  if [ -n "$RPL" ]; then O=$DR/$RPL; [ -f "$O/base" ] || die "--replaces $RPL: no draft $RPL"; for z in landed declined replaced; do [ ! -f "$O/$z" ] || ref "--replaces $RPL: draft $RPL is $z already"; done; fi
  CH=''; for f in $SPEC; do [ -z "$(git status --porcelain -- "$f" 2>/dev/null)" ] || CH="$CH $f"; done
  # BL-B3 R8: design/ too; a deletion under it refuses the draft, unless the draft is a full design round's
  DF=$T/dfiles; dfiles > "$DF"; dd=$(awk -F'\t' '$1 == "D" { print $2; exit }' "$DF")
  case $WHY in '/vid design round:'*) ;; *) [ -z "$dd" ] || ref "a design file is removed only by a full design round: $dd is deleted in the tree; put it back (git checkout HEAD -- <the file>) and draft again" ;; esac
  awk -F'\t' '$1 == "M"' "$DF" | cut -f2- > "$T/dpaths"; cut -f2- "$DF" > "$T/dall"   # the files to copy; every path to put back
  [ -n "$CH" ] || [ -s "$T/dall" ] || ref 'no spec file differs from HEAD: draft the change in the working tree first'
  # DR-8.5 (ENGINEERS-WATCH): a draft made for an architecture question (--for question:<n>:<k>, its record a `Question: architecture —`)
  # changes both ARCHITECTURE.md and DECISIONS.md, landed in its one landing as any draft is
  for k in $(printf '%s\n' "$FOR" | tr ',' ' '); do case $k in question:*) ;; *) continue ;; esac
    awk -F'\t' -v i="${k#question:}" '$1 == i && index($3, "Question: architecture —") == 1 { f = 1 } END { exit !f }' .vid/decide/queue/questions 2>/dev/null || continue
    for f in ARCHITECTURE.md DECISIONS.md; do case " $CH " in *" $f "*) ;; *) ref "the draft answers the architecture question ${k#question:}: it changes ARCHITECTURE.md and DECISIONS.md both, and $f is unchanged" ;; esac; done; done
  case " $CH " in *' PLAN.md '*) [ -z "$MAN" ] || ref 'GitHub manual: the draft changes PLAN.md, and a landed PLAN.md change would end the ratification: the standing and class lines the change needs come with the analysis (/vid next planning-analysis); put PLAN.md back as HEAD holds it and draft again' ;; esac
  mkdir -p "$DR"; n=$(( $(ls "$DR" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -n 1 | grep . || echo 0) + 1 ))
  # made under a name no reader takes for a draft, and given its number once it is whole: a call stopped midway leaves no half draft that
  # the readers wait for; what one left goes here
  rm -rf "$DR"/.making-*; X=$DR/.making-$n; mkdir -p "$X/files"
  git rev-parse HEAD > "$X/base"; printf '%s\n' "${WHY:-a change to the spec}" > "$X/why"; [ -z "$MP" ] || cp "$MP" "$X/map"
  # SPEC-ON-CODEX R1: the tool that wrote it stays with the draft, whichever tool hands it in; one that replaces another tool's is that tool's still
  _t=$HERE/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"   # which tool this is, and in Codex the conversation's name (SPEC-ON-CODEX R1)
  [ -z "$RPL" ] || [ "$(cat "$O/tool" 2>/dev/null)" != other ] || vid_wrote=other; [ -z "${vid_wrote:-}" ] || echo "$vid_wrote" > "$X/tool"
  [ -z "$FOR" ] || printf '%s\n' "$FOR" | tr ',' '\n' | grep . > "$X/for"; [ -z "$PL" ] || pblock "$PL" > "$X/plan" 2>/dev/null; [ -z "$PL" ] || [ -s "$X/plan" ] || cp "$PL" "$X/plan"
  # 0.26.10.29.2 (R2): a spec file the tree deletes (STAGES.md, a re-cut back to one stage) is carried as a line of <n>/deleted
  for f in $CH; do if [ -f "$f" ]; then cp "$f" "$X/files/$f"; else echo "$f" >> "$X/deleted"; fi; done
  # BL-B3 R8: each changed or new file under design/, at its path under the draft
  while IFS= read -r p; do mkdir -p "$X/$(dirname "$p")" && cp "$p" "$X/$p" || { rm -rf "$X"; ref "the design file $p could not be copied into the draft"; }; done < "$T/dpaths"
  awk -F'\t' '$1 == "D"' "$DF" | cut -f2- >> "$X/deleted"; [ -s "$X/deleted" ] || rm -f "$X/deleted"   # a full round's deletions
  ( count "$X" ) || { rm -rf "$X"; exit 1; }
  _w3=$(three "$X") || { rm -rf "$X"; exit 1; }; [ -z "$_w3" ] || { rm -rf "$X"; ref "the draft resets a row or amends an item, and its --why does not say $_w3; a correction's says seen: <what was seen> ; right: <what is right> ; stays: <what stays as it is>; no draft is made and the tree is kept, draft it again"; }
  # v0.26.10.26.7 (R5 b, W-6): the review's record, as planner.sh review --in records the planner's: `none` alone, or one
  # `finding <id>[, <id>…] | <why>` a line, each id a row the draft resets, adds, reaches or records, or one the draft's PRD.md
  # defines (its copy, else the base's): an item, a mechanism, a dimension or an answer, a row of its vid-prd, vid-prd-mechanisms,
  # vid-prd-contract or vid-prd-answers block, as the review pass may target them (a contradiction names every side); and a decision
  # line's id, `- **D-NNN** …`, that the draft's DECISIONS.md holds (its copy, else the base's): the mechanism's side of a finding
  awk -F'\t' '{ print $2 }' "$X/sets" > "$T/sid"; if [ -f "$X/files/PRD.md" ]; then cat "$X/files/PRD.md"; else git show "$(cat "$X/base"):PRD.md" 2>/dev/null || :; fi |
    awk '/^```vid-prd(-mechanisms|-contract|-answers)?[ \t]*$/ { b = 1; next } /^```/ { b = 0; next } b && match($0, /^[ \t]*[A-Z][A-Za-z0-9]*-[A-Za-z0-9_-]+( AMENDED)?[ \t]*\|/) { x = substr($0, 1, RLENGTH - 1); gsub(/^[ \t]+|[ \t]+$/, "", x); sub(/ AMENDED$/, "", x); print x }' >> "$T/sid"
  if [ -f "$X/files/DECISIONS.md" ]; then cat "$X/files/DECISIONS.md"; else git show "$(cat "$X/base"):DECISIONS.md" 2>/dev/null || :; fi |
    awk 'match($0, /^- \*\*D-[0-9]+\*\*/) { print substr($0, 5, RLENGTH - 6) }' >> "$T/sid"
  RB=$(awk -v S="$T/sid" 'BEGIN { while ((getline l < S) > 0) I[l] = 1 } !NF { next } { n++ }
      /^none[ \t]*$/ { z++; next } /^finding [A-Z][A-Za-z0-9]*-[A-Za-z0-9_-]+([ \t]*,[ \t]*[A-Z][A-Za-z0-9]*-[A-Za-z0-9_-]+)* \| ./ { t = substr($0, 9, index($0, " | ") - 9); k = split(t, d, /[ \t]*,[ \t]*/)
        for (i = 1; i <= k; i++) if (!(d[i] in I)) { print "line " NR " names " d[i] ", no row of the draft"; exit } next }
      { print "line " NR " is out of form: " substr($0, 1, 40); exit } END { if (!n) print "it is empty"; else if (z && n > 1) print "none with findings" }' "$RV")
  [ -z "$RB" ] || { rm -rf "$X"; ref "--review $RV: $RB"; }; cp "$RV" "$X/review"
  DT=$(date -u '+%Y-%m-%dT%H:%M:%S+0000'); export DT
  # FP-P2 F-46: refused, every other line the dry run wrote (a refusing hook's among them) is shown first, indented, under one line
  ( dryrun "$X" "$(cat "$X/base")" 'draft check: the owner has not answered yet' ) 2> "$T/dre" || { rm -rf "$X"; w=$(sed -n 's/^ViD land: refused — //p' "$T/dre" | head -n 1)
    if [ -n "$w" ]; then awk '!f && /^ViD land: refused — / { f = 1; next } { print }' "$T/dre" > "$T/dro"; else sed '$d' "$T/dre" > "$T/dro"; fi
    [ ! -s "$T/dro" ] || { echo "ViD land: the dry run's checks said:" >&2; sed 's/^/    /' "$T/dro" >&2; }
    ref "the draft could not land, so it is not made, and the tree is kept to correct: ${w:-$(tail -n 1 "$T/dre")}"; }
  mv "$X" "$DR/$n" || { rm -rf "$X"; ref "the draft could not be given its number, so it is not made, and the tree is kept: draft it again"; }; X=$DR/$n
  for f in $CH; do if git cat-file -e "HEAD:$f" 2>/dev/null; then git checkout -q HEAD -- "$f"; else rm -f "$f"; fi; done
  dback HEAD "$T/dall" || echo "ViD land: design/ could not be put back as HEAD holds it: put it back by hand (git checkout HEAD -- design/, the draft's new files removed)" >&2   # BL-B3 R8
  [ -s "$T/dall" ] && CH="$CH design/"
  [ -z "$RPL" ] || { echo "$n" > "$DR/$RPL/replaced"; ev "draft-replaced n=$RPL by=$n"; echo "replaced $RPL"; }
  ev "draft n=$n files=$(echo $CH | tr ' ' ,)"; echo "draft $n"; cat "$X/count"; hadsay
  # each designed screen or state the change moves under, one design-follows line each (read-only; the owner is offered a round);
  # the draft's own design given, so a screen it draws or changes itself is not told of
  FP=PRD.md; FI=INVENTORY.md; [ ! -f "$X/files/PRD.md" ] || FP=$X/files/PRD.md; [ ! -f "$X/files/INVENTORY.md" ] || FI=$X/files/INVENTORY.md
  [ ! -f "$HERE/design-follows.sh" ] || sh "$HERE/design-follows.sh" --base "$(cat "$X/base")" --prd "$FP" --inventory "$FI" --design "$X/design" --deleted "$X/deleted" || echo "ViD land: design-follows.sh failed; the draft is made" >&2; }
# count <draft dir>: the count (inventory.sh impact --tickets), the sets, and the Q line's words
count() { X=$1; P=PRD.md; I=INVENTORY.md; [ ! -f "$X/files/PRD.md" ] || P=$X/files/PRD.md; [ ! -f "$X/files/INVENTORY.md" ] || I=$X/files/INVENTORY.md; B=$(cat "$X/base")
  sh "$HERE/inventory.sh" impact --tickets --base "$B" --prd "$P" --inventory "$I" --design "$X/design" --deleted "$X/deleted" > "$T/cn" 2> "$T/ie" || ref "the count failed: $(tail -n 1 "$T/ie")"; put "$X/count" < "$T/cn" || ref "the count failed: $(tail -n 1 "$T/ie")"
  # GM-3 U1: impact exits 0 with nothing to print, so a non-zero exit is a failure, refused as the call above is
  sh "$HERE/inventory.sh" impact --tickets --detail --base "$B" --prd "$P" --inventory "$I" --design "$X/design" --deleted "$X/deleted" > "$T/se" 2> "$T/ie" || ref "the count failed: $(tail -n 1 "$T/ie")"; put "$X/sets" < "$T/se" || exit 1
  awk -F'\t' '$1 == "added" && $3 != "transition" { print $2 }' "$X/sets" > "$T/ad"; dblock "$X" > "$T/blk"; stepsof "$T/ad" "$T/blk" > "$T/sq" || exit 1; put "$X/steps" < "$T/sq" || exit 1
  r=$(awk -F'\t' '$1 == "reset" && $3 != "transition"' "$X/sets" | grep -c . || true); a=$(grep -c . "$T/ad" || true); m=$(awk -F'\t' '$1 == "reached"' "$X/sets" | grep -c . || true)
  st=$(cut -d' ' -f2 "$X/steps" | sort -u | paste -sd ',' - | sed 's/,/, /g'); ms=$(awk -F'\t' '$1 == "reached" { print $2 }' "$X/sets" | paste -sd ',' - | sed 's/,/, /g')
  # IR I5: a draft's map, its counts (form 2): changes, left: lines and open: lines, a blank line or a # line skipped
  mc=''; if [ -f "$X/map" ]; then mc=$(awk '/^[ \t]*(#|$)/ { next } /^left:/ { l++; next } /^open:/ { o++; next } { c++ } END { printf "map: %d changes, %d left, %d open", c, l, o }' "$X/map"); echo "$mc" >> "$X/count"; fi
  printf 'This changes %s, adds %s%s, and reaches %s more%s%s. Land it?\n' "$r row$([ "$r" = 1 ] || echo s)" "$a" "${st:+ in $st}" "$m" "${ms:+: $ms}" "${mc:+; $mc}" > "$T/wo" || exit 1; put "$X/words" < "$T/wo" || exit 1; echo "words $(cat "$X/words")" >> "$X/count"; }

# fkey <line>: a fix line's key, the cksum of its text less its stand-in label (writer.sh, close.sh: v0.26.10.25.4 R2)
fkey() { printf '%s' "$1" | sed 's/[[:space:]]*[|][[:space:]]*stand-in.*$//' | tr -d '\n' | cksum | cut -d' ' -f1; }
# records <root> <landing, 12> <draft dir>: R4's and R5's records under <root>; the asks it withdrew in $T/wd (`<step> <k> <issue>`)
records() { ( cd "$1" || exit 1; L=$2; X=$3; W=$(now); mkdir -p "$D" .vid/tw; touch "$D/counts" "$D/limits" "$D/halted" "$D/record" "$D/state" "$D/rulings" "$D/landed" "$HAND"
  awk -F'\t' '$1 == "reset" || $1 == "added" { print $2 }' "$X/sets" | awk '!s[$0]++' > "$T/x"
  # GitHub auto: stays=, the disputed criterion the owner loosened, or the one that gave way: it stays in its open ticket (lib.sh landf)
  sy=''; [ -n "$MAN" ] || [ ! -f "$X/for" ] || sy=$(sed -n 's/^question:\([0-9]*\):/\1-/p' "$X/for" | while IFS= read -r l; do sed -n 's/^criterion: //p; s/^other-id: //p' "$D/queue/dispute/$l" 2>/dev/null; done | grep -xF -f "$T/x" | sort -u | paste -sd , -)
  printf 'landed %s ids=%s%s at=%s\n' "$(basename "$X")" "$(paste -sd , "$T/x")" "${sy:+ stays=$sy}" "$W" >> "$LOG"   # the log's order: tickets published before it, and after
  while read -r i; do printf '%s %s %s\n' "$i" "$L" "$W" >> "$D/landed"; printf '%s\t%s\treset\tlanded at %s\tSP\n' "$W" "$i" "$L" >> "$D/rulings"; done < "$T/x"
  for f in counts limits; do awk -v X="$T/x" 'BEGIN { while ((getline l < X) > 0) R[l] = 1 } { split($0, a, " ") } !(a[1] in R)' "$D/$f" > "$T/f" || exit 1; put "$D/$f" < "$T/f" || exit 1; done
  awk -F'\t' -v X="$T/x" 'BEGIN { while ((getline l < X) > 0) R[l] = 1 } !($2 in R)' "$D/halted" > "$T/f" || exit 1; put "$D/halted" < "$T/f" || exit 1
  awk -F'\t' -v X="$T/x" 'BEGIN { while ((getline l < X) > 0) R[l] = 1 } !($1 in R)' "$D/state" > "$T/f" || exit 1; put "$D/state" < "$T/f" || exit 1
  grep -vxF -f "$T/x" "$D/record" > "$T/f" || true; put "$D/record" < "$T/f" || exit 1
  # the handed record: its row lines dropped; out of every fix line not yet published, which is then known by its new text
  grep '^published ' "$LOG" 2>/dev/null | tr ' ' '\n' | sed -n 's/^fix=//p' | sort -u > "$T/pf"
  : > "$T/h"; : > "$T/mv"; while IFS= read -r l; do case $l in
      "row "*) r=${l#row }; r=${r%% *}; ! grep -qxF "$r" "$T/x" || continue ;;
      "fix "*'|'*) k=$(fkey "$l"); grep -qxF "$k" "$T/pf" && { printf '%s\n' "$l" >> "$T/h"; continue; }
        nl=$(printf '%s\n' "$l" | awk -v X="$T/x" 'BEGIN { while ((getline l < X) > 0) R[l] = 1 }
          { split($0, p, /[ \t]*[|][ \t]*/); n = split(p[1], w, /[ \t]+/); o = ""; c = 0; for (i = 2; i <= n; i++) if (w[i] in R) c++; else o = o " " w[i]
            if (!c) { print; exit } if (o == "") { print "-"; exit } m = split(p[2], q, /; /); r = ""; for (i = 1; i <= m; i++) { x = q[i]; sub(/:.*/, "", x); if (!(x in R)) r = r (r == "" ? "" : "; ") q[i] }
            l = "fix" o " | " r; for (i = 3; i in p; i++) l = l " | " p[i]; print l }')
        if [ "$nl" = - ]; then printf '%s\t-\t\n' "$k" >> "$T/mv"; continue; fi
        [ "$nl" = "$l" ] || printf '%s\t%s\t%s\n' "$k" "$(fkey "$nl")" "$(printf '%s' "${nl%% |*}" | sed 's/^fix //')" >> "$T/mv"; l=$nl ;;
    esac; printf '%s\n' "$l" >> "$T/h"; done < "$HAND" || exit 1; put "$HAND" < "$T/h" || exit 1
  touch "$T/mv"; for f in $(ls "$D"/close/*/*/fixes "$D"/stage/*/*/fixes "$D"/stage/*/*/cs/fixes 2>/dev/null); do awk -F'\t' -v MV="$T/mv" 'BEGIN { while ((getline l < MV) > 0) { split(l, a, "\t"); N[a[1]] = a[2]; R[a[1]] = a[3] } }
      ($1 in N) { if (N[$1] != "-") print N[$1] "\t" R[$1]; else print $1 "\t"; next } { print }' "$f" > "$T/f" || exit 1; put "$f" < "$T/f" || exit 1; done
  # the reached rows a published ticket holds, one line each item
  awk '($1 == "published" || $1 == "amended") { for (i = 3; i <= NF; i++) if ($i ~ /^rows=/) { n = split(substr($i, 6), a, ","); for (j = 1; j <= n; j++) print a[j] } }' "$LOG" 2>/dev/null | sort -u > "$T/tk"
  awk -F'\t' '$1 == "reached" { n = split($3, a, " "); for (i = 1; i <= n; i++) print $2, a[i] }' "$X/sets" | while read -r r it; do grep -qxF "$r" "$T/tk" || continue
    grep -q "^reached $r $it $L " "$HAND" || printf 'reached %s %s %s | stand-in: SP\n' "$r" "$it" "$L" >> "$HAND"; done
  # R5: a step that gains a row is open again: its closed line dropped, its newest ask withdrawn, whatever its state
  awk -F'\t' '($1 == "reset" || $1 == "added") && $3 != "transition" { print $2 }' "$X/sets" > "$T/xb"; dblock "$X" > "$T/blk"; stepsof "$T/xb" "$T/blk" | cut -d' ' -f2 | sort -u > "$T/rs"
  # 0.26.10.29.2 (R9): but a closed step of a stage with a candidate keeps its closed line and its ask: that stage's re-close C3,
  # or a later stage's C3, covers its rows, and rule B and the graded gate hold its dependents until every row it holds is settled
  # again (plan.sh's tclosed). Its stage is close.sh's (step-stages, its sst), read as the spec stands once the draft lands: the
  # spec files with the draft's over them, less a file the draft deletes (R2's <n>/deleted), and the draft's block, in a view of their
  # own; a step of a stage with no candidate reopens
  if grep -q '^candidate ' "$HAND" && [ -s "$T/rs" ]; then V=$T/view; rm -rf "$V"; mkdir -p "$V/.vid"; for f in $HASHF; do if [ -f "$X/files/$f" ]; then cp "$X/files/$f" "$T/view/$f"; elif [ -f "$f" ] && ! gone "$X" "$f"; then cp "$f" "$T/view/$f"; fi; done
    { printf '## The plan\n\n```vid-plan\n'; cat "$T/blk"; printf '```\n'; } > "$V/.vid/RUN-STATE.md"; ( cd "$V" && sh "$HERE/close.sh" step-stages ) > "$T/sst" 2>/dev/null || : > "$T/sst"
    while read -r s; do grep -q "^closed $s " "$HAND" || continue; x=$(awk -F'\t' -v s="$s" '$1 == s { print $2; exit }' "$T/sst")
      [ -n "$x" ] && grep -q "^candidate $x " "$HAND" && echo "$s"; done < "$T/rs" > "$T/kc"; grep -vxF -f "$T/kc" "$T/rs" > "$T/rs2" || :; cp "$T/rs2" "$T/rs"; fi
  : > "$T/wd"; while read -r s; do grep -v "^closed $s " "$HAND" > "$T/h" || true; cmp -s "$T/h" "$HAND" || { put "$HAND" < "$T/h" || exit 1; echo "reopened $s"; }
    k=''; for j in $(ls "$D/close/$s" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f "$D/close/$s/$j/ask" ] && k=$j; done
    [ -n "$k" ] && [ ! -f "$D/close/$s/$k/withdrawn" ] || continue; printf '%s %s\n' "$L" "$W" > "$D/close/$s/$k/withdrawn"
    printf '%s %s %s\n' "$s" "$k" "$(sed -n 's/^issue	//p' "$D/close/$s/$k/ask" | head -n 1)" >> "$T/wd"; echo "withdrawn $s $k"; done < "$T/rs"
  # v0.26.10.26.7 (R9, W-11): a reached row a published ticket holds withdraws every newest live close whose rows (its
  # own, its dependencies', its regression rows, as its ask recorded them) hold it, a closed step's apart; the rows that did, in
  # <k>/reached, gathered over the landings while it stays withdrawn, for close.sh's wait and commit
  grep "^reached [^ ]* [^ ]* $L | stand-in: SP\$" "$HAND" | cut -d' ' -f2 | sort -u > "$T/rr"
  if [ -s "$T/rr" ]; then for s in $(ls "$D/close" 2>/dev/null); do grep -q "^closed $s " "$HAND" && continue
      k=''; for j in $(ls "$D/close/$s" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f "$D/close/$s/$j/ask" ] && k=$j; done; K=$D/close/$s/$k
      [ -n "$k" ] && [ -f "$K/rows" ] || continue
      awk -v RR="$T/rr" 'BEGIN { while ((getline l < RR) > 0) W[l] = 1 } { r = $1; b = r; sub(/-T[0-9]+$/, "", b); if (r in W) print r; else if (b in W) print b }' "$K/rows" | sort -u > "$T/rk"; [ -s "$T/rk" ] || continue
      if [ ! -f "$K/withdrawn" ]; then printf '%s %s\n' "$L" "$W" > "$K/withdrawn"; printf '%s %s %s\n' "$s" "$k" "$(sed -n 's/^issue	//p' "$K/ask" | head -n 1)" >> "$T/wd"; echo "withdrawn $s $k"; fi
      cat "$K/reached" "$T/rk" 2>/dev/null | sort -u > "$T/rk2" || exit 1; put "$K/reached" < "$T/rk2" || exit 1; done; fi
  # 0.26.10.29.2 (R2): a re-cut withdraws every candidate of each stage it changes (dryrun refused a closed or deployed one), the newest
  # and any older one, with the asks made at it still out: its C3, its S1, its D1 okay; close.sh then names a new candidate once one is
  # due. The asks, in $T/ws (`<N> <c> <c3|s1|d1> <issue>`), have their issues closed last
  # 0.26.11.1.2 (R10): and the candidates of a stage the re-cut makes final, neither closed nor deployed, so its next asks the end grade
  : > "$T/ws"; if recut "$X"; then cutd "$X" "$(cat "$X/base")" > "$T/cut" || exit 1
    fa=$(cutn "$T/ca/STAGES.md" | tail -n 1); fb=$(cutn "$T/cb/STAGES.md" | tail -n 1); cp "$T/cut" "$T/wcut" || exit 1   # $T/cut stays the cut's own, which hollow reads
    [ "$fa" = "$fb" ] || sclosed_ "$fb" || deployed "$fb" || { echo "$fb" >> "$T/wcut"; sort -nu "$T/wcut" -o "$T/wcut"; }
    for N in $(cat "$T/wcut"); do for c in $(ls "$SD/$N" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do F=$SD/$N/$c; [ -f "$F/ask" ] && [ -f "$F/named" ] && [ ! -f "$F/withdrawn" ] || continue
      printf '%s %s\n' "$L" "$W" > "$F/withdrawn"; ev "stage-candidate-withdrawn stage=$N candidate=$c by=$L"; echo "withdrawn stage-$N $c"
      [ -f "$F/passed" ] || [ -f "$F/done" ] || printf '%s %s c3 %s\n' "$N" "$c" "$(sed -n 's/^issue	//p' "$F/ask" | head -n 1)" >> "$T/ws"
      if [ -f "$F/s1ask" ] && [ ! -f "$F/s1done" ] && [ ! -f "$F/s1withdrawn" ]; then : > "$F/s1withdrawn"; printf '%s %s s1 %s\n' "$N" "$c" "$(sed -n 's/^issue	//p' "$F/s1ask" | head -n 1)" >> "$T/ws"; fi
      if [ -f "$F/d1/ask" ] && [ ! -f "$F/d1/passed" ] && [ ! -f "$F/d1/closed" ]; then printf 'withdrawn by the landing %s %s\n' "$L" "$W" > "$F/d1/closed"; printf '%s %s d1 %s\n' "$N" "$c" "$(sed -n 's/^issue	//p' "$F/d1/ask" | head -n 1)" >> "$T/ws"; fi; done; done; fi
  ev "landed draft=$(basename "$X") at=$L ids=$(grep -c . "$T/x") reopened=$(paste -sd , "$T/rs" | grep . || echo -)" ) || return 1; }

# commits <draft dir>: the commits as develop makes them, the draft's files alone, at the fixed date DT; prints each sha
# answers <draft dir>: the owner's answers the draft's PRD adds, `A-1, A-2`
answers() { [ ! -f "$1/files/PRD.md" ] || git show "$(cat "$1/base"):PRD.md" 2>/dev/null | diff - "$1/files/PRD.md" | sed -n 's/^> //p' | grep -oE '(^|[^A-Za-z0-9-])A-[0-9]+' | grep -oE 'A-[0-9]+' | sort -u | paste -sd ',' - | sed 's/,/, /g'; }
commits() { X=$1; why=$(cat "$X/why"); n=$(basename "$X")
  # the owner's answers the draft's PRD adds, cited in each message, as a placement's law commit must (commit-msg, stages.sh msg)
  # 0.26.10.29.3 (R2): and the owner's yes as the Owner: trailer commit-msg asks of a commit adding a human answer
  AN=$(answers "$X")
  # 0.26.10.29.5 (DP-1 R7): the Decisions: line states what the landing admits, the draft's why on one line and its count's first line,
  # passed to printf as arguments, never as its format, so a per cent sign, a quote or a backslash in the why is written as it stands
  DW=$(printf '%s' "$why" | tr '\r\n' '  '); CL=$(sed -n 1p "$X/count" 2>/dev/null); [ -n "$CL" ] || CL='no count'
  # IR I5: the architecture first (a law commit of its own when it changes ARCHITECTURE.md's or BASELINE.md's law regions, both law files)
  # BL-B3 R8: DESIGN-AMENDMENT-BRIEF.md with the PRD (a non-law file, refused in a law commit); DESIGN-BRIEF.md and the draft's design/
  # files in the law commit, written into place right before it (the hook refuses every commit while design/ holds an unstaged change),
  # that commit made with VID_ROLE=fix when it holds a file under design/
  dlist "$X" > "$T/dz" || return 1; ddel "$X" > "$T/dd"
  CHL=$(cat "$X/change" 2>/dev/null) || :   # SPEC-ON-GITHUB part 2, R14: a change handed in by others: its lines, in each message before Owner:
  for g in 'ARCHITECTURE.md BASELINE.md|the architecture' 'PRD.md GRADING-CHECKLIST.md NOTES.md DESIGN-AMENDMENT-BRIEF.md|the PRD' 'INVENTORY.md STAGES.md DESIGN-BRIEF.md|the law' 'PLAN.md|the plan file' 'DECISIONS.md|the decisions'; do fs=''; VR=${VID_ROLE:-}   # FP-P2 §11.2: DECISIONS.md last
    if [ "${g#*|}" = 'the law' ] && { [ -s "$T/dz" ] || [ -s "$T/dd" ]; }; then while IFS= read -r p; do mkdir -p "$(dirname "$p")" && put "$p" < "$X/$p" && git add -- "$p" || return 1; done < "$T/dz"
      while IFS= read -r p; do git rm -q -- "$p" || return 1; done < "$T/dd"; fs=' design'; VR=fix; fi   # a full round's deletions
    for f in ${g%%|*}; do if gone "$X" "$f"; then git rm -q -- "$f" || return 1; fs="$fs $f"; continue; fi   # 0.26.10.29.2 (R2): a deletion the draft carries
      [ -f "$X/files/$f" ] || continue; put "$f" < "$X/files/$f" || return 1; git add -- "$f" || return 1; fs="$fs $f"; done; [ -n "$fs" ] || continue
    # an Owner: line there only when the draft adds an owner's answer, which commit-msg asks it for: its words say whose they are
    if [ -n "$LBY" ]; then printf 'Land draft %s, %s: %s\n\n%s: "%s"%s\n\nDecisions: admits %s (%s) — %s%s\n' "$n" "${g#*|}" "$why" "$LYES" "$LBY" "${AN:+
Answers: $AN}" "$DW" "$CL" "$LYES" "${CHL:+
$CHL}" > "$T/msg"; [ -z "$AN" ] || printf 'Owner: "%s"\n' "$WORDS" >> "$T/msg"
    else printf 'Land draft %s, %s: %s\n\nThe owner'"'"'s yes, during the run: "%s"%s\n\nDecisions: admits %s (%s) — the owner'"'"'s yes%s\nOwner: "%s"\n' "$n" "${g#*|}" "$why" "$WORDS" "${AN:+
Answers: $AN}" "$DW" "$CL" "${CHL:+
$CHL}" "$WORDS" > "$T/msg"; fi
    GIT_AUTHOR_DATE=$DT GIT_COMMITTER_DATE=$DT VID_ROLE=$VR git commit -q -F "$T/msg" -- $fs > "$T/ce" 2>&1 || { cat "$T/ce" >&2; return 1; }; git rev-parse HEAD; done; }   # the draft's paths alone, whatever else is staged
# plan_change <draft dir> <landing>: the draft's block in RUN-STATE, then plan.sh change rows
# 0.26.10.29.2 (R2): a re-cut's change is a scope-change, the rows of a moved stage taken out of their open tickets by the plan
# PCX: the body of RUN-STATE's plan block, the first vid-plan fence under "## The plan", replaced by the file P's lines, every other line as it was
# (9.3 R2: the landing's one change to the run record, and its roll-back's; a vid-plan fence in the prose is no plan)
PCX='/^## / { t = ($0 ~ /^## The plan/) } t && !d && /^```vid-plan[ \t]*$/ { print; while ((getline l < P) > 0) print l; s = 1; d = 1; next } s && /^```[ \t]*$/ { s = 0 } !s { print }'
# dargs <draft dir> <landing>: the draft's plan change, as the landing step takes it: PB its block file (empty: RUN-STATE's stands),
# PW its why, PT its trigger, PE its evidence, PX its expected effect
dargs() { X=$1; PB=''; [ ! -s "$X/plan" ] || PB=$X/plan
  ids=$(awk -F'\t' '($1 == "reset" || $1 == "added") && $3 != "transition" { print $2 }' "$X/sets" | paste -sd ' ' -); st=$(dblock "$X" > "$T/blk"; awk -F'\t' '($1 == "reset" || $1 == "added") && $3 != "transition" { print $2 }' "$X/sets" > "$T/xb"; stepsof "$T/xb" "$T/blk" | cut -d' ' -f2 | sort -u | paste -sd ' ' -)
  PW="the owner's yes to draft $(basename "$X"): $(cat "$X/why")"; PT=$(recut "$X" && echo scope-change || echo owner-answer); PE=commit:$2
  [ -z "$LBY" ] || PW="$LYES, to draft $(basename "$X"): $(cat "$X/why")"; [ "$LYES" != "ViD's yes, by the spec" ] || PT=test-evidence
  PX="${ids:+a new ticket of ${st:-its step} for $ids}${ids:-no row changes: the spec export carries it}"; }
plan_change() { dargs "$1" "$2"; pchange "$PB" "$PW" "$PT" "$PE" "$PX"; }
# pchange <block file or empty> <why> <trigger> <evidence or empty> <expect>: the landing step's plan change (GM-4 F9): the block's
# lines as RUN-STATE's plan block (PCX), then plan.sh change rows, its output in $T/pc (made first, so a refusal always reads one;
# a block that cannot be written leaves its one line there)
pchange() { : > "$T/pc"; if [ -n "$1" ]; then rs_edit awk -v P="$1" "$PCX" || { echo "RUN-STATE's plan could not be written" > "$T/pc"; return 1; }; fi
  if [ -n "$4" ]; then set -- "$2" --trigger "$3" --evidence "$4" --expect "$5"; else set -- "$2" --trigger "$3" --expect "$5"; fi
  sh "$HERE/plan.sh" change rows "$@" > "$T/pc" 2>&1; }
# ltsay <file> (the testing strategy, part K): what a plan change said of the parts a later step shows
ltsay() { grep '^ViD plan: shown later — ' "$1" || :; }
# pcwhy: the plan change's refusal, from $T/pc
pcwhy() { awk '/refused/ { f = 1 } f { sub(/^[ \t]+/, ""); printf "%s%s", (n++ ? "; " : ""), $0 }' "$T/pc" | grep . || tail -n 1 "$T/pc"; }
# rratify <words> reratify <base> <to> <held> | <words> review <file> [<flags before>]: the landing step's ratification (GM-4 F9). reratify: a
# counted change landed, with no sitting (planner.sh reratify, its output in $T/rr). review: a re-plan's sitting, planner.sh review
# --in the file, each finding it adds answered keep in the words, planner.sh page, planner.sh ratify; prints `answer <k> keep` for
# each and `ratified`. 1 on a refusal, LSWHY naming it (review's planner output on stderr, indented)
rratify() { LSWHY=''; LS_w=$1; shift
  if [ "$1" = reratify ]; then set -- --base "$2" --to "$3" --held "$4"; [ ! -s "$T/pk0" ] || set -- "$@" --had "$T/pk0"   # SC-10b: the flags the plan had before the draft
    sh "$HERE/planner.sh" reratify --words "$LS_w" "$@" > "$T/rr" 2>&1 || { LSWHY="reratify refused ($(tail -n 1 "$T/rr"))"; return 1; }; return 0; fi
  n0=$(grep -sc '^finding ' .vid/plan/review || :); n0=${n0:-0}
  sh "$HERE/planner.sh" review --in "$2" > "$T/rv" 2>&1 || { sed 's/^/    /' "$T/rv" >&2; LSWHY='the review was refused'; return 1; }
  n1=$(grep -sc '^finding ' .vid/plan/review || :); k=$n0; while [ "$k" -lt "${n1:-0}" ]; do k=$((k + 1))
    sh "$HERE/planner.sh" answer "$k" keep --words "$LS_w" > "$T/an" 2>&1 || { sed 's/^/    /' "$T/an" >&2; LSWHY="finding $k could not be answered"; return 1; }; echo "answer $k keep"; done
  sh "$HERE/planner.sh" page > "$T/pg" 2>&1 || { sed 's/^/    /' "$T/pg" >&2; LSWHY="the planner's page could not be written"; return 1; }
  if [ -n "${3:-}" ]; then set -- --had "$3"; else set --; fi   # P9-4: the flags the plan had before the re-plan
  sh "$HERE/planner.sh" ratify --words "$LS_w" "$@" > "$T/ra" 2>&1 || { sed 's/^/    /' "$T/ra" >&2; LSWHY='the ratification was refused (the lines above)'; return 1; }
  echo 'ratified'; }
# landstep [--stages <commit>] [--block <file>] [--if-new] --why "<line>" --trigger <t> [--evidence <e>] --expect "<line>"
#   (--reratify <base> <to> <held> | --review <file> [--had <file>, the flags the plan had before it, which refuse nothing]) --words "<the owner's words>": the one landing step (GM-4 F9), its plan change,
#   stage move and ratification, which both modes call: GitHub auto's landing (cmd_land) at once, GitHub manual's apply (replan.sh
#   apply's steps 4 and 5, through `land.sh step`) once the owner's words apply it, since in GitHub manual nothing reaches the team
#   before the apply (GM M3). In order: with --stages, a re-cut's stage move (stmove; OST the stage: it held); the plan change
#   (pchange), with --if-new only when the block differs from the newest recorded plan (plan.sh canon), printing `plan <hash>`; the
#   ratification (rratify), which --plan-only leaves out (SP-F72: the re-plan analysis's try on a scratch copy). 1 on a refusal, LSWHY naming the part; 2 on a usage error
landstep() { LSWHY=''; LS_st=''; LS_bk=''; LS_nw=''; LS_why=''; LS_tg=''; LS_ev=''; LS_ex=''; LS_wd=''; LS_ra=''; LS_rb=''; LS_rt=''; LS_rh=''; LS_rv=''; LS_po=''; LS_hd=''
  while [ $# -gt 0 ]; do case $1 in
    --stages) [ $# -ge 2 ] || return 2; LS_st=$2; shift 2 ;; --block) [ $# -ge 2 ] || return 2; LS_bk=$2; shift 2 ;; --if-new) LS_nw=1; shift ;; --plan-only) LS_po=1; shift ;;
    --why) [ $# -ge 2 ] || return 2; LS_why=$2; shift 2 ;; --trigger) [ $# -ge 2 ] || return 2; LS_tg=$2; shift 2 ;; --evidence) [ $# -ge 2 ] || return 2; LS_ev=$2; shift 2 ;;
    --expect) [ $# -ge 2 ] || return 2; LS_ex=$2; shift 2 ;; --words) [ $# -ge 2 ] || return 2; LS_wd=$2; shift 2 ;;
    --reratify) [ $# -ge 4 ] && [ -z "$LS_ra" ] || return 2; LS_ra=reratify; LS_rb=$2; LS_rt=$3; LS_rh=$4; shift 4 ;;
    --review) [ $# -ge 2 ] && [ -z "$LS_ra" ] || return 2; LS_ra=review; LS_rv=$2; shift 2 ;;
    --had) [ $# -ge 2 ] && [ -f "$2" ] || return 2; LS_hd=$2; shift 2 ;; *) return 2 ;; esac; done
  [ -n "$LS_why" ] && [ -n "$LS_tg" ] && [ -n "$LS_ex" ] && [ -n "$LS_wd" ] && [ -n "$LS_ra" ] || return 2
  [ -z "$LS_bk" ] || [ -f "$LS_bk" ] || { LSWHY="no plan block at $LS_bk"; return 1; }
  if [ -n "$LS_st" ]; then OST=$(sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md | head -n 1); stmove "$LS_st" || { LSWHY="RUN-STATE's stage: could not be moved"; return 1; }; fi
  LS_r=$(grep '^plan-change ' .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p')
  if [ -z "$LS_nw" ] || [ -z "$LS_bk" ] || [ -z "$LS_r" ] || [ ! -f ".vid/plans/$LS_r.plan" ] || [ "$(sh "$HERE/plan.sh" canon < "$LS_bk")" != "$(sh "$HERE/plan.sh" canon < ".vid/plans/$LS_r.plan")" ]; then
    pchange "$LS_bk" "$LS_why" "$LS_tg" "$LS_ev" "$LS_ex" || { sed 's/^/    /' "$T/pc" >&2; LSWHY="the plan change was refused ($(pcwhy))"; return 1; }
    echo "plan $(grep '^plan-change ' .vid/metrics-events | tail -n 1 | sed -n 's/.* hash=\([0-9a-f]*\) .*/\1/p')"; ltsay "$T/pc"
  elif [ -s .vid/plan/later ]; then sh "$HERE/plan.sh" later follow > "$T/pc" 2>&1 || { sed 's/^/    /' "$T/pc" >&2; LSWHY="what a later step shows could not be read again ($(tail -n 1 "$T/pc"))"; return 1; }; ltsay "$T/pc"; fi   # the testing strategy, part K
  [ -z "$LS_po" ] || return 0
  if [ "$LS_ra" = reratify ]; then rratify "$LS_wd" reratify "$LS_rb" "$LS_rt" "$LS_rh"; else rratify "$LS_wd" review "$LS_rv" "$LS_hd"; fi; }

# hadsay (SC-10b): said after a draft made and a landing done, when the plan was flagged before the draft
hadsay() { [ ! -s "$T/pk0" ] || echo "flagged before: planner.sh check flagged the plan $(grep -c . "$T/pk0") time(s) before this draft, which refuses nothing here: $(head -n 3 "$T/pk0" | awk '{ printf "%s%s", (NR > 1 ? " · " : ""), $0 }')"; }
# dryrun <draft dir> <base> <words>: the landing's checks on a scratch copy, nothing landed; sets LD, XA and HD
dryrun() { X=$1; B=$2; WORDS=$3
  # 0.26.10.29.2 (R2): a re-cut never changes a stage closed or deployed, at draft time and again at the landing
  if recut "$X"; then [ -n "$(answers "$X")" ] || ref "the re-cut adds no owner answer to PRD.md's vid-prd-answers block, which its law commit cites: nothing landed"
    cutd "$X" "$B" > "$T/cut" || ref "the re-cut's stages could not be read: nothing landed"
    for N in $(cat "$T/cut"); do ! sclosed_ "$N" || ref "the re-cut changes stage $N, which is closed: a closed stage stands as it is (a new rule row sits in stage 1 unless the cut places it: give it a line \`row: <id> -> STAGE-<k>\` for an open stage, or cut with \`rules: by-origin\` where its requirements are in an open stage); nothing landed"
      ! deployed "$N" || ref "the re-cut changes stage $N, which is deployed (a candidate's D1 passed, or it runs in production): a deployed stage stands as it is (a new rule row sits in stage 1 unless the cut places it: give it a line \`row: <id> -> STAGE-<k>\` for an open stage, or cut with \`rules: by-origin\` where its requirements are in an open stage); nothing landed"; done; fi
  # the dry run: a scratch copy, the records and commits made there with the hooks on, the plan change, planner.sh check
  SC=$T/sc; git clone -q -c core.longpaths=true --no-hardlinks . "$SC" 2> "$T/ge" || ref "no scratch copy: $(tail -n 1 "$T/ge")"
  BR=$(git symbolic-ref -q --short HEAD || true); if [ -n "$BR" ]; then git -C "$SC" checkout -q -B "$BR" "$B"; else git -C "$SC" checkout -q --detach "$B"; fi
  for k in core.hooksPath core.filemode user.name user.email vid.login; do v=$(git config --get "$k" || true); [ -z "$v" ] || git -C "$SC" config "$k" "$v"; done   # core.filemode: 0.26.11.1.4 (R5), below; vid.login: SPEC-ON-GITHUB R7, so the copy's commits are the landing's own, name for name
  [ ! -d checks ] || cp -R checks "$SC/"   # the hooks and courts as the working tree holds them, committed or not
  # 0.26.11.1.4 (R5): each of the copy's hooks executable as the live tree's is, since cp keeps a file's mode where it exists: on a synced
  # folder the live tree runs them whatever their recorded mode, and a hook checked out 100644 would be skipped in the dry run alone. With
  # the live core.filemode copied above, the copy reads that mode as no change, as the live tree does
  for h in checks/hooks/*; do [ -f "$h" ] && [ -f "$SC/$h" ] || continue; if [ -x "$h" ]; then chmod +x "$SC/$h"; else chmod -x "$SC/$h"; fi; done
  vid_scratch "$SC" || ref "no scratch copy of .vid/: nothing landed"   # FP-P2 F-052: lib.sh's one list (no live lock, no share bundle into the dry run)
  XA=$(cd "$X" && pwd)
  # SC-10b: the flags the recorded plan has before the draft, by the same courts on the same copy: only a flag the draft adds refuses
  # it (below, and planner.sh reratify's --had); GitHub manual's dry run checks no plan
  : > "$T/pk0"; _pr=$(grep '^plan-change ' .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p')
  [ -n "$MAN" ] || [ ! -f ".vid/plans/$_pr.plan" ] || ( cd "$SC" && sh "$HERE/planner.sh" check --block ".vid/plans/$_pr.plan" ) > "$T/pk0" 2> /dev/null || [ "$?" = 1 ] || : > "$T/pk0"
  ! grep -q '^planner: clean' "$T/pk0" || : > "$T/pk0"
  records "$SC" "$(printf %.12s "$B")" "$XA" > /dev/null || ref "the dry run's records failed: nothing landed"
  ( cd "$SC" && commits "$XA" ) > "$T/shas" || ref "the dry run's commits were refused (above): nothing landed"
  LD=$(tail -n 1 "$T/shas"); [ -n "$LD" ] || ref 'the draft holds no file to commit'
  # each note of NOTES.md has its end, and the end is there, as the draft leaves the rows (inventory.sh notes)
  if [ -f "$SC/NOTES.md" ]; then ( cd "$SC" && sh "$HERE/inventory.sh" notes ) > "$T/nt" 2>&1 || { grep '^GAP ' "$T/nt" >&2 || :; ref "NOTES.md: $(grep -c '^GAP ' "$T/nt" || :) note(s) with no end, or one that is not there ($(grep '^GAP ' "$T/nt" | head -n 1 | sed 's/^GAP  *//')): give each its end in the same draft; nothing landed"; }; fi
  # the design the draft carries joins clean on the scratch copy, as it would land
  if [ -d "$X/design" ] || [ -n "$(ddel "$X")" ] || [ -f "$X/files/DESIGN-BRIEF.md" ]; then
    ( cd "$SC" && sh "$HERE/design-join.sh" ) > "$T/dj" 2>&1 || { grep . "$T/dj" >&2; ref "the design join refuses the draft's design ($(grep . "$T/dj" | tail -n 1)): nothing landed"; }; fi
  # 0.26.10.29.2 (R2): a re-cut's stage: moved first, as the landing moves it, so its own plan change is judged at the stage it lands in
  # GM-3 U2: in GitHub manual the stage: move, the plan change, the check and the re-ratification wait for the apply
  # GM-4 F9: the landing step's own parts (stmove, pchange through plan_change, rratify), with the dry run's checks between them
  if recut "$X" && [ -z "$MAN" ]; then ( cd "$SC" && stmove "$LD" ) > /dev/null || ref "the dry run could not move RUN-STATE's stage: nothing landed"; fi
  : > "$T/pc"; ( cd "$SC" && sed "s/ $(printf %.12s "$B") / $(printf %.12s "$LD") /" "$D/landed" > "$T/ld" && put "$D/landed" < "$T/ld" && { [ -n "$MAN" ] || plan_change "$XA" "$LD"; } ) || ref "the dry run's plan change was refused: $(pcwhy); nothing landed"
  # 0.26.10.29.2 (R2): a stage the re-cut changes and leaves with no row, by each row's effective stage, would never get a candidate,
  # and the stages after it would wait for good; a stage it never touched is not its concern
  if recut "$X"; then ( cd "$SC" && hollow "$T/cut" ${MAN:+"$LD"} ) > "$T/hol" || ref "the re-cut's rows could not be read: nothing landed"; e=$(head -n 1 "$T/hol"); [ -z "$e" ] || ref "the re-cut leaves stage $e with no row (each row by its stage, a PLAN.md moved: line counted): a stage holds at least one row, or the cut drops it; nothing landed"; fi
  HD=$(for f in $HASHF; do { [ -f "$X/files/$f" ] || gone "$X" "$f"; } && printf '%s,' "$f"; done)   # 0.26.10.29.2 (R2): a deleted file is held too
  [ -z "$MAN" ] || return 0
  _pr=0; ( cd "$SC" && sh "$HERE/planner.sh" check ) > "$T/pk" 2> "$T/pke" || _pr=$?
  case $_pr in 0) : > "$T/pk" ;; *) [ "$_pr" = 1 ] && [ -s "$T/pk" ] || ref "the dry run's planner.sh check could not read the plan: $(tail -n 1 "$T/pke"); nothing landed" ;; esac
  # P7-3: every flag the draft adds, ten at most then the count; a contract's or a package's missing row said with what the draft lacks
  flagsadded "$T/pk0" "$T/pk" > "$T/pkn"; [ ! -s "$T/pkn" ] || ref "the dry run's planner.sh check flags the plan: $(awk 'NR <= 10 { printf "%s%s", (NR > 1 ? " · " : ""), $0 } END { if (NR > 10) printf " and %d more", NR - 10 }' "$T/pkn"); nothing landed$(! grep -qE '^(provides|pin) ' "$T/pkn" || echo '; the draft carries that row and its step in the plan block (the vid-plan skill)')"
  # with the run's gate off (a pause, most often) the plan change above recorded nothing, so a draft that changes the plan stops here: the gate is named
  ( cd "$SC" && rratify "$WORDS" reratify "$B" "$LD" "${HD%,}" ) > /dev/null 2>&1 || { _go=$(sed -n 's/^ViD plan: note — \(.*\) — plan change is off .*/\1/p' "$T/pc" | head -n 1)
    if [ -n "$_go" ] && grep -q 'the plan block is not the newest recorded plan' "$T/rr"; then case $(sed -n 's/^run:[[:space:]]*//p' .vid/RUN-STATE.md | head -n 1) in 'stopped owner asked to pause'*) ref "the run is paused at the owner's word, and this draft changes the plan, which only a run that goes on records: draft it again after the owner's continue; nothing landed" ;; esac
      ref "this draft changes the plan, and the run's gate is off ($_go), so no plan change is recorded: draft it again once the run goes on; nothing landed"; fi
    ref "the dry run's reratify refuses: $(sed -n 's/^ViD planner: reratify refused — //p' "$T/rr" | head -n 1); nothing landed"; }
}

# FP-P2 OW-5: the landing's roll-back in two parts, one text for the landing's own back() and for recover. rb_records <mark> <stage or
# empty>: the records put back from the mark's backups (.vid/decide, handed, the log, metrics-events, RUN-STATE's plan block, its stage:
# when given, its beside: line where the landing took it out, .vid/plans, .vid/plan, and .vid/next/withdrawn where the mark holds it); BF names each that could not be. rb_git <base>:
# HEAD to the base, each spec file as the base holds it, each git step checked
rb_records() { BF=''; putd "$D" "$1/bk-decide" || BF="$BF $D"; for f in "$HAND" "$LOG" .vid/metrics-events; do put "$f" < "$1/bk-$(basename "$f")" || BF="$BF $f"; done
  rs_edit awk -v P="$1/bk-planblk" "$PCX" || BF="$BF .vid/RUN-STATE.md"; putd .vid/plans "$1/bk-plans" || BF="$BF .vid/plans"; putd .vid/plan "$1/bk-plan" || BF="$BF .vid/plan"
  [ -z "$2" ] || rs_edit sed "s/^stage:[[:space:]]*[0-9][0-9]*/stage: $2/" || BF="$BF .vid/RUN-STATE.md"
  _bn=$(sed -n '/^## /q;s/^beside:[[:space:]]*//p' "$1/bk-RUN-STATE.md" | head -n 1)   # the owner's yes a re-cut ended (bsend)
  [ -z "$_bn" ] || grep -q '^beside:' .vid/RUN-STATE.md || rs_edit awk -v n="$_bn" '{ print } /^run:/ && !d { print "beside: " n; d = 1 }' || BF="$BF .vid/RUN-STATE.md"
  if [ -f "$1/bk-withdrawn" ]; then { mkdir -p .vid/next && put .vid/next/withdrawn < "$1/bk-withdrawn"; } || BF="$BF .vid/next/withdrawn"; elif [ -f "$1/bk-withdrawn-none" ]; then rm -f .vid/next/withdrawn || BF="$BF .vid/next/withdrawn"; fi; }
# BL-B3 R8: rb_git <base> <draft dir>: and each design file of the draft put back as the base holds it (a new one removed); design/ clean
rb_git() { git reset -q --soft "$1" || return 1; for f in $SPEC; do git reset -q "$1" -- "$f" 2>/dev/null
    if git cat-file -e "$1:$f" 2>/dev/null; then git checkout -q "$1" -- "$f" || return 1; else rm -f "$f" || return 1; fi; done
  { dlist "${2:-/nonexistent}" && ddel "${2:-/nonexistent}"; } > "$T/rz" || return 1; dback "$1" "$T/rz" || return 1
  [ "$(git rev-parse HEAD)" = "$(git rev-parse "$1^{commit}")" ] && [ -z "$(git status --porcelain -- $SPEC 2>/dev/null)" ] && dclean; }

cmd_land() { n=${1:-}; shift; WORDS=''; [ "${1:-}" = --words ] && WORDS=${2:-}; [ "${3:-}" != --by ] || { LBY=$WORDS
    case ${4:-} in RM) LYES="ViD's yes, by the spec"; LW='ViD, by the spec' ;; delegate) LYES="ViD's yes, in the owner's place"; LW="ViD, in the owner's place" ;; stand-in) LYES="a stand-in's yes"; LW='a stand-in' ;; *) die "--by ${4:-}: RM, delegate or stand-in (queue.sh answer passes it); none, the owner's yes" ;; esac; WORDS=${LBY:+$LW: $LBY}
    [ "$4" != RM ] || [ -f "$DR/$n/byspec" ] || ref "--by RM: draft $n was not read as ViD's to land by the spec: sh checks/queue.sh answer draft:$n --by RM yes \"<the ids>\" reads it, and lands it or asks it"; }; [ -n "$WORDS" ] || die 'usage — sh checks/land.sh <n> --words "<the owner'"'"'s yes>" | --words "<the words>" --by RM|delegate|stand-in'
  X=$DR/$n; [ -f "$X/base" ] || die "no draft $n"; [ ! -f "$X/landed" ] || ref "draft $n landed already, at $(cat "$X/landed")"
  [ ! -f "$X/replaced" ] || ref "draft $n was replaced by draft $(cat "$X/replaced"): ask that one"
  # automated mode: a yes in the owner's place; a handed-in change's was judged as change.sh took it
  [ "${3:-}:${4:-}" != --by:delegate ] || [ -f "$X/change" ] || { w=$(autono); [ -z "$w" ] || ref "$w"; w=$(autodr "$X"); [ -z "$w" ] || ref "draft $n is the owner's to answer: $w"; }
  # GM-3 U2: in GitHub manual a saved draft that places rows or changes PLAN.md (one made in GitHub auto
  # before the switch) is refused at the landing too, as at the draft, before anything is checked or landed
  if [ -n "$MAN" ] && { [ -s "$X/plan" ] || [ -f "$X/files/PLAN.md" ] || gone "$X" PLAN.md; }; then
    ref "GitHub manual: draft $n places rows or changes PLAN.md, and its landing would change the plan or end the ratification: the plan and PLAN.md's lines are the analysis's (/vid next planning-analysis); draft the change again without them"; fi
  # 1. the refusals first (GM-4 F2: in both modes inside the stage the caller holds open)
  G=$(sh "$HERE/plan.sh" gate 2>/dev/null); run=$(sed -n 's/^run:[[:space:]]*//p' .vid/RUN-STATE.md | head -n 1)
  case "$G" in on*) ;; *) ref "the run's gate is off (${G#off }): draft $n waits for continue, and nothing lands" 3 ;; esac
  case "$run" in active*|waiting*|'stopped owner asked to hold after stage '*) ;; *) ref "run: $run — draft $n waits for continue, and nothing lands" 3 ;; esac   # v0.26.10.26.5 (R3): a hold is no stop for its stage's corrections
  # SC-11: a draft is stale only when a spec file its checks were judged on (JUDGED), or a file it holds or deletes, differs between its
  # base and HEAD, the newest commit that changed one named. Else B, which the dry run, the mark and the roll-back use, is HEAD itself,
  # so a commit made since (a refresh of checks/) is under the landing and never rolled back
  B=$(cat "$X/base"); HN=$(git rev-parse HEAD); if [ "$HN" != "$B" ]; then DB=$(printf %.12s "$B"); WS=', and SP redrafts it'
    git cat-file -e "$B^{commit}" 2> /dev/null || ref "HEAD moved since draft $n was drafted on $DB, a commit this repository no longer holds: it is stale$WS" 4
    { git diff --name-only --no-renames "$B" "$HN" -- $JUDGED; for f in $SPEC; do { [ -f "$X/files/$f" ] || gone "$X" "$f"; } && git diff --name-only --no-renames "$B" "$HN" -- "$f"; done; } | sort -u > "$T/mv"
    if [ -s "$T/mv" ]; then MC=$(tr '\n' '\0' < "$T/mv" | xargs -0 git log -1 --format='%H %s' "$B..$HN" -- 2> /dev/null | head -n 1); MF="$(head -n 3 "$T/mv" | paste -sd , - | sed 's/,/, /g')$([ "$(grep -c . "$T/mv")" -le 3 ] || echo ', …')"
      ref "HEAD moved since draft $n was drafted on $DB: $MF changed in $(printf %.12s "${MC:-$HN}")${MC:+ (${MC#* })}: it is stale$WS" 4; fi; B=$HN; fi
  for f in $SPEC; do [ -z "$(git status --porcelain -- "$f" 2>/dev/null)" ] || ref "$f has an uncommitted change: draft it, or put it back"; done
  dclean || ref "design/ has an uncommitted change ($(dfiles | cut -f2- | head -n 1)): draft it, or put it back"   # BL-B3 R8
  DT=$(date -u '+%Y-%m-%dT%H:%M:%S+0000'); export DT
  dryrun "$X" "$B" "$WORDS"
  # 3. the records, then the commits, the plan change and the ratification
  # FP-P2 OW-5: the mark, .vid/landing/, made before anything is changed: h (this landing's pid and start), base, draft, the backups
  # back() uses, RUN-STATE's stage: as it was, in GitHub manual .vid/next/withdrawn or its absence, then ready, last. A kill from here on
  # is rolled back by the next named entry (land.sh recover); every other end removes the mark, or keeps it when its roll-back fails
  L=$(printf %.12s "$LD"); M=.vid/landing; mkdir "$M" 2>/dev/null || ref "a landing is marked already (.vid/landing): one runs, or one stopped before it ended (sh checks/land.sh recover): nothing landed"
  mark_() { echo "$$ $(pstamp $$)" | put "$M/h" && echo "$B" > "$M/base" && echo "$n" > "$M/draft" && cp -R "$D" "$M/bk-decide" || return 1
    for f in "$HAND" "$LOG" .vid/RUN-STATE.md .vid/metrics-events; do if [ -f "$f" ]; then cp "$f" "$M/bk-$(basename "$f")" || return 1; else : > "$M/bk-$(basename "$f")" || return 1; fi; done
    mkdir -p .vid/plans .vid/plan && cp -R .vid/plans "$M/bk-plans" && cp -R .vid/plan "$M/bk-plan" || return 1
    # 9.3 R2: RUN-STATE is rolled back in the one block the landing changes, its plan, so another writer's lines since stand
    awk '/^## / { t = ($0 ~ /^## The plan/) } t && !d && /^```vid-plan[ \t]*$/ { s = 1; d = 1; next } s && /^```[ \t]*$/ { exit } s' .vid/RUN-STATE.md > "$M/bk-planblk" || return 1
    sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md | head -n 1 > "$M/bk-stage" || return 1
    if [ -n "$MAN" ]; then if [ -f .vid/next/withdrawn ]; then cp .vid/next/withdrawn "$M/bk-withdrawn" || return 1; else : > "$M/bk-withdrawn-none" || return 1; fi; fi
    : > "$M/ready"; }
  mark_ || { rm -rf "$M"; ref "the landing's mark (.vid/landing) could not be written: nothing landed"; }
  # PB-7: git put back first, as recover does, then the records, whether or not the other succeeded
  back() { GF=''; rb_git "$B" "$XA" || GF=1; rb_records "$M" "${OST:-}"   # 0.26.10.29.2 (R2): a re-cut's stage: put back when the landing moved it
    # a restore that failed keeps the mark and its backups where they are, and says which failed, with the base: the next named entry recovers again
    if [ -n "$GF" ] && [ -n "$BF" ]; then die "$1 after the dry run passed, and the roll-back could put back neither git, to $(printf %.12s "$B"), nor$BF: their backup is kept in $M (bk-*); sh checks/land.sh recover rolls it back"; fi
    [ -z "$BF" ] || die "$1 after the dry run passed: git is put back to $(printf %.12s "$B"), but the roll-back could not restore$BF: their backup is kept in $M (bk-*); sh checks/land.sh recover rolls it back"
    [ -z "$GF" ] || die "$1 after the dry run passed: the records are put back, but git could not be put back to $(printf %.12s "$B"): $M is kept, and sh checks/land.sh recover rolls it back"
    rm -rf "$M"; die "$1 after the dry run passed: rolled back to $(printf %.12s "$B"), nothing landed"; }
  records "$PWD" "$L" "$XA" > "$T/rec" || back 'the records failed'
  commits "$XA" > "$T/shas2" || back 'a commit was refused' 
  LR=$(tail -n 1 "$T/shas2"); L2=$(printf %.12s "$LR")
  if [ "$L2" != "$L" ]; then for f in "$D/landed" "$HAND" $(ls "$D"/close/*/*/withdrawn "$D"/stage/*/*/withdrawn "$D"/stage/*/*/d1/closed 2>/dev/null); do sed "s/ $L / $L2 /; s/^$L /$L2 /" "$f" > "$T/f" || back 'a record could not be rewritten'; put "$f" < "$T/f" || back 'a record could not be rewritten'; done; sed "s/	landed at $L	/	landed at $L2	/" "$D/rulings" > "$T/f" || back 'a record could not be rewritten'; put "$D/rulings" < "$T/f" || back 'a record could not be rewritten'; L=$L2; fi
  # 0.26.10.29.2 (R2): a re-cut moves RUN-STATE's stage: to the new cut's current stage before its own plan change, so the change and
  # every admission after read the new cut; the roll-back puts the old stage: back
  # GM-4 F9: the one landing step, the re-cut's stage move, the plan change and the re-ratification; GM-3 U2 (GM M3): in GitHub
  # manual it waits for the apply (replan.sh apply calls it), and so do the plan, the ratification and the writer's gate
  : > "$T/stm"; if [ -z "$MAN" ]; then dargs "$XA" "$LR"; if recut "$X"; then set -- --stages "$LR"; else set --; fi; [ -z "$PB" ] || set -- "$@" --block "$PB"
    landstep "$@" --why "$PW" --trigger "$PT" --evidence "$PE" --expect "$PX" --reratify "$B" "$LR" "${HD%,}" --words "$WORDS" > "$T/ls" 2> "$T/lse" || back "${LSWHY:-the landing step was refused}"
    { grep '^stage ' "$T/ls"; ltsay "$T/ls"; } > "$T/stm" || :
    ev "publish-approved words=\"$WORDS\""; fi   # the owner's go in the same words, so the writer's gate opens; through event.sh (9.3 R1)
  echo "$LR" > "$X/landed"; ev "land-landed draft=$n at=$L"
  # 0.26.10.29.2 (R2): a re-cut's stage-cut event, as /vid stage records one outside ticket mode: the new cut's stages (1 with no
  # STAGES.md), the answer its law commit cites, STAGES.md's blob
  if recut "$X"; then ns=1; bl=''; if [ -f STAGES.md ]; then ns=$(sed -n '/^```vid-stages/,/^```$/p' STAGES.md | grep -cE '^[[:space:]]*STAGE-[0-9]+[[:space:]]*\|'); bl=" blob=$(git rev-parse "$LR:STAGES.md")"; fi
    ev "stage-cut n=$ns answer=$(answers "$X" | sed 's/,.*//')$bl"; fi
  [ -n "$MAN" ] || rm -rf "$M"   # FP-P2 OW-5: the landing done, its last local record made: the mark removed before any post
  # GM-3 U2: in GitHub manual nothing is posted: each withdrawn ask's issue is a line of .vid/next/withdrawn, told and closed
  # by close.sh's reclose once the apply holds the landing (GM-4 K3 for a step's, FB-1 C3 for a stage candidate's)
  if [ -n "$MAN" ]; then mkdir -p .vid/next; W=$(now)
    { while read -r s k i; do [ -n "$i" ] || continue; printf '%s\t%s\t%s\tthe landing %s changed rows of %s: its close ask is withdrawn, and asked again once its new tickets merge; ViD tells and closes it once the apply holds the landing\n' "$i" "$L" "$W" "$L" "$s"; done < "$T/wd"
      while read -r N c w i; do [ -n "$i" ] || continue; printf '%s\t%s\t%s\tthe landing %s re-cut the stages and changed stage %s: candidate %s'"'"'s %s ask is withdrawn; ViD tells and closes it once the apply holds the landing\n' "$i" "$L" "$W" "$L" "$N" "$c" "$w"; done < "$T/ws"; } > "$T/wn"
    cat "$T/wn" >> .vid/next/withdrawn || echo "ViD land: .vid/next/withdrawn could not be written: the withdrawn asks are $(cut -f1 "$T/wn" | paste -sd , -)" >&2
    rm -rf "$M"   # FP-P2 OW-5: the landing done, its last local record made
    cat "$T/rec" "$T/stm" 2>/dev/null; awk -F'\t' '{ print "withdrawn #" $1 ": " $4 }' "$T/wn"; echo "landed $n at $L: $(sed -n 1p "$X/count")"; return 0; fi
  # 4. last, each withdrawn ask's issue closed on GitHub, with a comment naming the landing. SPEC-ON-GITHUB R5: only once the spec that
  # holds the landing is saved in its home; refused, nothing is posted, each is `ask-open`, and close.sh's reclose tells it later
  HSV=''; ! awk -v A="$T/wd" 'NF > (FILENAME == A ? 2 : 3) { f = 1 } END { exit !f }' "$T/wd" "$T/ws" || homesave > /dev/null 2>&1 || HSV=no
  while read -r s k i; do [ -n "$i" ] || continue; printf 'vid: withdrawn. The landing %s changed rows of %s; this close is asked again once its new tickets merge. A later report for it is not read.\n' "$L" "$s" > "$T/wc"
    [ -z "$HSV" ] && sh "$HERE/github.sh" comment "$i" --body-file "$T/wc" > /dev/null 2>&1 && sh "$HERE/github.sh" close "$i" > /dev/null 2>&1 && echo "issue $i" >> "$D/close/$s/$k/withdrawn" || echo "ask-open $s $i"; done < "$T/wd"
  # 0.26.10.29.2 (R2): and each ask a re-cut withdrew at a stage's candidate
  while read -r N c w i; do [ -n "$i" ] || continue; printf 'vid: withdrawn. The landing %s re-cut the stages and changed stage %s; its candidate %s is withdrawn, and a new one is named once one is due. A later report for this one is not read.\n' "$L" "$N" "$c" > "$T/wc"
    [ -z "$HSV" ] && sh "$HERE/github.sh" comment "$i" --body-file "$T/wc" > /dev/null 2>&1 && sh "$HERE/github.sh" close "$i" > /dev/null 2>&1 && echo "issue $i" >> "$SD/$N/$c/withdrawn" || echo "ask-open stage-$N $i"; done < "$T/ws"   # FB-1 C3: recorded, so a failed one is close.sh reclose's
  cat "$T/rec" "$T/stm" 2>/dev/null; hadsay; echo "landed $n at $L: $(sed -n 1p "$X/count")"; }

# FP-P2 OW-5: recover, a landing stopped from outside rolled back (the header says how); rfail <step>, the mark kept, exit 1
cmd_recover() { M=.vid/landing; [ -d "$M" ] || return 0
  lock_take .vid/landing.lock 60 || ref "another recovery holds .vid/landing.lock: recover again in a minute"; trap 'lock_free .vid/landing.lock; rm -rf "$T"' EXIT
  [ -d "$M" ] || return 0; ! lheld "$M" || return 0   # a landing running (its h a live process, or one still naming itself)
  if [ ! -f "$M/ready" ]; then rm -rf "$M" || ref 'the mark of a landing stopped before it was ready (.vid/landing) could not be removed'; echo 'land recover: a landing stopped before its mark was ready; the mark removed, nothing else was changed'; return 0; fi
  B=$(cat "$M/base" 2>/dev/null); n=$(cat "$M/draft" 2>/dev/null); B12=$(printf %.12s "$B")
  rfail() { echo "ViD land: refused — the recovery of the landing of draft $n stopped at $1: .vid/landing is kept, nothing more changed" >&2; exit 1; }
  git cat-file -e "$B^{commit}" 2>/dev/null || rfail "its base ($B12), which git does not hold"
  # a quiet minute: a kill of the landing's shell need not end its git or a commit hook
  GD=$(git rev-parse --git-dir) || rfail "git's folder"; QS=${VID_LAND_QUIET:-60}
  fp_() { { cksum "$GD/index" .vid/metrics-events 2>/dev/null; for _f in "$GD"/*.lock; do [ ! -e "$_f" ] || { echo "$_f"; cksum "$_f" 2>/dev/null; }; done; } | cksum; }
  s0=$(fp_); t0=$(date +%s); t1=$t0; while [ $(($(date +%s) - t1)) -lt "$QS" ]; do
    [ $(($(date +%s) - t0)) -lt $((QS * 2)) ] || { echo 'ViD land: refused — a process of the stopped landing may still run: recover again in a minute' >&2; exit 1; }
    sleep 1; s=$(fp_); [ "$s" = "$s0" ] || { s0=$s; t1=$(date +%s); }; done
  # only the landing's own commits: one made after the kill, by hand or by another entry, is the owner's to roll back over
  git rev-list "$B..HEAD" > "$T/rl" 2>/dev/null || rfail 'the commits since its base'
  while read -r c; do git log -1 --format=%s "$c" | grep -q "^Land draft $n, " && git log -1 --format=%B "$c" | grep -q '^Decisions: admits ' && continue
    echo "ViD land: refused — commit $(printf %.12s "$c") ($(git log -1 --format=%s "$c")) was made after the landing of draft $n stopped, and is not the landing's: rolling back over it is the owner's; .vid/landing is kept" >&2; exit 1; done < "$T/rl"
  rm -f "$GD/index.lock" "$GD"/next-index-*.lock || rfail "git's lock files"
  rb_git "$B" "$DR/$n" || rfail "putting HEAD and the spec files back to $B12"
  rb_records "$M" "$(cat "$M/bk-stage" 2>/dev/null)"; [ -z "$BF" ] || rfail "the records:$BF"
  [ "$(git rev-parse HEAD)" = "$(git rev-parse "$B^{commit}")" ] && [ -z "$(git status --porcelain -- $SPEC 2>/dev/null)" ] && dclean || rfail 'the check that HEAD and the spec files are the base'"'"'s'
  rm -rf "$M" || rfail 'removing .vid/landing'
  ev "land-recovered draft=$n base=$B12"; echo "land recovered: the landing of draft $n stopped before it ended; rolled back to $B12, nothing landed; the yes still stands for it"; }

CMD=${1:-}; [ $# -eq 0 ] || shift
# GM-3 U2: in GitHub manual the door drafts and lands again (GM-1 S1's refusal gives way), as a pending change: see the header
case $CMD in
  draft) landing_recover   # FP-P2 OW-5: a stopped landing rolled back first
    # SPEC-DETAIL-SPEC.md, R13: a spec folder runs the home's copy of this script, its texts are the installed plugin's, which may be a release behind
    [ ! -f .vid/spec-folder ] || ! git show HEAD:PRD.md 2>/dev/null | awk '/^## /{exit} /^detail:/{f = 1} END{exit !f}' || trap '_dx=$?; rm -rf "$T"; [ "$_dx" = 0 ] || echo "ViD land: if the ViD here is older than the delivery'"'"'s, update the plugin" >&2' EXIT
    cmd_draft "$@" ;;
  recover) cmd_recover ;;
  count) X=$DR/${1:-}; [ -f "$X/base" ] || die "no draft ${1:-}"; count "$X"; cat "$X/count" ;;
  [0-9]*) landing_recover; cmd_land "$CMD" "$@" ;;
  step) RC=0; landstep "$@" || RC=$?; [ "$RC" != 2 ] || die 'usage — sh checks/land.sh step [--stages <commit>] [--block <file>] [--if-new] --why "<line>" --trigger <t> [--evidence <e>] --expect "<line>" [--plan-only] (--reratify <base> <to> <held> | --review <file> [--had <file>]) --words "<words>"'
    [ "$RC" = 0 ] || { echo "ViD land: $LSWHY" >&2; exit 1; } ;;   # GM-4 F9
  *) echo 'usage: sh checks/land.sh draft --review <file> [--why "<…>"] [--plan <file>] [--for <keys>] [--replaces <n>] [--map <file>] | count <n> | <n> --words "<the owner'"'"'s yes>" [--by RM|delegate|stand-in] | step … | recover' >&2; exit 2 ;;
esac
