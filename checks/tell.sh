#!/bin/sh
# Purpose: ViD's messages to the dev side (the DevAgent communication design, §3), the one way ViD says something on an issue outside a
# ticket, an answer and an okay: a comment whose first line is `vid: tell <k> — <kind>`, then the words, then `by: RM`. <k> is one series
# a project, never used again; <kind> is go (what it waits on may proceed), do (do this, it needs no commit) or note (know this). Run at the
# top of ViD's repository, in ticket mode. Nothing here fetches: what came of a message is read from the round's own read
# (.vid/round/read), and it calls no model.
#   post <n> <go|do|note> --file <words> [--words "<owner's words>"]   one message on open issue <n>. Refused, nothing posted and no
#             number used: words the ticket writer's check refuses (writer.sh words), a closed issue, a pull request, and in GitHub
#             manual a post without the owner's words. The `told` line is written once the post is read back; one GitHub took and the
#             read-back did not show is kept (pending) and gets it at the next read. A go also takes the blocked label off when no question
#             on the issue is unanswered (queue.sh unblock). Prints `told <k> #<n> <its address>`
#   post board <token|-> <kind> …   the same on a DevAgent's board (§3.7), made when missing (github.sh board-open); none in GitHub manual
#   read      the round, after its read. GitHub auto: the taken, done, asked and ended lines of the log; once a message,
#             `tell-unread <k> #<n> <minutes>` (neither taken nor asked about after tell-wait-minutes:, its issue still open) and
#             `tell-undone <k> #<n> <minutes>` (a do taken, not done and no question open after quiet-hours:); each blocked label whose
#             questions, its pull requests' too, are all answered taken off, and one `do` on an issue of the dev side's labelled blocked with no question (§3.6);
#             a retired DevAgent's board closed; the form proof (§6.4), `tell-form <task> proved` once a held task. GitHub manual: no reply
#             is read; only a post not read back yet gets its told line, and a label a go could not take off is tried again
#   list [<n>]   every message, or those on issue <n>, newest first: its words, its state, its times and its link
#   form [<token|->]   exit 0 when that DevAgent reads messages and tasks: a named one (the registry's form covers it), GitHub manual, or the
#             unnamed one once it took a message; else 1
#   hold <task> <n | board <token|->>   a task not posted yet, its DevAgent's form not proved: `held <task> why=form` once, and a note on
#             the issue it serves, or the board, that a task is coming. Exit 1 when the form is proved: the task is posted instead
#   items     the owner's list's items (queue.sh's sync): `<key> TAB <who> TAB <words>` a message unread or not done, a task held
#   json, text   the Messages section of the owner's list and of ViD's console (§3.8), for next-page.sh and queue.sh backlog; nothing while none was sent
# Records, saved with the project's (.vid/tell/): log (an event a line), <k>.md (the message as posted), last (the last number used),
# boards (`<token> <issue>`); and, not events: pending, unblock (labels to take off again), blocked (issues told of a bare blocked label), who
# (`<k> TAB <its DevAgent's name>`), <k>.owner (the owner's words). `post` and `read` make the list, and ViD's
# console in GitHub auto, again when they wrote a line.
# serves: tickets (0.26.10.28.4, M9)
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
TD=.vid/tell; LG=$TD/log; RD=.vid/round/read; Q=.vid/decide/queue; TAB=$(printf '\t'); WROTE=''
die() { echo "ViD tell: $*" >&2; exit 2; }
ref() { echo "ViD tell: refused — $*" >&2; exit 1; }
usage() { die 'usage — tell.sh post <n>|board <token|-> <go|do|note> --file <words> [--words "<the owner'"'"'s words>"] | read | list [<n>] | form [<token|->] | hold <task> <n>|board <token|-> | items | json | text'; }
[ -f .vid/tw/settings ] || ref 'messages are the GitHub modes'"'"': there is no .vid/tw/settings here'
W=$(mktemp -d); LKD=''; trap '[ -z "$LKD" ] || lock_free .vid/tell.lock; rm -rf "${W:?}"' EXIT
lock() { lock_take .vid/tell.lock 120 || ref 'another message is being written (.vid/tell.lock)'; LKD=1; mkdir -p "$TD"; [ -f "$LG" ] || : > "$LG"; }
named() { devagents | cut -f1 | grep -qv '^-$'; }
log() { printf '%s\n' "$1" >> "$LG"; WROTE=1; }
# st: a message a line, from the log, the queue's questions and the owner's answers, oldest first, tab-separated, `-` for none:
#   1 k, 2 issue, 3 kind, 4 told, 5 address, 6 taken, 7 done, 8 asked, 9 ended, 10 unread, 11 undone, 12 q (a question naming it is unanswered)
#   13 the newest answer to one, 14 open|over, 15 its state in words, 16 over since, 17 the DevAgent's name, 18 `manual` when it was posted in GitHub manual:
#   such a one is sent and no more, in either mode; one GitHub auto posted is judged in auto alone, in manual sent too while it was not over
st() { awk -v OFS='\t' -v QF="$Q/questions" -v AF="$Q/answers" -v WF="$TD/who" -v MAN="$(! manual || echo 1)" '
  function v(x) { return x == "" ? "-" : x }
  function at(   i) { for (i = 3; i <= NF; i++) if ($i ~ /^at=/) return substr($i, 4); return "" }
  $1 == "told" { k = $2; if (!(k in N)) O[++n] = k; N[k] = substr($3, 2); K[k] = $4; MM[k] = ($5 == "mode=manual"); TO[k] = at(); U[k] = $NF; sub(/^url=/, "", U[k]); next }
  !($2 in N) { next }
  $1 == "taken" && !TK[$2] { TK[$2] = at() } $1 == "done" && !DN[$2] { DN[$2] = at() } $1 == "asked" && !AS[$2] { AS[$2] = at() } $1 == "ended" && !EN[$2] { EN[$2] = at() }
  $1 == "unread" { if (TK[$2] || AS[$2]) UD[$2] = at(); else UR[$2] = at() }
  END { while ((getline l < AF) > 0) { split(l, x, "\t"); A[x[2]] = x[1] } while ((getline l < WF) > 0) { split(l, x, "\t"); WH[x[1]] = x[2] }
    while ((getline l < QF) > 0) { split(l, x, "\t"); if (!match(x[3], /vid: tell [0-9]+ —/)) continue; k = substr(x[3], RSTART + 10, RLENGTH - 10) + 0; if (!(k in N) || N[k] != x[2]) continue
      if (x[4] == "answered" || (("question:" x[1]) in A)) { a = A["question:" x[1]]; if (a > AN[k]) AN[k] = a } else OQ[k] = 1 }
    for (i = 1; i <= n; i++) { k = O[i]; w = TK[k]; if (AS[k] > w) w = AS[k]; if (AN[k] > w) w = AN[k]; if (UD[k] <= w) UD[k] = ""   # its quiet time starts again at the newest of taken, asked and answered
      e = EN[k]; s = e ? "its issue was closed" : ""
      if (!e && !OQ[k]) { if (DN[k]) { e = DN[k]; s = "done" } else if (K[k] != "do" && TK[k]) { e = TK[k]; s = "read" } }
      if (MM[k] || (MAN && !e)) { e = TO[k]; s = "sent" } else if (!e) s = OQ[k] ? "asked a question" : (TK[k] || AS[k]) ? (K[k] == "do" ? "read, not done yet" : "its question answered, not taken yet") : "not read yet"
      print k, N[k], K[k], v(TO[k]), v(U[k]), v(TK[k]), v(DN[k]), v(AS[k]), v(EN[k]), v(UR[k]), v(UD[k]), (OQ[k] ? "q" : "-"), v(AN[k]), (e ? "over" : "open"), s, v(e), (WH[k] != "" ? WH[k] : MAN ? "the team" : "DevAgent"), (MM[k] ? "manual" : "-") } }' "$LG" 2> /dev/null; }
# whof <n> <its labels> <its comments' first lines>: who holds the issue, by name: a board's DevAgent, else lib.sh HOLDF's
whof() { ! manual || { echo 'the team'; return; }; devagents > "$W/da"
  awk -F'\t' -v n="$1" -v L="$2" -v C="$3" -v PX="$(skey labels-prefix)" -v BF="$TD/boards" "$HOLDF"' { NM[$2] = $1 }
    END { while ((getline l < BF) > 0) { split(l, x, " "); if (x[2] == n) t = x[1] } if (t == "") t = hold(C, L, PX, NM)
      print (((t in NM) && NM[t] != "-") ? NM[t] : "DevAgent") }' "$W/da"; }
setwho() { { awk -F'\t' -v k="$1" '$1 != k' "$TD/who" 2> /dev/null; printf '%s\t%s\n' "$1" "$2"; } > "$W/who" && put "$TD/who" < "$W/who"; }
# the panel's list again, and in GitHub auto ViD's console, after a line written; they never fail the caller
list_() { [ -n "$WROTE" ] || return 0; WROTE=''; sh "$HERE/next-page.sh" write > /dev/null 2>&1 || :; [ "$(ghmode)" != auto ] || sh "$HERE/next-page.sh" console > /dev/null 2>&1 || :; }
drop() { awk -v k="$2" '$1 != k' "$1" 2> /dev/null > "$W/dr"; put "$1" < "$W/dr"; }   # drop <file> <its first field>
# unb <n>: the blocked label off when no question on it is unanswered (queue.sh unblock); one that could not be taken off is kept for the next read
owe() { grep -qx "$1" "$TD/unblock" 2> /dev/null || echo "$1" >> "$TD/unblock"; }
unb() { sh "$HERE/queue.sh" unblock "$1" > /dev/null 2>&1; case $? in 2) owe "$1" ;; *) [ ! -s "$TD/unblock" ] || drop "$TD/unblock" "$1" ;; esac; }
# post_ <n> <kind> <words file> <the owner's words, or empty>: under the lock; KN its number. Exit 1: nothing posted, $W/why
post_() { KN=$(( $( { cat "$TD/last" 2> /dev/null; awk '$1 == "told" { print $2 }' "$LG"; cut -f1 "$TD/pending" 2> /dev/null; echo 0; } | sort -n | tail -n 1) + 1 )); _at=$(stamp)
  { printf 'vid: tell %s — %s\n' "$KN" "$2"; tr -d '\r' < "$3" | awk '/[^ \t]/ { for (; b > 0; b--) if (s) print ""; s = 1; b = 0; print; l = $0; next } { b++ } END { if (l ~ /^>/) print "" }'; echo 'by: RM'; } > "$W/m"
  put "$TD/$KN.md" < "$W/m" && echo "$KN" | put "$TD/last" && _md=''; ! manual || _md='mode=manual '; printf '%s\t%s\t%s\t-\t%s\t%s\n' "$KN" "$1" "$2" "$_at" "$_md" >> "$TD/pending" || ref 'the message could not be kept in .vid/tell: nothing posted'
  [ -z "$4" ] || printf '%s\n' "$4" > "$TD/$KN.owner"
  _rc=0; sh "$HERE/github.sh" tell-post "$1" "$TD/$KN.md" > "$W/po" 2> "$W/pe" || _rc=$?
  if [ "$_rc" != 0 ]; then tail -n 1 "$W/pe" | sed 's/^ViD github: //; s/^refused — //' > "$W/why"; 
    # 3: whether GitHub took it is not known: its number used, the next read finds it
    if [ "$_rc" = 3 ]; then echo 'whether GitHub took it is not known: the next read of GitHub records it if so (tell.sh list), so post it again only after that' >> "$W/why"; return 1; fi
    drop "$TD/pending" "$KN"; rm -f "${TD:?}/${KN:?}.md" "${TD:?}/${KN:?}.owner"; echo $((KN - 1)) | put "$TD/last"; return 1; fi
  IFS=$TAB read -r _bk _u _lb < "$W/po"; setwho "$KN" "$(whof "$1" "$_lb" "$(awk -F'\t' -v n="$1" '$1 == "issue" && $2 == n { print $4; exit }' "$RD" 2> /dev/null)")"
  if [ "$_bk" = back ]; then log "told $KN #$1 $2 ${_md}at=$_at url=$_u"; drop "$TD/pending" "$KN"
  else awk -F'\t' -v OFS='\t' -v k="$KN" -v u="$_u" '$1 == k { $4 = u } { print }' "$TD/pending" > "$W/pn" && put "$TD/pending" < "$W/pn"; fi; URL=$_u; BACK=$_bk
  [ "$2" != go ] || [ -z "$(blkl "$_lb" "$(skey labels-prefix)")" ] || unb "$1"; }
