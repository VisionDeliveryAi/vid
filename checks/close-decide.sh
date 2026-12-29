#!/bin/sh
# Purpose: close.sh's part — the one reader of an ask, for the step close and a stage's C3, CS, CR and CP (FB-2 C3). Sourced by checks/close.sh beside it, never run alone: its functions share close.sh's shell, records and variables.
# serves: tickets
akey() { sed -n "s/^$1$TAB//p" "$K/ask" | head -n 1; }
# drop <key> <file>: the file's lines keyed <key> (its first tab field) removed (0.26.10.29.1, R2)
drop() { [ -f "$2" ] || return 0; awk -F'\t' -v c="$1" '$1 != c' "$2" > .vid/round/dr && put "$2" < .vid/round/dr; }
item() { grep -qxF "$1" "$K/items" 2>/dev/null || { echo "$1" >> "$K/items"; ev "close-item step=$s what=$(printf %s "$1" | cut -d' ' -f1-2 | tr ' ' '-')"; }; }
# a red row's one line in the handed record, its mark kept; one accepted till now is on .vid/decide/record from then on, as decide.sh puts it there, so that the
# ticket writer still knows it for an older row (docs/specs/STEP-TESTS-SPEC.md, R2)
hfail() { ! grep -q "^row $1 accepted" "$HAND" || grep -qxF "$1" "$D/record" 2>/dev/null || echo "$1" >> "$D/record"
  m=$(sed -n "s/^row $1 [^ ]* \(fault-proven\).*/\1/p" "$HAND" | tail -n 1); { grep -v "^row $1 " "$HAND" || true; printf 'row %s failing%s | stand-in: %s #%s\n' "$1" "${m:+ $m}" "${HL:-close}" "$n"; } > .vid/round/h || exit 1; put "$HAND" < .vid/round/h || exit 1; }
# PB-5: a stage's staging run whose tests cannot run there, GitHub auto. cnl <row>: the row's could-not-run fix line of this stage, its
# stand-in apart: the handed fix line whose words for it begin `could not run there:` and whose label is `CS #<n> of stage <N>:`, matched
# whole. cnst <row>: none, unpublished, open <n>, merged <n> (held by the run's commit), after <n> (merged, not in it), withdrawn <n> (by a
# plan change, or an amendment that took the row out)
cnl() { awk -v r="$1" -v L="^CS #[0-9]+ of stage $STG:" '/^fix / { l = $0; sub(/[ \t]*[|][ \t]*stand-in.*$/, "", l); n = split(l, p, /[ \t]*[|][ \t]*/); if (n < 3 || !index(" " p[1] " ", " " r " ") || p[3] !~ L) next
    m = split(p[2], q, "; "); for (i = 1; i <= m; i++) if (index(q[i], r ": could not run there: ") == 1) c = l } END { if (c != "") print c }' "$HAND" 2>/dev/null; }
cnst() { _l=$(cnl "$1"); [ -n "$_l" ] || { echo none; return 0; }; _t=$(fixt "$(printf '%s' "$_l" | cksum | cut -d' ' -f1)"); [ -n "$_t" ] || { echo unpublished; return 0; }
  if gone "$_t" || ! awk -v n="$_t" -v r="$1" '($1 == "published" || $1 == "amended") && $2 == n { for (i = 3; i <= NF; i++) if ($i ~ /^rows=/) w = substr($i, 6) } END { exit !index("," w ",", "," r ",") }' "$LOG"; then echo "withdrawn $_t"; return 0; fi
  _m=$(mrg "$_t" | cut -d' ' -f2); if [ -z "$_m" ]; then echo "open $_t"; elif anc "$_m" "$(akey commit)"; then echo "merged $_t"; else echo "after $_t"; fi; }
