#!/bin/sh
# Purpose: a change to the spec prepared by somebody else, or on another machine, handed in on GitHub as a pull request in the spec's home,
# checked, brought forward to the spec as it is now, and taken in or sent back (docs/specs/SPEC-ON-GITHUB-2-SPEC.md, R10 to R14; the
# messages: contract/spec/CONTRACT.md). Nothing of a change's branch is ever run, and nothing goes in without the yes of whoever is in charge.
#   forward <folder of the change> <commit>
#       The change brought forward to <commit>, in the repository this runs in, which holds that commit and the change's base; no model. The
#       folder is a draft's own form: base, files/<spec file>, design/…, deleted (a path a line), review, map and why. In it, on an end that
#       is 0, all of them stand as the change is on <commit>, and `renumbered` holds a line `<old> -> <new>` for each number that changed.
#       Numbers: an id the change defines where the spec defines it, and <commit> defines too, or .vid/decision-ids holds reserved, gets the
#       next free one of its series: in the lines the change adds, its review, its map and its why, nowhere else.
#       Text: git merge-file, a file at a time. What each did to lines of its own stands, side by side too, and two additions at one place both
#       stay, main's first. A line both touched, or an addition inside what the other rewrote, ends it, exit 3, the folder as it was: a line `<file>:<line> <commit, 12> — <what>` for each place. So does an item both amended, whose
#       later text would stand over the other in silence
#   hand-in <draft> [--again <n> | --answers <n>]      in a spec folder: the draft of that number handed in as a change, S-4: one commit of its files on its base, its branch
#       pushed first, its text after. --again: over the change <n>, open and this writer's. The draft's file `handed` keeps `branch`, `commit` and `change`,
#       so the same call after a stop goes on with the same change. --answers: it answers the planner's request #<n>, read here before (`request`); with --again, the
#       request the change before answered. Refused when that is over, when another change stands for it, or when words were added to it since it was read here
#   requests [--wait]      in a spec folder: what the planner asks for in the home, S-12 (THREE-LAYERS-3), `request #<n> <time> — <want>` for each that is open, not answered, and that no
#       change stands for; and once, for a change handed in from here, `answered #<c> <the first line of what was answered>`. --wait: up to 9 minutes, a read a minute, until there is a line
#   request <n>      its text; exit 1 when it is over, answered, or written from a later spec than the one here
#   answer <n> question|nothing "<text>"      S-13, for a request that wants no change made here: a question for the owner; or that the spec says it already, `<id>: <its words>`. `said on request #<n>`
#   yes <n> "<words>"      in a spec folder: S-5 on the change handed in from here, at that commit, by the login in charge alone
#   read      the planner's, with a home in use (else nothing): one read of GitHub, then a line for each thing that stands or is new. Exit 0 always
#       Said while it stands: `change-due <n>` to check; `change-review <n> <folder>`; `change-yes <n>`, a yes not landed yet; `change-place <n> <ids or ->[ — <flags>]`, a yes
#       that waits for the plan, as land says it; `changes unread — <why>`. Said once: `change-back <n> — <why>`; `change-in <n> <commit, 12>`; `change-gone <n>`;
#       `change-other <n> <title>`. The requests in the home are read with them, kept in .vid/tw/asks/issues for ask.sh, and each one of the planner's own that is over is closed, S-14. A change under check is not named. What is owed on GitHub is said here: S-6, S-7, S-8
#   check <n>      the change judged on HEAD, in a folder of its own outside .vid/: `asked <n>`, `change-yes <n>`, `change-review <n> <folder>` or `change-back <n> — <why>`;
#       exit 1: the check itself failed, repeat it. The result is .vid/tw/changes/<n>/<head>/: draft/ (land.sh's own form), at, count, renumbered, decisions, question
#   reviewed <n> <file> [<folder>]      the fresh review's file, `none` or `finding <ids> | <why>` lines: `asked <n>` or `change-back …`. With the folder of the
#       `change-review` line it was made from, exit 1 when that is not the newest version's
#   land <n> [--words "<yes>"] [--by delegate] [--plan <block file>] [--plan-md <file>]      the change taken in, at the head and count that were asked; words may be left out where a yes is
#       recorded. The landing's lines, then `change-in …`. Exit 1 refused; 3 asked again, or paused; 4 GitHub auto: the plan is to be mended first, `change-place <n> <ids>`, its new
#       rows want their place in the block (--plan), or `change-place <n> <ids or -> — <flags>`, what planner.sh check said of the plan with the change in: a line of the block, or of PLAN.md (--plan-md: the whole
#       file as the planner has written it, landed with the change; no change brings one). The yes stands
#   no <n> "<words>"      S-7, and the change closed: `change-gone <n>`
#   moved <draft folder> <commit>      what changed of the spec from the draft's base to <commit> that is not the planner's own, a file a line, then each
#       decision new since whose words name an id the draft changes, `decision: <its line>`; nothing where nothing did. The draft is made by land.sh, `sets` with it
#   .vid/tw/changes/log, `<state> #<n> <head> at=<UTC> …`, the newest of a change counting: seen checked review asked yes landed in back no gone
# Usage: sh checks/change.sh hand-in <draft> [--again <n> | --answers <n>] | requests [--wait] | request <n> | answer <n> question|nothing "<text>" | yes <n> "<words>" | read | check <n> | reviewed <n> <file> [<folder>] | land <n> --words "<yes>" [--by delegate] [--plan <file>] [--plan-md <file>] | no <n> "<words>" | forward <folder of the change> <commit> | moved <draft folder> <commit>
# serves: tickets
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
die() { echo "ViD change: $*" >&2; exit 2; }
ref() { echo "ViD change: refused — $1" >&2; exit "${2:-1}"; }
usage() { sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
CSPEC='PRD.md GRADING-CHECKLIST.md NOTES.md DECISIONS.md INVENTORY.md STAGES.md ARCHITECTURE.md BASELINE.md DESIGN-BRIEF.md DESIGN-AMENDMENT-BRIEF.md'   # land.sh's spec files but PLAN.md, the planner's own

# --- forward ---------------------------------------------------------------------------------------------------------------------------
# defs <file> <its name>: each id the file defines where the spec defines it, one a line, as often as it does: a line of PRD.md's vid-prd
# blocks (an AMENDED one restates, and defines nothing) or a legacy item's heading, an open question's marker, a row, a stage, a decision, a
# checklist line, a note. DESIGN-AMENDMENT-BRIEF.md numbers its own D- lines, no decisions: `brief:D-<n>`, which is never renumbered
defs() { awk -v F="$2" 'function id(s) { sub(/^[ \t]+/, "", s); return match(s, /^[A-Z]+-[0-9]+[ \t]*[|]/) ? substr(s, 1, match(s, /[ \t|]/) - 1) : "" }
    /^[ \t]*```/ { if (B == "" && match($0, /```[A-Za-z0-9_-]+/)) B = substr($0, RSTART + 3, RLENGTH - 3); else if (B == "") B = "-"; else B = ""; next }
    F == "PRD.md" && B ~ /^vid-prd/ { x = id($0); if (x != "") print x; next }
    F == "PRD.md" && B == "" && match($0, /^### [A-Z]+-[0-9]+ \(/) { print substr($0, 5, RLENGTH - 6); next }
    F == "PRD.md" && match($0, /^[ \t]*VID-QUESTION: \(OQ-[0-9]+\)/) { x = substr($0, RSTART, RLENGTH); sub(/^.*\(/, "", x); sub(/\)$/, "", x); print x; next }
    F == "INVENTORY.md" && B == "vid-inventory" && match($0, /^[ \t]*[a-z]+[ \t]*[|]/) { x = id(substr($0, RSTART + RLENGTH)); if (x != "") print x; next }
    (F == "INVENTORY.md" && B == "vid-inventory") || (F == "STAGES.md" && B == "vid-stages") { x = id($0); if (x != "" && (F != "STAGES.md" || x ~ /^STAGE-/)) print x; next }
    F == "DESIGN-AMENDMENT-BRIEF.md" && B == "vid-design-amendments" { x = id($0); if (x != "") print "brief:" x; next }
    B != "" { next }
    F == "NOTES.md" { x = id($0); if (x ~ /^N-/) print x }
    F == "DECISIONS.md" && match($0, /^- \*\*D-[0-9]+\*\*/) { print substr($0, 5, RLENGTH - 6) }
    F == "GRADING-CHECKLIST.md" && match($0, /^- \*\*G-[0-9]+/) { print substr($0, 5, RLENGTH - 4) }' "$1" 2>/dev/null; }
# RNF, the one writer of a changed number: M[<old>] the new one. An id stands alone: no letter, digit, _ or - before it, none of the first three
# after it, nor a - and a digit. A range, `ROW-012..015`, is rewritten when it stays a range; else RBAD holds it
RNF='function rn(s,   o, i, p, q, h, t, a, b, lo, hi, w, k, d, pre) { o = ""; p = ""
    while (match(s, /[A-Z]+-[0-9]+/)) { i = RSTART; h = substr(s, i, RLENGTH); t = substr(s, i + RLENGTH); if (i > 1) p = substr(s, i - 1, 1); o = o substr(s, 1, i - 1); s = t
      if (p ~ /[A-Za-z0-9_-]/ || t ~ /^[A-Za-z_]/ || t ~ /^-[0-9]/) { o = o h; p = substr(h, length(h)); continue }
      if (match(t, /^\.\.([A-Z]+-)?[0-9]+/)) { b = substr(t, 3, RLENGTH - 2); q = substr(t, RLENGTH + 1); pre = h; sub(/[0-9]+$/, "", pre); a = substr(h, length(pre) + 1); w = length(a); lo = a + 0; hi = b; sub(/^[A-Z]+-/, "", hi); d = ""
        for (k = lo; k <= hi + 0; k++) { a = pre sprintf("%0" w "d", k); i = (a in M) ? substr(M[a], length(pre) + 1) - k : 0; if (d == "") d = i; else if (d != i) { RBAD = h ".." b; d = "no"; break } }
        if (d != "no" && d != "" && d != 0) { h = pre sprintf("%0" w "d", lo + d); b = (b ~ /^[A-Z]/ ? pre : "") sprintf("%0" length(hi) "d", hi + d) }
        o = o h ".." b; s = q; p = substr(b, length(b)); continue }
      if (h in M) h = M[h]; o = o h; p = substr(h, length(h)) }
    return o s } BEGIN { while ((getline _l < MP) > 0) { split(_l, _a, " -> "); M[_a[1]] = _a[2] } }'
isbin() { git diff --no-index --numstat -- /dev/null "$1" 2>/dev/null | grep -q '^-'; }
# rnfile <base's or empty> <change's> <out>: the numbers changed in the lines the change adds, in every line with no base's
rnfile() { if [ -n "$1" ] && [ -f "$1" ]; then diff -a "$1" "$2" | awk '/^[0-9]+(,[0-9]+)?[ac][0-9]/ { sub(/^[^ac]*[ac]/, ""); n = split($0, a, ","); print a[1], a[n] }' > "$T/rg"; else echo '1 999999999' > "$T/rg"; fi
  awk -v MP="$T/map" -v R="$T/rg" "$RNF"' BEGIN { while ((getline l < R) > 0) { split(l, a, " "); A[++n] = a[1]; Z[n] = a[2] } i = 1 }
    { while (i <= n && NR > Z[i]) i++; if (i <= n && NR >= A[i]) print rn($0); else print } END { if (RBAD != "") print RBAD > "/dev/stderr" }' "$2" > "$3" 2> "$T/rbad"
  if [ -s "$2" ] && [ -n "$(tail -c 1 "$2" | tr -d '\n')" ]; then awk 'NR > 1 { printf "\n" } { printf "%s", $0 }' "$3" > "$T/nn" && cat "$T/nn" > "$3"; fi   # no newline at its end, as it came
  [ ! -s "$T/rbad" ] || { echo "$4: the range $(head -n 1 "$T/rbad") cannot take its new numbers as a range: write its ids one by one" >> "$T/places"; }; }
