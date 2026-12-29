#!/bin/sh
# Purpose: ViD's decision and the hold (v0.26.10.24.6). From the results reader's evidence it decides each row of a ticket, and the
# ticket; posts the decision on the pull request; counts the hold; puts what needs the owner on one queue page; records the
# owner's answers; and keeps merged, held and failing rows in .vid/tw/handed, where admission and the writer read them. It reads
# the evidence file, the published ticket, INVENTORY.md and .vid/decide/, and through github.sh the blocked label. It reads no
# code, runs nothing and starts no agent. A decision names reports, never their words, so no comment cites a file of the code.
#   decide --ticket <n> --pr <p> --head <commit> [--post]   writes .vid/decide/pr-<p>-<head12>.txt, the comment, and prints it;
#       with --post it posts that once a head, and again only if it changed. Refused, exit 1, with no evidence file for that head
#       FB-3 A1.3: --dry, in place of --post: decides nothing and writes nothing; prints `review` when the decision would be `accepted` but for
#       ViD's own review of the ticket; FB-5 B1.8: each `no Decisions section — #<p>` line; and what else would keep it `not yet`: `not accepted
#       <row>: <why>` for each row (or transition), the reason alone, and each line of the ticket that holds it (a request, an open question, no
#       pull request to review). Nothing printed: it would be accepted
#   merged --pr <p>                                         that pull request's merge: its rows enter .vid/tw/handed
#   umap [--withdrawn]   (GM-4 E4, E9) each line of .vid/decide/unit-merges with its ticket as E4 maps it, `<p> TAB <ticket or -> TAB
#       <head> TAB <merge>`; --withdrawn keeps a withdrawn ticket as the unit's. Reads only
#   decide --ticket <n> --at <commit> [--post]   GM-4 E2 (GitHub manual, GM M8: only a ticket is decided, at a commit of main): the same
#       rules, every file keyed step-<n>-<commit12> where a pull request's is pr-<p>-<head12> (last-step-<n>, posted-step-<n>-<commit12>,
#       the evidence .vid/results/step-<n>-<commit12>.txt), `step-<n>` in the records' pull request column; the blocked label read on the
#       ticket's issue alone, from the call's read (.vid/round/read); the post one comment on the ticket's issue (github.sh comment).
#       A pull request of .vid/decide/unit-merges mapped to the ticket (its ticket line, or its sub-issue tree in the read's sub lines),
#       merged at or before the commit, whose description has no Decisions section, makes it `not yet`, one line
#       `no Decisions section — #<p>` each, against no row; the descriptions read again at each decision
#       FB-5 B1.4: the commit may be the head of the ticket's own pull request whose ask stands in .vid/decide/pr-asks: that pull request's description is
#       read too; the decision is posted on it (github.sh decide-post), its request lines, the first time, on the ticket too; with the issue closed
#       in the read the label is read by github.sh decide-blocked; and no accepted-at line is written: merged --ticket writes it, at the merge
#   merged --ticket <n>                                     GM-4 E4: the ticket's acceptance as its merge, from its newest decision:
#       its rows enter .vid/tw/handed as a pull request's do, and a skeleton's head report's engines (results.sh declare)
#   outside --ticket <n> --at <commit> --words "<w>" [--note "<why this commit>"] | outside --rows "<ids and ranges>" --words "<w>"   FB-3 A4, both modes: rows the owner
#       accepted outside ViD, a published ticket's or ones no published ticket holds, by their words alone: each, and each transition,
#       `accepted by ruling` in rulings and state, and in .vid/tw/handed, labelled with the words (FB-3 E1: and the note, ending
#       `; evidence: none, accepted outside ViD`); a deploy-owed one `owed`, with no ruling;
#       a known limit, a retired one, a record and one accepted already left, `left <row>: <why>`; each on the record; for a ticket its
#       accepted-at line; one `accepted-outside` event. Refused, nothing written: no words, no row, a row not in the inventory, and, of --rows, one
#       of a published ticket. It reads the plan's rows (planner.sh rows) and the log, and posts nothing; round.sh accept writes the merge lines.
#       A ticket on record already (merges): only its rows with no acceptance, neither failing nor held, by their word or their newest
#       decision, and of a journey its transitions with none; a row the plan holds no more, and a task's line,
#       passed over; each other left, and none such refused, the failing and held ones named. The ticket keeps its own acceptance: no
#       accepted-at line, and its number in the event's of=, never in ticket=, which round.sh reads as a ticket to close
#   outside --ticket <n> --already --test | outside --ticket <n> --at <commit> --already   (GitHub manual) a ticket accepted already: each of its rows
#       (its newest rows=, and the ones it lists retired) one the sort above leaves (accepted already, owed already, a known limit, retired, a
#       record, not a test), and at least one accepted or owed already; and the ticket owed no review of ViD's own (its writing a `- follows:`
#       line, or `- kind: reached`) with no unit merged under it (umap): any other is decided as every ticket is, its review and requests
#       holding it. --test reads only: exit 0 when it is so, else 1, writing no record. With
#       --at, no words: refused unless it is so; else the ticket's accepted-at line at that commit and one `accepted-already ticket=<n>
#       commit=<c12>` event, and no row state, ruling, count or handed line; round.sh accept writes the merge lines
#   unmet --ticket <n> --at <commit>   (TS-2 F) the ticket's reports read again, then one `request not met — <row>: no test was added since
#       <commit12> (<its words>)` line for each test it line on record for it that no test answers: ViD's own review's at that commit in GitHub
#       manual; in GitHub auto the sort's of its newest pull request, at that head. Told before an acceptance outside ViD, which no decision precedes
#   queue                                                   .vid/decide/queue.html: the headline, each held row with its record
#       and the four answers, the findings ranked
#   amended <n> <ids>   github.sh's, as it logs an amendment of task n: each done-when line it added, changed or took out (comma-joined) starts anew, as a
#     landing starts a row (land.sh records): its counts, limit, halt, state and line of the newest decision dropped, a `reset` line in rulings,
#     so the round decides the head again and the owner's list drops it
#   changed <n>   (P9-7) reads only: the done-when lines of task n an amendment of it changed (its `reset` lines in rulings), still in the posted ticket
#     and not accepted since, by the line's own state, nor by the owner outside ViD: `<id>,<id>…`, or nothing. Never by the newest rows file, which holds a failed line too
#   rule <row> back   the owner takes back the row's newest ruling, one given in their place (queue.sh back): it is held again, till they rule
#   rule <row> accept|limit|amend|more <n> [--by <who>]   records the owner's answer for a held row; limit takes any row a decision has read
#   stop-brief <ticket or pull request>   the analyst's brief for the ticket's newest stop (conv_, a step's convergence), its path printed: `brief <path>`
# .vid/decide/: counts (<row> <head12 or report id>, once each), limits (<row> <n>), rulings (date, row, word, words, who; tab),
# log (date, pull request, head12, row, state; tab), state (each row's newest decision), rows/<row>.txt (its record),
# pr-<p>-<head12>.rows (row, journey, state, what stands under a hold, fault, line, undone, t3, what it has failed as on this pull request, w or p, 1 when a later head must shrink past it, the same before this head; tab), last-pr-<p>
# v0.26.10.24.7: a row's state comes from runs alone. halted (pull request, row, i for an inconclusive fault): rows held until a ruling, by the shrink or an inconclusive fault;
# 0.26.11.1.4 (R3): an inconclusive fault's hold also until a later head that proves the row (accepted or passing), its line dropped then
# FP-P4 §8: an inconclusive fault is evidence missing, counted by its report as one that could not run is; held only at the count's limit,
# its halt (i) written then; the proof that releases it drops its count too. §12: a row so released at a head leaves `held` in the handed
# record as a failing row does
# (head), record (the rows truly on the handed record, merged or there before a decision: a row held or failing beside them is not).
# v0.26.10.25.3: the evidence's engine lines, the split line and engine-split in .vid/tw/handed once a row (R11), analyst due once a ticket (R12):
# analyst (ticket, head12: the head whose decision says it).
# v0.26.10.25.4: a regression row a close found red, its fix not merged (close.sh owned), reads "its state stands" where it fails: no count, no stop,
# and no change to its line in the handed record but in a ticket of its own.
# v0.26.10.26.3 (R2): accepted-at (pull request, ticket, head12, at=<UTC>, the last field): one line a ticket, the first time a decision reads `ticket: accepted`, with open=<its `request not met` lines> before it when ViD decided it (the testing strategy, part P);
# a decision file is overwritten at each decision, so this line alone keeps the time.
# v0.26.10.25.5 (R4): an id landed after a ticket was published (.vid/decide/landed) is decided from none of its evidence, and a merge takes
# nothing for it from a decision made before its landing. A `reset` ruling, the landing's, reads as none.
# TS-2 K: an open item of .vid/plan/later the ticket is asked to show (lib.sh's laterof), the evidence's `later` line, is read as one request: shown when a `part …
# passed` line stands for each of its parts (plan.sh later shown, the record), else `request <row> <parts> — to be shown by this ticket: …`, held by
# `requests open` the one decision that asks it (requested-later-<n>: the item and that commit), then `request not met — <row> <parts>: …`, which holds
# nothing. `again <row> — can this be shown here at all?`: the row's evidence is missing at a second head for the same reason (plain) since its last
# answer. An acceptance, of any kind, is where the testing strategy's part O writes the fix line of each item still open: `lopen <ticket>` lists them
# TS-2 O: a row whose criterion is disputed (lib.sh disputes) reads `question open — its criterion is disputed, <n>:<k>: …`, nothing of it counted or held,
# until it is answered and, loosened, its new words are in the ticket; the grade's own disputed lines are recorded through queue.sh graded. One whose
# criterion stands is a request of its own, which holds the one decision that asks it (requested-dispute-<n>), then `request not met`.
# TS-2 F: the requests below are the decision's in both modes, the evidence's `request:` lines: in GitHub auto the second reviewer's test it
# lines. A ticket with no sort has none, nor has one that a ViD before this decided with the same sort read (rqold_).
# FB-3 A1 (GitHub manual): a row passed in the team's own results at the commit is accepted: no red, no break, no covers: line is asked; a row with no
# case there is `evidence missing`, with no count, and the commit it passed at elsewhere named. The grade and the sort are ViD's own review's, one
# a ticket (none for a reached ticket or one that follows another): without it alone, `review missing — …`. Each `test it` line of its sort is a
# `request <row> — <its words>` line of the ticket's first decision after the review, held by `requests open` that once
# (requested-step-<n>, the commit12); a reviewer's words may name a file, the one exception to a decision's naming reports alone. At a later
# commit's decision, a requested row none of whose `case` lines there is new since the evidence at the requests' commit gets one line, `request
# not met — <row>: no test was added since <commit12> (<its words>)`, which holds nothing; a requested row no longer the ticket's is not said. The Decisions
# section holds a ticket whose published writing asks for it; another is told.
# FB-3 A2: a decision that reads `not yet` names each report branch of the ticket's left out, `report left out — vid-results/<id>: <why>`.
# PT-2: each report it had to read and refused too, once, whatever rows lack it, with what to do; a T2 only while a row lacks its red by it.
# 0.26.10.29.5 (DP-1 R8): it reads the pull request's description too, through github.sh pr-body: with no Decisions section (neither the
# line `Decisions: none` nor a `Decisions:` line with a `- ` line under it) the decision reads `ticket: not yet` with the one line
# `decisions missing — the pull request's description has no Decisions section, nor Decisions: none`, against no row; no row's state,
# count or hold moves for it, and the same head asked again once the section is there is answered without it.
# serves: tickets (0.26.10.28.4, M9)
set -eu
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
die() { STS_=1; echo "ViD decide: $*" >&2; exit 2; }
ref() { STS_=1; echo "ViD decide: refused — $*" >&2; exit 1; }
# an end on exit 1 that neither says says where it stopped, last: what a call of its own said of why is the line above (round.sh why_ reads that one first)
# outside … --test writes nothing, here either: the flag itself, never a flag's value
D=.vid/decide; RO=''; if [ "${1:-}" = outside ]; then _v=''; for _a; do if [ -n "$_v" ]; then _v=''; continue; fi; case $_a in --ticket|--at|--note|--rows|--words) _v=1 ;; --test) RO=1 ;; esac; done; fi
if [ -n "$RO" ]; then T=$(mktemp -d); else mkdir -p "$D/rows"; T=$(mktemp -d "$PWD/$D/tmp.XXXXXX"); fi; trap '_x=$? _c=${BASH_COMMAND-exit}; _l=${LINENO:-}; [ "$_x" != 1 ] || [ -n "$STS_$RO" ] || echo "ViD decide: stopped at line $_l, at: $(printf %s "$_c" | tr "\n" " " | cut -c1-160)" >&2; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "decide.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
TAB=$(printf '\t')
[ -n "$RO" ] || touch "$D/counts" "$D/limits" "$D/rulings" "$D/log" "$D/state" "$D/record" "$D/halted" "$D/analyst" "$D/accepted-at"
# hset <row> <word> [fault-proven] [<label>]: the row's one line in the handed record, its mark kept; held keeps its row, whatever a transition's answer
# a task's TASK- line is no row of the plan: neither the handed record nor the record of rows holds one (the DevAgent communication design §4.3)
hset() { case $1 in TASK-*) return 0 ;; esac; mkdir -p .vid/tw; touch .vid/tw/handed; m=${3:-}; l=${4:-decision}; [ -n "$m" ] || m=$(sed -n "s/^row $1 [^ ]* \(fault-proven\).*/\1/p" .vid/tw/handed | tail -n 1)
  { grep -v "^row $1 " .vid/tw/handed || true; printf 'row %s %s%s | stand-in: %s\n' "$1" "$2" "${m:+ $m}" "$l"; } > "$T/h" || exit 1; put .vid/tw/handed < "$T/h" || exit 1; }
