#!/bin/sh
# Purpose: selftest case — DevAgent's `run.sh ready` is never wider than ViD's decision (the testing strategy, amendment 1, R): the same
# planted reports read by `run.sh ready` and by results.sh read and decide.sh, scene by scene. Each gap line ready prints is a reason or a
# ticket line the decision gives at that head: no head report (every row's `no head report`), a row's `no fault folder` and `no case of
# it in the results`, the ticket's `sort evidence missing — no grade report` and `— no sort report`. A rule row with neither case nor
# covers: line, which the decision gives as `no covers: line`, ready does not name; a faulted row proven at an earlier head is no gap at a
# later one, one ViD never decided too (its branch had moved on), a retested row with no folder at its head is; a break its test misses is a gap (`its
# fault not proven`), and so is one left inconclusive by its control, and a test the grade calls weak with no break of it planted since. What ViD reads otherwise ready reads so: a failure in an engine the ticket does not ask,
# a comment after the closing tag, a name in character references; a branch holding more than its report is the ticket's gap alone; a
# refused grade gives no line on the grade or the sort. A complete set is `ready` and the ticket accepted. Skips where devagent/ is
# absent. One gap is DevAgent's own, no reason of ViD's: a head that conflicts with main (WAITS-SPEC, R3). On a reached ticket a retested journey owes a proof of each transition, which one break of another does not give. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RUN=$CHECKS/../devagent/test-manager/run.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "ready-parity: $*" >&2; cat "$T/out" "$T/dec" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments"; echo OPEN > "$T/gh/issues/3/state"
W=$T/work; mkdir -p "$W/tickets"; printf 'repo: %s/p/.vid/code\n' "$T" > "$W/dev-setup.txt"; O="git --git-dir=$T/p/.vid/code"
awk '{ print } $0 == "## Roles" { print ""; print "- T5 (GR, SR): at the ticket'"'"'s first head alone, two graders." }' .vid/tw/out/issue-3.md > "$W/tickets/3-plain.md"
del() { $O update-ref -d "refs/heads/vid-results/$1"; }
# both <head> <the gap lines expected, one a line, or ready>: ready's lines are those, and each one the decision at that head gives
both() { RC=0; sh "$RUN" ready --setup "$W/dev-setup.txt" --ticket 3 --pr 4 --head "$1" > "$T/out" 2>&1 || RC=$?
  [ "$(cat "$T/out")" = "$2" ] || fail "ready at ${1%"${1#????????????}"} is not: $2"
  rm -f .vid/decide/trend .vid/decide/stops; sh "$RS" read --ticket 3 --pr 4 --head "$1" > /dev/null 2>&1 || :; sh "$DS" decide --ticket 3 --pr 4 --head "$1" > "$T/dec" 2>&1 || fail 'the decision failed'
  if [ "$2" = ready ]; then [ "$RC" = 0 ] || fail "ready exited $RC"; return 0; fi; [ "$RC" = 1 ] || fail "gaps exited $RC"
  while IFS= read -r l; do r=${l#gap }; r=${r%% *}; w=${l#* — }
    w=${w%%:*}; case $w in 'a weak test by the grade'*) grep -qx 'sort evidence missing — no sort report' "$T/dec" ;; 'no head report') grep -Eq '^[A-Z]+-[0-9A-Z-]+ .*(no head report|report refused)' "$T/dec" ;; 'no grade report'|'no sort report') grep -qx "sort evidence missing — $w" "$T/dec" ;;
      *) grep -q "^$r .*$w" "$T/dec" ;; esac || fail "ready says '$l', the decision does not"; done < "$T/out"; }
