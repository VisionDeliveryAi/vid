#!/bin/sh
# Purpose: ViD court — the Test Inventory as a court input. Reads the
# ```vid-inventory block in INVENTORY.md (ROW-NNN | kind | subject |
# actor/state | marker | obligation | derived-from | test, plus optional
# trailing "origin:" / "proved-red:" fields; the v0.7 row classes
# rule/difference/exception/suppression are judged by checks/census.sh) and
# the project's route table from the generated, ratified route extractor
# (checks/extractors/routes.sh, "ok <route>" lines — the plugin ships no
# framework parser; the extractor encodes the scaffold's routing convention).
# Default fails closed on a code route with no inventory row, and on a row
# citing a ledger test that does not exist (promissory refs are invalid).
# Once any row carries proved-red, a row citing a test WITHOUT proved-red
# counts as owed — an unproved test is not evidence (§3.6). Hostility rows
# (hostility | HOS-NNN | attempt | protects: | disable: | test, §4) are the
# fail-first ritual's mechanical half and are judged harder: a missing
# protects:, a missing or "none" disable: toggle, and a cited probe with no
# proved-red are GAPs that fail the commit, because a probe never observed
# failing is evidence with the polarity that reassures. --strict
# additionally fails on rows still owed, on a Tier-0 rule row with no
# hostility sibling, and on orphan surfaces (a static route no other
# app-source file links to). --report prints everything and
# always exits 0 (the coverage join's input). Presence-gated: inactive when
# INVENTORY.md is absent; route-table checks inactive (stated, never silent)
# when no routes extractor exists.
# v0.8.1d, inside a repository: (1) a cited test path resolves against the
# commit under construction — the staged index, then HEAD — never the
# working tree (a row citing a worktree-only file fails its law commit:
# the citation-order court), and must be a file, not a directory; (2) the
# proved-red stamp is JOINED, not merely present — the sha resolves, the
# cited file exists at it, and the file there names the row (its id or its
# REQ) — a row can cite a file absent at the stamped sha, or one that
# never names the row; default mode joins the rows
# this commit stages, --strict/--report join every row; (3) a golden-set
# row's `divergence: DIF-NNN` must name a difference row that exists and
# carries `paying-step:`, and its `golden:` fixture must exist at the commit.
# All three count under missing-tests (the coverage join's bucket).
# v0.9.2 (3.2, R3/R4; 3.10, R15), gated on the block's first line inside the
# fence being `grammar: 0.9.2`: an owed reason reads `owed: <class> —
# <detail>` with class in the closed table (templates/INVENTORY.md) and a
# non-empty detail — anything else is a GAP at every commit (`unclassed
# deferral`); the summary's `owed=O` keeps its name and position (the
# coverage join reads it) and gains the per-class split with `other=J`; a
# `par:` line over the ROW rows (materialised + legitimate + deploy-owed =
# rows, other = 0) is the red gate's denominator; a seam with `credentials:
# not-yet` born `probe: owed` is a GAP — the legal shape is
# `unreachable-risk(credentials not-yet)`. A block without the line keeps
# the pre-0.9.2 reading, byte-identical.
# v0.9.3 (3.13, R22), gated on `grammar: 0.9.3` as that first line — which
# also applies every 0.9.2 check above: every seam whose `probe:` is `owed`
# is OWED completion debt, named, whatever its credentials and whether or
# not client code touches it (0.9.2 rejected only the `not-yet` + `owed`
# pair, and seams.sh judges only staged client lines, so an owed seam no
# client touched survived "complete"); the coverage join consumes it with
# the other counters. The summary's parenthetical gains `seam-probes=S`.
# v0.9.7.2 (3.3, R4): `protected` prints the rows a breadth-first plan may
# never place in a hardening step, by this court's own tier reading and its
# hostility join. v0.9.7.3 (3.11, R11) narrows it to three routes: a row
# derived from a Tier-0 PRD item — a Tier-0 requirement of 2d or a Tier-0
# invariant (INV-), the effective set, amendments applied, `later` items left
# out — (`from=<REQ|INV>`), or named by a hostility row's protects: by its
# ROW id (`from=<HOS>`); the plan's `protected:` line is the third, read by
# checks/plan.sh. The rule-origin tie and a probe's REQ or rule target
# reaching every row tied to it are gone. Then `owed <ROW> by=<id>` for each
# obligation joined to a protected row by the same routes: an unpaid
# hostility row (its test owed, or cited without proved-red) naming it by ROW
# id, or protecting — in 2d's per-probe meaning (prot_reqs) — a Tier-0 item
# it derives from (HOS-…); a Tier-0 item it derives from that no probe
# protects (REQ-…, INV-…). Other obligations remain completion debt through
# --strict and coverage, unchanged. Last `protected rows=<n> owed=<k>`. Read
# by checks/plan.sh (the placement check) and checks/metrics.sh step-state
# (done). A reader: it writes nothing and needs no placement block.
# v0.9.8 (3.3, R6): --report also lists `authority-changed row=<id> since=<commit> what=<ids>` for each row whose
# authority bundle changed since it was last looked at (checks/brief.sh authority --changed), then `authority:
# changed=<n>` — a flag, never a wipe, and never a gate.
# v0.26.10.9 (R3): a new owed class, `spec-only` — a row ratified at a spec-only init whose test is not written yet;
# its detail is exactly `first stage`, or `ticket` for a row appended under ticket mode (any other detail is
# unclassed). Legitimate on the par line; the per-class split shows `spec-only=S` after `prerequisite=`.
# 0.26.10.29.3 (R5): every mode but protected prints `NOTE  ROW-n — no control sibling: the allowed case is never shown
# working (§4.4)` for each ROW a hostility row's protects: names by its ROW id when no row's obligation opens "control of
# ROW-n", then `inventory notes: control-siblings=<n>` after the summary line when any is printed; never OWED, no exit changes.
# The same modes print `NOTE  ROW-n — <n> numbered failures, over 6: …` for a ROW row of any kind but journey that numbers more than 6
# failures and has no `together: <why>` (check 2f), counted as over-six=<n> on that line, last.
# A class for evidence a named person signs off outside the tests: `owed: sign-off — <who> · <record> · <gate>`, the gate
# `stage <N>` or `/vid deploy gate <1|2|3>`, on a ROW row alone (anything else is unclassed). Legitimate on the par. Unsigned it
# is OWED, counted as `sign-off=S` after `deploy-owed=` on the summary line, outside the parenthetical, so --strict waits for
# it; paid by ` · signed <YYYY-MM-DD>` after the gate, in the same field (no reader's field list changes), it is not owed and
# prints no line, as a materialised row does.
# 0.26.10.29.3 (R7): default and --strict refuse (GAP) a rule row new against HEAD (every row outside a repository) whose
# inline census command writes to standard error, as checks/census.sh refuses it at commit; words that read as a missing
# path get the advice to use an extractor-path census, any others are quoted.
# 0.26.10.29.3 (R9, F53): every reading first runs `checks/eol.sh file` on INVENTORY.md and PRD.md (impact: its after
# files) and refuses a CR LF file with eol.sh's line.
# 0.26.10.29.4 (phase 3 R2): `cites <id> …` prints, verbatim, every line of the working INVENTORY.md that depends on one
# of the ids (a ROW's derived-from, protects:, origin:, an exception's or suppression's RULE-NNN), following the chain
# until nothing new is added; read-only, exit 0, no repository needed (init's reading after each PRD amendment).
# `notes` says which note of NOTES.md has no end, or an end that is not there (its own comment, below); read-only, silent with no NOTES.md.
# `lens` says which rows the strength pass has still to read in the plan, keeps what its reports say was read, and answers whether the readings before the owner's yes are done (its own comment, below).
# docs/specs/R12-SMALL-SPEC.md (P8-4): `signoffs [<file>]` prints each row a named person signs, its gate and whether it is signed; read-only.
# Usage: sh checks/inventory.sh [--strict|--report|protected] | sh checks/inventory.sh impact [--base <commit>] [--prd <file>] [--inventory <file>] [--detail] | sh checks/inventory.sh lens [--read <report> … | --ready [<place>] | --brief <pass> …] | sh checks/inventory.sh cites <id> … | sh checks/inventory.sh signoffs [<file>] | sh checks/inventory.sh guards | sh checks/inventory.sh notes [--needs|--blind|--cases|--no-words|--left-out [<id> …]]
# serves: both (0.26.10.28.4, M9)
set -eu
_vidwsl=${0%/*}/lib/wsl.sh; [ ! -f "$_vidwsl" ] || . "$_vidwsl"   # 0.26.10.29.3 (R6): on native Windows, with the owner's yes, this court re-runs under WSL
IFS='
'

# hasline <lines> <line> [E]: the list holds that line, or, with E, one the pattern matches; a here-document, never a pipe, since grep
# stops at the first and would leave a writer a broken pipe
hasline() { grep -q"${3:-xF}" -- "$2" <<HASLINE
$1
HASLINE
}

MODE=default
case "${1:-}" in --strict) MODE=strict ;; --report) MODE=report ;; protected) MODE=protected ;; esac

# imlooks <dir> <base> [<after>] [<deleted>]: the markers whose look changed, `<screen>/<state>` a line, into <dir>/dz. The design's
# before is the base's design/; its after <after>, standing for design/ (its files over the base's), less the design/ paths the file
# <deleted> lists one a line (other lines ignored); or, <after> given empty, the working tree's design/ alone (a base file the tree
# does not hold is not in the after). imdes <root> [<over>] [<deleted>]: each canvas's parts, one a line, `s <file> <marker> <its
# section>` (the marker and its section's root, the first element after it, to that element's close), `h <file> <its shared text>`
# (the text before the first marker and after each section's root closes: the wrapper, its end, a trailing style or script),
# `u <file> <token it uses>`, and each tokens.css declaration `t <token> <value>`; a file under <over> read in place of <root>'s, a
# file <deleted> lists left out. A marker changed when its section's
# text differs, or its file's shared text differs, or its file uses a token whose value changed (both of these count every marker of
# the file); a marker the after does not hold is not listed.
imdes() { { ( cd "$1" 2> /dev/null && find design -type f 2> /dev/null ); [ -z "${2:-}" ] || ( cd "$2" 2> /dev/null && find . -type f 2> /dev/null | sed 's|^\.|design|' ); } |
    grep -E '(\.html|/tokens\.css)$' | LC_ALL=C sort -u | DL=${3:-} awk 'BEGIN { if (ENVIRON["DL"] != "") while ((getline l < ENVIRON["DL"]) > 0) X[l] = 1 } !($0 in X)' | while IFS= read -r f; do r=$1/$f; [ -z "${2:-}" ] || [ ! -f "$2/${f#design/}" ] || r=$2/${f#design/}
    F=$f awk 'function em(k, t,   e, x) { if (k == "") { H = H t; return } e = rootend(t); x = substr(t, 1, e); H = H substr(t, e + 1)
        gsub(/\t/, " ", x); gsub(/\n/, "\001", x); print "s\t" F "\t" k "\t" x }
      # rootend(x): the length of the section in x (its marker first): through the close of the first element after the marker
      function rootend(x,   m, n, a, i, p, q, b, d, st, cl, nm, e, z, v) {
        m = index(x, "-->"); if (!m) return length(x); m += 2
        n = split(substr(x, m + 1), a, "<"); p = m + length(a[1]); d = 0; st = 0
        for (i = 2; i <= n; i++) { q = p; b = a[i]; p += 1 + length(b)
          if (substr(b, 1, 3) == "!--") { while (!index(substr(b, 4), "-->") && i < n) { i++; b = b "<" a[i]; p += 1 + length(a[i]) } continue }
          if (!match(b, /^\/?[A-Za-z][A-Za-z0-9-]*/)) continue
          cl = (substr(b, 1, 1) == "/"); nm = tolower(substr(b, 1 + cl, RLENGTH - cl)); e = index(b, ">"); z = e ? q + 1 + e : p
          if (cl) { if (!st) return q; d--; if (d <= 0) return z; continue }
          if (nm == "script" || nm == "style") { while (i < n && tolower(substr(a[i + 1], 1, length(nm) + 1)) != "/" nm) { i++; p += 1 + length(a[i]) }
            if (i >= n) return length(x); i++; q = p; p += 1 + length(a[i]); e = index(a[i], ">"); z = e ? q + 1 + e : p
            if (!st) return z; continue }
          v = (nm ~ /^(area|base|br|col|embed|hr|img|input|link|meta|source|track|wbr)$/) || (e > 1 && substr(b, e - 1, 1) == "/")
          if (!st) { st = 1; if (v) return z; d = 1; continue }
          if (!v) d++ }
        return length(x) }
      { s = s $0 "\n" } END { F = ENVIRON["F"]; gsub(/[\t\001]/, " ", F)
        if (F ~ /tokens\.css$/) { while (match(s, /--[A-Za-z0-9_-]+[ \t\n]*:[^;}]*/)) { d = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
            n = d; sub(/[ \t\n]*:.*/, "", n); sub(/^[^:]*:/, "", d); gsub(/[ \t\n]+/, " ", d); gsub(/^ | $/, "", d); print "t\t" n "\t" d }; exit }
        u = s; while (match(u, /var\([ \t\n]*--[A-Za-z0-9_-]+/)) { x = substr(u, RSTART, RLENGTH); u = substr(u, RSTART + RLENGTH); sub(/^var\([ \t\n]*/, "", x); print "u\t" F "\t" x }
        k = ""; H = ""; while (match(s, /<!--[ \t\n]*@screen[ \t\n]+[^>]*-->/)) { ms = RSTART; ml = RLENGTH; em(k, t substr(s, 1, ms - 1)); t = substr(s, ms, ml); s = substr(s, ms + ml)
          id = t; sub(/^<!--[ \t\n]*@screen[ \t\n]+/, "", id); sub(/[^A-Za-z0-9_-].*/, "", id); st = "default"; if (match(t, /state=[A-Za-z0-9_-]+/)) st = substr(t, RSTART + 6, RLENGTH - 6); k = id "/" st }
        em(k, t s); gsub(/\t/, " ", H); gsub(/\n/, "\001", H); print "h\t" F "\t" H }' "$r"; done; }
imlooks() { mkdir -p "$1/db"; { git archive "$2" design 2> /dev/null | tar -xf - -C "$1/db"; } 2> /dev/null || :
  imdes "$1/db" > "$1/dpb"; if [ -n "${3:-}" ]; then imdes "$1/db" "$3" "${4:-}"; elif [ -d design ]; then imdes "$PWD"; fi > "$1/dpa"
  awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "h") H[$2] = $3; else if ($1 == "s") S[$3] = S[$3] "\002" $4; else if ($1 == "t") T[$2] = T[$2] "\002" $3; next }
    $1 == "h" { NH[$2] = $3 } $1 == "s" { N[$3] = N[$3] "\002" $4; M[$2] = M[$2] "\t" $3 } $1 == "u" { U[$2] = U[$2] "\t" $3 } $1 == "t" { NT[$2] = NT[$2] "\002" $3 }
    END { for (k in T) if (T[k] != NT[k]) C[k] = 1; for (k in NT) if (T[k] != NT[k]) C[k] = 1; for (k in N) if (S[k] != N[k]) print k
      for (f in M) { a = !(f in H) || H[f] != NH[f]; n = split(U[f], x, "\t"); for (i = 2; i <= n; i++) if (x[i] in C) a = 1
        if (a) { n = split(M[f], x, "\t"); for (i = 2; i <= n; i++) print x[i] } } }' "$1/dpb" "$1/dpa" | sort -u > "$1/dz"; }

