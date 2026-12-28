#!/bin/sh
# Purpose: ViD consolidation — the mechanical copy (v0.9.1 spec 3.4, 7a). A
# script, no model. Rewrites PRD.md as its effective content, history
# relocated: header with the grammar line — the input's own when it is 0.9.4
# or later (v0.9.4 3.9), `grammar: 0.9.1` otherwise, the migration — and
# `Seed: SEED.md (sha256 <hash>)`
# (the seed text moved verbatim to SEED.md, created once, hash verified and
# never rewritten); Sources, Thesis, Actors and journeys, Content contract
# and Criticality tiers verbatim; `## Mechanisms` verbatim but for its
# ```vid-prd-mechanisms block, which holds exactly the effective mechanism
# rows (base and appends, latest per id, AMENDED marker stripped, ordered by
# first appearance — the rule `## Items` follows; 0.26.10.29.3, R1);
# `## Items` holding exactly the
# effective rows (latest per id, AMENDED marker stripped, ordered by first
# appearance — prd.sh's EFF computation), each row given `phase: pilot` when
# absent and its legacy priority column removed (3.6, 3.8), preceded by one
# ```vid-prd-features block of the effective feature rows (base and appends,
# latest per id, AMENDED stripped; v0.9.4 3.9) — the features fences found
# in `## Items` are removed, so the base block is never copied twice; `## Answer
# ledger` holding the effective rulings without their `Q:` text; `## Open
# decisions` holding every open carrier and every RESOLVED one-liner (a
# resolved carrier is law, not history — R12-ii) whose text leaves PRD.md:
# its own, the seed's, those of a `### ` part of Appends; any other stays
# where it is, once; with none here and none open elsewhere, the remark
# `No open decisions`, never carried over; Findings and Ratifications
# untouched; Appends emptied to its comment. These five are read below
# `## Items` where they stand there, else above; any other section below
# `## Items` but the seed ends the run by name, nothing written
# (TIDY-UP-LOSES). PRD-HISTORY-<date>.md keeps,
# verbatim and in order, the base's rows and rulings as first written, the
# open-decisions prose, the blocks of `## Mechanisms` when a `### ` part of
# Appends amended one, and every append section; .vid/consolidation-arms-
# <date>.md lists, per amended item, its fail-if arms at first ratified text
# and at consolidated text side by side, flagged arm-losing (fewer arms) or
# arm-changed (an arm of the first text no longer found) — 7b reads it. Byte-level
# reproducible; refuses to write unless checks/prd.sh passes on the output,
# given the input as `--before` (0.26.10.29.3, R1: the court compares the
# effective mechanism rows), and unless the output's effective mechanism rows
# are the input's, row for row.
# 7a can only produce UNCHANGED rows and CHANGED-by-field-removal rows —
# anything else is a script defect and refuses.
# Usage: sh checks/prd-consolidate.sh [PRD.md] [--date YYYY-MM-DD]   (today, UTC, when not given; never after it, FB-5 C1)
# serves: both (0.26.10.28.4, M9)
set -eu
IFS='
'
PRD=./PRD.md; DATE=''
while [ $# -gt 0 ]; do
  case "$1" in --date) DATE=$2; shift 2 ;; *) PRD=$1; shift ;; esac
done
TD=$(date -u +%Y-%m-%d); [ -n "$DATE" ] || DATE=$TD
# FB-5 C1: a date after today (UTC) is refused, its year, month and day compared as numbers
! awk -v d="$DATE" -v t="$TD" 'function n(x,   a) { split(x, a, "-"); return a[1] * 10000 + a[2] * 100 + a[3] } BEGIN { exit !(n(d) > n(t)) }' || { echo "ViD consolidate: refused — --date $DATE is after today, $TD (UTC): leave --date out, and today is written — nothing written." >&2; exit 1; }
[ -f "$PRD" ] || { echo "ViD consolidate: '$PRD' missing." >&2; exit 1; }
grep -q '^```vid-prd$' "$PRD" || { echo 'ViD consolidate: no ```vid-prd block — only the enriched grammar consolidates.' >&2; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd); COURT="$HERE/prd.sh"
[ -f "$COURT" ] || { echo "ViD consolidate: $COURT missing — the court gates every write." >&2; exit 1; }
DIR=$(cd "$(dirname "$PRD")" && pwd); BASE=$(basename "$PRD")
sha256() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1; else sha256sum "$1" | cut -d' ' -f1; fi; }

