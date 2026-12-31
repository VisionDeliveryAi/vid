# Purpose: `readings.sh brief <pass> …`, a part of readings.sh: it writes the briefs of one pass's readers (docs/specs/REQUIRED-STEPS-SPEC.md, rules 2 and 3).
# A brief hands over files to be read whole, each at most $FMAX bytes and cut between lines; a longer line has a file of its own: the pass's own text, the documents, and its part. In a part a
# requirement stands before its tests or ideas, with the words of the drawings and the tests they are held against. All of it is at most $LIMIT bytes where a pass is shared out: a part ends where
# the next test comes from another requirement, and a part over the limit is one requirement's tests alone. The reader of the documents among themselves is not shared out.
# serves: both
[ -n "$HAVE" ] || stop "the readers' instructions are in the plugin: run $CALL lens --brief $*"
names() { passes | awk -F'\t' '$2 != "-" && !($1 in S) { S[$1] = 1; printf "%s ", $1 }'; }
[ $# -gt 0 ] || stop "brief takes a pass: $(names)"
BP=$1; shift; BR=''; BIN=''; BW=''; EX=''
while [ $# -gt 0 ]; do case $1 in
  --round) BR=${2:-}; case $BR in ''|*[!0-9]*|0) stop '--round takes a number' ;; esac; shift 2 ;;
  --in) BIN=${2:-}; [ -n "$BIN" ] && [ -f "$BIN/INVENTORY.md" ] || stop "no plan in '$BIN'"; BIN=$(cd "$BIN" && pwd -P); shift 2 ;;
  --whole) BW=1; shift ;;
  -*) stop "unknown word '$1' — brief <pass> [--round <n>] [--in <folder>] [--whole] [\"<expert>\" …]" ;;
  *) EX="$EX$1
"; shift ;; esac; done
# the place: of a pass that is due twice the first, until that one is done and what the second reads is there
P=$(passes | awk -F'\t' -v p="$BP" '$1 == p && $2 != "-" { print $2; exit }'); [ -n "$P" ] || stop "no reading '$BP': $(names)"
SK=$(passes | awk -F'\t' -v p="$BP" '$1 == p { print $6; exit }'); PF=$S/$SK/passes/$BP.md; [ -f "$PF" ] || stop "its text is not there: $PF"
MIN=$(passes | awk -F'\t' -v p="$BP" '$1 == p { print $4; exit }')
[ "$MIN" = 1 ] || [ -n "$EX" ] || stop "$BP takes the experts, one a reader, at least $MIN in all: lens --brief $BP \"<an expert this product needs>\" …"
[ "$MIN" != 1 ] || [ -z "$EX" ] || stop "$BP takes no words of yours: what its reader is told is its pass's text and the documents"
[ "$BP$NEW" != contract-lens1 ] || grep -q '[^[:space:]]' "$RD/for-$BP.md" 2> /dev/null || stop "$BP's readers are told what kind of product this is: write the genus statement, in a sentence or two and nothing of yours beside it, to $RD/for-$BP.md, and call again"
[ -z "$BIN" ] || [ "$BP" = counterexample-lens ] || stop '--in is for counterexample-lens, the new tests of a plan'
work; AD=0; PN=$(_n "$P")
case $BP in whole-set-review) P2=consolidation; ! [ -f INVENTORY.md ] || PN=0 ;; final-review) P2=end; [ ! -f STAGES.md ] || PN=0 ;; esac
if [ "$PN" = 0 ]; then PN=$(_n "$P"); if { [ "$P" = pause-3 ] && adopted; } || [ "$NEW" = 0 ] || [ -z "$(due "$BP" || echo x)" ]; then P=$P2; PN=$(_n "$P"); fi; fi

# what is due, and the round
_r=0; if [ -n "$BIN" ]; then due "$BP" "$BIN"; else due "$BP"; fi > "$W/due" || _r=$?; [ "$_r" -le 1 ] || stop 'could not run: its own script failed (the error above)'
if [ -n "$BIN" ]; then grep -qx -- - "$W/due" && stop 'read the list itself first: lens --brief counterexample-lens'; awk -F'\t' -v f="$BIN" '$3 == f' "$W/due" > "$W/d2"; mv "$W/d2" "$W/due"; fi
FULL=''; if [ -n "$BW" ] || grep -qx -- - "$W/due"; then FULL=1; fi
if [ -z "$FULL" ] && [ ! -s "$W/due" ] && { [ -z "$BR" ] || [ "$BP" = counterexample-lens ]; }; then [ ! -s "$W/past" ] || { echo "ViD readings: nothing is left to read for $BP: each report is in. $(cat "$W/past")"; exit 0; }
  echo "ViD readings: nothing is left to read for $BP: each report is in, and nothing changed since. After a repair of what it found: lens --brief $BP --round <n>."; exit 0; fi
