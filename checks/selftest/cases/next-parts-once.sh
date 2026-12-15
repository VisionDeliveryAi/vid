#!/bin/sh
# Purpose: selftest case — the call's derived parts, once between writes (call-cost design §4.3, K13, K18, K20; part 6). On the
# re-plan toy (fixtures/manual.sh's mn_replan_toy: pending changes, open tickets, a proposal due), on the fake gh, one /vid next
# call as the skill runs it: connect.sh start, next.sh read, vid-triggers' run (next.sh triggers --short), next-move.sh call (its
# own next.sh triggers, replan.sh ready beneath both, and the raise), the list made as the sort makes it (the project's next-page.sh write, the copy team-plan runs),
# connect.sh end (its team-plan). In the call's log (the call's folder's plog, taken at the lock's free) each part is worked out at
# most once between two drops, whichever run asks for it: the lines, what the writer owes (due), pending, arows, the changes, the
# planner's tables and the warnings among them, each there; next-move.sh call's run reuses vid-triggers' lines;
# the raise in the call makes no list, the sort's list is the one team-plan writes (reused, made once). The lines equal a run with
# the parts off (VIDD_OFF, VIDM_OFF) from the same records. With no call running nothing is kept. Then replan.sh ready and
# plan.sh warnings S04, each run twice alone within a call: the second run reuses and prints what the first printed. A call that
# starts after another reuses nothing of it. Env: CHECKS.
# selftest-limit: 1800 s
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER VIDD_OFF VIDM_OFF 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-parts-once: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mn_replan_toy "$T/toy" || { cp "$T/mr" "$T/out"; fail 'the re-plan toy could not be made'; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
CLAUDE_CODE_SESSION_ID=parts-once-case; export CLAUDE_CODE_SESSION_ID
P=$(git rev-parse --absolute-git-dir)/vid-call
# wrap: the project's github.sh wrapped (after the start's refresh), so its save first keeps the call's log as it stands (team-plan
# done, the folder set aside only at the lock's free); unwrap puts it back
wrap() { [ -f checks/github.sh ] || fail 'the start left no checks/github.sh in the project'; mv checks/github.sh checks/github.real.sh
  printf '[ "${1:-}" != state-save ] || cp "%s/plog" "%s/plog" 2>/dev/null || :\nexec sh "$(dirname "$0")/github.real.sh" "$@"\n' "$P" "$T" > checks/github.sh; }
unwrap() { mv checks/github.real.sh checks/github.sh; }
# once: in the call's log, no part worked out twice for one subject between two drops
once() { awk '$1 == "dropped" { delete W; next } $1 == "worked" { k = $0; if (k in W) print "twice: " k; W[k] = 1 }' "$T/plog" > "$T/out"
  [ ! -s "$T/out" ] || { cat "$T/plog" >> "$T/out"; fail "$1: a part was worked out twice between two writes (above, then the log)"; }; }
sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed'; wrap
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
cp -R .vid "$T/v1"
sh "$CHECKS/next.sh" triggers --short > "$T/tr" 2> "$T/out" || fail 'next.sh triggers --short failed'
RC=0; sh "$CHECKS/next-move.sh" call > "$T/mv" 2>&1 || RC=$?; [ "$RC" = 0 ] || { cp "$T/mv" "$T/out"; fail "next-move.sh call exited $RC"; }
grep -q '^worked list' "$P/plog" && { cp "$P/plog" "$T/out"; fail 'the raise made the list inside the call (the log above)'; }
grep -q '^move	planning-analysis	' "$T/tr" || { cp "$T/tr" "$T/out"; fail 'the toy has no proposal due (no planning-analysis listed)'; }
sh checks/next-page.sh write > "$T/out" 2>&1 || fail 'the list could not be made (next-page.sh write)'
sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || { cp "$T/end" "$T/out"; fail 'connect.sh end failed'; }; unwrap
[ -s "$T/plog" ] || fail 'the call kept no log (no part kept in the call)'
once 'the call'
for p in lines due pending arows changes planner warnings ready; do grep -q "^worked $p " "$T/plog" || { cp "$T/plog" "$T/out"; fail "the part $p was not worked out in the call (the log above)"; }; done
grep -q '^reused lines ' "$T/plog" || { cp "$T/plog" "$T/out"; fail "next-move.sh call's run did not reuse the lines of vid-triggers' run (the log above)"; }
[ "$(grep -c '^worked list' "$T/plog")" = 1 ] && grep -q '^reused list' "$T/plog" || { cp "$T/plog" "$T/out"; fail 'the list was not made once and reused at team-plan (the log above)'; }
# the lines with the parts off, from the records as the read left them
rm -rf .vid; cp -R "$T/v1" .vid
( VIDD_OFF=1; VIDM_OFF=1; export VIDD_OFF VIDM_OFF; sh "$CHECKS/next.sh" triggers --short ) > "$T/tr0" 2> "$T/out" || fail 'next.sh triggers with the parts off failed'
cmp -s "$T/tr" "$T/tr0" || { diff "$T/tr0" "$T/tr" > "$T/out" || :; fail 'the lines with the parts on differ from the parts off (above, < off)'; }
# no call: nothing kept
sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || fail 'next.sh triggers with no call failed'
[ ! -e "$P" ] || { ls -R "$P" > "$T/out"; fail 'next.sh triggers with no call running kept parts (above)'; }
# the read entries on their own, run twice in a call: the second reuses, the same lines
sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed (the second call)'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed (the second call)'
twice() { _w=$1; _p=$2; shift 2; "$@" > "$T/w1" 2> "$T/out" || fail "$_w failed (first run)"; _m=$(( $(wc -l < "$P/plog") + 1 ))
  "$@" > "$T/w2" 2> "$T/out" || fail "$_w failed (second run)"
  sed -n "$_m,\$p" "$P/plog" | grep -q "^reused $_p" || { cp "$P/plog" "$T/out"; fail "$_w run alone a second time did not reuse its part (the log above)"; }
  sed -n "$_m,\$p" "$P/plog" | grep -q '^worked' && { cp "$P/plog" "$T/out"; fail "$_w run alone a second time worked a part out again (the log above)"; }
  cmp -s "$T/w1" "$T/w2" || { diff "$T/w1" "$T/w2" > "$T/out" || :; fail "$_w: the second run printed otherwise (above)"; }; }
grep -q '^reused' "$P/plog" 2>/dev/null && { cp "$P/plog" "$T/out"; fail 'the second call reused a part of the call before (the log above)'; }
twice 'replan.sh ready' ready sh "$CHECKS/replan.sh" ready
twice 'plan.sh warnings S04' planner sh "$CHECKS/plan.sh" warnings S04
twice 'writer.sh due' due sh "$CHECKS/writer.sh" due
sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail 'connect.sh end failed (the second call)'
echo 'next-parts-once: ok'
