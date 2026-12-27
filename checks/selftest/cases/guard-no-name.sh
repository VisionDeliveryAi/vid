#!/bin/sh
# Purpose: selftest case — the commit guard of an add and an incorporation speaks without a name (SPEC-ON-CODEX R12). Stub courts under
# the real hook, with plan.sh, event.sh and lib/tool.sh, placement app/, and the start and end events as the two skills write them. An
# event with no session and a commit with none: refused, each message its verb's, free after the end. The event's name alone, and the
# commit's none (the person's own terminal): free. In Codex the empty `session=` gets the conversation's name: its commit is refused,
# another conversation's free. Env: CHECKS.
set -eu
unset VID_ROLE CLAUDECODE CODEX_THREAD_ID CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/home"; cd "$T/home"
. "$CHECKS/selftest/fixtures/stub-courts.sh"
fail() { echo "guard-no-name: $*" >&2; cat "$T/out" .vid/metrics-events >&2 2>/dev/null; exit 1; }
mkdir -p checks/lib; cp "$CHECKS/plan.sh" "$CHECKS/event.sh" checks/; cp "$CHECKS/lib/tool.sh" checks/lib/ 2>/dev/null || :
printf '# Law\n\n```vid-placement\napp/\n```\n' > CLAUDE.md; g add -A; g commit -qm 'the helpers and the law' --no-verify; mkdir -p .vid
# the events as the skills write them, the shell filling the name in
start() { sh checks/event.sh "stage name=$1 state=start session=${CLAUDE_CODE_SESSION_ID:-} records=34 base=$(git rev-parse --short=12 HEAD)"; }
end() { sh checks/event.sh "stage name=$1 state=end session=${CLAUDE_CODE_SESSION_ID:-}"; }
try() { mkdir -p app; printf '# Purpose: x\n' > app/x.py; g add app/x.py; rm -rf "$(git rev-parse --git-path vid-memo)"; R=0; sh checks/hooks/pre-commit > "$T/out" 2>&1 || R=$?; g rm -q --cached app/x.py; rm -f app/x.py; }
no() { try; [ "$R" = 1 ] && grep -q "product code staged during /vid $1: app/x.py" "$T/out" || fail "not refused, or not in /vid $1's words: $2"; }
ok() { try; [ "$R" = 0 ] || fail "refused: $1"; }
ok 'nothing has started'
for v in add incorporate; do
  start $v; no $v 'no name on both'; end $v; ok "the end of $v, no name on both"
  CLAUDE_CODE_SESSION_ID=S1; export CLAUDE_CODE_SESSION_ID; start $v; no $v 'the same name on both'; unset CLAUDE_CODE_SESSION_ID; ok "the name on the start of $v alone"
  CLAUDE_CODE_SESSION_ID=S1; export CLAUDE_CODE_SESSION_ID; end $v; unset CLAUDE_CODE_SESSION_ID
  CODEX_THREAD_ID=th1; export CODEX_THREAD_ID; start $v; no $v "Codex's conversation"; CODEX_THREAD_ID=th2; ok 'another Codex conversation'; unset CODEX_THREAD_ID; ok "a terminal beside Codex's $v"
  CODEX_THREAD_ID=th1; export CODEX_THREAD_ID; end $v; ok "the end of Codex's $v"; unset CODEX_THREAD_ID; done
echo 'guard-no-name: ok'