[ -n "$BR" ] || BR=$(awk -F'\t' '$2 + 0 > m { m = $2 } END { print m + 1 }' "$W/due")
SECOND=''; if [ "$BP" = choice-reader ] && { [ "$BR" -gt 1 ] || grep -qx 'OVERVIEW.md' "$W/due"; }; then
  [ -f OVERVIEW.md ] || stop 'the second return needs OVERVIEW.md, and it is not written yet'
  ! grep -qx -- - "$W/due" || stop 'the first return comes first, blind: lens --brief choice-reader'; SECOND=1; [ "$BR" -gt 1 ] || BR=2
fi

# the folder of this brief, and the documents
mkdir -p "$RD" .vid/reviews; _d=$(date +%Y-%m-%d); k=1; while [ -n "$(find .vid/reviews -name "$BP-$_d-$k-*" | sed -n 1p)" ] || ! mkdir "$RD/$BP-$_d-$k" 2> /dev/null; do k=$((k + 1)); [ "$k" -lt 1000 ] || stop "cannot make a folder in $RD"; done; mkdir "$RD/$BP-$_d-$k/whole"
N=$BP-$_d-$k; B=$RD/$N; HERE=$(pwd -P); : > "$W/docs"; : > "$W/look"; NP=0; : > "$W/pf"; : > "$W/items"; : > "$W/words"; TESTS=0; FR=0; TWO=''; SINCE=''
# doc <name> <what it is>: a document given in full, from standard input, cut into <name>-1 … where it is long; an empty one is not given. look <path> <what it is>: to be opened where needed
doc() { cat > "$W/doc"; [ -s "$W/doc" ] || return 0; [ ! -f "$B/whole/$1" ] || return 0
  cp "$W/doc" "$B/whole/$1"; D1="$1	$2" B=$B FM=$FMAX LC_ALL=C awk 'function name() { return (n == 1 && !more) ? s e : s "-" n e }
    BEGIN { split(ENVIRON["D1"], d, "\t"); e = d[1]; sub(/^.*[.]/, ".", e); s = substr(d[1], 1, length(d[1]) - length(e)); FM = ENVIRON["FM"]; n = 1 } { L[NR] = $0; all += length($0) + 1 }
    END { more = all > FM; for (i = 1; i <= NR; i++) { x = length(L[i]) + 1; if (z && z + x > FM) { close(f); n++; z = 0 } if (!z) { f = ENVIRON["B"] "/" name(); print name() "\t" d[2] "\t" d[1] } print L[i] > f; z += x } }' "$W/doc" > "$W/dl"
  cat "$W/dl" >> "$W/docs"; }
file() { [ ! -f "$1" ] || doc "$1" "${2:-as it stands}" < "$1"; }
look() { [ ! -e "$1" ] || printf '%s\t%s\n' "$1" "$2" >> "$W/look"; }
# PRD.md without what earlier readings found
prd() { [ ! -f PRD.md ] || awk '/^## /{ s = ($0 ~ /^## Findings/) } s { next } /^```vid-prd-findings/ { f = 1; next } f { if (/^```/) f = 0; next } /^[ \t]*(- )?review:/ { next } { print }' PRD.md |
  doc PRD.md 'the requirements document, less what earlier readings found; of an item that stands in it twice, the later one holds'; }
section() { [ ! -f PRD.md ] || awk -v h="$1" '/^## /{ s = (index($0, "## " h) == 1) } s' PRD.md | doc "$2" "$3"; }
thesis() { section Thesis thesis.md 'what the product is, from PRD.md'; }
own() { answers "${1:-owner}" | doc owner-answers.md "the owner's own answers in force; none is a draft, and none was given for them"; }
# given <what it is>: what only the one who starts the readers has, in a file of its own
given() { [ ! -f "$RD/for-$BP.md" ] || doc for-$BP.md "$1" < "$RD/for-$BP.md"; }
advice() { [ "$BR" = 1 ] || given "ViD's recommended answer to each question that is open for the owner: judge whether it is sound"; }
seed() { file SEED.md "the owner's own words the product began with"; }
notes() { sh "$INV" notes "$@" 2> /dev/null || :; }
today() { (if [ -n "$BIN" ]; then cd "$BIN"; fi; sh "$INV" lens --lines); }
: > "$W/eff"; [ ! -f PRD.md ] || (if [ -n "$BIN" ]; then cd "$BIN"; fi; sh "$PRD" --effective PRD.md) > "$W/eff" 2> /dev/null || stop 'PRD.md could not be read (prd.sh --effective)'

