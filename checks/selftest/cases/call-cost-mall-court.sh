#!/bin/sh
# Purpose: selftest case — in GitHub manual, the tickets round.sh step lists as accepted already (mall_) are, to the byte, those
# `decide.sh outside --ticket <n> --already --test` says yes to when it is asked for every ticket, as mall_ did before (R12-SPEED §5, part C),
# though mall_ now asks it only for a reached ticket and a follow-up (a `- follows:` line). On GitHub manual's toy (fixtures/accept.sh) one
# ticket is planted for each thing decide.sh's rule turns on: a follow-up and a reached ticket, each with its tests accepted, and each with one
# open; an ordinary ticket whose tests are accepted; a task; a follow-up whose one test is owed already, a known limit, or listed retired
# beside an accepted one; one with a pull request merged under it; one amended to an accepted test; a writing that names a second kind lower
# down, either way round; one with an empty `- follows:` line; no writing kept; withdrawn; accepted at a commit; accepted by a merge; asked about in
# this step. The list must hold exactly the ones named here, so no plant passes by showing nothing, and decide.sh is started for those two
# kinds alone. The case proves it can fail: a copy that skips the follow-ups, and one that skips the reached tickets, each differ. A decide.sh that breaks
# (2, or 1 with its line) ends the step with it, never read as a no; and the step itself prints the same lines. Env: CHECKS.
# selftest-reads: the files checks/round.sh — its copy, with a way in to mall_ alone
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "call-cost-mall-court: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" > "$T/out" 2>&1 && ac_plan >> "$T/out" 2>&1 || fail 'the toy could not be made'; c12=$(printf %s "$AC_C" | cut -c1-12); D=.vid/decide
# a copy of checks/: `round.sh mall` runs mall_ alone, `round.sh mall-old` its loop as it was; its decide.sh notes each ticket it is asked about
K=$T/ck; cp -R "$CHECKS" "$K"
cat > "$T/in" <<'OLD'
old_() { _mc=$(git --git-dir=.vid/code rev-parse -q --verify refs/heads/main 2>/dev/null | cut -c1-12); [ -n "$_mc" ] || return 0
  for _mn in $(awk '$1 == "published" { p[$2] = 1 } $1 == "withdrawn" { delete p[$2] } END { for (n in p) print n }' "$LOG" 2>/dev/null | sort -n); do
    [ -z "$(accepted "$_mn")" ] || continue; ! awk -v n="$_mn" '$2 == n { f = 1 } END { exit !f }' "$D/accepted-at" 2>/dev/null || continue
    ! grep -qE "^(decide|undecided) #$_mn " "$L/md" || continue
    dec outside --ticket "$_mn" --already --test > /dev/null 2>&1 && echo "decide #$_mn $_mc"; done; return 0; }
case ${1:-} in mall) mall_; exit ;; mall-old) old_; exit ;; esac
OLD
awk -v I="$T/in" '/^CMD=\$\{1:-\}$/ { while ((getline l < I) > 0) print l; n++ } { print } END { exit n != 1 }' "$CHECKS/round.sh" > "$K/round.sh" || fail 'round.sh has no one place to put the way in'
mv "$K/decide.sh" "$K/decide-real.sh"; printf '#!/bin/sh\n[ "${1:-}" != outside ] || echo "$3" >> "%s"\nexec sh "%s" "$@"\n' "$T/asked" "$K/decide-real.sh" > "$K/decide.sh"
# plant <name> <kind> <follows, or -> <rows,> [<words for its log line>]: a published ticket, its number in N and in N_<name>
plant() { N=$(gh_issue "$1"); eval "N_$1=$N"; mn_ticket "$N" S03 "$2" $(echo "$4" | tr , ' ') | awk -v f="$3" '{ print } f != "-" && /^- rows: / { print "- follows: " f }' > ".vid/tw/out/issue-$N.md"
  printf 'published %s kind=%s step=S03 rows=%s%s at=2026-11-18T10:00:00Z\n' "$N" "$2" "$4" "${5:+ $5}" >> .vid/tw/log; }