word() { sed -n "s/^row $1 \([^ |]*\).*/\1/p" .vid/tw/handed 2>/dev/null | tail -n 1; }
hdrop() { { grep -v "^row $1 " .vid/tw/handed || true; } > "$T/h" || exit 1; put .vid/tw/handed < "$T/h" || exit 1; }
onrec() { case $1 in TASK-*) return 0 ;; esac; grep -qxF "$1" "$D/record"; }
# the items of the seventh column, row TAB item: from the inventory, or where none is from the ticket
# GM-4 E12: the inventory at the applied commit (lib.sh applied; in GitHub auto HEAD, docs/specs/FLOW-WAITS-SPEC.md, C2), so no decision carries a pending change or
# reads a draft in the tree; the tree only where there is no commit yet
invat_() { _a=$(applied) || _a=''; if [ -n "$_a" ]; then git show "$_a:INVENTORY.md" 2>/dev/null; elif ! manual; then cat INVENTORY.md; fi; }
items() { { if [ -f INVENTORY.md ]; then invat_ | sed -n 's/^\(ROW-[0-9]\)/> \1/p'; else cat "$1"; fi; } | awk -F'|' '/^> ROW-[0-9]/ { a = $1; sub(/^> */, "", a); gsub(/[ \t]/, "", a); n = split($7, w, /[ ,\t]+/); for (i = 1; i <= n; i++) if (w[i] != "") print a "\t" w[i] }'; }
# the decision: a table, read off the evidence lines. Inputs by -v; writes the comment to CO, the rows to RO, the counts back to CF
# notmet(), for the decision and `unmet`: the `request not met — …` lines, a requested row (RQL) of the ticket (r) once when none of its cases
# at this commit (CSN) is new since the evidence at the requests' commit (RQO); with RQA every one, no test asked for yet or the head the same
# part K of the testing strategy: the items of .vid/plan/later the ticket is asked to show, the evidence's `later` lines (LTR, LTP) with its
# `part … passed` lines (LPS): lmiss <i>, the parts of an item no such line shows; lname, the name its test bears; notshown <every>, the `request
# not met — …` lines of those not shown, but the ones that hold this decision (LHO)
NM='BEGIN { while (DQF != "" && (getline DQl < DQF) > 0) { split(DQl, DQx, "\t"); DQ[DQx[1]] = DQx[2]; DQE[DQx[1]] = DQx[3] } }
  function lmiss(i,   x, t, u) { x = LTP[i]; u = ""; while (match(x, /^[[(][0-9]+[])]/)) { t = substr(x, 1, RLENGTH); x = substr(x, RLENGTH + 1); if (!((LTR[i], t) in LPS)) u = u t } return u }
  function lname(r, u,   t, o) { o = ""; while (match(u, /^[[(][0-9]+[])]/)) { t = substr(u, 1, RLENGTH); u = substr(u, RLENGTH + 1); o = o (o == "" ? "" : ", or ") "\"" (t ~ /^\(/ ? "failure " : "case ") substr(t, 2, length(t) - 2) "\"" } return "no test whose name holds " r " and " o }
  function notshown(  i, u, t) { t = ""; for (i = 1; i <= nlt; i++) { u = lmiss(i); if (u != "" && !(i in LHO)) t = t "request not met — " LTR[i] " " u ": " lname(LTR[i], u) " passed at " H "\n" } return t }
  $1 == "later" && NF == 3 { LTR[++nlt] = $2; LTP[nlt] = $3; next } $1 == "part" && NF == 4 { LPS[$2, $3] = 1; next }
  function dqmet(q, w,   o, l, x, k) { while (DQE[q] != "" && (getline l < DQE[q]) > 0) { split(l, x, "\t"); if (x[1] == "case") o[x[2], x[3]] = 1 } if (DQE[q] != "") { close(DQE[q]); for (k in CSN) { split(k, x, SUBSEP); if (x[1] == q && !(k in o)) return "" } }
    return "request not met — " q ": no test was added since " DQ[q] " (" w ")\n" }   # part O: a request of a criterion that stands, by the head that asked it
  function notmet(   i, k, l, x, t, o, rw, rq, w, sd, B) { if (RQO != "" && RQA == "") while ((getline l < RQO) > 0) { split(l, x, "\t"); if (x[1] == "case") o[x[2], x[3]] = 1 }
    for (i = 1; i <= n; i++) { rw[r[i]] = 1; B = r[i]; sub(/-T[0-9]+$/, "", B); rw[B] = 1 }   # a requested row no longer of the ticket is not said
    for (i = 1; i <= nrq; i++) { rq = w = RQL[i]; sub(/ — .*$/, "", rq); sub(/^[^ ]* — /, "", w); if ((rq in sd) || !(rq in rw)) continue; sd[rq] = 1
      if (rq in DQ) { if (DQ[rq] != "hold") t = t dqmet(rq, w); continue } if (RQO RQA == "") continue
      if (RQA == "") for (k in CSN) { split(k, x, SUBSEP); if (x[1] == rq && !(k in o)) { rq = ""; break } } if (rq != "") t = t "request not met — " rq ": no test was added since " RQC " (" w ")\n" } return t }'
DE=$NM'
  function why(a, b) { return (a == "") ? b : (b == "") ? a : a "; " b }
  function sibs(b,   i, it, k, s, n, o, x) { s = ""; n = 0
    for (k in own) { split(k, x, SUBSEP); if (x[1] != b) continue; it = x[2]; for (i = 1; i <= ni; i++) if (irow[i] != b && item[i] == it && !((b, irow[i]) in done)) { done[b, irow[i]] = 1; o[++n] = irow[i] } }
    for (i = 2; i <= n; i++) { x[1] = o[i]; k = i - 1; while (k > 0 && o[k] > x[1]) { o[k + 1] = o[k]; k-- } o[k + 1] = x[1] }
    for (i = 1; i <= n; i++) s = s o[i] ", "; split("", done); return " — siblings: " s (n ? "and " : "") "any other test with the same data pattern" }
  # P9-11: missed, of a row with more than one break, the ones its test misses, as its reason in the evidence ends (results.sh fault)
  function missed(x,   t) { t = ""; while (match(x, /; the breaks? it misses: /)) { t = substr(x, RSTART); x = substr(x, RSTART + RLENGTH) } return t }
  function heldby(r, b,   k) { if (b != r && rul[b] != "limit" && cnt[b] + 0 >= ((b in lim) ? lim[b] : 2)) return 1; for (k in cnt) if (index(k, r "-T") == 1 && rul[k] != "limit" && cnt[k] + 0 >= ((k in lim) ? lim[k] : 2)) return 1; return 0 }
  function earlier(r,   f, l, a, v, g) { f = RD "/" r ".txt"; v = ""; g = ""; while ((getline l < f) > 0) { split(l, a, "\t"); if (a[3] == "answered") { if (g != "") v = " — earlier: " g ", answered by " a[2]; g = "" } else if (a[3] == "failing") { g = a[4]; sub(/ — (siblings|earlier):.*$/, "", g); sub(/^held — /, "", g); sub(/^failing, /, "", g) } } close(f); return v }
  # amendment 1, part S: also, of a row whose proof is missing, the reasons its text leaves out: that of the fault, as the accepted branch below would
  # give it with no other proof missing (never on an owed, regression or retested row, a case with no result, or in GitHub manual), and an open question on the ticket
  function also(   a) { a = ""; if (MAN == "" && t[i] == "passed" && ki[i] != "regression" && ki[i] != "retested" && fv !~ /^(missing|waits)/ && !(rd[i] == "red" || rd[i] == "unrun" || fv == "proven" || (KD == "skeleton" && anyp))) a = (fv == "inconclusive") ? "fault inconclusive, " hid : "no red and no proven fault"; return (BL != "") ? why(a, "question open") : a }
  # FB-7 C6: nocase, whether a missing row is so for want of a case: a part of its reason, but `T2: no case` of a row whose tests-first run held none
  function nocase(x, rd0,   n, w, j) { n = split(x, w, /; /); for (j = 1; j <= n; j++) if (w[j] ~ /^no case( in [^ ]+)?$/ || (rd0 == "n/a" && w[j] ~ /^T[0-9]+: no case( in [^ ]+)?$/)) return 1; return 0 }
  # part K: plain, a reason without what changes from one head to the next; no, for one that says nothing of the row (no report, or one refused)
  function plain(x) { if (x ~ /no head report|report refused|no results at this commit|T2 refused/) return ""; gsub(/held — |the step stopped — |it did not shrink — /, "", x); gsub(/(results-at|red|pr|step|grade|sort)-[^ ,;]*/, "", x); gsub(/; passed at [^,;]*, not at this commit/, "", x); return x }
  BEGIN { FS = "\t"; SP = 0; while ((getline l < DSF) > 0) { split(l, x, "\t"); DS[x[1]] = x[2]; DSW[x[1]] = (x[3] == "loosen") ? "its new words are not in the ticket yet" : "the answer waits" }   # part O
    NCW = "evidence missing — no case of it in the results at this commit (a test is found by the row\047s id in its name)"
    while ((getline l < CF) > 0) { split(l, x, " "); cnt[x[1]]++; if (x[2] ~ /-/) ev[x[1]]++; have[x[1] " " x[2]] = 1; c0[++n0] = l }
    while ((getline l < LF) > 0) { split(l, x, " "); lim[x[1]] = x[2] }
    while ((getline l < UF) > 0) { split(l, x, "\t"); rul[x[2]] = x[3] } while ((getline l < SF) > 0) { split(l, x, "\t"); sf[x[1]] = x[2] } while ((getline l < STP) > 0) { split(l, x, "\t"); if (x[1] == N) sp[x[2]] = 1 } while ((getline l < HF) > 0) { split(l, x, "\t"); if (x[3] == "s") { if (x[1] in sp) hal[x[2]] = 3 } else if (hal[x[2]] != 3) hal[x[2]] = (x[3] == "") ? 1 : 2 }   # s: a step stopped (conv_), held until a ruling
    while ((getline l < LAF) > 0) { split(l, x, "\t"); LA[x[1]] = x[2] }   # part K: the items asked of this ticket, and the commit that decision was at
    while ((getline l < NCF) > 0) noc[l] = 1   # GM-4 E3: amended since the decision before, so its fault proof is not carried
    while ((getline l < PF) > 0) { split(l, x, "\t"); b1 = x[1]; sub(/-T[0-9]+$/, "", b1); pf[x[1]] = x[3]; pv[x[1]] = ((x[1] in noc) || (b1 in noc)) ? "" : x[5]; pl[x[1]] = (x[4] == "evidence missing" && x[5] ~ /^missing/ && x[9] == ""); sb[x[1]] = (PH == H) ? x[11] : x[9]; if (x[10] == 1) { was[x[1]] = 1; nw++ }; x6 = x[6]; sub(/ — also: .*$/, "", x6); NQ[x[1]] = (MAN == "" && (x6 == NCW || (x6 ";") ~ /^evidence missing — ((T2 refused|report refused|no head report), [^ ;]+; ?)+$/)); if (index(x[6], "question open — its criterion")) DSB[x[1]] = 1 }   # FB-7 C6: NQ, a row with no case then, which by itself owes no break; one owed before it is kept owed (nc, below); PT-10: nor does a report that could not be read, or was not there: one owed before it says `no fault folder` too
    while ((getline l < IF) > 0) { split(l, x, "\t"); ni++; irow[ni] = x[1]; item[ni] = x[2]; own[x[1], x[2]] = 1 } while ((getline l < OWF) > 0) cfl[l] = 1; while ((getline l < STF) > 0) stl[l] = 1 }
  /^ticket [0-9]+, pull request / { HEAD = $0; sub(/^.* head /, "", HEAD); next } /^ticket [0-9]+, at / { HEAD = $0; sub(/^.* at /, "", HEAD); next }
  /^request: / { RQL[++nrq] = substr($0, 10); split(RQL[nrq], x, " "); if (!(x[1] in DQ)) nrc++; else if (DQ[x[1]] == "hold") nrd++; next }
  $1 == "case" && NF == 3 { CSN[$2, $3] = 1; next } $1 == "left" && NF == 2 { next }
  $1 == "stands" && NF == 5 { ST[$2] = $3; SW[$2] = $4; next } $1 == "near" && NF == 3 { NE[$2] = $3; next } $1 == "fin" && NF == 3 { FN[$2] = $3; gsub(/ /, ", ", FN[$2]); next }
  /^report / { split($0, w, " "); st = w[4]; sub(/:$/, "", st); if (w[2] == "T2") { if (w[3] == "none") t2 = "red-" N; else t2 = w[3] } else if (w[2] == "head") { nhd++; hs = (w[3] == "none") ? "none" : st; hid = (w[3] == "none") ? KP "-" H : w[3] } else if (w[2] == "sort") { gs = (w[3] == "none") ? "none" : st; gid = w[3] } else if (w[2] == "grade") { gg = (w[3] == "none") ? "none" : st; ggid = w[3] } else if (w[2] == "skipped") { SKL[++nsk] = w[3] ": " substr($0, 17 + length(w[3])); SKI[w[3]] = 1 }
    if (st == "refused") { RFI[++nrf] = w[3]; RFT[nrf] = (w[2] == "T2"); RFW[nrf] = substr($0, 18 + length(w[2]) + length(w[3])) } next }
  /^open grade line: / { if (rul[substr($0, 18)] != "limit") ol = 1; next }
  /^list: / { ls[substr($0, 7)] = 1; next }
  /^retested: / { for (j = 2; j <= split($0, w, " "); j++) { sent[w[j]] = 1; rt[w[j]] = 1 } next }
  /^engine [^ ]+: [0-9]+ could not run$/ { eg[++neg] = $0; next }
  $1 == "split" && NF == 4 { print $2 "\t" $3 " " $4 > SPF; nsp++; ns2 = split($3 " " $4, w, " "); for (j = 1; j <= ns2; j++) if (!(w[j] in se)) { se[w[j]] = 1; SE = SE (SE == "" ? "" : " ") w[j] } next }
  /^setup errors [^ ]+: [0-9]+ cases over [0-9]+ runs$/ { split($0, w, " "); if (w[4] + 0 > an) { an = w[4] + 0; ae = w[3]; sub(/:$/, "", ae); ak = w[7] } next }
  NF == 6 { b0 = $1; sub(/-T[0-9]+$/, "", b0); if (($1 in stl) || (b0 in stl)) next; i = ++n; r[i] = $1; ki[i] = $2; rd[i] = $3; t[i] = $4; f[i] = $5; re[i] = $6; nc[i] = ($4 == "missing" && (MAN != "" || nocase($6, $3) || index($6, "since its amendment"))); next }
  END { if (hid == "") { hid = KP "-" H } if (MAN != "" && nhd > 1) hid = "results-at-" H
    for (i = 1; i <= n; i++) { R = r[i]; B = R; sub(/-T[0-9]+$/, "", B); if ((t[i] == "failed" || nc[i]) && ki[i] == "regression") { nl = split(re[i], w, /; /); ok = 1; hl = 0; for (j = 1; j <= nl; j++) if (w[j] ~ /^T[0-9]+: no case( in [^ ]+)?$/ && rul[R "-" substr(w[j], 1, index(w[j], ":") - 1)] == "limit") hl = 1; else if (w[j] !~ /^no case( in [^ ]+)?$/) ok = 0; if (ok && hl) { t[i] = "passed"; nc[i] = 0 } }
      # what a report no decision read says of the break of a row (results.sh stands_) goes before the word of the last decision: sd, a proof given since that
      # decision, or given and lost there (pl, of a row that had never failed), or a break left inconclusive so, of a row with a red, stands at this head; ow, a
      # proof given at this very head, against which its retested: line says nothing. A row a decision read failing after its proof still owes its break
      s1 = ST[R]; w1 = SW[R]; rr = ((R in rt) || (B in rt)); ow = (w1 == "same" && s1 == "proven"); sd = ((s1 == "proven" || (s1 == "inconclusive" && rd[i] == "red")) && ((PH != H && w1 != "old") || pl[R]))
      if (s1 == "none" && w1 != "old") { if (pv[R] ~ /^proven/) pv[R] = "" } else if (sd || ow) { if (s1 == "proven") pv[R] = "proven"; else if (pv[R] !~ /^proven/) pv[R] = "inconclusive" }
      rc = (pf[R] == "failing" || (pf[R] == "evidence missing" && !NQ[R]) || (R in sent) || (B in sent) || t[i] == "failed" || t[i] == "setup"); if (t[i] == "passed" && (sd ? (!rr || w1 == "same") : (ow && pf[R] != "failing" && pf[R] != "evidence missing"))) rc = 0; if (ow) rr = 0; if (pv[R] ~ /^proven/ ? (!rr && f[i] !~ /^(proven|not-proven)/ && (!rc || (f[i] ~ /^(n\/a|waits|inconclusive)/ && !(MAN == "" && nc[i])))) : (pv[R] ~ /^inconclusive/ && !rc && f[i] ~ /^(n\/a|missing|waits)/)) f[i] = pv[R]; else if (pv[R] ~ /^proven/ && f[i] ~ /^missing/ && !rr) kp[i] = pv[R]; if (f[i] ~ /^proven/) anyp = 1 }
    for (i = 1; i <= n; i++) { R = r[i]; B = R; sub(/-T[0-9]+$/, "", B); fe = (f[i] ~ / extra$/); fv = f[i]; sub(/ extra$/, "", fv); ih = 0
      prod = 0; weak = 0; fr = ""; mr = ""; K = ""
      if (t[i] == "failed") { prod = 1; fr = why(fr, "its test failed, " ((R in FN) ? FN[R] : hid)) }
      if (fv == "not-proven") { weak = 1; fr = why(fr, "its fault not proven, " hid missed(re[i])) }
      if (rd[i] == "missing") { tk = (match(re[i], /T2 [^ ,:]+/) ? substr(re[i], RSTART + 3, RLENGTH - 3) : t2); mr = why(mr, "T2 refused, " tk); K = K " " tk; TKU[tk] = 1 }
      if (t[i] == "setup") { mr = why(mr, "its test could not run, " ((R in FN) ? FN[R] : hid)); K = K " " hid }
      # FB-3 A1.2, FB-7 C6: a row with no case in the results at the commit is not tested yet: no count is spent on it (GitHub manual, each row its results lack; GitHub auto, not one with no covers: line beside it)
      if (nc[i] && (MAN != "" || !index("; " re[i] ";", "; no covers: line;"))) { w0 = (MAN != "" && hs != "read") ? "no results at this commit" : index(re[i], "since its amendment") ? "no case in results sent since its amendment" : index(re[i], "no case ran") ? "no case of it ran at this commit" : "no case of it in the results at this commit"; mr = why(mr, w0 ((R in NE) ? "; passed at " NE[R] ", not at this commit" : "") (w0 ~ /^no case of it in/ ? " (a test is found by the row\047s id in its name)" : "")) }
      else if (t[i] == "missing") { w0 = index(re[i], "no covers:") ? "no covers: line, " : (hs == "refused") ? "report refused, " : "no head report, "; mr = why(mr, w0 hid); K = K " " hid }
      if (!fe && fv == "missing" && !(KD == "skeleton" && anyp)) { mr = why(mr, (match(re[i], /no break of its case( [[][0-9]+[]])+(, which did not pass at the head)?/) ? substr(re[i], RSTART, RLENGTH) : "no fault folder") ", " hid); if (!index(K, " " hid)) K = K " " hid }
      S = ""; undo = 0; XA = ""
      if (rul[R] == "limit") S = "known limit"; else if (rul[R] == "accept") { if (t[i] == "failed" || t[i] == "setup") undo = 1; else if (MAN != "" || !nc[i]) S = "accepted by ruling" }
      if (S == "" && ki[i] == "regression" && (B in cfl) && (t[i] == "failed" || t[i] == "setup" || nc[i])) { S = "its state stands"; prod = 0; weak = 0 }
      dk = (R in DS) ? R : (B in DS) ? B : ""; if ((S == "" || S == "accepted by ruling") && dk != "") { S = "question open"; prod = weak = 0; K = "" } else dk = ""   # part O: nothing counted, nothing held, until its criterion is settled
      if (S == "") { if (prod || weak) S = "failing"; else if (mr != "") { S = "evidence missing"; XA = also() } else if (BL != "") S = "question open"
        else if (t[i] == "owed") S = (ki[i] != "regression" || index(re[i], "retested")) ? "owed" : "its state stands"
        else if (ki[i] == "regression" || ki[i] == "retested") S = "passing"
        else if (MAN != "" || rd[i] == "red" || (rd[i] == "unrun" && t[i] == "passed") || fv == "proven" || (KD == "skeleton" && anyp)) S = "accepted"; else { S = "evidence missing"; if (fv == "inconclusive") { ih = 1; mr = "fault inconclusive, " hid; K = K " " hid } else mr = "no red and no proven fault" } }
      L = (R in lim) ? lim[R] : 2; wash = (cnt[R] + 0 >= L && sf[R] == "held"); ruled = (S == "known limit" || S == "accepted by ruling"); s0 = sb[R]; fst = (S == "failing" && (s0 == "" || (prod && !index(s0, "p")))); fp = (fst && sf[R] != "held")
      if (!ruled) { if (S == "failing") { if (!(R " " H in have)) { have[R " " H] = 1; cnt[R]++; ad[++na] = R " " H } } else if (S == "evidence missing") { nk = split(K, kk, " "); for (j = 1; j <= nk; j++) if (!(R " " kk[j] in have)) { have[R " " kk[j]] = 1; cnt[R]++; ev[R]++; ad[++na] = R " " kk[j] } } }
      rl = 0; if ((S == "accepted" || S == "passing") && (R in hal) && hal[R] == 2) { delete hal[R]; print R > HX; rl = 1 }   # 0.26.11.1.4 (R3): a head that proves the row releases its inconclusive halt; FP-P4 §8: and drops its count
      if ((S == "accepted" || S == "passing" || S == "accepted by ruling") && (!wash || rl) && !(R in hal)) { cnt[R] = 0; ev[R] = 0; drop[R] = 1 }
      atl = ((((S == "evidence missing" && sf[R] != "held") ? ev[R] : cnt[R]) + 0 >= L) && !fp); FI = S; if (dk == "" && ((!ruled && S != "its state stands") || hal[R] == 3) && (atl || heldby(R, B) || (R in hal))) FI = "held"
      if (ih && atl && !(R in hal)) { hal[R] = 2; print P "\t" R "\ti" >> HN }   # FP-P4 §8: an inconclusive fault counts as evidence missing; held only at the limit of its own count, recorded then as its halt (line check: never for a hold by another row)
      if (S == "failing") TX = "failing, a " (prod ? "product failure" : "weak test") " — " why(fr, mr) (weak ? sibs(B) : "") earlier(R); else if (S == "evidence missing") TX = S " — " mr; else TX = S
      if (dk != "") TX = S " — its criterion is disputed, " DS[dk] ": " DSW[dk]; else if ((R in hal) && hal[R] == 3) TX = "held — the step stopped — " ((S == "accepted" || S == "passing") ? "it passes at this head, and waits on an answer" : TX); else if ((R in hal) && hal[R] == 1) TX = "held — it did not shrink — " TX; else if (FI == "held") TX = (S == "failing" || S == "evidence missing" || S == "question open") ? "held — " TX : "held — it passes at this head, and waits on an answer"
      FIa[i] = FI; TX0a[i] = TX; TXa[i] = TX ((XA != "") ? " — also: " XA : ""); Sa[i] = S; pa[i] = prod; ua[i] = undo; Ba[i] = B; s0a[i] = s0; se[i] = s0 ((S == "failing" && !index(s0, prod ? "p" : "w")) ? (prod ? "p" : "w") : ""); fs[i] = (S == "failing" && (PH != H || (R in was) || (pf[R] != "failing" && pf[R] != "held"))); mv = (S == "failing" && ((prod && !index(s0, "p") && ((R in was) || (R in ls))) || (R in DSB))); if (S == "failing" && !mv) { nn++; rs[i] = 1 } }
    if (PH != "" && PH != H && nw && nn && nn >= nw) for (i = 1; i <= n; i++) if (rs[i] && !(r[i] in hal)) { hal[r[i]] = 1; print P "\t" r[i] >> HN; FIa[i] = "held"; sub(/^held — /, "", TXa[i]); TXa[i] = TX0a[i] = "held — it did not shrink — " TXa[i] }
    for (i = 1; i <= n; i++) { R = r[i]; B = Ba[i]; FI = FIa[i]; TX = TXa[i]; T0 = TX0a[i]; S = Sa[i]; prod = pa[i]; undo = ua[i]
      if (FI == "failing" && prod) SP = 1; if (FI == "held" && S == "failing" && prod) SP = 1
      if (FI !~ /^(accepted|accepted by ruling|owed|known limit|passing|its state stands)$/) NOT = 1
      print R "\t" B "\t" FI "\t" S "\t" ((i in kp) ? kp[i] : f[i]) "\t" TX "\t" undo "\t" t[i] "\t" se[i] "\t" fs[i] "\t" s0a[i] > RO
      LN[i] = R " " TX; JB[i] = (R != B) ? B : ""; if (R != B && FI !~ /^(accepted|accepted by ruling|owed|known limit|passing|its state stands)$/) JN[B] = 1
      f2 = RD "/" R ".txt"; o = 0; dup = 0; split("", PR); while ((getline l < f2) > 0) { split(l, a, "\t"); o = (a[3] != "answered"); if (!o) split("", PR); else if (a[3] == "evidence missing" && a[2] != H) PR[plain(a[4])] = 1; if (a[2] == H && a[4] == T0) dup = 1 } close(f2)
      if (S == "evidence missing" && plain(T0) != "" && (plain(T0) in PR)) AG[++nag] = R   # part K: the same proof missing at a second head
      if ((S == "failing" || S == "evidence missing") && !dup) { print NOWT "\t" H "\t" S "\t" T0 >> f2; close(f2) } else if ((S == "accepted" || S == "passing" || S == "owed") && o) { print NOWT "\t" H "\tanswered" >> f2; close(f2) } }
    # FB-3 A1.4 (GitHub manual): the review is ViD own, once; RVF, for --dry, says the decision lacks it alone. A `test it` line of its sort asks an added test, once
    if (MAN != "") { if (KD != "reached" && FW == "") { if (gg != "read") SL = "review missing — " ((NONE != "") ? "no merged pull request names this ticket" : (gg == "refused") ? "ViD\047s own review could not be read, " ggid : "ViD\047s own review of this ticket is not made yet"); else if (ol && gs != "read") SL = "review missing — the lines ViD\047s own review left open are not sorted yet" } }
    else if (KD != "reached" && FW == "") { if (gg != "read") SL = "sort evidence missing — " ((gg == "refused") ? "grade report refused, " ggid : "no grade report"); else if (ol && gs != "read") SL = "sort evidence missing — " ((gs == "refused") ? "sort report refused, " gid : "no sort report"); if (SL != "") NOT = 1 } if (BL != "" || n == 0) NOT = 1
    if ((RQH != "" && nrc) || nrd) NOT = 1   # the requests hold this one decision (TS-2 F: in both modes)
    if (ARQ != "") NOT = 1   # PD-7: a question unanswered holds the merge, by ticket
    if (DMS != "") NOT = 1   # 0.26.10.29.5 (DP-1 R8): a description with no Decisions section: a line of the ticket, against no row
    while ((getline l < DMF) > 0) { DML[++ndm] = l; if (DMT == "" && TRU == "") NOT = 1 }   # GM-4 E2: a unit merged under the ticket with no section, a line each
    if (MAN != "" && SL != "") { if (NOT) SL = ""; else { if (NONE == "") print "review" > RVF; NOT = 1 } }   # not yet for another reason: no review is asked
    for (i = 1; i <= nlt; i++) { k = LTR[i] ":" LTP[i]; LU[i] = lmiss(i); if (LU[i] == "") print k > LSF; else if (!(k in LA) || (LA[k] == H && LPH != "")) { LHO[i] = 1; print k > LHF; NOT = 1 } }   # part K: an item not shown holds one decision; after the line above, so that the review is made beside it, and its requests asked with it
    printf "vid: decision %s\nticket: %s\n", HEAD, (NOT ? "not yet" : "accepted") > CO
    for (i = 1; i <= n; i++) { print LN[i] >> CO; if (JB[i] != "" && JB[i + 1] != JB[i]) print JB[i] " " ((JB[i] in JN) ? "not accepted, by a transition above" : "accepted") >> CO }
    for (i = 1; i <= nag; i++) print "again " AG[i] " — can this be shown here at all?" >> CO
    for (i = 1; i <= neg; i++) print eg[i] >> CO
    if (KD != "skeleton" && (nsp || (SPH + 0 && NASK + 0 < split(DECL, w, " ")))) { AL = DECL; nd = split(SE, w, " "); for (j = 1; j <= nd; j++) if (index(" " DECL " ", " " w[j] " ") == 0) AL = AL (AL == "" ? "" : " ") w[j]; print "split — every engine is now asked: " AL >> CO }
    if (an >= 5 && (AH == "" || AH == H)) { print "analyst due — " ae ", " an " cases could not run over " ak " runs" >> CO; if (AH == "") print N "\t" H > ANF }
    if (SL != "") print SL >> CO; naq = split(ARQ, aq, " "); for (j = 1; j <= naq; j++) print "question open — " aq[j] ": its answer waits" >> CO; if (DMS != "") print "decisions missing — the pull request\047s description has no Decisions section, nor Decisions: none" >> CO; if (TRU == "") for (i = 1; i <= ndm; i++) print DML[i] >> CO; for (i = 1; i <= nrq; i++) { split(RQL[i], x, " "); if ((x[1] in DQ) ? DQ[x[1]] == "hold" : RQH != "") { print "request " RQL[i] >> CO; rqp = 1 } } for (i = 1; i <= nlt; i++) if (i in LHO) { w0 = lname(LTR[i], LU[i]); sub(/^no /, "a ", w0); print "request " LTR[i] " " LU[i] " — to be shown by this ticket: " w0 ", passed at this head" >> CO; rqp = 1 } if (rqp) { print "requests open — each request above asks for one added test, this once: a later ask is not held by it" >> CO } if (NOT && TRU == "") for (i = 1; i <= nsk; i++) print "report left out — vid-results/" SKL[i] >> CO; if (NOT && TRU == "") for (i = 1; i <= nrf; i++) if (!(RFI[i] in SKI) && (!RFT[i] || (RFI[i] in TKU))) { SKI[RFI[i]] = 1; print "report left out — vid-results/" RFI[i] ": " RFW[i] "; put that right and send the report again as its next attempt" >> CO } if (SP) print "Fix the whole harm, not the instance named: name what must not happen, find every other way to it, and fix those too." >> CO
    # a decision after that of the requests: a requested row none of whose cases at this commit is new since the evidence at their commit
    if ((RQO RQA != "" && nrc) || nrq > nrc + nrd) printf "%s", notmet() >> CO
    printf "%s", notshown() >> CO
    for (i = 1; i <= n0; i++) { split(c0[i], x, " "); if (!(x[1] in drop)) print c0[i] > CN } for (i = 1; i <= na; i++) { split(ad[i], x, " "); if (!(x[1] in drop)) print ad[i] >> CN } close(CN)
    for (k in drop) print k > DR }'
# GM-4 E4: umap, each line of .vid/decide/unit-merges with its ticket: `<p> TAB <ticket or -> TAB <head> TAB <merge>`. Its ticket is
# the published ticket its ticket line names, or the one whose sub-issue tree, in the read's sub lines, holds the issue it names
# GM-4 E9: --withdrawn keeps a withdrawn ticket as the unit's (the later work a candidate holds, close.sh laterw); `decide.sh umap
# [--withdrawn]` prints these lines and writes nothing under .vid/decide but its own scratch
umap() { _rd=.vid/round/read; [ -f "$_rd" ] || _rd=/dev/null; awk -F'\t' -v L=.vid/tw/log -v KW="${1:-}" 'BEGIN { while ((getline l < L) > 0) { split(l, x, " "); if (x[1] == "published") P[x[2]] = 1; else if (x[1] == "withdrawn" && KW != "--withdrawn") delete P[x[2]] } }
    FILENAME == ARGV[1] { if ($1 == "sub") S[$4] = $2; next } { t = $2; if (!(t in P)) t = (t in S) ? S[t] : "-"; print $1 "\t" t "\t" $3 "\t" $4 }' "$_rd" "$D/unit-merges"; }
# DR-8.3 (ENGINEERS-WATCH): units, each unit mapped to its ticket, `<unit> TAB <ticket>`: a pull request the read names open or merged with
# its ticket line, a sub-issue under a ticket in the read's sub lines, a merge on record (merges), a unit's merge (umap)
units() { _ur=.vid/round/read; [ -f "$_ur" ] || _ur=/dev/null
  awk -F'\t' '($1 == "open" || $1 == "merged") && $3 ~ /^[0-9]+$/ { print $2 "\t" $3 } $1 == "sub" { print $4 "\t" $2 }' "$_ur"
  awk -F'\t' '$1 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/ { print $1 "\t" $2 }' "$D/merges" 2>/dev/null || :
  [ ! -s "$D/unit-merges" ] || umap | awk -F'\t' '$2 ~ /^[0-9]+$/ { print $1 "\t" $2 }'; }
# arq <ticket>: the keys of the queue's records (.vid/decide/queue/questions, answers) of an unanswered question, but a disputed criterion's, which
# holds its row (dsp_), keyed on the ticket or a unit mapped to it, open or merged; the records outlive the comment, so a deleted question holds until it is answered
arq() { units > "$T/un" || :; awk -F'\t' -v n="$1" -v A="$D/queue/answers" "$CRITF"'BEGIN { M[n] = 1; while ((getline l < A) > 0) { split(l, x, "\t"); X[x[2]] = 1 } }
    FILENAME == ARGV[1] { if ($2 == n) M[$1] = 1; next }
    ($2 in M) && !crit($3) && $4 != "answered" && !(("question:" $1) in X) { k = k (k == "" ? "" : " ") $1 } END { print k }' "$T/un" "$D/queue/questions" 2>/dev/null || :; }
# dsp_ (the testing strategy, part O): $T/dsp, `<row> TAB <n>:<k> TAB read|asked|loosen` for each disputed criterion of the ticket whose answer, or whose new
# words, are not there yet (lib.sh disputes; keyed on the ticket or a unit of it, as arq), a line of its one grade among them; $T/dq, for each request of
# its evidence that a criterion which stands made of such a line, `<row> TAB <the head12 that asked it, or hold> TAB <the evidence there>`: each holds one decision
dsp_() { disputes > "$T/dp"
  ! grep -q '^disputed: ' "$E" || [ -n "$DRY" ] || { sh "$HERE/queue.sh" graded "$N" "$E" && disputes > "$T/dp"; } || exit 1
  if [ -s "$T/dp" ]; then units > "$T/un" || :; awk -F'\t' -v n="$N" 'BEGIN { M[n] = 1 } FILENAME == ARGV[1] { if ($2 == n) M[$1] = 1; next } ($1 in M) && $3 ~ /^(read|asked|loosen)$/ { print $2 "\t" $4 "\t" $3 }' "$T/un" "$T/dp" > "$T/dsp"; else : > "$T/dsp"; fi
  # landed, and its amendment not posted yet: its new words are not in the ticket yet (GitHub auto)
  ! grep -q ' stays=' .vid/tw/log 2>/dev/null || awk -v n="$N" "$LANDF"'BEGIN { F = ".vid/tw/log"; landf(n, F, S); while ((getline l < F) > 0) if (l ~ /^landed .* stays=/) { split(l, x, " "); y = l; sub(/^.* stays=/, "", y); sub(/ .*/, "", y); k = split(y, a, ","); for (i = 1; i <= k; i++) D[a[i]] = x[2] }
      for (r in S) if (S[r] == "wait" && (r in D)) print r, D[r] }' | while read -r _r _d; do printf '%s\t%s\tloosen\n' "$_r" "$(sed -n 's/^question://p' "$D/drafts/$_d/for" | head -n 1)"; done >> "$T/dsp"; }
dq_() { : > "$T/dq"; sed -n 's/^request: \([^ ]*\) .* — the criterion stands, \([^ ]*\)$/\1 \2/p' "$1" | while read -r _r _k; do _h=$(awk -F'\t' -v r="$_r" -v k="$_k" '$1 == r && $3 == k { h = $2 } END { print h }' "$D/requested-dispute-$N" 2>/dev/null || :)
    if [ -z "$_h" ] || { [ "$_h" = "$H" ] && grep -q "^request $_r " "$D/posted-$KP-$H" 2>/dev/null; }; then printf '%s\thold\t-\t%s\n' "$_r" "$_k"; else printf '%s\t%s\t%s\n' "$_r" "$_h" "$([ "$_h" = "$H" ] || rqo_ "$_h")"; fi; done > "$T/dq"; }
# askw_ (amendment 1, P): the posted decision's word for .vid/decide/asks: accepted; proof, refused for missing proof alone (each row not
# accepted evidence missing, no open question under its ` — also: `, or the sort missing, and no line of the ticket holding it for anything
# else, a step's stop among them); other
askw_() { awk -F'\t' 'FILENAME == ARGV[1] { if ($3 ~ /^(accepted|accepted by ruling|owed|known limit|passing|its state stands)$/) next; if ($4 == "evidence missing" && $6 !~ /^held — the step stopped/ && !index(substr($6, index($6 " — also: ", " — also: ")), "question open")) e = 1; else o = 1; next }
    FNR == 2 { y = ($0 == "ticket: not yet") } /^sort evidence missing — / { e = 1 } (/^request / && !/^request not met — /) || /^(requests open|(architecture )?question open|decisions missing|no Decisions section|review missing|stopped) — / { o = 1 }
    END { print !y ? "accepted" : (e && !o) ? "proof" : "other" }' "$T/ro" "$T/co"; }
# dry_: what --dry says would keep the decision `not yet`, but the review and the Decisions sections, said before it: the table's rows, a reason
# cut to its own words (no hint, sibling or earlier failure), then the ticket's own lines
dry_() { awk -F'\t' '$3 !~ /^(accepted|accepted by ruling|owed|known limit|passing|its state stands)$/ { w = $6; gsub(/ \(a test is found by[^)]*\)/, "", w); sub(/ — (siblings|earlier|also): .*$/, "", w); print "not accepted " $1 ": " w }' "$T/ro"
  grep -E '^(request [A-Z]|(architecture )?question open — |review missing — no merged )' "$T/co" || :; }
# conv_ (a step's convergence): after the decision's table, never --dry. The trend line, at every decision; .vid/decide/trend, one line a
# ticket and head, `<ticket> TAB <KP> TAB <head12> TAB <k> TAB <a> TAB <n> TAB <accepted base rows,|-> TAB <B> TAB <rulings read>`, k the
# ticket's heads decided, a of n base rows accepted, B the budget: 4, raised by each `more <N>` ruled on its rows since the line before to
# the k it was ruled at plus N, and past a stop's k. A `not yet` with a row in the state failing stops at k >= B, or when fewer rows are
# accepted than at the head before with a row reopened (accepted there, failing here): each failing or evidence-missing row a halted
# line `<P> TAB <row> TAB s`, held until a ruling (the table reads s), one line of .vid/decide/stops a stop, `<ticket> TAB <P> TAB <head12>
# TAB <k> TAB <time> TAB <why>`; and `stopped — …` while a row of the ticket is so held
# TS-2 F: at the first decision after the requests' (RQ, the head before it), a row a `request:` line of the evidence names (RQB) is neither
# reopened nor in the fall of the count: the test asked for may well find the fault; so is the row of an item of part K at the decision after the one that asked it
conv_() { touch "$D/trend" "$D/stops"; NR0=$(grep -c . "$D/rulings" || true); RQB=$({ [ -z "$RQ" ] || sed -n 's/^request: \([^ ]*\) .*/\1/p' "$E" | sed "s/-T[0-9]*\$//; s/\$/@$RQ/"; sed "s/:.*$TAB/@/" "$D/requested-later-$N" 2>/dev/null || :; cut -f1,2 "$D/requested-dispute-$N" 2>/dev/null | sed "s/-T[0-9]*$TAB/$TAB/; s/$TAB/@/" 2>/dev/null || :; } | tr '\n' ' ')
  awk -F'\t' -v OFS='\t' -v N="$N" -v P="$P" -v KP="$KP" -v H="$H" -v W="$W" -v NR0="$NR0" -v TF="$D/trend" -v SF="$D/stops" -v UF="$D/rulings" -v HF="$D/halted" -v CO="$T/co" \
    -v RO2="$T/ro2" -v CO2="$T/co2" -v TR2="$T/tr2" -v HN="$T/hn" -v SN="$T/sn" -v RQB=" $RQB" '
    BEGIN { A["accepted"] = A["accepted by ruling"] = A["owed"] = A["known limit"] = A["passing"] = A["its state stands"] = 1
      printf "" > RO2; while ((getline l < TF) > 0) { split(l, x, "\t"); if (x[1] != N) continue; nt++; tl[nt] = l; if (x[3] == H) { me = l; mk = x[4] } }
      while ((getline l < SF) > 0) { split(l, x, "\t"); if (x[1] != N) continue; sp[x[2]] = 1; sP = x[2]; sk = x[4] + 0; sw = x[6]; if (x[3] == H) sat = 1 }
      while ((getline l < CO) > 0) cl[++nc] = l }
    { r[++n] = $0; B0 = $2; if (!(B0 in seen)) { seen[B0] = 1; bo[++nb] = B0 } if (!($3 in A)) na[B0] = 1; if ($4 == "failing") { fl[B0] = 1; anyf = 1 } }
    END { a = 0; acc = ""; for (i = 1; i <= nb; i++) if (!(bo[i] in na)) { a++; acc = acc (acc == "" ? "" : ",") bo[i] } if (acc == "") acc = "-"
      k = (me != "") ? mk + 0 : nt + 1; for (j = 1; j <= nt; j++) { split(tl[j], x, "\t"); if (x[4] + 0 < k && x[4] + 0 > pk) { pk = x[4] + 0; pl = tl[j] } } j = 0; split((me != "") ? me : pl, b, "\t"); Bd = (b[8] != "") ? b[8] + 0 : 4; rs = b[9] + 0; kr = (me != "") ? k : k - 1
      while ((getline l < UF) > 0) { if (++j <= rs) continue; split(l, x, "\t"); bb = x[2]; sub(/-T[0-9]+$/, "", bb); if (x[3] == "more" && (bb in seen) && kr + x[4] > Bd) Bd = kr + x[4] }
      if (sk && sk + 1 > Bd) Bd = sk + 1
      split(pl, q, "\t"); ap = q[5]; rp = ""; if (pl != "") { m = split(q[7], pa, ","); for (j = 1; j <= m; j++) if (index(RQB, " " pa[j] "@" q[3] " ")) { if (pa[j] in na) ar++ } else if ((pa[j] in fl)) rp = rp (rp == "" ? "" : ", ") pa[j] }
      while ((getline l < HF) > 0) { split(l, x, "\t"); bb = x[2]; sub(/-T[0-9]+$/, "", bb); if (x[3] == "s" && (x[1] in sp) && (bb in seen)) { pend = 1; hs[x[2]] = 1 } }
      st = 0; if (index(cl[2], "not yet") && anyf && !sat) { if (k >= Bd) { st = 1; why = "the budget is spent, " k " of " Bd } else if (pl != "" && a + ar < ap + 0 && rp != "") { st = 1; why = "it went backwards, " a " of " nb " accepted, " ap " before" } }
      if (st && !pend) { print N, P, H, k, W, why > SN; sk = k; sw = why; sP = P }
      for (i = 1; i <= n; i++) { split(r[i], f, "\t"); if (st && (f[4] == "failing" || f[4] == "evidence missing") && !(f[1] in hs)) { print ((sP != "") ? sP : P), f[1], "s" >> HN; t = f[6]; sub(/^held — (it did not shrink — )?/, "", t)
          f[3] = "held"; f[6] = "held — the step stopped — " t; NL[f[1]] = f[1] " " f[6]; o = f[1]; for (j = 2; j <= 11; j++) o = o OFS f[j]; r[i] = o; pend = 1 } print r[i] > RO2 }
      for (i = 1; i <= nc; i++) { split(cl[i], w, " "); print ((i > 2 && (w[1] in NL)) ? NL[w[1]] : cl[i]) > CO2 }
      print "trend — " k " of " Bd " decisions: " a " of " nb + 0 " rows accepted" ((pl != "") ? ", " ap " at " q[3] : "") ((rp != "") ? "; reopened: " rp : "") > CO2
      if (pend) print "stopped — " sw ": each row not accepted waits on the owner\047s ruling" > CO2
      close(TF); while ((getline l < TF) > 0) { split(l, x, "\t"); if (x[1] == N && x[3] == H) { if (!dn) print N, KP, H, k, a, nb, acc, Bd, NR0 > TR2; dn = 1 } else print l > TR2 }
      if (!dn) print N, KP, H, k, a, nb, acc, Bd, NR0 > TR2 }' "$T/ro" || exit 1
  cp "$T/ro2" "$T/ro" && cp "$T/co2" "$T/co" && put "$D/trend" < "$T/tr2" || exit 1; [ ! -s "$T/sn" ] || cat "$T/sn" >> "$D/stops"; }
# call-cost part 8 (§8.2): ar_ <ask-reads' reads…>, the ask's reads in one github.sh process (ask-reads), into $VID_ASK_READS when the
# caller names a folder (round.sh, one ask: its decide, --dry and --post read once), else this process's own; kept there under the reads
# asked (key), so a later decide of the same ask reads nothing again. No read asked, no process. arget_ <body-<pr>|blocked>: one read's
# output, or its words on stderr and exit 1 (a process that failed whole fails each)
ar_() { AR=$T/ar; [ -z "${VID_ASK_READS:-}" ] || AR=$VID_ASK_READS; [ $# -gt 0 ] || return 0; _ak="$*"; [ "$(cat "$AR/key" 2>/dev/null)" != "$_ak" ] || return 0
  rm -rf "$AR"; mkdir -p "$AR" || exit 1; if ! sh "$HERE/github.sh" ask-reads "$AR" "$@" > /dev/null 2> "$T/are"; then
    while [ $# -gt 0 ]; do case $1 in body) put "$AR/fail-body-$2" < "$T/are"; shift 2 ;; blocked) put "$AR/fail-blocked" < "$T/are"; shift 3 ;; *) shift ;; esac; done; else cat "$T/are" >&2; fi
  printf '%s\n' "$_ak" > "$AR/key"; }
arget_() { if [ -f "$AR/fail-$1" ]; then cat "$AR/fail-$1" >&2; return 1; fi; cat "$AR/$1" 2>/dev/null; }
# TS-2 F: rq_, RQ the commit12 whose decision asked the ticket's requests; none when that was in the other GitHub mode, whose requests are
# another review's. rqo_ <commit12>: the ticket's evidence there, on this pull request or on an earlier one of its own.
# rqold_ (GitHub auto): no request on record, and a ViD before this one decided the ticket with this very sort read: at an earlier head, whose
# evidence names the sort and no request, or at this head, by a decision with neither the requests nor the sort missing. Its lines went the way
# they went then, so nothing is held for them
rq_() { RQ=$(cat "$D/requested-step-$N" 2>/dev/null || true); case $KP in step-*) _f=$D/$KP-$RQ.txt ;; *) for _f in "$D"/pr-*-"$RQ".txt; do break; done ;; esac; [ -f "$_f" ] || RQ=''; }
rqo_() { for _f in ".vid/results/$KP-$1.txt" .vid/results/*-"$1".txt; do [ ! -f "$_f" ] || ! sed -n '1p' "$_f" | grep -q "^ticket $N, " || { echo "$_f"; return 0; }; done; }
rqold_() { if [ -f "$D/$KP-$H.txt" ]; then ! grep -q '^requests open\|^sort evidence missing' "$D/$KP-$H.txt" || return 1; return 0; fi; [ -f "$D/trend" ] || return 1
  awk -F'\t' -v n="$N" -v h="$H" -v s="$(grep '^report sort .* read$' "$E" | head -n 1)" 's != "" && $1 == n && $3 != h { f = ".vid/results/" $2 "-" $3 ".txt"; a = q = 0; while ((getline l < f) > 0) { if (l == s) a = 1; else if (index(l, "request: ") == 1) q = 1 } close(f); if (a && !q) x = 1 } END { exit !x }' "$D/trend"; }
cmd_decide() { N=''; P=''; HD=''; POST=''; AT=''; DRY=''; while [ $# -gt 0 ]; do case $1 in --post) POST=1; shift ;; --dry) DRY=1; shift ;; --ticket) N=$2; shift 2 ;; --pr) P=$2; shift 2 ;; --head) HD=$2; shift 2 ;; --at) AT=$2; shift 2 ;; *) die "unknown $1" ;; esac; done
  if [ -n "$AT" ]; then [ -n "$N" ] && [ -z "$P$HD" ] || die 'usage — sh checks/decide.sh decide --ticket <n> --at <commit> [--post]'; HD=$AT; P=step-$N; KP=step-$N
  else [ -n "$N" ] && [ -n "$P" ] && [ -n "$HD" ] && [ -z "$DRY" ] || die 'usage — sh checks/decide.sh decide --ticket <n> --pr <p> --head <commit> [--post] | --ticket <n> --at <commit> [--post]'; KP=pr-$P; fi
  H=$(printf %s "$HD" | cut -c1-12); E=.vid/results/$KP-$H.txt; [ -f "$E" ] || ref "no evidence file at $E: read the reports first"
  F=.vid/tw/out/issue-$N.md; [ -f "$F" ] || die "no published ticket at $F"; KD=$(sed -n 's/^- kind: //p' "$F" | head -n 1); FW=$(sed -n 's/^- follows: //p' "$F" | head -n 1)   # FW: a follow-up's (0.26.10.28.10, R1)
  # 0.26.10.29.5 (DP-1 R8): the description read as the blocked label is, through github.sh; no Decisions section (decisions.sh section's
  # one reader: neither `Decisions: none` nor a `Decisions:` line with a `- ` line under it) makes the ticket not yet, beside every other line
  # FB-5 B1.4 (GitHub manual): PA, the step's own pull request whose ask stands at this head (round.sh's pr-asks): its description is read too, the
  # reply goes on it, and with the ticket closed in the read the label is read as GitHub auto reads one
  PA=''; [ -z "$AT" ] || ! manual || PA=$(awk -F'\t' -v n="$N" -v c="$HD" '$2 == n && $3 == c { p = $1 } END { if (p != "") print p }' "$D/pr-asks" 2>/dev/null || true)
  # call-cost part 8 (§8.2): the ask's reads (the descriptions, the blocked label) in one github.sh process, ask-reads (ar_), each then
  # taken in today's order with today's refusal (arget_)
  DMS=''; : > "$T/dms"; if [ -z "$AT" ]; then ar_ body "$P" blocked "$N" "$P"; arget_ "body-$P" > "$T/body" || die 'the description could not be read'; sh "$HERE/decisions.sh" section "$T/body" > "$T/ds" || die "the description's Decisions section could not be read"; [ "$(head -n 1 "$T/ds")" != missing ] || DMS=1
    BL=$(arget_ blocked) || die 'the labels could not be read'
  else   # GM-4 E2: each unit merged under the ticket at or before the commit, its description read again now; the label on the ticket alone
    { [ -z "$PA" ] || printf '%s\t%s\t-\t%s\n' "$PA" "$N" "$HD"; [ ! -s "$D/unit-merges" ] || umap | awk -F'\t' -v p="$PA" '$1 != p'; } | while IFS=$TAB read -r up ut uh um; do [ "$ut" = "$N" ] && [ "$um" != - ] || continue
      git --git-dir=.vid/code merge-base --is-ancestor "$um" "$HD" 2>/dev/null || continue; echo "$up"; done > "$T/ups"
    # FB-6 A1.2: a closed ticket's line in the read (github.sh round-read) is no open issue's, so its own pull request's label holds it as before
    ABL=''; [ -z "$PA" ] || [ ! -f .vid/round/read ] || { awk -F'\t' -v n="$N" '$1 == "issue" && $2 == n { f = 1 } END { exit !f }' .vid/round/read && ! gclosed "$N"; } || ABL=1
    ar_ $(sed 's/^/body /' "$T/ups") ${ABL:+blocked "$N" "$PA"}
    # a description that cannot be read is said and ends the units' reads, the decision going on, as when they were read in the pipe's own shell
    while read -r up; do arget_ "body-$up" > "$T/ub" || { ( die "the description of pull request $up could not be read" ); break; }
      sh "$HERE/decisions.sh" section "$T/ub" > "$T/ds" || { ( die "the Decisions section of pull request $up's description could not be read" ); break; }
      [ "$(head -n 1 "$T/ds")" != missing ] || echo "no Decisions section — #$up" >> "$T/dms"; done < "$T/ups"
    [ -f .vid/round/read ] || die "no read of this call (.vid/round/read): the ticket's labels come from it"
    BL=$(awk -F'\t' -v n="$N" -v px="$(skey labels-prefix)" "$BLKL"'$1 == "issue" && $2 == n && blkl($3, px) != "" { print "blocked"; exit }' .vid/round/read)
    [ -z "$ABL" ] || BL=$(arget_ blocked) || die 'the labels could not be read'; fi
  # FB-3 A1 (GitHub manual): MAN; DMT, the ticket as published asks for no Decisions section, so a unit without one is told and holds nothing;
  # NONE, the review found no merged pull request of the ticket (review.sh prepare's none-step-<n>, at this commit); RQH, the review's requests hold this decision:
  # never posted yet, or posted at this commit and no ask since (round.sh accept drops posted- at an ask); rows/ a copy for --dry
  # FB-5 B1.8: TRU, the team's own rules on record (team-rules): the two lines about form alone leave the decision, and the section holds nothing;
  # the owner is told them by round.sh's lacks line, from --dry and the evidence
  MAN=''; DMT=''; NONE=''; RQH=''; rq_; RQO=''; RQA=''; TRU=''; RDD=$D/rows; : > "$T/rv"; if [ -n "$AT" ] && manual; then MAN=1; TRU=$(skey team-rules); grep -q '^Decisions: ' "$F" || DMT=1; [ "$(cat "$D/review/none-step-$N" 2>/dev/null || true)" != "$HD" ] || NONE=1; fi
  # RQO: the evidence at the requests' commit, for a decision at a later one, so a requested test not added is said; RQA, in GitHub auto, the
  # requests' own head asked again, which holds no added test
  if [ -z "$RQ" ]; then RQH=1; [ -n "$MAN" ] || ! rqold_ || RQH=''; elif [ "$RQ" != "$H" ]; then RQO=$(rqo_ "$RQ"); elif grep -q '^requests open — ' "$D/posted-$KP-$H" 2>/dev/null; then RQH=1; else RQA=1; fi
  LPH=''; ! grep -q '^requests open — ' "$D/posted-$KP-$H" 2>/dev/null || LPH=1; : > "$T/ls"; : > "$T/lh"   # part K: read again at the head of that decision, with no ask since, an item still holds
  [ -z "$DRY" ] || { cp -R "$D/rows" "$T/rows" && RDD=$T/rows; } || exit 1
  items "$F" > "$T/items"; : > "$T/new" ; : > "$T/dr"; : > "$T/ro"; : > "$T/co"; : > "$T/hn"; : > "$T/hx"; PH=$(cut -c1-12 "$D/last-$KP" 2>/dev/null || true)
  DECL=$(sed -n 's/^engines \([^|]*\)|.*/\1/p' .vid/tw/handed 2>/dev/null | tail -n 1 | sed 's/ *$//'); SPH=$(grep -c '^engine-split ' .vid/tw/handed 2>/dev/null || true); : > "$T/sp"; : > "$T/an"
  NASK=$(awk '/^## / { s = substr($0, 4); next } s == "Engines" && /^- (primary|also): / { n++ } END { print n + 0 }' "$F"); AH=$(awk -F'\t' -v n="$N" '$1 == n { print $2; exit }' "$D/analyst")
  # GM-4 E3: in GitHub manual nothing is dropped for a landing; the results reader's one list (results.sh amends) leaves out what does not count
  : > "$T/stale"; manual || [ ! -f .vid/tw/log ] ||  awk -v n="$N" "$LANDF"'BEGIN { landf(n, ".vid/tw/log", S); for (r in S) if (S[r] == "gone") print r }' > "$T/stale"   # R4 (v0.26.10.25.5): no evidence from a ticket published before a landing, by the log's order
  sh "$HERE/close.sh" owned > "$T/ow" 2>/dev/null || : > "$T/ow"; OWN=" $(sed -n 's/^- rows: //p' "$F" | head -n 1) "
  # GM-4 E3 (GitHub manual): the tests the newest amendment naming them (added= or restated=) made after the decision before (PH's), so
  # nothing that decision proved is carried past the amendment; in GitHub auto, a loosened criterion that stays in its ticket (lib.sh landf)
  : > "$T/noc"; if [ -n "$PH" ] && [ -f .vid/tw/log ]; then PW=$(awk -F'\t' -v p="$P" -v h="$PH" '$2 == p && $3 == h { t = $1 } END { print t }' "$D/log")
    [ -z "$PW" ] || manual || awk -v n="$N" -v w="$PW" "$LANDF"'BEGIN { landf(n, ".vid/tw/log", S); for (r in S) if (S[r] != "gone" && S[r] > w) print r }' > "$T/noc"   # wait sorts after any time
    [ -z "$PW" ] || ! manual || awk -v n="$N" -v w="$PW" '$1 == "amended" && $2 == n { a = ""; for (i = 3; i <= NF; i++) if ($i ~ /^at=/) a = substr($i, 4); if (a <= w) next; for (i = 3; i <= NF; i++) if ($i ~ /^(added|restated)=/) { m = split(substr($i, index($i, "=") + 1), q, ","); for (j = 1; j <= m; j++) if (q[j] != "" && q[j] != "-") print q[j] } }' .vid/tw/log > "$T/noc"; fi
  dsp_; dq_ "$E"
  W=$(now); awk -v N="$N" -v P="$P" -v KP="$KP" -v NCF="$T/noc" -v DMF="$T/dms" -v MAN="$MAN" -v DMT="$DMT" -v TRU="$TRU" -v NONE="$NONE" -v RQH="$RQH" -v RQO="$RQO" -v RQA="$RQA" -v RQC="$RQ" -v LAF="$D/requested-later-$N" -v LPH="$LPH" -v LSF="$T/ls" -v LHF="$T/lh" -v RVF="$T/rv" -v H="$H" -v KD="$KD" -v FW="$FW" -v BL="$BL" -v DMS="$DMS" -v DECL="$DECL" -v SPH="$SPH" -v NASK="$NASK" -v AH="$AH" -v SPF="$T/sp" -v ANF="$T/an" -v NOWT="$W" -v RD="$RDD" -v CF="$D/counts" -v LF="$D/limits" -v UF="$D/rulings" -v IF="$T/items" -v SF="$D/state" -v PF="$D/$KP-$PH.rows" -v PH="$PH" -v HF="$D/halted" -v STP="$D/stops" -v OWF="$T/ow" -v STF="$T/stale" -v HN="$T/hn" -v HX="$T/hx" -v CO="$T/co" -v RO="$T/ro" -v CN="$T/new" -v DR="$T/dr" -v DSF="$T/dsp" -v DQF="$T/dq" -v ARQ="$(arq "$N")" "$DE" "$E"; [ -z "$DRY" ] || { cat "$T/rv" "$T/dms"; dry_; return 0; }; : > "$T/sn"; conv_
  while read -r _k; do sh "$HERE/plan.sh" later shown "$_k" "$KP-$H" < /dev/null > /dev/null || die "$_k is shown at $H, and .vid/plan/later could not say so"; done < "$T/ls"
  if [ -n "$MAN" ] && [ -z "$PA" ] && [ "$(sed -n 2p "$T/co")" = 'ticket: not yet' ] && gclosed "$N"; then echo "$CLOSEDL" >> "$T/co"; fi; cat "$T/hn" >> "$D/halted"; cat "$T/an" >> "$D/analyst"
  grep -E '^(again|kept): ' "$E" >> "$T/co" || :   # the head report's own words on how its tests ran: no verdict changes by them
  sed -n "s/^left$TAB\([0-9][0-9]*\)$/\1/p" "$E" | awk '{ print "left to the closes — " $1 " older test" ($1 == 1 ? "" : "s") ", not run at this ticket" }' >> "$T/co"   # docs/specs/STEP-TESTS-SPEC.md, §6: the last line
  [ ! -s "$T/hx" ] || { awk -F'\t' 'FILENAME == ARGV[1] { x[$1] = 1; next } !(($2 in x) && $3 == "i")' "$T/hx" "$D/halted" > "$T/h3" || exit 1; put "$D/halted" < "$T/h3" || exit 1; }   # 0.26.11.1.4 (R3): the released rows' i lines, as rule drops a line
  while IFS=$TAB read -r r e; do mkdir -p .vid/tw; grep -q "^engine-split $r " .vid/tw/handed 2>/dev/null || printf 'engine-split %s | stand-in: %s\n' "$r" "$e" >> .vid/tw/handed; done < "$T/sp"   # R11: once a row, never unwritten
  put "$D/counts" < "$T/new" || exit 1; for r in $(cat "$T/dr"); do grep -v "^$r " "$D/limits" > "$T/l" || true; put "$D/limits" < "$T/l" || exit 1; done
  put "$D/$KP-$H.rows" < "$T/ro" || exit 1; put "$D/$KP-$H.txt" < "$T/co" || exit 1; printf '%s\n' "$(sed -n '1s/^vid: decision //p' "$T/co")" > "$T/lp" || exit 1; put "$D/last-$KP" < "$T/lp" || exit 1
  if [ -z "$PA" ] && [ "$(sed -n 2p "$T/co")" = 'ticket: accepted' ] && ! awk -v n="$N" '$2 == n { f = 1 } END { exit !f }' "$D/accepted-at"; then printf '%s %s %s open=%s at=%s\n' "$P" "$N" "$H" "$(grep -c '^request not met — ' "$T/co" || true)" "$W" >> "$D/accepted-at"; fi   # v0.26.10.26.3 (R2): once a ticket; FB-5 B1.4: a pull request's head's, at its merge (merged)
  { cut -f1,3 "$T/ro" | while IFS=$TAB read -r r s; do printf '%s\t%s\t%s\t%s\t%s\n' "$W" "$P" "$H" "$r" "$s"; done; } >> "$D/log"
  # but no row another close's fix is out for, as the handed record below: its newest decision stays the fix's, which that fix's merge reads (docs/specs/STEP-TESTS-SPEC.md, R8)
  awk -F'\t' -v P="$P" -v H="$H" -v W="$W" -v OF="$T/ow" -v OWN="$OWN" 'BEGIN { while ((getline l < OF) > 0) if (!index(OWN, " " l " ")) X[l] = 1 } FILENAME == ARGV[1] { b = $1; sub(/-T[0-9]+$/, "", b); if (!(b in X)) n[$1] = $3 "\t" $4 "\t" P "\t" H "\t" W; next } !($1 in n) { print } END { for (r in n) print r "\t" n[r] }' "$T/ro" "$D/state" > "$T/s" || exit 1; put "$D/state" < "$T/s" || exit 1
  awk -F'\t' '$7 == 1 { print $1 }' "$T/ro" | while read -r r; do printf '%s\t%s\tundone\ta later head failed it\tdecide\n' "$W" "$r" >> "$D/rulings"; [ "$(word "${r%-T[0-9]*}")" != accepted-by-ruling ] || hset "${r%-T[0-9]*}" failing; done
  # the handed record: a held row at once; a recorded row to failing, and back when accepted again (FB-5 B1.4: at a pull request's head, at its merge); FP-P4 §12 (review r1): a row held on the record with no row or transition held at this head leaves held, failing while one
  # lacks evidence or fails, as a failing one once all pass
  awk -F'\t' '{ s[$2] = s[$2] " " $3 } END { for (b in s) print b "\t" s[b] }' "$T/ro" | while IFS=$TAB read -r b ss; do grep -qxF "$b" "$T/ow" && case $OWN in *" $b "*) false ;; *) true ;; esac && continue; w=$(word "$b"); case $w in ''|held|failing|accepted-by-ruling|known-limit) ;; *) onrec "$b" || echo "$b" >> "$D/record" ;; esac
    case " $ss " in *' held '*) hset "$b" held ;; *' failing '*) [ -z "$w" ] || hset "$b" failing ;; *'evidence missing'*|*'question open'*) [ "$w" != held ] || hset "$b" failing ;;
      *) { [ "$w" = failing ] || [ "$w" = held ]; } && [ -z "$PA" ] || continue; if ! onrec "$b"; then hdrop "$b"; else case $ss in *owed*) [ "$w" = paid ] || hset "$b" owed ;; *) hset "$b" accepted ;; esac; fi ;; esac; done
  if [ -n "$POST" ] && ! cmp -s "$D/posted-$KP-$H" "$T/co"; then
    # FB-5 B1.4: on the pull request asked on; its request lines on the ticket too, the first time they are asked
    if [ -n "$PA" ]; then if { [ -z "$RQ" ] || [ -s "$T/lh" ] || grep -q "${TAB}hold$TAB" "$T/dq"; } && grep '^request ' "$T/co" > "$T/rql"; then sh "$HERE/github.sh" comment "$N" --body-file "$T/rql" > /dev/null || die 'the requests could not be posted on the ticket'; fi; sh "$HERE/github.sh" decide-post "$PA" "$T/co" > /dev/null || die 'the decision could not be posted'
    elif [ -n "$AT" ]; then sh "$HERE/github.sh" comment "$N" --body-file "$T/co" > /dev/null || die 'the decision could not be posted'   # GM-4 E2: on the ticket's issue
    else sh "$HERE/github.sh" decide-post "$P" "$T/co" > /dev/null || die 'the decision could not be posted'; fi; put "$D/posted-$KP-$H" < "$T/co" || exit 1
    printf '%s\t%s\t%s\t%s\t%s\n' "$N" "$KP" "$H" "$W" "$(askw_)" >> "$D/asks"   # amendment 1, P: each decision posted, its word
    [ ! -s "$T/lh" ] || { awk -F'\t' -v OFS='\t' -v h="$H" 'FILENAME == ARGV[1] { K[$0] = 1; print $0, h; next } !($1 in K)' "$T/lh" "$([ -f "$D/requested-later-$N" ] && echo "$D/requested-later-$N" || echo /dev/null)" > "$T/rq" && put "$D/requested-later-$N" < "$T/rq"; } || exit 1
    awk -F'\t' -v OFS='\t' -v h="$H" '$2 == "hold" { print $1, h, $4 }' "$T/dq" > "$T/dn"; [ ! -s "$T/dn" ] || { cat "$D/requested-dispute-$N" "$T/dn" 2>/dev/null | awk '!s[$0]++' > "$T/rq" && put "$D/requested-dispute-$N" < "$T/rq"; } || exit 1   # part O
    ! grep -q '^requests open — ' "$T/co" || ! grep '^request: ' "$E" | grep -qv ' — the criterion stands, [^ ]*$' || [ -z "$RQH" ] || { printf '%s\n' "$H" > "$T/rq" && put "$D/requested-step-$N" < "$T/rq"; } || exit 1; fi   # FB-3 A1.4
  cat "$T/co"; }