# atcm <file> <line or empty> : the commit of main that last touched it, 12
atcm() { _ac=''; [ -z "$2" ] || _ac=$(git blame -l -s -L "$2,$2" "$NB" -- "$1" 2>/dev/null | sed 's/^\^//; s/ .*//'); if [ -z "$_ac" ] || git merge-base --is-ancestor "$_ac" "$OB" 2>/dev/null; then _ac=$(git log -1 --format=%H "$OB..$NB" -- "$1" 2>/dev/null); fi; printf %.12s "${_ac:-$NB}"; }
place() { echo "$1${2:+:$2} $(atcm "$1" "$2") — $3" >> "$T/places"; }
# JNF, a place git calls a conflict, joined a line at a time: join() prints it, or returns 0 when it is unclear. side() lays one side beside the base's
# lines: a line equal as text, or with the same id at its start, is the same line, edited or not (U: touched, V: what stands for it); what is between two such is
# added in its gap (A), or a stretch rewritten as one, whose inner gaps are shut (Z), and its outer ones too when several lines are removed outright
JNF='function key(s) { return match(s, /^[^A-Za-z]*([a-z]+[ \t]*[|][ \t]*)?[A-Z]+-[0-9][A-Za-z0-9-]*/) ? substr(s, 1, RLENGTH) : "" }
  function same(s, t) { return s "" == t "" ? nb + 1 : key(s) != "" && key(s) == key(t) }
  function gap(w, a, p, S, b, q,   i, x) { for (x = ""; b <= q; b++) x = x S[b] "\n"; if (p < a) { A[w, p] = x; return }
    V[w, a] = x; for (i = a; i <= p; i++) { U[w, i] = 1; if (i < p) Z[w, i] = 1 } if (x == "" && p > a) Z[w, a - 1] = Z[w, p] = 1 }
  function side(w, S, n,   i, j, a, b, e, L) { for (i = nb; i; i--) for (j = n; j; j--) { e = same(B[i], S[j]) + L[i + 1, j + 1]; if (L[i + 1, j] > e) e = L[i + 1, j]; if (L[i, j + 1] > e) e = L[i, j + 1]; L[i, j] = e }
    i = j = a = b = 1; while (i <= nb && j <= n) { e = same(B[i], S[j]); if (e && L[i, j] == e + L[i + 1, j + 1]) { gap(w, a, i - 1, S, b, j - 1); if (B[i] "" != S[j] "") { U[w, i] = 1; V[w, i] = S[j] "\n" } a = ++i; b = ++j } else if (L[i + 1, j] >= L[i, j + 1]) i++; else j++ }
    gap(w, a, nb, S, b, n) }
  function join(   i, x) { if (nb * (no + nt) > 1000000) return 0; split("", U); split("", V); split("", A); split("", Z); side("O", O, no); side("X", X, nt); x = ""
    for (i = 0; i <= nb; i++) { if ((U["O", i] && U["X", i]) || (A["O", i] != "" && Z["X", i]) || (A["X", i] != "" && Z["O", i])) return 0
      if (i) x = x (U["O", i] ? V["O", i] : U["X", i] ? V["X", i] : B[i] "\n"); x = x A["O", i] A["X", i] }
    printf "%s", x; return 1 }'
# mrg <name> <main's> <base's> <change's> <out>: the three-way merge, its conflicts joined where that is clear; else its places
mrg() { _m=$(awk '{ if (match($0, /^(<+|=+|>+|[|]+)/) && RLENGTH > m) m = RLENGTH } END { print m + 7 }' "$2" "$3" "$4")
  git merge-file -p -q --diff3 --marker-size="$_m" -L O -L B -L T "$2" "$3" "$4" > "$T/mo" 2> "$T/me"; _mr=$?; [ "$_mr" -lt 128 ] || ref "git could not merge $1: $(tail -n 1 "$T/me")"
  : > "$T/cf"; [ "$_mr" != 0 ] || { cat "$T/mo" > "$5"; return 0; }
  awk -v m="$_m" -v C="$T/cf" "$JNF"' function mk(c,   s, i) { s = ""; for (i = 0; i < m; i++) s = s c; return s } BEGIN { o = mk("<") " O"; b = mk("|") " B"; e = mk("="); t = mk(">") " T" }
    { l = $0; sub(/\r$/, "", l) } !st && l == o { st = 1; no = nb = nt = 0; next } st == 1 && l == b { st = 2; next } st == 2 && l == e { st = 3; next }
    st == 3 && l == t { st = 0; if (!join()) { print "hunk" > C; for (i = 1; i <= no; i++) print "O" O[i] > C; for (i = 1; i <= nb; i++) print "B" B[i] > C } next }
    !st { print; next } st == 1 { O[++no] = $0; next } st == 2 { B[++nb] = $0; next } { X[++nt] = $0 }' "$T/mo" > "$5"
  [ -s "$T/cf" ] || return 0
  # each place: main's line where its text stands now, or, when main removed it, no line
  awk 'FILENAME == ARGV[1] { L[++n] = $0; next } function say(   i, j, at) { if (!h) return; at = ""; if (no) for (i = 1; i + no - 1 <= n; i++) { for (j = 1; j <= no; j++) if (L[i + j - 1] != O[j]) break; if (j > no) { at = i; for (j = 1; j < no && O[j] == Q[j]; j++) at++; break } } print at "-" ; no = 0; split("", Q); nq = 0 }
    /^hunk$/ { say(); h = 1; next } /^O/ { O[++no] = substr($0, 2); next } /^B/ { Q[++nq] = substr($0, 2) } END { say() }' "$2" "$T/cf" > "$T/ln"
  while IFS= read -r _l; do place "$1" "${_l%-}" 'main changed these words since the change was made, and the change touches them too'; done < "$T/ln"; }
# kept <main's> <base's> <change's> <result>: no line of main's lost, none come from nowhere: each line's count goes up or down as the change
# itself has it, or less far where main had made the same change
kept() { awk 'function b(a) { return a } FNR == 1 { f++ } { C[f, $0]++; K[$0] = 1 } END { for (l in K) { d = C[3, l] - C[2, l]; m = C[1, l] - C[2, l]; r = C[4, l] - C[1, l]; if (r != d && !(d * m > 0 && r * d >= 0 && r * r <= d * d)) { print l; exit 1 } } }' "$1" "$2" "$3" "$4"; }
cmd_forward() { [ $# -eq 2 ] || usage; X=${1%/}; [ -f "$X/base" ] || die "no change in $1 (its base is missing)"; OB=$(git rev-parse -q --verify "$(cat "$X/base")^{commit}") || ref "the change's base $(head -c 12 "$X/base") is no commit here"
  NB=$(git rev-parse -q --verify "$2^{commit}") || ref "$2 is no commit here"; mkdir "$T/ob" "$T/nb" "$T/ch" "$T/r" "$T/o"; : > "$T/places"; : > "$T/map"
  for f in $CSPEC; do git show "$OB:$f" > "$T/ob/$f" 2>/dev/null || rm -f "$T/ob/$f"; git show "$NB:$f" > "$T/nb/$f" 2>/dev/null || rm -f "$T/nb/$f"
    if [ -f "$X/files/$f" ]; then cp "$X/files/$f" "$T/ch/$f"; elif [ -f "$T/ob/$f" ] && ! grep -qxF "$f" "$X/deleted" 2>/dev/null; then cp "$T/ob/$f" "$T/ch/$f"; fi; done
  for s in ob nb ch; do for f in $CSPEC; do [ ! -f "$T/$s/$f" ] || defs "$T/$s/$f" "$f"; done > "$T/$s.defs"; done
  # 1. the numbers: the change's new ids, and which of them main, or a reservation, has too
  : > "$T/res"; [ ! -f .vid/decision-ids ] || cut -f1 .vid/decision-ids | grep -E '^D-[0-9]+$' > "$T/res" || :
  cat "$T"/nb/* "$T"/ch/* 2>/dev/null | grep -aoE '[A-Z]+-[0-9]+' | sort -u > "$T/said"
  awk -v D="$T" 'function n(x) { return ser(x) "-" (num(x) + 0) } function ser(x) { sub(/-[0-9]+$/, "", x); return x } function num(x) { sub(/^.*-/, "", x); return x }
    BEGIN { while ((getline l < (D "/ob.defs")) > 0) O[n(l)] = 1; while ((getline l < (D "/res")) > 0) { R[n(l)] = 1; up(l) } while ((getline l < (D "/nb.defs")) > 0) { N[n(l)] = 1; up(l) } while ((getline l < (D "/said")) > 0) S[n(l)] = 1
      while ((getline l < (D "/ch.defs")) > 0) { up(l); if (l !~ /:/ && !(n(l) in O) && !(l in G)) { G[l] = 1; W[++k] = l } }
      for (i = 1; i <= k; i++) { x = W[i]; if (!(n(x) in N) && !(n(x) in R)) continue; s = ser(x); do H[s]++; while ((s "-" H[s]) in S); print x " -> " s "-" sprintf("%0" length(num(x)) "d", H[s]) } }
    function up(x) { if (num(x) + 0 > H[ser(x)] + 0) H[ser(x)] = num(x) + 0 }' > "$T/map"
  # 2. the change with those numbers, then each of its files merged onto main's
  { ls "$X/files" 2>/dev/null; [ ! -d "$X/design" ] || ( cd "$X" && find design -type f ) | sort; } > "$T/paths"
  while IFS= read -r p; do case $p in design/*) c=$X/$p ;; *) c=$X/files/$p ;; esac; mkdir -p "$T/r/$(dirname "$p")" "$T/o/$(dirname "$p")"
    b=$T/b1; m=$T/m1; git show "$OB:$p" > "$b" 2>/dev/null || b=''; git show "$NB:$p" > "$m" 2>/dev/null || m=''
    if isbin "$c"; then cp "$c" "$T/r/$p"; else rnfile "$b" "$c" "$T/r/$p" "$p"; fi; q=$T/r/$p
    if [ -z "$b" ]; then if [ -z "$m" ] || cmp -s "$m" "$q"; then cp "$q" "$T/o/$p"; else place "$p" '' 'main and the change both made this file'; fi
    elif [ -z "$m" ]; then place "$p" '' 'main removed this file since, and the change changes it'
    elif cmp -s "$b" "$m"; then cp "$q" "$T/o/$p"; elif cmp -s "$m" "$q"; then cp "$m" "$T/o/$p"
    elif isbin "$c" || isbin "$m"; then place "$p" '' 'main changed this file since, and the change changes it too'
    else # an item both amended: the later text would stand over the other
      if [ "$p" = PRD.md ]; then diff -a "$b" "$q" | sed -n 's/^> [[:space:]]*\([A-Z][A-Z]*-[0-9][0-9]*\)[[:space:]][[:space:]]*AMENDED[[:space:]]*|.*/\1/p' | sort -u > "$T/am"
        while IFS= read -r i; do for s in b m; do eval "s=\$$s"; grep -anE "^[[:space:]]*$i([[:space:]]+AMENDED)?[[:space:]]*\\|" "$s" > "$T/am.$(basename "$s")" || :; done; cut -d: -f2- "$T/am.b1" > "$T/am.b"; cut -d: -f2- "$T/am.m1" | cmp -s - "$T/am.b" ||
          place "$p" "$(awk '{ n = $0; sub(/:.*/, "", n); t = substr($0, length(n) + 2) } FILENAME == ARGV[1] { B[t] = 1; next } { l = n } !(t in B) { x = n } END { print (x == "" ? l : x) }' "$T/am.b1" "$T/am.m1")" "main changed $i since the change was made, and the change amends it too"; done < "$T/am"; fi
      mrg "$p" "$m" "$b" "$q" "$T/o/$p"; [ -s "$T/cf" ] || kept "$m" "$b" "$q" "$T/o/$p" > "$T/kp" || place "$p" '' "the two texts could not be joined without a word lost: $(cut -c1-120 "$T/kp")"; fi; done < "$T/paths"
  [ ! -f "$X/deleted" ] || while IFS= read -r p; do [ -n "$p" ] || continue; if git cat-file -e "$NB:$p" 2>/dev/null && [ "$(git rev-parse "$NB:$p")" != "$(git rev-parse -q --verify "$OB:$p")" ]; then place "$p" '' 'main changed this file since, and the change removes it'; fi; done < "$X/deleted"
  # no two things with one id that neither side had alone
  if [ ! -s "$T/places" ]; then for f in $CSPEC; do s=$T/nb/$f; [ ! -f "$T/o/$f" ] || s=$T/o/$f; { [ -f "$T/o/$f" ] || ! grep -qxF "$f" "$X/deleted" 2>/dev/null; } && [ -f "$s" ] && defs "$s" "$f"; done | sort | uniq -d > "$T/dd"
    for s in nb ch; do sort "$T/$s.defs" | uniq -d; done | sort -u > "$T/d0"; grep -vxFf "$T/d0" "$T/dd" | while IFS= read -r i; do f=$(for g in $CSPEC; do [ -f "$T/o/$g" ] && defs "$T/o/$g" "$g" | grep -qxF "$i" && echo "$g" && break; done); place "${f:-the spec}" '' "main and the change both gave the number ${i#brief:}"; done; fi
  [ ! -s "$T/places" ] || { sort -u "$T/places"; exit 3; }
  # 3. the result, over the folder, in one step
  N=$(dirname "$X")/.forward.$$.$(basename "$X"); rm -rf "$N"; mkdir "$N" && for f in "$X"/* ; do case ${f##*/} in files|design|renumbered) ;; *) cp -R "$f" "$N/" || ref 'the change could not be written' ;; esac; done
  echo "$NB" > "$N/base"; mkdir "$N/files"; while IFS= read -r p; do case $p in design/*) o=$N/$p ;; *) o=$N/files/$p ;; esac; mkdir -p "$(dirname "$o")" && cp "$T/o/$p" "$o" || ref 'the change could not be written'; done < "$T/paths"
  for f in review map why; do [ ! -f "$X/$f" ] || rnfile '' "$X/$f" "$N/$f" "$f"; done; cp "$T/map" "$N/renumbered"
  [ ! -s "$T/places" ] || { rm -rf "$N"; cat "$T/places"; exit 3; }
  mv "$X" "$N.old" && mv "$N" "$X" && rm -rf "$N.old" || ref 'the change could not be put in place'
  echo "forward to $(printf %.12s "$NB")"; sed 's/^/renumbered: /' "$T/map"; }

# --- what both sides use ----------------------------------------------------------------------------------------------------------------
CD=.vid/tw/changes; CL=$CD/log
GH() { sh "$HERE/github.sh" "$@"; }
one() { tr '\r\n\t"' "   '" | sed 's/  */ /g; s/^ //; s/ $//'; }
# why <file>: the reason a script refused, from its last line. cnt <draft dir>: `<changed> <added> <reached>`, as land.sh counts the question's rows
why() { { grep . "$1" || echo 'no reason was given'; } | tail -n 1 | sed 's/^ViD [a-z]*: refused — //; s/^ViD [a-z]*: //' | one; }
cnt() { awk -F'\t' '$3 != "transition" && $1 == "reset" { r++ } $3 != "transition" && $1 == "added" { a++ } $1 == "reached" { m++ } END { print r + 0, a + 0, m + 0 }' "$1/sets"; }
cntsay() { echo "${1%% *} changed, $(echo "$1" | cut -d' ' -f2) added, ${1##* } reached"; }
num() { case ${1:-} in ''|*[!0-9]*) usage ;; esac; }

