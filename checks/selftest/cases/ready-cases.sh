#!/bin/sh
# Purpose: selftest case — `run.sh ready` asks whether a break was made for each case a ticket names (docs/specs/SPEC-DETAIL-SPEC.md, R16), on made-up reports in a local bare
# repository as origin. HOS-001, an attack, has two cases and a control, its line `a break for each of its cases [1] [2] [3]`. Each with its folder is `ready`, the control's break with
# no forbidden-effect line too; one with none is `gap HOS-001 — no break of its case [2]`, however many of the others are caught. An earlier report that holds them all stands,
# two that hold some each do not, nor one from before the row was retested. A note that restates the line is followed, the newest last; a note that names no case asks one break as before. A row of
# another step whose case the ticket shows is asked for it; on a reached ticket the line stands under *Rows a ruling reached*, and counts once the row is retested. Skips where devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RUN=$CHECKS/../devagent/test-manager/run.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "ready-cases: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
rr_project; W=$T/work; mkdir -p "$W/tickets"; printf 'repo: %s/p/.vid/code\n' "$T" > "$W/dev-setup.txt"; O="git --git-dir=$T/p/.vid/code"; PL=$W/tickets/3-plain.md
EA='a break for each of its cases'; ONE="one at a time: make that case's result false, and nothing else"
rd() { RC=0; sh "$RUN" ready --setup "$W/dev-setup.txt" --ticket 3 --pr 4 --head "${1:-$RR_H}" > "$T/out" 2>&1 || RC=$?; }
is() { [ "$RC" = 1 ] && [ "$(cat "$T/out")" = "$1" ] || fail "$2: not just '$1' with exit 1 (exit $RC)"; }
ok() { [ "$RC" = 0 ] && [ "$(cat "$T/out")" = ready ] || fail "$1: not ready with exit 0 (exit $RC)"; }
del() { for _d; do $O update-ref -d "refs/heads/vid-results/$_d"; done; }
# the plain ticket: HOS-001 with its cases, its Faulted rows line naming them; say <line>…: a note of ViD's under it, the lines as they now stand
sed "s/^\(> hostility | HOS-001 .*\)\$/\1 | cases: [1] at once; [2] a day later; [3] control: another one -> kept/; s/^- HOS-001: .*/- HOS-001: $EA [1] [2] [3], $ONE; its disable: note, quoted:/" .vid/tw/out/issue-3.md |
  awk '{ print } index($0, "- HOS-001: ") == 1 { print "> remove the merge" }' > "$T/base.md"; grep -q "^- HOS-001: $EA" "$T/base.md" || fail 'the ticket was not made'; cp "$T/base.md" "$PL"
say() { grep -qx '## What ViD said since' "$PL" || printf '\n## What ViD said since\n' >> "$PL"; { printf '\nvid: note. At the spec export %s, what this ticket quotes beside its rows changed. No row of it changed: earlier results stand.\n\nFaulted rows, as they now stand:\n\n' "$RR_H"; printf '%s\n' "$@"
  printf '\nA line that names cases asks a break of each, by itself.\n\nEach of the others is in full in the spec repository at that export.\n'; } >> "$PL"; }
rr_good; H=$RR_H12; H2=$(printf %s "$RR_H2" | cut -c1-12); ALL='ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001_case_1=pass HOS-001_case_2=pass HOS-001_case_3=pass RULE-001=pass ROW-009_case_2=pass'
# HOS-001 has no red, so that nothing stands in for its break
rr_put red-3-1 cases-alpha.xml "$(rr_cases ROW-001=fail:no ROW-002-T1=fail:no ROW-002-T2=fail:no HOS-001_case_1=pass RULE-001=fail:no)"; rr_send red-3-1
# rep <id> <head> <case>…: a head report with ROW-002-T1's break and one of each case of HOS-001 named, sent; RT, its retested: rows
RT=''; rep() { _i=$1; rm -rf "$T/r/$_i"; rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 2\ncovers: RULE-001 3' "$2")${RT:+
retested: $RT}"; rr_put "$_i" cases-alpha.xml "$(rr_cases $ALL)"; shift 2
  rr_put "$_i" faults/ROW-002-T1/control.txt ROW-001; rr_put "$_i" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-001=pass)"
  for _c; do _w=''; for _k in 1 2 3; do if [ "$_k" != "$_c" ]; then _w="$_w HOS-001_case_$_k=pass"; elif [ "$_k" = 3 ]; then _w="$_w HOS-001_case_3=fail:gone"; else _w="$_w HOS-001_case_$_k=fail:two&#10;vid-forbidden-effect:&#32;HOS-001"; fi; done
    rr_put "$_i" "faults/HOS-001-case-$_c/control.txt" ROW-001; rr_put "$_i" "faults/HOS-001-case-$_c/cases-alpha.xml" "$(rr_cases $_w ROW-001=pass)"; done; rr_send "$_i"; }
