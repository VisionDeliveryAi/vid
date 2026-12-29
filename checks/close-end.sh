#!/bin/sh
# Purpose: close.sh's part — the stage close at the newest candidate, its summary and the next plan (FB-2 C3). Sourced by checks/close.sh beside it, never run alone: its functions share close.sh's shell, records and variables.
# serves: tickets
# call-cost part 8 (K16): cgraph <file>, the commits named on stdin (a line each, none empty or a dash) and every commit they hold, as `git
# rev-list --parents` prints them (a commit, then its parents), into <file>, by one git command over the list; a name not in .vid/code is
# left out, and a failure leaves <file> empty. GLOAD reads it in an awk BEGIN part (the file CG) as P[<commit>], its parents; GFN defines
# isanc(a, x): a is x or a commit x holds, as `anc a x` answers it (a commit not in .vid/code: no). LLOAD and LFN: limited for every row at
# once, from the file ST (.vid/decide/state): lim(r), a known limit, or a journey every transition of which is one
cgraph() { git --git-dir=.vid/code rev-list --parents --ignore-missing --stdin > "$1" 2>/dev/null || : > "$1"; }
GLOAD='while ((getline l < CG) > 0) { _gi = index(l, " "); if (_gi) P[substr(l, 1, _gi - 1)] = substr(l, _gi + 1); else P[l] = "" }'
GFN='function isanc(a, x,   st, n, c, i, m, q) { if (!(x in GX)) { GX[x] = 1; if (x in P) { n = 1; st[1] = x; GA[x, x] = 1
    while (n) { c = st[n--]; m = split(P[c], q, " "); for (i = 1; i <= m; i++) if (!((x, q[i]) in GA)) { GA[x, q[i]] = 1; st[++n] = q[i] } } } } return ((x, a) in GA) }'
LLOAD='while ((getline _ll < ST) > 0) { split(_ll, _lf, "\t"); _lk = (_lf[2] == "known limit"); if (_lk) LF[_lf[1]] = 1; _lx = _lf[1]; _lp = 0
    while ((_li = index(_lx, "-T")) > 0) { _lp += _li - 1; _lq = substr(_lf[1], 1, _lp); LN[_lq]++; if (_lk) LK[_lq]++; _lx = substr(_lx, _li + 2); _lp += 2 } }'
LFN='function lim(r) { return (r in LF) || (LN[r] && LN[r] == LK[r]) }'
# --- v0.26.10.26.5 (R1, R2, R5): the stage close, at the newest candidate, from 7.1 to 7.4's records ---
# sclosed <N>: the commit12 and candidate of the stage's newest close, `<commit12> <c>`
sclosed() { sed -n "s/^stage-closed $1 | stand-in: RM at \([0-9a-f]*\) candidate \([0-9]*\).*/\1 \2/p" "$HAND" 2>/dev/null | tail -n 1; }
finals() { [ -f "$(sf STAGES.md)" ] || { echo 1; return; }; sed -n '/^```vid-stages/,/^```$/p' "$(sf STAGES.md)" | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); if (k ~ /^STAGE-/) { sub(/^STAGE-0*/, "", k); if (k == "") k = 0; m = k } } END { print m + 0 }'; }
title() { awk -F'|' -v r="$1" '{ a = $1; gsub(/[ \t]/, "", a) } a == r { t = $4; gsub(/^[ \t]+|[ \t]+$/, "", t); sub(/\. .*/, ".", t); print t; exit }' "$(sf PRD.md)" 2>/dev/null; }
rname() { q=$(printf '%s\n' "$1" > "$SX/r1"; rreqs "$SX/r1" | head -n 1); if [ -n "$q" ]; then n=$(title "$q"); [ -z "$n" ] || { echo "$n"; return; }; fi; plr; awk -F'\t' -v r="$1" '$1 == r { print $8; exit }' "$SX/plr"; }
# srows <N>: the rows of the stage's steps (planner limits, later rows and records apart)
srows() { psteps; plr; for s in $(stp "$1"); do awk -F'\t' -v s="$s" '$1 == s { print $2 }' "$SX/ps"; done | sort -u | awk -F'\t' 'FILENAME == ARGV[1] { if ($6 ~ /^(limit|later|record)$/) X[$1] = 1; next } !($1 in X)' "$SX/plr" -; }
# stix <N> <commit> [<graph>]: the stage's steps' tickets merged at or before the commit. call-cost part 8 (K16): the tickets of every step
# (tix's rule) and their merges in one awk each, and which merges the commit holds by one git command (cgraph), or from <graph> when given
# (a cgraph file holding the commit), not three processes a ticket
stix() { stp "$1" > "$SX/stp"; _sg=${3:-$SX/sg}; [ -n "${3:-}" ] || case $2 in ''|-*) : > "$_sg" ;; *) printf '%s\n' "$2" | cgraph "$_sg" ;; esac
  awk -v SF="$SX/stp" 'BEGIN { while ((getline l < SF) > 0) S["step=" l] = 1 } $1 == "published" { for (i = 3; i <= NF; i++) if ($i in S) K[$2] = 1 } $1 == "withdrawn" { delete K[$2] } END { for (n in K) print n }' "$LOG" 2>/dev/null | sort -u |
    awk -v X="$2" -v CG="$_sg" -v MP="$D/merged-prs" -v MG="$D/merges" -v RD="$RD" 'BEGIN { '"$MLOAD"'; '"$GLOAD"' } '"$GFN"' { t = $0; sub(/^[ \t]+/, "", t); sub(/[ \t]+$/, "", t); if (!(t in MV)) next; split(MV[t], w, " "); m = w[2] } m != "" && (m == X || isanc(m, X)) { print t }'; }