# --- the spec folder: hand-in and yes ---------------------------------------------------------------------------------------------------
specf() { ! grep -q '^asked: ' .vid/spec-folder 2>/dev/null || ref 'this folder was made by the delivery for one request: nothing is handed in from it, and its answer goes in .vid/asked/answer'; [ -f .vid/spec-folder ] || ref 'this is no spec folder: a change is handed in from one (the delivery'"'"'s own folder lands its drafts itself)'; }
nothand() { echo "ViD change: not handed in, nothing is lost: run it again — $1" >&2; exit 1; }
# who: change-who's answer: HI who is in charge, HN the number both sides know
who() { GH change-who > "$T/who" 2> "$T/we" || return 1; HI=$(sed -n 's/^in-charge //p' "$T/who"); HN=$(sed -n 's/^spec-contract //p' "$T/who"); [ "$HN" -lt "$SPECCONTRACT" ] || HN=$SPECCONTRACT; }
hx() { sed -n "s/^$2 //p" "$1/handed" 2>/dev/null | head -n 1; }
cmd_handin() { [ $# -ge 1 ] || usage; d=$1; num "$d"; AG=''; RN=''; RB=0; case $#:${2:-} in 1:) ;; 3:--again) AG=$3; num "$AG" ;; 3:--answers) RN=$3; num "$RN" ;; *) usage ;; esac; specf
  X=.vid/decide/drafts/$d; [ -f "$X/base" ] && [ -s "$X/review" ] && [ -f "$X/sets" ] || die "no whole draft $d here (sh checks/land.sh draft)"; [ ! -f "$X/replaced" ] || ref "draft $d was replaced by draft $(cat "$X/replaced"): hand that one in"
  [ ! -f "$X/files/PLAN.md" ] && ! grep -qxF PLAN.md "$X/deleted" 2>/dev/null || ref 'the draft changes PLAN.md, which is the planner'"'"'s own: put it back and draft again'
  [ -n "$AG" ] || [ -z "$(hx "$X" change)" ] || ref "draft $d is handed in already, as change #$(hx "$X" change)"
  who || nothand "$(why "$T/we")"; B=$(cat "$X/base"); git merge-base --is-ancestor "$B" refs/spec-home/main 2>/dev/null || ref "draft $d stands on $(printf %.12s "$B"), which is no commit of the spec in its home: draft it again on main"
  : > "$T/del"; [ ! -s "$X/deleted" ] || cp "$X/deleted" "$T/del"
  # the one commit: the draft's files and its papers, on its base, made without the folder's tree or index
  GIT_INDEX_FILE=$T/ix; export GIT_INDEX_FILE; git read-tree "$B" || die 'the change could not be made (git read-tree)'
  { ls "$X/files" 2>/dev/null | sed 's|.*|files/&	&|'; [ ! -d "$X/design" ] || ( cd "$X" && find design -type f ) | sort | sed 's|.*|&	&|'; echo 'review	vid-change/review'; [ ! -f "$X/map" ] || echo 'map	vid-change/map'; } > "$T/hf"
  while IFS='	' read -r f p; do git hash-object -w --no-filters -- "$X/$f" > "$T/ho" && git update-index --add --cacheinfo "100644,$(cat "$T/ho"),$p" || die "the change could not be made ($p)"; done < "$T/hf"
  while IFS= read -r p; do [ -z "$p" ] || git update-index --force-remove -- "$p" || die "the change could not be made ($p)"; done < "$T/del"; TR=$(git write-tree) || die 'the change could not be made (git write-tree)'; unset GIT_INDEX_FILE
  W1=$(one < "$X/why"); LN=$(printf '%s\n' "$W1" | awk 'length($0) > 180 { $0 = substr($0, 1, 180); sub(/ [^ ]*$/, " …") } { print }'); C=$(hx "$X" commit); BR=$(hx "$X" branch)
  { [ -n "$C" ] && [ "$(git rev-parse -q --verify "$C^{tree}")" = "$TR" ] && [ "$(git rev-parse "$C^")" = "$B" ]; } || C=$(printf 'vid: change — %s\n' "$LN" | git commit-tree "$TR" -p "$B") || die 'the change could not be made (git commit-tree)'
  if [ -n "$AG" ]; then GH change-list "$AG" > "$T/l" 2> "$T/le" || nothand "$(why "$T/le")"; BR=$(awk -F'\t' -v n="$AG" '$1 == "change" && $2 == n { print $6 }' "$T/l"); [ -n "$BR" ] || ref "#$AG is no change"
    RN=$(awk -F'\t' -v n="$AG" '$1 != "body" || $2 != n { next } $3 ~ /^[ \t]*$/ { exit } $3 ~ /^answers: #[0-9]+ [0-9]+$/ { sub(/^answers: #/, "", $3); print $3; exit }' "$T/l"); RB=${RN#* }; RN=${RN%% *}
  else [ -n "$BR" ] || BR=vid-change/$(date -u '+%Y%m%dT%H%M%SZ')-$(sed -n 's/^login: //p' .vid/spec-folder | head -n 1); fi
  if [ -n "$RN" ]; then want_ "$RN" "$BR" || nothand "$(why "$T/le")"; [ "$WS" = open ] || ref "request #$RN is over: a change that answers it goes in no more. If the spec should still say this, hand it in as one of its own: hand-in <the draft>"; [ "$WC" = - ] || ref "change #$WC stands for request #$RN"
    k=$(readhere "$RN"); [ "$k" -ge "$RB" ] || k=$RB; [ "$k" -gt 0 ] || ref "request #$RN was not read here yet: sh checks/change.sh request $RN"; [ "$WK" -le "$k" ] || ref "words were added to request #$RN since it was read here: sh checks/change.sh request $RN"; fi
  printf 'branch %s\ncommit %s\n' "$BR" "$C" | put "$X/handed" || die "$X/handed could not be written"   # before the push, so the same draft again goes on with the same change
  # the tool that wrote the draft, not the one that hands it in (SPEC-ON-CODEX R1); a draft from before that has no such line
  _t=$HERE/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"   # which tool this is, and in Codex the conversation's name (SPEC-ON-CODEX R1)
  TL=$(cat "$X/tool" 2>/dev/null) && [ -n "$TL" ] || TL=${vid_wrote:-$([ -n "${CLAUDECODE:-}" ] && echo claude-code || echo other)}
  { echo "vid: change — $LN"; echo "spec-contract: $HN"; echo "commit: $C"; echo "base: $B"; echo "why: $W1"; echo "count: $(cntsay "$(cnt "$X")")"; echo "tool: $TL"; [ -z "$RN" ] || echo "answers: #$RN $WK"; echo; sed 's/ Land it?$//' "$X/words"; awk -F'\t' '$3 != "transition" && ($1 == "added" || $1 == "reset") { print "- " ($1 == "reset" ? "changed" : "added") " " $2 }' "$X/sets" | head -n 200; } > "$T/body"
  GH change-put "$BR" "$C" "$T/body" ${AG:+"$AG"} > "$T/put" 2> "$T/pe" || nothand "$(why "$T/pe")"; n=$(sed -n 's/^change #//p' "$T/put"); [ -n "$n" ] || nothand 'GitHub named no change'
  printf 'branch %s\ncommit %s\nchange %s\n' "$BR" "$C" "$n" | put "$X/handed" || die "$X/handed could not be written: the change is #$n"
  # an earlier draft of the same change is told no more: this one stands in its place
  for _f in .vid/decide/drafts/*/handed; do if [ "$(hx "${_f%/handed}" commit)" != "$C" ] && grep -qx "change $n" "$_f" && ! grep -q '^told ' "$_f"; then echo "told again" >> "$_f"; fi; done; echo "change #$n handed in: $LN"; echo "in charge: $HI"; }
# wants_ [<c>…] [i<n>…]: the home read, $T/l; and $T/w, a line for each request of the planner's, opened by a login that is or was in charge: `<n> <open|closed> <sent> <at> <1 when its newest text is answered, S-13>
# <the change that stands for it, or -> <the time it was made> <want>`. OB: a branch whose change is left out, the one being handed in. want_ <n> [<branch>]: its fields; 1 unread. A change stands for a request
# while it is open and the version it has was neither sent back nor refused; of two, the lower number
wants_() { GH change-list "$@" > "$T/l" 2> "$T/le" || return 1; git show refs/spec-home/in-charge:in-charge 2>/dev/null | sed -n 's/^in-charge \([^ ]*\) .*/\1/p' > "$T/wi"
  awk -F'\t' -v B="${OB:-}" 'FILENAME == ARGV[1] { L[tolower($1)] = 1; next } $1 == "change" { h = 1; C[$2] = ($5 == "open" && (B == "" || $6 != B)); H[$2] = $4 } $1 == "body" { if ($3 ~ /^[ \t]*$/) h = 0; else if (h && $3 ~ /^answers: #[0-9]+ [0-9]+$/) { split($3, a, /[ #]+/); F[$2] = a[2] } }
    $1 == "say" && (tolower($3) in L) { if (index($6, "vid: back " H[$2] " — ") == 1 || index($6, "vid: no " H[$2] " — ") == 1) C[$2] = 0 }
    $1 == "wanted" { h = 1; if (tolower($3) in L) O[++n] = $2; S[$2] = $4 } $1 == "wbody" { if (h == 1) { W[$2] = $3; sub(/^vid: wanted — /, "", W[$2]); h = 2 } else if ($3 ~ /^[ \t]*$/) h = 0; else if (h) { split($3, a, " "); if (a[1] == "sent:") K[$2] = a[2]; if (a[1] == "at:") A[$2] = a[2]; if (a[1] == "request:") T[$2] = a[3] } }
    $1 == "wsay" { m = split($6, l, "\001"); if (l[1] ~ /^vid: answer (question|nothing) — ./) for (i = 2; i <= m; i++) if (l[i] == "to: " K[$2]) D[$2] = 1 }
    END { for (c in C) if (C[c] && (c in F)) { i = F[c]; if (!(i in X) || c + 0 < X[i]) X[i] = c + 0 } for (i = 1; i <= n; i++) { q = O[i]; if (K[q] ~ /^[0-9]+$/ && A[q] != "" && T[q] != "") print q, S[q], K[q], A[q], D[q] + 0, (q in X ? X[q] : "-"), T[q], W[q] } }' "$T/wi" "$T/l" | sort -n > "$T/w"; }
want_() { OB=${2:-}; wants_ "i$1" || return 1; WS=''; WK=0; read -r _ WS WK WA WD WC WT WW << EOF
$(grep "^$1 " "$T/w")
EOF
  [ -n "$WS" ] || ref "#$1 is no request of the delivery's"; }
# readhere <n>: which text of a request was read in this folder last, 0 for none: .vid/asks-read, `<n> <count>` a line
readhere() { awk -v n="$1" '$1 == n { k = $2 } END { print k + 0 }' .vid/asks-read 2>/dev/null || echo 0; }
free_() { [ "$WS" = open ] || ref "request #$1 is over"; [ "$WC" = - ] || ref "change #$WC stands for request #$1"; }
cmd_request() { [ $# -eq 1 ] || usage; num "$1"; specf; who || ref "$(why "$T/we")"; want_ "$1" || ref "$(why "$T/le")"; free_ "$1"; [ "$WD" = 0 ] || ref "request #$1 is answered, and the delivery goes on from there"
  git merge-base --is-ancestor "$WA" HEAD 2>/dev/null || ref "the spec here is older than request #$1: sh checks/connect.sh start, then this again"
  awk -F'\t' -v n="$1" '$1 == "wbody" && $2 == n { sub(/^wbody\t[0-9]+\t/, ""); if (b) { L[++m] = $0; if (NF && $0 != "") e = m } else if ($0 == "") b = 1 } END { if (L[e] ~ /^In a folder of the spec, /) e--; while (e > 0 && L[e] == "") e--; for (i = 1; i <= e; i++) print L[i] }' "$T/l"
  { grep -v "^$1 " .vid/asks-read 2>/dev/null; echo "$1 $WK"; } > "$T/rq"; put .vid/asks-read < "$T/rq" || die '.vid/asks-read could not be written'; }
cmd_answer() { [ $# -eq 3 ] || usage; num "$1"; x=$(printf %s "$3" | one); [ -n "$x" ] || usage; case $2 in question) ;; nothing) printf '%s\n' "$x" | grep -qE '^[A-Za-z]+-[0-9]+: .' || ref 'that the spec says it already is given as <id>: <its words>' ;; *) usage ;; esac
  specf; who || ref "nothing was said: $(why "$T/we")"; want_ "$1" || ref "nothing was said: $(why "$T/le")"; free_ "$1"; k=$(readhere "$1"); [ "$k" -gt 0 ] || ref "request #$1 was not read here yet: sh checks/change.sh request $1"; [ "$k" = "$WK" ] || ref "words were added to request #$1 since it was read here: sh checks/change.sh request $1"
  if [ "$2" = question ]; then echo "vid: answer question — $x"; else echo "vid: answer nothing — $x"; fi > "$T/say"; echo "to: $WK" >> "$T/say"; GH ask-say "$1" "$T/say" 2> "$T/we" || ref "nothing was said: $(why "$T/we")"; echo "said on request #$1"; }
cmd_requests() { WT=''; case $#:${1:-} in 0:) ;; 1:--wait) WT=1 ;; *) usage ;; esac; specf; who || ref "$(why "$T/we")"; t0=$(date +%s); OB=''
  while :; do N=''; for f in .vid/decide/drafts/*/handed; do f=${f%/handed}; [ -z "$(hx "$f" change)" ] || [ -n "$(hx "$f" told)" ] || N="$N $(hx "$f" change)"; done; ok=1; : > "$T/rl"
    if wants_ $(printf '%s\n' $N | sort -nu | tail -n 20); then awk '$2 == "open" && $5 == 0 && $6 == "-" { h = "request #" $1 " " $7 " — "; for (i = 1; i <= 7; i++) sub(/^[^ ]+ /, ""); print h $0 }' "$T/w" > "$T/rl"
      for f in .vid/decide/drafts/*/handed; do f=${f%/handed}; c=$(hx "$f" change); [ -n "$c" ] && [ -z "$(hx "$f" told)" ] || continue
        x=$(awk -F'\t' -v n="$c" -v h="$(hx "$f" commit)" 'FILENAME == ARGV[1] { L[tolower($1)] = 1; next } $1 == "say" && $2 == n && (tolower($3) in L) && (index($6, "vid: back " h " — ") == 1 || index($6, "vid: no " h " — ") == 1 || index($6, "vid: in at ") == 1) { split($6, l, "\001"); x = l[1] } END { print x }' "$T/wi" "$T/l")
        [ -z "$x" ] || { echo "answered #$c $x" >> "$T/rl"; echo "told $(printf '%s' "$x" | cut -d' ' -f2)" >> "$f/handed"; }; done; else ok=''; fi
    [ ! -s "$T/rl" ] || { cat "$T/rl"; exit 0; }; [ -n "$WT" ] && [ $(($(date +%s) - t0 + ${VID_WAIT_TICK:-60})) -le "${VID_WAIT_MAX:-540}" ] || break; sleep "${VID_WAIT_TICK:-60}"; done; [ -n "$ok" ] || ref "$(why "$T/le")"; }
cmd_yes() { [ $# -eq 2 ] && [ -n "$2" ] || usage; n=$1; num "$n"; specf; who || ref "nothing was said: $(why "$T/we")"; [ "$(sed -n 's/^login: //p' .vid/spec-folder | head -n 1 | tr A-Z a-z)" = "$(echo "$HI" | tr A-Z a-z)" ] || ref "$HI is in charge of the spec, and the yes is theirs"
  GH change-list "$n" > "$T/l" 2> "$T/le" || ref "nothing was said: $(why "$T/le")"; C=$(awk -F'\t' -v n="$n" '$1 == "change" && $2 == n && $5 == "open" { print $4 }' "$T/l"); [ -n "$C" ] || ref "#$n is no open change"
  X=''; for f in .vid/decide/drafts/*/handed; do f=${f%/handed}; [ "$(hx "$f" change) $(hx "$f" commit)" != "$n $C" ] || X=$f; done; [ -n "$X" ] || ref "change #$n as it is now was not handed in from this folder: the yes is given where the change was shown"
  printf 'vid: yes %s — %s\n' "$C" "$(printf %s "$2" | one)" > "$T/say"; GH change-say "$n" "$T/say" 2> "$T/we" || ref "nothing was said: $(why "$T/we")"; echo "yes said on change #$n"; }

# --- the planner: the records -----------------------------------------------------------------------------------------------------------
# inuse: a home of the spec in use here, the planner's folder (the test of github.sh homeof). planner: else refused
inuse() { [ ! -f .vid/spec-folder ] && grep -q '^spec-home:' .vid/tw/settings 2>/dev/null && awk -v n="$(skey spec-home | tr A-Z a-z)" 'n != "" && $1 == "spec-home" && tolower($2) == n && ($3 == "made" || $3 == "exists") { f = 1 } END { exit !f }' .vid/tw/log 2>/dev/null; }
planner() { inuse || ref 'this is the planner'"'"'s, in the delivery'"'"'s folder, with a home of the spec in use'; }
# newest <n>: NL the change's newest line of the log, NS its state, NH its head. fv <key>: that line's field; its words come last
newest() { NL=$(awk -v n="#$1" '$2 == n { l = $0 } END { print l }' "$CL" 2>/dev/null) || :; NS=${NL%% *}; NH=${NL#* }; NH=${NH#* }; NH=${NH%% *}; }
fv() { printf '%s\n' "${NL%% words=\"*}" | tr ' ' '\n' | sed -n "s/^$1=//p" | head -n 1; }
words() { case $NL in *' words="'*) _w=${NL#* words=\"}; printf '%s\n' "${_w%\"}" ;; esac; }
saidyes() { case $NL in *' said=yes '*) return 0 ;; esac; return 1; }
lg() { mkdir -p "$CD" && printf '%s #%s %s at=%s%s\n' "$1" "$2" "$3" "$(now)" "${4:+ $4}" >> "$CL" || die "$CL could not be written"; }
drop() { rm -rf "${CD:?}/${1:?}/${2:?}"; rm -f "$CD/$1/place"; }
# landedat <n> <head>: the newest commit of HEAD's history that took it, or nothing
landedat() { git log -1 -F --grep="Change: #$1 $2" --format=%H 2>/dev/null; }
running() { lheld ".vid/change-$1.lock"; }
# said <n> <text> [<more>]: a comment of the last read begins with the text and holds the more, by a login that is or was in charge: anybody else's words are no
# answer of the planner's. says: `<login> <edited|as-written> <time> <text>`, tabs between
said() { sed -n 's/^in-charge \([^ ]*\) .*/\1/p' .vid/tw/in-charge > "$T/ic" 2>/dev/null || :; awk -F'\t' -v t="$2" -v h="${3:-}" 'FILENAME == ARGV[1] { L[tolower($1)] = 1; next } (tolower($1) in L) && index($4, t) == 1 && index($4, h) { f = 1 } END { exit !f }' "$T/ic" "$CD/$1/says" 2>/dev/null; }
isopen() { [ "$(cut -f4 "$CD/$1/change" 2>/dev/null)" = open ]; }
# ansck <n>: the request its text says it answers may be answered by it: RK the planner's number of it, empty when it names none; else 1 with WHY, and it is sent back. letgo <n>: a change
# refused lets go what stands behind its request, as a refused draft does: a declined draft with the request's keys, a disputed criterion's ticket decided again. Not where it could not have answered it
ansck() { RK=''; AN=$(awk '/^[ \t]*$/ { exit } sub(/^answers: /, "") { print; exit }' "$CD/$1/body" 2>/dev/null); [ -n "$AN" ] || return 0; AK=${AN#* }; AN=${AN%% *}; AN=${AN#\#}
  case $AN:$AK in *[!0-9:]*|:*|*:) WHY='its line answers: is out of form: hand it in again'; return 1 ;; esac; _rk=$(askof "$AN") || { WHY="request #$AN, which it answers, is not one the delivery sent"; return 1; }
  WHY=$(awk -v k="$_rk" -v n="$AN" -v s="$AK" -v t="$(standsfor "$AN")" -v c="$1" '$2 == k { l = $0; if ($1 == "out") o = $0 " " } END { w = l; sub(/^.* why="/, "", w); sub(/".*$/, "", w)
    if (l ~ /^done /) print "request #" n " is over: " w; else if (o !~ / writer=home / || index(o, " issue=" n " ") == 0) print "request #" n " is worked on elsewhere now"
    else if (l ~ /^open / || index(o, " sent=" s " ") == 0) print "words were added to request #" n " since: read it again, and hand in again"; else if (t != "" && t != c) print "change #" t " stands for request #" n " already" }' .vid/tw/asks/log); [ -z "$WHY" ] || return 1; RK=$_rk; }
keys_() { askf "$1" for | tr -d ' \t' | tr ',' '\n' | grep . || :; }
letgo() { ansck "$1" && [ -n "$RK" ] || return 0; D=.vid/decide/drafts; for _f in $(grep -lx "$RK" "$D"/*/request 2>/dev/null); do [ ! -f "${_f%/request}/declined" ] || return 0; done
  mkdir -p "$D"; x=$(nextdraft); X=$D/.making-$x; rm -rf "${X:?}"; mkdir "$X" && keys_ "$RK" > "$X/for" && echo "$RK" > "$X/request" && askf "$RK" want | one > "$X/why" && : > "$X/declined" && mv "$X" "$D/$x" || { rm -rf "${X:?}"; ref "what request #$AN stands for could not be let go: say no again"; }
  for _c in $(sed -n 's/^question://p' "$D/$x/for"); do ! awk -F'\t' -v i="$_c" "$CRITF"'$1 == i && crit($3) { f = 1; exit } END { exit !f }' .vid/decide/queue/questions 2>/dev/null || echo "$_c" >> .vid/decide/queue/arch; done; }
nextdraft() { echo $(($(ls .vid/decide/drafts 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -n 1 | grep . || echo 0) + 1)); }
# tell <n> <head> <back|no>: S-6 or S-7, the text kept in $CD/<n>/say, unless it is there already; then the line that says it was said; 1 not said
tell() { _t=$(head -n 1 "$CD/$1/say" 2>/dev/null); [ -n "$_t" ] || _t="vid: $3 $2 — "; [ "$3" != no ] || ( letgo "$1" ) || return 1; _k=''; [ "$3" != no ] || _k=--close
  if ! said "$1" "$_t"; then GH change-say "$1" "$CD/$1/say" $_k 2> "$T/te" || { echo "ViD change: #$1 is not answered yet: $(why "$T/te")" >&2; return 1; }
  elif [ -n "$_k" ] && isopen "$1"; then GH change-say "$1" - --close 2> "$T/te" || { echo "ViD change: #$1 is not closed yet: $(why "$T/te")" >&2; return 1; }; fi; lg "$3" "$1" "$2" "said=yes words=\"$(words)\""; }
# sayin <n> <head> <commit>: S-8, once the spec that holds the landing is saved in its home; not said, it stays owed
sayin() { if said "$1" 'vid: in at ' "change: $2"; then ! isopen "$1" || GH change-say "$1" - --close 2> "$T/te" || return 1
  else homesave > "$T/hs" 2>&1 || { echo "ViD change: #$1 is in, and its writer is told once the spec is saved in its home: $(why "$T/hs")" >&2; return 1; }
    { echo "vid: in at $3"; echo "change: $2"; git log -1 --format=%B "$3" | sed -n 's/^Renumbered: //p' | tr ',' '\n' | sed 's/^ *//; s/^/renumbered: /'; } > "$T/say"; GH change-say "$1" "$T/say" --close 2> "$T/te" || { echo "ViD change: #$1 is in, and its writer is not told yet: $(why "$T/te")" >&2; return 1; }; fi
  lg in "$1" "$2" "commit=$3"; drop "$1" "$2"; echo "change-in $1 $(printf %.12s "$3")"; }
# back <n> <head> <why> [<file of places>]: sent back: recorded, then said
back() { mkdir -p "$CD/$1"; { echo "vid: back $2 — $3"; [ -z "${4:-}" ] || head -n 60 "$4"; } | put "$CD/$1/say" || die 'the answer could not be written'; lg back "$1" "$2" "words=\"$3\""; drop "$1" "$2"; echo "change-back $1 — $3"; newest "$1"; tell "$1" "$2" back || :; }
# yesin <n> <head>: S-5, the newest: said by whoever is in charge now, never edited, for this head, and not before the change's text, whose count it is for,
# was last edited: YL who, YW their words
yesin() { YL=$(sed -n 's/^in-charge \([^ ]*\) .*/\1/p' .vid/tw/in-charge 2>/dev/null | tail -n 1); YW=$(awk -F'\t' -v l="$(echo "$YL" | tr A-Z a-z)" -v t="vid: yes $2 — " -v e="$(cat "$CD/$1/edited" 2>/dev/null)" 'tolower($1) == l && $2 == "as-written" && (e == "" || $3 > e) && index($4, t) == 1 { w = substr($4, length(t) + 1) } END { print w }' "$CD/$1/says" 2>/dev/null | tr '\001' ' ' | one); [ -n "$YL" ] && [ -n "$YW" ]; }
# sweep: a draft of a change placed for its landing and not landed, its process gone, removed
sweep() { for f in .vid/decide/drafts/*/change .vid/decide/drafts/.making-*/change; do [ -f "$f" ] || continue; X=${f%/change}; [ ! -f "$X/landed" ] || continue; h=$(cat "$X/holder" 2>/dev/null); ! palive "${h%% *}" "${h#* }" || continue; rm -rf "${X:?}"; done; }

# --- read -------------------------------------------------------------------------------------------------------------------------------
unread() { echo "changes unread — $1"; exit 0; }
# asks_ (THREE-LAYERS-3): the requests in the home, S-12, as this read has them, kept for ask.sh, which goes on from there; then each open one a login that is or was in charge opened, whose
# request is over, in no record here, or out by another way since, is closed, S-14: here alone, so one that could not be is closed at the next read
asks_() { [ -s .vid/tw/asks/log ] || grep -q '^wanted	' "$T/l" || return 0; mkdir -p .vid/tw/asks; grep -E '^(wanted|wbody|wsay)	' "$T/l" > "$T/aq" || :; cmp -s "$T/aq" .vid/tw/asks/issues || put .vid/tw/asks/issues < "$T/aq" || unread '.vid/tw/asks/issues could not be written'
  al=.vid/tw/asks/log; [ -s "$al" ] || al=/dev/null; ! grep -qE '^open | writer=home ' "$al" || sh "$HERE/ask.sh" list --left > /dev/null 2>&1 || :; sed -n 's/^in-charge \([^ ]*\) .*/\1/p' .vid/tw/in-charge > "$T/ic" 2>/dev/null || :
  awk -F'\t' 'FILENAME == ARGV[1] { L[tolower($1)] = 1; next } FILENAME == ARGV[2] { split($0, a, " "); k = a[2]; S[k] = a[1]; if (a[1] == "open" && !(k in B)) { B[k] = a[3]; sub(/^at=/, "", B[k]) } if (a[1] == "out") { H[k] = -1; if ($0 ~ / writer=home / && match($0, / issue=[0-9]+/)) H[k] = substr($0, RSTART + 7, RLENGTH - 7) } next }
    $1 == "wanted" { h = ($4 == "open" && (tolower($3) in L)) } $1 == "wbody" && h { if ($3 ~ /^[ \t]*$/) h = 0; else if ($3 ~ /^request: /) { split($3, a, " "); k = a[2]; if (!(k in S) || B[k] != a[3] || S[k] == "done" || ((k in H) && H[k] != $2)) print $2; h = 0 } }' "$T/ic" "$al" "$T/aq" > "$T/ax"
  while read -r n; do GH ask-say "$n" --close 2> "$T/te" || echo "ViD change: request #$n is over, and not closed yet: $(why "$T/te")" >&2; done < "$T/ax"; }
cmd_read() { [ $# -eq 0 ] || usage; inuse || exit 0; ( landing_recover ) > "$T/lr" 2>&1 || unread "$(why "$T/lr")"; [ ! -s "$T/lr" ] || cat "$T/lr" >&2; [ ! -d .vid/landing ] || unread 'a landing runs'
  sweep; mkdir -p "$CD" && true >> "$CL" || unread "$CL could not be written"
  # the landings of the history not yet told, `<n> <head> <commit>`; and each change not at its end, asked for by its number, past the lists' ends too
  git log -E --grep='^Change: #[0-9]+ [0-9a-f]{40}$' --format='commit %H%n%B' 2>/dev/null | awk '$1 == "commit" && NF == 2 { c = $2; next } /^Change: #[0-9]+ [0-9a-f]+$/ && !s[$2 $3]++ { print substr($2, 2), $3, c }' > "$T/hist"
  awk 'FILENAME == ARGV[1] { if ($1 == "in") I[$2 " " $3] = 1; next } !(("#" $1 " " $2) in I)' "$CL" "$T/hist" > "$T/owed"
  A=$({ cut -d' ' -f1 "$T/owed"; awk '{ L[$2] = $1 (/ said=yes/ ? "+" : "") } END { for (n in L) if (L[n] !~ /^(in|gone|no\+)/) print substr(n, 2) }' "$CL"; } | sort -nu | tail -n 40)
  A="$A $(awk '$1 == "out" { i = ""; if ($0 ~ / writer=home /) for (n = 4; n <= NF; n++) if ($n ~ /^issue=[0-9]+$/) i = substr($n, 7); H[$2] = i } { S[$2] = $1 } END { for (k in H) if (H[k] != "" && S[k] != "done") print "i" H[k] }' .vid/tw/asks/log 2>/dev/null | sort | tail -n 50 | paste -sd ' ' -)"; GH change-list $A > "$T/l" 2> "$T/le" || unread "$(why "$T/le")"
  mkdir "$T/c"; : > "$T/c/all"; awk -F'\t' -v D="$T/c" '$1 == "change" { if (f != "") { close(f ".body"); close(f ".says") } f = D "/" $2; print $2 >> (D "/all"); printf "%s\t%s\t%s\t%s\t%s\n", $2, $3, $4, $5, $6 > (f ".change"); close(f ".change"); printf "" > (f ".body"); printf "" > (f ".says"); printf "" > (f ".edited"); close(f ".edited"); next }
    $1 == "edited" { print $3 > (f ".edited"); close(f ".edited"); next }
    $1 == "body" { sub(/^body\t[0-9]+\t/, ""); print > (f ".body") } $1 == "say" { sub(/^say\t[0-9]+\t/, ""); print > (f ".says") }' "$T/l"
  while IFS= read -r n; do IFS='	' read -r _ LO H ST BR < "$T/c/$n.change"; newest "$n"; W=''; [ "$(awk '/^[ \t]*$/ { exit } /^commit: / { print $2; exit }' "$T/c/$n.body")" != "$H" ] || W=1
    [ -n "$NL" ] || grep -q "^$n " "$T/owed" || [ "$ST" = merged ] || { [ "$ST" = open ] && [ -n "$W" ]; } || continue   # an ended one never read, or one whose body is not written yet, is no change yet
    mkdir -p "$CD/$n"; for k in change body says edited; do cmp -s "$T/c/$n.$k" "$CD/$n/$k" || put "$CD/$n/$k" < "$T/c/$n.$k" || unread "$CD/$n/$k could not be written"; done
    # 1. in, and its writer not told
    o=$(grep "^$n " "$T/owed" | head -n 1); if [ -n "$o" ]; then o=${o#* }; sayin "$n" "${o%% *}" "${o#* }"; newest "$n"; fi; ! grep -q "^$n $H " "$T/hist" || continue
    case $NS in back|no) saidyes || { tell "$n" "$NH" "$NS" || continue; newest "$n"; } ;; esac   # an S-6 or S-7 owed, before its pull request's end or a newer head is looked at
    case $ST in
      merged) if [ "$NS" = back ] && [ "$NH" = "$H" ] && case $(words) in 'not taken: '*) true ;; *) false ;; esac; then :
        elif said "$n" "vid: back $H — not taken: "; then lg back "$n" "$H" 'said=yes words="not taken: merged by hand"'; else back "$n" "$H" 'not taken: it was merged by hand, and only the planner writes the spec: hand it in again'; fi; continue ;;
      closed) case $NS in seen|checked|review|asked|yes|back|landed) lg gone "$n" "$H"; drop "$n" "$NH"; [ "$NS" = back ] || echo "change-gone $n" ;; esac; continue ;; esac
    # 2. a head not read before
    if [ -z "$NL" ] || [ "$NH" != "$H" ] || [ "$NS" = gone ]; then [ -n "$W" ] || continue; [ -z "$NH" ] || drop "$n" "$NH"
      if said "$n" "vid: back $H — "; then lg back "$n" "$H" 'said=yes words="said before"'; elif said "$n" "vid: no $H — "; then rm -f "$CD/$n/say"; lg no "$n" "$H" 'words="said before"'; else lg seen "$n" "$H" "by=$LO"; fi; newest "$n"; fi
    case $NS in seen|checked) running "$n" || echo "change-due $n" ;;
      review) if [ -d "$CD/$n/$H/draft" ]; then echo "change-review $n $CD/$n/$H"; else running "$n" || echo "change-due $n"; fi ;;
      asked) if [ ! -d "$CD/$n/$H/draft" ]; then running "$n" || echo "change-due $n"; elif [ "$(fv s5)" = ok ] && yesin "$n" "$H"; then lg yes "$n" "$H" "count=$(fv count) by=$YL words=\"$YW\""; echo "change-yes $n"; fi ;;
      yes) if running "$n"; then :; elif [ -s "$CD/$n/place" ]; then echo "change-place $n $(cat "$CD/$n/place")"; else echo "change-yes $n"; fi ;;
      no) saidyes || tell "$n" "$H" no || : ;; esac; done < "$T/c/all"
  asks_
  # 3. main at a commit that is not the planner's: put aside by a save now, which looks at the home only without .vid/home-at
  M=$(sed -n 's/^main	//p' "$T/l"); case $M in ''|-) ;; *) git merge-base --is-ancestor "$M" HEAD 2>/dev/null || { rm -f .vid/home-at; homesave > "$T/hs" 2>&1 || echo "ViD change: the home's main is not the planner's, and could not be put right: $(why "$T/hs")" >&2; } ;; esac
  # 4. an open pull request that is no change, named once
  sed -n 's/^other	//p' "$T/l" | while IFS='	' read -r n LO TI; do ! grep -qx "$n" "$CD/others" 2>/dev/null || continue; echo "$n" >> "$CD/others"; echo "change-other $n $TI"; done
  M=$(sed -n 's/^more	//p' "$T/l"); [ -z "$M" ] || echo "changes unread — $M are open, and the oldest 30 are read"; exit 0; }

