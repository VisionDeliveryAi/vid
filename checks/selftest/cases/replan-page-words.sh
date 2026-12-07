#!/bin/sh
# Purpose: selftest case — the re-plan page says each added test in the inventory's own words, and opens through its own shell (FB-3 E3).
# On the form fixture's toy, S02 posted as ticket N; ROW-021 to ROW-024 landed. The candidate adds ROW-021 to N, puts ROW-022 and
# ROW-023 in a new step S06 and ROW-024 in S04, a step not published yet. BL-B1 R2: the page gives each new test of a ticket, ROW-021 on N
# and S06's two on its new ticket, in the words the inventory holds at the target (a landing's newest, not the team's), a test whose
# promise is its fail-if alone by that, three new lines and no more; N's card gives the reworded ROW-012 before and now; its parts are R2's. `next-move.sh shell` takes that page: replan-shell.html beside it, its own
# title and frame, no outside address; FB-5 A1: the plan page's is gone, so plan.html is refused as a page of any other name is. The skills
# publish it after the call's end, by plan-page:, its link kept in .vid/plan/replan-page, the rules in vid-replan alone. Env: CHECKS.
# selftest-reads: the files skills/vid-replan/SKILL.md, skills/vid-triggers/SKILL.md, skills/vid-next/SKILL.md — the skill texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"
fail() { echo "replan-page-words: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N=$FM_N
row() { printf '%s | behavior | REQ-001 | anonymous | n/a | %s | REQ-001 | owed: spec-only — first stage | origin: REQ-001\n' "$1" "$2"; }
{ row ROW-021 'A first wording of the day. Fails if it shows none.'; row ROW-022 'A digest names each job’s town, & its *county*. Fails if a job has no town.'; row ROW-023 'Fails if a digest is sent twice.'; row ROW-024 'A digest names its sender. Fails if it names none.'; } > "$T/rows"
awk -v R="$T/rows" '{ print } /^ROW-020 / && !d { while ((getline l < R) > 0) print l; d = 1 }' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md; g commit -qam 'four rows landed'
sed -e 's/A first wording of the day\. Fails if it shows none\./A saved search shows the day its last digest went out. Fails if a saved search shows no day./' -e 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md; g commit -qam 'ROW-021 and ROW-012 reworded'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
C=$T/cand; mkdir -p "$C"; awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md |
  sed -e 's/^\(step S02 .*rows:\) /\1 ROW-021 /' -e 's/^needs ROW-001 /needs ROW-021 ROW-001 /' -e 's/^\(step S04 .*rows:\) /\1 ROW-024 /' -e 's/^needs ROW-002 /needs ROW-024 ROW-002 /' -e '/^step S05 /{p;s/.*/step S06 | name: the digest, better said | modules: digest | builds-on: S02 | rows: ROW-022 ROW-023 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-022 ROW-023 | -/;}' > "$C/block"
h=$(git rev-parse --short HEAD); printf 'S06\tscope-change\tcommit:%s\tthe two are built and tested in a step of their own\nS02\tscope-change\tcommit:%s\tROW-021 joins the step it belongs to\nS04\tscope-change\tcommit:%s\tROW-024 joins the step it belongs to\n' "$h" "$h" "$h" > "$C/changes"
printf 'none\n' > "$C/review"; sh "$CHECKS/replan.sh" scope > "$T/out" 2>&1 || fail 'scope failed'; awk -F'\t' '$1 == "trigger" { print "trigger\t" $3 " " $4 "\tno plan change helps it" }' "$T/out" > "$C/left"
pt_placed "$C/placement"; sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis was refused'
M=.vid/next/proposal/REPLAN-PAGE.md; H=.vid/pages/REPLAN-PAGE.html; cp "$M" "$T/out"
sec() { awk -v s="## $1" '$0 == s { f = 1; next } /^## / { f = 0 } f' "$M"; }
L1='A saved search shows the day its last digest went out.'; W22='A digest names each job’s town, & its *county*.'; W23='Fails if a digest is sent twice.'
# BL-B1 R2: each test of a change in its own words, under its kind of change, its ticket's card a link
sec 'By kind of change' | grep -qxF -- "- $L1 {ref: ROW-021} — on [new jobs only, each listed once](#ticket-$N) {ref: #$N · S02}: added to this ticket. Comes from: commit:$h." || fail "the added test of #$N is not given in its own words"
for w in "$W22 {ref: ROW-022}" "$W23 {ref: ROW-023}"; do sec 'By kind of change' | grep -qF -- "- $w — on [new ticket, the digest, better said](#step-S06) {ref: S06}: in the new ticket of its step." || fail "S06's test is not given in its own words: $w"; done
[ "$(awk '/^### New$/ { f = 1; next } /^(###|##) / { f = 0 } f && /^- /' "$M" | grep -c .)" = 3 ] || fail 'the new tests are not three, a line each'; ! grep -q 'first wording' "$M" || fail "the words are not the target's"
sec 'By ticket' | grep -qF -- '- Reworded: **Before:** The listings at the stated size of 10,000 active jobs' || fail "#$N's card does not give the reworded test before and now"
[ "$(grep '^## ' "$M" | sed 's/^## //' | paste -sd '|' -)" = 'In short|By kind of change|By ticket|Steps moving teams|Left for later|What the reviewers said|Heads-ups|What applying does' ] || fail 'the page does not have R2'"'"'s parts, in order'
grep -qF "$L1" "$H" || fail 'the rendered page does not hold the words'
# the shell, on that page
sh "$CHECKS/next-move.sh" shell "$H" > "$T/out" 2>&1 || fail 'next-move.sh shell refused the re-plan page'
S=$(sed -n 's/^shell //p' "$T/out"); [ "$S" = "$(cd .vid/pages && pwd)/replan-shell.html" ] && [ -f "$S" ] || fail 'the shell is not written beside the page'
grep -q 'src="REPLAN-PAGE.html"' "$S" && grep -q '<title>Re-plan page</title>' "$S" && ! grep -q 'plan\.html' "$S" || { cp "$S" "$T/out"; fail 'the shell does not show the re-plan page, under its own title'; }; ! grep -qiE 'https?://|//[a-z]' "$S" || fail 'the shell holds an outside address'
mkdir "$T/v"; echo '<!doctype html><title>p</title>' > "$T/v/plan.html"; cp "$T/v/plan.html" "$T/v/other.html"; if sh "$CHECKS/next-move.sh" shell "$T/v/plan.html" > "$T/out" 2>&1; then fail 'plan.html was taken'; fi
[ ! -e "$T/v/plan-shell.html" ] || fail 'a shell of plan.html was written'
if sh "$CHECKS/next-move.sh" shell "$T/v/other.html" > "$T/out" 2>&1; then fail 'a page of another name was taken'; fi
# the skills
K=$CHECKS/../skills; [ -f "$K/vid-replan/SKILL.md" ] || exit 0; R=$K/vid-replan/SKILL.md; : > "$T/out"
for x in 'next-move.sh shell .vid/pages/REPLAN-PAGE.html' '.vid/plan/replan-page' 'plan-page:' 'own words'; do grep -qF -- "$x" "$R" || fail "vid-replan does not say: $x"; done
awk '/^## The re-plan page/ { f = 1; next } /^## / { f = 0 } f' "$R" > "$T/sec"; for x in 'has ended' 'implement-replan' 'action: "read"' 'none' 'its path'; do grep -qF -- "$x" "$T/sec" || fail "vid-replan's re-plan page does not say: $x"; done
for x in 'No such line' 'one data file' 'that same link' 'refused or failed'; do grep -qF -- "$x" "$T/sec" || fail "vid-replan's re-plan page does not hold its rule: $x"; done; ! grep -qi 'plan page' "$K/vid-triggers/SKILL.md" || fail 'vid-triggers still holds the plan page'
e=$(grep -n '^[0-9]\. \*\*Save\.' "$K/vid-next/SKILL.md" | cut -d: -f1); p=$(grep -n 'The re-plan page' "$K/vid-next/SKILL.md" | tail -n 1 | cut -d: -f1); [ -n "$p" ] && [ "$p" -gt "$e" ] || fail 'vid-next does not name its show after the call has ended'
echo 'replan-page-words: ok'