# unrun <chunk> <attempt> <its unfinished rows>: at the second loss, R the rows that could not run in this attempt and the one before; every
# unfinished row in R and none the owner's: the fix line written (or kept), the chunk in waits-fix, `close-unrun`; else exit 1, UW the
# words for the owner, row by row, when a row of R has a fix
unrun() { UW=''; { [ -n "$CSM" ] && [ "${CK:-cs}" = cs ] && ! manual; } || return 1
  R=$(awk -v c="$1" -v a="$2" '$1 == c && $2 == a { u = $4 } $1 == c && $2 != a { p = $4 } END { n = split(u, x, ","); m = split(p, y, ","); for (j = 1; j <= m; j++) P[y[j]] = 1; for (i = 1; i <= n; i++) if (x[i] in P) print x[i] }' "$K/lostsig" | sort -u)
  R=$(for x in $R; do limited "$x" || echo "$x"; done)
  [ -n "$R" ] && for x in $3; do printf '%s\n' "$R" | grep -qxF "$x" || return 1; done || return 1
  awk -F'\t' -v c="$1" -v SF="$D/state" "$LIMB"'$1 == "row" && $2 == c && !($4 in L) && $5 != "passed" && $5 != "failed" && $5 != "could not run" { f = 1 } END { exit f }' "$K/read" || return 1   # every engine's: none not run
  hrows "$s" "$(akey commit)" > .vid/round/ow0; o=''; nw=''; tk=''; for r in $R; do st=$(cnst "$r"); w=$(sed -n "s/^row $r \([^ |]*\).*/\1/p" "$HAND" | tail -n 1)
    case $st in none) UW="$UW; $r: no fix yet"; nw="$nw $r" ;; merged*) UW="$UW; $r still cannot run after its fix #${st#* }"; o=1 ;; withdrawn*) UW="$UW; $r: its fix ticket #${st#* } was withdrawn"; o=1 ;; after*) UW="$UW; $r: its fix #${st#* } merged after this build was named"; tk=${tk:-${st#* }} ;; unpublished) UW="$UW; $r: its fix line is not published yet" ;; *) UW="$UW; $r: its fix #${st#* } is open"; tk=${tk:-${st#* }} ;; esac
    { awk -F'\t' -v r="$r" '$3 == r { f = 1 } END { exit !f }' "$K/failed" || [ "$w" = failing ] || [ "$w" = held ] || { grep -qxF "$r" .vid/round/ow0 && case $st in open*|after*) false ;; *) true ;; esac; }; } && o=1; done
  [ -z "$o" ] || { printf '%s' "$UW" | grep -q 'fix #\|fix line\|fix ticket' || UW=''; UW=${UW#; }; return 1; }
  if [ -n "$nw" ]; then wh=''; for r in $nw; do wh="$wh${wh:+; }$r: could not run there: its test in $(awk -F'\t' -v r="$r" '$1 == "row" && $4 == r && $5 == "could not run" && !s[$3]++ { printf "%s%s", (c++ ? ", " : ""), $3 }' "$K/read")"; done
    lk=$(awk -F'\t' -v R=" $nw " -v n="$n" 'FILENAME == ARGV[1] { split($0, x, "|"); at[x[1]] = x[3]; next } $1 == "row" && $5 == "could not run" && index(R, " " $4 " ") && !s[$2]++ { printf "%sreq-%s-%s-%s", (c++ ? ", " : ""), n, $2, at[$2] }' "$K/chunks" "$K/read")
    echo "fix$nw | $wh | $LB: $lk | stand-in: RM" >> "$HAND"; ev "close-unrun-fix step=$s issue=$n rows=$(echo $nw | tr ' ' ,)"; fi
  awk -v c="$1" '!($1 == "lost" && $2 == c)' "$K/items" > .vid/round/ui && put "$K/items" < .vid/round/ui || exit 1   # an earlier loss of the chunk, its question, goes with it
  printf '%s\t%s\n' "$1" "$(echo $R)" >> "$K/waits-fix"; ev "close-unrun step=$s chunk=$1"; echo "close-unrun $s $1 $(echo $R) #${tk:-unpublished}"; }
# R4: each row of the ask green or red; after the first ask, against the step's last close
numbers() { awk -F'\t' -v SF="$D/state" "$LIMB"' $1 == "row" && !($4 in L) { if ($5 == "failed") r[$4] = "red"; else if (r[$4] != "red") r[$4] = ($5 == "passed" && r[$4] != "-") ? "green" : "-" } END { for (y in r) if (r[y] != "-") print y "\t" r[y] }' "$K/read" | sort > "$SX/nr" || exit 1; put "$K/result" < "$SX/nr" || exit 1
  p=$(for P in $(prior); do [ -f "$P/result" ] && echo "$P"; done | tail -n 1); [ -n "$p" ] || return 0
  awk -F'\t' 'NR == FNR { b[$1] = $2; next } { if ($2 == "red" && b[$1] == "green") g++; else if ($2 == "red" && b[$1] == "red") o++; else if ($2 == "green" && b[$1] == "red") f++ } END { printf "regressions introduced %d · defects still open %d · fixed %d\n", g, o, f }' "$p/result" "$K/result" > "$SX/nn" || exit 1; put "$K/numbers" < "$SX/nn" || exit 1
  echo "close-numbers $s $k $(cat "$K/numbers")"; ev "close-numbers step=$s ask=$k $(tr -d '·' < "$K/numbers" | awk '{ print "regressions=" $3, "open=" $7, "fixed=" $9 }')"; }   # fields: regressions= open= fixed=
# FB-7 A1: heldrow: the row that holds the build of this full run or staging run (bheld), else exit 1. heldsay: such a run is not read as
# passed, what it paid apart: `close-held <run> <row>`, said once a row
heldrow() { [ -n "$STG" ] && { [ -z "$CSM" ] || [ "${CK:-cs}" = cs ]; } || return 1; _hf=$K; [ -z "$CSM" ] || _hf=$SD/$STG/$CSM; bheld "$STG" "$_hf"; }
heldsay() { [ -n "$HR" ] || return 1; _hr=$HR
  [ -z "$CSM" ] || cs_paid; grep -qxF "$_hr" "$K/held" 2>/dev/null || { echo "$_hr" >> "$K/held"; echo "close-held $s $_hr"; }; return 0; }
cmd_decide() { s=$1; KD=$C/$s; k=$(nk "$s"); [ -n "$k" ] || die "no close is out for $s"; closed "$s" && return 0; STG=''; HL=''; LB=''; EVS=''; CSM=''; RA="--step $s"; decide_k; }
# prior: the folders of the earlier asks, oldest first: a step's or C3's by number; CS's (v0.26.10.26.2) the stage's earlier candidates' cs
prior() { if [ -n "$CSM" ]; then for j in $(ls "$SD/$STG" | grep -E '^[0-9]+$' | sort -n); do [ "$j" -lt "$CSM" ] && [ -f "$SD/$STG/$j/${CK:-cs}/ask" ] && echo "$SD/$STG/$j/${CK:-cs}"; done
  else for j in $(ls "$KD" | grep -E '^[0-9]+$' | sort -n); do [ "$j" -lt "$k" ] && echo "$KD/$j"; done; fi; return 0; }
# decide_k: the newest ask k of the folder KD, as a step close (STG empty) or a stage's C3 (STG its number)
# fixplan <" its rows">: a fix line's plan change, then its rows lined, whatever the change's result (a stop before the lined mark makes
# the redo ask the change again; the fix line is not written twice)
fixplan() { [ -z "$STG" ] || { psteps; EVS=$(awk -F'\t' -v r="$(echo $1 | cut -d' ' -f1)" '$2 == r { print $1; exit }' "$SX/ps"); }   # C3's fix: the step of its first red row
  sh "$HERE/plan.sh" change other "a red close of $s:$1" --trigger test-evidence --evidence "step:${EVS:-$s}" --expect 'a fix ticket, then the close again' < /dev/null > .vid/round/pc 2>&1 || echo "plan-refused $s: $(tail -n 1 .vid/round/pc)"
  printf '%s\n' $1 >> "$K/lined"; }
decide_k() { K=$KD/$k; [ ! -f "$K/withdrawn" ] && [ ! -f "$K/drop" ] || return 0; n=$(akey issue); touch "$K/again" "$K/items" "$K/acted" "$K/lined" "$K/fixes"; : > "$SX/fo"
  prog now "reading the run report of $([ -z "$STG" ] && echo "step $s's close" || echo "stage $STG")"   # FB-3 D2
  sh "$HERE/results.sh" close $RA > /dev/null 2> .vid/round/ce || die "the close could not be read: $(tail -n 1 .vid/round/ce)"
  # a known limit leaves the close; a chunk's state is that of its other rows: a row not run makes it incomplete, red or not; but PH-2: beside a
  # failed row, rows its report only has no case of (`… with no case`) leave it red, for the failed ones alone
  awk -F'\t' -v SF="$D/state" -v FO="$SX/fo" "$LIMB"'
    $1 == "chunk" { st[$2] = $3; at[$2] = $4; o[++n] = $2; next } $1 == "row" && !($4 in L) { if ($5 == "failed") { f[$2] = f[$2] " " $3 ":" $4; print $2 "\t" $3 "\t" $4 "\t" $6 > FO } else if ($5 != "passed") { x[$2] = x[$2] " " $4; if ($5 != "not run" || $6 !~ / with no case$/) u[$2] = 1 } }
    $1 == "row" && ($4 in L) { lim[$2] = 1 } $1 == "row" && !($4 in L) { own[$2] = 1 }
    END { for (i = 1; i <= n; i++) { c = o[i]; s = (st[c] == "absent") ? ((lim[c] && !own[c]) ? "green" : "absent") : (x[c] != "" && (f[c] == "" || u[c])) ? "incomplete" : (f[c] != "") ? "red" : "green"; print c "|" s "|" at[c] "|" f[c] "|" x[c] } }' "$K/read" > "$SX/ch" || exit 1; put "$K/chunks" < "$SX/ch" || exit 1; put "$K/failed" < "$SX/fo" || exit 1
  HR=$(heldrow) || HR=''   # FB-7 A1: held, no question of the run goes, its rows landed or not
  # a late report ends its chunk's loss; PH-2: and a red item its chunk no longer reads, green now or red with other rows
  [ -n "$HR" ] || awk -F'|' 'NR == FNR { if ($2 == "green" || $2 == "red") R[$1] = "red " $1 $4; next } { split($0, w, " ") } !((w[2] in R) && (w[1] == "lost" || (w[1] == "red" && $0 != R[w[2]])))' "$K/chunks" "$K/items" > .vid/round/it || exit 1; [ -n "$HR" ] || put "$K/items" < .vid/round/it || exit 1
  # PT-18: a step's green close, a fix ticket of a request no test met still to come, or merged after its commit, waits for it as a red one waits for its
  # fix: in `fixes`, its issue closed, and the close is owed again once that ticket has merged (again1)
  uw=''; if [ -z "$STG" ] && [ -s "$K/chunks" ] && awk -F'|' '$2 != "green" { exit 1 }' "$K/chunks"; then uw=$(awk -F'\t' 'FILENAME == ARGV[1] { F[$1] = 1; next } $1 in F { print 1; exit }' "$K/fixes" "$D/unmet" 2>/dev/null) || uw=''; ufixs "$s" > "$SX/uw"; [ -z "${WUN:-}" ] || die "$WUN"; X=$(akey commit)
    while IFS=$TAB read -r f r m; do ! grep -qs "^$f$TAB" "$KD"/[0-9]*/fixes || continue; [ -z "$m" ] || { [ "$m" != "$X" ] && anc "$X" "$m"; } || continue   # once a line, so no close waits for one twice
      uw=1; echo "$r" >> "$K/lined"; printf '%s\t%s\n' "$f" "$r" >> "$K/fixes"; echo "close-waits $s $r"; done < "$SX/uw"; fi
  if [ -n "$uw" ] || { [ -s "$K/chunks" ] && ! awk -F'|' '$2 != "green" { exit 1 }' "$K/chunks"; }; then :; elif [ -s "$K/chunks" ] && heldsay; then return 0; elif [ -s "$K/chunks" ] && [ -n "$CSM" ]; then numbers; cs_green; return 0; elif [ -s "$K/chunks" ] && [ -n "$STG" ]; then numbers; stage_green; return 0; elif [ -s "$K/chunks" ]; then numbers
    c=$(akey commit); echo "closed $s | stand-in: close #$n at $(printf %.12s "$c")" >> "$HAND"; ev "close-closed step=$s issue=$n commit=$c"
    gh_ close "$n" > /dev/null 2>&1 || true; echo "closed $s"; tclose "$s" "$c"; slowtask step "$s"; return 0; fi
  # splits, from the close
  awk -F'\t' '$1 == "split" { print $2 "\t" $3 }' "$K/read" | while IFS=$TAB read -r r e; do ! limited "$r" || continue; grep -q "^engine-split $r " "$HAND" 2>/dev/null || { echo "engine-split $r | stand-in: $e" >> "$HAND"; ev "engine-split row=$r from=close step=$s"; echo "split $r"; }; done
  W=$(skey close-wait-minutes); W=$((${W:-180} * 60)); u=$(awk -F'\t' -v n="$n" '$1 == "issue" && $2 == n { print $5 }' .vid/round/read 2>/dev/null); q=$(( $(date +%s) - $(epoch "${u:-$(stamp)}") ))
  # v0.26.10.28.2 (R2): said <chunk>: DevAgent's `vid: lost <chunk> <k>` on the issue, k the current generation (the issue's count of `vid: again <chunk>`), newer than
  # the chunk's newest `vid: reported`: the chunk lost now, asked again or made the owner's at once, with no quiet time; an older generation's changes nothing
  said() { awk -F'\t' -v n="$n" -v c="$1" '$1 == "issue" && $2 == n { m = split($4, h, "\001"); for (i = 1; i <= m; i++) { if (h[i] == "vid: again " c) A++; else if (h[i] ~ ("^vid: reported " c "-[0-9]+$")) r = i
      else if (h[i] ~ ("^vid: lost " c " [0-9]+$")) { split(h[i], w, " "); k[i] = w[4] } } for (i in k) if (i + 0 > r && k[i] == A + 0) f = 1 } END { exit !f }' .vid/round/read 2>/dev/null; }
  # 0.26.10.28.10 (R2): lsig <chunk>, the chunk's rows that could not run, by engine and state, messages apart; each attempt's in lostsig
  # (`<chunk> <attempt> <sig>`); lost with the sig of the attempt before, the chunk is `same` (queue.sh refuses a bare again);
  # an again's words, againwhy (`<chunk> TAB <words>`), go out with it as `why:`
  lsig() { awk -F'\t' -v c="$1" -v SF="$D/state" "$LIMB"'$1 == "row" && $2 == c && $5 != "passed" && $5 != "failed" && !($4 in L) { print $3 ":" $4 ":" $5 }' "$K/read" | sort | cksum | tr -d ' '; }
  # PB-5: a chunk read green or red no longer waits on its fix; one that waits asks nothing, unless every fix of its rows is gone
  if [ -s "$K/waits-fix" ]; then awk -F'|' 'NR == FNR { if ($2 == "incomplete" || $2 == "absent") I[$1] = 1; next } { split($0, x, "\t") } (x[1] in I)' "$K/chunks" "$K/waits-fix" > .vid/round/wf && put "$K/waits-fix" < .vid/round/wf || exit 1; fi
  while IFS='|' read -r ch st a fr xr; do case $st in
      red) item "red $ch$fr"; echo "close-red $s $ch$fr" ;;
      incomplete|absent) # PH-2: the failed rows of a chunk its report was short of rows for, ruled since, and its ask ended: a step's or a full run's close is owed again whole (againK); a staging run's ask, still open, goes on
        if [ -f "$K/done" ]; then [ -n "$CSM" ] || continue; [ "${CK:-cs}" != cs ] || rm -f "$K/done"; fi
        if grep -q "^$ch$TAB" "$K/waits-fix" 2>/dev/null; then gw=''; for r in $(sed -n "s/^$ch$TAB//p" "$K/waits-fix"); do st=$(cnst "$r")
            case $st in none) awk -v r="$r" '/^fix / { split($0, p, /[ \t]*[|][ \t]*/); if (index(" " p[1] " ", " " r " ")) f = 1 } END { exit !f }' "$HAND" || gw="$gw; its fix line was cut" ;; withdrawn*) gw="$gw; its fix ticket #${st#* } was withdrawn" ;; *) gw=''; break ;; esac; done
          [ -n "$gw" ] || continue; drop "$ch" "$K/waits-fix" || exit 1; item "lost $ch$xr · ${gw#; } #$(grep -c "^$ch " "$K/again")"; echo "$ch ${a:--} #$(grep -c "^$ch " "$K/again")" >> "$K/lostat"; echo "close-lost $s $ch"; continue; fi   # PB-5 §2.7: gone, the owner's
        LS=''; ! said "$ch" || LS=1; [ "$st" = incomplete ] || [ "$q" -ge "$W" ] || [ -n "$LS" ] || grep -qxF "allow $ch" "$K/again" || continue; g=$(awk -v c="$ch" '$1 == c { print $2 }' "$K/again" | tail -n 1)
        sg=''; [ "$st" != incomplete ] || [ "${a:--}" = - ] || grep -q "^$ch $a " "$K/lostsig" 2>/dev/null || { sg=$(lsig "$ch"); echo "$ch $a $sg $(awk -F'\t' -v c="$ch" -v SF="$D/state" "$LIMB"'$1 == "row" && $2 == c && $5 == "could not run" && !($4 in L) { printf "%s%s", (n++ ? "," : ""), $4 } END { if (!n) printf "-" }' "$K/read")" >> "$K/lostsig"; }   # an attempt's first reading, from a report, never a refused or missing one; PB-5: its rows that could not run
        if [ -z "$g" ] || grep -qxF "allow $ch" "$K/again"; then wy=$(awk -F'\t' -v c="$ch" '$1 == c { w = $2 } END { print w }' "$K/againwhy" 2>/dev/null)
          [ -n "$wy" ] || [ "$st" != incomplete ] || wy=$(awk -F'\t' -v c="$ch" -v SF="$D/state" "$LIMB"'$1 == "row" && $2 == c && !($4 in L) && $5 == "not run" && sub(/ with no case$/, "", $6) && !s[$6]++ { w = w (w == "" ? "" : ", ") $6 } END { if (w != "") print "the report holds no case of " w "; the next report may hold those rows alone" }' "$K/read")   # PH-2
          { printf 'vid: again %s\nby: RM\n' "$ch"; [ -z "$wy" ] || printf 'why: %s\n' "$wy"; } > .vid/round/again; gh_ comment "$n" --body-file .vid/round/again > /dev/null 2>&1 || die "the ask #$n could not be commented"
          grep -vxF "allow $ch" "$K/again" > .vid/round/ag; put "$K/again" < .vid/round/ag || exit 1; drop "$ch" "$K/againwhy" || exit 1; drop "$ch" "$K/same" || exit 1
          echo "$ch ${a:--}" >> "$K/again"; ev "close-again step=$s chunk=$ch"; echo "close-again $s $ch"
        elif [ "$a" != "$g" ] || [ "$q" -ge "$W" ] || [ -n "$LS" ]; then
          pv=$(awk -v c="$ch" -v a="${a:--}" '$1 == c && $2 != a { p = $3 } END { print p }' "$K/lostsig" 2>/dev/null)   # the attempt before's sig
          [ -z "$sg" ] || [ -z "$pv" ] || [ "$pv" != "$sg" ] || grep -qxF "$ch" "$K/same" 2>/dev/null || echo "$ch" >> "$K/same"
          la="$ch ${a:--} #$(grep -c "^$ch " "$K/again")"; if grep -qxF "$la" "$K/lostat" 2>/dev/null; then echo "close-lost $s $ch"; continue; fi   # PB-5: the owner's at this attempt, once
          ! unrun "$ch" "${a:--}" "$xr" || continue   # PB-5 §2.2: ViD's fix, no question
          item "lost $ch$xr${UW:+ · $UW} #$(grep -c "^$ch " "$K/again")"; [ -z "$CSM" ] || echo "$la" >> "$K/lostat"; echo "close-lost $s $ch"; fi ;;
    esac; done < "$K/chunks"
  # R1: once no chunk waits on a report, each green, red, or lost to the owner
  awk -F'|' -v IT="$K/items" -v WF="$K/waits-fix" 'BEGIN { while ((getline l < IT) > 0) { split(l, x, " "); if (x[1] == "lost") G[x[2]] = 1 } while ((getline l < WF) > 0) { split(l, x, "\t"); G[x[1]] = 1 } } ($2 == "incomplete" || $2 == "absent") && !($1 in G) { f = 1 } END { exit f }' "$K/chunks" || return 0
  [ -z "$CSM" ] || [ "${CK:-cs}" = cp ] || cs_paid   # v0.26.10.26.2 (R5): CS's passed deploy-owed rows paid, red ones failing below; CP's only when green (v0.26.10.27.1)
  # its red rows, each once: failing, with one count; a row red at an earlier ask of the step is the owner's, unless the owner allowed another
  # fix; the others in one fix line, in words the writer's check passes, the failures' messages staying in the reports the line links
  awk -F'\t' 'function wd(n,   k, i, o, a) { sub(/.*::/, "", n); sub(/.*\//, "", n); sub(/^test_/, "", n); gsub(/_/, " ", n); gsub(/[^A-Za-z0-9 -]/, " ", n); k = split(n, a, " "); o = ""
      for (i = 1; i <= k; i++) { sub(/^-+/, "", a[i]); if (a[i] == "") continue; if (a[i] ~ /^[A-Z]+$/ && a[i + 1] ~ /^[0-9]+$/) { a[i + 1] = a[i] "-" a[i + 1]; continue } o = o (o == "" ? "" : " ") a[i] } return o == "" ? "its test" : o }
    { if (!($3 in w)) o[++m] = $3; w[$3] = w[$3] (w[$3] == "" ? "" : ", ") wd($4) " in " $2; c[$3] = c[$3] " " $1 } END { for (i = 1; i <= m; i++) print o[i] "\t" w[o[i]] "\t" c[o[i]] }' "$K/failed" > .vid/round/red
  new=''; why=''; lk=''; touch "$K/waits"; if [ -z "$CSM" ] || [ "${CK:-cs}" = cs ]; then hrows "$s" "$(akey commit)"; else cmd_owned "$s"; fi > .vid/round/ow   # FB-7 A2: held at the run's commit; the rehearsal and production runs as before
  # 0.26.10.29.2 (R7): a close asked again after the fix tickets of the close before it merged must shrink its red set, over the rows that
  # close's ask covered (its own, its dependencies' and its regression rows) less those landed since it was asked (close-twice's test):
  # its red rows now a strict subset of its red rows then. Else no fix line, and one item for the owner naming both, holding the close as
  # a twice item does; the owner's again (`allow shrink`) writes the fix line, limit rules the rows known limits. A step's close and a
  # stage's C3, never a CS, CR or CP; a withdrawn close before it is not compared. It is judged at every decide over the close's whole
  # red set as it stands, however its chunks arrive: a chunk that reports late, after rows of the set had their fix line, can still
  # make the set not shrink, and then no further row gets one
  SHR=''; P=$(prior | tail -n 1)
  if [ -z "$CSM" ] && [ -n "$P" ] && [ ! -f "$P/withdrawn" ] && [ -s "$P/fixes" ] && [ -s "$P/failed" ] && [ -f "$P/rows" ] && ! grep -qxF 'allow shrink' "$K/again"; then
    pa=$(sed -n "s/^asked$TAB//p" "$P/ask" | head -n 1)
    awk -v a="$pa" -v LF="$D/landed" 'BEGIN { while ((getline l < LF) > 0) { split(l, x, " "); if (x[3] > L[x[1]]) L[x[1]] = x[3] } } { r = $1 } !(r in L) || a > L[r] { print r }' "$P/rows" | sort -u > "$SX/su0"
    cut -f1 "$K/acted" | sort -u > "$SX/aa"; grep -vxF -f "$SX/aa" .vid/round/ow | sort -u > "$SX/ho"; comm -23 "$SX/su0" "$SX/ho" > "$SX/su"   # FB-7 A2: a held row is in neither set, the ones this close acted on apart
    cut -f3 "$P/failed" | sort -u | comm -12 - "$SX/su" > "$SX/sp"; cut -f1 .vid/round/red | sort -u | comm -12 - "$SX/su" > "$SX/sk"
    # the same set, every row of it acted on then, is close-twice's alone: each row is its item already
    cut -f1 "$P/acted" 2>/dev/null | sort -u > "$SX/sa"
    if [ -s "$SX/sk" ] && { [ -n "$(comm -23 "$SX/sk" "$SX/sp")" ] || { cmp -s "$SX/sk" "$SX/sp" && [ -n "$(comm -23 "$SX/sk" "$SX/sa")" ]; }; }; then SHR=1
      # one open shrink item a close, `shrink <P>@<rows now,> <rows now> · before: <rows then>`: keyed by its rows, so a set that grew
      # since, or a new one after an answered one, is a new question to the owner; a grown open one replaces the old
      sl="shrink $(basename "$P")@$(paste -sd ',' "$SX/sk") $(paste -sd ' ' "$SX/sk") · before: $(paste -sd ' ' "$SX/sp")"
      grep -qxF "$sl" "$K/items" 2>/dev/null || { grep -v "^shrink $(basename "$P")@" "$K/items" > "$SX/si" 2>/dev/null || true; put "$K/items" < "$SX/si" || exit 1; }; item "$sl"; echo "close-shrink $s $(paste -sd ' ' "$SX/sk")"; fi; fi
  # PB-5 §2.4: a red row's unpublished could-not-run fix line is cut, and the red path writes its fix
  if [ -n "$CSM" ] && [ "${CK:-cs}" = cs ] && ! manual; then cut -f1 .vid/round/red | while read -r r; do [ "$(cnst "$r")" = unpublished ] || continue; l=$(cnl "$r")
    awk -v l="$l" -v r="$r" '{ x = $0; sub(/[ \t]*[|][ \t]*stand-in.*$/, "", x) } x != l { print; next } { n = split(x, p, /[ \t]*[|][ \t]*/); m = split(p[1], w, " "); o = "fix"; for (i = 2; i <= m; i++) if (w[i] != r) o = o " " w[i]; if (o == "fix") next
      k = split(p[2], q, "; "); y = ""; for (i = 1; i <= k; i++) if (index(q[i], r ": ") != 1) y = y (y == "" ? "" : "; ") q[i]; o = o " | " y; for (i = 3; i <= n; i++) o = o " | " p[i]; print o " | stand-in: RM" }' "$HAND" > .vid/round/hc && put "$HAND" < .vid/round/hc || exit 1; ev "close-unrun-cut step=$s row=$r"; done || exit 1; fi   # its row alone: the others keep their fix
  # a fix line a stopped decide handed before its rows were lined: its plan change made now, then its rows lined, before any new row
  awk -F'\t' -v LF="$K/lined" 'BEGIN { while ((getline l < LF) > 0) L[l] = 1 } { n = split($2, x, " "); u = ""; for (i = 1; i <= n; i++) if (!(x[i] in L)) u = u (u == "" ? "" : " ") x[i] } u != "" { print u }' "$K/fixes" > .vid/round/fp || exit 1
  while IFS= read -r u; do fixplan " $u"; done < .vid/round/fp
  while IFS=$TAB read -r r w cs; do
    if ! grep -q "^$r$TAB" "$K/acted" && grep -qxF "$r" .vid/round/ow; then grep -qxF "$r" "$K/waits" || { echo "$r" >> "$K/waits"; echo "close-waits $s $r"; }; continue; fi   # another close's fix, or another ticket, holds it
    if ! grep -q "^$r$TAB" "$K/acted"; then hfail "$r"; grep -qxF "$r close#$n" "$D/counts" 2>/dev/null || echo "$r close#$n" >> "$D/counts"; printf '%s\t%s\n' "$r" "$w" >> "$K/acted"; ev "close-failing step=$s row=$r issue=$n"; echo "failing $r"; fi
    [ -z "$SHR" ] || continue   # R7: the owner's first
    grep -qxF "$r" "$K/lined" && continue
    lt=$(awk -v r="$r" '$1 == r { t = $3 } END { print t }' "$D/landed" 2>/dev/null)   # R4: a close asked before the row's landing is no earlier close
    b=$(for P in $(prior); do [ -z "$lt" ] || awk -v a="$(sed -n "s/^asked$TAB//p" "$P/ask" 2>/dev/null)" -v b="$lt" 'BEGIN { exit !(a > b) }' || continue; sed -n "s/^$r$TAB//p" "$P/acted" 2>/dev/null; done | tail -n 1)
    if [ -n "$b" ] && ! grep -qxF "allow $r" "$K/again" && ! grep -qxF 'allow shrink' "$K/again"; then item "twice $r now: $w · before: $b"; echo "close-twice $s $r"; continue; fi
    new="$new $r"; why="$why${why:+; }$r: $w"; for c in $cs; do lk="$lk req-$n-$c-$(awk -F'|' -v c="$c" '$1 == c { print $3 }' "$K/chunks")"; done
  done < .vid/round/red
  if [ -n "$new" ]; then lk=$(printf '%s\n' $lk | awk '!s[$0]++' | paste -sd ',' - | sed 's/,/, /g'); l="fix$new | $why | ${LB:-close #$n of $s}: $lk"; f=$(printf '%s' "$l" | cksum | cut -d' ' -f1)
    grep -qxF "$l | stand-in: RM" "$HAND" || echo "$l | stand-in: RM" >> "$HAND"; grep -q "^$f$TAB" "$K/fixes" 2>/dev/null || printf '%s\t%s\n' "$f" "${new# }" >> "$K/fixes"; ev "close-fix step=$s issue=$n rows=$(echo $new | tr ' ' ,)"; echo "close-fix $s$new"
    fixplan "$new"; fi
  # the ask's issue closed once nothing waits under it; the numbers; FB-7 D3: but a staging run's, open while its run can still pass at this build
  [ -f "$K/done" ] || [ -s "$K/waits-fix" ] || grep '^lost ' "$K/items" | grep -qv '^lost s1 ' || { numbers; { [ -n "$CSM" ] && [ "${CK:-cs}" = cs ]; } || gh_ close "$n" > /dev/null 2>&1 || true; : > "$K/done"; ev "close-done step=$s issue=$n"; echo "close-done $s"; }; return 0; }
