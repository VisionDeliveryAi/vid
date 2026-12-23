#!/bin/sh
# Purpose: the end of a ticket-mode run, computed (v0.26.10.27.4, stage 8.3, R2, R3). Completion is read from ViD's records alone, never
# asserted: close.sh endconds gives each unmet condition (1 the final stage's newest candidate closed, none due; 2 every row decided;
# 3 every live requirement's newest grade current, no grade ask out; 4 no ticket open; 5 no question open; 6 every finding ruled).
#   complete           writes the completion report, .vid/decide/completion.md, met or unmet, and beside it (BL-B5) its outcome in one
#                      line, .vid/decide/completion.outcome, `met` or `unmet <n>`; only a met one also writes `run: complete`
#                      in RUN-STATE and the event `run state=complete`. Prints `complete`, or `unmet <n>` then each unmet condition
#                      GM-4 K4 (decided for the owner): in GitHub manual the report alone, met or unmet: no `run: complete` and no event
#   complete --check   the same computation, writing nothing (the watcher's, R5): exit 0 when complete, 1 with the first unmet line
# The report, in develop's order, each line naming its evidence by id or "unverified": the rows headline (rows by state, never tests);
# completion; what shipped by requirement, with its newest grade and that grade's candidate; what is proved, and where (the testing
# strategy, part P: places, below), with the deploy-owed rows ("N rows at deploy"), the later items ("M later") and the findings that escaped; the rule rows' newest covers: counts; the metrics roll-up (each ticket's cost line, the flags,
# regressions); the findings for the owner's ruling; the decisions ViD made on the owner's behalf (0.26.10.29.5, DP-1 R4: every answer
# not given by the owner, the queue's and the held-row rulings, with who gave it, and the DECISIONS.md lines with origin: proposal); every open question. It is no
# production okay. Run at the top of ViD's repository.
# Usage: sh checks/end.sh complete [--check]
# serves: tickets (0.26.10.28.4, M9)
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
[ -f .vid/RUN-STATE.md ] || { echo "ViD end: run it at the top of ViD's repository" >&2; exit 2; }
[ "${1:-}" = complete ] || { echo 'usage: sh checks/end.sh complete [--check]' >&2; exit 2; }
CHK=no; [ "${2:-}" = --check ] && CHK=yes
D=.vid/decide; HAND=.vid/tw/handed; RS=.vid/RUN-STATE.md; TAB=$(printf '\t'); mkdir -p .vid/round
T=$(mktemp -d "$PWD/.vid/round/end.XXXXXX"); trap 'rm -rf "$T"' EXIT
# GM-4 E12 (GM M3): in GitHub manual PRD.md and STAGES.md read at the applied commit (lib.sh applied), copied into $T/spec (a file the
# commit lacks, absent), so the report carries no pending change; else the working tree. sf <file>, the path to read
if manual; then SPD=$T/spec; mkdir -p "$SPD"; _sa=$(applied); for _f in PRD.md STAGES.md INVENTORY.md; do { [ -n "$_sa" ] && git show "$_sa:./$_f" > "$SPD/$_f" 2>/dev/null; } || rm -f "$SPD/$_f"; done; else SPD=$PWD; fi
sf() { printf '%s/%s\n' "$SPD" "$1"; }
[ "$CHK" = yes ] || sh "$HERE/queue.sh" sync > /dev/null 2>&1 || true   # RUN-STATE's open questions as the records stand
RC=0; sh "$HERE/close.sh" endconds > "$T/u" 2> /dev/null || RC=$?
if [ "$CHK" = yes ]; then if [ "$RC" = 0 ]; then echo complete; exit 0; fi; head -n 1 "$T/u"; exit 1; fi
# places (the testing strategy, part P): a line for each live requirement and invariant a row names: its tests in the test environment (the newest of the
# full runs, the steps' closes and the tickets' decisions), on the test site (cs/), in the rehearsal (cr/) and in production (cp/), each with its run
# and commit, from each run's `result` alone; `nothing recorded` where no run holds one of its rows, never a pass; then what it still owes: its
# deploy-owed rows not paid, and its sign-offs not given. What the owner accepted by ruling passed nowhere; a result older than the row's newest landing is none
places() { : > "$T/pr"
  for f in "$D"/close/*/*/result "$D"/stage/*/*/result "$D"/stage/*/*/cs/result "$D"/stage/*/*/cr/result "$D"/stage/*/*/cp/result; do [ -f "$f" ] && [ -f "${f%/result}/ask" ] || continue
    case $f in */cs/result) w=2 ;; */cr/result) w=3 ;; */cp/result) w=4 ;; *) w=1 ;; esac
    awk -F'\t' -v w="$w" 'FILENAME == ARGV[1] { if ($1 == "issue") i = $2; if ($1 == "commit") c = substr($2, 1, 12); if ($1 == "asked") t = $2; next } { print w "\t" $1 "\t" $2 "\t#" i " at " c "\t" t }' "${f%/result}/ask" "$f" >> "$T/pr"; done
  [ ! -f "$D/state" ] || awk -F'\t' '$3 ~ /^(accepted$|passing|failing)/ { p = $4; if (sub(/^step-/, "", p)) p = "ticket #" p; else p = "pull request #" p; print "1\t" $1 "\t" ($3 ~ /^failing/ ? "red" : "green") "\t" p " at " $5 "\t" $6 }' "$D/state" >> "$T/pr"
  sh "$HERE/inventory.sh" signoffs "$(sf INVENTORY.md)" 2>/dev/null | awk -F'\t' '$5 == "unsigned" { print $1 "\t" $2 "\t" $4 }' > "$T/so"
  model prd "$(sf PRD.md)" 2>/dev/null | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); if (k !~ /^(REQ|INV)-[0-9]/) next; t = $4; gsub(/^[ \t]+|[ \t]+$/, "", t); sub(/[.] .*/, ".", t); for (i = 3; i <= NF; i++) if ($i ~ /^[ \t]*phase:[ \t]*later[ \t]*$/) next; if (!s[k]++) print k "\t" t }' > "$T/rq"
  awk -F'\t' -v PR="$T/pr" -v SO="$T/so" -v RSF="$T/rs" -v LD="$D/landed" 'function bs(r) { sub(/-T[0-9]+$/, "", r); return r }
    BEGIN { while ((getline l < LD) > 0) { split(l, x, " "); if (x[3] > LT[x[1]]) LT[x[1]] = x[3] }   # a test its criterion changed under proves nothing until it runs again
      while ((getline l < PR) > 0) { split(l, x, "\t"); if (x[5] <= LT[x[2]] || x[5] <= LT[bs(x[2])]) continue; k = x[1] SUBSEP x[2]; if (!(k in A) || x[5] >= A[k]) { A[k] = x[5]; V[k] = x[3]; U[k] = x[4] } }   # each test by its newest result at the place
      while ((getline l < SO) > 0) { split(l, x, "\t"); S[x[1]] = x[1] "\047s sign-off by " x[2] ", at " x[3] } while ((getline l < RSF) > 0) { split(l, x, "\t"); W[x[1]] = x[2]; G[x[1]] = x[3] " " x[4] } P[1] = "test environment"; P[2] = "test site"; P[3] = "rehearsal"; P[4] = "production" }
    # at(w, b): the row b at the place w, U its runs: green, red or part; a journey by its own newest result, or each transition newer than it, all of them needed
    function at(w, b,   k, c, j, g, d, v) { c = w SUBSEP b; v = (c in V) ? V[c] : ""; N[c] = (c in V) ? U[c] : ""; g = d = 0
      for (j = 1; j <= NT[b]; j++) { k = w SUBSEP TT[b, j]; if (!(k in V) || (c in V && A[k] < A[c])) continue; g++; if (V[k] == "red") d = 1; if (!index(N[c] ", ", U[k] ", ")) N[c] = N[c] (N[c] == "" ? "" : ", ") U[k] }
      return !g ? v : d ? "red" : (g == NT[b] || v == "green") ? "green" : "part" }
    FILENAME == ARGV[1] { if ($2 == "tr") { b = bs($1); TT[b, ++NT[b]] = $1; next } n = split($4, i, /[ ,]+/); if ($1 in S) for (j = 1; j <= n; j++) if (i[j] != "") E[i[j]] = E[i[j]] (E[i[j]] == "" ? "" : ", ") S[$1]
      if ($2 != "row" || ($1 in S) || G[$1] ~ /later|record/) next; for (j = 1; j <= n; j++) if (i[j] != "") R[i[j]] = R[i[j]] " " $1
      o = ""; if ($7 ~ /(^| )(owed-staging|owed-rehearsal|owed-production|seam)( |$)/) { D[$1] = 1; if (W[$1] !~ /^(paid|known-limit)/) o = $1 (($7 ~ /owed-production/) ? " in production" : ($7 ~ /owed-rehearsal/) ? " in the rehearsal" : " on the test site") } O[$1] = o; next }
    { n = split(R[$1], r, " "); if (!n && !($1 in E) && $1 ~ /^INV-/) next; o = ""; L = ""; for (w = 1; w <= 4; w++) { g = t = 0; u = ""; for (j = 1; j <= n; j++) { k = w SUBSEP r[j]; v = at(w, r[j]); if (v == "") { if (w == 1 && !(r[j] in D)) t++; continue } t++; if (v == "green") g++; m = split(N[k], a, ", "); for (q = 1; q <= m; q++) if (!index(u ", ", a[q] ", ")) u = u (u == "" ? "" : ", ") a[q] }
        L = L (w == 1 ? "" : " · ") P[w] ": " (u == "" ? "nothing recorded" : g " of " t " passed (" u ")") }
      for (j = 1; j <= n; j++) if (O[r[j]] != "") o = o (o == "" ? "" : ", ") O[r[j]]; if ($1 in E) o = o (o == "" ? "" : ", ") E[$1]; print "- " $1 " (" $2 "): " L (o == "" ? "" : " · owed: " o) }' "$T/plr" "$T/rq"; }
