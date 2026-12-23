#!/bin/sh
# Purpose: selftest case — the asks a landing withdraws are told only once the spec that holds it is saved in its home (SPEC-ON-GITHUB R5),
# checks/land.sh and checks/close.sh's reclose on the ticket writer's toy (fixtures/tw-toy.sh) in GitHub auto. A landing resets a row of closed S01:
# its close ask is withdrawn; a second re-cuts stage 2, whose candidate's close is out. With the save refused each lands, posts nothing and prints
# `ask-open`; `close.sh owed` posts nothing either while the save is refused, but still tells an ask withdrawn for a ticket closed outside ViD, which
# names no landing; the save taken again, it tells and closes each once, after the save, and saves nothing more once told. A landing whose save
# passes tells its ask itself, after the save; one that withdraws no ask saves nothing. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/told.sh"
fail() { echo "told-after-save-land: $*" >&2; cat "$T/out" "$T/posted" >&2 2> /dev/null; exit 1; }
ts_checks; tw_toy "$T/toy"
# stage 2 holds the support address too (REQ-012, its rows in a step S06), so a re-cut can take the synonyms out of it (recut-candidate.sh's cut)
awk '{ print } /^STAGE-2 \| Synonym-aware search/ { print "split: REQ-012 -> STAGE-2" }' STAGES.md > "$T/s" && cat "$T/s" > STAGES.md; g commit -qam 'the cut: the support address in stage 2'
awk '/^step S03 / || /^needs ROW-006 / { gsub(/ ROW-006| ROW-019/, "") } { print }
  /^step S05 / { print "step S06 | name: the support address | modules: web mail | builds-on: S01 | rows: ROW-006 ROW-019 | lane: devagent" } /^needs ROW-017 / { print "needs ROW-006 ROW-019 | -" }' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
pt_record; tw_ratify 'Yes, publish it' || fail 'the toy was not ratified'
tw_skel || fail 'the skeleton round failed'; printf 'none\n' > "$T/rv"; mkdir -p .vid/round; S=.vid/decide/stage; X=$(git --git-dir="$T/code.git" rev-parse main)
iss() { gh issue create -R owner/code --title "$1" --body b --label "$2" | sed 's/.*\///'; }; st() { cat "$T/gh/issues/$1/state" 2>/dev/null; }; ncm() { ls "$T/gh/issues/$1/comments" 2>/dev/null | grep -c . || :; }
owed() { sh "$CHECKS/github.sh" round-read > .vid/round/read 2>/dev/null; sh "$CHECKS/close.sh" owed > "$T/out" 2>&1 || :; }
land() { RC=0; sh "$CHECKS/land.sh" draft --review "$T/rv" --why "$1" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "not drafted: $1 ($RC)"; n=$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/out")
  sh "$CHECKS/land.sh" "$n" --words 'Yes, land it' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -q "^landed $n at" "$T/out" || fail "not landed: $1 ($RC)"; }
