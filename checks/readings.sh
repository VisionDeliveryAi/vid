#!/bin/sh
# Purpose: the readings ViD's method requires in an init, each by a fresh reader (docs/specs/REQUIRED-STEPS-SPEC.md, rules 1 to 3): which of them come before which
# approval, whether they are done, and the brief of each reader. Called through `inventory.sh lens --ready <place> [<folder> …]` and `inventory.sh lens --brief <pass> …`.
#   ready <place>   in an open init whose start event has `readings=1` (else silent, exit 0): is every reading due at that place, or at an earlier one, done? A place is a
#                   sitting's name, `stages` (a <folder> each plan tried is in, too) or `end`. Exit 1 with what is missing, the one next command and what to say to the owner.
#   brief <pass> [--round <n>] [--in <folder>] [--whole] ["<expert>" …]   writes the briefs of the readers that are still due, a long list shared out among several, and prints each
#                   reader's whole prompt. --round <n>, from 2 on: after a repair, what it changed alone. --in: a plan tried in a scratch copy, its new tests. --whole: outside an
#                   init, every test and not only the new ones. The experts are for contract-lens and genus-lens, one a reader.
#   kept [<report> …]   the tests the strength pass has read (of these reports alone), as they were handed out, in the lines of .vid/reviews/strength-read
#   said            for each report an issued brief has: `<its file name> TAB <what it read, as a first line of ids>`, or `-` where it counts for nothing or is of another pass
#   plan <folder, or : for the index> [against]   (YES-ASKED) in an open init whose start has `yeses=1` (else silent, exit 0): that plan of stages in one line, `REQ-001=1 … tests:1=210 …`, each
#                   requirement's stage, each stage's tests, and `at:ROW-001=2` a row placed by hand; without stage 0, which is asked after the pick: a row it took counts where the plan agreed had it. against: beside the plans on stdin, `plan <folder> TAB <such a line>`: exit 1 with the
#                   requirements that stand elsewhere than in all of them, the nearest told; exit 0 where one is the same, with what to tell the owner when its tests alone moved
#   yes product|stages [<what is refused>]   in such an init: does .vid/face/agreed hold the owner's yes to it, and do the stages in the index stand as in the plan agreed? Exit 1 with what to do
# The record is .vid/readings/: `issued`, one line a report, `<its file name> TAB <pass> TAB <place> TAB <round> TAB <plan's folder, or -> TAB <the owner's answers then, a sum>
# TAB <folder of the brief> TAB <its number there>`, and in each such folder brief-<n>.md, the files it hands over, each name once, whole/ with each document uncut, and held-<n>, what
# those files hold: `role TAB <part, whole or second>`; `file TAB <a document>`, all of which everything hangs on; and in a part `item TAB <id> TAB <its own words> TAB <the words of its
# requirements> TAB <the id as written> TAB <each file that holds it or what it is judged against>`. Nothing says "read": it is worked out at each call from the reports.
# What counts as read, in one place, LIB: a line of `issued` names the report, its first line with words is its reader's own, `read: <file> …`, and more words follow (a finding, or
# `none`). A test or an idea is read when each document and each of its own files is named; a reader of documents has read all of them or none. It stays the reader's word. An item
# whose words changed since they were handed out (of an idea, its links and the linked tests' words too) is due again, a test until three versions of it were read since the owner's last
# ruling, and an idea in the comparison (NEW, before the spec commit); what changed after a later ruling is due once more. One whose words are then not those of its last counted reading is
# past its readings (docs/specs/REVIEW-END-SPEC.md): `ready` names each, at exit 0, `brief` too, and face.sh counts the tests of that line for the owner. The comparison waits for the strength
# pass once both have a brief. Of the readers that did not return, those alone are named whose report is still needed: the newest brief of something due, in its words; of whole documents as many as are missing.
# serves: both
set -eu
IFS='
'
D=$(cd "$(dirname "$0")" && pwd); INV=$D/inventory.sh; PRD=$D/prd.sh; RD=.vid/readings; IS=$RD/issued; LIMIT=250000; FMAX=24000
S=$D/../skills; HAVE=''; [ ! -d "$S/vid-create-prd/passes" ] || { HAVE=1; S=$(cd "$S" && pwd); }
CALL='sh "${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh"'; [ -z "$HAVE" ] || CALL="sh \"$D/inventory.sh\""
_t=$D/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"

# The places in their order, and the passes: pass, the place it is due before, what it is shared out by (tests, notes; documents: not), how many whole
# readings, when it is asked for, and its file. `none` is a pass file no reading is asked by: the self-test holds this table against the folders.
places() { echo 'interview pause-1 pause-2 pause-3 technical design-gaps design-lines design-approval architecture tests tests-review consolidation product stages stages-own end'; }
passes() { cat <<'T'
contract-lens	pause-1	documents	3	always	vid-create-prd
thesis-red-team	pause-1	documents	1	always	vid-create-prd
harm-reader	pause-2	notes	1	detail	vid-create-prd
completeness-audit	pause-2	documents	1	always	vid-create-prd
choice-reader	pause-2	documents	1	always	vid-create-prd
wording-lens	pause-3	documents	1	always	vid-create-prd
whole-set-review	pause-3	documents	1	always	vid-create-prd
consistency	design-approval	documents	1	design	vid-design
genus-lens	tests	documents	4	always	vid-test-inventory
merge-review	tests	notes	1	detail	vid-test-inventory
counterexample-lens	tests	tests	1	always	vid-test-inventory
whole-set-review	consolidation	documents	1	always	vid-create-prd
case-reader	consolidation	notes	1	detail	vid-create-prd
final-review	product	tests	1	always	vid-create-prd
final-review	end	tests	1	stages	vid-create-prd
test-author	-	none	0	never	vid-test-inventory
T
}
stop() { echo "ViD readings: $*" >&2; exit 2; }
no() { printf '%s\n' "$*"; exit 1; }

# the open init: IN=1, NEW=1 where its start has `readings=1`, YES=1 where it has `yeses=1`, AT its time, OWN=1 when its own PRD was begun in it
eval "$(awk '/^stage name=init .*state=start( |$)/ { o = 1; n = / readings=1( |$)/; y = / yeses=1( |$)/; w = 0; t = $NF; sub(/^at=/, "", t) } /^stage name=init .*state=end( |$)/ { o = 0 } /^stage name=create-prd .*state=start( |$)/ { w = 1 }
  END { if (o) { if (t !~ /^[0-9TZ:-]+$/) t = ""; print "IN=1 NEW=" n + 0 " YES=" y + 0 " OWN=" w + 0 " AT=" t } else print "IN=0 NEW=0 YES=0 OWN=0 AT=" }' .vid/metrics-events 2> /dev/null || echo 'IN=0 NEW=0 YES=0 OWN=0 AT=')"