# unmet (the header): the evidence read again at the ticket's newest head, then notmet, against the evidence at the requests' commit; a request
# never asked in a decision is compared with the sort's own commit. In GitHub auto the ticket's newest pull request and its newest head, by the decisions and, over them, the round's read
cmd_unmet() { N=''; C=''; while [ $# -ge 2 ]; do case $1 in --ticket) N=$2 ;; --at) C=$2 ;; *) die "unknown $1" ;; esac; shift 2; done
  [ -n "$N" ] && [ -n "$C" ] && [ $# = 0 ] || die 'usage — sh checks/decide.sh unmet --ticket <n> --at <commit>'; P=''
  if manual; then KP=step-$N; else
    P=$(cat "$D/trend" .vid/round/read 2>/dev/null | awk -F'\t' -v n="$N" '{ q = "" } $1 == n && $2 ~ /^pr-/ { q = substr($2, 4); h = $3 } ($1 == "open" || $1 == "merged") && $3 == n { q = $2; h = $4 } q != "" && q + 0 >= p + 0 { p = q; c = h } END { if (p != "") print p "\t" c }') || true
    [ -n "$P" ] || { H=$(printf %.12s "$C"); lopen "$N" | awk -F'\t' -v H="$H" "$NM"' END { printf "%s", notshown() }'; return 0; }; C=${P#*"$TAB"}; P=${P%%"$TAB"*}; KP=pr-$P; fi
  rqread_ "$C" || die "the ticket's reports could not be read"; H=$(sed -n '1s/^.* \([0-9a-f]\{12\}\)[0-9a-f]*$/\1/p' "$T/ue"); cp "$T/ue" "$T/un"
  if ! grep -q '^request: ' "$T/un"; then awk -F'\t' -v H="$H" "$NM"' END { printf "%s", notshown() }' "$T/un"; return 0; fi
  rq_; [ -n "$RQ" ] || RQ=$(sed -n 's/^report sort .*-\([0-9a-f]\{12\}\)-[0-9]* read$/\1/p' "$T/un" | head -n 1); RQA=''; RQO=''
  if [ "$RQ" = "$H" ]; then RQA=1; else RQO=$(rqo_ "$RQ"); [ -n "$RQO" ] && grep -q '^request: ' "$RQO" || { rqread_ "$RQ" && RQO=$T/ue; } || RQA=1; fi
  dq_ "$T/un"; sed "s/${TAB}hold$TAB/${TAB}$H$TAB/" "$T/dq" > "$T/dr" && cp "$T/dr" "$T/dq"   # part O: one never asked in a decision is not met
  awk -F'\t' -v H="$H" -v RQO="$RQO" -v RQA="$RQA" -v RQC="$RQ" -v DQF="$T/dq" "$NM"' /^request: / { RQL[++nrq] = substr($0, 10); next } $1 == "case" && NF == 3 { CSN[$2, $3] = 1; next } NF == 6 { r[++n] = $1 } END { printf "%s%s", notmet(), notshown() }' "$T/un"; }
# lopen <ticket>: the open items of .vid/plan/later the ticket is asked to show (lib.sh's laterof), as the evidence's `later TAB <row> TAB <parts>` lines
lopen() { [ ! -s .vid/plan/later ] || laterof "$1" | sed "s/^[^$TAB]*/later/"; }
# The testing strategy, part O: a confirmed problem no test showed never ends as a comment. unmet_ <ticket> <its decision, pr-<p> or step-<n>>
# <commit12> [outside], at the ticket's acceptance: each request its decision says not met, or still held at a merge, and each open part its step
# was to show (accepted outside ViD, those parts alone: the owner's word settles the others), becomes one line a row of the handed record, `fix
# <row> | no test shows <the failure or case, in the row's own words> | unmet #<ticket> of <its step>, <its sort report>`, kept in
# .vid/decide/unmet by the line's key. The ticket made of such a line, accepted without it too, makes no third: its line there reads `owner`
# (queue.sh, unmet:<row>); met, `met`; accepted outside ViD, `settled`, the owner's word. A row the inventory does not hold, a task's line, makes none
unmet_() { _un=$1; _uk=$2; _uh=$3; _uo=${4:-}; [ -f .vid/tw/log ] && [ -n "$_un" ] || return 0; _ud=$D/unmet; [ -f "$_ud" ] || : > "$T/um0"; [ ! -f "$_ud" ] || cat "$_ud" > "$T/um0"
  _us=$(awk -v n="$_un" '$1 == "published" && $2 == n { s = f = "-"; for (i = 3; i <= NF; i++) if ($i ~ /^step=/) s = substr($i, 6); else if ($i ~ /^fix=/) f = substr($i, 5) } END { print s " " f }' .vid/tw/log); _uf=${_us#* }; _us=${_us%% *}
  { [ -n "$_uo" ] || awk '{ x = $0 } sub(/^request not met — /, "", x) { i = index(x, ": "); w = substr(x, i + 2); x = substr(x, 1, i - 1); sub(/^no test was added since [^ ]* \(/, "", w); sub(/\)$/, "", w); print x "\t" w; next }
      /^request [A-Z]+-[0-9]/ { sub(/^request /, "", x); i = index(x, " — "); print substr(x, 1, i - 1) "\t" substr(x, i + 5) }' "$D/$_uk-$_uh.txt" | awk -F'\t' -v OFS='\t' '{ n = split($1, a, " "); print a[1], (n > 1 ? a[2] : "-"), (n > 1 ? "" : $2) }'
    lopen "$_un" | awk -F'\t' -v OFS='\t' '{ print $2, $3, "" }'; } > "$T/um1"
  invat_ > "$T/umi" 2>/dev/null || :; awk -F'\t' -v OFS='\t' -v INV="$T/umi" 'function tr(x) { gsub(/^[ \t]+|[ \t]+$/, "", x); return x }
    # words, as the writer reads them: a numbered failure or case of the row; all, with p "", its whole `fails if`
    function words(r, p,   n, f, i, x, q, y) { n = split(L[r], f, "|"); if (p ~ /^\[/) { for (i = 2; i <= n; i++) { x = tr(f[i]); if (index(x, "cases:") == 1 && (q = index(x, p))) { x = substr(x, q + length(p)); sub(/;[ \t]*\[[0-9]+\].*/, "", x); return tr(x) } } return "" }
      for (i = 2; i <= n; i++) if (q = index(tolower(f[i]), "fails if")) { x = substr(f[i], q + 8); if (p == "") { sub(/[ \t.]+$/, "", x); return tr(x) } if (!(y = index(x, p))) continue; x = substr(x, y + length(p)); sub(/[;,]?[ \t]*(or |and )?\([0-9]+\).*/, "", x); sub(/[ \t;,.]+$/, "", x); return tr(x) }
      if (p == "") { x = f[6]; sub(/[ \t.]+$/, "", x); return tr(x) } return "" }
    function add(r, p,   t, w) { while (match(p, /\([0-9]+\)|\[[0-9]+\]/)) { t = substr(p, RSTART, RLENGTH); p = substr(p, RSTART + RLENGTH); if ((r, t) in G) continue; w = words(r, t); if (w == "") continue; G[r, t] = 1; N[r] = N[r] t; W[r] = W[r] (W[r] == "" ? "" : " and ") w; h = 1 } }
    BEGIN { while ((getline l < INV) > 0) { split(l, f, "|"); k = tr(f[1]); if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) k = tr(f[2]); if (k ~ /^[A-Z]+-[0-9]+$/ && !(k in L)) L[k] = l } }
    { r = $1; sub(/-T[0-9]+$/, "", r); if (!(r in L)) next; if (!(r in S)) { S[r] = 1; O[++n] = r } if ((r, $2) in I) next; I[r, $2] = 1; P[r] = P[r] (P[r] == "" ? "" : ",") $2; if ($2 == "-") Q[r] = $3; else add(r, $2) }
    END { for (i = 1; i <= n; i++) { r = O[i]; if ((r, "-") in I) { h = 0; x = Q[r]; while (match(x, /(failure|case) [0-9]+/)) { t = substr(x, RSTART, RLENGTH); x = substr(x, RSTART + RLENGTH); y = t; sub(/^[a-z]* /, "", y); add(r, t ~ /^f/ ? "(" y ")" : "[" y "]") } add(r, Q[r]); if (!h) W[r] = W[r] (W[r] == "" ? "" : " and ") words(r, "") }
        print r, P[r], (N[r] == "" ? "-" : N[r]), W[r] } }' "$T/um1" > "$T/um2" || exit 1
  _ur=$(sed -n 's/^report sort \([^ ]*\) read$/\1/p' ".vid/results/$_uk-$_uh.txt" 2>/dev/null | tail -n 1); [ -n "$_ur" ] || _ur=$_uk-$_uh; [ -z "$_uo" ] || _ur='accepted outside ViD'; _uw=$(now)
  # the ticket made of such a line: what it was asked is met, or the owner's
  awk -F'\t' -v OFS='\t' -v k="$_uf" -v w="$_uw" -v o="$_uo" 'FILENAME == ARGV[1] { X[$1] = 1; next } $1 == k && $6 == "fix" { $6 = ($2 in X) ? "owner" : (o != "" && index("," $3 ",", ",-,")) ? "settled" : "met"; $7 = w } { print }' "$T/um2" "$T/um0" > "$T/um3" || exit 1
  while IFS=$TAB read -r _r _p _n _w <&7; do ! awk -F'\t' -v k="$_uf" -v r="$_r" '$1 == k && $2 == r { f = 1 } END { exit !f }' "$T/um3" || continue
    _l="fix $_r | no test shows $_w | unmet #$_un of $_us, $_ur"; _k=$(printf '%s' "$_l" | cksum | cut -d' ' -f1); ! grep -q "^$_k$TAB" "$T/um3" || continue
    mkdir -p .vid/tw; printf '%s | stand-in: decision\n' "$_l" >> .vid/tw/handed; printf '%s\t%s\t%s\t%s\t%s\tfix\t%s\t%s\n' "$_k" "$_r" "$_p" "$_n" "$_un" "$_uw" "$_w" >> "$T/um3"; done 7< "$T/um2"
  [ ! -s "$T/um3" ] || put "$_ud" < "$T/um3" || exit 1; }
rqread_() { if [ -n "$P" ]; then set -- --pr "$P" --head "$1"; else set -- --at "$1"; fi; sh "$HERE/results.sh" read --ticket "$N" "$@" > "$T/ue" 2> "$T/uw" || { cat "$T/uw" >&2; return 1; }; }
cmd_merged() { P=''; KP=''; NT=''; case ${1:-} in --pr) P=${2:-}; KP=pr-$P ;; --ticket) NT=${2:-}; P=step-$NT; KP=$P ;; esac; [ -n "${2:-}" ] || die 'usage — sh checks/decide.sh merged --pr <p> | --ticket <n>'
  [ -f "$D/last-$KP" ] || ref "no decision for ${NT:+ticket }${NT:-pull request $P}"
  HD=$(cat "$D/last-$KP"); H=$(printf %s "$HD" | cut -c1-12); sh "$HERE/close.sh" owned > "$T/ow" 2>/dev/null || : > "$T/ow"   # a passing regression row a close owns stays failing
  # a row's state from its parts', whatever their order: one that is none of these (failing, held …) stands over owed, then known limit, accepted by ruling, accepted, passing
  awk -F'\t' 'BEGIN { K["passing"] = 1; K["accepted"] = 2; K["accepted by ruling"] = 3; K["known limit"] = 4; K["owed"] = 5 }
    { b = $2; k = ($3 in K) ? K[$3] : 6; if (!(b in s)) o[++n] = b; if (k > r[b] + 0) { s[b] = $3; r[b] = k } if ($5 ~ /^proven/) p[b] = 1 } END { for (i = 1; i <= n; i++) print o[i] "\t" s[o[i]] "\t" (p[o[i]] ? "fault-proven" : "") }' "$D/$KP-$H.rows" > "$T/m"
  DW=$(awk -F'\t' -v p="$P" -v h="$H" '$2 == p && $3 == h { t = $1 } END { print t }' "$D/log"); awk -v t="$DW" '$3 >= t { print $1 }' "$D/landed" > "$T/stale" 2>/dev/null || : > "$T/stale"   # R4: nothing from a decision before a landing, or in its second
  # GM-4 E3: in GitHub manual the results reader's one list holds what counts from an amendment; FB-5 B1.4: but a head accepted on its own pull request
  # (pr-asks) is on record only at its merge, so a test landed since that decision stays off the record, as in GitHub auto
  ! manual || [ -n "$(awk -F'\t' -v n="$NT" -v c="$HD" '$2 == n && $3 == c { print $1; exit }' "$D/pr-asks" 2>/dev/null)" ] || : > "$T/stale"
  while IFS=$TAB read -r b s m; do grep -qxF "$b" "$T/stale" && continue; awk -F'\t' -v b="$b" -v p="$P" '($1 == b || index($1, b "-T") == 1) && $4 != p { f = 1 } END { exit !f }' "$D/state" && continue; case $s in accepted) hset "$b" accepted "$m" ;; 'accepted by ruling') hset "$b" accepted-by-ruling "$m" ;; owed) [ "$(word "$b")" = paid ] || hset "$b" owed "$m" ;; 'known limit') hset "$b" known-limit "$m" ;;
      passing) w=$(word "$b"); grep -qxF "$b" "$T/ow" || case $w in failing|held) hset "$b" accepted "$m" ;; esac ;; esac; case $s in accepted|'accepted by ruling'|owed|'known limit'|passing) onrec "$b" || echo "$b" >> "$D/record" ;; esac; done < "$T/m"
  if [ -n "$NT" ]; then awk -v n="$NT" '$2 == n { f = 1 } END { exit !f }' "$D/accepted-at" || printf '%s %s %s open=%s at=%s\n' "$P" "$NT" "$H" "$(grep -c '^request not met — ' "$D/$KP-$H.txt" 2>/dev/null || true)" "$(now)" >> "$D/accepted-at"   # FB-5 B1.4
    [ "$(sed -n 's/^- kind: //p' ".vid/tw/out/issue-$NT.md" 2>/dev/null | head -n 1)" != skeleton ] || sh "$HERE/results.sh" declare --ticket "$NT" --at "$HD" > /dev/null   # GM-4 E4
    unmet_ "$NT" "$KP" "$H"; echo "accepted ticket $NT: its rows are on the record"; return 0; fi
  _mt=$(sed -n '1s/^ticket \([0-9]*\), .*/\1/p' ".vid/results/$KP-$H.txt" 2>/dev/null || :); [ -n "$_mt" ] || _mt=$(awk -F'\t' -v k="$KP" -v h="$H" '$2 == k && $3 == h { t = $1 } END { print t }' "$D/trend" 2>/dev/null)
  unmet_ "$_mt" "$KP" "$H"   # its ticket by its evidence, or with none at that head by its decision's trend line
  sh "$HERE/results.sh" declare --pr "$P" --head "$HD" > /dev/null; echo "merged pull request $P: its rows are on the record"; }