# round <owed file> <left file> (call-cost part 8, K15, CALL-COST-DESIGN §8.2 "Closes owed and decided"): what round.sh step ran as
# owed, out and a decide a close, each a close.sh process of its own, in one: the libraries, the migration, the plan's rows and the stage
# table once. Each decide runs in a subshell, so it starts from the state a process of its own had (its variables are its own); after it,
# what a decide may change is worked out again where next needed (cfresh: the ticket writer's due, the plan's rows, steps and scopes)
cfresh() { unset WDUE PEND; rm -f "$SX/plr" "$SX/plr0" "$SX/ps" "$SX/sst" "$SX"/up*; }
cmd_dec() { case $1 in stage-*) cmd_decide_stage "${1#stage-}" ;; down-staging|down-production) cmd_dnread "${1#down-}" ;; *) cmd_decide "$1" ;; esac; }
cmd_round() { cmd_owed > "$1" || exit 1; cat "$1"; { cmd_out; cmd_dnout; } > "$SX/rout" || exit 1; _dn=''
  for _x in $(cut -d' ' -f2 "$SX/rout"); do ( cmd_dec "$_x" ) || exit 1; _dn=1; cfresh; done
  if [ -n "$_dn" ]; then { cmd_owed; cmd_out; cmd_dnout; } > "$2" || exit 1; else cat "$1" "$SX/rout" > "$2"; fi; }
