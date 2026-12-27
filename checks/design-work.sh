#!/bin/sh
# Purpose: ViD's design round in ticket mode, kept out of the working tree until its draft. A round lasts hours, and the
# commit check refuses every commit while design/, DESIGN-BRIEF.md or a law file such as INVENTORY.md is changed and not
# staged, so what a round writes in the spec waits in a work copy, and other drafts land meanwhile.
#   conversation  the sign of a conversation of its own beside the run's, the design's or a contract's: `session <id>`
#                 ($CLAUDE_CODE_SESSION_ID) appended to .vid/design/conversation, once; refused without an id. ViD's
#                 re-entry and re-read hooks leave a listed session alone. Never run in the run's own conversation.
#   start         opens the work copy at HEAD. One already open is kept as it stands (said in a line), unless the draft it
#                 made has landed, when a new one is opened.
#   draft --why "<line>" --review <file> [--plan <file>] [--delta <name>]
#                 the draft step, with no wait between its parts: if design/ or DESIGN-BRIEF.md changed on HEAD since the
#                 work copy's commit, it stops with a line, nothing written (exit 3); if design/ or a brief differs from HEAD
#                 in the tree, a file HEAD does not hold included, it is refused, nothing written. Else (a delta: `design-delta.sh merge
#                 .vid/design-delta/<name>` first) the work copy's design files and briefs that differ from that commit
#                 are copied in, the design/ files it no longer holds removed, and its edits applied to the files as the
#                 tree holds them (HEAD's, with any change of the caller's own, an add's), so a change another landing made
#                 meanwhile is kept; then `land.sh draft` with the same --why, --review and --plan, and `--replaces <n>`
#                 when this work copy's earlier draft is still open. Refused anywhere, every path it wrote is put back as
#                 it was before the step and the work copy stays; land.sh's exit is its own.
# The work copy, .vid/design/work/:
#   base                              the commit the round started from
#   DESIGN-BRIEF.md                   copied from HEAD at start, when HEAD holds them; the round writes them here
#   DESIGN-AMENDMENT-BRIEF.md
#   design/                           HEAD's design/ at start, whole; the round's reconcile makes it the canvas's set here,
#                                     so the courts read it as a pack: sh checks/design-join.sh .vid/design/work/DESIGN-BRIEF.md
#                                     .vid/design/work/design/screens
#   prd.edits                         the PRD append and its rulings: an edits file for checks/prd-apply.sh
#   edits                             the other files' lines, one a line, applied in order:
#       row <file> | <full row>       replaces the row of the same id in the file's block (vid-inventory in INVENTORY.md,
#                                     vid-stages in STAGES.md, else its first vid- block), or adds it at the block's end;
#                                     the id is the first field, the second for rule, difference, exception, suppression,
#                                     hostility and seam lines
#       line <file> | <full line>     adds the line at the file's end, unless the file holds it already
#                                     <file>: INVENTORY.md, STAGES.md, GRADING-CHECKLIST.md, DECISIONS.md, ARCHITECTURE.md
#   plan                              in GitHub auto, the plan block for the new rows, as land.sh draft --plan takes it;
#                                     draft passes it when no --plan is given
#   drafted                           the number of the draft it made
# Usage: sh checks/design-work.sh conversation | start | draft …   (at the repository's top; exit 1 refused, 2 usage, 3 stopped)
# serves: both
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
WK=.vid/design/work
die() { echo "ViD design-work: $*" >&2; exit 2; }
ref() { echo "ViD design-work: refused — $*" >&2; exit 1; }
cmd=${1:-}; [ $# -eq 0 ] || shift
case $cmd in
conversation)
  _t=$HERE/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"   # which tool this is, and in Codex the conversation's name (SPEC-ON-CODEX R1)
  id=${CLAUDE_CODE_SESSION_ID:-}; [ -n "$id" ] || ref 'no session id (CLAUDE_CODE_SESSION_ID): this conversation cannot be told apart; nothing written'
  mkdir -p .vid/design; grep -qxF "session $id" .vid/design/conversation 2> /dev/null || echo "session $id" >> .vid/design/conversation
  echo "a conversation of its own: session $id"; exit 0 ;;
