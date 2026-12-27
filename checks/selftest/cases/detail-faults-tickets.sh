#!/bin/sh
# Purpose: selftest case — a merged row is proven when each test it was before the merge is (docs/specs/SPEC-DETAIL-SPEC.md, R8), in both GitHub modes. On TW's toy
# under PRD.md's `detail: normal`, ROW-011 (an ordinary row) and HOS-001 (an attack) each hold several former tests, ROW-012 one line of a case that owes none: (a) the
# GitHub auto ticket names on ROW-011's and HOS-001's Faulted rows line the cases that each owe a break, and says where their results go; ROW-012 and ROW-013 have the
# plain line; (b) so does the ticket of a row a ruling reached; a case shown at another step, or given up, is not asked for, and the ticket that shows it asks its break, a note says so and is read with the ticket; (c) in GitHub manual an ordinary row is chosen by its former tests' numbers, not its own. (d) Read and decided on made-up reports: three breaks, each caught by its own case's test, prove the row; two of three, one whose own
# case still passes though another failed, one inconclusive with no red of its own, one that names no case, never do; a control's break needs no forbidden-effect line,
# an attack's does. (e) In GitHub manual nothing is asked, and a break given that its case misses fails the row; a part never reads proven. A ticket that names no
# case is read as before. Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy and made-up reports; it reads no shipped file by name
set -eu
unset VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0/a; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "detail-faults-tickets: $*" >&2; cat "$T/out" "$T/werr" "$T/post" >&2 2>/dev/null; exit 1; }
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1" | grep -v '^[[:space:]]*$' || true; }
ids() { sec "$1" 'Faulted rows' | sed -n 's/^- \([A-Z]*-[0-9T-]*\)[: ].*/\1/p' | paste -sd ' ' -; }
PL="make this row's fail-if true, and nothing else"; EA="a break for each of its cases"; ONE="one at a time: make that case's result false, and nothing else"
tw_toy "$T/toy"
awk '/^```/ { b = /^```vid-prd-answers/ } { print } !d && /^grammar:/ { print "detail: normal"; d = 1 }' PRD.md > "$T/i"; grep -q '^detail: normal' "$T/i" || awk 'NR == 1 { print; print "detail: normal"; next } { print }' PRD.md > "$T/i"; cat "$T/i" > PRD.md
pt_set ROW-011 'ROW-011 | behavior | REQ-010 | operator:admin | n/a | An operator sees the time of the last backup on the status page. Fails if the status page shows no time, or a time no backup was made. | REQ-010 | owed: spec-only — first stage | origin: REQ-010 | cases: [1] a failed one last; [2] two in one minute; [3] control: one a day -> its time; [4] three in one minute'
awk '/^hostility \| HOS-001 / { print $0 " | cases: [1] at once; [2] a day later; [3] control: another one -> kept"; next } { print }' INVENTORY.md | sed '/^hostility | HOS-001 /s/disable: \([^|]*[^| ]\)/disable: [1] \1; [2] no key on the day/' > "$T/i" && cat "$T/i" > INVENTORY.md
awk '/^ROW-012 / { sub(/[ \t]*$/, ""); $0 = $0 " | cases: [1] the last page; [2] one page" } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
awk '/^ROW-004 / && !/cases:/ { sub(/[ \t]*$/, ""); $0 = $0 " | cases: [1] the first; [2] at size" } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
sc='| score: annoying/small, 2 a year | end:'; { cat NOTES.md 2>/dev/null || :; } | grep -v '^[ \t]*N-[0-9]' > "$T/i" || :
cat >> "$T/i" <<N
N-901 | REQ-010 | the last backup failed -> the one before | score: serious/annoying, once | end: ROW-011 [1], REQ-010
N-902 | REQ-010 | two in one minute -> the later one | score: serious/serious | end: ROW-011 [2], REQ-010
N-903 | REQ-010 | one a day -> its time | score: serious/small | end: ROW-011 [3], REQ-010
N-913 | REQ-010 | three in one minute -> the latest | score: serious/serious | end: ROW-011 [4], with N-902, REQ-010
N-904 | REQ-010 | sent at once -> one $sc HOS-001 [1], REQ-010
N-905 | REQ-010 | sent a day later -> one $sc HOS-001 [2], REQ-010
N-906 | REQ-010 | another one -> kept | score: serious/small | end: HOS-001 [3], REQ-010
N-907 | REQ-010 | the last page -> in order $sc ROW-012 [1], REQ-010
N-911 | REQ-010 | the first of them -> kept | score: serious/small | end: ROW-004 [1], REQ-010
N-912 | REQ-010 | at size -> kept | score: serious/small | end: ROW-004 [2], REQ-010
N-910 | REQ-010 | one page -> in order $sc ROW-012 [2], REQ-010
N
cat "$T/i" > NOTES.md
pt_rs 's/^\(step S02 .*rows: ROW-001 ROW-005 ROW-008\) ROW-012 ROW-013 \(ROW-015 ROW-016\) HOS-001 /\1 \2 /; s/^needs ROW-001 ROW-005 ROW-008 ROW-012 ROW-013 ROW-015 ROW-016 HOS-001 /needs ROW-001 ROW-005 ROW-008 ROW-015 ROW-016 /; s/^\(step S04 .*\) ROW-011 /\1 /; s/^needs ROW-002 ROW-009 ROW-011 /needs ROW-002 ROW-009 /'
awk '{ print } /^step S05 / { print "step S06 | name: the backup time and the listings at size | modules: ingest digest | builds-on: S01 | rows: ROW-011 ROW-012 ROW-013 HOS-001 | lane: devagent" } /^needs ROW-017 / { print "needs ROW-011 ROW-012 ROW-013 HOS-001 | -" }' .vid/RUN-STATE.md > R.x && cat R.x > .vid/RUN-STATE.md && rm R.x
g add -A; g commit -qm 'S06'; pt_record; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
for l in 'engines chromium firefox' 'row ROW-003 accepted' 'row ROW-004 accepted' 'closed S01' 'candidate 0' 'staged 0'; do tw_hand "$l"; done
# (c) GitHub manual: ROW-012 stands in by its former test N-910, ROW-011 by none, HOS-001 whole
printf 'state-repo: owner/vid-state\nissue-form: forms/issue.md\n' >> .vid/tw/settings
gh repo create owner/code-spec --private > /dev/null; gh repo create owner/vid-state --private > /dev/null
mkdir -p forms; fm_form forms/issue.md; g add forms/issue.md; g commit -qm 'the issue form'; git rev-parse HEAD > .vid/tw/applied
printf 'setup-answered key=state-repo value="owner/vid-state" words="that one" at=2026-11-19T09:00:00Z\nsetup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified in manual'
fm_prep S06 || fail "S06's ticket was not written under GitHub manual"; M=$FM_F
[ "$(ids "$M" | tr ' ' '\n' | sort | paste -sd ' ' -)" = 'HOS-001 ROW-012' ] || fail "(c) under GitHub manual S06 faults $(ids "$M")"
sec "$M" 'Faulted rows' | grep -qxF -- "- HOS-001: $EA [1] [2] [3], $ONE; its disable: note, quoted:" || fail "(c) HOS-001's line under GitHub manual"
rm -f "$M" "${M%.md}.meta"
# (a) GitHub auto
printf 'setup-answered key=github-mode value="auto" words="auto, for the toy" at=2026-11-19T09:10:00Z\n' >> .vid/plan/setup
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified in auto'
sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/out" 2>&1 || fail 'the export or tw-sync failed'
tw_post step S06 || fail "S06's ticket was not posted in auto"; F=$TW_F
[ "$(ids "$F")" = 'ROW-011 ROW-012 ROW-013 HOS-001' ] || fail "(a) the auto ticket faults $(ids "$F")"
sec "$F" 'Faulted rows' > "$T/out"; for l in "- ROW-011: $EA [1] [2] [3], $ONE" "- ROW-012: $PL" "- ROW-013: $PL" "- HOS-001: $EA [1] [2] [3], $ONE; its disable: note, quoted:"; do grep -qxF -- "$l" "$T/out" || fail "(a) no line: $l"; done
grep -qF 'as ROW-011-case-1.' "$T/out" || fail '(a) the ticket does not say where the results of each break go'
cp "$F" "$T0/auto.md"
# a case shown at another step, or given up: its break is not asked here; the row keeps its other ones
printf 'ROW-011\t[2]\tS04\topen\tit is built there\tthe plan\nROW-012\t[1]\tS04\truled\tnever\tthe plan\nROW-004\t[2]\tS06\topen\tthe size comes here\tthe plan\n' > .vid/plan/later
L=$(sh "$CHECKS/writer.sh" write amend "$TW_N" 2> "$T/werr") || fail '(a) the ticket was not written again'; sec "$L" 'Faulted rows' > "$T/out"; for l in "- ROW-011: $EA [1] [3], $ONE" "- ROW-012: $PL" "- ROW-004: $EA [2], $ONE"; do grep -qxF -- "$l" "$T/out" || fail "(a) with a case shown elsewhere, no line: $l"; done
# given up, or left to a deploy: another case of the same former test takes the break. A note tells the lines that changed, and the ticket is read with them
for s in 'S04	ruled' 'ROW-016	carried'; do printf 'ROW-011\t[2]\t%s\tnever here\tthe plan\nROW-004\t[2]\tS06\topen\tthe size comes here\tthe plan\n' "$s" > .vid/plan/later
  L=$(sh "$CHECKS/writer.sh" write note "$TW_N" 2> "$T/werr") || fail '(a) the note was not written'; cp "$L" "$T/out"
  for l in "- ROW-011: $EA [1] [3] [4], $ONE" "- ROW-004: $EA [2], $ONE"; do grep -qxF -- "$l" "$L" || fail "(a) $s: the note does not say: $l"; done; ! grep -q '^- ROW-01[23]: \|^- HOS-001: ' "$L" || fail '(a) the note repeats a line that did not change'; done