# --- check ------------------------------------------------------------------------------------------------------------------------------
# since <commit> <commit> <ids>: in $T/since what changed of the spec between them that is not the planner's own, a file a line; in $T/dec each
# decision new since whose words name one of the ids. The planner's own, by the lines: decisions of origin dev-side or vid, labels and
# replaced-by marks, rows of origin plan, PLAN.md and checks/
since() { : > "$T/since"; : > "$T/dec"; [ "$1" != "$2" ] || return 0; git diff --name-only --no-renames "$1" "$2" -- $CSPEC design > "$T/sn"; while IFS= read -r f; do git show "$1:$f" > "$T/s1" 2>/dev/null || : > "$T/s1"; git show "$2:$f" > "$T/s2" 2>/dev/null || : > "$T/s2"
    case $f in DECISIONS.md|INVENTORY.md) awk -F'|' -v F="$f" -v D="$T/dec" -v I="$3" 'function bare(   o, i, x) { o = $1; for (i = 2; i <= NF; i++) { x = $i; sub(/^[ \t]+/, "", x); if (F == "DECISIONS.md" && x ~ /^(applies-to|scope|label|replaced-by):/) continue; o = o "|" $i } gsub(/[ \t]+/, " ", o); sub(/ $/, "", o); return o }
          function own(   i, x) { if (F == "DECISIONS.md" && $0 !~ /^- \*\*D-[0-9]+\*\*/) return 0; for (i = 2; i <= NF; i++) { x = $i; gsub(/^[ \t]+|[ \t]+$/, "", x); if (F == "DECISIONS.md" ? x ~ /^origin: (dev-side|vid)$/ : x ~ /^origin: plan( |$)/) return 1 } return 0 }
          function names(   t, x) { t = $0; while (match(t, /[A-Z]+-[0-9]+/)) { x = substr(t, RSTART, RLENGTH); if (index(I, " " x " ")) return 1; t = substr(t, RSTART + RLENGTH) } return 0 }
          /^[ \t]*$/ { next } { b = bare() } FILENAME == ARGV[1] { O[b]++; next } O[b] > 0 { O[b]--; next } F == "DECISIONS.md" && /^- \*\*D-/ && names() { print >> D } !own() { bad = 1 } END { for (b in O) if (O[b] > 0) bad = 1; exit bad }' "$T/s1" "$T/s2" || echo "$f" >> "$T/since" ;;
      *) echo "$f" >> "$T/since" ;; esac; done < "$T/sn"; }
