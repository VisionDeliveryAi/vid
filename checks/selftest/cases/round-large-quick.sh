#!/bin/sh
# Purpose: selftest case — a GitHub auto round stays quick on a large project (AC-4), checks/close.sh and checks/round.sh on the ticket
# writer's toy grown by 2,000 rows in 100 steps over stages 1 to 3 (STAGE-3 holds REQ-006, REQ-010 and REQ-011, their rows moved out of
# S04 into S06), the fake gh: 50 of the new steps' tickets merged, their rows accepted or owed, every seventh failing, and a landed file
# of 2,300 lines over them. `close.sh owed` and `close.sh why` each finish within a generous bound (lopen and sdue read the records in
# one pass, not a process start a row), and why counts stage 1's failing rows. `round.sh next` refuses each of the 106 steps not started
# once, reading every step's readiness in one `plan.sh ready --states` call and none by itself, within a bound: CALL-COST §8.2 (part 8)
# in one line naming the count and the steps (`refused start, not ready: 106 steps — …`), each step's reasons plan.sh ready's lines in
# its round-refused event as before; its second tw-sync not run when nothing was published or withdrawn (one tw-sync); a next again refuses
# none anew. A round step works the open tickets out once (open_'s one awk, its OMP= variable), whatever the number of its callers. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/ into its scratch folder
set -eu
HOME=$(mktemp -d); export HOME; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "round-large-quick: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
B=300   # seconds: a generous bound, safe under load (the same records took 83 s to several minutes before AC-4)
CL_NOASK=1 cl_toy
# 2,000 rows ROW-1000.. in 100 steps S100.. (a chain from S04), spread over stages 1 to 3
awk '{ print } /^rule \| RULE-005 / { for (i = 1000; i < 3000; i++) print "ROW-" i " | behavior | REQ-001 | anonymous | n/a | Synthetic row " i ". Fails if it does not hold. | REQ-001 | owed: spec-only — first stage | origin: REQ-001" }' INVENTORY.md > "$T/g" && cat "$T/g" > INVENTORY.md
awk '{ print } /^STAGE-2 \|/ { print "STAGE-3 | More digest | features: -"; print "split: REQ-006 REQ-010 REQ-011 -> STAGE-3" }
  /^row: ROW-004 -> STAGE-0$/ { for (s = 0; s < 100; s++) for (j = 0; j < 20; j++) print "row: ROW-" (1000 + s * 20 + j) " -> STAGE-" (1 + int(s * 3 / 100)) }' STAGES.md > "$T/g" && cat "$T/g" > STAGES.md
awk '/^step S04 / { print "step S04 | name: limits, backups, failures and the data move | modules: digest ingest | builds-on: S02 S03 | rows: ROW-009 DIF-001 RULE-004 | lane: devagent"; next }
  /^step S05 / { print; print "step S06 | name: the later limits | modules: digest | builds-on: S04 | rows: ROW-002 ROW-011 ROW-018 HOS-003 | lane: devagent"
    for (s = 0; s < 100; s++) { r = ""; for (j = 0; j < 20; j++) r = r " ROW-" (1000 + s * 20 + j); print "step S" (100 + s) " | name: synthetic " s " | modules: digest | builds-on: " (s ? "S" (99 + s) : "S04") " | rows:" r " | lane: devagent" } next }
  /^needs ROW-002 ROW-009 / { print "needs ROW-009 DIF-001 RULE-004 | -"; print "needs ROW-002 ROW-011 ROW-018 HOS-003 | -"; next }
  /^needs ROW-017 \| -$/ { print; for (s = 0; s < 100; s++) { r = ""; for (j = 0; j < 20; j++) r = r " ROW-" (1000 + s * 20 + j); print "needs" r " | -" } next } { print }' .vid/RUN-STATE.md > "$T/g" && cat "$T/g" > .vid/RUN-STATE.md
g add -A && g commit -qm 'the large toy' && pt_record && tw_ratify 'Yes, publish it' || fail 'the large plan was not ratified'
# the first 50 new steps' tickets merged, each row accepted or (every third) owed; landed 2,300 times over their rows; every seventh failing
n=$(( $(ls "$T/gh/issues" | sort -n | tail -n 1) + 1 ))
sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row" && $3 ~ /^S1[0-9][0-9]$/ { R[$3] = R[$3] (R[$3] == "" ? "" : ",") $2 } $1 == "step" && $2 ~ /^S1[0-9][0-9]$/ { O[++k] = $2 } END { for (i = 1; i <= k; i++) print O[i], R[O[i]] }' | head -n 50 > "$T/st"
[ "$(wc -l < "$T/st" | tr -d ' ')" = 50 ] || fail 'the plan does not hold the new steps'
while read -r s rows; do printf 'published %s kind=step step=%s rows=%s at=2026-11-09T10:00:00Z\n' "$n" "$s" "$rows" >> .vid/tw/log
  gh issue create -R $R --title "t$n" --body b --label ticket > /dev/null; tw_close "$n"
  MC=$(cd "$T/dev" && g commit -q --allow-empty -m "m$n" && git rev-parse HEAD); printf '%s\t%s\t%s\t%s\n' "$((n + 1000))" "$n" "$MC" "$MC" >> .vid/decide/merges; echo "$((n + 1000))" >> .vid/decide/merged-prs
  i=0; for r in $(echo "$rows" | tr , ' '); do i=$((i + 1)); if [ $((i % 3)) = 0 ]; then echo "row $r owed | stand-in: the self-test"; else echo "row $r accepted | stand-in: the self-test"; fi; done >> .vid/tw/handed
  echo "closed $s | stand-in: the self-test" >> .vid/tw/handed; n=$((n + 1)); done < "$T/st"