start)
  if [ -f "$WK/base" ]; then n=$(cat "$WK/drafted" 2> /dev/null || :)
    if [ -z "$n" ] || [ ! -f ".vid/decide/drafts/$n/landed" ]; then echo "work copy open since $(cut -c1-12 "$WK/base"): $WK"; exit 0; fi
    rm -rf "$WK"; fi
  H=$(git rev-parse -q --verify HEAD) || ref 'no commit: the work copy starts from HEAD'
  rm -rf "$WK.new"; mkdir -p "$WK.new"
  if git cat-file -e "HEAD:design" 2> /dev/null; then git archive HEAD design | tar -x -C "$WK.new" || { rm -rf "$WK.new"; ref "HEAD's design/ could not be copied"; }; fi
  for f in DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do ! git cat-file -e "HEAD:$f" 2> /dev/null || git show "HEAD:$f" > "$WK.new/$f"; done
  echo "$H" > "$WK.new/base"; mv "$WK.new" "$WK"; echo "work copy at $(printf %.12s "$H"): $WK"; exit 0 ;;
draft) ;;
*) die 'usage — sh checks/design-work.sh conversation | start | draft --why "<line>" --review <file> [--plan <file>] [--delta <name>]' ;;
esac
WHY=''; RV=''; PL=''; DL=''
while [ $# -ge 2 ]; do case $1 in --why) WHY=$2 ;; --review) RV=$2 ;; --plan) PL=$2 ;; --delta) DL=$2 ;; *) die "unknown $1" ;; esac; shift 2; done
[ $# -eq 0 ] && [ -n "$WHY" ] && [ -n "$RV" ] || die 'usage — sh checks/design-work.sh draft --why "<line>" --review <file> [--plan <file>] [--delta <name>]'
[ -n "$PL" ] || [ ! -s "$WK/plan" ] || PL=$WK/plan
[ -f "$WK/base" ] || ref "no work copy: the round opens one first (sh checks/design-work.sh start)"
B=$(cat "$WK/base"); git rev-parse -q --verify "$B^{commit}" > /dev/null || ref "the work copy's commit $B is not in this repository"
[ -z "$DL" ] || [ -f ".vid/design-delta/$DL/DESIGN-DELTA-BRIEF.md" ] || ref "--delta $DL: no .vid/design-delta/$DL/DESIGN-DELTA-BRIEF.md"
MV=$(git diff --name-only "$B" HEAD -- design DESIGN-BRIEF.md | head -n 3 | paste -sd ',' -)
if [ -n "$MV" ]; then echo "ViD design-work: stopped — design/ or DESIGN-BRIEF.md changed on HEAD since the round began at $(printf %.12s "$B") ($MV): the round's design is not put over it; nothing written, the work copy kept. Tell the owner." >&2; exit 3; fi
DT=$( { git diff --name-only HEAD -- design DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; git ls-files --others --exclude-standard -- design/ DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; } | head -n 3 | paste -sd ',' -)
[ -z "$DT" ] || ref "design/ or a design brief differs from HEAD in the tree ($DT): put it back first; nothing written"
if [ -n "$(git ls-tree --name-only "$B" -- design)" ] && [ ! -d "$WK/design" ]; then ref "the work copy holds no design/, and $(printf %.12s "$B") does: nothing written"; fi
T=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "design-work.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
EF='INVENTORY.md STAGES.md GRADING-CHECKLIST.md DECISIONS.md ARCHITECTURE.md'
# the files besides design/ and the briefs it may write, kept as they stand, for the put-back
for f in PRD.md $EF; do if [ -f "$f" ]; then cp "$f" "$T/k-$f"; fi; done
back() { git checkout -q HEAD -- design 2> /dev/null || :
  git ls-files -z --others --exclude-standard -- design/ | tr '\0' '\n' | while IFS= read -r p; do [ -z "$p" ] || rm -f -- "$p"; done
  for f in DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do if git cat-file -e "HEAD:$f" 2> /dev/null; then git checkout -q HEAD -- "$f"; else rm -f "$f"; fi; done
  for f in PRD.md $EF; do if [ -f "$T/k-$f" ]; then cp "$T/k-$f" "$f"; else rm -f "$f"; fi; done; }
stop() { back; echo "ViD design-work: refused — $*; every path put back as it was, the work copy kept" >&2; exit 1; }
if [ -n "$DL" ]; then sh "$HERE/design-delta.sh" merge ".vid/design-delta/$DL" > "$T/mg" 2>&1 || { cat "$T/mg" >&2; stop "the delta's merge refused"; }; cat "$T/mg"; fi
# the design files and briefs that differ from the round's commit, copied in; a design/ file the work copy no longer holds, removed
same() { [ "$(git rev-parse -q --verify "$B:$1" 2> /dev/null || :)" = "$(git hash-object "$WK/$1")" ]; }
if [ -d "$WK/design" ]; then ( cd "$WK" && find design -type f ) > "$T/wd"; else : > "$T/wd"; fi
while IFS= read -r p; do same "$p" && continue; mkdir -p "$(dirname "$p")" && cp "$WK/$p" "$p" || stop "$p could not be copied in"; done < "$T/wd"
git ls-tree -r -z --name-only "$B" -- design/ | tr '\0' '\n' | while IFS= read -r p; do [ -z "$p" ] || [ -f "$WK/$p" ] || rm -f -- "$p"; done
for f in DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md; do if [ -f "$WK/$f" ] && ! same "$f"; then cp "$WK/$f" "$f" || stop "$f could not be copied in"; fi; done
# the edits, on the files as the tree holds them
if [ -s "$WK/prd.edits" ]; then sh "$HERE/prd-apply.sh" PRD.md "$WK/prd.edits" > "$T/pa" 2>&1 || { cat "$T/pa" >&2; stop 'the PRD edits were refused'; }; fi
if [ -s "$WK/edits" ]; then n=0
  while IFS= read -r l || [ -n "$l" ]; do n=$((n + 1)); case $l in ''|'#'*) continue ;; esac
    op=${l%% *}; r=${l#* }; f=${r%% |*}; v=${r#*| }
    case " $EF " in *" $f "*) ;; *) stop "edits line $n: $f is not a file the round's edits change" ;; esac
    [ "$f" != "$r" ] && [ -f "$f" ] || stop "edits line $n is out of form, or $f is missing"
    case $op in
      line) grep -qxF -- "$v" "$f" || printf '%s\n' "$v" >> "$f" ;;
      row) b=vid-; [ "$f" != INVENTORY.md ] || b=vid-inventory; [ "$f" != STAGES.md ] || b=vid-stages
        V=$v awk -v b="$b" 'function key(l,   a, k) { split(l, a, "|"); k = a[1]; gsub(/^[ \t]+|[ \t]+$/, "", k)
              if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) { k = a[2]; gsub(/^[ \t]+|[ \t]+$/, "", k) } return k }
            BEGIN { v = ENVIRON["V"]; K = key(v) }
            m == 0 && index($0, "```" b) == 1 { m = 1; print; next }
            m == 1 && /^```[ \t]*$/ { if (!d) print v; d = 1; m = 2; print; next }
            m == 1 && !d && key($0) == K { print v; d = 1; next }
            { print } END { exit !d }' "$f" > "$T/ed" && cp "$T/ed" "$f" || stop "edits line $n: $f has no $b block for the row" ;;
      *) stop "edits line $n: $op is neither row nor line" ;;
    esac
  done < "$WK/edits"; fi
RP=''; o=$(cat "$WK/drafted" 2> /dev/null || :)
if [ -n "$o" ] && [ -f ".vid/decide/drafts/$o/base" ]; then RP=$o; for z in landed declined replaced; do [ ! -f ".vid/decide/drafts/$o/$z" ] || RP=''; done; fi
rc=0; sh "$HERE/land.sh" draft --review "$RV" --why "$WHY" ${PL:+--plan "$PL"} ${RP:+--replaces "$RP"} > "$T/ld" || rc=$?
cat "$T/ld"
if [ "$rc" -ne 0 ]; then back; echo "ViD design-work: the draft was refused; every path put back as it was, the work copy kept" >&2; exit "$rc"; fi
sed -n 's/^draft \([0-9][0-9]*\)$/\1/p' "$T/ld" | head -n 1 > "$WK/drafted"
exit 0
