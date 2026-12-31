#!/bin/sh
# Purpose: the one page that shows a product's spec in six phases (docs/specs/INIT-PHASES-SPEC.md, R1 to R8, R14, R15). It reads the spec and
# OVERVIEW.md, the texts for people that no other file holds, and writes the page's data; it counts nothing that another script counts and
# writes no words of its own. A project without OVERVIEW.md: nothing, silently. It writes in .vid/pages/overview/ alone.
#   page [--if-changed] [<folder of a cut>…]   index.html, app.js, app.css, data.js, stamp.js and img/ in .vid/pages/overview/. Prints
#            `overview: <title> | <the page's full path> | version <n>`, then `picture <screen> / <state> | <the screen's file> | <where its
#            picture goes>` for each picture not made yet (one picture of that state, png or jpg; beside it, `<the same name>.at` may hold the
#            four numbers, left, top, width and height in hundredths of the picture, of what is pressed there), then owed's lines. The spec
#            is read from the working tree until init's end is recorded, from HEAD afterwards; OVERVIEW.md from the working tree, always. --if-changed: nothing when HEAD, the plan
#            block, OVERVIEW.md, the open sitting and what the team has are as at the last making, else made and not a word, but one
#            line, said once, when it could not be made. The folders, the recommended one first, are the cuts to choose from: STAGES.md, PRD.md and INVENTORY.md of each are kept under
#            cuts/, and the first is shown as the plan until that folder is gone; after init Stages then waits for an answer, given in the chat
#   owed     a line for each text of OVERVIEW.md missing or out of date, with the `of:` line it needs: `owed choice REQ-041 — the
#            requirement changed | of: REQ-041 <hash>`; `owed version — no version names the append: <its reference>`. An `of:` line
#            without a hash is answered with it. While a cut of two stages or more is chosen, also `owed stage <n>` for each card with no
#            outcome, or no thin journey for stage 0: it is written in that cut's own STAGES.md. Nothing when all fit
#   check    a line for each fault in OVERVIEW.md's form, exit 1; nothing and exit 0 when there is none
#   same     exit 0 where the page reads the PRD.md and INVENTORY.md that stand in the working tree, else, or with no page to make, 1; nothing is printed
# OVERVIEW.md: entries `## <kind> <id>`, each of `key: value` lines; `of: <id> <the first 12 of a hash>` says what an entry was written from:
#   product            name, line
#   decision D<n>      question, short, planned, gives, other, better, shapes; of: each answer behind it, or from: description; was and was-by
#                      (what it was before, and the answer that changed it)
#   feature F<n>       name, says; of: each FEAT- id it joins; screen: <screen> / <state> and note, its picture,
#                      with of: <screen> / <state> for the note
#   choice <REQ or INV id>   kind: trade|clear; of: the requirement; for trade question, planned, gives, other, better, wrong, harm:
#                      serious|annoying|small, undo: no|hard|easy, often: daily|monthly|yearly|rarely, readers: both|one. For clear, harm may
#                      stand (else the tier says it). A second trade-off of one requirement is `choice <id> #2`
#   system             layer: <name> | <what flows down>, the layer's boxes after it, box: <name> | <what it does> | T1, T2 | rows: <first
#                      cells of ARCHITECTURE.md's tables, with ; between>, and outside: in the same form; of: each of those rows
#   technical T<n>     question, planned, other, why; of: its D- line of DECISIONS.md
#   walk <n>           name, text, screen: <screen> / <state>, press; of: <screen> / <state>; part and says where a new part of the walk begins
#   order <n>          a plan not chosen: name, lead, gains, loses, why, and stage: a line of `stages.sh counts`, for each
#   version <n>        from 2: date, name, says (one to four), came, answers, yes: you|for you|by the spec, appends: <heading> #<i> (each, or
#                      none), phases it touched (decisions … stages), steps: planned when it brought the plan
#   stage-group <n>    name; of: STAGE-<k> for each stage in it      stage-decision <n>   question, planned, other, why; of: each STAGE-<k> it speaks of (STAGE-1 where the plan is one stage)
#   gap <n>            says: one plain sentence on what the tests will not prove; of: each DIF- row, D-, A- or requirement it comes from
# A hash is git's of: a requirement's wording (statement, fail-if and table, spaces made one); an answer's question and words (the question
# from a history file, once a tidying took it out of the PRD); any other row or line with its spaces made one; a view's is that of its drawing's file.
# Usage: sh checks/overview.sh page [--if-changed] [<folder of a cut>…] | owed | check | same
# serves: both
set -eu
LC_ALL=C; export LC_ALL; GIT_OPTIONAL_LOCKS=0; export GIT_OPTIONAL_LOCKS; unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE 2>/dev/null || :
HERE=$(cd "$(dirname "$0")" && pwd -P)
usage() { echo 'ViD overview: usage — sh checks/overview.sh page [--if-changed] [<folder of a cut>…] | owed | check | same' >&2; exit 2; }
CMD=${1:-}; [ $# -eq 0 ] || shift; IFC=''
case $CMD in page) [ "${1:-}" != --if-changed ] || { IFC=1; shift; } ;; owed|check|same) [ $# -eq 0 ] || usage ;; *) usage ;; esac
n=$#; while [ "$n" -gt 0 ]; do d=$1; shift; [ -d "$d" ] || { echo "ViD overview: no folder $d, so no cut is read" >&2; exit 2; }; set -- "$@" "$(cd "$d" && pwd -P)"; n=$((n - 1)); done
TOP=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P); cd "$TOP"
[ -f OVERVIEW.md ] || git cat-file -e HEAD:OVERVIEW.md 2>/dev/null || { [ "$CMD" != same ] || exit 1; exit 0; }
[ "$CMD" != page ] || [ -d .vid ] || { echo "ViD overview: no .vid/ in $TOP: not a ViD project, so no page is made"; exit 0; }
P=.vid/pages/overview; EV=.vid/metrics-events; TPL=$HERE/../templates/overview-page
T=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "${T:?}"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "overview.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
# could: the page could not be made — one line, with the page's path, and nothing stops for it (R8)
could() { _w="ViD overview: the page was not made, $1: $TOP/$P/index.html"
  if [ -n "$IFC" ]; then [ "$(cat .vid/pages/.overview-said 2>/dev/null)" != "$KEY $_w" ] || exit 1; { mkdir -p .vid/pages && printf '%s\n' "$KEY $_w" > .vid/pages/.overview-said; } 2>/dev/null || :; fi
  echo "$_w"; exit 1; }