# touched <draft dir>: the ids it changes, spaces around each: its rows set again and added, each item, note, stage and decision whose line it changes
touched() { { awk -F'\t' '$1 == "reset" || $1 == "added" { print $2 }' "$1/sets"; for f in "$1"/files/*; do [ -f "$f" ] || continue; git show "$(cat "$1/base"):${f##*/}" 2>/dev/null | diff -a - "$f" | sed -n 's/^\([<>]\) [[:space:]]*[a-z][a-z]*[[:space:]]*|[[:space:]]*\([A-Z][A-Z]*-[0-9]\)/\1 \2/; s/^[<>] [[:space:]]*\([A-Z][A-Z]*-[0-9][0-9]*\)\( AMENDED\)\{0,1\}[[:space:]]*|.*/\1/p; s/^[<>] - \*\*\([A-Z]*-[0-9][0-9]*\)\*\*.*/\1/p'; done; } | sort -u | paste -sd ' ' - | sed 's/^/ /; s/$/ /'; }
cmd_moved() { [ $# -eq 2 ] || usage; X=${1%/}; [ -f "$X/base" ] && [ -f "$X/sets" ] || die "no whole draft in $1"; OB=$(git rev-parse -q --verify "$(cat "$X/base")^{commit}") || ref "the draft's base $(head -c 12 "$X/base") is no commit here"
  NB=$(git rev-parse -q --verify "$2^{commit}") || ref "$2 is no commit here"; since "$OB" "$NB" "$(touched "$X")"; cat "$T/since"; sed 's/^- /decision: /' "$T/dec"; }
# docheck <n> <head>: the change judged on HEAD as it is now, outside .vid/: OUT ask, review, back (WHY, and PL a file of places) or fail (WHY); its result, for
# ask and review, in $T/k: draft/, at, count, renumbered, decisions, question. Nothing of the change's branch is run: its files are read, and
# copied into a scratch clone of HEAD whose own checks judge them
# lacks_ <a clone with the change laid out>: GitHub auto: what planner.sh check, which the landing runs, flags there and not at HEAD, of what only the writer can put
# right: a row a pin, a provided version, a must-never-happen item or the kept data needs, or one left over or out of form. In $T/pl, 1 when the planner could not
# say. The rest it flags is the plan's own, and the planner's: `change-place`. Asked before the clone is given its own mode
lacks_() { : > "$T/pl"; ! manual || return 0; fl_ "$1" fl1 || return 1; [ -s "$T/fl1" ] || return 0; git clone -q --shared -c core.longpaths=true . "$T/s0" 2> "$T/fe" && git -C "$T/s0" checkout -q "$HD" 2>> "$T/fe" && cp -R "$1/.vid" "$T/s0/" && fl_ "$T/s0" fl0 && flagsadded "$T/fl0" "$T/fl1" > "$T/pl"; }
fl_() { _p=0; ( cd "$1" && unset VID_CALLER && sh "$HERE/planner.sh" check ) > "$T/pf" 2> "$T/fe" || _p=$?; [ "$_p" -le 1 ] || return 1; grep -E '^(pin|provides|protection|unread|mark) |^standing rehearsal — the product keeps|^form .* — origin: plan names ' "$T/pf" > "$T/$2" || :; }
bk() { OUT=back; WHY=$1; PL=${2:-}; }
docheck() { n=$1; H=$2; OUT=fail; WHY=''; PL=''; rm -rf "${T:?}/g" "${T:?}/x" "${T:?}/s" "${T:?}/s0" "${T:?}/k"; HD=$(git rev-parse HEAD) || { WHY='no commit at HEAD'; return; }; awk '/^[ \t]*$/ { exit } { print }' "$CD/$n/body" > "$T/bh"; b_() { sed -n "s/^$1: //p" "$T/bh" | head -n 1; }
  v=$(b_ spec-contract); case $v in ''|*[!0-9]*|??????*) bk 'its text has no spec-contract: number: hand it in again'; return ;; esac
  [ "$v" -le $((SPECCONTRACT + 1)) ] || { bk "it was made by a newer ViD (contract $v, the delivery's $SPECCONTRACT): the delivery's ViD is updated first"; return; }; [ "$v" -ge $((SPECCONTRACT - 1)) ] || { bk "it was made by an older ViD (contract $v, the delivery's $SPECCONTRACT): update the plugin, and hand it in again"; return; }
  B=$(b_ base); W=$(b_ why | one); printf '%s\n' "$B" | grep -qxE '[0-9a-f]{40}' && [ -n "$W" ] || { bk 'its text lacks its base or its why: hand it in again'; return; }; ansck "$n" || { bk "$WHY"; return; }
  git merge-base --is-ancestor "$B" "$HD" 2>/dev/null || { bk "its base $(printf %.12s "$B") is no commit of the spec: hand it in again from main"; return; }
  git init -q --bare "$T/g" && echo "$(cd "$(git rev-parse --git-common-dir)" && pwd)/objects" > "$T/g/objects/info/alternates" || { WHY='no scratch repository'; return; }; GH change-fetch "$n" "$H" "$T/g" > /dev/null 2> "$T/fe" || { WHY=$(why "$T/fe"); return; }
  gx() { git --git-dir="$T/g" -c core.quotePath=false "$@"; }; [ "$(gx rev-list --parents -n 1 "$H")" = "$H $B" ] || { bk 'its branch is not one commit on its base: hand it in again'; return; }
  gx diff-tree -r --no-renames --no-commit-id --raw "$B" "$H" > "$T/raw" || { WHY='the change could not be read'; return; }
  # every path: a spec file, design/, one of the two papers; a plain file; no part of a name that leaves its folder or that git itself reads
  awk -F'\t' -v S=" $CSPEC " '{ split($1, m, " "); p = $2; w = "" ; q = tolower(p) } p ~ /^"/ { w = "a name out of form" } !index(S, " " p " ") && p !~ /^design\/./ && p != "vid-change/review" && p != "vid-change/map" { w = "no file of the spec a change may hold" }
    q ~ /(^|\/)(\.\.?|\.git[^\/]*)(\/|$)/ { w = "a name a change may not hold" } m[2] != "100644" && m[5] !~ /^D/ { w = "no plain file (mode " m[2] ")" } m[5] ~ /^D/ && p ~ /^vid-change\// { w = "removed" } w != "" { print p " — " w }' "$T/raw" > "$T/pl"
  [ ! -s "$T/pl" ] || { bk "it holds what a change may not: $(head -n 1 "$T/pl" | one)" "$T/pl"; return; }
  mkdir -p "$T/x/files"; echo "$B" > "$T/x/base"; printf '%s\n' "$W" > "$T/x/why"; while IFS='	' read -r m p; do case $m in *D) echo "$p" >> "$T/x/deleted"; continue ;; esac; case $p in vid-change/*) o=$T/x/${p#vid-change/} ;; design/*) o=$T/x/$p ;; *) o=$T/x/files/$p ;; esac; mkdir -p "$(dirname "$o")" && gx cat-file blob "$H:$p" > "$o" || { WHY="the change's $p could not be read"; return; }; done < "$T/raw"
  [ -s "$T/x/review" ] || { bk 'it holds no review (vid-change/review): hand it in again'; return; }; R=0; sh "$HERE/change.sh" forward "$T/x" "$HD" > "$T/fo" 2> "$T/fe" || R=$?
  case $R in 0) ;; 3) bk "the spec moved on since it was made, and both changed the same words: $(head -n 1 "$T/fo" | one)" "$T/fo"; return ;; *) WHY="it could not be brought forward: $(why "$T/fe")"; return ;; esac
  # a rule's census is a command the courts run (inventory.sh, census.sh): one the change brings is only the words of `sites:`, which none runs in
  # ticket mode, or a script of checks/extractors/ by its plain name, which is HEAD's; a rule line HEAD has as it is stays the planner's own
  if [ -f "$T/x/files/INVENTORY.md" ]; then git show "$HD:INVENTORY.md" > "$T/hi" 2>/dev/null || : > "$T/hi"; awk -F'|' 'FILENAME == ARGV[1] { H[$0] = 1; next } /^[ \t]*rule[ \t]*[|]/ && !($0 in H) { c = $4; i = $2; gsub(/^[ \t]+|[ \t\r]+$/, "", c); gsub(/[ \t]/, "", i)
      if (c !~ /^sites:/ && (c !~ /^checks\/extractors\/[A-Za-z0-9._-]+$/ || c ~ /[.][.]/)) print "INVENTORY.md:" FNR " — the census of " i " is a command, and none comes in with a change: write it as `sites:` in words" }' "$T/hi" "$T/x/files/INVENTORY.md" > "$T/pl"; [ ! -s "$T/pl" ] || { bk "it holds a command: $(head -n 1 "$T/pl" | one)" "$T/pl"; return; }; fi
  # the scratch clone, a spec folder with the planner's closed stages and hook setting; land.sh's own draft there, its checks HEAD's
  git clone -q --shared -c core.longpaths=true . "$T/s" 2> "$T/fe" && git -C "$T/s" checkout -q -B main "$HD" 2>> "$T/fe" || { WHY="no scratch copy: $(why "$T/fe")"; return; }
  for k in core.hooksPath core.filemode user.name user.email vid.login; do v=$(git config --get "$k" || true); [ -z "$v" ] || git -C "$T/s" config "$k" "$v"; done; mkdir -p "$T/s/.vid/plan" "$T/s/.vid/tw"; printf 'mode: tickets\n' > "$T/s/.vid/RUN-STATE.md"
  stclosed | sed 's/$/ | the delivery'"'"'s/; s/^/stage-closed /' > "$T/s/.vid/tw/handed"
  [ ! -s "$T/x/deleted" ] || while IFS= read -r p; do rm -f "$T/s/$p"; done < "$T/x/deleted"; cp -R "$T/x/files/." "$T/s/" && { [ ! -d "$T/x/design" ] || cp -R "$T/x/design" "$T/s/"; } || { WHY='the change could not be laid out'; return; }
  lacks_ "$T/s" || { WHY="the plan could not be read: $(why "$T/fe")"; return; }; [ ! -s "$T/pl" ] || { bk "its rows are not what the spec needs: $(head -n 1 "$T/pl" | one)" "$T/pl"; return; }
  printf 'setup-answered key=github-mode value="manual" words="a spec folder" at=%s\n' "$(now)" > "$T/s/.vid/plan/setup"
  M=''; [ ! -f "$T/x/map" ] || M=$T/x/map; ( cd "$T/s" && unset VID_CALLER && sh "$HERE/land.sh" draft --review "$T/x/review" ${M:+--map "$M"} --why "$W" ) > "$T/do" 2> "$T/de" || { w=$(why "$T/de")
    grep -q '^ViD land: refused — ' "$T/de" && ! grep -qE 'could not be (written|copied|given|made)|the count failed|no scratch copy|No space left' "$T/de" || { WHY="its check stopped: $w"; return; }; sed "s|$T/[^ ]*/||g" "$T/de" > "$T/pl"; bk "it does not pass the spec's checks: $(printf %s "$w" | cut -c1-600)" "$T/pl"; return; }
  K=$T/k; mkdir "$K"; mv "$T/s/.vid/decide/drafts/1" "$K/draft" && echo "$HD" > "$K/at" && cnt "$K/draft" > "$K/count" && cp "$T/x/renumbered" "$K/renumbered" || { WHY='its result could not be kept'; return; }
  [ -z "$RK" ] || { echo "$RK" > "$K/draft/request" && keys_ "$RK" > "$K/draft/for" && { [ -s "$K/draft/for" ] || rm -f "$K/draft/for"; }; } || { WHY='its result could not be kept'; return; }
  # what else moved, since the base or since a fresh review saw it; the decisions about it since the base; ND: one new since it was last checked
  O=$CD/$n/$H; RS=$B; [ ! -f "$O/reviewed" ] || { cp "$O/reviewed" "$K/reviewed"; RS=$(cat "$O/reviewed"); }; ID=$(touched "$K/draft"); since "$RS" "$HD" "$ID"; OUT=ask; [ ! -s "$T/since" ] || OUT=review; [ "$(b_ tool)" != other ] || [ -f "$O/reviewed" ] || OUT=review   # another tool wrote it: read whole, once
  since "$B" "$HD" "$ID"; cp "$T/dec" "$K/decisions"; ND=''; [ ! -f "$O/at" ] || { since "$(cat "$O/at")" "$HD" "$ID"; [ ! -s "$T/dec" ] || ND=1; }
  { _y="by $(cut -f2 "$CD/$n/change")"; if [ -n "$RK" ]; then echo "change: #$n for what was asked: $(askf "$RK" want | one)"; echo "$_y"; else echo "change: #$n $_y"; fi; echo "why: $W"; echo "count: $(cntsay "$(cat "$K/count")")"; sed 's/^/renumbered: /' "$K/renumbered"; sed 's/^- /decision: /' "$K/decisions"; awk -F'\t' '$4 !~ /^vid: / { gsub(/\001/, " ", $4); print "said by " $1 ": " $4 }' "$CD/$n/says"; } > "$K/question"; }
