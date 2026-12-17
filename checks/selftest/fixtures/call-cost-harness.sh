#!/bin/sh
# Purpose: selftest fixture — the call-cost harness (CALL-COST-DESIGN §10.2; part 1): ViD's own tool, run at a release's integration
# by hand, never by a case or a project. It runs the operations of §3.4 on a project of the real size, each twice on its own copy:
# once counted (fixtures/call-cost.sh's shims: G W X N D H) and once timed with nothing counting, and prints one table line an
# operation: `<operation> G W X N D H <local s> <s at GitHub>`, the last the local seconds plus G times the delay a GitHub call
# takes on the real project (1.15 s by the speed profile; --delay to change it).
# Usage: sh call-cost-harness.sh <checks measured> <work folder> [--gm big|<k>|from=<folder or .tar>] [--ga <k>] [--delay <s>] [--only gm|ga]
#   [--amend <from step> <to step>] [--drop <step>]: the amendment moves a row of the first step into the second (both open, one
#   stage); the two-test move drops two tests off the third's ticket (defaults: S17 S18 and S30 at the real size; S19 S20 and S29
#   from the speed work's project; the court's own at a size k)
#   <checks measured>: the checks/ whose operations are run (the base's, or a branch's); the generator and the counters are this
#   file's own folder's. --gm big (the default) generates GitHub manual's project at the real size (cc_size big); from=<…> takes a
#   project built before (a folder or a .tar of one holding proj/, t/ and register, as the GitHub manual speed work's test project
#   does), its old folder's path written over with the new one. --ga 10 (the default) is AC-4's 2,000-row GitHub auto project.
#   The table goes to <work folder>/table too; each copy's output under <work folder>/<copy>/.
set -u
FX=$(cd "$(dirname "$0")" && pwd); CC_MCHK=$(cd "${1:?usage: call-cost-harness.sh <checks> <work folder> …}" && pwd); WK=${2:?work folder}; shift 2
GM=big; GA=10; DL=1.15; ONLY=''; AF=''; AT=''; DS=''
while [ $# -gt 0 ]; do case $1 in --gm) GM=$2; shift 2 ;; --ga) GA=$2; shift 2 ;; --delay) DL=$2; shift 2 ;; --only) ONLY=$2; shift 2 ;; --amend) AF=$2; AT=$3; shift 3 ;; --drop) DS=$2; shift 2 ;; *) echo 'usage: see the header' >&2; exit 2 ;; esac; done
case $GM in big) : "${AF:=S17}" "${AT:=S18}" "${DS:=S30}" ;; from=*) : "${AF:=S19}" "${AT:=S20}" "${DS:=S29}" ;; *) : "${AF:=$(printf 'S%02d' $((GM + 1)))}" "${AT:=$(printf 'S%02d' $((GM + 2)))}" "${DS:=$(printf 'S%02d' $((GM + 2)))}" ;; esac
mkdir -p "$WK"; WK=$(cd "$WK" && pwd); TB=$WK/table; : > "$TB"
FXC=$(cd "$FX/../.." && pwd)   # the checks/ this harness belongs to: the generator's
echo "call-cost harness: measuring $CC_MCHK; load $(uptime | sed 's/.*averages*: *//')" | tee -a "$TB"
# gm_proj <dir>: the GitHub manual project in <dir> (proj/, t/, t/cc-reg), generated or taken
gm_proj() { mkdir -p "$1"; case $GM in
    from=*) S=${GM#from=}; if [ -d "$S" ]; then cp -R "$S/." "$1/"; else tar -xf "$S" -C "$1"; [ ! -d "$1/big38" ] || { mv "$1/big38/"* "$1/"; rmdir "$1/big38"; }; fi
      O=$(sed -n 's/.*FAKEGH=\([^;]*\)\/t\/gh.*/\1/p' "$1/env.sh" | head -n 1); [ -z "$O" ] || grep -rIl -F "$O" "$1" 2>/dev/null | while IFS= read -r f; do sed "s#$O#$1#g" "$f" > "$f.x" && cat "$f.x" > "$f" && rm "$f.x"; done
      for i in "$1"/t/gh/issues/*; do [ -f "$i/updated" ] || echo 2026-12-01T00:00:00Z > "$i/updated"; done; cp "$1/register" "$1/t/cc-reg" ;;
    *) ( T=$1/t; HOME=$1/home; mkdir -p "$T" "$HOME"; GIT_CONFIG_GLOBAL=/dev/null; CHECKS=$FXC; export T HOME GIT_CONFIG_GLOBAL CHECKS
         . "$FX/call-cost.sh"; cc_size "$GM"; cc_gen "$1/proj" ) || return 1 ;; esac; }
# gm_run <copy> <count|time>: the sequence on one copy (the warm call first, so the measured call finds checks/ current)
gm_run() ( D=$1; T=$D/t; HOME=$D/home; mkdir -p "$HOME"; GIT_CONFIG_GLOBAL=/dev/null; export T HOME GIT_CONFIG_GLOBAL; CHECKS=$FXC; export CHECKS
  CLAUDE_CODE_SESSION_ID=$(sed -n 's/.*CLAUDE_CODE_SESSION_ID=\([^;]*\).*/\1/p' "$D/env.sh" 2>/dev/null | head -n 1); CLAUDE_CODE_SESSION_ID=${CLAUDE_CODE_SESSION_ID:-call-cost}; export CLAUDE_CODE_SESSION_ID
  . "$FX/call-cost.sh"; PATH="$T/bin:$PATH"; FAKEGH=$T/gh; export PATH FAKEGH; cd "$D/proj" || exit 1; cc_shims "$D/shims"; CHECKS=$CC_MCHK
  [ "$2" = count ] || { CC_NOCOUNT=1; export CC_NOCOUNT; }; CC_TABLE=$D/lines; export CC_TABLE; : > "$CC_TABLE"
  CC_TABLE=/dev/null cc_call warm > /dev/null; cc_run gm-refresh sh "$CHECKS/refresh.sh" --check > /dev/null; cc_call gm-call > /dev/null
  # one amendment: a row of step AF moved into AT (both open, of one stage); the team drops two tests off step DS's ticket
  a=$AF; b=$AT; cc_amend "$a" "$b" || exit 1; CC_TABLE=/dev/null cc_call listing > /dev/null
  n=$(cc_tn "$a"); cc_call gm-amend amend "#$n" "Yes, amend #$n" > /dev/null; grep -h '^done\|^again\|^refused\|^not done' "$T/cc-call/show.out" | cut -c1-160 > "$D/amend.said"
  m=$(cc_tn "$DS"); cc_drop2 "$m"; set -- $CC_DROP
  CC_TABLE=/dev/null cc_call listing > /dev/null
  cc_call gm-twomove team-change "#$m" "$1" yes "Yes, move them" -- team-change "#$m" "$2" yes "Yes, move them" > /dev/null
  grep -h '^done\|^again\|^refused\|^not done\|^first' "$T/cc-call/show.out" | cut -c1-160 > "$D/twomove.said"
  cc_own gm-own > /dev/null; cut -c1-160 "$T/cc.out" > "$D/own.said" )