st() { awk -F'\t' -v r="$1" -v c="$2" '$1 == r { print $c }' "$D/state"; }
cmd_amended() { [ -n "${1:-}" ] && [ -n "${2:-}" ] || die 'usage — sh checks/decide.sh amended <n> <ids>'; printf '%s\n' "$2" | tr , '\n' > "$T/x"; W=$(now)
  while read -r R; do RF=$(st "$R" 4); case $RF in step-*) ;; *) RF=pr-$RF ;; esac; RF=$D/$RF-$(st "$R" 5).rows
    [ ! -f "$RF" ] || { awk -F'\t' -v r="$R" '$1 != r' "$RF" > "$T/f" && put "$RF" < "$T/f"; } || exit 1
    printf '%s\t%s\treset\tamended in #%s\tTW\n' "$W" "$R" "$1" >> "$D/rulings"; done < "$T/x"
  for f in 'counts 1' 'limits 1' 'halted 2' 'state 1'; do awk -v X="$T/x" -v k="${f#* }" 'BEGIN { while ((getline l < X) > 0) R[l] = 1 } !($k in R)' "$D/${f% *}" > "$T/f" && put "$D/${f% *}" < "$T/f" || exit 1; done
  echo "amended #$1: $2 started anew"; }
cmd_changed() { case ${1:-} in ''|*[!0-9]*) die 'usage — sh checks/decide.sh changed <n>' ;; esac; [ -f ".vid/tw/out/issue-$1.md" ] || return 0
  awk -v n="$1" -v SF="$D/state" -v UF="$D/rulings" -v EF=.vid/metrics-events 'BEGIN { while ((getline l < EF) > 0) if (index(l, "accepted-outside ticket=" n " ") == 1) { k = split(l, x, " "); O = substr(x[k], 4) }
      while ((getline l < SF) > 0) { split(l, x, "\t"); S[x[1]] = x[2] } while ((getline l < UF) > 0) { split(l, x, "\t"); if (x[3] == "reset" && x[4] == "amended in #" n && x[1] > O) C[x[2]] = 1 } }
    /^> TASK-/ && ($2 in C) && S[$2] !~ /^(accepted|accepted by ruling|passing|owed|known limit)$/ { r = r (r == "" ? "" : ",") $2 } END { if (r != "") print r }' ".vid/tw/out/issue-$1.md"; }
