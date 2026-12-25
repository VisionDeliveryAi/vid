#!/bin/sh
# Purpose: selftest case — automated mode's text stands once, in vid-answer's section of that name, at most 30 lines: the commands of the switch, the list and the
# take-back; whose words count; the four risks; what is asked of ViD before it answers; that an answer adds nothing; a deferred
# question holds only what depends on it; a step's stop. vid-run points to it in one line, and
# vid-next does not speak of it. No delegation in plain words is left. Env: CHECKS.
# selftest-reads: the files skills/vid-answer/SKILL.md, skills/vid-run/SKILL.md, skills/vid-next/SKILL.md — the skill text it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; S=$CHECKS/../skills; [ -d "$S/vid-run" ] || { echo 'auto-skill-text: ok (no skills/ here)'; exit 0; }
fail() { echo "auto-skill-text: $*" >&2; exit 1; }
A=$S/vid-answer/SKILL.md; awk '/^## / { on = ($0 == "## Automated mode") } on' "$A" > "$T/a"; [ -s "$T/a" ] || fail 'vid-answer has no section "Automated mode"'
[ "$(grep -c '' "$T/a")" -le 31 ] || fail "the section is $(grep -c '' "$T/a") lines long"; tr '\n' ' ' < "$T/a" | tr -s ' ' > "$T/f"
for w in 'control auto on "<their words>"' 'control auto off "<their words>"' 'control auto list' 'queue.sh back <key>' 'another session' 'GitHub auto alone' "can't be undone" 'already decided' "can't settle" 'what it rests on' 'adds nothing' '`vid-decide`' '`agreed: no`' '`changes:`' '`whose:`' 'before the next `round.sh wait`' 'only what depends on it' 'accepted' "step's stop" '--by delegate' 'Decided for you:' 'money'; do grep -qF -- "$w" "$T/f" || fail "the section lacks: $w"; done
[ "$(grep -ci 'automated mode' "$S/vid-run/SKILL.md")" = 1 ] || fail 'vid-run does not point to it in one line'; ! grep -qi 'automated mode\|control auto' "$S/vid-next/SKILL.md" || fail 'vid-next speaks of it'
! grep -qF 'When the owner has told you, in their own words, to answer in their place' "$A" || fail 'the delegation in plain words still stands'
echo 'auto-skill-text: ok'