# lens [--read <report> … | --ready [<place>] | --brief <pass> …] (the testing strategy, part L; docs/specs/SPEC-DEPTH-SPEC.md): the rows the strength pass has still to read in the plan,
# one id a line, in the list's order, then `checklist: <line>` for a line of GRADING-CHECKLIST.md: each whose words, or an item of PRD.md it names, are not as
# .vid/reviews/strength-read keeps them from its last reading; with no such record, every one. Its test field (a path, an `owed:`), `proved-red:` and `evidence:`
# are no words of it.
# A report says what its reader read on its first line with words, written by that reader, each id in full: `read: ROW-1 HOS-2 RULE-3 checklist` (a batch of the
# strength pass; `checklist` for the whole checklist), `read: table` (its table pass), `read: N-1 N-2` (the comparison of the merged rows, passes/merge-review.md).
# One without that line, or with anything else on it (a range, words), counts for nothing. A report whose brief `--brief` wrote names its files instead and is counted by that brief alone,
# by the one look readings.sh takes (`said`, `kept`): its tests are kept as they were handed out.
# `--read <report> …`, once every reader has returned and before anything is changed, keeps the rows, attacks and rules those reports name, the checklist where one
# names it, and a line of another kind (a difference, an exception, a seam) that one names or, with the table pass, each, as they stand now, and each report's line as `read-by TAB <its file name> TAB <the line>`; a
# report kept once is not taken again. Exit 1 when a report counts for nothing; the others are kept all the same.
# `--ready`, in an open init until the commit that holds both INVENTORY.md and checks/ (else silent, exit 0): is every reading that comes before the owner's yes
# to the list done? Under PRD.md's `detail:` every line of NOTES.md that ends at a row, an attack or a rule stands in a comparison report; each row, attack and
# rule of today is named by a report that is kept; each line of the checklist is kept from a reading of it; the table pass ran. Worked out from the reports and the
# record at each call. In an init whose start event has `readings=1`, `--ready <place>` asks for every reading due by that place, and `--brief <pass>` writes its readers' briefs:
# readings.sh, its own comment. `--lines` prints today's tests for it, `<id> TAB <own and its items' words> TAB <own words> TAB <its items' words> TAB <the line>`. Exit 1 with what to do; asked by face.sh (the sittings `tests`, `tests-review` and `product`), pages.sh (the list's page) and hooks/pre-commit
if [ "${1:-}" = lens ]; then
  shift; LR=.vid/reviews/strength-read; LM=list; LP=''; LRD=$(dirname "$0")/readings.sh
  case "${1:-}" in --read) LM=read; shift ;; --lines) LM=lines; shift ;; --brief) shift; exec sh "$LRD" brief "$@" ;;
    --ready) LM=ready; shift; LP=${1:-}; [ $# = 0 ] || shift; [ ! -f "$LRD" ] || sh "$LRD" ready "${LP:-tests-review}" "$@" || exit $?
      awk '/^stage name=init .*state=start( |$)/ { n = / readings=1( |$)/ } END { exit !n }' .vid/metrics-events 2> /dev/null && exit 0   # readings.sh has answered
      case $LP in ''|tests|tests-review|product) ;; *) exit 0 ;; esac; set -- ;; esac
  if [ "$LM" = read ]; then [ $# -gt 0 ] || { echo 'ViD inventory lens: refused — --read takes the reports of the readers, `lens --read .vid/reviews/strength-<…>.md …`: what was read comes from them' >&2; exit 2; }
    for f in "$@"; do [ -f "$f" ] || { echo "ViD inventory lens: refused — no report '$f': --read takes the files the readers' returns were saved in, never ids" >&2; exit 2; }; done
  elif [ $# -gt 0 ]; then echo 'ViD inventory lens: usage — sh checks/inventory.sh lens [--read <report> … | --ready [<place>] | --brief <pass>]' >&2; exit 2; fi
  # says(f): 1 when the report's first line with words says what was read; then LINE it, IDS its ids (no leading zeros), LAW rows, CHK the checklist, TBL the table, CMP notes
  LSAYS='function norm(x) { sub(/-0+/, "-", x); return x } function base(x) { sub(/^.*\//, "", x); return x }
    function says(f,   l, n, a, i) { IDS = LINE = l = ""; LAW = CHK = TBL = CMP = 0
      if (!SD) { SD = 1; if (ENVIRON["LK"] != "") while ((getline l < (ENVIRON["LK"] "/said")) > 0) { i = index(l, "\t"); SAID[substr(l, 1, i - 1)] = substr(l, i + 1) } } l = ""
      if (ISS = (base(f) in SAID)) l = SAID[base(f)]; else { while ((getline l < f) > 0) { gsub(/[ \t\r*`]+/, " ", l); sub(/^ /, "", l); sub(/[ .]+$/, "", l); if (l != "") break } close(f) }
      if (l !~ /^read:/) return 0; LINE = l; sub(/^read:/, "", l); n = split(l, a, /[ ,;]+/)
      for (i = 1; i <= n; i++) { if (a[i] == "" || a[i] == "and") continue
        if (a[i] == "checklist") CHK = 1; else if (a[i] == "table") TBL = 1; else if (a[i] ~ /^N-[0-9]+$/) { CMP = 1; IDS = IDS " " norm(a[i]) } else if (a[i] ~ /^[A-Z]+-[0-9]+$/) { LAW = 1; IDS = IDS " " norm(a[i]) } else return 0 }
      return (LAW || CHK) + TBL + CMP == 1 }'
  LK=''; [ ! -s .vid/readings/issued ] || [ "$LM" = lines ] || { LK=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "${LK:?}"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "inventory.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT; : > "$LK/kept"; [ "$LM" = list ] || sh "$LRD" said > "$LK/said"; }; export LK   # through files: a long list is more than an environment holds
  if [ "$LM" = ready ]; then
    [ -f INVENTORY.md ] && awk '/^stage name=init .*state=start( |$)/ { o = 1 } /^stage name=init .*state=end( |$)/ { o = 0 } END { exit !o }' .vid/metrics-events 2> /dev/null || exit 0
    if git cat-file -e HEAD:./INVENTORY.md 2> /dev/null && git cat-file -e HEAD:./checks/inventory.sh 2> /dev/null; then exit 0; fi
    LDET=$([ ! -f PRD.md ] || awk '/^## /{ exit } /^detail:/{ print 1; exit }' PRD.md); set --; for f in .vid/reviews/*; do [ ! -f "$f" ] || [ "$f" = "$LR" ] || set -- "$@" "$f"; done
    DET=$LDET LR=$LR awk "$LSAYS"'
      function tr(x) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", x); return x }
      # miss(id), spans(): the ids still to read, each kind in the order of its numbers, consecutive ones as one span
      function miss(id,   p, n) { p = n = id; sub(/-.*/, "", p); sub(/^.*-/, "", n); n += 0; if ((p, n) in MI) return; MI[p, n] = id; M++; if (!(p in MX)) { MP[++np] = p; MX[p] = 0 }
        if (n > 99999) MO = MO ", " id; else if (n > MX[p]) MX[p] = n }
      function spans(   o, q, p, n, a) { o = ""; for (q = 1; q <= np; q++) { p = MP[q]; for (n = 1; n <= MX[p] + 1; n++) if ((p, n) in MI) { if (!a) a = n } else if (a) { o = o ", " MI[p, a] (a == n - 1 ? "" : " to " MI[p, n - 1]); a = 0 } delete MX[p] }
        o = substr(o MO, 3); MO = ""; M = np = 0; return o }
      function part(m, n, w) { return (m == n ? "none" : "only " (n - m)) " of the " n " " w }
      function also(l) { OUT = OUT l "\n" } function own(l) { OWN = OWN (OWN == "" ? "" : "; ") l }
      BEGIN { DET = ENVIRON["DET"]; LR = ENVIRON["LR"]
        while ((getline l < LR) > 0) { split(l, a, "\t"); if (a[1] == "read-by") { KEPT[a[2] "\t" a[3]] = 1; if (a[3] ~ /checklist/) CK = 1; if (a[3] ~ /table/) TB = 1; n = split(a[3], w, /[ ,;]+/); for (i = 1; i <= n; i++) R[norm(w[i])] = 1 } else if (l ~ /^checklist: /) C[a[1]] = 1 }
        for (k = 1; k < ARGC; k++) { f = ARGV[k]; b = base(f); if (!says(f)) { if (b ~ /^merge-review/) MU = MU " " b; else if (b ~ /^strength-/) SU = SU " " b; continue }
          if (CMP) { n = split(IDS, w, " "); for (i = 1; i <= n; i++) R[w[i]] = 1 } else if (!((b "\t" LINE) in KEPT)) UK = UK " " f }
        if (DET != "") { while ((getline l < "NOTES.md") > 0) if (l ~ /^[ \t]*N-[0-9]+[ \t]*\|/) { e = ""; for (r = l; (i = index(r, "|")) > 0; ) { r = substr(r, i + 1); if (tr(r) ~ /^end:/) e = tr(r) }
            sub(/^end:[ \t]*/, "", e); sub(/none:.*/, "", e); if (e !~ /(^|,[ \t]*)(ROW|HOS|RULE)-[0-9]/) continue; nn++; k = tr(substr(l, 1, index(l, "|") - 1)); if (!(norm(k) in R)) miss(k) }
          if (M) { own("a second reader has compared " part(M, nn, "ideas the tests came from with the tests made from them")); c = 1; m = M
            also("- The comparison of the merged tests with the ideas they came from, " m " of " nn " lines of NOTES.md in no report: " spans() ". Start the second reader on them, skills/vid-test-inventory/passes/merge-review.md; save its return as .vid/reviews/merge-review-<date>-<n>-r<round>-<reader>.md.")
            if (MU != "") also("  These count for nothing, for their first line does not say what was read (`read: N-1 N-2 …`):" MU ".") } }
        while ((getline l < "INVENTORY.md") > 0) { if (l ~ /^```vid-inventory/) { b = 1; continue } if (l ~ /^```/) b = 0; if (b != 1 || l ~ /^[ \t]*(#|$)/) continue
          split(l, a, "|"); id = tr(a[1]); if (id !~ /^[A-Z]+-[0-9]+$/) id = tr(a[2]); if (id !~ /^(ROW|HOS|RULE)-[0-9]+$/) continue; nr++; if (!(norm(id) in R)) miss(id) }
        if (M) { own(part(M, nr, "tests and rules have been read for faults that would still get past them")); s = 1
          also("- The strength pass, " M " of " nr " rows, attacks and rules no reader has read: " spans() ". Start fresh readers on them in batches, skills/vid-test-inventory/passes/counterexample-lens.md.") }
        while ((getline l < "GRADING-CHECKLIST.md") > 0) if (l ~ /^- /) { nc++; l = "checklist: " substr(l, 3); gsub(/\t/, " ", l); if (!CK || !(l in C)) { mc++; if (mc < 4) cl = cl (cl == "" ? "" : "; ") "\"" substr(l, 12, 60) "\"" } }
        if (mc) { s = 1; own(part(mc, nc, "lines of the grading checklist have been read")); also("- The strength pass, " mc " of " nc " lines of the grading checklist no reader has read: " cl (mc > 3 ? ", …" : "") ". Give one of its readers GRADING-CHECKLIST.md whole.") }
        if (!TB) { s = 1; own("nobody has read the list as a whole"); also("- The strength pass has not read the list as a whole: start its batch `table`, the same pass file.") }
        if (s) { if (UK != "") also("  These say what was read and are not kept yet. Where the list has not changed since: `inventory.sh lens --read" UK "`.")
          if (SU != "") also("  These count for nothing, for their first line does not say what was read (`read: <each id> checklist`, or `read: table`):" SU ".")
          also("  Save each return as .vid/reviews/strength-<date>-<n>-r<round>-<reader>.md, and before anything is changed run `inventory.sh lens --read <those files>`.") }
        if (OUT == "") exit 0
        if (MU SU != "") also("- A report that does not say it: ask that reader for the line, each id it judged in full. If it can no longer answer, have the batch read again. Never write the line yourself.")
        print "ViD: the test list is not ready to be shown or recorded. A reading that comes first is missing:"; printf "%s", OUT
        print "Do this now, " (c && s ? "the comparison first, since what it finds changes the rows, then the readers of the strength pass side by side" : "all readers side by side") ", then go on where you were. Say to the owner, in their language: \"The test list is not ready for you yet: " OWN ". I am having that done now, and then I show you the list.\""
        exit 1 }' "$@"; exit $?
  fi
  [ -f INVENTORY.md ] || { echo 'ViD inventory lens: no INVENTORY.md here' >&2; exit 2; }
  LE=$([ -f PRD.md ] && sh "$(dirname "$0")/prd.sh" --effective PRD.md 2> /dev/null) && [ -n "$LE" ] || { echo 'ViD inventory lens: refused — PRD.md could not be read (sh checks/prd.sh --effective)' >&2; exit 1; }
  LN=$({ printf '%s\n' "$LE"; echo '```items-end'; cat INVENTORY.md; echo '```list-end'; cat GRADING-CHECKLIST.md 2> /dev/null || :; } | awk -v Z="$([ "$LM" != lines ] || echo 1)" 'function tr(x) { gsub(/^[ \t]+|[ \t]+$/, "", x); return x }
    /^```items-end$/ { z = 1; next } /^```list-end$/ { z = 2; next }
    z == 0 { k = $1; sub(/[|].*/, "", k); if (k ~ /^(REQ|INV)-[0-9]+$/) I[k] = $0; next }
    z == 2 { if ($0 ~ /^- /) { x = substr($0, 3); gsub(/\t/, " ", x); print "checklist: " x "\t-" }; next }
    /^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } !b || /^[ \t]*(#|$)/ || /^[ \t]*grammar:/ { next }
    { n = split($0, a, "|"); id = tr(a[1]); if (id !~ /^[A-Z]+-[0-9]+$/) id = tr(a[2]); if (id !~ /^[A-Z]+-[0-9]+$/) next; o = ""
      for (i = 1; i <= n; i++) { x = tr(a[i]); if (i >= (id ~ /^ROW-/ ? 8 : 6) && (x ~ /^(owed|proved-red|evidence):/ || x ~ /^[^ \t]*\/[^ \t]*$/)) continue; gsub(/[ \t]+/, " ", x); o = o x " | " }
      r = $0; t = ""; while (match(r, /(REQ|INV)-[0-9]+/)) { k = substr(r, RSTART, RLENGTH); r = substr(r, RSTART + RLENGTH); if ((k in I) && !index(t, I[k])) t = t " | " I[k] }
      gsub(/\t/, " ", t); gsub(/\t/, " ", $0); print id "\t" o t (Z == "" ? "" : "\t" o "\t" t "\t" $0) }')
  if [ "$LM" = lines ]; then printf '%s\n' "$LN"; exit 0; fi
  [ "$LM" != list ] || [ -z "$LK" ] || sh "$LRD" kept > "$LK/kept"   # what the readers of a brief have read counts here too
  LST='BEGIN { while ((getline l < R) > 0) D[l] = 1; if (ENVIRON["LK"] != "") while ((getline l < (ENVIRON["LK"] "/kept")) > 0) D[l] = 1 } $0 != "" && !($0 in D) { print $1 }'
  if [ "$LM" = list ]; then printf '%s\n' "$LN" | awk -F'\t' -v R="$LR" "$LST"; exit 0; fi
  [ -z "$LK" ] || sh "$LRD" kept "$@" > "$LK/kept"
  mkdir -p .vid/reviews; LX=0; printf '%s\n' "$LN" | awk -F'\t' -v R="$LR" "$LSAYS"'
    BEGIN { while ((getline l < R) > 0) { split(l, a, "\t"); if (a[1] == "read-by") { BY[a[2] "\t" a[3]] = 1; print l } else O[a[1]] = l }
      for (k = 1; k < ARGC; k++) { f = ARGV[k]; ARGV[k] = ""; b = base(f)
        if (!says(f)) { bad = 1; if (ISS) { print "ViD inventory lens: " b " counts for nothing here: its first line does not name the files its brief lists, or it is of another pass than the strength pass" > "/dev/stderr"; continue } print "ViD inventory lens: " b " counts for nothing: its first line does not say what was read (`read: <each id> checklist`, or `read: table`). Ask that reader for the line, each id it judged in full; if it can no longer answer, have the batch read again. Never write the line yourself." > "/dev/stderr"; continue }
        if (CMP) { print "ViD inventory lens: " b " is a comparison of the merged rows, no reading of the strength pass: nothing of it is kept here" > "/dev/stderr"; continue }
        if ((b "\t" LINE) in BY) { print "ViD inventory lens: " b " was kept before and is not taken again; a second reading is a report of its own" > "/dev/stderr"; continue }
        BY[b "\t" LINE] = 1; print "read-by\t" b "\t" LINE; if (ISS) continue; if (TBL) { tb = 1; continue } if (CHK) ck = 1; n = split(IDS, w, " "); for (i = 1; i <= n; i++) G[w[i]] = 1 }
      if (ENVIRON["LK"] != "") while ((getline l < (ENVIRON["LK"] "/kept")) > 0) { K[l] = 1; split(l, w, "\t"); KI[w[1]] = l }   # as their brief handed them out
      ARGV[1] = "-" }
    $0 == "" { next } ($1 ~ /^checklist: / ? ck : (norm($1) in G) || (tb && $1 !~ /^(ROW|HOS|RULE)-/)) { print; next } ($0 in K) { print; next } ($1 in O) && O[$1] == $0 { print; next } ($1 in KI) { print KI[$1]; next } ($1 in O) { print O[$1] } END { exit bad + 0 }' "$@" > "$LR.tmp" || LX=$?
  [ "$LX" -le 1 ] || { rm -f "$LR.tmp"; exit 2; }; mv "$LR.tmp" "$LR"
  LL=$(printf '%s\n' "$LN" | awk -F'\t' -v R="$LR" "$LST" | grep -c . || :); echo "strength: $(grep -vc '^read-by	' "$LR" || :) kept as read$([ "$LL" = 0 ] || echo ", $LL not read as they stand now (\`inventory.sh lens\` lists them)")"; exit "$LX"
fi

# looks [--base <commit>] [--design <folder> [--deleted <file>]]: the markers whose look changed, by imlooks above (impact --tickets's reading), one
# `<screen>/<state>` a line, read-only, exit 0 (checks/design-follows.sh reads it: what a design draft draws or changes itself)
if [ "${1:-}" = looks ]; then
  shift; LKB=HEAD; LKD=''; LKX=''
  lkusage() { echo 'ViD inventory looks: usage — sh checks/inventory.sh looks [--base <commit>] [--design <folder> [--deleted <file>]]' >&2; exit 2; }
  while [ $# -gt 0 ]; do case "$1" in --base) [ $# -ge 2 ] || lkusage; LKB=$2; shift 2 ;; --design) [ $# -ge 2 ] || lkusage; LKD=$2; shift 2 ;; --deleted) [ $# -ge 2 ] || lkusage; LKX=$2; shift 2 ;; *) lkusage ;; esac; done
  git rev-parse -q --verify "$LKB^{commit}" > /dev/null 2>&1 || { echo "ViD inventory looks: --base $LKB names no commit" >&2; exit 2; }
  LKT=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$LKT"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "inventory.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
  imlooks "$LKT" "$LKB" "$LKD" "$LKX"; cat "$LKT/dz"; exit 0
fi

# v0.26.10.3 (R4): impact — what a change to the law would do, by post-commit's rule (R1), read-only, exit 0.
#   sh checks/inventory.sh impact [--base <commit>] [--prd <file>] [--inventory <file>] [--detail] [--tickets]
# The before is PRD.md and INVENTORY.md at --base (default HEAD); the after the files given (default the working
# tree's). Under an after inventory block whose first fence line is `grammar: 0.9.3`, for each ROW row present in both:
# its own obligation column, or its `cases:` field, changed → RESET (post-commit's `amended … by=obligation`, the wipe); else an item in its
# derived-from changed its effective fail-if (checks/prd.sh --failifs) → TO CONFIRM (post-commit's `law-changed`); a
# row with both is reset only; a row new in the after gets neither. Prints
#   impact reset=<n> reset-passing=<n> reset-kept=<n> confirm=<n> confirm-passing=<n> confirm-kept=<n>
#   reset <ROW-id,…|->
#   confirm <ROW-id,…|->
# "passing" and "kept" are the rows' current states: passing as checks/metrics.sh test-state reads it, kept a latest
# eligible verdict KEPT (checks/metrics.sh row-state --table); without checks/metrics.sh both read `uncounted`.
# --detail prints only the sets, `reset<TAB><row>` and `confirm<TAB><row><TAB><changed items>` a line, no states:
# checks/hooks/post-commit's reading (HEAD~1 as the before, HEAD's committed files as the after), so a question's count
# and what lands come from this one calculation.
# --tickets (v0.26.10.25.5, R2): every inventory line by its id: `impact reset= added= reached= records=`, then `reset|added|
# reached|record <ids|->` and `state <id> <state>` (.vid/decide/state, else the handed record, else planned); with --detail
# `reset|added<TAB><id>[<TAB>transition]`, `reached|record<TAB><id>[<TAB><the changed items it cites>]`.
# --design <folder> (with --tickets): the design's after, the folder standing for design/ (a draft's files, or a commit's design/ read
# out by the caller), its files over the base's design/, less the design/ paths --deleted <file> lists one a line (a draft's
# deletions; other lines ignored); without --design, the working tree's design/ alone. A ROW row present in both, its own
# line unchanged, whose marker (its fifth field) changed look is reset too: its section's text (the marker and the first element after
# it, to that element's close) differs; or its canvas's shared text (before the first marker, and after each section's root closes)
# differs, or a token (`--<name>` in a tokens.css under design/) its canvas uses as var(--<name>) changed value, which counts every
# marker of that canvas (imlooks above). A marker the after no longer holds counts nothing; a row is counted once.
# GM-3 U1: on every path impact exits 0 when it has nothing to print, and non-zero only when it fails.
if [ "${1:-}" = impact ]; then
  shift; IMB=HEAD; IMP=PRD.md; IMI=INVENTORY.md; IMD=no; IMK=no; IMS=''; IMX=''
  imusage() { echo 'ViD inventory impact: usage — sh checks/inventory.sh impact [--base <commit>] [--prd <file>] [--inventory <file>] [--detail] [--tickets [--design <folder> [--deleted <file>]]]' >&2; exit 2; }
  while [ $# -gt 0 ]; do case "$1" in --base) [ $# -ge 2 ] || imusage; IMB=$2; shift 2 ;; --prd) [ $# -ge 2 ] || imusage; IMP=$2; shift 2 ;; --inventory) [ $# -ge 2 ] || imusage; IMI=$2; shift 2 ;; --detail) IMD=yes; shift ;; --tickets) IMK=yes; shift ;; --design) [ $# -ge 2 ] || imusage; IMS=$2; shift 2 ;; --deleted) [ $# -ge 2 ] || imusage; IMX=$2; shift 2 ;; *) imusage ;; esac; done
  git rev-parse -q --verify "$IMB^{commit}" > /dev/null 2>&1 || { echo "ViD inventory impact: --base $IMB names no commit" >&2; exit 2; }
  # 0.26.10.29.3 (R9, F53): the after files, through eol.sh's test first
  if [ -f "$(dirname "$0")/eol.sh" ]; then sh "$(dirname "$0")/eol.sh" file "$IMI" "$IMP" || exit 1; fi
  IMT=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$IMT"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "inventory.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
  git show "$IMB:INVENTORY.md" > "$IMT/inv.old" 2> /dev/null || : > "$IMT/inv.old"
  git show "$IMB:PRD.md" > "$IMT/prd.old" 2> /dev/null || : > "$IMT/prd.old"
  if [ -f "$IMI" ]; then cp "$IMI" "$IMT/inv.new"; else : > "$IMT/inv.new"; fi
  if [ -f "$IMP" ]; then cp "$IMP" "$IMT/prd.new"; else : > "$IMT/prd.new"; fi
  imblk() { sed -n '/^```vid-inventory/,/^```$/p' "$1" | sed '1d;$d'; }
  # v0.26.10.25.5 (R2): --tickets, the count of a ticket-mode draft (checks/land.sh): every line by its id, of any kind; a journey's transitions follow their row; the
  # states from .vid/decide/state and the handed record. A difference with no paying-step: is a record: counted, owes nothing
  if [ "$IMK" = yes ]; then
    IMR=checks/prd.sh; [ -f "$IMR" ] || IMR=$(dirname "$0")/prd.sh
    # P9-3: the new PRD's Fail-ifs that cannot be read fail the count; with the old one's alone unread, every Fail-if counts as changed
    { sh "$IMR" --failifs "$IMT/prd.old" 2> /dev/null || true; } > "$IMT/f.old"; sh "$IMR" --failifs "$IMT/prd.new" > "$IMT/f.new" 2> "$IMT/fe" || { echo "ViD inventory impact: the PRD's Fail-ifs could not be read: $(tail -n 1 "$IMT/fe")" >&2; exit 1; }
    awk -F'\t' 'FILENAME == ARGV[1] { o[$1] = $2; next } { n[$1] = 1; if (!($1 in o) || o[$1] != $2) print $1 } END { for (k in o) if (!(k in n)) print k }' "$IMT/f.old" "$IMT/f.new" > "$IMT/reqs"
    # an item that is no REQ (an INV, whose fail-if is its statement) reaches by its whole effective line
    for w in old new; do { sh "$IMR" --effective "$IMT/prd.$w" 2> /dev/null || true; } | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); sub(/AMENDED$/, "", k) } k ~ /^[A-Z]+-[0-9]+$/ && k !~ /^REQ-/ { l = $0; sub(/^[^|]*\|/, "", l); print k "\t" l }' > "$IMT/e.$w"; done
    awk -F'\t' 'FILENAME == ARGV[1] { o[$1] = $2; next } { if (($1 in o) && o[$1] != $2) print $1 }' "$IMT/e.old" "$IMT/e.new" >> "$IMT/reqs"
    imblk "$IMT/inv.old" > "$IMT/old"; imblk "$IMT/inv.new" > "$IMT/new"
    imlooks "$IMT" "$IMB" "$IMS" "$IMX"   # the markers whose look changed, into $IMT/dz
    { awk -F'\t' '{ print $1 "\t" $2 }' .vid/decide/state 2> /dev/null || true; sed -n 's/^row \([^ ]*\) \([^ |]*\).*/\1	\2/p' .vid/tw/handed 2> /dev/null || true; } > "$IMT/st"
    awk -F'|' -v OLD="$IMT/old" -v RQ="$IMT/reqs" -v ST="$IMT/st" -v OUT="$IMT/sets" -v DZ="$IMT/dz" '
      function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
      function key(l,   a, k) { split(l, a, "|"); k = trim(a[1]); return (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? trim(a[2]) : k }
      function norm(l) { gsub(/[ \t]+/, " ", l); return trim(l) }
      function tcount(l,   p, r, t, q) { p = index(l, "transitions:"); if (!p) return 0; r = " " substr(l, p + 12); t = 0; while ((q = index(r, " " (t + 1) ". ")) > 0) { r = substr(r, q + 1); t++ } return t }
      function cites(l,   a, n, i, k, o, m, b, j, x) { n = split(l, a, "|"); k = trim(a[1]); o = ""
        if (k ~ /^ROW-[0-9]+$/) o = trim(a[7])
        for (i = 3; i <= n; i++) { x = trim(a[i]); if (x ~ /^(protects|origin):/) { sub(/^[a-z]+:[ \t]*/, "", x); o = o " " x } }
        gsub(/,/, " ", o); return o }
      BEGIN { while ((getline l < OLD) > 0) { if (l ~ /^[ \t]*(#|$|grammar:)/) continue; k = key(l); if (k == "" || (k in O)) continue; O[k] = norm(l); OT[k] = tcount(l) }
        while ((getline l < RQ) > 0) C[l] = 1; while ((getline l < ST) > 0) { split(l, x, "\t"); S[x[1]] = x[2] } while ((getline l < DZ) > 0) Z[l] = 1 }
      /^[ \t]*(#|$|grammar:)/ { next }
      { k = key($0); if (k == "" || (k in seen)) next; seen[k] = 1; L[++n] = k; T[k] = $0; NT[k] = tcount($0)
        rec[k] = (trim($1) == "difference" && $0 !~ /\|[ \t]*paying-step:/)
        if (!(k in O)) kind[k] = "added"; else if (O[k] != norm($0)) kind[k] = "reset"
        else if (k ~ /^ROW-[0-9]+$/) { q = split(trim($5), zz, /[ ,]+/); for (j = 1; j <= q; j++) if (zz[j] in Z) kind[k] = "reset" } }
      END { for (i = 1; i <= n; i++) { k = L[i]; if (kind[k] == "") continue; if (rec[k]) { print "record\t" k > OUT; continue }
          print kind[k] "\t" k > OUT; m = (NT[k] > OT[k]) ? NT[k] : OT[k]; for (j = 1; j <= m; j++) print kind[k] "\t" k "-T" j "\ttransition" > OUT }
        for (i = 1; i <= n; i++) { k = L[i]; if (kind[k] != "") continue; m = split(cites(T[k]), a, " "); it = ""
          for (j = 1; j <= m; j++) if (a[j] != "" && ((a[j] in C) || kind[a[j]] != "") && !index(" " it " ", " " a[j] " ")) it = it (it == "" ? "" : " ") a[j]
          if (it != "") { print (rec[k] ? "record" : "reached") "\t" k "\t" it > OUT } }
        for (k in S) if ((k in kind) || index(k, "-T")) print "state\t" k "\t" S[k] > OUT }' "$IMT/new"
    touch "$IMT/sets"
    # GM-3 U1: nothing to print is exit 0 (grep -v found no line and exited 1 under set -e); only a failure exits non-zero
    if [ "$IMD" = yes ]; then awk '!/^state\t/' "$IMT/sets"; exit 0; fi
    cnt() { awk -F'\t' -v k="$1" '$1 == k && $3 != "transition"' "$IMT/sets" | grep -c . || true; }
    ids() { awk -F'\t' -v k="$1" '$1 == k && $3 != "transition" { o = o (o == "" ? "" : ",") $2 } END { print (o == "" ? "-" : o) }' "$IMT/sets"; }
    echo "impact reset=$(cnt reset) added=$(cnt added) reached=$(cnt reached) records=$(cnt record)"
    for k in reset added reached record; do echo "$k $(ids $k)"; done
    awk -F'\t' '$1 == "state" { S[$2] = $3 } $1 == "reset" || $1 == "reached" { if ($3 != "transition") o[++n] = $2 } END { for (i = 1; i <= n; i++) print "state " o[i] " " ((o[i] in S) ? S[o[i]] : "planned") }' "$IMT/sets"
    exit 0
  fi
  : > "$IMT/sets"
  case "$(imblk "$IMT/inv.new" | grep -v '^[[:space:]]*$' | sed -n 1p | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')" in
    'grammar: 0.9.3')
      imblk "$IMT/inv.old" | grep -E '^[[:space:]]*ROW-' > "$IMT/old" || true
      imblk "$IMT/inv.new" | grep -E '^[[:space:]]*ROW-' > "$IMT/new" || true
      : > "$IMT/reqs"
      if [ -f checks/prd.sh ]; then
        sh checks/prd.sh --failifs "$IMT/prd.old" > "$IMT/f.old" 2> /dev/null || : > "$IMT/f.old"
        sh checks/prd.sh --failifs "$IMT/prd.new" > "$IMT/f.new" 2> /dev/null || : > "$IMT/f.new"
        awk -F'\t' 'NR == FNR { o[$1] = $2; next } ($1 in o) && o[$1] != $2 { print $1 }' "$IMT/f.old" "$IMT/f.new" > "$IMT/reqs"
      fi
      awk -F'|' -v of="$IMT/old" -v rf="$IMT/reqs" '
        function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
        # ob6: the obligation column with the cases of the row, words of its promise too (a row with none reads as before)
        function ob6(l,   a, m, i, o, x) { m = split(l, a, "|"); o = trim(a[6]); for (i = 8; i <= m; i++) { x = trim(a[i]); if (index(x, "cases:") == 1) o = o " | " x } return o }
        BEGIN { while ((getline l < of) > 0) { split(l, a, "|"); ob[trim(a[1])] = ob6(l) } while ((getline l < rf) > 0) chg[l] = 1 }
        { id = trim($1); if (!(id in ob) || (id in done)) next; done[id] = 1
          if (ob[id] != ob6($0)) { print "reset\t" id; next }
          it = ""; n = split(trim($7), t, /[ ,]+/); for (k = 1; k <= n; k++) if ((t[k] in chg) && !((id, t[k]) in s)) { s[id, t[k]] = 1; it = it (it == "" ? "" : ",") t[k] }
          if (it != "") print "confirm\t" id "\t" it }' "$IMT/new" > "$IMT/sets" ;;
  esac
  if [ "$IMD" = yes ]; then cat "$IMT/sets"; exit 0; fi
  NRS=$(awk -F'\t' '$1 == "reset"' "$IMT/sets" | grep -c . || true); NCF=$(awk -F'\t' '$1 == "confirm"' "$IMT/sets" | grep -c . || true)
  RP=0; RK=0; CP=0; CK=0
  if [ $((NRS + NCF)) -gt 0 ]; then
    if [ -f checks/metrics.sh ]; then
      sh checks/metrics.sh test-state --rows "$(cut -f2 "$IMT/sets" | paste -sd, -)" 2> /dev/null | sed -n 's/^test-state row=\([^ ]*\) .* passing=yes .*$/\1/p' > "$IMT/pass"
      sh checks/metrics.sh row-state --table 2> /dev/null | awk -F'\t' '$3 == "KEPT" { print $1 }' > "$IMT/kept"
      set -- $(awk -F'\t' 'FILENAME == ARGV[1] { P[$1] = 1; next } FILENAME == ARGV[2] { K[$1] = 1; next }
        { if ($2 in P) p[$1]++; if ($2 in K) k[$1]++ } END { print p["reset"] + 0; print k["reset"] + 0; print p["confirm"] + 0; print k["confirm"] + 0 }' "$IMT/pass" "$IMT/kept" "$IMT/sets")
      RP=$1; RK=$2; CP=$3; CK=$4
    else RP=uncounted; RK=uncounted; CP=uncounted; CK=uncounted; fi
  fi
  echo "impact reset=$NRS reset-passing=$RP reset-kept=$RK confirm=$NCF confirm-passing=$CP confirm-kept=$CK"
  echo "reset $(awk -F'\t' '$1 == "reset" { o = o (o == "" ? "" : ",") $2 } END { print (o == "" ? "-" : o) }' "$IMT/sets")"
  echo "confirm $(awk -F'\t' '$1 == "confirm" { o = o (o == "" ? "" : ",") $2 } END { print (o == "" ? "-" : o) }' "$IMT/sets")"
  exit 0
fi

# v0.9.2 3.2: the closed deferral vocabulary. owed_class prints the class
# word of a legal `owed: <class> — <detail>` field, or `unclassed`.
owed_class() { # $1=the test field
  # FB-7 D1: in the shell's own words, no process a row (a project with no code yet owes nearly every row)
  r=${1#[Oo][Ww][Ee][Dd]:}; r=${r#"${r%%[![:space:]]*}"}; c=${r%% *}; rest=${r#"$c"}; rest=${rest#"${rest%%[![:space:]]*}"}; det=''
  case "$rest" in '— '*|'– '*|'- '*) det=${rest#* }; det=${det#"${det%%[![:space:]]*}"}; det=${det%"${det##*[![:space:]]}"} ;; esac
  [ -n "$det" ] || { echo unclassed; return 0; }
  case "$c" in
    guard-first|census-armed|probe-capture|golden-set|fixture-source|prerequisite|reverted) echo "$c" ;;
    owner-decision) case "$det" in OQ-[0-9]*) echo "$c" ;; *) echo unclassed ;; esac ;;
    spec-only) case "$det" in 'first stage'|ticket) echo "$c" ;; *) echo unclassed ;; esac ;;   # v0.26.10.9 (R3)
    sign-off) signoff "$det" ;;
    *) echo unclassed ;;
  esac
}
# signoff <detail>: `sign-off` for <who> · <record> · <gate>, `signed-off` with ` · signed <YYYY-MM-DD>` after it, else
# `unclassed`; the parts split at " · ", each non-empty
signoff() {
  _r=$1; _k=0
  while [ -n "$_r" ]; do
    case "$_r" in *' · '*) _f=${_r%%' · '*}; _r=${_r#*' · '} ;; *) _f=$_r; _r='' ;; esac
    _k=$((_k + 1))
    case "$_k:$_f" in
      [12]:*[![:space:]]*) ;;
      '3:stage '[0-9]*) case "${_f#stage }" in *[!0-9]*) echo unclassed; return 0 ;; esac ;;
      '3:/vid deploy gate '[123]) ;;
      '4:signed '[0-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]) ;;
      *) echo unclassed; return 0 ;;
    esac
  done
  case $_k in 3) echo sign-off ;; 4) echo signed-off ;; *) echo unclassed ;; esac
}

