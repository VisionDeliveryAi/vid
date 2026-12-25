#!/bin/sh
# Purpose: selftest case — a report of a few rows does not hide the whole run of the same commit (PD-4), checks/results.sh, at a pull
# request's head and in a close's chunk. A whole run in which one row could not run, then a second attempt at that commit holding that
# row alone, passed: every row reads passed, each from the newest attempt that holds a case of it, a rule row's covers with it. A row the
# first attempt failed and the second leaves out stays failed; a row the second attempt holds reads as the second says. In GitHub
# auto a report under an id of its own is not read. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "results-partial-attempt: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
R=$CHECKS/results.sh; rr_project; TAB=$(printf '\t'); C=$RR_H2; I=30; BAD=0; rr_good
# hd <k> <covers|-> <row=state>…: attempt k of the head's report; t3 <row> <state> <what>: the row's state in the head's evidence
hd() { i=pr-4-$RR_H12-$1; v=$2; shift 2; rm -rf "$T/r/$i"; rr_put "$i" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 2' "$RR_H"; [ "$v" = - ] || printf '\ncovers: %s' "$v")"; rr_put "$i" cases-alpha.xml "$(rr_cases "$@")"; rr_send "$i"; }
rd() { sh "$R" read --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || fail 'the head was not read'; }
t3() { awk -F'\t' -v r="$1" -v s="$2" 'NF == 6 && $1 == r && $4 == s { f = 1 } END { exit !f }' "$T/out" || { echo "head: $1 is not $2: $3" >&2; BAD=1; }; }
hd 1 'RULE-001 3' ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=err:setup:\ no\ door RULE-001=pass ROW-009=pass; rd; t3 ROW-001 passed 'the whole run alone'; t3 RULE-001 passed 'the whole run alone'; [ "$BAD" = 0 ] || fail 'the whole run does not read passed: nothing is proved'
i=rerun; rr_put "$i" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 2' "$RR_H")"; rr_put "$i" cases-alpha.xml "$(rr_cases HOS-001=pass)"; rr_send "$i"; rd; ! awk -F'\t' '$1 == "HOS-001" && $4 == "passed" { f = 1 } END { exit !f }' "$T/out" && ! grep -q rerun "$T/out" || fail 'a report under another id was read'
hd 2 - HOS-001=pass; rd; t3 HOS-001 passed 'run again alone'; for r in ROW-001 ROW-002-T1 ROW-002-T2 RULE-001; do t3 "$r" passed 'the whole run holds it, passed'; done
hd 2 - HOS-001=fail:broke; rd; t3 HOS-001 failed 'the newest attempt that holds it failed'
hd 1 'RULE-001 3' ROW-001=fail:no ROW-002-T1=pass ROW-002-T2=pass HOS-001=err:setup:\ no\ door RULE-001=pass ROW-009=pass; hd 2 - HOS-001=pass; rd; t3 ROW-001 failed 'failed in the whole run and left out after'
# the covers: line of the attempt the rule row is read from: the newest one's says nothing of it, a zero or a number
hd 1 'RULE-001 3' ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass; hd 2 'RULE-001 0' HOS-001=pass; rd; t3 RULE-001 passed 'its covers line is the attempt it is read from'
hd 1 - ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass; hd 2 'RULE-001 5' HOS-001=pass; rd; t3 RULE-001 missing 'the attempt that holds it has no covers line'
# a close's chunk
mkdir -p .vid/decide/close/S01; printf 'issue\t%s\ncommit\t%s\nchunk\tp1c1\talpha\tROW-001 ROW-009 HOS-001\n' "$I" "$C" > .vid/decide/close/S01/ask
cr() { i=req-$I-p1c1-$1; shift; rm -rf "$T/r/$i"; rr_put "$i" results.txt "$(printf 'by: TM\ncommit: %s' "$C")"; rr_put "$i" cases-alpha.xml "$(rr_cases "$@")"; rr_send "$i"; }
cl() { sh "$R" close --step S01 > "$T/out" 2>&1 || fail 'the close was not read'; }
ln() { l=$(printf '%s\t' "$@"); grep -qxF "${l%"$TAB"}" "$T/out" || { echo "chunk: no line: $*" >&2; BAD=1; }; }
cr 1 ROW-001=pass ROW-009=pass HOS-001=err:setup:\ no\ door; cr 2 HOS-001=pass; cl; ln chunk p1c1 green 2; ln row p1c1 alpha ROW-001 passed; ln row p1c1 alpha HOS-001 passed
[ "$BAD" = 0 ] || fail 'the second, partial attempt hides the first'
exit 0
