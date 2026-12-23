#!/bin/sh
# Purpose: the life of a question on the architecture that a merge or a deploy brought (ADR-1b), in both GitHub modes. A team decision (a line
# of DECISIONS.md marked `origin: dev-side`) is read once, by ViD's session, against ARCHITECTURE.md (and BASELINE.md's stack). If the document
# is still true the reading is recorded and nobody is asked. If not, the correction is one question on the owner's list that stops no work:
# a yes lands the words the owner saw, a no keeps the document and has the team put the product back. This script writes no spec itself: it
# calls land.sh, decisions.sh, incorporate.sh and github.sh as the door does. Run at the top of ViD's repository.
#
# The records it reads, and nothing else says where a decision stands:
#   architecture-due ids=<D-a>,<D-b>            the event decisions.sh record writes with the lines it commits; one with none is never raised
#   architecture-read ids=<…> why="<…>"         the event of a reading; it withdraws a question when all its ids are read
#   .vid/decide/queue/own                       the question's one line, its fifth field `decision:<form>:<ids>` (queue.sh ask decision, its writer)
#   .vid/decide/queue/answers                   the owner's answer, its seventh column `form <n>`; one to an older form is none
#   .vid/decide/queue/own-<id>/<form>/          the words asked: diff (the document's), plan (the plan block's, GitHub auto) and plan.at (the
#                                               block's hash then), review, tests (those it resets or adds), ends (the decisions it
#                                               ends), why; unfit, why these words could not land; applying, what an asking or a landing under way changed
#   .vid/decide/queue/own-<id>/undo/, task      a no's words for the team, kept first, and the key of the task made of them
#   .vid/decide/drafts/<n>/for                  `own:<id>.<form>`, the draft a yes made: its landed mark says the words are in
# An id is always owed a reading, in a question, or read. A question is open, yes, no or leave by the answer to its newest form, in (landed),
# or withdrawn (its ids read).
#
#   owed [--answered|--end]    what is left, a line each, naming the one step left; decisions.sh record ends with it:
#        decisions architecture read <ids>[ · open own:<id> (<ids>), …]   ids due, not read, in no question; the questions not settled beside
#        decisions architecture yes own:<id>: land it                      not while another draft or a fresh re-plan proposal waits
#        decisions architecture yes own:<id>: draft it again, <why>        the words no longer fit
#        decisions architecture no own:<id>: the decision that replaces <ids>
#        decisions architecture no own:<id>: the task that puts it back
#        --answered leaves the read line out (GitHub manual with ViD's own work off); --end, the project's end, shows a yes that waits too
#        (`own:<id>: it waits for …`) and a task not sent (`own:<id>: the task <key> is not sent`)
#   read <ids> "<why>"         the document stays true: the event. Refused for an id not due, and for one id of a question alone; a question
#        all of whose ids are given is withdrawn, its draft not landed set aside
#   ask "<question>" --for <ids> --review <file> [--plan <block>] [--ends <ids>] [--at own:<id>]
#        queue.sh ask decision's work: the tree's difference, the tests it resets or adds and the rest kept; prints
#        `<id> TAB <form> TAB <ids> TAB <the question, its tests named>`, which queue.sh writes as the question's
#        line; then `owed` puts the tree back and sets an older form's draft aside, so a call stopped before the line changed nothing
#   land own:<id>              the owner's yes, landed; run again, it goes on from what is there. Exit 3, nothing made: another draft or a fresh
#        proposal waits, or the run is paused or complete; the yes keeps. Exit 1, the words no longer fit: the reason kept with the form
#   keep own:<id> "<what the document says>"      a no's first step: decisions.sh add own:<id>, one line that replaces every decision of it
#   undo own:<id> "<task>" "<why>" "<done when>"  its second: the task that has the team put the product back (github.sh tw-task)
#   stands                     `<D-id> TAB <how it stands, in words>` for each decision raised or read (close-end.sh summary)
#   kept own:<id> <ids>        the line that replaces all of them at HEAD, exit 1 with none (decisions.sh add)
# Exit 0; 1 refused; 2 a usage error, or the script itself is broken; 3 it waits.
# serves: tickets
set -eu
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/lib.sh"
usage() { echo 'ViD architecture: usage — sh checks/architecture.sh owed [--answered|--end] | read <ids> "<why>" | ask "<question>" --for <ids> --review <file> [--plan <block>] [--ends <ids>] [--at own:<id>] | land own:<id> | keep own:<id> "<what the document says>" | undo own:<id> "<task>" "<why>" "<done when>" | stands | kept own:<id> <ids>' >&2; exit 2; }
ref() { echo "ViD architecture: refused — $*" >&2; exit 1; }
[ $# -ge 1 ] || usage
CMD=$1; shift
T=$(mktemp -d)
trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "architecture: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
[ -f .vid/RUN-STATE.md ] && [ -f .vid/tw/settings ] || ref "it runs at the top of ViD's repository, in ticket mode"
TAB=$(printf '\t'); D=.vid/decide; QD=$D/queue; DR=$D/drafts; EV=.vid/metrics-events; LOG=.vid/tw/log
SPEC='PRD.md GRADING-CHECKLIST.md NOTES.md INVENTORY.md STAGES.md ARCHITECTURE.md BASELINE.md DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md'   # land.sh's, less DECISIONS.md and PLAN.md

one() { printf '%s' "$1" | tr '\t\n\r' '   ' | sed 's/^ *//; s/ *$//'; }
# idl <list>: the decision ids of a comma or space list, one a line, each once; a word that is none, refused
idl() { printf '%s' "$1" | tr ', ' '\n\n' | awk 'NF && !s[$0]++' > "$T/idl"; [ -s "$T/idl" ] || ref 'no decision id given'
  _b=$(grep -vxE 'D-[0-9]+' "$T/idl" | head -n 1) || :; [ -z "$_b" ] || ref "$_b is no decision id (D-<n>)"; cat "$T/idl"; }
# oid <own:id|Q number|id>: the question's number
oid() { _o=$1; case $_o in Q[0-9]*) _o=$(awk -F'\t' -v q="$_o" '$2 == q { print $1; exit }' "$QD/ids" 2>/dev/null) ;; esac
  _o=${_o#own:}; case $_o in ''|*[!0-9]*) ref "$1 is no question of ViD's (own:<id>)" ;; esac; echo "$_o"; }

# st: every question on the architecture, $T/q: `<id> TAB <form> TAB <ids> TAB <state> TAB <when, or the landed commit> TAB <the owner's words>`,
# and $T/ev, `due TAB <id>` and `read TAB <id> TAB <why>`
st() { : > "$T/ld"; : > "$T/ev"; : > "$T/q"
  git show HEAD:DECISIONS.md 2>/dev/null | awk 'match($0, /^- \*\*D-[0-9]+\*\*/) && /\| origin: dev-side/ { print substr($0, 5, RLENGTH - 6) }' > "$T/ds"   # the event comes before the commit: one whose commit was refused is owed none
  [ ! -f "$EV" ] || awk -v S="$T/ds" 'BEGIN { while ((getline l < S) > 0) H[l] = 1 } $1 == "architecture-due" { n = split(substr($2, 5), a, ","); for (i = 1; i <= n; i++) if (a[i] in H) print "due\t" a[i] }
    $1 == "architecture-read" { w = $0; sub(/^[^"]*"/, "", w); sub(/"[^"]*$/, "", w); n = split(substr($2, 5), a, ","); for (i = 1; i <= n; i++) print "read\t" a[i] "\t" w }' "$EV" > "$T/ev"
  [ -f "$QD/own" ] || return 0
  for _f in $(grep -lE '^own:[0-9]+\.[0-9]+$' "$DR"/*/for 2>/dev/null); do _x=${_f%/for}; [ -f "$_x/landed" ] || continue
    printf '%s\t%s\n' "$(grep -E '^own:[0-9]+\.[0-9]+$' "$_f" | head -n 1)" "$(head -n 1 "$_x/landed")" >> "$T/ld"; done
  [ -f "$QD/answers" ] || : > "$T/an"; [ ! -f "$QD/answers" ] || cat "$QD/answers" > "$T/an"
  awk -F'\t' -v OFS='\t' -v E="$T/ev" -v L="$T/ld" -v A="$T/an" 'BEGIN { while ((getline l < E) > 0) { split(l, x, "\t"); if (x[1] == "read") R[x[2]] = 1 }
      while ((getline l < L) > 0) { split(l, x, "\t"); sub(/\.[0-9]+$/, "", x[1]); IN[x[1]] = x[2] }
      while ((getline l < A) > 0) { n = split(l, x, "\t"); if (x[2] !~ /^own:/) continue; f = (n >= 7) ? x[7] : ""; sub(/^form /, "", f); k = x[2] "." (f == "" ? 1 : f); V[k] = x[3]; W[k] = x[4]; AT[k] = x[1] } }
    $5 ~ /^decision:[0-9]+:/ { split($5, d, ":"); o = "own:" $1; k = o "." d[2]; n = split(d[3], a, ","); r = 0; for (i = 1; i <= n; i++) if (a[i] in R) r++
      s = (o in IN) ? "in" : (r == n) ? "withdrawn" : (k in V) ? V[k] : "open"; print $1, d[2], d[3], s, (s == "in") ? IN[o] : (k in AT) ? AT[k] : "-", (k in W) ? W[k] : "-" }' "$QD/own" > "$T/q"; }
# get <id>: QF, QI, QS, QT and QW, the question's form, ids, state, time and words; refused when it is none
get() { QF=$(awk -F'\t' -v i="$1" '$1 == i { print $2 }' "$T/q"); [ -n "$QF" ] || ref "own:$1 is no question on the architecture"
  QI=$(awk -F'\t' -v i="$1" '$1 == i { print $3 }' "$T/q"); QS=$(awk -F'\t' -v i="$1" '$1 == i { print $4 }' "$T/q"); QT=$(awk -F'\t' -v i="$1" '$1 == i { print $5 }' "$T/q"); QW=$(awk -F'\t' -v i="$1" '$1 == i { print $6 }' "$T/q"); K=$QD/own-$1/$QF; }

# waitd: each draft of land.sh that waits, `<n> <what it is for>`, the test decisions.sh record waits by
waitd() { for _d in $(ls "$DR" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do _x=$DR/$_d
    if [ -f "$_x/base" ] && [ ! -f "$_x/landed" ] && [ ! -f "$_x/declined" ] && [ ! -f "$_x/replaced" ]; then echo "$_d $(head -n 1 "$_x/for" 2>/dev/null || :)"; fi; done; }
# held <id>: what else a landing of this question waits for: another draft, or a fresh re-plan proposal ($PW, asked once by prop); nothing when nothing
prop() { PW=''; ! pwait || PW='the re-plan proposal'; }
held() { _w=$(waitd | awk -v k="own:$1." 'index($2, k) != 1 { print $1; exit }'); if [ -n "$_w" ]; then echo "draft $_w"
  elif [ -n "$PW" ]; then echo "$PW"; fi; }
# aside <id> [<form>]: the question's drafts not landed set aside, all but the form's
aside() { waitd | awk -v k="own:$1." -v f="own:$1.${2:-}" 'index($2, k) == 1 && $2 != f { print $1 }' | while read -r _d; do echo "own:$1's words changed, or it was withdrawn" > "$DR/$_d/declined"; done; }
# back <files>: each put back as HEAD holds it, a new one removed
back() { for _f in "$@"; do git reset -q HEAD -- "$_f" > /dev/null 2>&1 || :; if git cat-file -e "HEAD:$_f" 2>/dev/null; then git checkout -q HEAD -- "$_f"; else rm -f -- "$_f"; fi; done; }
# formof <id>: the form the question's line stands at
formof() { awk -F'\t' -v i="$1" '$1 == i && $5 ~ /^decision:[0-9]+:/ { split($5, d, ":"); print d[2]; exit }' "$QD/own" 2>/dev/null || :; }
# marked <form's folder>: DECISIONS.md differs from HEAD by nothing but the marks, and the labels they need, on the decisions that form ends
marked() { git show HEAD:DECISIONS.md > "$T/dh" 2>/dev/null || return 1; [ -f DECISIONS.md ] || return 1
  for _y in "$T/dh" DECISIONS.md; do awk -v E="$(paste -sd ' ' "$1/ends")" 'match($0, /^- \*\*D-[0-9]+\*\*/) && index(" " E " ", " " substr($0, 5, RLENGTH - 6) " ") {
      n = split($0, a, "|"); $0 = a[1]; for (i = 2; i <= n; i++) if (a[i] !~ /^ *(replaced-by|applies-to|scope):/) $0 = $0 "|" a[i] } { gsub(/ +/, " "); sub(/ $/, ""); print }' "$_y" > "$T/$(basename "$_y").m"; done; cmp -s "$T/dh.m" "$T/DECISIONS.md.m"; }
# clean: what a call that was stopped left, put right: each file that still holds what it held put back (applying: `<blob> <file>`, `- <file>` one
# removed, `* DECISIONS.md` ViD's marks alone), one changed since is the session's and kept; `draft <n>`, a draft whose making was never finished
# (land.sh writes no event of it), removed; then a draft of words asked anew since, set aside. A form whose line was never written is none yet
clean() { for _m in "$QD"/own-*/*/applying; do [ -f "$_m" ] || continue; _k=${_m%/applying}; _i=${_k%/*}; [ "${_k##*/}" = "$(formof "${_i##*/own-}")" ] || continue
    while read -r _b _f; do case $_b in draft) grep -q "^draft n=$_f " "$EV" 2>/dev/null || rm -rf "${DR:?}/${_f:?}" ;; '*') ! marked "$_k" || back "$_f" ;; -) [ -e "$_f" ] || back "$_f" ;;
      *) [ ! -f "$_f" ] || [ "$(git hash-object -- "$_f")" != "$_b" ] || back "$_f" ;; esac; done < "$_m"; rm -f "$_m"; done
  waitd > "$T/wd"; while read -r _d _f; do case $_f in own:*.*) _i=${_f#own:}; _b=$(formof "${_i%.*}"); [ -z "$_b" ] || [ "${_f##*.}" = "$_b" ] || aside "${_i%.*}" "$_b" ;; esac; done < "$T/wd"; }
# blobs <index> <files>: `<blob> <file>` as that index holds each, `-` for one it does not
blobs() { _x=$1; shift; for _f in "$@"; do _b=$(GIT_INDEX_FILE=$_x git ls-files -s -- "$_f" | awk '{ print $2 }'); echo "${_b:--} $_f"; done; }
recover() { [ ! -d .vid/landing ] || sh "$HERE/land.sh" recover || exit 1; clean; }
tests_() { sh "$HERE/inventory.sh" impact --tickets --detail > "$T/ti" 2> "$T/te" || ref "the tests it changes could not be counted: $(tail -n 1 "$T/te")"; grep -E "^(reset|added)$TAB" "$T/ti" | sort || :; }   # what is reset or added: the rows a ticket reaches are no test of the question's
tknum() { awk -v k="key=$1" '$1 == "published" && $3 == "kind=task" && $4 == k { n = $2 } END { print n }' "$LOG" 2>/dev/null || :; }
merged() { { awk -F'\t' '{ print $2 }' "$D/merges" 2>/dev/null; cut -f1 "$D/merged-tickets" 2>/dev/null; } | grep -qxF "$1"; }
# kept <id> <ids>: the one line marked `enforced: own:<id>` that HEAD's DECISIONS.md says replaces every one of them
kept() { git show HEAD:DECISIONS.md 2>/dev/null | awk -v k=" | enforced: own:$1 |" -v I="$2" '
    match($0, /^- \*\*D-[0-9]+\*\*/) { d = substr($0, 5, RLENGTH - 6); if (index($0, k)) N[d] = 1; if (match($0, / \| replaced-by: [^|]*/)) R[d] = substr($0, RSTART + 16, RLENGTH - 16) }
    END { n = split(I, a, ","); for (i = 1; i <= n; i++) { m = split(R[a[i]], b, /[ ,]+/); h = ""; for (j = 1; j <= m; j++) if (b[j] in N) h = b[j]; if (h == "") exit 1 } print h }'; }

cmd_owed() { MD=${1:-}; case $MD in ''|--answered) clean ;; --end) ;; *) usage ;; esac; st
  if [ "$MD" != --answered ]; then
    awk -F'\t' -v Q="$T/q" 'BEGIN { while ((getline l < Q) > 0) { split(l, x, "\t"); n = split(x[3], a, ","); for (i = 1; i <= n; i++) I[a[i]] = 1 } }
      $1 == "due" { if (!($2 in U)) { U[$2] = 1; O[++m] = $2 } } $1 == "read" { R[$2] = 1 } END { for (i = 1; i <= m; i++) if (!(O[i] in R) && !(O[i] in I)) print O[i] }' "$T/ev" > "$T/due"
    if [ -s "$T/due" ]; then echo "decisions architecture read $(paste -sd , "$T/due")$(awk -F'\t' '$4 == "open" || $4 == "yes" { o = o (o == "" ? " · open " : ", ") "own:" $1 " (" $3 ")" } END { printf "%s", o }' "$T/q")"; fi; fi
  PW=''; ! awk -F'\t' '$4 == "yes" { y = 1 } END { exit !y }' "$T/q" || prop
  for _i in $(awk -F'\t' '$4 == "yes" || $4 == "no" { print $1 }' "$T/q"); do get "$_i"
    if [ "$QS" = yes ]; then _h=$(held "$_i")
      if [ -f "$K/unfit" ]; then echo "decisions architecture yes own:$_i: draft it again, $(head -n 1 "$K/unfit")"; elif [ -z "$_h" ]; then echo "decisions architecture yes own:$_i: land it"
      elif [ "$MD" = --end ]; then echo "decisions architecture yes own:$_i: it waits for $_h"; fi
    elif ! kept "$_i" "$QI" > /dev/null; then echo "decisions architecture no own:$_i: the decision that replaces $QI"
    elif [ ! -s "$QD/own-$_i/task" ]; then echo "decisions architecture no own:$_i: the task that puts it back"
    elif [ "$MD" = --end ]; then _k=$(cat "$QD/own-$_i/task"); [ -n "$(tknum "$_k")" ] || echo "decisions architecture no own:$_i: the task $_k is not sent"; fi; done; }