SPEC=0; ! { git cat-file -e HEAD:./INVENTORY.md && git cat-file -e HEAD:./checks/inventory.sh; } 2> /dev/null || SPEC=1   # the spec commit is made
DET=$([ ! -f PRD.md ] || awk '/^## /{ exit } /^detail:/{ print 1; exit }' PRD.md)
# adopted: PRD.md was approved to its end before this init began, by the commit its last approval names, or, where that commit is not here, with no PRD begun in this init
adopted() { [ -f PRD.md ] || return 1
  _f=$(sed -n '/^## Ratifications/,/^## Appends/p' PRD.md | awk '/^- .* — final — [0-9a-f]+[ \t]*$/ { c = $NF } END { print c }'); [ -n "$_f" ] || return 1
  if git cat-file -e "$_f^{commit}" 2> /dev/null; then _w=$(TZ=UTC git log -1 --date=format-local:%Y-%m-%dT%H:%M:%SZ --format=%cd "$_f"); [ -n "$AT" ] && [ "$(printf '%s\n%s\n' "$_w" "$AT" | LC_ALL=C sort | sed -n 1p)" = "$_w" ] && [ "$_w" != "$AT" ]
  else [ "$OWN" = 0 ]; fi; }

# answers <all|owner|blind>: the answers of PRD.md in force, one a line; owner: the person's own alone, no draft and none given for them; blind: less those that are about a line of
# the list, whose harm they tell
answers() { [ -f PRD.md ] || return 0; awk -v H="$1" 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  /^```vid-prd-answers/ { b = 1; next } /^```/ { b = 0 } !b { next } /^A-[0-9]+/ { split($0, a, "|"); k = tr(a[1]); sub(/[ \t]+AMENDED$/, "", k); if (!(k in L)) O[++n] = k; L[k] = $0; W[k] = tr(a[2]) }
  END { for (i = 1; i <= n; i++) { k = O[i]; l = L[k]; if (H != "all" && (W[k] != "human" || l ~ /[|][ \t]*delegated:[ \t]*yes/)) continue; if (H == "blind" && l ~ /\(N-[0-9]+\)/) continue
      if (H == "all") { print l; continue } q = index(l, "| Q:"); if (!q) continue; l = substr(l, q + 2); if (match(l, /[ \t]*[|][ \t]*(settles|importance|shown|unchanged|delegated):/)) l = substr(l, 1, RSTART - 1); print k " | " l } }' PRD.md; }
epoch() { answers owner | cksum | tr ' \t' '--'; }

# lists of what is due today, `<pass> TAB <id> TAB <own words>`: the tests, the lines of the list the tests were made from, and those with a harm
tests_now() { _l=$(sh "$INV" lens --lines) || return 2; printf '%s\n' "$_l" | awk -F'\t' '$1 ~ /^(ROW|HOS|RULE)-[0-9]+$/ || $1 ~ /^checklist: / { print "T\t" $1 "\t" $3 }'; }
ended() { [ ! -f NOTES.md ] || awk 'function tr(x) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", x); return x }
  /^[ \t]*N-[0-9]+[ \t]*\|/ { e = ""; for (r = $0; (i = index(r, "|")) > 0; ) { r = substr(r, i + 1); if (tr(r) ~ /^end:/) e = tr(r) } sub(/^end:[ \t]*/, "", e); sub(/none:.*/, "", e)
    if (e ~ /(^|,[ \t]*)(ROW|HOS|RULE)-[0-9]/) print tr(substr($0, 1, index($0, "|") - 1)) }' NOTES.md; }
blind() { [ ! -f NOTES.md ] || awk '/^[ \t]*N-[0-9]+[ \t]*[|]/ && ($0 ~ /[|][ \t]*score:/ || $0 !~ /[|][ \t]*end:[ \t]*none:/) { k = $0; sub(/[|].*/, "", k); gsub(/[ \t]/, "", k); print k }' NOTES.md; }   # one that proved to be no case has no harm

# ideas <H|M|C>: the ideas of NOTES.md that are due a reading, `<id> TAB <its words>`: those with a harm; those a test was made from, with their links and the linked tests' words; the situations
ideas() { case $1 in C) sh "$INV" notes --cases 2> /dev/null | awk '{ gsub(/\t/, " "); k = $0; sub(/ *[|].*/, "", k); if (k != "") print k "\t" $0 }' ;;
  *) { if [ "$1" = H ]; then blind; else ended; fi; } | awk -v M="$1" -v TN="$W/tests" 'function tr(x) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", x); return x } function norm(x) { sub(/-0+/, "-", x); return x }
      BEGIN { while ((getline l < TN) > 0) { split(l, a, "\t"); T[norm(a[2])] = a[3] }
        while ((getline l < "NOTES.md") > 0) if (l ~ /^[ \t]*N-[0-9]+[ \t]*[|]/) { gsub(/\t/, " ", l); n = split(l, a, "|"); k = tr(a[1]); o = ""; e = ""; for (i = 2; i <= n; i++) { x = tr(a[i]); if (x ~ /^end:/) e = x; else if (x !~ /^score:/) o = o x " | " }
          if (M == "M") { o = o e; while (match(e, /(ROW|HOS|RULE)-[0-9]+/)) { x = norm(substr(e, RSTART, RLENGTH)); e = substr(e, RSTART + RLENGTH); if (!((k, x) in Z)) { Z[k, x] = 1; o = o " => " x " " T[x] } } } X[k] = o } }
      { print $1 "\t" X[$1] }' ;; esac; }

# LIB, the one place that says what was read. rd(report) gives 1 when it counts: then TOK holds the files it names, a path only as far as it is that of an issued brief; WHY says what is wrong
# with one that does not. cov(folder, n, ok): of what that brief handed over, CI[1..NC] the lines of the items, CY[i] 1 where it was read, ROLE, WHO 1 where all was, LEFT the files not named
LIB='function norm(x) { if (x !~ /^checklist/) sub(/-0+/, "-", x); return x }
  function rd(f,   l, n, a, i, m, c, t) { split("", TOK); WHY = "it is not there"; c = 0; m = 0
    while ((getline l < f) > 0) { gsub(/[ \t\r*`]+/, " ", l); sub(/^ /, "", l); sub(/[ .]+$/, "", l); if (l !~ /[A-Za-z0-9]/) continue
      if (!m) { m = 1; if (l ~ /^void: *I have read before/) { WHY = "its reader had read before"; break } if (l ~ /^void:/) { WHY = "its reader found words about the work, or this conversation, in what it was given"; break } if (l !~ /^read:/) { WHY = "its first line is not its reader\047s `read: …`"; break }
        WHY = "nothing follows its first line: a finding, or `none`"; sub(/^read:/, "", l); n = split(l, a, /[ ,;]+/); for (i = 1; i <= n; i++) if (a[i] != "") { t = a[i]; m = index(t, ".vid/readings/"); if (m) t = substr(t, m + 14); TOK[t] = 1; m = 1 } }
      else { c = 1; break } }
    close(f); if (c) WHY = ""; return c }
  function named(d, x) { return (x in TOK) || ((d "/" x) in TOK) }
  function cov(d, n, ok,   f, x, q, a, i, j, m, docs, L) { f = ENVIRON["RD"] "/" d "/held-" n; NC = 0; ROLE = LEFT = ""; docs = 1; split("", CI); split("", CY); split("", L)
    while ((getline x < f) > 0) { split(x, q, "\t"); if (q[1] == "role") ROLE = q[2]; else if (q[1] == "file") { if (!named(d, q[2])) { docs = 0; if (!(q[2] in L)) { L[q[2]] = 1; LEFT = LEFT " " q[2] } } } else if (q[1] == "item") CI[++NC] = x } close(f)
    WHO = ok && docs
    for (i = 1; i <= NC; i++) { split(CI[i], q, "\t"); CY[i] = ok && docs; m = split(q[6], a, " "); for (j = 1; j <= m; j++) if (!named(d, a[j])) { CY[i] = 0; if (!(a[j] in L)) { L[a[j]] = 1; LEFT = LEFT " " a[j] } } if (!CY[i]) WHO = 0 } }'

work() { W=$(mktemp -d) && [ -n "$W" ] || exit 2; trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "${W:?}"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "readings.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT; }
_n() { places | tr ' ' '\n' | awk -v p="$1" '$0 == p { print NR }'; }
ready() {
  [ "$NEW" = 1 ] || exit 0
  P=$1; shift; places | tr ' ' '\n' | grep -qxF -- "$P" || stop "no place '$P': $(places)"
  n=$#; i=0; while [ "$i" -lt "$n" ]; do f=$1; shift; [ -f "$f/INVENTORY.md" ] || stop "no plan in '$f'"; set -- "$@" "$(cd "$f" && pwd -P)"; i=$((i + 1)); done
  work; AD=0; ! adopted || AD=1; PN=$(_n "$P")
  # rule 4: the question asked of every item, before the sitting it serves; later, that it was asked at all
  if [ -n "$DET" ]; then for a in requirements:pause-2 tests:tests; do w=${a%:*}; n=$(_n "${a#*:}"); [ "$PN" -ge "$n" ] || continue; [ "$w$AD" != requirements1 ] || continue
      _m=0; sh "$D/readings.sh" check "$w" $([ "$PN" = "$n" ] || echo --once) > "$W/m" 2>&1 || _m=1; [ "$_m" = 0 ] || { cat "$W/m"; tell; exit 1; }; done; fi
  _r=0; due '' "$@" > "$W/o" || _r=$?
  case $_r in 0) [ ! -s "$W/past" ] || cat "$W/past"; exit 0 ;; 1) [ -s "$W/o" ] || stop 'could not run: its own script failed (the error above)'; cat "$W/o"; tell; exit 1 ;; *) stop 'could not run: its own script failed (the error above)' ;; esac
}
# due <pass> [<folder> …]: with no pass, what is missing up to place P, exit 1 with the lines ready() prints; with one, at place P, what its next brief holds, `<id> TAB <versions read>`
# a line, or the one line `-` where no brief of it was written yet. What is past its readings goes into $W/past, as one line
due() {
  LP=$1; shift; : > "$W/past"; : > "$W/now"; : > "$W/tests"
  if [ -f INVENTORY.md ] && [ "$PN" -ge "$(_n tests)" ]; then tests_now > "$W/tests" || return 2; cp "$W/tests" "$W/now"; for f in "$@"; do (cd "$f" && tests_now) > "$W/plan" || { echo "ViD readings: the plan in $f could not be read; it needs its own PRD.md and INVENTORY.md" >&2; return 2; }; F=$f awk -F'\t' '$2 !~ /^checklist/ { print "P\t" $2 "\t" $3 "\t" ENVIRON["F"] }' "$W/plan" >> "$W/now"; done; fi
  if [ -n "$DET" ]; then if [ "$AD" = 0 ] && [ "$PN" -ge "$(_n pause-2)" ]; then ideas H | sed 's/^/H	/' >> "$W/now"; fi
    if [ -f INVENTORY.md ] && [ "$PN" -ge "$(_n tests)" ]; then ideas M | sed 's/^/M	/' >> "$W/now"; [ "$PN" -lt "$(_n consolidation)" ] || ideas C | sed 's/^/C	/' >> "$W/now"; fi; fi
  DS=''; [ ! -d design/screens ] || DS=1; ST=''; [ ! -f STAGES.md ] || ST=1; OV=''; [ ! -f OVERVIEW.md ] || OV=1
  passes > "$W/passes"
  LC_ALL=C P=$P PN=$PN PL="$(places)" AD=$AD DET=$DET DS=$DS ST=$ST OV=$OV SPEC=$SPEC OPEN=$((NEW == 1 && SPEC == 0)) EP=$(epoch) RD=$RD CALL=$CALL W=$W LP=$LP awk -F'\t' "$LIB"'
    function span(L,   n, a, i, j, o, p, q, r) { n = split(L, a, " "); o = ""; for (i = 1; i <= n; i = j + 1) { j = i; p = a[i]; sub(/-[0-9]+$/, "", p); while (j < n) { q = a[j]; r = a[j + 1]; sub(/^.*-/, "", q); sub(/^.*-/, "", r); if (a[j + 1] !~ ("^" p "-[0-9]+$") || r + 0 != q + 1) break; j++ }
        o = o (o == "" ? "" : ", ") a[i] (j > i ? " to " a[j] : "") } return o }
    function short(L,   s) { s = span(L); gsub(/\035/, " ", s); return length(s) > 160 ? substr(s, 1, 150) " …" : s }
    # want(id, v): a thing that is still to be read, v versions of it were
    function want(id, v, f) { if (LP != "") { print id "\t" v + 0 "\t" (f == "" ? "-" : f); return } gsub(/ /, "\035", id); MISS = MISS (MISS == "" ? "" : " ") id; NM++ }
    function miss(k, w, c) { if (FIRST == "") { FIRST = PASS[k] " " w; CMD = c; FK = k } else LATER = LATER (LATER == "" ? "" : ", ") PASS[k] }
    # seen(g, id, w): this test, with these words, was read by the group g (a pass and its place), in the project or in a plan; else VC, how many versions since the last ruling
    function seen(g, id, w, pl) { return same(g, id, w, pl) || ((id ~ /^(ROW|HOS|RULE)-/ || (g ~ /^merge-review/ && E["OPEN"] == 1)) && VC[g, (pl == "" ? "-" : pl), id] >= 3) }
    function same(g, id, w, pl,   i) { if ((g, "-", id) in LW && LW[g, "-", id] == w) return 1; if (pl != "" && (g, pl, id) in LW && LW[g, pl, id] == w) return 1
      if (pl == "") for (i = 1; i <= npl; i++) if ((g, PLAN[i], id) in LW && LW[g, PLAN[i], id] == w) return 1; return 0 }
    # past(g, id, w, raw): one that is seen by the limit alone, and whose words no other pass over the tests read last
    function past(g, id, w, raw) { if (E["OPEN"] != 1 || (id in PD) || same(g, id, w, "") || ((id in LT) && LT[id] == w)) return; PD[id] = 1; if (id ~ /^N-/) PN = PN (PN == "" ? "" : ", ") raw; else PT = PT (PT == "" ? "" : ", ") raw }
    # newest(g, pl, id, w): the newest brief that holds it, where it handed out these words, is one to wait for
    function newest(g, pl, id, w) { if ((g, pl, id) in NH && NWD[g, pl, id] == w) WAIT[g, NH[g, pl, id]] = 1 }
    # out(g, kind): the reports of kind 1 (not there), 2 (in part), 3 (counts for nothing) or 4 (its reader had read before) that are still needed; whole(g, role, n): of the unfinished briefs of whole documents the newest n are
    function out(g, kind,   u, o) { o = ""; for (u = 1; u <= nu; u++) if (UG[u] == g && UK[u] == kind && (g, UH[u]) in WAIT) o = o UM[u]; return o }
    function whole(g, role, n,   u) { for (u = nu; u && n > 0; u--) if (UG[u] == g && UR[u] == role && !((g, UH[u]) in WH) && !((g, UH[u]) in WAIT)) { WAIT[g, UH[u]] = 1; n-- } }
    # note(k, m): a report of kind k that is no whole reading, kept with its words m
    function note(k, m) { nu++; UG[nu] = g; UH[nu] = h; UR[nu] = ROLE; UK[nu] = k; UM[nu] = " " m }
    BEGIN { for (x in ENVIRON) E[x] = ENVIRON[x]; LP = E["LP"]; n = split(E["PL"], a, " "); for (i = 1; i <= n; i++) ORD[a[i]] = i
      while ((getline l < (E["W"] "/passes")) > 0) { split(l, a, "\t"); if (a[2] == "-") continue; np++; PASS[np] = a[1]; AT[np] = a[2]; KIND[np] = a[3]; KD[a[1]] = a[3]; MIN[np] = a[4]; WHEN[np] = a[5] }
      # the briefs and what came back; a strength reading serves the list and the plans alike
      while ((getline l < (E["RD"] "/issued")) > 0) { if (split(l, a, "\t") < 8) continue; g = a[2] SUBSEP (a[2] == "counterexample-lens" ? "tests" : a[3]); h = a[7] "/" a[8]
        if (!((g, h) in HB)) { HB[g, h] = 1; NB[g]++; BR[g, NB[g]] = h; RND[h] = a[4] }
        if (a[5] != "-" && !(a[5] in PS)) { PS[a[5]] = 1; PLAN[++npl] = a[5] }
        rep = ".vid/reviews/" a[1]; ok = rd(rep); cov(a[7], a[8], ok)
        if (!ok) { if (WHY == "its reader had read before") note(4, a[1]); else if (WHY != "it is not there") note(3, a[1] " (" WHY ")"); else if (a[1] ~ /-agent\.md$/) note(1, a[1]) }
        if (WHO && !((g, h) in WH)) { WH[g, h] = 1; if (ROLE == "whole") WHOLE[g]++; if (ROLE == "second") SEC[g]++ } if (ok && !WHO) note(2, a[1] " (" (length(LEFT) > 90 ? substr(LEFT, 2, 80) " …" : substr(LEFT, 2)) ")")
        for (i = 1; i <= NC; i++) { split(CI[i], q, "\t"); id = q[2]; NH[g, a[5], id] = h; NWD[g, a[5], id] = q[3]; if (!CY[i]) continue; if (KD[a[2]] == "tests") LT[id] = q[3]
          if (a[6] == E["EP"] && !(((g, a[5], id) in LE) && LE[g, a[5], id] == E["EP"] && LW[g, a[5], id] == q[3])) VC[g, a[5], id]++
          LW[g, a[5], id] = q[3]; LE[g, a[5], id] = a[6] }
        # the findings of a strength or a final reading, by their targets
        if (ok && a[2] ~ /^(counterexample-lens|final-review)$/) { fg = a[2] SUBSEP a[3] SUBSEP a[5]; if (!(fg in FG)) { FG[fg] = 1; FGL[++nfg] = fg; FP[nfg] = a[2]; FA[nfg] = a[3]; FN[nfg] = a[5] } FR[fg] = FR[fg] " .vid/reviews/" a[1]
          nl = 0; while ((getline x < rep) > 0) { if (x !~ /[A-Za-z0-9]/) continue; if (!nl++) continue; t = target(x); if (t !~ /[A-Z]-[0-9]/ && t ~ /[A-Za-z]+[.](md|css)/) TG[fg, "file"] = 1; while (match(t, /[A-Z]+-[0-9]+/)) { id = norm(substr(t, RSTART, RLENGTH)); t = substr(t, RSTART + RLENGTH); if (id !~ /^(A|F|OQ)-/) TG[fg, id] = 1 } } close(rep) }
      }
      while ((getline l < "PRD.md") > 0) if (l ~ /^[ \t]*F-[0-9]+[ \t]*\|[ \t]*(strength|final)[ \t]*\|/) { split(l, a, "|"); ps = (a[2] ~ /strength/) ? "counterexample-lens" : "final-review"; REC[ps, "file"] = 1; t = a[4]; while (match(t, /[A-Z]+-[0-9]+/)) { REC[ps, norm(substr(t, RSTART, RLENGTH))] = 1; t = substr(t, RSTART + RLENGTH) } }
    }
    # target(x): the field of a finding that says what it is about: before its severity where that one names something, else after it; with no severity the first
    function target(x,   n, a, i) { n = split(x, a, "|"); if (n < 2) return ""; for (i = 1; i <= n && i <= 4; i++) if (a[i] ~ /(blocking|advisory|critical|major|minor)/) return (i > 1 && a[i - 1] ~ /[A-Z]-[0-9]|^[ \t]*[A-Za-z-]+[.](md|css)/ && a[i - 1] !~ /^[ \t]*F-[0-9]+[ \t]*$/) ? a[i - 1] : (i < n ? a[i + 1] : ""); return a[1] }
    $1 == "P" { NP++; PI[NP] = norm($2); PO[NP] = $2; PW[NP] = $3; PF[NP] = $4; next }
    { NW[$1]++; IT[$1, NW[$1]] = $2; IW[$1, NW[$1]] = $3 }
    END { # both have begun: what the strength pass owes first, since its repairs bring the ideas back
      if (NB["merge-review" SUBSEP "tests"] && NB["counterexample-lens" SUBSEP "tests"]) for (k = 1; k < np; k++) if (PASS[k] == "merge-review" && PASS[k + 1] == "counterexample-lens") { PASS[k] = PASS[k + 1]; KIND[k] = KIND[k + 1]; WHEN[k] = WHEN[k + 1]; PASS[k + 1] = "merge-review"; KIND[k + 1] = "notes"; WHEN[k + 1] = "detail"; break }
      for (k = 1; k <= np; k++) { if (LP != "") { if (PASS[k] != LP || AT[k] != E["P"]) continue } else { if (ORD[AT[k]] > E["PN"] + 0) continue; if (E["AD"] == 1 && ORD[AT[k]] <= ORD["pause-3"]) continue
        w = WHEN[k]; if ((w == "detail" && E["DET"] == "") || (w == "design" && E["DS"] == "") || (w == "stages" && E["ST"] == "")) continue }
        g = PASS[k] SUBSEP AT[k]; MISS = ""; NM = 0; tot = 0; cmd = "lens --brief " PASS[k]; what = KIND[k]
        t = PASS[k] == "harm-reader" ? "H" : PASS[k] == "merge-review" ? "M" : PASS[k] == "case-reader" ? "C" : "T"; if (WHEN[k] == "detail" && !NB[g] && !NW[t]) continue
        if (!NB[g]) { if (LP != "") print "-"; else miss(k, "has not run", cmd); continue }
        live = (PASS[k] == "counterexample-lens" || (PASS[k] == "final-review" && AT[k] == "end") || E["SPEC"] == 0)   # after the spec commit the list and the ideas were read
        # a reader of documents has read all or nothing: then the whole goes out again, to one in the same place
        if (WHOLE[g] < (what == "notes" ? 0 : MIN[k])) { if (LP != "") print (what == "documents" ? "-" : "table"); else if (MIN[k] > 1) miss(k, "has " WHOLE[g] + 0 " whole reports of the " MIN[k] " it needs at least", cmd); else if (what == "documents") miss(k, "is not done: no reader read all it was given", cmd); else want("the documents among themselves") }
        if (what == "documents") { if (PASS[k] == "choice-reader" && WHOLE[g] && E["OV"] != "" && !SEC[g]) { if (LP != "") print "OVERVIEW.md"; else miss(k, "has not read the texts of OVERVIEW.md", cmd " --round 2") } continue }
        if (live) for (i = 1; i <= NW[t]; i++) { id = IT[t, i]; if (id ~ /^checklist: / && PASS[k] != "counterexample-lens") continue; tot++; if (seen(g, norm(id), IW[t, i], "")) { past(g, norm(id), IW[t, i], id); continue } newest(g, "-", norm(id), IW[t, i])
            want(LP == "" && id ~ /^checklist: / ? "\"" substr(id, 12, 50) "\"" : id, VC[g, "-", norm(id)]) }
        if (NM) miss(k, "has not read " NM " of " tot ": " short(MISS), cmd)
        else if (PASS[k] == "counterexample-lens") for (i = 1; i <= NP; i++) { if (!seen(g, PI[i], PW[i], PF[i]) && !seen(g, PI[i], PW[i], "")) { newest(g, PF[i], PI[i], PW[i]); want(PO[i], VC[g, PF[i], PI[i]], PF[i]); if (LP != "") continue; if (NM == 1) fo = PF[i]; else if (PF[i] != fo) { NM--; sub(/ [^ ]*$/, "", MISS) } } if (i == NP && NM) miss(k, "has not read " NM " new tests of the plan in " fo ": " short(MISS), cmd " --in " fo) } }
      if (PT PN != "") print "Changed after the last reading and not read again: " PT (PT != "" && PN != "" ? "; " : "") PN ". No further reading is asked; the sitting gives the owner the count." > (E["W"] "/past")
      if (LP != "") exit 0
      # the findings of an earlier place, where its pass has no row in PRD.md that is about any of the same things
      for (i = 1; i <= nfg; i++) { fg = FGL[i]; at = FA[i]; if (FIRST != "") break; if (!(ORD[at] < E["PN"] + 0 || (at == "end" && E["P"] == "end"))) continue
        any = hit = 0; for (x in TG) { split(x, a, SUBSEP); if (a[1] SUBSEP a[2] SUBSEP a[3] == fg) { any = 1; if ((FP[i], a[4]) in REC) hit = 1 } }
        if (!any || hit || (FN[i] != "-" && !picked(FN[i]))) continue
        print "ViD: not yet: the findings of the " FP[i] " before " (at == "end" ? "the hand-back" : "`" at "`") " have no row in PRD.md. Next: write each under `## Findings`, `F-<n> | " (FP[i] == "final-review" ? "final" : "strength") " | …` (vid-create-prd, \"The findings record\"), from" FR[fg]; exit 1 }
      if (FIRST == "") exit 0
      print "ViD: not yet: the reading " FIRST ". Next: " E["CALL"] " " CMD (MIN[FK] > 1 ? " \"<an expert>\" …" : "")
      g = PASS[FK] SUBSEP AT[FK]; whole(g, "whole", MIN[FK] - WHOLE[g]); if (WHOLE[g]) whole(g, "second", 1 - SEC[g]); OUT = out(g, 1); PART = out(g, 2); BAD = out(g, 3); OLD = out(g, 4)
      if (OUT != "") print "Its readers that have not returned:" OUT ". Wait for them; where one died, the same command gives a new brief for what is left."
      if (PART != "") print "Read in part, with the files not named:" PART ". The same command gives a new brief for what is left."
      if (OLD != "") print "Its reader had read before:" OLD ". The same command gives a new brief: give it to a helper started anew."
      if (BAD != "") print "These count for nothing:" BAD ". Ask that reader to put its own report right; if it cannot, the same command gives a new brief. Never write a line of it yourself."
      if (LATER != "") print "After it: " LATER "."
      exit 1 }
    # picked(f): the plan whose new tests the list holds now, as one of its readers read them
    function picked(f,   i) { for (i = 1; i <= NW["T"]; i++) if (("counterexample-lens" SUBSEP "tests", f, norm(IT["T", i])) in LW && LW["counterexample-lens" SUBSEP "tests", f, norm(IT["T", i])] == IW["T", i]) return 1; return 0 }' "$W/now"
}
tell() { echo 'Do it now, then go on where you were. Say to the owner, in their language, no more than: "A check of the plan comes first. I am having it done now, and then I ask you."'; }

# kept, said: what the strength pass has read, for `inventory.sh lens`, its --read and an older init's question, by the same look at the same reports
kept() { [ -f "$IS" ] || return 0; LC_ALL=C RD=$RD ONLY=$(for f in "$@"; do printf '%s\n' "${f##*/}"; done) awk "$LIB"' BEGIN { n = split(ENVIRON["ONLY"], o, "\n"); for (i = 1; i <= n; i++) if (o[i] != "") O[o[i]] = 1
    while ((getline l < (ENVIRON["RD"] "/issued")) > 0) { split(l, a, "\t"); if (a[2] != "counterexample-lens" || (n && !(a[1] in O)) || !rd(".vid/reviews/" a[1])) continue
      cov(a[7], a[8], 1); for (i = 1; i <= NC; i++) if (CY[i]) { split(CI[i], q, "\t"); print q[5] "\t" (q[2] ~ /^checklist: / ? "-" : q[3] q[4]) } } }'; }
said() { [ -f "$IS" ] || return 0; LC_ALL=C RD=$RD awk "$LIB"' BEGIN { while ((getline l < (ENVIRON["RD"] "/issued")) > 0) { split(l, a, "\t"); x = "-"; if (a[2] ~ /^(counterexample-lens|merge-review)$/ && a[5] == "-" && rd(".vid/reviews/" a[1])) { cov(a[7], a[8], 1); o = ""; c = ""
      if (ROLE == "whole") { if (WHO) o = " table" } else for (i = 1; i <= NC; i++) if (CY[i]) { split(CI[i], q, "\t"); if (q[2] ~ /^checklist/) c = " checklist"; else o = o " " q[5] } if (o c != "") x = "read:" o c } print a[1] "\t" x } }'; }

# ask <requirements|tests>, asked <which> [<id> …], check <which> [--once] (rule 4): "How could this still be broken?", asked of every requirement and invariant in force, once when the
# requirements are written and once when the making of the tests begins, under PRD.md's `detail:`. .vid/asked keeps `begin TAB <which> TAB <the last line of NOTES.md then>` while a question is open, and
# `<which> TAB <id> TAB <note or nothing> TAB <its words>` once it is closed: a statement of who thought about it, no proof. Asked again: an item that is new or whose words changed, alone. check: exit 1
# with the items that have no answer to that question as they stand now; --once, only where it was never asked.
ask_items() { sh "$PRD" --effective PRD.md | awk '/^(REQ|INV)-[0-9]+/ && !/[|][ \t]*phase:[ \t]*later/ { n = split($0, a, "|"); k = a[1]; gsub(/[ \t]/, "", k); w = a[4]; for (i = 5; i <= n; i++) if (a[i] !~ /^[ \t]*[a-z_-]+:/ || a[i] ~ /^[ \t]*(fail-if|table):/) w = w "|" a[i]; gsub(/[ \t]+/, " ", w); print k "\t" w }'; }
ask() { AQ=.vid/asked; WH=${1:-}; MODE=$C; case $WH in requirements|tests) ;; *) stop "notes --$MODE takes \`requirements\` or \`tests\`" ;; esac; shift; ONCE=''; NOTHING=''
  if [ "$MODE" = check ]; then ONCE=${1:-}; else for a in "$@"; do NOTHING="$NOTHING $a"; done; fi
  [ -f PRD.md ] || stop 'no PRD.md here'; [ -n "$DET" ] || { [ "$MODE" = check ] || echo 'ViD notes: nothing to ask: PRD.md has no `detail:` line'; exit 0; }
  [ "$MODE" != check ] || [ -z "$ONCE" ] || ! grep -q "^$WH	" "$AQ" 2> /dev/null || exit 0
  work; ask_items > "$W/items" || stop 'PRD.md could not be read (prd.sh --effective)'; [ -f "$AQ" ] || { mkdir -p .vid; : > "$AQ"; }; [ -f NOTES.md ] && cp NOTES.md "$W/notes" || : > "$W/notes"
  _r=0; WH=$WH MODE=$MODE NOTHING=$(printf '%s' "$NOTHING" | tr ',;\n' '   ') CALL=$CALL AQ=$AQ N=$W/notes O=$W/asked awk -F'\t' 'function norm(x) { sub(/-0+/, "-", x); return x }
    BEGIN { w = ENVIRON["WH"]; m = ENVIRON["MODE"]; base = -1; while ((getline l < ENVIRON["AQ"]) > 0) { n = split(l, a, "\t"); if (a[1] == "begin" && a[2] == w) { base = a[3] + 0; continue } keep[++nk] = l; if (a[1] == w) { any = 1; D[a[2]] = a[4] } }
      while ((getline l < ENVIRON["N"]) > 0) if (match(l, /^[ \t]*N-[0-9]+[ \t]*[|]/)) { k = substr(l, 1, RLENGTH); gsub(/[^0-9]/, "", k); k += 0; if (k > max) max = k; NL[++nn] = l; NO[nn] = k }
      n = split(ENVIRON["NOTHING"], a, " "); for (i = 1; i <= n; i++) if (a[i] != "") { G[norm(a[i])] = 1; GI[norm(a[i])] = a[i] } }
    { id[++ni] = $1; wd[ni] = $2; IN[norm($1)] = 1 }
    function open(i) { return !(id[i] in D) || D[id[i]] != wd[i] }
    END { asked = (base >= 0); if (base < 0) base = (w == "requirements" && !any) ? 0 : max
      for (i = 1; i <= nn; i++) if (NO[i] > base) { l = NL[i]; split(l, a, "|"); k = a[2]; while (match(k, /(REQ|INV)-[0-9]+/)) { NEW[norm(substr(k, RSTART, RLENGTH))] = 1; k = substr(k, RSTART + RLENGTH) } }
      for (i = 1; i <= ni; i++) if (open(i)) { no++; L = L "\n" id[i] " |" wd[i]; I = I " " id[i]; k = norm(id[i]); if (!(k in NEW) && !(k in G)) { nm++; if (nm <= 12) M = M " " id[i] } }
      cmd = ENVIRON["CALL"] " notes --ask " w
      if (m == "check") { if (!no) exit 0; print "ViD: not yet: \"How could this still be broken?\" was not asked of " no " of " ni " requirements (" (w == "tests" ? "at the making of the tests" : "once they were written") "):" (length(I) > 160 ? substr(I, 1, 150) " …" : I) ". Next: " cmd; exit 1 }
      if (m == "ask") { if (!no) { print "ViD notes: nothing to ask: every requirement in force was asked as it stands now"; exit 0 }
        for (i = 1; i <= nk; i++) print keep[i] > ENVIRON["O"]; print "begin\t" w "\t" base > ENVIRON["O"]; print "Of each of these " no ": how could this still be broken? Write each idea as a new line of NOTES.md." L
        print "\nThen: " ENVIRON["CALL"] " notes --asked " w " <the ids where nothing new came>. An id there is as good as an idea: never make one up."; exit 0 }
      if (!asked && no) { print "ViD notes: refused — the question was not put yet. Next: " cmd; exit 1 }
      for (k in G) if (!(k in IN)) { print "ViD notes: refused — " GI[k] " is no requirement in force. Next: the same call without it"; exit 1 }
      if (nm) { print "ViD notes: refused — nothing says that it was thought about:" M (nm > 12 ? " and " nm - 12 " more" : "") ". Next: a new line in NOTES.md for each, or its id in this call where nothing came: that is as good as an idea."; exit 1 }
      for (i = 1; i <= nk; i++) { split(keep[i], a, "\t"); if (a[1] == w) { for (j = 1; j <= ni; j++) if (id[j] == a[2]) break; if (j > ni || open(j)) continue } print keep[i] > ENVIRON["O"] }
      for (i = 1; i <= ni; i++) if (open(i)) { k = (norm(id[i]) in NEW) ? "note" : "nothing"; C[k]++; print w "\t" id[i] "\t" k "\t" wd[i] > ENVIRON["O"] }
      if (no) print "ViD notes: asked of " no ": a new idea for " C["note"] + 0 ", nothing new for " C["nothing"] + 0; else print "ViD notes: nothing was open" }' "$W/items" || _r=$?
  [ "$_r" = 0 ] || exit "$_r"; [ ! -f "$W/asked" ] || cp "$W/asked" "$AQ"; exit 0; }

