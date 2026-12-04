#!/bin/sh
# Purpose: selftest case — the re-plan page is the plain page the owner approved (BL-B1 R2, F-49). On the form fixture's toy
# (fixtures/form.sh) in GitHub manual, S02 posted as #N. First ROW-012 is reworded and ROW-013 retired, nothing adding a test: the
# apply's own proposal (`replan.sh own`) writes its page in R2's form, its parts in R2's order, #N's card giving ROW-012 before and now
# and ROW-013's words at the applied commit, the reviewers' paragraph saying a fresh agent reviews the tests ViD adds. Then ROW-021 to
# ROW-024 land, REQ-005's fail-if changes (ROW-015 and ROW-016 to re-check) and a second team, search, takes S05 in the candidate,
# which puts ROW-021 into S02, ROW-022 and ROW-023 into a new step S06 and leaves ROW-024 in no step, where the two readers would put it
# in S04. The analysis's page holds, in order: the status line naming implement-replan; in short, four lines with their counts; the
# counts each a link to its part, a 0 linking nowhere; by kind of change, each test with its words, its ticket's card as a link, what
# changes and what it comes from (ROW-023 by its fail-if, the tests to re-check by REQ-005's words); by ticket, #N's card (team, who holds
# it, before and now, the retired test, the post) and S06's new ticket; steps moving teams (S05); left for later (ROW-024, its why and
# the readers' place); the reviewers' paragraph; heads-ups; what applying does, posting to #N and publishing S06 and nothing else; the
# footer's two hashes. ViD's own text holds none of R2.12's words; every id is drawn small and grey (page.sh's `{ref: }`), none
# left bare. A `held` warning put in the proposal reads in plain words once `replan.sh page` writes the page again. A finding put in the
# review: the apply refuses, and the page's reviewers' paragraph holds it, every other line as it was. Env: CHECKS.
# selftest-limit: 1500 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-page-plain: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
P=.vid/next/proposal; M=$P/REPLAN-PAGE.md; H=.vid/pages/REPLAN-PAGE.html
HOME=$T/home; export HOME; mkdir -p "$HOME"
fm_toy "$T/toy" || fail 'the toy could not be made'
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N=$FM_N
edit() { sed "$1" "$2" > "$T/x" && cat "$T/x" > "$2"; }
sec() { awk -v s="## $1" '$0 == s { f = 1; next } /^## / { f = 0 } f' "$M"; }
parts() { grep '^## ' "$M" | sed 's/^## //' | paste -sd '|' -; }
R2='In short|By kind of change|By ticket|Steps moving teams|Left for later|What the reviewers said|Heads-ups|What applying does'
STATUS='Nothing is sent to the team yet: your words to `implement-replan "<your words>"` send it, as shown here, and nothing else.'
W012A='The listings at the stated size of 10,000 active jobs show the newest first on every page.'; W012H='The listings at the stated size of 20,000 active jobs show the newest first on every page.'
W013='Reading the same feed twice leaves the listings as one read does (repeat-idempotence).'
# the apply's own proposal: a reworded test and a retired one
edit 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' INVENTORY.md; edit '/^ROW-013 /d' INVENTORY.md
g commit -qam 'ROW-012 reworded, ROW-013 retired'; am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
sh "$CHECKS/replan.sh" own > "$T/out" 2>&1 || fail 'the apply'"'"'s own proposal could not be made'; cp "$M" "$T/out"
[ "$(cat $P/made)" = own ] || fail 'the proposal is not the apply'"'"'s own'
[ "$(parts)" = "$R2" ] || fail "the own proposal's page parts are not R2's, in order: $(parts)"
sed -n 3p "$M" | grep -qxF "$STATUS" || fail 'the own proposal'"'"'s page has no status line'
sec 'By ticket' | grep -qxF -- "- Reworded: **Before:** $W012A **Now:** $W012H {ref: ROW-012}" || fail "#$N's card does not give ROW-012 before and now"
sec 'By ticket' | grep -qxF -- "- Retired: $W013 {ref: ROW-013}." || fail "#$N's card does not give the retired ROW-013 in its words at the applied commit"
sec 'What the reviewers said' | grep -q 'places no test anew.* A fresh agent reviews the tests ViD adds before the apply\.$' || fail 'the own proposal'"'"'s reviewers'"'"' paragraph is not as it is made'
# the analysis: four tests land, a requirement changes, S05 moves to a second team
row() { printf '%s | behavior | REQ-001 | anonymous | n/a | %s | REQ-001 | owed: spec-only — first stage | origin: REQ-001\n' "$1" "$2"; }
{ row ROW-021 'A saved search shows the day its last digest went out. Fails if a saved search shows no day.'; row ROW-022 'A digest names each job’s town. Fails if a job has no town.'
  row ROW-023 'Fails if a digest is sent twice.'; row ROW-024 'A digest names its sender. Fails if it names none.'; } > "$T/rows"
