#!/bin/sh
# Purpose: selftest case — a step listed due whose readiness still owes ViD's own work is said at every round step, in GitHub auto,
# checks/round.sh and plan.sh ready due, on the ticket writer's toy and the fake gh. (a) No step read: two round steps in a row, nothing
# else new, each say `ready-due S01`, `ready-due S02` and `ready-due S03`. (b) S01 to S03 read, each one gap asked of the owner (all
# each lacks is the owner's answer): the next step says each once, the one after says none of them. (c) S01 started and S04, built on
# nothing, moved after S05: S02, S03 and S05 cannot start (S02 and S03 build on S01, not closed; S05 on S02), S04 can; `ready due`
# lists S04 first and S02, S03 and S05 after it, and two round steps each say `ready-due S04` and `ready-due S05`, never S02 or S03 again.
# Env: CHECKS.
# selftest-reads: its fixture alone — the ticket writer's toy and the fake gh
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-ready-repeat: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; P=$CHECKS/plan.sh
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
rs() { RC=0; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1: step exited $RC"; }
said() { grep -qx "ready-due $2" "$T/out" || fail "$1: ready-due $2 not said"; }
quiet() { ! grep -qx "ready-due $2" "$T/out" || fail "$1: ready-due $2 said again"; }
# (a) no step read: said at each step
rs a1; for s in S01 S02 S03; do said a1 "$s"; done
rs a2; for s in S01 S02 S03; do said a2 "$s"; done
# (b) each read, its one gap asked of the owner: said once, then not
Q=.vid/decide/queue; mkdir -p "$Q"; i=0
for s in S01 S02 S03; do i=$((i + 1)); r=$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "row" && $3 == s { print $2; exit }')
  printf 'number %s | product | a value the spec does not give\nmodules | %s\n' "$r" "$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$s" '$1 == "step" && $2 == s { print $4 }')" > "$T/read"
  sh "$P" ready "$s" read "$T/read" > /dev/null; printf '%s\t2026-12-01T00:00:00Z\t%s\tWhich value?\n' "$i" "$r" >> "$Q/own"; sh "$P" ready "$s" settle 1 question "own:$i" 'asked' > /dev/null
  for x in $(awk -v s="$s" '$1 == "finding" && $2 == s && $3 > 1 { print $3 }' .vid/plan/ready); do sh "$P" ready "$s" settle "$x" none 'the toy' > /dev/null; done
  sh "$P" ready "$s" > "$T/out" 2>&1 || :; ! grep -qv '^waiting ' "$T/out" || fail "b: $s lacks more than the owner's answer"; done
rs b1; for s in S01 S02 S03; do said b1 "$s"; done
rs b2; for s in S01 S02 S03; do quiet b2 "$s"; done
# (c) a step that can start, after three that cannot: listed first, and said at each step
sh "$P" start S01 > "$T/out" 2>&1 || fail 'S01 could not start'
L4=$(grep '^step S04 ' .vid/RUN-STATE.md | sed 's/| builds-on: [^|]*|/| builds-on: - |/')
awk -v l="$L4" '/^step S04 / { next } { print } /^step S05 / { print l }' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
sh "$P" change other 'S04 builds on nothing' --trigger initial --expect 'S04 can start' > "$T/out" 2>&1 || fail 'the plan change failed'
sh "$P" admit S04 > "$T/out" 2>&1 || fail 'S04 cannot start in the toy'
sh "$P" ready due > "$T/out" 2>&1 || fail 'ready due failed'
[ "$(cat "$T/out")" = "$(printf 'ready-due S04\nready-due S02\nready-due S03\nready-due S05')" ] || fail 'ready due does not list the step that can start first, and the rest after it'
rs c1; said c1 S04; said c1 S05; quiet c1 S02; quiet c1 S03
rs c2; said c2 S04; said c2 S05; quiet c2 S02; quiet c2 S03
exit 0