plan_block() { [ -f .vid/RUN-STATE.md ] || return 0; awk '/^## The plan/ { s = 1; next } s && /^## / { exit } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b { print }' .vid/RUN-STATE.md; }
plan_block > "$T/plan"
if [ "$CMD" = page ]; then
  HD=$(git rev-parse -q --verify HEAD 2>/dev/null || echo none)
  KEY="$HD $(git hash-object --no-filters "$T/plan") $([ ! -f OVERVIEW.md ] || git hash-object --no-filters OVERVIEW.md) $([ ! -f .vid/face/sitting.json ] || git hash-object --no-filters .vid/face/sitting.json) $(sed -n 's/^export [^ ]* from=\([^ ]*\) .*/\1/p' .vid/tw/log 2>/dev/null | tail -n 1)"
  [ -z "$IFC" ] || [ ! -f "$P/data.js" ] || [ "$(cat "$P/.made" 2>/dev/null)" != "$KEY" ] || exit 0
fi

# --- which text: HEAD once init's end is recorded (or with no init at all, once PRD.md there is final), the working tree before it ----------
going() { [ ! -f .vid/spec-folder ] && [ ! -f .vid/tw/settings ] || return 1
  _i=$(awk '/^stage name=init / { if (/ state=start( |$)/) s = "on"; else if (/ state=end( |$)/) s = "off" } END { print s }' "$EV" 2>/dev/null || :)
  case $_i in on) return 0 ;; off) return 1 ;; esac
  ! git show HEAD:PRD.md 2>/dev/null | awk '/^## Ratifications/ { o = 1; next } o && /^## / { exit } o && index($0, " — final — ") { f = 1 } END { exit !f }'; }
