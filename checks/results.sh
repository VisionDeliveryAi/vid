#!/bin/sh
# Purpose: ViD's results reader (v0.26.10.24.5). It reads each results folder DevAgent sends for a ticket's asks (T2, the head
# report, the head grade, the sort report), checks its form alone, and says what each row's evidence shows. It decides nothing: a row's standing
# is the decider's. It reads only .vid/code (a local copy of the code repository, kept current by `github.sh results-fetch`),
# the published tickets (.vid/tw/out/issue-<n>.md), its own folder and (FB-3 A1, GitHub manual) the call's read, the log and ViD's own reviews' records, calls no network and runs nothing of the code repository.
#   check <id> --ticket <n> [--commit <asked>]   the form of one report: `ok <id>`; or `refused <why>`, exit 1
#   read --ticket <n> --pr <p> --head <commit>   writes .vid/results/pr-<p>-<head12>.txt and prints it, exit 0 however broken a
#       report is. Report lines, then one tab-separated line per row or transition: row, kind, red, t3, fault, reason; then
#       the grades' findings, an `open grade line:` for each row whose newest grade line is breached or unclear, a `finding: note` line for each note it of the sort, a `finding: real` line for each prove it real (0.26.11.1.3, R3), a fault folder for no row, and the head report's engines, environments and
#       retested; and (the testing strategy, part K) of each item of .vid/plan/later the ticket is asked to show (lib.sh's laterof), `later TAB <row> TAB <parts>` and `part TAB <row> TAB
#       <part> TAB passed`, where a case named by both passed at this head and none failed, was skipped or could not run; and (TS-2 F) a `request: <row> — <words>` line for each test it line of the sort, with the requested rows' `case` lines,
#       as GitHub manual's below. Every head report of the pull request also feeds .vid/results/stand-in.txt: <head12> TAB <the line>, each once
#   read --ticket <n> --at <commit>              GM-4 E1 (GitHub manual: a ticket decided at a commit of main) the same shape, into
#       .vid/results/step-<n>-<commit12>.txt, its first line `ticket <n>, at <commit>`. FB-3 A1.1, A1.2: from the team's own results, whatever
#       their id and whoever made them: every result report (an id beginning none of red-, req-, grade-, sort-, deploy-, stopped-) whose
#       commit is that one or holds its very files (the tree id, read from the commit object), by the form alone (mform), one pool (pool).
#       No engine, red, break or covers: line is asked; each is read when given, a red from red-<n or a sub-issue of it>-. Beside the rows:
#       `fin TAB <row> TAB <the reports a case of it failed in>`, `near TAB <row> TAB <commit12>` (a row with no case there, and where one
#       passed). FB-3 A1.4: the grade and the sort are ViD's own review's, by its record in .vid/decide/review/, and a `request: <row> —
#       <words>` line for each test it line of the sort; `case TAB <row> TAB <name>`, one line a row and each distinct name of a case
#       at the commit naming the row (a name whole, a comma in it included), so a later decision tells a test added since. GM-4 E3: a test
#       the newest `amended <n>` log line names in added= or restated= is
#       read only from reports made (their branch's commit) after that line, each report by itself; every other test from its
#       publication, a landed one included. A test the ticket lists marked retired (GM-3 U4) is no row of the read
#   at <n> [<commit>]                            FB-3 A1.3 (GitHub manual): the result reports at that commit whose form is right; with none named,
#       the newest commit of main's first-parent line at which one holds a case of one of the ticket's rows
#   page <evidence>                              a page of that file: <evidence less .txt>.html, by page.sh
#   declare --pr <p> --head <commit>             that head report's engines and environments, into .vid/tw/handed and .vid/budget
#   declare --ticket <n> --at <commit>           GM-4 E4: the same from the reports at a ticket's commit, when given (the skeleton's acceptance; FB-3 A1.3)
#   declare --engines "<primary> <other>…" --words "<w>"   GM-4 F16: the engines the owner names, their words kept, the one writer of
#       .vid/tw/handed's engines line: `engines <them> | stand-in: owner at <now>, words "<w>"`; refused without words or names. Then close.sh engines: a
#       dropped engine leaves the closes that are out (AUTO-START R10), its lines printed after
#       (0.26.10.29.2 R10: the budget's stacks= and unverified-rows= only when the count differs from stacks=, so a raise stands)
#   close --step <s>                             the step close (v0.26.10.25.3 R9): each chunk of the step's newest ask, .vid/decide/close/<s>/<k>/ask
#       (v0.26.10.25.4 R3), by its newest report req-<issue>-<chunk>-<k>; prints, and writes to the ask's read, tab-separated: chunk <name>
#       green|red|incomplete|absent <k or ->; row <chunk> <engine> <row> passed|failed <its first failing case>|could not run|not run; split <row>
#       <passed in> <failed in>; engine <e> <n> could not run; refused <id> <why>. Exit 0 however broken a report is
#   close --cs <N> (v0.26.10.26.2)              CS, the staging run, as C3, from <c>/cs/ask; a rule row reads by its covers: line
#   deploy --stage <N> (v0.26.10.26.2)          the okay's newest D1 report, deploy-<issue>-<k>, on its form alone, into <c>/d1/read
#                                                0.26.10.29.5 (DP-1 R2): each kind refused with no decision: line, nor decisions: none
#                                                0.26.11.1.1 (R1, R3 to R6): a passed D1 refused without duties.txt, a staging duty missing or
#                                                not done (but a known one), a seam: line for a row of the okay's, or the okay's seed:; its
#                                                read gains seed, stays, seam and duty lines; a passed RH refused without a kept: line or the
#                                                kept step, its kept lines read; a passed D2's duty lines read, never refused for them
#                                                0.26.11.1.3 (R3): a passed D1 refused without a real: line for each real check its okay
#                                                lists, or with one not done the owner has not ruled; its read gains the real lines
#   grade --ask <n> (v0.26.10.27.2)             an owner's grade ask's newest report, grade-<issue>-<k>, its commit the ask's own, into
#                                                .vid/decide/grade/<n>/read; a `vs` ask's second word checked
#   in <ask>                                     (AUTO-START R10) the chunks of a close ask, a step's or a stage's, with a well-formed report in, a name a line
# FB-3 A1.4: cases <rev>:<path>                 one results file's cases, as the reader reads them: c, name, status, first line, forbidden effects;
#   tab-separated, then whole 1 or 0 (checks/review.sh's brief)
# v0.26.10.25.3 R11–R13: a head report's every cases file is read; once .vid/tw/handed has an engine-split line every declared engine is asked;
#   a fault folder at the head is read as a row, whether the ticket lists it or not. SP-F73: the folder named by a row's id, or `<row id>-<words>`,
#   another break of it, is of that row (folds_), and every break of a row counts; a folder of no known row adds none, refuses nothing and is only said
# v0.26.10.25.5 R4: an id landed after a ticket was published (.vid/decide/landed) has no evidence from that ticket's reports, retested
#   lines or fault folders (a disputed criterion the owner loosened, which stays there: none from before its amendment, lib.sh landf); a row's transitions and marks come from the newest ticket holding it, by .vid/tw/log
# AUTO-START R11: read and close (GitHub auto) keep what each report says of speed, in .vid/results/speed.txt (speedk; checks/speed.sh says it, close-step.sh sizes a close's parts by it)
# FB-3 A2: skipped [--ticket <n>]               the report branches github.sh results-fetch left out, with the owner's words for each (a flag's); a
#   ticket's, a `report left out — vid-results/<id>: <why>` line each. `read` says each of the ticket's, `report skipped <id> <why>`
# FB-6 A2.2: missing --ticket <n> --at <commit>  (GitHub manual) in one line what an ask at a commit with no result lacks, posted by round.sh accept
# FB-5 B1.8: lacks --ticket <n> --at <commit>   (GitHub manual) what the team's older form lacked in the evidence last read there, a lack a line
# FB-3 A3: team [--hand]                       the text telling the team what its reports hold, in the project's mode, for the owner to hand over;
#   --hand writes it to .vid/plan/TEAM-REPORTS.md too (FB-5 B1.7: not while the team's own rules are on record). No lock, no GitHub
# Usage: sh checks/results.sh check|read|page|declare|close|slow|over|skipped|lacks|at|team …
# serves: tickets (0.26.10.28.4, M9)
set -eu
LC_ALL=C; export LC_ALL   # a report's bytes are bytes: one that is no character stops nothing
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
die() { echo "ViD results: $*" >&2; exit 2; }
G() { git --git-dir=.vid/code -c log.showSignature=false "$@"; }   # no signature's lines before a log's, whatever the owner's git shows
mkdir -p .vid/results; T=$(mktemp -d "$PWD/.vid/results/tmp.XXXXXX"); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "results.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
TAB=$(printf '\t'); MAN=''; ! manual || MAN=1   # FB-3 A1: GitHub manual, its own form and reading
# the XML reader: split on <, as a stream of tags, so that text is never read as a tag. Only failure, error and skipped directly
# inside a testcase count; system-out and any other child are passed over whole, CDATA and comments are honoured. One line a case,
# c TAB name TAB status TAB first line TAB forbidden-effect row ids (with TM set, t TAB its seconds, or none TAB name TAB status TAB its test file after it: the case's
# `file`, else its `classname`, the folders cut off, else its name); then whole TAB 1 when the file closes what it first opened. With MK set, a stream of files, each
# after a line of MK and its own words: f TAB those words, then its lines
CA='function chr(n) { return (n > 8 && n < 127) ? sprintf("%c", n) : "?" }
  function hex(s,   i, v) { v = 0; for (i = 1; i <= length(s); i++) v = v * 16 + index("0123456789abcdef", tolower(substr(s, i, 1))) - 1; return v }
  function dec(s) { gsub(/&lt;/, "<", s); gsub(/&gt;/, ">", s); gsub(/&quot;/, "\"", s); gsub(/&apos;/, "\047", s)
    while (match(s, /&#[0-9]+;/)) s = substr(s, 1, RSTART - 1) chr(substr(s, RSTART + 2, RLENGTH - 3) + 0) substr(s, RSTART + RLENGTH)
    while (match(s, /&#[xX][0-9a-fA-F]+;/)) s = substr(s, 1, RSTART - 1) chr(hex(substr(s, RSTART + 3, RLENGTH - 4))) substr(s, RSTART + RLENGTH)
    gsub(/&amp;/, "\\&", s); return s }
  function attr(t, a,   v, q, p) { if (!match(t, "[ \t\n\r]" a "[ \t\n\r]*=[ \t\n\r]*[\"\047]")) return ""; q = substr(t, RSTART + RLENGTH - 1, 1); v = substr(t, RSTART + RLENGTH); p = index(v, q); return dec(substr(v, 1, p - 1)) }
  function tagend(r,   i, c, q, n) { n = length(r); q = ""; for (i = 1; i <= n; i++) { c = substr(r, i, 1); if (q != "") { if (c == q) q = "" } else if (c == "\"" || c == "\047") q = c; else if (c == ">") return i } return 0 }
  function firstline(s,   n, l, i) { n = split(s, l, "\n"); for (i = 1; i <= n; i++) { sub(/\r$/, "", l[i]); if (l[i] ~ /[^ \t]/) { sub(/^[ \t]+/, "", l[i]); return l[i] } } return "" }
  function endchild(   s, f, st, n, l, i, x) { s = msg "\n" txt; f = firstline(msg); if (f == "") f = firstline(txt)
    sub(/^[^ \t]*(Error|Exception|Failed|Failure):[ \t]*/, "", f)
    st = (child == "error") ? 3 : (child == "skipped") ? 1 : (f ~ /^setup:/) ? 3 : 2
    if (st > rank) { rank = st; first = f }
    n = split(s, l, "\n"); for (i = 1; i <= n; i++) { x = l[i]; gsub(/^[ \t\r]+|[ \t\r]+$/, "", x); if (x ~ /^vid-forbidden-effect: [^ \t]+$/) fb = fb " " substr(x, 23) }
    child = "" }
  function endcase(   s) { s = (rank == 3) ? "errored" : (rank == 2) ? "failed" : (rank == 1) ? "skipped" : "passed"; gsub(/[\t\r\n]/, " ", first); gsub(/[\t\r\n]/, " ", cname)
    printf "c\t%s\t%s\t%s\t%s\n", cname, s, first, fb; if (TM) { sub(/^.*[\/\\]/, "", cfile); gsub(/[\t\r\n]/, " ", cfile); printf "t\t%s\t%s\t%s\t%s\n", (ctime == "" ? "" : ctime + 0), cname, s, (cfile == "" ? cname : cfile) } incase = 0; rank = 0; first = ""; fb = "" }
  function fresh() { outer = ""; closed = 0; rank = 0; first = ""; fb = ""; child = ""; skip = ""; mode = ""; txt = ""; incase = 0 }
  function ended() { if (incase && closed) endcase(); printf "whole\t%d\n", closed }
  BEGIN { RS = "<"; fresh() }
  MK != "" { if (nxt != "") { if (now != "") ended(); fresh(); now = nxt; nxt = ""; print "f\t" now } if ((p = index($0, MK))) { nxt = substr($0, p + length(MK)); sub(/\n.*/, "", nxt); $0 = substr($0, 1, p - 1) } }
  NR == 1 { next }
  { r = $0
    if (mode == "cdata") { p = index(r, "]]>"); if (!p) { if (child != "") txt = txt "<" r; next } if (child != "") txt = txt "<" substr(r, 1, p - 1) dec(substr(r, p + 3)); mode = ""; next }
    if (mode == "comment") { p = index(r, "-->"); if (p) { mode = ""; if (child != "") txt = txt dec(substr(r, p + 3)) } next }
    if (substr(r, 1, 8) == "![CDATA[") { r = substr(r, 9); p = index(r, "]]>"); if (!p) { mode = "cdata"; if (child != "") txt = txt r; next } if (child != "") txt = txt substr(r, 1, p - 1) dec(substr(r, p + 3)); next }
    if (substr(r, 1, 3) == "!--") { p = index(r, "-->"); if (!p) mode = "comment"; else if (child != "") txt = txt dec(substr(r, p + 3)); next }
    if (substr(r, 1, 1) ~ /[?!]/) next
    if (skip != "") { if (index(r, "/" skip) == 1) skip = ""; next }
    if (r !~ /^\/?[A-Za-z_]/) { if (child != "") txt = txt "<" dec(r); next }
    e = tagend(r); if (!e) next
    tag = substr(r, 1, e - 1); rest = substr(r, e + 1); slf = (substr(tag, length(tag), 1) == "/"); nm = tag; sub(/^\//, "", nm); sub(/[ \t\r\n\/].*/, "", nm)
    if (substr(tag, 1, 1) == "/") { if (child != "" && nm == child) endchild(); else if (nm == "testcase" && incase) { if (child != "") endchild(); endcase() } else if (nm == outer) closed = 1; next }
    if (nm == "testsuites" || nm == "testsuite") { if (outer == "") outer = nm; if (nm == outer) closed = slf; next }
    if (nm == "testcase") { if (incase) endcase(); cname = attr(" " tag, "name"); if (TM) { ctime = attr(" " tag, "time"); cfile = attr(" " tag, "file"); if (cfile == "") cfile = attr(" " tag, "classname") } incase = 1; if (slf) endcase(); next }
    if (!incase || child != "") { if (child != "") txt = txt dec(rest); next }
    if (nm == "failure" || nm == "error" || nm == "skipped") { child = nm; msg = attr(" " tag, "message"); txt = dec(rest); if (slf) endchild(); next }
    if (!slf) skip = nm }
  END { ended() }'
cases() { G show "$1" 2>/dev/null | awk "$CA"; }
iswhole() { cases "$1" | grep -q "^whole${TAB}1\$"; }
# newest <base>: the highest attempt number of the reports <base>-<k>. older <id> <commit>: the ids of the well-formed attempts at that commit before
# the attempt <id>, the newest first. Each row is read from the newest of them all that holds it (RDF, below): these are what a head's evidence, GitHub
# manual's and a close's chunk read beside the newest. In GitHub manual an id that is no attempt has none before it
newest() { G for-each-ref --format='%(refname:lstrip=3)' "refs/heads/vid-results/$1-*" 2>/dev/null | sed -n "s/^$1-\([0-9][0-9]*\)\$/\1/p" | sort -n | tail -n 1; }
older() ( _ob=${1%-*}; _ok=${1##*-}; case $_ok in ''|*[!0-9]*) exit 0 ;; esac
  [ -z "$MAN" ] || case $1 in req-*) ;; *) _oh=${_ob##*-}; [ "${#_oh}" -ge 7 ] || exit 0; case $(awk -F'\t' -v i="$1" '$1 == i { print $2 }' "$T/rl") in "$_oh"*) ;; *) exit 0 ;; esac ;; esac
  G for-each-ref --format='%(refname:lstrip=3)' "refs/heads/vid-results/$_ob-*" 2>/dev/null | awk -v b="$_ob-" -v k="$_ok" 'index($0, b) == 1 { n = substr($0, length(b) + 1); if (n ~ /^[0-9]+$/ && n + 0 < k + 0) print n }' | sort -rn | while read -r _oj; do ! form "$_ob-$_oj" "$2" < /dev/null || echo "$_ob-$_oj"; done )
# ticket <n>: KIND, ENGS (primary first), $T/tk: `row id kind marks transitions`, `reg id`, `lft id`, `flt id`; the rows left to the closes this ticket
# has touched (arm_, .vid/results/armed-<n>.txt) are regression rows too
ticket() { F=.vid/tw/out/issue-$1.md; [ -f "$F" ] || die "no published ticket at $F"
  { sed -n '/^> /p' ".vid/tw/out/noted-$1.md" 2>/dev/null || :; tkw "$1"; } | awk -F'|' "$CASF"'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    s != "Rows" && /^> .*[|] *cases:/ { a = tr(substr($1, 3)); id = (a ~ /^[A-Z]+-[0-9]/) ? a : tr($2); if (id ~ /^[A-Z]+-[0-9]+$/) CO[id] = ctls($0) }   # a row shown here that is none of its own
    /^## / { s = substr($0, 4); next }
    s == "Header" && /^- kind: / { print "kind\t" substr($0, 9); next }
    s == "Engines" && /^- (primary|also): / { sub(/^- [a-z]+: /, ""); print "eng\t" $0; next }
    s == "Rows" && /^> / { a = tr(substr($1, 3)); b = tr($2); if (a ~ /^[A-Z]+-[0-9]/) { id = a; k = b } else { id = b; k = a }; CO[id] = ctls($0); o[++n] = id; K[id] = k; t = 0; p = index($0, "transitions:")
      if (p) { r = " " substr($0, p + 12); while ((q = index(r, " " (t + 1) ". ")) > 0) { r = substr(r, q + 1); t++ } } N[id] = t; next }
    s == "Rows" && match($0, /^- [^ ]+ marks: /) { split($0, w, " "); m = substr($0, RLENGTH + 1); gsub(/\t/, " ", m); M[w[2]] = m; next }
    s == "Rows" && /^- [A-Z]+-[0-9]+ could not run there: / { split($0, w, " "); print "unrun\t" w[2]; next }   # PB-5: a staging run row that could not run there
    s == "Regression rows" && /^- [A-Z]+-[0-9]/ { split($0, w, " "); print "reg\t" w[2]; next }
    s == "Left to the closes" && /^- [A-Z]+-[0-9]/ { split($0, w, " "); print "lft\t" w[2]; next }
    s == "Faulted rows" && /^- [A-Z]+-[0-9]/ { split($0, w, " "); sub(/:$/, "", w[2]); print "flt\t" w[2]; if ((x = casl($0)) != "") print "cas\t" w[2] "\t" x "\t" CO[w[2]]; next }
    END { for (i = 1; i <= n; i++) if (M[o[i]] !~ /^retired;/) printf "row\t%s\t%s\t%s\t%d\n", o[i], K[o[i]], (M[o[i]] == "" ? "-" : M[o[i]]), N[o[i]]; for (r in M) if (M[r] ~ /^retired;/) print "rtd\t" r }' > "$T/tk"
  [ ! -s ".vid/results/armed-$1.txt" ] || sed "s/^/reg$TAB/" ".vid/results/armed-$1.txt" >> "$T/tk"
  # GM-3 U4, GM-4 E2: RTD, the tests the ticket lists retired (their marks, and its newest log line's retired=): no row of the read, and
  # no evidence beside the ticket's own (a regression or faulted line, retested:, a fault folder) brings one back
  { sed -n "s/^rtd$TAB//p" "$T/tk"; awk -v n="$1" '($1 == "published" || $1 == "amended") && $2 == n { l = $0 } END { k = split(l, w, " "); for (i = 3; i <= k; i++) if (w[i] ~ /^retired=/) { m = split(substr(w[i], 9), q, ","); for (j = 1; j <= m; j++) if (q[j] != "" && q[j] != "-") print q[j] } }' .vid/tw/log 2>/dev/null; } | sort -u > "$T/rtd"
  RTD=" $(tr '\n' ' ' < "$T/rtd")"; awk -F'\t' -v R="$RTD" '!(($1 == "reg" || $1 == "lft" || $1 == "flt" || $1 == "cas") && index(R, " " $2 " "))' "$T/tk" > "$T/tk2" && mv "$T/tk2" "$T/tk"
  KIND=$(sed -n "s/^kind$TAB//p" "$T/tk" | head -n 1); ENGS=$(sed -n "s/^eng$TAB//p" "$T/tk" | tr '\n' ' ')
  if [ -n "$ENGS" ] && grep -q '^engine-split ' .vid/tw/handed 2>/dev/null; then for e in $(sed -n 's/^engines \([^|]*\)|.*/\1/p' .vid/tw/handed | tail -n 1); do case " $ENGS " in *" $e "*) ;; *) ENGS="$ENGS$e " ;; esac; done; fi; }   # R11: every declared engine, once a row has split
# form <id> <asked commit, or empty>: WHY says why the report may not be read, with exit 1. With KIND empty it leaves the cases files alone
# FB-3 A1.1, A1.5 (GitHub manual): a result report (any id but a red, run, grade, sort, deploy or stopped one's), a red, a close chunk's and a
# deploy report are by anyone (mform); a grade and a sort are ViD's own review (github.sh own-refs), by GR and SR as before
form() { R=refs/heads/vid-results/$1; WHY=''; if [ -n "$MAN" ]; then case $1 in grade-*|sort-*) ;; *) mform "$1" "$2"; return ;; esac; fi
  case $1 in red-*) FN=results.txt; BY=TM ;; pr-*|step-*|req-*) FN=results.txt; BY=TM ;; grade-pr-*|grade-step-*) FN=grade.txt; BY=GR ;; grade-[0-9]*) FN=grade.txt; BY=GR ;; sort-pr-*|sort-step-*) FN=sorted.txt; BY=SR ;; deploy-[0-9]*) FN=report.txt; BY=DP ;; *) WHY="not a T2, head report, head grade, sort report, run report or deploy report: $1"; return 1 ;; esac
  G rev-parse -q --verify "$R" > /dev/null 2>&1 || { WHY="no branch vid-results/$1"; return 1; }
  x=$(G ls-tree -r --name-only "$R" | grep -v "^$1/" | head -n 1 || true); [ -z "$x" ] || { WHY="the branch holds more than its folder: $x"; return 1; }
  G cat-file -e "$R:$1/$FN" 2>/dev/null || { WHY="no $FN"; return 1; }
  x=$(G show "$R:$1/$FN" | head -n 1); [ "$x" = "by: $BY" ] || { WHY="the first line of $FN is not by: $BY: $x"; return 1; }
  c=$(G show "$R:$1/$FN" | sed -n 's/^commit: *//p' | head -n 1); [ -n "$c" ] || { WHY="$FN names no commit"; return 1; }
  G cat-file -e "$c^{commit}" 2>/dev/null || { WHY="the code repository lacks the commit $c"; return 1; }
  case $1 in red-*) ;; req-*|grade-[0-9]*|deploy-[0-9]*) [ -n "$2" ] && [ "$c" = "$2" ] || { WHY="the commit $c is not the one asked for, ${2:-none}"; return 1; } ;; *) h=${1%-*}; h=${h##*-}
    if [ -n "$2" ]; then [ "$c" = "$2" ] || { WHY="the commit $c is not the one asked for, $2"; return 1; }
    else case $c in "$h"*) ;; *) WHY="the commit $c is not this report's head, $h"; return 1 ;; esac; fi ;; esac
  case $1 in sort-pr-*|sort-step-*) x=$(G show "$R:$1/$FN" | awk 'NR > 2 && !/^[^ ]+ (test it|note it|drop it|prove it real) — / { print; exit }'); [ -z "$x" ] || { WHY="a line of sorted.txt holds none of the four words: $x"; return 1; } ;; esac   # 0.26.11.1.3 (R3): prove it real
  case $1 in pr-*|step-*) x=$(G show "$R:$1/$FN" | sed -n 's/^retested: *//p' | tr -d '\r' | sed "$WHYL" | tr ' ' '\n' | grep -v '^$' | grep -Ev '^[A-Z]+-[0-9][A-Za-z0-9-]*$' | head -n 1 || true); [ -z "$x" ] || { WHY="a retested: line holds more than row ids: $x"; return 1; } ;; esac   # read carries it, for the decider
  case $1 in req-*) for e in $CE; do iswhole "$R:$1/cases-$e.xml" || { WHY="no whole cases file for $e"; return 1; }; done; return 0 ;; esac   # a close chunk's report: every engine of its chunk
  [ "$FN" = results.txt ] && [ -n "$KIND" ] || return 0
  E=$ENGS; case $1 in red-*) E=${ENGS%% *} ;; *) [ "$KIND" != skeleton ] || { E=$(G show "$R:$1/$FN" | sed -n 's/^engines: *//p' | head -n 1); [ -n "$E" ] || { WHY='a skeleton head report declares no engines'; return 1; }; } ;; esac
  for e in $E; do iswhole "$R:$1/cases-$e.xml" || { WHY="no whole cases file for $e"; return 1; }; done
  case $1 in pr-*|step-*) folds_ "$R:$1"; while IFS=$TAB read -r _fd _fr <&7; do [ -n "$_fr" ] || continue; G cat-file -e "$R:$1/faults/$_fd/inconclusive.txt" 2>/dev/null || iswhole "$R:$1/faults/$_fd/cases-${E%% *}.xml" || { WHY="no whole cases file for ${E%% *} in faults/$_fd"; return 1; }; done 7< "$T/fo" ;; esac; }
