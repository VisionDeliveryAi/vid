#!/bin/sh
# Purpose: selftest case — a task's corrected case (the DevAgent communication design §4.4, §4.5). A later head's report with `retested:
# TASK-1-2` is read by the results reader, the line carried into the evidence, and the decision treats it as any row's: without its fault folder
# evidence missing, with its fault proven accepted. DevAgent's test runner takes the line and the id as it takes a row's (where devagent/ is
# present). Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/selftest/fixtures/task-reports.sh"
fail() { echo "task-retested: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tr_task; tr_head "$RR_H" TASK-1-1=pass TASK-1-2=fail:no\ step ROW-009=pass; tr_grade "$RR_H" 'TASK-1-1 kept — seen' 'TASK-1-2 breached test — it checks another step'; tr_sort "$RR_H" 'TASK-1-2 test it — say which step stopped — TASK-1-2 breached test'
dc "$RR_H"; is 'ticket:' 'not yet'; is TASK-1-2 'failing, a product failure'
printf '%.12s\n' "$RR_H" > .vid/decide/requested-step-9   # as that decision's post leaves it: its request holds no later one
TR_L='retested: TASK-1-2'; tr_head "$RR_H2" TASK-1-1=pass TASK-1-2=pass ROW-009=pass; h2=$(printf %s "$RR_H2" | cut -c1-12); dc "$RR_H2"
grep -q '^retested: TASK-1-2$' ".vid/results/pr-4-$h2.txt" && ! grep -q '^report head .* refused' ".vid/results/pr-4-$h2.txt" || { cat ".vid/results/pr-4-$h2.txt" > "$T/out"; fail 'the reader does not carry the line'; }
is 'ticket:' 'not yet'; is TASK-1-2 "evidence missing — no fault folder, pr-4-$h2-1"; is TASK-1-1 'passing$'
tr_fault "$RR_H2" TASK-1-2 fail:no\ step; dc "$RR_H2"; is TASK-1-2 'passing$'; is 'ticket:' 'accepted$'
# the runner: an id of a task is taken where a row's is
RUN=$CHECKS/../devagent/test-manager/run.sh; if [ -f "$RUN" ]; then
  sh "$RUN" run --line 'retested: TASK-1-2 the words' > "$T/out" 2>&1 || :; grep -q 'row ids alone on this line' "$T/out" || fail 'the fixture: the runner does not check the line first'
  sh "$RUN" run --line 'retested: TASK-1-2' > "$T/out" 2>&1 || :; ! grep -q 'row ids alone on this line' "$T/out" || fail 'the runner refuses a task'"'"'s id'; fi
echo 'task-retested: ok'