W=$T/src; mkdir -p "$W" "$T/h"; ENDED=1; ! going || ENDED=''
FILES='PRD.md ARCHITECTURE.md DECISIONS.md STAGES.md INVENTORY.md PLAN.md DESIGN-BRIEF.md OVERVIEW.md'
: > "$T/scr"
if [ -n "$ENDED" ]; then
  git ls-tree -r HEAD > "$T/tree" 2>/dev/null || could 'HEAD could not be read'
  for f in $FILES $(sed 's/^[^	]*	//' "$T/tree" | grep '^PRD-HISTORY-[0-9-]*\.md$' || :); do ! git cat-file -e "HEAD:$f" 2>/dev/null || git show "HEAD:$f" > "$W/$f"; done
  [ ! -f OVERVIEW.md ] || cp OVERVIEW.md "$W/OVERVIEW.md"   # R3: the texts are the working tree's, always; one shows only where its `of:` fits this spec
  awk '{ p = $0; sub(/^[^\t]*\t/, "", p); if (p ~ /^design\/screens\/.*\.html$/) print substr($3, 1, 12) "\t" p }' "$T/tree" > "$T/scr"
else
  for f in $FILES PRD-HISTORY-[0-9]*.md; do [ ! -f "$f" ] || cp "$f" "$W/$f"; done
  { [ ! -d design/screens ] || find design/screens -name '*.html' -type f; } | sort > "$T/sf"
  [ ! -s "$T/sf" ] || git hash-object --no-filters --stdin-paths < "$T/sf" | cut -c1-12 | paste - "$T/sf" > "$T/scr"
fi
# same (APP-SAYS 6): exit 0 where there is a page to make and it reads the PRD.md and INVENTORY.md that stand in the working tree, else 1; nothing is printed or written
if [ "$CMD" = same ]; then [ -d .vid ] && [ -f "$W/OVERVIEW.md" ] && { [ -f "$TPL/index.html" ] || [ -f "$P/index.html" ]; } || exit 1
  for f in PRD.md INVENTORY.md; do if [ -f "$f" ]; then cmp -s "$f" "$W/$f" || exit 1; else [ ! -f "$W/$f" ] || exit 1; fi; done; exit 0; fi
[ -f "$W/PRD.md" ] || printf '# %s — PRD\n' "$(basename "$TOP")" > "$W/PRD.md"
[ -f "$W/OVERVIEW.md" ] || exit 0