cmd_read() { [ $# -eq 2 ] || usage; idl "$1" > "$T/ids"; _y=$(one "$2" | tr '"' "'"); [ -n "$_y" ] || ref 'a reading says why the document stays true'; recover; st
  for _d in $(cat "$T/ids"); do grep -qxF "due$TAB$_d" "$T/ev" || ref "$_d is not due a reading: no merge or deploy since brought it"
    ! awk -F'\t' -v d="$_d" '$1 == "read" && $2 == d { f = 1 } END { exit !f }' "$T/ev" || ref "$_d is read already"; done
  awk -F'\t' -v I="$T/ids" 'BEGIN { while ((getline l < I) > 0) G[l] = 1 } { n = split($3, a, ","); g = 0; for (i = 1; i <= n; i++) if (a[i] in G) g++; if (g) print $1 "\t" $4 "\t" (g == n) "\t" $3 }' "$T/q" > "$T/tq"
  while IFS="$TAB" read -r _i _s _a _l; do case $_s in open|yes) ;; *) ref "own:$_i is answered ($_s): its decisions are not read again" ;; esac
    [ "$_a" = 1 ] || ref "own:$_i asks about $_l: they are read together, or not at all"; done < "$T/tq"
  for _i in $(cut -f1 "$T/tq"); do aside "$_i"; done
  ev "architecture-read ids=$(paste -sd , "$T/ids") why=\"$_y\""; echo "read $(paste -sd , "$T/ids")"; for _i in $(cut -f1 "$T/tq"); do echo "withdrawn own:$_i"; done; }

