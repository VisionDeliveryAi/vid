#!/bin/sh
# Purpose: the one check of the contract between ViD and the dev side: its tables, its samples, and what either side writes against them.
#   check.sh self
#     The two tables of CONTRACT.md are well formed, every sample of examples/ gives what its `expect` says, each message with a
#     form has a sample and each file whose lines are all named has one that fails, and HISTORY.md names the number of line 1.
#   check.sh words <vid|dev> <folder>…
#     The words of each message of that side stand in a file of the folders, and each words there that open like a message are in
#     the table. Left out: folders named selftest, vendor or tests, files named *.test.*, and what not-messages names.
#   check.sh posts <auto|manual|both> <stand-in's folder> [<code repository>]
#     What a test left on the stand-in for GitHub (issues/<n>/ and prs/<n>/, each a `body` and `comments/<k>`) and on the code
#     repository's vid-results/ branches: each that looks like a message has a form of that mode, and holds its lines. Other text is
#     a person's. `both`, for a test that changes the mode on the way: each is judged under one mode, then the other. Printed last,
#     `posted: M-<n> …`: every line whose form was found; messages with one first line in common are all named.
#   check.sh -C <folder> <any of these>
#     The same on another contract kept in this form, contract/spec: its CONTRACT.md, HISTORY.md, not-messages and examples/, its sides those its
#     file `sides` names. Without -C, or for a key that file lacks, ViD's and the dev side's.
# Exit 0 with no finding, 1 with a line for each, 2 for wrong use. It writes nothing but its lines. The expressions go to grep -E alone.
set -u
LC_ALL=C; export LC_ALL
H=$(cd "$(dirname "$0")" && pwd -P); SD=/dev/null
# -C <folder>, first: another contract kept in the same form; its file `sides` names what differs (letter:, title:, writers:, readers:, words:)
if [ "${1:-}" = -C ]; then H=$([ -n "${2:-}" ] && cd "$2" 2>/dev/null && pwd -P) || { echo "check.sh: no folder ${2:-}" >&2; exit 2; }; SD=$H/sides; shift 2; fi
sd() { _v=$(sed -n "s/^$1: //p" "$SD" 2>/dev/null | head -n 1); printf %s "${_v:-$2}"; }
LT=$(sd letter M); TT=$(sd title "ViD contract"); WR=$(sd writers "vid|dev|team|eng"); RD=$(sd readers "vid|dev|team|eng|people"); WS=$(sd words "vid|dev")
C=$H/CONTRACT.md; TAB=$(printf '\t')
usage() { echo 'usage: check.sh self | words <vid|dev> <folder>… | posts <auto|manual|both> <folder> [<code repository>]' >&2; exit 2; }
[ -f "$C" ] || { echo "check.sh: no CONTRACT.md beside it" >&2; exit 2; }
W=$(mktemp -d) || exit 2; trap 'rm -rf "$W"' EXIT; : > "$W/bad"
say() { printf '%s\n' "$*" >> "$W/bad"; }
done_() { cat "$W/bad"; [ ! -s "$W/bad" ] || exit 1; exit 0; }
block() { awk -v b="$1" '$0 == "```" b { on = 1; next } on && $0 == "```" { exit } on' "$C"; }
block contract-messages > "$W/m"; block contract-lines > "$W/l"
[ -s "$W/m" ] && [ -s "$W/l" ] || { echo 'check.sh: CONTRACT.md lacks a table' >&2; exit 2; }
# forms: id, modes, place, words, the first line's expression (`=M-<n>` read as that line's); one with none left out
awk -F'\t' 'NR == 1 { next } { n++; I[n] = $1; X[$1] = $6; L[n] = $1 "\t" $4 "\t" $5 "\t" $8 } END { for (i = 1; i <= n; i++) { x = X[I[i]]; if (x ~ /^=/) x = X[substr(x, 2)]; if (x != "" && x != "-") print L[i] "\t" x } }' "$W/m" > "$W/forms"