# folds_ <a report's folder, rev:path> (SP-F73): $T/fo, each folder under its faults/, `<folder> TAB <the row it is of>`: the id that is its name,
# else the longest one its name begins with before `-<words>`, another break of that row; none, and the field is empty. The ids ($T/kn, read once
# a call, only with a folder there) are those the ticket holds, a retired one's too, and the inventory's, each journey's transitions with them
folds_() { G -c core.quotePath=off ls-tree -d --name-only "$1/faults" > "$T/fl" 2>/dev/null || : > "$T/fl"; : > "$T/fo"; [ -s "$T/fl" ] || return 0
  [ -f "$T/kn" ] || { sed "s/^/rtd$TAB/" "$T/rtd"; cat "$T/tk"; invat_ | sed -n '/^```vid-inventory/,/^```$/p'; } | awk 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    /^(row|reg|flt|unrun|rtd)\t/ { split($0, a, "\t"); print a[2]; if (a[1] == "row") for (i = 1; i <= a[5]; i++) print a[2] "-T" i; next }
    /^[ \t]*#/ { next } { split($0, a, "|"); id = tr(a[1]); if (id !~ /^[A-Z]+-[0-9][A-Za-z0-9-]*$/) id = tr(a[2]); if (id !~ /^[A-Z]+-[0-9][A-Za-z0-9-]*$/) next; print id
      p = index($0, "transitions:"); if (p) { t = 0; r = " " substr($0, p + 12); while ((q = index(r, " " (t + 1) ". ")) > 0) { r = substr(r, q + 1); print id "-T" (++t) } } }' > "$T/kn"
  awk 'FILENAME == ARGV[1] { K[$0] = 1; next } { r = ($0 in K) ? $0 : ""; for (p = length($0) - 1; r == "" && p > 1; p--) if (substr($0, p, 1) == "-" && (substr($0, 1, p - 1) in K)) r = substr($0, 1, p - 1); print $0 "\t" r }' "$T/kn" "$T/fl" > "$T/fo"; }
# mform <id> <asked commit, or empty> (GitHub manual): the first line of results.txt (a deploy report's report.txt) `by: <anyone>`, a commit: the
# code repository holds (the asked one's, or one with its very files; a close chunk's and a deploy's the asked one itself), and but for a
# deploy at least one whole results file with a test case (load); the rest chunk p1cx alone may hold none (RESULTS-FORMAT). Nothing else refuses
mform() { FN=results.txt; case $1 in stopped-*) WHY="not a results, red, run or deploy report: $1"; return 1 ;; deploy-[0-9]*) FN=report.txt ;; esac
  G rev-parse -q --verify "$R" > /dev/null 2>&1 || { WHY="no branch vid-results/$1"; return 1; }
  _x=$(G ls-tree --name-only "$R" | grep -vxF -e "$1" | head -n 1 || true); [ -z "$_x" ] || { WHY="the branch holds more than its folder: $_x"; return 1; }
  G cat-file -e "$R:$1/$FN" 2>/dev/null || { WHY="no $FN"; return 1; }; G show "$R:$1/$FN" | tr -d '\r' > "$T/mf"
  _x=$(head -n 1 "$T/mf"); case $_x in 'by: '*[!\ ]*) ;; *) WHY="the first line of $FN is not by: <who made it>: $_x"; return 1 ;; esac
  _c=$(sed -n 's/^commit: *//p' "$T/mf" | head -n 1 | sed 's/ *$//'); [ -n "$_c" ] || { WHY="$FN names no commit"; return 1; }
  _x=$(G rev-parse -q --verify "$_c^{commit}" 2>/dev/null) || { WHY="no branch of the code repository holds the commit $_c"; return 1; }; _c=$_x
  case $1 in red-*) ;; *) [ -z "$2" ] || [ "$_c" = "$2" ] || { case $1 in req-*|deploy-*) false ;; *) [ "$(tid "$_c")" = "$(tid "$2")" ] ;; esac; } || { WHY="the commit $_c is not the one asked for, $2"; return 1; } ;; esac
  case $1 in req-*|deploy-*) [ -n "$2" ] || { WHY="the commit $_c is not the one asked for, none"; return 1; } ;; esac
  [ "$FN" = results.txt ] || return 0; load "$1"; case $1 in req-*-p1cx-*) _m=0 ;; *) _m=1 ;; esac
  awk -F'\t' -v m="$_m" '$2 == 1 && $3 >= m { f = 1 } END { exit !f }' "$T/cx/$1/names" || { WHY='no whole results file with a test case (an .xml at the top of its folder)'; return 1; }; }
# tid <commit>: its tree's id, read from the commit object alone (.vid/code holds no tree of the code). load <id>: every .xml at the top of its
# folder read once, $T/cx/<id>/<k> its cases and a line of names: `<k> TAB <1 when whole> TAB <its cases> TAB <its name>`
tid() { G log -1 --format=%T "$1" 2>/dev/null; }
load() { [ ! -f "$T/cx/$1/names" ] || return 0; mkdir -p "$T/cx/$1"; : > "$T/cx/$1/names"; _k=0
  G -c core.quotePath=off ls-tree "refs/heads/vid-results/$1:$1" 2>/dev/null | awk -F'\t' '$1 ~ /^100/ && tolower($2) ~ /[.]xml$/ { print $2 }' > "$T/cx/$1/ls"
  while IFS= read -r _lf <&5; do _k=$((_k + 1)); cases "refs/heads/vid-results/$1:$1/$_lf" > "$T/cx/$1/$_k"; printf '%s\t%s\t%s\t%s\n' "$_k" "$(grep -c "^whole${TAB}1\$" "$T/cx/$1/$_k" || true)" "$(grep -c "^c$TAB" "$T/cx/$1/$_k" || true)" "$_lf" >> "$T/cx/$1/names"; done 5< "$T/cx/$1/ls"; }
# pushf <id> <head> [f]: its files' cases into the stream, each headed by <head>, with f by <head> and `<id>:<file>`; of a file that is not whole
# the failed and errored cases alone, so it can fail a row and never pass one
pushf() { while IFS=$TAB read -r _k _w _n _f <&5; do [ "$_n" -gt 0 ] || continue; _h=$2; [ -z "${3:-}" ] || _h="$2$TAB$1:$_f"
    awk -F'\t' -v h="$_h" -v w="$_w" '$1 == "c" && (w == 1 || $3 == "failed" || $3 == "errored") { print h "\t" $2 "\t" $3 "\t" $4 "\t" $5 }' "$T/cx/$1/$_k"; done 5< "$T/cx/$1/names" >> "$T/in"; }
# tallyf <id>: ` <file> <its tally>;` for each of its files with a case
tallyf() { while IFS=$TAB read -r _k _w _n _f <&5; do [ "$_n" -gt 0 ] || continue; printf ' %s %s%s;' "$_f" "$(awk -F'\t' '$1 == "c" { t[$3]++ } END { printf "%d passed, %d failed, %d errored, %d skipped", t["passed"], t["failed"], t["errored"], t["skipped"] }' "$T/cx/$1/$_k")" "$([ "$_w" = 1 ] || echo ', not whole')"; done 5< "$T/cx/$1/names"; }
# rlist (GitHub manual), once a call: $T/rl, every result report's `<id> TAB <its full commit> TAB <that commit's tree id>`, the two empty when
# its results.txt names no commit the code repository holds. attempts, a filter of such lines with `@` first on the ones wanted: of each
# attempt (an id that ends -<the first 7 or more characters of its own commit>-<k>, each report by its own; one of that base that names
# no commit with them) the newest alone, any other id itself. atids <full
# commit>: the reports at it: their commit is it, or holds its very files; each refused one among them too
rlist() { [ ! -f "$T/rl" ] || return 0; G for-each-ref --format='%(refname:lstrip=3)' refs/heads/vid-results/ 2>/dev/null | grep -vE '^(red|req|grade|sort|deploy|stopped)-' > "$T/ri" || true
  sed 's|^|refs/heads/vid-results/|' "$T/ri" | tr '\n' '\0' | xargs -0 -n 200 sh -c '[ $# -eq 0 ] || git --git-dir=.vid/code grep -I -E --no-color --no-line-number --no-column --no-heading --no-break --no-recurse-submodules "^commit:" "$@" -- "*/results.txt" || :' x 2>/dev/null | awk '{ p = index($0, ":"); r = substr($0, 1, p - 1); sub(/^refs\/heads\/vid-results\//, "", r); x = substr($0, p + 1); if (index(x, r "/results.txt:") != 1 || (r in s)) next; s[r] = 1
    x = substr(x, length(r) + 14); sub(/^commit: */, "", x); sub(/[ \t\r]*$/, "", x); if (x ~ /^[0-9a-f]+$/) print x "^{commit} " r }' > "$T/rc"
  G cat-file --batch-check='%(objectname) %(objecttype) %(rest)' < "$T/rc" 2>/dev/null | awk '$2 == "commit" && NF == 3 { print $3 "\t" $1 }' > "$T/rf"
  : > "$T/rt"; [ ! -s "$T/rf" ] || cut -f2 "$T/rf" | sort -u | G log --no-walk --stdin --format='%H%x09%T' > "$T/rt" 2>/dev/null || true
  awk -F'\t' -v F="$T/rf" -v TR="$T/rt" 'BEGIN { while ((getline l < TR) > 0) { split(l, x, "\t"); t[x[1]] = x[2] } while ((getline l < F) > 0) { split(l, x, "\t"); c[x[1]] = x[2] } } { print $1 "\t" c[$1] "\t" t[c[$1]] }' "$T/ri" > "$T/rl.n"; mv "$T/rl.n" "$T/rl"; }
attempts() { awk -F'\t' '{ id = $2; k = id; sub(/.*-/, "", k); b = id; sub(/-[^-]*$/, "", b); h = b; sub(/.*-/, "", h); n++; I[n] = id; W[n] = ($1 == "@"); B[n] = ""; if (k !~ /^[0-9]+$/) next; N[n] = k + 0
    if (length(h) >= 7 && $3 != "" && index($3, h) == 1) { B[n] = b; A[b] = 1 } else if ($3 == "") U[n] = b }
  END { for (i = 1; i <= n; i++) { if ((i in U) && (U[i] in A)) B[i] = U[i]; if (B[i] == "") continue; if (!(B[i] in M) || N[i] > M[B[i]]) M[B[i]] = N[i]; if (W[i]) G[B[i]] = 1 }
    for (i = 1; i <= n; i++) if (B[i] == "") { if (W[i]) print I[i] } else if ((B[i] in G) && N[i] == M[B[i]]) print I[i] }'; }
atids() { rlist; awk -F'\t' -v c="$1" -v t="$(tid "$1")" '{ print (($2 != "" && ($2 == c || (t != "" && $3 == t))) ? "@" : "-") "\t" $1 "\t" $2 }' "$T/rl" | attempts; }
# hits <id>: a case of the report names one of the rows of $T/hr (a line each); kept in $T/hit.<id>. HT, the matching, as the evidence's
hits() { [ -f "$T/hit.$1" ] || { load "$1"; cat "$T/cx/$1/"[0-9]* 2>/dev/null | awk -F'\t' -v H="$T/hr" "$HT"' BEGIN { while ((getline l < H) > 0) r[++n] = l } $1 == "c" && !f { x = norm($2); for (i = 1; i <= n && !f; i++) if (hit(x, r[i])) f = 1 } END { print f + 0 }' > "$T/hit.$1"; }; [ "$(cat "$T/hit.$1")" = 1 ]; }
HT=$(hitf)
CASF='function casl(l) { if (!match(l, /: a break for each of its cases( [[][0-9]+[]])+,/)) return ""; l = substr(l, RSTART, RLENGTH - 1); sub(/^[^[]*/, "", l); return l }
    function ctls(l,   o) { o = ""; while (match(l, /[[][0-9]+[]][ \t]*control:/)) { o = o (o == "" ? "" : " ") substr(l, RSTART, index(substr(l, RSTART), "]")); l = substr(l, RSTART + RLENGTH) } return o }
    '
# the testing strategy, part K: partre, the name of one part of the row id: `case 3` or `failure 2`, in any words around it, or its number as the
# row's own line writes it, right after the row's id: `ROW-012 [3] …`, `ROW-012 (2) …` (a number in brackets elsewhere is a runner's own); elsewhere, that a case's name is of a
# part of the row that another step or a deploy shows, or the owner gave up (ld: laterl's lines): skipped, it is no case of the row, in a decision or a close
LTF='  function partre(t, id,   n, f) { n = substr(t, 2, length(t) - 2); f = (t ~ /^\(/); id = tolower(id); gsub(/[-_.]/, "[-_.]?", id)
    return "(^|[^a-z])" (f ? "failure" : "case") "[^a-z0-9]*0*" n "([^0-9]|$)|(^|[^a-z0-9])" id "(-t[0-9]+)?[ \t]+(" (f ? "[(][0-9]+[)]" : "[[][0-9]+[]]") "[ \t]*)*" (f ? "[(]" n "[)]" : "[[]" n "[]]") }
  function elsewhere(id, name,   i, x, t) { sub(/-T[0-9]+$/, "", id); for (i = 1; i <= nld; i++) if (ldr[i] == id) { x = ldp[i]; while (match(x, /^[[(][0-9]+[])]/)) { t = substr(x, 1, RLENGTH); x = substr(x, RLENGTH + 1); if (tolower(name) ~ partre(t, id)) return 1 } } return 0 }'
# RDF, one rule for a head, GitHub manual's reports and a close's chunk: a row (or a journey's transition) is read, in each engine, from the newest attempt
# of a report that holds a case of it, an attempt made before the row was amended (of) left out; one that no newer attempt holds keeps what the attempt before
# it said, passed or failed. A set is one attempt's cases in one engine (or file): aset names its report's group, its number, its engine where the
# file's name says one, its id. past: a newer attempt holds the row, so the set says nothing of it; cur, of a group of one engine, the set the row is read from
RDF='  function aset(s, g, k, e, r) { if (s in ag) return; ag[s] = g; ak[s] = k + 0; ae[s] = e; ar[s] = r; al[g, ++an[g]] = s }
  function holds(s, u,   i) { for (i = 1; i <= nc[s]; i++) if (hit(cn[s, i], u) && !(nld && cs[s, i] == "skipped" && elsewhere(u, cr[s, i]))) return 1; return 0 }
  function before(s, u,   b) { b = u; sub(/-T[0-9]+$/, "", b); return ((u SUBSEP ar[s]) in of) || ((b SUBSEP ar[s]) in of) }
  function past(s, u,   g, i, q) { g = ag[s]; for (i = 1; i <= an[g]; i++) { q = al[g, i]; if (ak[q] > ak[s] && ak[q] <= TOP && (ae[q] == ae[s] || ae[q] == "" || ae[s] == "") && !before(q, u) && holds(q, u)) return 1 } return 0 }
  function cur(g, u,   i, q, b) { if (an[g] == 1) return al[g, 1]; b = ""; for (i = 1; i <= an[g]; i++) { q = al[g, i]; if (ak[q] <= TOP && (b == "" || ak[q] > ak[b]) && !before(q, u) && holds(q, u)) b = q } return b }'
latert() { [ ! -s .vid/plan/later ] || laterof "$N" | awk -F'\t' '{ print "lt\t" $2 "\t" $3 }'; }
laterl() { [ ! -s .vid/plan/later ] || awk -F'\t' '$4 != "shown" { print "ld\t" $1 "\t" $2 }' .vid/plan/later; }
# at <ticket> [<commit>] (GitHub manual): the result reports at that commit whose form is right, an id a line; with no commit, the newest
# commit of main's first-parent line at which one holds a case of one of the ticket's rows
cmd_at() { [ -n "$MAN" ] && [ -n "${1:-}" ] || die 'usage — sh checks/results.sh at <ticket> [<commit>] (GitHub manual)'; KIND=''; ticket "$1"; cut -f1,2 "$T/tk" | sed -n "s/^row$TAB//p" > "$T/hr"
  if [ -n "${2:-}" ]; then for i in $(atids "$2"); do ! form "$i" "$2" || echo "$i"; done; return 0; fi
  rlist; G log --first-parent --format='%H%x09%T' refs/heads/main 2>/dev/null | awk -F'\t' -v L="$T/rl" 'BEGIN { while ((getline l < L) > 0) { split(l, x, "\t"); if (x[2] != "") { c[x[2]] = 1; t[x[3]] = 1 } } } ($1 in c) || ($2 in t) { print $1 }' > "$T/fpc"
  while read -r x <&6; do for i in $(atids "$x"); do form "$i" "$x" || continue; for i in $i $(older "$i" "$x"); do if hits "$i"; then echo "$x"; return 0; fi; done; done; done 6< "$T/fpc"; }
sl() { G show "$R:$1/results.txt" | sed -n "s/^$2: *//p"; }
# the testing strategy, part P: a retested: line's `| why: weak|wrong|changed` after its ids (WHYL, a sed command taking it off). rets <id>: those lines' ids
# alone; retw <id>: `<row> <why>` for each id, `unsaid` where its line has no why, kept as the evidence's `retested-why:` line
WHYL='s/[[:space:]]*|[[:space:]]*why:[[:space:]]*\(weak\)[[:space:]]*$//; s/[[:space:]]*|[[:space:]]*why:[[:space:]]*\(wrong\)[[:space:]]*$//; s/[[:space:]]*|[[:space:]]*why:[[:space:]]*\(changed\)[[:space:]]*$//'
rets() { sl "$1" retested | tr -d '\r' | sed "$WHYL"; }
retw() { sl "$1" retested | tr -d '\r' | awk '{ w = "unsaid"; if (match($0, /[|][ \t]*why:[ \t]*(weak|wrong|changed)[ \t]*$/)) { w = substr($0, RSTART); sub(/^[|][ \t]*why:[ \t]*/, "", w); sub(/[ \t]*$/, "", w); $0 = substr($0, 1, RSTART - 1) } for (i = 1; i <= NF; i++) if ($i ~ /^[A-Z]+-[0-9][A-Za-z0-9-]*$/) print $i " " w }' | paste -sd ',' - | sed 's/,/, /g'; }
# FB-3 A2: skips, the report branches left out (github.sh results-fetch, .vid/round/reports-skipped), each `<id> TAB <its number or -> TAB
# <commit> TAB <author> TAB <date> TAB <why>`; an id's number is its first part between hyphens that is digits alone, a stopped- id's none.
# units <n>: a ticket's numbers, a line each: its own, its sub-issues' at every depth, its pull requests' (GitHub manual).
# left <n> [<p>] [<commit>]: those of the skips that are the ticket's: any id of one of its numbers in GitHub manual; with a pull request (GitHub
# auto) `red-<n>-`, `pr-<p>-`, `grade-pr-<p>-` and `sort-pr-<p>-` alone. FB-3 A1.1 (GitHub manual): each result report whose form is refused too, at
# the commit, or under one of the ticket's numbers with no commit to place it by (with no commit named, each under one of its numbers)
skips() { [ -s .vid/round/reports-skipped ] || return 0; awk -F'\t' '{ n = "-"; if ($1 !~ /^stopped-/) { k = split($1, p, "-"); for (i = 1; i <= k; i++) if (p[i] ~ /^[0-9]+$/) { n = p[i]; break } } print $1 "\t" n "\t" $2 "\t" $3 "\t" $4 "\t" $5 }' .vid/round/reports-skipped; }
subs() { echo "$1"; [ ! -f .vid/round/read ] || awk -F'\t' -v n="$1" '$1 == "sub" && $2 == n { print $4 }' .vid/round/read; }   # its own number and its sub-issues'
units() { [ -f .vid/round/read ] || { echo "$1"; return 0; }; { sh "$HERE/decide.sh" umap 2>/dev/null | awk -F'\t' -v n="$1" '$2 == n { print "u\t" $1 }'; cat .vid/round/read; } | awk -F'\t' -v n="$1" 'BEGIN { M[n] = 1 } $1 == "u" { M[$2] = 1; next } $1 == "sub" && $2 == n { M[$4] = 1 } ($1 == "open" || $1 == "merged") { P[$2] = $3 } END { for (p in P) if (P[p] in M) M[p] = 1; for (x in M) print x }' | sort -n; }
left() { skips > "$T/sk"; [ -s "$T/sk" ] || [ -n "$MAN" ] || return 0; if [ -n "${2:-}" ]; then awk -F'\t' -v n="$1" -v p="$2" '$1 ~ ("^(red-" n "|(grade-|sort-)?pr-" p ")-") { print $1 "\t" $6 }' "$T/sk"
  else units "$1" > "$T/un"; awk -F'\t' 'FILENAME == ARGV[1] { U[$1] = 1; next } $2 in U { print $1 "\t" $6 }' "$T/un" "$T/sk"
    rlist; { [ -z "${3:-}" ] || atids "$3"; awk -F'\t' -v c="${3:-}" 'FILENAME == ARGV[1] { U[$1] = 1; next } c != "" && $2 != "" { next } { k = split($1, p, "-"); for (i = 1; i <= k; i++) if (p[i] ~ /^[0-9]+$/) { if (p[i] in U) print $1; break } }' "$T/un" "$T/rl"; } | sort -u > "$T/lf"
    while read -r i <&6; do form "$i" "${3:-}" || printf '%s\t%s\n' "$i" "$WHY"; done 6< "$T/lf"; fi; }
