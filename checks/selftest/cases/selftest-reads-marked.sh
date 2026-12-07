#!/bin/sh
# Purpose: selftest case — every case that reads the shipped tree by a glob or a recursive read says what it reads, in one
# line of its own, `# selftest-reads: the whole tree — <what>` or `# selftest-reads: its fixture alone — <why>`, so a step
# run (run.sh <names>) can run the courts that read the whole tree beside the cases it names. The scan: a line that is not
# a comment and reads by a glob (`*` in a path), `grep -r`, `find` or `ls` over a path rooted at $CHECKS, or at a variable
# the case sets from it (or run after `cd` into such a path), makes the case one that must carry the line; without it the case is refused by name and line.
# A case that reads one shipped file's text by name (a text reader such as grep, awk, sed or cat, or a `<`, given
# $CHECKS/<path> with no glob, or a variable the case set to a path in the tree) carries `# selftest-reads: the files
# <path>, … — <what>` (each path from the top of the tree that holds checks/) or `the whole tree`, else it is refused by
# name and line; running or copying a file is no read. Where the scan can resolve the path, a `the files` mark names it,
# else the case is refused naming the path; in the plugin's own tree (skills/ beside checks/) every path it names exists.
# The scan proves itself on planted cases first; then every case here passes it, the courts known to read the whole
# tree (some by name, every line, which the scan does not see) carry `the whole tree`, and two known readers of named
# files name them. Env: CHECKS.
# selftest-reads: the whole tree — every case in checks/selftest/cases/
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "selftest-reads-marked: $*" >&2; exit 1; }
# scan <top> <file>…: `<name> <line>` for each case with such a read and no selftest-reads line, its first such line;
# `<name> <line> leaves out <path>` for a path read that its `the files` mark leaves out, and, where <top> holds skills/
# (the plugin's own tree), `<name> <line> no file <path>` for a path the mark names that <top> lacks (the awk asks, `?…`)
scan() { _top=$1; shift; _pl=0; [ ! -d "$_top/skills" ] || _pl=1; awk -v plugin="$_pl" '
  function refs(x,   k) { for (k in V) if (x ~ ("\\$\\{?" k "([^A-Za-z0-9_]|$)")) return 1; return 0 }
  # a glob after the root (a pattern'"'"'s `.*` is none), or the root an operand of find, ls or grep -r (single-quoted text
  # left out: it expands nothing)
  function reads(x,   k, r) { gsub(/\047[^\047]*\047/, "", x); for (k in V) { r = "\\$\\{?" k "([^A-Za-z0-9_]|$)"
      if (match(x, "\\$\\{?" k "\\}?[\"/A-Za-z0-9_.{}$-]*\\*") && substr(x, RSTART + RLENGTH - 2, 2) != ".*") return 1
      if (x ~ ("(^|[[:space:](|;&`])(find|ls)[[:space:]][^;&|)]*" r) || x ~ ("grep[[:space:]]+(-[A-Za-z]*[rR]|--recursive)[^;&|)]*" r)) return 1
      # cd into the root, then ls, find or grep -r there
      if (x ~ ("(^|[[:space:](|;&`])cd[[:space:]]+\"?" r "[^;&|)]*(&&|;)[[:space:]]*(ls|find|grep[[:space:]]+(-[A-Za-z]*[rR]|--recursive))([[:space:]]|$)")) return 1 }
    return 0 }
  # reads of a named file. P: the variables set to a path in the tree ($CHECKS, or one of P, followed by nothing or
  # /<path>, or $(cd "<one of P>…" && pwd -P)); R: the path each resolves to from the top ("" the top itself), where the
  # line that sets it holds that assignment alone and literal text after the variable
  function norm(x,   a, o, n, m, j) { n = split(x, a, "/"); m = 0
    for (j = 1; j <= n; j++) { if (a[j] == "" || a[j] == ".") continue; if (a[j] == "..") { if (!m) return "?"; m--; continue } o[++m] = a[j] }
    x = ""; for (j = 1; j <= m; j++) x = x (j > 1 ? "/" : "") o[j]; return x }
  function setp(nm, r, own, after,   k, q, t) { q = r
    for (k in P) if (q ~ ("^\\$\\(cd[[:space:]]+\"?\\$\\{?" k "\\}?[^)]*&&[[:space:]]*pwd([[:space:]]+-P)?[[:space:]]*\\)$")) { P[nm] = 1; delete R[nm]; return }
    gsub(/"/, "", q)
    for (k in P) if (q ~ ("^\\$\\{?" k "\\}?(/[A-Za-z0-9_./${}@+,:=%-]*)?$")) { P[nm] = 1; delete R[nm]; t = q; sub("^\\$\\{?" k "\\}?", "", t)
        if (own && (k in R) && t !~ /[${}]/ && (t = norm(R[k] t)) != "?") R[nm] = t
        return }
    # a value of another kind ends the variable as a path, unless it is only set for one command
    if (after ~ /^[[:space:]]*($|[;&|)])/) { delete P[nm]; delete R[nm] } }
  # mask: quoted text kept as one word, its blanks and separators made plain, and single-quoted text left out (it expands
  # nothing); a $( ) opens a command of its own, inside double quotes too
  function mask(x,   j, c, d, q, st, o) { d = 0; st[0] = ""; o = ""
    for (j = 1; j <= length(x); j++) { c = substr(x, j, 1); q = st[d]
      if (q == "\047") { if (c == q) d--; o = o (c == q ? c : "Q"); continue }
      if (c == "\\") { o = o (q == "\"" ? "__" : c substr(x, j + 1, 1)); j++; continue }
      if (c == "$" && substr(x, j + 1, 1) == "(") { st[++d] = "("; o = o "$("; j++; continue }
      if (q == "\"") { if (c == q) d--; o = o (index("|;&()<>` \t\n", c) ? "_" : c); continue }
      # a comment is left out, to the end of its line
      if (c == "#" && (j == 1 || index(" \t\n;&|(", substr(x, j - 1, 1)))) { while (j <= length(x) && substr(x, j, 1) != "\n") { o = o " "; j++ } j--; continue }
      if (c == "\047" || c == "\"") st[++d] = c
      else if (c == ")" && q == "(") d--
      o = o c }
    md = d; return o }
  function opnd(k) { return "\"?\\$\\{?" k "\\}?\"?(/[A-Za-z0-9_./${}@+,:=%-]*)?\"?([[:space:];|&)<>]|$)" }
  # got: one operand read through k; its path kept where it resolves
  function got(t, k,   p) { if (!nl) nl = gl
    sub(/^[^$]*/, "", t); gsub(/"/, "", t); sub(/[[:space:];|&)<>]$/, "", t); sub("^\\$\\{?" k "\\}?", "", t)
    if (!(k in R) || t ~ /[${}]/ || (p = norm(R[k] t)) == "?" || p == "") return
    if (!(p in RD)) { RD[p] = gl; RO[++nr] = p } }
  function each(x, re, k,   y) { y = x; while (match(y, re)) { got(substr(y, RSTART, RLENGTH), k); y = substr(y, RSTART + RLENGTH - 1); if (RLENGTH <= 1) break } }
  # a text reader given the file as an operand (grep -r is a recursive read, above), or a < redirect from it
  function named(x,   m, c, k) { m = mask(x)
    for (k in P) each(m, "(^|[^<])<[[:space:]]*" opnd(k), k)
    # each command substitution, innermost first, is a command of its own, and in the command around it one word, $@,
    # which no path variable matches and which keeps a path holding it unresolved
    while (match(m, /\$\([^()]*\)/)) { c = substr(m, RSTART + 2, RLENGTH - 3); m = substr(m, 1, RSTART - 1) "$@" substr(m, RSTART + RLENGTH); cmds(c) }
    cmds(m) }
  function cmds(m,   g, n, j, sg, w, k) { n = split(m, g, /[|;&()`]/)
    for (j = 1; j <= n; j++) { sg = g[j]; sub(/^[[:space:]]+/, "", sg)
      while (match(sg, /^(!|then|do|else|elif|if|while|until|\{|time|command|[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*)[[:space:]]+/)) sg = substr(sg, RLENGTH + 1)
      w = sg; sub(/[[:space:]].*/, "", w); sub(/.*\//, "", w)
      if (w !~ /^(grep|awk|sed|cat|head|tail|wc|cut|cmp|diff|cksum|sort|tr|od)$/) continue
      if (w == "grep" && sg ~ /[[:space:]](-[A-Za-z]*[rR][A-Za-z]*|--recursive)([[:space:]]|$)/) continue
      for (k in P) each(sg, "[[:space:]]" opnd(k), k) } }
  function done_(   j) { if (f == "") return
    if (cb != "") { gl = cl; named(cb); cb = "" }
    if (hit != "" && !mark) print hit
    if (nl && !fm && !wt) print cn " " nl
    if (fm && !wt) for (j = 1; j <= nr; j++) if (!(RO[j] in FN)) print cn " " RD[RO[j]] " leaves out " RO[j]
    if (fm && plugin) for (j = 1; j <= nf; j++) print "?" cn " " FL[FO[j]] " " FO[j] }
  FNR == 1 { done_(); f = FILENAME; split("", V); V["CHECKS"] = 1; hit = ""; mark = 0
    cn = f; sub(/.*\//, "", cn); sub(/\.sh$/, "", cn); split("", P); P["CHECKS"] = 1; split("", R); R["CHECKS"] = "checks"
    split("", RD); split("", RO); nr = 0; nl = 0; fm = 0; wt = 0; split("", FN); split("", FL); split("", FO); nf = 0; cb = ""; hd = "" }
  /^# selftest-reads: (the whole tree|its fixture alone) — ./ { mark = 1 }
  /^# selftest-reads: the whole tree — ./ { wt = 1 }
  /^# selftest-reads: the files [^ ]/ { fm = 1; t = substr($0, 29); j = index(t, " — "); if (j) t = substr(t, 1, j - 1)
    m = split(t, fa, ","); for (j = 1; j <= m; j++) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", fa[j]); if (fa[j] != "" && !(fa[j] in FN)) { FN[fa[j]] = 1; FL[fa[j]] = FNR; FO[++nf] = fa[j] } } }
  /^[[:space:]]*#/ && cb == "" { next }
  cb != "" && /^[[:space:]]*#/ { cb = cb "\n" $0; next }
  { s = $0; ln = $0; sub(/^[[:space:]]+/, "", ln); sub(/[[:space:]]+$/, "", ln)
    while (match(s, /(^|[^A-Za-z0-9_$])[A-Za-z_][A-Za-z0-9_]*=/)) {
      a = substr(s, RSTART, RLENGTH); sub(/^[^A-Za-z_]/, "", a); nm = substr(a, 1, length(a) - 1); s = substr(s, RSTART + RLENGTH); r = s
      if (substr(r, 1, 2) == "$(") { i = index(r, ")"); if (i) r = substr(r, 1, i) } else if (match(r, /[[:space:];]/)) r = substr(r, 1, RSTART - 1)
      if (refs(r)) V[nm] = 1
      # a quoted "$(…)" is taken whole, for the path variables
      r2 = r; a2 = substr(s, length(r) + 1)
      if (substr(s, 1, 3) == "\"$(") { i2 = index(s, ")"); if (i2 && substr(s, i2 + 1, 1) == "\"") { r2 = substr(s, 2, i2 - 1); a2 = substr(s, i2 + 2) } }
      setp(nm, r2, ln == nm "=" r, a2) }
    if (hit == "" && reads($0)) { n = f; sub(/.*\//, "", n); sub(/\.sh$/, "", n); hit = n " " FNR }
    # the reads: a command is read whole, its lines joined while a quote or a $( is open at a line'"'"'s end, or the line ends
    # in a backslash (at most 50 lines), and named by its first line; a here-document'"'"'s lines are read one by one, as code
    if (hd != "") { t = $0; sub(/^[[:space:]]+/, "", t); if (t == hd) hd = ""; else if (index($0, "$")) { gl = FNR; named($0) } next }
    L = (cb == "" ? $0 : cb "\n" $0); if (cb == "") cl = FNR
    mm = mask(L); if ((md > 0 || L ~ /\\$/) && FNR - cl < 50) { cb = L; next }
    cb = ""; gl = cl; if (index(L, "$")) named(L)
    if (match(mm, /<<-?[[:space:]]*/)) { t = substr(L, RSTART + RLENGTH); gsub(/["\047\\]/, "", t); if (match(t, /^[A-Za-z0-9_]+/)) hd = substr(t, 1, RLENGTH) } }
  END { done_() }' "$@" | while IFS= read -r _l; do
    case $_l in '?'*) set -- ${_l#?}; [ -e "$_top/$3" ] || echo "$1 $2 no file $3" ;; *) printf '%s\n' "$_l" ;; esac; done; }
# planted cases: the three forms unmarked, refused; marked either way, passed; a glob over scratch and a commented line, passed
D='$'; mkdir "$T/p"
pl() { { printf '#!/bin/sh\n# Purpose: planted. Env: CHECKS.\n'; [ -z "$2" ] || printf '# selftest-reads: %s — planted\n' "$2"; printf 'set -eu\n'; printf '%s\n' "$3" | sed "s/@/$D/g"; } > "$T/p/$1.sh"; }
pl globu '' 'for f in "@CHECKS"/*.sh; do :; done'
pl grepu '' 'R=@CHECKS/..
grep -rn x "@R/devagent" || true'
pl findu '' 'P=$(cd "@CHECKS/.." && pwd -P)
find "@P" -name x'
pl globm 'the whole tree' 'for f in "@CHECKS"/*.sh; do :; done'
pl grepm 'its fixture alone' 'R=@CHECKS/..
grep -rn x "@R/devagent" || true'
pl findm 'the whole tree' 'P=$(cd "@CHECKS/.." && pwd -P)
find "@P" -name x'
pl scratch '' 'T=$(mktemp -d); for f in "@T"/*.sh; do :; done; grep -rn x "@T"'
pl comment '' '# for f in "@CHECKS"/*.sh; do :; done
echo ok'
pl cdu '' '( cd "@CHECKS/selftest/cases" && ls ) > /dev/null'
pl cdm 'the whole tree' '( cd "@CHECKS" && find . -type f ) > /dev/null'
# reads of a named file, against a scratch tree in the plugin's form (checks/x.sh, checks/y.sh, skills/)
pl tgu '' 'grep -q x "@CHECKS/x.sh" || true'
pl tvu '' 'H=@CHECKS/x.sh
grep -q x "@H" || true'
pl tfm 'the files checks/x.sh' 'grep -q x "@CHECKS/x.sh" || true'
pl tfw 'the files checks/y.sh' 'grep -q x "@CHECKS/x.sh" || true'
pl tsh '' 'sh "@CHECKS/x.sh"; cp "@CHECKS/x.sh" /dev/null'
pl tout '' 'O=$(sh "@CHECKS/x.sh" run)
grep -q x "@O" || true'
pl tsk 'the files skills/s/SKILL.md' 'SK="@CHECKS/../skills/s"
wc -l < "@SK/SKILL.md"'
pl tskw 'the files checks/x.sh' 'SK=@CHECKS/../skills/s
sed -n 1p "@SK/SKILL.md"'
pl tnx 'the files checks/z.sh' 'cat "@CHECKS/z.sh" 2> /dev/null || true'
# a reader whose quoted program, or a trailing backslash, carries its operand to a later line
pl tmq '' "awk 'NR == 1 {
  print }' \"@CHECKS/x.sh\" > /dev/null"
pl tmb '' 'grep -q x \
  "@CHECKS/x.sh" || true'
# a command substitution among a reader's operands, and a variable set to a quoted $(cd …) of the tree
pl tcs '' 'grep -q "@(printf x)" "@CHECKS/x.sh" || true'
pl tcsw 'the files checks/y.sh' 'grep -q "@(printf x)" "@CHECKS/x.sh" || true'
pl tqa '' 'H="@(cd "@CHECKS" && pwd -P)"
grep -q x "@H/x.sh" || true'
# a substitution inside the operand: the path is not resolved, so a mark alone is asked
pl tdm 'the files checks/x.sh' 'cat "@CHECKS/@(printf x).sh" > /dev/null'
pl tdu '' 'cat "@CHECKS/@(printf x).sh" > /dev/null'
mkdir -p "$T/tree/checks" "$T/tree/skills/s"; : > "$T/tree/checks/x.sh"; : > "$T/tree/checks/y.sh"; : > "$T/tree/skills/s/SKILL.md"
scan "$T/tree" "$T"/p/*.sh > "$T/out"
for c in globu:4 grepu:5 findu:5 cdu:4 tgu:4 tvu:5 tmq:4 tmb:4 tcs:4 tqa:5 tdu:4; do grep -qx "${c%:*} ${c#*:}" "$T/out" || fail "the planted ${c%:*} was not refused at line ${c#*:}: $(cat "$T/out")"; done
grep -qx 'tfw 5 leaves out checks/x.sh' "$T/out" || fail "the planted tfw, marked for checks/y.sh, was not refused naming checks/x.sh: $(cat "$T/out")"
grep -qx 'tskw 6 leaves out skills/s/SKILL.md' "$T/out" || fail "the planted tskw was not refused naming skills/s/SKILL.md: $(cat "$T/out")"
grep -qx 'tcsw 5 leaves out checks/x.sh' "$T/out" || fail "the planted tcsw, marked for checks/y.sh, was not refused naming checks/x.sh: $(cat "$T/out")"
grep -qx 'tnx 3 no file checks/z.sh' "$T/out" || fail "the planted tnx, naming a file the tree lacks, was not refused: $(cat "$T/out")"
[ "$(grep -c . "$T/out")" = 15 ] || fail "the scan refused other than the fifteen planted to refuse: $(cat "$T/out")"
# the same mark in a project's form (no skills/): no path is checked
mkdir "$T/proj"; cp -R "$T/tree/checks" "$T/proj/checks"
scan "$T/proj" "$T/p/tnx.sh" > "$T/out"; [ ! -s "$T/out" ] || fail "in a project's tree a path was checked: $(cat "$T/out")"
# every case here, nested ones too: none refused (a case's path holds no blank)
scan "$CHECKS/.." $(find "$CHECKS/selftest/cases" -type f -name '*.sh' | LC_ALL=C sort) > "$T/out"
[ ! -s "$T/out" ] || fail "cases that read the shipped tree and carry no selftest-reads line, or a line that leaves out what they read (name, line): $(tr '\n' ',' < "$T/out")"
# two known readers of named files name them
for c in planner-scope:checks/planner.sh:skills/vid-plan/SKILL.md:skills/vid-row-review/SKILL.md pages-plan-index:skills/vid-plan/SKILL.md:skills/vid-view/SKILL.md; do
  n=${c%%:*}; m=$(sed -n 's/^# selftest-reads: the files \(.*\) — .*/\1/p' "$CHECKS/selftest/cases/$n.sh" | tr ',' '\n' | tr -d ' ')
  for f in $(printf '%s\n' "${c#*:}" | tr ':' '\n'); do printf '%s\n' "$m" | grep -qxF "$f" || fail "$n reads $f and its mark does not name it"; done
done
# the courts known to read the whole tree carry `the whole tree`
for c in release-set rule-copyback writer-one-rules plan-rows-unreadable gawk-names cases-own-home citations deploy-down-verb passes devagent-model devagent-dm; do
  [ -f "$CHECKS/selftest/cases/$c.sh" ] || fail "no case $c"
  grep -q '^# selftest-reads: the whole tree — .' "$CHECKS/selftest/cases/$c.sh" || fail "$c.sh reads the whole tree and is not marked so"
done
echo 'selftest-reads-marked: ok'