awk -v R="$T/rows" '{ print } /^ROW-020 / && !d { while ((getline l < R) > 0) print l; d = 1 }' INVENTORY.md > "$T/x" && cat "$T/x" > INVENTORY.md
edit 's/^\(REQ-005 .*fail-if: \)a feed outage/\1a feed outage of any length/' PRD.md; ! git diff --quiet -- PRD.md || fail 'REQ-005 could not be changed'
g commit -qam 'four rows landed, REQ-005 changed'; printf 'team: devagent | the whole product | core | 1\nteam: search | the search | core | 1\n' >> .vid/tw/settings
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
C=$T/cand; mkdir -p "$C"; h=$(git rev-parse --short HEAD)
awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md |
  sed -e 's/^\(step S02 .*rows:\) /\1 ROW-021 /' -e 's/^\(step S02 .*\) ROW-013 /\1 /' -e 's/^needs ROW-001 \(.*\) ROW-013 /needs ROW-021 ROW-001 \1 /' -e 's/^\(step S05 .*lane:\) devagent/\1 search/' \
    -e '/^step S05 /{p;s/.*/step S06 | name: the day a digest went out | modules: digest | builds-on: S02 | rows: ROW-022 ROW-023 | lane: devagent/;}' -e '/^needs ROW-017 /{p;s/.*/needs ROW-022 ROW-023 | -/;}' > "$C/block"
printf 'S02\tscope-change\tcommit:%s\tthe saved search'"'"'s day joins the step it belongs to\nS06\tscope-change\tcommit:%s\tthe town and the single send are built in a step of their own\nS05\tscope-change\tcommit:%s\tsearch is built by its own team\n' "$h" "$h" "$h" > "$C/changes"
printf 'none\n' > "$C/review"; sh "$CHECKS/replan.sh" scope > "$T/out" 2>&1 || fail 'scope failed'
{ printf 'no-step\tROW-024\tno step of this stage builds what it checks\n'; awk -F'\t' '$1 == "trigger" { print "trigger\t" $3 " " $4 "\tno plan change helps it" }' "$T/out"; } > "$C/left"
mkdir -p "$C/placement"; printf 'placed round=1 listed=34 right=33 stands=1 partly=0 refuted=0 unjudged=0 at=2026-11-03T09:00:00Z\nfinding\tstands\t1\tROW-024\tnone\t5\tdoubt\tS04\t"names its sender" (INVENTORY.md, ROW-024)\tthe sender is shown late\tS04 builds the mail\n' > "$C/placement/result"
sh "$CHECKS/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis was refused'; cp "$M" "$T/out"
[ "$(cat $P/made)" = analysis ] || fail 'the proposal is not the analysis'"'"'s'
[ "$(parts)" = "$R2" ] || fail "the page's parts are not R2's, in order: $(parts)"
sed -n 3p "$M" | grep -qxF "$STATUS" || fail 'the status line does not name the move that sends it'
# in short, and the counts
[ "$(sec 'In short' | grep -c '^- ')" = 4 ] || fail 'in short is not four lines'
sec 'In short' | grep -qxF -- '- **Tests changing:** 7: 3 new, 1 reworded, 2 to re-check, 1 retired.' || fail 'in short does not count the tests by kind'
sec 'In short' | grep -qF -- '- **Posts:** the apply posts to 2 tickets, 1 of them new; ' || fail 'in short does not count the posts'
sec 'In short' | grep -qxF -- '- **Steps moving teams:** 1.' && sec 'In short' | grep -qxF -- '- **Tests left for later:** 1.' || fail 'in short does not count the steps moving teams or the tests left for later'
sec 'In short' | grep -qxF -- '[3 new](#kind-new) · [1 reworded](#kind-reworded) · [2 to re-check](#kind-recheck) · [1 retired](#kind-retired) · [1 steps moving teams](#steps-moving-teams) · [1 left for later](#left-for-later)' || fail 'the counts are not each a link to its part'
for a in kind-new kind-reworded kind-recheck kind-retired; do grep -qx "{at: $a}" "$M" && grep -q "id=\"$a\"" "$H" || fail "the part $a has no address"; done
grep -q 'href="#kind-new"' "$H" && grep -q 'id="steps-moving-teams"' "$H" || fail 'a count does not link to its part on the rendered page'
# by kind of change
W021='A saved search shows the day its last digest went out.'; L021="[new jobs only, each listed once](#ticket-$N) {ref: #$N · S02}"
sec 'By kind of change' | grep -qxF -- "- $W021 {ref: ROW-021} — on $L021: added to this ticket. Comes from: commit:$h." || fail 'ROW-021 is not given with its words, its ticket, what changes and what it comes from'
sec 'By kind of change' | grep -qxF -- '- Fails if a digest is sent twice. {ref: ROW-023} — on [new ticket, the day a digest went out](#step-S06) {ref: S06}: in the new ticket of its step. Comes from: commit:'"$h"'.' || fail 'ROW-023 is not given by its fail-if, on its new ticket'
sec 'By kind of change' | grep -F -- '{ref: ROW-015} — on ' | grep -qF ': its words are unchanged; A saved search stores its query terms, its owning address, and the timestamp of the last digest sent, and survives feed outages. {ref: REQ-005} changed.' || fail 'ROW-015 to re-check does not say why it still fits'
sec 'By kind of change' | grep -qF -- "- $W012H {ref: ROW-012} — on $L021: its words change." || fail 'ROW-012 is not reworded'
sec 'By kind of change' | grep -qF -- "- $W013 {ref: ROW-013} — on $L021: it is no longer in the spec" || fail 'ROW-013 is not retired in its words'
# by ticket
sec 'By ticket' > "$T/bt"; grep -qx "{at: ticket-$N}" "$T/bt" && grep -qxF "### Ticket: new jobs only, each listed once {ref: #$N · S02}" "$T/bt" || fail "#$N has no card"
awk -v a="{at: ticket-$N}" '$0 == a { f = 1; next } f && /^\{at: / { exit } f' "$T/bt" > "$T/card"
for l in '- **Team:** devagent. **Held by:** no one yet.' "- **The plan's change here:** the saved search's day joins the step it belongs to." "- New: $W021 {ref: ROW-021}." "- Reworded: **Before:** $W012A **Now:** $W012H {ref: ROW-012}" "- Retired: $W013 {ref: ROW-013}." '- The apply posts to this ticket.'; do
  grep -qxF -- "$l" "$T/card" || { cp "$T/card" "$T/out"; fail "#$N's card lacks: $l"; }; done
