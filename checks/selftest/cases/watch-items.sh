#!/bin/sh
# Purpose: selftest case — a watch finding reaches the owner's list (ENGINEERS-WATCH EW-4.1 to EW-4.6, EW-4.8). On the ticket writer's toy
# and the fake gh, GitHub auto, one engineer on a watcher: line: a finding by that login is an item `watch:<n>` with its promise, also
# behind 1,050 other open watch issues; a failed watch read keeps the items as they were; one by another login is no item and
# `watch-unregistered 1` is said once; an edit before the ruling changes the words, one after it does not; a known promise is answered
# `RM: known since` with no item; `same-as: watch #<m>` attaches it to #<m>'s item; each kind's rulings and doors, a wrong ruling refused;
# a decision's incorporate writes the owner's copy of the proposal and prints its door; `hold: asked for stage 2` prints watch-hold once,
# ask own --gates --for replaces the item and holds stage 2's close, and its answer posts RM: on the issue; a watch item holds no stage
# close and no completion; three RM: comments at most, the third closing the issue; recommend watch:; the status's watch line. Env: CHECKS.
# selftest-reads: the files skills/vid-incorporate/SKILL.md — the skill text it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "watch-items: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* failed: $RC"; }; ok() { grep -q "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q "$1" "$T/out" || fail "a line: $1"; }
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; ok '^published 1$'
sh "$CHECKS/planner.sh" setup watcher 'eng | devagent: alpha | modules: jobs' --words 'eng watches the jobs' > "$T/out" 2>&1 || fail 'setup watcher was refused'
# wf <author> <kind> <promise> [<field: value>…]: a finding opened with the watch label, its number in WN
wf() { _a=$1; _k=$2; _p=$3; shift 3; { printf 'vid: watch finding\nkind: %s\nstage: 1\nabout: #1\npromise: %s\nbreaks-if: the reader is misled\nsaw: %s seen\nwhere: -\nevidence: -\nproposal: take the retry once\nsame-as: none\nhold: no\n' "$_k" "$_p" "$_p"; for _f; do printf '%s\n' "$_f"; done; } > "$T/wb"
  for _f; do _k=${_f%%:*}; awk -v k="$_k" -v l="$_f" 'index($0, k ":") == 1 && !d { print l; d = 1; next } index($0, k ":") == 1 { next } { print }' "$T/wb" > "$T/wb2"; mv "$T/wb2" "$T/wb"; done
  WN=$(gh issue create -R $R --title 'a finding' --body-file "$T/wb" --label watch | sed 's/.*\///'); echo "$_a" > "$FAKEGH/issues/$WN/author"; }