# qtouch <mode> <reqs> <grades> <graph> (call-cost part 8, K16): of each requirement in <reqs> (a line each, in order), `3 <q> not graded`
# when it has no grade, or `3 <q> graded before a merge that touched it` at the first merge kept that touches its rows (their tickets' rows,
# trows) and that the commit of its grade's candidate does not hold, as cconds and endconds judged it a requirement and a merge at a time:
# mode c, cconds's (grades: stage N's s1, `<q> TAB <verdict> TAB <candidate>`, the last line of q; rows: its inventory rows whose
# requirement column holds q as cconds matched it; PD-3: a merge the build being closed, X, does not hold counts only when its ticket has a row of the stages up to N,
# $SX/up<N>, as sdue names a new candidate: no other merge brings one), mode e, endconds's (grades: `<q> TAB <stage> TAB <candidate>` sorted, the last line of
# q; rows: those whose column names q as a word). One awk over the records, the ancestry from <graph> (cgraph)
qtouch() { awk -v Y="$1" -v GF="$3" -v SDN="$SD/${N:-}" -v SD="$SD" -v IV="$(sf INVENTORY.md)" -v MG="$D/merges" -v LG="$LOG" -v CG="$4" -v X="${X:-}" -v UP="$SX/up${N:-}" '
  BEGIN { '"$GLOAD"'
    if (Y == "c") while ((getline l < UP) > 0) U[l] = 1
    while ((getline l < GF) > 0) { split(l, x, "\t"); if (Y == "c") { GH[x[1]] = (x[3] != ""); GD[x[1]] = SDN "/" x[3] } else { GH[x[1]] = 1; GD[x[1]] = SD "/" x[2] "/" x[3] } }
    while ((getline l < LG) > 0) { n = split(l, w); if (w[1] == "published" || w[1] == "amended") for (i = 3; i <= n; i++) if (w[i] ~ /^rows=/) TR[w[2]] = substr(w[i], 6) }
    while ((getline l < MG) > 0) { rdv(l, 4, v); if (v[4] == "" || v[4] == "-") continue; MT[++nm] = v[2]; MM[nm] = v[4] }
    while ((getline l < IV) > 0) { if (!ir && l ~ /^```vid-inventory/) { ir = 1; IL[++ni] = l; continue } if (ir) { IL[++ni] = l; if (l ~ /^```$/) ir = 0 } } }
  function rdv(l, n, v,   i) { sub(/^\t+/, "", l); sub(/\t+$/, "", l); for (i = 1; i < n; i++) if (match(l, /\t+/)) { v[i] = substr(l, 1, RSTART - 1); l = substr(l, RSTART + RLENGTH) } else { v[i] = l; l = "" } v[n] = l }
  function touch(t,   n, z, i) { n = split(TR[t], z, ","); for (i = 1; i <= n; i++) if (z[i] !~ /^-*$/ && (z[i] in QS)) return 1; return 0 }
  function own(t,   n, z, i) { n = split(TR[t], z, ","); for (i = 1; i <= n; i++) if (z[i] in U) return 1; return 0 }
  { q = $0; gsub(/^[ \t\n]+|[ \t\n]+$/, "", q); if (!GH[q]) { print "3 " q " not graded"; next }
    Xg = ""; k0 = 0; f = GD[q] "/commit"; while ((getline l < f) > 0) Xg = (k0++ ? Xg "\n" : "") l; close(f); sub(/\n+$/, "", Xg)   # as $(cat <file>)
    split("", QS); for (j = 1; j <= ni; j++) { split(IL[j], y, "|"); a = y[1]; gsub(/[ \t]/, "", a); if (a == "") continue
      if (Y == "c") { if (index(" " y[7] " ", " " q) || index(y[7], q ",") || index(y[7], q " ")) QS[a] = 1 }
      else { n = split(y[7], z, /[ ,]+/); for (i = 1; i <= n; i++) if (z[i] == q) { QS[a] = 1; break } } }
    for (j = 1; j <= nm; j++) { if (!touch(MT[j])) continue; if (MM[j] == Xg || isanc(MM[j], Xg)) continue; if (Y == "c" && MM[j] != X && !isanc(MM[j], X) && !own(MT[j])) continue; print "3 " q " graded before a merge that touched it"; break } }
  '"$GFN" "$2"; }
# unsigned <gate>… (docs/specs/R12-SMALL-SPEC.md, P8-4): each row a named person has not signed yet, of the spec as the team has it (sf), at one of the gates,
# `<row> waits for <who> to sign <record>` a line; exit 0 when there is one. A gate: `stage <N>`, the close of that stage or an earlier one, `stage`, any
# stage's, or `gate <1|2|3>`, /vid deploy's. The rows are read once a process, by inventory.sh signoffs; a reading that fails stops the close, never `none`
unsigned() { if [ ! -f "$SX/so" ]; then : > "$SX/so.t"; _uf=$(sf INVENTORY.md); if [ -f "$_uf" ] && { grep -qi 'owed:[[:space:]]*sign-off' "$_uf"; [ $? != 1 ]; }; then
      sh "$HERE/inventory.sh" signoffs "$_uf" > "$SX/so.t" 2> "$SX/so.e" || { echo "ViD close: refused — the sign-offs cannot be read (checks/inventory.sh signoffs): $(grep -v '^[[:space:]]*$' "$SX/so.e" | head -n 1)" >&2; kill -s USR1 $$ 2>/dev/null; exit 1; }; fi; mv "$SX/so.t" "$SX/so"; fi
  [ -s "$SX/so" ] || return 1; printf '%s\n' "$@" | awk -v S="$SX/so" '{ G[++n] = $0 } END { while ((getline l < S) > 0) { split(l, x, "\t"); if (x[5] != "unsigned") continue
      for (i = 1; i <= n; i++) if (x[4] == "/vid deploy " G[i] || (x[4] ~ /^stage / && (G[i] == "stage" || (G[i] ~ /^stage / && substr(x[4], 7) + 0 <= substr(G[i], 7) + 0)))) { print x[1] " waits for " x[2] " to sign " x[3]; f = 1; break } } exit !f }'; }
