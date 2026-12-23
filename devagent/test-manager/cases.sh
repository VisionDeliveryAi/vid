#!/bin/sh
# Purpose: the check that every numbered failure and case of a ticket's rows has its end (the testing strategy's part A), beside run.sh.
# It reads the test author's cases.txt, its forms those of skills/vid-test-writing ("Every case has an end"), against the rows the ticket
# quotes under `## Rows`: each `(<n>)` of a ROW- row's `Fails if (1) …; (2) …`, a journey's apart, and each `[<n>]` of a row's `cases:`
# field has one line, no more.
#   cases.sh <plain ticket> <cases.txt> [<inventory>]
#     <row> [<n>] | tried: <case id> · same: [<m>] — <why>, [<m>] tried · later: <step, row or answer>, under the ticket's *Not shown here* ·
#                   question: <its first words>; a case of the author's own is [1] on where the row has none, else [+<n>]
#     <row> (<n>) | fails: <case id>, or later: or question: as a case
#   <inventory>: given in local develop alone: there a later: also names a row that file holds.
# Exit: 0 each has its end, or the rows have no number and there is no cases.txt; 1 one line for each that has not, or is no end; 2 not run.
# serves: dev side (0.26.10.28.4, M9)
set -eu
die() { echo "cases.sh: $*" >&2; exit 2; }
[ $# -eq 2 ] || [ $# -eq 3 ] || die 'usage: cases.sh <plain ticket> <cases.txt> [<inventory>]'
[ -f "$1" ] || die "no ticket at $1"; [ -z "${3:-}" ] || [ -f "$3" ] || die "no inventory at $3"
RC=0; awk -v TK="$1" -v CF="$2" -v IV="${3:-}" '
  function tr(x) { gsub(/^[ \t]+|[ \t]+$/, "", x); return x }
  function say(x) { print x; bad = 1 }
  # whole <text> <word>: the word stands there with no letter, digit, _ or - beside it
  function whole(t, w,   i, o, a, b) { o = 0; while ((i = index(substr(t, o + 1), w)) > 0) { a = substr(t, o + i - 1, 1); b = substr(t, o + i + length(w), 1)
      if ((o + i == 1 || a !~ /[A-Za-z0-9_-]/) && b !~ /[A-Za-z0-9_-]/) return 1; o += i } return 0 }
  # rowid <line>: the id of an inventory line, "" for any other
  function rowid(l,   f, k) { if (split(l, f, "|") < 2) return ""; k = tr(f[1]); if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) k = tr(f[2]); return (k ~ /^[A-Z][A-Za-z]*-[0-9][A-Za-z0-9-]*$/) ? k : "" }
  function need(r, p) { if (!((r " " p) in HAS)) HAS[r " " p] = 1; if (insec) { W[++nw] = r " " p; if (p ~ /^\(/) nf++; else nc++ } }
  function row(l,   r, f, m, i, n, p, x, q) { r = rowid(l); if (r == "") return; KN[r] = 1; m = split(l, f, "|")
    if (r ~ /^ROW-/ && tr(f[2]) != "journey") for (i = 3; i <= m; i++) if (q = index(tolower(f[i]), "fails if")) { x = substr(f[i], q + 8); n = 1
        if (q = index(x, "(1) ")) do { need(r, "(" n ")"); x = substr(x, q + 4); n++ } while (q = index(x, "; (" n ") ")); break }
    for (i = 2; i <= m; i++) { x = tr(f[i]); if (x !~ /^cases:/) continue; sub(/^cases:/, "", x); n = split(x, p, ";")
      for (q = 1; q <= n; q++) if (match(tr(p[q]), /^\[[0-9]+\]( |$)/)) { x = tr(p[q]); sub(/\].*/, "]", x); CS[r] = 1; need(r, x) } } }
  BEGIN {
    while ((getline l < TK) > 0) { sub(/\r$/, "", l); if (l ~ /^## /) insec = (l == "## Rows")
      h = l; gsub(/^[#*_ ]+/, "", h); if (l ~ /^#/) ns = 0
      if (h ~ /^Not shown here/) ns = 1; else if (h ~ /^(What else applies|What was open|Also shown here|Facts)/ && l !~ /^[ \t]*[->]/) ns = 0
      if (ns) { if (l ~ /^[ \t]*$/ || l ~ /^[-*] / || !nl) nl++; NS[nl] = NS[nl] " " l }
      # the notes at the end of the plain ticket: an item added under Not shown here, or no longer there
      else if (sub(/^- Not shown here, added: /, "", l)) NS[++nl] = " " l
      else if (sub(/^- Not shown here, no longer there: /, "", l)) for (j = 1; j <= nl; j++) if (index(NS[j], l)) NS[j] = ""
      if (l ~ /^> /) row(substr(l, 3)) }
    close(TK); if (IV != "") { while ((getline l < IV) > 0) if ((r = rowid(l)) != "") IN[r] = 1; close(IV) }
    while ((g = (getline l < CF)) > 0) { some = 1; sub(/\r$/, "", l); if (l ~ /^[ \t]*$/) continue
      r = l; sub(/ .*/, "", r); p = substr(l, length(r) + 2); sub(/ .*/, "", p); v = substr(l, length(r) + length(p) + 3); k = v; sub(/^\| /, "", k); w = k; sub(/:.*/, "", k); w = tr(substr(w, length(k) + 2))
      if (r !~ /^[A-Z][A-Za-z]*-[0-9][A-Za-z0-9-]*$/ || v !~ /^\| [a-z]+: ?/ || w == "" || (p !~ /^\[\+?[0-9]+\]$/ && p !~ /^\([0-9]+\)$/) ||
          (p ~ /^\(/ ? k !~ /^(fails|later|question)$/ : k !~ /^(tried|same|later|question)$/) || (k == "same" && w !~ /^\[\+?[0-9]+\] (—|-) *[^ ]/) || (k == "later" && w !~ /^[A-Za-z0-9][A-Za-z0-9._-]*$/)) { say("no end in this form: " l); if (r != "") OFF[r " " p] = 1; continue }
      if (!(r in KN)) { say(r " " p ": the ticket quotes no such row"); continue }
      if (!((r " " p) in HAS)) { if (p ~ /^\(/) { say(r " " p ": the row has no such failure"); continue }
        if (p ~ /^\[[0-9]/ && (r in CS)) { say(r " " p ": the row has no such case; one you add is [+1], [+2]"); continue } }
      if (!(N[r " " p]++)) { O[++no] = r " " p; K[r " " p] = k; V[r " " p] = w } }
    if (g < 0 && nw) say("cases.sh: there is no " CF)
    for (i = 1; i <= nw; i++) if (!N[W[i]] && !(W[i] in OFF)) say(W[i] ": no line")
    for (i = 1; i <= no; i++) { x = O[i]; r = x; sub(/ .*/, "", r); p = substr(x, length(r) + 2); w = V[x]
      if (N[x] > 1) say(x ": " N[x] " lines, and one is due")
      if (K[x] == "same") { sub(/ .*/, "", w); if (K[r " " w] != "tried") say(x ": the same as " w ", which is not tried") }
      if (K[x] == "later") { ok = (w in IN) && w != r; for (j = 1; j <= nl && !ok; j++) ok = whole(NS[j], r) && index(NS[j], p) && whole(NS[j], w)
        if (!ok) say(x ": later " w ", which the ticket does not list under Not shown here" (IV != "" ? ", nor the inventory as another row" : "")) } }
    if (!bad) print "cases: " nf + 0 " failures and " nc + 0 " cases of the rows, each with its end"
    exit bad }' || RC=$?
[ "$RC" -le 1 ] || die 'it could not be read'
exit "$RC"