# keep <n> <head>: the result put in place, whole: under a name no save and no dry run copies, then renamed
keep() { N=.vid/change-$1.new.lock; rm -rf "${N:?}"; cp -R "$T/k" "$N" && rm -rf "${CD:?}/${1:?}/${2:?}" && mv "$N" "$CD/$1/$2" || { rm -rf "${N:?}"; die "the check's result could not be kept"; }; }
# askit <n> <head> <yes or empty>: asked, or with S-5 good for this head and this count, a yes; with the third, S-5 is not looked at
askit() { c=$(tr ' ' , < "$CD/$1/$2/count"); s=no; [ -n "$3" ] || [ -f "$CD/$1/$2/reviewed" ] || [ -s "$CD/$1/$2/decisions" ] || [ "$(awk '/^[ \t]*$/ { exit } sub(/^count: /, "") { print; exit }' "$CD/$1/body")" != "$(cntsay "$(cat "$CD/$1/$2/count")")" ] || s=ok
  if [ $s = ok ] && yesin "$1" "$2"; then lg yes "$1" "$2" "count=$c by=$YL words=\"$YW\""; echo "change-yes $1"; else lg asked "$1" "$2" "count=$c s5=$s"; echo "asked $1"; fi; }
hold() { lock_take ".vid/change-$1.lock" 1 || ref "a check or a landing of change #$1 runs"; HK=.vid/change-$1.lock; CKF=''; trap '[ $? = 0 ] || [ -z "$CKF" ] || : > "$CKF"; lock_free "$HK"; rm -rf "$T"' EXIT; sigend; }
# CKF, a check's own: the sign of one that failed itself, .vid/change-<n>.failed.lock, by which the round's wait ends (round.sh crsh_); the round's read of the changes takes it
cmd_check() { [ $# -eq 1 ] || usage; num "$1"; planner; hold "$1"; newest "$1"; case $NS in seen|checked|review|asked) ;; '') ref "no change #$1 is read" ;; *) ref "change #$1 is not to be checked: it is $NS" ;; esac; HH=$NH; CKF=.vid/change-$1.failed.lock; rm -f "$CKF"
  docheck "$1" "$HH"; newest "$1"; [ "$NH" = "$HH" ] && case $NS in seen|checked|review|asked) true ;; *) false ;; esac || ref "change #$1 moved on while it was checked"
  case $OUT in fail) ref "the check of change #$1 is to be repeated: $WHY" ;; back) back "$1" "$HH" "$WHY" "$PL" ;; review) lg review "$1" "$HH" "count=$(tr ' ' , < "$T/k/count")"; keep "$1" "$HH"; echo "change-review $1 $CD/$1/$HH" ;; ask) lg checked "$1" "$HH"; keep "$1" "$HH"; askit "$1" "$HH" '' ;; esac; }
