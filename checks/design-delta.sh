#!/bin/sh
# Purpose: ViD's check and merge of a design delta (BL-B3 R7): new or changed screens and states drawn after the design is
# ratified, judged by the same court as the first design. <folder> is the delta's working folder,
# .vid/design-delta/<YYYY-MM-DD>-<slug>/, holding DESIGN-DELTA-BRIEF.md (its own ```vid-design-manifest block, the delta's rows
# alone, and a ```vid-design-delta block: `replaces | <screen>/<state> | <ROW-id>[,…]` or `… | none`, `widens | <ROW-id> |
# <screen>/<state>[,…]`, or the single line `none`) and pack/, the returned files. The ratified side is the working tree's
# DESIGN-BRIEF.md and its pack (design/screens/, else design/, as design-join.sh picks it).
# The delta's own checks, for both subcommands, every refusal printed before the exit: (1) a ratified design and a whole delta
# folder exist; (2) the delta's rows are unique, each ratified state it draws again is named by a replaces line, whose ids are
# exactly that state's surface rows in INVENTORY.md (none exactly when it has none), a widens line names a known row and the
# delta's own states, and INVENTORY.md does not yet cite `design delta <name>)` — INVENTORY.md as HEAD holds it (the working
# tree's without a commit), since in ticket mode the rows the delta brings are written in the tree before merge; (3) rule 7: a ratified screen comes back under
# its own file name, its head (the text before its first marker) byte-identical, and every state no replaces line names
# present with the same text (trailing whitespace and closing tags aside); (4) rule 8: no other file, unless identical to the
# ratified one; (5) index.json returned, of the same layout, when the ratified pack has one.
# `check` then builds the merged result in a scratch folder (the ratified manifest with each replaced row swapped in place and
# the new rows at the block's end; the ratified pack with the returned screen files over it; the index merged) and runs
# design-join.sh on it, its lines as they come; exit the join's. It writes nothing in the project. `merge` first stops,
# on a line of its own and not as a refusal (the session's to fix, not the delta's), without a commit or while design/ or
# DESIGN-BRIEF.md differs from HEAD; then checks, then writes the returned screen files, the merged index.json and
# DESIGN-BRIEF.md's merged block (every other byte as it was), and prints `merged: <f> files, <r> rows replaced, <a> rows added`
# and the join's clean line. File names with spaces are read and written whole.
# Usage: sh checks/design-delta.sh check|merge <folder>   (at the repository's top; exit 1 refused, 2 usage)
# serves: both (BL-B3 R7)
set -eu
_vidwsl=${0%/*}/lib/wsl.sh; [ ! -f "$_vidwsl" ] || . "$_vidwsl"
IFS='
'
TAB=$(printf '\t')
HERE=$(dirname "$0")
usage() { echo 'usage: sh checks/design-delta.sh check|merge <folder>' >&2; exit 2; }
[ $# -eq 2 ] || usage
CMD=$1; F=${2%/}
case $CMD in check|merge) ;; *) usage ;; esac
[ -d "$F" ] || { echo "ViD design-delta: '$F' is not a folder." >&2; usage; }
NAME=${F##*/}
BRIEF=DESIGN-BRIEF.md
if [ -d design/screens ]; then PACK=design/screens; else PACK=design; fi
DB=$F/DESIGN-DELTA-BRIEF.md; DP=$F/pack
W=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$W"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "design-delta.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
REF=0
refuse() { echo "refused: $*"; REF=$((REF + 1)); }
stop() {
  echo "ViD design-delta: $REF refusal(s) — the delta goes back to whoever draws it; nothing is written." >&2
  exit 1
}
# block <file> <name>: the rows of the file's first ```<name> block, blank and # lines left out
block() { [ -f "$1" ] || return 0; awk -v b="$2" 'm == 0 && index($0, "```" b) == 1 { m = 1; next } m == 1 && /^```[ \t]*$/ { exit }
  m == 1 && $0 !~ /^[ \t]*(#|$)/ { print }' "$1"; }
hasblock() { [ -f "$1" ] && awk -v b="$2" 'index($0, "```" b) == 1 { f = 1 } END { exit !f }' "$1"; }
# rows: manifest rows as "<screen>/<state><TAB><the row as written>"
rows() { awk -F'|' '{ a = $1; b = $2; gsub(/^[ \t]+|[ \t]+$/, "", a); gsub(/^[ \t]+|[ \t]+$/, "", b); if (a != "") print a "/" b "\t" $0 }'; }
# markers <file>: its @screen markers as <screen>/<state>, the way design-join.sh reads them
markers() { grep -oE '<!--[[:space:]]*@screen[[:space:]]+[^>]*-->' "$1" 2>/dev/null | awk '{ id = $0; sub(/.*@screen[ \t]+/, "", id)
  sub(/[^A-Za-z0-9_-].*/, "", id); st = "default"; if (match($0, /state=[A-Za-z0-9_-]+/)) st = substr($0, RSTART + 6, RLENGTH - 6); print id "/" st }' || true; }
trim() { printf '%s' "$1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'; }

# --- merge: design/ and DESIGN-BRIEF.md as HEAD holds them, first ---
if [ "$CMD" = merge ]; then
  # BL-B3 R7: these two are the session's to fix, not the delta's — their own line, exit 1, never a refusal of the delta
  git rev-parse -q --verify HEAD > /dev/null 2>&1 || { echo 'ViD design-delta: merge needs a git repository with a commit — design/ and DESIGN-BRIEF.md are compared with HEAD.' >&2; exit 1; }
  DIRTY=$( { git diff --name-only HEAD -- design "$BRIEF" 2>/dev/null; git ls-files --others --exclude-standard -- design/ 2>/dev/null; } | sort -u)
  if [ -n "$DIRTY" ]; then
    { echo 'ViD design-delta: design/ or DESIGN-BRIEF.md differs from HEAD — put them back first:'
      printf '%s\n' "$DIRTY" | sed 's/^/    /'; } >&2
    exit 1
  fi
fi

# --- (1) a ratified design and a whole delta folder ---
RMAN=$(block "$BRIEF" vid-design-manifest)
[ -n "$RMAN" ] || refuse "DESIGN-BRIEF.md has no vid-design-manifest block with rows — a design delta runs only once a design is ratified (the first design is /vid design's sections 1 to 4)"
: > "$W/rmk"
for f in "$PACK"/*.html; do
  [ -f "$f" ] || continue
  for m in $(markers "$f"); do printf '%s\t%s\n' "$m" "${f##*/}" >> "$W/rmk"; done
done
[ -s "$W/rmk" ] || refuse "the ratified pack $PACK/ holds no @screen marker — a design delta runs only once a design is ratified"
if [ ! -f "$DB" ]; then refuse "$DB is missing — the delta's brief"
else
  [ -n "$(block "$DB" vid-design-manifest)" ] || refuse "the delta brief's vid-design-manifest block holds no row — one row per new or changed screen and state, each with pins:"
  if ! hasblock "$DB" vid-design-delta; then refuse 'the delta brief has no vid-design-delta block — one line per ratified row the delta touches, or the single line none'
  elif [ -z "$(block "$DB" vid-design-delta)" ]; then refuse 'the delta brief'"'"'s vid-design-delta block is empty — write none when the delta touches no ratified row'
  fi
fi
NH=0; for f in "$DP"/*.html; do [ -f "$f" ] && NH=$((NH + 1)); done
[ "$NH" -gt 0 ] || refuse "$DP/ holds no .html file — the changed and new screen files go there"
[ "$REF" -eq 0 ] || stop

# --- (2) the rows, the replaces and widens lines ---
printf '%s\n' "$RMAN" | rows > "$W/rrows"
block "$DB" vid-design-manifest | rows > "$W/drows"
for k in $(cut -f1 "$W/drows" | sort | uniq -d); do refuse "two delta manifest rows for $k — one row per screen and state"; done
# INVENTORY.md as HEAD holds it (BL-B3 R7): the rows R4 writes in the tree before merge (the re-pinned rows, a replaces | none
# state's new surface rows) are the delta's own, never what it is checked against
INVF=$W/inventory.md
if git rev-parse -q --verify HEAD > /dev/null 2>&1 && git cat-file -e HEAD:./INVENTORY.md 2> /dev/null; then git show HEAD:./INVENTORY.md > "$INVF"
elif [ -f INVENTORY.md ]; then cp INVENTORY.md "$INVF"
else : > "$INVF"; fi
block "$INVF" vid-inventory | awk -F'|' '{ for (i = 1; i <= 5; i++) gsub(/^[ \t]+|[ \t]+$/, "", $i); if ($1 != "") print $1 "\t" $2 "\t" $5 }' > "$W/inv"
: > "$W/rep"; : > "$W/repk"
DL=$(block "$DB" vid-design-delta)
NL=$(printf '%s\n' "$DL" | grep -c . || true)
for l in $DL; do
  kind=$(trim "$(printf '%s' "$l" | cut -d'|' -f1)")
  if [ "$kind" = none ]; then
    [ "$NL" -eq 1 ] || refuse 'the vid-design-delta block holds none beside other lines — none stands alone, when the delta touches no ratified row'
    continue
  fi
  tgt=$(trim "$(printf '%s' "$l" | cut -d'|' -f2 -s)"); ids=$(trim "$(printf '%s' "$l" | cut -d'|' -f3- -s)")
  case $kind in
    replaces)
      if grep -qxF "$tgt" "$W/repk"; then refuse "replaces $tgt: named twice — one replaces line per screen and state"; continue; fi
      printf '%s\n' "$tgt" >> "$W/repk"
      cut -f1 "$W/rrows" | grep -qxF "$tgt" || refuse "replaces $tgt: the ratified manifest has no row for it — a replaces line names a screen and state both manifests hold; a new state needs none"
      cut -f1 "$W/drows" | grep -qxF "$tgt" || refuse "replaces $tgt: the delta manifest has no row for it — the delta's row for that screen and state is what replaces the ratified one"
      want=$(awk -F'\t' -v t="$tgt" '$2 == "surface" && $3 == t { print $1 }' "$W/inv" | sort -u)
      wantc=$(printf '%s\n' "$want" | grep . | paste -sd, - || true)
      if [ "$ids" = none ]; then
        [ -z "$want" ] || refuse "replaces $tgt: none, but $tgt has surface rows $wantc — name exactly those"
      else
        got=$(printf '%s\n' "$ids" | tr ',' '\n' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | grep . | sort -u || true)
        [ -n "$got" ] || refuse "replaces $tgt: no ids — name its surface rows, or none when it has none"
        for r in $want; do printf '%s\n' "$got" | grep -qxF "$r" || refuse "replaces $tgt: $r missing — the surface rows of $tgt are $wantc"; done
        for r in $got; do printf '%s\n' "$want" | grep -qxF "$r" || refuse "replaces $tgt: $r is not a surface row of $tgt — name exactly its surface rows: ${wantc:-none}"; done
      fi ;;
    widens)
      cut -f1 "$W/inv" | grep -qxF "$tgt" || refuse "widens $tgt: no such row in INVENTORY.md's vid-inventory block"
      [ -n "$ids" ] || refuse "widens $tgt: no state — name the delta states its reach now takes"
      for s in $(printf '%s\n' "$ids" | tr ',' '\n' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | grep . || true); do
        cut -f1 "$W/drows" | grep -qxF "$s" || refuse "widens $tgt: $s is not a delta manifest row"
      done ;;
    *) refuse "vid-design-delta line \"$l\": write replaces | <screen>/<state> | <ROW-ids, or none>, widens | <ROW-id> | <screen>/<state>[,…], or the single line none" ;;
  esac
done
for k in $(cut -f1 "$W/drows" | sort -u); do
  cut -f1 "$W/rrows" | grep -qxF "$k" || continue
  grep -qxF "$k" "$W/repk" || refuse "$k is in the ratified manifest and no replaces line names it — add replaces | $k | <its surface rows, or none>"
done
if grep -qF "design delta $NAME)" "$INVF"; then
  refuse "INVENTORY.md already cites \"design delta $NAME)\" — name the folder <YYYY-MM-DD>-<slug>, a name no earlier delta used"
fi

# --- (3) rule 7: a ratified screen comes back whole, under its own name ---
for f in "$DP"/*.html; do
  [ -f "$f" ] || continue
  b=${f##*/}
  for m in $(markers "$f" | sort -u); do
    for o in $(awk -F'\t' -v m="$m" -v b="$b" '$1 == m && $2 != b { print $2 }' "$W/rmk" | sort -u); do
      refuse "$b holds $m, which the ratified pack draws in \"$o\" — rule 7: a ratified screen comes back under its own file name"
    done
  done
  [ -f "$PACK/$b" ] || continue
  out=$(DDREP=$(cat "$W/repk") awk -v rf="$PACK/$b" -v df="$f" -v name="$b" '
    function load(p,   s, l) { s = ""; while ((getline l < p) > 0) s = s l "\n"; close(p); return s }
    function key(t,   id, st) { id = t; sub(/^<!--[ \t]*@screen[ \t]+/, "", id); sub(/[^A-Za-z0-9_-].*/, "", id)
      st = "default"; if (match(t, /state=[A-Za-z0-9_-]+/)) st = substr(t, RSTART + 6, RLENGTH - 6); return id "/" st }
    function secs(s, K, X,   n, mt, t, sec, k) {
      if (!match(s, RE)) { HEAD = s; return 0 }
      HEAD = substr(s, 1, RSTART - 1); s = substr(s, RSTART); n = 0
      while (length(s)) {
        match(s, RE); mt = substr(s, 1, RLENGTH); t = substr(s, RLENGTH + 1)
        if (match(t, RE)) { sec = mt substr(t, 1, RSTART - 1); s = substr(t, RSTART) } else { sec = s; s = "" }
        k = key(mt); if (!(k in X)) { K[++n] = k; X[k] = sec } }
      return n }
    function norm(t) { while (1) { if (match(t, /[ \t\r\n]+$/)) { t = substr(t, 1, RSTART - 1); continue }
      if (match(t, /<\/[^<>]*>$/)) { t = substr(t, 1, RSTART - 1); continue } break } return t }
    function firstdiff(a, b,   A, B, na, nb, i) { na = split(a, A, "\n"); nb = split(b, B, "\n")
      for (i = 1; i <= na || i <= nb; i++) if (i > na || i > nb || A[i] != B[i]) { LINE = (i <= na ? A[i] : "(the state ends here)"); return i } return 0 }
    BEGIN { RE = "<!--[ \t]*@screen[ \t]+[A-Za-z0-9_-]+[^>\n]*-->"
      nr = split(ENVIRON["DDREP"], RR, "\n"); for (i = 1; i <= nr; i++) REP[RR[i]] = 1
      rn = secs(load(rf), RK, RX); rh = HEAD; secs(load(df), DK, DX); dh = HEAD
      if (rh != dh) { i = firstdiff(rh, dh); print "refused: " name ": the text before its first marker differs from the ratified file'"'"'s at line " i " — rule 7: the head, its styles and links, comes back exactly as it is" }
      for (j = 1; j <= rn; j++) { k = RK[j]; if (k in REP) continue
        if (!(k in DX)) { print "refused: " name ": " k " is missing — rule 7: every state the delta does not replace comes back exactly as it is"; continue }
        a = norm(RX[k]); b = norm(DX[k])
        if (a != b) { i = firstdiff(a, b); if (length(LINE) > 72) LINE = substr(LINE, 1, 69) "..."
          print "refused: " name ": " k " differs from the ratified state at its line " i " (ratified: " LINE ") — rule 7: copy every state the delta does not replace exactly as it is" } } }')
  if [ -n "$out" ]; then printf '%s\n' "$out"; REF=$((REF + $(printf '%s\n' "$out" | grep -c .))); fi
done

# --- (4) rule 8: screen files and index.json only ---
for f in "$DP"/*; do
  [ -e "$f" ] || continue
  b=${f##*/}
  case $b in *.html|index.json) [ -f "$f" ] && continue ;; esac
  if [ -d "$f" ]; then refuse "pack/$b is a folder — rule 8: return the changed and new screen files only"
  elif [ -f "$PACK/$b" ] && cmp -s "$f" "$PACK/$b"; then :
  elif [ -f "$PACK/$b" ]; then refuse "$b differs from the ratified pack's — rule 8: return no token, script or other file (a token change is a full design round)"
  else refuse "$b is not a screen file — rule 8: return the changed and new screen files and index.json only"
  fi
done

# --- (5) index.json ---
if [ -f "$PACK/index.json" ]; then
  if [ ! -f "$DP/index.json" ]; then refuse "the ratified pack has index.json and the delta's pack/ has none — rule 8: return index.json listing the changed and new files"
  else
    rl=$(sh "$HERE/design-join.sh" --index "$PACK" | sed -n 's/^layout //p' | head -n 1)
    dl=$(sh "$HERE/design-join.sh" --index "$DP" | sed -n 's/^layout //p' | head -n 1)
    [ "$rl" = "$dl" ] || refuse "pack/index.json declares layout \"$dl\", the ratified index \"$rl\" — the same layout"
  fi
elif [ -f "$DP/index.json" ]; then
  echo 'note: the ratified pack has no index.json; the returned one is ignored'
fi
[ "$REF" -eq 0 ] || stop

# --- the merged result, in a scratch folder ---
awk -F'\t' 'NR == FNR { R[$1] = 1; next } ($1 in R) { print }' "$W/repk" "$W/drows" > "$W/swap"
awk -F'\t' 'NR == FNR { R[$1] = 1; next } !($1 in R) { sub(/^[^\t]*\t/, ""); print }' "$W/rrows" "$W/drows" > "$W/new"
NREP=$(grep -c . "$W/swap" || true); NNEW=$(grep -c . "$W/new" || true)
M=$W/m; mkdir -p "$M/pack"
DDSWAP=$W/swap DDNEW=$W/new awk '
  BEGIN { while ((getline l < ENVIRON["DDSWAP"]) > 0) { i = index(l, "\t"); S[substr(l, 1, i - 1)] = substr(l, i + 1) }
          while ((getline l < ENVIRON["DDNEW"]) > 0) N[++nn] = l }
  m == 0 && index($0, "```vid-design-manifest") == 1 { m = 1; print; next }
  m == 1 && /^```[ \t]*$/ { for (i = 1; i <= nn; i++) print N[i]; m = 2; print; next }
  m == 1 && $0 !~ /^[ \t]*(#|$)/ { split($0, f, "|"); a = f[1]; b = f[2]; gsub(/^[ \t]+|[ \t]+$/, "", a); gsub(/^[ \t]+|[ \t]+$/, "", b)
    if ((a "/" b) in S) { print S[a "/" b]; next } }
  { print }' "$BRIEF" > "$M/DESIGN-BRIEF.md"
# every byte outside the block as it was (BL-B3 R7): a brief without a final newline gets none
if [ -n "$(tail -c 1 "$BRIEF")" ]; then _mb=$(cat "$M/DESIGN-BRIEF.md"); printf '%s' "$_mb" > "$M/DESIGN-BRIEF.md"; fi
[ ! -f DESIGN-AMENDMENT-BRIEF.md ] || cp DESIGN-AMENDMENT-BRIEF.md "$M/DESIGN-AMENDMENT-BRIEF.md"
# links dereferenced (BL-B3 R7): a returned file copied over a linked canvas must never write through it into the project
cp -RL "$PACK/." "$M/pack/"
NF=0
for f in "$DP"/*.html; do [ -f "$f" ] || continue; cp "$f" "$M/pack/${f##*/}"; NF=$((NF + 1)); printf '%s\n' "${f##*/}" >> "$W/ret"; done
if [ -f "$PACK/index.json" ]; then
  sh "$HERE/design-join.sh" --index "$PACK" > "$W/ri"
  sh "$HERE/design-join.sh" --index "$DP" > "$W/di"
  DDRI=$W/ri DDDI=$W/di DDRET=$W/ret awk '
    function q(s,   o, i, c) { o = ""; for (i = 1; i <= length(s); i++) { c = substr(s, i, 1); if (c == "\\" || c == "\"") o = o "\\"; o = o c } return "\"" o "\"" }
    function add(sc, fl, SET, ORD, LST) { if (!(sc in SET)) { SET[sc] = 1; ORD[++ORD[0]] = sc; LST[sc] = "" } LST[sc] = LST[sc] (LST[sc] == "" ? "" : ", ") q(fl) }
    function comp(l,   k) { l = substr(l, 11); k = index(l, " "); SC = substr(l, 1, k - 1); FL = substr(l, k + 1) }
    function scr(sc, SET, ORD, LST) { if (!(sc in SET)) { SET[sc] = 1; ORD[++ORD[0]] = sc; LST[sc] = "" } }
    BEGIN { RO[0] = 0; DO[0] = 0
      while ((getline l < ENVIRON["DDRI"]) > 0) {
        if (l ~ /^layout /) LAY = substr(l, 8)
        else if (l ~ /^file /) { F[++nf] = substr(l, 6); HAS[F[nf]] = 1 }
        else if (l ~ /^screen /) scr(substr(l, 8), RSET, RO, RC)
        else if (l ~ /^component /) { comp(l); add(SC, FL, RSET, RO, RC) } }
      # a screen the delta index names takes its list, an explicitly empty one too
      while ((getline l < ENVIRON["DDDI"]) > 0) { if (l ~ /^screen /) scr(substr(l, 8), DSET, DO, DC); else if (l ~ /^component /) { comp(l); add(SC, FL, DSET, DO, DC) } }
      while ((getline l < ENVIRON["DDRET"]) > 0) if (!(l in HAS)) { F[++nf] = l; HAS[l] = 1 }
      printf "{\n"; if (LAY != "") printf "  \"layout\": %s,\n", q(LAY)
      printf "  \"files\": ["; for (i = 1; i <= nf; i++) printf "%s%s", (i > 1 ? ", " : ""), q(F[i]); printf "],\n"
      printf "  \"components\": {"; n = 0
      for (i = 1; i <= RO[0]; i++) { sc = RO[i]; printf "%s%s: [%s]", (n++ ? ", " : ""), q(sc), ((sc in DSET) ? DC[sc] : RC[sc]) }
      for (i = 1; i <= DO[0]; i++) { sc = DO[i]; if (!(sc in RSET)) printf "%s%s: [%s]", (n++ ? ", " : ""), q(sc), DC[sc] }
      printf "}\n}\n" }' > "$M/pack/index.json"
fi

# --- the join on the merged result ---
if [ "$CMD" = check ]; then
  JR=0; sh "$HERE/design-join.sh" "$M/DESIGN-BRIEF.md" "$M/pack" || JR=$?
  exit "$JR"
fi
JR=0; sh "$HERE/design-join.sh" "$M/DESIGN-BRIEF.md" "$M/pack" > "$W/join" 2>&1 || JR=$?
if [ "$JR" -ne 0 ]; then cat "$W/join"; echo 'ViD design-delta: the merged design is refused by the join — nothing is written.' >&2; exit "$JR"; fi

# --- merge: write it ---
for b in $(cat "$W/ret"); do cp "$DP/$b" "$PACK/$b"; done
[ ! -f "$PACK/index.json" ] || cp "$M/pack/index.json" "$PACK/index.json"
cp "$M/DESIGN-BRIEF.md" "$BRIEF"
echo "merged: $NF files, $NREP rows replaced, $NNEW rows added"
JR=0; sh "$HERE/design-join.sh" > "$W/join" 2>&1 || JR=$?
if [ "$JR" -ne 0 ]; then cat "$W/join"; echo 'ViD design-delta: the join on the tree refused the merged design — put design/ and DESIGN-BRIEF.md back (git checkout) and look at the lines above.' >&2; exit "$JR"; fi
grep '^ViD design-join: clean' "$W/join"
exit 0
