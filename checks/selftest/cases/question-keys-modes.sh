#!/bin/sh
# Purpose: selftest case — a project that began in GitHub auto goes to GitHub manual and back, and its questions keep their keys. On the ticket
# writer's toy with the fake gh: a criterion disputed on ticket #1 is answered `stands` (the other criterion gives way, its
# draft declined), then the mode is manual and its call's read holds no line of #1, as once a ticket is merged and gone from it, then auto again,
# and the round decides the ticket: no key is moved, and the decision is made. A project an earlier ViD moved half-way, the questions, the Q lines and
# the answers under <n>:m<k> and the dispute's file, the drafts, the backlog and arch under the old key, is put right at its next scan, whichever half
# holds the new key, no line lost in answers or arch, and the same question recorded a second time goes; a grade's key moved so comes back in a
# project that began in GitHub manual too, where every record that holds an old key moves with the question. With the dispute's file gone the
# ticket is decided as the criterion stands, and the file is named, by the round too. A decide that stops on what nothing said of names where, and
# the round's error is never empty. Env: CHECKS.
# selftest-reads: none
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME" "$T/r"; : > "$T/out"
QS=$CHECKS/queue.sh; QD=.vid/decide/queue; R=owner/code; TB=$(printf '\t')
fail() { echo "question-keys-modes: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
qs() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }; good() { [ "$RC" = 0 ] || fail "$1"; }
mode() { printf 'setup-answered key=github-mode value="%s" words="the scene, %s" at=2026-11-20T09:00:00Z\n' "$1" "$1" >> .vid/plan/setup; }
holds() { grep -qF -- "$2" "$1" || { cp "$1" "$T/out"; fail "$1 does not hold: $2 ($3)"; }; }
none() { ! grep -rnE '(^|[^0-9])1:m(g|[0-9])' $QD/questions $QD/ids $QD/answers $QD/arch $QD/backlog $QD/doors .vid/decide/drafts/*/for > "$T/out" 2>/dev/null || fail "a key was left moved ($1)"
  ! ls $QD/dispute | grep -q m || fail "the dispute's file was left moved ($1)"; [ -s "$QD/dispute/1-$K" ] || fail "the dispute's file is gone ($1)"; }
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready'; sh "$CHECKS/round.sh" next > "$T/out" 2>&1 || fail 'next failed'; mkdir -p .vid/plan; mode auto; cp .vid/plan/setup "$T/setup-auto"
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -B ticket-1 origin/main 2>/dev/null; P=''
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
head_() { git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q -f origin ticket-1; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
  if [ -z "$P" ]; then P=$(gh pr create -R $R --head ticket-1 --base main --title t --body "$(printf 'ticket: #1\n\nDecisions: none')" | sed 's/.*\///'); rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-003 kept — a\nROW-004-T1 kept — b' "$H")"; send "grade-pr-$P-$h-1"; fi
  rr_put "pr-$P-$h-1" faults/ROW-004-T2/cases-alpha.xml "$(rr_cases ROW-004-T2=fail:gone)"; rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: alpha\nenvironments: 2' "$H")"
  rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass)"; send "pr-$P-$h-1"; }
go() { head_; printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R $R --body-file "$T/c" > /dev/null; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || :; }
decided() { [ -s ".vid/decide/posted-pr-$P-$h" ] && ! grep -q '^error ' "$T/out" || fail "the ticket was not decided ($1)"; }
# another day's read, in which ticket #1 is no more: what GitHub manual's scan finds then
gone() { cp .vid/round/read "$T/read"; awk -F'\t' '$2 != 1' "$T/read" > .vid/round/read; }; back() { cp "$T/read" .vid/round/read; }

# auto: the dispute, read, asked and answered
go; decided first; OT=ROW-006; R1=ROW-003; inv() { grep "^$1 |" INVENTORY.md; }
printf 'Question: criterion — %s — %s "the two cannot both be met"\n' "$R1" "$OT" > "$T/c"; gh issue comment 1 -R $R --body-file "$T/c" > /dev/null; K=$(ls "$FAKEGH/issues/1/comments" | grep -c .)
sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the read failed'; qs sync
{ printf 'recommend: stands — it is what was promised\nexample: a second mail on one day\nnew: '; inv "$R1" | sed 's/ a day, / a day unless they asked for more, /; s/ to confirm\././'; printf 'other: '; inv "$OT" | sed 's/Every page shows/Every page but the login page shows/'; } > "$T/rd"
qs ask "1:$K" "$T/rd"; good 'the ask was refused'; qs answer "question:1:$K" stands 'It stands; the other one gives way'; good 'stands was refused'; grep -q '^other-id: ROW-006$' "$QD/dispute/1-$K" || fail 'the case has no other criterion'
mkdir -p .vid/decide/drafts/90; printf 'question:1:%s\n' "$K" > .vid/decide/drafts/90/for; : > .vid/decide/drafts/90/declined; printf 'open\tquestion:1:%s\tthe other one\n' "$K" > "$T/bl"; cat "$T/bl" >> $QD/backlog; NA=$(grep -c . $QD/arch); NW=$(grep -c . $QD/answers)

# manual, its read without the ticket, then auto again: nothing moves, and the ticket is decided
mode manual; gone; qs scan; good 'the scan in GitHub manual failed'; back; mode auto; go; decided 'auto, manual, auto'; none 'auto, manual, auto'; holds $QD/questions "1:$K$TB" kept
[ "$(grep -c "^1:.*criterion — $R1" $QD/questions)" = 1 ] || { cp $QD/questions "$T/out"; fail 'the question is recorded twice'; }

# half-way: as an earlier ViD left it, the question recorded again at its place since
half() { L=$(grep "^1:$K$TB" $QD/questions); sed "s/^1:$K$TB/1:m$K$TB/" $QD/questions > "$T/u"; cat "$T/u" > $QD/questions; printf '%s\n' "$L" >> $QD/questions; for f in ids answers; do sed "s/question:1:$K$TB/question:1:m$K$TB/" $QD/$f > "$T/u"; cat "$T/u" > $QD/$f; done; printf 'question:1:%s\tQ99\t2026-11-20T10:00:00Z\n' "$K" >> $QD/ids; date > $QD/keyform; }
QN=$(awk -F'\t' -v k="question:1:$K" '$1 == k { print $2 }' $QD/ids); half; go; decided 'moved half-way'; none 'moved half-way'
[ "$(grep -c "^1:$K$TB" $QD/questions)" = 1 ] && [ "$(awk -F'\t' -v k="question:1:$K" '$1 == k { print $2 }' $QD/ids)" = "$QN" ] || { cat $QD/questions $QD/ids > "$T/out"; fail 'the question is not the one it was, once'; }
[ "$(grep -c . $QD/arch)" = "$NA" ] && [ "$(grep -c . $QD/answers)" = "$NW" ] || fail 'a line of arch or of the answers is gone'
# half-way the other way: the file, the draft (both keys in it, as a hand made it) and the backlog moved too; and in GitHub manual the same
half; cp "$QD/dispute/1-$K" "$QD/dispute/1-m$K"; printf 'question:1:m%s\n' "$K" >> .vid/decide/drafts/90/for; sed "s/question:1:$K/question:1:m$K/" $QD/backlog > "$T/u"; cat "$T/u" > $QD/backlog
mode manual; qs scan; good 'the scan failed'; none 'moved half-way, all of it'; [ "$(cat .vid/decide/drafts/90/for)" = "question:1:$K" ] || { cp .vid/decide/drafts/90/for "$T/out"; fail 'the draft does not name the question once'; }; mode auto

# the dispute's file gone: decided, and said by its name
mv "$QD/dispute/1-$K" "$T/kept"; go; decided 'its file gone'; grep -q "^flag dispute-unread .vid/decide/queue/dispute/1-$K: .*$R1 stands" "$T/out" || fail 'the round does not name the file it did without'
sh "$CHECKS/decide.sh" decide --ticket 1 --pr "$P" --head "$H" > /dev/null 2> "$T/out" || fail 'decide failed with the file gone'; grep -q "dispute/1-$K could not be read" "$T/out" || fail 'decide does not name the file'; mv "$T/kept" "$QD/dispute/1-$K"
# a stop nothing says why of: the line it stopped at, and an error with words
cp -R "$CHECKS" "$T/c2"; sed 's/^dsp_() { /dsp_() { false; /' "$CHECKS/decide.sh" > "$T/c2/decide.sh"; ( CHECKS=$T/c2; go; cp "$T/out" "$T/out2" ); cp "$T/out2" "$T/out"; grep -q '^error decide (1 running): ViD decide: stopped at line [0-9]*, at: ' "$T/out" || fail 'the round does not say where decide stopped'

# a project that began in GitHub manual: a grade's key comes back; an old key moves in every record that holds it
sed 's/value="auto"/value="manual"/' "$T/setup-auto" > .vid/plan/setup
printf '1:mg%s\t1\tQuestion: criterion — %s — D-001 "x"\tanswered\n7:2\t7\tQuestion: ROW-003, which first?\tasked\n' "$R1" "$R1" >> $QD/questions; printf 'x\n' > "$QD/dispute/1-mg$R1"; printf 'question:7:2\n' > .vid/decide/drafts/90/for; printf 'open\tquestion:7:2\tone\n' >> $QD/backlog; printf 'question:7:2\tQ98\t2026-11-20T10:00:00Z\n' >> $QD/ids; printf '7:2\n' >> $QD/arch
rm -f $QD/keyform; qs scan; good 'the scan failed'
holds $QD/questions "1:g$R1$TB" 'a grade'"'"'s'; [ -f "$QD/dispute/1-g$R1" ] || fail 'the grade question'"'"'s file did not come back'; holds $QD/questions "7:m2$TB" old; for f in $QD/ids $QD/backlog .vid/decide/drafts/90/for; do holds "$f" question:7:m2 old; done; grep -qx 7:m2 $QD/arch || fail 'arch keeps the old key'
exit 0