# step <cut|one|end> (rule 5): the two questions of the stages' sitting that were forgotten. cut, STAGES.md comes in, and one, the cut keeps one stage: stage 0 was answered; end: init ends, the
# readings done and, with two stages or more, stage 0 counted, the test site answered
step() { EV=.vid/metrics-events; HERE_ST="sh checks/stages.sh"
  case ${1:-} in cut|one) ! grep -q '^stage-0 answer=' "$EV" || return 0
      no "ViD: not yet: the owner's answer on stage 0, the technical first stage, is not recorded. Next: ask it on its own if it was not asked (vid-stage, \"Stage 0\"), then $HERE_ST stage-0 yes|no --words \"<the owner's words>\"" ;;
    end) sh "$D/readings.sh" ready end || exit 1; [ -f STAGES.md ] && [ "$(grep -Ec '^[[:space:]]*STAGE-[0-9]+[[:space:]]*[|]' STAGES.md)" -ge 2 ] || return 0; ! grep -q '^staging-auth state=' "$EV" || return 0
      no "ViD: not yet: the owner's answer on the test site is not recorded. Next: ask it on its own if it was not asked (vid-stage, \"The standing staging authorization\"), then $HERE_ST staging-auth on|off --words \"<the owner's words>\"" ;;
  esac; }