# escd: what was found after production was live, by `escaped: <step>` at the end of a landed correction's why (the vid-fix skill)
escd() { for f in "$D"/drafts/*/why; do [ ! -f "${f%/why}/landed" ] || head -n 1 "$f" | grep '; *escaped:' || :; done | awk '{ w = $0; sub(/.*; *escaped:[ \t]*/, "", w); sub(/[ \t]*[;([].*/, "", w); sub(/[ \t.]*$/, "", w); if (w == "") w = "no step named"; if (!(w in c)) o[++n] = w; c[w]++; t++ }
    END { if (!t) { print "Found after production: nothing recorded."; exit } printf "Found after production: %d, by the step that should have caught it:", t; for (i = 1; i <= n; i++) printf "%s %s %d", (i == 1 ? "" : ","), o[i], c[o[i]]; print "." }'; }
# the report's parts
mustread "$T/plr0" planner rows; grep -v '^#' "$T/plr0" > "$T/plr"   # R6: an unreadable plan stops the report
hst() { sed -n "s/^row $1 \([^ |]*\).*/\1/p" "$HAND" 2>/dev/null | tail -n 1; }
# each row's state: the handed record's, else a later item's (`later`) or a plan limit (`known-limit, by the plan`) by its class
awk -F'\t' '$2 == "row" { print $1 "\t" $5 "\t" $6 "\t" $7 }' "$T/plr" | while IFS=$TAB read -r r g cl mk; do w=$(hst "$r")
  if [ -z "$w" ]; then case "$g $cl" in *later*) w=later ;; *limit*) w='known-limit, by the plan' ;; *record*) w=record ;; *) w=not-yet-decided ;; esac; fi; printf '%s\t%s\t%s\t%s\t%s\n' "$r" "$w" "$g" "$cl" "$mk"; done > "$T/rs"