A=pr-4-$H-1; B=pr-4-$H-2; C=pr-4-$H2-1; G='gap HOS-001 — no break of its case'
rep "$A" "$RR_H" 1 2 3; rd; ok 'a break of each case'
rep "$A" "$RR_H" 1 3; rd; is "$G [2]" 'one case with no folder'
rep "$A" "$RR_H" 3; rd; is "$G [1] [2]" 'two cases with none'
rep "$A" "$RR_H"; rd; is "$G [1] [2] [3]" 'no folder at all'
rep "$A" "$RR_H" 1 2 3; rm -rf "$T/r/$A/faults/HOS-001-case-2"; rr_put "$A" faults/HOS-001-case-2/inconclusive.txt 'could not be planted'; rr_send "$A"; rd; ok 'one tried, and left inconclusive'
# a break that names no case stands in for none
rep "$A" "$RR_H" 1 3; cp -R "$T/r/$A/faults/HOS-001-case-1" "$T/r/$A/faults/HOS-001"; rr_send "$A"; rd; is "$G [2]" 'a break of no named case'
# a break is judged by its own case's tests: another one skipped under it says nothing, as with a runner told to run that case alone
rep "$A" "$RR_H" 1 2 3; for _k in 1 2 3; do _f=$T/r/$A/faults/HOS-001-case-$_k/cases-alpha.xml; for _j in 1 2 3; do [ "$_j" = "$_k" ] || sed "s|<testcase name=\"HOS-001_case_$_j\" time=\"1\"/>|<testcase name=\"HOS-001_case_$_j\"><skipped/></testcase>|" "$_f" > "$T/f" && [ "$_j" = "$_k" ] || cat "$T/f" > "$_f"; done; done
grep -q '<skipped' "$T/r/$A/faults/HOS-001-case-1/cases-alpha.xml" || fail 'the scene has no skipped case'; rr_send "$A"; rd; ok 'the other cases skipped under each break'
# an earlier report: the attempt before, then the head before; two with some each; the row retested since
rep "$A" "$RR_H" 1 2 3; rep "$B" "$RR_H"; rd; ok 'the attempt before holds them all'
rep "$B" "$RR_H" 1; rd; ok 'the attempt before holds them all, and this one a part'
rep "$A" "$RR_H" 1 3; rep "$B" "$RR_H" 2; rd; is "$G [1] [3]" 'two attempts with a part each'; del "$B"
rep "$A" "$RR_H" 1 2 3; rm "$T/r/$A/cases-alpha.xml"; rr_send "$A"; rep "$B" "$RR_H" 1; rd; is "$G [2] [3]" 'an attempt before that is not whole'; del "$B"
rep "$A" "$RR_H" 1 2 3; rep "$C" "$RR_H2"; rd "$RR_H2"; ok 'the head before holds them all'
rep "$B" "$RR_H" 1; rd "$RR_H2"; ok 'the head before holds them all, its last attempt a part'
rep "$A" "$RR_H" 1 3; rep "$B" "$RR_H" 2; rd "$RR_H2"; is "$G [1] [2] [3]" 'two earlier reports with a part each'; del "$B"
rep "$A" "$RR_H" 1 2 3; RT=HOS-001; rep "$C" "$RR_H2" 1; rd "$RR_H2"; is "$G [2] [3]" 'retested since'; rep "$C" "$RR_H2" 1 2 3; rd "$RR_H2"; ok 'retested, and each broken again'; RT=''; del "$C"
# the control's break alone: no forbidden-effect line is asked of it; of an attack's case it is
sed "s/^\(- HOS-001: $EA\) \[1\] \[2\] \[3\],/\1 [3],/" "$T/base.md" > "$PL"; rep "$A" "$RR_H" 3; rd; ok 'a control with no forbidden effect'
sed "s/^\(- HOS-001: $EA\) \[1\] \[2\] \[3\],/\1 [1],/" "$T/base.md" > "$PL"; rep "$A" "$RR_H" 1; sed 's/vid-forbidden-effect/other/' "$T/r/$A/faults/HOS-001-case-1/cases-alpha.xml" > "$T/f"; cp "$T/f" "$T/r/$A/faults/HOS-001-case-1/cases-alpha.xml"; rr_send "$A"; rd; is 'gap HOS-001 — fault inconclusive' 'an attack with none'
# a note restates the line; a newer note again; one that names no case
cp "$T/base.md" "$PL"; rep "$A" "$RR_H" 1 3; say "- HOS-001: $EA [1] [3], $ONE; its disable: note, quoted:"; rd; ok 'a note that leaves a case out'
say "- HOS-001: $EA [1] [2], $ONE"; rd; is "$G [2]" 'a newer note that asks it again'
say "- HOS-001: make this row's fail-if true, and nothing else"; rd; ok 'a note that names no case'
# a case of another step's row, shown here: the ticket's own line, then a note's alone
sed "s/^\(- ROW-002-T1 (of .*\)\$/\1\n/" "$T/base.md" | awk -v l="- ROW-009: $EA [2], $ONE" '{ print } index($0, "- ROW-002-T1 (of ") == 1 { print l }' > "$PL"; rep "$A" "$RR_H" 1 2 3; rd; is 'gap ROW-009 — no break of its case [2]' "another row's case shown here"
cp "$T/base.md" "$PL"; say "- ROW-009: $EA [2], $ONE"; rd; is 'gap ROW-009 — no break of its case [2]' "another row's case, by a note"
rr_put "$A" faults/ROW-009-case-2/control.txt ROW-001; rr_put "$A" faults/ROW-009-case-2/cases-alpha.xml "$(rr_cases ROW-009_case_2=fail:no ROW-001=pass)"; rr_send "$A"; rd; ok "another row's case, broken"
# a reached ticket: its line under Rows a ruling reached, once the row is retested
sed 's/^- kind: step/- kind: reached/' "$T/base.md" | awk -v l="- HOS-001: $EA [1] [2] [3], $ONE" '/^## / { s = $0 } s == "## Faulted rows" && /^(-|>) / { next } s == "## Rows a ruling reached" && $0 == "none" { print "- HOS-001, its requirement REQ-001 changed:"; print "> REQ-001 | one"; print l; next } { print }' > "$PL"
rep "$A" "$RR_H" 1; rd; ok 'a reached row not retested'; RT=HOS-001; rep "$A" "$RR_H" 1; rd; is "$G [2] [3]" 'a reached row retested'; rep "$A" "$RR_H" 1 2 3; rd; ok 'a reached row retested, each case broken'; RT=''
echo 'ready-cases: ok'