# skipped: each left-out branch, `<id> TAB <the flag's words>`; skipped --ticket <n> [--at <commit>]: the ticket's, a `report left out — …` line each
cmd_skipped() { if [ "${1:-}" = --ticket ] && [ -n "${2:-}" ]; then left "$2" '' "${4:-}" | while IFS=$TAB read -r i y; do echo "report left out — vid-results/$i: $y"; done; return 0; fi; [ $# -eq 0 ] || die 'usage — sh checks/results.sh skipped [--ticket <n>]'
  skips | while IFS=$TAB read -r i n c a d y; do [ "$n" = - ] && o='' || o=" reports on #$n"; printf "%s\tthe branch vid-results/%s (its newest commit %s by %s, %s)%s: %s. Put the report's files in a folder named %s on that branch and push it again; whatever else the branch holds is not read.\n" "$i" "$i" "$(printf %s "$c" | cut -c1-12)" "$a" "$d" "$o" "$y" "$i"; done; }
# FB-6 A2.2: missing --ticket <n> --at <commit> (GitHub manual), in one line what no result at a commit of main lacks, and the pull request merged as it whose
# last commit holds the same files (the tree id, read from the commit object)
cmd_missing() { [ -n "$MAN" ] && [ "${1:-}" = --ticket ] && [ -n "${2:-}" ] && [ "${3:-}" = --at ] && [ -n "${4:-}" ] || die 'usage — sh checks/results.sh missing --ticket <n> --at <commit> (GitHub manual)'
  printf 'no result report that can be read is at %s, or at a commit with its very files' "$(printf %.12s "$4")"; _t=$(tid "$4" || true)
  [ -z "$_t" ] || awk -F'\t' -v c="$4" '$4 == c && $3 != c { print $1 " " $3 }' .vid/decide/unit-merges 2>/dev/null | while read -r _p _h; do [ "$(tid "$_h" || true)" = "$_t" ] || continue
    printf " — pull request #%s's last commit, %s, holds the same files: a report at it counts" "$_p" "$(printf %.12s "$_h")"; break; done; echo; }
# FB-5 B1.8: lacks, from the evidence file and the reports at the commit: a transition no test names, a row's id written with other digits, results
# older than a row's amendment, a report's branch, a file or a break's folder left out, no engine named. Read for the owner alone; it changes nothing
cmd_lacks() { [ -n "$MAN" ] && [ "${1:-}" = --ticket ] && [ -n "${2:-}" ] && [ "${3:-}" = --at ] && [ -n "${4:-}" ] || die 'usage — sh checks/results.sh lacks --ticket <n> --at <commit> (GitHub manual)'
  N=$2; HD=$(G rev-parse -q --verify "$4^{commit}" 2>/dev/null || echo "$4"); E=.vid/results/step-$N-$(printf %.12s "$HD").txt; [ -f "$E" ] || return 0; KIND=''; : > "$T/lc"
  awk -F'\t' 'NF == 6 { if ($6 ~ /(^|; )no case($|;)/) print $1; n = split($6, w, /; /); for (i = 1; i <= n; i++) if (w[i] ~ /^T[0-9]+: no case$/) { t = w[i]; sub(/:.*/, "", t); print $1 "-" t } }' "$E" > "$T/ln"
  [ ! -s "$T/ln" ] || for i in $(atids "$HD"); do form "$i" "$HD" || continue; for i in $i $(older "$i" "$HD"); do awk -F'\t' '$1 == "c" { print $2 }' "$T/cx/$i/"[0-9]*; done; done > "$T/lc"
  awk 'function out(s) { if (!d[s]++) print s }
    FILENAME == ARGV[1] { if (!s[$0]++) { o[++n] = $0; b = $0; sub(/-T[0-9]+$/, "", b); B[n] = b } next }
    { for (i = 1; i <= n; i++) { b = B[i]; if ((b in W) || !match(b, /-[0-9]+$/)) continue; p = substr(b, 1, RSTART - 1); k = substr(b, RSTART + 1); sub(/^0+/, "", k); if (k == "") k = "0"; gsub(/-/, "[-_.]", p)
        if (match($0, "(^|[^A-Za-z0-9])" p "[-_.]0*" k "($|[^A-Za-z0-9])")) { x = substr($0, RSTART, RLENGTH); sub(/^[^A-Za-z0-9]/, "", x); sub(/[^A-Za-z0-9]$/, "", x); y = x; gsub(/[_.]/, "-", y); if (y != b) W[b] = x } } }
    END { t = ""; for (i = 1; i <= n; i++) if (B[i] in W) out(B[i] " written " W[B[i]]); else if (o[i] != B[i]) t = t (t == "" ? "" : " ") o[i]; if (t != "") print t ": no test of its own name" }' "$T/ln" "$T/lc"
  awk -F'\t' 'NF == 6 && $6 ~ /since its amendment/ { r = r (r == "" ? "" : " ") $1 } END { if (r != "") print r ": results older than its amendment" }' "$E"
  sed -n 's/^report skipped \([^ ]*\) \(.*\)$/vid-results\/\1 left out: \2/p' "$E"
  sed -n "s/^report head \([^ ]*\) read:\(.*\)\$/\1$TAB\2/p" "$E" | awk -F'\t' '{ n = split($2, w, /;/); for (i = 1; i <= n; i++) if (w[i] ~ /, not whole$/) { f = w[i]; sub(/^ /, "", f); sub(/ [0-9]+ passed, .*$/, "", f); print $1 " " f ": not whole" } }'
  sed -n 's/^fault folder for no row: \(.*\)$/faults\/\1: a break of no row/p' "$E"
  grep -q '^engines: ' "$E" || echo 'no engine named'; }
# FB-3 A3: team [--hand], the text telling the team what its reports hold, for the owner to hand over: GitHub manual's rules (mform, pool, A1.5)
# in plain words, GitHub auto's own ids there; filled with the code repository and the label prefix. A change of those rules changes it here.
# --hand writes it to .vid/plan/TEAM-REPORTS.md too. The case team-text-join holds its ids and the reader's together
tmanual() { cat <<'W'
# What ViD reads from the team

How a ticket is reported and decided. Each report goes to the code repository, `@REPO@`, as a branch. ViD runs nothing there and
keeps no copy of the code.

## Your test results

A result report is one folder, pushed as a branch of its own:

- **The branch** is `vid-results/<id>` and holds a folder named exactly `<id>`. ViD reads that folder alone; whatever else the branch
  holds is neither read nor downloaded. A branch without that folder is left out, and the product owner is told.
- **The id** is yours to choose. It must not begin `red-`, `req-`, `grade-`, `sort-`, `deploy-` or `stopped-`. An id that ends with the
  first 7 or more characters of its own commit and a number, as `step-<ticket>-<commit12>-<k>` does, is an attempt: each row is
  read from the newest attempt, the highest number, that holds a test of it, so a second attempt may hold only the rows that lacked. Any
  other id is a report of its own.
- **`results.txt`** in the folder: its first line is `by: ` and whoever made it, a person, a group or an automated build; a line
  `commit: ` gives the full id of the commit the tests ran on, one the code repository holds.
- **At least one results file** in the folder itself: any `.xml` file with test cases in it, of any name, from any test suite, whole, in
  the form most test runners write (`testcase` elements, each with a `name`). Put in as many as you have.

Nothing else is asked of its form. A report with no results file cannot be read: it holds no result of any test.

**When it counts.** A report counts at the commit you ask about when its commit is that one, or holds the very same files: so the
results of a pull request's last commit count after a squash merge, when nothing else came in. A test that passed at other files is no
proof there, and the decision says where it passed. A test that an amendment of the ticket adds or changes counts only from reports
pushed after the amendment.

**How a row is found.** By the row's id in the test's name, with `-`, `_` and `.` counted as one character and neither a letter nor a
digit right before or after it: `test_ROW_012_adds_item` is of ROW-012, `test_ROW_0121` is not. A journey needs a test for each
transition, named by the transition's id (`ROW-012-T1`).

**How a row is read.** All the reports at the commit are read together, whoever made them and for whichever ticket. A row passes when
at least one file has a test of it, every test of it in that file passed, and no file has a failed or errored one. A test skipped in
another file, or one whose failure message begins `setup:`, stops nothing. The ticket's regression rows are read the same way.

## Read when you give it, never needed

- In `results.txt`: `covers: <rule row id> <number of places>` for a rule row, zero fails it; `stand-in: <what> — <test value> —
  <production value>` for each test difference; `engines: <the engines you run, the first one first>` and `environments: <n>` with
  the project's first ticket, the skeleton.
- A run of the tests before the product code, seen to fail: `red-<ticket or sub-issue>-<k>`, in the same form.
- A deliberate break: in a result report, a folder `faults/<row id>/` with the results files of that run and `control.txt`, the id of
  one row whose test should keep passing. A test that still passes under the break is too weak, and its row fails. Another break of the
  same row goes in `faults/<row id>-<words>/`, and each one counts. Any other folder there is not read.

## The pull requests

- Each begins `ticket: #` and the number of the ticket, or of one of its sub-issues. ViD's own review of a ticket reads what its merged
  pull requests changed, as GitHub shows it: one that names no ticket may not be found, and a ticket with none is not accepted.
- When the ticket asks for a Decisions section, each holds the line `Decisions:` and under it one line a technical decision,
  `- <what was chosen> | why: <the reason>`, or the one line `Decisions: none`.
- Any branch, any number of them, any kind of merge. You merge before you ask. Do not let one close the ticket's own issue.

## Asking, and the answer

Once the results are pushed, comment on the ticket's own issue, the first line and nothing more:

    vid: decide <the full id of a commit on main's own line>

A commit inside a merged branch is not on that line; a merge, a squashed commit or main's newest is. Once every row passes, ViD makes
its own review of the ticket, once; nothing is asked of you for it. The answer is a comment on the ticket: `ticket: accepted`, or
`ticket: not yet` with a line for each row. A `request` line asks for one added test. After a fix, push the results at the new commit
and ask there. A ticket is claimed by a comment `vid: claimed`, an assignee or a sub-issue. Product questions are a comment that begins
`Question:`; the label `@PX@blocked` only when the work cannot go on without the answer.

## Testing what a ticket asks: advice, nothing is checked

1. Each criterion lists its failures and its cases by number. Give each an end: tried, the same as another case and why, or a question
   to us.
2. Ask of each case: which other value, order or moment would the product handle by another way? What would also make this test pass
   though the rule is broken?
3. Check the effect itself, not the product's word for it. A check that nothing is left should have found something once.
4. What the ticket lists under *Not shown here* needs no proof now.
5. A criterion that refuses a right product: a comment beginning
   `Question: criterion — <its id> — <the text it contradicts, with its words, or what you tried and what came of it>`, then the rest.
   The product's owner answers it.

## When ViD asks for a run or a deploy

Each is an issue of its own, which says what to run and what to comment there. The ids are fixed here, and the commit is the one the
issue names, itself.

- **A step's or a stage's run, or one against a deployed product**, in chunks: `req-<ask issue>-<chunk>-<k>`, in the form above, its `by:` and its results files of any name.
  Run at least the tests your accepted results held for each row. When no test is left for the chunk of everything else (`p1cx`), its
  results file holds no test and `results.txt` the line `none left`.
- **A deploy**, after ViD's okay: `deploy-<okay issue>-<k>`, with `report.txt`, whose first lines are `by: ` and `commit: ` too. The okay
  says the rest it holds.

You are asked for no grade: ViD makes the stage's itself.

The full form of every file: ViD contract @CN@ (`contract/CONTRACT.md`), which the product owner can hand you.
W
}
tauto() { cat <<'W'
# What ViD reads from the dev side

Each report is one folder `<id>/`, pushed to the code repository, `@REPO@`, as the branch `vid-results/<id>`. ViD reads that folder alone; a
branch without it is left out. `<head12>` is the first 12 characters of the pull request's head, `<k>` the attempt, from 1. Each row of a head's run or a chunk's is read from the
newest attempt at the commit that holds a case of it, so a second attempt may hold only the rows that lacked. No other id is read.

| Report | Id | Its first file, and who it is by |
|---|---|---|
| The red run, the tests alone before the product code | `red-<ticket>-<k>` | `results.txt`, `by: TM`, with a `rows:` line |
| The head's run, and its breaks | `pr-<pull request>-<head12>-<k>` | `results.txt`, `by: TM` |
| The ticket's grade, once, at its first head | `grade-pr-<pull request>-<head12>-<k>` | `grade.txt`, `by: GR` |
| The sort of that grade's open lines | `sort-pr-<pull request>-<head12>-<k>` | `sorted.txt`, `by: SR` |
| A close's, a stage's or a staging run, a chunk | `req-<ask issue>-<chunk>-<k>` | `results.txt`, `by: TM` |
| A stage's grade, or one the owner asks | `grade-<ask issue>-<k>` | `grade.txt`, `by: GR` |
| A deploy | `deploy-<okay issue>-<k>` | `report.txt`, `by: DP` |
| The dev side stopped | `stopped-<k>` | `results.txt`, `by: DM` |

Each names its `commit:`, the commit it was made at, and a run has a whole `cases-<engine>.xml` for each engine asked. The ask for a decision
is a comment on the pull request, `vid: decide <the head's full commit>`; its description begins `ticket: #` and the ticket's number, and
holds a Decisions section. The label `@PX@blocked` only when the work cannot go on without an answer.

The full form of every file: ViD contract @CN@ (`contract/CONTRACT.md`).
W
}
cmd_team() { case "$#:${1:-}" in 0:|1:--hand) ;; *) die 'usage — sh checks/results.sh team [--hand]' ;; esac; _r=$(skey repo); _p=$(skey labels-prefix)
  { if [ -n "$MAN" ]; then tmanual; else tauto; fi; } | awk -v r="${_r:-the code repository}" -v p="$_p" -v c="$CONTRACT" 'function sub1(s, k, v,   i) { while ((i = index(s, k)) > 0) s = substr(s, 1, i - 1) v substr(s, i + length(k)); return s } { print sub1(sub1(sub1($0, "@REPO@", r), "@PX@", p), "@CN@", c) }' > "$T/team" || exit 1
  # FB-5 B1.7: in GitHub manual, with the team's own rules on record (team-rules), --hand prints the text and writes nothing
  [ $# = 0 ] || { [ -n "$MAN" ] && [ -n "$(skey team-rules)" ]; } || { mkdir -p .vid/plan && put .vid/plan/TEAM-REPORTS.md < "$T/team"; } || exit 1; cat "$T/team"; }
# the evidence, from the stream $T/in: the format's matching, red rule and faults
EV=$HT$LTF$RDF'
  function add(set, name, st, f, fbd,   i) { i = ++nc[set]; cn[set, i] = norm(name); cr[set, i] = name; cs[set, i] = st; cf[set, i] = f; cb[set, i] = " " fbd " " }
  # `case TAB <row> TAB <name>`, each distinct name of a case at the commit that names the row, as scan matches it: of every row in GitHub
  # manual (POOL), of the rows a `request:` line names in GitHub auto (TS-2 F)
  # SP-F82: the names a refused report there holds too (xc) and, with no head report read, those of the red runs, so a test added later is told from one there before
  function caselines(rid,   j) { for (j = 1; j <= nhl; j++) caseset(rid, hl[j]); caseset(rid, "x"); if (hs != "read") for (j = 1; j <= n2; j++) caseset(rid, "t:" o2[j]) }
  function caseset(rid, set,   k) { for (k = 1; k <= nc[set]; k++) if (hit(cn[set, k], rid) && !((rid, cr[set, k]) in csd)) { csd[rid, cr[set, k]] = 1; print "case\t" rid "\t" cr[set, k] } }
  # part K of the testing strategy: later_, of each open item of .vid/plan/later the ticket is asked to show, `later TAB <row> TAB <parts>`, and `part TAB <row> TAB
  # <part> TAB passed` for each part whose name (the row and `case <n>` or `failure <n>`) a case that passed at the commit bears, and no
  # case that failed, was skipped or could not run; decide.sh goes by that line alone, in both GitHub modes
  # a report that counts for no row, and one made before the row was amended (old, of), shows no part
  function later_(  i, j, k, m, x, t, w, e, g) { for (i = 1; i <= nlt; i++) { print "later\t" ltr[i] "\t" ltp[i]; x = ltp[i]
      while (match(x, /^[[(][0-9]+[])]/)) { t = substr(x, 1, RLENGTH); x = substr(x, RLENGTH + 1); w = partre(t, ltr[i]); g = 0
        for (j = 1; j <= nhl; j++) { e = hl[j]; if (POOL ? before(e, ltr[i]) : (hs != "read" || (ltr[i] in old))) continue; if (past(e, ltr[i])) continue; for (k = 1; k <= nc[e]; k++) if (tolower(cr[e, k]) ~ w && hit(cn[e, k], ltr[i])) g = (g < 0 || cs[e, k] != "passed") ? -1 : 1 }
        if (g > 0) print "part\t" ltr[i] "\t" t "\tpassed" } } }
  # SPEC-DETAIL-SPEC.md (R8): VF, while a break of one case of a merged row is read, the names of that case alone (partre)
  function scan(set, id,   i, w) { sn = 0; sfail = 0; sbad = 0; serr = 0; ssu = 0; sline = ""; sbline = ""; sfb = ""
    for (i = 1; i <= nc[set]; i++) if (hit(cn[set, i], id) && (VF == "" || tolower(cr[set, i]) ~ VF)) { w = cs[set, i]; if (nld && w == "skipped" && substr(set, 1, 2) == "h:" && elsewhere(id, cr[set, i])) continue; sn++; if (w == "failed") { sfail++; if (sline == "") sline = cf[set, i]; sfb = sfb cb[set, i] } else if (w != "passed") { sbad++; serr += (w == "errored"); ssu += (w == "errored" && cf[set, i] ~ /^setup:/); if (sbline == "") sbline = w ": " cf[set, i] } } }
  # FB-7 C6: a row with no case in an engine is missing, not failed; a case that failed, or stopped at setup:, in another engine replaces it, its words too (over)
  function over() { if (TW ~ /^no case( in [^ ]+)?$/) TW = "" }
  function nocase(w) { return w ~ /(^|; )(T[0-9]+: )?no case( in [^ ;]+)?(;|$)/ }
  # FRM: the attempts before the newest that the row was read from; FI: the reports a case of it did not pass in
  function note(s, bad) { if (!index(" " FRM " ", " " ar[s] " ")) FRM = FRM (FRM == "" ? "" : " ") ar[s]; if (bad && !POOL && !index(" " FI " ", " " ar[s] " ")) FI = FI (FI == "" ? "" : " ") ar[s] }
  function t3c(id,   j, e, rf) { T3 = "passed"; TW = ""
    for (j = 1; j <= ne; j++) { e = en[j]; rf = cur(e, id); scan(rf, id); if (sn && ak[rf] < NEW) note(rf, (sfail || sbad)); else if (sfail || sbad) NB = 1
      if (CT) { ES[e] = 1; if (!sn || sfail || sbad) EN[e] = 1 }
      if (e in xa) { rf = (sfail || serr > ssu); if (rf) { T3 = "failed"; over(); if (TW == "") TW = (sline != "" ? sline : sbline) " in " e } else if ((!sn || sbad) && CT) UX[e] = 1; if (rf && CT) EF[e] = 1; continue }   # an engine not asked (R11): its failure fails the row; setup:, a skip or no case could not run
      if (CT && (sfail || sbad > ssu)) EF[e] = 1
      if (!sn) { if (T3 == "passed") T3 = "missing"; if (TW == "") TW = "no case" (ne > 1 ? " in " en[j] : "") } else if (sfail || sbad) { T3 = (!sfail && ssu == sbad && T3 != "failed") ? "setup" : "failed"; over(); if (TW == "") TW = (sline != "" ? sline : sbline) } } }
  # FB-3 A1.2 (GitHub manual, POOL): every file of the reports at the commit is one pool. A row passes when at least one file has a case of it and every
  # one there passed, and no file has a failed or errored case of it; a skipped or setup: case in another file stops nothing. A file of a report made
  # before the row was amended (of) is left out for it. FI: the reports a case of it failed in
  function t3p(id,   j, fl, o, su, sk, good, w) { T3 = "passed"; TW = ""; FI = ""; o = su = sk = good = 0; w = ""
    for (j = 1; j <= nhl; j++) { scan(hl[j], id); if (!sn) continue; fl = ar[hl[j]]; if (before(hl[j], id)) { o++; continue } if (past(hl[j], id)) continue; if (ak[hl[j]] < NEW) note(hl[j], 0)
      if (sfail || serr > ssu) { T3 = "failed"; if (TW == "") TW = (sline != "" ? sline : sbline); if (!index(" " FI " ", " " fl " ")) FI = FI (FI == "" ? "" : " ") fl } else if (!sbad) good++; else if (ssu) { su++; if (w == "") w = sbline } else sk++ }
    if (T3 == "failed" || good) return; if (su) { T3 = "setup"; TW = w } else { T3 = "missing"; TW = sk ? "no case ran, skipped" : o ? "no case since its amendment" : "no case" } }
  function t3q(id,   k, i, n, a, w, f, x) { t3p(id); a = T3; w = TW; f = FI
    for (k = 1; k <= nj[id] + 0; k++) { t3p(id "-T" k); if (T3 != "passed") { if (rank[T3] > rank[a]) a = T3; w = why(w, "T" k ": " TW); n = split(FI, x, " "); for (i = 1; i <= n; i++) if (!index(" " f " ", " " x[i] " ")) f = f (f == "" ? "" : " ") x[i] } }
    covof(id); if (rl[id] && (id in cov)) { if (cov[id] + 0 == 0) { a = "failed"; w = why("covers 0", w) } else w = why("covers " cov[id], w) }
    T3 = a; TW = w; FI = f }
  # covof: a rule row takes the covers: line of each attempt it is read from, the lowest of them, and has none when one of those has none. In GitHub manual the
  # line of every newest report counts, whichever holds its case, but of one that leaves the row to an attempt before it
  # retof: the rows of a retested: line of an attempt before the newest, each while it is read from that one
  function covof(id,   j, k, s, m, rp, u, o, bad) { if (!OLDER || (id in cvd)) return; cvd[id] = 1; m = ""; bad = 0
    if (POOL) { for (k = 1; k <= ndc[id]; k++) { rp = dcl[id, k]; u = o = 0; for (j = 1; j <= nhl; j++) { s = hl[j]; if ((ar[s] == rp || ag[s] == rp) && holds(s, id) && !before(s, id) && !past(s, id)) { if (ar[s] == rp) u = 1; else o = 1 } }
        if ((u || (dcn[id, k] && !o)) && (m == "" || cvo[id, rp] + 0 < m + 0)) m = cvo[id, rp] } delete cov[id]; if (m != "") cov[id] = m; return }
    for (j = 1; j <= ne; j++) if (!(en[j] in xa)) { s = cur(en[j], id); if (s == "" || !holds(s, id)) continue; u = 1; if (!((id, ar[s]) in cvo)) bad = 1; else if (m == "" || cvo[id, ar[s]] + 0 < m + 0) m = cvo[id, ar[s]] }
    if (u) { delete cov[id]; if (!bad) cov[id] = m } }
  function retof(id, rp,   j, s) { for (j = 1; j <= nhl; j++) { s = hl[j]; if (ar[s] == rp && !before(s, id) && holds(s, id) && !past(s, id)) return 1 } return 0 }
  function retall(  i, j, n, x, l, m) { for (i = 1; i <= nrt; i++) { l = (rtr[i] in jt) ? substr(jt[rtr[i]], 2) : rtr[i]; n = split(l, x, " "); for (j = 1; j <= n; j++) if (!(x[j] in ret) && retof(x[j], rtp[i])) { ret[x[j]] = 1; tl2[++nt] = "retested: " x[j]; tl2[++nt] = "retested-why: " x[j] " " rtw[i] } } }
  function t3(id,   k, a, w) { if (POOL) { t3q(id); return } t3c(id); a = T3; w = TW
    for (k = 1; k <= nj[id] + 0; k++) { t3c(id "-T" k); if (T3 != "passed") { if (rank[T3] > rank[a]) a = T3; w = why(w, "T" k ": " TW) } }
    if (rl[id]) { covof(id); if (!(id in cov)) { if (a == "passed") a = "missing"; w = why("no covers: line", w) } else if (cov[id] + 0 == 0) { if (a != "setup") a = "failed"; w = why("covers 0", w) } else w = why("covers " cov[id], w) }
    T3 = a; TW = w }
  # SP-F73: the breaks of a row are the folders of it (fr, nfr), those of its journey too for a transition; one its test misses stands over one it
  # caught, and that over one left inconclusive. Each is read by itself (fault1: the row, the row the folder is of, the folder), named when its name is no id.
  # P9-11: of more than one break, the reason ends by each one its test misses, by name, its own folder too: decide.sh repeats it
  # R8: a row that was several tests before the merge (cas, its cases that each owe a break: CA, and its controls CC) is proven when each of them is, by a break of that
  # very case, whose folder names it (`<row>-case-3`), its own test failing under it; one that another case caught proves nothing of it. VS, what each reads; FP, those with none
  function fcase(id, d,   x) { if (!(id in CA)) return ""; x = tolower(fname(d)); return match(x, /-case[-_ ]*0*[0-9]+/) ? "[" substr(x, RSTART, RLENGTH) "]" : "" }
  # off <row> <case>: another step or a deploy shows it, or the owner gave it up (ld), and this ticket is not asked to (lt): no break of it is owed here
  function off(id, c,   i, s) { s = 0; for (i = 1; i <= nld; i++) if (ldr[i] == id && index(ldp[i], c)) s = 1; for (i = 1; i <= nlt; i++) if (ltr[i] == id && index(ltp[i], c)) s = 0; return s }
  function byfault(id,   n, i, c, x, w, v, miss, a, ah, m) { ah = ""; m = 0; n = split(CA[id], a, " "); v = "proven"; w = miss = ""; FI2 = ""
    for (i = 1; i <= n; i++) { c = a[i]; if (off(id, c)) continue; m++; if (!((id, c) in VS)) { if ((id, c) in AH) ah = ah " " c; else miss = miss (miss == "" ? "" : " ") c; continue } if (VS[id, c] == "inconclusive") { v = "inconclusive"; FI2 = FI2 " " c } w = why(w, c ": " VW[id, c]) }
    if (!m) return; if (miss == "" && ah != "") { FV = ""; FP = "no break of its case" ah ", which did not pass at the head"; FW = ""; return }
    if (miss != "") { FV = ""; FP = "no break of its case " miss; FW = ""; return } FV = v; FW = w }
  function fault(id,   b, j, k, v, w, q, n, m, nb, d, ms, c) { FP = ""; v = ""; w = ""; q = 0; n = 0; nb = 0; ms = ""
    for (j = 1; j <= 2; j++) { b = (j == 1) ? id : bm[id]; if (j == 2 && b == id) break
      for (k = 1; k <= nfr[b] + 0; k++) { if ((c = fcase(id, fr[b, k])) != "") { gsub(/[^0-9]/, "", c); c = "[" (c + 0) "]"; VF = partre(c, id) } fault1(id, b, fr[b, k], c); if (c != "" && (FV == "proven" || FV == "inconclusive") && !athead(id)) { FV = ""; AH[id, c] = 1 } VF = ""; if (c != "" && FV != "" && (!((id, c) in VS) || rk2(FV) > rk2(VS[id, c]))) { VS[id, c] = FV; VW[id, c] = FW } nb++; d = fname(fr[b, k]); if (FV == "not-proven" && !index(ms ", ", ", " d ", ")) ms = (d == b) ? ", " d ms : ms ", " d; if (FQ) q = 1; m = (FV == "not-proven") ? 3 : (FV == "proven") ? 2 : (FV == "inconclusive") ? 1 : 0
        if (m > n) { n = m; v = FV; w = (d == b) ? FW : why("faults/" d, FW) } } }
    if (nb > 1 && ms != "") { ms = substr(ms, 3); w = why(w, (index(ms, ", ") ? "the breaks it misses: " : "the break it misses: ") ms) }
    FV = v; FW = w; FQ = (v == "" && q); if ((id in CA) && nb && v != "not-proven") byfault(id) }
  function rk2(x) { return x == "not-proven" ? 3 : x == "proven" ? 2 : 1 }
  function fname(d) { return POOL ? substr(d, index(d, ":") + 1) : d }   # in GitHub manual a folder is `<report>:<name>`, a break of its own in each report
  function fault1(id, b, d, cn1,   set, c, w, nf, cw, ok, k, vf) { FV = ""; FW = ""; FQ = 0; set = "f:" d; used[d] = 1
    if (d in inc) { FV = "inconclusive"; FW = inc[d]; return }
    c = fctl[d]; ok = (c != ""); cw = ""
    vf = VF; VF = ""; if (ok) { t3(c); if (T3 != "passed") { ok = 0; cw = "control " c " did not pass at T3" } else { scan(set, c); if (c == id || c == bm[id]) { if (sbad) { ok = 0; cw = sbline } else if (sn > sfail) cw = "control: another case of the row passed"; else { ok = 0; cw = "no case of its own passed under the fault" } } else if (!sn || sfail || sbad) { ok = 0; cw = "control " c " did not pass under the fault" (sn ? "" : ": no case") } else cw = "control " c " passed" } }
    VF = vf; scan(set, id); if (b != id && !sfail) { n2t = split(jt[b], tw2, " "); for (k = 1; k <= n2t; k++) if (tw2[k] != id) { scan(set, tw2[k]); if (sfail) { FV = ""; FQ = 1; return } } scan(set, id) } if (!sn) { FV = "inconclusive"; FW = why("no case of the row under its fault" (cn1 == "" ? "" : ", none names its case " cn1), cw); return } if (sbad) { FV = "inconclusive"; FW = why(sbline, cw); return }
    nf = sfail; w = sline
    if (!nf) { FV = "not-proven"; FW = why("its test still passes under its fault", cw); return }
    if (prot[id] && !((id, cn1) in CC) && !index(sfb, " " id " ") && !index(sfb, " " bm[id] " ")) { FV = "inconclusive"; FW = why("no vid-forbidden-effect line: " w, cw); return }
    if (c == "" && KD != "skeleton") { FV = "inconclusive"; FW = "no control named"; return }
    FV = (c == "" || ok) ? "proven" : "inconclusive"; FW = why(w, cw) }
  # athead <row>: whether the case VF names passed in one engine or file of the head report: of one that did not, no break counts, an inconclusive one no more than a proven one
  function athead(id,   j, m, f) { m = POOL ? nhl : ne; for (j = 1; j <= m; j++) { f = POOL ? hl[j] : cur(en[j], id); if (POOL && (before(f, id) || past(f, id))) continue; scan(f, id); if (sn && !sfail && !sbad) return 1 } return 0 }
  function why(a, b) { return (a == "") ? b : (b == "") ? a : a "; " b }
  function feng(f) { sub(/^[^:]*:/, "", f); return (f ~ /^cases-[^ ]+[.]xml$/) ? f : "" }
  function hset(s, g, k, e, r) { if (!(s in ag)) hl[++nhl] = s; aset(s, g, k, e, r) }
  BEGIN { FS = "\t"; KD = ""; hs = "none"; ne = 0; NEW = 1000000000; TOP = NEW; rank["missing"] = 1; rank["setup"] = 2; rank["failed"] = 3 }
  $1 == "pool" { POOL = 1 } $1 == "of" { of[$2, $3] = 1 }
  # the sets of the newest: an engine of the head report, a file of a report in GitHub manual (its engine, where its name is cases-<engine>.xml); of an attempt before it, hp
  $1 == "nid" { NID = $2 } $1 == "eng" || $1 == "xeng" { if (POOL) { e = $2; sub(/:.*/, "", e); hset("h:" $2, e, NEW, feng($2), e) } else hset("h:" $2, $2, NEW, "", NID) }
  $1 == "hp" { OLDER = 1; if (POOL) { e = $2; sub(/:.*/, "", e); s0 = "h:" $2; hset(s0, $3, $4, feng($2), e) } else { s0 = "h:" $2 SUBSEP $3; hset(s0, $2, $4, "", $3) } if ($5 != "") add(s0, $5, $6, $7, $8) }
  $1 == "cov" || $1 == "covp" { if (!(($2, $4) in cvo)) { dcl[$2, ++ndc[$2]] = $4; dcn[$2, ndc[$2]] = ($1 == "cov"); cvo[$2, $4] = $3 } if (!POOL || $3 + 0 < cvo[$2, $4] + 0) cvo[$2, $4] = $3 } $1 == "rtp" { rtr[++nrt] = $2; rtw[nrt] = $3; rtp[nrt] = $4 }
  $1 == "kind" { KD = $2 } $1 == "eng" { en[++ne] = $2 } $1 == "xeng" { en[++ne] = $2; xa[$2] = 1 } $1 == "later" { LAT = 1 }
  $1 == "line" { print $2 }
  $1 == "row" { i = ++nr; id[i] = $2; kd[i] = $3; cl[i] = $4; ow[i] = ($5 ~ /(^|[ ;])(owed-[a-z-]*|seam)($|[ ;])/); dwo[$2] = ow[i]; prot[$2] = ($5 ~ /(^|[ ;])protection($|[ ;])/); rl[$2] = ($5 ~ /(^|[ ;])rule($|[ ;])/); bs[i] = $6; bm[$2] = $6; nj[$2] = $7 + 0; if ($2 != $6) jt[$6] = jt[$6] " " $2 }
  $1 == "cas" { CA[$2] = $3; n9 = split($4, w9, " "); for (i9 = 1; i9 <= n9; i9++) CC[$2, w9[i9]] = 1 }
  $1 == "flt" { fl[$2] = 1 } $1 == "unrun" { un[$2] = 1 } $1 == "old" { old[$2] = 1 } $1 == "hs" { hs = $2; hw = $3 } $1 == "h" { add("h:" $2, $3, $4, $5, $6) } $1 == "xc" { add("x", $2, $3, $4, $5) } $1 == "cov" { if (!POOL || !($2 in cov) || $3 + 0 < cov[$2] + 0) cov[$2] = $3 } $1 == "ret" { ret[$2] = 1 }
  $1 == "ts" { ts[$2] = $3; tw[$2] = $4; o2[++n2] = $2 } $1 == "tr" { tl[$2, $3] = 1 } $1 == "t" { add("t:" $2, $3, $4, $5, $6) }
  $1 == "fd" { if (!($2 in fdir) && $4 != "") fr[$4, ++nfr[$4]] = $2; fdir[$2] = 1; if ($3 != "") fctl[$2] = $3 } $1 == "fi" { inc[$2] = $3 } $1 == "f" { add("f:" $2, $3, $4, $5, $6) }
  $1 == "lt" { ltr[++nlt] = $2; ltp[nlt] = $3 } $1 == "ld" { ldr[++nld] = $2; ldp[nld] = $3 }
  $1 == "gx" { gx[++ng] = $2 } $1 == "gt" { gt[++ngt] = $2 } $1 == "tail" { tl2[++nt] = $2 }
  END { if (nrt) retall()
    for (i = 1; i <= nr; i++) { r = id[i]; b = bs[i]; RED = "n/a"; RW = RK = FP = ""; c = cl[i]; if (c == "o" && nrt && !(r in ret) && !(b in ret)) continue
      if (c == "t" && !ow[i] && ((r in un) || (b in un))) RED = "unrun"   # PB-5: no red and no fault owed, the transitions of a journey too
      else if (c == "t" && KD != "skeleton" && KD != "reached" && !ow[i]) { RED = "no-red"; RW = (n2 ? "no T2 lists it" : "no T2")
        if (POOL) { RED = "n/a"; RW = ""; for (j = 1; j <= n2; j++) { k = o2[j]; if (((r, k) in of) || ((b, k) in of)) continue; scan("t:" k, r); if (!sn) continue; RED = (sfail && !serr) ? "red" : "no-red"; RW = (RED == "red") ? "" : (sbline != "" ? "T2: " sbline : "T2: it passed"); break } }
        else for (j = 1; j <= n2; j++) { k = o2[j]; if (ts[k] == "lost") { RW = "T2 " k " refused, its rows unread: " tw[k]; RED = "missing"; continue } if ((k, r) in tl || (k, b) in tl) { if (ts[k] != "read") { RED = "missing"; RW = "T2 " k " refused: " tw[k]; break }
            scan("t:" k, r); RED = (sfail && !serr) ? "red" : "no-red"; RW = (RED == "red") ? "" : (sbline != "" ? "T2: " sbline : (sn ? "T2: it passed" : "T2: no case")); RK = k; break } } }
      isret = (hs == "read" && ((r in ret) || (b in ret))); hs0 = hs; if (hs == "read" && ((r in old) || (b in old))) { hs = "old"; isret = 0 }; ncs = 0   # GM-4 E3
      if (ow[i]) { T3v = "owed"; TR = isret ? "retested: owed again" : "" }
      else if (hs == "refused") { T3v = "missing"; TR = "head report refused: " hw } else if (hs == "none") { T3v = "missing"; TR = "no head report" } else if (hs == "old") { T3v = "missing"; TR = "no head report since its amendment"; ncs = !POOL }
      else { split("", ES); split("", EN); split("", EF); split("", UX); FRM = FI = ""; NB = 0; CT = 1; t3(r); CT = 0; if (FRM != "") frl[++nfl] = "from\t" r "\t" FRM; if (!POOL && FI != "" && !NB && T3 != "passed") fin[++nfin] = "fin\t" r "\t" FI; T3v = T3; TR = TW; ncs = (!POOL && T3 == "missing" && nocase(TW)); if (POOL && T3 == "failed" && FI != "") fin[++nfin] = "fin\t" r "\t" FI; Pe = ""; Fe = ""
        for (j = 1; j <= ne; j++) { e = en[j]; if (EF[e]) Fe = Fe (Fe == "" ? "" : " ") e; else if (ES[e] && !EN[e]) Pe = Pe (Pe == "" ? "" : " ") e; if (UX[e]) cx[e]++ }
        if (Pe != "" && Fe != "") spl[++nsl] = "split\t" r "\t" Pe "\t" Fe }
      need = !POOL && !ow[i] && RED != "unrun" && (isret || (((r in fl) || (b in fl)) && (c == "t" || (r in CA))) || (c == "t" && (KD == "skeleton" || RED == "no-red")))
      FVv = "n/a"; FR = ""
      if (!ow[i]) { if (hs == "read") fault(r); else FV = ""
        if (FV == "") { if (need && (!FQ || isret)) { FVv = (T3v == "failed" || T3v == "setup" || ncs) ? "waits" : "missing"; FR = (FVv == "waits") ? "" : (FP == "") ? "no fault folder" : FP } }
        else if (T3v == "failed" || T3v == "setup" || ncs) FVv = "waits" (need ? "" : " extra"); else if (T3v != "passed") { FVv = "missing" (need ? "" : " extra"); FR = "no T3 to read it by" } else { FVv = FV (need ? "" : " extra"); FR = FW } }
      # R8: a row with a red is accepted beside a break left inconclusive; of a merged row, when the red was of that very case
      if ((r in CA) && FV == "inconclusive" && RED == "red") { k = ""; n9 = split(FI2, w9, " "); for (j = 1; j <= n9; j++) { VF = partre(w9[j], r); scan("t:" RK, r); VF = ""; if (!sfail || serr) k = k " " w9[j] } if (k != "") { RED = "no-red"; RW = "T2: its case" k " did not fail there" } }
      # a row of an earlier step whose case this ticket shows, so that its break is asked here: one left inconclusive counts beside a red of that case alone
      if ((r in CA) && c != "t" && !isret && need && FVv == "inconclusive") { k = ""; n9 = split(FI2, w9, " "); for (j = 1; j <= n9; j++) { VF = partre(w9[j], r); x = 0; for (i9 = 1; i9 <= n2; i9++) if (ts[o2[i9]] == "read") { scan("t:" o2[i9], r); if (sfail && !serr) x = 1 } VF = ""; if (!x) k = k " " w9[j] } if (k != "") { FVv = "missing"; FR = "no break of its case" k } }
      if (ow[i] && nfr[r]) { for (k = 1; k <= nfr[r]; k++) used[fr[r, k]] = 1; FR = "a fault folder no owed row needs" }
      if (hs == "old") { for (k = 1; k <= nfr[r] + 0; k++) used[fr[r, k]] = 1; for (k = 1; k <= nfr[b] + 0; k++) used[fr[b, k]] = 1 } hs = hs0
      printf "%s\t%s\t%s\t%s\t%s\t%s\n", r, (c != "t" && kd[i] == "transition") ? "retested" : kd[i], RED, T3v, FVv, why(why(RW, TR), FR) }
    for (j = 1; j <= nsl; j++) print spl[j]
    for (j = 1; j <= nfin; j++) print fin[j]
    for (j = 1; j <= nfl; j++) print frl[j]
    if (POOL) for (i = 1; i <= nr; i++) { caselines(id[i]); if (bs[i] != id[i]) caselines(bs[i]) }
    else for (j = 1; j <= ng; j++) if (index(gx[j], "request: ") == 1) { r = substr(gx[j], 10); sub(/ .*/, "", r); caselines(r) }
    later_()
    for (j = 1; j <= ne; j++) if ((en[j] in xa) && cx[en[j]]) printf "engine %s: %d could not run\n", en[j], cx[en[j]]
    for (j = 1; j <= ng; j++) print gx[j]
    for (j = 1; j <= ngt; j++) { r = gt[j]; if (dwo[r] || (!LAT && !(nfr[r] || nfr[bm[r]]))) print "open grade line: " r }   # a weak-test line closed by its break, and at any later head than that of the grade (v0.26.10.25.2 R3)
    for (d in fdir) if (!(d in used) && !((r = fname(d)) in nosaid)) { nosaid[r] = 1; printf "fault folder for no row: %s\n", r }
    for (j = 1; j <= nt; j++) print tl2[j] }'
# one report's cases into the stream, each line headed by its words: push <rev> <head…>
push() { cases "$1" | awk -F'\t' -v h="$2" '$1 == "c" { print h "\t" $2 "\t" $3 "\t" $4 "\t" $5 }' >> "$T/in"; }
tally() { cases "$1" | awk -F'\t' '$1 == "c" { t[$3]++ } END { printf "%d passed, %d failed, %d errored, %d skipped", t["passed"], t["failed"], t["errored"], t["skipped"] }'; }
# standins <key>: stand-in-<key>.txt (the key pr-<p>, or GM-4 E1's step-<n>), rebuilt from each head's attempts, while its newest can be read, oldest report
# first; stand-in.txt, all of them, each line once
standins() { KS=$1; O=.vid/results/stand-in-$KS.txt; : > "$T/hd"; : > "$T/so"   # the rebuild in $T/so, published once (R6)
  if [ -n "$MAN" ]; then for i in $(while read -r i; do echo "$i"; older "$i" "$HD"; done < "$T/pids"); do printf '%s %s %s\n' "$(G log -1 --format=%ct "refs/heads/vid-results/$i")" "$H" "$i" >> "$T/hd"; done   # FB-3 A1.2: the reports at the commit decided
  else for h in $(G for-each-ref --format='%(refname:lstrip=3)' "refs/heads/vid-results/$KS-*" 2>/dev/null | sed -n "s/^$KS-\([0-9a-f]\{12\}\)-[0-9][0-9]*\$/\1/p" | sort -u); do
    k=$(newest "$KS-$h"); i=$KS-$h-$k; form "$i" '' || continue; for i in $i $(older "$i" ''); do printf '%s %s %s\n' "$(G log -1 --format=%ct "refs/heads/vid-results/$i")" "$h" "$i" >> "$T/hd"; done; done; fi
  sort -n "$T/hd" | while read -r _d h i; do R=refs/heads/vid-results/$i; sl "$i" stand-in | while IFS= read -r l; do [ -n "$l" ] || continue
      cut -f2- "$T/so" | grep -qxF "stand-in: $l" || printf '%s\tstand-in: %s\n' "$h" "$l" >> "$T/so"; done; done || exit 1; put "$O" < "$T/so" || exit 1
  { for n in $(ls .vid/results | sed -n 's/^stand-in-pr-\([0-9][0-9]*\)\.txt$/\1/p' | sort -n); do cat ".vid/results/stand-in-pr-$n.txt"; done
    for n in $(ls .vid/results | sed -n 's/^stand-in-step-\([0-9][0-9]*\)\.txt$/\1/p' | sort -n); do cat ".vid/results/stand-in-step-$n.txt"; done; } | awk -F'\t' '!s[$2]++' > "$T/si" || exit 1; put .vid/results/stand-in.txt < "$T/si" || exit 1; }
# GM-4 E1: K, the key of the reports read and of the evidence file: pr-<p> for a pull request's head, step-<n> for a ticket at a commit
# headin (GitHub auto): the head report i of the branch R, by the engines asked, E, and its others, X, into the stream: its cases, its covers: and retested: lines (RET), its breaks (FD)
headin() { for e in $E; do printf 'eng\t%s\n' "$e" >> "$T/in"; push "$R:$i/cases-$e.xml" "h$TAB$e"; done; for e in $X; do printf 'xeng\t%s\n' "$e" >> "$T/in"; push "$R:$i/cases-$e.xml" "h$TAB$e"; done
  sl "$i" covers | while read -r a b; do printf 'cov\t%s\t%s\t%s\n' "$a" "$b" "$i"; done >> "$T/in"; RET=$(rets "$i" | tr '\n' ' ')
  for r in $RET; do printf 'ret\t%s\n' "$r" >> "$T/in"; done; P1=${E%% *}
  FK=''; folds_ "$R:$i"; while IFS=$TAB read -r d r <&7; do D=$R:$i/faults/$d; fdl; [ -n "$r" ] || continue
    if G cat-file -e "$D/inconclusive.txt" 2>/dev/null; then printf 'fi\t%s\t%s\n' "$d" "$(G show "$D/inconclusive.txt" | head -n 1 | tr '\t' ' ')" >> "$T/in"
    else push "$D/cases-$P1.xml" "f$TAB$d"; fi; done 7< "$T/fo"; }
# poolin (GitHub manual): the result report i of the branch R, but what an amendment made since it leaves out (amends), into the stream, as headin
poolin() { awk -F'\t' -v i="$i" '$3 > 0 { print "eng\t" i ":" $4 }' "$T/cx/$i/names" >> "$T/in"; pushf "$i" h f
  sl "$i" covers | while read -r a b; do isold "$a" || printf 'cov\t%s\t%s\t%s\n' "$a" "$b" "$i"; done >> "$T/in"; for r in $(rets "$i"); do ! printf %s "$r" | grep -Eq '^[A-Z]+-[0-9][A-Za-z0-9-]*$' || RET="$RET$r "; done
  FK=$i:; folds_ "$R:$i"; while IFS=$TAB read -r d r <&7; do [ -n "$r" ] && isold "$r" && continue; D=$R:$i/faults/$d; fdl; [ -n "$r" ] || continue
    if G cat-file -e "$D/inconclusive.txt" 2>/dev/null; then printf 'fi\t%s\t%s\n' "$FK$d" "$(G show "$D/inconclusive.txt" | head -n 1 | tr '\t' ' ')" >> "$T/in"
    else G -c core.quotePath=off ls-tree --name-only "$D" 2>/dev/null | grep -i '[.]xml$' > "$T/fx" || true; while IFS= read -r f <&5; do push "$D/$f" "f$TAB$FK$d"; done 5< "$T/fx"; fi; done 7< "$T/fo"; }
# olderin <id>: the attempts before the head report, or in GitHub manual before the result report, <id> into the stream: their cases, covers: and retested:
# lines, for the rows no newer one holds (RDF); RTO, the rows retested there. Their breaks are read as those of any earlier report are (stands_)
olderin() { for o in $(older "$1" "$HD"); do R=refs/heads/vid-results/$o; k=${o##*-}
    if [ -n "$MAN" ]; then load "$o"; while IFS=$TAB read -r _k _w _n _f <&5; do [ "$_n" -gt 0 ] || continue; printf 'hp\t%s:%s\t%s\t%s\n' "$o" "$_f" "$1" "$k"
        awk -F'\t' -v h="hp$TAB$o:$_f$TAB$1$TAB$k" -v w="$_w" '$1 == "c" && (w == 1 || $3 == "failed" || $3 == "errored") { print h "\t" $2 "\t" $3 "\t" $4 "\t" $5 }' "$T/cx/$o/$_k"; done 5< "$T/cx/$o/names" >> "$T/in"
    else for e in $(G ls-tree --name-only "$R:$o" | sed -n 's/^cases-\([^ ]*\)\.xml$/\1/p'); do case " $E $X " in *" $e "*) ;; *) X="$X$e "; printf 'xeng\t%s\n' "$e" >> "$T/in" ;; esac; printf 'hp\t%s\t%s\t%s\n' "$e" "$o" "$k" >> "$T/in"; push "$R:$o/cases-$e.xml" "hp$TAB$e$TAB$o$TAB$k"; done; fi
    amends "$o"; sl "$o" covers | tr -d '\r' | while read -r a b; do printf 'covp\t%s\t%s\t%s\n' "$a" "$b" "$o"; done >> "$T/in"
    retw "$o" | sed 's/, /,/g' | tr ',' '\n' | while read -r a b; do [ -z "$a" ] || printf 'rtp\t%s\t%s\t%s\n' "$a" "$b" "$o"; done >> "$T/in"; RTO="$RTO$(rets "$o" | tr '\n' ' ') "; done; }