# cconds <N>: each unmet condition of the close at the newest candidate, `<n> <why>` a line in $SX/cc<N>; exit 0 when none
cconds() { N=$1; c=$(snc "$N"); F=$SD/$N/$c; U=$SX/cc$N; : > "$U"; [ -n "$c" ] && [ -f "$F/named" ] || { echo "0 no candidate" > "$U"; return 1; }; [ ! -f "$F/withdrawn" ] || { echo "0 its candidate $c withdrawn $(wdby "$F")" > "$U"; return 1; }; X=$(cat "$F/commit"); plr
  # call-cost part 8 (K16): the rows' states and marks in one awk (HLOAD), not two processes a row
  srows "$N" > "$SX/sr$N"; awk -v HD="$HAND" -v PL="$SX/plr" 'BEGIN { '"$HLOAD"'; while ((getline l < PL) > 0) { split(l, f, "\t"); MK[f[1]] = MK[f[1]] "\n" f[7] } }
    function mk(r, re,   n, a, j) { n = split(MK[r], a, "\n"); for (j = 2; j <= n; j++) if (a[j] ~ re) return 1; return 0 }
    { r = $0; gsub(/^[ \t]+|[ \t]+$/, "", r); w = H[r] } w == "paid" || w == "known-limit" { next } w == "accepted" || w == "accepted-by-ruling" { if (mk(r, "(^| )(seam|owed-staging)( |$)")) print "1 " r " " w ", not paid at staging"; next }
    w == "owed" { if (!mk(r, "(^| )owed-(rehearsal|production)( |$)")) print "1 " r " owed, not paid"; next } w == "" { print "1 " r " not yet decided"; next } { print "1 " r " " w }' "$SX/sr$N" >> "$U"
  ! _hr=$(bheld "$N" "$F") || echo "1 $_hr landed, not decided" >> "$U"   # FB-7 A1
  _tl=$(taskleft "$N" "$F") && echo "2 ticket $(echo $_tl) merged after its full run, whose older tests no run has covered" >> "$U"   # docs/specs/STEP-TESTS-SPEC.md, R5; FLOW-WAITS-SPEC.md, A3
  # FLOW-WAITS-SPEC.md (A1): a late step's own close still out keeps the new candidate from being due (sdue), so it holds the stage here
  for _cs in $(stp "$N"); do _ck=$(nk "$_cs"); [ -z "$_ck" ] || [ -f "$C/$_cs/$_ck/withdrawn" ] || closed "$_cs" || [ -f "$C/$_cs/$_ck/done" ] || echo "2 close $_cs out" >> "$U"; done
  [ -f "$F/passed" ] || echo "2 C3 not passed" >> "$U"; [ -f "$F/d1/passed" ] || echo "2 D1 not passed" >> "$U"; [ -f "$F/cs/passed" ] || echo "2 CS not passed" >> "$U"
  # call-cost part 8 (K16): every requirement against every merge in one awk (qtouch), the ancestry of stage N's candidates by one git command
  sreqs "$N" > "$SX/rq.$N"; awk '!/^-*$/ && !/^-/' "$SD/$N"/*/commit 2>/dev/null | cgraph "$SX/cg$N"; upto "$N"; qtouch c "$SX/rq.$N" "$SD/$N/s1" "$SX/cg$N" >> "$U"
  [ -f "$F/w1/done" ] || [ -f "$F/w1/none" ] || [ -f "$F/w1/limit" ] || echo "4 W1 not done" >> "$U"   # 0.26.10.28.6 (R1): no walk owed, or the owner's known limit
  stix "$N" "$X" "$SX/cg$N" > "$SX/tk$N"; sh "$HERE/queue.sh" blockers --stage "$N" --tickets "$SX/tk$N" --rows "$SX/sr$N" --steps "$(stp "$N" | tr '\n' ' ')" 2>/dev/null | sed -e 's/^5 later:\([^:]*\):\(.*\)/5 \1 \2 is still to be shown, by a test of a step of this stage/' -e t -e 's/^5 /5 a finding without the owner'"'"'s ruling: /; s/^6 /6 an item for the owner: /' >> "$U"
  unsigned "stage $N" | sed 's/^/6 /' >> "$U"   # P8-4
  [ ! -s "$U" ]; }
# v0.26.10.27.4 (R2): endconds, the project's completion from the records alone, each unmet condition `<n> <why>` a line (every
# unmet row once); exit 0 when none. It writes nothing but its own scratch. 1: the final stage's newest candidate closed, none due;
# 2: every row accepted (or by ruling), paid, a known limit, owed to the rehearsal or production, or a later item's; 3: every live
# requirement's newest S1 grade at a candidate holding every merge touching its rows, and no grade ask out; 4: no ticket open,
# and no line of a merged task changed after its acceptance with no task sent for it, nor one dropped by the owner (P9-7);
# 5: no question open (the PRD's VID-QUESTION lines too; production's items and the offer are none), and nothing a team decision
# owes the architecture (ADR-1b); 6: every finding ruled, a row or fix ruling once its draft landed or was declined, and no sign-off of a
# stage's close or of the staging deploy unsigned (P8-4)
endconds() { U=$SX/end; : > "$U"; F=$(finals); [ "$F" -ge 1 ] || F=1; c=$(snc "$F"); set -- $(sclosed "$F")
  if [ -z "$c" ] || [ "${2:-}" != "$c" ]; then echo "1 stage $F's newest candidate${c:+, $c,} is not closed" >> "$U"; fi; ! sdue "$F" || echo "1 a candidate is due for stage $F" >> "$U"
  # call-cost part 8 (K16): every row's state in one awk (HLOAD), its fields as `read` split them, not a process start a row
  plr; awk -F'\t' -v HD="$HAND" 'BEGIN { '"$HLOAD"' } function rdv(l, n, v,   i) { sub(/^\t+/, "", l); sub(/\t+$/, "", l); for (i = 1; i < n; i++) if (match(l, /\t+/)) { v[i] = substr(l, 1, RSTART - 1); l = substr(l, RSTART + RLENGTH) } else { v[i] = l; l = "" } v[n] = l }
    $2 == "row" { rdv($1 "\t" $5 "\t" $6 "\t" $7, 4, v); if ((v[2] " " v[3]) ~ /later|record|limit/) next; r = v[1]; w = H[r]
      if (w ~ /^(accepted|accepted-by-ruling|paid|known-limit)$/) next; if (w == "owed") { if (v[4] !~ /(^| )owed-(rehearsal|production)( |$)/) print "2 " r " owed, not paid"; next } if (w == "") { print "2 " r " not yet decided"; next } print "2 " r " " w }' "$SX/plr" >> "$U"
  lreqs > "$SX/lq"; for f in $(ls "$SD"/*/s1 2>/dev/null); do x=${f%/s1}; x=${x##*/}; awk -F'\t' -v x="$x" '{ print $1 "\t" x "\t" $3 }' "$f"; done | sort -t"$TAB" -k1,1 -k2,2n -k3,3n > "$SX/g3"
  awk '!/^-*$/ && !/^-/' "$SD"/*/*/commit 2>/dev/null | cgraph "$SX/cge"; qtouch e "$SX/lq" "$SX/g3" "$SX/cge" >> "$U"   # call-cost part 8 (K16): one awk, one git command
  sh "$HERE/grade.sh" out 2>/dev/null | sed 's/^/3 a grade ask out: /' >> "$U"
  for f in $(ls "$SD"/*/*/s1ask 2>/dev/null); do x=${f%/s1ask}; [ -f "$x/s1done" ] || [ -f "$x/s1withdrawn" ] || echo "3 a stage grade out: ${x#$SD/}, #$(sed -n "s/^issue$TAB//p" "$f")"; done >> "$U"
  awk -F'\t' -v GC="$(gclosedl)" -v R=" $(onrec | tr '\n' ' ') " -v T=",${PX}ticket," '$1 == "issue" && !index(GC, " " $2 " ") && (index(R, " " $2 " ") || index("," $3 ",", T)) { print "4 ticket #" $2 " open" }' "$RD" 2>/dev/null >> "$U"; awk -F'\t' '$1 == "open" { print "4 pull request " $2 " open" }' "$RD" 2>/dev/null >> "$U"
  awk -F'\t' -v LG="$LOG" 'BEGIN { while ((getline l < LG) > 0) { split(l, x, " "); if (x[1] == "published" && x[3] == "kind=task") S[substr(x[4], 5)] = 1; if (x[1] == "task-dropped") S[x[2]] = 1 } }
    NF >= 3 && !($4 in S) { i = $3; gsub(/,/, ", ", i); print "4 " i ", changed in #" $2 " after its acceptance, has no task yet" }' "$D/changed-owed" 2>/dev/null >> "$U"   # P9-7
  sh "$HERE/queue.sh" keys 2>/dev/null > "$SX/qk" || : > "$SX/qk"
  # SPEC-ON-GITHUB part 2: nor does a change somebody handed in. EW-4.6 (ENGINEERS-WATCH): a watch item holds nothing; one ruled whose door draft has not landed is counted below, as any ruled draft is
  # AUTO-START R9: nor does ViD's offer of automated mode
  awk -F'\t' -v OW="$D/queue/own" 'BEGIN { while ((getline l < OW) > 0) { split(l, y, "\t"); if (y[5] == "auto") AU["own:" y[1]] = 1 } } ($1 in AU) { next } $1 !~ /^(production|production-lost|finding|findings|stage|grade|watch|signoff|change):/ { print "5 " $2 " open: " substr($3, 1, 80) } $1 ~ /^(finding|findings|stage|grade):/ { print "6 " $2 " not ruled: " substr($3, 1, 80) }' "$SX/qk" >> "$U"
  unsigned stage 'gate 2' | sed 's/^/6 /' >> "$U"   # P8-4
  # ADR-1b: what the team's decisions still owe the architecture, a yes not in yet and a no's task not sent among them; the open question is among the keys above
  if grep -q '^architecture-due ' .vid/metrics-events 2>/dev/null; then
    sh "$HERE/architecture.sh" owed --end > "$SX/ar" 2>/dev/null || echo "5 what the team's decisions owe the architecture could not be read" >> "$U"; sed -n 's/^decisions architecture /5 the architecture: /p' "$SX/ar" >> "$U"; fi
  awk -v I="$D/queue/ids" 'BEGIN { while ((getline l < I) > 0) { split(l, y, "\t"); O[y[2]] = 1 } } /^## Open product questions/ { on = 1; next } on && /^## / { exit } on && /^- Q[0-9]+ / && !($2 in O) { print "5 " $2 " open in RUN-STATE: " substr($0, 1, 80) }' .vid/RUN-STATE.md >> "$U"   # the session's own questions
  grep -n '^VID-QUESTION: ' "$(sf PRD.md)" 2>/dev/null | sed 's/^\([0-9]*\):.*VID-QUESTION:*[[:space:]]*/5 PRD.md:\1 VID-QUESTION /' | cut -c1-120 >> "$U"
  AS=''; [ ! -s .vid/tw/asks/log ] || { AS=1; sh "$HERE/ask.sh" list --left 2>/dev/null | sed 's/^/5 a request to who writes the spec is open: /' | cut -c1-140 >> "$U"; }; awk -F'\t' -v A="$AS" '$3 == "row" || $3 == "fix" || ($3 == "limit" && $2 ~ /^unmet:/) { K[$2] = 1; next } A { delete K[$2] } END { for (k in K) print k }' "$D/queue/answers" 2>/dev/null | sort | while read -r k; do grep -qxF "$k" "$D/queue/doors" 2>/dev/null || continue; ok=''
    for f in $(grep -lxF "$k" "$D"/drafts/*/for 2>/dev/null); do X0=${f%/for}; { [ -f "$X0/landed" ] || [ -f "$X0/declined" ]; } && ok=1; done; [ -n "$ok" ] || echo "6 $k ruled, its draft not landed or declined"; done >> "$U"   # THREE-LAYERS-2, R7, R8: with requests (AS) each left is named, and an item is read by its newest answer, as the stage's end reads it
  [ ! -s "$U" ]; }
# wwords <w1 folder> (0.26.10.28.6, R1): the walk's words, when W1 is none or a limit: none's line, or the limit's words with who answered and when;
# FB-7 C1: a done walk's, when the product stopped items of it (walk.sh read's line, kept in done)
wwords() { if [ -f "$1/none" ]; then head -n 1 "$1/none"; elif [ -f "$1/limit" ]; then printf '%s (%s)\n' "$(sed -n 1p "$1/limit")" "$(sed -n 2p "$1/limit")"; elif [ -s "$1/done" ]; then head -n 1 "$1/done"; fi; }
# FB-7 A3: newbuild <N> <candidate folder>: its newbuild, what makes a new build after this one, by sdue's rule, for the words of a limit's
# question (queue.sh reads it): `merged <n>`, a ticket that holds a row of the stages and merged after it; `open <n>`, one that is open;
# `fix <row> <n>`, the open ticket of the fix line a red row of its runs has. None once a later stage's candidate is named;
# not written while no item of its runs is open
newbuild() { [ -s "$2/items" ] || [ -s "$2/cs/items" ] || return 0; _nx=$(cat "$2/commit" 2>/dev/null); upto "$1"; : > "$SX/nb"
  if sed -n 's/^candidate \([0-9][0-9]*\) .*/\1/p' "$HAND" 2>/dev/null | awk -v n="$1" '$1 > n { f = 1 } END { exit f }'; then
    awk '$1 == "published" { k[$2] = 1 } $1 == "withdrawn" { delete k[$2] } END { for (n in k) print n }' "$LOG" 2>/dev/null | sort -n | while read -r _nt; do trows "$_nt" | grep -qxF -f "$SX/up$1" || continue
      _nm=$(mrg "$_nt" | cut -d' ' -f2); if [ -z "$_nm" ]; then echo "open $_nt"; elif [ "$_nm" != "$_nx" ] && ! anc "$_nm" "$_nx"; then echo "merged $_nt"; fi; done >> "$SX/nb"
    cat "$2/fixes" "$2/cs/fixes" 2>/dev/null | while IFS=$TAB read -r _nf _nr; do _nt=$(fixt "$_nf"); [ -n "$_nt" ] && grep -qx "open $_nt" "$SX/nb" || continue; for _n1 in $_nr; do echo "fix $_n1 $_nt"; done; done > "$SX/nf"; cat "$SX/nf" >> "$SX/nb"; fi
  put "$2/newbuild" < "$SX/nb" || exit 1; }
# FB-7 A3: limits <N> <candidate folder>: each row of the stages up to N the owner ruled a known limit (a journey ruled in part, its
# transitions), `limit TAB <row> TAB <its requirement's name> TAB <its promise> TAB <who, when, and their words when the ruling holds them> TAB <full run: … · staging run: …>`
limw() { _ll=$(awk -F'\t' -v r="$1" '$2 == r && $3 == "limit" { l = $0 } END { print l }' "$D/rulings" 2>/dev/null); [ -n "$_ll" ] || [ "$2" = "$1" ] || { limw "$2" "$2"; return; }
  printf '%s\n' "$_ll" | awk -F'\t' '{ print ($5 == "" ? "the owner" : $5) ($1 == "" ? "" : ", " $1) ($4 == "" ? "" : ": " $4) }'; }
limres() { [ -f "$2" ] || { echo 'not run'; return; }; awk -F'\t' -v r="$1" -v b="${1%-T[0-9]*}" '$1 == "row" && ($4 == r || $4 == b || index($4, r "-T") == 1) { n++; if ($5 == "failed") f = 1; else if ($5 == "could not run") c = 1; else if ($5 != "passed") o = 1 } END { print f ? "failed" : c ? "could not run" : (o || !n) ? "not run" : "passed" }' "$2"; }
limits() { upto "$1"; plr; for _l0 in $(awk -F'\t' '$2 == "known limit" { print $1 }' "$D/state" 2>/dev/null | sort -u); do _lb=${_l0%-T[0-9]*}; grep -qxF "$_lb" "$SX/up$1" || continue; if limited "$_lb"; then echo "$_lb"; else echo "$_l0"; fi; done | awk '!s[$0]++' | while read -r _l1; do _lb=${_l1%-T[0-9]*}
    _lq=$(awk -F'\t' -v r="$_lb" 'index($1, r "-T") == 1 && $2 == "known limit" { print $1; exit }' "$D/state"); printf 'limit\t%s\t%s\t%s\t%s\tfull run: %s · staging run: %s\n' "$_l1" "$(rname "$_lb")" "$(awk -F'\t' -v r="$_lb" '$1 == r { print $8; exit }' "$SX/plr")" "$(limw "$_l1" "${_lq:-$_l1}")" "$(limres "$_l1" "$2/read")" "$(limres "$_l1" "$2/cs/read")"; done; }
designs() { grep -q '^finding [^ ]* [0-9]* design ' .vid/plan/ready 2>/dev/null || return 0; sh "$HERE/plan.sh" designs --stage "$1" > "$SX/dsg" 2> "$SX/dse" || { echo "ViD close: the designs of stage $1 could not be read, so the facts lack them: $(head -n 1 "$SX/dse")" >&2; return 0; }; grep "^design$TAB" "$SX/dsg" || :; }
# summary --stage <N> (R2): the facts the summary must name, <c>/facts.txt: `working`, `went-back`, `decided <id> <words>` (0.26.10.29.5,
# DP-1 R4: every answer not given by the owner, `<words> (by <who>)`; each DECISIONS.md line, a team decision's with how it stands with the
# architecture after a tab, ADR-1b; each model_proposed PRD answer), `walk`, `limit` (FB-7 A3), `design`
# taken <N> (the testing strategy, part P): each finding of stage N's grade and walk, and of its tickets, whose newest ruling is work (row or fix), one
# `taken TAB <key> TAB <what was found> TAB <the ruling's words>` fact: the summary names those that no pattern of their item would have shown
taken() { stp "$1" | awk -F'\t' -v N="$1" 'FILENAME == "-" || FILENAME == "" { S[$1] = 1; next } FILENAME ~ /log$/ { split($0, w, " "); if (w[1] == "published") for (i = 3; i in w; i++) if (w[i] ~ /^step=/ && (substr(w[i], 6) in S)) T[w[2]] = 1; next }
    { split($2, k, ":"); if ((k[1] == "stage" && k[2] == N && k[4] != "lows") || (k[1] == "finding" && (k[2] in T))) { if (!($2 in V)) o[++n] = $2; V[$2] = $3; W[$2] = $4 } } END { for (i = 1; i <= n; i++) if (V[o[i]] ~ /^(row|fix)$/) print o[i] "\t" W[o[i]] }' - .vid/tw/log "$D/queue/answers" 2>/dev/null |
  while IFS=$TAB read -r k w; do r=${k#*:}; r=${r#*:}; case $k in finding:*) _t=${k#finding:}; _t=${_t%%:*}; _p=$(awk -F'\t' -v t="$_t" '$2 == t { p = $1 } END { print p }' "$D/queue/prs" 2>/dev/null); x=$(sed -n "${r}p" "$D/queue/f.$_p" 2>/dev/null || :) ;;
    stage:*:case:*|stage:*:moved:*) x=$r ;; stage:*:w*) x=$(sed -n "${r#*:w}p" "$SD/$1/${r%%:*}/w1/findings" 2>/dev/null | cut -f2 | sed 's/^W1 //' || :) ;; *) x=$(sed -n "${r#*:}p" "$SD/$1/${r%%:*}/findings" 2>/dev/null || :) ;; esac; printf 'taken\t%s\t%s\t%s\n' "$k" "$(printf %s "${x:-its record is gone}" | tr '\t' ' ')" "$w"; done; }