# judge <mode> <dir>: the messages of <dir> held to the two tables under one mode. In <dir>: `first`, a first line a message; `at`, on the same
# line its key (tab) its place; `text`, `<message's line number> TAB <file> TAB <line>`; `has`, `<number> TAB <file>`, each file there is.
# Out: <dir>/ids.<mode>, `<number> TAB <id>`; <dir>/bad.<mode>, `<number> TAB <finding>`
judge() { J=$2; : > "$J/bad.$1"
  while IFS=$TAB read -r id mo pl wo re; do case $mo in both|"$1") printf '@\t%s\t%s\n' "$id" "$pl"; grep -anE -e "$re" "$J/first" | cut -d: -f1 ;; esac; done < "$W/forms" > "$J/hit"
  # the four general lines (M-54, M-62, M-66, M-80) count only where no other does, and never for a first line that begins with another line's longer words;
  # but a team's report of its pull request's head (M-80) is named as DevAgent's (M-77) is
  awk -F'\t' -v FO="$W/forms" -v AT="$J/at" -v FI="$J/first" 'function gen(i) { return i == "M-54" || i == "M-62" || i == "M-66" || i == "M-80" }
    BEGIN { while ((getline l < FO) > 0) { split(l, a, "\t"); D[++d] = a[1]; WO[a[1]] = (a[4] == "-") ? "" : a[4] }
      while ((getline l < AT) > 0) { split(l, a, "\t"); P[++p] = a[2] }; while ((getline l < FI) > 0) F[++f] = l }
    $1 == "@" { id = $2; pl = "+" $3 "+"; next }
    index(pl, "+" P[$1] "+") { if (gen(id)) G[$1] = G[$1] " " id; else { S[$1] = 1; print $1 "\t" id } }
    END { for (r in G) { if (r in S) continue; n = split(G[r], a, " "); b = ""
        for (i = 1; i <= n; i++) { ok = 1; for (j = 1; j <= d; j++) { w = WO[D[j]]; if (D[j] == "M-77" && a[i] == "M-80") continue; if (!gen(D[j]) && length(w) > length(WO[a[i]]) && index(F[r], w) == 1) ok = 0 }
          if (ok && (b == "" || length(WO[a[i]]) > length(WO[b]))) b = a[i] }
        if (b != "") print r "\t" b } }' "$J/hit" | sort -t "$TAB" -k1,1n -k2,2 > "$J/ids.$1"
  # a ticket is judged whole: the parts of one writing joined in order, their first lines left out, once all are there; its findings are part 1's
  awk -F'\t' -v AT="$J/at" 'BEGIN { while ((getline l < AT) > 0) { sub(/\t.*/, "", l); sub(/.s (body|comment [0-9]+)$/, "", l); at[++a] = l } } FILENAME == ARGV[1] { if ($2 == "M-1") T[$1] = 1; next } FILENAME == ARGV[2] { n++; if (n in T) {
        match($0, /^Ticket #[0-9]+, part [0-9]+ of [0-9]+/); split(substr($0, RSTART, RLENGTH), q, /[^0-9]+/)
        w = $0; if (w ~ /This one was writing /) sub(/.*This one was writing /, "", w); else sub(/^[^.]*, writing /, "", w); w = substr(w, 1, 12); k = at[n] " " w; g[n] = k; o[n] = q[3]; m[k] = q[4]; if (!((k, q[3]) in R)) c[k]++; R[k, q[3]] = n }; next }
      ($1 in g) { s[$1]++; if (s[$1] > 1) B[$1] = B[$1] substr($0, length($1) + length($2) + 3) "\n" }
      END { for (k in m) if (c[k] == m[k]) for (i = 1; i <= m[k]; i++) printf "%s", pre(R[k, 1], B[R[k, i]]) }
      function pre(r, t,  a, z, j, u) { z = split(t, a, "\n"); u = ""; for (j = 1; j < z; j++) u = u r "\tbody\t" a[j] "\n"; return u }' "$J/ids.$1" "$J/first" "$J/text" > "$J/tickets"
  awk -F'\t' 'FILENAME == ARGV[1] { if (!($1 in n)) print "M-1\tbody\t" $1; n[$1] = 1; next } FILENAME == ARGV[2] { if ($2 != "M-1") I[$1] = I[$1] " " $2; next } { m = split(I[$1], a, " "); for (i = 1; i <= m; i++) print a[i] "\t" $2 "\t" $1 }' "$J/tickets" "$J/ids.$1" "$J/has" > "$J/due"
  awk -F'\t' -v M="$1" 'NR > 1 && ($2 == "both" || $2 == M) && !(($1, $3) in s) { s[$1, $3] = 1; print $1 "\t" $3 }' "$W/l" > "$J/groups"
  while IFS=$TAB read -r id fi; do
    # the messages of this id: the file each lacks is a finding; the lines of those that have it, to be matched
    awk -F'\t' -v i="$id" -v f="$fi" -v B="$J/lack" 'BEGIN { printf "" > B } FILENAME == ARGV[1] { if ($1 == i && $2 == f) { print $3; h[$3] = 1 }; next } $2 == i && i != "M-1" && !($1 in h) { print $1 "\t" i "\tno " f >> B }' "$J/due" "$J/ids.$1" > "$J/keys"
    cat "$J/lack" >> "$J/bad.$1"; [ -s "$J/keys" ] || continue
    X=$J/text; [ "$id" != M-1 ] || X=$J/tickets
    awk -F'\t' -v f="$fi" -v N="$J/ln" 'BEGIN { printf "" > N } FILENAME == ARGV[1] { k[$1] = 1; next } ($1 in k) && $2 == f { print $1; print substr($0, length($1) + length($2) + 3) > N }' "$J/keys" "$X" > "$J/lk"
    awk -F'\t' -v M="$1" -v i="$id" -v f="$fi" 'NR > 1 && ($2 == "both" || $2 == M) && $1 == i && $3 == f { print $4 "\t" $5 }' "$W/l" > "$J/rules"
    while IFS=$TAB read -r ne re; do printf '@\t%s\t%s\n' "$ne" "$re"; [ "$ne" = any ] || grep -anE -e "$re" "$J/ln" | cut -d: -f1; done < "$J/rules" > "$J/rh"
    awk -F'\t' -v i="$id" -v f="$fi" -v KS="$J/keys" -v LK="$J/lk" -v LN="$J/ln" 'BEGIN { while ((getline l < KS) > 0) K[++k] = l; while ((getline l < LK) > 0) O[++n] = l; m = 0; while ((getline l < LN) > 0) L[++m] = l }
      $1 == "@" { r++; N[r] = $2; E[r] = $3; if ($2 == "any") open_ = 1; next } { H[$1] = 1; V[O[$1], r] = 1 }
      END { for (a = 1; a <= k; a++) for (b = 1; b <= r; b++) if (N[b] == "must" && !((K[a], b) in V)) print K[a] "\t" i "\t" f " lacks the line " E[b]
        if (!open_) for (a = 1; a <= n; a++) if (!(a in H) && L[a] !~ /^[ \t]*$/) print O[a] "\t" i "\t" f " may not hold the line: " L[a] }' "$J/rh" >> "$J/bad.$1"
  done < "$J/groups"
  # one first line may be that of several messages: a finding stands only when each of them that has lines has one, and the first one is told
  awk -F'\t' 'FILENAME == ARGV[1] { h[$1] = 1; next } FILENAME == ARGV[2] { if ($2 in h) n[$1]++; next } { if (!(($1, $2) in s)) { s[$1, $2] = 1; b[$1]++; if (b[$1] == 1) w[$1] = $2 } L[++z] = $0 } END { for (i = 1; i <= z; i++) { split(L[i], a, "\t"); if (b[a[1]] >= n[a[1]] && a[2] == w[a[1]]) print a[1] "\t" a[2] ": " substr(L[i], length(a[1]) + length(a[2]) + 3) } }' "$J/groups" "$J/ids.$1" "$J/bad.$1" > "$J/b" && mv "$J/b" "$J/bad.$1"; }