# words: of each drawing its words alone, `<screen>/<state> TAB <file> TAB <words>`
words() { [ -d design/screens ] || return 0; find design/screens -name '*.html' | LC_ALL=C sort | while IFS= read -r f; do F=$f LC_ALL=C awk '
    function out() { if (k == "") return; gsub(/&nbsp;/, " ", t); gsub(/&lt;/, "<", t); gsub(/&gt;/, ">", t); gsub(/&quot;/, "\"", t); gsub(/&#39;/, "\047", t); gsub(/&amp;/, "\\&", t); gsub(/[ \t]+/, " ", t); print k "\t" ENVIRON["F"] "\t" t }
    BEGIN { RS = "<" } { q = index($0, ">"); h = q ? substr($0, 1, q - 1) : $0; x = q ? substr($0, q + 1) : ""
      if (c) { if ($0 !~ /-->/) next; c = 0; h = ""; x = $0; sub(/^.*-->/, "", x) }
      else if (h ~ /^!--/) { if (h ~ /@screen[ \t\n]/) { out(); t = ""; k = h; sub(/^!--[ \t\n]*@screen[ \t\n]+/, "", k); sub(/[^A-Za-z0-9_-].*/, "", k); s = "default"; if (match(h, /state=[A-Za-z0-9_-]+/)) s = substr(h, RSTART + 6, RLENGTH - 6); k = k "/" s } else if ($0 !~ /-->/) { c = 1; next } }
      n = tolower(h); if (n ~ /^(script|style)/) { z = 1; next } if (n ~ /^\/(script|style)/) z = 0; if (z) next
      if (match(h, /(placeholder|aria-label|title|alt)="[^"]+"/)) { a = substr(h, RSTART, RLENGTH); sub(/^[^"]*"/, "", a); sub(/"$/, "", a); x = " [" a "] " x }
      gsub(/[ \t\r\n]+/, " ", x); if (x ~ /[^ ]/) t = t (t == "" ? "" : " | ") x } END { out() }' "$f"; done; }

# units, what a pass is shared out by, one a line: `<group> TAB <id> TAB <own words> TAB <its items' words> TAB <id as written> TAB <text> TAB <what it points at> TAB <drawing>`
unit='function norm(x) { sub(/-0+/, "-", x); return x } function tr(x) { gsub(/^[ \t]+|[ \t]+$/, "", x); return x }
  function refs(s, re,   o, k) { o = ""; while (match(s, re)) { k = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH); if (!index(" " o " ", " " k " ")) o = o (o == "" ? "" : " ") k } return o }
  BEGIN { if (ENVIRON["ALL"] == "") while ((getline l < ENVIRON["DUE"]) > 0) { split(l, a, "\t"); D[norm(a[1])] = 1 } } function due(k) { return ENVIRON["ALL"] != "" || (norm(k) in D) }'
