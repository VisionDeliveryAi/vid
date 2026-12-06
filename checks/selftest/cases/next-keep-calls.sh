#!/bin/sh
# Purpose: selftest case — two calls in a row (BL2-2 R3, its case next-keep-calls). On the re-plan toy (fixtures/manual.sh's
# mn_replan_toy: pending changes, #N2 and #N3 open, a proposal due), on the fake gh, a /vid next call as the skill runs it
# (connect.sh start, next.sh read, next.sh triggers --short, next-move.sh call with replan.sh ready beneath, connect.sh end), whose
# raise adds a question to RUN-STATE.md; then one comment added to #N3 on GitHub and nothing else, and the same call again: every
# part worked out is #N3's (its subject the ticket), whichever entry asks for it, but the lines, and the rest are reused. In each
# call the lines are worked out once for one key, and next-move.sh call's run reuses vid-triggers'. Then a run of next.sh triggers
# with no call's note keeps no lines. Then replan.sh ready and plan.sh warnings S04, each run twice alone (no base passed down)
# within a call's note: the second run reuses the planner's tables, and prints what the first printed. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-keep-calls: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
mn_replan_toy "$T/toy" || { cp "$T/mr" "$T/out"; fail 'the re-plan toy could not be made'; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
CLAUDE_CODE_SESSION_ID=keep-calls-case; export CLAUDE_CODE_SESSION_ID
K=$(cd "$(git rev-parse --git-dir)" && pwd -P)/vid-cache
# stamp: every issue, pull request and comment on the fake given a time of its own where it has none, as GitHub gives each one
# (the fake's default is the time it is read, which would change the read at every call)
stamp() { for _d in "$FAKEGH"/issues/* "$FAKEGH"/prs/*; do [ -d "$_d" ] || continue; [ -f "$_d/updated" ] || echo 2026-11-20T09:00:00Z > "$_d/updated"
    for _c in $(ls "$_d/comments" 2>/dev/null); do mkdir -p "$_d/cat"; [ -f "$_d/cat/$_c" ] || echo 2026-11-20T09:00:00Z > "$_d/cat/$_c"; done; done; }
call() { stamp; sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail "call $1: connect.sh start failed"
  sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "call $1: next.sh read failed"
  sh "$CHECKS/next.sh" triggers --short > "$T/tr$1" 2> "$T/out" || fail "call $1: next.sh triggers --short failed"
  sh "$CHECKS/next-move.sh" call > "$T/mv$1" 2>&1 || :
  sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail "call $1: connect.sh end failed"
  [ -f "$K/call.last" ] || fail "call $1: nothing was counted (no note in the kept folder)"; cp "$K/call.last" "$T/n$1"; }
# qs: RUN-STATE.md's questions, its questions: line and its Open product questions section
qs() { awk '/^## / { q = ($0 ~ /^## Open product questions/) } q || /^questions:/' .vid/RUN-STATE.md 2>/dev/null; }
# once <n>: in call n's note, the lines worked out at most once for one key, and reused at least once (next-move.sh call's run)
once() { awk -F'\t' '$1 == "worked" && $2 == "lines" { print $4 }' "$T/n$1" | sort | uniq -d > "$T/out"
  [ ! -s "$T/out" ] || fail "call $1: the lines were worked out more than once for one key (keys above)"
  grep -q "^reused${TB}lines${TB}" "$T/n$1" || { cp "$T/n$1" "$T/out"; fail "call $1: next-move.sh call's run did not reuse the lines of vid-triggers' run (the note above)"; }; }
qs > "$T/q0"; call 1
qs > "$T/q1"; ! cmp -s "$T/q0" "$T/q1" || { cp "$T/mv1" "$T/out"; fail "the first call's raise added no question to RUN-STATE.md, so the case shows nothing (its move listing above)"; }
# one comment on #N3, its time its own
C=$FAKEGH/issues/$MN_N3; mkdir -p "$C/comments" "$C/cat"; k=$(( $(ls "$C/comments" | grep -c . || true) + 1 ))
printf 'A note from the team on the digest day.\n' > "$C/comments/$k"; printf '2026-11-21T09:00:00Z\n' > "$C/cat/$k"; printf '2026-11-21T09:00:00Z\n' > "$C/updated"
call 2
grep -q "^reused${TB}" "$T/n2" || { cp "$T/n2" "$T/out"; fail 'the call after the comment reused nothing'; }
awk -F'\t' -v n="$MN_N3" '$1 == "worked" && $2 != "lines" && $3 != n { print $2 " " $3 }' "$T/n2" | sort -u > "$T/out"
[ ! -s "$T/out" ] || fail "in the call after the comment parts not of #$MN_N3 were worked out again (above)"
once 1; once 2
# no call's note: next.sh triggers keeps no lines
rm -rf "$K/lines"; sh "$CHECKS/next.sh" triggers > "$T/tr" 2> "$T/out" || fail 'next.sh triggers with no call failed'
[ -z "$(ls "$K/lines" 2>/dev/null)" ] || { ls -R "$K/lines" > "$T/out"; fail 'next.sh triggers with no call kept lines (above)'; }
# the read entries on their own: replan.sh ready and plan.sh warnings, each run twice within a call's note
kc() { sh -c 'HERE=$CHECKS; . "$CHECKS/lib.sh"; kcall "$1"' x "$1" > /dev/null 2>&1 || :; }
# twice <what> <command…>: the command run twice; the second reuses a planner table and prints what the first printed
twice() { _w=$1; shift; "$@" > "$T/w1" 2> "$T/out" || fail "$_w failed (first run)"; _m=$(( $(wc -l < "$K/call") + 1 ))
  "$@" > "$T/w2" 2> "$T/out" || fail "$_w failed (second run)"
  sed -n "$_m,\$p" "$K/call" | grep -q "^reused${TB}planner${TB}" || { cp "$K/call" "$T/out"; fail "$_w run alone a second time reused no planner table (the note above)"; }
  cmp -s "$T/w1" "$T/w2" || { diff "$T/w1" "$T/w2" > "$T/out" || :; fail "$_w: the second run printed otherwise (above)"; }; }
kc start
twice 'replan.sh ready' sh "$CHECKS/replan.sh" ready
twice 'plan.sh warnings S04' sh "$CHECKS/plan.sh" warnings S04
kc end
echo 'next-keep-calls: ok'