# gather <list> <dir>: the files of <list>, `<key> TAB <place> TAB <file> TAB <path>`, laid out as judge reads them; a commit's line is its last
gather() { mkdir -p "$2"; : > "$2/first"; : > "$2/at"; : > "$2/text"; : > "$2/has"
  awk -F'\t' -v D="$2" '{ if ($1 != q) { r++; q = $1; print $1 "\t" $2 > (D "/at"); F = ""; if ($2 == "report") F = $1; if ($2 == "report") sub(/^.*vid-results\//, "", F) }
      n = 0; if ($4 != "-") { print r "\t" $3 > (D "/has"); while ((getline l < $4) > 0) { sub(/\r$/, "", l); if ($2 != "report" && (++n == 1 || ($2 == "commit" && l != ""))) F = l; print r "\t" $3 "\t" l > (D "/text") }; close($4) }
      A[r] = F } END { for (i = 1; i <= r; i++) print A[i] > (D "/first") }' "$1"; }

self() {
  L1=$(head -n 1 "$C"); NB=$(printf '%s\n' "$L1" | sed -n "s/^# $TT \\([0-9][0-9]*\\)\$/\\1/p"); [ -n "$NB" ] || say "CONTRACT.md's first line is not its title with the number: $L1"
  awk -F'\t' -v LT="$LT" -v WR="$WR" -v RD="$RD" 'function bad(w) { print "messages, " ($1 == "" ? "line " NR : $1) ": " w } function in_(v, s) { return index("|" s "|", "|" v "|") > 0 && v !~ /\|/ }
    NR == 1 { if ($0 != "id\twriter\treader\tmodes\tplace\tfirst line\tfound by\twords\tteam\tsince\tuntil") bad("the first line does not name the fields"); next }
    { if (NF != 11) { bad(NF " fields, not 11"); next } for (i = 1; i <= 11; i++) if ($i == "") bad("field " i " is empty")
      if ($1 !~ ("^" LT "-[1-9][0-9]*$")) bad("no id"); if ($1 in I) bad("the id is there twice"); I[$1] = 1
      if (!in_($2, WR)) bad("writer " $2); n = split($3, a, ","); for (i = 1; i <= n; i++) if (!in_(a[i], RD)) bad("reader " a[i])
      if (!in_($4, "both|auto|manual")) bad("modes " $4); n = split($5, a, "+"); for (i = 1; i <= n; i++) if (!in_(a[i], "issue|comment|pull|report|branch|label|commit|file|act")) bad("place " a[i])
      if (!in_($7, "words|pattern|none")) bad("found by " $7); if (($7 == "words") == ($8 == "-")) bad("found by " $7 " with words " $8); if (!in_($9, "must|may|reads|-")) bad("team " $9)
      if ($10 !~ /^[0-9]+$/) bad("since " $10); if ($11 != "-" && ($11 !~ /^[0-9]+$/ || $11 + 0 < $10 + 0)) bad("until " $11); X[$1] = $6; O[++o] = $1 }
    END { for (i = 1; i <= o; i++) { x = X[O[i]]; if (x ~ /^=/ && (!(substr(x, 2) in X) || X[substr(x, 2)] ~ /^(=|-$)/)) print "messages, " O[i] ": " x " names no line with its own expression" } }' "$W/m" >> "$W/bad"
  awk -F'\t' 'function bad(w) { print "lines, line " (FNR - 1) ($1 == "" ? "" : ", " $1) ": " w } function in_(v, s) { return index("|" s "|", "|" v "|") > 0 && v !~ /\|/ }
    FILENAME == ARGV[1] { if (FNR > 1) I[$1] = 1; next } FNR == 1 { if ($0 != "id\tmodes\tfile\tneed\tline") bad("the first line does not name the fields"); next }
    { if (NF != 5) { bad(NF " fields, not 5"); next } if (!($1 in I)) bad("no such message"); if (!in_($2, "both|auto|manual")) bad("modes " $2)
      if (!in_($3, "body|comment|results.txt|grade.txt|sorted.txt|report.txt")) bad("file " $3); if (!in_($4, "must|may|any")) bad("need " $4); if ($5 == "" || ($4 == "any") != ($5 == "-")) bad("need " $4 " with the line " $5) }' "$W/m" "$W/l" >> "$W/bad"
  { awk -F'\t' 'NR > 1 && $6 !~ /^(=|-$)/ { print $1 "\t" $6 }' "$W/m"; awk -F'\t' 'NR > 1 && $5 != "-" { print $1 "\t" $5 }' "$W/l"; } | while IFS=$TAB read -r id re; do grep -E -e "$re" /dev/null > /dev/null 2>&1; [ $? -lt 2 ] || say "$id: grep -E does not take the expression $re"; done
  # the samples: <id>-<words>/, judged in GitHub auto where the message has it, but for <id>-manual-<words>/
  : > "$W/s.auto"; : > "$W/s.manual"; : > "$W/names"
  for d in "$H"/examples/*/; do d=${d%/}; [ -d "$d" ] || continue; n=${d##*/}; id=$(printf '%s\n' "$n" | sed -n "s/^\\($LT-[0-9][0-9]*\\)-..*/\\1/p")
    R=$(awk -F'\t' -v i="$id" 'NR > 1 && $1 == i { p = $5; sub(/[+].*/, "", p); print $4 " " p }' "$W/m"); [ -n "$id" ] && [ -n "$R" ] || { say "the sample $n names no message"; continue; }
    m=${R% *}; p=${R#* }; [ "$m" != both ] || m=auto; case $n in "$id"-manual-*) m=manual ;; esac
    x=$(cat "$d/expect" 2>/dev/null); case $x in ok) ;; 'bad '?*) ;; *) say "the sample $n has no expect, ok or bad and words"; continue ;; esac
    printf '%s\t%s\t%s\t%s\n' "$n" "$id" "$m" "$x" >> "$W/names"
    if [ "$p" = report ]; then f=$(ls -d "$d"/*/ 2>/dev/null | head -n 1); f=${f%/}; [ -n "$f" ] || { say "the sample $n has no report folder"; continue; }
      for t in results.txt grade.txt sorted.txt report.txt; do [ ! -f "$f/$t" ] || printf '%s\treport\t%s\t%s\n' "$n vid-results/${f##*/}" "$t" "$f/$t" >> "$W/s.$m"; done
    else [ -f "$d/message" ] || { say "the sample $n has no message"; continue; }; t=comment; [ "$p" = comment ] || t=body; printf '%s\t%s\t%s\t%s\n' "$n" "$p" "$t" "$d/message" >> "$W/s.$m"; fi; done
  for m in auto manual; do gather "$W/s.$m" "$W/$m"; judge $m "$W/$m"
    awk -F'\t' -v M=$m -v D="$W/$m" 'BEGIN { while ((getline l < (D "/at")) > 0) { split(l, a, "\t"); split(a[1], b, " "); R[b[1]] = ++r; K[r] = a[1] } while ((getline l < (D "/first")) > 0) F[++f] = l
        while ((getline l < (D "/ids." M)) > 0) { split(l, a, "\t"); Y[a[1], a[2]] = 1; Z[a[1]] = Z[a[1]] " " a[2] } while ((getline l < (D "/bad." M)) > 0) { i = index(l, "\t"); q = substr(l, 1, i - 1); B[q] = B[q] substr(l, i + 1) "\n" } }
      $3 == M { q = R[$1]; t = B[q]; if (!((q, $2) in Y)) t = "no form for: " F[q] (Z[q] == "" ? "" : ", which reads as" Z[q]) "\n" t
        if ($4 == "ok") { if (t != "") print "the sample " $1 " is read as wrong: " substr(t, 1, index(t, "\n") - 1) } else if (index(t, substr($4, 5)) == 0) print "the sample " $1 " does not give \"" substr($4, 5) "\": " (t == "" ? "no finding" : substr(t, 1, index(t, "\n") - 1)) }' "$W/names" >> "$W/bad"; done
  awk -F'\t' 'FILENAME == ARGV[1] { if ($4 == "ok") S[$2] = 1; else B[$2] = 1; next } FILENAME == ARGV[2] { if (FNR > 1 && $6 != "-" && !($1 in S)) print $1 ": no sample that is right"; next }
    FNR > 1 { k = $1 "\t" $2 "\t" $3; if (!(k in A)) { A[k] = 0; O[++o] = k } if ($4 == "any") A[k] = 1 } END { for (i = 1; i <= o; i++) { split(O[i], a, "\t"); if (!A[O[i]] && !(a[1] in B)) print a[1] ": no sample that is wrong, and its " a[3] " names every line" } }' "$W/names" "$W/m" "$W/l" >> "$W/bad"
  HN=$(sed -n 's/^Number: \([0-9][0-9]*\), raised$/\1/p' "$H/HISTORY.md" 2>/dev/null | head -n 1); [ "$HN" = "$NB" ] || say "HISTORY.md's newest entry that raised the number says ${HN:-none}, the contract $NB"
  done_; }