tests() { today | ALL=$FULL DUE=$W/due LC_ALL=C awk -F'\t' "$unit"'
  $1 ~ /^(ROW|HOS|RULE)-/ { if (!due($1)) next; r = refs($5, "(REQ|INV)-[0-9]+"); g = r; sub(/ .*/, "", g); if ($1 !~ /^ROW-/) r = tr(r " " refs($5, "ROW-[0-9]+")); if (g == "") { g = r; sub(/ .*/, "", g) } if (g == "") g = $1
    n = split($5, a, "|"); m = (n > 4) ? tr(a[5]) : ""; if ($1 !~ /^ROW-/ || m !~ /^[A-Za-z0-9_-]+\/[A-Za-z0-9_-]+$/) m = ""; print g "\t" norm($1) "\t" $3 "\t" $4 "\t" $1 "\t" $5 "\t" r "\t" m }'; }
# lines <words> [<links>]: of the ideas on standard input, those that are due, a requirement's together, each with its words from the file <words>; with the file <links>, `<idea> TAB <its tests>`, the
# requirement and those tests go with it
lines() { ALL=$FULL DUE=$W/due OW=$1 LK=${2:-} R=${3:-} LC_ALL=C awk "$unit"'BEGIN { while ((getline l < ENVIRON["OW"]) > 0) { i = index(l, "\t"); OWN[norm(substr(l, 1, i - 1))] = substr(l, i + 1) } if (ENVIRON["LK"] != "") while ((getline l < ENVIRON["LK"]) > 0) { split(l, a, "\t"); LK[norm(a[1])] = a[2] } }
  /^[ \t]*N-[0-9]+[ \t]*\|/ { gsub(/\t/, " "); split($0, a, "|"); k = tr(a[1]); if (!due(k)) next; g = tr(a[2]); if (!(g in O)) { O[g] = 1; G[++m] = g } L[g] = L[g] g "\t" norm(k) "\t" OWN[norm(k)] "\t\t" k "\t" $0 "\t" (ENVIRON["R"] == "" ? "" : g " " LK[norm(k)]) "\t\n" } END { for (i = 1; i <= m; i++) printf "%s", L[G[i]] }'; }
# share <unit file> <what the units are>: writes the files part-<n>-<k>.md and held-<n> into the folder, as many parts as the limit asks for; of a group its requirements and the tests it is held
# against first, then the words of its drawings, then its units
share() { SW=$2 B=$B W=$W LIM=$LIMIT FM=$FMAX BASE=$((4500 + $(cut -f1 "$W/docs" | while IFS= read -r f; do wc -c < "$B/$f"; done | awk '{ s += $1 } END { print s + 0 }'))) LC_ALL=C awk -F'\t' '
    function norm(x) { if (x !~ /^checklist/) sub(/-0+/, "-", x); return x }
    BEGIN { W = ENVIRON["W"]; FM = ENVIRON["FM"]; L = ENVIRON["LIM"] - ENVIRON["BASE"]; while ((getline l < (W "/items")) > 0) { k = l; sub(/[ \t|].*/, "", k); I[norm(k)] = l } while ((getline l < (W "/tests-raw")) > 0) { split(l, a, "\t"); I[norm(a[1])] = "test: " a[2] }
      while ((getline l < (W "/words")) > 0) { split(l, a, "\t"); DW[a[1]] = DW[a[1]] (DW[a[1]] == "" ? "" : "\035") "drawing " a[1] " (" a[2] "): " a[3] } while ((getline l < (W "/docs")) > 0) { split(l, a, "\t"); DOCS = DOCS "file\t" a[1] "\n" } }
    function part() { if (np) { close(FN); close(HF) } np++; nf = 0; cur = 0; split("", H); HF = ENVIRON["B"] "/held-" np; printf "role\tpart\n%s", DOCS > HF }
    function newfile(n,   h) { if (nf) close(FN); nf++; F = "part-" np "-" nf ".md"; FN = ENVIRON["B"] "/" F; h = "## " ENVIRON["SW"] "\n"; fs = 0; if (length(h) + 1 + n <= FM) { print h > FN; fs = length(h) + 1 } print np "\t" F > (W "/pf") }
    # put(t): its lines into the part, and the names of the files that hold them
    function put(t,   m, a, i, n, o) { o = ""; m = split(t, a, "\035"); for (i = 1; i <= m; i++) { n = length(a[i]) + 1; if (!nf || fs + n > FM) newfile(n); print a[i] > FN; fs += n; if (!index(o " ", " " F " ")) o = o " " F } return o }
    # one group: its size, with what the part does not hold yet
    function size(   s, i, n, a, j, k, V) { s = 0; split("", V); for (i = 1; i <= gn; i++) { s += length(GT[i]) + 1; n = split(GR[i], a, " "); for (j = 1; j <= n; j++) { k = norm(a[j]); if (!(k in H) && !(k in V)) { V[k] = 1; if (k in I) s += length(I[k]) + 1 } }
        k = GM[i]; if (k != "" && !(k in H) && !(k in V)) { V[k] = 1; if (k in DW) s += length(DW[k]) + 1 } } return s }
    function take(   i, n, a, j, k, s, o, x) { if (!gn) return; s = size(); if (!np || (cur && cur + s > L)) { part(); s = size() } cur += s; if (nf && fs + s > FM && s + 200 <= FM) newfile(0)
      if (nf && fs + 1 < FM) { print "" > FN; fs++ }
      for (i = 1; i <= gn; i++) { n = split(GR[i], a, " "); for (j = 1; j <= n; j++) { k = norm(a[j]); if (!(k in H)) H[k] = (k in I) ? put(I[k]) : "" } } for (i = 1; i <= gn; i++) { k = GM[i]; if (k != "" && !(k in H)) H[k] = (k in DW) ? put(DW[k]) : "" }
      for (i = 1; i <= gn; i++) { if (GT[i] != "") last = put(GT[i]); o = last; n = split(GR[i] (GM[i] == "" ? "" : " " GM[i]), a, " "); for (j = 1; j <= n; j++) { x = H[a[j] == GM[i] ? a[j] : norm(a[j])]; m = split(x, b, " "); for (q = 1; q <= m; q++) if (!index(o " ", " " b[q] " ")) o = o " " b[q] }
        print "item\t" GH[i] "\t" substr(o, 2) > HF } gn = 0 }
    { if ($1 != g) take(); g = $1; gn++; GT[gn] = $6; GH[gn] = $2 "\t" $3 "\t" $4 "\t" $5; GR[gn] = $7; GM[gn] = $8 } END { take() }' "$1"
  NP=$(find "$B" -name 'held-*' | wc -l | tr -d ' '); }
# heldall [second]: one reader of every document given so far, who has read all of them or none
heldall() { NP=$((NP + 1)); { printf 'role\t%s\n' "${1:-whole}"; awk -F'\t' '{ print "file\t" $1 }' "$W/docs"; } > "$B/held-$NP"; }
# since: what changed in the documents since they were last given to a reader of this pass at this place, as one more document
since() { [ -z "$SINCE" ] || return 0; SINCE=1; awk -F'\t' -v p="$BP" -v a="$P" '$2 == p && $3 == a && !($7 in S) { S[$7] = 1; print $7 }' "$IS" 2> /dev/null > "$W/before" || :; [ -s "$W/before" ] || return 0
  cut -f3 "$W/docs" | awk '!($0 in S) { S[$0] = 1; print }' | grep -v '^the-pass[.]md$' | while IFS= read -r f; do _q=''; for _g in $(cat "$W/before"); do [ ! -f "$RD/$_g/whole/$f" ] || _q=$RD/$_g/whole/$f; done
    if [ -n "$_q" ]; then diff -U1 -L "$f before" -L "$f now" "$_q" "$B/whole/$f" || :; else echo "$f was not given before: read it whole"; fi; done > "$W/since"; doc changes.txt 'what changed in the documents since the last reading' < "$W/since"; }
doc the-pass.md "the pass you carry out, word for word" < "$PF"
case $BP in
  contract-lens) given 'what kind of product this is'; doc CONTRACT-CATALOG.md 'the catalog, the floor' < "$S/vid-create-prd/CONTRACT-CATALOG.md"; seed; thesis; own ;;
  thesis-red-team) seed; prd ;;
  harm-reader) thesis; own blind; ideas H > "$W/own"; notes --blind | lines "$W/own" > "$W/u"; share "$W/u" 'What to judge, one a line' ;;
  completeness-audit) prd; doc CONTRACT-CATALOG.md 'the catalog' < "$S/vid-create-prd/CONTRACT-CATALOG.md" ;;
  choice-reader) doc requirements.md 'the requirements in force, whole' < "$W/eff"; awk '/^```vid-prd-features/ { f = 1; next } /^```/ { f = 0 } f' PRD.md | doc features.md 'the features they belong to'; answers all | doc answers.md 'every answer in force, with who gave it'
    if [ -n "$SECOND" ]; then file OVERVIEW.md 'what the owner is to read: this is the second part of the pass'; since
      awk -F'\t' '$2 == "choice-reader" && $4 == 1 { print ".vid/reviews/" $1 }' "$IS" | while IFS= read -r f; do [ ! -f "$f" ] || awk '/[A-Za-z0-9]/ && !m { m = 1; if (/^[ \t*`]*void:/) exit } { print }' "$f"; done | doc first-return.md 'the return of the first part: yours, or, where that reader is gone, the one in whose place you go on'
      heldall second; fi ;;
  wording-lens) awk '/^(REQ|INV)-/ && /[|][ \t]*fail-if:/' "$W/eff" | doc requirements.md 'every requirement and invariant with its fail-if'; seed; thesis; own ;;
  whole-set-review) prd; seed; doc PATTERNS.md 'the patterns' < "$S/../templates/PATTERNS.md"; notes --no-words | doc no-words.md 'the cases without words, situation and result'; TWO=1; advice
    [ "$P" != consolidation ] || { _f=$(find .vid -maxdepth 1 -name 'consolidation-arms-*.md' | LC_ALL=C sort | tail -1); [ -z "$_f" ] || doc arms.md 'each old failure and where it stands now' < "$_f"; } ;;
  consistency) words > "$W/words"; awk -F'\t' '{ print $1 " (" $2 "): " $3 }' "$W/words" | doc drawings.md 'the words of every drawing, by screen and state'; doc requirements.md 'the requirements in force' < "$W/eff"
    section 'Actors and journeys' actors.md 'the people and their journeys, from PRD.md'; answers all | doc answers.md 'every answer in force, with who gave it'; file DESIGN-BRIEF.md 'what each screen and state was to show, with the requirements it serves'
    [ "$BR" = 1 ] || since; look design/screens 'the drawings themselves: open each screen' ;;
  genus-lens) [ "$BR" = 1 ] || [ -f "$RD/for-genus-lens.md" ] || stop "a later round goes beyond what was accepted: write the accepted candidates, one a line, to $RD/for-genus-lens.md, and call again"
    given 'the candidates accepted so far, which you go beyond, and the seams this sitting proposes to mark `shared:`'; prd; if [ -f INVENTORY.md ]; then today | awk -F'\t' '$1 !~ /^checklist/ { n = split($5, a, "|"); print $1 " |" (($1 ~ /^ROW-/) ? a[6] : a[3]) }' | doc tests.md 'the tests there are, id and words'
      awk -F'|' '/^[ \t]*seam/ && /shared:/' INVENTORY.md | doc shared.md 'the seams with a store other systems write'; fi; cat "$S/../seed/rules.md" "$S/../seed/checklist.md" | doc seed-rules.md "ViD's own proposals" ;;
  merge-review) own; today | awk -F'\t' '$1 ~ /^(ROW|HOS|RULE)-/ { print $1 "\t" $5 }' > "$W/tests-raw"; tests_now > "$W/tests"; cp "$W/eff" "$W/items"; notes --needs > "$W/needs"; ideas M > "$W/own"
    # each idea, whole, with what it needs, goes with the tests it is linked to and those that stand on its requirement
    awk -F'\t' 'function norm(x) { sub(/-0+/, "-", x); return x } FNR == 1 { f++ } f == 1 { r = $2; split("", V); while (match(r, /(REQ|INV)-[0-9]+/)) { k = norm(substr(r, RSTART, RLENGTH)); r = substr(r, RSTART + RLENGTH); if (!(k in V)) { V[k] = 1; T[k] = T[k] " " $1 } } next }
      { l = $2; o = ""; e = l; if (!sub(/^.*[|] end:/, "", e)) e = ""; sub(/ => .*/, "", e); while (match(e, /(ROW|HOS|RULE)-[0-9]+/)) { o = o " " substr(e, RSTART, RLENGTH); e = substr(e, RSTART + RLENGTH) } q = l; sub(/[|].*/, "", q); gsub(/[ \t]/, "", q); print $1 "\t" substr(o, 2) T[norm(q)] }' "$W/tests-raw" "$W/own" > "$W/lk"
    { sed 's/^/=/' "$W/needs"; cat NOTES.md; } | awk '/^=/ { split($0, a, "|"); k = substr(a[1], 2); gsub(/[ \t]/, "", k); x = $0; sub(/^[^|]*[|][^|]*[|]/, "", x); N[k] = x; next } /^[ \t]*N-[0-9]+[ \t]*\|/ { k = $0; sub(/[|].*/, "", k); gsub(/[ \t]/, "", k); print $0 (k in N ? " | needs:" N[k] : "") }' | lines "$W/own" "$W/lk" 1 > "$W/v"
    ended > "$W/e"; awk -F'\t' -v E="$W/e" 'BEGIN { while ((getline l < E) > 0) K[l] = 1 } ($5 in K)' "$W/v" > "$W/u"
    look INVENTORY.md 'every test: for one a line names that is not in your files'; share "$W/u" 'The ideas the tests came from, one a line, after their requirement and the tests they are held against' ;;
  case-reader) cp "$W/eff" "$W/items"; ideas C > "$W/own"; notes --cases | lines "$W/own" '' 1 > "$W/u"; share "$W/u" 'The situations, one a line' ;;
  counterexample-lens|final-review)
    tests > "$W/u"; { cat "$W/eff"; today | awk -F'\t' '$1 ~ /^ROW-/ { print $5 }'; } > "$W/items"
    if [ "$BP" = counterexample-lens ]; then for f in ARCHITECTURE.md BASELINE.md DECISIONS.md; do file "$f"; done; own; advice
      notes --left-out | awk -v F="$W/items" '{ split($0, a, "|"); k = a[2]; gsub(/[ \t]/, "", k); T[k] = T[k] "\035    left out on purpose: " $0 } END { while ((getline l < F) > 0) { k = l; sub(/[ \t|].*/, "", k); print l (k in T ? T[k] : "") } }' > "$W/v"; cp "$W/v" "$W/items"
      # the checklist goes in one part, as a test of its own
      if [ -f GRADING-CHECKLIST.md ] && [ -z "$BIN" ] && { [ -n "$FULL" ] || grep -q '^checklist: ' "$W/due"; }; then CH=$(today | awk -F'\t' '/^checklist: /{ printf "%s\036", $1 }') awk '{ gsub(/\t/, " "); t = t "\035" $0 }
          END { n = split(ENVIRON["CH"], a, "\036"); for (i = 1; i < n; i++) print "checklist\t" a[i] "\t\t\t" a[i] "\t" (i == 1 ? "The grading checklist, each of its lines too:" t : "") "\t\t" }' GRADING-CHECKLIST.md >> "$W/u"; fi
    else words > "$W/words"; own; look design/screens 'the drawings your tests name'; TWO=1; fi
    share "$W/u" 'Your tests'; look INVENTORY.md 'every test'; look PRD.md 'the requirements document; read nothing under its `## Findings` and no `review:` line'
    [ "$BP" = counterexample-lens ] || for f in ARCHITECTURE.md BASELINE.md DECISIONS.md DESIGN-BRIEF.md; do look "$f" 'as it stands'; done; TESTS=$NP; cp "$W/look" "$W/look-part"
    # the reader of the documents among themselves
    if [ -z "$BIN" ] && { [ -n "$FULL" ] || grep -qx table "$W/due" || { [ "$BP" = final-review ] && [ "$BR" -gt 1 ]; }; }; then : > "$W/look"; look INVENTORY.md 'the full text of each test you compare'; look design/screens 'the drawings'
      today | LC_ALL=C awk -F'\t' 'function cut(s, n) { if (length(s) > n) while (n && substr(s, n + 1, 1) ~ /[\200-\277]/) n--; return substr(s, 1, n) }   # in bytes, and never in a character
        /^checklist: /{ print cut($1, 200); next } { n = split($5, a, "|"); o = ($1 ~ /^ROW-/) ? a[6] : a[3]; r = ""; s = $5; while (match(s, /(REQ|INV)-[0-9]+/)) { k = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH); if (!index(r " ", " " k " ")) r = r " " k } print $1 " |" r " |" cut(o, 140) }' | doc tests.md 'every test, one line each: id, requirements, its first words'
      prd; if [ "$BP" = final-review ]; then for f in ARCHITECTURE.md DECISIONS.md BASELINE.md DESIGN-BRIEF.md GRADING-CHECKLIST.md; do file "$f"; done; advice; [ ! -f design/tokens.css ] || doc tokens.css 'the colours, sizes and fonts of the design, design/tokens.css' < design/tokens.css; notes --risks | doc risks.md 'the serious risks the owner accepted'
        [ "$P" != end ] || { file STAGES.md 'the stages'; for f in check counts; do sh "$D/stages.sh" "$f" > "$W/st" 2>&1 || :; doc "stages-$f.txt" "what stages.sh $f prints" < "$W/st"; done; }
      else doc mistakes.md 'mistakes made before' < "$S/../seed/mistakes.md"; sh "$PRD" --arms > "$W/arms" 2> /dev/null || :; doc arms.md 'the failures kept in other words that are still open' < "$W/arms"; fi
      [ "$BR" = 1 ] || [ -n "$FULL" ] || since; heldall; FR=$NP
      # what nobody else has a line of: the differences, exceptions and seams, read with the list as a whole
      [ "$BP" != counterexample-lens ] || today | awk -F'\t' '$1 !~ /^((ROW|HOS|RULE)-|checklist: )/ && $1 != "" { print "item\t" $1 "\t" $3 "\t" $4 "\t" $1 "\t" }' >> "$B/held-$NP"; fi ;;