# stands_: a proven fault stands until a later one, or the row's retest or amendment (RESULTS-FORMAT, Faults), whatever head its report was made at: so
# also at one ViD never decided (its branch had moved on, or it was not asked), which the decisions on record do not know. For each row of the evidence whose
# newest such word is in a report no decision read, `stands TAB <row> TAB proven|inconclusive|none TAB same|new|old TAB <the report>`: none, its test missed
# the break, or the row was retested or amended since it caught one; inconclusive, nothing else said of it before; same, an earlier report at this head;
# new, at a head since the last one decided; old, at one before that. Only the reports holding a break or a retested: line count, each read as this one was;
# with none at a head not decided, nothing more is read. A pull request's own reports, or in GitHub manual the result reports since the ticket's
# publication, at this commit's files or at an ancestor of it
stands_() { if [ -n "$MAN" ]; then _pa=$(awk -v n="$N" '$1 == "published" && $2 == n { for (i = 3; i <= NF; i++) if ($i ~ /^at=/) a = substr($i, 4) } END { print a }' .vid/tw/log 2>/dev/null || :); _pa=$([ -z "$_pa" ] || epoch "$_pa"); cp "$T/rl" "$T/p0"
  else _pa=0; G for-each-ref --format='%(refname:lstrip=3)' "refs/heads/vid-results/$K-*" 2>/dev/null | sed -n "s/^\($K-\([0-9a-f]\{12\}\)-[0-9][0-9]*\)\$/\1$TAB\2$TAB/p" > "$T/p0"; fi; [ -s "$T/p0" ] && [ -s "$T/pids" ] || return 0
  cut -f1 "$T/p0" | awk '{ print "refs/heads/vid-results/" $0 ":" $0 "/faults " $0 }' | G cat-file --batch-check='%(objecttype) %(rest)' 2>/dev/null | sed -n 's/^tree //p' > "$T/p1"
  cut -f1 "$T/p0" | sed 's|^|refs/heads/vid-results/|' | tr '\n' '\0' | xargs -0 -n 200 git --git-dir=.vid/code grep -I -l --no-color --no-recurse-submodules '^retested:' 2>/dev/null | sed -n 's|^refs/heads/vid-results/\([^:]*\):\1/results.txt$|\1|p' | { if [ -n "$MAN" ]; then cat; else grep -v "^$K-$H-"; fi; } >> "$T/p1" || :
  # p2: each of them but this evidence's own, `<its place's newest time> <time> <attempt> <id> <its place: the commit12, this head's own files' at H> <d, a decision on record there; o, one at a later place; else ->`
  G for-each-ref --format='%(refname:lstrip=3)%09%(committerdate:unix)' refs/heads/vid-results/ | awk -F'\t' -v OFS='\t' -v A="$T/p1" -v B="$T/p0" -v P="$T/pids" -v H="$H" -v th="$(tid "$HD")" -v pa="${_pa:-0}" -v D=".vid/decide/$K-" '
    BEGIN { while ((getline l < A) > 0) c[l] = 1; while ((getline l < P) > 0) delete c[l]; while ((getline l < B) > 0) { split(l, x, "\t"); y[x[1]] = (x[3] != "" && x[3] == th) ? H : substr(x[2], 1, 12) } }
    y[$1] != "" && y[$1] != H { if (!(y[$1] in dc)) { f = D y[$1] ".rows"; dc[y[$1]] = ((getline l < f) >= 0); close(f) } if (dc[y[$1]] && $2 + 0 > dm + 0) dm = $2 }
    ($1 in c) && y[$1] != "" && $2 + 0 >= pa + 0 { i[++n] = $1; t[n] = $2; if ($2 + 0 > m[y[$1]] + 0) m[y[$1]] = $2 }
    END { for (j = 1; j <= n; j++) { q = y[i[j]]; d = (q == H) ? "-" : dc[q] ? "d" : (m[q] + 0 < dm + 0) ? "o" : "-"; if (d != "d") u = 1; k = i[j]; sub(/.*-/, "", k); o[j] = ((q == H) ? 9999999999 : m[q]) OFS t[j] OFS k OFS i[j] OFS q OFS d } if (u) for (j = 1; j <= n; j++) print o[j] }' | sort -t "$TAB" -k1,1nr -k5,5 -k2,2nr -k3,3nr > "$T/p2"
  [ -s "$T/p2" ] || return 0; awk -F'\t' 'NF == 6 { print $1 }' "$T/ev" > "$T/pr"; amlist "$N"; _w=new; _l=0; _u=$(awk -F'\t' '$6 != "d" { n = NR } END { print n + 0 }' "$T/p2"); _py=''; _g=0; : > "$T/pw"   # past the last head not decided, only a word already found has something to ask of the older ones
  while IFS=$TAB read -r _m _t _a i _y _d <&8; do _l=$((_l + 1)); [ -s "$T/pw" ] || [ "$_l" -le "$_u" ] || break; [ "$_d" = - ] || _w=old; [ "$_y" = "$_py" ] || { _g=$((_g + 1)); : > "$T/seen"; _py=$_y; }; _q=$_w; [ "$_y" != "$H" ] || _q=same
    form "$i" '' || continue; [ -z "$MAN" ] || [ "$_q" = same ] || G merge-base --is-ancestor "$_c" "$HD" 2>/dev/null || continue; R=refs/heads/vid-results/$i
    : > "$T/oldr"; amends "$i"; : > "$T/pv"; folds_ "$R:$i"; G ls-tree "$R:$i/faults" 2>/dev/null | cut -d' ' -f3 | grep -vxFf "$T/seen" > "$T/nw" || :   # an attempt whose every folder a later one of its head holds unchanged says nothing more
    if [ -s "$T/nw" ]; then cat "$T/nw" >> "$T/seen"; RET=''; FD=''; printf 'kind\t%s\nhs\tread\t\n' "$KIND" > "$T/in"; latert >> "$T/in"; laterl >> "$T/in"; if [ -n "$MAN" ]; then printf 'pool\t1\n' >> "$T/in"; poolin
      else E=$ENGS; [ "$KIND" != skeleton ] || E=$(sl "$i" engines | head -n 1); X=$(others_); headin; fi
      cat "$T/in.rows" "$T/in" | awk "$EV" | awk -F'\t' -v OFS='\t' 'NF == 6 && $5 ~ /^(proven|not-proven|inconclusive)/ { sub(/ extra$/, "", $5); print $1, ($5 == "not-proven") ? "none" : $5 }' > "$T/pv"; fi
    [ "$_q" = same ] || rets "$i" | tr ' ' '\n' | sed "/./!d; s/\$/${TAB}retested/" >> "$T/pv"; sed "s/\$/${TAB}amended/" "$T/oldr" >> "$T/pv"
    awk -F'\t' -v OFS='\t' -v g="$_g" -v w="$_q" -v i="$i" -v d="$_d" -v V="$T/pv" 'BEGIN { while ((getline l < V) > 0) { split(l, x, "\t"); v[x[1], x[2]] = 1 } }
      { b = $1; sub(/-T[0-9]+$/, "", b); if ((($1, "amended") in v) || ((b, "amended") in v)) { print g, 0, NR, $1, "none", w, i, d; next } for (j = split("proven none inconclusive", x, " "); j; j--) if (($1, x[j]) in v) print g, 0, NR, $1, x[j], w, i, d
        if ((($1, "retested") in v) || ((b, "retested") in v)) print g, 1, NR, $1, "none", w, i, d }' "$T/pr" >> "$T/pw"; done 8< "$T/p2"
  # the newest word of each row, its head's retested: line after every report there; an inconclusive one takes nothing from a proven before it
  sort -s -t "$TAB" -k1,1n -k2,2n "$T/pw" | awk -F'\t' '($4 in c) { next } !($4 in s) { s[$4] = 1; o[++n] = $4 } $5 == "inconclusive" { if (!($4 in q)) q[$4] = $0; next } { c[$4] = $0 }
    END { for (j = 1; j <= n; j++) { l = c[o[j]]; if (o[j] in q) { split(l, x, "\t"); if (x[5] != "proven") l = q[o[j]] } split(l, x, "\t"); if (x[8] != "d") print "stands\t" x[4] "\t" x[5] "\t" x[6] "\t" x[7] } }' >> "$T/ev"; }
# others_: the engines whose cases the head report i holds, not asked (R11)
others_() { G ls-tree --name-only "$R:$i" | sed -n 's/^cases-\([^ ]*\)\.xml$/\1/p' | awk -v E=" $E " '!index(E, " " $0 " ")' | tr '\n' ' '; }
cmd_read() { N=''; P=''; HD=''; AT=''; RTO=''; : > "$T/pids"; while [ $# -ge 2 ]; do case $1 in --ticket) N=$2 ;; --pr) P=$2 ;; --head) HD=$2 ;; --at) AT=$2 ;; *) die "unknown $1" ;; esac; shift 2; done
  if [ -n "$AT" ]; then [ -n "$N" ] && [ -z "$P$HD" ] || die 'usage — sh checks/results.sh read --ticket <n> --at <commit>'; HD=$AT; K=step-$N
  else [ -n "$N" ] && [ -n "$P" ] && [ -n "$HD" ] || die 'usage — sh checks/results.sh read --ticket <n> --pr <p> --head <commit> | --ticket <n> --at <commit>'; K=pr-$P; fi
  ticket "$N"; HD=$(G rev-parse -q --verify "$HD^{commit}" 2>/dev/null || echo "$HD"); H=$(printf %s "$HD" | cut -c1-12); : > "$T/in"; printf 'kind\t%s\n' "$KIND" >> "$T/in"; mkdir -p .vid/results
  if [ -n "$AT" ]; then printf 'line\tticket %s, at %s\n' "$N" "$HD"; else printf 'line\tticket %s, pull request %s, head %s\n' "$N" "$P" "$HD"; fi >> "$T/in"
  if [ -n "$MAN" ]; then pool; else amlist "$N"
  for k in $(G for-each-ref --format='%(refname:lstrip=3)' "refs/heads/vid-results/red-$N-*" 2>/dev/null | sed -n "s/^red-$N-\([0-9][0-9]*\)\$/\1/p" | sort -rn); do i=red-$N-$k; R=refs/heads/vid-results/$i
    if form "$i" ''; then printf 'ts\t%s\tread\t\n' "$i"; printf 'line\treport T2 %s read: %s\n' "$i" "$(tally "$R:$i/cases-${ENGS%% *}.xml")"; push "$R:$i/cases-${ENGS%% *}.xml" "t$TAB$i"
    else printf 'ts\t%s\trefused\t%s\n' "$i" "$WHY"; printf 'line\treport T2 %s refused %s\n' "$i" "$WHY"; fi >> "$T/in"
    l=$(G show "$R:$i/results.txt" 2>/dev/null | sed -n 's/^rows: *//p' | head -n 1 || true)
    amends "$i"; if [ -n "$l" ]; then for r in $l; do [ -s "$T/oldr" ] && isold "$r" || printf 'tr\t%s\t%s\n' "$i" "$r"; done >> "$T/in"; else [ -z "$WHY" ] || printf 'ts\t%s\tlost\t%s\n' "$i" "$WHY" >> "$T/in"; fi; done
  # a task (the DevAgent communication design §4.4, §4.5): its done-when lines are read as a regression row is, passing or not; no red run and no fault is asked
  case $KIND in skeleton|reached|task) ;; *) [ -n "$(G for-each-ref "refs/heads/vid-results/red-$N-*" 2>/dev/null)" ] || printf 'line\treport T2 none\n' >> "$T/in" ;; esac
  k=$(newest "$K-$H"); i=$K-$H-${k:-0}; RET=''; FD=''
  if [ -z "$k" ]; then printf 'hs\tnone\t\nline\treport head none\n' >> "$T/in"
  elif echo "$i" > "$T/pids"; ! form "$i" "$HD"; then printf 'hs\trefused\t%s\nline\treport head %s refused %s\n' "$WHY" "$i" "$WHY" >> "$T/in"
    R=refs/heads/vid-results/$i; for f in $(G ls-tree --name-only "$R:$i" 2>/dev/null | grep '^cases-[^ ]*\.xml$'); do push "$R:$i/$f" xc; done
  else R=refs/heads/vid-results/$i; speedk "$i" "$N" || :; printf 'hs\tread\t\n' >> "$T/in"; E=$ENGS; [ "$KIND" != skeleton ] || E=$(sl "$i" engines | head -n 1)
    X=$(others_)
    printf 'line\treport head %s read:' "$i" >> "$T/in"; for e in $E $X; do printf ' %s %s;' "$e" "$(tally "$R:$i/cases-$e.xml")" >> "$T/in"; done; echo >> "$T/in"
    printf 'nid\t%s\n' "$i" >> "$T/in"; headin
    amends "$i"; sed "s/^/old$TAB/" "$T/oldr" >> "$T/in"
    { for w in engines environments; do x=$(sl "$i" "$w" | tr '\n' ' ' | sed 's/ *$//'); [ -z "$x" ] || printf 'tail\t%s: %s\n' "$w" "$x"; done; x=$(printf '%s\n' "$RET" | sed 's/ *$//'); [ -z "$x" ] || printf 'tail\tretested: %s\ntail\tretested-why: %s\n' "$x" "$(retw "$i")"; for o in $i $(older "$i" "$HD"); do R=refs/heads/vid-results/$o; for w in again kept; do sl "$o" "$w" | sed "s/^/tail$TAB$w: /"; done; done | awk '!s[$0]++'; R=refs/heads/vid-results/$i; } >> "$T/in"; olderin "$i"; fi; fi; RET="$RET $RTO"
  arm_; awk -F'\t' '$1 == "flt" || $1 == "cas" || $1 == "unrun"' "$T/tk" > "$T/in.rows"
  case $KIND in reached|task) ;; *) awk -F'\t' '$1 == "row" { if ($5 + 0 > 0) { for (i = 1; i <= $5; i++) printf "row\t%s-T%d\ttransition\tt\t%s\t%s\n", $2, i, $4, $2 } else printf "row\t%s\t%s\tt\t%s\t%s\n", $2, $3, $4, $2 }' "$T/tk" >> "$T/in.rows" ;; esac
  { sed -n "s/^reg$TAB//p" "$T/tk"; case $KIND in reached|task) cut -f1,2 "$T/tk" | sed -n "s/^row$TAB//p" ;; esac; } > "$T/more"; for r in $(cat "$T/more"); do more "$r" regression r; done
  for r in $RET; do more "$r" retested o; done
  for r in $FD; do more "$r" regression r; done   # R13: a fault folder is read wherever it is; SP-F73: the rows folds_ knows alone
  for r in $RET $FD; do cas_ "$r"; done
  _lk=$(awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "row") { H[$2] = 1; H[$6] = 1 } next } $1 == "lft" && !($2 in H) && !s[$2]++ { k++ } END { print k + 0 }' "$T/in.rows" "$T/tk")
  # the ticket's one grade (v0.26.10.25.2 R2): the oldest grade report's head, its newest attempt, and no other
  # FB-3 A1.4 (GitHub manual): the grade, and the sort, are ViD's own review's, the one the ticket's record names (.vid/decide/review/), whatever the
  # commit it was made at; a grade- or sort- branch of the team's is not read
  GL=''; : > "$T/gr"; i=$(G for-each-ref --sort=committerdate --format='%(refname:lstrip=3)' "refs/heads/vid-results/grade-$K-*" 2>/dev/null | head -n 1)
  if [ -n "$MAN" ]; then i=$(own grade grade.txt); fi; if [ -n "$i" ]; then h=${i%-*}; h=${h##*-}; [ -n "$MAN" ] || i=${i%-*}-$(newest "${i%-*}"); if form "$i" ''; then GL="report grade $i read"; { G show "refs/heads/vid-results/$i:$i/grade.txt"; echo; } >> "$T/gr"; else GL="report grade $i refused $WHY"; fi; [ "$h" = "$H" ] || printf 'later\t1\n' >> "$T/in"; fi
  [ "$KIND" = reached ] || printf 'line\t%s\n' "${GL:-report grade none}" >> "$T/in"; awk "$CRITF"'/^finding: / { if (!s[$0]++) print "gx\t" $0; next } /^(by|commit): / || !NF { next } { v[$1] = $2; k[$1] = $3; W[$1] = dspw($0) } END { for (r in v) { if (v[r] != "kept") print "gx\tlist: " r; if (W[r] == "" && v[r] ~ /^(breached|unclear)$/) print ((v[r] == "breached" && k[r] == "test") ? "gt\t" : "gx\topen grade line: ") r } }' "$T/gr" >> "$T/in"
  i=$(G for-each-ref --sort=committerdate --format='%(refname:lstrip=3)' "refs/heads/vid-results/sort-$K-*" 2>/dev/null | tail -n 1); [ -z "$MAN" ] || i=$(own sort sorted.txt)
  if [ -z "$i" ]; then [ "$KIND" = reached ] || printf 'line\treport sort none\n' >> "$T/in"
  elif ! form "$i" ''; then printf 'line\treport sort %s refused %s\n' "$i" "$WHY" >> "$T/in"
  else printf 'line\treport sort %s read\n' "$i" >> "$T/in"; G show "refs/heads/vid-results/$i:$i/sorted.txt" | awk 'NR > 2 && $2 == "note" && $3 == "it" { print "gx\tfinding: note — " substr($0, length($1) + 14) }
    NR > 2 && $2 == "test" && $3 == "it" { print "gx\trequest: " $1 " — " substr($0, length($1) + 14) }   # FB-3 A1.4, TS-2 F: an added test asked, once, in both modes
    NR > 2 && $2 == "prove" && $3 == "it" && $4 == "real" { print "gx\tfinding: real — " substr($0, length($1) + 20) }' >> "$T/in"; fi   # 0.26.11.1.3 (R3): a real check, for the staging okay
  # the testing strategy, part O: a grade line that disputes its criterion, left out of the open ones above: `disputed:` while its question is ViD's or the
  # owner's; once the criterion stands, a request, as a `test it` line is; sent back, a note; its new words on their way, nothing. After the sort's, so
  # no finding's number moves
  ! grep -q 'disputed: ' "$T/gr" || { disputes > "$T/dsp"; awk -F'\t' -v n="$N" -v QF=.vid/decide/queue/questions "$CRITF"'BEGIN { while ((getline l < QF) > 0) { split(l, x, "\t"); if (x[2] == n && x[1] ~ /:g/) K[x[3]] = x[1] } }
    FILENAME == ARGV[1] { D[$4] = $3; next } /^(finding|by|commit): / { next } (w = dspw($0)) != "" { r = $0; sub(/ .*/, "", r); gsub(/\t/, " ", w); W[r] = w } END { for (r in W) { k = K["Question: criterion — " r " — " W[r]]; s = (k == "") ? "" : D[k]
      if (s == "stands") print "gx\trequest: " r " — " W[r] " — the criterion stands, " k; else if (s == "sent") print "gx\tfinding: note — " r " — " W[r] " (its criterion was not disputed with a proof)"; else if (s ~ /^(read|asked)$/ || k == "") print "gx\tdisputed: " r " — " W[r] } }' "$T/dsp" "$T/gr" >> "$T/in"; }
  umask_ >> "$T/in"
  # the testing strategy, part K: the open items the ticket is asked to show (lt: lib.sh's laterof), and the parts of rows that are shown elsewhere or given up (ld)
  latert >> "$T/in"; laterl >> "$T/in"
  left "$N" "$P" "$AT" | while IFS=$TAB read -r i y; do printf 'line\treport skipped %s %s\n' "$i" "$y"; done >> "$T/in"   # FB-3 A2
  # R4: a landed id's evidence starts at its landing: from a ticket published before it, none of its lines is read. GM-4 E3: in GitHub
  # manual a landing the team has not got changes nothing it was asked for, so nothing is dropped for it; one list replaces it there,
  # the tests whose evidence counts from an amendment (amends): a T2's rows and a head report made before it are not read for them.
  # A regression row (the ticket lists it under Regression rows, not as its own) that a landing reset after the ticket's publication
  # is not asked of that ticket, in both modes: in GitHub manual those alone are dropped, its own rows keeping their evidence
  if [ -n "$MAN" ]; then stale "$N" | awk -v TK="$T/tk" 'BEGIN { while ((getline l < TK) > 0) { split(l, x, "\t"); if (x[1] == "reg") G[x[2]] = 1; else if (x[1] == "row") O[x[2]] = 1 } } ($1 in G) && !($1 in O)' > "$T/stale"; else stale "$N" > "$T/stale"; fi; cat "$T/rtd" >> "$T/stale"; if [ -s "$T/stale" ]; then for f in in.rows in; do awk -F'\t' -v S="$T/stale" 'BEGIN { while ((getline l < S) > 0) X[l] = 1 }
      ($1 == "row" || $1 == "flt" || $1 == "cas") && (($2 in X) || ($6 in X)) { next } ($1 == "ret" || $1 == "rtp") && ($2 in X) { next } $1 == "fd" && ($4 in X) { D[$2] = 1; next } ($1 == "fi" || $1 == "f") && ($2 in D) { next } $1 == "tr" && ($3 in X) { next } { print }' "$T/$f" > "$T/$f.s" && mv "$T/$f.s" "$T/$f"; done; fi
  setups "$K"; { cat "$T/in.rows"; cat "$T/in"; } | awk "$EV" > "$T/ev" || exit 1; [ "$_lk" = 0 ] || printf 'left\t%s\n' "$_lk" >> "$T/ev"; [ -z "$MAN" ] || near; umet_; stands_
  # a weak-test line of the grade is closed by its break in any attempt at this head, once the row's test failed under it
  awk -F'\t' 'NR == FNR { if ($1 == "stands" && $3 == "proven" && $4 == "same") { S[$2] = 1; sub(/-T[0-9]+$/, "", $2); S[$2] = 1 } next } index($0, "open grade line: ") == 1 && (substr($0, 18) in S) { next } { print }' "$T/ev" "$T/ev" > "$T/ev3" && mv "$T/ev3" "$T/ev" || exit 1; put ".vid/results/$K-$H.txt" < "$T/ev" || exit 1; standins "$K"; cat ".vid/results/$K-$H.txt"; }
# arm_ (docs/specs/STEP-TESTS-SPEC.md, R7): a row the ticket leaves to the closes that a report read here names on retested:, or holds a failed case of, is on the
# ticket's list from then on: kept in .vid/results/armed-<n>.txt, a row a line, none ever taken out, and read as a regression row at this head and each later
# one, whatever pull request it is of. A case stopped at setup: could not run, and is no failure
arm_() { grep -q "^lft$TAB" "$T/tk" || return 0; printf '%s\n' $RET | sed 's/-T[0-9]*$//' > "$T/rt1"
  awk -F'\t' -v R="$T/rt1" "$HT"'BEGIN { while ((getline l < R) > 0) if (l != "") A[l] = 1 } FILENAME == ARGV[1] { if ($1 == "lft") L[$2] = 1; next }
    $1 == "h" { x = $3; s = $4; w = $5 } $1 == "hp" { x = $5; s = $6; w = $7 } ($1 == "h" || $1 == "hp") && (s == "failed" || (s == "errored" && w !~ /^setup:/)) { x = norm(x); for (r in L) if (!(r in A) && hit(x, r)) A[r] = 1 }
    END { for (r in L) if (r in A) print r }' "$T/tk" "$T/in" > "$T/ar"; [ -s "$T/ar" ] || return 0
  { cat ".vid/results/armed-$N.txt" 2>/dev/null || :; cat "$T/ar"; } | sort -u > "$T/ar2"; put ".vid/results/armed-$N.txt" < "$T/ar2" || exit 1; sed "s/^/reg$TAB/" "$T/ar" >> "$T/tk"; }
# The testing strategy, part O: a fix ticket made of a request no test met (.vid/decide/unmet, by the key of its line) is asked it again, as a
# request of its own: umask_. umet_: one the results show is not asked, as they hold a case of the row the evidence its first ticket was
# accepted on does not. $T/ua, `<request line> TAB <row> TAB <that evidence>`
umask_() { : > "$T/ua"; [ "$KIND" = fix ] && [ -s .vid/decide/unmet ] && [ -f .vid/tw/log ] || return 0
  awk -v n="$N" 'BEGIN { while ((getline l < ".vid/decide/accepted-at") > 0) { split(l, x, " "); A[x[2]] = (x[1] ~ /^step-/ ? "" : "pr-") x[1] "-" x[3] } } FILENAME == ARGV[1] { if ($1 == "published" && $2 == n) for (i = 3; i <= NF; i++) if ($i ~ /^fix=/) f = substr($i, 5); next } FNR == 1 { FS = "\t"; $0 = $0 }
    $1 == f && index("," $3 ",", ",-,") { print "request: " $2 " — no test shows " $8 "\t" $2 "\t" ($5 in A ? ".vid/results/" A[$5] ".txt" : "-") }' .vid/tw/log .vid/decide/unmet > "$T/ua"; awk -F'\t' '{ print "gx\t" $1 }' "$T/ua"; }
umet_() { while IFS=$TAB read -r _l _r _f <&7; do [ -f "$_f" ] || continue
    awk -F'\t' -v r="$_r" 'FILENAME == ARGV[1] { if ($1 == "case" && $2 == r) O[$3] = 1; next } $1 == "case" && $2 == r && !($3 in O) { f = 1 } END { exit !f }' "$_f" "$T/ev" || continue
    grep -vxF -- "$_l" "$T/ev" > "$T/ev2" || :; cat "$T/ev2" > "$T/ev"; done 7< "$T/ua"; }
# own <grade|sort> <file> (FB-3 A1.4): the ticket's own review's id, from its record
own() { ls .vid/decide/review/ 2>/dev/null | grep "^$1-step-$N-" | while read -r x; do [ ! -f ".vid/decide/review/$x/$2" ] || { echo "$x"; break; }; done; }
# GM-4 E3 (GitHub manual; in GitHub auto, a task's done-when lines, which no landing resets, and a loosened criterion that stays in its ticket, lib.sh landf): amends <n> <id>, the tests the newest `amended <n>` log line naming them in added= or restated= names, where that
# line is as new as the report or newer (FB-3 A1.2: per report): $T/oldr, and an `of` line of the stream each, so the report is not read for them
# speedk <report id> <its issue> (AUTO-START R11, GitHub auto): that report's speed: and took: lines, with the DevAgent that holds the issue, into .vid/results/speed.txt, tab-separated: <token, - the
# unnamed one> <the report's time> <the feature, or took> <its state, or the seconds on the clock> <its why, or the seconds of tests> <the report> <its environments:>.
# Of a DevAgent's feature the newest alone is kept, whatever order the reports are read in, and of took: the newest three with 10 minutes of tests or more. One that left the registry and finishes its work is known by its claim, and nothing is said of it. Whose report it is not known: took: alone. A line `-`, as an older version kept, is dropped
speedk() { [ -z "$MAN" ] || return 0; _sf=.vid/results/speed.txt; [ -f "$_sf" ] || : > "$_sf"; ! grep -qF "$TAB$1$TAB" "$_sf" || return 0; { devagents; cat .vid/tw/devagents-dropped 2>/dev/null || :; } > "$T/da"; _sr=.vid/round/read; [ -f "$_sr" ] || _sr=/dev/null
  _sk=$(awk -F'\t' -v n="$2" -v PX="$(skey labels-prefix)" -v DA="$T/da" "$HOLDF"'BEGIN { while ((getline l < DA) > 0) { split(l, x, "\t"); if (x[2] in NM) continue; NM[x[2]] = x[1]; if (l ~ /\t.*\t/) { o = x[2]; c++ } } } $1 == "issue" && $2 == n { t = hold($4, $3, PX, NM); exit } END { print (c == 0 ? "-" : t != "" ? t : c == 1 ? o : "?") }' "$_sr")
  G show "refs/heads/vid-results/$1:$1/results.txt" 2>/dev/null | tr -d '\r' | tr '\t' ' ' > "$T/sp" || return 0
  awk -v OFS='\t' -v k="$_sk" -v at="$(rtime "$1")" -v id="$1" '/^environments: [0-9]+$/ { e = $2 } /^speed: (side by side|several environments) [|] (on|off|due|stuck) [|] ./ { n = split($0, x, " [|] "); f = substr(x[1], 8); S[f] = x[2]; w = x[3]; for (i = 4; i <= n; i++) w = w " | " x[i]; W[f] = substr(w, 1, 300) }
    /^took: [0-9]+ of [0-9]+$/ { c = $2; d = $4 } END { if (k != "?") { for (f in S) print k, at, f, S[f], W[f], id, e } if (d >= 600) print k, at, "took", c, d, id, e }' "$T/sp" > "$T/sn"
  sort -t "$TAB" -k2,2nr "$T/sn" "$_sf" | awk -F'\t' '$3 == "took" { if (!t[$6]++ && ++m <= 3) print; next } $3 != "-" && !s[$1, $3]++' > "$T/so" && put "$_sf" < "$T/so"; }
rtime() { G log -1 --format=%ct "refs/heads/vid-results/$1" 2>/dev/null || echo 0; }
amlist() { : > "$T/am2"; [ -f .vid/tw/log ] || return 0
  if [ -z "$MAN" ] && [ "$KIND" != task ]; then awk -v n="$1" "$LANDF"'BEGIN { landf(n, ".vid/tw/log", S); for (r in S) if (S[r] != "gone") print r "\t" ((S[r] == "wait") ? "2999-01-01T00:00:00Z" : S[r]) }' > "$T/am"; else awk -v n="$1" '$1 == "amended" && $2 == n { a = ""; for (i = 3; i <= NF; i++) if ($i ~ /^at=/) a = substr($i, 4); for (i = 3; i <= NF; i++) if ($i ~ /^(added|restated)=/) { m = split(substr($i, index($i, "=") + 1), w, ","); for (j = 1; j <= m; j++) if (w[j] != "" && w[j] != "-") A[w[j]] = a } } END { for (r in A) print r "\t" A[r] }' .vid/tw/log > "$T/am"; fi
  while IFS=$TAB read -r r a; do printf '%s\t%s\n' "$r" "$(epoch "$a")" >> "$T/am2"; done < "$T/am"; }
amends() { : > "$T/oldr"; [ -s "$T/am2" ] || return 0; awk -F'\t' -v t="$(rtime "$1")" '$2 + 0 >= t + 0 { print $1 }' "$T/am2" > "$T/oldr"; awk -v i="$1" '{ print "of\t" $0 "\t" i }' "$T/oldr" >> "$T/in"; }
isold() { grep -qxF -e "$1" -e "${1%-T[0-9]*}" "$T/oldr"; }
# fdl (SP-F73): the `fd` line of the folder d of the row r, at D: its name ($FK before it, the report's in GitHub manual), its control and its
# row, the two empty for no row; FD gains the row
fdl() { c=''; [ -z "$r" ] || { c=$(G show "$D/control.txt" 2>/dev/null | head -n 1 | tr -d ' \r' || true); FD="$FD $r"; }; printf 'fd\t%s\t%s\t%s\n' "$FK$d" "$c" "$r" >> "$T/in"; }
# pool (FB-3 A1.2, GitHub manual): the ticket's red runs, under its own number or a sub-issue's, each read and shown, a refused one said; then every
# result report at the commit, its newest attempt, each by its own form: $T/pids. A refused one is said by left
pool() { RET=''; RWY=''; FD=''; RX=''; : > "$T/pids"; printf 'pool\t1\n' >> "$T/in"; amlist "$N"; subs "$N" > "$T/iss"
  for i in $(G for-each-ref --sort=-committerdate --format='%(refname:lstrip=3)' 'refs/heads/vid-results/red-*' 2>/dev/null); do x=${i#red-}; grep -qxF "${x%%-*}" "$T/iss" || continue
    if form "$i" ''; then printf 'ts\t%s\tread\t\nline\treport T2 %s read:%s\n' "$i" "$i" "$(tallyf "$i")" >> "$T/in"; amends "$i"; pushf "$i" "t$TAB$i"; else printf 'line\treport T2 %s refused %s\n' "$i" "$WHY" >> "$T/in"; fi; done
  for i in $(atids "$HD"); do form "$i" "$HD" || { RX=1; load "$i"; cat "$T/cx/$i/"[0-9]* 2>/dev/null | awk -F'\t' '$1 == "c" { print "xc\t" $2 "\t" $3 "\t" $4 "\t" $5 }' >> "$T/in"; continue; }; echo "$i" >> "$T/pids"; printf 'line\treport head %s read:%s\n' "$i" "$(tallyf "$i")" >> "$T/in"; amends "$i"; R=refs/heads/vid-results/$i
    poolin; olderin "$i"
    x=$(retw "$i"); [ -z "$x" ] || RWY="$RWY${RWY:+, }$x"   # every report's, so a second one's why is kept
    for w in engines environments retested; do R=refs/heads/vid-results/$i; case $w in retested) x=$(rets "$i") ;; *) x=$(sl "$i" "$w" | tr -d '\r'); [ -n "$x" ] || for o in $(older "$i" "$HD"); do R=refs/heads/vid-results/$o; [ -n "$x" ] || x=$(sl "$o" "$w" | tr -d '\r'); done ;; esac; x=$(printf '%s\n' "$x" | tr '\n' ' ' | sed 's/ *$//'); [ -z "$x" ] || grep -q "^tail$TAB$w: " "$T/in" || printf 'tail\t%s: %s\n' "$w" "$x" >> "$T/in"; done; done
  for r in $RET; do printf 'ret\t%s\n' "$r" >> "$T/in"; done; [ -z "$RWY" ] || printf 'tail\tretested-why: %s\n' "$RWY" >> "$T/in"
  if [ -s "$T/pids" ]; then printf 'hs\tread\t\n'; elif [ -n "$RX" ]; then printf 'hs\trefused\tits form\nline\treport head none\n'; else printf 'hs\tnone\t\nline\treport head none\n'; fi >> "$T/in"; }
# near (FB-3 A1.1): for each row with no case that ran in the reports at the commit, `near TAB <row> TAB <commit12>`, the newest other report it passed in
near() { awk -F'\t' 'NF == 6 && $4 == "missing" && $6 ~ /(^|; )(T[0-9]+: )?no case/ { print $1 }' "$T/ev" > "$T/nr"; [ -s "$T/nr" ] || return 0
  G for-each-ref --sort=-committerdate --format='%(refname:lstrip=3)' refs/heads/vid-results/ > "$T/no"; while read -r i <&6; do [ -s "$T/nr" ] || break; c=$(awk -F'\t' -v i="$i" '$1 == i { print substr($2, 1, 12) }' "$T/rl"); [ -n "$c" ] || continue; grep -qxF -e "$i" "$T/pids" && continue; form "$i" '' || continue; amends "$i"
    cat "$T/cx/$i/"[0-9]* | awk -F'\t' -v N="$T/nr" -v O="$T/oldr" -v c="$c" "$HT"' BEGIN { while ((getline l < O) > 0) old[l] = 1; while ((getline l < N) > 0) { bb = l; sub(/-T[0-9]+$/, "", bb); if (!(l in old) && !(bb in old)) r[++n] = l } } $1 == "c" { x = norm($2); for (i = 1; i <= n; i++) if (hit(x, r[i])) { if ($3 == "passed") p[i] = 1; else b[i] = 1 } } END { for (i = 1; i <= n; i++) if (p[i] && !b[i]) print "near\t" r[i] "\t" c }' > "$T/nn"
    cat "$T/nn" >> "$T/ev"; cut -f2 "$T/nn" > "$T/nx"; grep -vxFf "$T/nx" "$T/nr" > "$T/nr2" || true; mv "$T/nr2" "$T/nr"; done 6< "$T/no"; }
# setups <key>: R12's count, the setup: errors of each engine over the pull request's head reports (the key pr-<p>), or a ticket's
# (GM-4 E1, step-<n>), each head's newest attempt, as tail lines
setups() { : > "$T/su"; for h in $(G for-each-ref --format='%(refname:lstrip=3)' "refs/heads/vid-results/$1-*" 2>/dev/null | sed -n "s/^$1-\([0-9a-f]\{12\}\)-[0-9][0-9]*\$/\1/p" | sort -u); do
    k=$(newest "$1-$h"); i=$1-$h-$k; form "$i" '' || continue; R=refs/heads/vid-results/$i
    for e in $(G ls-tree --name-only "$R:$i" | sed -n 's/^cases-\([^ ]*\)\.xml$/\1/p'); do cases "$R:$i/cases-$e.xml" | awk -F'\t' -v e="$e" '$1 == "c" && $3 == "errored" && $4 ~ /^setup:/ { n++ } END { print e "\t" n + 0 }'; done; done >> "$T/su"
  awk -F'\t' '{ if (!($1 in n)) o[++m] = $1; n[$1] += $2; k[$1]++ } END { for (i = 1; i <= m; i++) if (n[o[i]]) printf "tail\tsetup errors %s: %d cases over %d runs\n", o[i], n[o[i]], k[o[i]] }' "$T/su" >> "$T/in"; }
# more <row> <kind> <class>: a row beyond the ticket's own. A journey is one line, every transition's cases needed, or a line each when retested
more() { has "$1" && return 0; case "$RTD " in *" ${1%-T[0-9]*} "*) return 0 ;; esac; n=$(tcount "$1"); m=$(mark "$1"); case " $RET " in *" $1 "*) i=0; while [ "$i" -lt "${n:-0}" ]; do i=$((i + 1)); printf 'row\t%s-T%d\ttransition\t%s\t%s\t%s\n' "$1" "$i" "$3" "$m" "$1"; done >> "$T/in.rows"; [ "${n:-0}" = 0 ] || return 0 ;; esac
  printf 'row\t%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$m" "$1" "${n:-0}" >> "$T/in.rows"; }
