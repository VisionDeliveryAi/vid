#!/bin/sh
# Purpose: ViD's notice that the spec moved under a designed screen. Read-only: it writes nothing, in the project or under
# design/, and changes no design; what to do about a line is the owner's (a design delta round, or a product question).
# The before is PRD.md, INVENTORY.md and design/ at --base (default HEAD); the after the PRD and inventory files given
# (default the working tree's), and the design's after: --design <folder>, standing for design/ (a draft's files over the
# base's design/), less the design/ paths --deleted <file> lists one a line (passed on to checks/inventory.sh looks); without
# --design, the working tree's design/ alone.
# A ratified marker is an `<!-- @screen <ID> state=<S> reqs=<ids> -->` comment in a file under design/ at the base, read as
# design-join.sh and design-delta.sh read them (no state= is `default`). A ROW row's screen/state field is its fifth, read as
# checks/brief.sh quotes screens from it: each comma- or space-separated token holding a `/` after its first character.
# Three things put a screen or state on a line:
#   - a requirement its marker cites by reqs= is added, amended or retired (its effective row's statement fields, the ones
#     before its first labelled field, or its fail-if, by checks/prd.sh --effective, is new, differs, or is gone); the line
#     names the rows whose screen/state field names that marker;
#   - a ROW row whose screen/state field names a ratified marker is added or changed (its text, spaces aside, differs);
#   - a surface row is added for a screen/state no ratified marker draws.
# A screen or state the design's after draws or changes itself (new, its look changed by checks/inventory.sh looks, or no
# longer drawn) gets no line: a design's own landing is not the spec moving under it.
# Prints one line per screen or state, in order:
#   design-follows <screen/state> | rows <ids, in order, comma-separated, or -> | <why; why …>
# and nothing when none. Exit 0; non-zero only when it fails (2: usage or no such base).
# Usage: sh checks/design-follows.sh [--base <commit>] [--prd <file>] [--inventory <file>] [--design <folder> [--deleted <file>]]
#   (at the repository's top)
# serves: both
set -eu
HERE=$(dirname "$0")
usage() { echo 'ViD design-follows: usage — sh checks/design-follows.sh [--base <commit>] [--prd <file>] [--inventory <file>] [--design <folder> [--deleted <file>]]' >&2; exit 2; }
B=HEAD; P=PRD.md; I=INVENTORY.md; D=''; DL=''
while [ $# -gt 0 ]; do case $1 in --base) [ $# -ge 2 ] || usage; B=$2; shift 2 ;; --prd) [ $# -ge 2 ] || usage; P=$2; shift 2 ;;
  --inventory) [ $# -ge 2 ] || usage; I=$2; shift 2 ;; --design) [ $# -ge 2 ] || usage; D=$2; shift 2 ;;
  --deleted) [ $# -ge 2 ] || usage; DL=$2; shift 2 ;; *) usage ;; esac; done
git rev-parse -q --verify "$B^{commit}" > /dev/null 2>&1 || { echo "ViD design-follows: --base $B names no commit" >&2; exit 2; }
W=$(mktemp -d) || exit 1; trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$W"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "design-follows.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
git show "$B:PRD.md" > "$W/prd.old" 2> /dev/null || : > "$W/prd.old"
git show "$B:INVENTORY.md" > "$W/inv.old" 2> /dev/null || : > "$W/inv.old"
if [ -f "$P" ]; then cp "$P" "$W/prd.new"; else : > "$W/prd.new"; fi
if [ -f "$I" ]; then cp "$I" "$W/inv.new"; else : > "$W/inv.new"; fi
mk() { grep -oE '<!--[[:space:]]*@screen[[:space:]]+[^>]*-->' || :; }
# the ratified markers: `<screen>/<state><TAB><reqs, space-separated>`, each file under design/ at the base
git ls-tree -r -z --name-only "$B" -- design/ 2> /dev/null | tr '\0' '\n' | grep -E '\.html?$' > "$W/files" || :
: > "$W/marks"
while IFS= read -r f; do git show "$B:$f" 2> /dev/null | mk >> "$W/marks"; done < "$W/files"
mkm() { awk '{ id = $0; sub(/.*@screen[ \t]+/, "", id); sub(/[^A-Za-z0-9_-].*/, "", id); st = "default"
    if (match($0, /state=[A-Za-z0-9_-]+/)) st = substr($0, RSTART + 6, RLENGTH - 6)
    r = ""; if (match($0, /reqs=[A-Za-z0-9_,-]+/)) { r = substr($0, RSTART + 5, RLENGTH - 5); sub(/-+$/, "", r); gsub(/,/, " ", r) }
    if (id != "") print id "/" st "\t" r }' "$1"; }
mkm "$W/marks" > "$W/m"
# what the design's after draws or changes itself: the markers whose look changed (new ones among them), and those it no longer holds
if [ -n "$D" ]; then
  if [ -n "$DL" ]; then set -- --deleted "$DL"; else set --; fi
  { sh "$HERE/inventory.sh" looks --base "$B" --design "$D" "$@" || exit 1; } > "$W/sup"
  if [ -n "$DL" ] && [ -f "$DL" ]; then cp "$DL" "$W/del"; else : > "$W/del"; fi
  { awk 'FILENAME == ARGV[1] { g[$0] = 1; next } !($0 in g)' "$W/del" "$W/files"; ( cd "$D" 2> /dev/null && find . -type f 2> /dev/null | sed 's|^\./|design/|' | grep -E '\.html?$' ); } | LC_ALL=C sort -u |
    while IFS= read -r f; do if [ -f "$D/${f#design/}" ]; then mk < "$D/${f#design/}"; else git show "$B:$f" 2> /dev/null | mk; fi; done > "$W/am"
else
  { sh "$HERE/inventory.sh" looks --base "$B" || exit 1; } > "$W/sup"
  { [ ! -d design ] || find design -type f 2> /dev/null | grep -E '\.html?$'; } | while IFS= read -r f; do mk < "$f"; done > "$W/am"
fi
mkm "$W/am" | cut -f1 > "$W/after"
awk 'FILENAME == ARGV[1] { a[$0] = 1; next } { split($0, x, "\t"); if (!(x[1] in a)) print x[1] }' "$W/after" "$W/m" >> "$W/sup"
# the requirements that moved: `<id><TAB>added|amended|retired`, by their effective rows (statement fields and fail-if)
PS=$HERE/prd.sh
eff() { { sh "$PS" --effective "$1" 2> /dev/null || :; } | awk -F'|' '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function out() { if (cur != "") { gsub(/[ \t\n]+/, " ", blk); print cur "\t" trim(blk) } cur = "" }
  /^#+ / { out(); if (match($0, /REQ-[0-9]+/)) { cur = substr($0, RSTART, RLENGTH); blk = "" } next }
  cur != "" { blk = blk " " $0; next }
  { k = trim($1); if (k !~ /^[A-Z]+-[0-9]+$/) next; v = ""; lab = 0
    for (i = 2; i <= NF; i++) { f = trim($i); if (f ~ /^(fail-if|table):/) v = v " | " f; else if (!lab) { if (f ~ /^[a-z][a-z-]*:/) lab = 1; else v = v " | " f } }
    gsub(/[ \t]+/, " ", v); print k "\t" v }
  END { out() }'; }
eff "$W/prd.old" > "$W/f.old"; eff "$W/prd.new" > "$W/f.new"
awk -F'\t' 'FILENAME == ARGV[1] { o[$1] = $2; next } { n[$1] = 1; if (!($1 in o)) print $1 "\tadded"; else if (o[$1] != $2) print $1 "\tamended" }
  END { for (k in o) if (!(k in n)) print k "\tretired" }' "$W/f.old" "$W/f.new" > "$W/reqs"
blk() { sed -n '/^```vid-inventory/,/^```$/p' "$1" | sed '1d;$d'; }
blk "$W/inv.old" > "$W/old"; blk "$W/inv.new" > "$W/new"
awk -F'|' -v OLD="$W/old" -v M="$W/m" -v RQ="$W/reqs" -v SU="$W/sup" '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function norm(l) { gsub(/[ \t]+/, " ", l); return trim(l) }
  # marks(field, out): the screen/state tokens of a screen/state field, as checks/brief.sh splits it
  function marks(x, out,   a, n, k, c) { x = trim(x); n = split(x, a, /[ ,]+/); c = 0; for (k = 1; k <= n; k++) if (index(a[k], "/") > 1) out[++c] = a[k]; return c }
  function add(s, row, why) { if (s in SUP) return; if (!(s in S)) { S[s] = 1; ord[++ns] = s }
    if (row != "" && !index(" " RW[s] " ", " " row " ")) RW[s] = RW[s] (RW[s] == "" ? "" : " ") row
    if (why != "" && !index("; " WY[s] "; ", "; " why "; ")) WY[s] = WY[s] (WY[s] == "" ? "" : "; ") why }
  BEGIN { while ((getline l < M) > 0) { split(l, a, "\t"); RAT[a[1]] = 1; CI[a[1]] = CI[a[1]] " " a[2] }
    while ((getline l < RQ) > 0) { split(l, a, "\t"); CH[a[1]] = a[2] }
    while ((getline l < SU) > 0) SUP[l] = 1
    while ((getline l < OLD) > 0) { split(l, a, "|"); k = trim(a[1]); if (k ~ /^ROW-[0-9]/ && !(k in O)) { O[k] = norm(l); OM[k] = a[5] } } }
  { k = trim($1) } k !~ /^ROW-[0-9]/ || (k in seen) { next }
  { seen[k] = 1; how = (k in O) ? ((O[k] != norm($0)) ? "changed" : "") : "added"
    split("", t); n = marks($5, t)
    for (j = 1; j <= n; j++) { HAS[t[j]] = HAS[t[j]] " " k
      if (how != "" && (t[j] in RAT)) add(t[j], k, "row " k " " how) }
    if (how == "added" && trim($2) == "surface") { if (!n) { t[1] = trim($3); n = 1 }
      for (j = 1; j <= n; j++) if (!(t[j] in RAT)) add(t[j], k, "surface row " k " added, no marker draws it") } }
  END { for (k in O) if (!(k in seen)) { split("", t); n = marks(OM[k], t); for (j = 1; j <= n; j++) HAS[t[j]] = HAS[t[j]] " " k }
    for (s in RAT) { c = split(CI[s], r, " "); for (j = 1; j <= c; j++) if (r[j] in CH) {
        add(s, "", "requirement " r[j] " " CH[r[j]]); if (!(s in S)) continue; m = split(HAS[s], h, " "); for (q = 1; q <= m; q++) add(s, h[q], "") } }
    for (i = 1; i <= ns; i++) print ord[i] "\t" (RW[ord[i]] == "" ? "-" : RW[ord[i]]) "\t" WY[ord[i]] }' "$W/new" | LC_ALL=C sort -t "$(printf '\t')" -k1,1 |
  awk -F'\t' '{ n = split($2, a, " "); for (i = 2; i <= n; i++) { v = a[i]; for (j = i - 1; j >= 1 && a[j] > v; j--) a[j + 1] = a[j]; a[j + 1] = v }
    o = ""; for (i = 1; i <= n; i++) o = o (i > 1 ? "," : "") a[i]; print "design-follows " $1 " | rows " o " | " $3 }'
exit 0