# plan, yes: the head of this file
plan() { work; mkdir "$W/p"
  for _f in PRD.md INVENTORY.md STAGES.md; do if [ "$1" = : ]; then git show ":$_f" > "$W/p/$_f" 2> /dev/null || rm -f "$W/p/$_f"; else [ ! -f "$1/$_f" ] || cat "$1/$_f" > "$W/p/$_f"; fi; done
  : > "$W/then"; [ -z "${2:-}" ] || cat > "$W/then"; [ -f "$W/p/PRD.md" ] || stop "no plan of stages can be read in '$1'"
  [ ! -f "$W/p/STAGES.md" ] || { awk 'FILENAME == ARGV[1] { n = split($0, a, /[ \t]+/); for (i = 1; i <= n; i++) if (a[i] ~ /^at:/) { split(substr(a[i], 4), b, "="); if (!(b[1] in P)) P[b[1]] = b[2] } next }
      /^[ \t]*STAGE-0+[ \t]*[|]/ { next } /^[ \t]*row:.*->[ \t]*STAGE-0+[ \t]*$/ { k = $0; sub(/^[ \t]*row:[ \t]*/, "", k); sub(/[ \t]*->.*/, "", k); if (k in P) print "row: " k " -> STAGE-" P[k]; next } { print }' "$W/then" "$W/p/STAGES.md" > "$W/s"; mv "$W/s" "$W/p/STAGES.md"
    sed -nE 's/^[[:space:]]*row:[[:space:]]*([A-Z]+-[0-9]+)[[:space:]]*->[[:space:]]*STAGE-([0-9]+)[[:space:]]*$/at:\1=\2/p' "$W/p/STAGES.md" > "$W/at"; }
  ( cd "$W/p"; unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX; GIT_CEILING_DIRECTORIES=$(cd .. && pwd -P); export GIT_CEILING_DIRECTORIES; sh "$D/stages.sh" table ) 2> /dev/null > "$W/t" || :
  awk '$1 == "nstages" { y = 1; K = $2 + 0 } $1 == "item" && $2 ~ /^REQ-/ && $3 != "later" { I[++n] = $2; S[n] = $3 } $3 ~ /^[0-9]+$/ && $1 == "obl" && $4 ~ /^(ROW|RULE|HOS)$/ { E[$3 + 0]++ }
    END { if (!y) exit 1; if (!K) { K = 1; for (i = 1; i <= n; i++) S[i] = 1 } for (i = 1; i <= n; i++) if (S[i] != "-") r = r I[i] "=" S[i] " "; for (s = 1; s <= K; s++) r = r "tests:" s "=" E[s] + 0 " "; printf "%s", r }' "$W/t" > "$W/line" || stop "no plan of stages can be read in '$1'"
  [ ! -f "$W/at" ] || tr '\n' ' ' < "$W/at" >> "$W/line"; echo >> "$W/line"; [ -n "${2:-}" ] || { cat "$W/line"; return 0; }
  awk 'function rd(s,   a, b, i, n) { split("", V); T = ""; n = split(s, a, " "); for (i = 1; i <= n; i++) { if (a[i] ~ /^at:/) continue; split(a[i], b, "="); if (b[1] ~ /^tests:/) T = T (T == "" ? "" : ", ") b[2]; else V[b[1]] = b[2] } }
    NR == FNR { rd($0); for (k in V) N[k] = V[k]; now = T; m = split($0, O, " "); next }
    { rd(substr($0, index($0, "\t") + 1)); c = g = 0; split("", G); split("", H)
      for (i = 1; i <= m; i++) { k = O[i]; sub(/=.*/, "", k); if (!(k in V) || !(k in N) || V[k] == N[k]) continue; c++; x = "stage " V[k] " to " N[k]; if (!(x in G)) H[++g] = x; G[x] = G[x] k ", " }
      if (seen++ && (c > best || c == best && T != now)) next
      best = c; then = T; t = ""; for (i = 1; i <= g; i++) t = t (i > 1 ? "; " : "") G[H[i]] H[i] }
    END { if (best) { print t; exit 1 } if (seen && then != now) print "ViD: tell the owner: \"Tests by stage are now " now "; in the plan you picked they were " then ". No requirement changed its stage.\"" }' "$W/line" "$W/then"; }
yes() { _a=.vid/face/agreed; case $1 in product) _t='The whole product: '; _w='the whole product was' _e=product ;; stages) _t='The stages: '; _w='the stages were'; _e='stages <the picked plan'"'s folder>" ;; *) stop 'yes takes product or stages' ;; esac
  grep -qF "9	$_t" "$_a" 2> /dev/null || no "$_w never put to the owner. Next: face.sh write $1 <file>, ask, end your turn; after the answer face.sh end $_e, then this ${2:-commit}"
  [ "$1" = stages ] && grep -q '^plan ' "$_a" || return 0
  _r=0; _m=$(grep '^plan ' "$_a" | sh "$D/readings.sh" plan : against 2> /dev/null) || _r=$?   # what cannot be read is the stage court's to refuse
  [ "$_r" != 1 ] || no "these stand in another stage than in the plan the owner picked: $_m. Next: put them back as that plan has them; or pages.sh cuts again, write stages, ask, end your turn, after the answer face.sh end $_e, then this ${2:-commit}. Where the owner's own words asked for exactly this: face.sh end stages <folder> \"<those words>\", then this ${2:-commit}"
  [ "$_r" != 0 ] || [ -z "$_m" ] || printf '%s\n' "$_m"; }