cmd_ask() { [ $# -ge 1 ] || usage; _q=$(one "$1"); shift; FR=''; RV=''; PL=''; EN=''; AT=''
  while [ $# -gt 0 ]; do [ $# -ge 2 ] || usage; case $1 in --for) FR=$2 ;; --review) RV=$2 ;; --plan) PL=$2 ;; --ends) EN=$2 ;; --at) AT=$2 ;; *) usage ;; esac; shift 2; done
  [ -n "$_q" ] || ref 'the question has no words'; [ -n "$FR" ] || ref 'no --for: the decisions it asks about'; idl "$FR" > "$T/ids"; : > "$T/ends"; [ -z "$EN" ] || idl "$EN" > "$T/ends"
  recover; st; IDN=''; F=1; : > "$T/own"
  if [ -n "$AT" ]; then IDN=$(oid "$AT"); get "$IDN"; case $QS in open|yes) ;; *) ref "own:$IDN is settled ($QS): a later decision is a question of its own" ;; esac
    F=$((QF + 1)); printf '%s\n' "$QI" | tr ',' '\n' > "$T/own"; _b=$(grep -vxF -f "$T/ids" "$T/own" | head -n 1) || :; [ -z "$_b" ] || ref "own:$IDN asks about $_b: it cannot be dropped from its question"; fi
  for _d in $(grep -vxF -f "$T/own" "$T/ids" || :); do grep -qxF "due$TAB$_d" "$T/ev" && ! awk -F'\t' -v d="$_d" '$1 == "read" && $2 == d { f = 1 } END { exit !f }' "$T/ev" || ref "$_d is not due a reading"
    _o=$(awk -F'\t' -v d="$_d" '{ n = split($3, a, ","); for (i = 1; i <= n; i++) if (a[i] == d) { print $1; exit } }' "$T/q"); [ -z "$_o" ] || ref "$_d is in the question own:$_o already"; done
  for _d in $(cat "$T/ends"); do ! grep -qxF "$_d" "$T/ids" || ref "$_d is one the question asks about: it does not end itself"; git show HEAD:DECISIONS.md 2>/dev/null | grep -qE "^- \*\*$_d\*\*( |\$)" || ref "DECISIONS.md holds no line $_d to end"; done
  # the review in land.sh's form, each id one it would know, so a yes never meets a refusal of the review's
  [ -n "$RV" ] && [ -s "$RV" ] || ref 'no --review: a fresh agent reviews the change first, its output none, or finding <id>[, <id>…] | <why> a line'
  _b=$(awk '!NF { next } { n++ } /^none[ \t]*$/ { z++; next } /^finding [A-Z][A-Za-z0-9]*-[A-Za-z0-9_-]+([ \t]*,[ \t]*[A-Z][A-Za-z0-9]*-[A-Za-z0-9_-]+)* \| ./ { next } { print "line " NR " is out of form"; exit } END { if (!n) print "it is empty"; else if (z && n > 1) print "none with findings" }' "$RV" | head -n 1); [ -z "$_b" ] || ref "--review $RV: $_b"
  # what changed: the spec's files but the two no correction changes
  for _f in DECISIONS.md PLAN.md; do [ -z "$(git status --porcelain -- "$_f" 2>/dev/null)" ] || ref "$_f is changed in the tree: a correction of the architecture leaves it, $( [ "$_f" = PLAN.md ] && echo 'and a step whose module changes its name is --plan' || echo 'and a decision it ends is --ends'); put it back (git checkout HEAD -- $_f)"; done
  [ -z "$(git status --porcelain -- design/ 2>/dev/null)" ] || ref 'design/ is changed in the tree: a correction of the architecture changes no drawing; put it back'
  CH=''; for _f in $SPEC; do [ -z "$(git status --porcelain -- "$_f" 2>/dev/null)" ] || CH="$CH $_f"; done; [ -n "$CH" ] || ref 'nothing changed: correct ARCHITECTURE.md in the working tree first'
  GIT_INDEX_FILE=$T/ix git read-tree HEAD && GIT_INDEX_FILE=$T/ix git add -A -- $CH 2> "$T/e" && GIT_INDEX_FILE=$T/ix git diff --cached --binary --no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/ HEAD -- $CH > "$T/diff" || ref "the change could not be read: $(tail -n 1 "$T/e")"
  [ -s "$T/diff" ] || ref 'nothing changed: correct ARCHITECTURE.md in the working tree first'
  tests_ > "$T/tests"
  { awk -F'\t' '{ print $2 }' "$T/tests"; grep -ohE '[A-Z][A-Za-z0-9]*-[A-Za-z0-9_-]+' PRD.md DECISIONS.md INVENTORY.md 2>/dev/null; } | sort -u > "$T/known"
  _b=$(sed -n 's/^finding \(.*\) | .*/\1/p' "$RV" | sed 's/ | .*//' | tr ', ' '\n\n' | grep . | grep -vxF -f "$T/known" | head -n 1) || :; [ -z "$_b" ] || ref "--review $RV names $_b, which no spec file holds"
  if [ -n "$PL" ]; then ! manual || ref "GitHub manual: a question changes no plan: placing rows is the analysis's (/vid next planning-analysis)"; [ -f "$PL" ] || ref "no plan block file at $PL"
    mkdir -p "$T/p/a" "$T/p/b"; plan_block > "$T/p/a/plan"; sed -n '/^```vid-plan[[:space:]]*$/,/^```[[:space:]]*$/p' "$PL" | sed '1d;$d; s/[[:space:]]*$//' > "$T/p/b/plan"; [ -s "$T/p/b/plan" ] || sed 's/[[:space:]]*$//' "$PL" > "$T/p/b/plan"
    ( cd "$T/p" && git diff --no-index --no-color --no-ext-diff -U0 a/plan b/plan ) > "$T/pd0" || :
    awk '/^@@ / { h = 1 } h' "$T/pd0" > "$T/pd1"; if [ -s "$T/pd1" ]; then { printf -- '--- a/plan\n+++ b/plan\n'; cat "$T/pd1"; } > "$T/pd"; fi; fi
  [ -n "$IDN" ] || IDN=$(cat "$QD/own" 2>/dev/null | awk -F'\t' '$1 + 0 > m { m = $1 + 0 } END { print m + 1 }')
  K=$QD/own-$IDN/$F; rm -rf "$K"; mkdir -p "$K"; cp "$T/diff" "$K/diff"; cp "$RV" "$K/review"; cp "$T/tests" "$K/tests"; cp "$T/ends" "$K/ends"; printf '%s\n' "$_q" > "$K/why"
  [ ! -s "$T/pd" ] || { cp "$T/pd" "$K/plan"; git hash-object --stdin < "$T/p/a/plan" > "$K/plan.at"; }
  blobs "$T/ix" $CH > "$T/ap"; put "$K/applying" < "$T/ap"   # put back, and an older form's draft set aside, once the line is written: stopped before, nothing is lost
  # the tests it resets or adds, in the question itself
  _t=$(awk -F'\t' '$3 == "transition" { next } $1 == "reset" { r = r (r == "" ? "" : ", ") $2; nr++ } $1 == "added" { a = a (a == "" ? "" : ", ") $2; na++ }
    END { o = nr ? nr (nr == 1 ? " test runs again: " : " tests run again: ") r : "no test runs again"; if (na) o = o "; " na (na == 1 ? " new test: " : " new tests: ") a; print o }' "$T/tests")
  printf '%s\t%s\t%s\t%s\n' "$IDN" "$F" "$(paste -sd , "$T/ids")" "$_q · $_t"; }

# unfit <id> <why>: the words asked no longer fit: the tree put back, its draft set aside, the reason kept with the form
unfit() { clean; aside "$1"; one "$2" | put "$K/unfit"; echo "decisions architecture yes own:$1: draft it again, $(cat "$K/unfit")"; exit 1; }
waits() { echo "decisions architecture yes own:$1: it waits for $2; the yes keeps, and nothing is drafted"; exit 3; }
cmd_land() { [ $# -eq 1 ] || usage; I=$(oid "$1"); recover; st; get "$I"
  case $QS in in) echo "own:$I is in the architecture already ($(printf %.12s "$QT"))"; return 0 ;; yes) ;; *) ref "own:$I holds no yes to its words as they stand ($QS)" ;; esac
  [ ! -f "$K/unfit" ] || { echo "decisions architecture yes own:$I: draft it again, $(head -n 1 "$K/unfit")"; exit 1; }
  prop; _h=$(held "$I"); [ -z "$_h" ] || waits "$I" "$_h"
  _g=$(sh "$HERE/plan.sh" gate 2>/dev/null) || :; _r=$(sed -n 's/^run:[[:space:]]*//p' .vid/RUN-STATE.md | head -n 1)   # land.sh's own two tests, before a draft is made
  case $_r in active*|waiting*|'stopped owner asked to hold after stage '*) ;; *) waits "$I" "the run, which is $_r" ;; esac
  case $_g in on*) ;; *) waits "$I" "the run's gate (${_g#off })" ;; esac
  N=$(waitd | awk -v k="own:$I.$QF" '$2 == k { n = $1 } END { print n }'); TR=0
  while :; do TR=$((TR + 1)); [ -n "$N" ] || draft_ "$I"
    _c=0; sh "$HERE/land.sh" "$N" --words "$QW" > "$T/lo" 2> "$T/le" || _c=$?
    case $_c in 0) cat "$T/lo"; return 0 ;;
      3) aside "$I"; waits "$I" "$(sed -n 's/^ViD land: refused — //p' "$T/le" | tail -n 1)" ;;
      4) if [ "$TR" = 1 ]; then aside "$I"; N=''; continue; fi ;; esac   # its base moved since a landing that was stopped: drafted once more, on this HEAD
    [ ! -d .vid/landing ] || { cat "$T/le" >&2; exit 1; }   # its roll-back is kept: the next call recovers it
    unfit "$I" "$(sed -n 's/^ViD land: //p' "$T/le" | tail -n 1 | grep . || tail -n 1 "$T/le")"; done; }
