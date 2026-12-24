#!/bin/sh
# Purpose: selftest case — who writes a change to the spec, the setting (docs/specs/THREE-LAYERS-2-SPEC.md, R1): `planner.sh setup spec-writer` takes helper and one
# shell line as a command, word for word, and `here` takes the line out again; any other value, a command of no words and one of two lines are refused, and so is
# the setting in local develop, nothing written. It is one line however often it is set, and no check of the plan asks for it. A request is refused with no
# such line, and in local develop. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-setting: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"; pt_toy "$T/toy" > /dev/null; mkdir -p .vid/tw .vid/plan; [ -f .vid/tw/settings ] || : > .vid/tw/settings
st() { RC=0; sh "$CHECKS/planner.sh" setup spec-writer "$1" --words 'let a helper write it' > "$T/out" 2>&1 || RC=$?; }
now_() { sed -n 's/^spec-writer: //p' .vid/tw/settings; }
sh "$CHECKS/planner.sh" check > "$T/c0" 2>&1 || :; ! grep -q 'spec-writer' "$T/c0" || fail 'the plan'"'"'s check asks for the setting'
st helper; [ "$RC" = 0 ] && [ "$(now_)" = helper ] && grep -q '^setup-answered key=spec-writer value="helper" words="let a helper write it" ' .vid/plan/setup || fail "helper was not recorded ($RC)"
C='tool --write "all of it" | tee log && echo $HOME \n'; st "command: $C"; [ "$RC" = 0 ] && [ "$(now_)" = "command: $C" ] || fail "a command is not kept word for word ($RC): $(now_)"
cp .vid/tw/settings "$T/s0"; cp .vid/plan/setup "$T/u0"
for v in Helper there 'command:' 'command:   ' 'command tool' 'command: one
two'; do st "$v"; [ "$RC" != 0 ] || fail "'$v' was recorded"; cmp -s "$T/s0" .vid/tw/settings && cmp -s "$T/u0" .vid/plan/setup || fail "the refused '$v' wrote something"; done
st helper; [ "$(grep -c '^spec-writer:' .vid/tw/settings)" = 1 ] || fail 'the setting is there more than once'
st here; [ "$RC" = 0 ] && ! grep -q '^spec-writer' .vid/tw/settings || fail "here did not take the line out ($RC)"
printf 'want: x\nverb: fix\nitem: y\n' > "$T/rq"; new() { RC=0; sh "$CHECKS/ask.sh" new "$T/rq" > "$T/out" 2>&1 || RC=$?; }
new; [ "$RC" = 1 ] && grep -q 'refused — no other writer is named' "$T/out" && [ ! -e .vid/tw/asks ] || fail "a request with no line ($RC)"
cp .vid/RUN-STATE.md "$T/rs"; sed 's/^mode:.*/mode: develop/' "$T/rs" > .vid/RUN-STATE.md; cp .vid/tw/settings "$T/s0"; st helper; [ "$RC" = 1 ] && cmp -s "$T/s0" .vid/tw/settings || fail "set in local develop ($RC)"
echo 'spec-writer: helper' >> .vid/tw/settings; new; [ "$RC" = 1 ] && [ ! -e .vid/tw/asks ] || fail "a request in local develop ($RC)"