# own: the choices ViD made and marked as its own, one a line, the one rule for their number (still) and for their list on the project's page (overview.sh): its own answers in force,
# `a TAB <question> TAB <answer>`, and the tests of the list that say so, `t TAB <the words that say it>`
own() { answers all | awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(/\t/, " ", s); return s } $2 ~ /model/ { q = a = ""; for (i = 3; i <= NF; i++) { x = tr($i); if (x ~ /^Q:/) q = tr(substr(x, 3)); else if (x ~ /^A:/) a = tr(substr(x, 3)) } print "a\t" q "\t" a }'
  [ ! -f INVENTORY.md ] || awk -F'|' -v K="(ViD's choice" 'index($0, K) { x = $0; for (i = 1; i <= NF; i++) if (index($i, K)) { x = $i; break } gsub(/\t/, " ", x); gsub(/^ +| +$/, "", x); print "t\t" x }' INVENTORY.md; }

# still (rule 5): what is open in the record, counted, in one line for the sittings `tests`, `product` and `stages`: open questions; findings that ask for the owner's decision, in the readers' reports,
# with no finding of that pass in PRD.md about any of the same things; tests that wait for a decision; choices ViD made and marked as its own (own), and where they are listed, when the project's
# page reads the same texts as stand here (APP-SAYS 6)
still() { [ -f PRD.md ] || return 0; work
  _q=$(sh "$PRD" --report PRD.md 2> /dev/null | sed -n 's/.*[ (]open-OQs=\([0-9]*\).*/\1/p' | sed -n 1p); _w=0
  [ ! -f INVENTORY.md ] || { _w=$(grep -Ec '[|][[:space:]]*owed:[[:space:]]*owner-decision' INVENTORY.md || :); }
  _c=$(own | grep -c . || :); _l=''; [ "$_c" = 0 ] || [ ! -f "$D/overview.sh" ] || ! sh "$D/overview.sh" same > /dev/null 2>&1 || _l=1
  _f=$(RD=$RD awk "$LIB"'BEGIN { P["red-team"] = "thesis-red-team"; P["audit"] = "completeness-audit"; P["review"] = "whole-set-review"; P["strength"] = "counterexample-lens"; P["final"] = "final-review"
      while ((getline l < "PRD.md") > 0) if (l ~ /^[ \t]*F-[0-9]+[ \t]*[|]/) { split(l, a, "|"); p = a[2]; gsub(/[ \t]/, "", p); if (p in P) p = P[p]; t = a[4]; while (match(t, /[A-Z]+-[0-9]+/)) { R[p, norm(substr(t, RSTART, RLENGTH))] = 1; t = substr(t, RSTART + RLENGTH) } }
      while ((getline l < (ENVIRON["RD"] "/issued")) > 0) { split(l, a, "\t"); f = ".vid/reviews/" a[1]; if (!rd(f)) continue
        while ((getline x < f) > 0) { if (x !~ /needs_owner/ || x ~ /needs_owner: *no/ || !index(x, "|")) continue; t = x; sub(/evidence:.*/, "", t); any = hit = 0; while (match(t, /[A-Z]+-[0-9]+/)) { k = norm(substr(t, RSTART, RLENGTH)); t = substr(t, RSTART + RLENGTH); if (k ~ /^F-/) continue; any = 1; if ((a[2], k) in R) hit = 1 }
          if (any && !hit) n++ } close(f) } print n + 0 }' < /dev/null)
  awk -v q="${_q:-0}" -v f="$_f" -v w="$_w" -v c="$_c" -v l="$_l" 'function s(n, a, b) { return n " " (n == 1 ? a : b) } BEGIN { print s(q, "open question", "open questions") ", " s(f, "finding of a review that waits for you", "findings of the reviews that wait for you") ", " s(w, "test that waits for a decision", "tests that wait for a decision") ", " s(c, "choice ViD made and marked as its own", "choices ViD made and marked as its own") (l ? ", listed on the project’s page under Summary, “How sure is it?”" : "") }'; }

[ $# -gt 0 ] || stop 'usage — through inventory.sh lens --ready | --brief'
C=$1; shift
case $C in
  ready) [ $# -ge 1 ] || stop 'ready takes a place'; ready "$@" ;;
  kept) kept "$@" ;;
  said) said ;;
  passes) passes ;;
  ask|asked|check) ask "$@" ;;
  step) [ "$NEW" = 0 ] || step "$@"; [ "$YES:${1:-}" != 1:one ] || yes stages call ;;
  plan) [ $# -ge 1 ] || stop 'plan takes a folder, or :'; [ "$YES" = 1 ] || exit 0; plan "$@" ;;
  yes) [ $# -ge 1 ] || stop 'yes takes product or stages'; [ "$YES" = 1 ] || exit 0; yes "$@" ;;
  open) [ "$NEW" = 1 ] || exit 0; still ;;
  own) own ;;
  brief) . "$D/lib/reading-brief.sh" ;;
  *) stop "unknown word '$C'" ;;
esac
exit 0
