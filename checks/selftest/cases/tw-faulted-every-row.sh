#!/bin/sh
# Purpose: selftest case — every row of a new GitHub auto ticket is faulted (writer.sh lists()). On TW's toy, ROW-011 made an
# ordinary row and a step S06 cut of ROW-011, ROW-012 and ROW-013 (no number a multiple of ten), HOS-001, a protection row, and
# ROW-030, a row added whose number is a multiple of ten: (c) ROW-013 and ROW-011 made findings' rows (`origin: finding of …`,
# `origin: finding-007`) and ROW-012 given the subject `origin: finding` (its origin unchanged), S06's ticket
# written under GitHub manual faults ROW-011 and ROW-013 (findings' rows, whatever their numbers), ROW-030 and HOS-001 alone, HOS-001 with its
# disable: note, as before; (a) the same step's GitHub auto ticket faults all five, HOS-001 with its
# disable: note, each other row by the plain line; (b) a fix ticket for ROW-012 faults it. (d) That auto ticket, through the
# results reader and the decision, on made-up reports (fixtures/results-reports.sh), ROW-011, ROW-012, ROW-013 and HOS-001 red
# at T2 and passing at T3: ROW-011, whose test still passes under its fault, reads failing, its fault not proven; ROW-012, with
# no fault folder, reads evidence missing, no fault folder; ROW-013, its fault proven, reads accepted. Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy and made-up reports; it reads no shipped file by name
set -eu
unset VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; T=$T0/a; mkdir -p "$T"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "tw-faulted-every-row: $*" >&2; cat "$T/out" "$T/werr" "$T/post" >&2 2>/dev/null; exit 1; }
sec() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1" | grep -v '^[[:space:]]*$' || true; }
ids() { sec "$1" 'Faulted rows' | sed -n 's/^- \([A-Z]*-[0-9T-]*\)[: ].*/\1/p' | paste -sd ' ' -; }
PL="make this row's fail-if true, and nothing else"
tw_toy "$T/toy"
# S06: ROW-011 (an ordinary row now), ROW-012, ROW-013 and HOS-001, out of S02 and S04, and ROW-030, added
awk '{ print } /^ROW-020 / { print "ROW-030 | behavior | REQ-001 | anonymous | n/a | A saved search shows the day its last digest went out. Fails if a saved search shows no day, or a day no digest went out. | REQ-001 | owed: spec-only — first stage | origin: REQ-001" }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
pt_set ROW-011 'ROW-011 | behavior | REQ-010 | operator:admin | n/a | An operator sees the time of the last backup on the status page. Fails if the status page shows no time, or a time no backup was made. | REQ-010 | owed: spec-only — first stage | origin: REQ-010'
pt_rs 's/^\(step S02 .*rows: ROW-001 ROW-005 ROW-008\) ROW-012 ROW-013 \(ROW-015 ROW-016\) HOS-001 /\1 \2 /; s/^needs ROW-001 ROW-005 ROW-008 ROW-012 ROW-013 ROW-015 ROW-016 HOS-001 /needs ROW-001 ROW-005 ROW-008 ROW-015 ROW-016 /; s/^\(step S04 .*\) ROW-011 /\1 /; s/^needs ROW-002 ROW-009 ROW-011 /needs ROW-002 ROW-009 /'
awk '{ print } /^step S05 / { print "step S06 | name: the backup time, the listings at size and a feed read twice | modules: ingest digest | builds-on: S01 | rows: ROW-011 ROW-012 ROW-013 ROW-030 HOS-001 | lane: devagent" } /^needs ROW-017 / { print "needs ROW-011 ROW-012 ROW-013 ROW-030 HOS-001 | -" }' .vid/RUN-STATE.md > R.x && cat R.x > .vid/RUN-STATE.md && rm R.x
grep -q '^step S06 .*rows: ROW-011 ROW-012 ROW-013 ROW-030 HOS-001 ' .vid/RUN-STATE.md && grep -q '^ROW-030 ' INVENTORY.md && ! grep -q '^step S0[24] .*\(ROW-01[123]\|HOS-001\) ' .vid/RUN-STATE.md || fail 'the toy holds no step S06 of the four rows'
g add -A; g commit -qm 'S06'; pt_record; tw_ratify 'Yes, publish it' || fail 'the plan was not ratified again'
# (c) GitHub manual: as fm_toy (fixtures/form.sh) sets it up, ROW-011 and ROW-013 findings' rows, the plan ratified again, then S06's ticket written
for l in 'engines chromium firefox' 'row ROW-003 accepted' 'row ROW-004 accepted' 'closed S01' 'candidate 0' 'staged 0'; do tw_hand "$l"; done
printf 'state-repo: owner/vid-state\nissue-form: forms/issue.md\n' >> .vid/tw/settings
gh repo create owner/code-spec --private > /dev/null; gh repo create owner/vid-state --private > /dev/null
sed 's/^\(ROW-013 | .*\)| origin: domain property-form$/\1| origin: finding of stage 1/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^ROW-013 .*| origin: finding of stage 1$' INVENTORY.md || fail 'ROW-013 was not made a finding'"'"'s row'
sed 's/^\(ROW-012 | [^|]* | \)[^|]*|/\1origin: finding |/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^ROW-012 | [^|]* | origin: finding | ' INVENTORY.md || fail 'ROW-012 was not given the subject origin: finding'
sed 's/^\(ROW-011 | .*\)| origin: REQ-010$/\1| origin: finding-007/' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md
grep -q '^ROW-011 .*| origin: finding-007$' INVENTORY.md || fail 'ROW-011 was not made a finding'"'"'s row by number'
mkdir -p forms; fm_form forms/issue.md; g add forms/issue.md INVENTORY.md; g commit -qm 'the issue form, ROW-011 and ROW-013 findings'"'"' rows, ROW-012 a subject of those words'; git rev-parse HEAD > .vid/tw/applied
printf 'setup-answered key=state-repo value="owner/vid-state" words="that one" at=2026-11-19T09:00:00Z\nsetup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified in manual'
fm_prep S06 || fail "S06's ticket was not written under GitHub manual"; M=$FM_F
[ "$(ids "$M")" = 'ROW-011 ROW-013 ROW-030 HOS-001' ] || fail "(c) under GitHub manual S06 faults $(ids "$M")"
[ "$(sec "$M" 'Faulted rows')" = "$(printf -- '- ROW-011: %s\n- ROW-013: %s\n- ROW-030: %s\n- HOS-001: %s; its disable: note, quoted:\n> disable: remove the merge by source id from the ingest' "$PL" "$PL" "$PL" "$PL")" ] || fail "(c) the finding's row or HOS-001's line under GitHub manual is not as it should be"
rm -f "$M" "${M%.md}.meta"
# (a) GitHub auto: the same step's ticket, posted
printf 'setup-answered key=github-mode value="auto" words="auto, for the toy" at=2026-11-19T09:10:00Z\n' >> .vid/plan/setup
tw_ratify 'Yes, publish it' || fail 'the plan was not ratified in auto'
sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 && sh "$CHECKS/github.sh" tw-sync >> "$T/out" 2>&1 || fail 'the export or tw-sync failed'
tw_post step S06 || fail "S06's ticket was not posted in auto"; F=$TW_F; N=$TW_N
[ "$(ids "$F")" = 'ROW-011 ROW-012 ROW-013 ROW-030 HOS-001' ] || fail "(a) the auto ticket faults $(ids "$F")"
for r in ROW-011 ROW-012 ROW-013 ROW-030; do sec "$F" 'Faulted rows' | grep -qxF -- "- $r: $PL" || fail "(a) $r has not the plain line"; done
sec "$F" 'Faulted rows' | grep -qxF -- '> disable: remove the merge by source id from the ingest' || fail "(a) HOS-001's fault does not show its disable: note"
cp "$F" "$T0/auto.md"
# (b) a fix ticket for ROW-012, once S06's ticket is closed
tw_hand 'fix ROW-012 | a page of the listings at 10,000 jobs was out of order at the close run | close run 4500'
tw_close "$N"; sh "$CHECKS/github.sh" tw-sync > "$T/out" 2>&1 || fail 'tw-sync failed'
tw_post fix ROW-012 || fail "ROW-012's fix ticket was refused"; grep -qx -- '- kind: fix' "$TW_F" || fail '(b) not a fix ticket'
[ "$(ids "$TW_F")" = ROW-012 ] && sec "$TW_F" 'Faulted rows' | grep -qxF -- "- ROW-012: $PL" || fail "(b) the fix ticket faults $(ids "$TW_F")"
# (d) the auto ticket read and decided, as ticket 3 of the results reader's made-up project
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
H=$RR_H12; A=pr-4-$H-1; P='ROW-011=pass ROW-012=pass ROW-013=pass HOS-001=pass ROW-003=pass ROW-004=pass'
rr_put red-3-1 results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-011 ROW-012 ROW-013 HOS-001' "$RR_RED")"
rr_put red-3-1 cases-chromium.xml "$(rr_cases ROW-011=fail:no\ time ROW-012=fail:no\ page ROW-013=fail:two\ listings HOS-001=fail:two\ listings)"; rr_send red-3-1
rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\nenvironments: 1' "$RR_H")"; rr_put "$A" cases-chromium.xml "$(rr_cases $P)"; rr_put "$A" cases-firefox.xml "$(rr_cases $P)"
fa() { rr_put "$A" "faults/$1/control.txt" ROW-003; rr_put "$A" "faults/$1/cases-chromium.xml" "$(rr_cases "$1=$2" ROW-003=pass)"; }
fa ROW-011 pass; fa ROW-013 fail:two\ listings; fa HOS-001 'fail:two&#10;vid-forbidden-effect: HOS-001'; rr_send "$A"
sh "$RS" read --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || fail '(d) the results reader failed'
sh "$DS" decide --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || fail '(d) the decision failed'
grep -q "^ROW-011 failing, a weak test — its fault not proven, $A" "$T/out" || fail '(d) ROW-011 does not fail on its fault not proven'
grep -q "^ROW-012 evidence missing — no fault folder, $A" "$T/out" || fail '(d) ROW-012, red with no fault folder, is not evidence missing'
grep -qx 'ROW-013 accepted' "$T/out" || fail '(d) ROW-013, its fault proven, is not accepted'
exit 0
