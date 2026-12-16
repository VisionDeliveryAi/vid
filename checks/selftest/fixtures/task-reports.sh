# Purpose: selftest fixture — a published task ticket and its reports, for the task-decide and task-retested cases. Sourced once $T is made, after
# tickets.sh and results-reports.sh. Env: CHECKS, T, fail().
# tr_task: rr_hold's project, with ticket #9, a task (TASK-1-1 and TASK-1-2 its done-when lines, engine alpha, regression row ROW-009), in the form
#   writer.sh write task writes, on record in .vid/tw/log; the pull request's body has its Decisions section unless $T/nodec is there
# tr_head <commit> <case>…: the head report pr-4-<commit12>-<k>, its next attempt, $TR_L its further lines; tr_fault <commit> <id> <its case>:
#   that report's fault folder, its control ROW-009. tr_grade, tr_sort <commit> <line>…: pull request 4's grade and sort
# dc <commit>: results.sh read, then decide.sh decide, its output in $T/out. is <start> <rest>: fails unless a line starts so
tr_task() { rr_hold; mkdir -p "$T/gh/issues/9/comments"; echo OPEN > "$T/gh/issues/9/state"
  { printf '# Task ticket t1: Make the deploy finish\n\n## Header\n\n- number: 9\n- kind: task\n- step: none\n- stage: 1\n- plan: x\n- base: x\n- export: x\n- rows: none\n- serves: none\n\n## The task\n\nMake the deploy finish.\n\n## Why\n\nnone\n\n'
    printf '## Rows\n\n> TASK-1-1 | A deploy finishes every step.\n- TASK-1-1 marks: none\n> TASK-1-2 | A deploy that stops says where.\n- TASK-1-2 marks: none\n\n## Engines\n\n- primary: alpha\n\n## Regression rows\n\n- ROW-009\n\n## How it is decided\n\nx\n'; } > .vid/tw/out/issue-9.md
  printf 'published 9 kind=task key=t1 serves=none to=- hash=x plan=x base=x export=x parts=1 at=2026-11-03T09:00:00Z\n' >> .vid/tw/log
  cat > "$T/bin/gh" <<G
#!/bin/sh
case "\$1 \$2 \${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #9\n'; [ -f "$T/nodec" ] || printf '\nDecisions: none\n'; exit 0 ;; esac
exec "\$(dirname "\$0")/gh-fake" "\$@"
G
}
tr_id() { printf 'pr-4-%s' "$(printf %s "$1" | cut -c1-12)"; }
tr_head() { _c=$1; shift; _b=$(tr_id "$_c"); _k=1; while [ -d "$T/r/$_b-$_k" ]; do _k=$((_k + 1)); done; _i=$_b-$_k; rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 2%s' "$_c" "${TR_L:+
$TR_L}")"; rr_put "$_i" cases-alpha.xml "$(rr_cases "$@")"; rr_send "$_i"; }
tr_fault() { _b=$(tr_id "$1"); _k=1; while [ -d "$T/r/$_b-$((_k + 1))" ]; do _k=$((_k + 1)); done; rr_put "$_b-$_k" "faults/$2/control.txt" ROW-009; rr_put "$_b-$_k" "faults/$2/cases-alpha.xml" "$(rr_cases "$2=$3" ROW-009=pass)"; rr_send "$_b-$_k"; }
tr_lines() { _i=$1-$(tr_id "$3")-1; _f=$2; _y=$4; _c=$3; shift 4; rr_put "$_i" "$_f" "$(printf 'by: %s\ncommit: %s\n' "$_y" "$_c"; printf '%s\n' "$@")"; rr_send "$_i"; }
tr_grade() { _g=$1; shift; tr_lines grade grade.txt "$_g" GR "$@"; }
tr_sort() { _g=$1; shift; tr_lines sort sorted.txt "$_g" SR "$@"; }
dc() { sh "$RS" read --ticket 9 --pr 4 --head "$1" > "$T/out" 2>&1 || fail 'the read failed'; RC=0; sh "$DS" decide --ticket 9 --pr 4 --head "$1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "decide exited $RC"; }
is() { grep -q "^$1 $2" "$T/out" || fail "no line: $1 $2"; }