# board_ <token|->: BN, the number of that DevAgent's board, made when missing
board_() { ! manual || ref 'no board is made in GitHub manual: post on an issue'
  case $1 in -) ! named || ref 'this project'"'"'s DevAgents are named: board <token>' ;; *) devagents | cut -f2 | grep -qxF -- "$1" || ref "no DevAgent $1 in the registry" ;; esac
  BN=$(awk -v t="$1" '$1 == t { n = $2 } END { print n }' "$TD/boards" 2> /dev/null); [ -z "$BN" ] || return 0
  BN=$(sh "$HERE/github.sh" board-open "$1" 2> "$W/be") && [ -n "$BN" ] || ref "the board could not be made: $(tail -n 1 "$W/be")"; echo "$1 $BN" >> "$TD/boards"; }

cmd_post() { [ $# -ge 2 ] || usage; ON=$1; BT=''; shift; if [ "$ON" = board ]; then BT=$1; shift; fi; KD=${1:-}; [ $# -eq 0 ] || shift
  F=''; OW=''; while [ $# -gt 0 ]; do [ $# -ge 2 ] || usage; case $1 in --file) F=$2 ;; --words) OW=$(printf '%s' "$2" | tr '\t\n\r' '   ') ;; *) usage ;; esac; shift 2; done
  case $KD in go|do|note) ;; *) ref "'$KD' is no kind of message: go, do or note" ;; esac
  [ -n "$BT" ] || { ON=${ON#\#}; case $ON in ''|*[!0-9]*) usage ;; esac; }; [ -n "$F" ] && [ -f "$F" ] || ref 'no file of words (--file <words>)'
  ! manual || [ -n "$(printf '%s' "$OW" | tr -d ' ')" ] || ref 'in GitHub manual a message is posted only on the owner'"'"'s words (--words "<their words>")'
  sh "$HERE/writer.sh" words "$F" > "$W/rf" 2> "$W/re" || { cat "$W/rf" "$W/re" | sed 's/^/    /' >&2; ref 'its words: nothing posted'; }
  lock; [ -z "$BT" ] || { board_ "$BT"; ON=$BN; }; ! manual || again_
  post_ "$ON" "$KD" "$F" "$OW" || { _w=$(cat "$W/why"); list_; ref "$_w"; }
  echo "told $KN #$ON $URL$( [ "$BACK" = back ] || echo ' — posted, not read back yet: the next read records it')"; list_; }

# whole: the read is not one made in part, so an issue it does not hold is closed
whole() { grep -q "^main$TAB" "$RD" 2> /dev/null && ! grep -q "^unread${TAB}round" "$RD" && [ "$(grep -c "^issue$TAB" "$RD")" -lt 1000 ]; }
# again_: each blocked label that could not be taken off, tried again while the read shows it
again_() { [ -s "$TD/unblock" ] || return 0; for _n in $(cat "$TD/unblock"); do
    if awk -F'\t' -v n="$_n" -v px="$(skey labels-prefix)" "$BLKL"'$1 == "issue" && $2 == n && blkl($3, px) != "" { f = 1 } END { exit !f }' "$RD" 2> /dev/null; then unb "$_n"; elif whole; then drop "$TD/unblock" "$_n"; fi; done; }

# ages <file of UTC times>: each with the seconds since, tab-separated, in one awk (no process a time)
ages() { awk -v N="$(date +%s)" '{ y = substr($0, 1, 4) + 0; m = substr($0, 6, 2) + 0; d = substr($0, 9, 2) + 0; if (m <= 2) { y--; m += 12 } e = 365 * y + int(y / 4) - int(y / 100) + int(y / 400) + int((153 * (m - 3) + 2) / 5) + d - 1 - 719468
    print $0 "\t" N - (e * 86400 + substr($0, 12, 2) * 3600 + substr($0, 15, 2) * 60 + substr($0, 18, 2)) }' "$1"; }
stages() { st > "$W/st"; awk -F'\t' '{ for (i = 4; i <= 16; i++) if ($i ~ /^20[0-9][0-9]-/) print $i }' "$W/st" | sort -u > "$W/tm"; ages "$W/tm" > "$W/ag"; }   # $W/st, and $W/ag the age of each of its times
heldt() { awk 'BEGIN { while ((getline l < ".vid/tw/log") > 0) { split(l, x, " "); if (x[1] == "published" && x[3] == "kind=task") S[substr(x[4], 5)] = 1; if (x[1] == "task-dropped") S[x[2]] = 1 } }
  $2 in S { next } $1 == "held" { if (!($2 in H)) O[++n] = $2; H[$2] = 1 } $1 == "released" { H[$2] = 0 } END { for (i = 1; i <= n; i++) if (H[O[i]]) print O[i] }' "$LG" 2> /dev/null; }
form_() { manual || named || grep -q '^taken ' "$LG" 2> /dev/null || return 1; }

# BAREW: §3.6's words to an issue labelled blocked with no question; one GitHub may have taken (post_'s 3) counts as said until a read shows it did not
BAREW='This issue is labelled blocked with no question: post what you wait on as a Question: here.'
cmd_read() { [ $# -eq 0 ] || usage; [ -f "$RD" ] || exit 0; lock
  MAN=''; if manual; then MAN=1; [ -s "$TD/pending" ] || { again_; exit 0; }; : > "$W/st"; : > "$W/ag"; else stages; fi; devagents > "$W/da"
  NEW=''; if [ "$RD" -nt "$LG" ] && { [ ! -s "$TD/pending" ] || [ "$RD" -nt "$TD/pending" ]; }; then NEW=1; fi   # only a read newer than what was written since shows an issue as closed, or a post as not taken
  WM=$(skey tell-wait-minutes); case $WM in ''|*[!0-9]*) WM=30 ;; esac; QH=$(skey quiet-hours); case $QH in ''|*[!0-9]*) QH=1 ;; esac
  # one pass over the read: the events to log (L), the lines to say (S), the issues blocked (K), a read made whole (W), the labels to take off (B), the issues to
  # ask (A), the names (N), the pending posts found (P) or not taken (G)
  awk -F'\t' -v SF="$W/st" -v AG="$W/ag" -v PF="$TD/pending" -v BF="$TD/blocked" -v BDF="$TD/boards" -v UF="$TD/unblock" -v RDF="$RD" -v WF="$TD/who" -v DF="$W/da" -v QF="$Q/questions" -v AF="$Q/answers" -v OR=" $(onrec | tr '\n' ' ') " \
    -v PX="$(skey labels-prefix)" -v REPO="$(skey repo)" -v NEW="$NEW" -v MAN="$MAN" -v NS="$(stamp)" -v WS=$((WM * 60)) -v QS=$((QH * 3600)) "$QUESF
$BLKL
$HOLDF
$QTKF"'
    function ag(t) { return (t in AGE) ? AGE[t] : 0 }
    BEGIN { while ((getline l < DF) > 0) { split(l, x, "\t"); NM[x[2]] = x[1] } while ((getline l < BDF) > 0) { split(l, x, " "); BD[x[2]] = x[1] } while ((getline l < WF) > 0) { split(l, x, "\t"); OW[x[1]] = x[2] }
      while ((getline l < AG) > 0) { split(l, x, "\t"); AGE[x[1]] = x[2] } while ((getline l < BF) > 0) AB[l] = 1
      while ((getline l < UF) > 0) UB[l] = 1; qtk(RDF, QF, AF) }
    $1 == "main" { main = 1 } $1 == "unread" && $2 == "round" { part = 1 }
    $1 == "open" || $1 == "merged" { m = split($1 == "open" ? $10 : $6, c, "\001"); for (i = 1; i <= m; i++) if (isq(c[i])) PQ[$3]++ }
    $1 == "issue" && !($2 in LB) { ni++; LB[$2] = $3; CM[$2] = $4; if (blkl($3, PX) != "") BK[++nb] = $2 }
    # a go GitHub took while its answer was lost owes the blocked label as a post does (U); until a read settles it, its issue is not asked what it waits on
    END { whole = (main && !part && ni < 1000)
      while ((getline l < PF) > 0) { split(l, p, "\t"); k = p[1]; n = p[2]; f = 0; m = split(CM[n], c, "\001"); for (i = 1; i <= m; i++) if (index(c[i], "vid: tell " k " — ") == 1) f = 1
        if (f || (p[4] != "-" && whole && NEW && !(n in LB))) { print "P\t" k; if (p[3] == "go" && p[4] == "-") { UB[n] = 1; print "U\t" n }; print "L\ttold " k " #" n " " p[3] " " p[6] "at=" p[5] " url=" (p[4] != "-" ? p[4] : "https://github.com/" REPO "/issues/" n) } else if (p[4] == "-" && whole && NEW) print "G\t" k "\t" n; else if (p[3] == "go") UB[n] = 1 }
      if (MAN) exit; if (whole) print "W"
      while ((getline l < SF) > 0) { split(l, s, "\t"); k = s[1]; n = s[2]; h = "vid: tell " k " —"; t = s[6]; d = s[7]; q = s[8]
        if (s[9] != "-" || s[18] == "manual") continue
        if (!(n in LB)) { if (whole && NEW && s[14] == "open") print "L\tended " k " at=" NS; continue }
        w = ""; if (n in BD) w = BD[n]; if (w == "") w = hold(CM[n], LB[n], PX, NM); m = split(CM[n], c, "\001")
        w = ((w in NM) && NM[w] != "-") ? NM[w] : "DevAgent"; if (s[14] == "open" && OW[k] != w) print "N\t" k "\t" w
        for (i = 1; i <= m; i++) { if (t == "-" && index(c[i], "DM: taken \"" h) == 1) { t = NS; print "L\ttaken " k " at=" NS } if (d == "-" && index(c[i], "DM: done \"" h) == 1) { d = NS; print "L\tdone " k " at=" NS }
          if (q == "-" && index(c[i], h) && isq(c[i])) { q = NS; print "L\tasked " k " #" n " at=" NS } }
        if (d != "-" || (s[3] != "do" && t != "-")) continue
        if (t == "-" && q == "-") { if (s[10] == "-" && ag(s[4]) >= WS) { print "L\tunread " k " at=" NS; print "S\ttell-unread " k " #" n " " int(ag(s[4]) / 60) } continue }
        if (s[3] != "do" || s[11] != "-" || s[12] == "q" || t == NS || q == NS) continue
        b = 1e18; if (s[6] != "-") b = ag(s[6]); if (s[8] != "-" && ag(s[8]) < b) b = ag(s[8]); if (s[13] != "-" && ag(s[13]) < b) b = ag(s[13])
        if (b < 1e18 && b >= QS) { print "L\tunread " k " at=" NS; print "S\ttell-undone " k " #" n " " int(b / 60) } }
      for (i = 1; i <= nb; i++) { n = BK[i]; print "K\t" n; nq = 0; m = split(CM[n], c, "\001"); for (j = 1; j <= m; j++) if (isq(c[j])) nq++
        if (part) continue
        if (nq || PQ[n]) { if (!(n in OQ)) print "B\t" n } else if (!(n in UB) && !(n in AB) && (index(OR, " " n " ") || ("," LB[n] ",") ~ ("," PX "(ticket|run|grade|deploy|board),"))) print "A\t" n } }' "$RD" > "$W/ev" || ref 'the round'"'"'s read could not be read'
  while IFS=$TAB read -r x a b; do case $x in L) log "$a" ;; U) owe "$a" ;; S) echo "$a" ;; P) drop "$TD/pending" "$a" ;; G) drop "$TD/pending" "$a"; ! grep -qxF "$BAREW" "$TD/$a.md" 2> /dev/null || drop "$TD/blocked" "$b" ;; N) setwho "$a" "$b"; WROTE=1 ;; esac; done < "$W/ev"
  { sed -n "s/^B$TAB//p" "$W/ev"; cat "$TD/unblock" 2> /dev/null; } | sort -un > "$W/ub"; for _n in $(cat "$W/ub"); do if grep -qx "K$TAB$_n" "$W/ev"; then unb "$_n"; elif grep -qx W "$W/ev"; then drop "$TD/unblock" "$_n"; fi; done
  [ -z "$MAN" ] || { again_; list_; exit 0; }
  # §3.6: asked once while its label stands; a label put on again is asked again
  if [ -s "$TD/blocked" ] && grep -qx W "$W/ev"; then sed -n "s/^K$TAB//p" "$W/ev" > "$W/bk"; grep -xF -f "$W/bk" "$TD/blocked" > "$W/bl" || :; cmp -s "$W/bl" "$TD/blocked" || put "$TD/blocked" < "$W/bl"; fi
  echo "$BAREW" > "$W/bw"
  for _n in $(sed -n "s/^A$TAB//p" "$W/ev"); do if post_ "$_n" do "$W/bw" ''; then echo "$_n" >> "$TD/blocked"; else [ "$_rc" != 3 ] || echo "$_n" >> "$TD/blocked"; echo "ViD tell: the message on #$_n could not be posted, the next round tries again: $(cat "$W/why")" >&2; fi; done
  # §3.7: a board is closed once its DevAgent retired
  if [ -s "$TD/boards" ] && [ -f .vid/round/devagents ]; then awk 'FILENAME == ARGV[1] { if ($2 == "retired") R[$1] = 1; next } $1 in R { print $1 }' .vid/round/devagents "$TD/boards" > "$W/rt"
    for _t in $(cat "$W/rt"); do if sh "$HERE/github.sh" board-close "$_t" > /dev/null 2> "$W/be"; then drop "$TD/boards" "$_t"; else echo "ViD tell: the board of $_t could not be closed, the next round tries again: $(tail -n 1 "$W/be")" >&2; fi; done; fi
  # §6.4: the unnamed DevAgent took a message: each task held for its form is told once
  if form_; then for _t in $(heldt); do log "released $_t at=$(stamp)"; echo "tell-form $_t proved"; done; fi
  list_; }