W() { eval "printf '.vid/tw/out/issue-%s.md' \"\$N_$1\""; }
mkdir -p $D; printf 'row ROW-001 accepted | stand-in: decision\nrow DIF-002 owed | stand-in: decision\nrow ROW-015 known-limit | stand-in: decision\n' >> .vid/tw/handed
F="#$AC_N"; plant follow step "$F" ROW-001,DIF-002; plant reached reached - ROW-001; plant follow_open step "$F" ROW-001,ROW-012; plant reached_open reached - ROW-001,ROW-006
plant ordinary step - ROW-001,DIF-002; plant task task - ROW-001; plant owed step "$F" DIF-002; plant limit step "$F" ROW-015; plant retired step "$F" ROW-001 retired=ROW-012
plant unit step "$F" ROW-001; printf '901\t%s\t%s\t%s\n' "$N" "$AC_RED" "$AC_C" >> $D/unit-merges
plant amended step "$F" ROW-012; printf 'amended %s kind=step step=S03 rows=ROW-001 at=2026-11-18T11:00:00Z\n' "$N" >> .vid/tw/log
plant later_kind step - ROW-001; printf -- '- kind: reached\n' >> "$(W later_kind)"; plant first_kind reached - ROW-001; printf -- '- kind: step\n' >> "$(W first_kind)"
plant empty step '' ROW-001; printf -- '- follows: %s\n' "$F" >> "$(W empty)"; plant unkept reached - ROW-001; rm -f "$(W unkept)"
plant withdrawn step "$F" ROW-001; printf 'withdrawn %s decision=abc at=2026-11-19T09:00:00Z\n' "$N" >> .vid/tw/log
plant at step "$F" ROW-001; printf 'step-%s %s %s at=2026-11-19T09:00:00Z\n' "$N" "$N" "$c12" >> $D/accepted-at
plant merged step "$F" ROW-001; printf 'step-%s-%s\t%s\t%s\t%s\n' "$N" "$c12" "$N" "$AC_C" "$AC_C" >> $D/merges
plant asked step "$F" ROW-001; printf 'vid: decide %s\nby: MR\n' "$AC_C" > "$T/ask"; gh issue comment "$N" -R owner/code --body-file "$T/ask" > /dev/null
grep -qx -- '- follows: ' "$(W empty)" || fail 'the empty follows: line is not planted'
# the step itself, as shipped: its own md file is what both sides then read
ac_round step; [ "$RC" = 0 ] || fail "step: exit $RC"; cp "$T/out" "$T/step"; [ "$(grep -c "^decide #$N_asked " "$T/step")" = 1 ] && grep -q "^decide #$N_asked " .vid/round/md || fail 'the asked ticket is not listed once, by its ask'
side() { : > "$T/asked"; RC=0; sh "$K/round.sh" "$1" > "$T/$1" 2> "$T/out" || RC=$?; sort -n "$T/asked" > "$T/$1.asked"; }
for n in $N_follow $N_reached $N_owed $N_retired $N_amended $N_first_kind; do echo "decide #$n $c12"; done > "$T/want"
side mall-old; [ "$RC" = 0 ] && cmp -s "$T/want" "$T/mall-old" || { diff "$T/want" "$T/mall-old" >&2 || :; fail 'asked for every ticket, decide.sh does not name the plants meant (< meant, > named)'; }
for n in $N_ordinary $N_task $N_later_kind $N_empty $N_unkept; do grep -qx "$n" "$T/mall-old.asked" || fail "the old loop did not ask about #$n"; done
side mall; [ "$RC" = 0 ] && cmp -s "$T/mall-old" "$T/mall" || { diff "$T/mall-old" "$T/mall" >&2 || :; fail "mall_ differs from decide.sh asked for every ticket (< asked, > mall_), exit $RC"; }
grep "^decide #" "$T/step" | grep -v "^decide #$N_asked " > "$T/step.l" || :; cmp -s "$T/mall-old" "$T/step.l" || { diff "$T/mall-old" "$T/step.l" >&2 || :; fail 'round.sh step does not print the same lines'; }
for n in $N_follow $N_reached $N_follow_open $N_reached_open $N_owed $N_limit $N_retired $N_unit $N_amended $N_first_kind; do echo "$n"; done > "$T/two"
cmp -s "$T/two" "$T/mall.asked" || { diff "$T/two" "$T/mall.asked" >&2 || :; fail 'decide.sh is not started for the reached tickets and the follow-ups alone (< those, > asked)'; }
# the case can fail: either kind skipped shows
cp "$K/round.sh" "$T/round.ok"; for m in 'k == "reached"' 'w != ""'; do sed "/^mall_() /,/return 0; }\$/s/if (k == \"reached\" || w != \"\")/if ($m)/" "$T/round.ok" > "$K/round.sh"
  ! cmp -s "$T/round.ok" "$K/round.sh" || fail "mall_ could not be made to ask for $m alone"; side mall; ! cmp -s "$T/mall-old" "$T/mall" || fail "a mall_ that asks for $m alone passes"; done; cp "$T/round.ok" "$K/round.sh"
# a decide.sh that fails of itself is no no
said() { side mall; [ "$RC" = 1 ] && grep -q "^error outside ([0-9]* running): .*$2" "$T/mall" || { cat "$T/mall" >&2; fail "$1: mall_ exited $RC, or does not say it"; }; }
cp "$K/decide.sh" "$T/decide.ok"; printf '#!/bin/sh\necho "decide.sh: could not run: its own script failed (the error above)" >&2\nexit 2\n' > "$K/decide.sh"; said 'decide.sh broken' 'could not run: its own script failed'
cp "$T/decide.ok" "$K/decide.sh"; mv "$K/planner.sh" "$T/planner.ok"; printf '#!/bin/sh\nexit 2\n' > "$K/planner.sh"; said 'the plan unreadable' "the plan's rows cannot be read"
cp "$T/planner.ok" "$K/planner.sh"; side mall; [ "$RC" = 0 ] && cmp -s "$T/mall-old" "$T/mall" || fail 'mended, mall_ does not answer as before'
echo 'call-cost-mall-court: ok'