# cmd_ruleback: its ruling's line keeps its place, its word `back` and the ruling after it, and one more line says so (round.sh counts the
# lines); a held row again, as its newest decision had it, till a ruling: by its step's stop where the ticket has one, else released by a head that proves it
cmd_ruleback() { [ "$BY" = owner ] || ref "only the owner takes a ruling back"
  awk -F'\t' -v OFS='\t' -v r="$R" 'FNR == 1 { p++ } p == 1 { if ($2 == r) { n = FNR; b = $5 } next } FNR == n && b == "delegate" { $4 = $3 ($4 == "" ? "" : " " $4); $3 = "back"; $5 = "owner"; f = 1 } { print } END { exit !f }' "$D/rulings" "$D/rulings" > "$T/ru" || ref "the newest ruling on $R was not given in the owner's place"
  printf '%s\t%s\tback\t\towner\n' "$(now)" "$R" >> "$T/ru"; put "$D/rulings" < "$T/ru" || exit 1
  awk -v b="$B" '$1 != b && index($1, b "-T") != 1' "$D/limits" > "$T/l" && put "$D/limits" < "$T/l" || exit 1
  P=$(st "$R" 4); { cat "$D/halted"; printf '%s\t%s\t%s\n' "$P" "$R" "$(awk -F'\t' -v p="$P" '$2 == p { f = 1 } END { print f ? "s" : "i" }' "$D/stops" 2>/dev/null)"; } > "$T/h2" && put "$D/halted" < "$T/h2" || exit 1
  [ ! -f "$RF" ] || { awk -F'\t' -v OFS='\t' -v r="$R" '$1 == r { $3 = "held"; if ($6 !~ /^held — /) $6 = "held — " $6 } { print }' "$RF" > "$T/rf" && put "$RF" < "$T/rf" || exit 1; }
  awk -F'\t' -v OFS='\t' -v r="$R" '$1 == r { $2 = "held" } { print }' "$D/state" > "$T/s" && put "$D/state" < "$T/s" || exit 1; hset "$B" held; echo "taken back: $R is held again"; }
