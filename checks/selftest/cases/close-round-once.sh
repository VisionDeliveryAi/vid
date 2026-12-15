#!/bin/sh
# Purpose: selftest case — the round's closes in one close.sh process and the per-row close loops in one pass (CALL-COST-DESIGN K15, K16,
# §8.2 "Closes owed and decided", "Per-row close loops", "Merges seen"; §3.3 C2; call-cost part 8). On GitHub auto's grown toy
# (fixtures/call-cost.sh cc_ga) at two sizes, the second twice the first's steps, rows, merges and landed lines: round.sh step starts
# close.sh once for its closes, `close.sh round`, and never owed, out or decide by themselves; then, with stage 1's candidate named at
# main (its rows every merged step's, asked before every landing) and each merged step's close ask holding its rows acted, the process
# starts of close.sh owned (every acted row), held 1 (bheld: every landed row), conds 1 (cconds) and endconds (every planned row) are
# counted (the call-cost shims): owned and held the same at both sizes; conds and endconds grow by less than one start for every
# four rows added (their per-step loops alone), where a process a row and more ran before; endconds's exit 1 (conditions not met) is its
# answer, not a failure. The counts are printed. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/call-cost.sh — the toy, the shims and cc_run
set -eu
TOP=$(mktemp -d); trap 'rm -rf "$TOP"' EXIT
fail() { echo "close-round-once: $*" >&2; exit 1; }
size() ( T=$TOP/k$1; HOME=$T/home; mkdir -p "$T" "$HOME"; GIT_CONFIG_GLOBAL=/dev/null; export T HOME GIT_CONFIG_GLOBAL; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || :
  . "$CHECKS/selftest/fixtures/call-cost.sh"; cc_ga "$1" || exit 1; cc_shims "$T/shims"
  # round.sh step: its close.sh starts, by entry
  cc_run step sh "$CHECKS/round.sh" step > /dev/null; [ "$CC_RC" = 0 ] || { echo "round.sh step failed ($CC_RC): $(tail -n 3 "$T/cc.out" "$T/cc.err")" >&2; exit 1; }
  awk -F'\t' '$1 == "x" && $2 == "close.sh" { print $3 }' "$T/cc.log" | sort | uniq -c | awk '{ print "step close.sh " $2 " " $1 }' > "$TOP/s$1"
  # stage 1's candidate at main, asked before every landing, its rows every merged step's; each merged step's close ask, its rows acted
  X=$(git --git-dir="$T/code.git" rev-parse main); K=.vid/decide/stage/1/1; mkdir -p "$K"; echo "$X" > "$K/commit"; : > "$K/named"
  R=$(cut -d' ' -f1 .vid/decide/landed | sort -u); printf 'issue\t9999\ncommit\t%s\nasked\t2026-11-01T00:00:00Z\nchunk\tp1c1\talpha\t%s\n' "$X" "$(echo $R)" > "$K/ask"; for r in $R; do echo "$r 30"; done > "$K/rows"
  awk '$1 == "published" { s = ""; r = ""; for (i = 3; i <= NF; i++) if ($i ~ /^step=S1[0-9][0-9]$/) s = substr($i, 6); else if ($i ~ /^rows=/) r = substr($i, 6) } s != "" { print s, r }' .vid/tw/log | while read -r s r; do
    mkdir -p ".vid/decide/close/$s/1"; printf 'issue\t1\ncommit\t%s\nasked\t2026-11-01T00:00:00Z\n' "$X" > ".vid/decide/close/$s/1/ask"; : > ".vid/decide/close/$s/1/fixes"
    echo "$r" | tr , '\n' | awk '{ print $0 "\tred" }' > ".vid/decide/close/$s/1/acted"; done
  for r in $R; do echo "row $r accepted | stand-in: the self-test"; done >> .vid/tw/handed   # every landed row settled, so bheld reads them all
  for op in owned 'held 1' 'conds 1' endconds; do cc_run "$(echo "$op" | tr ' ' -)" sh "$CHECKS/close.sh" $op; done | awk -v n="$(echo $R | wc -w | tr -d ' ')" -v a="$(cat .vid/decide/close/*/1/acted | wc -l | tr -d ' ')" -v p="$(sh "$CHECKS/plan.sh" parse 2>/dev/null | awk -F'\t' '$1 == "row"' | wc -l | tr -d ' ')" '{ print $0, "landed=" n, "acted=" a, "planned=" p }' > "$TOP/c$1" )
size 1 || fail 'size 1 could not be generated or run'
size 2 || fail 'size 2 could not be generated or run'
cat "$TOP/s1" "$TOP/s2"; echo '--- size 1'; cat "$TOP/c1"; echo '--- size 2'; cat "$TOP/c2"
for k in 1 2; do grep -qx 'step close.sh round 1' "$TOP/s$k" || fail "round.sh step at size $k did not start close.sh round once: $(tr '\n' ';' < "$TOP/s$k")"
  ! grep -E '^step close.sh (owed|out|decide|round) ' "$TOP/s$k" | grep -v '^step close.sh round 1$' | grep -q . || fail "round.sh step at size $k started close.sh for its closes more than once: $(tr '\n' ';' < "$TOP/s$k")"; done
v() { awk -v o="$1" -v u="$2" '$1 == o { for (i = 2; i <= NF; i++) { split($i, b, "="); if (b[1] == u) print b[2] } }' "$TOP/c$3"; }
for o in owned held-1 conds-1; do [ "$(v "$o" rc 1)" = 0 ] && [ "$(v "$o" rc 2)" = 0 ] || fail "close.sh $o failed"; done
for k in 1 2; do case $(v endconds rc $k) in 0|1) ;; *) fail "close.sh endconds failed at size $k" ;; esac; done   # 1: conditions not met yet
for o in owned held-1; do [ "$(v "$o" N 1)" = "$(v "$o" N 2)" ] || fail "close.sh $o's process starts grew with the rows: $(v "$o" N 1) at size 1, $(v "$o" N 2) at size 2"; done
[ "$(v owned acted 2)" -gt "$(v owned acted 1)" ] && [ "$(v held-1 landed 2)" -gt "$(v held-1 landed 1)" ] || fail 'the second size added no acted or landed rows'
d=$(( $(v conds-1 N 2) - $(v conds-1 N 1) )); a=$(( $(v conds-1 planned 2) - $(v conds-1 planned 1) )); [ $((d * 4)) -lt "$a" ] || fail "close.sh conds 1 grew by $d process starts for $a rows added"
d=$(( $(v endconds N 2) - $(v endconds N 1) )); [ $((d * 4)) -lt "$a" ] || fail "close.sh endconds grew by $d process starts for $a rows added"
echo 'close-round-once: ok'