# draft_ <id>: the kept words in the tree, the ended decisions marked, the tests counted again, the plan's change on the plan as it stands; N the draft
draft_() { _f=$(for _f in $SPEC DECISIONS.md PLAN.md design/; do [ -z "$(git status --porcelain -- "$_f" 2>/dev/null)" ] || { echo "$_f"; break; }; done); [ -z "$_f" ] || ref "$_f holds changes HEAD does not: draft them, or put them back; the yes keeps"
  rm -f "$T/ia"; GIT_INDEX_FILE=$T/ia git read-tree HEAD; _c=0; GIT_INDEX_FILE=$T/ia git apply --cached --whitespace=nowarn "$K/diff" 2> "$T/e" || _c=1
  [ "$_c" = 0 ] || unfit "$1" "the lines it changes are no longer as they were ($(grep -m 1 'patch failed\|does not' "$T/e" | sed 's/^error: //'))"
  { blobs "$T/ia" $(git apply --numstat "$K/diff" | cut -f3); echo '* DECISIONS.md'; } > "$T/ap"; put "$K/applying" < "$T/ap"
  git apply --whitespace=nowarn "$K/diff" || exit 1
  _n=$(printf '%s\n' "$QI" | tr ',' '\n' | sort -t- -k2,2n | tail -n 1)
  for _e in $(cat "$K/ends"); do sh "$HERE/incorporate.sh" mark "$_e" "$_n" > "$T/mk" 2>&1 || unfit "$1" "$_e could not be marked replaced by $_n: $(tail -n 1 "$T/mk")"; done
  tests_ > "$T/tn"; cmp -s "$T/tn" "$K/tests" || unfit "$1" "it would run other tests than the ones shown: $(awk -F'\t' '$3 != "transition" && ($1 == "reset" || $1 == "added") { o = o (o == "" ? "" : ", ") $2 } END { print (o == "" ? "none now" : o) }' "$T/tn")"
  set -- "$1"; _p=''
  if [ -s "$K/plan" ] && ! manual; then mkdir -p "$T/w"; plan_block > "$T/w/plan"
    if [ "$(git hash-object --stdin < "$T/w/plan")" != "$(cat "$K/plan.at")" ] && awk '/^@@ / { if (h && !m) b = 1; h = 1; m = 0; next } h && /^-/ { m = 1 } END { exit !(b || (h && !m)) }' "$K/plan"; then unfit "$1" 'the plan moved since it was asked, and its change only adds to it'; fi
    cp "$K/plan" "$T/w/p.diff"; ( cd "$T/w" && GIT_CEILING_DIRECTORIES=$T git apply --unidiff-zero --whitespace=nowarn p.diff ) 2> "$T/e" || unfit "$1" 'the step of the plan it changes is no longer as it was'; _p=$T/w/plan; fi
  _w="the team's decision $(printf '%s' "$QI" | sed 's/,/, /g'), taken into the architecture"
  if [ -n "$_p" ]; then set -- "$1" --plan "$_p"; fi; _i=$1; shift
  _n=$(ls "$DR" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -n 1); { cat "$T/ap"; echo "draft $((${_n:-0} + 1))"; } | put "$K/applying"
  sh "$HERE/land.sh" draft --for "own:$_i.$QF" --review "$K/review" --why "$_w" "$@" > "$T/do" 2> "$T/de" || unfit "$_i" "$(sed -n 's/^ViD land: refused — //p' "$T/de" | tail -n 1 | grep . || tail -n 1 "$T/de")"
  rm -f "$K/applying"; N=$(sed -n 's/^draft \([0-9][0-9]*\)$/\1/p' "$T/do" | head -n 1); [ -n "$N" ] || ref 'land.sh draft named no draft'; }