# AUTO-START R10, engines: a browser engine the owner no longer names leaves every close that is out. In each phase 2 part with no report that can be read (results.sh in), it leaves the part's
# line, and a part with no engine left goes, in the close's `ask` and in its issue's text alike, from which DevAgent reads the parts at every pass. The names the owner gave then stand in the close's
# `engines`, so that a report's own engines: line cannot change what a later try takes out. A part whose report is in stays, and so
# does phase 1: a close that is out keeps the primary engine it was asked with. An engine added joins the next close.
# The two change together: the ask to come is kept in `drop` before the issue is edited, and takes the ask's place once it is. GitHub failing between, the ask stands, and the next `owed` or
# `step` looks at the issue first (engretry): edited already, the ask follows, whatever reports came meanwhile; not edited, it is worked out afresh. Until then the close is not decided (decide_k). The issue is read before it is edited,
# and one closed is left alone. epart <ask>: a text on stdin, its phase 2 lines as that ask has them
epart() { awk -v A="$1" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); if (x[1] == "chunk") E[x[2]] = x[3] } }
    match($0, /^- chunk p2c[0-9]+, [^:]*: /) { c = $3; sub(/,$/, "", c); if (c in E) print "- chunk " c ", " E[c] ": " substr($0, RLENGTH + 1); next } { print }'; }