# CASF (SPEC-DETAIL-SPEC.md, R8): casl, the cases of a Faulted rows line that each owe a break (`a break for each of its cases [1] [3], …`, checks/writer.sh fcases);
# ctls, those of a row line that are its control. cas_ <row>: them for a row beyond the ticket's own faulted ones, from the newest ticket that holds it, as a later note
# restates its lines (lib.sh tkw), read as ticket() reads its own; with no one ticket on record, every ticket's text
cas_() { ! grep -q "^cas$TAB$1$TAB" "$T/in.rows" || return 0; _cf=$(tfile "$1"); _cn=${_cf#.vid/tw/out/issue-}; _cn=${_cn%.md}
  case $_cn in ''|*[!0-9]*) cat $_cf /dev/null 2>/dev/null || : ;; *) sed -n '/^> /p' ".vid/tw/out/noted-$_cn.md" 2>/dev/null || :; tkw "$_cn" ;; esac | awk -v r="$1" "$CASF"'index($0, "> ") == 1 && index($0, r " |") && (index($0, "> " r " |") == 1 || index($0, "| " r " |")) { c = ctls($0) } index($0, "- " r ": ") == 1 && (x = casl($0)) != "" { l = x } END { if (l != "") print "cas\t" r "\t" l "\t" c }' >> "$T/in.rows"; }