# SECF, over the PRD read twice: sec is the ## heading a line stands under. One of ViD's five that stands after ## Items is read there
# alone: the same heading above it is a source's own, sec "-" (TIDY-UP-LOSES R3; prd-apply.sh finds them by the same rule).
SECF='BEGIN { n5 = split("Answer ledger|Open decisions|Findings|Ratifications|Appends", a5, "|"); for (i = 1; i <= n5; i++) five["## " a5[i]] = 1 }
  NR == FNR { if ($0 == "## Items") past = 1; if (past && ($0 in five)) low[$0] = 1; next }
  FNR == 1 { past = 0 } /^## / { if ($0 == "## Items") past = 1; sec = (($0 in low) && !past) ? "-" : $0 }'
# sect NAME: the section's lines from its heading to the line before the next ## heading.
sect() { awk -v h="## $1" "$SECF"' sec == h { print }' "$PRD" "$PRD"; }
has_sect() { grep -qx "## $1" "$PRD"; }
blk() { sed -n "/^\`\`\`$1\$/,/^\`\`\`\$/p" "$PRD" | grep -v '^```' | grep -v '^[[:space:]]*#' | grep -v '^[[:space:]]*$' || true; }
trim() { printf '%s\n' "$1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'; }
# 0.26.10.29.3 (R1): meff — mechanism rows in, the effective rows out: latest per id, AMENDED stripped, fields trimmed and
# joined by " | ", in first-appearance order (the features block's rule). mblk FILE: that file's mechanism rows.
meff() { awk -F'|' 'function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  NF { id = trim($1); sub(/[ \t]+AMENDED$/, "", id); out = id; for (i = 2; i <= NF; i++) out = out " | " trim($i)
    row[id] = out; if (!(id in seen)) { order[++n] = id; seen[id] = 1 } }
  END { for (i = 1; i <= n; i++) print row[order[i]] }'; }
mblk() { sed -n '/^```vid-prd-mechanisms$/,/^```$/p' "$1" | grep -v '^```' | grep -v '^[[:space:]]*#' | grep -v '^[[:space:]]*$' || true; }

for s in Items 'Answer ledger' 'Open decisions' Findings Ratifications Appends; do
  has_sect "$s" || { echo "ViD consolidate: no '## $s' section — the enriched layout is required." >&2; exit 1; }
done
# TIDY-UP-LOSES R1: a section below ## Items that this script does not write would be dropped — it stops, and names each.
LOST=$(awk "$SECF"' /^## / && past && $0 != "## Seed" && !($0 in five) && below++ {   # the first is ## Items itself
  print "ViD consolidate: `" $0 "` stands below the requirements and would be lost. A section that holds rows, or is an append, goes under `## Appends` as a `### ` part; any other goes above `## Items`; when an append only quotes the heading, put four spaces before the line. Then run this again." }' "$PRD" "$PRD")
[ -z "$LOST" ] || { printf '%s\n' "$LOST" >&2; exit 1; }

GRAMMAR=$(awk '/^## /{exit} /^grammar:[ \t]*[0-9.]+[ \t]*$/{sub(/^grammar:[ \t]*/,""); sub(/[ \t]*$/,""); print; exit}' "$PRD")
[ -n "$GRAMMAR" ] || GRAMMAR=legacy
# 0.26.11.1.2 (R13): at or past 0.26.11.1.2 a fail-if is numbered parts, and the arm ledger splits on the numbers.
GNUM=no
[ "$GRAMMAR" = legacy ] || GNUM=$(printf '%s\n' "$GRAMMAR" | awk -F. '{ split("0.26.11.1.2", w, ".")
  for (i = 1; i <= 5; i++) { a = $i + 0; if (a > w[i] + 0) { print "yes"; exit } if (a < w[i] + 0) { print "no"; exit } }
  print "yes" }')
# v0.9.4 3.9: the output keeps a grammar at or past 0.9.4; everything older migrates to 0.9.1.
OUTGRAMMAR=0.9.1
[ "$GRAMMAR" = legacy ] || OUTGRAMMAR=$(printf '%s\n' "$GRAMMAR" | awk -F. '{ split("0.9.4", w, ".")
  for (i = 1; i <= 3; i++) { a = $i + 0; if (a > w[i] + 0) { print $0; exit } if (a < w[i] + 0) { print "0.9.1"; exit } }
  print $0 }')

# --- the seed: section → SEED.md, or an existing pointer verified ----------
T=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "prd-consolidate.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
SEEDPTR=$(awk '/^## /{exit} /^Seed:[ \t]+[^ \t]+[ \t]+\(sha256 [0-9a-f]+\)/{print; exit}' "$PRD")
if has_sect Seed; then
  sect Seed | sed '1d' > "$T/SEED.md"
  SEEDHASH=$(sha256 "$T/SEED.md")
  if [ -f "$DIR/SEED.md" ]; then
    [ "$(sha256 "$DIR/SEED.md")" = "$SEEDHASH" ] || { echo "ViD consolidate: $DIR/SEED.md exists with different content from the '## Seed' section — the seed is never rewritten; refusing." >&2; exit 1; }
    WRITE_SEED=no
  else WRITE_SEED=yes; fi
elif [ -n "$SEEDPTR" ]; then
  SEEDFILE=$(printf '%s\n' "$SEEDPTR" | sed -E 's/^Seed:[ \t]+([^ \t]+).*/\1/')
  [ "$SEEDFILE" = SEED.md ] || { echo "ViD consolidate: the Seed: line points at '$SEEDFILE'; this script keeps the seed in SEED.md." >&2; exit 1; }
  [ -f "$DIR/SEED.md" ] || { echo "ViD consolidate: the Seed: line points at SEED.md, which is missing beside the PRD." >&2; exit 1; }
  SEEDHASH=$(sha256 "$DIR/SEED.md")
  [ "$SEEDHASH" = "$(printf '%s\n' "$SEEDPTR" | sed -E 's/.*\(sha256 ([0-9a-f]+)\).*/\1/')" ] || { echo "ViD consolidate: SEED.md's sha256 differs from the Seed: line — the seed is never edited; refusing." >&2; exit 1; }
  WRITE_SEED=no
else
  echo "ViD consolidate: neither a '## Seed' section nor a Seed: pointer line." >&2; exit 1
fi

# --- header: title, grammar line, seed pointer, then the rest verbatim ------
HEADER=$(awk '/^## /{exit} {print}' "$PRD" | grep -vE '^(grammar:|Seed:)' || true)
TITLE=$(printf '%s\n' "$HEADER" | sed -n '1p')
HEADER_REST=$(printf '%s\n' "$HEADER" | sed '1d')

# --- the verbatim middle: after the seed section (or the header) up to ## Items
# One of the five sections written below that stands up here, with none of its name after ## Items, is left out: it is written from sect.
MIDDLE=$(awk '
  BEGIN { started = 0; inseed = 0; n = split("Answer ledger|Open decisions|Findings|Ratifications|Appends", a, "|"); for (i = 1; i <= n; i++) up["## " a[i]] = 1 }
  NR == FNR { if ($0 == "## Items") past = 1; if (past) delete up[$0]; next }
  /^## Seed$/ { inseed = 1; next }
  /^## / { if ($0 == "## Items") stop = 1; if (!started) started = 1; inseed = ($0 in up) }
  started && !inseed && !stop { print }' "$PRD" "$PRD")

# --- mechanisms (0.26.10.29.3, R1): the effective rows replace the base block's ---
# The appends hold the owner's `MECH-NN AMENDED` rows, and the appends are emptied below: `## Mechanisms` is written as
# the effective rows, in the first ```vid-prd-mechanisms block of that section (a later one there is dropped); the rest of
# the section stays verbatim. MECHROWS is what is written; the comparison after the assembly reads the output.
MEFF=$(mblk "$PRD" | meff)
MECHROWS=$MEFF
if [ -n "$MECHROWS" ]; then printf '%s\n' "$MECHROWS" > "$T/mech.rows"; else : > "$T/mech.rows"; fi
MIDDLE=$(printf '%s\n' "$MIDDLE" | awk -v rows="$T/mech.rows" '
  /^## / { insec = ($0 == "## Mechanisms") }
  insec && /^```vid-prd-mechanisms$/ { if (!done) { print; while ((getline l < rows) > 0) print l; print "```"; done = 1 } inb = 1; next }
  inb { if ($0 ~ /^```$/) inb = 0; next }
  { print }')

# --- items: the effective rows, four fields, phase: pilot when absent -----
ITEMS_RAW=$(blk vid-prd)
EFF=$(printf '%s\n' "$ITEMS_RAW" | awk -F'|' '{
  id=$1; gsub(/^[ \t]+|[ \t]+$/,"",id); sub(/[ \t]+AMENDED$/,"",id);
  rest=$0; sub(/^[^|]*\|/,"",rest); row[id]=id " |" rest;
  if (!(id in seen)) { order[++n]=id; seen[id]=1 }
} END { for (i=1;i<=n;i++) print row[order[i]] }')
FIRST=$(printf '%s\n' "$ITEMS_RAW" | awk -F'|' '{
  id=$1; gsub(/^[ \t]+|[ \t]+$/,"",id); sub(/[ \t]+AMENDED$/,"",id);
  if (!(id in seen)) { seen[id]=1; rest=$0; sub(/^[^|]*\|/,"",rest); print id " |" rest }
}')
NAMENDED=$(printf '%s\n' "$ITEMS_RAW" | grep -cE '^[A-Z]+-[0-9]+[[:space:]]+AMENDED[[:space:]]*\|' || true)
# rebuild: trimmed fields joined by " | "; legacy rows lose field 4 (priority)
NEWITEMS=$(printf '%s\n' "$EFF" | awk -F'|' -v legacy="$( [ "$GRAMMAR" = legacy ] && echo 1 || echo 0 )" '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  {
    out = ""; hasphase = 0
    for (i = 1; i <= NF; i++) {
      if (legacy == 1 && i == 4) continue
      f = trim($i)
      if (f ~ /^phase:/) hasphase = 1
      out = (out == "" ? f : out " | " f)
    }
    if (!hasphase) out = out " | phase: pilot"
    print out
  }')
NEFF=$(printf '%s\n' "$EFF" | grep -c . || true); NNEW=$(printf '%s\n' "$NEWITEMS" | grep -c . || true)
[ "$NEFF" -eq "$NNEW" ] || { echo "ViD consolidate: script defect — $NEFF effective rows in, $NNEW out; refusing." >&2; exit 1; }
for i in $(seq 1 "$NEFF"); do
  a=$(printf '%s\n' "$EFF" | sed -n "${i}p" | cut -d'|' -f1); b=$(printf '%s\n' "$NEWITEMS" | sed -n "${i}p" | cut -d'|' -f1)
  [ "$(trim "$a")" = "$(trim "$b")" ] || { echo "ViD consolidate: script defect — row $i changed id ($a → $b); refusing." >&2; exit 1; }
done
ITEMS_SECT=$(sect Items)
# nofeat: a text with every ```vid-prd-features fence (and the blank line after it) removed (3.9).
nofeat() { awk 'skip && /^[ \t]*$/ { skip = 0; next } { skip = 0 } /^```vid-prd-features$/ { inf = 1; next } inf { if ($0 ~ /^```$/) { inf = 0; skip = 1 } next } { print }'; }
ITEMS_PRE=$(printf '%s\n' "$ITEMS_SECT" | awk '/^```vid-prd$/ { stop = 1 } !stop { print }' | nofeat)
ITEMS_POST=$(printf '%s\n' "$ITEMS_SECT" | awk 'BEGIN{inb=0; done=0} done { print; next } /^```vid-prd$/ { inb = 1; next } inb && /^```$/ { done = 1; next }' | nofeat)
# the effective feature rows: base and appends in file order, latest per id, AMENDED stripped.
FEATS=$(blk vid-prd-features | awk -F'|' '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  { id = trim($1); sub(/[ \t]+AMENDED$/, "", id); out = id; for (i = 2; i <= NF; i++) out = out " | " trim($i)
    row[id] = out; if (!(id in seen)) { order[++n] = id; seen[id] = 1 } }
  END { for (i = 1; i <= n; i++) print row[order[i]] }')

# --- answers: the effective rulings without Q: -----------------------------
# the answer to a serious risk keeps its Q:, which names the one risk it is about (docs/specs/SPEC-DETAIL-SPEC.md, R9): inventory.sh and the final review read it
_iv=$(cd "$(dirname "$0")" && pwd)/inventory.sh; KEEPQ=$( [ -f "$_iv" ] && cd "$(dirname "$PRD")" && [ -f NOTES.md ] && { sh "$_iv" notes --risks 2> /dev/null || :; } | sed -n 's/.*| \(A-[0-9][0-9]*\) ([a-z]*)$/\1/p' | tr '\n' ' ' || :)
ANSWERS_RAW=$(blk vid-prd-answers)
AEFF=$(printf '%s\n' "$ANSWERS_RAW" | awk -F'|' '{
  id=$1; gsub(/^[ \t]+|[ \t]+$/,"",id); sub(/[ \t]+AMENDED$/,"",id);
  rest=$0; sub(/^[^|]*\|/,"",rest); row[id]=id " |" rest;
  if (!(id in seen)) { order[++n]=id; seen[id]=1 }
} END { for (i=1;i<=n;i++) print row[order[i]] }')
NEWANSWERS=$(printf '%s\n' "$AEFF" | awk -F'|' -v keep=" $KEEPQ" '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  { out = ""; for (i = 1; i <= NF; i++) { f = trim($i); if (i > 3 && f ~ /^Q:/ && !index(keep, " " trim($1) " ")) continue; out = (out == "" ? f : out " | " f) } print out }')
NQ=$(printf '%s\n' "$ANSWERS_RAW" | awk -F'|' -v keep=" $KEEPQ" '/[|] *Q:/ { a = $1; gsub(/^[ \t]+|[ \t]+$/, "", a); if (!index(keep, " " a " ")) n++ } END { print n + 0 }')   # a kept one is not archived
ANS_SECT=$(sect 'Answer ledger')
ANS_PRE=$(printf '%s\n' "$ANS_SECT" | awk '/^```vid-prd-answers$/ { stop = 1 } !stop { print }')
ANS_POST=$(printf '%s\n' "$ANS_SECT" | awk 'BEGIN{inb=0; done=0} done { print; next } /^```vid-prd-answers$/ { inb = 1; next } inb && /^```$/ { done = 1; next }')

# --- open decisions: the carriers, one line each; prose to history ---------
OQ_SECT=$(sect 'Open decisions')
# kept: a line of the section's first comment, which stays; the remark this script writes itself is none (TIDY-UP-LOSES R4)
REMARK='<!-- No open decisions. -->'
KEPTF='function kept(l) { if (!kc && l ~ /^<!--/ && l != "'"$REMARK"'") kc = 1; if (kc != 1) return 0; if (l ~ /-->/) kc = 2; return 1 }'
OQ_COMMENT=$(printf '%s\n' "$OQ_SECT" | awk "$KEPTF"' kept($0) { print }')
# a carrier written over several lines is one paragraph: its further lines, up to a blank line or a line that begins something else, join it, a list of its options too
CARF='function car(l) { return l ~ /^(VID-QUESTION:|RESOLVED: \(OQ-[0-9]+\))/ }
  function more(l) { return l !~ /^[ \t]*$/ && l !~ /^(#|```|<!--|[ \t]*-->|\|)/ }'
# "+" before one whose text leaves PRD.md: in ## Open decisions but for the kept comment, in the seed, in a ### part of the
# appends. It is written under ## Open decisions; every other, "-", stays where it is (TIDY-UP-LOSES R2).
CARRIERS=$(awk "$KEPTF $CARF $SECF"' { gone = sec == "## Seed" || (sec == "## Open decisions" && !kept($0)); if (sec == "## Appends") { if (/^### /) part = 1; gone = part } sub(/\r$/, "") }
  car($0) { if (on) print c; c = (gone ? "+" : "-") $0; on = 1; next } on && more($0) { x = $0; gsub(/^[ \t]+|[ \t]+$/, "", x); sub(/[ \t]+$/, "", c); c = c " " x; next } on { print c; on = 0 } END { if (on) print c }' "$PRD" "$PRD")
MOVED=$(printf '%s\n' "$CARRIERS" | sed -n 's/^+//p')
OQ_PROSE=$(printf '%s\n' "$OQ_SECT" | sed '1d' | awk '/<!--/ {inc=1} !inc {print} /-->/ {inc=0}' | awk "$CARF"'car($0) { on = 1; next } on && more($0) { next } { on = 0 } !/^[ \t]*$/ { print }')

# --- findings, ratifications verbatim; appends emptied to the comment -------
FINDINGS_SECT=$(sect Findings); RAT_SECT=$(sect Ratifications)
APP_SECT=$(sect Appends)
APP_HEAD=$(printf '%s\n' "$APP_SECT" | awk 'NR==1 { print; next } /^### / { stop = 1 } !stop { print }' | awk '{ lines[NR] = $0 } END { last = NR; while (last > 1 && lines[last] ~ /^[ \t]*$/) last--; for (i = 1; i <= last; i++) print lines[i] }')
APP_BODY=$(printf '%s\n' "$APP_SECT" | sed '1d')
APP_CONTENT=$(printf '%s\n' "$APP_SECT" | awk 'NR==1{next} /^### /{on=1} on{print}')
# TIDY-UP-LOSES R5: a ### part that amends a row of ## Mechanisms — the history keeps the blocks there as they stood
mfence() { sed -n '/^```vid-prd-mechanisms$/,/^```$/p'; }
mids() { mfence | grep '|' | grep -v '^[[:space:]]*#' | meff | sed 's/ |.*//'; }
MECH_BASE=$(sect Mechanisms | mfence)
[ -n "$(printf '%s\n' "$APP_CONTENT" | mids | grep -xF "$(printf '%s\n' "$MECH_BASE" | mids)")" ] || MECH_BASE=''

# --- assemble ---------------------------------------------------------------
OUT="$T/PRD.md"
{
  printf '%s\n' "$TITLE"
  printf 'grammar: %s\n' "$OUTGRAMMAR"
  printf 'Seed: SEED.md (sha256 %s)\n' "$SEEDHASH"
  [ -n "$HEADER_REST" ] && printf '%s\n' "$HEADER_REST"
  printf '%s\n' "$MIDDLE"
  printf '%s\n' "$ITEMS_PRE"
  [ -z "$FEATS" ] || printf '\n```vid-prd-features\n%s\n```\n\n' "$FEATS"
  printf '```vid-prd\n%s\n```\n' "$NEWITEMS"
  [ -n "$ITEMS_POST" ] && printf '%s\n' "$ITEMS_POST"
  printf '%s\n' "$ANS_PRE"
  printf '```vid-prd-answers\n%s\n```\n' "$NEWANSWERS"
  [ -n "$ANS_POST" ] && printf '%s\n' "$ANS_POST"
  printf '## Open decisions\n\n'
  [ -n "$OQ_COMMENT" ] && printf '%s\n\n' "$OQ_COMMENT"
  if [ -n "$MOVED" ]; then printf '%s\n' "$MOVED" | awk '{ print; print "" }'
  elif ! printf '%s\n' "$CARRIERS" | grep -q '^-VID-QUESTION:'; then printf '%s\n\n' "$REMARK"; fi
  printf '%s\n' "$FINDINGS_SECT"
  printf '%s\n' "$RAT_SECT"
  printf '%s\n\n' "$APP_HEAD"
} | awk '{ lines[NR] = $0 } END { last = NR; while (last > 1 && lines[last] ~ /^[ \t]*$/) last--; for (i = 1; i <= last; i++) print lines[i] }' > "$OUT"
cp "$T/SEED.md" "$T/SEED.keep" 2>/dev/null || cp "$DIR/SEED.md" "$T/SEED.md"

# --- 0.26.10.29.3 (R1): the output's effective mechanism rows are the input's, row for row ---
OMEFF=$(mblk "$OUT" | meff)
if [ "$OMEFF" != "$MEFF" ]; then
  # the whole row is compared (a row's text may hold a tab): the first character says which side, the row follows it
  MD=$( { printf '%s\n' "$MEFF" | sed 's/^/I/'; printf '%s\n' "$OMEFF" | sed 's/^/O/'; } | awk '
    { w = substr($0, 1, 1); r = substr($0, 2); if (r == "") next; id = r; sub(/[ \t]*\|.*/, "", id) }
    w == "I" { I[id] = r; if (!(id in s)) { o[++n] = id; s[id] = 1 } next }
    { O[id] = r; if (!(id in s)) { o[++n] = id; s[id] = 1 } }
    END { for (k = 1; k <= n; k++) { id = o[k]; if (!(id in O)) m = m (m == "" ? "" : ", ") id " lost"
      else if (!(id in I)) m = m (m == "" ? "" : ", ") id " added"; else if (I[id] != O[id]) m = m (m == "" ? "" : ", ") id " changed" } print m }')
  echo "ViD consolidate: script defect — the effective mechanism rows differ after the copy ($MD); refusing, nothing written." >&2
  exit 1
fi

# --- the court gates the write (given the input: 0.26.10.29.3, R1) ---------
if ! sh "$COURT" --before "$PRD" "$OUT" >"$T/court.txt" 2>&1; then
  echo 'ViD consolidate: refused — checks/prd.sh does not pass on the consolidated output; nothing written.' >&2
  grep '^GAP' "$T/court.txt" >&2 || cat "$T/court.txt" >&2
  exit 1
fi

# --- the archive and the arm ledger (only when there is something to keep) -
ARCHIVE=no
{ [ -n "$APP_CONTENT" ] || [ "$NAMENDED" -gt 0 ] || [ "$NQ" -gt 0 ] || [ -n "$OQ_PROSE" ]; } && ARCHIVE=yes
if [ "$ARCHIVE" = yes ]; then
  {
    printf '%s — history (consolidated %s)\n\n' "$TITLE" "$DATE"
    printf '<!-- Written by checks/prd-consolidate.sh (v0.9.1 3.4). Verbatim and in\n     order: the base rows and rulings as first written (every superseded\n     row, every question text), the open-decisions prose, and every append\n     section. Invisible to the live-question census; the live law is\n     PRD.md. -->\n\n'
    printf '## Base — Items as ratified\n\n'; printf '%s\n\n' "$(printf '%s\n' "$ITEMS_SECT" | sed '1d')"
    printf '## Base — Answer ledger as ratified\n\n'; printf '%s\n\n' "$(printf '%s\n' "$ANS_SECT" | sed '1d')"
    printf '## Base — Open decisions as ratified\n\n'; printf '%s\n\n' "$(printf '%s\n' "$OQ_SECT" | sed '1d')"
    [ -z "$MECH_BASE" ] || printf '## Base — Mechanisms as ratified\n\n%s\n\n' "$MECH_BASE"
    printf '## Appends\n\n'; printf '%s\n' "$APP_BODY"
  } | awk '{ lines[NR] = $0 } END { last = NR; while (last > 1 && lines[last] ~ /^[ \t]*$/) last--; for (i = 1; i <= last; i++) print lines[i] }' > "$T/HISTORY.md"
fi
# FIX-BATCH-T1 (B-6): named after it is made — an existing PRD-HISTORY-<date>.md or -<k>.md byte-identical to it is its name
# and nothing is written (a redo from the same input); else the first free name, as before
HSAME=no
if [ "$ARCHIVE" = yes ]; then
  for HIST in "$DIR/PRD-HISTORY-$DATE.md" "$DIR/PRD-HISTORY-$DATE"-*.md; do
    [ -f "$HIST" ] && cmp -s "$T/HISTORY.md" "$HIST" && { HSAME=yes; break; }
  done
fi
if [ "$HSAME" = no ]; then
  HIST="$DIR/PRD-HISTORY-$DATE.md"; k=1
  while [ "$ARCHIVE" = yes ] && [ -f "$HIST" ]; do k=$((k + 1)); HIST="$DIR/PRD-HISTORY-$DATE-$k.md"; done
fi
LEDGER="$DIR/.vid/consolidation-arms-$DATE.md"; NLOSING=0; NLEDGER=0
if [ "$NAMENDED" -gt 0 ]; then
  {
    printf '# Consolidation arm ledger — %s\n\n' "$DATE"
    printf '<!-- Per effective item amended since first ratification: its fail-if arms at\n     first ratified text and at consolidated text, side by side (an arm is one\n     clause split at top-level " or " / ", or " / "; or ", spec 3.5b; under grammar\n     0.26.11.1.2 or later, one numbered part (1), (2) …). arm-losing\n     marks an item whose consolidated text carries fewer arms; arm-changed one\n     whose count held while an arm of the first text is no longer found. Read\n     by 7b, which proposes restorations; counts, never scores. -->\n\n'
    for row in $EFF; do
      id=$(trim "$(printf '%s\n' "$row" | cut -d'|' -f1)")
      n=$(printf '%s\n' "$ITEMS_RAW" | grep -cE "^[[:space:]]*$id([[:space:]]+AMENDED)?[[:space:]]*\|" || true)
      [ "$n" -gt 1 ] || continue
      first=$(printf '%s\n' "$FIRST" | grep -E "^$id \|" || true)
      f1=$(printf '%s\n' "$first" | tr '|' '\n' | sed -n 's/^[[:space:]]*fail-if:[[:space:]]*//p' | head -n 1)
      f2=$(printf '%s\n' "$row" | tr '|' '\n' | sed -n 's/^[[:space:]]*fail-if:[[:space:]]*//p' | head -n 1)
      printf '%s\n%s\n' "$f1" "$f2" | awk -v id="$id" -v n="$n" -v gnum="$GNUM" '
        function norm(s) { gsub(/[ \t]+/, " ", s); gsub(/^ | $/, "", s); return s }
        # under the numbered grammar (0.26.11.1.2, R13) an arm is a numbered part: (1), then each "; (<n+1>) "
        function arms(s, arr,   k, depth, i, c, cur, L, m) {
          if (norm(s) == "") return 0   # no fail-if, no arm
          if (gnum == "yes" && substr(s, 1, 4) == "(1) ") { s = substr(s, 5); k = 0
            while ((i = index(s, m = "; (" (k + 2) ") ")) > 0) { arr[++k] = norm(substr(s, 1, i - 1)); s = substr(s, i + length(m)) }
            arr[++k] = norm(s); return k }
          k = 0; depth = 0; cur = ""; i = 1; L = length(s)
          while (i <= L) {
            c = substr(s, i, 1)
            if (c == "(") depth++; else if (c == ")" && depth > 0) depth--
            if (depth == 0) {
              if (substr(s, i, 5) == "; or " || substr(s, i, 5) == ", or ") { arr[++k] = norm(cur); cur = ""; i += 5; continue }
              if (substr(s, i, 4) == " or ") { arr[++k] = norm(cur); cur = ""; i += 4; continue }
            }
            cur = cur c; i++
          }
          arr[++k] = norm(cur); return k
        }
        NR == 1 { a = arms($0, A) } NR == 2 { b = arms($0, B) }
        END {
          losing = (b < a) ? 1 : 0; changed = 0
          for (i = 1; i <= a; i++) { found = 0; for (j = 1; j <= b; j++) if (index(B[j], A[i]) > 0 || index(A[i], B[j]) > 0) found = 1; if (!found) changed = 1 }
          flag = losing ? " — arm-losing" : (changed ? " — arm-changed" : "")
          printf "## %s — %d rows — arms first=%d consolidated=%d%s\n\n", id, n, a, b, flag
          print "first:"; for (i = 1; i <= a; i++) printf "  %d. %s\n", i, A[i]
          print "consolidated:"; for (j = 1; j <= b; j++) printf "  %d. %s\n", j, B[j]
          print ""
          if (losing) print "LOSING" > "/dev/stderr"
        }' 2>>"$T/losing.txt"
      NLEDGER=$((NLEDGER + 1))
    done
  } > "$T/LEDGER.md"
  NLOSING=$(grep -c LOSING "$T/losing.txt" 2>/dev/null || true)
fi

# --- write ------------------------------------------------------------------
cp "$OUT" "$DIR/$BASE"
[ "$WRITE_SEED" = yes ] && cp "$T/SEED.md" "$DIR/SEED.md"
[ "$ARCHIVE" = yes ] && [ "$HSAME" = no ] && cp "$T/HISTORY.md" "$HIST"
if [ "$NAMENDED" -gt 0 ]; then mkdir -p "$DIR/.vid"; cp "$T/LEDGER.md" "$LEDGER"; fi
NOPEN=$(printf '%s\n' "$CARRIERS" | grep -c '^.VID-QUESTION:' || true); NRES=$(printf '%s\n' "$CARRIERS" | grep -c '^.RESOLVED:' || true)
echo "consolidate: items=$NEFF (amended-rows-folded=$NAMENDED) answers=$(printf '%s\n' "$AEFF" | grep -c . || true) (questions-archived=$NQ) carriers open=$NOPEN resolved=$NRES seed=$( [ "$WRITE_SEED" = yes ] && echo written || echo verified ) history=$( [ "$ARCHIVE" = yes ] && basename "$HIST" || echo none ) arm-ledger=$( [ "$NAMENDED" -gt 0 ] && echo "$NLEDGER items ($NLOSING arm-losing)" || echo none ) court=green"
exit 0