# --- the facts, each from the script that has it (R3) -----------------------------------------------------------------------------------
NP=5; [ -z "$(awk '/^## /{exit} /^grammar:[ \t]*[0-9.]+[ \t]*$/{print; exit}' "$W/PRD.md")" ] || NP=4
( cd "$W" && ls PRD-HISTORY-*.md 2>/dev/null || : ) | awk '{ n = $0; sub(/^PRD-HISTORY-/, "", n); sub(/\.md$/, "", n); print substr(n, 1, 10), substr(n, 12) + 0, $0 }' | sort -k1,1 -k2,2n | sed 's/.* //' > "$T/hist"
: > "$T/ans"; : > "$T/feat"; : > "$T/oq"; : > "$T/seq"
sh "$HERE/prd.sh" --effective "$W/PRD.md" > "$T/eff" 2>/dev/null || could 'prd.sh --effective failed'
awk -v MODE=items -v NP="$NP" -f "$HERE/lib/overview-read.awk" "$T/eff" > "$T/items"
# shellcheck disable=SC2046
( cd "$W" && awk -v MODE=spec -v OUT="$T" -f "$HERE/lib/overview-read.awk" $(cat "$T/hist") PRD.md ) || could 'the PRD could not be read'
{ [ ! -f "$W/DECISIONS.md" ] || grep '^- \*\*D-[0-9]' "$W/DECISIONS.md" || :; } > "$T/dec"
{ [ ! -f "$W/DESIGN-BRIEF.md" ] || awk '/^```vid-design-manifest/ { b = 1; next } b && /^```/ { b = 0 } b && !/^#/' "$W/DESIGN-BRIEF.md"; } > "$T/man"
{ [ ! -f "$W/INVENTORY.md" ] || grep '^ *difference *|' "$W/INVENTORY.md" || :; } > "$T/dif"
{ [ ! -f "$W/STAGES.md" ] || cat "$W/STAGES.md"; } > "$T/cards"
# the choices ViD made and marked as its own, by the rule that counts them beside the owner's approvals (readings.sh)
: > "$T/own"; [ "$CMD" != page ] || [ ! -f "$HERE/readings.sh" ] || ( cd "$W" && sh "$HERE/readings.sh" own ) > "$T/own" 2>/dev/null || :
# the cuts to choose from: kept here, the recommended one read as the plan until their folder is gone
if [ "$CMD" = page ] && [ $# -gt 0 ]; then mkdir -p "$P"; rm -rf "${P:?}/cuts"; i=0; for d; do i=$((i + 1)); mkdir -p "$P/cuts/$i"
  for f in STAGES.md PRD.md INVENTORY.md; do [ ! -f "$d/$f" ] || cp "$d/$f" "$P/cuts/$i/$f"; done; done; fi
CW=$W; ASKED=''; [ ! -d "$P/cuts/1" ] || { CW=$T/cut; ASKED=1; mkdir -p "$CW"; for f in STAGES.md PRD.md INVENTORY.md; do [ ! -f "$P/cuts/1/$f" ] || cp "$P/cuts/1/$f" "$CW/$f"; done; { [ ! -f "$CW/STAGES.md" ] || cat "$CW/STAGES.md"; } > "$T/cards"; }
: > "$T/counts"; : > "$T/table"; CUT=''; [ ! -f "$CW/STAGES.md" ] || CUT=1
# ONE: the plan is one stage, so there is no STAGES.md (R13): recommended in a cut, or picked (its event), or the spec's as it stands after init
ONE=''; if [ -z "$CUT" ] && [ -f "$CW/INVENTORY.md" ]; then if [ -n "$ENDED" ] || [ -d "$P/cuts/1" ] || grep -q '^stage-cut ' "$EV" 2>/dev/null; then ONE=1; CUT=1; fi; fi
if [ "$CMD" = page ] && [ -f "$CW/INVENTORY.md" ]; then
  # in a folder of no repository, so nothing is kept anywhere for it
  ( cd "$CW" && GIT_CEILING_DIRECTORIES=$(cd .. && pwd -P) && export GIT_CEILING_DIRECTORIES && sh "$HERE/stages.sh" counts > "$T/counts" 2> "$T/cerr" && sh "$HERE/stages.sh" table > "$T/table" 2>/dev/null ) || { : > "$T/counts"; : > "$T/table"; echo "ViD overview: no numbers of the stages and tests: $(head -n 1 "$T/cerr" 2>/dev/null)" >&2; }
fi
# the hashes, in one call of git; mods: the rows of ARCHITECTURE.md's module table alone, the first whose head says Module, in whatever column (INIT-TRY-FIXES T8)
A=/dev/null; [ ! -f "$W/ARCHITECTURE.md" ] || A=$W/ARCHITECTURE.md
: > "$T/ids"; : > "$T/mods"
awk -F'\t' -v M="$T/mods" -v D="$T/h" -v L="$T/ids" -v ONE="$ONE" 'function ws(s) { gsub(/[ \t\r]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return s }
  function cell(s) { gsub(/`/, "", s); return ws(s) }
  function put(id, s) { if (id == "" || (id in S)) return; S[id] = 1; n++; print s > (D "/" n); close(D "/" n); print id > L; print D "/" n > (L ".f") }
  { sub(/\r$/, "") } K == "items" { if ($1 ~ /^(REQ|INV)-/) put($1, $4 "\n" $5 "\n" $6); next } K == "ans" { put($1, $4 "\n" $5); next } K == "feat" { put($1, $2 " | " $3); next }
  K == "dif" { split($0, c, "|"); if (ws(c[2]) ~ /^DIF-[0-9]+$/) put(ws(c[2]), ws($0)); next }
  K == "dec" { match($0, /D-[0-9]+/); put(substr($0, RSTART, RLENGTH), ws($0)); next } K == "cards" { if (/^[ \t]*STAGE-[0-9]+[ \t]*\|/) { x = $0; sub(/\|.*/, "", x); put(ws(x), ws($0)) } next }
  K == "arch" { if (/^[ \t]*```/) f = !f; if (f || !/^[ \t]*\|/) { tb = mc = 0; next } nc = split($0, c, "|"); if (!tb++ && !nm) for (i = nc - 1; i > 1; i--) if (cell(c[i]) == "Module") mc = i
    x = cell(c[mc ? mc : 2]); if (x !~ /^:?-*:?$/) { put(x, ws($0)); if (mc && tb > 1 && x !~ /^[{][{]/) { nm++; print x > M } } }
  END { if (ONE) put("STAGE-1", "one stage") }' \
  K=items "$T/items" K=ans "$T/ans" K=feat "$T/feat" K=dec "$T/dec" K=dif "$T/dif" K=cards "$T/cards" K=arch "$A"
: > "$T/hash"; [ ! -s "$T/ids" ] || git hash-object --no-filters --stdin-paths < "$T/ids.f" | cut -c1-12 | paste "$T/ids" - > "$T/hash"
# the drawing behind each view a text names: the file that holds that state, and its hash (a walk's entry and a feature's note are written from it)
: > "$T/files"
awk '/^screen:/ { s = $0; sub(/^screen:[ \t]*/, "", s); sub(/[ \t\r]+$/, "", s); if (!(s in d)) { d[s] = 1; print s } }' "$W/OVERVIEW.md" > "$T/ask"
while IFS= read -r s; do
  sc=${s%% / *}; sa=${s#* / }; f=''; h=''
  while IFS='	' read -r _h _f; do _b=${_f##*/}; case $_b in "$sc"[!A-Za-z0-9]*) ;; *) continue ;; esac
    [ -n "$f" ] || { f=$_f; h=$_h; }
    if [ -n "$ENDED" ]; then git show "HEAD:$_f" > "$T/one"; else cp "$_f" "$T/one"; fi
    ! grep -qF "data-state=\"$sa\"" "$T/one" || { f=$_f; h=$_h; break; }; done < "$T/scr"
  [ -z "$f" ] || printf '%s\t%s\t%s\n' "$s" "$h" "$f" >> "$T/files"; done < "$T/ask"
awk -F'\t' '{ print $1 "\t" $2 }' "$T/files" >> "$T/hash"
AR=''; [ "$A" = /dev/null ] || AR=1
over() { awk -v DO="$1" -v ENDED="$ENDED" -v ARCH="$AR" -v CUT="$CUT" -v ASKED="$ASKED" -v STAMP="${STAMP:-0}" -v ASKN="${ASKN:-0}" -v ASKP="${ASKP:-0}" -v PHASES="${PHASES:-}" -v FINAL="${FINAL:-}" \
  -v AT="${AT:-}" -v FROM="${FROM:-}" -v COMMIT="${COMMIT:-}" -v CDATE="${CDATE:-}" -v TEAM="${TEAM:-}" -v TDATE="${TDATE:-}" -v PLANNED="${PLANNED:-}" -v PLANAT="${PLANAT:-}" -f "$HERE/lib/overview.awk" \
  K=words "$T/words" K=points "$T/points" K=hash "$T/hash" K=mod "$T/mods" K=items "$T/items" K=ans "$T/ans" K=feat "$T/feat" K=oq "$T/oq" K=seq "$T/seq" K=dec "$T/dec" K=man "$T/man" K=pic "$T/pics" K=counts "$T/counts" K=table "$T/table" K=cards "$T/cards" K=plan "$T/plan" K=dif "$T/dif" K=own "$T/own" K=ov "$W/OVERVIEW.md"; }
: > "$T/pics"; : > "$T/words"; : > "$T/points"
case $CMD in owed) over owed; exit 0 ;; check) over check > "$T/bad"; cat "$T/bad"; [ ! -s "$T/bad" ] || exit 1; exit 0 ;; esac

# --- the page (R4 to R8) -------------------------------------------------------------------------------------------------------------------
[ ! -L .vid/pages ] && [ ! -L "$P" ] && [ ! -L "$P/img" ] || could 'its folder is a link to another place'
mkdir -p "$P/img" 2>/dev/null || could 'its folder could not be written'
for f in index.html app.js app.css; do if [ -f "$TPL/$f" ]; then cmp -s "$TPL/$f" "$P/$f" || { cp "$TPL/$f" "$P/.$f.$$" && mv "$P/.$f.$$" "$P/$f"; } || could "$f could not be written"; elif [ ! -f "$P/$f" ]; then could "$f is not beside this script (the plugin's own copy brings it)"; fi; done
# the end of the sequence is the wording in force, or it is said (R15)
awk -F'\t' 'NR == FNR { if ($1 == "E") w[$2] = $3 FS $4 FS $5; next } w[$1] != $4 FS $5 FS $6 { o = o " " $1 } END { if (o != "") print "ViD overview: the appends do not end in the wording in force:" o }' "$T/seq" "$T/items" >&2
# the pictures (R7): one a state, named by screen, state and the file's hash; one no text asks for any more goes
: > "$T/want"; : > "$T/todo"
while IFS='	' read -r s h f; do sc=${s%% / *}; sa=${s#* / }
  b=$(printf '%s' "$sc-$sa-$h" | tr -c 'A-Za-z0-9_-' '-'); i=''; for x in png jpg jpeg webp; do [ ! -f "$P/img/$b.$x" ] || { i=img/$b.$x; break; }; done
  a=''; [ ! -f "$P/img/$b.at" ] || a=$(awk 'NR == 1 && NF == 4 && $0 !~ /[^0-9. ]/ { print $1 "," $2 "," $3 "," $4 }' "$P/img/$b.at"); echo "$b" >> "$T/want"
  printf '%s\t%s\t%s\t%s\n' "$s" "$i" "$f" "$a" >> "$T/pics"; [ -n "$i" ] || echo "picture $s | $TOP/$f | $TOP/$P/img/$b.png" >> "$T/todo"; done < "$T/files"
for x in "$P/img"/*; do [ -f "$x" ] || continue; y=${x##*/}; grep -qxF -- "${y%.*}" "$T/want" || rm -f "${P:?}/img/${y:?}"; done
# where the work stands: the stops of the map, and the sitting that waits, in its own words
cur=10; ASK=''; ASKN=0; s=''; : > "$T/points"
if [ -z "$ENDED" ]; then cur=$(sh "$HERE/face.sh" current 2>/dev/null || :); cur=${cur:-1}; sh "$HERE/face.sh" waiting > "$T/wait" 2>/dev/null || : > "$T/wait"
  [ ! -s "$T/wait" ] || { s=$(sed -n '1s/	.*//p' "$T/wait"); at=$(sed -n '1s/^[^	]*	\([0-9]*\)	.*/\1/p' "$T/wait"); ASK=$(sed -n '1s/^[^	]*	[0-9]*	//p' "$T/wait"); ASKN=$(($(grep -c . "$T/wait") - 1)); }
  # the design's two rulings stand on no other page: their points go in as sitting.json has them (APP-SAYS 4); in a text a quote has its backslash, so the key is found once
  case $s in design-gaps|design-lines) sed -n 's/.*[^\\]"sections":\(\[.*\]\)}$/\1/p' .vid/face/sitting.json > "$T/points" ;; esac; fi
# phase <stop> <sitting>: the phase it is in; the tidied requirements belong to the whole product, and so does the work after the yes to them
phase() { case $1 in 1|2|3) echo 1 ;; 4|5) echo 2 ;; 6|7) echo 3 ;; 8) case $2 in consolidation) echo 5 ;; '') if grep -q '	What consolidation changed: ' .vid/face/agreed 2>/dev/null; then echo 5; else echo 4; fi ;; *) echo 4 ;; esac ;; 9) case $2 in stages*) echo 6 ;; '') [ -n "$CUT" ] && echo 6 || echo 5 ;; *) echo 5 ;; esac ;; *) echo 7 ;; esac; }
# the work is at the later of the waiting sitting's phase and its own, so a corrected drawing asked at a later stop takes back no phase (INIT-FIXES-5 F3)
if [ -z "$s" ]; then p=$(phase "$cur" ''); ASKP=0; else ASKP=$(phase "$at" "$s"); p=$ASKP; [ "$cur" -le "$at" ] || { p=$(phase "$cur" ''); [ "$p" -ge "$ASKP" ] || p=$ASKP; }; fi
i=0; PHASES=''; while [ $i -lt 6 ]; do i=$((i + 1)); if [ $i = "$ASKP" ]; then x=asks; elif [ $i -lt $p ]; then x=done; elif [ $i -gt $p ]; then x=coming; else x=work; fi; PHASES="$PHASES $x"; done
# a later cut is being chosen (R13): the page never calls it approved; no sitting is written for it, so there is no `ask`
[ -z "$ENDED" ] || [ ! -d "$P/cuts/1" ] || PHASES="${PHASES% *} asks"
echo PRD.md >> "$T/hist"
FINAL=$(while IFS= read -r f; do awk '/^## Ratifications/ { o = 1; next } o && /^## / { exit } o && index($0, " — final — ") { print substr($2, 1, 10) }' "$W/$f"; done < "$T/hist" | sort | head -n 1)
STAMP=$(date +%s); o=$(sed -n 's/.*"stamp":\([0-9]*\).*/\1/p' "$P/stamp.js" 2>/dev/null || :); [ "${o:-0}" -lt "$STAMP" ] || STAMP=$((o + 1))
AT=$(date -u '+%Y-%m-%d %H:%M UTC'); FROM='working tree'; COMMIT=''; CDATE=''; TEAM=''; TDATE=''; PLANAT=''; PLANNED=''; [ ! -f "$W/PLAN.md" ] || PLANNED=1
[ -z "$ENDED" ] || { FROM=HEAD; COMMIT=$(git rev-parse --short=12 HEAD); CDATE=$(git log -1 --format=%cd --date=short HEAD); }
# GitHub manual: the spec the team works from, when it is an older one than this (R3)
if grep -q '^setup-answered key=github-mode value="manual"' .vid/plan/setup 2>/dev/null; then x=$(sed -n 's/^export [^ ]* from=\([^ ]*\) .*/\1/p' .vid/tw/log 2>/dev/null | tail -n 1)
  if [ -n "$x" ] && git cat-file -e "$x^{commit}" 2>/dev/null; then EX=$(sed -n "s/^EXPORTP='\(.*\)'$/\1/p" "$HERE/lib.sh" | head -n 1)
    # shellcheck disable=SC2086
    git diff --quiet "$x" HEAD -- $EX || { TEAM=$(git rev-parse --short=12 "$x"); TDATE=$(git log -1 --format=%cd --date=short "$x"); }; fi; fi