# v0.26.10.25.5 (R4): stale <n>, the ids landed after ticket n was published; tfile <row>, the newest ticket holding it, by the log
stale() { [ -f .vid/tw/log ] || return 0; awk -v n="$1" "$LANDF"'BEGIN { landf(n, ".vid/tw/log", S); for (r in S) if (S[r] == "gone") print r }' | sort -u; }   # by the log's order: a landing's line follows the ticket's
tfile() { n=''; [ ! -f .vid/tw/log ] || n=$(awk -v r="$1" -v HA="$T/ha" 'BEGIN { while ((getline l < HA) > 0) A[l] = 1 } ($1 == "published" || $1 == "amended") { for (i = 3; i <= NF; i++) if ($i ~ /^rows=/ && index("," substr($i, 6) ",", "," r ",")) { n = $2; if ($2 in A) h = $2 } } END { print (h != "") ? h : n }' .vid/tw/log 2>/dev/null)
  if [ -n "$n" ] && [ -f ".vid/tw/out/issue-$n.md" ]; then echo ".vid/tw/out/issue-$n.md"; else ls .vid/tw/out/issue-*.md 2>/dev/null; fi; }
# heldat <commit>, for a close (docs/specs/STEP-TESTS-SPEC.md, R8): $T/ha, the tickets whose merge on record that commit holds, by one git command: tfile then takes the newest
# of them that holds a row, so that a transition a ticket still to merge adds to a journey is not asked of a commit that cannot have it; with none, the newest, as before
heldat() { : > "$T/ha"; { cat .vid/decide/merges 2>/dev/null; awk -F'\t' '$1 == "merged" { print $2 "\t" $3 "\t" $4 "\t" $5 }' .vid/round/read 2>/dev/null; } | awk -F'\t' 'BEGIN { while ((getline l < ".vid/decide/merged-prs") > 0) m[l] = 1 } ($1 in m) && $4 != "-" && $4 != "" && !($2 in s) { s[$2] = 1; print $2 "\t" $4 }' > "$T/hm"
  [ ! -s "$T/hm" ] || G rev-list "$1" 2>/dev/null | awk -F'\t' 'FILENAME == ARGV[1] { M[$1] = $2; next } { H[$1] = 1 } END { for (t in M) if (M[t] in H) print t }' "$T/hm" - > "$T/ha"; }
tcount() { grep -h "^> $1 | " $(tfile "$1") /dev/null 2>/dev/null | head -n 1 | awk '{ t = 0; p = index($0, "transitions:"); if (p) { r = " " substr($0, p + 12); while ((q = index(r, " " (t + 1) ". ")) > 0) { r = substr(r, q + 1); t++ } } print t }'; }
has() { awk -F'\t' -v r="$1" '$1 == "row" && ($2 == r || $6 == r) { f = 1 } END { exit !f }' "$T/in.rows"; }
mark() { x=$(grep -h "^- ${1%-T[0-9]*} marks: " $(tfile "${1%-T[0-9]*}") /dev/null 2>/dev/null | head -n 1 | sed 's/^- [^ ]* marks: //' || true); printf '%s' "${x:--}"; }
cmd_check() { I=${1:-}; [ $# -gt 0 ] && shift; N=''; C=''; while [ $# -ge 2 ]; do case $1 in --ticket) N=$2 ;; --commit) C=$2 ;; *) die "unknown $1" ;; esac; shift 2; done
  [ -n "$I" ] && [ -n "$N" ] || die 'usage — sh checks/results.sh check <id> --ticket <n> [--commit <asked>]'; ticket "$N"
  if form "$I" "$C"; then echo "ok $I"; else echo "refused $WHY"; exit 1; fi; }
cmd_page() { E=${1:-}; [ -f "$E" ] || die "no evidence file at '$E'"; M=$T/$(basename "${E%.txt}").md
  awk -F'\t' -v n="$(basename "$E" .txt)" 'BEGIN { print "# Results: " n "\n" } function c(s) { gsub(/\|/, "/", s); return s }
    NF == 6 { if (!h++) print "\n| Row | Kind | Red | T3 | Fault | Reason |\n|---|---|---|---|---|---|"; printf "| %s | %s | %s | %s | %s | %s |\n", c($1), c($2), c($3), c($4), c($5), c($6); next }
    { if (h && !t++) print ""; print "- " $0 }' "$E" > "$M"; sh "$HERE/page.sh" "$M" --out "${E%.txt}.html"; }
cmd_declare() { P=''; HD=''; K=''; EN=''; WD=''; WS=''; while [ $# -ge 2 ]; do case $1 in --pr) P=$2; K=pr-$2 ;; --head|--at) HD=$2 ;; --ticket) K=step-$2 ;; --engines) EN=$2 ;; --words) WD=$2; WS=1 ;; *) die "unknown $1" ;; esac; shift 2; done
  # GM-4 F16: the engines the owner names, in their words: this the one writer of the handed record's engines line
  if [ -n "$EN$WS" ]; then [ -z "$K$HD" ] || die 'usage — sh checks/results.sh declare --engines "<primary> <other>…" --words "<the owner'"'"'s words>"'
    printf '%s' "$EN" | grep -Eq '^[A-Za-z0-9._+-]+( [A-Za-z0-9._+-]+)*$' || { echo "ViD results: refused — \"$EN\" is not the engines' names, the primary first, a space between" >&2; exit 1; }
    [ -n "$(printf '%s' "$WD" | tr -d '[:space:]')" ] || { echo "ViD results: refused — the engines go on record only in the owner's words" >&2; exit 1; }
    mkdir -p .vid/tw; { grep -v '^engines ' .vid/tw/handed 2>/dev/null || true; printf 'engines %s | stand-in: owner at %s, words "%s"\n' "$EN" "$(now)" "$(printf '%s' "$WD" | tr '\t\n' '  ' | tr '"' "'")"; } > "$T/h" || exit 1; put .vid/tw/handed < "$T/h" || exit 1
    echo "declared engines=$EN by the owner's words"; [ ! -d .vid/decide ] || sh "$HERE/close.sh" engines; return 0; fi   # AUTO-START R10: the closes that are out
  [ -n "$K" ] && [ -n "$HD" ] || die 'usage — sh checks/results.sh declare --pr <p> --head <commit> | --ticket <n> --at <commit> | --engines "<primary> <other>…" --words "<w>"'
  HD=$(G rev-parse -q --verify "$HD^{commit}" 2>/dev/null || echo "$HD"); H=$(printf %s "$HD" | cut -c1-12); if [ -n "$MAN" ]; then mdeclare; return 0; fi; k=$(newest "$K-$H"); [ -n "$k" ] || { echo "no head report at $H"; return 0; }; i=$K-$H-$k; KIND=''
  form "$i" "$HD" || { echo "refused $WHY"; return 0; }; E=$(sl "$i" engines | head -n 1); M=$(sl "$i" environments | head -n 1); declared; }
# FB-3 A1.3 (GitHub manual): the engines (by spaces or commas, FB-5 B1.3) and the environments, when given, of the reports at the commit, each the first report's that names them
mdeclare() { E=''; M=''; KIND=''; for i in $(atids "$HD"); do form "$i" "$HD" || continue; for i in $i $(older "$i" "$HD"); do R=refs/heads/vid-results/$i; [ -n "$E" ] || E=$(sl "$i" engines | tr -d '\r' | head -n 1 | tr ', ' '  ' | tr -s ' ' | sed 's/ $//'); [ -n "$M" ] || M=$(sl "$i" environments | tr -d '\r' | head -n 1); done; done; [ -n "$E$M" ] || { echo "no engines or environments declared at $H"; return 0; }; declared; }
declared() {
  if [ -n "$E" ]; then mkdir -p .vid/tw; { grep -v '^engines ' .vid/tw/handed 2>/dev/null || true; printf 'engines %s | stand-in: results reader\n' "$E"; } > "$T/h" || exit 1; put .vid/tw/handed < "$T/h" || exit 1; fi
  # 0.26.10.29.2 (R10): stacks= and unverified-rows= are rewritten only when the declared count differs from stacks=; the same
  # count leaves a recorded raise (plan-change what=other naming unverified-rows=<n>) standing, as develop re-measures only on a
  # change; a budget with no unverified-rows= line is written whole
  # both read as numbers (02 is 2, written 2), and no stacks= line is one environment, as the planner and admission read it
  case $M in ''|*[!0-9]*) ;; *) M=$(printf '%s' "$M" | sed 's/^0*//'); M=${M:-0} ;; esac
  OS=$(sed -n 's/^stacks=0*\([0-9][0-9]*\).*/\1/p' .vid/budget 2>/dev/null | head -n 1); OS=${OS:-1}; NM=$M; [ "$OS" != "$M" ] || ! grep -q '^unverified-rows=' .vid/budget 2>/dev/null || NM=''
  [ -n "$MAN" ] || ! grep -q '^devagent:' .vid/tw/settings 2>/dev/null || NM=''   # PD §6: in GitHub auto, while a registry exists no head report rewrites the budget, so the owner's ceiling stands; GitHub manual as before
  case $NM in ''|*[!0-9]*) ;; *) { grep -vE '^(stacks|unverified-rows)=' .vid/budget 2>/dev/null || true; printf 'stacks=%s\nunverified-rows=%s\n' "$M" "$((60 * M))"; } > "$T/b" || exit 1; put .vid/budget < "$T/b" || exit 1 ;; esac
  echo "declared engines=${E:--} environments=${M:--}"; }
# the close's reading of one chunk, from the stream: a <attempt>, each well-formed one, the newest first; c <engine> <attempt> <name> <status> <first line>;
# u <row> <transitions>; h <engine> <row> <name> <report> <attempt>, a case of the row's newest accepted head report; q <rule row>; v <rule row> <covers> <attempt>.
# Each row in each engine of the chunk, from the attempts RDF gives it: passed, failed, could not run, not run, or, in phase 2 with no case at
# all, an x line for the engine line. Then the chunk's line and its rows, and a from line for a row read from an attempt before the newest. TOP, the newest attempt read
CL=$HT$LTF$RDF'
  function unit(u, e,   s, i, n, bad, su) { n = 0; bad = 0; su = 0; s = cur(e, u); if (s == "") return "none"
    for (i = 1; i <= nc[s]; i++) if (hit(cn[s, i], u) && !(nld && cs[s, i] == "skipped" && elsewhere(u, cr[s, i]))) { n++; if (cs[s, i] == "errored" && cf[s, i] ~ /^setup:/) su++; else if (cs[s, i] != "passed") { bad++; if (FN == "") FN = cr[s, i] } }
    if (n && ak[s] < ak[al[e, 1]]) FRM[ak[s]] = 1
    return !n ? "none" : bad ? "failed" : su ? "setup" : "passed" }
  # FB-3 A1.5 (GitHub manual, MAN): every file of the report of a chunk is one pool, for each engine of the chunk: a unit passes when one file has a case
  # of it and all there passed, and none has a failed or errored one; a skipped or setup: case in another file stops nothing
  function unitm(u,   i, j, f, n, g, b, s, p, sk, w) { g = 0; s = 0; sk = 0; w = ""
    for (j = 1; j <= an[""]; j++) { f = al["", j]; if (ak[f] > TOP || past(f, u)) continue; n = 0; b = 0; p = 0; for (i = 1; i <= nc[f]; i++) if (hit(cn[f, i], u) && !(nld && cs[f, i] == "skipped" && elsewhere(u, cr[f, i]))) { n++; if (ak[f] < K) FRM[ak[f]] = 1; if (cs[f, i] == "failed" || (cs[f, i] == "errored" && cf[f, i] !~ /^setup:/)) { if (FN == "") FN = cr[f, i]; return "failed" } if (cs[f, i] == "errored") b++; else if (cs[f, i] != "passed") { p++; w = cr[f, i] } }
      if (!n) continue; if (b) s++; else if (p) sk++; else g++ }
    if (g) return "passed"; if (s) return "setup"; if (sk) { if (FN == "") FN = w; return "failed" } return "none" }
  function un(u, e) { return (MAN != "") ? unitm(u) : unit(u, e) }
  # PH-2: lack <row> <engine>: the row, or a transition of it, has a case in no attempt: not run, GN saying which; failed, in those words, when an
  # earlier report of the chunk at the commit lacked it too, or in phase 2
  function lack(r, e,   k, u) { GN = ""; for (k = 0; k <= nt[r]; k++) { u = k ? r "-T" k : r; if (un(u, e) != "none") continue; if (GN == "") GN = u " with no case"; if (P2 || LOW < TOP) { FN = GN; return "failed" } } return "not run" }
  # gone <row> <engine>: a case the accepted head report named, of the row or a transition as it is read, that the attempt it is read from lacks
  function uof(r, nm,   k) { for (k = 1; k <= nt[r]; k++) if (hit(nm, r "-T" k)) return r "-T" k; return r }
  function gone(r, e,   k, j, s, u, nm, f) { for (k = 1; k <= nh[r, e]; k++) { nm = hn[r, e, k]; u = uof(r, nm); f = 0
      if (MAN == "") { s = cur(e, u); f = (s != "" && ((s, nm) in have)) } else for (j = 1; j <= an[""] && !f; j++) { s = al["", j]; if (ak[s] <= TOP && ((s, nm) in have) && !past(s, u)) f = 1 }
      if (!f) return 1 } return 0 }
  function full(r, e,   s, k, t, g) { FN = ""; g = 0; s = un(r, e); if (s == "none") return (P2 && !nh[r, e]) ? "none" : P2 ? "not run" : lack(r, e)
    for (k = 1; k <= nt[r]; k++) { t = un(r "-T" k, e); if (t == "none") g = 1; else if (t == "failed" || (t == "setup" && s == "passed")) s = t }
    if (s == "failed") return s; if (g) return lack(r, e); if (gone(r, e)) return "not run"; return (s == "setup") ? "could not run" : "passed" }
  # the attempt a rule row is read from in an engine: its covers: line is that one, and with none the newest
  function whose(r, e,   j, s, m) { if (MAN == "") { s = cur(e, r); return (s == "") ? K : ak[s] } m = 0; for (j = 1; j <= an[""]; j++) { s = al["", j]; if (ak[s] > m && holds(s, r)) m = ak[s] } return m ? m : K }
  BEGIN { FS = "\t"; ne = split(CE, en, " "); P2 = (C !~ /^p1c/); LOW = K }
  $1 == "a" { if ($2 + 0 < LOW + 0) LOW = $2 + 0; if (MAN == "") for (j = 1; j <= ne; j++) aset(en[j] SUBSEP ($2 + 0), en[j], $2, "", ""); next }
  $1 == "c" { s = $2 SUBSEP ($3 + 0); if (MAN != "") aset(s, "", $3, ($2 ~ /^cases-[^ ]+[.]xml$/) ? $2 : "", ""); i = ++nc[s]; cn[s, i] = norm($4); cr[s, i] = $4; cs[s, i] = $5; cf[s, i] = $6; have[s, norm($4)] = 1; next }
  $1 == "u" { ro[++nr] = $2; nt[$2] = $3 + 0; next } $1 == "ld" { ldr[++nld] = $2; ldp[nld] = $3; next }
  $1 == "q" { RL[$2] = 1; next } $1 == "v" { CV[$2, $4 + 0] = $3; next }
  $1 == "h" { if (!hit(norm($4), $3)) next; s = "H" SUBSEP $2 SUBSEP $3 SUBSEP $5 SUBSEP $6; if (!(s in ag)) { HL[++nhl] = s; HR[nhl] = $3; HE[nhl] = $2 } aset(s, "H" SUBSEP $2 SUBSEP $3 SUBSEP $5, $6, "", ""); i = ++nc[s]; cn[s, i] = norm($4); next }
  END { K += 0; TOP = 1000000000; for (j = 1; j <= nhl; j++) { s = HL[j]; r = HR[j]; e = HE[j]; for (i = 1; i <= nc[s]; i++) if (!((e, r, cn[s, i]) in hs) && !past(s, uof(r, cn[s, i]))) { hs[e, r, cn[s, i]] = 1; hn[r, e, ++nh[r, e]] = cn[s, i] } } TOP = K
    for (i = 1; i <= nr; i++) { r = ro[i]; for (j = 1; j <= ne; j++) { e = en[j]; GN = ""; split("", FRM); v = full(r, e)
        if (r in RL) { a = whose(r, e); if (!((r, a) in CV)) { if (MAN == "") { v = "not run"; GN = "" } } else if (CV[r, a] + 0 == 0) { v = "failed"; FN = "covers 0" } }   # v0.26.10.26.2 (R4): CS reads a rule row by its covers: line, in every engine
        if (v == "none") { X[++nx] = "x\t" e "\t" r; continue }
        if (v == "could not run") { for (TOP = K - 1; TOP >= LOW; TOP--) { split("", FRM); if (full(r, e) == "passed") { v = "passed"; break } } if (v == "passed") FRM[TOP] = 1; TOP = K }   # CK-T-109
        L[++nl] = "row\t" C "\t" e "\t" r "\t" v (v == "failed" ? "\t" FN : (v == "not run" && GN != "") ? "\t" GN : ""); if (v == "failed") red = 1; else if (v != "passed") inc = 1
        if (v ~ /^(passed|failed|could not run)$/) for (a = K - 1; a >= LOW; a--) if (a in FRM) fm[++nfm] = "from\t" C "\t" e "\t" r "\t" a } }
    print "chunk\t" C "\t" (red ? "red" : inc ? "incomplete" : "green") "\t" K; for (i = 1; i <= nl; i++) print L[i]; for (i = 1; i <= nfm; i++) print fm[i]; for (i = 1; i <= nx; i++) print X[i] }'
# acc <row> <engines>: h lines, the cases of the row's newest accepted head report whose head is an ancestor of the close's commit (CK-R-160)
acc() { awk -F'\t' -v r="$1" '($4 == r || index($4, r "-T") == 1) && $5 ~ /^(accepted|accepted by ruling|passing)$/ { print NR "\t" $2 "\t" $3 }' .vid/decide/log 2>/dev/null | sort -rn | while IFS=$TAB read -r _n p h; do
    # FB-5 B1.4: a head accepted on its own pull request is on record at its merge (merges), a squash of it too: it is read by that merge's ancestry
    mh=$(awk -F'\t' -v k="$p-$h" '$1 == k { m = $4 } END { if (m != "") print m }' .vid/decide/merges 2>/dev/null || true); G merge-base --is-ancestor "${mh:-$h}" "$C" 2>/dev/null || continue
    # FB-3 A1.5 (GitHub manual): the accepted reports at the commit the ticket was decided at; an engine's names from a file named cases-<engine>.xml alone
    if [ -n "$MAN" ]; then fh=$(G rev-parse -q --verify "$h^{commit}" 2>/dev/null || true); [ -n "$fh" ] || continue; for q in $(atids "$fh"); do form "$q" "$fh" || continue; k=1000000000; for i in $q $(older "$q" "$fh"); do [ "$i" = "$q" ] || k=${i##*-}; for e in $2; do awk -F'\t' -v n="cases-$e.xml" '$4 == n && $2 == 1 { print $1 }' "$T/cx/$i/names" | while read -r x; do awk -F'\t' -v e="$e" -v r="$1" -v q="$q" -v k="$k" '$1 == "c" { print "h\t" e "\t" r "\t" $2 "\t" q "\t" k }' "$T/cx/$i/$x"; done; done; done; done; break; fi
    case $p in step-*) kq=$p ;; *) kq=pr-$p ;; esac; q=$(newest "$kq-$h"); [ -n "$q" ] || continue; q=$kq-$h-$q   # GM-4 E2: a ticket's too
    for i in $q $(older "$q" ''); do for e in $2; do cases "refs/heads/vid-results/$i:$i/cases-$e.xml" | awk -F'\t' -v e="$e" -v r="$1" -v q="$q" -v k="${i##*-}" '$1 == "c" { print "h\t" e "\t" r "\t" $2 "\t" q "\t" k }'; done; done; break; done; }
# v0.26.10.26.1 (R2, R4): stdir <N>, the stage's newest candidate folder; ids, every id of INVENTORY.md, a line each
stdir() { c=''; for d in $(ls ".vid/decide/stage/$1" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f ".vid/decide/stage/$1/$d/ask" ] && c=$d; done; echo ".vid/decide/stage/$1/${c:-0}"; }
# GM-4 E12: the inventory read at the applied commit (lib.sh applied; in GitHub auto HEAD, docs/specs/FLOW-WAITS-SPEC.md, C2), so no read carries a pending change or a
# draft in the tree; the tree only where there is no commit yet
invat_() { _a=$(applied) || _a=''; if [ -n "$_a" ]; then git show "$_a:INVENTORY.md" 2>/dev/null; elif ! manual; then cat INVENTORY.md 2>/dev/null; fi; }
invids() { invat_ | sed -n '/^```vid-inventory/,/^```$/p' | awk -F'|' '{ a = $1; gsub(/[ \t]/, "", a); b = $2; gsub(/[ \t]/, "", b); if (a ~ /^ROW-[0-9]+$/) print a; else if (b ~ /^[A-Z]+-[0-9]+$/) print b }'; }
# unmatched <rev> <engine>: the rest chunk's cases whose name holds no id of the inventory, `unmatched <case> <status>`. A passed case of a task
# ticket's line, TASK-<j>-<i>, is that task's and none (the DevAgent communication design §4.5); one that did not pass is said as any
unmatched() { invids > "$T/ids"; cat .vid/tw/out/issue-*.md 2> /dev/null | sed -n 's/^> \(TASK-[0-9]*-[0-9]*\) | .*/\1/p' | sort -u > "$T/tids"
  cases "$1" | awk -F'\t' -v I="$T/ids" -v K="$T/tids" "$HT"' BEGIN { while ((getline l < I) > 0) W[++n] = l; m = n; while ((getline l < K) > 0) W[++m] = l }
    $1 == "c" { c = norm($2); f = 0; for (i = 1; i <= ($3 == "passed" ? m : n) && !f; i++) f = hit(c, W[i])
      if (!f) print "unmatched\t" $2 "\t" $3 }'; }   # the format matching: separators one for one, the id whole
cmd_close() { S=''; ST=''; CS=''; CCA=''; while [ $# -ge 2 ]; do case $1 in --step) S=$2 ;; --stage) ST=$2 ;; --cs) ST=$2; CS=cs ;; --cr) ST=$2; CS=cr ;; --cp) ST=$2; CS=cp ;; --candidate) CCA=$2 ;; *) die "unknown $1" ;; esac; shift 2; done
  [ -n "$S$ST" ] || die 'usage — sh checks/results.sh close --step <step> | --stage <N> | --cs <N>'; CD=.vid/decide/close/$S; [ -z "$ST" ] || { S=stage-$ST; CD=$(stdir "$ST"); [ -z "$CCA" ] || CD=.vid/decide/stage/$ST/$CCA; }; [ -z "$CS" ] || { case $CS in cs) S=staging-$ST ;; cr) S=rehearsal-$ST ;; cp) S=production-$ST ;; esac; CD=$CD/$CS; }   # v0.26.10.27.3: --candidate, CP read at its own candidate
  [ -f "$CD/ask" ] || for d in $(ls "$CD" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f ".vid/decide/close/$S/$d/ask" ] && CD=.vid/decide/close/$S/$d; done; [ -f "$CD/ask" ] || die "no close ask at $CD/ask"
  [ ! -f "$CD/withdrawn" ] || die "the newest close ask of $S is withdrawn ($(head -n 1 "$CD/withdrawn")): a report for it is not read"
  I=$(awk -F'\t' '$1 == "issue" { print $2; exit }' "$CD/ask"); C=$(awk -F'\t' '$1 == "commit" { print $2; exit }' "$CD/ask"); [ -n "$I" ] && [ -n "$C" ] || die "$CD/ask names no issue or no commit"
  heldat "$C"; KIND=''; : > "$T/co"; awk -F'\t' '$1 == "chunk"' "$CD/ask" > "$T/ch"
  while IFS=$TAB read -r _w CH CE RW <&3; do k=$(newest "req-$I-$CH")
    if [ "$CH" = p1cx ]; then   # the rest chunk (R4): no row; its cases matching no id of the inventory listed
      # v0.26.10.26.7 (R7, W-9): a report with no test case is green only with the line `none left` in its results.txt
      if [ -n "$k" ] && form "req-$I-$CH-$k" "$C"; then i=req-$I-$CH-$k; nc=0; if [ -n "$MAN" ]; then nc=$(awk -F'\t' '{ n += $3 } END { print n + 0 }' "$T/cx/$i/names"); else for e in $CE; do nc=$((nc + $(cases "refs/heads/vid-results/$i:$i/cases-$e.xml" | grep -c '^c	' || true))); done; fi
        [ "$nc" -gt 0 ] || G show "refs/heads/vid-results/$i:$i/results.txt" 2>/dev/null | grep -qx 'none left' || WHY='no test case, and results.txt has no line none left'; fi
      if [ -n "$k" ] && [ -z "$WHY" ] && form "req-$I-$CH-$k" "$C"; then printf 'chunk\tp1cx\tgreen\t%s\n' "$k" >> "$T/co"; if [ -n "$MAN" ]; then cut -f4 "$T/cx/req-$I-$CH-$k/names" | while IFS= read -r f; do unmatched "refs/heads/vid-results/req-$I-$CH-$k:req-$I-$CH-$k/$f"; done >> "$T/co"; else for e in $CE; do unmatched "refs/heads/vid-results/req-$I-$CH-$k:req-$I-$CH-$k/cases-$e.xml"; done >> "$T/co"; fi
      else [ -z "$k" ] || printf 'refused\t%s\t%s\n' "req-$I-$CH-$k" "$WHY" >> "$T/co"; printf 'chunk\tp1cx\tabsent\t%s\n' "${k:--}" >> "$T/co"; fi; continue; fi
    if [ -n "$k" ] && form "req-$I-$CH-$k" "$C"; then speedk "req-$I-$CH-$k" "$I" || :; laterl > "$T/cc"
      A="req-$I-$CH-$k $(older "req-$I-$CH-$k" "$C")"; for i in $A; do j=${i##*-}; printf 'a\t%s\n' "$j" >> "$T/cc"; if [ -n "$MAN" ]; then while IFS=$TAB read -r x w0 n0 f <&5; do awk -F'\t' -v e="$f" -v a="$j" -v w="$w0" '$1 == "c" && (w == 1 || $3 == "failed" || $3 == "errored") { print "c\t" e "\t" a "\t" $2 "\t" $3 "\t" $4 }' "$T/cx/$i/$x"; done 5< "$T/cx/$i/names" >> "$T/cc"; else for e in $CE; do cases "refs/heads/vid-results/$i:$i/cases-$e.xml" | awk -F'\t' -v e="$e" -v a="$j" '$1 == "c" { print "c\t" e "\t" a "\t" $2 "\t" $3 "\t" $4 }'; done >> "$T/cc"; fi; done
      for r in $RW; do printf 'u\t%s\t%s\n' "$r" "$(tcount "$r")"; acc "$r" "$CE"
        [ -n "$CS" ] && mark "$r" | grep -qE '(^|[ ;])rule($|[ ;])' && { printf 'q\t%s\n' "$r"; for i in $A; do R=refs/heads/vid-results/$i; sl "$i" covers | awk -v r="$r" -v a="${i##*-}" '$1 == r { print "v\t" $1 "\t" $2 "\t" a }'; done; }; done >> "$T/cc"; awk -v C="$CH" -v CE="$CE" -v K="$k" -v MAN="$MAN" "$CL" "$T/cc" >> "$T/co"
    else [ -z "$k" ] || printf 'refused\t%s\t%s\n' "req-$I-$CH-$k" "$WHY" >> "$T/co"; printf 'chunk\t%s\tabsent\t%s\n' "$CH" "${k:--}" >> "$T/co"
      for r in $RW; do for e in $CE; do printf 'row\t%s\t%s\t%s\tnot run\n' "$CH" "$e" "$r"; done; done >> "$T/co"; fi; done 3< "$T/ch"
  # R4 (v0.26.10.25.5): a row landed since the ask was asked has no evidence from it: its lines leave the read
  AT=$(sed -n "s/^asked$TAB//p" "$CD/ask" | head -n 1); if [ -s .vid/decide/landed ]; then awk -v a="$AT" 'FILENAME == ARGV[1] { if ($3 >= a) X[$1] = 1; next } ($1 == "row" || $1 == "from") { b = $4; sub(/-T[0-9]+$/, "", b); if (($4 in X) || (b in X)) next } { print }' .vid/decide/landed FS='\t' "$T/co" > "$T/co2" && cat "$T/co2" > "$T/co"; fi
  { grep -v "^x$TAB" "$T/co" || true
    awk -F'\t' '$1 == "row" { k = $4; if (!(k in o)) { o[k] = 1; id[++n] = k } if ($5 == "passed") p[k] = p[k] " " $3; else if ($5 == "failed") f[k] = f[k] " " $3 } END { for (i = 1; i <= n; i++) { k = id[i]; if (p[k] != "" && f[k] != "") print "split\t" k "\t" substr(p[k], 2) "\t" substr(f[k], 2) } }' "$T/co"
    awk -F'\t' '$1 == "x" && !s[$2, $3]++ { if (!($2 in n)) o[++m] = $2; n[$2]++ } END { for (i = 1; i <= m; i++) print "engine\t" o[i] "\t" n[o[i]] "\tcould not run" }' "$T/co"; } > "$T/rd" || exit 1
  mkdir -p "$CD"; put "$CD/read" < "$T/rd" || exit 1; cat "$T/rd"; }