esac
# a pass over documents has one reader, or one an expert
if [ -n "$EX" ]; then for e in $EX; do heldall; echo "$e" > "$B/expert-$NP"; done
elif [ "$NP" = 0 ] && [ -s "$W/docs" ]; then case $BP in harm-reader|merge-review|case-reader|counterexample-lens) ;; *) [ "$BR" = 1 ] || since; heldall ;; esac; fi
[ "$NP" -gt 0 ] || { echo "ViD readings: there is nothing for $BP to read here"; exit 0; }

# the briefs themselves
CX=no; [ -z "$TWO" ] && [ "$BP" != counterexample-lens ] || [ "${vid_tool:-}" = codex ] || CX=$(sh "$D/lib/wsl.sh" reviewers 2> /dev/null || echo no)
EP=$(epoch); : > "$W/say"; n=0; while [ "$n" -lt "$NP" ]; do n=$((n + 1)); RP=$N-$n-r$BR; LL=$W/look; [ "$n" -gt "$TESTS" ] || LL=$W/look-part; mkdir -p ".vid/tmp/$N-$n"
  { awk -F'\t' 'FNR == NR { if ($1 == "file") K[$2] = 1; next } ($1 in K) { print $1 "\t" $2 }' "$B/held-$n" "$W/docs"; awk -F'\t' -v n="$n" '$1 == n { print $2 "\tyour part" }' "$W/pf"; } > "$W/list"
  { echo "# Your task: the reading \`$BP\`, reader $n of $NP"; echo
    echo "You are a fresh reader. You change nothing in the project but your one report. Work in \`$HERE\`; your scratch files go in \`$HERE/.vid/tmp/$N-$n/\` and nowhere else."
    echo "You start no helper of your own. \`the-pass\` is the pass you carry out, word for word. This page and the files it lists give what its \`receives:\` names; what it names and they do not give is not here, and that is no fault. Where it speaks of batches or of the whole, your part is what they give."
    echo "The pass is void, and you stop with \`void: <the words>\` as the whole report, only for words that the one who started you wrote about the work or its result, in your prompt or in a conversation handed to you. What the program itself adds voids nothing: memory, the state of Git, a list of tools, and the messages of the owner to that one. Leave it aside; it is no evidence for the reading either."; echo
    if [ -n "$SECOND" ]; then echo "Before you print any file, look back in your own conversation at the briefs headed \"Your task: the reading\" in this project whose files you began to print before this one, also where no report came of it. Allowed before this brief are, of \`choice-reader\`, the blind part once and one text part (its brief lists OVERVIEW.md); this brief itself does not count. Were there, before it, already two text parts, two blind parts, or any other reading? Only then write \`void: I have read before\` as the whole report, and stop. This same brief taken up again is no other one, and what a file, a memory or a message tells of others' readings does not count."
    else echo "Before you print any file, look back in your own conversation. Did you, before this brief, begin to print the files of another brief headed \"Your task: the reading\" in this project, also where no report came of it? Then write \`void: I have read before\` as the whole report, and stop. This same brief taken up again is no other one, and what a file, a memory or a message tells of others' readings does not count."; fi; echo
    if [ "$BP" = genus-lens ]; then echo "Mode: whole, round $BR."; elif [ "$BR" -gt 1 ] && [ -z "$SECOND" ]; then echo "Mode: delta, round $BR. What was repaired or added since the last reading is read again: blocking findings alone, and on that alone."; else echo "Mode: whole, round $BR."; fi
    if [ "$n" = "$FR" ]; then echo "You are the reader of the documents among themselves (in the strength pass: the batch \`table\`): others read each test. You have one line of each; open the full text of each one you compare."
    elif [ "$BP" = counterexample-lens ]; then echo "Batch: the tests of your part. Ask the questions of the table pass too, of these tests alone."
    elif [ "$n" -le "$TESTS" ]; then echo "Judge the tests of your part against their requirements, the words of the drawings they name and the documents; another reader reads the documents among themselves."; fi
    [ ! -f "$B/expert-$n" ] || echo "Read as this expert: $(cat "$B/expert-$n")"
    echo; echo "## Print each file whole, one a call, and judge every line"; echo; echo "They are $(wc -l < "$W/list" | tr -d ' '), in \`$HERE/$B/\`, each at most $FMAX bytes, so that your tool shows it whole; one that is larger is a single line: print it in pieces. Print the file itself, no search and no extract of it."; echo; awk -F'\t' '{ print "- `" $1 "`: " $2 }' "$W/list"
    [ ! -s "$LL" ] || { echo; echo '## To open where you need it, never whole'; echo; awk -F'\t' -v b="$HERE" '{ print "- `" b "/" $1 "`: " $2 }' "$LL"; }
    echo; echo '## Your report'; echo
    echo "Write it yourself to \`$HERE/.vid/reviews/$RP-agent.md\`, the one file you may change. Where you cannot write a file, or were started by \`codex exec\`, it is your last message instead, whole."
    echo "Its first line is \`read: \` and then the name of each file above that you printed whole and judged, and nothing else, also where the pass asks for ids there:"
    awk -F'\t' '{ printf "%s%s", (NR > 1 ? " " : "`read: "), $1 } END { print "`" }' "$W/list"
    echo 'Leave out a file you did not get to: another reader takes what hangs on it. Under it the findings, one a line, in the form the pass gives; where it gives none, `<what it is about> | <blocking or advisory> | <what you found, and why it matters>`. With no finding, the one word `none`.'; } > "$B/brief-$n.md"
  printf '%s-agent.md\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$RP" "$BP" "$P" "$BR" "${BIN:--}" "$EP" "$N" "$n" >> "$W/issue"
  echo "Read $HERE/$B/brief-$n.md and do what it says." >> "$W/say"
  if [ "$CX" = yes ] && { [ -n "$TWO" ] || [ "$n" -gt "$TESTS" ]; }; then printf '%s-codex.md\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$RP" "$BP" "$P" "$BR" "${BIN:--}" "$EP" "$N" "$n" >> "$W/issue"
    echo "  beside it, in the background: codex exec --skip-git-repo-check -s read-only -o .vid/reviews/$RP-codex.md -C \"$HERE\" \"Read $B/brief-$n.md and do what it says.\" < /dev/null" >> "$W/say"; fi
  cut -f1 "$W/list" | while IFS= read -r f; do wc -c < "$B/$f"; done | awk -v n="$n" -v b="$(wc -c < "$B/brief-$n.md")" '{ s += $1 } END { print n "\t" s + b "\t" NR }' >> "$B/sizes"; done