cut -d' ' -f2 "$T/st" | tr , '\n' > "$T/lr"
awk 'NR == FNR { R[NR] = $1; n = NR; next } END { for (i = 0; i < 2300; i++) printf "%s %012x 2026-11-%02dT10:00:00Z\n", R[1 + i % n], i, 10 + i % 18 }' "$T/lr" /dev/null > .vid/decide/landed
awk 'NR % 7 == 0' "$T/lr" | while read -r r; do echo "row $r failing | stand-in: the self-test"; done >> .vid/tw/handed
( cd "$T/dev" && git push -q origin main ) || fail 'the merges were not pushed'; sh "$GS" tw-sync > /dev/null 2>&1; fetch
# close.sh owed and why: within the bound
tm() { s0=$(date +%s); RC=0; sh "$CS" "$@" > "$T/out" 2>&1 || RC=$?; e=$(( $(date +%s) - s0 )); [ "$RC" = 0 ] || fail "close.sh $* exited $RC"; [ "$e" -le "$B" ] || fail "close.sh $* took $e s, over $B s"; }
tm owed; ok '^close S02$'
tm why; F=$(awk 'NR % 7 == 0' "$T/lr" | wc -l | tr -d ' '); ok "^1: no candidate yet.* · rows failing "; c=$(sed -n 's/^1: no candidate yet.* · rows failing \([0-9]*\).*/\1/p' "$T/out")
[ -n "$c" ] && [ "$c" -ge 1 ] && [ "$c" -le "$F" ] || fail "stage 1 counts $c rows failing, of $F"
# round.sh next: each step not started refused once, its readiness read in one plan.sh call
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
CK=$T/ck; mkdir "$CK"; for f in "$CHECKS"/*; do [ "${f##*/}" = selftest ] || cp -R "$f" "$CK/"; done; mv "$CK/plan.sh" "$CK/plan-real.sh"
printf '#!/bin/sh\n# Purpose: plan.sh, its calls logged\necho "$*" >> "%s"\nexec sh "$(dirname "$0")/plan-real.sh" "$@"\n' "$T/log" > "$CK/plan.sh"
mv "$CK/github.sh" "$CK/github-real.sh"; printf '#!/bin/sh\n# Purpose: github.sh, its calls logged\necho "$*" >> "%s"\nexec sh "$(dirname "$0")/github-real.sh" "$@"\n' "$T/glog" > "$CK/github.sh"
nx() { : > "$T/log"; : > "$T/glog"; s0=$(date +%s); RC=0; sh "$CK/round.sh" next > "$T/out" 2>&1 || RC=$?; e=$(( $(date +%s) - s0 )); [ "$RC" = 0 ] || fail "next exited $RC"; [ "$e" -le "$B" ] || fail "next took $e s, over $B s"; }
nx; no '^published'
N=$(grep -c '^refused start, not ready: ' "$T/out" || true); [ "$N" = 1 ] || fail "next said the steps not ready in $N lines, not one"
N=$(sed -n 's/^refused start, not ready: \([0-9]*\) steps — \(.*\); each one.s reasons: sh checks\/plan.sh ready <step>$/\1 \2/p' "$T/out"); set -- $N
[ "${1:-}" = 106 ] && [ $# = 107 ] || fail "the line does not name 106 steps: $(grep '^refused start' "$T/out" | cut -c1-200)"
! grep -q '^refused start S' "$T/out" || fail 'a step not ready was said in a line of its own'
[ "$(awk '$1 == "tw-sync"' "$T/glog" | wc -l | tr -d ' ')" = 1 ] || fail "next synced $(awk '$1 == "tw-sync"' "$T/glog" | wc -l | tr -d ' ') times with nothing published or withdrawn, not once"
[ "$(awk '$1 == "ready" && $2 == "--states"' "$T/log" | wc -l | tr -d ' ')" = 1 ] || fail "not one plan.sh ready --states call: $(awk '$1 == "ready"' "$T/log" | head -n 3 | paste -sd ';' -)"
! awk '$1 == "ready" && $2 ~ /^S[0-9]/' "$T/log" | grep -q . || fail "plan.sh ready read a step by itself: $(awk '$1 == "ready" && $2 ~ /^S[0-9]/' "$T/log" | head -n 3 | paste -sd ';' -)"
for s in S01 S06 S150 S199; do printf '%s\n' "$N" | tr ' ' '\n' | grep -qx "$s" || fail "the line does not name $s"
  w=$(sh "$CHECKS/plan.sh" ready "$s" 2>&1 | paste -sd ';' - | sed 's/;/; /g' | cut -c1-200 | tr ' \t' '--') || true
  grep -qF -- "round-refused what=start-$s why=not-ready-—-$w" .vid/metrics-events || fail "the refusal of $s is not kept with plan.sh ready $s's lines"; done
nx; no '^published'; no '^refused start'
# a round step: the open tickets worked out once (open_'s awk, its OMP= variable), though five places ask for them
mkdir "$T/shim"; printf '#!/bin/sh\n# Purpose: awk, its open-ticket runs logged\ncase "$*" in *"OMP=.vid/decide/merged-prs"*) echo open >> "%s" ;; esac\nexec %s "$@"\n' "$T/olog" "$(command -v awk)" > "$T/shim/awk"; chmod +x "$T/shim/awk"
: > "$T/olog"; s0=$(date +%s); RC=0; PATH="$T/shim:$PATH" sh "$CK/round.sh" step > "$T/out" 2>&1 || RC=$?; e=$(( $(date +%s) - s0 )); [ "$RC" = 0 ] || fail "step exited $RC"; [ "$e" -le "$B" ] || fail "step took $e s, over $B s"
[ "$(grep -c . "$T/olog" || true)" = 1 ] || fail "a step worked the open tickets out $(grep -c . "$T/olog" || true) times, not once"
exit 0