F=$(awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); if (k ~ /^STAGE-/) { sub(/^STAGE-0*/, "", k); if (k == "") k = 0; m = k } } END { print m + 0 }' "$(sf STAGES.md)" 2>/dev/null); [ "${F:-0}" -ge 1 ] || F=1
{
  printf '# The completion report\n\nComputed by checks/end.sh at %s, from the records alone; never written by the model. It is no production okay: production stays the owner'"'"'s.\n\n' "$(stamp)"
  printf '## 1. The rows\n\n'; awk -F'\t' '{ c[$2]++ } END { for (s in c) printf "- %s: %d\n", s, c[s] }' "$T/rs" | sort; printf '\nEvidence: the handed record (.vid/tw/handed), each row'"'"'s newest line.\n\n'
  printf '## 2. Completion\n\n'; if [ "$RC" = 0 ]; then echo 'Complete: every condition holds.'; else awk '{ n = $1; $1 = ""; print "- condition " n ":" $0 }' "$T/u"; fi; printf '\nEvidence: close.sh endconds.\n\n'
  printf '## 3. What shipped, by requirement\n\n'
  for f in $(ls "$D"/stage/*/s1 2>/dev/null); do x=${f%/s1}; x=${x##*/}; awk -F'\t' -v x="$x" '{ print $1 "\t" x "\t" $3 "\t" $2 }' "$f"; done | sort -t"$TAB" -k1,1 -k2,2n -k3,3n | awk -F'\t' '{ L[$1] = $0 } END { for (q in L) print L[q] }' | sort > "$T/g"
  if [ -s "$T/g" ]; then while IFS=$TAB read -r q x c w; do i=$(sed -n "s/^issue$TAB//p" "$D/stage/$x/$c/s1ask" 2>/dev/null); printf -- '- %s: %s, graded at stage %s'"'"'s candidate %s (grade ask #%s)\n' "$q" "$w" "$x" "$c" "${i:-unverified}"; done < "$T/g"; else echo '- none graded (unverified)'; fi
  # 8.1b's line, `production <N> | stand-in: D2 #<i> at <commit12>`: stages up to N in production; the final stage once N reaches it
  PL=$(awk -v f="$F" '$1 == "production" && $2 ~ /^[0-9]+$/ && $2 + 0 >= f + 0 { l = $0 } END { print l }' "$HAND" 2>/dev/null)
  if [ -n "$PL" ]; then printf '\nStage %s is in production (%s, the handed record). Stage 0 is never released.\n' "$F" "$(printf %s "$PL" | sed 's/^production [0-9]* | stand-in: //; s/[[:space:]]*$//')"; fi
  printf '\n## 4. What is proved, and where\n\n'; places | grep . || echo '- no requirement on record'; printf '\n'; escd
  awk -F'\t' '$5 ~ /(^| )(owed-staging|owed-rehearsal|owed-production|seam)( |$)/ && $2 !~ /^(paid|known-limit|later|record)/ { n++; o = ($5 ~ /owed-production/) ? "production" : ($5 ~ /owed-rehearsal/) ? "the rehearsal" : "staging"; L = L "- " $1 ": owed to " o " (its plan marks; " (($2 == "owed") ? "the handed record: owed" : "the handed record: " $2) ")\n" }
    END { printf "\n%d rows at deploy\n\n%s", n, L }' "$T/rs"
  # 0.26.10.28.6 (R1 (b)): each walk the owner closed without, a known limit, in its words with who answered and when
  for f in $(ls "$D"/stage/*/*/w1/limit 2>/dev/null); do y=${f#"$D"/stage/}; printf -- '- stage %s, candidate %s: %s (%s)\n' "${y%%/*}" "$(printf %s "$y" | cut -d/ -f2)" "$(sed -n 1p "$f")" "$(sed -n 2p "$f")"; done > "$T/wl"
  [ ! -s "$T/wl" ] || { printf '\nThe walks not done, known limits:\n\n'; cat "$T/wl"; }
  model prd "$(sf PRD.md)" 2>/dev/null | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); if (k !~ /^REQ-[0-9]/) next; for (i = 3; i <= NF; i++) { x = $i; gsub(/^[ \t]+|[ \t]+$/, "", x); if (x ~ /^phase:[ \t]*later$/ && !s[k]++) { n++; L = L "- " k " (PRD.md, phase: later)\n" } } } END { printf "\n%d later\n\n%s", n, L }'   # the later items, by requirement
  printf '\n## 5. The rule rows\n\n'; k=0; for r in $(awk -F'\t' '$1 ~ /^RULE-/ { print $1 }' "$T/rs"); do k=$((k + 1)); l=''; e=''   # the newest read report's covers count, on the row's line
    for f in $(ls -t .vid/results/*.txt 2>/dev/null); do l=$(grep "^$r$TAB" "$f" 2>/dev/null | grep -o 'covers [0-9][0-9]*' | head -n 1); [ -z "$l" ] || { e=$f; break; }; done
    if [ -n "$l" ]; then printf -- '- %s: %s places (%s)\n' "$r" "${l#covers }" "$e"; else printf -- '- %s: no covers: count (unverified)\n' "$r"; fi; done; [ "$k" -gt 0 ] || echo '- none'
  printf '\n## 6. The metrics roll-up\n\n'; sh "$HERE/queue.sh" cost 2>/dev/null | sed 's/^/- /' || true; printf '\nFlags, raised and cleared (.vid/metrics-events):\n\n'; grep -E '^flag(-cleared)? word=' .vid/metrics-events 2>/dev/null | sed 's/^/- /' | grep . || echo '- none'
  printf '\nRegressions (each close'"'"'s numbers):\n\n'; for x in "$D"/close/*/* "$D"/stage/*/*; do [ -s "$x/numbers" ] || continue; printf -- '- %s: %s\n' "${x#$D/}" "$(head -n 1 "$x/numbers")"; done | grep . || echo '- none'
  sh "$HERE/queue.sh" keys > "$T/k" 2>/dev/null || : > "$T/k"
  printf '\n## 7. The findings for the owner'"'"'s ruling\n\n'; awk -F'\t' '$1 ~ /^(finding|findings|stage|grade):/ { print "- " $2 ": " $3 " (" $1 ")" }' "$T/k" | grep . || echo '- none'
  # 0.26.10.29.5 (DP-1 R4): develop's "on your behalf": every answer not given by the owner (lib.sh's notowner, the stage facts' set), each
  # with who gave it, then the DECISIONS.md lines with origin: proposal alone, never every decision
  printf '\n## 8. The decisions ViD made on the owner'"'"'s behalf\n\n'
  { notowner | sort | awk -F'\t' '{ s = ($2 ~ /^held:/) ? "the held-row rulings" : "the queue'"'"'s answers"; print "- " $1 " " $2 ": " ($4 == "" ? $3 : $4) " (" s ", by " $5 ")" }'
    grep -E '^- \*\*D-[0-9]+\*\* .*\|[[:space:]]*origin:[[:space:]]*proposal[[:space:]]*(\||$)' DECISIONS.md 2>/dev/null | grep -o '^- \*\*D-[0-9][0-9]*\*\* [^|]*' | sed 's/^- \*\*\(D-[0-9]*\)\*\* /- \1: /; s/[[:space:]]*$/ (DECISIONS.md, origin: proposal)/'; } > "$T/s8"
  if [ -s "$T/s8" ]; then cat "$T/s8"; else echo '- none'; fi
  printf '\n## 9. The open questions\n\n'; awk -F'\t' '$1 !~ /^(production|production-lost|finding|findings|stage|grade|watch):/ { print "- " $2 ": " $3 " (" $1 ")" }' "$T/k"
  # EW-4.6 (ENGINEERS-WATCH): the watch items, counted open and ruled, holding nothing
  ! grep -q '^watcher:' .vid/tw/settings 2>/dev/null || printf -- '- the watch: %s open, %s ruled\n' "$(grep -c '^watch:' "$T/k" || true)" "$(awk -F'\t' '$2 ~ /^watch:/ && !($2 in k) { k[$2] = 1; c++ } END { print c + 0 }' "$D/queue/answers" 2>/dev/null || echo 0)"
  awk -v I="$D/queue/ids" 'BEGIN { while ((getline l < I) > 0) { split(l, y, "\t"); O[y[2]] = 1 } } /^## Open product questions/ { on = 1; next } on && /^## / { exit } on && /^- Q[0-9]+ / && !($2 in O) { print "- " $2 ": " substr($0, 1, 120) " (RUN-STATE)" }' "$RS" | tee "$T/rq"   # the session's own
 grep -n '^VID-QUESTION: ' "$(sf PRD.md)" 2>/dev/null | sed 's/^\([0-9]*\):/- PRD.md:\1 /' | cut -c1-160
  [ -s "$T/k" ] || [ -s "$T/rq" ] || grep -q '^VID-QUESTION: ' "$(sf PRD.md)" 2>/dev/null || echo '- none'
} > "$T/report" || exit 1
put "$D/completion.md" < "$T/report" || exit 1
# BL-B5: the report's own outcome beside it, one line by the same rename: met (its exit line `complete`) or unmet <n> (its exit line)
if [ "$RC" = 0 ]; then echo met; else echo "unmet $(grep -c . "$T/u")"; fi | put "$D/completion.outcome" || exit 1
# GM-4 K4 (decided for the owner): in GitHub manual the report alone; `run: complete` shuts the plan's gate (plan.sh), and there the owner may
# still change the spec through the door at any later call, so neither it nor its event is written
if [ "$RC" = 0 ]; then manual || { rs_edit sed 's/^run:.*/run: complete/' || exit 1; ev 'run state=complete'; }; echo complete
else echo "unmet $(grep -c . "$T/u")"; cat "$T/u"; exit 1; fi