esay() { echo "close $_es #$_en: $1"; }
# etake: the ask to come takes the ask's place, and what was kept of the parts now gone goes with them, their question to the owner too. A part lost twice that keeps an engine is asked for once more, with what it has left: its question goes, and
# the owner's word on the engines counts as their `again`
etake() { awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "chunk") N[$2] = $3; next } $1 == "chunk" { if (!($2 in N)) print $2 "\t0"; else if (N[$2] != $3) print $2 "\t1" }' "$1/drop" "$1/ask" > "$SX/eg"; put "$1/ask" < "$1/drop" && rm -f "$1/drop" || exit 1
  while IFS=$TAB read -r _ec _ek; do [ "$_ek" = 0 ] || grep -q "^lost $_ec " "$1/items" 2>/dev/null || continue; [ "$_ek" = 0 ] || echo "allow $_ec" >> "$1/again"; for _ef in waits-fix againwhy same; do drop "$_ec" "$1/$_ef" || exit 1; done; [ ! -f "$1/items" ] || { awk -v c="$_ec" '!($1 == "lost" && $2 == c)' "$1/items" > .vid/round/dr && put "$1/items" < .vid/round/dr; } || exit 1; done < "$SX/eg"
  esay "changed on GitHub and here, for $(sed "s/${TAB}1\$/ (its other engines stay)/; s/${TAB}0\$/ (gone)/" "$SX/eg" | paste -sd ',' - | sed 's/,/, /g')"; }