grep -F -- '- To re-check: ' "$T/card" | grep -qF '{ref: ROW-016}' || fail "#$N's card lacks ROW-016 to re-check"
grep -qxF '### New ticket: the day a digest went out {ref: S06}' "$T/bt" && grep -qxF -- '- The apply publishes this ticket.' "$T/bt" || fail 'S06 has no card of a new ticket'
# steps moving teams, left for later, the reviewers, heads-ups
sec 'Steps moving teams' | grep -qxF '| synonym-aware search {ref: S05} | no one yet | devagent | search |' || fail 'S05 is not shown moving teams'
sec 'Left for later' | grep -qxF -- '- A digest names its sender. {ref: ROW-024} — no step of this stage builds what it checks. The two readers would put it in limits, backups, failures and the data move {ref: S04}.' || fail 'ROW-024 is not left for later with its why and the readers'"'"' place'
[ "$(sec 'What the reviewers said' | grep -c .)" = 1 ] || fail 'the reviewers'"'"' part is not one paragraph'
sec 'What the reviewers said' | grep -q '^Two readers checked where the tests go: 34 read, 33 in the right step.*A digest names its sender. {ref: ROW-024} in no step: they would put it in .*The review of the tests ViD adds has nothing to show\.$' || fail 'the paragraph does not give the readers'"'"' result and the review'
sec 'Heads-ups' | grep -q '^- \*\*' || fail 'the heads-ups are empty'
# what applying does: the plan, #N, S06, the time, nothing else; the footer
sec 'What applying does' > "$T/ap"; grep -qxF '1. The new plan is recorded.' "$T/ap" || fail 'what applying does does not record the plan first'
[ "$(grep -cE 'gets its update\.$|^[0-9]+\. A [a-z-]+ ticket is published for ' "$T/ap")" = 2 ] && grep -qF -- "The ticket $L021 gets its update." "$T/ap" && grep -qF 'A new ticket is published for the day a digest went out {ref: S06}.' "$T/ap" || { cp "$T/ap" "$T/out"; fail 'what applying does does not name #N and S06 alone'; }
grep -qE '^[0-9]+\. (They should take about [0-9]+ min\.|How long they take cannot be told yet)' "$T/ap" && grep -q '^[0-9]*\. Nothing else is touched' "$T/ap" || fail 'what applying does gives no time or what it does not touch'
[ "$(tail -n 1 "$M")" = "{ref: proposal $(cat $P/hash) · plan $(cat $P/block-hash)}" ] || fail 'the footer does not hold the two hashes'
# ViD's own words: the page less the tests' and the requirements' own words, the ids, the addresses and the link targets
{ { sh "$CHECKS/planner.sh" rows --at HEAD; sh "$CHECKS/planner.sh" rows; } 2>/dev/null | awk -F'\t' '!/^#/ { if ($8 != "") print $8; if ($9 != "") print $9 }'
  sh "$CHECKS/prd.sh" --effective PRD.md 2>/dev/null | awk -F'|' '{ t = $4; gsub(/^[ \t]+|[ \t]+$/, "", t); if (t != "") print t }'; } > "$T/words"