rr_good; H=$RR_H12; A=pr-4-$H-2
# the first head, no fault run yet: the two needed faults
both "$RR_H" "$(printf 'gap ROW-002-T1 — no fault folder\ngap HOS-001 — no fault folder')"
# the fault run: complete, ready, and the ticket accepted
mkdir -p "$T/r/$A"; cp "$T/r/pr-4-$H-1/results.txt" "$T/r/pr-4-$H-1/cases-alpha.xml" "$T/r/$A/"
fa() { rr_put "$1" "faults/$2/control.txt" ROW-001; rr_put "$1" "faults/$2/cases-alpha.xml" "$(rr_cases "$2=fail:x&#10;vid-forbidden-effect: $2" ROW-001=pass)"; }
fa "$A" ROW-002-T1; fa "$A" HOS-001; rr_send "$A"; both "$RR_H" ready; grep -qx 'ticket: accepted' "$T/dec" || fail 'a complete set is not accepted'
# a row with no case; a rule row with neither case nor covers: line, which ready leaves to the decision
B=pr-4-$H-3; mkdir -p "$T/r/$B"; cp -R "$T/r/$A/." "$T/r/$B/"; printf 'by: TM\ncommit: %s\nenvironments: 2\n' "$RR_H" > "$T/r/$B/results.txt"
rr_put "$B" cases-alpha.xml "$(rr_cases ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass ROW-009=pass)"; rr_send "$B"
both "$RR_H" ready; grep -qx 'ticket: accepted' "$T/dec" || fail 'a row the newest attempt leaves out is not read from the one before'
del "pr-4-$H-1"; del "$A"; both "$RR_H" 'gap ROW-001 — no case of it in the results'; grep -q '^RULE-001 .*no covers: line' "$T/dec" || fail 'the decision does not give the rule row its covers: line'; del "$B"; rr_send "pr-4-$H-1"; rr_send "$A"
# an attempt of one row, its break in the attempt before: each other row, its covers: and its break stand; a failure there stands too, and in the newest one it fails
mkdir -p "$T/r/$B"; printf 'by: TM\ncommit: %s\nenvironments: 2\n' "$RR_H" > "$T/r/$B/results.txt"; rr_put "$B" cases-alpha.xml "$(rr_cases HOS-001=pass)"; rr_send "$B"; both "$RR_H" ready; grep -qx 'ticket: accepted' "$T/dec" || fail 'an attempt of one row hides the others'
rr_put "$B" cases-alpha.xml "$(rr_cases HOS-001=fail:broke)"; rr_send "$B"; both "$RR_H" ready; grep -q '^HOS-001 failing' "$T/dec" || fail 'a failure in an attempt of one row is not read'; del "$B"; rm -rf "$T/r/$B"; mkdir -p "$T/r/$B"; cp -R "$T/r/$A/." "$T/r/$B/"; rm -rf "$T/r/$B/faults"
# what ViD reads otherwise: a failure in an engine the ticket does not ask, a comment after the closing tag, a name in character references
cp -R "$T/r/$A/." "$T/r/$B/"; rm -rf "$T/r/$B/faults/ROW-002-T1"; rr_put "$B" cases-beta.xml "$(rr_cases ROW-002-T1=fail:broke)"; rr_send "$B"; both "$RR_H" ready; grep -q '^ROW-002-T1 failing' "$T/dec" || fail 'the decision does not fail the row in the other engine'; del "$B"
rm -rf "$T/r/$B"; mkdir -p "$T/r/$B"; cp -R "$T/r/$A/." "$T/r/$B/"; echo '<!-- complete -->' >> "$T/r/$B/cases-alpha.xml"; rr_send "$B"; both "$RR_H" ready
rr_put "$B" cases-alpha.xml "$(rr_cases 'ROW&#45;001=pass' ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass)"; rr_send "$B"; both "$RR_H" ready
# a branch holding more than its report: refused, so no row's line, the ticket's alone
rr_put "$B" cases-alpha.xml "$(rr_cases ROW-009=pass)"; RR_EXTRA=stray.txt; rr_send "$B"; RR_EXTRA=; both "$RR_H" 'gap ticket — no head report'; del "$B"
# a grade ViD refuses: no line on the grade or the sort
G=grade-pr-4-$H-1; cp -R "$T/r/$G" "$T/g-kept"; rr_put "$G" grade.txt "$(printf 'by: TM\ncommit: %s\nROW-001 unclear — investigate' "$RR_H")"; rr_send "$G"; del "sort-pr-4-$H-1"
both "$RR_H" ready; grep -q '^sort evidence missing — grade report refused' "$T/dec" || fail 'the decision does not refuse the grade'; rm -rf "$T/r/$G"; cp -R "$T/g-kept" "$T/r/$G"; rr_send "$G"; rr_send "sort-pr-4-$H-1"
# no grade report; no sort report
del "grade-pr-4-$H-1"; both "$RR_H" 'gap ticket — no grade report'; rr_send "grade-pr-4-$H-1"
del "sort-pr-4-$H-1"; both "$RR_H" 'gap ticket — no sort report'; rr_send "sort-pr-4-$H-1"
# main moved into a clash: ready's own gap, the one the decision does not give, and the ticket is accepted all the same
M=$($O rev-parse refs/heads/main); git -C "$T/w" checkout -q "$RR_tests"; echo other > "$T/w/head.txt"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm other; git -C "$T/w" push -q -f "$T/p/.vid/code" HEAD:refs/heads/main; git -C "$T/w" checkout -q main
RC=0; sh "$RUN" ready --setup "$W/dev-setup.txt" --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = 'gap ticket — conflicts with main: head.txt' ] || fail "the clash with main ($RC)"
rm -f .vid/decide/trend .vid/decide/stops; sh "$RS" read --ticket 3 --pr 4 --head "$RR_H" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr 4 --head "$RR_H" > "$T/dec" 2>&1; grep -qx 'ticket: accepted' "$T/dec" && ! grep -q 'conflicts with main' "$T/dec" || fail 'the decision looks at the clash with main'; $O update-ref refs/heads/main "$M"
# no head report
del "pr-4-$H-1"; del "$A"; both "$RR_H" 'gap ticket — no head report'; rr_send "pr-4-$H-1"; rr_send "$A"; both "$RR_H" ready
# a later head: the faulted rows proven at the first stand; a retested row with no folder at this head is a gap
Q=pr-4-$(printf %s "$RR_H2" | cut -c1-12)-1; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2\nretested: HOS-001' "$RR_H2")"; rr_put "$Q" cases-alpha.xml "$(rr_cases $RR_ALL)"; rr_send "$Q"
both "$RR_H2" 'gap HOS-001 — no fault folder'
fa "$Q" HOS-001; rr_send "$Q"; both "$RR_H2" ready
# a break its test misses at this head: the row's case passes with it in
rr_put "$Q" faults/HOS-001/cases-alpha.xml "$(rr_cases HOS-001=pass ROW-001=pass)"; rr_send "$Q"; both "$RR_H2" 'gap HOS-001 — its fault not proven: its test still passes with the break in'
# a control with no case in the head report, of a row with no red to stand beside it; with its red there the row passes
fa "$Q" HOS-001; rr_put "$Q" faults/HOS-001/control.txt ROW-055; rr_send "$Q"; both "$RR_H2" ready
cp -R "$T/r/red-3-1" "$T/red-kept"; rr_put red-3-1 cases-alpha.xml "$(rr_cases ROW-001=fail:no ROW-002-T1=fail:no ROW-002-T2=fail:no RULE-001=fail:no)"; rr_send red-3-1
both "$RR_H2" "gap HOS-001 — fault inconclusive: its control ROW-055 did not pass in this head's report, or has no case there"; rm -rf "$T/r/red-3-1"; mv "$T/red-kept" "$T/r/red-3-1"; rr_send red-3-1
# the grade calls a test weak at this head: a gap while no break of it is planted here, none once one is
cp -R "$T/r/$G" "$T/g-kept2"; G2=grade-pr-4-${Q#pr-4-}; del "grade-pr-4-$H-1"; del "sort-pr-4-$H-1"; rr_put "$G2" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-001 breached test — it asserts nothing' "$RR_H2")"; rr_send "$G2"; fa "$Q" HOS-001; rr_send "$Q"
both "$RR_H2" 'gap ROW-001 — a weak test by the grade, with no break of it planted at this head'
del "$G2"; rr_send "$G"; rr_send "sort-pr-4-$H-1"
# proofs at a head ViD never decided: they stand at the next, but a retested row's, and one whose test missed a later break
rm -rf .vid/decide "$T/r/$Q/faults"; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$RR_H2")"; rr_send "$Q"; both "$RR_H2" ready; grep -qx 'ticket: accepted' "$T/dec" || fail 'a proof at a head never decided does not stand'
# nor one older than its row's amendment, which ViD alone reads: in GitHub auto a loosened criterion that stays in its ticket (lib.sh landf)
rm -rf .vid/decide; cp .vid/tw/log "$T/log-kept" 2>/dev/null || : > "$T/log-kept"; printf 'published 3 kind=step rows=ROW-001,ROW-002,HOS-001,RULE-001 at=2026-01-01T00:00:00Z\nlanded 1 ids=ROW-002 stays=ROW-002 at=2026-01-02T00:00:00Z\namended 3 kind=step rows=ROW-001,ROW-002,HOS-001,RULE-001 at=2099-01-01T00:00:00Z restated=ROW-002\n' >> .vid/tw/log; both "$RR_H2" ready; grep -qx 'ROW-002-T1 evidence missing — no case in results sent since its amendment' "$T/dec" && grep -qx 'HOS-001 accepted' "$T/dec" || fail 'a proof older than an amendment stands'; cp "$T/log-kept" .vid/tw/log
rm -rf .vid/decide; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2\nretested: HOS-001' "$RR_H2")"; rr_send "$Q"; both "$RR_H2" 'gap HOS-001 — no fault folder'
rm -rf .vid/decide; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$RR_H2")"; rr_send "$Q"
rr_put "$A" faults/HOS-001/cases-alpha.xml "$(rr_cases HOS-001=pass ROW-001=pass)"; rr_send "$A"; both "$RR_H2" 'gap HOS-001 — no fault folder'
# a break tried again there and left inconclusive takes nothing from the proof of an earlier attempt
fa "$A" HOS-001; rr_send "$A"; B=pr-4-$H-3; rm -rf "$T/r/$B"; cp -R "$T/r/$A" "$T/r/$B"; rr_put "$B" faults/HOS-001/control.txt ROW-055; rr_send "$B"; rm -rf .vid/decide; both "$RR_H2" ready; grep -qx 'ticket: accepted' "$T/dec" || fail 'an inconclusive break took a proof at a head never decided'; del "$B"
# a head between, never decided, whose report holds no break: its retested: row's proof falls, the other's stands; decided there as failing, the row owes a break again
echo more > "$T/w/more"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm more; git -C "$T/w" push -q "$T/p/.vid/code" main; L=$(git -C "$T/w" rev-parse HEAD); K=pr-4-$(printf %.12s "$L")-1; rr_put "$K" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$L")"; rr_put "$K" cases-alpha.xml "$(rr_cases $RR_ALL)"
rm -rf .vid/decide; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2\nretested: HOS-001' "$RR_H2")"; rr_send "$Q"; sleep 1; rr_send "$K"; both "$L" 'gap HOS-001 — no fault folder'; ! grep -q '^ROW-002-T1 evidence' "$T/dec" || fail 'a proof fell with another row'"'"'s'
rm -rf .vid/decide; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$RR_H2")"; rr_put "$Q" cases-alpha.xml "$(rr_cases ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=fail:no RULE-001=pass ROW-009=pass)"; rr_send "$Q"
sh "$RS" read --ticket 3 --pr 4 --head "$RR_H2" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr 4 --head "$RR_H2" > "$T/dec" 2>&1; grep -q '^HOS-001 failing' "$T/dec" || fail 'the head between does not fail'; sleep 1; rr_send "$K"; both "$L" ready; grep -q '^HOS-001 evidence missing — no fault folder' "$T/dec" || fail 'a row a decided head read failing owes no break'
# a reached ticket, its journey retested: a break proves the transitions it fails alone, and one that fails each is enough
rm -rf .vid/decide; for f in .vid/tw/out/issue-3.md "$W/tickets/3-plain.md"; do sed 's/^- kind: .*/- kind: reached/' "$f" > "$T/f"; cat "$T/f" > "$f"; done
rr_put "$K" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2\nretested: ROW-002' "$L")"; fj() { rr_put "$K" faults/ROW-002/control.txt ROW-001; rr_put "$K" faults/ROW-002/cases-alpha.xml "$(rr_cases "ROW-002-T1=$1" ROW-002-T2=fail:x ROW-001=pass)"; rr_send "$K"; }
fj pass; both "$L" "gap ROW-002-T1 — no fault folder: its journey's break fails another transition, and retested each needs its own proof"; ! grep -q '^ROW-002-T2 evidence' "$T/dec" || fail 'the transition it failed is not proven'
fj fail:x; both "$L" ready; ! grep -q '^ROW-002.* evidence' "$T/dec" || fail 'one break that fails each transition is not enough'
echo 'ready-parity: ok'