cmd_rule() { R=${1:-}; V=${2:-}; [ -n "$R" ] && [ -n "$V" ] || die 'usage — sh checks/decide.sh rule <row> accept|limit|amend|more <n> [--by <who>]'; shift 2; BY=owner; A=''
  while [ $# -gt 0 ]; do case $1 in --by) BY=${2:-owner}; shift 2 ;; *) A="$A${A:+ }$1"; shift ;; esac; done; S=$(st "$R" 2); U=$(st "$R" 3); B=${R%-T[0-9]*}
  RF=$D/pr-$(st "$R" 4)-$(st "$R" 5).rows; case $(st "$R" 4) in step-*) RF=$D/$(st "$R" 4)-$(st "$R" 5).rows ;; esac   # GM-4 E2: a ticket's decision
  # a ruling the owner took back is theirs alone till they rule it: the stand-in's switch (round.sh table) comes here past the queue
  [ "$BY" = owner ] || [ "$(awk -F'\t' -v r="$R" '$2 == r { v = $3 } END { print v }' "$D/rulings" 2>/dev/null)" != back ] || ref "the owner took a ruling back on $R, so it is theirs alone"
  if [ "$BY" = delegate ]; then w=$(autono); [ -z "$w" ] || ref "$w"   # automated mode
    case $V in more) ! { awk -F'\t' -v r="$R" '$1 == r && index($6, "held — the step stopped") == 1' "$RF"; awk -F'\t' -v r="$R" -v p="$(st "$R" 4)" '$1 == p && $2 == r && $3 == "s"' "$D/halted"; } 2>/dev/null | grep -q . || ref "more rounds for $R, past its step's stop, are the owner's alone" ;; limit) [ "$U" != failing ] || ref "$R fails its test, and to accept that is a weaker promise, the owner's alone" ;; esac; fi
  case $V in accept|amend|more) [ "$S" = held ] || ref "$R is not held" ;; limit) [ -n "$S" ] || ref "no decision holds $R" ;; back) cmd_ruleback; return 0 ;; *) die "unknown answer $V" ;; esac
  case $V in accept) [ "$U" = 'evidence missing' ] && [ "$(awk -F'\t' -v r="$R" '$1 == r { print $8 }' "$RF" | head -n 1)" = passed ] || ref "$R does not pass with only its evidence missing: it is $U" ;; more) case $A in ''|0*|*[!0-9]*) die 'more needs its number' ;; esac ;; esac
  printf '%s\t%s\t%s\t%s\t%s\n' "$(now)" "$R" "$V" "$A" "$BY" >> "$D/rulings"; n=$(awk -v r="$R" '$1 == r { c++ } END { print c + 0 }' "$D/counts")
  setst() { awk -F'\t' -v OFS='\t' -v r="$R" -v s="$1" '$1 == r { $2 = s } { print }' "$D/state" > "$T/s" || exit 1; put "$D/state" < "$T/s" || exit 1; }
  others() { [ "$B" != "$R" ] && awk -F'\t' -v b="$B" -v r="$R" '$1 != r && index($1, b "-T") == 1 && $2 == "held" { f = 1 } END { exit !f }' "$D/state"; }
  awk -F'\t' -v r="$R" '$2 != r' "$D/halted" > "$T/h2" || exit 1; put "$D/halted" < "$T/h2" || exit 1; case $V in more|amend) awk -F'\t' -v OFS='\t' '{ $10 = 0; print }' "$RF" > "$T/rf" || exit 1; put "$RF" < "$T/rf" || exit 1 ;; esac
  case $V in accept) grep -v "^$R " "$D/counts" > "$T/c" || true; put "$D/counts" < "$T/c" || exit 1; setst 'accepted by ruling'; others || if onrec "$B"; then hset "$B" accepted-by-ruling; else hdrop "$B"; fi ;;
    limit) setst 'known limit'; others || hset "$B" known-limit ;; more) for k in $R $(awk -v b="$B" '$1 == b || index($1, b "-T") == 1 { print $1 }' "$D/counts" | sort -u); do c=$(awk -v r="$k" '$1 == r { c++ } END { print c + 0 }' "$D/counts"); { grep -v "^$k " "$D/limits" || true; echo "$k $((c + A))"; } > "$T/l" || exit 1; put "$D/limits" < "$T/l" || exit 1; done; setst failing; others || hset "$B" failing ;; esac
  echo "recorded: $R $V${A:+ $A}, by $BY"; }