cmd_summary() { N=${2:?}; c=$(snc "$N"); F=$SD/$N/$c; [ -n "$c" ] || die "no candidate for stage $N"; P=$(awk '$1 == "stage-closed" { for (i = 2; i <= NF; i++) if ($i ~ /^at=/) t = substr($i, 4) } $1 == "stage" && / name=run / && / state=start / && r == "" { for (i = 2; i <= NF; i++) if ($i ~ /^at=/) r = substr($i, 4) } END { print (t != "" ? t : r) }' .vid/metrics-events 2>/dev/null); PX=$(grep -c '^stage-closed ' .vid/metrics-events 2>/dev/null || true); [ "${PX:-0}" -gt 0 ] && PX=1 || PX=''   # since the newest close of any stage, else the run's start
  { sreqs "$N" | while read -r q; do [ "$(awk -F'\t' -v q="$q" '$1 == q { print $2 }' "$SD/$N/s1" 2>/dev/null)" = pass ] && printf 'working\t%s\t%s\n' "$q" "$(title "$q")"; done
    # went back: the regressions of the stage's closes and its candidates' C3 and CS, and its rows' resets at a landing
    for x in $(stp "$N"); do ls -d "$C/$x"/[0-9]* 2>/dev/null; done > "$SX/fd"; ls -d "$SD/$N"/[0-9]* "$SD/$N"/[0-9]*/cs 2>/dev/null >> "$SX/fd"
    while read -r f; do [ -f "$f/result" ] || continue; d=$(dirname "$f"); case $f in */cs) pf='' ;; *) pf=$(for j in $(ls "$d" | grep -E '^[0-9]+$' | sort -n); do [ "$j" -lt "${f##*/}" ] && [ -f "$d/$j/result" ] && echo "$d/$j"; done | tail -n 1) ;; esac; [ -n "$pf" ] || continue
      awk -F'\t' 'NR == FNR { b[$1] = $2; next } $2 == "red" && b[$1] == "green" { print $1 }' "$pf/result" "$f/result" | while read -r r; do printf 'went-back\t%s\t%s\t%s\n' "$r" "$(rname "$r")" "a regression at ${f#.vid/decide/}"; done; done < "$SX/fd"
    srows "$N" > "$SX/srs"; for x in $(ls "$D/drafts" 2>/dev/null | grep -E '^[0-9]+$'); do [ -f "$D/drafts/$x/landed" ] || continue; awk -F'\t' '$1 == "reset" { print $2 }' "$D/drafts/$x/sets" 2>/dev/null | grep -xF -f "$SX/srs" | while read -r r; do printf 'went-back\t%s\t%s\t%s\n' "$r" "$(rname "$r")" "reset at draft $x's landing"; done; done
    # decided for you: the answers not given by the owner since the newest close of any stage, and each D-NNN added to DECISIONS.md since
    # 0.26.10.29.5 (DP-1 R4): lib.sh's notowner, the queue's answers and the held-row rulings alike (a delegate's, RM's, a stand-in's, the
    # round's own), each with who gave it; a held row by its Q line, or by its row when it has none (the round's own ruling is asked of nobody)
    notowner | awk -F'\t' -v p="$P" -v x="$PX" -v I=.vid/decide/queue/ids 'BEGIN { while ((getline l < I) > 0) { split(l, y, "\t"); Q[y[1]] = y[2] } } (x ? $1 > p : $1 >= p) { k = $2; if (k ~ /^held:/) k = (k in Q) ? Q[k] : substr(k, 6); print "decided\t" k "\t" ($4 == "" ? $3 : $4) " (by " $5 ")" }'   # strictly after a close
    git log --since="${P:-1970-01-01T00:00:00Z}" -p -- DECISIONS.md 2>/dev/null | sed -n 's/^+- \*\*\(D-[0-9][0-9]*\)\*\* \(.*\)/decided\t\1\t\2/p'
    # 0.26.10.29.5 (DP-1 R4): each PRD answer row marked model_proposed added since, read from PRD.md's history as DECISIONS.md's, its answer's words
    git log "$(lrev)" --since="${P:-1970-01-01T00:00:00Z}" -p -- PRD.md 2>/dev/null | grep -E '^\+[[:space:]]*A-[0-9]+([[:space:]]+AMENDED)?[[:space:]]*\|[[:space:]]*model_proposed[[:space:]]*\|' | awk -F'|' '{ k = $1; sub(/^\+[ \t]*/, "", k); sub(/[ \t].*/, "", k); a = ""; for (i = 2; i <= NF; i++) { y = $i; gsub(/^[ \t]+|[ \t]+$/, "", y); if (y ~ /^A:/) { a = y; sub(/^A:[ \t]*/, "", a) } } print "decided\t" k "\t" a " (model_proposed, PRD.md)" }'
    wwords "$F/w1" | while IFS= read -r l; do printf 'walk\t%s\n' "$l"; done   # 0.26.10.28.6 (R1): the walk, when no screen walk was owed or the owner closed without it; the summary carries the words as they stand
    limits "$N" "$F"; designs "$N"   # FB-7 A3; what the stage's designs came to
    # the testing strategy, part P: how the stage went, ten numbers from the records, and the findings taken as work; neither refuses a summary
    sh "$HERE/metrics.sh" stage-numbers "$N" 2>/dev/null | sed -n "s/^- \([^:]*\): \(.*\)\$/number$TAB\1$TAB\2/p"; taken "$N"
    # EW-4.8 (ENGINEERS-WATCH): the watch's line, while a watcher: line stands: the checks by family and the findings by kind
    _wl=$(sh "$HERE/queue.sh" watchline 2>/dev/null || true); [ -z "$_wl" ] || printf 'watch\t%s\n' "$_wl"
  } | awk -F'\t' '!s[($1 == "decided") ? $0 : $1 FS $2 FS $4]++' > "$SX/facts"   # 0.26.10.29.5 (DP-1 R4): a decided fact by its whole line, so two rulings on one row are two facts and only one written alike is dropped
  # a went-back fact once only: not one an earlier close of this stage already named
  for o in $(sed -n "s/^stage-closed $N | stand-in: RM at [0-9a-f]* candidate \([0-9]*\).*/\1/p" "$HAND" 2>/dev/null); do [ "$o" = "$c" ] || cat "$SD/$N/$o/facts.txt" 2>/dev/null; done | awk -F'\t' '$1 == "went-back" { print $2 "\t" $4 }' | sort -u > "$SX/old"   # an earlier close's facts alone
  awk -F'\t' 'FILENAME == ARGV[1] { O[$1 FS $2] = 1; next } !($1 == "went-back" && (($2 FS $4) in O))' "$SX/old" "$SX/facts" > "$SX/ft0" || exit 1
  # ADR-1b: each decision of the team's says how it stands with the architecture (architecture.sh stands), its fourth field, once, its newest line; none where it was never read
  : > "$SX/as"; ! grep -q '^architecture-due ' .vid/metrics-events 2>/dev/null || sh "$HERE/architecture.sh" stands > "$SX/as" 2>/dev/null || : > "$SX/as"
  awk -F'\t' 'FILENAME == ARGV[1] { S[$1] = $2; next } $1 == "decided" && ($2 in S) && $3 ~ /[|] origin: dev-side/ { if (!o[$2]++) print $0 "\t" S[$2]; next } { print }' "$SX/as" "$SX/ft0" > "$SX/ft" || exit 1; put "$F/facts.txt" < "$SX/ft" || exit 1; echo "facts $N $(grep -c . "$F/facts.txt") at $F/facts.txt"; }