# in <ask> (AUTO-START R10): each chunk of the ask one of whose reports can be read
cmd_in() { [ -f "${1:-}" ] || die 'usage — sh checks/results.sh in <ask>'; I=$(sed -n "s/^issue$TAB//p" "$1" | head -n 1); C=$(sed -n "s/^commit$TAB//p" "$1" | head -n 1); KIND=''; awk -F'\t' '$1 == "chunk"' "$1" > "$T/ch"
  while IFS=$TAB read -r _w CH CE RW <&3; do k=$(newest "req-$I-$CH"); [ -n "$k" ] || continue; if form "req-$I-$CH-$k" "$C" || [ -n "$(older "req-$I-$CH-$k" "$C")" ]; then echo "$CH"; fi; done 3< "$T/ch"; }
# grade --stage <N> (v0.26.10.26.1 R3): the newest S1 report of the stage's newest candidate, its form checked: `s1 read <k>`, then
# `grade <REQ> <word> <reason>` a line and `finding <line>`; or `s1 refused <k> <why>`, or `s1 absent -`. Written to the folder's s1read
# grade --ask <n> (v0.26.10.27.2 R1): an owner's grade ask's newest report, S1's form but its commit the ask's own, a finding's severity
# after its tag allowed, each line of a `vs` ask running on ` — vs: <word> — <reason>`, and a robustify ask's report its finding lines
# alone: `ask read <k>`, then `grade <REQ> <word> <reason> <vs word> <vs reason>` and `finding <line>`; or `ask refused <k> <why>`, or
# `ask absent -`. Written to .vid/decide/grade/<n>/read
cmd_gask() { CD=.vid/decide/grade/$1; [ -f "$CD/ask" ] || die "no grade ask at $CD/ask"; ak() { sed -n "s/^$1$TAB//p" "$CD/ask" | head -n 1; }
  I=$(ak issue); C=$(ak commit); RQ=$(ak reqs); VS=$(ak vs); k=$(newest "grade-$I")
  if [ -z "$k" ]; then printf 'ask\tabsent\t-\n' > "$T/g"
  elif ! form "grade-$I-$k" "$C"; then printf 'ask\trefused\t%s\t%s\n' "$k" "$WHY" > "$T/g"
  else G show "refs/heads/vid-results/grade-$I-$k:grade-$I-$k/grade.txt" | awk -v RQ=" $RQ " -v VS="$VS" -v k="$k" 'BEGIN { n = split(RQ, a, " "); for (i = 1; i <= n; i++) A[a[i]] = 1 }
      function no(w) { bad = bad (bad == "" ? "" : "; ") w }
      NR <= 2 && /^(by|commit):/ { next } /^[ \t]*$/ { next }
      /^finding: (bug|rule)( (high|medium|low))? — / { F[++nf] = $0; next }
      /^finding:/ { no("a finding not tagged bug or rule, or its severity not high, medium or low: " substr($0, 1, 60)); next }
      { r = $1; w = $2; why = $0; if (!sub(/^[^ ]+ [^ ]+ — /, "", why) || why ~ /^[ \t]*$/) { no(r " has no reason"); next }
        if (!(r in A)) { no(r " was not asked"); next } if (w !~ /^(pass|partial|facade|absent)$/) { no(r " has no word of the four: " w); next }
        if (r in G) { no(r " twice"); next } vw = ""; vy = ""
        if (VS != "") { p = index(why, " — vs: "); if (!p) { no(r " has no vs: word"); next } vy = substr(why, p + length(" — vs: ")); why = substr(why, 1, p - 1); if (why ~ /^[ \t]*$/) { no(r " has no reason"); next } vw = vy; sub(/ .*/, "", vw)
          if (vw !~ /^(pass|partial|facade|absent)$/) { no(r " has no vs: word of the four: " vw); next } if (!sub(/^[^ ]+ — /, "", vy) || vy ~ /^[ \t]*$/) { no(r " has no vs: reason"); next } }
        else if (index(why, " — vs: ")) { no(r " has a vs: word, and this ask has no vs commit"); next }
        G[r] = w; Y[r] = why; VW[r] = vw; VY[r] = vy; O[++no_] = r }
      END { for (r in A) if (!(r in G)) no(r " has no grade")
        if (bad != "") { printf "ask\trefused\t%s\t%s\n", k, bad; exit } printf "ask\tread\t%s\n", k; for (i = 1; i <= no_; i++) printf "grade\t%s\t%s\t%s\t%s\t%s\n", O[i], G[O[i]], Y[O[i]], VW[O[i]], VY[O[i]]; for (i = 1; i <= nf; i++) printf "finding\t%s\n", F[i] }' > "$T/g"; fi
  put "$CD/read" < "$T/g" || exit 1; cat "$T/g"; }
cmd_grade() { [ "${1:-}" = --ask ] && [ -n "${2:-}" ] && { cmd_gask "$2"; return; }; ST=''; while [ $# -ge 2 ]; do case $1 in --stage) ST=$2 ;; *) die "unknown $1" ;; esac; shift 2; done; [ -n "$ST" ] || die 'usage — sh checks/results.sh grade --stage <N> | --ask <n>'
  CD=$(stdir "$ST"); [ -f "$CD/s1ask" ] || die "no S1 ask at $CD/s1ask"; I=$(sed -n "s/^issue$TAB//p" "$CD/s1ask" | head -n 1); C=$(sed -n "s/^commit$TAB//p" "$CD/s1ask" | head -n 1)
  RQ=$(sed -n "s/^reqs$TAB//p" "$CD/s1ask" | head -n 1); k=$(newest "grade-$I")
  if [ -z "$k" ]; then printf 's1\tabsent\t-\n' > "$T/g"
  elif ! form "grade-$I-$k" "$C"; then printf 's1\trefused\t%s\t%s\n' "$k" "$WHY" > "$T/g"
  else G show "refs/heads/vid-results/grade-$I-$k:grade-$I-$k/grade.txt" | awk -v RQ=" $RQ " -v k="$k" 'BEGIN { n = split(RQ, a, " "); for (i = 1; i <= n; i++) A[a[i]] = 1 }
      NR <= 2 && /^(by|commit):/ { next } /^[ \t]*$/ { next }
      /^finding: (bug|rule)( (high|medium|low))? — / { F[++nf] = $0; next }   # v0.26.10.27.4: a severity after the tag, as RESULTS-FORMAT and 8.2 have it
      /^finding:/ { bad = bad (bad == "" ? "" : "; ") "a finding not tagged bug or rule, or its severity not high, medium or low: " substr($0, 1, 60); next }
      { r = $1; w = $2; why = $0; if (!sub(/^[^ ]+ [^ ]+ — /, "", why) || why ~ /^[ \t]*$/) { bad = bad (bad == "" ? "" : "; ") r " has no reason"; next }
        if (!(r in A)) { bad = bad (bad == "" ? "" : "; ") r " was not asked"; next } if (w !~ /^(pass|partial|facade|absent)$/) { bad = bad (bad == "" ? "" : "; ") r " has no word of the four: " w; next }
        if (r in G) { bad = bad (bad == "" ? "" : "; ") r " twice"; next } G[r] = w; Y[r] = why; O[++no] = r }
      END { for (r in A) if (!(r in G)) bad = bad (bad == "" ? "" : "; ") r " has no grade"
        if (bad != "") { printf "s1\trefused\t%s\t%s\n", k, bad; exit } printf "s1\tread\t%s\n", k; for (i = 1; i <= no; i++) printf "grade\t%s\t%s\t%s\n", O[i], G[O[i]], Y[O[i]]; for (i = 1; i <= nf; i++) printf "finding\t%s\n", F[i] }' > "$T/g"; fi
  put "$CD/s1read" < "$T/g" || exit 1; cat "$T/g"; }
# deploy --stage <N> (v0.26.10.26.2 R1, R6): the newest D1 report of the stage's newest candidate's okay, its form checked. Writes the okay's
# read: `d1 passed <k>` with `staging <address>`, `signin <role> <address>` and `differs <what> TAB <staging> TAB <production>` lines (none for
# `differs: none`); `d1 failed <k> <step> <yes|no|tooling>`; `d1 refused <k> <why>`; or `d1 absent -`
# FB-2 A4: --kind dn --target staging|production, a take-down, read from <c>/dn-<target>/: `dn down <k>` with `down TAB <target> TAB
# <address>` (report.txt's `outcome: down` and its `down: <target> <address>`), `dn failed <k> <why>` (`outcome: failed down — <why>`), or
# `dn refused <k> <why>`
dnread() { G show "$R:$1/report.txt" | tr -d '\r' | awk -v k="$2" -v tg="$DT" '/^outcome: *down[ \t]*$/ { o = "down"; next }
    /^outcome: *failed down — / { o = "failed"; w = $0; sub(/^outcome: *failed down — */, "", w); next } /^outcome:/ { o = "?" } /^down: / { t = $2; a = $3 } /^change: *tooling[ \t]*$/ { tl = 1 }
    END { if (o == "down") { if (t != tg || a == "") printf "dn\trefused\t%s\treport.txt has no down: %s <address> line\n", k, tg; else printf "dn\tdown\t%s\ndown\t%s\t%s\n", k, t, a }
      else if (o == "failed" && w !~ /^[ \t]*$/) printf "dn\tfailed\t%s\t%s\n%s", k, w, tl ? "change\ttooling\n" : ""
      else printf "dn\trefused\t%s\treport.txt has no outcome: down, nor outcome: failed down — <why>\n", k }'; }
# the DevAgent communication design §5.3: a fault of the dev side's own tooling. toold <id>: its report.txt says `change: tooling`; quotes <id>:
# the report's own lines, for the task the fault issues, `quote TAB <line>` each, by:, commit: and its decisions left out
toold() { G show "$R:$1/report.txt" 2>/dev/null | tr -d '\r' | grep -qE '^change: *tooling[[:space:]]*$'; }
quotes() { G show "$R:$1/report.txt" 2>/dev/null | tr -d '\r' | tr '\t' ' ' | grep -vE '^(by|commit|decisions?):|^ *$' | head -n 20 | sed 's/^/quote	/'; }
# v0.26.10.27.1 (R1, R4): --kind rh, the rehearsal, and d2, the production deploy, read from <c>/rh/ and <c>/d2/, the stage's newest
# closed candidate's folder (--candidate <c>); prodnow: production's commit, the newest line of .vid/decide/production (none: none yet)
prodnow() { [ -f .vid/decide/production ] || return 0; awk -F'\t' 'NF { c = $1 } END { print c }' .vid/decide/production; }
# over (docs/specs/STEP-TESTS-SPEC.md §2): of the rows on stdin, a line each, those whose cases took more than QUICK seconds in all in the newest report a ticket's decision on
# the row read, `<row> TAB <seconds>`: the primary engine's cases, by the names of the decision's evidence (.vid/results), an attempt before the newest where that one holds no case of
# the row, never one that names another commit; in GitHub manual, with no file of that name, the longest file. A row with no report, or a case with no time, is not known and prints nothing. All of them by one git process
QUICK=30
cmd_over() { cat > "$T/or"; [ -s "$T/or" ] && [ -s .vid/decide/log ] && [ -d .vid/code ] || return 0; PE=$(sed -n 's/^engines \([^ ]*\).* | stand-in.*/\1/p' .vid/tw/handed 2>/dev/null | tail -n 1)
  awk -F'\t' -v OR="$T/or" 'BEGIN { while ((getline l < OR) > 0) W[l] = 1 } ($4 in W) && $5 !~ /^(evidence missing|question open)$/ { K[$4] = (($2 ~ /^step-/) ? "" : "pr-") $2 "-" $3 } END { for (r in K) print K[r] "\t" r }' .vid/decide/log > "$T/ok"
  cut -f1 "$T/ok" | sort -u | awk -v PE="$PE" -v MAN="$MAN" '{ f = ".vid/results/" $0 ".txt"; while ((getline l < f) > 0) { if (l !~ /^report head [^ ]+ read:/) continue; split(l, w, " "); i = w[3]; s = substr(l, index(l, " read:") + 6); n = split(s, p, ";"); m = 0; has = 0
        for (j = 1; j <= n; j++) { x = p[j]; sub(/^ /, "", x); if (!match(x, / [0-9]+ passed,/)) continue; x = substr(x, 1, RSTART - 1); if (MAN == "") x = "cases-" x ".xml"; if (x == "cases-" PE ".xml") has = 1; N[++m] = x }
        b = i; k = 0; if (match(i, /-[0-9a-f]+-[0-9]+$/)) { k = i; sub(/^.*-/, "", k); b = substr(i, 1, length(i) - length(k) - 1) }
        for (j = 1; j <= m; j++) { if (N[j] ~ /[ \t]/ || ((has || MAN == "") && N[j] != "cases-" PE ".xml")) continue; if (!k) print "refs/heads/vid-results/" i ":" i "/" N[j] " " $0 "|0|" N[j]; for (q = k; q > 0; q--) { if (q < k && !((b, q) in QSN)) { QSN[b, q] = 1; print "refs/heads/vid-results/" b "-" q ":" b "-" q "/results.txt " $0 "|" q "|results.txt" }; print "refs/heads/vid-results/" b "-" q ":" b "-" q "/" N[j] " " $0 "|" q "|" N[j] (q < k ? "|old" : "") } } } close(f) }' > "$T/oq"
  [ -s "$T/oq" ] || return 0
  G cat-file --batch='VID-TIMES %(rest)' < "$T/oq" 2>/dev/null | awk -v OK="$T/ok" -v Q="$QUICK" -v MAN="$MAN" 'function at(t, a,   q, v, p) { if (!match(t, "[ \t\n\r]" a "[ \t\n\r]*=[ \t\n\r]*[\"\047]")) return ""; q = substr(t, RSTART + RLENGTH - 1, 1); v = substr(t, RSTART + RLENGTH); p = index(v, q); return substr(v, 1, p - 1) }
    function one(r) { if (!((K, r) in W) || (r in seen)) return; seen[r] = 1; x = K SUBSEP r SUBSEP A SUBSEP FL; if (OLD && !((K, A) in OKA)) return; C[x] = 1; if (tm ~ /^[0-9]*[.]?[0-9]+([eE][-+]?[0-9]+)?$/) S[x] += tm; else U[x] = 1 }
    BEGIN { while ((getline l < OK) > 0) { split(l, a, "\t"); W[a[1], a[2]] = 1; if (MAN != "") { d = a[2]; sub(/-/, "", d); ND[d] = a[2] } } RS = "<" }
    /^testcase[ \t\n\r]/ { split("", seen); nm = at($0, "name"); tm = at($0, "time"); gsub(/[-_.]/, "-", nm); n = split(nm, w, /[^A-Za-z0-9-]+/); for (i = 1; i <= n; i++) { m = split(w[i], y, "-"); for (j = 1; j <= m; j++) { if (j < m) one(y[j] "-" y[j + 1]); if (MAN != "" && (y[j] in ND)) one(ND[y[j]]) } } }
    /VID-TIMES / { n = split($0, h, "\n"); for (i = 1; i <= n; i++) if (index(h[i], "VID-TIMES ") == 1) { split(substr(h[i], 11), a, "|"); K = a[1]; A = a[2] + 0; FL = a[3]; OLD = (a[4] != "") } else if (FL == "results.txt" && h[i] ~ /^commit:/) { x = h[i]; gsub(/^commit:[ \t]*|[ \t\r]*$/, "", x); z = K; sub(/^.*-/, "", z); if (index(x, z) == 1) OKA[K, A] = 1 } }
    END { for (x in C) { split(x, a, SUBSEP); k = a[1] SUBSEP a[2]; if (!(k in T) || a[3] + 0 > T[k]) T[k] = a[3] + 0 }
      for (x in C) { split(x, a, SUBSEP); k = a[1] SUBSEP a[2]; if (a[3] + 0 != T[k]) continue; if (x in U) N[a[2]] = 1; if (S[x] > M[a[2]]) M[a[2]] = S[x] }
      for (r in M) if (!(r in N) && M[r] > Q) printf "%s\t%.3f\n", r, M[r] }' | sort; }
# slow --step <S> | --stage <N> [--candidate <c>] (docs/specs/SLOW-TESTS-SPEC.md, R2): the slow test files of that close's run, a line each, the slowest first: `<file> TAB <minutes now> TAB
# <hours in all> TAB <runs> TAB <its criteria>`; nothing when none is. A file's time is the seconds of its cases in one engine: over every chunk of this close, at its commit, each criterion
# from the newest attempt that holds it, as the close reads them; or in one cases file of any other report whose commit is the one its id names. It counts as a time only where no case of the file failed or errored, and never
# under faults/. Its hours are its seconds in every report, a cases file that stands unchanged in a later attempt once, and of a head report with a `kept:` line the files it ran itself alone.
# Slow: over the first of slowlim's numbers (lib.sh) in minutes, or over the second with the third in hours, at this close and in another passing run. A file
# raised before (.vid/decide/slow-files) is slow again only at twice its time then. The other reports are read only when a file is over the smaller limit here.
# slow --stage <N> --total (part P): `<seconds> <tests>` of the full run's newest reports, nothing when none is timed
SOV='function over(v, lim, f) { return v > lim * 60 && (!(f in R) || v >= 2 * R[f]) }'
cmd_slow() { S=''; ST=''; CCA=''; TOT=''; while [ $# -ge 1 ]; do case $1 in --total) TOT=1; shift; continue ;; --step) S=${2:-} ;; --stage) ST=${2:-} ;; --candidate) CCA=${2:-} ;; *) die "unknown $1" ;; esac; [ $# -ge 2 ] || die "$1 needs a value"; shift 2; done
  [ -n "$ST" ] || { [ -n "$S" ] && [ -z "$TOT" ]; } || die 'usage — sh checks/results.sh slow --step <step> | --stage <N> [--candidate <c>] [--total]'
  if [ -n "$ST" ]; then CD=$(stdir "$ST"); [ -z "$CCA" ] || CD=.vid/decide/stage/$ST/$CCA; else CD=.vid/decide/close/$S; for d in $(ls "$CD" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f ".vid/decide/close/$S/$d/ask" ] && CD=.vid/decide/close/$S/$d; done; fi
  [ -f "$CD/ask" ] || die "no run asked at $CD/ask"; I=$(awk -F'\t' '$1 == "issue" { print $2; exit }' "$CD/ask"); C=$(awk -F'\t' '$1 == "commit" { print $2; exit }' "$CD/ask"); awk -F'\t' '$1 == "chunk"' "$CD/ask" > "$T/sch"; : > "$T/stt"; KIND=''
  if [ -n "$TOT" ]; then while IFS=$TAB read -r _w ch _r <&3; do k=$(newest "req-$I-$ch"); [ -n "$k" ] || continue; i=req-$I-$ch-$k; G -c core.quotePath=off ls-tree --name-only "refs/heads/vid-results/$i:$i" 2>/dev/null | grep -i '[.]xml$' > "$T/sfx" || true
      while IFS= read -r f <&4; do G show "refs/heads/vid-results/$i:$i/$f" 2>/dev/null | awk -v TM=1 "$CA" | sed -n "s/^t$TAB//p" >> "$T/stt"; done 4< "$T/sfx"; done 3< "$T/sch"
    awk -F'\t' '$1 != "" { a += $1; if (!($2 in s)) { s[$2] = 1; n++ } } END { if (n) printf "%.0f %d\n", a, n }' "$T/stt"; return 0; fi
  : > "$T/sob"; LIM=$(slowlim); invids > "$T/ids"; [ ! -f .vid/decide/slow-files ] || cat .vid/decide/slow-files > "$T/srs"; touch "$T/srs"
  while IFS=$TAB read -r _w CH CE _r <&3; do k=$(newest "req-$I-$CH"); [ -n "$k" ] && form "req-$I-$CH-$k" "$C" || continue; A=req-$I-$CH-$k; [ "$CH" = p1cx ] || A="$A $(older "$A" "$C")"
    for i in $A; do if [ -n "$MAN" ]; then awk -F'\t' '$2 == 1 { print $4 }' "$T/cx/$i/names"; else printf 'cases-%s.xml\n' $CE; fi > "$T/sfx"
      while IFS= read -r f <&4; do ob=$(G rev-parse -q --verify "refs/heads/vid-results/$i:$i/$f" 2>/dev/null) || continue; ! awk -v o="$ob" -v c="$CH" '$1 == o && $2 != c { f = 1 } END { exit !f }' "$T/sob" || continue; echo "$ob $CH" >> "$T/sob"   # one file a team sent for two chunks is one run
        G show "refs/heads/vid-results/$i:$i/$f" 2>/dev/null | awk -v TM=1 "$CA" | sed -n "s/^t$TAB/$CH$TAB${i##*-}$TAB/p" | awk -F'\t' -v OFS='\t' -v f="$f" '{ $1 = $1 " " f } 1' >> "$T/stt"; done 4< "$T/sfx"; done; done 3< "$T/sch"
  # crit: the first criterion a case names, its transition with it, else the case's own name; LS every one it names
  awk -F'\t' -v ID="$T/ids" -v RF="$T/srs" -v L="$LIM" -v MAN="$MAN" "$SOV"'
    function crit(n,   w, y, i, j, k, m, x, t, c) { c = ""; LS = ""; t = n; gsub(/[-_.]/, "-", t); k = split(t, w, /[^A-Za-z0-9-]+/); for (i = 1; i <= k; i++) { m = split(w[i], y, "-"); for (j = 1; j <= m; j++) { x = ""
        if (j < m && ((y[j] "-" y[j + 1]) in W)) { x = y[j] "-" y[j + 1]; j++ } else if (MAN != "" && (y[j] in ND)) x = ND[y[j]]; if (x == "") continue; LS = LS " " x; if (c == "") c = x ((j < m && y[j + 1] ~ /^T[0-9]+$/) ? "-" y[j + 1] : "") } } return c == "" ? n : c }
    BEGIN { split(L, lm, " "); while ((getline l < ID) > 0) { W[l] = 1; d = l; sub(/-/, "", d); ND[d] = l } while ((getline l < RF) > 0) { split(l, x, "\t"); R[x[1]] = x[2] } }
    { n = ++N; a[n] = $2 + 0; g[n] = $1 SUBSEP crit($4); ls[n] = LS; if (a[n] > M[g[n]]) M[g[n]] = a[n]; e[n] = $1; sub(/^[^ ]* /, "", e[n]); s[n] = $3; b[n] = ($5 == "failed" || $5 == "errored"); f[n] = $6 }
    END { for (i = 1; i <= N; i++) { if (a[i] != M[g[i]]) continue; k = f[i] SUBSEP e[i]; F[k] = f[i]; S[k] += s[i]; if (b[i]) B[k] = 1; m = split(ls[i], x, " "); for (j = 1; j <= m; j++) if (!((f[i], x[j]) in Y)) { Y[f[i], x[j]] = 1; CR[f[i]] = CR[f[i]] (CR[f[i]] == "" ? "" : ", ") x[j] } }
      for (k in S) if (!(k in B) && S[k] > V[F[k]]) V[F[k]] = S[k]; for (k in V) if (over(V[k], lm[2] < lm[1] ? lm[2] : lm[1], k)) print k "\t" V[k] "\t" CR[k] }' "$T/stt" > "$T/scd"
  [ -s "$T/scd" ] || return 0
  # every report's cases files: sfl `<object> TAB <the report> <1 this close> <1 a fault> <1 another commit than its id names>`, each object once; skp, a report's kept: line, the files it ran itself
  G for-each-ref --format='%(refname)' refs/heads/vid-results/ 2>/dev/null | grep -v '^refs/heads/vid-results/deploy-' | tr '\n' '\0' > "$T/srf"
  xargs -0 -n 200 sh -c '[ $# -eq 0 ] || git --git-dir=.vid/code -c core.quotePath=off grep -a -l -F --no-color --no-recurse-submodules -e "<testcase" "$@" -- ":(icase)*.xml" || :' x < "$T/srf" 2>/dev/null | awk -v MAN="$MAN" '{ x = $0; sub(/^.*\//, "", x) } MAN != "" || x ~ /^cases-.*[.]xml$/' > "$T/sfp"
  xargs -0 -n 200 sh -c '[ $# -eq 0 ] || git --git-dir=.vid/code grep -a -E --no-color --no-recurse-submodules --no-line-number --no-column --no-heading --no-break -H -e "^kept: " "$@" -- "*/results.txt" || :' x < "$T/srf" 2>/dev/null | sed -n 's|^refs/heads/vid-results/\([^:]*\):[^:]*:kept: .*; run here: *|\1	|p' | tr -d '\r' > "$T/skp"
  { grep "^refs/heads/vid-results/req-$I-" "$T/sfp" || true; grep -v "^refs/heads/vid-results/req-$I-" "$T/sfp" || true; } > "$T/sfq"; mv "$T/sfq" "$T/sfp"   # an object under several names is this close's when one of them is
  # sbc: a report whose id names a head and whose commit: is another, no time of that head's
  xargs -0 -n 200 sh -c '[ $# -eq 0 ] || git --git-dir=.vid/code grep -a -E --no-color --no-recurse-submodules --no-line-number --no-column --no-heading --no-break -H -e "^commit: " "$@" -- "*/results.txt" || :' x < "$T/srf" 2>/dev/null | tr -d '\r' | sed -n 's|^refs/heads/vid-results/\([^:]*\):[^:]*:commit: *\([0-9a-f]*\).*|\1 \2|p' | awk '{ h = $1; sub(/-[0-9]+$/, "", h); sub(/^.*-/, "", h) } length(h) == 12 && h !~ /[^0-9a-f]/ && index($2, h) != 1 { print $1 }' > "$T/sbc"
  G cat-file --batch-check='%(objectname)' < "$T/sfp" 2>/dev/null | paste - "$T/sfp" | awk -F'\t' -v I="req-$I-" -v BC="$T/sbc" 'BEGIN { while ((getline l < BC) > 0) B[l] = 1 } length($1) >= 40 && !s[$1]++ { r = $2; sub(/^refs\/heads\/vid-results\//, "", r); sub(/:.*/, "", r); print $1 "\t" r " " (index(r, I) == 1) " " ($2 ~ /:[^:]*\/faults\//) " " (r in B) }' > "$T/sfl"
  MK=VID-FILE-$$-; G cat-file --batch="$MK%(rest)" < "$T/sfl" 2>/dev/null | awk -v TM=1 -v MK="$MK" "$CA" | awk -F'\t' -v CF="$T/scd" -v RF="$T/srs" -v KF="$T/skp" -v L="$LIM" "$SOV"'
    BEGIN { split(L, lm, " "); while ((getline l < CF) > 0) { split(l, x, "\t"); V[x[1]] = x[2]; CR[x[1]] = x[3] } while ((getline l < RF) > 0) { split(l, x, "\t"); R[x[1]] = x[2] }
      while ((getline l < KF) > 0) { split(l, x, "\t"); KP[x[1]] = 1; m = split(x[2], y, /, */); for (j = 1; j <= m; j++) { sub(/^.*[\/\\]/, "", y[j]); sub(/[ \t]+$/, "", y[j]); KR[x[1], y[j]] = 1 } } }
    $1 == "f" { split($2, w, " "); split("", s); split("", b); next }
    $1 == "t" { f = $5; if (!(f in V) || (!w[3] && (w[1] in KP) && !((w[1], f) in KR))) next; s[f] += $2; if ($4 == "failed" || $4 == "errored") b[f] = 1; next }
    $1 == "whole" { for (f in s) { H[f] += s[f]; n[f]++; if ($2 != 1 || w[2] || w[3] || w[4] || (f in b)) continue; if (over(s[f], lm[1], f)) E1[f] = 1; if (over(s[f], lm[2], f)) E2[f] = 1 } }
    END { for (f in V) if ((over(V[f], lm[1], f) && (f in E1)) || (H[f] >= lm[3] * 3600 && over(V[f], lm[2], f) && (f in E2))) printf "%s\t%.2f\t%.1f\t%d\t%s\n", f, V[f] / 60, H[f] / 3600, n[f], (CR[f] == "" ? "none named" : CR[f]) }' | sort -t "$TAB" -k2,2rn -k1,1; }
cmd_deploy() { ST=''; KD=d1; DCA=''; DT=''; while [ $# -ge 2 ]; do case $1 in --stage) ST=$2 ;; --kind) KD=$2 ;; --candidate) DCA=$2 ;; --target) DT=$2 ;; *) die "unknown $1" ;; esac; shift 2; done; [ -n "$ST" ] || die 'usage — sh checks/results.sh deploy --stage <N> [--kind d1|rh|d2|dn] [--target staging|production] [--candidate <c>]'
  case $KD in d1|rh|d2) ;; dn) case $DT in staging|production) ;; *) die 'a take-down is read with --target staging|production' ;; esac ;; *) die "no kind $KD" ;; esac; CD=$(stdir "$ST"); [ -z "$DCA" ] || CD=.vid/decide/stage/$ST/$DCA; CD=$CD/$KD; [ "$KD" != dn ] || CD=$CD-$DT
  [ -f "$CD/ask" ] || die "no okay at $CD/ask"; I=$(sed -n "s/^issue$TAB//p" "$CD/ask" | head -n 1); C=$(sed -n "s/^commit$TAB//p" "$CD/ask" | head -n 1); k=$(newest "deploy-$I")
  [ ! -f "$CD/closed" ] || { printf '%s\tclosed\t-\n' "$KD" > "$T/g" || exit 1; put "$CD/read" < "$T/g" || exit 1; cat "$T/g"; return 0; }   # a closed okay's report is not read
  if [ -z "$k" ]; then printf '%s\tabsent\t-\n' "$KD" > "$T/g"
  elif ! form "deploy-$I-$k" "$C"; then printf '%s\trefused\t%s\t%s\n' "$KD" "$k" "$WHY" > "$T/g"
  elif ! G show "$R:deploy-$I-$k/report.txt" | tr -d '\r' | grep -qE '^(decision: *[^ ]|decisions: *none[[:space:]]*$)'; then printf '%s\trefused\t%s\t%s\n' "$KD" "$k" 'report.txt has no decision: line, nor decisions: none' > "$T/g"   # 0.26.10.29.5 (DP-1 R2)
  elif [ "$KD" = dn ]; then dnread "deploy-$I-$k" "$k" > "$T/g"; ! grep -qx "change${TAB}tooling" "$T/g" || quotes "deploy-$I-$k" >> "$T/g"   # FB-2 A4
  elif [ "$KD" != d1 ]; then deploy2 "$KD" "deploy-$I-$k" "$k" > "$T/g"
  else i=deploy-$I-$k; o=$(G show "$R:$i/report.txt" | sed -n 's/^outcome: *//p' | head -n 1); pc=$(G show "$R:$i/report.txt" | sed -n 's/^product change: *//p' | head -n 1 | tr -d ' \r')
    case $o in
      passed) if ! G cat-file -e "$R:$i/staging.txt" 2>/dev/null; then printf 'd1\trefused\t%s\ta passed deploy has no staging.txt\n' "$k" > "$T/g"
        else G show "$R:$i/staging.txt" | awk -v k="$k" '/^staging: *[^ ]/ { a = $2 } /^signin: / { if (NF >= 3) S[++ns] = $2 "\t" $3; else bad = "a signin: line lacks its role or address" }
            /^differs: *none[ \t]*$/ { none = 1; next } /^differs: / { x = $0; sub(/^differs: */, "", x); n = split(x, p, / — /); if (n != 3) bad = "a differs: line is not <what> — <on staging> — <on production>: " x; else D[++nd] = p[1] "\t" p[2] "\t" p[3] }
            END { if (a == "") bad = "staging.txt has no staging: line"; else if (!none && !nd && bad == "") bad = "staging.txt has no differs: line, nor differs: none"
              if (bad != "") { printf "d1\trefused\t%s\t%s\n", k, bad; exit } printf "d1\tpassed\t%s\nstaging\t%s\n", k, a; for (i = 1; i <= ns; i++) print "signin\t" S[i]; for (i = 1; i <= nd; i++) print "differs\t" D[i] }' > "$T/g"
          if [ "$(head -n 1 "$T/g" | cut -f2)" = passed ]; then d1x "$i" "$CD/ask" > "$T/g2"
            case $(head -n 1 "$T/g2" | cut -f1) in refused) printf 'd1\trefused\t%s\t%s\n' "$k" "$(head -n 1 "$T/g2" | cut -f2-)" > "$T/g" ;;
              tooling) { printf 'd1\tfailed\t%s\tthe real check #%s-%s\ttooling\n' "$k" "$I" "$(head -n 1 "$T/g2" | cut -f2)"; printf 'quote\treal: #%s-%s not done — %s\n' "$I" "$(head -n 1 "$T/g2" | cut -f2)" "$(head -n 1 "$T/g2" | cut -f3-)"; } > "$T/g" ;; *) cat "$T/g2" >> "$T/g" ;; esac; fi; fi ;;
      failed\ ?*) case $pc in yes|no) printf 'd1\tfailed\t%s\t%s\t%s\n' "$k" "${o#failed }" "$pc" > "$T/g" ;; *) if toold "$i"; then { printf 'd1\tfailed\t%s\t%s\ttooling\n' "$k" "${o#failed }"; quotes "$i"; } > "$T/g"
          else printf 'd1\trefused\t%s\ta failed deploy has no product change: yes or no line, nor change: tooling\n' "$k" > "$T/g"; fi ;; esac ;;
      *) printf 'd1\trefused\t%s\treport.txt has no outcome: passed, nor outcome: failed <step>\n' "$k" > "$T/g" ;;
    esac; fi
  put "$CD/read" < "$T/g" || exit 1; cat "$T/g"; }