# eone <the ask's folder>: exit 1 when GitHub could not be read or written, or the reports not fetched
eone() { K=$1; _eb=''; efetch || return 1; ! cmp -s "$K/drop" "$K/ask" || rm -f "$K/drop"
  [ ! -f "$K/drop" ] || { eread || return 1; epart "$K/drop" < "$SX/eb" > "$SX/en"; ! cmp -s "$SX/eb" "$SX/en" || etake "$K"; }
  sh "$HERE/results.sh" in "$K/ask" > "$SX/ei" 2> "$SX/ee" || return 1
  awk -F'\t' -v OFS='\t' -v E=" $EN " -v IN="$SX/ei" 'BEGIN { while ((getline l < IN) > 0) R[l] = 1 } $1 == "chunk" && $2 ~ /^p2c/ && !($2 in R) { n = split($3, e, " "); o = ""; for (i = 1; i <= n; i++) if (index(E, " " e[i] " ")) o = o (o == "" ? "" : " ") e[i]; if (o == "") next; if (o != $3) $3 = o } { print }' "$K/ask" > "$SX/ek"
  ! cmp -s "$SX/ek" "$K/ask" || { rm -f "$K/drop"; return 0; }; [ -n "$_eb" ] || eread || return 1; [ "$(head -n 1 "$SX/es")" = OPEN ] || { rm -f "$K/drop"; return 0; }
  put "$K/drop" < "$SX/ek" || exit 1; epart "$K/drop" < "$SX/eb" > "$SX/en"; cmp -s "$SX/eb" "$SX/en" || gh_ ask-text "$_en" --body-file "$SX/en" > /dev/null 2> "$SX/ee" || return 1; etake "$K"; }