# signoffs [<file>] (docs/specs/R12-SMALL-SPEC.md, P8-4): each ROW row of <file> (INVENTORY.md when none is named) whose evidence a named person
# signs, by owed_class and signoff above: `<row> TAB <who> TAB <record> TAB <gate> TAB <signed|unsigned>` a line, in the block's order;
# read-only, exit 0, nothing when no row is one. One out of its form is not listed: the commit court refuses it. It needs no repository
if [ "${1:-}" = signoffs ]; then
  SOF=${2:-INVENTORY.md}; [ -f "$SOF" ] || exit 0
  if [ -f "$(dirname "$0")/eol.sh" ]; then sh "$(dirname "$0")/eol.sh" file "$SOF" || exit 1; fi
  SOL=$(sed -n '/^```vid-inventory/,/^```$/p' "$SOF" | awk -F'|' '/^[ \t]*ROW-/ { k = $1; f = $8; gsub(/^[ \t]+|[ \t]+$/, "", k); gsub(/^[ \t]+|[ \t]+$/, "", f); gsub(/\t/, " ", f); if (tolower(f) ~ /^owed:[ ]*sign-off/) print k "\t" f }')
  for _so in $SOL; do _sf=${_so#*"$(printf '\t')"}; c=$(owed_class "$_sf"); case $c in sign-off) _st=unsigned ;; signed-off) _st=signed ;; *) continue ;; esac
    owed_class "$_sf" > /dev/null; _rs=${det#*' · '}; _gt=${_rs#*' · '}   # det: the field's parts, after its class
    printf '%s\t%s\t%s\t%s\t%s\n' "${_so%%"$(printf '\t')"*}" "${det%%' · '*}" "${_rs%%' · '*}" "${_gt%%' · '*}" "$_st"; done
  exit 0
fi

# 0.26.10.29.4 (phase 3 R2): cites — the inventory lines that depend on the ids named, read-only, exit 0, no repository
# needed: init has no committed INVENTORY.md for impact to compare with. A line depends on an id by cites()'s reading in
# impact (a ROW's derived-from, protects:, origin:) or, for an exception or suppression, by the RULE-NNN its census-class
# field (the 4th) names. Every line printed adds its own id, and the reading repeats until nothing new is added, so a
# probe protecting a rule derived from the amended item is listed too. Prints the lines verbatim, in the block's order;
# silent when none depends.
if [ "${1:-}" = cites ]; then
  shift
  [ $# -gt 0 ] || { echo 'ViD inventory cites: usage — sh checks/inventory.sh cites <id> …' >&2; exit 2; }
  [ -f INVENTORY.md ] || exit 0
  if [ -f "$(dirname "$0")/eol.sh" ]; then sh "$(dirname "$0")/eol.sh" file INVENTORY.md || exit 1; fi
  CIDS=$(printf '%s ' "$@" | tr ',\t' '  ')   # the ids, one space between (IFS is a newline here)
  sed -n '/^```vid-inventory/,/^```$/p' INVENTORY.md | sed '1d;$d' | awk -F'|' -v IDS="$CIDS" '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function key(l,   a, k) { split(l, a, "|"); k = trim(a[1]); return (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? trim(a[2]) : k }
    function cites(l,   a, n, i, k, o, x) { n = split(l, a, "|"); k = trim(a[1]); o = ""
      if (k ~ /^ROW-[0-9]+$/) o = trim(a[7])
      if (k ~ /^(exception|suppression)$/) { x = trim(a[4]); if (x ~ /^RULE-[0-9]+$/) o = o " " x }
      for (i = 3; i <= n; i++) { x = trim(a[i]); if (x ~ /^(protects|origin):/) { sub(/^[a-z]+:[ \t]*/, "", x); o = o " " x } }
      gsub(/,/, " ", o); return o }
    /^[ \t]*(#|$|grammar:)/ { next }
    { L[++n] = $0; K[n] = key($0); C[n] = cites($0) }
    END { m = split(IDS, a, " "); for (i = 1; i <= m; i++) if (a[i] != "") S[a[i]] = 1
      do { more = 0
        for (i = 1; i <= n; i++) { if (P[i]) continue; m = split(C[i], b, " ")
          for (j = 1; j <= m; j++) if (b[j] in S) { P[i] = 1; if (K[i] != "" && !(K[i] in S)) { S[K[i]] = 1; more = 1 } break } }
      } while (more)
      for (i = 1; i <= n; i++) if (P[i]) print L[i] }'
  exit 0
fi

# notes: every note of NOTES.md has its end (skills/vid-criteria). A note is a line `N-<n> | <REQ-/INV- id, or -> | <the idea> | end: <ends, or
# owed>`, its ends separated by commas: `ROW-12 (2)` (a numbered failure), `ROW-12 [3]` (a case of its `cases:`), `HOS-4`, `RULE-7` or another id of
# INVENTORY.md, `A-031` (an answer of PRD.md), `OQ-5` or `Q12` (a question of PRD.md or RUN-STATE, open or answered), words of GRADING-CHECKLIST.md, or `none: <why>`.
# Read-only, from the working tree. With no NOTES.md nothing is asked: silent, exit 0. Printed:
#   GAP  N-4 (REQ-2) — …   an end missing, or one with no words after `none:`; `owed` when a line of INVENTORY.md at HEAD comes from its item (ratified);
#                          an end that is not there, named as dangling: a row retired, a failure or a case number gone, a question never asked
#   OWED  N-5 (REQ-3) — …  `owed` when only the working tree's INVENTORY.md has a row from its item: to repair before the sitting
#   NOTE  N-6 (REQ-4) — …  never a GAP: a question it ends on is answered (the owner answers at any moment): its end comes with the next change of its item
#   NOTE  ROW-7 — …        never a GAP: a `cases:` list that skips a number; a fail-if cut off (its last word or, and, a comma, or a number)
#   notes: <n> read, gaps=<g> owed=<o>
# A note whose item has no row yet, or that has no item, is asked for no end, only that the ends it names are there. Exit 1 on a GAP, else 0
# Under PRD.md's `detail:` (docs/specs/SPEC-DETAIL-SPEC.md, R1 to R3; none, all is as above) a line is `N-<n> | <REQ-/INV- id> | <situation> ->
# <result>, or <way to break> | score: <harm>/<the second reader's harm>[, owner][, <n> a year | once][, guess] | end: …`: a harm is serious, annoying or
# small, the higher of the two counts, and an annoying one says how often. What its item's mode asks of it is worked out here: a test in cautious always,
# in normal when it is serious, the owner's, or annoying and frequent (once a year, `once`, or 1,000 times a week over all `users:`); words, for a
# case, where it asks for a test, in normal not where a good builder does it anyway (`guess`). Its ends then also are the item's own id (it has words
# there), `none: left out, <why>`, `<ROW>, none: repeats [n]` (normal alone) and `none: superseded by A-NNN`; an idea that is no case of this product has no
# score and ends `none: <why>` (a NOTE). GAP besides: no score, one harm alone, words or a test the mode asks for that no end names, a line left out that
# the mode asks for, a line of HEAD's NOTES.md that is gone. The last line gains `no-words=<w> left-out=<l>`, by the scores.
# A serious line goes without a test only with `risk accepted A-NNN (test | protection | both)` beside its other ends (R9): a GAP unless that answer is the
# owner's own (`human`, no `delegated: yes`), its Q: names this line's id and no other, and no second line and no second withdrawn failure rests on it.
# A row that is a known limit (`limit: A-NNN`, its own field or PLAN.md's class line) is no test of a serious line, and `none: superseded by` one needs the owner's own answer.
# `notes --whole` judges, where the inventory is finished, the lines of an item with no row there too (one of phase: later aside). `notes --risks` prints each such acceptance, `N-<n> | <id> | <case> | A-NNN (<what>)`; none
# of them is one of `--left-out`. A serious line that an answer replaces by withdrawing a failure is such a risk and says so, `none: superseded by A-NNN, risk accepted A-NNN (both)`. `notes --needs | --blind | --cases | --no-words | --left-out | --risks [<REQ-/INV- id> …]` prints lines alone, exit 0: what each needs; each without score and end
# (the second reader); each case's situation without its result (the case reader); each case without words, and each left out, with its result and no end
# `notes --ask requirements|tests` and `notes --asked <which> [<ids with nothing new>]`: "How could this still be broken?", put to every requirement (readings.sh, its comment on ask).
# `notes --faults [<ROW-/HOS- id> …]` (R8): what each case of a merged row was before the merge, a test of its own, `<row> [<n>] | N-<n> | serious | protected | other`,
# with `, control` for the row's control: a planted fault is chosen on these lines, one for each serious or protected (its item or one its row derives from is T0, or its row is an attack or named by one), then
# grouped by row. Only a line that ends at a numbered case is one, never a known limit; without `detail:` nothing is printed
# A line is a test as it was thought of; `with N-<n>` among its ends says that it was a case of the test of that line. One case stands for each former test in a row,
# the first serious one that is no control, else the first protected, else a control; its others read `other`, and each says the line that began the test. In an attack row each way in was a test of its own. `-<row>[<n>]` among the ids: a case
# nobody will show (given up, or left to a deploy), so another of its test stands for it
if [ "${1:-}" = notes ]; then
  case ${2:-} in --ask|--asked) VIEW=${2#--}; shift 2; exec sh "$(dirname "$0")/readings.sh" "$VIEW" "$@" ;; esac   # the question put to every requirement
  VIEW=''; ALL=''; case ${2:-} in '') ;; --whole) ALL=1 ;; --needs|--blind|--cases|--no-words|--left-out|--risks|--faults) VIEW=${2#--} ;; *) echo "ViD notes: unknown word '$2' — --whole | --needs | --blind | --cases | --no-words | --left-out | --risks | --faults." >&2; exit 2 ;; esac
  VIDS=''; if [ -n "$VIEW" ]; then shift 2; for _a in "$@"; do VIDS="$VIDS $_a"; done; fi
  # under detail: no line of the list disappears: HEAD's lines (=N=), and, committed away since, every line that ever had a score (=S=)
  NWAS=''; if [ -z "$VIEW" ] && [ -f PRD.md ] && awk '/^## /{exit} /^detail:/{f = 1} END{exit !f}' PRD.md; then
    NWAS=$( { git show HEAD:./NOTES.md 2> /dev/null || true; } | sed 's/^[ \t]*/=N= /'; { git log --format= -p -- NOTES.md 2> /dev/null || true; } | sed -n '/^+[ \t]*N-[0-9].*|[ \t]*score:/s/^+/=S= /p'); fi
  [ -f NOTES.md ] || case $NWAS in *'= N-'*) ;; *) exit 0 ;; esac
  if [ -f "$(dirname "$0")/eol.sh" ]; then sh "$(dirname "$0")/eol.sh" file $([ ! -f NOTES.md ] || echo NOTES.md) INVENTORY.md PRD.md || exit 1; fi
  { git show HEAD:./INVENTORY.md 2> /dev/null || true; printf '%s\n' "$NWAS"; } | awk -v VIEW="$VIEW" -v VIDS="$VIDS" -v ALL="$ALL" '
    function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    # id, its items: of one line of the rows block, as cites() above reads them, the items alone
    function rid(l,   a, k) { split(l, a, "|"); k = tr(a[1]); return (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? tr(a[2]) : k }
    function items(l,   a, n, i, x, o) { n = split(l, a, "|"); o = (tr(a[1]) ~ /^ROW-/) ? a[7] : ""
      for (i = 3; i <= n; i++) { x = tr(a[i]); if (x ~ /^(protects|origin):/) o = o " " x } gsub(/[,:]/, " ", o); return o }
    function mark(l, A,   a, n, i) { n = split(items(l), a, " "); for (i = 1; i <= n; i++) if (a[i] ~ /^(REQ|INV)-/) A[a[i]] = 1 }
    function lab(l, nm,   a, n, i, x) { n = split(l, a, "|"); for (i = 3; i <= n; i++) { x = tr(a[i]); if (index(x, nm ":") == 1) return tr(substr(x, length(nm) + 2)) } return "" }
    # fi: the fail-if of a row, what follows its "fails if"; a line of another kind, the whole line
    function fi(l,   a, n, o) { n = split(l, a, "|"); if (tr(a[1]) !~ /^ROW-/) return " " l; o = tr(a[6]); return match(tolower(o), /fails if /) ? substr(o, RSTART + 8) : "" }
    function gap(m) { print "GAP  " w " — " m; ng++ }
    # score <text>: HARM the higher of the two, OWN, FREQ, GUESS; "" when it is one, else what is wrong with it
    function score(s,   a, n, i, x, h, o) { HARM = ""; OWN = FREQ = GUESS = often = 0; n = split(s, a, ","); x = tr(a[1])
      if (split(x, h, "/") != 2 || !(tr(h[1]) in RANK) || !(tr(h[2]) in RANK)) return (x in RANK) ? "its harm is scored once: the second reader scores it too, <harm>/<harm>" : "its score begins with no harm: serious, annoying or small, twice, <harm>/<the second reader" "\047" "s>"
      HARM = RANK[tr(h[1])] > RANK[tr(h[2])] ? tr(h[1]) : tr(h[2])
      for (i = 2; i <= n; i++) { x = tr(a[i]); if (x == "owner") OWN = 1; else if (x == "guess") GUESS = 1; else if (x == "once") often = FREQ = 1
        else if (x ~ /^[0-9]+([.][0-9]+)? a year$/) { often = 1; o = x + 0; if (o >= 1 || o * USERS / 52 >= 1000) FREQ = 1 } else return "its score holds \"" x "\": owner, <n> a year, once or guess" }
      return HARM == "annoying" && !often ? "it is annoying and does not say how often: <n> a year for a typical user, or once" : "" }
    function mode(it) { return (it in DM) ? DM[it] : DET }
    # needs: NT a test, NW words, by the score read last
    function needs(it, c) { NT = mode(it) == "cautious" || HARM == "serious" || OWN || (HARM == "annoying" && FREQ); NW = c && NT && (mode(it) == "cautious" || !GUESS) }
    function why() { return HARM == "serious" ? "it is serious" : OWN ? "it is the owner" "\047" "s" : mode(it) == "cautious" ? "cautious leaves nothing out" : "it is annoying and frequent" }
    # line <l>: IT its item, TX its words, SC its score, E its ends, HE whether it has them
    function line(l,   a, r, i, f, p) { split(l, a, "|"); IT = tr(a[2]); SC = E = TX = ""; HE = p = 0
      for (r = l; (i = index(r, "|")) > 0; ) { r = substr(r, i + 1); f = tr(r); p++; if (f ~ /^end:/) { E = tr(substr(f, 5)); HE = 1 } else if (f ~ /^score:/) { SC = f; sub(/[ \t]*[|].*/, "", SC); SC = tr(substr(SC, 7)) } else if (p == 2) TX = f }
      sub(/[ \t]*[|][ \t]*(score|end):.*/, "", TX); if (TX ~ /^(score|end):/) TX = ""
      RA = RW = WI = ""; if (DET != "" && E ~ /with[ \t]+N-[0-9]/) E = pair(E); if (DET != "" && match(E, /[ \t,]*risk accepted[ \t]+A-[0-9]+[ \t]*\((test|protection|both)\)/)) { RA = substr(E, RSTART, RLENGTH); E = substr(E, 1, RSTART - 1) substr(E, RSTART + RLENGTH); sub(/^[ \t]*,[ \t]*/, "", E)
        RW = RA; sub(/^.*\(/, "", RW); sub(/\)$/, "", RW); sub(/^.*accepted[ \t]+/, "", RA); sub(/[ \t(].*/, "", RA) } }
    # pair <ends>: WI, the line whose test this one was a case of (`with N-<n>`), the other ends given back
    function pair(e,   i, x, o) { o = ""; while (e != "") { if (e ~ /^(none|owed)([ \t:.,;]|$)/) return o (o == "" ? "" : ", ") e; i = index(e, ","); x = i ? tr(substr(e, 1, i - 1)) : e; e = i ? tr(substr(e, i + 1)) : ""
        if (x ~ /^with[ \t]+N-[0-9]+$/) { WI = x; sub(/^with[ \t]+/, "", WI) } else if (x != "") o = o (o == "" ? "" : ", ") x } return o }
    # own <answer>: "" when it is an own answer of the owner, else what it is
    function own(a) { return !(a in AK) ? "is no answer of PRD.md" : AK[a] != "human" ? "is " AK[a] ", not the owner" "\047" "s" : AD[a] != "" ? "was given under a delegation" : "" }
    # risk: the acceptance of this line, once its score is read
    function risk(   q, x, me, m) { me = w; sub(/ .*/, "", me); if (HARM != "serious") { print "NOTE  " w " — it is not serious: the owner need not accept a risk"; return }
      if ((m = own(RA)) != "") { gap("risk accepted " RA ": it " m ": a serious risk is accepted by the owner" "\047" "s own answer alone"); return }
      q = AQ[RA]; x = 0; m = 0; while (match(q, /N-[0-9]+/)) { if (substr(q, RSTART, RLENGTH) == me) x = 1; else m = 1; q = substr(q, RSTART + RLENGTH) }
      if (!x || m) gap("risk accepted " RA ": its Q: " (x ? "names another line too" : "does not name " me) " — one question for one risk, in its Q: (" me ")")
      if (RU[RA]++) gap("risk accepted " RA ": another line rests on the same answer — one answer never accepts two risks"); if (SU[RA]) gap("risk accepted " RA ": another serious line is replaced by the same answer — one answer never settles two risks"); if (WC[RA] > 1) gap("risk accepted " RA ": the same answer withdraws " WC[RA] " failures — a serious risk is a question of its own") }
    # marks: what the ends say, by the mode: OWNID words in its item, TEST a row or a checklist line, WAIT an open question, MARK the kind of `none:`, MW its words, LROW the row before it
    function marks(e,   i, x, id, z) { OWNID = TEST = WAIT = LIMIT = 0; MARK = MW = LROW = ""
      while (e != "") { if (e ~ /^none([ \t:.]|$)/) { sub(/^none[ \t]*:?[ \t.]*/, "", e); MW = e
          MARK = e ~ /^left out([ \t,.;:]|$)/ ? "left" : e ~ /^repeats([ \t]|$)/ ? "repeats" : e ~ /^superseded([ \t]|$)/ ? "superseded" : "other"; return }
        i = index(e, ","); x = i ? tr(substr(e, 1, i - 1)) : e; e = i ? tr(substr(e, i + 1)) : ""; if (x == "") continue; id = x; sub(/[ \t(\[].*/, "", id)
        if (x == IT) OWNID = 1; else if (id in L) { if (tr(substr(L[id], 1, index(L[id], "|") - 1)) !~ /^(difference|exception|suppression|seam)$/) { if (HARM == "serious" && limited(id, substr(x, length(id) + 1))) LIMIT = 1; else TEST = 1 } LROW = id } else if (x in OPEN) WAIT = 1; else if (x !~ /^(A|REQ|INV|O?Q)-?[0-9]+$/ && index(CK, x)) TEST = 1 } }
    # judged: one line under a mode, once its ends are read
    function judged(ask,   m, c, x, owed) { c = index(TX, " -> ") > 0; owed = E == "" || E ~ /^owed([ \t,.;]|$)/; HARM = ""; if (SC != "") score(SC); marks(owed ? "" : E); if (E ~ /risk accepted/) gap("risk accepted: risk accepted A-<n> (test | protection | both)")
      if (SC == "") { if (MARK == "other") print "NOTE  " w " — no score: it says that this is no case of this product (" MW ")"; else if (MARK != "superseded" && (ask || !owed)) gap("it has no score: score: <harm>/<the second reader" "\047" "s harm>, …"); if (MARK != "superseded") return }
      else if ((m = score(SC)) != "") { if (ask || !owed) gap(m); return }
      if (SC != "") { needs(IT, c); if (c && !NW) nw++; if (!NT) lo++; if (RA != "") { risk(); if (HARM == "serious" && RW != "protection") NT = 0 } }
      if (owed) return
      if (MARK == "superseded") { x = MW; sub(/^superseded[ \t]*(by)?[ \t]*/, "", x); sub(/[ \t.,;(].*/, "", x); if (!(x in ANS)) gap("none: superseded by names no answer of PRD.md: none: superseded by A-<n>"); else if (HARM == "serious" && (m = own(x)) != "") gap("none: superseded by " x ", which " m ": a serious case goes only by the owner" "\047" "s own answer"); else if (HARM == "serious" && RA != x && ++SU[x] && RU[x]) gap("none: superseded by " x ", which accepts the risk of another line: one answer never settles two risks"); else if (HARM == "serious" && WC[x] && RA != x) gap("none: superseded by " x ", which withdraws a failure: a serious case goes so only as a risk accepted, none: superseded by " x ", risk accepted " x " (both), by a question of its own"); return }
      if (MARK == "repeats") { x = MW; sub(/^repeats[ \t]*/, "", x); if (!match(x, /^\[[0-9]+\]/)) x = ""; else x = substr(x, 1, RLENGTH)
        if (mode(IT) == "cautious") gap("none: repeats, and its item is cautious: every variant stays"); else if (HARM == "serious" || OWN) gap("none: repeats, and " why() ": such a variant stays")
        else if (x == "" || LROW == "") gap("none: repeats names no case: <ROW>, none: repeats [<n>]"); else if (!index(" " lab(L[LROW], "cases"), " " x " ")) gap("dangling: " LROW " has no case " x); return }
      if (MARK == "left") { x = MW; sub(/^left out[ \t,.;:]*/, "", x); if (x == "") gap("left out without its reason: none: left out, <why>"); else if (NT) gap("left out, and its mode asks for its test: " why()); return }
      if (MARK == "other") { gap(NT ? "it ends none: and its mode asks for its test: " why() : "what the mode leaves out ends none: left out, <why>"); return }
      if (WAIT) return
      if (NT && ask && !TEST && LIMIT) { gap("its row is a known limit, so nothing tests it, and it is serious: risk accepted A-<n> (test), by an answer to a question of its own"); return }
      if (!NT && ask && !TEST && !(c && OWNID) && RA == "") gap("what the mode leaves out ends none: left out, <why>")
      if (NT && ask && !TEST) gap("no end is a test, and its mode asks for one: " why())
      if (NW && !OWNID) gap("its mode gives it words, and no end is " IT ", its requirement" "\047" "s own id: it has words there") }
    # view: one line of a reading that prints and judges nothing
    function view(l,   k, t, c, i) { t = TX; k = l; sub(/[|].*/, "", k); k = tr(k) " | " IT; i = index(t, " -> "); c = i > 0; if (VIEW == "blind") { print k " | " t; return } HARM = ""; if (SC != "") score(SC); if (VIEW == "risks") { if (RA != "") print k " | " t " | " RA " (" RW ")"; return } marks(E ~ /^owed([ \t,.;]|$)/ ? "" : E)
      if (VIEW == "needs") { if (SC == "") print k " | no score"; else if ((i = score(SC)) != "") print k " | " i; else { needs(IT, c); print k " | " HARM " | " (NW ? "words, test" : NT ? "test" : "nothing") } return }
      if (MARK == "superseded") return; if (VIEW == "cases") { if (c) print k " | " tr(substr(t, 1, i - 1)) } else if (VIEW == "left-out") { if (DET != "" && MARK == "left" && RA == "") print k " | " t } else if (c && !OWNID && MARK != "repeats") { NW = 0; if (SC != "" && score(SC) == "") needs(IT, c); if (!NW) print k " | " t } }
    # faults: the numbered cases this line ends at, each with what asks a fault of its own for it, kept (FL) with its former test (FG), the best of it so far (FB)
    function faults(k,   e, i, x, id, z, c, t, h, g, v, q) { if (DET == "") return; e = E; h = ""; if (SC != "" && score(SC) == "") h = HARM
      while (e != "" && e !~ /^(none|owed)([ \t:,.;]|$)/) { i = index(e, ","); x = i ? tr(substr(e, 1, i - 1)) : e; e = i ? tr(substr(e, i + 1)) : ""; id = x; sub(/[ \t(\[].*/, "", id); if (!(id in L) || (NV && !(id in ONLY))) continue
        z = substr(x, length(id) + 1); while (match(z, /\[[0-9]+\]/)) { c = substr(z, RSTART, RLENGTH); z = substr(z, RSTART + RLENGTH); if (limited(id, c)) continue; t = lab(L[id], "cases"); i = index(" " t, " " c " "); t = i ? tr(substr(t, i + length(c))) : ""
          g = id SUBSEP (WI != "" ? WI : k); if (WI == "" && (g SUBSEP k) in FA && L[id] ~ /^[ \t]*hostility[ \t]*[|]/) g = g SUBSEP c; else FA[g SUBSEP k] = 1
          v = h == "serious" ? "serious" : ((IT in TZ) || guards(id)) ? "protected" : "other"; t = (t ~ /^control:/); FL[++nf] = id " " c " | " (WI != "" ? WI : k); FK[nf] = v; FC[nf] = t; FG[nf] = g
          q = v == "other" ? 0 : (t ? 0 : 2) + (v == "serious" ? 2 : 1); if (q > FQ[g] + 0) { FQ[g] = q; FB[g] = nf } } } }
    function faulted(  i) { for (i = 1; i <= nf; i++) print FL[i] " | " (FB[FG[i]] == i ? FK[i] : "other") (FC[i] ? ", control" : "") }
    # guards <row>: it is protected as `protected` above reads it: an attack row, a row an attack row names, or one that derives from a T0 item
    function guards(id,   a, n, i, l) { l = L[id]; if (l ~ /^[ \t]*hostility[ \t]*[|]/) return 1; if (!PWR) { PWR = 1; for (i in L) if (L[i] ~ /^[ \t]*hostility[ \t]*[|]/) PW = PW " " lab(L[i], "protects") " "; gsub(/,/, " ", PW) }
      if (index(PW, " " id " ")) return 1; split(l, a, "|"); l = a[7]; n = split(l, a, /[ ,\t]+/); for (i = 1; i <= n; i++) if (a[i] in TZ) return 1; return 0 }
    # limited <row> <what follows its id in an end>: the row, or that failure or that case of it, is a known limit
    function limited(id, z) { if (id in LM) return 1; while (match(z, /[(\[][0-9]+[)\]]/)) { if ((id substr(z, RSTART, RLENGTH)) in LM) return 1; z = substr(z, RSTART + RLENGTH) } return 0 }
    # lim <row> <its limit: A-NNN, with (n) or [n] a failure or case alone>
    function lim(k, x) { sub(/^A-[0-9]+[ \t]*/, "", x); gsub(/[ \t]/, "", x); if (x !~ /^[(\[]/) LM[k] = 1; while (match(x, /^[(\[][0-9]+[)\]]/)) { LM[k substr(x, 1, RLENGTH)] = 1; x = substr(x, RLENGTH + 1) } }
    # there <end>: "" when it is there, else what is missing
    function there(e,   id, r, x, k) { id = e; if (DET != "" && e ~ /^(REQ|INV)-[0-9A-Za-z]+$/) return e != IT ? e " is another requirement" "\047" "s id: a case is a line of the requirement that holds its words" : (e in ITEM) ? "" : e " is no item of PRD.md"; sub(/[ \t(\[].*/, "", id); r = substr(e, length(id) + 1)
      if (id in L) { while (match(r, /^[ \t]*[(\[][0-9]+[)\]]/)) { x = tr(substr(r, 1, RLENGTH)); r = substr(r, RLENGTH + 1)
            if (substr(x, 1, 1) == "(") { if (!index(fi(L[id]), " " x " ")) return id " has no failure " x }
            else if (!index(" " lab(L[id], "cases"), " " x " ")) return id " has no case " x }
          return tr(r) == "" ? "" : "\"" e "\" is no end: after " id " comes (<n>), a failure, or [<n>], a case" }
      if (e ~ /^(ROW|HOS|RULE|DIF|EXC|SUP|SEAM)-[0-9A-Za-z]+([ \t(\[]|$)/) return id " is no row of INVENTORY.md (retired, or never written)"
      if (e ~ /^A-[0-9]+$/) return (e in ANS) ? "" : e " is no answer of PRD.md"
      if (e ~ /^O?Q-?[0-9]+$/ && !(e in OPEN) && ((e in DONE) || (e ~ /^Q[0-9]/ && substr(e, 2) + 0 > 0 && substr(e, 2) + 0 < NQ))) { print "NOTE  " w " — its question " e " is answered: give it its end with the next change that touches its item"; return "" }
      if (e ~ /^OQ-[0-9]+$/) return (e in OPEN) ? "" : e " is no open question of PRD.md"
      if (e ~ /^Q[0-9]+$/) return (e in OPEN) ? "" : e " is no open question of RUN-STATE"
      return index(CK, e) ? "" : "\"" e "\" is no row, answer, open question or line of GRADING-CHECKLIST.md" }
    BEGIN {
      while ((getline l < "INVENTORY.md") > 0) { if (l ~ /^```vid-inventory/) { b = 1; continue } if (b && l ~ /^```/) b = 0
        if (!b || l !~ /\|/) continue; k = rid(l); if (k == "") continue; if (!(k in L)) { L[k] = l; O[++no] = k } mark(l, TREE) }
      RANK["small"] = 1; RANK["annoying"] = 2; RANK["serious"] = 3; USERS = 1000
      while ((getline l < "PRD.md") > 0) { if (l ~ /^```/) led = l ~ /^```vid-prd-answers[ \t]*$/; if (l ~ /^## /) hd = 1; if (!hd && l ~ /^detail:/) { DET = tr(substr(l, 8)); continue } if (!hd && l ~ /^users:/) { x = tr(substr(l, 7)); gsub(/,/, "", x); if (x + 0 > 0) USERS = x + 0; continue }
        if (match(l, /^[ \t]*(REQ|INV)-[0-9A-Za-z]+([ \t]+AMENDED)?[ \t]*\|/)) { x = tr(l); sub(/[ \t|].*/, "", x); ITEM[x] = 1; split(l, a, "|"); if (tr(a[3]) == "T0") TZ[x] = 1; else delete TZ[x]; if (lab(l, "phase") ~ /^later/) LATER[x] = 1; else delete LATER[x]; k = lab(l, "detail"); sub(/[ \t].*/, "", k); if (k == "normal" || k == "cautious") DM[x] = k; else delete DM[x]; k = lab(l, "arms"); while (match(k, /withdrawn[ \t]+A-[0-9]+/)) { x = substr(k, RSTART, RLENGTH); sub(/^withdrawn[ \t]+/, "", x); WC[x]++; k = substr(k, RSTART + RLENGTH) } continue }
        if (match(l, /^[ \t]*A-[0-9]+([ \t]+AMENDED)?[ \t]*\|/)) { x = tr(l); sub(/[ \t|].*/, "", x); ANS[x] = 1; if (led) { split(l, a, "|"); AK[x] = tr(a[2]); AQ[x] = lab(l, "Q"); AD[x] = lab(l, "delegated") } }
        else if (l ~ /^VID-QUESTION: \(OQ-[0-9]+\)/) { x = substr(l, 16); sub(/\).*/, "", x); OPEN[x] = 1 }
        else if (l ~ /^RESOLVED: \(OQ-[0-9]+\)/) { x = substr(l, 12); sub(/\).*/, "", x); DONE[x] = 1 } }
      # asked before: every number under the next one the run record names, and those of the queue
      while ((getline l < ".vid/decide/queue/ids") > 0) { split(l, a, "\t"); DONE[a[2]] = 1 }
      while ((getline l < ".vid/RUN-STATE.md") > 0) { if (match(l, /^- Q[0-9]+[ \t]/)) OPEN[tr(substr(l, 3, RLENGTH - 2))] = 1; else if (l ~ /^questions:.* next Q[0-9]+/) { x = l; sub(/.* next Q/, "", x); NQ = x + 0 } }
      for (k in L) { x = lab(L[k], "limit"); if (x ~ /^A-[0-9]+/) lim(k, x) }
      while ((getline l < "PLAN.md") > 0) if (match(l, /^[ \t]*(ROW|HOS|RULE)-[0-9A-Za-z]+[ \t]*[|](.*[|])?[ \t]*limit:/)) { x = tr(l); sub(/[ \t|].*/, "", x); if (lab("|" l, "limit") ~ /^A-[0-9]+/) lim(x, lab("|" l, "limit")) }
      while ((getline l < "GRADING-CHECKLIST.md") > 0) CK = CK " " tr(l) }
    /^=[NS]= / { if ($0 ~ /^=[NS]= [ \t]*N-[0-9]+[ \t]*\|/) { l = k = tr(substr($0, 5)); sub(/[ \t|].*/, "", l); if (!(l in GONE)) { GONE[l] = 1; WAS[++nwas] = l } if (/^=N=/) { line(k); if (SC != "") WTX[l] = TX } } next }
    /^```vid-inventory/ { hb = 1; next } hb && /^```/ { hb = 0 } hb && /\|/ { mark($0, HEAD) }
    END {
      if (VIEW != "") { m = split(VIDS, a, " "); NV = 0; for (i = 1; i <= m; i++) if (a[i] ~ /^-/) LM[substr(a[i], 2)] = 1; else { ONLY[a[i]] = 1; NV++ }
        while ((getline l < "NOTES.md") > 0) if (l ~ /^[ \t]*N-[0-9]+[ \t]*\|/) { line(l); if (VIEW == "faults") { k = l; sub(/[|].*/, "", k); faults(tr(k)) } else if (!m || (IT in ONLY)) view(l) } faulted(); exit 0 }
      while ((getline l < "NOTES.md") > 0) { if (l !~ /^[ \t]*N-[0-9]+[ \t]*\|/) continue; nn++; line(l)
        split(l, a, "|"); it = tr(a[2]); w = tr(a[1]) " (" it ")"; e = ""; has = 0
        for (r = l; (i = index(r, "|")) > 0; ) { r = substr(r, i + 1); if (tr(r) ~ /^end:/) { e = tr(r); e = tr(substr(e, 5)); has = 1 } }
        k = l; sub(/[|].*/, "", k); k = tr(k); IS[k] = 1; if (DET != "" && (k in WTX) && WTX[k] != TX) print "NOTE  " w " — its words are others than at HEAD: a number is never used again for another idea"; if (RA != "" || WI != "") e = E; if (WI != "") { WT[k] = WI; WN[++nwt] = k; WW[k] = w } asked = (it in TREE) || (it in HEAD) || (ALL != "" && (it in ITEM) && !(it in LATER)); if (DET != "" && it != "-") judged(asked); if (!has || e == "") { if (asked) gap("it has no end: name the row, the case, the answer or the question that holds it, or none: <why>"); continue }
        if (e ~ /^owed([ \t,.;]|$)/) { if (it in HEAD) gap("its end is owed, and INVENTORY.md is ratified for " it)
          else if (ALL != "" && asked) gap("its end is owed, and the inventory is finished")
          else if (it in TREE) { print "OWED  " w " — its end is owed: give it before the sitting"; od++ } continue }
        while (e != "") { if (e ~ /^none([ \t:.]|$)/) { sub(/^none[ \t]*:?[ \t.]*/, "", e); if (e == "") gap("none: has no words: say why"); break }
          i = index(e, ","); x = i ? tr(substr(e, 1, i - 1)) : e; e = i ? tr(substr(e, i + 1)) : ""; if (x != "" && (m = there(x)) != "") gap("dangling: " m) } }
      for (i = 1; i <= nwt; i++) { w = WW[WN[i]]; x = WT[WN[i]]; if (!(x in IS) || (x in WT)) gap("with " x ": " ((x in IS) ? "that line was a case of another" "\047" "s test itself" : "no line of the list") " — name the first line of the test it was a case of") }
      if (DET != "") for (i = 1; i <= nwas; i++) if (!(WAS[i] in IS)) { w = WAS[i]; gap("it is gone: NOTES.md held it, and no line of the list disappears") }
      for (k = 1; k <= no; k++) { l = L[O[k]]; c = " " lab(l, "cases"); n = 0; t = c; while (match(t, / \[[0-9]+\] /)) { q = substr(t, RSTART + 2, RLENGTH - 4) + 0; t = substr(t, RSTART + RLENGTH - 1)
            if (q != n + 1) { print "NOTE  " O[k] " — its cases skip a number: [" (n + 1) "] is missing"; break } n = q }
        split(l, a, "|"); if (tr(a[1]) !~ /^ROW-/ || tr(a[2]) == "journey") continue; x = fi(l); sub(/[ \t.;]+$/, "", x)
        if (x != "" && (tolower(x) ~ /[ \t](or|and)$/ || x ~ /,$/ || x ~ /\([0-9]+\)$/)) print "NOTE  " O[k] " — its fail-if is cut off: it ends \"" substr(x, length(x) > 40 ? length(x) - 39 : 1) "\"" }
      printf "notes: %d read, gaps=%d owed=%d%s\n", nn, ng, od, (DET != "" ? " no-words=" (nw + 0) " left-out=" (lo + 0) : ""); exit ng ? 1 : 0 }' && exit 0 || exit 1
fi

# Presence-gated: silent when inactive — courts speak only to reject or report.
[ -f INVENTORY.md ] || exit 0
# 0.26.10.29.3 (R9, F53): eol.sh's test on the spec files this court reads, first — a CR LF file is refused, never misread
if [ -f "$(dirname "$0")/eol.sh" ]; then sh "$(dirname "$0")/eol.sh" file INVENTORY.md PRD.md || exit 1; fi
PREFIXES=''
# v0.26.10.26.7 (R5 a, W-6): a ticket-mode spec repository holds no app source, so no placement is read; the other checks run
TMODE=no; grep -q '^mode:[[:space:]]*tickets' .vid/RUN-STATE.md 2>/dev/null && TMODE=yes
if [ "$MODE" != protected ] && [ "$TMODE" = no ]; then
[ -f CLAUDE.md ] || { echo 'ViD inventory: CLAUDE.md missing — failing closed.' >&2; exit 1; }
PREFIXES=$(sed -n '/^```vid-placement/,/^```$/p' CLAUDE.md | sed '1d;$d' | sed 's/[[:space:]]*$//' | grep -v '^$' || true)
[ -n "$PREFIXES" ] || { echo 'ViD inventory: no ```vid-placement block in CLAUDE.md — failing closed.' >&2; exit 1; }
fi

BLOCK=$(sed -n '/^```vid-inventory/,/^```$/p' INVENTORY.md | sed '1d;$d' || true)
GRAMMAR=legacy; G93=no
GL=$(printf '%s\n' "$BLOCK" | grep -v '^[[:space:]]*$' | sed -n 1p | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
case "$GL" in 'grammar: 0.9.2') GRAMMAR=0.9.2 ;; 'grammar: 0.9.3') GRAMMAR=0.9.2; G93=yes ;; esac
# 0.26.10.28.1 (9.1 R5, F2): the court refuses a grammar line it does not know, which it would read as the oldest; a block
# with no grammar: line keeps the oldest reading, and the flags read the line as before
case "$MODE:$GL" in default:'grammar: 0.9.2'|default:'grammar: 0.9.3') ;; default:grammar:*) echo "ViD inventory: refused — '$GL' is no inventory grammar: the known ones are 0.9.2 and 0.9.3 (the newest)." >&2; exit 1 ;; esac
# v0.9.3 (3.13, R17): a --report run under 0.9.3 appends `court
# name=inventory seconds=<s>`; a caller that is itself a court or a reporter
# sets VID_COURT_EVENT=off.
if [ "$G93" = yes ] && [ "$MODE" = report ] && [ "${VID_COURT_EVENT:-on}" != off ]; then
  CT0=$(date +%s)
  trap '_x=$? _c=${BASH_COMMAND-exit}; mkdir -p .vid; printf "court name=inventory seconds=%s at=%s\n" "$(( $(date +%s) - CT0 ))" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> .vid/metrics-events; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "inventory.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
fi
SEAMS=$(printf '%s\n' "$BLOCK" | grep -E '^[[:space:]]*seam[[:space:]]*\|' || true)
ROWS=$(printf '%s\n' "$BLOCK" | grep -E '^[[:space:]]*ROW-' || true)
RULES=$(printf '%s\n' "$BLOCK" | grep -E '^[[:space:]]*rule[[:space:]]*\|' || true)
HOSTS=$(printf '%s\n' "$BLOCK" | grep -E '^[[:space:]]*hostility[[:space:]]*\|' || true)
# field and labeled are pure shell (v0.9.2): the court runs at every commit
# over hundreds of rows, and three processes per field read was the cost.
# Same answers as the cut/sed forms they replace: the n-th '|' field
# trimmed (a row with no '|' is its own first field, as cut reads it); the
# first field opening `<label>:`, its value trimmed, empty when absent.
field() { # $1=row $2=n
  _r=$1; _i=1
  case "$_r" in *'|'*) ;; *) _i=$2 ;; esac
  while [ "$_i" -lt "$2" ]; do
    case "$_r" in *'|'*) _r=${_r#*|} ;; *) _r=''; break ;; esac
    _i=$((_i + 1))
  done
  _r=${_r%%|*}
  _r=${_r#"${_r%%[!	 ]*}"}; _r=${_r%"${_r##*[!	 ]}"}
  printf '%s\n' "$_r"
}
labeled() { # $1=row $2=label — value of a labeled field, empty if absent
  _rest=$1
  while :; do
    case "$_rest" in *'|'*) _f=${_rest%%|*}; _rest=${_rest#*|} ;; *) _f=$_rest; _rest='' ;; esac
    _f=${_f#"${_f%%[!	 ]*}"}
    case "$_f" in "$2:"*)
      _f=${_f#"$2:"}; _f=${_f#"${_f%%[!	 ]*}"}; _f=${_f%"${_f##*[!	 ]}"}
      printf '%s\n' "$_f"; return 0 ;;
    esac
    [ -n "$_rest" ] || return 0
  done
}
# the last field once trailing labeled fields are stripped — the test field
# of a rule or hostility row, whose earlier fields may contain '|'.
lastfield() { printf '%s\n' "$1" | awk -F'|' '{ n=NF; while (n > 3 && $n ~ /^[[:space:]]*(origin|proved-red|paid-at|cases|added):/) n--; print $n }' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'; }
# rule_tier <rule row>: its tier field (2c); is_t0 <tier>: the spellings read as Tier 0
rule_tier() { printf '%s\n' "$1" | awk -F'|' '{ n=NF; while (n > 4 && $n ~ /^[[:space:]]*(origin|proved-red|paid-at|cases|added):/) n--; if (n >= 6) print $(n-1) }' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'; }
is_t0() { case "$1" in 0|T0|t0|tier-0|tier0|Tier-0) return 0 ;; *) return 1 ;; esac; }
# hos_targets: every id a hostility row's protects: names (2c)
hos_targets() { for h in $HOSTS; do labeled "$h" protects; done | tr ' ,' '\n\n' | grep -v '^$' | sort -u || true; }
# t0reqs: the Tier-0 demand items of PRD.md (2d) — the effective set, phase-aware
t0reqs() {
  [ -f PRD.md ] || return 0
  if grep -q '^```vid-prd$' PRD.md; then
    sed -n '/^```vid-prd$/,/^```$/p' PRD.md | grep -v '^```' | grep -v '^[[:space:]]*#' | awk -F'|' '{
      id=$1; gsub(/^[ \t]+|[ \t]+$/,"",id); sub(/[ \t]+AMENDED$/,"",id);
      t=$2; gsub(/^[ \t]+|[ \t]+$/,"",t); tier=$3; gsub(/^[ \t]+|[ \t]+$/,"",tier); ph="pilot";
      for (i=4;i<=NF;i++) { f=$i; gsub(/^[ \t]+|[ \t]+$/,"",f); if (f ~ /^phase:/) { sub(/^phase:[ \t]*/,"",f); ph=f } }
      if (id ~ /^REQ-[0-9]+$/) {
        row[id] = (tier == "T0" && ph == "pilot" && (t == "functional" || t == "nfr" || t == "ux_flow" || t == "data_entity")) ? "y" : "n";
        if (!(id in seen)) { order[++n] = id; seen[id] = 1 }
      }
    } END { for (i = 1; i <= n; i++) if (row[order[i]] == "y") print order[i] }'
  else
    grep -E '^### REQ-[0-9]+( AMENDED)? \(' PRD.md | awk '{
      id=$2; tier=""; if (match($0, /\([^)]*\)/)) tier=substr($0, RSTART+1, RLENGTH-2);
      last[id]=tier; if (!(id in seen)) { order[++n]=id; seen[id]=1 }
    } END { for (i = 1; i <= n; i++) if (last[order[i]] == "T0") print order[i] }'
  fi
}
# prot_reqs <targets>: the REQs a probe protects (2d) — named, carried by a protected rule row's origin:, or a protected ROW row's derived-from or origin:
prot_reqs() {
  printf '%s\n' "$1"
  for p in $1; do
    case "$p" in
      RULE-*)
        prow=$(printf '%s\n' "$RULES" | grep -E "^[[:space:]]*rule[[:space:]]*\|[[:space:]]*$p[[:space:]]*\|" | sed -n 1p || true)
        [ -n "$prow" ] && labeled "$prow" origin | tr ' ,' '\n\n' ;;
      ROW-*)
        prow=$(printf '%s\n' "$ROWS" | grep -E "^[[:space:]]*$p[[:space:]]*\|" | sed -n 1p || true)
        [ -n "$prow" ] && { field "$prow" 7 | tr ' ,' '\n\n'; labeled "$prow" origin | tr ' ,' '\n\n'; } ;;
    esac
  done
}
# t0invs: the Tier-0 invariants of PRD.md's vid-prd block (v0.9.7.3, R11) — the effective set, `later` left out
t0invs() {
  [ -f PRD.md ] && grep -q '^```vid-prd$' PRD.md || return 0
  sed -n '/^```vid-prd$/,/^```$/p' PRD.md | grep -v '^```' | grep -v '^[[:space:]]*#' | awk -F'|' '{
    id=$1; gsub(/^[ \t]+|[ \t]+$/,"",id); sub(/[ \t]+AMENDED$/,"",id); tier=$3; gsub(/^[ \t]+|[ \t]+$/,"",tier); ph="pilot";
    for (i=4;i<=NF;i++) { f=$i; gsub(/^[ \t]+|[ \t]+$/,"",f); if (f ~ /^phase:/) { sub(/^phase:[ \t]*/,"",f); ph=f } }
    if (id ~ /^INV-[0-9]+$/) { row[id] = (tier == "T0" && ph == "pilot") ? "y" : "n"; if (!(id in seen)) { order[++n] = id; seen[id] = 1 } }
  } END { for (i = 1; i <= n; i++) if (row[order[i]] == "y") print order[i] }'
}
# guards (docs/specs/FINISHED-22-SPEC.md): each attack row, `<HOS id> TAB <its test field> TAB <the requirements it protects, by prot_reqs>`; read-only, for coverage.sh
if [ "${1:-}" = guards ]; then
  for h in $HOSTS; do printf '%s\t%s\t %s\n' "$(field "$h" 2)" "$(lastfield "$h")" "$(prot_reqs "$(labeled "$h" protects | tr ' ,' '\n\n' | grep -v '^$' || true)" | grep '^REQ-' | sort -u | tr '\n' ' ')"; done; exit 0
fi
# SPEC-DETAIL-SPEC.md (R8), the attack row of several former tests: numbered, `<n> <words>` of each part of a `[1] …; [2] …` field, nothing of any other;
# unseen, the cases whose fault was never seen red: each `[n]` of its disable:, and each that owes a toggle and has none, with no `[n] <sha>` in its proved-red:; of a row with one toggle, `-` with no stamp
# Both without PRD.md's `detail:` say what they did before: an old project's numbers in these fields are words. HFAULTS, the cases of the attack rows that each owe one; owing
# <row> <its toggles, numbered>: those of a row, none where it was one test and numbers no toggle
DETAIL=''; [ ! -f PRD.md ] || DETAIL=$(awk '/^## /{exit} /^detail:/{print 1; exit}' PRD.md)
HFAULTS=''; case "$DETAIL:$HOSTS" in 1:*cases:*) [ ! -f NOTES.md ] || HFAULTS=$(sh "$0" notes --faults 2> /dev/null | awk '/^HOS-[0-9]+ \[/ && !/ other/ { print $1 " " $2 }' | sort -u) ;; esac
owing() { _ow=$(printf '%s\n' "$HFAULTS" | sed -n "s/^$1 \[\([0-9]*\)\]\$/\1/p"); if [ -n "$2" ] || [ "$(printf '%s\n' "$_ow" | grep -c .)" -gt 1 ]; then printf '%s\n' "$_ow" | grep . || :; fi; }
numbered() { [ -n "$DETAIL" ] || return 0; printf '%s\n' "$1" | awk '{ s = $0; while (match(s, /^[ \t]*\[[0-9]+\][ \t]*/)) { n = substr(s, 1, RLENGTH); gsub(/[^0-9]/, "", n); s = substr(s, RLENGTH + 1); e = match(s, /;[ \t]*\[[0-9]+\]/); v = e ? substr(s, 1, RSTART - 1) : s; s = e ? substr(s, RSTART + 1) : ""; sub(/[ \t;]+$/, "", v); print n " " v } }'; }
unseen() { case "$1" in *proved-red:*) ;; *) echo -; return 0 ;; esac
  _un=$(numbered "$(labeled "$1" disable)"); _uo=$(owing "$(field "$1" 2)" "$_un"); [ -n "$_un" ] || _uo=''; [ -n "$_un$_uo" ] || return 0; _us=$(numbered "$(labeled "$1" proved-red)")
  for _ul in $({ printf '%s\n' "$_un" | sed 's/ .*//'; printf '%s\n' "$_uo"; } | grep . | sort -un); do printf '%s\n' "$_un" | grep -q "^$_ul " && printf '%s\n' "$_us" | grep -q "^${_ul%% *} [^ ]" || printf '[%s] ' "${_ul%% *}"; done | sed 's/ $//'; }
# --- v0.9.7.2 (3.3, R4), narrowed by v0.9.7.3 (3.11, R11): the protected rows and their unpaid hostility obligations ---
if [ "$MODE" = protected ]; then
  PT=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$PT"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "inventory.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
  for r in $ROWS; do printf '%s\t%s\n' "$(field "$r" 1)" "$(field "$r" 7)"; done > "$PT/rows"
  { t0reqs; t0invs; } > "$PT/t0req"
  : > "$PT/hos"; : > "$PT/hreq"; for h in $HOSTS; do
    t=$(lastfield "$h"); paid=no; hid=$(field "$h" 2)
    case "$t" in tests/*) [ -n "$(unseen "$h")" ] || paid=yes ;; esac
    printf '%s\t%s\t%s\n' "$hid" "$(labeled "$h" protects)" "$paid" >> "$PT/hos"
    # the items this probe protects in 2d's meaning: named, or carried by a named rule row's origin: or a named row's derived-from
    prot_reqs "$(labeled "$h" protects | tr ' ,' '\n\n' | grep -v '^$' || true)" | grep -v '^$' | sort -u | while read -r q; do printf '%s\t%s\n' "$hid" "$q"; done >> "$PT/hreq"
  done
  TG=$(hos_targets); prot_reqs "$TG" | grep -v '^$' | sort -u > "$PT/protreqs"
  awk -F'\t' -v pd="$PT" '
    function ids(s, A,   n, k, t) { split("", A); n = split(s, t, /[ ,]+/); for (k = 1; k <= n; k++) if (t[k] != "") A[t[k]] = 1 }
    function prot(r, why) { if (!(r in P)) { P[r] = why; O[++no] = r } else if (index("," P[r] ",", "," why ",") == 0) P[r] = P[r] "," why }
    function owe(r, by) { if (!((r, by) in W)) { W[r, by] = 1; WO[++nw] = r "\t" by } }
    BEGIN {
      while ((getline l < (pd "/rows")) > 0) { split(l, a, "\t"); R[++nr] = a[1]; ISROW[a[1]] = 1; ids(a[2], X); for (q in X) DER[a[1], q] = 1 }
      while ((getline l < (pd "/t0req")) > 0) T0[l] = 1
      while ((getline l < (pd "/protreqs")) > 0) PR[l] = 1
      while ((getline l < (pd "/hos")) > 0) { split(l, a, "\t"); HP[a[1]] = a[2]; HPD[a[1]] = a[3]; HL[++nh] = a[1] }
      # route 1: derived from a Tier-0 requirement or invariant
      for (j = 1; j <= nr; j++) { r = R[j]; for (q in T0) if ((r, q) in DER) prot(r, q) }
      # route 2: a hostility row names it by its ROW id; owed while that probe is unpaid
      for (i = 1; i <= nh; i++) { h = HL[i]; ids(HP[h], X)
        for (t in X) if (t ~ /^ROW-/ && (t in ISROW)) { prot(t, h); if (HPD[h] != "yes") owe(t, h) } }
      # an unpaid probe protecting (2d, per probe) a Tier-0 item a row derives from
      while ((getline l < (pd "/hreq")) > 0) { split(l, a, "\t"); if ((a[2] in T0) && HPD[a[1]] != "yes") for (j = 1; j <= nr; j++) if ((R[j], a[2]) in DER) owe(R[j], a[1]) }
      # a Tier-0 item no probe protects (the OWED lines of 2d)
      for (q in T0) if (!(q in PR)) for (j = 1; j <= nr; j++) if ((R[j], q) in DER) owe(R[j], q)
      for (k = 1; k <= no; k++) print "protected " O[k] " from=" P[O[k]]
      for (k = 1; k <= nw; k++) { split(WO[k], a, "\t"); print "owed " a[1] " by=" a[2] }
      printf "protected rows=%d owed=%d\n", no, nw
    }'
  exit 0
fi

SUBJECTS=$(for r in $ROWS; do field "$r" 3; done | sort -u || true)
DIFS=$(printf '%s\n' "$BLOCK" | grep -E '^[[:space:]]*difference[[:space:]]*\|' || true)

# --- The commit under construction ------------------------------------------
INGIT=no
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && INGIT=yes
# the rows this commit stages (default mode joins only these; strict/report all)
STAGEDROWS=''
[ "$INGIT" = yes ] && STAGEDROWS=$(git diff --cached -U0 -- INVENTORY.md 2>/dev/null | grep '^+' | grep -v '^+++' | sed 's/^+//' || true)
# the files the commit under construction carries: the index, then HEAD —
# listed once (blobs only, so a directory can never be cited as a test)
CITABLE=''
[ "$INGIT" = yes ] && CITABLE=$( { git ls-files --cached 2>/dev/null; git ls-tree -r --name-only HEAD 2>/dev/null; } | sort -u || true)
cited_exists() { # $1=path — index, then HEAD, never the worktree; a file, never a directory
  if [ "$INGIT" = yes ]; then
    hasline "$CITABLE" "$1"
  else
    [ -f "$1" ]
  fi
}
LGF=0; LCA=0; LPC=0; LGS=0; LFS=0; LPR=0; LSO=0; LOD=0; LRV=0; OTHER=0; LSG=0
PN=0; PK=0; PD=0; PJ=0   # the par, over ROW rows: materialised · legitimate · deploy-owed · other
count_class() { case "$1" in guard-first) LGF=$((LGF + 1)) ;; census-armed) LCA=$((LCA + 1)) ;; probe-capture) LPC=$((LPC + 1)) ;; golden-set) LGS=$((LGS + 1)) ;; fixture-source) LFS=$((LFS + 1)) ;; prerequisite) LPR=$((LPR + 1)) ;; spec-only) LSO=$((LSO + 1)) ;; owner-decision) LOD=$((LOD + 1)) ;; reverted) LRV=$((LRV + 1)) ;; esac; }
owed_row() { # $1=id $2=subject $3=test field $4=row|other — the OWED line, classed under 0.9.2
  if [ "$GRAMMAR" = 0.9.2 ]; then
    c=$(owed_class "$3")
    case "$c:$4" in sign-off:row|signed-off:row) ;; sign-off:*|signed-off:*) c=unclassed ;; esac
    if [ "$c" = signed-off ]; then PK=$((PK + 1))   # paid: legitimate on the par, not owed
    elif [ "$c" = unclassed ]; then
      echo "GAP  $1 ($2) — unclassed deferral '$3': under grammar 0.9.2 a deferral is \"owed: <class> — <detail>\" with the class in the closed table (templates/INVENTORY.md) and the detail naming what is missing and when it is paid; a reason that describes a red test is a test to write."
      OTHER=$((OTHER + 1)); OWED=$((OWED + 1)); if [ "$4" = row ]; then PJ=$((PJ + 1)); fi
    else
      echo "OWED  $1 ($2) — $3"
      OWED=$((OWED + 1)); count_class "$c"; if [ "$4" = row ]; then PK=$((PK + 1)); fi
      if [ "$c" = sign-off ]; then LSG=$((LSG + 1)); fi
    fi
  else
    echo "OWED  $1 ($2) — $3"
    OWED=$((OWED + 1))
  fi
  return 0
}
# kids: every id INVENTORY.md and PRD.md hold, in one line
kids() { { printf '%s\n' "$BLOCK" | sed -n 's/^[[:space:]]*\([A-Z][A-Z]*-[0-9][0-9]*\)[[:space:]]*|.*/\1/p; s/^[[:space:]]*[a-z][a-z]*[[:space:]]*|[[:space:]]*\([A-Z][A-Z]*-[0-9][0-9]*\)[[:space:]]*|.*/\1/p'
    [ ! -f PRD.md ] || sed -n 's/^[[:space:]]*\([A-Z][A-Z]*-[0-9][0-9]*\)[[:space:]]*\(AMENDED[[:space:]]*\)\{0,1\}|.*/\1/p' PRD.md; } | tr '\n' ' '; }