cp .vid/tw/log "$T/log"; cp "${L%.md}.writing" ".vid/tw/out/noted-$TW_N.md"; echo "noted $TW_N qhash=x export=x at=2026-12-02T00:00:00Z" >> .vid/tw/log
sh -c '. "$1/lib.sh"; tkw "$2"' x "$CHECKS" "$TW_N" < /dev/null > "$T/tkw" 2> "$T/werr"; sec "$T/tkw" 'Faulted rows' > "$T/out"; for l in "- ROW-011: $EA [1] [3] [4], $ONE" "- ROW-012: $PL" "- ROW-004: $EA [2], $ONE"; do [ "$(grep -cxF -- "$l" "$T/out")" = 1 ] || fail "(a) after the note the ticket is not read with: $l"; done
[ "$(grep -c '^- ROW-011: ' "$T/out")" = 1 ] || fail '(a) after the note the old line stands too'
cat "$T/log" > .vid/tw/log; rm -f .vid/plan/later ".vid/tw/out/noted-$TW_N.md" "$L" "${L%.md}.writing" "${L%.md}.meta"
# (b) a ruling reaches the merged row: its ticket faults nothing by its list, and says what a retest of the row owes
for l in 'row ROW-011 accepted fault-proven' 'row HOS-001 accepted fault-proven' 'row ROW-012 accepted' 'row ROW-013 accepted'; do tw_hand "$l"; done; tw_close "$TW_N"; sh "$CHECKS/github.sh" tw-sync > "$T/out" 2>&1 || :
tw_hand 'reached ROW-011 REQ-010'; tw_post reached || fail '(b) the reached ticket was not posted'; cp "$TW_F" "$T0/reached.md"
[ "$(sec "$T0/reached.md" 'Faulted rows')" = none ] && sec "$T0/reached.md" 'Rows a ruling reached' | grep -qxF -- "- ROW-011: $EA [1] [2] [3], $ONE" || { cp "$T0/reached.md" "$T/out"; fail '(b) the reached ticket names no cases'; }
# (d) the auto ticket read and decided, as ticket 3 of the results reader's made-up project; ROW-012 and ROW-013 are proven throughout
T=$T0/d; mkdir -p "$T"; . "$CHECKS/selftest/fixtures/results-reports.sh"
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') cat "$FAKEGH/prs/$3/labels" 2>/dev/null | paste -sd , -; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments"; echo OPEN > "$T/gh/issues/3/state"
sed 's/^- number: .*/- number: 3/' "$T0/auto.md" > .vid/tw/out/issue-3.md
H=$RR_H12; A=pr-4-$H-1; W='ROW-012=pass ROW-013=pass ROW-003=pass ROW-004=pass'; for k in 1 2 3; do W="$W ROW-011_case_$k=pass HOS-001_case_$k=pass"; done
rr_put red-3-1 results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-011 ROW-012 ROW-013 HOS-001' "$RR_RED")"
rr_put red-3-1 cases-chromium.xml "$(rr_cases ROW-011_case_1=fail:no ROW-011_case_2=pass ROW-011_case_3=fail:no ROW-012=fail:no ROW-013=fail:no HOS-001_case_1=fail:no HOS-001_case_2=fail:no HOS-001_case_3=fail:no)"; rr_send red-3-1
# br <folder> <row> <the cases that fail under it> [<message>]: the row's three cases under one break, the control ROW-003
br() { set -- "$1" "$2" "$3" "${4:-wrong}"; _c=''; for k in 1 2 3; do case " $3 " in *" $k "*) _c="$_c $2_case_$k=fail:$4" ;; *) _c="$_c $2_case_$k=pass" ;; esac; done; rr_put "$A" "faults/$1/control.txt" ROW-003; rr_put "$A" "faults/$1/cases-chromium.xml" "$(rr_cases $_c ROW-003=pass)"; }
FE='two&#10;vid-forbidden-effect:&#32;HOS-001'
new() { rm -rf "$T/r/$A" .vid/decide .vid/results; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 1' "$RR_H")"; for e in chromium firefox; do rr_put "$A" cases-$e.xml "$(rr_cases $W)"; done
  for r in ROW-012 ROW-013; do rr_put "$A" "faults/$r/control.txt" ROW-003; rr_put "$A" "faults/$r/cases-chromium.xml" "$(rr_cases $r=fail:no ROW-003=pass)"; done
  br ROW-011-case-1 ROW-011 1; br ROW-011-case-2 ROW-011 '1 2'; br ROW-011-case-3 ROW-011 3; br HOS-001-case-1 HOS-001 1 "$FE"; br HOS-001-case-2 HOS-001 2 "$FE"; br HOS-001-case-3-kept HOS-001 3; }
