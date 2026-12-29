#!/bin/sh
# Purpose: selftest case — stop and silence per DevAgent (PARALLEL-DEVAGENTS §4), checks/round.sh's alarms while routing, on TW's toy and
# the fake gh: a stopped while b reports, `devagent-stopped a <id>` stands, a later report on b's ticket does not clear it and one on a's
# does; the tokens a and a-1, each stopped once, each read as its own (stopped-a-1-1 is a-1's, never a's); b owing and silent past
# quiet-hours while a gives a sign, `devagent-quiet b <items>` alone, its raise posting one `vid: quiet` (two lines) on b's ticket, none
# while it stands, one again once it clears and rises anew (FP-P4 §6), the status naming b and #<n> from b's own sign, and a `fact:` of b's clearing it; a ticket moved to c five hours after its publish, with ticket-hours:
# 8, no flag at hour 9 and `ticket-hours <n> c` at hour 14; a bare stopped-7 committed before routing began not flagged as the stage holder's,
# a bare stopped-8 committed after it flagged as a's. A start is seen (TRUST-FIXES A), from the claim commit on the DevAgent's notes branch: one older
# than the stop, one of its second, a save's and plain notes leave the flag, a later one clears it at the next step with nothing else new on GitHub, for that
# DevAgent alone, and a stop after it is flagged; one whose sign is old and which owes a ticket is quiet from its start on, not from before. AUTO-START-FIXES 4: the start that clears a stop is said once, `started a`; a report alone, or a start with a newer stop standing, is not. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-alarms-named: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
pt_teams 'web | the pages | strict | 1' 'api | the service | core | 1'
pt_rs 's/^\(step S0[124] .*lane:\) devagent/\1 web/'; pt_rs 's/^\(step S0[35] .*lane:\) devagent/\1 api/'
sh "$CHECKS/plan.sh" change other 'the lanes by team' --trigger scope-change --evidence step:S02 --expect 'two lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges
printf 'ticket-hours: 8\ndevagent: a | lanes: web | stage | engineer: eng-a\ndevagent: b | lanes: api | engineer: eng-b\ndevagent: a-1 | lanes: - | engineer: eng-a1\ndevagent: c | lanes: - | engineer: eng-c\n' >> .vid/tw/settings
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
setl() { sed "$1" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; }
send() { rm -rf "$T/x"; mkdir -p "$T/x/$1"; printf '%s\n' "$2" > "$T/x/$1/results.txt"; git -C "$T/x" init -q; git -C "$T/x" add -A
  GIT_COMMITTER_DATE="$3" GIT_AUTHOR_DATE="$3" git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1" 2>/dev/null; }
# note <token> <message> <when>: one commit more on that DevAgent's notes branch, with no file
note() { nt_p=$(git -C "$T/code.git" rev-parse -q --verify "refs/heads/vid-dev/notes-$1" || true); nt_t=$(git -C "$T/code.git" hash-object -t tree -w /dev/null)
  nt_c=$(GIT_COMMITTER_DATE="$3" GIT_AUTHOR_DATE="$3" git -C "$T/code.git" -c user.name=a -c user.email=a@b commit-tree "$nt_t" ${nt_p:+-p "$nt_p"} -m "$2" -m 'Role: DM'); git -C "$T/code.git" update-ref "refs/heads/vid-dev/notes-$1" "$nt_c"; }
ago() { s=$(( $(date +%s) - $1 * 3600 )); date -u -r "$s" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$s" '+%Y-%m-%dT%H:%M:%SZ'; }
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); for x in a b a-1 c; do say "$RN" "vid: devagent $x | engineer: eng-$x"; done; rd step; grep -q '^routing stage=a ' .vid/tw/log || fail 'routing did not begin'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; X=$(sed -n 's/^published \([0-9]*\) .*step=S02 .*/\1/p' .vid/tw/log); Y=$(sed -n 's/^published \([0-9]*\) .*step=S03 .*/\1/p' .vid/tw/log); [ -n "$X" ] && [ -n "$Y" ] || fail 'S02 and S03 not both published'
grep -qx dev-a "$T/gh/issues/$X/labels" && grep -qx dev-b "$T/gh/issues/$Y/labels" || fail 'the tickets are not labelled a and b'
# a stopped while b reports: a's stop stands, b's report clears nothing
send stopped-a-5 "$(printf 'by: DM\nstopped: the machine went down\nat: 2026-11-20T10:00:00Z')" 2026-11-20T10:00:00Z; send "req-$Y-p1c1-1" "$(printf 'by: TM\ncommit: %s' "$M")" 2026-11-20T10:05:00Z
rd step; ok '^flag devagent-stopped a stopped-a-5: the machine went down'; no '^flag devagent-stopped b'
# a-1 stops too: stopped-a-1-1 is a-1's alone, a's stays as it stands
send stopped-a-1-1 "$(printf 'by: DM\nstopped: out of turns\nat: 2026-11-20T10:06:00Z')" 2026-11-20T10:06:00Z; rd step; ok '^flag devagent-stopped a-1 stopped-a-1-1: out of turns'; no '^flag devagent-stopped a stopped-a-1-1'
grep -qx 'devagent-stopped a stopped-a-5' .vid/decide/flags || fail "a's stop was cleared by a-1's"
# a report on a's ticket clears a's stop, not a-1's
send "req-$X-p1c1-1" "$(printf 'by: TM\ncommit: %s' "$M")" 2026-11-20T10:10:00Z; rd step; grep -q 'flag-cleared word=devagent-stopped on=a-stopped-a-5' .vid/metrics-events || fail "a's stop was not cleared by a report on its ticket"; no '^started'
grep -qx 'devagent-stopped a-1 stopped-a-1-1' .vid/decide/flags || fail "a-1's stop was cleared by a's report"
# a's stop, and its starts: before it, in its second, by a save, or plain notes after it, and the flag stands; after it, and it clears, a-1's not
CL='dev notes — the name claimed'; send stopped-a-6 "$(printf 'by: DM\nstopped: the user went home\nat: 2026-11-20T10:20:00Z')" 2026-11-20T10:20:00Z; note a "$CL" 2026-11-20T10:15:00Z; rd step; ok '^flag devagent-stopped a stopped-a-6: '
st() { rd step; grep -qx "devagent-stopped a stopped-a-$1" .vid/decide/flags || fail "a's stop was cleared by $2"; }
note a "$CL" 2026-11-20T10:20:00Z; st 6 'a start in its own second'; note a "$CL by a save" 2026-11-20T10:30:00Z; note a 'dev notes' 2026-11-20T10:31:00Z; st 6 'its saves'
note a "$CL" 2026-11-20T10:40:00Z; note a 'dev notes' 2026-11-20T10:41:00Z; rd step; ! grep -q '^devagent-stopped a ' .vid/decide/flags || fail "a's later start did not clear its stop"; grep -qx 'devagent-stopped a-1 stopped-a-1-1' .vid/decide/flags || fail "a-1's stop was cleared by a's start"
[ "$(grep -c '^started' "$T/out")" = 1 ] && grep -qx 'started a' "$T/out" || fail "a's start is not said once"; rd step; no '^started'
send stopped-a-7 "$(printf 'by: DM\nstopped: the machine went down again\nat: 2026-11-20T10:50:00Z')" 2026-11-20T10:50:00Z; rd step; ok '^flag devagent-stopped a stopped-a-7: '
# started and stopped again before the next step: the newer stop stands, and no start is said
note a "$CL" 2026-11-20T10:51:00Z; send stopped-a-8 "$(printf 'by: DM\nstopped: once more\nat: 2026-11-20T10:52:00Z')" 2026-11-20T10:52:00Z; rd step; ok '^flag devagent-stopped a stopped-a-8: '; no '^started'
note a "$CL" 2026-11-20T10:55:00Z; rd step; ok '^started a$'; ! grep -q '^devagent-stopped a ' .vid/decide/flags || fail "a's second start did not clear its second stop"
# b owes and is silent past quiet-hours while a gives a sign: b alone is quiet
for t in a b; do awk -F'\t' -v OFS='\t' 'NR == 1 { $1 = "2020-01-01T00:00:00Z" } { print }' ".vid/round/dev-$t" > "$T/dv" && cat "$T/dv" > ".vid/round/dev-$t" || fail "no sign file for $t"; done
say "$X" 'DM: working on it'; rd step; ok "^flag devagent-quiet b #$Y: no sign since 2020-01-01T00:00:00Z"; no '^flag devagent-quiet a'
# FP-P4 §6, while routing: the step that raises b's flag posts one `vid: quiet` on b's owed ticket, none on a's; none while it stands; one again on a new raise
qs() { grep -lx 'vid: quiet' "$T/gh/issues/$1/comments"/* 2>/dev/null | grep -c . || true; }
[ "$(qs "$Y")" = 1 ] || fail "the raise posted $(qs "$Y") vid: quiet comments on #$Y, not 1"; [ "$(qs "$X")" = 0 ] || fail "a vid: quiet on a's #$X"
f=$(grep -lx 'vid: quiet' "$T/gh/issues/$Y/comments"/*); [ "$(sed -n 2p "$f")" = 'no sign from the dev side since 2020-01-01T00:00:00Z' ] || fail "its second line: $(sed -n 2p "$f")"
rd step; grep -qx "devagent-quiet b #$Y" .vid/decide/flags || fail "b's flag does not stand"; [ "$(qs "$Y")" = 1 ] || fail "posted again on #$Y while b's flag stands"
# the status names b, what it owes and its own sign's age, from its own file, never the old nameless one's
printf '2020-01-01T00:00:00Z\t#900\n' > .vid/round/dev; sh "$CHECKS/queue.sh" status > "$T/out" 2>&1 || fail 'the status failed'; [ "$(grep -c '^waits on: the dev side' "$T/out")" = 1 ] && grep -qE "^waits on: the dev side, b, #$Y: no sign for [0-9]+ h [0-9]+ m\$" "$T/out" || fail "the status does not name b and #$Y alone"
say "$Y" 'DM: back on it'; rd step; ! grep -q '^devagent-quiet b ' .vid/decide/flags || fail "b's sign did not clear its flag"
awk -F'\t' -v OFS='\t' 'NR == 1 { $1 = "2020-01-01T00:00:00Z" } { print }' .vid/round/dev-b > "$T/dv" && cat "$T/dv" > .vid/round/dev-b
rd step; ok "^flag devagent-quiet b #$Y: "; [ "$(qs "$Y")" = 2 ] || fail "b's second raise left $(qs "$Y") vid: quiet comments on #$Y, not 2"
# a fact the dev side posts is a sign of it: b's flag clears
say "$Y" 'fact: the service answers 429 past ten calls a second | touches: ROW-003'; rd step; ! grep -q '^devagent-quiet b ' .vid/decide/flags || fail "a fact of b's did not clear its flag"
# b's sign is old: started two hours ago, it is quiet from then; started again now, with nothing else new, the next step takes the flag back
old() { awk -F'\t' -v OFS='\t' 'NR == 1 { $1 = "2020-01-01T00:00:00Z" } { print }' .vid/round/dev-b > "$T/dv" && cat "$T/dv" > .vid/round/dev-b; }
S2=$(ago 2); old; note b "$CL" "$S2"; say "$X" 'DM: still on it'; rd step; ok "^flag devagent-quiet b #$Y: no sign since $S2"; sh "$CHECKS/queue.sh" status > "$T/out" 2>&1 || fail 'the status failed'; ok "^waits on: the dev side, b, #$Y: no sign for 2 h "
old; note b "$CL" "$(ago 0)"; rd step; ! grep -q '^devagent-quiet b ' .vid/decide/flags || fail 'b is quiet just after its start'
# Y moved to c five hours after its publish: judged from the move, flagged with its holder at hour 14 alone
setl 's/^devagent: b | lanes: api /devagent: b | lanes: - /; s/^devagent: c | lanes: - /devagent: c | lanes: api /'; rd step; grep -q "^holder $Y c at=" .vid/decide/holders || fail 'the move to c is not recorded'
tm() { sed "s/^\(published $Y .*\) at=.*/\1 at=$(ago "$1")/" .vid/tw/log > "$T/l" && cat "$T/l" > .vid/tw/log; awk -v n="$Y" -v a="$(ago "$2")" '$1 == "holder" && $2 == n { $4 = "at=" a } { print }' .vid/decide/holders > "$T/h" && cat "$T/h" > .vid/decide/holders; }
tm 9 4; rd step; no "^flag ticket-hours $Y"; tm 14 9; rd step; ok "^flag ticket-hours $Y c"
# a bare stop committed before routing began is the nameless DevAgent's, said then: not said again as the stage holder's; one after it is a's
send stopped-7 "$(printf 'by: DM\nstopped: the stop file: down at 2026-11-20T11:00:00Z\nat: 2026-11-20T11:00:00Z')" 2026-11-20T11:00:00Z; rd step; no '^flag devagent-stopped a stopped-7'
F1=$(ago -1); send stopped-8 "$(printf 'by: DM\nstopped: out of turns\nat: %s' "$F1")" "$F1"; rd step; ok '^flag devagent-stopped a stopped-8: out of turns'
exit 0