# ga_run <copy> <count|time>: AC-4's project generated and the round's operations
ga_run() ( D=$1; T=$D/t; HOME=$D/home; mkdir -p "$T" "$HOME"; GIT_CONFIG_GLOBAL=/dev/null; export T HOME GIT_CONFIG_GLOBAL; CHECKS=$FXC; export CHECKS; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || :
  fail() { echo "harness: $*" >&2; exit 1; }; . "$FX/call-cost.sh"; cc_ga "$GA" || exit 1; cc_shims "$D/shims"; CHECKS=$CC_MCHK
  [ "$2" = count ] || { CC_NOCOUNT=1; export CC_NOCOUNT; }; CC_TABLE=$D/lines; export CC_TABLE; : > "$CC_TABLE"; cc_round ga > /dev/null )
# join <count lines> <time lines>: the table
join_() { awk -v dl="$DL" 'NR == FNR { for (i = 2; i <= NF; i++) { split($i, b, "="); if (b[1] == "s") S[$1] = b[2] } next }
    { o = $1; for (i = 2; i <= NF; i++) { split($i, b, "="); V[b[1]] = b[2] } s = (o in S) ? S[o] : 0
      printf "%-28s G=%-5s W=%-4s X=%-5s N=%-7s D=%-5s H=%-3s %8.1fs %8.1fs at GitHub%s\n", o, V["G"], V["W"], V["X"], V["N"], V["D"], V["H"], s, s + V["G"] * dl, (V["rc"] + 0 ? " rc=" V["rc"] : "") }' "$2" "$1"; }
if [ "$ONLY" != ga ]; then
  gm_proj "$WK/gm0" || { echo 'harness: the GitHub manual project could not be made' >&2; exit 1; }
  rm -rf "$WK/gm-count" "$WK/gm-time"; cp -R "$WK/gm0" "$WK/gm-count"; cp -R "$WK/gm0" "$WK/gm-time"
  for c in gm-count gm-time; do grep -rIl -F "$WK/gm0" "$WK/$c" 2>/dev/null | while IFS= read -r f; do sed "s#$WK/gm0#$WK/$c#g" "$f" > "$f.x" && cat "$f.x" > "$f" && rm "$f.x"; done; done
  gm_run "$WK/gm-count" count; gm_run "$WK/gm-time" time
  join_ "$WK/gm-count/lines" "$WK/gm-time/lines" | tee -a "$TB"; echo "  amendment: $(cat "$WK/gm-count/amend.said" 2>/dev/null)" | tee -a "$TB"; echo "  two-test move: $(paste -sd ';' "$WK/gm-count/twomove.said" 2>/dev/null)" | tee -a "$TB"; echo "  own work, nothing owed: $(paste -sd ';' "$WK/gm-count/own.said" 2>/dev/null)" | tee -a "$TB"
fi
if [ "$ONLY" != gm ]; then
  rm -rf "$WK/ga-count" "$WK/ga-time"; ga_run "$WK/ga-count" count; ga_run "$WK/ga-time" time
  join_ "$WK/ga-count/lines" "$WK/ga-time/lines" | tee -a "$TB"
fi
echo "call-cost harness: done; load $(uptime | sed 's/.*averages*: *//')" | tee -a "$TB"