li() { sh "$QS" list > "$T/ql" 2> "$T/out" || fail 'queue.sh list failed'; }; has() { grep -q "	watch:$1	" "$T/ql"; }
rms() { for _j in $(ls "$FAKEGH/issues/$1/comments" 2>/dev/null); do head -n 1 "$FAKEGH/issues/$1/comments/$_j"; done | grep -c '^RM: ' || true; }
wf eng defect 'the digest never goes out twice'; A=$WN
# 1,050 other open watch issues after it: an unregistered engineer's logs
i=$((A + 1)); while [ "$i" -le $((A + 1050)) ]; do d=$FAKEGH/issues/$i; mkdir -p "$d/comments"; printf 'a log\n' > "$d/title"; printf 'vid: watch log zed stage 1\n' > "$d/body"; echo OPEN > "$d/state"; echo watch > "$d/labels"; echo zed > "$d/author"; i=$((i + 1)); done; echo $((A + 1050)) > "$FAKEGH/next"
rd step; li; has "$A" || { cp "$T/ql" "$T/out"; fail 'a registered finding behind 1,050 watch issues is no item'; }; grep "	watch:$A	" "$T/ql" | grep -q 'the digest never goes out twice' || fail 'the item does not carry its promise'
# the crowd closed once proved, so each later read is short
i=$((A + 1)); while [ "$i" -le $((A + 1050)) ]; do echo CLOSED > "$FAKEGH/issues/$i/state"; i=$((i + 1)); done
# a failed watch read keeps the items
mv "$T/bin/gh" "$T/bin/gh-fake"; printf '#!/bin/sh\ncase "$*" in *"issues?labels="*) echo "HTTP 502" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$T/bin/gh-fake" > "$T/bin/gh"; chmod +x "$T/bin/gh"
rd step; ok '^watch unread — '; li; has "$A" || fail 'a failed watch read dropped the item'; mv "$T/bin/gh-fake" "$T/bin/gh"
# another login's finding: no item, said once
wf zed defect 'the page loads fast'; Z=$WN; rd step; ok '^watch-unregistered 1$'; li; ! has "$Z" || fail "an unregistered login's finding is an item"; rd step; no '^watch-unregistered'
# an edit before the ruling changes the words
sed 's/^promise: .*/promise: the digest goes out once a day/' "$FAKEGH/issues/$A/body" > "$T/b" && cp "$T/b" "$FAKEGH/issues/$A/body"; echo 2026-11-28T07:00:00Z > "$FAKEGH/issues/$A/updated"
rd step; li; grep "	watch:$A	" "$T/ql" | grep -q 'once a day' || fail 'an edit before the ruling did not change the words'
# recommend, then the ruling: known; an edit after it changes nothing ruled
sh "$QS" recommend "watch:$A" known 'it is a known limit of the mail provider' > "$T/out" 2>&1 || fail 'recommend watch: was refused'; li; grep "	watch:$A	" "$T/ql" | grep -q 'ViD recommends: known' || fail 'the recommendation is not on the item'
! sh "$QS" answer "watch:$A" incorporate 'take it' > "$T/out" 2>&1 || fail 'a defect took incorporate'
sh "$QS" answer "watch:$A" known 'Known: the provider sends late' > "$T/out" 2>&1 || fail "the known ruling was refused: $(cat "$T/out")"
grep -qxF 'watch: the digest goes out once a day' .vid/tw/known-findings || fail 'known did not add the promise to the known findings'
sed 's/^promise: .*/promise: something else entirely/' "$FAKEGH/issues/$A/body" > "$T/b" && cp "$T/b" "$FAKEGH/issues/$A/body"; rd step
grep -q 'once a day' ".vid/decide/watch/$A/ruled" && ! grep -q 'something else' ".vid/decide/watch/$A/ruled" || fail 'an edit after the ruling changed what was ruled'
[ "$(rms "$A")" -le 3 ] || fail 'more than three RM: comments'; [ "$(cat "$FAKEGH/issues/$A/state")" = CLOSED ] || fail 'a known finding was not closed at its close'
# a known promise again: answered at once, no item
wf eng defect 'the digest goes out once a day'; K=$WN; rd step; li; ! has "$K" || fail 'a known promise is an item'
head -n 1 "$FAKEGH/issues/$K/comments/1" | grep -q '^RM: known since ' || fail 'a known promise was not answered RM: known since'
# same-as attaches it to the other item
wf eng defect 'the unsubscribe link works'; S=$WN; wf eng defect 'the unsubscribe link works in one click' "same-as: watch #$S"; S2=$WN; rd step; li
! has "$S2" || fail 'a same-as finding is an item of its own'; grep "	watch:$S	" "$T/ql" | grep -q "evidence: #$S2" || fail 'the same-as finding is not on the item it names'
# each kind's rulings and doors
cp -Rp .vid "$T/vid0"; cp -Rp "$FAKEGH" "$T/gh0"; sh "$QS" answer "watch:$S" --by delegate fix 'Fix it' > "$T/out" 2>&1 && fail 'fix in the owner'"'"'s place was taken, automated mode off'; echo 'answers: auto 2026-11-20T09:00:00Z' >> .vid/RUN-STATE.md
sh "$QS" answer "watch:$S" --by delegate fix 'Fix it' > "$T/out" 2>&1 && fail 'fix in the owner'"'"'s place was taken with no broken promise'; BW='breaks REQ-001: the link does nothing | no row: none near | no answer against'; sh "$QS" answer "watch:$S" --by delegate fix "$BW" > "$T/out" 2>&1 || fail 'fix by a delegate was refused'; grep -q "^door: .* (ViD, in the owner's place: breaks REQ-001: the link does nothing" "$T/out" || fail "a watch finding's door line does not say who answered"; rm -rf .vid "$FAKEGH"; mv "$T/vid0" .vid; mv "$T/gh0" "$FAKEGH"
sh "$QS" answer "watch:$S" fix 'Fix it in the next ticket' > "$T/out" 2>&1 || fail 'fix on a defect was refused'; grep -q "^door: /vid fix — .*--for watch:$S" "$T/out" || fail 'a defect fix prints no door'
wf eng gap 'a digest names its date'; G=$WN; rd step; ! sh "$QS" answer "watch:$G" fix 'x' > "$T/out" 2>&1 || fail 'a gap took fix'
sh "$QS" answer "watch:$G" row 'A row for it' > "$T/out" 2>&1 || fail 'row on a gap was refused'; grep -q '^door: .*/vid:vid-add' "$T/out" || fail 'the gap door does not offer /vid:vid-add'
wf eng rule 'every footer names the support address'; U=$WN; rd step; sh "$QS" answer "watch:$U" row 'A rule row' > "$T/out" 2>&1 || fail 'row on a rule was refused'; grep -q '^door: .*covers:' "$T/out" || fail 'the rule door names no covers:'
wf eng decision 'retries stay bounded'; X=$WN; rd step; ! sh "$QS" answer "watch:$X" fix 'x' > "$T/out" 2>&1 || fail 'a decision took fix'
sh "$QS" answer "watch:$X" incorporate 'the bounded retry' > "$T/out" 2>&1 || fail 'incorporate was refused'
[ -s ".vid/decide/watch/$X/proposal.md" ] && grep -q 'take the retry once' ".vid/decide/watch/$X/proposal.md" || fail "incorporate did not keep the owner's copy of the proposal"
grep -qxF "door: /vid:vid-incorporate .vid/decide/watch/$X/proposal.md --for watch:$X" "$T/out" || fail 'incorporate prints no door that drafts --for the finding'
wf eng question 'may a digest be empty'; Y=$WN; rd step; sh "$QS" answer "watch:$Y" 'No, an empty digest is not sent' > "$T/out" 2>&1 || fail 'a question answer was refused'
grep -rq 'No, an empty digest is not sent' "$FAKEGH/issues/$Y/comments" || fail 'the question answer was not posted back'
wf eng evidence 'it shows twice' "about: watch #$S"; E=$WN; rd step; li; ! has "$E" || fail 'an evidence finding is an item'; ! sh "$QS" answer "watch:$E" no 'x' > "$T/out" 2>&1 || fail 'an evidence finding took a ruling'
wf eng defect 'the archive keeps a year'; L=$WN; rd step; sh "$QS" answer "watch:$L" later 2 'Later, in stage 2' > "$T/out" 2>&1 || fail 'later 2 was refused'
wf eng defect 'the archive keeps its index'; L2=$WN; rd step; sh "$QS" answer "watch:$L2" later 2 'Later too' > "$T/out" 2>&1 || fail 'later 2 was refused for the second'; [ "$(rms "$L2")" = 0 ] || fail 'a later ruling posted an RM: comment'
# a hold through the owner's gate
wf eng defect 'the export names its rows' 'stage: 2' 'hold: asked for stage 2'; HN=$WN; rd step; ok "^watch-hold $HN 2$"; rd step; no '^watch-hold'
sh "$QS" ask own 'the export names its rows' --gates 'ROW-017' --for "watch:$HN" > "$T/out" 2>&1 || fail "ask own --for was refused: $(cat "$T/out")"; OQ=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out")
li; ! has "$HN" || fail 'the watch item stays beside its own question'; echo ROW-017 > "$T/rf"
sh "$QS" blockers --stage 2 --rows "$T/rf" > "$T/bk" 2>&1; grep -q '^6 own:' "$T/bk" || { cp "$T/bk" "$T/out"; fail "the owner's gate does not hold stage 2's close"; }
# evidence about another item of the list (its Q number) is shown on that item and closed once it is answered; a same-as naming a
# card id that is no watch issue (ac#7.1) is no watch issue's double: the finding stays an item of its own
wf eng evidence 'the export lists every row' "about: $OQ"; E2=$WN; wf eng defect 'the archive names its owner' 'same-as: ac#7.1'; AC=$WN; rd step; li
grep "^$OQ	" "$T/ql" | grep -q "evidence: watch #$E2" || { cp "$T/ql" "$T/out"; fail 'evidence about a Q line is not shown on it'; }
has "$AC" || fail 'a same-as naming a card id made the finding vanish'
sh "$QS" answer "$OQ" 'Yes, name them' > "$T/out" 2>&1 || fail 'the own answer was refused'; grep -rq '^RM: ' "$FAKEGH/issues/$HN/comments" || fail 'the gated answer was not posted on the watch issue'
rd step; [ "$(cat "$FAKEGH/issues/$E2/state")" = CLOSED ] || fail 'the evidence was not closed once the item it supports was answered'
# a watch item holds no stage close and no completion
wf eng defect 'the list sorts by date'; O=$WN; rd step; sh "$QS" blockers --stage 1 > "$T/bk" 2>&1 || :; ! grep -q 'watch:' "$T/bk" || fail 'a watch item blocks the stage'
sh "$CHECKS/close.sh" endconds > "$T/ec" 2>&1 || :; ! grep -q '^5 .* open: watch #' "$T/ec" || { cp "$T/ec" "$T/out"; fail 'a watch item holds the completion'; }
# the incorporation's draft, made --for the finding, lands: its landing comment
mkdir -p .vid/decide/drafts/91; echo "watch:$X" > .vid/decide/drafts/91/for; : > .vid/decide/drafts/91/sets; echo 0123456789abcdef0123456789abcdef01234567 > .vid/decide/drafts/91/base; : > .vid/decide/drafts/91/asked; : > .vid/decide/drafts/91/landed
rd step; grep -rq '^RM: landed — draft 91' "$FAKEGH/issues/$X/comments" || fail "the incorporation's landing was not posted"
# the landing and the close: three RM: comments, the third closing the issue, and no fourth
mkdir -p .vid/decide/drafts/90; echo "watch:$S" > .vid/decide/drafts/90/for; printf 'added\tROW-099\n' > .vid/decide/drafts/90/sets; echo 0123456789abcdef0123456789abcdef01234567 > .vid/decide/drafts/90/base; : > .vid/decide/drafts/90/asked; : > .vid/decide/drafts/90/landed
rd step; [ "$(rms "$S")" = 2 ] || fail "the landing is not the second RM: comment ($(rms "$S"))"; tw_hand 'row ROW-099 accepted'; rd step; rd step
[ "$(rms "$S")" = 3 ] || fail "the close is not the third RM: comment ($(rms "$S"))"; [ "$(cat "$FAKEGH/issues/$S/state")" = CLOSED ] || fail 'the third RM: did not close the issue'
[ "$(cat "$FAKEGH/issues/$E/state")" = CLOSED ] || fail 'the evidence finding was not closed with its item'
# a finding ruled later comes back at its stage in the words it was ruled in, and its next ruling keeps them
sed 's/^promise: .*/promise: words edited after the ruling/' "$FAKEGH/issues/$L/body" > "$T/b" && cp "$T/b" "$FAKEGH/issues/$L/body"; echo 2026-11-28T08:00:00Z > "$FAKEGH/issues/$L/updated"
sed 's/^stage:.*/stage: 2/' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md; rd step; li
grep "	watch:$L	" "$T/ql" | grep -q 'the archive keeps a year' && ! grep -q 'words edited after the ruling' "$T/ql" || { cp "$T/ql" "$T/out"; fail 'a later finding came back in words edited after its ruling'; }
sh "$QS" answer "watch:$L" no 'Not now' > "$T/out" 2>&1 || fail 'the second ruling was refused'; grep -rq '^RM: ruled no' "$FAKEGH/issues/$L/comments" || fail 'the ruling at the later stage was not posted'; ! grep -q 'words edited after the ruling' ".vid/decide/watch/$L/ruled" || fail 'the second ruling rewrote what was ruled'
# the second: fixed at its stage, landed, closed, its RM: comments three at most
sh "$QS" answer "watch:$L2" fix 'Fix it now' > "$T/out" 2>&1 || fail 'the fix at the later stage was refused'
mkdir -p .vid/decide/drafts/92; echo "watch:$L2" > .vid/decide/drafts/92/for; printf 'added\tROW-098\n' > .vid/decide/drafts/92/sets; echo 0123456789abcdef0123456789abcdef01234567 > .vid/decide/drafts/92/base; : > .vid/decide/drafts/92/asked; : > .vid/decide/drafts/92/landed
rd step; tw_hand 'row ROW-098 accepted'; rd step; grep -rq '^RM: ruled fix' "$FAKEGH/issues/$L2/comments" || fail 'the settling ruling was not posted'
[ "$(cat "$FAKEGH/issues/$L2/state")" = CLOSED ] && [ "$(rms "$L2")" -le 3 ] || fail "later, fix, landing and close: closed $(cat "$FAKEGH/issues/$L2/state"), $(rms "$L2") RM: comments"
# the logs: the registered engineer's checks counted, also past a comment's hundredth, another author's counted nothing
LG=$(gh issue create -R $R --title 'a log' --body 'vid: watch log eng stage 1' --label watch | sed 's/.*\///'); echo eng > "$FAKEGH/issues/$LG/author"; mkdir -p "$FAKEGH/issues/$LG/comments" "$FAKEGH/issues/$LG/cby"
i=1; while [ "$i" -le 100 ]; do printf 'a note %s\n' "$i" > "$FAKEGH/issues/$LG/comments/$i"; echo eng > "$FAKEGH/issues/$LG/cby/$i"; i=$((i + 1)); done
printf 'checked: pr#5.1 fine — read\nchecked: q#3:1 doubt — unsure\n' > "$FAKEGH/issues/$LG/comments/101"; printf 'checked: si ROW-003@#5 raised #9 — a stand-in\nchecked: ac#5 fine — kept\nchecked: own Q3 fine — kept\nchecked: D-001 doubt — old\n' > "$FAKEGH/issues/$LG/comments/102"
printf 'checked: ac#6 raised #9 — not this engineer\n' > "$FAKEGH/issues/$LG/comments/103"; echo eng > "$FAKEGH/issues/$LG/cby/101"; echo eng > "$FAKEGH/issues/$LG/cby/102"; echo zed > "$FAKEGH/issues/$LG/cby/103"
rd step
# the skill that drafts an incorporation names --for watch:<n> for a watch finding's proposal
IS=$CHECKS/../skills/vid-incorporate/SKILL.md; [ ! -f "$IS" ] || grep -qF 'with `--for watch:<n>` added when the source is a watch finding'"'"'s proposal' "$IS" || fail 'vid-incorporate does not draft --for watch:<n>'
# the status's watch line
sh "$QS" status > "$T/st" 2>&1 || fail 'status failed'; grep -q '^watch: checked 6 (fine 3, doubt 2, raised 1) — P 2, B 1, T 1, A 1, O 1; findings [0-9]* — defect' "$T/st" || { cp "$T/st" "$T/out"; fail 'the status has no watch line'; }
exit 0
