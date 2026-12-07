#!/bin/sh
# Purpose: selftest case — a visual correction's route. A text check, gated on ViD's own skills beside checks/ (a project
# keeps no copy of them). Convicts when vid-fix's Input lacks the design-change route (a screen asked to look different from
# its ratified design runs vid-design's round for the screens it names, the owner's words its first request) or sends a
# correction where the built screen differs from design/ to a round instead of the code; or when vid-design lets a round
# delete a built screen (reconcile's deletion without the built exception, or no rule that keeps a built screen's
# artboard). Env: CHECKS.
# selftest-reads: the files skills/vid-fix/SKILL.md, skills/vid-design/SKILL.md — the skill texts it reads by name
set -eu
F="$CHECKS/../skills/vid-fix/SKILL.md"; D="$CHECKS/../skills/vid-design/SKILL.md"
[ -f "$F" ] && [ -f "$D" ] || { echo 'needs skills/vid-fix/SKILL.md and skills/vid-design/SKILL.md'; exit 77; }
fail() { echo "design-fix-route: $*" >&2; exit 1; }
IN=$(awk '/^## Input/ { on = 1; next } on && /^## / { exit } on' "$F" | tr '\n' ' ' | tr -s ' ')
[ -n "$IN" ] || fail 'vid-fix has no Input section'
r=$(printf '%s\n' "$IN" | awk '{ i = index($0, "**A visual correction.**"); if (i) print substr($0, i) }')
[ -n "$r" ] || fail 'vid-fix Input lacks "**A visual correction.**"'
for p in 'look different from its ratified design is a design change' "runs vid-design's round (§2) for the screens it names" "the owner's words its first request"; do
  printf '%s\n' "$r" | grep -qF -- "$p" || fail "vid-fix's route lacks: $p"
done
b=$(printf '%s\n' "$r" | awk '{ i = index($0, "where the built screen differs from design/"); if (i) { s = substr($0, i); j = index(s, "."); print substr(s, 1, j) } }')
[ -n "$b" ] || fail 'vid-fix does not say what a built-differs-from-design correction is'
printf '%s\n' "$b" | grep -qF 'is not a design change' || fail "a built-differs correction is not said to be no design change: $b"
printf '%s\n' "$r" | grep -qF 'fixed in the code like any bug, and no round runs' || fail 'a built-differs correction is not fixed in the code with no round'
J=$(tr '\n' ' ' < "$D" | tr -s ' ')
printf '%s\n' "$J" | grep -qF 'is deleted from design/, unless its screen is built' || fail "vid-design's reconcile deletes with no built exception"
printf '%s\n' "$J" | grep -qF 'A round deletes a screen only while it is not built' || fail 'vid-design lacks the rule that a round deletes no built screen'
printf '%s\n' "$J" | grep -qF 'keeps its artboard in design/ at reconcile' || fail "vid-design does not keep a built screen's artboard"
exit 0