cmd_reviewed() { { [ $# -eq 2 ] || [ $# -eq 3 ]; } && [ -s "$2" ] || usage; num "$1"; planner; hold "$1"; newest "$1"; [ $# -eq 2 ] || { h=${3%/}; [ "${h##*/}" = "$NH" ]; } || ref "that review is of another version of change #$1: the newest is $NH"; [ "$NS" = review ] || ref "change #$1 waits for no review: it is ${NS:-not read}"; K=$CD/$1/$NH; [ -d "$K/draft" ] || ref "change #$1 has no result to review: check it again"
  r=$(awk '!NF { next } /^none[ \t]*$/ { z++; next } /^finding [^|]+ \| ./ { f++; next } { b = NR } END { print (b ? "line " b " is out of form" : z && f ? "none with findings" : f ? "findings" : z ? "none" : "it is empty") }' "$2")
  case $r in none) cp "$K/at" "$T/rv" && put "$K/reviewed" < "$T/rv" && put "$K/review" < "$2" || die 'the review could not be kept'; askit "$1" "$NH" no ;;
    findings) grep '^finding ' "$2" | sed 's/^finding //' > "$T/pl"; back "$1" "$NH" "the spec moved on since it was made, and a review of the two together found: $(head -n 1 "$T/pl" | one | cut -c1-600)" "$T/pl" ;; *) ref "the review's file: $r (finding <id>[, <id>…] | <why> lines, or none)" ;; esac; }

