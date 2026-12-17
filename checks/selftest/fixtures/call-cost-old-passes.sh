# Purpose: selftest fixture — the bodies R12-SPEED's passes replaced, as they stood before them, for the case call-cost-passes-court: its
# old side is a copy of checks/ with each section below put in just before the last `case` of the script it names, where a later
# definition wins. A section starts at a line `#@ <script>.sh`; a part of R12-SPEED adds its own. A body that says nothing, or returns
# 1, is a pass whose old way stands beneath it in the product's code (writer.sh's mquiet, mwall and mfall, plan.sh's rd_blk).
# Never run by itself, and changed only when a replaced function's result is changed on purpose, the new way and this one alike.
#@ lib.sh
# part A: one `date` a line, and one awk a writing
epochs() { while IFS= read -r _el; do printf '%s\t%s\n' "$_el" "$(epoch "${_el##*	}")"; done; }
hstages() { cut -f1 "$1" | while read -r n; do F=.vid/tw/out/issue-$n.md; [ -f "$F" ] || continue
    awk -v n="$n" '/^## / { h = ($0 ~ /^## Header[ \t]*$/); next } h && index($0, "- kind: ") == 1 { k = substr($0, 9) } h && index($0, "- stage: ") == 1 { v = substr($0, 10); sub(/,.*/, "", v); gsub(/[ \t]/, "", v) }
      END { if (k ~ /^(step|skeleton)[ \t]*$/ && v ~ /^[0-9]+$/) print "HS\t" n "\t" v }' "$F"; done; }
#@ next.sh
# part A: a ticket at a time
section() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1"; }
differs_() { while read -r _on; do F=.vid/tw/out/issue-$_on.md; [ -f "$F" ] || continue
  section "$F" Rows | sed -n 's/^> \{0,1\}//p' > "$T/dq"
  awk -v n="$_on" -v INV="$1" "$KEY$PROF$PTR"'
    function norm(s) { gsub(/[ \t]+/, " ", s); return tr(s) }
    # cut: the line split on |, each field trimmed, less what rowsec leaves out; the fields in C[1..], their count returned
    function cut(l, C, inv,   f, m, i, x, y, k, c) { m = split(l, f, "|"); k = tr(f[1]); c = 0
      for (i = 1; i <= m; i++) { x = tr(f[i]); y = x; sub(/[ \t].*/, "", y)
        if (x ~ /^owed:[ \t]*prerequisite/ || inv && (x ~ /^(proved-red|golden|module|match):/ || (x ~ /^evidence:/ && x !~ /^evidence:[ \t]*owed$/) || (k ~ /^ROW-/ && i == 8 && x !~ /^owed:/ && y ~ /\//) || (k ~ /^(rule|hostility)$/ && i >= 4 && x !~ /[ \t:]/ && x ~ /\//))) continue
        C[++c] = norm(x) }
      while (c > 0 && C[c] == "") c--; return c }
    # same <quoted field> <inventory field>: equal as it stands, or as the writer writes it (unptr), its words blanked or not (profx);
    # FIX-BATCH-T2 (OW-3): the writer blanks a quoted line after its pointers, so that order too
    function same(q, v) { return q == v || q == norm(unptr(v)) || q == norm(unptr(profx(v))) || q == norm(profx(unptr(v))) }
    BEGIN { while ((getline l < INV) > 0) { k = key(l); if (k != "" && !(k in L)) L[k] = l } }
    { k = key($0); if (k == "" || (k in seen)) next; seen[k] = 1
      if (!(k in L)) { print "differ\t" n "\t" k; next }
      split("", Q); split("", V); a = cut($0, Q, 0); b = cut(L[k], V, 1); d = (a != b)
      for (i = 1; !d && i <= a; i++) if (!same(Q[i], V[i])) d = 1
      if (d) print "differ\t" n "\t" k }' "$T/dq"; done; }
named() { awk -v IDS="$T/ids" 'BEGIN { while ((getline l < IDS) > 0) I[l] = 1 } { m = split($0, w, /[^A-Za-z0-9_-]+/); for (i = 1; i <= m; i++) if ((w[i] in I) && !(w[i] in s)) { s[w[i]] = 1; print w[i] } }' "$1"; }
changes0_() {
  [ -f "$RD" ] || { printf 'unread\tread\t-\tno read kept (.vid/round/read): run next.sh read\n'; return 0; }
  steps_; pubs_; ids_
  awk -F'\t' '{ n = split($3, a, " "); for (i = 1; i <= n; i++) if (!(a[i] in s)) { s[a[i]] = 1; print a[i] "\t" $1 } }' "$T/steps" > "$T/stepof"
  awk -F'\t' '$1 == "unread" && ($2 == "ticket" || $2 == "body") { print $3 }' "$RD" | sort -u > "$T/ubody"
  # GM-2 T5, T7: the answers and ViD's own moves out of a ticket (.vid/next/team-answers); the ids of the applied commit's inventory and
  # of the working tree's, for a pending-only id
  { cat .vid/next/team-answers 2> /dev/null || true; } > "$T/ta"; : > "$T/aids"; AC=$(applied)
  if [ -n "$AC" ] && invat "$AC" > "$T/cia" 2> /dev/null; then keys "$T/cia" | cut -f1 > "$T/aids"; echo "$AC" > "$T/aok"; else rm -f "$T/aok"; fi
  invat > "$T/ciw"; keys "$T/ciw" | cut -f1 > "$T/wids"
  for n in $(awk -F'\t' '$1 == "ticket" { print $2 }' "$RD" | notask); do
    ( chg1 "$n" )
  done; }
chg1() { n=$1
  grep -qx "$n" "$T/ubody" && return 0
  F=.vid/tw/out/issue-$n.md; [ -f "$F" ] || { printf 'unread\twriting\t%s\tno recorded writing (%s)\n' "$n" "$F"; return 0; }
  awk -F'\t' -v n="$n" '$1 == "body" && $2 == n { print substr($0, length($1 $2) + 3) }' "$RD" > "$T/b"
  named "$T/b" | sort > "$T/bn"; named "$F" | sort > "$T/wn"
  comm -23 "$T/bn" "$T/wn" | sed 's/^/added	/' > "$T/ch"
  # dropped (GM-2 T5): against every id the kept body ever held, when there is one; else as phase 1 reads it
  if [ -f ".vid/tw/body/issue-$n" ]; then grep -v '^[[:space:]]*$' ".vid/tw/body/issue-$n" | sort -u > "$T/was"
  elif head -n 1 "$T/b" | grep -q "^Ticket #$n, part 1 of [0-9][0-9]*, writing [0-9a-f]*\.\$"; then
    part1 "$n" "$F" || { printf 'unread\twriting\t%s\tpart 1 of the recorded writing could not be made\n' "$n"; return 0; }
    named "$T/p1" | sort > "$T/was"
  else awk -F'\t' -v n="$n" '$1 == n { m = split($3, a, " "); for (i = 1; i <= m; i++) print a[i] }' "$T/pub" | sort -u > "$T/was"; fi
  comm -23 "$T/was" "$T/bn" | sed 's/^/dropped	/' >> "$T/ch"
  # the evidence (GM-2 T7, §5): for an added id the hash of the body lines that name it; BL-B1 R8 (B1-DROP): for a dropped one what
  # the drop is about, 12 hex of `dropped<TAB><n><TAB><id>`, never the body's other words, so a rewording or a sub-issue never
  # brings an answered drop back
  rm -rf "$T/ev"; mkdir -p "$T/ev"
  awk -F'\t' -v B="$T/b" -v D="$T/ev" -v n="$n" 'BEGIN { while ((getline l < B) > 0) L[++nl] = l } { k++; f = sprintf("%s/%06d", D, k); printf "" > f
      if ($1 == "added") for (i = 1; i <= nl; i++) { m = split(L[i], w, /[^A-Za-z0-9_-]+/); for (j = 1; j <= m; j++) if (w[j] == $2) { print L[i] > f; break } }
      if ($1 == "dropped") printf "dropped\t%s\t%s", n, $2 > f
      close(f) }' "$T/ch"
  HB=$(git hash-object "$T/b"); for _ef in "$T"/ev/*; do [ ! -f "$_ef" ] || printf '%s\n' "$_ef"; done | git hash-object --stdin-paths > "$T/evh"
  # printed unless an answer covers it with the same evidence, or a move of ViD's took the id out of this ticket (a `moved` line);
  # an added id found only in the working tree's inventory is pending-only. BL-B1 R8.2: an answer to a drop recorded before R8, the
  # whole body's hash (HB) its evidence, still covers it while that hash matches
  awk -F'\t' -v n="$n" -v OFS='\t' -v HB="$HB" -v EH="$T/evh" -v AOK="$([ -f "$T/aok" ] && echo 1)" '
    FILENAME == ARGV[1] { S[$1] = $2; next } FILENAME == ARGV[2] { if ($1 == n) { if ($2 == "moved") MV[$3] = 1; else AN[$2, $3, $4] = 1 } next }
    FILENAME == ARGV[3] { AI[$1] = 1; next } FILENAME == ARGV[4] { WI[$1] = 1; next }
    { getline h < EH; e = ($1 == "added") ? h : substr(h, 1, 12); if (($1, $2, e) in AN || ($1 == "dropped" && ($1, $2, HB) in AN) || ($2 in MV)) next
      st = ($1 == "added" && AOK && ($2 in WI) && !($2 in AI)) ? "pending-only" : (($2 in S) ? S[$2] : "-"); print $1, n, $2, st, e }' "$T/stepof" "$T/ta" "$T/aids" "$T/wids" "$T/ch"
}
slow_() { [ -f "$RD" ] && [ -f "$LOG" ] && [ -s .vid/decide/accepted-at ] || return 0; _now=$(date -u +%s)
  awk '$1 == "published" && / kind=step / { s = ""; a = ""; for (i = 3; i <= NF; i++) { if ($i ~ /^step=/) s = substr($i, 6); if ($i ~ /^at=/) a = substr($i, 4) } if (!($2 in P)) { P[$2] = 1; print $2 "\t" s "\t" a } } $1 == "withdrawn" { print "w\t" $2 }' "$LOG" > "$T/sl0"
  : > "$T/sl1"; while IFS="$TAB" read -r n s a; do [ "$n" != w ] || continue; grep -qx "w$TAB$n" "$T/sl0" && continue; [ -n "$a" ] || continue
    f=$(awk -v n="$n" '$2 == n { for (i = 4; i <= NF; i++) if ($i ~ /^at=/) { print substr($i, 4); exit } }' .vid/decide/accepted-at)
    if [ -n "$f" ]; then printf 'a\t%s\n' "$(( $(epoch "$f") - $(epoch "$a") ))" >> "$T/sl1"
    elif ! gclosed "$n" && awk -F'\t' -v n="$n" '$1 == "issue" && $2 == n { f = 1 } END { exit !f }' "$RD" && ! awk -F'\t' -v n="$n" '$2 == n { f = 1 } END { exit !f }' .vid/decide/merges 2> /dev/null; then
      printf 'o\t%s\t%s\t%s\n' "$n" "$s" "$(( _now - $(epoch "$a") ))" >> "$T/sl1"; fi; done < "$T/sl0"
  awk -F'\t' '$1 == "a" { d[++k] = $2 } $1 == "o" { o[++m] = $0 } END { if (k < 3) exit; for (i = 2; i <= k; i++) { x = d[i]; j = i - 1; while (j > 0 && d[j] + 0 > x + 0) { d[j + 1] = d[j]; j-- } d[j + 1] = x }
      md = (k % 2) ? d[(k + 1) / 2] : (d[k / 2] + d[k / 2 + 1]) / 2
      for (i = 1; i <= m; i++) { split(o[i], y, "\t"); if (y[4] + 0 > 2 * md) print "SS\t" y[3] "\t#" y[2] " out " int(y[4] / 86400) " days; the median from publish to first acceptance " int(md / 86400) " days" } }' "$T/sl1"; }
#@ writer.sh
# part A: the passes off, every open ticket and every step worked out by itself
mquiet() { :; }
mwall() { return 1; }
mfall() { return 1; }
openrows() { for n in $(opn); do stl "$n" > "$T/sl.$n"; fld "$(tk "$n")" rows | tr , '\n' | grep -vxF -f "$T/sl.$n" || true; done | grep -v '^-*$' | sort -u; }
why_() { manual || return 0
  for n in $(opn); do mowed "$n" "$(tk "$n")" > "$T/wy"; sed "s/^/why $n /" "$T/wy"; done
  awk -F'\t' '{ print $1 }' "$T/steps" | while IFS= read -r _s; do started "$_s" && [ -n "$(fup "$_s")" ] || continue
    _f=$(mfollow "$_s" | paste -sd , -); [ -z "$_f" ] || printf 'followup %s %s\n' "$_s" "$_f"; done; }
owed_() {
  awk -F'\t' '{ print $1 "\t" $6 }' "$T/steps" | while IFS='	' read -r s kd; do started "$s" || continue
    if ! awk "$KV"' $1 == "published" && kv("step") == s && kv("kind") ~ /^(step|skeleton)$/ { f = 1 } END { exit !f }' s="$s" "$(lgof "$s")"; then
      if [ "$kd" = skeleton ]; then echo 'new skeleton'; else echo "new step $s"; fi
    elif manual; then [ -z "$(mfollow "$s")" ] || echo "new step $s"   # GM-3 U4: per row, the skeleton's step too, beside an open ticket
    elif [ -n "$(lnew "$s")" ]; then sopen "$s" || echo "new step $s"   # R1 (0.26.10.28.10): never beside an open ticket of the step
    elif [ "$kd" != skeleton ] && ! for n in $(opn); do [ "$(fld "$(tk "$n")" step)" = "$s" ] && echo y; done | grep -q y; then
      if manual; then [ -z "$(mfollow "$s")" ] || echo "new step $s"; continue; fi   # GM-3 U4: exactly the closed tickets' reset or reached rows
      srows "$s" | while IFS= read -r r; do lim "$r" || [ "$(sentin "$r" "$s")" = "$(rhash "$r")" ] || { echo "new step $s"; break; }; done; fi
  done; }
#@ planner.sh
# part A: a read a ticket
pstart() {
  # GM-3 S2, under D4 (a step's stage is its own, no ticket held back by stage) and GM M4: in GitHub manual a step with a published ticket (the log's published line, not withdrawn) is of the stage its
  # recorded writing's header names (`- stage: <k>`), its first ticket of kind step or skeleton: $T/pubst, `<step> <k>` a line
  : > "$T/pubst"; if [ -n "$MAN" ] && [ -f .vid/tw/log ]; then
    awk 'function kv(k,   i) { for (i = 3; i <= NF; i++) if (index($i, k "=") == 1) return substr($i, length(k) + 2); return "" }
      $1 == "withdrawn" { W[$2] = 1 } $1 == "published" && $2 ~ /^[0-9]+$/ && !($2 in K) { O[++n] = $2; K[$2] = kv("kind"); S[$2] = kv("step") }
      END { for (i = 1; i <= n; i++) if (!(O[i] in W) && K[O[i]] ~ /^(step|skeleton)$/ && S[O[i]] != "") print O[i] " " S[O[i]] }' .vid/tw/log |
    while read -r n s; do [ -f ".vid/tw/out/issue-$n.md" ] || continue
      k=$(awk '/^## / { h = ($0 ~ /^## Header[ \t]*$/); next } h && index($0, "- stage: ") == 1 { v = substr($0, 10); sub(/,.*/, "", v); gsub(/[ \t]/, "", v); print v; exit }' ".vid/tw/out/issue-$n.md")
      case $k in ''|*[!0-9]*) ;; *) echo "$s $k" ;; esac; done > "$T/pubst"; fi
  # FP-P3 R8: the started steps, as the ticket writer reads them (writer.sh's started): a step-start event names it; in GitHub
  # manual a published or amended ticket of the step too
  { awk '$1 == "step-start" { for (i = 2; i <= NF; i++) if (index($i, "step=") == 1) print substr($i, 6) }' .vid/metrics-events 2>/dev/null || :
    [ -z "$MAN" ] || awk '$1 == "published" || $1 == "amended" { for (i = 3; i <= NF; i++) if (index($i, "step=") == 1) print substr($i, 6) }' .vid/tw/log 2>/dev/null || :; } > "$T/started"   # GM-3 U4, GM M2: as writer.sh's started, a ticket the switch took over has no step-start event
}
#@ plan.sh
# part B: the plan and the charges read again for each step of ready due, and every step not started asked of the whole admission
load_plan() {
  tmpd
  block "$H/.vid/RUN-STATE.md" > "$TMPD/block"
  [ -s "$TMPD/block" ] || { echo "ViD plan: refused — RUN-STATE has no \`\`\`vid-plan block under \"## The plan\"." >&2; return 1; }
  invids > "$TMPD/inv" || : > "$TMPD/inv"
  if ! parse_block "$TMPD/block" "$TMPD/inv" > "$TMPD/parsed"; then
    echo 'ViD plan: refused — the plan block does not hold:' >&2; sed -n 's/^ERR\t/    /p' "$TMPD/parsed" >&2; return 1
  fi
  PLANHASH=$(h256 < "$TMPD/block")
}
started() {
  tmpd; : > "$TMPD/charged"; : > "$TMPD/started"
  [ -f "$H/.vid/metrics-events" ] && awk "$AWKAT"' $1 == "step-start" || $1 == "plan-change" { a = lastat(); if (a == "") a = "0000"; printf "%s\t%09d\t%s\n", a, NR, $0 }' "$H/.vid/metrics-events" | sort -t "$(printf '\t')" -k1,1 -k2,2n | cut -f3- > "$TMPD/sp"
  for l in $(cat "$TMPD/sp" 2>/dev/null); do
    case "$l" in
      step-start*)
        st=$(evkv "$l" step); ph=$(evkv "$l" plan); [ -n "$st" ] || continue
        printf '%s\n' "$st" >> "$TMPD/started"
        [ -n "$ph" ] || continue; pplan "$ph"
        awk -F'\t' -v s="$st" -v h="$ph" '$1 == "row" && $3 == s { print $2 "\t" s "\t" h }' "$TMPD/p.$ph" >> "$TMPD/charged" ;;
      plan-change*)
        ph=$(evkv "$l" hash); [ -n "$ph" ] && [ -s "$TMPD/started" ] || continue; pplan "$ph"
        awk -F'\t' -v h="$ph" -v sf="$TMPD/started" 'BEGIN { while ((getline x < sf) > 0) S[x] = 1 } $1 == "row" && ($3 in S) { print $2 "\t" $3 "\t" h }' "$TMPD/p.$ph" >> "$TMPD/charged" ;;
    esac
  done
  awk -F'\t' '!seen[$1]++' "$TMPD/charged" > "$TMPD/charged.u"; mv "$TMPD/charged.u" "$TMPD/charged"
  # FIX-BATCH-T1 (B-11): GM-3 U4 in every mode — a row the inventory no longer holds has no charge (no orphan of its started
  # step, not in the map, not counted by rule A); only when the read found the inventory's machine block
  if invread; then invids | sort -u > "$TMPD/inv.c"; awk -F'\t' 'FILENAME == ARGV[1] { I[$1] = 1; next } ($1 in I)' "$TMPD/inv.c" "$TMPD/charged" > "$TMPD/charged.k"; mv "$TMPD/charged.k" "$TMPD/charged"; fi
  sort -u "$TMPD/started" -o "$TMPD/started"
}
rd_blk() { :; }
