#!/bin/sh
# Purpose: selftest case — which row a break's folder is of (SP-F73), on GitHub manual's toy and the fake gh (fixtures/accept.sh), in GitHub
# manual, then in GitHub auto. A folder under faults/ is of the row its name is, of the ticket or of the inventory, or of the row its name
# begins with before `-<words>`, the longest one first: `ROW-012-cache` is another break of ROW-012 and adds no row, `ROW-004-T1-cache` one of
# that transition. Every break of a row counts: one its test misses fails it, whichever folder or report holds it, and one that could not be planted takes
# nothing from a proven one. `faults/harness/`, and an id no ticket or inventory holds, add no row and hold no decision, not even when the folder
# has no results file (GitHub auto, where one of a row still refuses the report); each is said as a folder for no row, and in GitHub manual on
# the owner's `lacks` line alone. A row of the inventory the ticket does not list is still read as a regression row, by either form of
# its folder's name; a retired row's is still read by neither. A folder's name is read whole, a space in it included. P9-11: of a row with more than
# one break, the decision names each one its test misses, its own folder too, never a path; with one break, as before. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "fault-folder-names: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; TB=$(printf '\t')
# tkt <n> <step> <row>…: a published ticket of those rows, engine alpha, ROW-006 its regression row, $MARK a marks line of it changed
tkt() { _n=$1; _s=$2; shift 2; { mn_ticket "$_n" "$_s" step "$@" | sed "${MARK:-}"; printf '\n## Engines\n\n- primary: alpha\n\n## Regression rows\n\n- ROW-006\n'; } > ".vid/tw/out/issue-$_n.md"; printf 'published %s kind=step step=%s rows=%s at=2026-11-18T09:00:00Z\n' "$_n" "$_s" "$(echo "$*" | tr ' ' ,)" >> .vid/tw/log; }
# br <folder> <case>…: a break in the report $I, its control ROW-006; put_ <commit> <case>…: the report's own files
br() { _f=$1; shift; rr_put "$I" "faults/$_f/control.txt" ROW-006; rr_put "$I" "faults/$_f/cases-alpha.xml" "$(rr_cases "$@" ROW-006=pass)"; }
put_() { rm -rf "$T/r/$I"; rr_put "$I" results.txt "$(printf 'by: TM\ncommit: %s' "$1")"; shift; rr_put "$I" cases-alpha.xml "$(rr_cases "$@")"; }
row() { awk -F'\t' -v r="$1" -v f="$2" -v w="${3:-}" 'NF == 6 && $1 == r && index($5, f) == 1 && (w == "" || index($6, w)) { x = 1 } END { exit !x }' "$EV" || { cp "$EV" "$T/out"; fail "$MODE: no line $1 with its break $2 ${3:-}"; }; }
norow() { ! awk -F'\t' -v r="$1" 'NF == 6 && $1 == r { x = 1 } END { exit !x }' "$EV" || { cp "$EV" "$T/out"; fail "$MODE: the folder $1 is read as a row"; }; }
none() { grep -qxF "fault folder for no row: $1" "$EV" || { cp "$EV" "$T/out"; fail "$MODE: the folder $1 is not said as one for no row"; }; norow "$1"; }
yes() { grep -qx 'ticket: accepted' "$T/post" || { cp "$T/post" "$T/out"; fail "$MODE: $1"; }; }
li() { grep -q -- "$1" "$T/post" || { cp "$T/post" "$T/out"; fail "$MODE: the decision has no line: $1"; }; ! grep -q 'faults/' "$T/post" || { cp "$T/post" "$T/out"; fail "$MODE: a folder's path is in the posted decision"; }; }
all='ROW-001=pass ROW-012=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass ROW-006=pass'
scenes() {
  # two breaks of one row, both caught; a transition's; a harness with no results file; an id nobody holds; a name with a space
  fresh 1; put_ "$C" $all; br ROW-012 ROW-012=fail:no_page; br ROW-012-cache ROW-012=fail:stale_page; br ROW-004-T1 ROW-004-T1=fail:shut; br ROW-004-T1-second-door ROW-004-T1=fail:shut_too
  rr_put "$I" faults/harness/note.txt 'how the breaks are planted'; br ROW-777 ROW-777=fail:gone; br 'ROW-011 a copy' ROW-012=pass; need; ac_send "$I"; say
  row ROW-012 proven; row ROW-004-T1 proven; norow ROW-012-cache; norow ROW-004-T1-second-door; norow ROW-011; none harness; none ROW-777; none 'ROW-011 a copy'; yes 'every row passed and every break was caught, and the ticket is not accepted'
  ! grep -q 'ROW-012-cache\|harness\|ROW-777\|second-door' "$T/post" || { cp "$T/post" "$T/out"; fail "$MODE: a folder's name is in the posted decision"; }
  ! grep -q '^fault folder for no row: ROW-0\(12\|04\)' "$EV" || { cp "$EV" "$T/out"; fail "$MODE: another break of a row is said as one for no row"; }
  # the second one missed, then the first: the row fails either way, its folder named in the evidence
  fresh 2; put_ "$C" $all; br ROW-012 ROW-012=fail:no_page; br ROW-012-cache ROW-012=pass; need; ac_send "$I"; say; row ROW-012 not-proven 'faults/ROW-012-cache'; li '^ROW-012 .*failing, a weak test'; norow ROW-012-cache
  li '^ROW-012 .*a weak test — its fault not proven, [^ ;]*; the break it misses: ROW-012-cache — siblings'; row ROW-012 not-proven '; the break it misses: ROW-012-cache'
  fresh 3; put_ "$C" $all; br ROW-001 ROW-001=pass; br ROW-001-a-b-2 ROW-001=fail:gone; br ROW-012 ROW-012=pass; br ROW-012-cache ROW-012=pass; need; ac_send "$I"; say; row ROW-001 not-proven; li '^ROW-001 .*failing, a weak test'
  li '^ROW-001 .*; the break it misses: ROW-001 — siblings'; li '^ROW-012 .*; the breaks it misses: ROW-012, ROW-012-cache — siblings'
  # one of a journey's own kind beside its transition's; one that could not be planted beside a proven one
  fresh 4; put_ "$C" $all; br ROW-004-T1 ROW-004-T1=fail:shut; br ROW-004-all ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass; need; ac_send "$I"; say; row ROW-004-T1 not-proven; row ROW-004-T2 not-proven; norow ROW-004-all
  li '^ROW-004-T1 .*; the break it misses: ROW-004-all — siblings'; li '^ROW-004-T2 .*its fault not proven, [^ ;]* — siblings'
  fresh 5; put_ "$C" $all; br ROW-012 ROW-012=fail:no_page; rr_put "$I" faults/ROW-012-disk/inconclusive.txt 'the disk could not be filled'; need; ac_send "$I"; say; row ROW-012 proven; yes 'a break that could not be planted holds a row with a proven one'
  # a row of the inventory the ticket does not list: a regression row still, by either name
  fresh 6; put_ "$C" $all ROW-007=pass ROW-008=pass; br ROW-007 ROW-007=pass; br ROW-008-words ROW-008=pass; need; ac_send "$I"; say; row ROW-007 not-proven; row ROW-008 not-proven; norow ROW-008-words; li '^ROW-007 .*failing, a weak test'; li '^ROW-008 .*failing, a weak test'
}
# GitHub manual: a ticket a scene, decided at a commit of main by round.sh accept, ViD's own review made
MODE='GitHub manual'
fresh() { AC_N=$(gh_issue "Step S$1"); tkt "$AC_N" "S$(printf %02d "$1")" ROW-001 ROW-012 ROW-004; ac_unit "m$1" "$(printf 'ticket: #%s\n\nDecisions: none\n' "$AC_N")"; C=$AC_M; c12=$(printf %.12s "$C"); I=run-$1; ac_grade "$C" 'ROW-001 kept — seen' 'ROW-012 kept — seen' 'ROW-004-T1 kept — seen' 'ROW-004-T2 kept — seen' 'ROW-004-T3 kept — seen'; }
need() { :; }
say() { ac_ask "$C"; ac_round accept "$AC_N" "$C"; [ "$RC" = 0 ] || fail "$MODE: accept exited $RC"; cp "$T/out" "$T/said"; ac_last > "$T/post"; EV=.vid/results/step-$AC_N-$c12.txt; }
scenes
fresh 7; put_ "$C" $all; rr_put "$I" faults/harness/note.txt x; br ROW-012-cache ROW-012=fail:no_page; ac_send "$I"; say
grep -q "^lacks #$AC_N $c12 — .*faults/harness: a break of no row" "$T/said" && ! grep '^lacks ' "$T/said" | grep -q 'ROW-012-cache' || { cp "$T/said" "$T/out"; fail 'the owner is not told of the folder for no row, or is told of a break of a row'; }
# a retired row's, by either name, is of no row of the read; a break sent before its row was restated is not read
MARK='s/^- ROW-001 marks: .*/- ROW-001 marks: retired; its last text/'; fresh 8; MARK=''; put_ "$C" ROW-012=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass ROW-006=pass; br ROW-001-cache ROW-001=pass; ac_send "$I"; say; norow ROW-001; norow ROW-001-cache; yes 'a break of a retired row holds the ticket'
fresh 9; printf 'amended %s kind=step step=S09 rows=ROW-001,ROW-012,ROW-004 parts=2 at=2026-11-19T12:00:00Z added=- words="yes" restated=ROW-012\n' "$AC_N" >> .vid/tw/log
put_ "$C" $all; br ROW-012 ROW-012=pass; br ROW-012-cache ROW-012=pass; br ROW-001-cache ROW-001=fail:gone; AC_WHEN='2026-11-19 10:00:00 +0000'; ac_send "$I"; I=run-9-later; put_ "$C" ROW-012=pass; AC_WHEN='2026-11-19 13:00:00 +0000'; ac_send "$I"; AC_WHEN=''; say; row ROW-012 n/a; row ROW-001 proven faults/ROW-001-cache; norow ROW-012-cache; yes 'a break sent before its row was restated is read for it'
# two reports at the commit, each with a folder of the one name: two breaks, each read by itself, and the missed one fails the row
fresh 10; put_ "$C" $all; br ROW-012-cache ROW-012=pass; rr_put "$I" faults/harness/note.txt x; ac_send "$I"; I=run-10-b; put_ "$C" $all; br ROW-012-cache ROW-012=fail:stale_page; rr_put "$I" faults/harness/note.txt x; ac_send "$I"; say; row ROW-012 not-proven 'faults/ROW-012-cache'; li '^ROW-012 .*failing, a weak test.*; the break it misses: ROW-012-cache — siblings'
none harness; [ "$(grep -c '^fault folder for no row: ' "$EV")" = 1 ] || { cp "$EV" "$T/out"; fail 'a folder for no row, in two reports, is not said once'; }
# an id that holds a dash of its own: the longest one
NL=$(gh_issue 'ids within ids'); { printf '# A ticket\n\n## Header\n\n- number: %s\n- kind: step\n\n## Rows\n\n' "$NL"; for r in ROW-001 ROW-001-2; do printf '> %s | behavior | a | b | n/a | It shows. | REQ-001 | origin: REQ-001\n- %s marks: none\n' "$r" "$r"; done; printf '\n## Engines\n\n- primary: alpha\n'; } > ".vid/tw/out/issue-$NL.md"
I=run-long; put_ "$C" ROW-001-x=pass ROW-001-2=pass ROW-006=pass; br ROW-001-2-cache ROW-001-2=pass; ac_send "$I"; sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1; sh "$CHECKS/results.sh" read --ticket "$NL" --at "$C" > "$T/out" 2>&1 || fail 'the read failed'; EV=.vid/results/step-$NL-$(printf %.12s "$C").txt; row ROW-001-2 not-proven; row ROW-001 n/a
# GitHub auto: a pull request a scene, every row with no red, so each needs its break; scenes' folders are then read the same way
printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; MODE='GitHub auto'
# scripted: what these tickets are owed, nothing. Their rows, a journey of the skeleton's beside two of the next stage, are one step in no plan that can be
# ratified, and which folder is read for which row is all this case is about; what an owed update does to a decision is step-waits-update's
mkdir "$T/chk"; cp -R "$CHECKS/." "$T/chk/"; mv "$T/chk/writer.sh" "$T/chk/writer-real.sh"; printf '#!/bin/sh\n[ "${1:-}" != due ] || exit 0\nexec sh "%s/chk/writer-real.sh" "$@"\n' "$T" > "$T/chk/writer.sh"; CHECKS=$T/chk; export CHECKS
fresh() { AC_N=$(gh_issue "Auto S$1"); tkt "$AC_N" "S1$1" ROW-001 ROW-012 ROW-004; ( cd "$T/dev" && git checkout -q -B "ticket-$AC_N" main && echo "$1" > "a$1.txt" && git add "a$1.txt" && g commit -q -m "a$1" && git push -q -f origin "ticket-$AC_N" 2>/dev/null && git checkout -q main ); C=$(git -C "$T/dev" rev-parse "ticket-$AC_N"); c12=$(printf %.12s "$C")
  AP=$(gh pr create -R owner/code --head "ticket-$AC_N" --base main --title t --body "$(printf 'ticket: #%s\n\nDecisions: none' "$AC_N")" | sed 's#.*/##'); I=red-$AC_N-1; rr_put "$I" results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-001 ROW-012 ROW-004' "$AC_RED")"; rr_put "$I" cases-alpha.xml "$(rr_cases ROW-001=fail:a ROW-012=fail:b ROW-004-T1=fail:c ROW-004-T2=fail:d ROW-004-T3=fail:e)"; ac_send "$I"
  I=grade-pr-$AP-$c12-1; rr_put "$I" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-001 kept — seen\nROW-012 kept — seen\nROW-004-T1 kept — seen\nROW-004-T2 kept — seen\nROW-004-T3 kept — seen' "$C")"; ac_send "$I"; I=pr-$AP-$c12-1; }
say() { ac_round accept "$AC_N"; cp "$T/out" "$T/said"; EV=.vid/results/pr-$AP-$c12.txt; [ -f "$EV" ] || fail "$MODE: no evidence file"; cat "$FAKEGH/prs/$AP/comments/$(ls "$FAKEGH/prs/$AP/comments" | sort -n | tail -n 1)" > "$T/post"; }
scenes
# a break of a row with no results file refuses the report as before, by either name
fresh 7; put_ "$C" $all; rr_put "$I" faults/ROW-012-cache/note.txt x; ac_send "$I"; say; grep -q "^report head $I refused no whole cases file for alpha in faults/ROW-012-cache$" "$EV" || { cp "$EV" "$T/out"; fail "$MODE: a break of a row with no results file is not said"; }
echo 'fault-folder-names: ok'