cmd_queue() { Q=$D/queue.md; { printf '# ViD: what waits on the owner\n\n'
    awk -F'\t' '{ c[$2]++ } END { for (s in c) printf "%d %s\n", c[s], s }' "$D/state" | sort -k2 | awk 'BEGIN { printf "Rows, by each one\047s newest decision: " } { printf "%s%s", (n++ ? ", " : ""), $0 } END { print "." }'
    printf '\n## Held\n\n'; for r in $(awk -F'\t' '$2 == "held" { print $1 }' "$D/state" | sort); do printf '### %s\n\n' "$r"; [ ! -f "$D/rows/$r.txt" ] || awk -F'\t' '{ print "- " $1 ", at " $2 ": " (($3 == "answered") ? "answered" : $4) }' "$D/rows/$r.txt"
      printf '\nAnswers: accept it by ruling, only if its tests pass and its evidence is what is missing; rule it a known limit; amend it; allow it N more counts.\n\n'; done
    printf '\n## Findings\n\n| Severity | Tag | Finding |\n|---|---|---|\n'; awk -F'\t' '{ print $2 "\t" $3 }' "$D/log" | sort -u | while IFS=$TAB read -r p h; do case $p in step-*) cat ".vid/results/$p-$h.txt" 2>/dev/null || true ;; *) cat ".vid/results/pr-$p-$h.txt" 2>/dev/null || true ;; esac; done | awk '/^finding: / && !seen[$0]++ { t = $2; s = $3; r = $0; sub(/^finding: [a-z]+ /, "", r); if (s ~ /^(high|medium|low)$/) sub(/^[a-z]+ /, "", r); else s = "-"; sub(/^— /, "", r); gsub(/\|/, "/", r); print ((s == "high") ? 1 : (s == "medium") ? 2 : (s == "low") ? 3 : 4) "\t" ((t == "bug") ? 1 : 2) "\t| " s " | " t " | " r " |" }' | sort -t"$TAB" -s -k1,1n -k2,2n | cut -f3-; } > "$T/q" || exit 1; put "$Q" < "$T/q" || exit 1
  sh "$HERE/page.sh" "$Q" --out "$D/queue.html"; }