# the summary's three checks (CK-R-139 to 141): its words name every went-back requirement and every decision's id
sumcheck() { S=$F/summary.md; [ -s "$S" ] || { echo "no summary at $S"; return 1; }
  awk -F'\t' '$1 == "walk" { print $2 }' "$F/facts.txt" | while IFS= read -r w; do grep -qF -- "$w" "$S" || { echo "the summary does not say the walk's outcome: $w"; exit 1; }; done || return 1   # 0.26.10.28.6 (R1)
  awk '{ t = t $0 "\n" } END { a = index(t, "Went back"); if (!a) exit; t = substr(t, a); b = index(t, "Decided for you"); print (b ? substr(t, 1, b - 1) : t) }' "$S" > "$SX/wb"   # the text between Went back and Decided for you
  awk -F'\t' '$1 == "went-back" { print $3 }' "$F/facts.txt" | sort -u | while IFS= read -r n; do grep -qiF -- "$n" "$SX/wb" || { echo "the summary's went back misses: $n"; exit 1; }; done || return 1
  # FB-7 A3: a line for each known limit in its part Known limits, by its requirement's name: as many lines of it as rows
  awk 'f && /^#/ { exit } /Known limits/ { f = 1 } f' "$S" > "$SX/kl"
  awk -F'\t' '$1 == "limit" { c[$3]++ } END { for (n in c) print c[n] "\t" n }' "$F/facts.txt" | while IFS=$TAB read -r k n; do [ "$(grep -ciF -- "$n" "$SX/kl")" -ge "$k" ] || { echo "the summary's known limits miss: $n (a line for each: $k)"; exit 1; }; done || return 1
  # FB-8 E5: an id counts unless a letter or a digit follows it, or a colon or a hyphen and one of them, or a longer decided id that holds it stands there; every id missing, in one line
  awk -F'\t' '$1 == "decided" { print $2 }' "$F/facts.txt" | LC_ALL=C sort -u > "$SX/dids"
  _dm=$(while IFS= read -r i; do awk -v i="$i" 'BEGIN { n = length(i) } FILENAME == ARGV[1] { if (length($0) > n && index($0, i)) J[++m] = $0; next }
    { o = 0; while ((p = index(substr($0, o + 1), i)) > 0) { q = o + p; o = q; a = substr($0, q + n, 2); b = q > 1 ? substr($0, q - 1, 1) : ""; if (a ~ /^[:-]?[0-9A-Za-z]/ || b ~ /[0-9A-Za-z:]/) continue
      x = 0; for (k = 1; k <= m; k++) for (d = 1; d + n - 1 <= length(J[k]); d++) if (q >= d && substr(J[k], d, n) == i && substr($0, q - d + 1, length(J[k])) == J[k]) x = 1
      if (!x) { f = 1; exit } } } END { exit !f }' "$SX/dids" "$S" || printf '%s\n' "$i"; done < "$SX/dids")
  [ -z "$_dm" ] || { echo "the summary misses the decision$([ "$(printf '%s\n' "$_dm" | grep -c .)" = 1 ] || echo s) $(printf '%s\n' "$_dm" | paste -sd ',' - | sed 's/,/, /g')"; return 1; }; return 0; }
# slowtask step <S> | stage <N> [<c>] (docs/specs/SLOW-TESTS-SPEC.md, R3 to R6; both GitHub modes), at each green close: the slowest of the slow test files its run shows (results.sh
# slow), three at most, are one task ticket into the next stage, and on record in .vid/decide/slow-files (`<file> TAB <seconds then> TAB <task key> TAB <time>`); in the last stage
# into that stage itself, only while a step of it has no ticket yet. While an earlier such task is open none is made (slowopen; one written and not sent is, till it goes out or is
# dropped; one GitHub manual held goes out here after a switch to auto). In GitHub manual the task is written and held for the owner's word. It runs apart, and holds no close: what
# fails is said, nothing is on record, and the next close finds the same files again
STL="Make the slowest tests faster, each criterion's promise unchanged"
slowopen() { onrec > "$SX/slr"; cat "$D/merges" "$D/merged-tickets" 2>/dev/null | awk -F'\t' 'NF >= 4 { print $2; next } NF == 2 { print $1 }' > "$SX/slm"; for _sf in $(grep -lxF "task: $STL" .vid/tw/tasks/t*.md 2>/dev/null); do _sk=${_sf##*/}; _sk=${_sk%.md}
    _sp=$(awk -v k="key=$_sk" '$1 == "published" && $3 == "kind=task" && $4 == k { n = $2 } END { print n }' "$LOG" 2>/dev/null); if [ -n "$_sp" ]; then grep -qx "$_sp" "$SX/slr" && ! grep -qx "$_sp" "$SX/slm" || continue; return 0; fi
    cut -f3 "$D/slow-files" 2>/dev/null | grep -qx "$_sk" && ! grep -q "^task-dropped $_sk " "$LOG" 2>/dev/null || continue
    manual || grep -q "^held $_sk " .vid/tell/log 2>/dev/null || { gh_ tw-task "$_sk" > "$SX/slo" 2> "$SX/sle" || { echo "slow-tests $_sw not sent: $(tail -n 1 "$SX/sle")"; return 0; }; slowsaid "$(grep -c "$TAB$_sk$TAB" "$D/slow-files")"; }; return 0; done; return 1; }
slowev() { case $_sw in "$_sn") ev "slow-tests stage=$_sn files=$1 task=$2" ;; *) ev "slow-tests step=$_sw files=$1 task=$2" ;; esac; }
slowsaid() { _st=$(sed -n 's/^task //p' "$SX/slo" | tail -n 1); slowev "$1" "$(printf %s "$_st" | tr ' ' ':')"; sed -n 's/.*published ticket #\([0-9]*\).*/published \1/p' "$SX/slo"; echo "slow-tests $_sw $1 files ${_st#* }"; }
slowtask() ( _sw=$2; case $1 in step) _sn=$(stof "$2"); set -- --step "$2" ;; *) _sn=$2; set -- --stage "$2" ${3:+--candidate "$3"} ;; esac; [ -n "$_sn" ] || exit 0; _st=$((_sn + 1))
  if [ "$_sn" -ge "$(finals)" ]; then _st=''; for _x in $(stp "$_sn"); do [ -n "$(tix "$_x")" ] || _st=$_sn; done; [ -n "$_st" ] || exit 0; fi; _sv=$_st; ! slowopen || exit 0
  sh "$HERE/results.sh" slow "$@" > "$SX/slw" 2> "$SX/sle" || { echo "slow-tests $_sw not read: $(tail -n 1 "$SX/sle")"; exit 0; }; [ ! -s "$SX/sle" ] || echo "slow-tests $_sw: $(tail -n 1 "$SX/sle")"; [ -s "$SX/slw" ] || exit 0
  head -n 3 "$SX/slw" > "$SX/sl3"; case $1 in --step) _sd=$C/$2; for _x in $(ls "$_sd" | grep -E '^[0-9]+$' | sort -n); do [ -f "$C/$2/$_x/ask" ] && _sd=$C/$2/$_x; done ;; *) _sd=$SD/$2/${4:-$(snc "$2")} ;; esac
  { slowlim 2>/dev/null | awk -v s="$_sw" -v w="${1#--}" -v n="$(sed -n "s/^issue$TAB//p" "$_sd/ask" | head -n 1)" -v c="$(sed -n "s/^commit$TAB//p" "$_sd/ask" | head -n 1)" '{ print "These test files are slow by this project\047s limits: over " $1 " minutes a time, or over " $2 " once a file has used " $3 " hours in all. The times are those of the run asked in #" n " at " substr(c, 1, 12) ", the close of " w " " s ", the slowest first:" }'
    awk -F'\t' '{ print $1 ": " $2 " minutes now, " $3 " hours in all, " $4 " runs, criteria: " $5 }' "$SX/sl3"; } > "$SX/slk"
  echo "Each test changed for this ticket still proves its criterion's whole promise, and fails again under a break of it." > "$SX/sld"; _sr=0
  gh_ tw-task --task "$STL" --serves "stage $_sv" --why "$SX/slk" --done "$SX/sld" > "$SX/slo" 2> "$SX/sle" || _sr=$?
  case $_sr in 0) ;; 4) echo "slow-tests $_sw refused: $(tail -n 1 "$SX/sle")"; slowev "$(grep -c . "$SX/sl3")" refused; exit 0 ;; *) echo "slow-tests $_sw not sent: $(tail -n 1 "$SX/sle")"; exit 0 ;; esac
  _sk=$(sed -n 's/^task \([^ ]*\) .*/\1/p' "$SX/slo" | tail -n 1); { cat "$D/slow-files" 2>/dev/null; awk -F'\t' -v OFS='\t' -v k="$_sk" -v t="$(stamp)" '{ print $1, sprintf("%.0f", $2 * 60), k, t }' "$SX/sl3"; } > "$SX/sln" && put "$D/slow-files" < "$SX/sln" || exit 0
  slowsaid "$(grep -c . "$SX/sl3")"; exit 0 )