cmd_keep() { [ $# -eq 2 ] || usage; I=$(oid "$1"); [ -n "$(one "$2")" ] || ref 'the decision has no words: what the document says'; st; get "$I"; [ "$QS" = no ] || ref "own:$I holds no answer no ($QS)"
  _c=0; sh "$HERE/decisions.sh" add "own:$I" --replaces "$QI" "$2" "$QW" || _c=$?; [ "$_c" = 0 ] || exit "$_c"; }

cmd_undo() { [ $# -eq 4 ] || usage; I=$(oid "$1"); st; get "$I"; [ "$QS" = no ] || ref "own:$I holds no answer no ($QS)"; U=$QD/own-$I
  kept "$I" "$QI" > /dev/null || ref "first the decision that replaces $QI: architecture.sh keep own:$I \"<what the document says>\""
  if [ ! -s "$U/task" ]; then
    if [ ! -f "$U/undo/task" ]; then for _a in "$2" "$3" "$4"; do [ -n "$(one "$_a")" ] || ref 'the task, its why and its done-when lines all have words'; done
      # the merged ticket it serves; its tests still passing is a done-when line of every such task
      _n=$(git show HEAD:DECISIONS.md | grep -E "^- \*\*${QI%%,*}\*\*" | sed -n 's/.*| enforced: ticket \([0-9][0-9]*\) .*/\1/p' | head -n 1); mkdir -p "$U/undo"
      printf '%s\n' "$3" | put "$U/undo/why"; { printf '%s\n' "$4"; [ -z "$_n" ] || printf '%s\n' "$4" | grep -qi "test.*#$_n\|#$_n.*test" || echo "The tests of #$_n, the ticket that was merged, still pass."; } | put "$U/undo/done"
      { [ -n "$_n" ] && echo "#$_n" || echo none; } | put "$U/undo/serves"; one "$2" | put "$U/undo/task"; fi
    sh "$HERE/github.sh" tw-task --task "$(cat "$U/undo/task")" --serves "$(cat "$U/undo/serves")" --why "$U/undo/why" --done "$U/undo/done" > "$T/to" 2> "$T/te" || { cat "$T/te" >&2; ref "the task was not made: $(tail -n 1 "$T/te")"; }
    _k=$(sed -n 's/^task \(t[0-9][0-9]*\) .*/\1/p' "$T/to" | tail -n 1); [ -n "$_k" ] || ref 'github.sh tw-task named no task'; echo "$_k" | put "$U/task"; fi
  _k=$(cat "$U/task"); _n=$(tknum "$_k"); if [ -n "$_n" ]; then echo "task $_k #$_n"; else echo "task $_k held$(! manual || echo ": it goes out on the owner's word, the move task $_k \"<their words>\"")"; fi; }

cmd_stands() { [ $# -eq 0 ] || usage; st
  awk -F'\t' '$1 == "read" { print $2 "\t" $3 }' "$T/ev" > "$T/so"
  while IFS="$TAB" read -r _i _ _l _s _t _; do case $_s in
      in) _w="in the architecture since $(git log -1 --date=short --format=%cd "$_t" 2>/dev/null || echo its landing)" ;; leave) _w='left out of the architecture, your answer' ;; yes) _w='your yes is not in yet' ;;
      no) _k=$(cat "$QD/own-$_i/task" 2>/dev/null || :); _n=''; [ -z "$_k" ] || _n=$(tknum "$_k"); if [ -z "$_n" ]; then _w='asked to be put back, not sent yet'; elif merged "$_n"; then _w="put back, task #$_n"; else _w="asked to be put back, task #$_n"; fi ;;
      open) _w=$(awk -F'\t' -v k="own:$_i" '$1 == k { print $2; exit }' "$QD/ids" 2>/dev/null || :); _w="waits for your answer${_w:+, $_w}" ;; *) continue ;; esac
    printf '%s\n' "$_l" | tr ',' '\n' | sed "s/\$/$TAB$(printf '%s' "$_w" | sed 's/[&\/\\]/\\&/g')/" >> "$T/so"; done < "$T/q"
  cat "$T/so"; }

case $CMD in
  owed) cmd_owed "$@" ;;
  read) cmd_read "$@" ;;
  ask) cmd_ask "$@" ;;
  land) cmd_land "$@" ;;
  keep) cmd_keep "$@" ;;
  undo) cmd_undo "$@" ;;
  stands) cmd_stands "$@" ;;
  kept) [ $# -eq 2 ] || usage; kept "$(oid "$1")" "$2" || exit 1 ;;
  *) usage ;;
esac
exit 0