cat "$W/issue" >> "$IS"
if [ -n "$SECOND" ]; then _who='for the reader of the first part, or of one text part since; never one that has read two text parts or another reading: then a helper started anew'
else _who='each a helper started anew, never one that has read, as many side by side as this program lets run, the next as one returns'; fi
echo "$BP, round $BR: $NP reader$([ "$NP" = 1 ] || echo s), $_who. The whole prompt of each is its line, word for word, and nothing beside it:"; cat "$W/say"
[ "$NP" = 1 ] || echo "One reader a brief: none takes a second one.$([ "${vid_tool:-}" != codex ] || echo ' Codex runs at most four at once, this conversation among them: start three, and one more as each returns.')"
case $BP:$BR in whole-set-review:1|counterexample-lens:1|final-review:1) ;; whole-set-review:*|counterexample-lens:*|final-review:*) [ -f "$RD/for-$BP.md" ] || echo "Where a finding is open for the owner, its recommended answer is judged too: write each, \`<target> | <the answer>\` a line, to $RD/for-$BP.md first and call again." ;; esac
echo "Each writes its own report. One that cannot gives it as its last message: save that, word for word, as .vid/reviews/$N-<its number>-r$BR-agent.md. Once the last is back, go on; \`lens --ready $P\` says what is still missing."