cmd_hold() { [ $# -ge 2 ] || usage; HT=$1; shift; case $HT in *[!A-Za-z0-9._-]*|'') ref "'$HT' is no task's id" ;; esac; BT=''; ON=$1; if [ "$ON" = board ]; then BT=${2:-}; [ -n "$BT" ] || usage; else ON=${ON#\#}; case $ON in ''|*[!0-9]*) usage ;; esac; fi
  ! form_ || ref "its DevAgent reads tasks: post $HT"; lock; ! heldt | grep -qxF -- "$HT" || { echo "held $HT"; exit 0; }
  [ -z "$BT" ] || { board_ "$BT"; ON=$BN; }; echo 'A task for the dev side is coming: ViD posts it as an issue of its own once this message is taken.' > "$W/hw"
  post_ "$ON" note "$W/hw" '' || ref "$(cat "$W/why")"; log "held $HT why=form at=$(stamp)"; echo "held $HT, told $KN #$ON"; list_; }

cmd_items() { ! manual && grep -qE '^(unread|held) ' "$LG" 2> /dev/null || return 0; stages; heldt > "$W/hd"
  awk -F'\t' -v OFS='\t' -v AG="$W/ag" -v HF="$W/hd" 'BEGIN { while ((getline l < AG) > 0) { split(l, x, "\t"); A[x[1]] = x[2] } }
    $14 == "open" && $12 != "q" && $6 == "-" && $8 == "-" { if ($10 != "-") print "tell:" $1, $17, "ViD'"'"'s message on #" $2 " has not been read for " int((A[$4] - A[$10]) / 60) " minutes: that DevAgent may be stopped, or run an older ViD plugin."; next }
    $14 == "open" && $12 != "q" && $11 != "-" { b = 1e18; if ($6 != "-") b = A[$6]; if ($8 != "-" && A[$8] < b) b = A[$8]; if ($13 != "-" && A[$13] < b) b = A[$13]
      print "tell-do:" $1, $17, "What ViD asked on #" $2 " was read and is not done after " int((b - A[$11]) / 60) " minutes: that DevAgent may be stopped." }
    END { while ((getline l < HF) > 0) print "tell-form:" l, "DevAgent", "A task for the dev side waits until its DevAgent takes ViD'"'"'s message that it is coming: an older ViD plugin would read the task wrongly." }' "$W/st"; }

# SAY: say1(k), a message's first sentence, from .vid/tell/<k>.md, its quoted lines left out, cut at a word past 160 characters; span(s), a
# number of seconds in words
SAY='function say1(k,   f, l, n, s) { f = TD "/" k ".md"; n = 0; s = ""; while ((getline l < f) > 0) { if (++n == 1 || l ~ /^>/ || l == "by: RM") continue; sub(/[ \t\r]+$/, "", l); if (l == "") { if (s != "") break; continue } s = s (s == "" ? "" : " ") l } close(f)
    if (match(s, /[.!?]([ \t]|$)/)) s = substr(s, 1, RSTART); if (length(s) > 160) { s = substr(s, 1, 160); sub(/[ \t]+[^ \t]*$/, "", s); s = s "…" } return s }
  function span(s) { return s < 5400 ? int(s / 60) " min" : s < 172800 ? int(s / 3600 + 0.5) " hours" : int(s / 86400 + 0.5) " days" }'
cmd_json() { grep -q '^told ' "$LG" 2> /dev/null || return 0; st | sort -t "$TAB" -k1,1nr | awk -F'\t' -v TD="$TD" -v MAN="$(manual && echo true || echo false)" "$SAY"'
    function js(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/\t/, " ", s); gsub(/[\001-\037]/, "", s); return "\"" s "\"" } function v(x) { return js(x == "-" ? "" : x) }
    { o = o (NR > 1 ? "," : "") "{\"k\":" $1 ",\"n\":" $2 ",\"kind\":" js($3) ",\"to\":" js($17) ",\"say\":" js(say1($1)) ",\"state\":" js($15) ",\"open\":" ($14 == "open" ? "true" : "false") ",\"sent\":" v($4) ",\"taken\":" v($6) ",\"done\":" v($7) ",\"asked\":" v($8) ",\"over\":" v($16) ",\"url\":" v($5) "}" }
    END { print "\"messages\":{\"manual\":" MAN ",\"all\":[" o "]}," }'; }
cmd_text() { grep -q '^told ' "$LG" 2> /dev/null || return 0; stages
  awk -F'\t' -v TD="$TD" -v AG="$W/ag" -v MAN="$(! manual || echo 1)" "$SAY"'BEGIN { while ((getline l < AG) > 0) { split(l, x, "\t"); A[x[1]] = x[2] } }
    { n++; if ($14 == "open") o[++no] = "  - " $17 ": " say1($1) " · " span(A[$4]) " · " $15 " · " $5; else if (A[$16] < 86400) { r[++nr] = $0; RA[nr] = A[$16] } }
    END { print "Messages" (MAN ? "" : no ? " (" no " open)" : ": none open"); for (i = 1; i <= no; i++) print o[i]
      for (i = 1; i <= nr; i++) { b = 0; for (j = 1; j <= nr; j++) if (!U[j] && (!b || RA[j] <= RA[b])) b = j; U[b] = 1; split(r[b], x, "\t"); w = x[17] ": " say1(x[1]); print "  - " (x[15] == "sent" ? w : "~~" w "~~") " · " x[15] " " span(RA[b]) " ago · " x[5] }
      print "  All messages (" n + 0 "): sh checks/tell.sh list" }' "$W/st"; }
cmd_list() { _n=${1:-}; _n=${_n#\#}; case $_n in *[!0-9]*) usage ;; esac; [ $# -le 1 ] || usage; grep -q '^told ' "$LG" 2> /dev/null || { echo 'no message was sent'; return 0; }
  st | sort -t "$TAB" -k1,1nr | awk -F'\t' -v TD="$TD" -v N="$_n" 'N != "" && $2 != N { next } { f = 1; print $1 " " $3 " #" $2 " to " $17 ": " $15 " · sent " $4 ($6 == "-" ? "" : " · taken " $6) ($8 == "-" ? "" : " · asked " $8) ($7 == "-" ? "" : " · done " $7) ($9 == "-" ? "" : " · its issue closed " $9) " · " $5
      n = 0; p = ""; g = TD "/" $1 ".md"; while ((getline l < g) > 0) { if (++n == 1) continue; if (n > 2) print "    " p; p = l } close(g) }
    END { if (!f) print "no message was sent on #" N }'; }

C=${1:-}; [ $# -eq 0 ] || shift
case $C in
  post) cmd_post "$@" ;; read) cmd_read "$@" ;; list) cmd_list "$@" ;; hold) cmd_hold "$@" ;;
  form) [ $# -le 1 ] || usage; form_ ;;
  items) cmd_items ;; json) cmd_json ;; text) cmd_text ;; *) usage ;; esac
