#!/bin/sh
# Purpose: selftest case — the step that can start is read first (docs/specs/FLOW-WAITS-SPEC.md, part D), checks/plan.sh ready due and checks/round.sh
# in GitHub auto, on the ticket writer's toy and the fake gh. No step read: `ready due` and a round step name S01 alone, the one step that can start. S01
# read, a finding of it open: S01 alone still. Its finding asked of the owner: S01, and the first others, so nothing of theirs waits for the owner's
# answer. Answered: S01 alone. Ready: the others. Two steps that can start, neither read: both, and no other; one of them ready: the other alone. `ready due
# --states` reads the same steps either way. The two skill texts say which steps come first, and to ask again after the refusal. Env: CHECKS.
# selftest-reads: the files skills/vid-run/SKILL.md, skills/vid-tickets/SKILL.md — the two texts it reads by name, where the plugin is present
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "ready-first-step: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; P=$CHECKS/plan.sh
sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
# is <steps> <what>: ready due names these steps, in this order; its --states form names the same and reads S01 to S04 whatever it names
is() { sh "$P" ready due > "$T/out" 2>&1 || fail "$2: ready due failed"; [ "$(sed 's/^ready-due //' "$T/out" | paste -sd ' ' -)" = "$1" ] || fail "$2: not '$1'"
  sh "$P" ready due --states > "$T/st" 2>&1 || fail "$2: --states failed"; grep '^ready-due ' "$T/st" | cmp -s - "$T/out" || { cat "$T/st" >> "$T/out"; fail "$2: --states names other steps"; }; }
rs() { sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail "$1: the round step failed"; [ "$(sed -n 's/^ready-due //p' "$T/out" | paste -sd ' ' -)" = "$2" ] || fail "$1: the round step names not '$2'"; }
rd() { r=$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$1" '$1 == "row" && $3 == s { print $2; exit }'); printf 'number %s | product | a value the spec does not give\nmodules | %s\n' "$r" "$(sh "$P" parse 2>/dev/null | awk -F'\t' -v s="$1" '$1 == "step" && $2 == s { print $4 }')" > "$T/read"
  sh "$P" ready "$1" read "$T/read" > "$T/out" 2>&1 || fail "the read of $1 failed"; for x in $(awk -v s="$1" '$1 == "finding" && $2 == s && $3 > 1 { print $3 }' .vid/plan/ready); do sh "$P" ready "$1" settle "$x" none 'the toy' > /dev/null; done; }
is S01 'no step read'; [ "$(grep -c "^state${TAB:=$(printf '\t')}" "$T/st")" -gt 0 ] && for s in S01 S02 S03 S04; do grep -q "^state$TAB$s$TAB" "$T/st" || fail "--states does not read $s"; done
rs 'no step read' S01
rd S01; is S01 'a finding of S01 open'
Q=.vid/decide/queue; mkdir -p "$Q"; printf '1\t2026-12-01T00:00:00Z\t%s\tWhich value?\n' "$r" > "$Q/own"; sh "$P" ready S01 settle 1 question own:1 'asked' > /dev/null; is 'S01 S02 S03 S04' 'S01 waits on the owner'; rs 'S01 waits on the owner' 'S01 S02 S03 S04'
printf '2026-12-01T01:00:00Z\town:1\tten\towner\t-\n' >> "$Q/answers"; is S01 'the owner answered'
sh "$P" ready S01 settle 1 none 'the answer needs no change' > /dev/null; sh "$P" ready S01 > "$T/out" 2>&1 || fail 'S01 is not ready'; is 'S02 S03 S04' 'S01 is ready'
sh "$P" start S01 > "$T/out" 2>&1 || fail 'S01 could not start'; tw_closed S01; tw_hand 'staged 0'; for s in S02 S03; do sh "$P" admit "$s" > "$T/out" 2>&1 || fail "$s cannot start in the toy"; done
is 'S02 S03' 'two steps can start'; tw_ready S02 || fail 'S02 could not be made ready'; is S03 'one of the two is ready'; tw_ready S03 || fail 'S03 could not be made ready'; is 'S04 S05' 'both are ready'
SK=$CHECKS/../skills; [ ! -d "$SK/vid-tickets" ] || { for f in vid-tickets vid-run; do grep -q 'refused start, not ready.*sh checks/plan.sh ready due' "$SK/$f/SKILL.md" || { : > "$T/out"; fail "$f does not say to ask ready due after the refusal"; }; done; }
echo 'ready-first-step: ok'