efetch() { [ -n "${EFT:-}" ] || gh_ results-fetch > /dev/null 2> "$SX/ee" || return 1; EFT=1; }
eread() { gh_ ask-text "$_en" > "$SX/es" 2> "$SX/ee" || return 1; sed 1d "$SX/es" > "$SX/eb"; _eb=1; }
enames() { EN=$(sed -n 's/^engines \(.*\) | stand-in.*/\1/p' "$HAND" 2>/dev/null | tail -n 1); [ -n "$EN" ]; }
# eof <folder>: _es, the close's name, _en, its issue. etry: eone, and `drop` left for the next try when it failed. eover: that close is over, withdrawn or read to its end
eof() { case $1 in "$SD"/*) _es=stage-${1#"$SD"/} ;; *) _es=${1#"$C"/} ;; esac; _es=${_es%%/*}; _en=$(sed -n "s/^issue$TAB//p" "$1/ask" | head -n 1); }
etry() { eof "$1"; eone "$1" || { [ -f "$1/drop" ] || cat "$1/ask" | put "$1/drop"; esay "not changed yet, as GitHub could not be read or written ($(tail -n 1 "$SX/ee" | sed 's/^ViD github: //; s/^refused — //')): the next round tries again"; }; }
eover() { [ -f "$1/done" ] || [ -f "$1/withdrawn" ] || [ -f "$1/passed" ] || case $1 in "$SD"/*) false ;; *) eof "$1"; closed "$_es" ;; esac; }
# estay <folder>: the parts that still name an engine dropped, their reports in, said
estay() { _ep2=$(awk -F'\t' -v E=" $EN " '$1 == "chunk" && $2 ~ /^p2c/ { n = split($3, e, " "); for (i = 1; i <= n; i++) if (!index(E, " " e[i] " ")) { o = o (o == "" ? "" : ", ") $2; break } } END { print o }' "$1/ask"); [ -z "$_ep2" ] || esay "$_ep2 stay as asked, for their reports are in"; }
engretry() { for _ed in "$C"/*/*/drop "$SD"/*/*/drop "$SD"/*/*/c[srp]/drop; do [ -f "$_ed" ] || continue; _ed=${_ed%/drop}; EN=$(cat "$_ed/engines"); if eover "$_ed"; then rm -f "$_ed/drop"; else etry "$_ed" > /dev/null; fi; done; }
cmd_engines() { enames || return 0; for _ed in "$C"/*/*/ask "$SD"/*/*/ask "$SD"/*/*/c[srp]/ask; do [ -f "$_ed" ] || continue; _ed=${_ed%/ask}; ! eover "$_ed" || continue
    awk -F'\t' -v E=" $EN " '$1 == "chunk" { n = split($3, e, " "); for (i = 1; i <= n; i++) if (!index(E, " " e[i] " ")) { if ($2 ~ /^p1c/) p = e[i]; else s = 1 } } END { print (s ? "y" : "-"), p }' "$_ed/ask" > "$SX/ew"; read -r _ey _ep < "$SX/ew"
    if [ "$_ey" = y ] || [ -f "$_ed/drop" ]; then echo "$EN" | put "$_ed/engines" || exit 1; etry "$_ed"; [ -f "$_ed/drop" ] || estay "$_ed"; fi
    [ -z "$_ep" ] || { eof "$_ed"; esay "$_ep, its first engine, stays in it: a close that is out keeps the first engine it was asked with"; }; done; return 0; }