words() { case ${1:-} in ''|*'|'*) usage ;; esac; case "|$WS|" in *"|$1|"*) S=$1 ;; *) usage ;; esac; shift; [ $# -gt 0 ] || usage; for d in "$@"; do [ -e "$d" ] || { echo "check.sh: no $d" >&2; exit 2; }; done
  sed -n '/^#/d;/./p' "$H/not-messages" > "$W/not" 2>/dev/null || { echo 'check.sh: no not-messages beside it' >&2; exit 2; }
  find "$@" \( -type d \( -name selftest -o -name vendor -o -name tests -o -name .git \) -prune \) -o -type f ! -name '*.test.*' -print | awk -F'\t' -v N="$W/not" 'BEGIN { while ((getline l < N) > 0) { split(l, a, "\t"); if (a[1] ~ /\/$/) D[a[1]] = 1 } } { for (d in D) if (index("/" $0, "/" d)) next; print }' | sort > "$W/files"
  while IFS= read -r f; do cat "$f"; echo; done < "$W/files" > "$W/all"
  awk -F'\t' -v s="$S" 'NR > 1 && $2 == s && $11 == "-" && $7 == "words" { print $1 "\t" $8 }' "$W/m" > "$W/w"
  while IFS=$TAB read -r id w; do grep -aqF -e "$w" "$W/all" || say "$id: its words are in no file of $S: $w"; done < "$W/w"
  # back: the words that open like a message, each once a line, against the first word of each line of the table
  awk -F'\t' -v N="$W/not" -v L="$W/files" 'function head(t) { sub(/^\^?\(?/, "", t); return match(t, /^(vid|DM|okay|grade): [A-Za-z]+/) ? substr(t, 1, RLENGTH) : "" }
    NR > 1 { K[head($6)] = 1; K[head($8)] = 1 }
    END { while ((getline l < N) > 0) { split(l, a, "\t"); K[a[1]] = 1 }
      while ((getline f < L) > 0) { n = 0; while ((getline t < f) > 0) { n++; b = " "; while (match(t, /(vid|DM|okay|grade): [A-Za-z]+/)) { h = substr(t, RSTART, RLENGTH); if (RSTART > 1) b = substr(t, RSTART - 1, 1); if (b !~ /[A-Za-z0-9_-]/ && !(h in K)) print "no line for: " h ", " f ":" n; b = substr(h, length(h)); t = substr(t, RSTART + RLENGTH) } }; close(f) } }' "$W/m" >> "$W/bad"
  done_; }