# FB-3 A4: outside, rows accepted outside ViD by the owner's words (the header)
cmd_outside() { N=''; AT=''; WD=''; IDS=''; RW=''; NT=''; AL=''; TS=''; HW=''; u='usage — sh checks/decide.sh outside --ticket <n> --at <commit> --words "<w>" [--note "<why this commit>"] | --rows "<ids>" --words "<w>" | --ticket <n> --already --test | --ticket <n> --at <commit> --already'
  while [ $# -ge 1 ]; do case $1 in --already) AL=1; shift; continue ;; --test) TS=1; shift; continue ;; esac; [ $# -ge 2 ] || die "$u"
    case $1 in --ticket) N=$2 ;; --at) AT=$2 ;; --note) NT=$(printf %s "$2" | tr '\t\n|"' "  /'") ;; --rows) IDS=$2; RW=1 ;; --words) WD=$2; HW=1 ;; *) die "$u" ;; esac; shift 2; done
  if [ -n "$AL" ]; then [ -n "$N" ] && [ -z "$RW$HW$NT" ] || die "$u"; if [ -n "$TS" ]; then [ -z "$AT" ] || die "$u"; else [ -n "$AT" ] || die "$u"; fi
  else [ -z "$TS" ] || die "$u"; if [ -n "$RW" ]; then [ -z "$N$AT$NT" ] || die "$u"; else [ -n "$N" ] && [ -n "$AT" ] || die "$u"; fi
    WD=$(printf %s "$WD" | tr '\t\n|"' "  /'" | sed 's/^ *//; s/ *$//'); [ -n "$WD" ] || ref "no words: an acceptance outside ViD goes on record only in the owner's words"; fi
  mustread "$T/pr" planner rows
  # the published tickets not withdrawn, each row of their newest log line: `<row> TAB <ticket>`
  awk '$1 == "withdrawn" { delete R[$2]; next } ($1 == "published" || ($1 == "amended" && ($2 in R))) { x = ""; for (i = 3; i <= NF; i++) if ($i ~ /^rows=/) x = substr($i, 6); if (x != "" || $1 == "published") R[$2] = x } END { for (n in R) { m = split(R[n], a, ","); for (i = 1; i <= m; i++) if (a[i] != "" && a[i] != "-") print a[i] "\t" n } }' .vid/tw/log > "$T/tkr" 2>/dev/null || : > "$T/tkr"
  : > "$T/rtd"; if [ -n "$N" ]; then awk -F'\t' -v n="$N" '$2 == n { print $1 }' "$T/tkr" > "$T/ids"
    # GM-3 U4: the tests the ticket lists retired
    { sed -n 's/^- \([^ ]*\) marks: retired;.*/\1/p' ".vid/tw/out/issue-$N.md" 2>/dev/null; awk -v n="$N" '($1 == "published" || $1 == "amended") && $2 == n { l = $0 } END { k = split(l, w, " "); for (i = 3; i <= k; i++) if (w[i] ~ /^retired=/) { m = split(substr(w[i], 9), q, ","); for (j = 1; j <= m; j++) if (q[j] != "" && q[j] != "-") print q[j] } }' .vid/tw/log; } | sort -u > "$T/rtd"; awk 'FILENAME == ARGV[1] { s[$1] = 1; next } !($1 in s)' "$T/ids" "$T/rtd" > "$T/rt2"; cat "$T/rt2" >> "$T/ids"
  else printf '%s\n' "$IDS" | awk "$RNG"'{ n = split($0, t, /[ ,\t]+/); for (i = 1; i <= n; i++) if (t[i] != "") { m = split(rng(t[i]), e, " "); for (j = 1; j <= m; j++) if (!(e[j] in s)) { s[e[j]] = 1; print e[j] } } }' > "$T/ids"
    [ -s "$T/ids" ] || ref 'no row is named'
    x=$(awk -F'\t' 'FILENAME == ARGV[1] { if ($2 == "row" || $2 == "record") K[$1] = 1; next } !($1 in K) { print $1 }' "$T/pr" "$T/ids" | paste -sd ' ' -); [ -z "$x" ] || ref "not in the inventory: $x"
    x=$(awk -F'\t' 'FILENAME == ARGV[1] { W[$1] = 1; next } $1 in W { printf "%s%s (ticket #%s)", (n++ ? ", " : ""), $1, $2 }' "$T/ids" "$T/tkr"); [ -z "$x" ] || ref "in a published ticket: $x; /vid:vid-accept-step <ticket> <commit> accepted \"<your words>\" records a ticket's"; fi
  W=$(now); L="owner at $W, words \"$WD\"${NT:+, $NT}; evidence: none, accepted outside ViD"; P=${N:+step-$N}; P=${P:--}; H=$(printf %s "${AT:--}" | cut -c1-12); DONE=''
  # its rows as they read now: the row, what it becomes or why it is left, and its transitions
  awk -F'\t' -v HF=.vid/tw/handed -v UF="$D/rulings" -v RF="$T/rtd" -v PF="$T/pr" 'BEGIN { while ((getline l < HF) > 0) { split(l, w, " "); if (w[1] == "row") S[w[2]] = w[3] } while ((getline l < UF) > 0) { split(l, x, "\t"); U[x[2]] = x[3] } while ((getline l < RF) > 0) R[l] = 1
      while ((getline l < PF) > 0) { split(l, x, "\t"); if (x[2] == "tr") { if (U[x[1]] != "limit") T[x[3]] = T[x[3]] " " x[1] } else { K[x[1]] = x[2]; C[x[1]] = x[6]; M[x[1]] = x[7] } } }
    { r = $1; z = S[r]; v = "ok"; if (r in R) v = "retired"; else if (z == "known-limit" || C[r] == "limit" || U[r] == "limit") v = "a known limit"; else if (K[r] == "record") v = "a record, not a test"; else if (z ~ /^(accepted|accepted-by-ruling|paid)$/) v = "accepted already"; else if (z == "owed") v = "owed already"; else if (M[r] ~ /(^| )(owed-[a-z]+|seam)( |$)/) v = "owed"; print r "\t" v "\t" T[r] }' "$T/ids" > "$T/od" || exit 1
  # a ticket on record already: the rows that lack an acceptance alone (the header)
  OR=''; [ -z "$N" ] || [ -n "$AL" ] || OR=$(awk -F'\t' -v n="$N" '$2 == n { c = $4 } END { print substr(c, 1, 12) }' "$D/merges" 2>/dev/null) || OR=''
  if [ -n "$OR" ]; then awk -F'\t' -v OFS='\t' -v SF="$D/state" -v HF=.vid/tw/handed -v PF="$T/pr" 'function bad(b, s) { if (s == "held" || s == "failing" && B[b] == "") B[b] = s }
      BEGIN { while ((getline l < HF) > 0) { split(l, w, " "); if (w[1] == "row") bad(w[2], w[3]) } while ((getline l < SF) > 0) { split(l, x, "\t"); A[x[1]] = x[2] ~ /^accepted( by ruling)?$/; b = x[1]; sub(/-T[0-9]+$/, "", b); bad(b, x[2]) } while ((getline l < PF) > 0) { split(l, x, "\t"); if (x[2] != "tr") K[x[1]] = 1 } }
      !($1 in K) { next } $2 == "ok" { m = split($3, x, " "); t = ""; for (i = 1; i <= m; i++) if (!A[x[i]]) t = t " " x[i]; if (t != "") $3 = t } ($2 == "ok" || $2 == "owed") && B[$1] != "" { $2 = B[$1] ", and stays so" } $2 == "owed" { $2 = "owed still" } { print }' "$T/od" > "$T/od2" && mv "$T/od2" "$T/od" || exit 1
    awk -F'\t' '$2 == "ok" { f = 1 } END { exit !f }' "$T/od" || ref "accepted already, at $OR$(awk -F'\t' '$2 ~ /, and stays so$/ { sub(/, and/, " and", $2); printf "; %s is %s", $1, $2 }' "$T/od")"; fi
  # --already: accepted already, by this sort (the one test of round.sh's listing and of its acceptance), and only for a ticket
  # owed no review of ViD's own (a follow-up, a reached ticket) with no unit merged under it: any other goes through the decision
  if [ -n "$AL" ]; then awk -F'\t' '$2 == "accepted already" || $2 == "owed already" { a = 1; next } $2 != "a known limit" && $2 != "retired" && $2 != "a record, not a test" { b = 1 } END { exit !(a && !b) }' "$T/od" || {
      [ -z "$TS" ] || exit 1; ref "ticket $N is not accepted already: $(awk -F'\t' '$2 == "ok" || $2 == "owed" { printf "%s%s %s", (n++ ? ", " : ""), $1, ($2 == "ok") ? "not accepted" : "owed" }' "$T/od")"; }
    # P2-3: a ticket neither reached nor a follow-up (its writing's first `- kind: ` and `- follows: ` lines) is owed ViD's own
    # review, so never accepted already. The rule stands in decide.sh (outside --already) and in round.sh (mall_): changed in both, or in neither
    _af=.vid/tw/out/issue-$N.md; _ak=$(sed -n 's/^- kind: //p' "$_af" 2>/dev/null | head -n 1); _aw=$(sed -n 's/^- follows: //p' "$_af" 2>/dev/null | head -n 1)
    if [ "$_ak" != reached ] && [ -z "$_aw" ]; then [ -z "$TS" ] || exit 1; ref "ticket $N is not accepted already: it is owed ViD's own review, so it is decided as every ticket is"; fi
    # the testing strategy, part K: a ticket still asked to show an item of .vid/plan/later (lopen) reads it at its decision. This rule stands in both places too
    _al=$(lopen "$N" | awk -F'\t' '{ printf "%s%s %s", (n++ ? ", " : ""), $2, $3 }')
    if [ -n "$_al" ]; then [ -z "$TS" ] || exit 1; ref "ticket $N is not accepted already: its step is still to show $_al, so it is decided as every ticket is"; fi
    _au=''; [ ! -s "$D/unit-merges" ] || _au=$(umap | awk -F'\t' -v n="$N" '$2 == n && $4 != "-" && $4 != "" { printf "%s#%s", (k++ ? ", " : ""), $1 }')
    if [ -n "$_au" ]; then [ -z "$TS" ] || exit 1; ref "ticket $N is not accepted already: $_au merged under it, so it is decided as every ticket is"; fi
    [ -z "$TS" ] || exit 0
    awk -v n="$N" '$2 == n { f = 1 } END { exit !f }' "$D/accepted-at" || printf '%s %s %s at=%s\n' "$P" "$N" "$H" "$W" >> "$D/accepted-at"
    ev "accepted-already ticket=$N commit=$H"; echo "recorded ticket $N accepted at $H: every row accepted already"; return 0; fi
  while IFS=$TAB read -r r v tr <&7; do case $v in ok) s='accepted by ruling'; hset "$r" accepted-by-ruling '' "$L" ;; owed) s=owed; hset "$r" owed '' "$L" ;; *) echo "left $r: $v"; continue ;; esac
    DONE="$DONE${DONE:+,}$r"; for x in $r $tr; do [ "$v" = owed ] || printf '%s\t%s\taccept\t%s\towner\n' "$W" "$x" "$WD" >> "$D/rulings"; done
    # as a decision's lines are: a journey's transitions, else the row itself; nothing it was counted or held for stands
    for x in ${tr:-$r}; do printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$x" "$s" "$s" "$P" "$H" "$W"; done >> "$T/os"; for x in $r $tr; do echo "$x"; done >> "$T/ox"; onrec "$r" || echo "$r" >> "$D/record"; done 7< "$T/od"
  if [ -n "$DONE" ]; then awk -F'\t' 'FILENAME == ARGV[1] { n[$1] = 1; next } !($1 in n)' "$T/os" "$D/state" > "$T/s" && cat "$T/os" >> "$T/s" && put "$D/state" < "$T/s" || exit 1
    awk 'FILENAME == ARGV[1] { n[$1] = 1; next } !($1 in n)' "$T/ox" "$D/counts" > "$T/c" && put "$D/counts" < "$T/c" || exit 1; awk -F'\t' 'FILENAME == ARGV[1] { n[$1] = 1; next } !($2 in n)' "$T/ox" "$D/halted" > "$T/h2" && put "$D/halted" < "$T/h2" || exit 1; fi
  [ -z "$N" ] || [ -n "$OR" ] || awk -v n="$N" '$2 == n { f = 1 } END { exit !f }' "$D/accepted-at" || printf '%s %s %s at=%s\n' "$P" "$N" "$H" "$W" >> "$D/accepted-at"
  [ -z "$N" ] || [ -n "$OR" ] || unmet_ "$N" "$P" "$H" outside
  if [ -n "$OR" ]; then _ot="- of=$N"; else _ot=${N:--}; fi
  ev "accepted-outside ticket=$_ot rows=${DONE:--} commit=$H words=\"$WD\"${NT:+ note=\"$NT\"}"; n=$(printf '%s' "$DONE" | awk -F, '{ print NF }'); echo "recorded ${n:-0} rows accepted outside ViD, by the owner's words${DONE:+ — $DONE}"; }
# stop-brief <ticket>: the brief of one fresh analyst for the ticket's newest stop, .vid/decide/stop/<ticket>-<head12>/brief.md: what to read,
# where to write, then the pass (skills/vid-accept-step/passes/stop.md, found as review.sh finds its own). Refused, exit 1, with no stop
cmd_stopbrief() { N=${1:-}; case $N in ''|*[!0-9]*) die 'usage — sh checks/decide.sh stop-brief <ticket>' ;; esac
  L=$(awk -F'\t' -v n="$N" '$1 == n || $2 == n { l = $0 } END { print l }' "$D/stops" 2>/dev/null); [ -n "$L" ] || ref "ticket $N has no stop"
  N=$(printf '%s\n' "$L" | cut -f1); SH=$(printf '%s\n' "$L" | cut -f3); O=$D/stop/$N-$SH; mkdir -p "$O"
  _pr=${CLAUDE_PLUGIN_ROOT:-}; [ -n "$_pr" ] && [ -f "$_pr/skills/vid-accept-step/passes/stop.md" ] || _pr=$(cd "$HERE/.." && pwd); PS=$_pr/skills/vid-accept-step/passes/stop.md
  [ -f "$PS" ] || die "the analyst's pass is not found (set CLAUDE_PLUGIN_ROOT): no $PS"
  { printf '# Why ticket #%s did not converge: the analyst'"'"'s brief\n\nRepository: %s\nWrite your analysis to: %s/analysis.md\n\n' "$N" "$PWD" "$O"
    printf 'The stop: %s\n\nRead, and nothing else:\n- the published ticket: .vid/tw/out/issue-%s.md\n' "$(printf '%s\n' "$L" | tr '\t' ' ')" "$N"
    awk -F'\t' -v n="$N" '$1 == n { print "- head " $3 ", " $4 " of its decisions (" $5 " of " $6 " rows accepted): .vid/decide/" $2 "-" $3 ".txt, its evidence .vid/results/" $2 "-" $3 ".txt" }' "$D/trend"
    printf -- '- the stops: .vid/decide/stops; the rulings: .vid/decide/rulings (the ticket'"'"'s rows alone)\n\n'; cat "$PS"; } > "$O/brief.md" || exit 1
  echo "brief $O/brief.md"; }
CMD=${1:-}; [ $# -gt 0 ] && shift
case $CMD in
  decide) cmd_decide "$@" ;; merged) cmd_merged "$@" ;; rule) cmd_rule "$@" ;; amended) cmd_amended "$@" ;; outside) cmd_outside "$@" ;; unmet) cmd_unmet "$@" ;; queue) cmd_queue "$@" ;;
  stop-brief) cmd_stopbrief "$@" ;;
  changed) cmd_changed "$@" ;;   # P9-7: read only
  units) units ;;   # DR-8.3: read only
  umap) case ${1:-} in ''|--withdrawn) [ ! -f "$D/unit-merges" ] || umap "${1:-}" ;; *) die 'usage — sh checks/decide.sh umap [--withdrawn]' ;; esac ;;   # GM-4 E9
  *) die 'usage — sh checks/decide.sh decide|merged|outside|unmet|queue|rule|stop-brief|changed|umap …' ;;
esac
exit