go() { rr_send "$A"; sh "$RS" read --ticket 3 --pr 4 --head "$RR_H" > "$T/ev" 2>&1 || { cp "$T/ev" "$T/out"; fail '(d) the results reader failed'; }; sh "$DS" decide --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || fail '(d) the decision failed'; }
flt() { awk -F'\t' -v r="$1" 'NF == 6 && $1 == r { print $5 }' "$T/ev"; }
is() { [ "$(flt "$1")" = "$2" ] || { cp "$T/ev" "$T/out"; fail "$4: $1 reads $(flt "$1"), not $2"; }; grep -q "^$1 $3" "$T/out" || fail "$4: $1 is not decided '$3'"; }
new; go; is ROW-011 proven accepted 'each break caught by its own case'; is HOS-001 proven accepted 'an attack, its control broken with no forbidden effect'
new; rm -rf "$T/r/$A/faults/ROW-011-case-3" "$T/r/$A/faults/HOS-001-case-2"; go; is ROW-011 missing 'evidence missing — no break of its case \[3\], ' 'two breaks of three'; is HOS-001 missing 'evidence missing — no break of its case \[2\], ' 'an attack with one break lacking'
new; rm -rf "$T/r/$A/faults/ROW-011-case-3"; br ROW-011 ROW-011 '1 2 3'; go; is ROW-011 missing 'evidence missing — no break of its case \[3\]' 'a break that names no case stands in for one'
new; br ROW-011-case-2 ROW-011 '1 3'; go; is ROW-011 not-proven 'failing, a weak test' 'another case failed under the break of [2]'
new; br HOS-001-case-2 HOS-001 2; go; is HOS-001 inconclusive accepted 'an attack with no forbidden effect, red before'
new; W0=$W; W=$(echo "$W" | sed 's/ROW-011_case_3=pass//'); for e in chromium firefox; do rr_put "$A" cases-$e.xml "$(rr_cases $W)"; done; W=$W0; go; is ROW-011 missing 'evidence missing — no break of its case \[3\], which did not pass at the head' 'a case that never passed at the head is proven by its break'
br ROW-011-case-3 ROW-011 '1 2'; go; is ROW-011 not-proven 'failing, a weak test' 'a case that never passed at the head hides that its test misses its break'
new; W=$(echo "$W" | sed 's/ROW-011_case_3=pass//'); rr_put "$A" cases-firefox.xml "$(rr_cases $W)"; W=$W0; go; is ROW-011 proven accepted 'a case that one engine alone has'
new; rm -rf "$T/r/$A/faults/ROW-011-case-1"; rr_put "$A" faults/ROW-011-case-1/inconclusive.txt 'could not be planted'; go; is ROW-011 inconclusive accepted 'an inconclusive break of a case with a red of its own'
new; rm -rf "$T/r/$A/faults/ROW-011-case-2"; rr_put "$A" faults/ROW-011-case-2/inconclusive.txt 'could not be planted'; go; is ROW-011 inconclusive 'evidence missing — fault inconclusive' 'an inconclusive break of a case with no red'
new; W=$(echo "$W" | sed 's/ROW-011_case_3=pass//'); for e in chromium firefox; do rr_put "$A" cases-$e.xml "$(rr_cases $W)"; done; W=$W0; rr_put "$A" faults/ROW-011-case-3/cases-chromium.xml "$(rr_cases ROW-011_case_1=pass ROW-011_case_2=pass ROW-003=pass)"
go; is ROW-011 missing 'evidence missing — no break of its case \[3\], which did not pass at the head' 'a case gone at the head and under its break, red before'
# a case another step shows, or the owner gave up, owes no break on the row's own ticket, though its line names it
for s in open ruled; do mkdir -p .vid/plan; printf 'ROW-011\t[3]\tS05\t%s\tbuilt there\t-\n' "$s" > .vid/plan/later; new; rm -rf "$T/r/$A/faults/ROW-011-case-3"; go; is ROW-011 proven accepted "a case $s elsewhere"; done
rm .vid/plan/later
# the ticket that shows it asks its break, though the row is a regression row there
awk '$0 == "- ROW-013: '"$PL"'" { print "- ROW-003: '"$EA"' [3], '"$ONE"'" } { print }' "$T0/auto.md" | sed 's/^- number: .*/- number: 3/; s/^- ROW-012$/- ROW-012/' > "$T/tkt"; awk '/^## / { s = $0 } { print } s == "## Regression rows" && $0 == s { print "\n- ROW-003" }' "$T/tkt" > .vid/tw/out/issue-3.md
br3() { rr_put "$A" faults/ROW-003-case-3/control.txt ROW-004; rr_put "$A" faults/ROW-003-case-3/cases-chromium.xml "$(rr_cases ROW-003=pass ROW-003_case_3=$1 ROW-004=pass)"; }
W="$W0 ROW-003_case_3=pass"; new; go; is ROW-003 missing 'evidence missing — no fault folder' 'a case shown here with no break'
new; br3 fail:no; go; is ROW-003 proven passing 'a case shown here, its break caught'
new; br3 pass; go; is ROW-003 not-proven 'failing, a weak test' 'a case shown here whose test misses its break'
new; rr_put "$A" faults/ROW-003-case-3/inconclusive.txt 'could not be planted'; go; is ROW-003 missing 'evidence missing — no break of its case \[3\]' 'a case shown here, never red, its break inconclusive'
# two cases shown here, one broken in the first attempt and none in the second: the first proves the row no more than it did by itself
sed "s/^- ROW-003: $EA \[3\]/- ROW-003: $EA [2] [3]/" .vid/tw/out/issue-3.md > "$T/tkt"; cat "$T/tkt" > .vid/tw/out/issue-3.md; mkdir -p .vid/plan; printf 'ROW-003\t[2][3]\tS06\topen\tbuilt here\t-\n' > .vid/plan/later
[ ! -f .vid/tw/log ] || cp .vid/tw/log "$T/log"; printf 'published 3 kind=step step=S06 rows=ROW-011,ROW-012,ROW-013,HOS-001 at=2026-01-02T00:00:00Z\n' > .vid/tw/log
W="$W0 ROW-003_case_2=pass ROW-003_case_3=pass"; new; br3 fail:no; rr_send "$A"; A1=$A; A=pr-4-$H-2; new; rm -rf "$T/r/$A/faults/ROW-003-case-3"; rr_send "$A"; sh "$RS" read --ticket 3 --pr 4 --head "$RR_H" > "$T/ev" 2>&1 || { cp "$T/ev" "$T/out"; fail '(d) the results reader failed'; }
[ "$(flt ROW-003)" = missing ] && ! grep -q "^stands	ROW-003	proven" "$T/ev" || { cp "$T/ev" "$T/out"; fail 'one break of two in an earlier attempt proves a row shown here'; }
git --git-dir=.vid/code update-ref -d "refs/heads/vid-results/$A"; rm -rf "$T/r/$A"; A=$A1; W=$W0; rm -f .vid/plan/later .vid/tw/log; [ ! -f "$T/log" ] || cp "$T/log" .vid/tw/log
# a ticket that names no case: one break is enough, as before
sed "s/: $EA [^:]*: make that case's result false/: make this row's fail-if true/" "$T0/auto.md" | sed 's/^- number: .*/- number: 3/' > .vid/tw/out/issue-3.md; new; rm -rf "$T/r/$A/faults/ROW-011-case-2" "$T/r/$A/faults/ROW-011-case-3"; go; is ROW-011 proven accepted 'a ticket of before'
# the reached ticket, its row retested: one break of three proves nothing there either
sed 's/^- number: .*/- number: 3/' "$T0/reached.md" > .vid/tw/out/issue-3.md; printf 'published 3 kind=reached rows=ROW-011 at=2026-01-02T00:00:00Z\n' > .vid/tw/log
rt() { rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 1\nretested: ROW-011 | why: changed' "$RR_H")"; go; }
new; rm -rf "$T/r/$A/faults/ROW-011-case-2" "$T/r/$A/faults/ROW-011-case-3"; rt; [ "$(flt ROW-011)" != proven ] && ! grep -q '^ROW-011 \(accepted\|passing\)' "$T/out" || fail 'on a reached ticket one break of three proves the row'
new; rt; [ "$(flt ROW-011)" = proven ] || { cp "$T/ev" "$T/out"; fail 'on a reached ticket three breaks do not prove the row'; }
# a row of an earlier ticket, retested here: its breaks are those its own ticket names, as a later note restates them
rr_ticket 3 step '> ROW-020 | behavior | a | b | n/a | One. | REQ-001 | origin: REQ-001
- ROW-020 marks: none' '- ROW-011' "- ROW-020: $PL"; sed 's/^- primary: .*/- primary: chromium/' .vid/tw/out/issue-3.md > "$T/tkt"; cat "$T/tkt" > .vid/tw/out/issue-3.md
sed 's/^- number: .*/- number: 7/' "$T0/auto.md" > .vid/tw/out/issue-7.md; printf 'published 7 kind=step step=S06 rows=ROW-011,ROW-012,ROW-013,HOS-001 at=2026-01-02T00:00:00Z\npublished 3 kind=step step=S07 rows=ROW-020 at=2026-01-03T00:00:00Z\n' > .vid/tw/log
W="$W0 ROW-020=pass"; new; rm -rf "$T/r/$A/faults/ROW-011-case-2"; rt; [ "$(flt ROW-011)" = missing ] && grep -q 'no break of its case \[2\]' "$T/ev" || { cp "$T/ev" "$T/out"; fail 'a retested row owes no break for a case its own ticket names'; }
sed "s/^- ROW-011: $EA .*/- ROW-011: $EA [1] [3], $ONE/" .vid/tw/out/issue-7.md > .vid/tw/out/noted-7.md; echo 'noted 7 qhash=x export=x at=2026-01-04T00:00:00Z' >> .vid/tw/log
new; rm -rf "$T/r/$A/faults/ROW-011-case-2"; rt; [ "$(flt ROW-011)" = proven ] || { cp "$T/ev" "$T/out"; fail 'a retested row is judged by its ticket as published, not as the note restates it'; }
new; rm -rf "$T/r/$A/faults/ROW-011-case-3"; rt; [ "$(flt ROW-011)" = missing ] && grep -q 'no break of its case \[3\]' "$T/ev" || { cp "$T/ev" "$T/out"; fail 'a retested row owes no break for a case the note names'; }
echo 'detail-faults-tickets: ok'
