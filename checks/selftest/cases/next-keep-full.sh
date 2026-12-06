#!/bin/sh
# Purpose: selftest case — --full, the day's age and what keeps nothing (BL2-2 R1, R2, R5, its case next-keep-full). On GitHub
# manual's toy after a switch, on the fake gh, inside calls (connect.sh start and end): next.sh pending keeps its result; a line
# planted in the kept result under its own key shows in a plain run (it is reused); after `next.sh full` the run works it out again,
# prints what it printed first, and the end's last line and the kept folder's `differed` name the part and its subject; planted
# again in an entry aged past 24 hours, a plain run works it out again and names it the same way; a copy of the checks with one
# script changed (another code key) reuses nothing; a copy whose impact helper fails keeps nothing, so a second run works it out
# again; a ticket whose amendment cannot be worked out (an open ticket the writer never published) keeps nothing of its due, so a
# second identical run works it out again; an untracked file that cannot be read, so the base cannot be worked out: a read entry
# says nothing on standard error, keeps nothing and prints what a run with keeping off prints; in GitHub auto nothing is kept.
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "next-keep-full: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t')
mn_project "$T/p"
N1=$(gh_issue 'Skeleton'); mn_ticket "$N1" S01 skeleton ROW-003 ROW-004 > "$T/t1"; gh_writing "$N1" "$T/t1" body 2; printf '%s S01\n' "$N1" > "$T/register"
mn_switch --applied "$AP" --words 'yes, ratify'; [ "$MN_RC" = 0 ] || { cp "$T/mo" "$T/out"; fail "the switch exited $MN_RC"; }
K=$(cd "$(git rev-parse --git-dir)" && pwd -P)/vid-cache; A=$(cat .vid/tw/applied)
CLAUDE_CODE_SESSION_ID=keep-full-case; export CLAUDE_CODE_SESSION_ID
start() { sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'connect.sh start failed'; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'; }
end() { sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || { cp "$T/end" "$T/out"; fail 'connect.sh end failed'; }; }
pend() { sh "${2:-$CHECKS}/next.sh" pending > "$T/$1" 2> "$T/out" || fail "next.sh pending failed ($1)"; }
# plant: a line planted in the one kept result of pending (its pending list), under its own key
plant() { ls -d "$K"/pending/*/*/done > "$T/kd" 2>/dev/null || :; [ "$(wc -l < "$T/kd" | tr -d ' ')" = 1 ] || { ls -R "$K" > "$T/out" 2>&1 || :; fail "$1: pending kept no one result"; }
  E=$(dirname "$(cat "$T/kd")"); [ -f "$E/f/pend" ] || fail "$1: the kept result holds no pending list"; printf 'pending\tadded\tROW-PLANTED\n' >> "$E/f/pend"; }
planted() { grep -q 'ROW-PLANTED' "$T/$1"; }
start; pend p0; planted p0 && fail 'the first run printed the planted line before it was planted'
plant 'the first run'
pend p1; planted p1 || { cp "$T/p1" "$T/out"; fail 'a plain run did not reuse the kept result (the planted line is not shown)'; }
# --full: worked out again, the first lines, the part named
sh "$CHECKS/next.sh" full > "$T/out" 2>&1 || fail 'next.sh full failed inside a call'
pend p2; planted p2 && { cp "$T/p2" "$T/out"; fail 'after --full the planted result was reused'; }
cmp -s "$T/p0" "$T/p2" || { diff "$T/p0" "$T/p2" > "$T/out" || :; fail 'after --full the lines differ from the first run'"'"'s (above)'; }
end; L=$(tail -n 1 "$T/end"); cp "$T/end" "$T/out"
case $L in "call: took "*"; 1 kept results differed: pending $A") ;; *) fail "the end's last line does not name the differing part and its subject: $L" ;; esac
grep -q "${TB}pending${TB}$A\$" "$K/differed" 2>/dev/null || { cp "$K/differed" "$T/out" 2>/dev/null || :; fail "the kept folder's differed does not name pending $A"; }
# a day old: worked out again, compared, named
start; pend p3; planted p3 && fail 'the part worked out under --full was not kept whole'
plant 'the --full run'; E=$(dirname "$(cat "$T/kd")"); echo $(( $(date +%s) - 90000 )) > "$E/at"
pend p4; planted p4 && { cp "$T/p4" "$T/out"; fail 'a kept result older than 24 hours was reused'; }
end; L=$(tail -n 1 "$T/end"); cp "$T/end" "$T/out"
case $L in *"kept results differed: pending $A") ;; *) fail "a day-old result that differed is not named in the last line: $L" ;; esac
# another code key: a changed script reuses nothing
start; plant 'the day-old run'; pend p5; planted p5 || fail 'the planted result was not reused before the code changed'
cp -R "$CHECKS" "$T/c2"; echo '# a change' >> "$T/c2/next.sh"
pend p6 "$T/c2"; planted p6 && { cp "$T/p6" "$T/out"; fail 'a changed script reused a kept result'; }
end; start
# a failed helper: nothing kept, so the next run works it out again
cp -R "$CHECKS" "$T/c3"; printf '#!/bin/sh\necho "the impact failed" >&2\nexit 1\n' > "$T/c3/inventory.sh"
for i in 1 2; do sh "$T/c3/next.sh" pending > "$T/out" 2>&1 && fail 'pending did not fail with its impact helper failing'; done
grep -q "^reused${TB}pending${TB}" "$K/call" && { cp "$K/call" "$T/out"; fail 'a part beneath a failed helper was reused'; }
[ "$(grep -c "^worked${TB}pending${TB}" "$K/call")" = 2 ] || { cp "$K/call" "$T/out"; fail 'the failed part was not worked out at each run'; }
# a ticket whose amendment cannot be worked out: open in the log, never published by the writer; its due is kept by no run
cp .vid/tw/log "$T/log0"; printf 'sync main=%s open=%s,99 at=2026-11-21T09:00:00Z\n' "$(git rev-parse HEAD)" "$N1" >> .vid/tw/log
for i in 1 2; do ( HERE=$CHECKS; . "$CHECKS/lib.sh"; keepstart; [ -n "${VIDK_BASE:-}" ] || exit 3; sh "$CHECKS/writer.sh" due ) > "$T/d$i" 2> "$T/out" || fail "writer.sh due beneath a read entry failed (run $i)"; done
[ "$(grep -c "^worked${TB}due${TB}99${TB}" "$K/call")" = 2 ] && ! grep -q "^reused${TB}due${TB}99${TB}" "$K/call" || { cp "$K/call" "$T/out"; fail 'the due of a ticket whose amendment failed was kept and reused (the note above)'; }
cmp -s "$T/d1" "$T/d2" || { diff "$T/d1" "$T/d2" > "$T/out" || :; fail 'the two runs of due differ (above)'; }
cat "$T/log0" > .vid/tw/log
# a base that cannot be worked out: nothing on standard error, nothing kept, the lines of a run with keeping off
printf 'a note no one may read\n' > locked.txt; chmod 000 locked.txt
wc -l < "$K/call" > "$T/c0"; find "$K" -name done | wc -l > "$T/k0"
sh "$CHECKS/next.sh" pending > "$T/p7" 2> "$T/e7" || { cp "$T/e7" "$T/out"; chmod 644 locked.txt; fail 'next.sh pending failed with a base that cannot be worked out'; }
wc -l < "$K/call" > "$T/c1"; find "$K" -name done | wc -l > "$T/k1"
VIDK_OFF=1 sh "$CHECKS/next.sh" pending > "$T/p8" 2> "$T/out" || { chmod 644 locked.txt; fail 'next.sh pending with keeping off failed'; }
chmod 644 locked.txt; rm -f locked.txt
[ ! -s "$T/e7" ] || { cp "$T/e7" "$T/out"; fail 'a base that cannot be worked out printed on standard error (above)'; }
cmp -s "$T/c0" "$T/c1" && cmp -s "$T/k0" "$T/k1" || { cp "$K/call" "$T/out"; fail 'a base that cannot be worked out kept or counted a part (the note above)'; }
cmp -s "$T/p7" "$T/p8" || { diff "$T/p7" "$T/p8" > "$T/out" || :; fail 'with a base that cannot be worked out the lines differ from a run with keeping off (above)'; }
end
# GitHub auto: nothing kept
printf 'setup-answered key=github-mode value="auto" words="the toy, auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup
rm -rf "$K"; sh "$CHECKS/next.sh" pending > "$T/out" 2>&1 || :; sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || :
[ ! -d "$K" ] || [ -z "$(ls -A "$K")" ] || { ls -R "$K" > "$T/out" 2>&1 || :; fail 'in GitHub auto something was kept'; }
echo 'next-keep-full: ok'