[ ! -s "$T/plan" ] || PLANAT=$(sed -n 's/^plan-change .* at=\([0-9-]*\)T.*/\1/p' "$EV" 2>/dev/null | tail -n 1)
# words with a backslash go in by a file, so awk reads them as they stand
{ printf 'NAME\t'; sed -n 's/^# //p' "$W/PRD.md" | head -n 1 | sed -e 's/ — PRD$//' -e 's/ - PRD$//'; printf 'ASK\t%s\n' "$ASK"; } > "$T/words"
{ printf 'window.OVERVIEW='; over data | tr -d '\n'; echo ';'; } > "$P/.data.$$"
V=$(sed -n 's/.*"kind":"spec","version":\([0-9]*\).*/\1/p' "$P/.data.$$")
case $V:$(tail -c 5 "$P/.data.$$") in [0-9]*:*']};') ;; *) rm -f "${P:?}/.data.$$"; could 'its data could not be put together' ;; esac
mv "$P/.data.$$" "$P/data.js"; printf 'window.OVERVIEW_STAMP={"version":%s,"stamp":%s};\n' "$V" "$STAMP" > "$P/.stamp.$$"; mv "$P/.stamp.$$" "$P/stamp.js"; printf '%s\n' "$KEY" > "$P/.made"
[ -z "$IFC" ] || exit 0
echo "overview: $(awk '/^## product/ { p = 1; next } /^## / { p = 0 } p && /^name:/ { sub(/^name:[ \t]*/, ""); print; f = 1; exit } END { if (!f) print "The plan" }' "$W/OVERVIEW.md") | $TOP/$P/index.html | version $V"
cat "$T/todo"
over owed
exit 0
