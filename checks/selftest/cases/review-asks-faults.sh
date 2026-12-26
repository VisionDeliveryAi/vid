#!/bin/sh
# Purpose: selftest case — a step's review asks the team only for what the product does wrong, or a row with no test at all, in both GitHub
# modes. The two second reviewers' tables are one table, whose first question is that one, and a line that names neither is `drop it`.
# GitHub manual, then GitHub auto, on the toy and the fake gh (fixtures/ask-pull.sh): a ticket whose review holds a weak test and an open
# question alone is accepted at its first decision, nothing asked in it, no finding waiting for the stage's end; the owner is told both in one
# `told` line, whose words are nowhere in what is posted, and never at a later head. A fault of the product beside them is asked, and
# holds the decision once. Env: CHECKS.
# selftest-reads: the files devagent/agents/second-reviewer.md, skills/vid-accept-step/passes/review.md — the two tables
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
fail() { echo "review-asks-faults: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
M=$CHECKS/../skills/vid-accept-step/passes/review.md; A=$CHECKS/../devagent/agents/second-reviewer.md
if [ -f "$M" ] && [ -f "$A" ]; then
  sed -n '/^## The second reviewer/,$p' "$M" > "$T/m"; for f in "$T/m" "$A"; do grep '^|' "$f" > "$T/$(basename "$f").t"; done; cp "$T/m.t" "$T/out"
  cmp -s "$T/m.t" "$T/second-reviewer.md.t" || fail 'the two second reviewers sort by two tables'
  [ "$(sed -n '3,$p' "$T/m.t" | awk -F'|' '$2 ~ /no/' | tr -d ' `')" = '|no|either|either|either|dropit|' ] || fail 'a line naming no fault of the product, and no row without a test, is not dropped whatever else'
  for f in "$T/m" "$A"; do tr '\n' ' ' < "$f" | tr -s ' ' | grep -qF '1. Does the line name something the product itself does wrong, or a row with no test at all?' || fail 'the first question is not whether the product is wrong, or a row has no test'; done; fi
. "$CHECKS/selftest/fixtures/ask-pull.sh"
ac_project "$T/p" || fail 'the toy could not be made'
G1='ROW-001 breached test — it would pass a second digest'; G2='ROW-012 unclear — which page?'; S1="ROW-001 drop it — a test is there — $G1"; S2="ROW-012 drop it — no wrong behaviour named — $G2"
TOLD='ROW-001: it would pass a second digest; ROW-012: which page?'
tk() { N=$(gh_issue "Step S03 $1"); { mn_ticket "$N" S03 step ROW-001 ROW-012; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"; printf 'published %s kind=step step=S03 rows=ROW-001,ROW-012 at=2026-11-18T09:00:00Z\n' "$N" >> .vid/tw/log; AC_N=$N; }
nofind() { sh "$CHECKS/queue.sh" keys > "$T/k" 2>&1 || fail "$1: queue keys failed"; ! grep -q "^findings:$N	" "$T/k" || { cp "$T/k" "$T/out"; fail "$1: a dropped line waits for the stage's end"; }; }
# GitHub manual
ac_report m1 'A. Person' "$AC_C" 'u.xml=ROW-001=pass ROW-012=pass'; ac_ask "$AC_C"; ac_grade "$AC_C" "$G1" "$G2"; ac_sort "$AC_C" "$S1" "$S2"; c12=$(printf %.12s "$AC_C"); N=$AC_N
ac_round accept "$AC_N"; grep -qx "accepted #$AC_N $c12" "$T/out" || fail 'manual: a weak test and an open question hold the ticket'
[ "$(grep '^told ' "$T/out")" = "told #$AC_N $c12 — $TOLD" ] || fail 'manual: the owner is not told them in one line'
ac_last > "$T/out"; ! grep -q 'second digest\|which page\|^request' "$T/out" || fail 'manual: the team is told, or asked'; nofind manual
tk fault; tk_dev more; C=$(git -C "$T/dev" rev-parse HEAD); c12=$(printf %.12s "$C"); ac_report m2 'A. Person' "$C" 'u.xml=ROW-001=pass ROW-012=pass'; ac_ask "$C"
G3='ROW-001 breached product — a second digest is saved'; ac_grade "$C" "$G3" "$G2"; ac_sort "$C" "ROW-001 test it — it happens — $G3" "$S2"; ac_round accept "$N"
grep -qx "decided #$N $c12 ticket: not yet" "$T/out" && [ "$(grep '^told ' "$T/out")" = "told #$N $c12 — ROW-012: which page?" ] && ac_last | grep -qxF "request ROW-001 — it happens — $G3" || fail 'manual: a fault of the product is not asked beside a question told'
tk_dev again; C=$(git -C "$T/dev" rev-parse HEAD); ac_report m3 'A. Person' "$C" 'u.xml=ROW-001=pass ROW-001-second=pass ROW-012=pass'; ac_ask "$C"; ac_round accept "$N"
grep -q "^accepted #$N " "$T/out" && ! grep -q '^told ' "$T/out" || fail 'manual: told again at a later commit, or held'
# GitHub auto
printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
rm -rf .vid/decide/counts .vid/decide/halted .vid/decide/state .vid/decide/rulings; ac_own S03 ROW-001 ROW-012; ac_plan || fail 'the plan could not be recorded'
tk auto; ac_true "$N" || fail 'the ticket could not be put on record as published'; ap_pull t-auto "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; H=$AP_H; h=$AP_h
rr_put "red-$N-1" results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-001 ROW-012' "$AC_RED")"; rr_put "red-$N-1" cases-alpha.xml "$(rr_cases ROW-001=fail:a ROW-012=fail:b)"; ac_send "red-$N-1"
rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s' "$H")"; rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-001=pass ROW-012=pass)"; ac_send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-001 kept — seen\n%s' "$H" "$G2")"; ac_send "grade-pr-$P-$h-1"; rr_put "sort-pr-$P-$h-1" sorted.txt "$(printf 'by: SR\ncommit: %s\n%s' "$H" "$S2")"; ac_send "sort-pr-$P-$h-1"
ap_ask "$P" "$H"; ac_round accept "$N"; grep -q "^decided $P $h ticket: accepted" "$T/out" && [ "$(grep '^told ' "$T/out")" = "told $P $h — ROW-012: which page?" ] || fail 'auto: an open question holds the ticket, or the owner is not told it'
ap_lastp "$P" > "$T/out"; ! grep -q 'which page\|^request' "$T/out" || fail 'auto: the dev side is told, or asked'; nofind auto
echo 'review-asks-faults: ok'