# --- no and land ------------------------------------------------------------------------------------------------------------------------
cmd_no() { [ $# -eq 2 ] && [ -n "$2" ] || usage; num "$1"; planner; hold "$1"; newest "$1"; case $NS in seen|checked|review|asked|yes|back) ;; *) ref "change #$1 waits for no answer: it is ${NS:-not read}" ;; esac; [ -z "$(landedat "$1" "$NH")" ] || ref "change #$1 is in already"
  w=$(printf %s "$2" | one); echo "vid: no $NH — $w" | put "$CD/$1/say" || die 'the answer could not be written'; lg no "$1" "$NH" "words=\"$w\""; drop "$1" "$NH"; echo "change-gone $1"; newest "$1"; tell "$1" "$NH" no || :; }
# told <n> <head>: it is in the history: recorded, its writer told
told() { c=$(landedat "$1" "$2"); lg landed "$1" "$2" "commit=$c"; sayin "$1" "$2" "$c" || :; }
cmd_land() { [ $# -ge 1 ] || usage; n=$1; num "$n"; shift; WD=''; BY=''; PF=''; PM=''; while [ $# -ge 2 ]; do case $1 in --words) WD=$(printf %s "$2" | one) ;; --by) BY=$2 ;; --plan) PF=$2 ;; --plan-md) PM=$2 ;; *) usage ;; esac; shift 2; done; [ $# -eq 0 ] || usage
  case $BY in ''|delegate) ;; *) ref "--by $BY: a change is taken in at the word of the person in charge, or of who stands in their place (--by delegate)" ;; esac; [ "$BY" != delegate ] || { w=$(autono); [ -n "$w" ] || w="the change is the owner's to answer: it changes the spec"; ref "$w"; }; [ -z "$PF" ] || [ -s "$PF" ] || die "no plan block file at $PF"; [ -z "$PM" ] || grep -qs '^```vid-rows' "$PM" || die "no PLAN.md at $PM"
  planner; landing_recover; hold "$n"; sweep; newest "$n"; H=$NH; [ -n "$NL" ] || ref "no change #$n is read"; [ -z "$(landedat "$n" "$H")" ] || { [ "$NS" = in ] || told "$n" "$H"; exit 0; }
  case $NS in asked|yes) ;; *) ref "change #$n waits for no yes: it is $NS" ;; esac; [ "$NS" = yes ] || [ -n "$WD" ] || usage; C=$(fv count); K=$CD/$n/$H
  # 1. the yes, first
  if [ "$NS" = asked ]; then lg yes "$n" "$H" "count=$C by=${BY:-owner} words=\"$WD\""; else [ "$(fv by):$WD" != delegate: ] || BY=delegate; [ -n "$WD" ] || WD=$(words); fi
  # 2. the pull request as it is now
  GH change-list "$n" > "$T/l" 2> "$T/le" || ref "the yes stands, and change #$n could not be read again: $(why "$T/le")"; awk -F'\t' -v n="$n" '$1 == "change" && $2 == n { print $4, $5 }' "$T/l" > "$T/now"; read -r NW ST < "$T/now" || :
  [ "$ST" = open ] || { lg gone "$n" "$H"; drop "$n" "$H"; echo "change-gone $n"; ref "change #$n was closed on GitHub since it was asked: nothing is taken in"; }
  [ "$NW" = "$H" ] || { rm -f "${CD:?}/${n:?}/place"; lg asked "$n" "$H" "count=$C s5=no"; ref "another version of change #$n was handed in since it was asked: this one is not taken in, and the new one is checked and asked" 3; }
  ansck "$n" || { back "$n" "$H" "$WHY"; exit 1; }   # the request it answers is over, or was added to
  # 3. what a new check asks for is recorded before its result takes the old one's place: a stop between never lands it on the old yes. The spec moved on, or a number of its own is reserved since: checked again; the same count, no review and no new decision about it, or asked again
  RI=''; [ ! -f .vid/decision-ids ] || [ ! -f "$K/draft/files/DECISIONS.md" ] || { git show HEAD:DECISIONS.md > "$T/d1" 2>/dev/null || : > "$T/d1"; defs "$T/d1" DECISIONS.md | sort > "$T/d2"; defs "$K/draft/files/DECISIONS.md" DECISIONS.md | sort | comm -13 "$T/d2" - > "$T/d3"; ! cut -f1 .vid/decision-ids | grep -qxFf "$T/d3" || RI=1; }
  if [ ! -d "$K/draft" ] || [ -n "$RI" ] || [ "$(cat "$K/at")" != "$(git rev-parse HEAD)" ]; then docheck "$n" "$H"; K=$CD/$n/$H; case $OUT in fail) ref "the yes stands, and the check of change #$n is to be repeated: $WHY" ;; back) back "$n" "$H" "$WHY" "$PL"; exit 1 ;;
      review) rm -f "${CD:?}/${n:?}/place"; lg review "$n" "$H" "count=$(tr ' ' , < "$T/k/count")"; keep "$n" "$H"; echo "change-review $n $K"; exit 3 ;; esac
    [ -z "$ND" ] && [ "$(tr ' ' , < "$T/k/count")" = "$C" ] || { lg asked "$n" "$H" "count=$C s5=no"; rm -f "${CD:?}/${n:?}/place"; keep "$n" "$H"; askit "$n" "$H" no; exit 3; }; keep "$n" "$H"; fi
  # 4. GitHub auto: new tests need their place in the plan; a known limit its line of PLAN.md, which no check would miss
  ids=$(awk -F'\t' '$1 == "added" && $3 != "transition" { print $2 }' "$K/draft/sets" | paste -sd ' ' -); if ! manual; then pl=''; [ -n "$PF" ] || pl=$ids; [ -n "$PM" ] || pl="$pl $(sed -n 's/^unmet://p' "$K/draft/for" 2>/dev/null | paste -sd ' ' -)"; pl=$(printf %s "$pl" | one); [ -z "$pl" ] || { echo "$pl" | put "$CD/$n/place"; echo "change-place $n $pl"; exit 4; }; fi
  # 5. the kept draft placed, by one rename
  D=.vid/decide/drafts; mkdir -p "$D"; x=$(nextdraft); X=$D/.making-$x; rm -rf "${X:?}"; cp -R "$K/draft" "$X" && echo "$$ $(pstamp $$)" > "$X/holder" &&
    { echo "Change: #$n $H"; echo "Proposed-by: $(cut -f2 "$CD/$n/change")"; [ ! -s "$K/renumbered" ] || echo "Renumbered: $(paste -sd , - < "$K/renumbered" | sed 's/,/, /g')"; } > "$X/change" || { rm -rf "${X:?}"; ref 'the yes stands, and the draft could not be placed'; }
  if [ -n "$PF" ]; then sed -n '/^```vid-plan[[:space:]]*$/,/^```[[:space:]]*$/p' "$PF" | sed '1d;$d' > "$X/plan"; [ -s "$X/plan" ] || cp "$PF" "$X/plan"; fi; [ -z "$PM" ] || git show HEAD:PLAN.md 2>/dev/null | cmp -s - "$PM" || { mkdir -p "$X/files" && cp "$PM" "$X/files/PLAN.md"; }; mv "$X" "$D/$x" || { rm -rf "${X:?}"; ref 'the yes stands, and the draft could not be placed'; }; X=$D/$x
  R=0; { [ -z "$PF" ] && [ -z "$PM" ] || sh "$HERE/land.sh" count "$x" > /dev/null 2> "$T/lo"; } && sh "$HERE/land.sh" "$x" --words "$WD" ${BY:+--by "$BY"} > "$T/ls" 2> "$T/lo" || R=$?
  # 6. not landed: rolled back first, then the placed draft goes; the yes stands
  if [ ! -f "$X/landed" ]; then ( landing_recover ) > "$T/lr" 2>&1 || { cat "$T/lr" "$T/lo" >&2; exit 1; }; [ ! -d .vid/landing ] || { cat "$T/lo" >&2; exit 1; }; rm -rf "${X:?}"; cat "$T/lo" >&2; [ "$R" = 3 ] || R=1
    # GitHub auto: the plan as it stands does not hold with the change in: its block or a line of PLAN.md is the planner's to mend
    p=$(tr '\n' ' ' < "$T/lo" | sed -n 's/^.*check flags the plan: //p; s/^.*the plan block does not hold:;* *//p' | sed 's/; ViD plan: decision .*//; s/; nothing landed.*//' | one | cut -c1-700); if [ "$R" = 1 ] && [ -n "$p" ] && ! manual; then echo "${ids:--} — $p" | put "$CD/$n/place"; echo "change-place $n ${ids:--} — $p"; exit 4; fi
    ref "change #$n is not in yet, and the yes stands: $(why "$T/lo")" "$R"; fi
  # 7. in
  rm -f "$X/holder"; cat "$T/ls"; [ ! -s "$T/lo" ] || cat "$T/lo" >&2; told "$n" "$H"; exit 0; }

CMD=${1:-}; [ $# -eq 0 ] || shift
case $CMD in
  hand-in) cmd_handin "$@" ;;
  requests) cmd_requests "$@" ;;
  request) cmd_request "$@" ;;
  answer) cmd_answer "$@" ;;
  yes) cmd_yes "$@" ;;
  forward) cmd_forward "$@" ;;
  moved) cmd_moved "$@" ;;
  read) cmd_read "$@" ;;
  check) cmd_check "$@" ;;
  reviewed) cmd_reviewed "$@" ;;
  land) cmd_land "$@" ;;
  no) cmd_no "$@" ;;
  *) usage ;;
esac
