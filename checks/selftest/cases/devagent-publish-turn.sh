#!/bin/sh
# Purpose: selftest case — published in turn (PARALLEL-DEVAGENTS §5), checks/round.sh next while routing, on TW's toy (its plan cut into
# six lanes of three teams) and the fake gh. Three DevAgents, two lanes each, open-tickets: 3, every lane with a step ready: one step each,
# not three of the first; a lane held by none refused once in its words, never published, judged again when the registry changes; an owed
# fix ticket published at the limit, as before. One live DevAgent and two registered, not declared: the live one takes its two, the others
# nothing; declared, with open-tickets: 4, the two holding none served first; open-tickets: 1 for three live DevAgents flagged once. A
# one-lane plan whose steps name no lane publishes for its one holder. (No registry: round-step and tw-limits, unchanged.) Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-publish-turn: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
setl() { sed "$1" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; }
pub() { sed -n 's/^published [0-9]* .*step=\([^ ]*\).*/\1/p' .vid/tw/log | paste -sd ' ' -; }
# six(): the toy, its stage-1 steps in six lanes of teams a, b and c, two each, all building on the skeleton, which is merged and closed
six() { T=$T0/$1; mkdir -p "$T"; tw_toy "$T/toy"; pt_teams 'a | the pages | strict | 2' 'b | the feeds | core | 2' 'c | the mail | core | 2'
  cat > "$T/blk" <<'B'
step S01 | name: save a search and read the first digest | modules: web digest | builds-on: - | rows: ROW-003 ROW-004 | lane: a-1 | kind: skeleton
step S02 | name: new jobs only | modules: ingest | builds-on: S01 | rows: ROW-001 ROW-005 ROW-008 | lane: a-1
step S03 | name: each listed once | modules: digest | builds-on: S01 | rows: ROW-012 ROW-013 ROW-015 | lane: a-2
step S06 | name: the feeds kept | modules: ingest | builds-on: S01 | rows: ROW-016 HOS-001 SEAM-002 | lane: b-1
step S07 | name: the rules of the digest | modules: digest | builds-on: S01 | rows: DIF-002 RULE-005 ROW-006 | lane: b-2
step S08 | name: the footer | modules: web mail | builds-on: S01 | rows: ROW-007 ROW-010 ROW-014 ROW-019 | lane: c-1
step S09 | name: unsubscribe and the mail provider | modules: mail | builds-on: S01 | rows: RULE-001..RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | lane: c-2
step S04 | name: limits, backups, failures and the data move | modules: digest ingest | builds-on: S02 S03 | rows: ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | lane: a-1
step S05 | name: synonym-aware search | modules: search | builds-on: S02 | rows: ROW-017 | lane: b-1
needs ROW-003 ROW-004 | -
needs ROW-001 ROW-005 ROW-008 | -
needs ROW-012 ROW-013 ROW-015 | -
needs ROW-016 HOS-001 SEAM-002 | -
needs DIF-002 RULE-005 ROW-006 | -
needs ROW-007 ROW-010 ROW-014 ROW-019 | -
needs RULE-001 RULE-002 RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | -
needs ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | -
needs ROW-017 | -
shared: web
B
  awk -v B="$T/blk" '/^```vid-plan/ { print; while ((getline l < B) > 0) print l; s = 1; next } s && /^```/ { s = 0 } !s' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
  sh "$CHECKS/plan.sh" change other 'six lanes' --trigger scope-change --evidence step:S02 --expect 'six lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
  sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
  M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges
  setl "s/^open-tickets:.*/open-tickets: $2/"; printf "$3" >> .vid/tw/settings; rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'; }
# three DevAgents, open-tickets: 3: one step each; lane c-2 held by none, refused once, judged again on a registry change
six one 3 'devagent: A | lanes: a-1 a-2 | stage | engineer: e-a\ndevagent: B | lanes: b-1 b-2 | engineer: e-b\ndevagent: C | lanes: c-1 | engineer: e-c\n'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
for x in a b c; do say "$RN" "vid: devagent $x | engineer: e-$x"; done; rd next; [ "$(pub)" = 'S01 S02 S06 S08' ] || fail "published in turn: $(pub), not S02 S06 S08"
ok '^refused start S09: no DevAgent holds lane c-2'; ! grep -q 'step=S09 ' .vid/tw/log || fail 'a step of a lane held by none was published'
rd next; no '^refused start S09'; no '^published'; rd step; no '^nothing-left'
setl 's/^devagent: A | lanes: a-1 a-2 | stage | engineer: e-a$/devagent: A | lanes: a-1 a-2 | stage | engineer: e-a | model: claude-opus-5-5/'; rd next; ok '^refused start S09: no DevAgent holds lane c-2'
tw_hand 'fix ROW-003 | ROW-003: ROW-003 in chromium | close #9 of S01: req-9-p1c1-1'; rd next; F=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out"); [ -n "$F" ] && grep -q "^published $F kind=fix " .vid/tw/log || fail 'the owed fix ticket was not published at the limit'
[ "$(grep -c '^published .* kind=step ' .vid/tw/log)" = 3 ] || fail 'a new step went out at the limit'
# one live, two not declared: the live one takes its two and the others wait, work left; declared, the two holding none first
six two 2 'devagent: A | lanes: a-1 a-2 | stage | engineer: e-a\ndevagent: B | lanes: b-1 b-2 | engineer: e-b\ndevagent: C | lanes: c-1 c-2 | engineer: e-c\n'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
say "$RN" 'vid: devagent a | engineer: e-a'; rd next; [ "$(pub)" = 'S01 S02 S03' ] || fail "the live one did not take its two alone: $(pub)"; rd step; no '^nothing-left'
for x in b c; do say "$RN" "vid: devagent $x | engineer: e-$x"; done; setl 's/^open-tickets:.*/open-tickets: 4/'; rd next; [ "$(pub)" = 'S01 S02 S03 S06 S08' ] || fail "the two holding none were not served first: $(pub)"
setl 's/^open-tickets:.*/open-tickets: 1/'; rd step; ok '^flag open-tickets 1 3: only 1 tickets may be open at once, for 3 DevAgents'; rd step; no '^flag open-tickets'
# a one-lane plan whose steps name no lane: its one holder
T=$T0/three; mkdir -p "$T"; tw_toy "$T/toy"; pt_rs 's/ | lane: devagent//'; sh "$CHECKS/plan.sh" change other 'no lanes named' --trigger scope-change --evidence step:S02 --expect 'one lane' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
printf 'devagent: s | lanes: devagent | stage | engineer: e-s\n' >> .vid/tw/settings; rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); say "$RN" 'vid: devagent s | engineer: e-s'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; N=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1); [ -n "$N" ] || fail 'the one-lane plan published nothing'; grep -qx dev-s "$T/gh/issues/$N/labels" || fail "the skeleton is not its one holder's: $(cat "$T/gh/issues/$N/labels")"
exit 0
