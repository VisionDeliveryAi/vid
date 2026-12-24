#!/bin/sh
# Purpose: selftest case — another tool as the writer (docs/specs/THREE-LAYERS-2-SPEC.md, R5): the shell line of `spec-writer: command:` runs in the request's folder with its brief on
# standard input, which names the folder, the plugin and the text for such a folder, and nothing of the plan; none of the session's variables reaches it but the plugin's
# path; it runs to its end, and its exit counts for nothing: an answer in form is `ask-ready`, a draft, a question or nothing; an end with none, a file of other words, or
# a draft of no number is `ask-failed` with how often, exit 1, and the request is due again. An answer that comes after the request was sent anew does not
# count. With helper no command is run. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); T=$T0; trap 'rm -rf "$T0"' EXIT
export HOME="$T0/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "ask-run: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/ask.sh"
mkdir -p "$T0/plug/skills/vid-connect"; printf '# The spec folder\n\n## Before\n\nNOT-THIS\n\n## Asked by the delivery\n\nTHE-BRIEF\n\n## After\n\nNOR-THIS\n' > "$T0/plug/skills/vid-connect/SPEC-FOLDER.md"
cat > "$T0/tool" <<'S'
cat > "$TOOLS/in"; env > "$TOOLS/env"; pwd -P > "$TOOLS/pwd"; sh "$TOOLS/do"
S
TOOLS=$T0; export TOOLS; as_toy auto "command: sh '$T0/tool' x \"y z\""; S=$(sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | awk '$1 == "step" { print $2; exit }')
run() { printf '%s\n' "$1" > "$T0/do"; RC=0; CLAUDE_CODE_SESSION_ID=s1 VID_CALLER=run VID_PLUGIN=$T0/plug sh "$CHECKS/ask.sh" run "$K" > "$T/out" 2> "$T/err" || RC=$?; }
as_open fix 'own:4' 'own:4'; grep -q '^out 1 .*writer=command' .vid/tw/asks/log || fail 'the record does not say who writes'
run "(cd '$F' && printf 'question may it be green, I would say yes\n' > .vid/asked/answer); exit 3"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'ask-ready 1' ] && [ "$(as_st 1)" = out ] || fail "an answer (exit $RC)"
[ "$(cat "$T0/pwd")" = "$F" ] && grep -qF "$F" "$T0/in" && grep -qF "$T0/plug" "$T0/in" && grep -q THE-BRIEF "$T0/in" && ! grep -q 'NOT-THIS\|NOR-THIS' "$T0/in" && ! grep -qw "$S" "$T0/in" || fail 'its folder, or its brief'
! grep -q '^CLAUDE_CODE_SESSION_ID=\|^VID_CALLER=' "$T0/env" && grep -qx "VID_PLUGIN=$(cd "$T0/plug" && pwd -P)" "$T0/env" || fail 'the session'"'"'s variables'
AS take 1; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = 'ask-question 1 — may it be green, I would say yes' ] || fail "the question (exit $RC)"
AS again 1 'yes, green'; as_folder; run 'printf "nothing REQ-002: it says so\n" > .vid/asked/answer'; [ "$(cat "$T/out")" = 'ask-ready 1' ] || fail 'nothing'; AS take 1; [ "$(cat "$T/out")" = 'ask-nothing 1 — REQ-002: it says so' ] || fail 'the line of the spec'
n=0; for a in 'echo working; exit 0' 'exit 7' 'echo "all done" > .vid/asked/answer' 'echo draft > .vid/asked/answer' ': > .vid/asked/answer'; do AS again 1 'once more'; as_folder; n=$((n + 1)); run "$a"; [ "$RC" = 1 ] && [ "$(cat "$T/out")" = "ask-failed 1 $n" ] && [ "$(as_st 1)" = back ] || fail "'$a' (exit $RC)"; AS list; [ "$(cat "$T/out")" = 'ask-due 1 — fix what the item says' ] || fail "'$a': not due again"; done
as_folder; run "sh '$CHECKS/ask.sh' again 1 'and more' > /dev/null 2>&1; cd '$P' && sh '$CHECKS/ask.sh' again 1 'and more' > /dev/null; mkdir -p '$F/.vid/asked'; echo 'nothing REQ-002' > '$F/.vid/asked/answer'"; [ "$RC" = 1 ] && grep -q 'does not count' "$T/err" && [ "$(as_st 1)" = open ] || fail "an old folder's answer counts (exit $RC)"
as_folder; cd "$F"; printf '%s\n' "sed '/^ROW-007 /s/with no sign-in/at once, with no sign-in/' INVENTORY.md > '$T0/i' && cat '$T0/i' > INVENTORY.md; sh '$CHECKS/land.sh' draft --review '$T/rv' --why '$W' | sed -n 's/^draft [0-9]*\$/&/p' > .vid/asked/answer" > "$T0/d"; cd "$P"; run "sh '$T0/d'"; [ "$RC" = 0 ] && [ "$(cat "$T/out")" = 'ask-ready 1' ] && grep -qx 'draft [0-9]*' "$F/.vid/asked/answer" || fail "a draft (exit $RC)"; as_clean 'the tool'
rm "$F/.vid/asked/answer"; sed '$s/writer=command/writer=helper/' .vid/tw/asks/log > "$T/l"; cat "$T/l" > .vid/tw/asks/log; run :; [ "$RC" = 1 ] && grep -q 'was sent to a helper: open 1 again' "$T/err" || fail "a command takes over a helper's (exit $RC)"
as_noset; echo 'spec-writer: helper' >> .vid/tw/settings; run :; [ "$RC" = 1 ] && grep -q 'names no command' "$T/err" || fail "with helper a command runs (exit $RC)"