# 0.26.11.1.1 (R3): the duties an okay names, by target; duties <id> <list>: the report's duties.txt, `duty TAB <duty> TAB done|not
# needed|not done|missing TAB <words>` for each duty of the list, `bad TAB <line>` for a line of a listed duty in no form, `none` with
# no duties.txt. A line of another duty is not read
DUT1='log-in environments outside-services sending-domain deploy-notes captures'
DUT2='service-switch-on backups point-in-time-recovery storage-versioning dns https monitoring'
# GM-4 E9 (GM M14, D7): dutl <list> <the okay's ask>: in GitHub manual, with the okay listing later work (its `later-work` lines), the
# list and later-work-off, the duty that keeps that work off for the people using the product; else the list as it is
dutl() { if manual && grep -q "^later-work$TAB" "$2" 2>/dev/null; then echo "$1 later-work-off"; else echo "$1"; fi; }
duties() { G cat-file -e "$R:$1/duties.txt" 2>/dev/null || { echo none; return 0; }
  G show "$R:$1/duties.txt" | tr -d '\r' | awk -v L="$2" -v DA=' — ' 'BEGIN { n = split(L, d, " "); for (i = 1; i <= n; i++) W[d[i]] = 1 }
    /^[ \t]*$/ { next } { x = $0; p = index(x, ": "); if (!p) next; k = substr(x, 1, p - 1); if (!(k in W)) next; r = substr(x, p + 2); q = index(r, DA); s = q ? substr(r, 1, q - 1) : ""; w = q ? substr(r, q + length(DA)) : ""
      if ((s != "done" && s != "not needed" && s != "not done") || w ~ /^[ \t]*$/) { print "bad\t" x; next } if (!(k in S)) { S[k] = s; T[k] = w } }
    END { for (i = 1; i <= n; i++) print "duty\t" d[i] "\t" ((d[i] in S) ? S[d[i]] : "missing") "\t" T[d[i]] }'; }
# d1x <id> <the okay's ask> (0.26.11.1.1, R1, R3, R4, R6): a passed D1's further lines, or `refused TAB <why>`: staging.txt's `seed:`
# as the okay's (`seed` in its ask, synthetic when none), one `seam:` line for each row of the okay's `rows`, `stays: up` carried;
# 0.26.11.1.2 (R9): the first `mail: <address> — <how to read it>` and `clock: <address> — <how to move it>` carried, one with no ` — ` refused;
# duties.txt, every staging duty answered, none `not done` but one the owner ruled a known limit (.vid/decide/duties-known);
# 0.26.11.1.3 (R3): for each real check the okay lists (`real <n> <line>` in its ask), a `real: #<the okay's issue>-<n> done — <what was run,
# where>` or `… not done — <why>` line, none missing or `not done` but one the owner ruled (.vid/decide/real-known), each read as `real <n>
# <done|not done|missing> <words>`; one `not done — tooling: <why>`, not ruled, is the dev side's own tooling (the DevAgent communication design
# §5.3): `tooling TAB <n> TAB <its words>` alone, before any refusal; a line keyed to another okay is not read, and of one key the newest line stands
d1x() { sk=$(sed -n "s/^seed$TAB//p" "$2" | head -n 1); rw=$(sed -n "s/^rows$TAB//p" "$2" | head -n 1); ri=$(sed -n "s/^issue$TAB//p" "$2" | head -n 1); DL1=$(dutl "$DUT1" "$2")
  { G show "$R:$1/staging.txt" | tr -d '\r' | sed 's/^/S	/'; duties "$1" "$DL1" | sed 's/^/D	/'; } | awk -F'\t' -v seed="${sk:-synthetic}" -v rows="$rw" -v L="$DL1" -v KF=.vid/decide/duties-known -v DA=' — ' -v RA="$2" -v RI="$ri" -v RK=.vid/decide/real-known '
    BEGIN { while ((getline l < KF) > 0) { split(l, y, "\t"); K[y[1]] = 1 } n = split(L, d, " "); m = split(rows, rw, " ")
      while ((getline l < RA) > 0) if (l ~ /^real\t[0-9]+\t/) { split(l, y, "\t"); RN[++nr] = y[2]; RY[y[2]] = substr(l, length(y[1] y[2]) + 3) } while ((getline l < RK) > 0) { split(l, y, "\t"); RD[y[1]] = 1 } }
    function why(s) { if (bad == "") bad = s }
    $1 == "S" { x = substr($0, 3); if (x ~ /^seed:/) { v = x; sub(/^seed: */, "", v); sub(/[ \t]+$/, "", v); if (sd == "") sd = v }
        else if (x ~ /^stays: *up[ \t]*$/) st = 1
        else if (x ~ /^(mail|clock):/) { k = x; sub(/:.*/, "", k); v = x; sub(/^[a-z]+: */, "", v); q = index(v, DA)
          if (!q || q == 1 || substr(v, q + length(DA)) ~ /^[ \t]*$/) why("a " k ": line is not <address> — <how to " (k == "mail" ? "read" : "move") " it>: " x)
          else if (!(k in MC)) { MC[k] = 1; MA[k] = substr(v, 1, q - 1); MH[k] = substr(v, q + length(DA)) } }
        else if (x ~ /^real:/ && match(x, "^real: *#" RI "-[0-9]+ ")) { v = substr(x, RLENGTH + 1); k = substr(x, 1, RLENGTH - 1); sub(/^real: *#[0-9]+-/, "", k); q = index(v, DA)
          s0 = q ? substr(v, 1, q - 1) : ""; w = q ? substr(v, q + length(DA)) : ""
          if ((s0 != "done" && s0 != "not done") || w ~ /^[ \t]*$/) why("a real: line is not real: #<issue>-<n> done — <what was run, where>, nor not done — <why>: " x); else { RX[k] = s0; RW[k] = w } }
        else if (x ~ /^seam: /) { v = x; sub(/^seam: */, "", v); r = v; sub(/ .*/, "", r); t = substr(v, length(r) + 2)
          if (t ~ /^real[ \t]*$/) { SM[r] = "real"; SW[r] = "" } else if (index(t, "stand-in" DA) == 1 && t !~ ("^stand-in" DA "[ \t]*$")) { SM[r] = "stand-in"; SW[r] = substr(t, length("stand-in" DA) + 1) }
          else why("a seam: line is not <row> real, nor <row> stand-in — <why>: " x) } next }
    $1 == "D" && $2 == "none" { nod = 1; next } $1 == "D" && $2 == "bad" { why("a duties.txt line is not <duty>: done, not needed or not done — <words>: " $3); next }
    $1 == "D" && $2 == "duty" { DS[$3] = $4; DW[$3] = $5; next }
    END { if (sd == "") why("staging.txt has no seed: line"); else if (sd != seed) why("staging.txt says seed: " sd ", where the okay says seed: " seed)
      for (i = 1; i <= m; i++) if (!(rw[i] in SM)) why("staging.txt has no seam: line for the outside-service row " rw[i])
      if (nod) why("a passed deploy has no duties.txt")
      for (i = 1; i <= n; i++) { k = d[i]; if (DS[k] == "missing") why("duties.txt has no line for the duty " k); else if (DS[k] == "not done" && !(k in K)) why("the duty " k " is not done: " DW[k]) }
      for (i = 1; i <= nr; i++) { k = RN[i]; if (!(k in RX)) RX[k] = "missing"; if ((RI "-" k) in RD) continue; if (RX[k] == "missing") why("staging.txt has no real: line for #" RI "-" k ": " RY[k]); else if (RX[k] == "not done") why("the real check #" RI "-" k " is not done: " RW[k]) }
      for (i = 1; i <= nr; i++) { k = RN[i]; if (!((RI "-" k) in RD) && RX[k] == "not done" && RW[k] ~ /^tooling: *[^ ]/) { print "tooling\t" k "\t" RW[k]; exit } }
      if (bad != "") { print "refused\t" bad; exit }
      print "seed\t" sd; if (st) print "stays\tup"; if ("mail" in MC) print "mail\t" MA["mail"] "\t" MH["mail"]; if ("clock" in MC) print "clock\t" MA["clock"] "\t" MH["clock"]; for (r in SM) print "seam\t" r "\t" SM[r] "\t" SW[r]; for (i = 1; i <= n; i++) print "duty\t" d[i] "\t" DS[d[i]] "\t" DW[d[i]]; for (i = 1; i <= nr; i++) print "real\t" RN[i] "\t" RX[RN[i]] "\t" RW[RN[i]] }'; }
# 0.26.10.29.5 (DP-1 R2): every deploy report, D1, RH and D2, whatever its outcome, states its decisions: `decision: <what> | why: <why>`
# lines, or the one line `decisions: none`; with neither it is refused, as a rehearsal with no drops: line is, and so never read for them
# deploy2 <rh|d2> <id> <k>: the rehearsal's or production deploy's report, its form alone
deploy2() { i=$2; k=$3; G show "$R:$i/report.txt" > "$T/rp"; o=$(sed -n 's/^outcome: *//p' "$T/rp" | head -n 1 | sed 's/[[:space:]]*$//'); pc=$(sed -n 's/^product change: *//p' "$T/rp" | head -n 1 | tr -d ' \r'); case $pc in yes|no) ;; *) ! toold "$i" || pc=tooling ;; esac
  steps=$(G show "$R:$i/deploy.xml" 2>/dev/null | awk 'BEGIN { RS = "<" } /^testcase[ \t\n]/ { n = $0; sub(/.*[ \t\n]name="/, "", n); sub(/".*/, "", n); print n }')
  P=$(prodnow); bad=''
  if [ "$1" = rh ]; then
    G show "$R:$i/change.txt" > "$T/ch" 2>/dev/null || bad='no change.txt'
    [ -n "$bad" ] || bad=$(awk '/^migrates: *(yes|no)[ \t]*$/ { m = 1 } /^drops: *[^ ]/ { d = 1 } /^services: *[^ ]/ { s = 1 } END { if (!m) print "change.txt has no migrates: yes or no line"; else if (!d) print "change.txt has no drops: line, nor drops: none"; else if (!s) print "change.txt has no services: line, nor services: none" }' "$T/ch")
    case $o in
      passed) [ -n "$bad" ] || grep -qx 'sealed: *yes' "$T/rp" || bad='a passed rehearsal is not sealed: yes'; [ -n "$bad" ] || grep -q '^copy: *[^ ]' "$T/rp" || bad='a passed rehearsal has no copy: line'
        for x in restore migrate kept boot; do [ -n "$bad" ] || printf '%s\n' "$steps" | grep -qx "$x" || bad="deploy.xml has no $x step"; done   # 0.26.11.1.1 (R5): the kept step
        [ -n "$bad" ] || bad=$(awk -v DA=' — ' '/^kept:/ { n++; x = $0; sub(/^kept: */, "", x); sub(/[ \t]+$/, "", x); q = index(x, DA); l = q ? substr(x, 1, q - 1) : ""; r = q ? substr(x, q + length(DA)) : ""
            if (b == "" && (l == "" || r == "" || (l != "none" && r !~ /^[0-9]+ rows?$/))) b = "a kept: line is not <table> — <n> rows, nor none — <why>: " $0 }
          END { if (b == "" && !n) b = "a passed rehearsal has no kept: line"; print b }' "$T/rp") ;;
      'no backup yet') [ -z "$P" ] || [ "$P" = none ] || bad="no backup yet, though production runs $P" ;;
      failed\ ?*) case $pc in yes|no|tooling) ;; *) bad=${bad:-a failed rehearsal has no product change: yes or no line, nor change: tooling} ;; esac ;;
      *) bad=${bad:-report.txt has no outcome: passed, failed <step>, nor no backup yet} ;;
    esac
    [ -z "$bad" ] || { printf 'rh\trefused\t%s\t%s\n' "$k" "$bad"; return 0; }
    case $o in passed) printf 'rh\tpassed\t%s\n' "$k"; sed -n 's/^copy: *\([^ ]*\).*/copy\t\1/p' "$T/rp"; awk '/^signin: / && NF >= 3 { print "signin\t" $2 "\t" $3 }' "$T/rp"; sed -n 's/^kept: *\(.*[^[:space:]]\)[[:space:]]*$/kept\t\1/p' "$T/rp" ;;
      'no backup yet') printf 'rh\tno-backup\t%s\n' "$k" ;; *) printf 'rh\tfailed\t%s\t%s\t%s\n' "$k" "${o#failed }" "$pc"; [ "$pc" != tooling ] || quotes "$i" ;; esac
    awk '/^migrates: / { print "migrates\t" $2 } /^(drops|rewrites|services): / { w = $1; sub(/:$/, "", w); x = $0; sub(/^[a-z]+: */, "", x); if (x != "none") print w "\t" x }' "$T/ch"; return 0; fi
  # d2: backup the first step; production: on a passed one; logs: on the first D2 ever
  [ "$(printf '%s\n' "$steps" | head -n 1)" = backup ] || bad="deploy.xml's first step is not backup"
  case $o in
    passed) [ -n "$bad" ] || grep -q '^production: *[^ ]' "$T/rp" || bad='a passed production deploy has no production: line'
      if [ -z "$bad" ] && { [ -z "$P" ] || [ "$P" = none ]; }; then grep -q '^logs: *[^ ]' "$T/rp" || bad='the first production deploy has no logs: line'; fi ;;
    failed\ ?*) ;;
    *) bad=${bad:-report.txt has no outcome: passed, nor failed <step>} ;;
  esac
  [ -z "$bad" ] || { printf 'd2\trefused\t%s\t%s\n' "$k" "$bad"; return 0; }
  case $o in passed) printf 'd2\tpassed\t%s\n' "$k"; sed -n 's/^production: *\([^ ]*\).*/production\t\1/p' "$T/rp"; sed -n 's/^logs: *\(.*\)/logs\t\1/p' "$T/rp"
      DL2=$(dutl "$DUT2" "$CD/ask"); dd=$(duties "$i" "$DL2"); if [ "$dd" = none ]; then for x in $DL2; do printf 'duty\t%s\tmissing\t\n' "$x"; done; else printf '%s\n' "$dd" | grep '^duty' || true; fi ;;   # 0.26.11.1.1 (R3): never refused for its duties; a line in no form, or no duties.txt, reads as none
    *) printf 'd2\tfailed\t%s\t%s\t%s\n' "$k" "${o#failed }" "${pc:--}"; [ "$pc" != tooling ] || quotes "$i"; sed -n 's/^production: *\([^ ]*\).*/production\t\1/p' "$T/rp" ;; esac; }
CMD=${1:-}; [ $# -gt 0 ] && shift
case $CMD in
  cases) cases "${1:?}" ;;   # FB-3 A1.4: one results file's cases, for checks/review.sh's brief
  grade) cmd_grade "$@" ;; deploy) cmd_deploy "$@" ;;
  check) cmd_check "$@" ;; read) cmd_read "$@" ;; page) cmd_page "$@" ;; declare) cmd_declare "$@" ;; close) cmd_close "$@" ;; in) cmd_in "$@" ;; slow) cmd_slow "$@" ;; over) cmd_over ;; skipped) cmd_skipped "$@" ;; missing) cmd_missing "$@" ;; lacks) cmd_lacks "$@" ;; at) cmd_at "$@" ;; team) cmd_team "$@" ;;
  *) die 'usage — sh checks/results.sh check|read|page|declare|close|slow|over|skipped|at|team …' ;;
esac
exit