proved_join() { # $1=id $2=path $3=sha $4=names the file must carry (space-separated) $5=whole row $6=its case, when the stamp is of one (R8)
  [ "$INGIT" = yes ] || return 0
  if [ "$MODE" = default ]; then hasline "$STAGEDROWS" "$5" || return 0; fi
  if ! git cat-file -e "$3^{commit}" 2>/dev/null; then
    echo "GAP  $1 — proved-red '$3' resolves to no commit; the stamp names where the test was observed red, and nowhere is not a place."
    MISSING_TESTS=$((MISSING_TESTS + 1)); return 0
  fi
  if [ "$(git cat-file -t "$3:$2" 2>/dev/null)" != blob ]; then
    echo "GAP  $1 — cites '$2' with proved-red $3, but the file does not exist at that commit; a test cannot have been red where it did not exist."
    MISSING_TESTS=$((MISSING_TESTS + 1)); return 0
  fi
  pat=$(printf '%s\n' "$4" | tr ' ,' '\n\n' | grep -v '^$' | paste -sd '|' -)
  if [ "$(git show "$3:$2" 2>/dev/null | grep -cE "$pat" || true)" = 0 ]; then
    echo "GAP  $1 — '$2' at proved-red $3 never names the row ($4); the observed red was some other row's."
    MISSING_TESTS=$((MISSING_TESTS + 1)); return 0
  fi
  # the case is this row's when its line holds the row's id, or no other id that INVENTORY.md or PRD.md holds, and the last such one before it was this row's (a block
  # around its cases); the ids of what the row protects are its own, but a protected row's that begins the name of a group or a case, which is that row's own test. A
  # comment line says nothing
  if [ -n "${6:-}" ] && ! git show "$3:$2" 2>/dev/null | awk -v id="${1%% *}" -v n="$6" -v KN="$(kids)" -v OWN="$(_pj=$(labeled "$5" protects); { printf '%s\n' "$_pj"; prot_reqs "$(printf '%s\n' "$_pj" | tr ' ,' '\n\n' | grep -v '^$' || true)"; } | tr '\n,' '  ')" 'BEGIN { k = split(tolower(KN), a, " "); for (i = 1; i <= k; i++) K[a[i]] = 1; k = split(tolower(OWN), a, " "); for (i = 1; i <= k; i++) { if ((a[i] in K) && a[i] !~ /^(req|inv)-/) PR[a[i]] = 1; delete K[a[i]] } delete K[tolower(id)]; id = tolower(id); gsub(/-/, "[-_.]?", id); me = "(^|[^a-z0-9])" id "([^0-9]|$)"; cs = "(^|[^a-z])case[^a-z0-9]*0*" n "([^0-9]|$)"; br = id "[ \t]*([[][0-9]+[]][ \t]*)*[[]" n "[]]" }
      function other(l,   t, h) { h = ""; while (match(l, /[a-z]+[-_.]?[0-9]+/)) { t = substr(l, RSTART, RLENGTH); h = h substr(l, 1, RSTART - 1); l = substr(l, RSTART + RLENGTH); sub(/[-_.]/, "", t); match(t, /[0-9]/); t = substr(t, 1, RSTART - 1) "-" substr(t, RSTART); if (t in K) return 1
          if ((t in PR) && h ~ /(["\047`]|(^|[^a-z])test[-_ ]*)$/ && l ~ /(^|[^a-z])case[^a-z0-9]*[0-9]|([{(:]|[^a-z]do)[ \t]*$/) return 1; h = h t } return 0 }
      /^[ \t]*(#|\/\/|\/\*|\*|<!--|--)/ { next } { l = tolower($0); if (l ~ me) on = 1; else if (other(l)) on = 0; if (on && (l ~ cs || l ~ br)) { f = 1; exit } } END { exit !f }'; then
    echo "GAP  $1 — '$2' at proved-red $3 has no test of its case [$6] ('case $6' beside or under ${1%% *}, or '${1%% *} [$6]'); the observed red was another case's."
    MISSING_TESTS=$((MISSING_TESTS + 1)); return 0
  fi
}

# --- Route table — from the generated, ratified route extractor ------------
ROUTESRC=no
ROUTES=''
if [ -f checks/extractors/routes.sh ]; then
  ROUTESRC=yes
  ROUTES=$(sh checks/extractors/routes.sh 2>/dev/null | sed -n 's/^ok //p' | sort -u || true)
fi

# proved-red contract (§3.6) is active once any row carries the field —
# pre-v0.7 inventories are unaffected until they adopt it.
PROVED_ACTIVE=no
case "$BLOCK" in *proved-red:*) PROVED_ACTIVE=yes ;; esac

GAPS=0; OWED=0; ORPHANS=0; MISSING_TESTS=0; HGAPS=0; NT0=0; DEPLOYOWED=0

# 1. Route-table diff — a route in code with no inventory row fails the commit.
if [ "$ROUTESRC" = yes ]; then
  for route in $ROUTES; do
    if ! hasline "$SUBJECTS" "$route"; then
      echo "GAP  route $route exists in code but has no row in INVENTORY.md — additions are permitted, never silent."
      GAPS=$((GAPS + 1))
    fi
  done
else
  echo 'note: no checks/extractors/routes.sh — route-table checks inactive (generate and ratify the routes extractor; see seed/extractors/README.md).'
fi

# 2. Rows: owed tests, promissory test refs, unproved tests (§3.6).
check_test() { # $1=id $2=subject $3=test $4=whole-row $5=names the test must carry $6=row|other (the par counts ROW rows)
  case "$3" in
    'owed: paid by /vid deploy gate '[123]*)
      # v0.9.1 3.6: a row only the deployed shape can observe — reported apart
      # from owed debt, paid by /vid deploy's rung and stamped paid-at:
      echo "DEPLOY-OWED  $1 ($2) — $3$(labeled "$4" paid-at | sed 's/^./ [paid-at: &/;s/$/]/;s/^ \[paid-at: \]$//')"
      DEPLOYOWED=$((DEPLOYOWED + 1)); if [ "${6:-}" = row ]; then PD=$((PD + 1)); fi ;;
    owed*|OWED*)
      owed_row "$1" "$2" "$3" "${6:-}" ;;
    tests/*)
      if [ "${6:-}" = row ]; then PN=$((PN + 1)); fi
      tpath=$(printf '%s\n' "$3" | cut -d' ' -f1)
      if ! cited_exists "$tpath"; then
        echo "GAP  $1 cites '$tpath' as its test, but no such file exists at the commit under construction (index, then HEAD) — promissory and worktree-only refs are invalid."
        MISSING_TESTS=$((MISSING_TESTS + 1))
      elif [ "$PROVED_ACTIVE" = yes ] && [ "${4#*proved-red:}" = "$4" ]; then
        echo "OWED  $1 ($2) — unproved: test cited but never observed red (no proved-red field; §3.6)"
        OWED=$((OWED + 1))
      else
        sha=$(labeled "$4" proved-red)
        if [ -n "$sha" ]; then proved_join "$1" "$tpath" "$sha" "$1 $5" "$4"; fi
      fi ;;
    *)
      # fail-closed: a typo'd path or prose in the test field must not
      # silently exit the evidence join.
      echo "GAP  $1 ($2) — unrecognized test field '$3'; use tests/... or \"owed: <reason>\"."
      MISSING_TESTS=$((MISSING_TESTS + 1)); if [ "${6:-}" = row ]; then PJ=$((PJ + 1)); fi ;;
  esac
}
for r in $ROWS; do
  check_test "$(field "$r" 1)" "$(field "$r" 3)" "$(field "$r" 8)" "$r" "$(field "$r" 7)" row
done
for r in $RULES; do
  # the census command may contain '|': take the test as the last field after
  # stripping trailing labeled (origin:/proved-red:) fields.
  check_test "$(field "$r" 2)" "$(field "$r" 3)" "$(lastfield "$r")" "$r" "$(labeled "$r" origin)" other
done

# 2-census. 0.26.10.29.3 (R7, F32): an inline census command that searches a path not there yet is refused when the rule
# is written — a rule row new against HEAD's INVENTORY.md (every row outside a repository) — so this court agrees with
# checks/census.sh. The test is the census court's own: each arm runs as the census runs it (`left :: right` split, from
# the project's root, its output discarded), and any word on standard error is the refusal. Words that read as a missing
# path get the extractor-path advice; any others are quoted. An extractor-path census, a ticket-mode `sites:` census and
# the protected and report readings are not judged.
CGAPS=0
if [ "$MODE" = default ] || [ "$MODE" = strict ]; then
  HEADRULES=''
  [ "$INGIT" = yes ] && HEADRULES=$(git show HEAD:INVENTORY.md 2>/dev/null | sed -n '/^```vid-inventory/,/^```$/p' | grep -E '^[[:space:]]*rule[[:space:]]*\|' || true)
  CERR=$(mktemp)
  for r in $RULES; do
    hasline "$HEADRULES" "$r" && continue
    cmd=$(printf '%s\n' "$r" | awk -F'|' '{ n = NF; while (n > 4 && $n ~ /^[[:space:]]*(origin|proved-red|paid-at|cases|added):/) n--; c = ""; for (i = 4; i <= n - 2; i++) c = c (i > 4 ? "|" : "") $i; gsub(/^[ \t]+|[ \t]+$/, "", c); print c }')
    case "$cmd" in ''|checks/extractors/*|sites:*) continue ;; esac
    case "$cmd" in *' :: '*) arms="${cmd%% :: *}
${cmd#* :: }" ;; *) arms=$cmd ;; esac
    for arm in $arms; do
      sh -c "$arm" < /dev/null > /dev/null 2> "$CERR" || true
      [ -s "$CERR" ] || continue
      if grep -qiE 'no such file or directory|does not exist|cannot access|cannot find the path' "$CERR"; then
        echo "GAP  $(field "$r" 2) — its census command searches a path that does not exist yet ($(head -n 1 "$CERR")); checks/census.sh refuses it at commit. Write the census as an extractor-path census, checks/extractors/invariant.<name>.sh: it reports pending while checks/extractors/ holds no extractor, and the extractor is written with the code."
      else
        echo "GAP  $(field "$r" 2) — its census command wrote to standard error ($(head -n 1 "$CERR")); checks/census.sh refuses it at commit: a failing arm must never silently shrink a population. If it searches a path that does not exist yet, write the census as an extractor-path census, checks/extractors/invariant.<name>.sh."
      fi
      CGAPS=$((CGAPS + 1)); break
    done
  done
  rm -f "$CERR"
fi

# 2a. Golden-set rows (v0.8.1d): the golden fixture exists at the commit, and
# the named difference row exists and carries its paying step — a deferred
# test with a named step, never a permanent shrug.
for r in $ROWS; do
  id=$(field "$r" 1); g=$(labeled "$r" golden); d=$(labeled "$r" divergence)
  if [ -n "$g" ] && ! cited_exists "$g"; then
    echo "GAP  $id — golden: '$g' does not exist at the commit under construction; a golden set the test cannot read is not ratified."
    MISSING_TESTS=$((MISSING_TESTS + 1))
  fi
  if [ -n "$d" ]; then
    drow=$(printf '%s\n' "$DIFS" | grep -E "^[[:space:]]*difference[[:space:]]*\|[[:space:]]*$d[[:space:]]*\|" | sed -n 1p || true)
    if [ -z "$drow" ]; then
      echo "GAP  $id — divergence: $d names no difference row; the divergence a golden set is deferred behind must be ratified."
      MISSING_TESTS=$((MISSING_TESTS + 1))
    elif [ -z "$(labeled "$drow" paying-step)" ]; then
      echo "GAP  $id — $d carries no paying-step:; a divergence on a golden-set path is a deferred test with a named step, never a permanent shrug."
      MISSING_TESTS=$((MISSING_TESTS + 1))
    fi
  fi
done

# 2b. Hostility rows (§4) — the fail-first ritual's mechanical half. Each
# Tier-0 protection gains one sibling row that ATTEMPTS the forbidden thing
# through the real public surface. Judged harder than a ROW row in two
# places: the row must name the reversible toggle that produced the red (so
# the ritual can be re-run), and proved-red is mandatory rather than
# once-active — a probe never watched failing is evidence with the polarity
# that reassures, since "refused" is equally green when the attempt never
# reached the guard.
# sameattack <row> <its toggle> <its cases>: HEAD holds the attack row with these two
sameattack() { _sa=$(git show HEAD:./INVENTORY.md 2>/dev/null | grep -E "^[[:space:]]*hostility[[:space:]]*[|][[:space:]]*$1[[:space:]]*[|]" | head -n 1 || true); [ -n "$_sa" ] && [ "$(labeled "$_sa" disable)" = "$2" ] && [ "$(labeled "$_sa" cases)" = "$3" ]; }
# R8: under PRD.md's `detail:` each former test of a merged attack row has its own toggle, and the row is proven when each was seen red by its own case
for h in $HOSTS; do
  id=$(field "$h" 2)
  prot=$(labeled "$h" protects)
  dis=$(labeled "$h" disable)
  t=$(lastfield "$h")
  case "$prot" in
    ''|none|None|NONE|n/a|N/A|N/a)
      echo "GAP  $id has no usable 'protects:' field (got '${prot:-<absent>}') — a hostility probe is the sibling of a ratified Tier-0 protection, never free-standing."
      HGAPS=$((HGAPS + 1)) ;;
  esac
  case "$dis" in
    ''|none|None|NONE|n/a|N/A|N/a)
      echo "GAP  $id ($prot) — no usable 'disable:' toggle (got '${dis:-<absent>}'). Name the reversible way the protection is turned off, or the probe can never be watched failing (§4.2)."
      HGAPS=$((HGAPS + 1)) ;;
  esac
  dn=$(numbered "$dis")
  for _d in $dn; do case "${_d#* }" in ''|"$_d"|none|None|NONE|n/a|N/A|N/a) echo "GAP  $id ($prot) — its case [${_d%% *}] has no usable toggle in 'disable:'. Name the reversible way that protection is turned off for it (§4.2)."; HGAPS=$((HGAPS + 1)) ;; esac
    case " $(labeled "$h" cases)" in *" [${_d%% *}] "*) ;; *) echo "GAP  $id ($prot) — 'disable:' names a case [${_d%% *}] that its 'cases:' does not have."; HGAPS=$((HGAPS + 1)) ;; esac; done
  hf=$(owing "$id" "$dn")
  hm=$(for _d in $hf; do printf '%s\n' "$dn" | grep -q "^$_d " || printf '[%s] ' "$_d"; done); # an attack row that numbers no toggle may be one that was never merged (a project that took a mode later): it is refused only in the commit that writes it, its toggle or its cases
  if [ -n "$hm" ] && [ -z "$dn" ] && ! { [ "$MODE" = default ] && [ "$INGIT" = yes ] && hasline "$STAGEDROWS" "$h" && ! sameattack "$id" "$dis" "$(labeled "$h" cases)"; }; then echo "NOTE  $id ($prot) — several tests of the list end here and 'disable:' has one toggle for all: it proves one of them"; hm=''; fi
  [ -z "$hm" ] || { echo "GAP  $id ($prot) — no toggle of its own in 'disable:' for ${hm% }: each was a test of its own before the merge, and one toggle proves one of them: disable: [1] <toggle>; [2] <toggle>."; HGAPS=$((HGAPS + 1)); }
  case "$t" in
    owed*|OWED*)
      owed_row "$id" "$prot" "$t" other ;;
    tests/*)
      tpath=$(printf '%s\n' "$t" | cut -d' ' -f1)
      if ! cited_exists "$tpath"; then
        echo "GAP  $id cites '$tpath' as its probe, but no such file exists at the commit under construction (index, then HEAD) — promissory and worktree-only refs are invalid."
        MISSING_TESTS=$((MISSING_TESTS + 1))
      elif [ "${h#*proved-red:}" = "$h" ]; then
        echo "GAP  $id ($prot) — rejected at materialisation: probe cited but never observed red (no proved-red; §4.2). Disable the protection by its own toggle, watch the probe fail on its assertion, restore, watch it pass, then stamp the sha."
        HGAPS=$((HGAPS + 1))
      elif [ -n "$dn" ]; then
        _um=$(unseen "$h"); [ -z "$_um" ] || { echo "GAP  $id ($prot) — not proven: no red was seen of its case $_um by its own fault: proved-red: [1] <sha>; [2] <sha>, one for each toggle of 'disable:' (§4.2)."; HGAPS=$((HGAPS + 1)); }
        for _d in $(numbered "$(labeled "$h" proved-red)"); do proved_join "$id [${_d%% *}]" "$tpath" "${_d#* }" "$id $prot" "$h" "${_d%% *}"; done
      else
        proved_join "$id" "$tpath" "$(labeled "$h" proved-red)" "$id $prot" "$h"
      fi ;;
    *)
      echo "GAP  $id ($prot) — unrecognized test field '$t'; use tests/... or \"owed: <reason>\"."
      MISSING_TESTS=$((MISSING_TESTS + 1)) ;;
  esac
done

# 2b2. Seams without credentials (v0.9.2 3.10, R15): under grammar 0.9.2 a
# seam with `credentials: not-yet` is born `probe: unreachable-risk(credentials
# not-yet)`, never `owed` — the client is written against the documented
# contract and the probe is paid in full at deploy gate 2. Born owed, it
# blocks its own client code for as long as nobody holds the credentials.
if [ "$GRAMMAR" = 0.9.2 ]; then
  for sm in $SEAMS; do
    sid=$(field "$sm" 2); cred=$(labeled "$sm" credentials); prb=$(labeled "$sm" probe)
    case "$cred" in not-yet) case "$prb" in owed*|OWED*)
      echo "GAP  $sid ($(field "$sm" 3)) — credentials: not-yet born probe: owed; ratify probe: unreachable-risk(credentials not-yet) and pay the probe in full at deploy gate 2 (v0.9.2 3.10)."
      OTHER=$((OTHER + 1)) ;; esac ;; esac
  done
fi
# 2b2b. FB-4 A2: a seam's optional `place: dev`, the developers can reach the service with credentials of their own (read by the ticket-mode
# planner alone: checks/planner.sh), is checked for form: the one word dev, and credentials: held.
for sm in $SEAMS; do
  plc=$(labeled "$sm" place); [ -n "$plc" ] || continue
  if [ "$plc" != dev ]; then
    echo "GAP  $(field "$sm" 2) ($(field "$sm" 3)) — place: $plc; a seam's place: is dev, or absent (FB-4 A2)."; GAPS=$((GAPS + 1))
  elif [ "$(labeled "$sm" credentials)" != held ]; then
    echo "GAP  $(field "$sm" 2) ($(field "$sm" 3)) — place: dev needs credentials: held; without them the service is checked on the test site: leave place: out (FB-4 A2)."; GAPS=$((GAPS + 1))
  fi
done
# 2b3. v0.9.3 (3.13): an owed seam probe is completion debt, named.
SEAMOWED=0
if [ "$G93" = yes ]; then
  for sm in $SEAMS; do
    case "$(labeled "$sm" probe)" in owed*|OWED*)
      echo "OWED  $(field "$sm" 2) ($(field "$sm" 3)) — probe: owed — an owed seam probe is completion debt whether or not client code touches it; pay it (probed) or ratify unreachable-risk(reason) (v0.9.3 3.13)"
      OWED=$((OWED + 1)); SEAMOWED=$((SEAMOWED + 1)) ;; esac
  done
fi

# 2c. Tier-0 completeness — every Tier-0 rule row has a hostility sibling.
# Debt, not a commit gate: the rule may land before its probe (law first),
# but the product is not done while a must-never-happen has never been
# attempted. Blocks --strict, the same standing as any owed row.
PROTECTED=$(hos_targets)
for r in $RULES; do
  rid=$(field "$r" 2)
  is_t0 "$(rule_tier "$r")" || continue
  NT0=$((NT0 + 1))
  hasline "$PROTECTED" "$rid" && continue
  echo "OWED  $rid (Tier-0) — no hostility sibling: this protection has never been attempted, only read (§4.1)."
  OWED=$((OWED + 1))
done

# 2d. Tier-0 demand items owe a sibling too (v0.8.1b): a T0 protection may
# be a PRD requirement rather than a rule row. The T0 set is read from
# PRD.md — the enriched grammar's ```vid-prd rows (effective set: a later
# AMENDED row wins; demand types only, invariants land as rule rows) or
# the block form's "### REQ-NNN (T0)" headings. A probe protects a REQ by
# naming it, or by naming a rule row whose origin: carries it, or a ROW
# row derived from it. Same standing as 2c: debt, blocks --strict. The T0
# set is phase-aware (v0.9.1 3.6, R12-i): a `later` T0 item owes no
# sibling until an amendment moves it.
if [ -f PRD.md ]; then
  T0REQS=$(t0reqs)
  PROTREQS=$(prot_reqs "$PROTECTED")
  for q in $T0REQS; do
    NT0=$((NT0 + 1))
    hasline "$PROTREQS" "$q" && continue
    echo "OWED  $q (Tier-0 item) — no hostility sibling: this protection has never been attempted, only read (§4.1)."
    OWED=$((OWED + 1))
  done
fi
# 2d2. 0.26.10.29.4 (phase 3 R3): probes per clause (§4.3). A Tier-0 demand item that at least one probe protects, by
# fewer hostility rows than its effective fail-if has arms, is a NOTE: `NOTE  REQ-n — <a> arms, <p> probe(s) …`,
# counted as arm-probes= on the notes line; never OWED, so --strict and every exit are unchanged. The arms are split as
# checks/prd.sh's arms_of splits them (a top-level " or ", "; or ", ", or "; an "or" inside parentheses is no split);
# the probes are counted per hostility row by 2d's reading (prot_reqs). An item no probe protects is 2d's OWED line, not
# a NOTE. The join cannot pair a probe with an arm (a probe's target is often a REQ or a rule), so it counts only.
# Under PRD.md's `detail:` a merged attack row counts once for each case of its `cases:` that is no control (the ways in are its variants).
DETHDR=no; if [ -f PRD.md ] && awk '/^## /{exit} /^detail:/{f = 1} END{exit !f}' PRD.md; then DETHDR=yes; fi
NARM=0
if [ -n "${T0REQS:-}" ] && [ -n "$HOSTS" ]; then
  PRDSH=$(dirname "$0")/prd.sh; [ -f "$PRDSH" ] || PRDSH=checks/prd.sh
  # PRDGNUM: PRD.md's header grammar at or past 0.26.11.1.2 (prd.sh's GNUM, read the same way)
  PRDGNUM=$(awk '/^## /{exit} /^grammar:[ \t]*[0-9.]+[ \t]*$/{sub(/^grammar:[ \t]*/,""); sub(/[ \t]*$/,""); print; exit}' PRD.md | awk -F. '
    NF { split("0.26.11.1.2", w, "."); for (i = 1; i <= 5; i++) { a = $i + 0; if (a > w[i] + 0) { print "yes"; exit } if (a < w[i] + 0) { print "no"; exit } }
      print "yes" }')
  ARMNOTES=$( { printf '%s\n' "$T0REQS" | awk '$0 != "" { print "T\t" $0 }'
    { sh "$PRDSH" --failifs PRD.md 2> /dev/null || true; } | awk '{ sub(/ \| table: .*$/, ""); print "F\t" $0 }'   # an item's table is no arm
    for h in $HOSTS; do
      prot_reqs "$(labeled "$h" protects | tr ' ,' '\n\n' | grep -v '^$' || true)" | grep -v '^$' | sort -u | awk -v h="$(field "$h" 2)" -v n="$([ "$DETHDR" = no ] || labeled "$h" cases | awk '{ n = gsub(/\[[0-9]+\]/, "&"); print n - gsub(/\[[0-9]+\][ \t]*control:/, "&") }')" '{ print "H\t" h "\t" $0 "\t" (n > 1 ? n : 1) }'
    done; } | awk -F'\t' -v gnum="$PRDGNUM" '
    # narms: arms_of in checks/prd.sh, as awk — the depth of the parentheses read in order, a trailing ";" or "," dropped;
    # under the numbered grammar (PRDGNUM, 0.26.11.1.2, R13) the parts (1), then each "; (<n+1>) " in turn
    function narms(s,   d, cur, p, i, j, c, n, a) { d = 0; cur = ""; n = 0
      if (gnum == "yes") { if (substr(s, 1, 4) != "(1) ") return 1; n = 1; while (index(s, "; (" (n + 1) ") ")) n++; return n }
      while ((i = index(s, " or ")) > 0) { p = substr(s, 1, i - 1); s = substr(s, i + 4)
        for (j = 1; j <= length(p); j++) { c = substr(p, j, 1); if (c == "(") d++; else if (c == ")" && d > 0) d-- }
        cur = cur p
        if (d == 0) { sub(/[;,]$/, "", cur); a = cur; gsub(/[ \t]+/, " ", a); gsub(/^ | $/, "", a); if (a != "") n++; cur = "" } else cur = cur " or " }
      cur = cur s; gsub(/[ \t]+/, " ", cur); gsub(/^ | $/, "", cur); if (cur != "") n++; return n }
    $1 == "T" { T[++nt] = $2; next }
    $1 == "F" { r = $0; sub(/^[^\t]*\t[^\t]*\t/, "", r); if (!($2 in A)) A[$2] = narms(r); next }   # the fail-if is the whole rest: a tab in it is no field break
    $1 == "H" { if (!(($2, $3) in seen)) { seen[$2, $3] = 1; P[$3] += $4 } }
    END { for (i = 1; i <= nt; i++) { q = T[i]; if (!(q in P) || !(q in A) || P[q] >= A[q]) continue
        printf "NOTE  %s — %d arms, %d probe%s (§4.3: one hostility row per fail-if arm and way in)\n", q, A[q], P[q], (P[q] == 1 ? "" : "s") } }')
  if [ -n "$ARMNOTES" ]; then printf '%s\n' "$ARMNOTES"; NARM=$(printf '%s\n' "$ARMNOTES" | grep -c . || true); fi
fi

# 2d3. A failure moved to its one home (docs/specs/SPEC-DETAIL-SPEC.md, R4), under PRD.md's `detail:` alone: every hostility row that at HEAD attacks the item
# it left (named by protects:, or through a ROW derived from it) is still there, for that item or its home, and with the home it keeps its
# attempt, its cases: (the ways in) and its disable: (the fault). Else a GAP: a moved failure is attacked no less than before. A NOTE where it cannot be told which
# failure the row attacks: gone while the same change withdrew another failure, or changed while it names the old item alone. A move the spec already held when INVENTORY.md was last
# committed is an earlier one: a row that names its home then stands for the home.
if [ "$DETHDR" = yes ]; then
  _ic=$(git log -1 --format=%H -- INVENTORY.md 2> /dev/null || true); MOVEDGAPS=$( { { [ -z "$_ic" ] || git show "$_ic:./PRD.md" 2> /dev/null || true; } | sed 's/^/O/'; sed 's/^/P/' PRD.md; { git show HEAD:./INVENTORY.md 2> /dev/null || true; } | sed 's/^/H/'; sed 's/^/W/' INVENTORY.md; } | awk '
    function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function lab(l, nm,   a, n, i, x) { n = split(l, a, "|"); for (i = 3; i <= n; i++) { x = tr(a[i]); if (index(x, nm ":") == 1) return tr(substr(x, length(nm) + 2)) } return "" }
    # ids: what a protects: names, and the items of each ROW it names, as that side (H, W) holds the row
    function ids(s, k,   a, n, i, o) { n = split(s, a, /[ ,]+/); o = " "; for (i = 1; i <= n; i++) o = o a[i] " " D[k, a[i]] " "; return o }
    { k = substr($0, 1, 1); l = substr($0, 2) }
    k == "O" { WAS[tr(l)] = 1; next }
    k == "P" && l ~ /^[ \t]*REQ-[0-9A-Za-z]+[ \t]+AMENDED[ \t]*\|/ { q = tr(l); sub(/[ \t].*/, "", q); x = lab(l, "arms"); old = (tr(l) in WAS); if (!old && x ~ /withdrawn/) WD[q] = 1
      n = split(x, a, ","); for (i = 1; i <= n; i++) if (match(a[i], /moved[ \t]+[A-Z]+-[0-9A-Za-z]+/)) { y = substr(a[i], RSTART, RLENGTH); sub(/^moved[ \t]+/, "", y); if (!index(HM[q] " ", " " y " ")) HM[q] = HM[q] " " y; if (!old) NM[q] = 1 }
      if (!(q in O)) { O[q] = 1; oq[++nq] = q } next }
    (k == "H" || k == "W") && l ~ /^[ \t]*ROW-[0-9A-Za-z]+[ \t]*\|/ { split(l, a, "|"); x = a[7]; gsub(/,/, " ", x); D[k, tr(a[1])] = tr(x); next }
    (k == "H" || k == "W") && l ~ /^[ \t]*hostility[ \t]*\|/ { split(l, a, "|"); h = tr(a[2]); if (k == "H") { HD[h] = l; oh[++nh] = h } else WK[h] = l }
    function home(p, q,   a, n, m) { n = split(tr(HM[q]), a, " "); for (m = 1; m <= n; m++) if (index(p, " " a[m] " ")) return 1; return 0 }
    END { for (i = 1; i <= nq; i++) { q = oq[i]; if (HM[q] == "") continue
        for (j = 1; j <= nh; j++) { h = oh[j]; p = ids(lab(HD[h], "protects"), "H"); if (!index(p, " " q " ") || (!(q in NM) && home(p, q))) continue
          if (!(h in WK)) { print ((q in WD) ? "NOTE" : "GAP") "  " h " — it attacked " q ", whose failure moved to" HM[q] ", and is gone: the home keeps each attack of a moved failure"; continue }
          p = ids(lab(WK[h], "protects"), "W"); ok = home(p, q); if (!ok && !index(p, " " q " ")) { print "GAP  " h " — it attacked " q ", whose failure moved to" HM[q] ", and protects neither now"; continue }
          split(HD[h], a, "|"); split(WK[h], b, "|"); if (tr(a[3]) != tr(b[3]) || lab(HD[h], "cases") != lab(WK[h], "cases") || lab(HD[h], "disable") != lab(WK[h], "disable"))
            print (ok ? "GAP" : "NOTE") "  " h " — it moved with a failure of " q ", and its attempt, its cases: or its disable: is another: a moved failure keeps its ways in and its faults" } } }')
  [ -z "$MOVEDGAPS" ] || printf '%s\n' "$MOVEDGAPS"; GAPS=$((GAPS + $(printf '%s\n' "$MOVEDGAPS" | grep -c '^GAP' || true)))
fi

# 2e. 0.26.10.29.3 (R5): a guard's "must still work" partner (§4.4). A ROW that a hostility row's protects: names by its
# ROW id, with no row whose obligation opens "control of <that ROW>", is a NOTE: counted, never OWED, so --strict and
# vid-fix are unchanged. A protects: target that is a REQ or a rule is not resolved to rows; the skill text is the
# mechanism for every other guard.
# Under PRD.md's `detail:` (SPEC-DETAIL-SPEC.md, R7) the control may be a case, `[n] control: <the allowed case> -> <its result>`, of that ROW or of a
# hostility row that protects it; a control case with no result of its own is a GAP.
NCTL=0
CTLOF=''
if [ "$DETHDR" = yes ]; then
  CTLCASES=$(awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    /^```vid-inventory/ { b = 1; next } b && /^```/ { b = 0 } !b { next }
    { id = tr($1); if (id == "hostility") id = tr($2); if (id == "rule") id = tr($2); if (id !~ /^(ROW|HOS|RULE)-/) next; c = p = ""; for (i = 3; i <= NF; i++) { x = tr($i); if (index(x, "cases:") == 1) c = x; if (index(x, "protects:") == 1) p = tr(substr(x, 10)) }
      ok = 0; while (match(c, /\[[0-9]+\][ \t]*control:/)) { k = substr(c, RSTART, RLENGTH); sub(/[ \t]*control:/, "", k); c = substr(c, RSTART + RLENGTH); y = c; if (match(y, /;[ \t]*\[[0-9]+\]/)) y = substr(y, 1, RSTART - 1)
        i = index(y, " -> "); if (i && tr(substr(y, i + 4)) != "") ok = 1; else print "GAP  " id " — its case " k " is a control with no result of its own: write `" k " control: <the allowed case> -> <what then happens>`" }
      if (ok) { print "C " id; n = split(p, a, /[ ,]+/); for (i = 1; i <= n; i++) if (a[i] ~ /^ROW-/) print "C " a[i] } }' INVENTORY.md)
  CTLOF=$(printf '%s\n' "$CTLCASES" | sed -n 's/^C //p')"
"
  CTLGAPS=$(printf '%s\n' "$CTLCASES" | grep '^GAP' || true); [ -z "$CTLGAPS" ] || { printf '%s\n' "$CTLGAPS"; GAPS=$((GAPS + $(printf '%s\n' "$CTLGAPS" | grep -c .))); }
fi
for r in $ROWS; do
  o=$(field "$r" 6)
  case "$o" in 'control of ROW-'*) o=${o#control of }; CTLOF="$CTLOF${o%%[!A-Za-z0-9-]*}
" ;; esac
done
for tg in $PROTECTED; do
  case "$tg" in ROW-*) ;; *) continue ;; esac
  hasline "$ROWS" "^[[:space:]]*$tg[[:space:]]*\|" E || continue
  hasline "$CTLOF" "$tg" && continue
  echo "NOTE  $tg — no control sibling: the allowed case is never shown working (§4.4)"
  NCTL=$((NCTL + 1))
done

# 2f. A row that holds too much: a ROW row of any kind but journey (its transitions are numbered already) whose obligation numbers more than 6
# failures, `(1) ` after "fails if" in any case, then each `; (<n+1>) ` in turn (as narms reads them in 2d2), and that has no `together:` field with
# words, is a NOTE: counted as over-six= on the notes line, never OWED and never a GAP, so --strict and every exit are unchanged.
SIXNOTES=$(printf '%s\n' "$ROWS" | awk -F'|' '
  function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  tr($2) != "journey" { if (!match(tolower($6), /fails if[ \t]+\(1\) /)) next; s = substr($6, RSTART + RLENGTH)
    for (n = 1; index(s, "; (" (n + 1) ") "); n++); if (n <= 6) next
    for (k = 8; k <= NF; k++) { f = tr($k); if (sub(/^together:[ \t]*/, "", f) && f != "") next }
    printf "NOTE  %s — %d numbered failures, over 6: split it, or end the row `| together: <why one repair mends them all>`\n", tr($1), n }')
NSIX=0; [ -z "$SIXNOTES" ] || { printf '%s\n' "$SIXNOTES"; NSIX=$(printf '%s\n' "$SIXNOTES" | grep -c . || true); }

# 3. Orphans — a surface row's static route that exists in code but is linked
# from no other app-source file has no door (F1: correct rooms, no doors).
if [ "$ROUTESRC" = yes ]; then
  for r in $ROWS; do
    kind=$(field "$r" 2); subject=$(field "$r" 3)
    [ "$kind" = surface ] || continue
    case "$subject" in /) continue ;; /*\[*|/*\<*|/*:*) continue ;; /*) ;; *) continue ;; esac
    hasline "$ROUTES" "$subject" || continue
    LINKED=no
    for p in $PREFIXES; do
      case "$p" in tests*|checks*|design*) continue ;; esac
      [ -e "$p" ] || continue
      # read to the end, never grep -q: a reader closing early leaves its writer a broken pipe when SIGPIPE is ignored
      LNK=$(grep -rE "(\"$subject[\"?]|'$subject['?]|\`$subject[\`?])" --exclude='*.md' "$p" 2>/dev/null \
        | grep -vE "^[^:]*$subject[^:]*:" || true)
      if [ -n "$LNK" ]; then
        LINKED=yes; break
      fi
    done
    if [ "$LINKED" = no ]; then
      echo "ORPHAN  $subject is built and inventoried but no app source links to it — unreachable from any navigation."
      ORPHANS=$((ORPHANS + 1))
    fi
  done
fi

# 4. Guard before probe (v0.9.3 3.5, R6), --report under 0.9.3: for each
# hostility row (`protects:`) and each control sibling (`control of ROW-NNN`)
# one line naming its target's state, read through `sh checks/metrics.sh
# row-state` — the headline's own computation per row, an early exit that
# runs neither the census nor the selftest. Nothing else is printed: no
# REQ→module assignment exists to print (the owner ruled against a serves:
# column), and transitions, stages and trigger rows carry no ids.
if [ "$G93" = yes ] && [ "$MODE" = report ] && [ -f checks/metrics.sh ]; then
  GP=''
  for h in $HOSTS; do
    for tg in $(labeled "$h" protects | tr ' ,' '\n\n' | grep -v '^$'); do GP="$GP$(field "$h" 2) protects $tg
"; done
  done
  for r in $ROWS; do
    tg=$(field "$r" 6 | sed -n 's/^control of \(ROW-[0-9A-Za-z]*\).*/\1/p')
    [ -n "$tg" ] && GP="$GP$(field "$r" 1) control of $tg
"
  done
  if [ -n "$GP" ]; then
    TGS=$(printf '%s' "$GP" | awk '{print $NF}' | sort -u | tr '\n' ' ')
    GST=$(IFS=' '; sh checks/metrics.sh row-state $TGS 2>/dev/null || true)
    for gp in $(printf '%s' "$GP"); do
      tg=${gp##* }
      st=$(printf '%s\n' "$GST" | sed -n "s/^$tg: //p" | head -n 1)
      echo "guard $gp: ${st:-unknown (no state computed)}"
    done
  fi
fi

NROWS=$(printf '%s\n' "$ROWS" | grep -c . || true)
NROUTES=$(printf '%s\n' "$ROUTES" | grep -c . || true)
echo ''
NHOST=$(printf '%s\n' "$HOSTS" | grep -c . || true)
OWEDSTR="owed=$OWED"
if [ "$GRAMMAR" = 0.9.2 ]; then
  LEGIT=$((LGF + LCA + LPC + LGS + LFS + LPR + LSO + LOD + LRV))
  OWEDSTR="owed=$OWED (legitimate=$LEGIT: guard-first=$LGF census-armed=$LCA probe-capture=$LPC golden-set=$LGS fixture-source=$LFS prerequisite=$LPR spec-only=$LSO owner-decision=$LOD reverted=$LRV; other=$OTHER)"
  if [ "$G93" = yes ]; then OWEDSTR="owed=$OWED (legitimate=$LEGIT: guard-first=$LGF census-armed=$LCA probe-capture=$LPC golden-set=$LGS fixture-source=$LFS prerequisite=$LPR spec-only=$LSO owner-decision=$LOD reverted=$LRV; other=$OTHER; seam-probes=$SEAMOWED)"; fi
fi
echo "inventory: rows=$NROWS routes=$NROUTES route-gaps=$GAPS $OWEDSTR deploy-owed=$DEPLOYOWED sign-off=$LSG orphans=$ORPHANS missing-tests=$MISSING_TESTS hostility=$NHOST tier0=$NT0 hostility-gaps=$HGAPS"
# 0.26.10.29.3 (R5): the NOTEs' count, on its own line so the summary line keeps its fields
# 0.26.10.29.4 (phase 3 R3): the arm-probe NOTEs on the same line, after control-siblings=; a count of 0 is not printed
NOTESTR=''; [ "$NCTL" -eq 0 ] || NOTESTR="control-siblings=$NCTL"
[ "$NARM" -eq 0 ] || NOTESTR="${NOTESTR:+$NOTESTR }arm-probes=$NARM"
[ "$NSIX" -eq 0 ] || NOTESTR="${NOTESTR:+$NOTESTR }over-six=$NSIX"   # 2f's, after arm-probes=
[ -z "$NOTESTR" ] || echo "inventory notes: $NOTESTR"
if [ "$GRAMMAR" = 0.9.2 ]; then
  # the par (R4): every ROW row is materialised, legitimately deferred, or deploy-owed — nothing else
  if [ "$PJ" -eq 0 ] && [ $((PN + PK + PD)) -eq "$NROWS" ]; then PARV='holds'; else PARV='FAILS — every row is materialised or legitimately deferred; the gate does not open'; fi
  echo "par: rows=$NROWS materialised=$PN legitimate=$PK deploy-owed=$PD other=$PJ — $PARV"
fi

# v0.9.8 (3.3, R6): authority changes raise a flag, never a wipe — each row whose authority bundle changed since its
# baseline (checks/brief.sh authority --changed: an arm, an owner answer, a decision's rule), then the count. The next
# close's test-author pass revisits it: kept (brief.sh authority --kept) or amended. Verdicts, attempts and holds are untouched; nothing here gates.
# v0.26.10.3 (R3): the listing adds every row to confirm (brief.sh's default listing, R2's rule), `… to-confirm=yes`,
# whatever its baseline says, and the count names them: `authority: changed=<n> (to confirm: <k>)`.
if [ "$MODE" = report ] && [ -f checks/brief.sh ] && git rev-parse -q --verify HEAD > /dev/null 2>&1; then
  AUTHC=$(sh checks/brief.sh authority --changed 2>/dev/null | grep '^authority-changed ' || true)
  [ -n "$AUTHC" ] && printf '%s\n' "$AUTHC"
  AUTHK=$(printf '%s\n' "$AUTHC" | grep -c ' to-confirm=yes$' || true)
  echo "authority: changed=$(printf '%s\n' "$AUTHC" | grep -c . || true)$( [ "$AUTHK" -gt 0 ] && echo " (to confirm: $AUTHK)")"
fi

case "$MODE" in
  report) exit 0 ;;
  strict)
    if [ $((GAPS + OWED + ORPHANS + MISSING_TESTS + HGAPS + CGAPS)) -gt 0 ]; then
      echo 'ViD inventory --strict: not done — every route inventoried, every owed row materialised and proved red, every Tier-0 protection attempted by its hostility sibling, every surface reachable.' >&2
      exit 1
    fi ;;
  *)
    if [ $((GAPS + MISSING_TESTS + HGAPS + OTHER + CGAPS)) -gt 0 ]; then
      echo 'ViD inventory: rejected — add the inventory row (and its test, or "owed: <reason>") for every new route; a hostility row names its protects:, its disable: toggle, and the sha where its probe was watched failing; under grammar 0.9.2 every deferral is classed.' >&2
      exit 1
    fi ;;
esac
exit 0
