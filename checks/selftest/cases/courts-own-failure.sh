#!/bin/sh
# Purpose: selftest case — a check whose own script breaks never answers as if it passed (P9-3). macOS's sh ends a `set -e` script with an
# EXIT trap with status 0 when a syntax error or a variable never set ends it. (1) The files are found, not listed: each script of checks/,
# checks/hooks/, checks/lib/ and devagent/ with a `set -e` line and an EXIT trap holds the guard in every such trap (its status and last
# command read first, 0 without `exit` refused as 2) and ends in `exit`, stages.sh by its own fin and norun (stages-own-failure); a planted
# script with none, or one falling off its end, is named. (2) `decide merged`, `prd-apply`, `design-delta merge`, `results read`, `planner
# ratified` and check, `writer gate` and the commit hook, each broken after its trap by a stray quote, a variable never set and
# conflict markers: not 0, and said (planner.sh check on stdout too); unbroken, as before, none of it said. (3) In /vid run's stage a plan
# change is refused in planner.sh's words while planner.sh is broken, ending 2, or 1 with no line, the recorded hash unchanged and the
# decision kept as refused. Env: CHECKS.
# selftest-reads: the whole tree — every script of checks/, its hooks and devagent/
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "courts-own-failure: $*" >&2; sed 's/^/    /' "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
: > "$T/out"; : > "$T/err"; NR='could not run: its own script failed (the error above)'
# (1) ruled <file>: what the file lacks, a line each; nothing for a script with no `set -e` line or no EXIT trap
ruled() { awk -v F="$1" '/^[ \t]*#/ || /^[ \t]*$/ { next } { last = $0 }
    /^[ \t]*set -[a-z]*e/ { e = 1 }
    /(^|[^a-zA-Z0-9_-])trap .*[^a-zA-Z0-9_]EXIT([^a-zA-Z0-9_]|$)/ && !/trap - / { t++
      if (!index($0, "trap \047_x=$? _c=${BASH_COMMAND-exit}; ") || !index($0, "case \"$_x:$_c\" in 0:exit*|[1-9]*) ;; *) ") || !index($0, "could not run: its own script failed (the error above)\" >&2; ") || $0 !~ /(exit 2|rc=2) ;; esac[;\047]/) bad = bad F ":" FNR ": an EXIT trap with no guard\n" }
    END { if (!e || !t) exit; printf "%s", bad; if (last !~ /(^|[;{ \t])exit( [^;]*)?$/) print F ": its last line is no exit: " substr(last, 1, 80) }' "$1"; }
found() { find "$@" -type f \( -name '*.sh' -o -path '*/hooks/*' \) 2>/dev/null | sort; }
set -- "$CHECKS"/*.sh "$CHECKS/hooks"; for d in "$CHECKS/lib" "$CHECKS/../devagent"; do [ ! -d "$d" ] || set -- "$@" "$d"; done
n=0; for f in $(found "$@"); do case $f in */checks/stages.sh) grep -q '^FIN=.*fin() { FIN=1; exit 0; }$' "$f" && [ "$(tail -n 1 "$f")" = fin ] || fail 'stages.sh lost its own fin'; continue ;; esac
  ruled "$f" >> "$T/out"; ! grep -q '^[^#]*trap ..*_c=${BASH_COMMAND-exit}' "$f" || n=$((n + 1)); done
[ ! -s "$T/out" ] || fail 'a script with set -e and an EXIT trap that can answer 0 when it breaks:'
[ "$n" -ge 25 ] || fail "only $n guarded scripts found"
printf 'set -eu\nT=1; trap \047rm -f x\047 EXIT\nexit 0\n' > "$T/p1.sh"; grep "^trap\|; trap" "$CHECKS/writer.sh" | head -n 1 | { echo 'set -eu'; cat; echo 'echo done'; } > "$T/p2.sh"
[ "$(ruled "$T/p1.sh" | grep -c 'with no guard')" = 1 ] && [ "$(ruled "$T/p1.sh" | grep -c .)" = 1 ] && [ "$(ruled "$T/p2.sh")" = "$T/p2.sh: its last line is no exit: echo done" ] || fail 'a planted script without the guard, or without its last exit, is not named'
# (2) a copy of checks/, one script of it broken at a time, right after its first EXIT trap
K=$T/ck; mkdir "$K"; cp "$CHECKS"/*.sh "$K/"; for d in lib hooks; do [ ! -d "$CHECKS/$d" ] || cp -R "$CHECKS/$d" "$K/"; done; for f in records-version lawfiles; do [ ! -f "$CHECKS/$f" ] || cp "$CHECKS/$f" "$K/"; done
printf ": a stray quote, don't\n" > "$T/b-quote"; printf ': "$NEVER_SET"\n' > "$T/b-unset"; printf '<<<<<<< HEAD\n:\n=======\n:\n>>>>>>> theirs\n' > "$T/b-markers"; printf '_z=$(echo "$NEVER_SET")\n' > "$T/b-sub"
brk() { awk -v B="$T/b-$2" '{ print } !n && /^[^#]*trap .*EXIT/ { while ((getline l < B) > 0) print l; n++ } END { exit n != 1 }' "$CHECKS/$1" > "$K/$1" || fail "$1 holds no EXIT trap"; }
mend() { cat "$CHECKS/$1" > "$K/$1"; }
# tries <script> <name in its line> <command>…: unbroken, 0 and nothing said; broken each way, not 0 and said
tries() { _s=$1; _n=$2; shift 2; go "$@"; [ "$RC" = 0 ] && ! grep -q 'could not run: its own' "$T/out" "$T/err" || fail "unbroken, \`$*\` exited $RC, or says it could not run"
  for w in quote unset markers; do brk "$_s" $w; go "$@"; [ "$RC" != 0 ] || fail "$_s broken ($w): \`$*\` answered 0"
    grep -qxF "$_n: $NR" "$T/err" || fail "$_s broken ($w): \`$*\` does not say it could not run"; done; mend "$_s"; }
go() { RC=0; "$@" > "$T/out" 2> "$T/err" < /dev/null || RC=$?; }
# the sitting's writer and the design delta
mkdir "$T/a"; cd "$T/a"; cp "$CHECKS/selftest/fixtures/prd-094-good.md" PRD.md; sed '/^- .* — final — /d' PRD.md > P && mv P PRD.md; cp PRD.md "$T/prd0"; printf 'field REQ-006 phase later\n' > ed.txt
papply() { cp "$T/prd0" PRD.md; sh "$K/prd-apply.sh" PRD.md ed.txt --date 2026-08-28; }; tries prd-apply.sh prd-apply.sh papply
mkdir "$T/d"; cd "$T/d"; . "$CHECKS/selftest/fixtures/design-delta.sh"; dd_ratified; dd_delta questions
dmerge() { git checkout -q -- . && git clean -qfd design && sh "$K/design-delta.sh" merge "$DD"; }; tries design-delta.sh design-delta.sh dmerge
# the results read, and a merge recorded
cd "$T"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; rr_hold > "$T/out" 2>&1 || fail 'the results toy could not be made'; rr_good
tries results.sh results.sh sh "$K/results.sh" read --ticket 3 --pr 4 --head "$RR_H"
go sh "$K/results.sh" read --ticket 3 --pr 4 --head "$RR_H"; go sh "$K/decide.sh" decide --ticket 3 --pr 4 --head "$RR_H"; [ "$RC" = 0 ] || fail "the toy's decision exited $RC"
tries decide.sh decide.sh sh "$K/decide.sh" merged --pr 4
# the planner and the writer's gate
cd "$T"; mkdir "$T/w0"; T1=$T; T=$T/w0; . "$CHECKS/selftest/fixtures/tw-toy.sh"; tw_toy "$T/toy" > "$T1/out" 2>&1 || { T=$T1; fail 'the ticket toy could not be made'; }; T=$T1
tries planner.sh planner.sh sh "$K/planner.sh" ratified; tries planner.sh planner.sh sh "$K/planner.sh" check; tries writer.sh writer.sh sh "$K/writer.sh" gate
brk planner.sh unset; go sh "$K/planner.sh" check; grep -qxF "planner.sh: $NR" "$T/out" || fail 'planner.sh check, broken, says nothing on stdout, where its readers look'
# (3) a plan change in the run, the planner broken; then mended, taken
echo 'stage name=run state=start session=S1 records=29 at=2026-11-03T10:00:00Z' >> .vid/metrics-events
hashes() { grep -c '^plan-change ' .vid/metrics-events; }; pt_rs 's/name: synonym-aware search/name: search by other names/'; h=$(hashes)
ch() { go sh "$K/plan.sh" change other 'S05 renamed' --trigger discovered-dependency --evidence step:S05 --expect 'the same rows'; }
for w in unset sub; do brk planner.sh $w; ch; [ "$RC" = 1 ] && grep -q '^ViD plan: refused — planner.sh check could not read the plan (.*); the plan keeps its recorded hash' "$T/err" || fail "planner.sh broken ($w): the plan change exited $RC, not refused in its words"
  [ "$(hashes)" = "$h" ] || fail "planner.sh broken ($w): the plan's recorded hash changed"; d=$(ls -t .vid/plans/decisions/*.why | head -n 1); grep -qx 'result=refused' "$d" && grep -q '^refusal=.*could not read the plan' "$d" || fail "planner.sh broken ($w): the decision is not on record as refused"; done
mend planner.sh; ch; [ "$RC" = 0 ] && [ "$(hashes)" = $((h + 1)) ] || fail "the same change, the planner mended, exited $RC"
# the commit hook, over stub courts, broken outside the repository that commits; commit-msg and post-commit left out
mkdir "$T/h"; cd "$T/h"; . "$CHECKS/selftest/fixtures/stub-courts.sh"; rm -f "$K/hooks/commit-msg" "$K/hooks/post-commit"; git config core.hooksPath "$K/hooks"
commits() { stage more; g commit -qm 'a note'; }; tries hooks/pre-commit pre-commit commits; n=$(git rev-list --count HEAD); [ "$n" = 2 ] || fail "the broken hook let a commit through: $n commits"
[ "$(grep -c '^hook result=refused ' .vid/hook-times)" = 3 ] || fail 'the broken hook does not record its refusals'
exit 0