# The DevAgent communication design §4.6, §5.3: tooltasks <N>: each tooling task whose stage (the one it serves, or its ticket's header names) is N or an earlier one (a later stage's candidate, once named, is
# what production takes next), or born of an okay of stage N's or an earlier one's (an okay's `task`, one ruled `again` too), not withdrawn, nor dropped while not posted (P9-12): `open <#n, or its key while not posted>`, or `merged <n> <its merge>`. toolnew <N> <folder>: one of them merged at a commit the candidate there
# does not hold. toolheld <N> <folder>: no okay goes at that candidate, for such a merge, or one still open. twd <folder>: withdrawn by a tooling fault, not a re-cut: its grade and
# its production okay are still read. wdby <folder>: by which, in words
tooltasks() { ls .vid/tw/tasks/t*.md > "$SX/tf" 2>/dev/null || return 0; ls -d "$SD"/*/*/*/task > "$SX/tb" 2>/dev/null || :; awk -v N="$1" -v TB="$SX/tb" -v LG="$LOG" -v MG="$D/merges" -v MT="$D/merged-tickets" '
    function fl(   n, f, l) { if (k == "" || !t) return; n = P[k]; if (s == "") { f = n == "" ? "task-" k : "issue-" n; f = ".vid/tw/out/" f ".md"; while ((getline l < f) > 0) if (l ~ /^- stage: *[0-9]+ *$/) { sub(/^- stage: */, "", l); s = l; break } close(f) } if (!(k in B) && (s == "" || s + 0 > N + 0)) return; if (n == "") { if (!(k in DR)) print "open " k } else if (n in W) return; else if (n in M) print "merged " n " " M[n]; else print "open #" n }
    BEGIN { while ((getline f < TB) > 0) { n = split(f, x, "/"); if (x[n - 3] + 0 <= N + 0 && (getline l < f) > 0) { split(l, y, " "); B[y[1]] = 1 } close(f) } while ((getline l < LG) > 0) { split(l, x, " "); if (x[1] == "published" && x[3] == "kind=task") P[substr(x[4], 5)] = x[2]; if (x[1] == "withdrawn") W[x[2]] = 1; if (x[1] == "task-dropped") DR[x[2]] = 1 }
      while ((getline l < MT) > 0) { split(l, x, "\t"); M[x[1]] = "-" } while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[4] != "" && x[4] != "-") M[x[2]] = x[4]; else if (!(x[2] in M)) M[x[2]] = "-" } }
    FNR == 1 { fl(); k = FILENAME; sub(/^.*\//, "", k); sub(/\.md$/, "", k); s = ""; t = 0; h = 1 } /^why:/ { h = 0 } h && /^serves: *stage [0-9]/ { s = $NF + 0 } h && /^tooling: *yes/ { t = 1 } END { fl() }' $(cat "$SX/tf"); }
toolnew() { tooltasks "$1" | sed -n 's/^merged [0-9]* \([0-9a-f][0-9a-f]*\)$/\1/p' > "$SX/tm"; [ -s "$SX/tm" ] || return 1; _tx=$(cat "$2/commit" 2>/dev/null); while read -r _tm; do [ "$_tm" = "$_tx" ] || anc "$_tm" "$_tx" || return 0; done < "$SX/tm"; return 1; }
# taskleft <N> <folder> (docs/specs/STEP-TESTS-SPEC.md, R5; FLOW-WAITS-SPEC.md, A3): each ticket of stage N, or of an earlier one, merged at a commit the candidate there does not hold, that leaves
# to the closes a row such a full run asks, `#<n>` a line; exit 0 when there is one: no run covers those rows before a new candidate's. A ticket of a step, of any kind but a task, not once its step
# is closed at a commit that holds its merge (the closed line's `at <commit>`; one that names none counts)
taskleft() { grep -lx '## Left to the closes' .vid/tw/out/issue-*.md 2>/dev/null > "$SX/tl" || return 1; upto "$1"; _lx=$(cat "$2/commit" 2>/dev/null); _lr=1
  xargs awk -v N="$1" -v UP="$SX/up$1" 'function fl() { if (f && g != "" && g + 0 <= N + 0) print n, (k == "task" || s == "" ? "-" : s) } BEGIN { while ((getline l < UP) > 0) U[l] = 1 }
    FNR == 1 { fl(); n = FILENAME; sub(/^.*\/issue-/, "", n); sub(/\.md$/, "", n); f = 0; g = k = s = h = "" } /^## / { h = $0; next }
    h == "## Header" && $1 == "-" { if ($2 == "stage:") g = ($3 ~ /^[0-9]/ ? $3 : ""); else if ($2 == "kind:") k = $3; else if ($2 == "step:") s = ($3 == "none" ? "" : $3) } h == "## Left to the closes" && $1 == "-" && ($2 in U) { f = 1 } END { fl() }' < "$SX/tl" > "$SX/tn"
  while read -r _ln _ls; do _lm=$(mrg "$_ln" | cut -d' ' -f2); [ -n "$_lm" ] && [ "$_lm" != "$_lx" ] && ! anc "$_lm" "$_lx" || continue
    if [ "$_ls" != - ] && closed "$_ls"; then _lc=$(sed -n "s/^closed $_ls .* at \([0-9a-f][0-9a-f]*\)\$/\1/p" "$HAND" | tail -n 1); [ -n "$_lc" ] && ! anc "$_lm" "$_lc" || continue; fi
    echo "#$_ln"; _lr=0; done < "$SX/tn"; return "$_lr"; }
toolheld() { tooltasks "$1" | grep -q '^open ' || toolnew "$1" "$2"; }
twd() { grep -q '^tooling ' "$1/withdrawn" 2>/dev/null; }
# PD-6: wasdrop <folder>: the owner dropped this candidate's run (cmd_drop); dropped <folder>: and has not taken that back (`off`)
wasdrop() { grep -q '^dropped ' "$1/withdrawn" 2>/dev/null; }
dropped() { wasdrop "$1" && ! grep -q '^off ' "$1/withdrawn"; }
wdby() { if twd "$1"; then echo 'for a tooling fix'; elif wasdrop "$1"; then echo "on the owner's word"; else echo 'by a re-cut'; fi; }
# waitrows <N>: each row of stage N's steps that waits for the owner's answer and that no ticket ever held (writer.sh, $T/wait): it is in no ticket yet, and the stage waits for it, its question named.
# In GitHub manual too each row of a step that had a ticket which no ticket of that step ever held (a fix or reached ticket counts for any), waiting for nobody (one answered since, one a plan change added or moved in): the step's next writing owes it (writer.sh, mnew), and until it is in the stage waits; a deploy-owed one too, whose gate asks it by its ticket alone
waitrows() { [ -s "$SX/plw" ] || manual || return 0; _wr=/dev/null; ! manual || _wr=$SX/plr; { stp "$1"; echo; cat "$SX/ps"; } | awk -F'\t' -v HD="$HAND" -v PW="$SX/plw" -v PR="$_wr" -v LG="$LOG" 'BEGIN { '"$HLOAD"'; while ((getline l < PW) > 0) { split(l, a, "\t"); W[a[1]] = a[2] }
      while ((getline l < PR) > 0) { split(l, a, "\t"); if (a[2] == "row" && a[6] !~ /^(limit|later|record)$/ && !(a[1] in W)) N[a[1]] = 1 }
      while ((getline l < LG) > 0) { n = split(l, w, " "); if (w[1] != "published" && w[1] != "amended") continue; s = ""; r = ""; for (i = 3; i <= n; i++) { if (w[i] ~ /^step=/) s = substr(w[i], 6); if (w[i] ~ /^rows=/) r = substr(w[i], 6); if (w[1] == "published" && w[i] ~ /^kind=/ && w[i] !~ /^kind=(step|skeleton)$/) F[w[2]] = 1 }
        T[s] = 1; m = split(r, a, ","); for (j = 1; j <= m; j++) { delete W[a[j]]; if (w[2] in F) delete N[a[j]]; else HE[s, a[j]] = 1 } } }
    !p && $0 == "" { p = 1; next } !p { S[$1] = 1; next } !($1 in S) || H[$2] ~ /^(accepted|accepted-by-ruling|known-limit|owed|paid)$/ { next }
    ($2 in W) { print "row " $2 " waits for the owner'"'"'s answer, not decided" (W[$2] == "" ? "" : " (" W[$2] ")") } ($2 in N) && ($1 in T) && !(($1, $2) in HE) { print "row " $2 " is in no ticket yet, not decided" }'; }
# The testing strategy, part O: ufix <N>, `<row>, no test shows <words>` for each fix line of a request no test met (.vid/decide/unmet) whose
# ticket the writer still owes, of a step of stage N: the stage's close waits for it from the start
ufix() { [ -s "$D/unmet" ] || return 0; [ -n "${WDUE+x}" ] || { wread due; WDUE=$WR; }; printf '%s\n' "${WDUE:-}" | sed -n 's/^new fix //p' > "$SX/uf"; stp "$1" > "$SX/us"
  awk -F'\t' -v UF="$SX/uf" -v US="$SX/us" -v LG=.vid/tw/log 'BEGIN { while ((getline l < UF) > 0) K[l] = 1; while ((getline l < US) > 0) S[l] = 1; while ((getline l < LG) > 0) { n = split(l, x, " "); if (x[1] == "published") for (i = 3; i <= n; i++) if (x[i] ~ /^step=/) P[x[2]] = substr(x[i], 6) } } $6 == "fix" && ($1 in K) && (P[$5] in S) { print $2 ", no test shows " $8 }' "$D/unmet"; }
# ufixs <step> (PT-18): the same lines of one step, `<key> TAB <row> TAB <merge>`, a line whose ticket is out too, its merge once it has one: no close of
# the step is owed (owed1) while a line has no merge, and a green close does not close the step while its commit lacks one (decide_k). A line whose every
# row is a known limit, and one whose ticket a plan change withdrew (gone), wait for nothing
ufixs() { [ -s "$D/unmet" ] || return 0; [ -n "${WDUE+x}" ] || { wread due; WDUE=$WR; }; printf '%s\n' "${WDUE:-}" | sed -n 's/^new fix //p' > "$SX/uf"
  awk -F'\t' -v s="$1" -v UF="$SX/uf" -v LG="$LOG" -v ST="$D/state" -v MP="$D/merged-prs" -v MG="$D/merges" -v RD="$RD" 'BEGIN { '"$MLOAD"'; '"$LLOAD"'; while ((getline l < UF) > 0) K[l] = 1
      while ((getline l < LG) > 0) { n = split(l, x, " "); if (x[1] == "withdrawn") { if (x[3] == "decision=closed-outside") CO[x[2]] = 1; else GN[x[2]] = 1 } if (x[1] != "published") continue; for (i = 3; i <= n; i++) { if (x[i] ~ /^step=/) P[x[2]] = substr(x[i], 6); if (x[i] ~ /^fix=/) FT[substr(x[i], 5)] = x[2] } } }
    P[$5] != s || lim($2) { next } $1 in K { print $1 "\t" $2 "\t"; next } $1 in FT { t = FT[$1]; if ((t in GN) || (t in CO)) next; m = ""; if (t in MV) { split(MV[t], w, " "); m = w[2] } print $1 "\t" $2 "\t" m } '"$LFN" "$D/unmet"; }
# PT-18: ufixw <step>: no fix ticket of a request no test met is still to come for it (ufixs), else exit 1, WHY its row
ufixw() { ufixs "$1" > "$SX/uo"; [ -z "${WUN:-}" ] || { WHY=$WUN; return 1; }; _uo=$(awk -F'\t' '$3 == "" { print $2; exit }' "$SX/uo")
  [ -n "$_uo" ] || return 0; WHY="the fix ticket for the test of $_uo that no ticket of $1 added is not merged"; return 1; }
