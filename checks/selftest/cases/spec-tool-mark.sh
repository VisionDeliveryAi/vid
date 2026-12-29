#!/bin/sh
# Purpose: selftest case — the mark of a spec made outside Claude Code, and Claude's one reading (SPEC-ON-CODEX R9). In Codex `--seed` and
# `--mark` write the header line `tool: other` once, after the header's other lines; in Claude Code and with no tool never, nor in a spec
# opened from GitHub or in the delivery's folder; `--pause` in Codex names a missing one, in Claude Code none. A sitting written in Codex
# after the last approval sets it, a sitting of the releases does not; the consolidation keeps it. `planner.sh reading` prints `owed` for a
# marked spec with nothing planned, nothing once the reading's heading stands, a skeleton is begun, a plan is recorded, or the mode is
# tickets, and nothing for a spec made in Claude Code; RUN-STATE as its template holds it is no plan. Env: CHECKS.
set -eu
unset CODEX_THREAD_ID CLAUDECODE CLAUDE_CODE_SESSION_ID GIT_DIR GIT_INDEX_FILE 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; cd "$T"
fail() { echo "spec-tool-mark: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/face.sh"
cx() { env CODEX_THREAD_ID=th1 "$@" > "$T/out" 2>&1; }
n() { grep -c '^tool: other$' "${1:-PRD.md}" || :; }
cp PRD.md "$T/plain"
sh "$CHECKS/prd.sh" --mark; CLAUDECODE=1 CODEX_THREAD_ID=th1 sh "$CHECKS/prd.sh" --mark; cmp -s PRD.md "$T/plain" || fail 'marked outside Codex'
mkdir -p .vid; : > .vid/spec-folder; cx sh "$CHECKS/prd.sh" --mark; rm .vid/spec-folder; printf 'mode: tickets\n' > .vid/RUN-STATE.md; cx sh "$CHECKS/prd.sh" --mark; rm .vid/RUN-STATE.md; cmp -s PRD.md "$T/plain" || fail 'a change of a planned spec marked the spec'
cx sh "$CHECKS/prd.sh" PRD.md --pause || :; grep -q '^GAP .*tool: other' "$T/out" || fail 'in Codex the pause does not name the missing mark'
sh "$CHECKS/prd.sh" PRD.md --pause > "$T/out" 2>&1 || :; ! grep -q 'tool: other' "$T/out" || fail 'outside Codex the pause asks for the mark'
cx sh "$CHECKS/prd.sh" --mark || fail 'not marked'; cx sh "$CHECKS/prd.sh" --mark; [ "$(n)" = 1 ] && [ "$(sed -n 1,3p PRD.md)" = "$(sed -n 1,2p "$T/plain"; echo 'tool: other')" ] || fail 'the mark is not one line under the header'
grep -v '^tool: other$' PRD.md | cmp -s - "$T/plain" || fail 'the mark changed another line'
cx sh "$CHECKS/prd.sh" PRD.md --pause || :; ! grep -q 'tool: other' "$T/out" || fail 'the mark is there and is asked for'
mkdir "$T/s"; ( cd "$T/s"; echo 'I want a digest.' > "$T/w"; cx sh "$CHECKS/prd.sh" --seed "$T/w"; [ "$(n)" = 1 ] ) || fail '--seed does not mark in Codex'
# a sitting after the last approval, its stop passed or not
cp "$CHECKS/selftest/fixtures/prd-094-good.md" PRD.md; printf 'section hints\nitem H1 | Which host?\nempty where | said\nempty access | none\n' > "$T/hints"
printf 'section alone\nitem stage-0 | Build stage 0 first?\nrecommend | Yes\n' > "$T/own"; cx sh "$FC/face.sh" write stages-own "$T/own" || fail 'the sitting of the releases is refused'; rm .vid/face/sitting.json; [ "$(n)" = 0 ] || fail 'a sitting of the releases marks'
fc_run write technical "$T/hints"; [ "$(n)" = 0 ] || fail 'a sitting in Claude Code marks'
cx sh "$FC/face.sh" write technical "$T/hints" || fail 'the sitting is refused'; [ "$(n)" = 1 ] || fail 'a sitting after the last approval does not mark'
grep -v '^tool: ' PRD.md > "$T/p"; cat "$T/p" > PRD.md; cx sh "$FC/face.sh" write pause-3 lines.pause-3 || :; [ "$(n)" = 1 ] || fail 'a sitting whose stop is passed does not mark'
mkdir "$T/c"; cp PRD.md "$T/c/"; ( cd "$T/c"; sh "$CHECKS/prd-consolidate.sh" > "$T/out" 2>&1 ) || fail 'the consolidation refuses'; [ "$(n "$T/c/PRD.md")" = 1 ] || fail 'the consolidation lost the mark'
# the reading
rd() { A=$(sh "$CHECKS/planner.sh" reading 2> "$T/out") || fail "reading failed: $1"; [ "$A" = "$2" ] || fail "reading says '$A', not '$2': $1"; }
rd 'a spec made in Codex' owed
[ ! -f "$CHECKS/../templates/RUN-STATE.md" ] || { cp "$CHECKS/../templates/RUN-STATE.md" .vid/RUN-STATE.md; rd "RUN-STATE as its template holds it" owed; }
printf 'run: active\nplan: skeleton\n' > .vid/RUN-STATE.md; rd 'a skeleton begun' ''
printf 'run: active\nmode: tickets\n' > .vid/RUN-STATE.md; rd 'tickets' ''
printf 'run: active\n\n## The plan\n\n```vid-plan\nstep S1 | name: X | modules: app/ | builds-on: - | rows: ROW-001 | lane: builder\n```\n' > .vid/RUN-STATE.md; rd 'a plan' ''; rm .vid/RUN-STATE.md
printf '\n### 2026-01-02 — final review\n' >> PRD.md; rd 'the review init made' owed
printf '\n### 2026-01-03 — final review, read by Claude\n' >> PRD.md; rd 'read' ''
cat "$T/plain" > PRD.md; rd 'a spec made in Claude Code' ''
echo 'spec-tool-mark: ok'