row3() { sed "/^ROW-003 |/s/$1/$2/" INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; ! git diff --quiet || fail 'the toy: the row is as it was'; }
cut2() { { cat PRD.md; printf '\n### 2026-11-15 (the self-test)\n\n```vid-prd-answers\nA-%s | human | 2026-11-15 | Q: how should the product be delivered — in which stages? | A: %s | settles: contract\n```\n' "$1" "$2"; } > "$T/p" && cat "$T/p" > PRD.md; land "/vid stage: $2"; }
# told <issue>: told and closed once, after the save; open <issue>: neither
told() { [ "$(ncm "$1")" = 1 ] && [ "$(st "$1")" = CLOSED ] && [ "$(grep "^$1 " "$T/posted")" = "$1 yes" ] || fail "$2: ask #$1 is not told once, after the save: $(ncm "$1") comments, $(st "$1")"; }
untold() { [ "$(ncm "$1")" = 0 ] && [ "$(st "$1")" != CLOSED ] && ! grep -q "^$1 " "$T/posted" || fail "$2: ask #$1 was told"; }
# asks <k>: S01's close ask k out, S01 closed, stage 0 with no candidate
asks() { I=$(iss "Close run: S01, $1" run); mkdir -p ".vid/decide/close/S01/$1"; printf 'issue\t%s\ncommit\t0123\nchunk\tp1c1\tchromium\tROW-003 ROW-004\n' "$I" > ".vid/decide/close/S01/$1/ask"; grep -v '^candidate 0 \|^closed S01 \|^row ROW-003 ' .vid/tw/handed > "$T/h" || :; cat "$T/h" > .vid/tw/handed; tw_hand 'row ROW-003 accepted'; tw_hand 'closed S01'; }
ts_home; asks 1; I1=$I
# a step's ask, by a landing whose save is refused
ts_no; row3 ' shows the saved search' ' shows the saved search at once'; land 'seen: late ; right: ROW-003 says at once ; stays: the rest'
grep -qx 'withdrawn S01 1' "$T/out" && grep -qx "ask-open S01 $I1" "$T/out" || fail 'the ask not told is not said, as for a post that failed'; untold "$I1" 'the landing'
# a stage's ask, by a re-cut whose save is refused
I2=$(iss 'Close run: stage 2, candidate 1' run); mkdir -p "$S/2/1"; printf 'issue\t%s\ncommit\t%s\nasked\t2026-11-15T09:00:00Z\nchunk\tp1c1\tchromium\tROW-017\n' "$I2" "$X" > "$S/2/1/ask"; : > "$S/2/1/named"
awk '{ print } /^split: REQ-012 / { print "STAGE-3 | Synonyms, later | features: -"; print "split: REQ-003 -> STAGE-3" }' STAGES.md > "$T/s" && cat "$T/s" > STAGES.md; cut2 311 'the synonyms wait for a stage 3'
[ -f "$S/2/1/withdrawn" ] && grep -qx "ask-open stage-2 $I2" "$T/out" || fail 'the stage ask not told is not said'; untold "$I2" 'the re-cut'
# the reclose, refused still; an ask that names no landing is told
I3=$(iss 'Close run: S04' run); mkdir -p .vid/decide/close/S04/1; printf 'issue\t%s\ncommit\t0123\n' "$I3" > .vid/decide/close/S04/1/ask; echo 'closed-outside 7' > .vid/decide/close/S04/1/withdrawn
owed; untold "$I1" 'close.sh owed'; untold "$I2" 'close.sh owed'; [ "$(ncm "$I3")" = 1 ] && [ "$(st "$I3")" = CLOSED ] || fail 'an ask withdrawn for a ticket closed outside ViD waits for a save'
ts_yes; s=$(ts_saves); owed; told "$I1" 'close.sh owed'; told "$I2" 'close.sh owed'; [ "$(ts_saves)" = $((s + 1)) ] || fail "not one save for both asks: $(ts_saves) of $s"
grep -qx "issue $I1" .vid/decide/close/S01/1/withdrawn && grep -qx "issue $I2" "$S/2/1/withdrawn" || fail 'the asks closed are not on record'
owed; told "$I1" 'a second close.sh owed'; [ "$(ts_saves)" = $((s + 1)) ] || fail 'with every ask told it saves again'
# a landing whose save passes tells its own
asks 2; I4=$I; row3 'at once' 'right away'; land 'seen: at once ; right: ROW-003 says right away ; stays: the rest'; ! grep -q '^ask-open' "$T/out" || fail 'an ask told is said to be open'; told "$I4" 'the landing'; [ "$(ts_saves)" = $((s + 2)) ] || fail 'the landing did not save once'
# one that withdraws none saves nothing
row3 'right away' 'at once again'; land 'seen: right away ; right: ROW-003 says at once again ; stays: the rest'; ! grep -q '^withdrawn' "$T/out" || fail 'the toy: an ask was withdrawn'; [ "$(ts_saves)" = $((s + 2)) ] || fail 'a landing that withdraws no ask saved'
echo "told-after-save-land: ok ($TS home-save)"