awk -v WF="$T/words" 'BEGIN { while ((getline l < WF) > 0) if (length(l) > 3) w[++n] = l } /^\{at: / { next }
  { for (i = 1; i <= n; i++) while ((p = index($0, w[i])) > 0) $0 = substr($0, 1, p - 1) substr($0, p + length(w[i])); gsub(/\{ref: [^}]*\}/, ""); gsub(/\]\(#[^)]*\)/, "]"); print }' "$M" > "$T/own"
! grep -Ein 'top-up|topped|restate|reach|quoted|rule-[0-9]|trigger|pending|block' "$T/own" > "$T/out" || fail "ViD's own text uses its own terms (above)"
! grep -En '#[0-9]|(^|[^A-Za-z0-9-])S0[0-9]|[A-Z]+-[0-9][0-9][0-9]' "$T/own" > "$T/out" || fail 'an id is not drawn grey (above)'
grep -qF '<span class="vid-ref">ROW-021</span>' "$H" && grep -qF "<span class=\"vid-ref\">#$N · S02</span>" "$H" && ! grep -qF '{ref:' "$H" || fail 'the rendered page does not draw the ids grey'
# a held warning, in plain words once the page is written again
printf 'held\t#%s\tROW-021 — #1 holds it, closed and accepted\n' "$N" >> "$P/warnings"
sh "$CHECKS/replan.sh" page > "$T/out" 2>&1 || fail 'replan.sh page could not write the page again'
sec 'Heads-ups' | grep -qxF -- "- **Not asked again** on {ref: #$N}: $W021 {ref: ROW-021} — {ref: #1} holds it, closed and accepted." || { cp "$M" "$T/out"; fail 'the held warning is not in plain words'; }
# a finding in the review: the apply refuses, the paragraph holds it in place, every other line as it was
grep -v '^Two readers checked' "$M" > "$T/before"
printf 'finding RULE-005 | its words name no worker for the backup\n' > "$P/review"
RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, apply it' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'review changed since its page showed it' "$T/out" || fail "the apply with a review changed since the page exited $RC"
sec 'What the reviewers said' | grep -q ' The review of the tests ViD adds found: .*{ref: RULE-005}: its words name no worker for the backup\. Your words to the apply keep each finding shown here\.$' || { cp "$M" "$T/out"; fail 'the paragraph does not keep the finding'; }
grep -v '^Two readers checked' "$M" | cmp -s - "$T/before" || { diff "$T/before" "$M" > "$T/out" 2>&1 || :; fail 'a line around the paragraph changed'; }
grep -qF 'its words name no worker for the backup' "$H" || fail 'the rendered page does not show the finding'
# page.sh's grey id: drawn, small and grey, on its own
printf '# p\n\nwords {ref: ROW-001} and {ref: #2 · S02}\n' > "$T/p.md"; sh "$CHECKS/page.sh" "$T/p.md" --out "$T/p.html" > /dev/null || fail 'page.sh failed'
grep -qF '<p>words <span class="vid-ref">ROW-001</span> and <span class="vid-ref">#2 · S02</span></p>' "$T/p.html" && grep -q '\.vid-ref {[^}]*color: var(--mute)' "$T/p.html" || fail 'page.sh does not draw {ref: } small and grey'
exit 0
