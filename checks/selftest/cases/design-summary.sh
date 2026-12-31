#!/bin/sh
# Purpose: selftest case — whether a design held, at the stage's end (TECH-DESIGN section 7). On the writer's toy, stage 1's candidate named,
# marks recorded in .vid/plan/ready, each settled by a landed draft, `shown by <rows>`: `close.sh summary` adds one `design` fact for each
# as plan.sh's `designs --stage` prints it: held (its rows accepted), not yet shown (one owed; one with a part carried to a later step), did not hold (one held); a mark dropped has none. The stage closes with the one that did
# not hold, its summary naming none of them. With no mark the summary does not ask plan.sh for designs (the plan page does), and an answer that fails is said, refusing
# nothing. Where plan.sh has no `designs`, a stand-in of its form gives them. Where the plugin's skills are beside checks/,
# vid-stage-close's summary row has the part Designs. Env: CHECKS.
# selftest-reads: the files skills/vid-stage-close/SKILL.md — the skill text it reads by name
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
fail() { echo "design-summary: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
SK="$CHECKS/../skills/vid-stage-close/SKILL.md"
if [ -f "$SK" ]; then P=$(grep '^| `close-stage <N>`, `summary <N>`' "$SK"); for w in '**Designs**' 'no such part when there is no `design` line' 'did not hold' 'A mark by hand' 'No summary is refused for it'; do printf '%s' "$P" | grep -qF -- "$w" || fail "vid-stage-close's summary row lacks: $w"; done; fi
# checks/ of its own: plan.sh behind a wrapper that counts its `designs` calls, fails one on demand, and stands in where plan.sh has none
cp -R "$CHECKS" "$T/checks"; mv "$T/checks/plan.sh" "$T/checks/plan-real.sh"
cat > "$T/checks/plan.sh" <<'W'
#!/bin/sh
# Purpose: selftest wrapper of plan.sh
H=$(cd "$(dirname "$0")" && pwd)
if [ "${1:-}" = designs ]; then echo "$*" >> "$DSG_LOG"; [ ! -f "$DSG_LOG.fail" ] || { echo 'ViD plan: refused — planted' >&2; exit 1; }
  if ! grep -q '^designs_()' "$H/plan-real.sh"; then [ "$2" = --stage ] || exit 2
    awk 'function st(r,  l, s) { s = ""; while ((getline l < ".vid/tw/handed") > 0) { split(l, x, " "); if (x[1] == "row" && x[2] == r) s = x[3] } close(".vid/tw/handed"); return s }
      function car(r,  l, c) { c = 0; while ((getline l < ".vid/plan/later") > 0) { split(l, x, "\t"); if (x[1] == r && x[4] == "open") c = 1 } close(".vid/plan/later"); return c }
      $1 == "finding" && $4 == "design" { split($0, f, / [|] /); Q[$2 ":" $3] = f[6]; O[++n] = $2 ":" $3 } $1 == "settled" && $4 == "door" { w = $0; sub(/.*shown by /, "", w); sub(/ — .*/, "", w); W[$2 ":" $3] = w }
      END { for (i = 1; i <= n; i++) { k = O[i]; if (!(k in W)) continue; m = split(W[k], r, /, */); v = "held"; t = ""; for (j = 1; j <= m; j++) { s = st(r[j]); t = t (j > 1 ? ", " : "") r[j] " " s; if (s == "held" || s == "known-limit") v = "did not hold"; else if (v == "held" && (s !~ /^(accepted|paid)/ || car(r[j]))) v = "not yet shown" }
        print "design\t" k "\ta step: " Q[k] "\t" v "\t" t } }' .vid/plan/ready; exit 0; fi; fi
exec sh "$H/plan-real.sh" "$@"
W
CHECKS=$T/checks; export CHECKS; DSG_LOG=$T/dsg; export DSG_LOG; : > "$DSG_LOG"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
cl_toy; mkdir -p .vid/plan .vid/decide/queue $K/d1 $K/cs $K/w1; : > $K/passed; : > $K/done; : > $K/d1/passed; : > $K/cs/passed; : > $K/cs/ask; : > $K/w1/done
# no mark: nothing asked of plan.sh
cs summary --stage 1; [ "$RC" = 0 ] || fail "the summary failed ($RC)"; ! grep -q '^design' $K/facts.txt && ! grep -q -- --stage "$DSG_LOG" || fail 'a project with no mark has a design fact, or its summary asked plan.sh for them'
# five marks: held, owed, carried, held row, dropped; each landed one by its draft
sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" && $3 ~ /^S0[234]$/ { print $2 }' | while read -r r; do state "$r" paid; done; state DIF-001 owed; state ROW-002 held; state ROW-006 accepted
m() { printf 'finding %s %s design %s | size | "the promise of %s" (REQ-001) | none | %s | %s\n' "$1" "$2" "$3" "$3" "$1" "$4"; }
d() { mkdir -p ".vid/decide/drafts/$3"; git rev-parse HEAD > ".vid/decide/drafts/$3/base"; : > ".vid/decide/drafts/$3/landed"; printf 'land-landed draft=%s at=2026-11-10T09:00:00Z\n' "$3" >> .vid/metrics-events
  printf 'settled %s %s door %s at=2026-11-10T10:00:00Z | shown by %s — yes, do it so\n' "$1" "$2" "$3" "$4"; }
{ m S02 1 ROW-001 'how each job is listed once'; d S02 1 1 ROW-001; m S04 1 DIF-001 'how the difference is shown'; d S04 1 2 'ROW-009, DIF-001'; m S03 1 ROW-006 'how the header is kept'; d S03 1 3 ROW-006
  m S04 2 ROW-002 'how the limit is kept'; d S04 2 4 ROW-002; m S03 2 ROW-010 'how the mail is sent'; printf 'settled S03 2 none - at=2026-11-10T10:00:00Z | build it without\n'; } >> .vid/plan/ready
printf 'ROW-006\t(%s)\tS05\topen\ta step later shows it\t\n' 1 2 > .vid/plan/later   # LAST-FIXES-22, 9: a row owed twice, both parts said, with every awk
cs summary --stage 1; [ "$RC" = 0 ] || fail "the summary failed ($RC)"; grep '^design' $K/facts.txt > "$T/df" || fail 'the facts hold no design line'
is() { awk -F'\t' -v k="$1" -v q="$2" -v s="$3" -v r="$4" '$2 == k { n++; if (index($3, q) && $4 == s && index($5, r)) ok = 1 } END { exit !(n == 1 && ok) }' "$T/df" || fail "$1 is not said $3: $(cat "$T/df")"; }
is S02:1 'how each job is listed once' held ROW-001; is S04:1 'how the difference is shown' 'not yet shown' DIF-001; is S03:1 'how the header is kept' 'not yet shown' ROW-006; is S04:2 'how the limit is kept' 'did not hold' ROW-002; is S03:1 'how the header is kept' 'not yet shown' 'ROW-006 accepted, (1) to be shown by S05, (2) to be shown by S05'
! grep -q "^design${TAB}S03:2" "$T/df" || fail 'a dropped mark is a fact'
# plan.sh failing: said, and the summary still made
: > "$DSG_LOG.fail"; cs summary --stage 1; rm "$DSG_LOG.fail"; [ "$RC" = 0 ] && grep -q 'the designs of stage 1 could not be read' "$T/out" && ! grep -q '^design' $K/facts.txt || fail "a plan.sh that fails is not said, or stopped the summary ($RC)"
# the stage closes, its summary silent on the one that did not hold
state DIF-001 paid; state ROW-002 known-limit; for q in $(sed -n 's/^reqs\t//p' $K/s1ask); do printf '%s\tpass\t1\n' "$q"; done > .vid/decide/stage/1/s1; : > $K/s1done; : > $K/findings; fetch; cs conds 1; [ ! -s "$T/out" ] || fail 'the stage has a condition unmet'
cs summary --stage 1; grep "^design${TAB}S04:2" $K/facts.txt | grep -q "${TAB}did not hold${TAB}" || fail 'a known limit reads as held'
{ printf 'Went back: '; awk -F'\t' '$1 == "went-back" { printf "%s; ", $3 }' $K/facts.txt; printf '\nDecided for you: '; awk -F'\t' '$1 == "decided" { printf "%s; ", $2 }' $K/facts.txt; printf '\n\n## Known limits\n\n'; awk -F'\t' '$1 == "limit" { print "- " $3 ": short of its promise" }' $K/facts.txt; } > $K/summary.md
cs close-stage --stage 1; ok '^stage-closed 1 at '
echo 'design-summary: ok'
