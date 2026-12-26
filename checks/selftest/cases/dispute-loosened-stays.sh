#!/bin/sh
# Purpose: selftest case — a disputed criterion the owner loosened stays in its open ticket, in GitHub auto (lib.sh landf; PT-12). First the
# results reader alone, on made-up reports of a step ticket: between the landing and the amendment none of the row's reports counts, and it is
# no row dropped; after the amendment only what was made after it does, its red run and its break too, the journey's transitions so as well; a row landed by
# any other way leaves the ticket, and so does a loosened one landed again by another way. Then the whole way on the ticket writer's toy: the
# owner's `loosen` lands, the landing's log line names the row in stays=, the decision between reads `question open — … its new words are not in the
# ticket yet`, the round owes `amend` and decides nothing on the ticket before it is posted, never a ticket of its own, the notice says the row changed and that its earlier results do not
# count, an ask at the old head finds no result of it and counts nothing, a new head accepts it, and no ticket is owed for it. Its ticket merged before the amendment:
# its step owes the row a ticket. Env: CHECKS.
# selftest-limit: 1500 s — a draft, its landing and four rounds
# selftest-reads: none
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; TB=$(printf '\t'); T=$T0/r; mkdir -p "$T"; : > "$T/out"
fail() { echo "dispute-loosened-stays: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"
# the reader
rr_project; at() { GIT_COMMITTER_DATE="2026-11-19 $1:00 +0000"; export GIT_COMMITTER_DATE; }
rd() { sh "$CHECKS/results.sh" read --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || fail 'the read failed'; }
is() { [ "$(awk -F'\t' -v r="$1" 'NF == 6 && $1 == r { print $3 " " $4 " " $5; exit }' "$T/out")" = "$2" ] || fail "$1 does not read '$2': $3"; }
printf 'published 3 kind=step step=S03 rows=ROW-001,ROW-002,HOS-001,RULE-001 at=2026-11-19T09:00:00Z\n' > .vid/tw/log
at 10:00; rr_good; rd; is ROW-001 'red passed n/a' 'before any landing'
cp .vid/tw/log "$T/lg0"; printf 'landed 1 ids=ROW-001 at=2026-11-19T11:00:00Z\n' >> .vid/tw/log; rd; is ROW-001 '' 'a landing that is no dispute leaves the ticket'
cp "$T/lg0" .vid/tw/log; printf 'landed 1 ids=ROW-001,ROW-002,ROW-002-T1,ROW-002-T2 stays=ROW-001,ROW-002 at=2026-11-19T11:00:00Z\n' >> .vid/tw/log; rd
is ROW-001 'no-red missing waits' 'loosened, not amended yet'; is ROW-002-T1 'no-red missing waits' 'loosened, not amended yet'; is HOS-001 'red passed missing' 'another row'
printf 'amended 3 kind=step step=S03 rows=ROW-001,ROW-002,HOS-001,RULE-001 parts=1 at=2026-11-19T12:00:00Z restated=ROW-001,ROW-002\n' >> .vid/tw/log; rd; is ROW-001 'no-red missing waits' 'amended, no report since'
grep -q "^ROW-001$TB.*no head report since its amendment" "$T/out" || fail 'the reason is not said'
at 13:00; A=pr-4-$RR_H12-2; cp -R "$T/r/pr-4-$RR_H12-1" "$T/r/$A"; rr_send "$A"; rd; is ROW-001 'no-red passed missing' 'a head report since, the red run older'
rr_put red-3-2 results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-001' "$RR_RED")"; rr_put red-3-2 cases-alpha.xml "$(rr_cases ROW-001=fail:no)"; rr_send red-3-2; rd; is ROW-001 'red passed n/a' 'both since the amendment'; is ROW-002-T1 'no-red passed missing' 'its red run older'
printf 'landed 2 ids=ROW-001 at=2026-11-19T14:00:00Z\n' >> .vid/tw/log; rd; is ROW-001 '' 'landed again by another way'
{ cat "$T/lg0"; printf 'landed 1 ids=ROW-001 at=2026-11-19T10:30:00Z\nlanded 2 ids=ROW-001 stays=ROW-001 at=2026-11-19T11:00:00Z\n'; } > .vid/tw/log; rd; is ROW-001 '' 'loosened after another landing took it out'
unset GIT_COMMITTER_DATE
# the whole way
cd "$T0"; T=$T0/t; mkdir -p "$T/r"; : > "$T/out"; R=owner/code; N=1; R1=ROW-003; QD=.vid/decide/queue
row() { grep -q "^$1 $2" "$DF" || { cp "$DF" "$T/out"; fail "$1 does not read: $2"; }; }; qs() { sh "$CHECKS/queue.sh" "$@" > "$T/out" 2>&1 || fail "queue.sh $1 failed"; }
spent() { grep -c "^$1 " .vid/decide/counts || true; }; inv() { grep "^$1 |" INVENTORY.md; }
tw_toy "$T/toy"; grep -q '^## Appends' PRD.md || { printf '\n## Appends\n' >> PRD.md; g add -A; g commit -qm appends; }; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready'; sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main 2>/dev/null; P=''
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
rep() { rr_put "pr-$P-$h-$1" faults/ROW-004-T2/cases-alpha.xml "$(rr_cases ROW-004-T2=fail:gone)"; rr_put "pr-$P-$h-$1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
  rr_put "pr-$P-$h-$1" cases-alpha.xml "$(rr_cases "$R1=$2" ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-$1"; DF=.vid/decide/pr-$P-$h.txt; }
head_() { git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
  [ -n "$P" ] || { P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///'); rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"; }; rep 1 "$1"; }
go() { printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'; }
due() { sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || fail 'due failed'; }
L="Question: criterion — $R1 — REQ-001 \"a saved search may ask for more than one mail\""; printf '%s\n\nThe proof, in full.\nby: BU\n' "$L" > "$T/c"; gh issue comment "$N" -R $R --body-file "$T/c" > /dev/null; K=$N:$(ls "$FAKEGH/issues/$N/comments" | grep -c .); head_ fail:refused; go; row "$R1" 'question open'
NW=$(inv "$R1" | sed 's/ a day, / a day unless they asked for more, /; s/ to confirm\././'); [ "$NW" != "$(inv "$R1")" ] || fail 'the case has no new words'
RQ=$(sh "$CHECKS/prd.sh" --effective PRD.md | grep '^REQ-001 *|' | head -n 1 | sed 's/^REQ-001/REQ-001 AMENDED/; s/$/ and never more/')
printf 'recommend: loosen — REQ-001 allows it\nexample: a digest that repeats a job on purpose is refused\nnew: %s\nother: %s\n' "$NW" "$RQ" > "$T/rd"; qs ask "$K" "$T/rd"
OW='A search may ask for more mails, say so'; qs answer "$(awk -F'\t' -v k="question:$K" '$1 == k { print $2; exit }' "$QD/ids")" loosen "$OW"
awk -v id="$R1" -v l="$NW" 'index($0, id " |") == 1 { print l; next } { print }' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md
printf '\n### 2026-11-15 (the self-test)\n\n```vid-prd-answers\nA-401 | human | 2026-11-15 | Q: is the criterion loosened? | A: %s | settles: REQ-001\n```\n\nreview: delta, round 1, 0 findings\n' "$OW" >> PRD.md; printf 'none\n' > "$T/rv"
sh "$CHECKS/land.sh" draft --review "$T/rv" --why 'a disputed criterion; seen: its criterion refuses a right product ; right: the words the owner saw ; stays: the rest of the row' --for "question:$K" > "$T/out" 2>&1 || fail 'the draft was refused'
D=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out"); qs answer "draft:$D" --by RM yes "question:$K"; grep '^landed ' .vid/tw/log > "$T/out"; grep -q "^landed $D ids=$R1 stays=$R1 at=" "$T/out" || fail 'the landing does not say the row stays'
# the round decides nothing on the ticket while it owes the amendment; what a decision between would say is asked of decide.sh itself
sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'; grep -qx "waits for its update: #$N" "$T/out" || fail 'the step does not wait for the amendment'
sh "$CHECKS/decide.sh" decide --ticket "$N" --pr "$P" --head "$H" > "$T/out" 2>&1 || fail 'the decision failed'; row "$R1" "question open — its criterion is disputed, $K: its new words are not in the ticket yet"; [ "$(spent "$R1")" = 0 ] || fail 'counted before the new words are there'
# its ticket merged before the amendment: its step owes it, as any landed row
cp .vid/tw/log "$T/lg"; printf 'sync main=%s open=- at=2026-12-31T00:00:00Z\n' "$H" >> .vid/tw/log; due; grep -q '^new step S01$' "$T/out" || fail 'merged, its step does not owe the row a ticket'; cp "$T/lg" .vid/tw/log
due; grep -q "^amend $N\$" "$T/out" || fail 'no amendment is owed'; ! grep -q '^new ' "$T/out" || fail 'a ticket of its own is owed'
sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'; grep "^amended $N " .vid/tw/log > "$T/out" || fail 'the ticket was not amended'; grep -q "rows=[^ ]*$R1.* restated=$R1\$" "$T/out" || fail 'the amendment does not restate the row'
! grep -q '^handover ' .vid/tw/log || fail 'the row was handed over'; cat "$FAKEGH/issues/$N/comments/"* > "$T/out"; grep -q "^vid: amended .*Earlier results for $R1 do not count" "$T/out" && grep -q "^- changed: $R1 " "$T/out" || fail 'the notice does not name the changed row'
grep -qF "$(printf '%s\n' "$NW" | awk -F' [|] ' '{ print $6 }')" ".vid/tw/out/issue-$N.md" || fail 'the new words are not in the ticket'
go; row "$R1" 'evidence missing — no case in results sent since its amendment'; [ "$(spent "$R1")" = 0 ] || fail 'a result from before the amendment was counted'
# the status's test state: a cached evidence of a head decided before the amendment does not count for the new words
ts() { sh "$CHECKS/queue.sh" status 2>/dev/null | grep '^test state:' || :; }; ts > "$T/s0"; [ -s "$T/s0" ] || fail 'no test state'; cp .vid/decide/log "$T/dl"; F=.vid/results/pr-$P-0123456789ab.txt; printf 'ticket %s, a made-up head\n%s\tbehavior\tred\tpassed\tproven\told\n' "$N" "$R1" > "$F"
{ printf '2026-01-01T00:00:00Z\t%s\t0123456789ab\t-\n' "$P"; cat "$T/dl"; } > .vid/decide/log; ts > "$T/out"; cmp -s "$T/out" "$T/s0" || fail "the status counts evidence for the old words, not: $(cat "$T/s0")"; rm "$F"; cat "$T/dl" > .vid/decide/log
sleep 1; head_ pass; go; row "$R1" accepted; due; ! grep -Eq '^(new|amend) ' "$T/out" || fail 'a ticket is still owed for the row'
exit 0