posts() { case ${1:-} in auto|manual) MS=$1 ;; both) MS='auto manual' ;; *) usage ;; esac; G=${2:-}; R=${3:-}; [ $# -le 3 ] && [ -d "$G" ] || usage; : > "$W/list"
  for k in issues prs; do pl=issue; wh=issue; [ $k = issues ] || { pl=pull; wh='pull request'; }
    for n in $(ls "$G/$k" 2>/dev/null | sort -n); do d=$G/$k/$n; [ ! -f "$d/body" ] || printf '%s\t%s\tbody\t%s\n' "$wh #$n's body" $pl "$d/body"
      for c in $(ls "$d/comments" 2>/dev/null | sort -n); do printf '%s\tcomment\tcomment\t%s\n' "$wh #$n's comment $c" "$d/comments/$c"; done; done; done >> "$W/list"
  if [ -n "$R" ]; then git -C "$R" for-each-ref --format='%(refname)' refs/heads/vid-results > "$W/refs" 2>/dev/null || { echo "check.sh: no repository at $R" >&2; exit 2; }
    n=0; while IFS= read -r r; do i=${r#refs/heads/vid-results/}; n=$((n + 1)); mkdir -p "$W/r/$n"; git -C "$R" ls-tree --name-only "$r:$i" > "$W/r/$n/.ls" 2>/dev/null < /dev/null || :; any=''
      for t in results.txt grade.txt sorted.txt report.txt; do grep -qxF "$t" "$W/r/$n/.ls" || continue; any=1; git -C "$R" show "$r:$i/$t" > "$W/r/$n/$t" 2>/dev/null < /dev/null; printf 'the branch vid-results/%s\treport\t%s\t%s\n' "$i" "$t" "$W/r/$n/$t"; done
      [ -n "$any" ] || printf 'the branch vid-results/%s\treport\t-\t-\n' "$i"; done < "$W/refs" >> "$W/list"; fi
  gather "$W/list" "$W/p"
  # a first line that looks like a message and has no form of the mode is one more finding
  for m in $MS; do judge $m "$W/p"
    awk -F'\t' 'FILENAME == ARGV[1] { Y[$1] = 1; next } FILENAME == ARGV[2] { P[++p] = $2; next } { n++; if (!(n in Y) && (P[n] == "report" || $0 ~ /^(vid: |[A-Z][A-Z]: |Question|fact: |okay: |close: |grade: |Ticket #|Production|ticket: #)/)) print n "\tno form for: " $0 }' "$W/p/ids.$m" "$W/p/at" "$W/p/first" >> "$W/p/bad.$m"; done
  [ -f "$W/p/bad.auto" ] || { cp "$W/p/bad.manual" "$W/p/bad.auto"; cp "$W/p/ids.manual" "$W/p/ids.auto"; }; [ -f "$W/p/bad.manual" ] || { cp "$W/p/bad.auto" "$W/p/bad.manual"; cp "$W/p/ids.auto" "$W/p/ids.manual"; }
  awk -F'\t' -v LT="$LT" -v D="$W/p" 'function rd(f, B, Q,  l, i, r) { while ((getline l < f) > 0) { i = index(l, "\t"); r = substr(l, 1, i - 1); Q[r]++; B[r, Q[r]] = substr(l, i + 1) } }
    BEGIN { rd(D "/bad.auto", A, NA); rd(D "/bad.manual", M, NM); rd(D "/ids.auto", IA, KA); rd(D "/ids.manual", IM, KM); while ((getline l < (D "/at")) > 0) { split(l, a, "\t"); K[++k] = a[1] }
      for (r = 1; r <= k; r++) { if (NA[r] && NM[r]) for (i = 1; i <= NA[r]; i++) print A[r, i] ", " K[r]
        if (NA[r] && !NM[r]) for (i = 1; i <= KM[r]; i++) S[substr(IM[r, i], 3) + 0] = 1; else for (i = 1; i <= KA[r]; i++) S[substr(IA[r, i], 3) + 0] = 1 }
      for (x in S) if (x + 0 > z) z = x + 0; o = ""; for (i = 1; i <= z; i++) if (i in S) o = o " " LT "-" i; print "posted:" (o == "" ? " none" : o) > (D "/posted") }' < /dev/null >> "$W/bad"
  cat "$W/bad" "$W/p/posted"; [ ! -s "$W/bad" ] || exit 1; exit 0; }

case ${1:-} in self) [ $# -eq 1 ] || usage; self ;; words) shift; words "$@" ;; posts) shift; posts "$@" ;; *) usage ;; esac
