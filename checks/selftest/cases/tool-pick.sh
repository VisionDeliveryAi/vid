#!/bin/sh
# Purpose: selftest case — which tool a conversation runs in (SPEC-ON-CODEX R1, R13, R14). lib/tool.sh sourced: CLAUDECODE set is Claude
# Code, also with Codex's name set beside it; CODEX_THREAD_ID alone is Codex, and fills an empty CLAUDE_CODE_SESSION_ID, never a set one;
# neither, none. event.sh fills an empty `session=` in Codex wherever it stands, and in no other tool. In Codex `wsl.sh reviewers` says no
# and asks nothing, `brief.sh plugins` asks nothing, and design-work.sh records the conversation. `ready` prints a line for a refused
# network and one for a .git that cannot be written, nothing otherwise and nothing in Claude Code. `spec-here` prints its five rows, and that an init is under way.
# Env: CHECKS.
set -eu
unset CLAUDECODE CODEX_THREAD_ID CLAUDE_CODE_SESSION_ID GIT_DIR GIT_INDEX_FILE 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'chmod -R u+w "$T" 2>/dev/null; rm -rf "$T"' EXIT
fail() { echo "tool-pick: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
L=$CHECKS/lib/tool.sh
is() { printf '. "%s"\necho "$vid_tool $vid_wrote ${CLAUDE_CODE_SESSION_ID:--} $(sh -c '"'"'echo "${CLAUDE_CODE_SESSION_ID:--}"'"'"')"\n' "$L" > "$T/s.sh"; A=$(env $1 sh "$T/s.sh") || fail "$1: tool.sh failed"; [ "$A" = "$2" ] || fail "$1: '$A', not '$2'"; }
is A=1 'none other - -'
is CODEX_THREAD_ID=th1 'codex other th1 th1'
is 'CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=s1' 'claude claude-code s1 s1'
is 'CLAUDECODE=1 CLAUDE_CODE_SESSION_ID=s1 CODEX_THREAD_ID=th1' 'claude claude-code s1 s1'
is 'CODEX_THREAD_ID=th1 CLAUDE_CODE_SESSION_ID=s1' 'codex other s1 s1'
# the events
mkdir "$T/p"; cd "$T/p"; git init -q
ev() { env $1 sh "$CHECKS/event.sh" "$2" || fail "$1: event.sh failed"; }
ev CODEX_THREAD_ID=th1 'stage name=add state=start session= records=34 base=abc'
grep -q '^stage name=add state=start session=th1 records=34 base=abc .*at=' .vid/metrics-events || { cp .vid/metrics-events "$T/out"; fail 'an empty session= in the middle is not filled'; }
ev CODEX_THREAD_ID=th1 'stage name=add state=end session='
grep -q '^stage name=add state=end session=th1 at=' .vid/metrics-events || { cp .vid/metrics-events "$T/out"; fail 'an empty session= at the end is not filled'; }
ev CODEX_THREAD_ID=th1 'stage name=fix state=end session=s9 records=1'; grep -q 'session=s9 records=1' .vid/metrics-events || fail 'a session= that is set was changed'
ev A=1 'note state=x session= k=1'; grep -q '^note state=x session= k=1 at=' .vid/metrics-events || fail 'with no tool a name was made up'
# who asks it
mkdir "$T/bin"; printf '#!/bin/sh\nexit 0\n' > "$T/bin/codex"; chmod +x "$T/bin/codex"
[ -n "$(PATH="$T/bin:$PATH" sh "$CHECKS/lib/wsl.sh" reviewers ask)" ] || fail 'outside Codex the second reader is not asked about'
[ -z "$(PATH="$T/bin:$PATH" CODEX_THREAD_ID=th1 sh "$CHECKS/lib/wsl.sh" reviewers ask)" ] || fail 'in Codex the second reader is asked about'
printf 'codex: yes\n' > .vid/reviewers
[ "$(PATH="$T/bin:$PATH" CODEX_THREAD_ID=th1 sh "$CHECKS/lib/wsl.sh" reviewers)" = no ] || fail 'in Codex the second reader is not no'
[ "$(PATH="$T/bin:$PATH" sh "$CHECKS/lib/wsl.sh" reviewers)" = yes ] || fail 'outside Codex a recorded yes is not said'
CODEX_THREAD_ID=th1 sh "$CHECKS/brief.sh" plugins > "$T/out" 2>&1 || fail 'plugins failed'; grep -q '^plugins: not asked about in Codex' "$T/out" || fail 'in Codex the plugins are asked about'
CODEX_THREAD_ID=th2 sh "$CHECKS/design-work.sh" conversation > "$T/out" 2>&1 || fail 'the design conversation is refused'; grep -qx 'session th2' .vid/design/conversation || fail 'the design conversation is not recorded by its name'
if sh "$CHECKS/design-work.sh" conversation > "$T/out" 2>&1; then fail 'a conversation with no name was recorded'; fi
# ready
rd() { PATH="$T/bin:$PATH" env $1 sh "$L" ready > "$T/out" 2>&1 || fail "ready failed ($1)"; }
printf '#!/bin/sh\nexit ${FAKE_NET:-0}\n' > "$T/bin/curl"; chmod +x "$T/bin/curl"
rd CODEX_THREAD_ID=th1; [ ! -s "$T/out" ] || fail 'ready names something where nothing is missing'
rd 'CODEX_THREAD_ID=th1 FAKE_NET=7'; [ "$(grep -c . "$T/out")" = 1 ] && grep -q '^Codex may not reach GitHub from this conversation\. .*network_access = true$' "$T/out" || fail 'the network is not one line'
rd 'CLAUDECODE=1 FAKE_NET=7'; [ ! -s "$T/out" ] || fail 'Claude Code is told of Codex'
if [ "$(id -u)" != 0 ]; then chmod u-w .git; rd CODEX_THREAD_ID=th1; chmod u+w .git; [ "$(grep -c . "$T/out")" = 1 ] && grep -qF "writable_roots = [\"$T/p/.git\"]" "$T/out" || fail 'a .git that cannot be written is not one line with its path'; fi
mkdir "$T/bare"; cd "$T/bare"; rd CODEX_THREAD_ID=th1; [ ! -s "$T/out" ] && [ -z "$(ls -A)" ] || fail 'a folder with no repository: something said, or left there'
# spec-here
sp() { sh "$L" spec-here > "$T/out" 2>&1 || fail 'spec-here failed'; grep -q "^spec-here: $1 — ." "$T/out" && [ "$(grep -c . "$T/out")" = 1 ] || fail "not '$1': $2"; }
sp empty 'an empty folder'
git init -q; mkdir -p .vid checks/hooks design; echo '# X' > PRD.md; echo x > checks/a.sh; echo x > design/a.html; echo '.vid/' > .gitignore; sp own 'a spec, not planned, no code'
echo 'stage name=init state=start session=th1 at=2026-01-01T00:00:00Z' > .vid/metrics-events; sp init 'an init not at its end'; echo 'stage name=init state=end session=th1 at=2026-01-02T00:00:00Z' >> .vid/metrics-events; sp own 'the init ended'
printf '```vid-placement\nsrc/\n```\n' > CLAUDE.md; sp own 'a spec that names where its code will be'
mkdir src; echo x > src/a.py; sp built 'code under a product path'; rm -r src; sp own 'the code gone'
echo x > main.go; sp own 'a file outside the product paths'; rm CLAUDE.md; sp built 'with no product paths named, any other file'; rm main.go
printf 'run: active\n' > .vid/RUN-STATE.md; sp built 'a run on this computer'; printf 'run: active\nmode: tickets\n' > .vid/RUN-STATE.md; sp delivery "the delivery's own folder"
rm .vid/RUN-STATE.md; echo 'login: x' > .vid/spec-folder; sp folder 'a spec opened from GitHub'
echo 'tool-pick: ok'