cmd_close_stage() { N=${2:?}; cconds "$N" || die "stage $N cannot close: $(paste -sd ';' "$SX/cc$N")"; c=$(snc "$N"); F=$SD/$N/$c; X=$(cat "$F/commit"); X12=$(printf %.12s "$X")
  set -- $(sclosed "$N"); [ "${2:-}" != "$c" ] || { echo "stage $N closed already at $X12"; return 0; }
  cmd_summary x "$N" > /dev/null; why=$(sumcheck) || { [ ! -f "$F/summary.md" ] || mv "$F/summary.md" "$F/summary.refused.$(date +%s)"; echo "summary-refused $N $why"; ev "stage-summary-refused n=$N"; return 0; }
  slowtask stage "$N" "$c"
  r=$(grep -c . "$SX/sr$N"); dbt=$(while read -r q; do [ "$(hstate "$q")" = owed ] && echo "$q"; done < "$SX/sr$N" | grep -c .)
  { printf '# Stage %s, closed at %s (candidate %s)\n\n## What it holds\n\n' "$N" "$X12" "$c"; for s in $(stp "$N"); do printf -- '- %s: %s rows\n' "$s" "$(awk -F'\t' -v s="$s" '$1 == s' "$SX/ps" | grep -c .)"; done
    printf '\n## C3\n\n%s\n\n## The deploy debt\n\n' "$(cat "$F/numbers" 2>/dev/null || echo 'its first candidate: no earlier close to count against')"
    while read -r q; do [ "$(hstate "$q")" = owed ] && printf -- '- %s: %s\n' "$q" "$(awk -F'\t' -v r="$q" '$1 == r { print $8 }' "$SX/plr")"; done < "$SX/sr$N"
    printf '\n## The findings and their rulings\n\n'; awk -F'\t' -v p="stage:$N:" -v TF="$SX/tk$N" 'BEGIN { while ((getline l < TF) > 0) T[l] = 1 } { split($2, k, ":") } index($2, p) == 1 || (k[1] == "finding" && (k[2] in T)) { print "- " $2 ": " $3 " — " $4 }' .vid/decide/queue/answers 2>/dev/null   # the stage's findings and its tickets' 
    printf '\n## How it went\n\n'; awk -F'\t' '$1 == "number" { if (++n == 1) print "To decide by:\n"; if ($2 == "tests never tried with a planted fault") print "\nBeside them:\n"; print "- " $2 ": " $3 } END { if (!n) print "not recorded" }' "$F/facts.txt"   # part P
    printf '\n## Known limits\n\n'; awk -F'\t' '$1 == "limit" { print "- " $2 ": " $4 " — " $5 " — " $6; f = 1 } END { if (!f) print "none" }' "$F/facts.txt"   # FB-7 A3
    ! grep -q '^watch	' "$F/facts.txt" || { printf '\n## The watch\n\n'; sed -n 's/^watch	//p' "$F/facts.txt"; }   # EW-4.8
    printf '\n## The next stage\n\n'; s2=$(stp "$((N + 1))" | tr '\n' ' '); printf '%s\n' "${s2:-none planned yet, or the final stage}"; } > "$SX/rpt" || exit 1; put "$F/report.md" < "$SX/rpt" || exit 1
  echo "stage-closed $N | stand-in: RM at $X12 candidate $c" >> "$HAND"; ev "stage-closed n=$N sha=$X12 ready rows=$r debt=$dbt"
  cu=$(sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md | head -n 1)
  if [ "$N" -lt "$(finals)" ] && [ "${cu:-0}" -le "$N" ]; then rs_edit sed "s/^stage:[[:space:]]*[0-9][0-9]*/stage: $((N + 1))/; /^beside: $N\$/d" || exit 1; fi   # PD-22: the owner's word for N and N+1 ends with N
  hn=$(sed -n 's/^held-after:[[:space:]]*//p' .vid/RUN-STATE.md | head -n 1)
  if [ "$hn" = "$N" ]; then rs_edit sed "s/^run:.*/run: stopped owner asked to hold after stage $N/" || exit 1; ev "stage-hold n=$N state=on"; echo "held after stage $N: the run stops"; fi
  echo "stage-closed $N at $X12"; }
# nextplan (v0.26.10.26.5 R4): N+1, when stage N's candidate is named, N is not the final stage, no hold is recorded, and the plan holds
# no step of stage N+1
cmd_nextplan() { grep -q '^held-after:' .vid/RUN-STATE.md && return 0; n=''; for x in $(ls "$SD" 2>/dev/null | sort -n); do c=$(snc "$x"); [ -n "$c" ] && [ -f "$SD/$x/$c/named" ] && n=$x; done
  [ -n "$n" ] && [ "$n" -lt "$(finals)" ] || return 0; [ -n "$(stp "$((n + 1))")" ] || echo "$((n + 1))"; return 0; }
