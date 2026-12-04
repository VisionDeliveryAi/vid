#!/bin/sh
# Purpose: selftest case — a re-plan's apply shows its progress and its plan (FP-P1 §3, F-36), replan.sh's side. On the form
# fixture's toy (fixtures/form.sh) with one repository (`layout: one`, `spec-path: upstream/vid`), the setup given two teams,
# devagent (S01 to S05) and beta (no step); S02 posted as #N2 and S03 as #N3; ROW-012 (#N2's), ROW-007 (#N3's) and ROW-018 (S04's)
# reworded; the candidate moves S05 into beta's lane and ROW-018 into a new step S06; the analysis writes the proposal and
# `replan.sh apply --words "<words>"` applies it, the call's wait standing (`face.sh wait parts`, as the connect names them).
# Convicts unless: the apply writes `prog now "The new plan is recorded"` once the plan is recorded; then writes the list
# (`next-page.sh write`), before the first post, the list's plan the new plan (S05 in team beta); then, the spec published (the
# real spec-publish, on the fake), `prog now "The spec is sent to the team: pull request #<p>"`, <p> its spec-published line's;
# before the posts writes `prog now "Ticket 1 of 3: #<N2>, amending"` and, for S06, `"Ticket 3 of 3: S06, publishing"` (N = 3,
# the two amendments and the new step), which .vid/face/wait holds as tw-hand starts; BL-B1 R6 (F-54): the two amendments go in
# one tw-hand amend call, handed each ticket's words, one a line, in VID_PROG_EACH (`Ticket 1 of 3: #<N2>, amending`, then
# `Ticket 2 of 3: #<N3>, amending`), S06's words handed in VID_PROG_NOW; and prints `team-first-lanes beta | the feeds` and no such line for devagent, which had steps before. Then
# (FP-P1 F-36's wrong reading) two more applies, each its own proposal after a reworded row of S04's: the spec publish refused
# (the stand-in's spec-publish exits 1 with a made-up reason): `The spec's publish is owed: <why>`, the reason in it, and no
# "sent" line; and, main taken out of the code repository and ViD's copy of it, spec-publish exits 0 posting nothing: no
# `The spec is sent` line, but `The spec is not sent: the code repository has no main yet…`, spec-publish's own words. tw-hand, face.sh and next-page.sh are stand-ins in a scratch copy of checks/ that record each call (the
# last two then run the real ones), so the case reads what the apply itself does. That tw-hand writes the words again after its own
# inner read, so the line stands for the whole post, is github.sh's (FP-P1 §3, another part of the build) and is not read here.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VID_PROG_NOW 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-apply-progress: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
# the scratch copy: tw-hand recorded with the wait's now line, VID_PROG_NOW and whether the list is written; face.sh's `wait now`
# and next-page.sh's `write` recorded, then run
cp -R "$CHECKS" "$T/ck"; mv "$T/ck/github.sh" "$T/ck/github-real.sh"; mv "$T/ck/face.sh" "$T/ck/face-real.sh"; mv "$T/ck/next-page.sh" "$T/ck/next-page-real.sh"
cat > "$T/ck/github.sh" <<'SH'
#!/bin/sh
# the self-test's stand-in: tw-hand recorded in $SHIM_LOG, exit 0; spec-publish refused with $SHIM_SP_REFUSE when set; every other
# call the real github.sh
case ${1:-} in spec-publish) [ -z "${SHIM_SP_REFUSE:-}" ] || { echo "ViD github: $SHIM_SP_REFUSE"; exit 1; } ;;
tw-hand)
  shift; _a=''; while [ $# -gt 0 ]; do case $1 in --*) break ;; esac; _a="$_a${_a:+ }$1"; shift; done   # BL-B1 R6: every ticket named
  { printf 'tw-hand %s\n' "$_a"; printf 'env %s\n' "${VID_PROG_NOW:-}"; printf 'each %s\n' "$(printf '%s' "${VID_PROG_EACH:-}" | tr '\n' '|')"; printf 'wait %s\n' "$(awk -F'\t' '$1 == "now" { print $2 }' .vid/face/wait 2>/dev/null)"; } >> "$SHIM_LOG"
  [ ! -f .vid/face/list.json ] || [ -f "$SHIM_LOG.list" ] || cp .vid/face/list.json "$SHIM_LOG.list"; exit 0 ;; esac
exec sh "$(dirname "$0")/github-real.sh" "$@"
SH
cat > "$T/ck/face.sh" <<'SH'
#!/bin/sh
[ "${1:-}" != wait ] || [ "${2:-}" != now ] || printf 'now %s\n' "${3:-}" >> "$SHIM_LOG"
exec sh "$(dirname "$0")/face-real.sh" "$@"
SH
cat > "$T/ck/next-page.sh" <<'SH'
#!/bin/sh
[ "${1:-}" != write ] || echo 'list-write' >> "$SHIM_LOG"
exec sh "$(dirname "$0")/next-page-real.sh" "$@"
SH
SHIM_LOG=$T/calls; export SHIM_LOG
fm_toy "$T/toy" || fail 'the toy could not be made'
grep -v '^layout:' .vid/tw/settings > "$T/s"; printf 'layout: one\nspec-path: upstream/vid\n' >> "$T/s"; cat "$T/s" > .vid/tw/settings
fm_post S02 || { cp "$T/post" "$T/out"; fail 'S02 was not posted in manual'; }; N2=$FM_N
fm_post S03 || { cp "$T/post" "$T/out"; fail 'S03 was not posted in manual'; }; N3=$FM_N
# the setup's two teams: devagent holds every step, beta none
printf 'team: devagent | the whole product | core | 1\nteam: beta | the feeds | core | 1\n' >> .vid/tw/settings
# ROW-012 (#N2's), ROW-007 (#N3's) and ROW-018 (S04's) reworded
sed -e 's/at the stated size of 10,000 active jobs/at the stated size of 20,000 active jobs/' -e 's/opens the unsubscribe page with no sign-in/opens the unsubscribe page at once, with no sign-in/' -e "s/in the operator's log with that day's count/in the operator's log with the day's count/" INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md
g commit -qam 'ROW-012, ROW-007 and ROW-018 reworded'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed'; }
# the candidate: S05 in beta's lane, ROW-018 in a new step S06
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
C=$T/cand; mkdir -p "$C"; printf 'none\n' > "$C/review"
S06='step S06 | name: the failure log | modules: digest | builds-on: S02 | rows: ROW-018 | lane: devagent'
blk | sed -e 's/^\(step S05 .*lane:\) devagent/\1 beta/' -e 's/^\(step S04 .*\) ROW-018 /\1 /' -e "/^step S05 /{p;s/.*/$S06/;}" > "$C/block"
grep -q '^step S05 .*lane: beta' "$C/block" && grep -q '^step S06 ' "$C/block" || { cp "$C/block" "$T/out"; fail 'the candidate does not put S05 in beta'"'"'s lane and ROW-018 in S06'; }
CM=$(git rev-parse --short HEAD)
printf 'S05\tscope-change\tcommit:%s\tsynonym search is the feeds team'"'"'s area\nS04\tscope-change\tcommit:%s\tthe failure log is a step of its own\nS06\tscope-change\tcommit:%s\tthe failure log is a step of its own\n' "$CM" "$CM" "$CM" > "$C/changes"
pt_placed "$C/placement"; sh "$T/ck/replan.sh" analyse --candidate "$C" > "$T/out" 2>&1 || fail 'the analysis was refused'
# the apply, the call's wait standing
sh "$T/ck/face-real.sh" wait parts 'Reading GitHub' 'Working out what changed' 'Your list' 'Saving the records' > /dev/null 2>&1 || fail 'the wait could not be named'
sh "$T/ck/face-real.sh" wait on 'Working out what changed' > /dev/null 2>&1 || fail 'the wait could not be started'
rm -f .vid/face/list.json; : > "$SHIM_LOG"
RC=0; sh "$T/ck/replan.sh" apply --words 'Yes, apply the re-plan' > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "the apply exited $RC"
cp "$SHIM_LOG" "$T/calls.seen"
# the order: the plan recorded, the list written, the spec sent naming its pull request, then each post under its own words
SPR=$(sed -n 's/^spec-published pr=\([0-9][0-9]*\) .*/\1/p' .vid/tw/log | tail -n 1); [ -n "$SPR" ] || fail 'the apply published no spec into the folder: the scene is wrong'
P1="Ticket 1 of 3: #$N2, amending"; P2="Ticket 2 of 3: #$N3, amending"; P3='Ticket 3 of 3: S06, publishing'
at() { grep -nxF "$1" "$T/calls.seen" | head -n 1 | cut -d: -f1; }
R=$(at 'now The new plan is recorded'); L=$(at 'list-write'); S=$(at "now The spec is sent to the team: pull request #$SPR")
A1=$(at "now $P1"); H1=$(at "tw-hand amend $N2 $N3"); A3=$(at "now $P3"); H3=$(at 'tw-hand publish S06')
for v in "R:$R" "L:$L" "S:$S" "A1:$A1" "H1:$H1" "A3:$A3" "H3:$H3"; do [ -n "${v#*:}" ] || { cp "$T/calls.seen" "$T/out"; fail "no ${v%%:*} line among the apply's calls (above)"; }; done
[ "$R" -lt "$L" ] && [ "$L" -lt "$S" ] && [ "$S" -lt "$A1" ] && [ "$A1" -lt "$H1" ] && [ "$H1" -lt "$A3" ] && [ "$A3" -lt "$H3" ] ||
  { cp "$T/calls.seen" "$T/out"; fail 'the plan recorded, the list, the spec sent, and each post'"'"'s words did not come in that order (above)'; }
[ "$(grep -c '^tw-hand ' "$T/calls.seen")" = 2 ] || { cp "$T/calls.seen" "$T/out"; fail 'the apply did not post the two amendments in one call and S06 alone'; }
# the words in the wait as tw-hand starts, and handed to it
sed -n "$((H1 + 1)),$((H1 + 3))p" "$T/calls.seen" > "$T/h1"; printf 'env \neach %s|%s\nwait %s\n' "$P1" "$P2" "$P1" | cmp -s - "$T/h1" || { cp "$T/h1" "$T/out"; fail "the amendments' call: VID_PROG_EACH is not \"$P1\" then \"$P2\", or the wait's now line not \"$P1\" (above)"; }
sed -n "$((H3 + 1)),$((H3 + 3))p" "$T/calls.seen" > "$T/h3"; printf 'env %s\neach \nwait %s\n' "$P3" "$P3" | cmp -s - "$T/h3" || { cp "$T/h3" "$T/out"; fail "S06's post: VID_PROG_NOW and the wait's now line are not \"$P3\" (above)"; }
# the list before the first post holds the new plan: S05 in team beta
[ -f "$SHIM_LOG.list" ] || fail 'no list was written before the first post'
command -v python3 > /dev/null 2>&1 && { python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
t = {x['name']: [c['id'] for r in x['releases'] for k in r['tracks'] for c in k['cards']] for x in d['teams']}
sys.exit(0 if 'S05' in t.get('beta', []) and 'S05' not in t.get('devagent', []) else 1)" "$SHIM_LOG.list" || { cp "$SHIM_LOG.list" "$T/out"; fail 'the list written before the first post does not hold the new plan (S05 in team beta)'; }; }
# a team's first lanes, named once; a team that had steps, never
grep -qxF 'team-first-lanes beta | the feeds' "$T/out" || fail 'no team-first-lanes line for beta, given its first step'
[ "$(grep -c '^team-first-lanes ' "$T/out")" = 1 ] || fail 'a team-first-lanes line names a team that had steps before'
# again <sed script> <commit message>: a row of S04's reworded, the read, the apply's own proposal; then the apply ($RC, $T/out),
# what it asked recorded in $T/calls.seen
again() { sed "$1" INVENTORY.md > "$T/inv" && cat "$T/inv" > INVENTORY.md; g commit -qam "$2"
  am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail "next.sh read or changes failed ($2)"; }
  sh "$T/ck/replan.sh" own > "$T/out" 2>&1 || fail "the apply's own proposal could not be made ($2)"
  : > "$SHIM_LOG"; RC=0; sh "$T/ck/replan.sh" apply --review "$T/none" --words "Yes, apply: $2" > "$T/out" 2>&1 || RC=$?; cp "$SHIM_LOG" "$T/calls.seen"; }
printf 'none\n' > "$T/none"
# the spec publish refused: the owed line names why, and nothing says it was sent
SHIM_SP_REFUSE='a made-up refusal, the folder held'; export SHIM_SP_REFUSE
again 's/survive the move unchanged/survive the move, unchanged/' 'ROW-009 reworded'; unset SHIM_SP_REFUSE
[ "$RC" = 3 ] || fail "the apply, its spec publish refused, exited $RC, not 3"
grep -q "^now The spec's publish is owed: spec-publish [0-9a-f]*: ViD github: a made-up refusal, the folder held\$" "$T/calls.seen" || { cp "$T/calls.seen" "$T/out"; fail 'no "The spec'"'"'s publish is owed" line naming why (above)'; }
! grep -q '^now The spec is sent' "$T/calls.seen" || { cp "$T/calls.seen" "$T/out"; fail 'a refused spec publish is said as sent (above)'; }
# no main on the code repository: spec-publish posts nothing and exits 0; nothing says the spec was sent
git --git-dir="$T/code.git" update-ref -d refs/heads/main && git --git-dir=.vid/code update-ref -d refs/heads/main || fail 'main could not be taken out'
again 's/are backed up daily, and/are backed up each day, and/' 'ROW-011 reworded'
grep -q 'the code repository has no main yet' "$T/out" || fail 'spec-publish did not meet a code repository without main: the scene is wrong'
! grep -q '^now The spec is sent' "$T/calls.seen" || { cp "$T/calls.seen" "$T/out"; fail 'the spec is said sent with no main, where spec-publish posted nothing (above)'; }
grep -q '^now The spec is not sent: the code repository has no main yet' "$T/calls.seen" || { cp "$T/calls.seen" "$T/out"; fail 'with no main, no line says the spec is not sent, in spec-publish'"'"'s words (above)'; }
echo 'replan-apply-progress: ok'
