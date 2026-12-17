#!/bin/sh
# Purpose: selftest case — what a save posts of ViD's console is what the panel reads (LIVE-PANELS §4, §6). On fixtures/records.sh's project
# in GitHub auto, with a DevAgent registered, saved and its records then moved (github.sh state-move), the files of vid-state/console and vid-state/lock as
# they stand in the two repositories are given to the panel's own reading (hooks/face/github.ts, in a scratch copy of hooks/face/, by its
# tests' faked gh): from the old place's name it follows the lock to the new one, draws the console posted there over this folder's own, says when ViD posted it
# and lists the DevAgents' views in the code repository the posted file names; and one over 3 MB, its views left out, is drawn too, each
# view read where its DevAgent posts it. Gated on the plugin's hooks/face/ beside checks/, jq, and a claude on PATH. Env: CHECKS.
# selftest-reads: the whole tree — hooks/face/'s sources and its tests of the reading
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID VID_LOCK_COLD 2>/dev/null || true
P=$(cd "$CHECKS/.." && pwd -P)
[ -f "$P/hooks/face/github.test.tsx" ] || { echo 'needs the plugin'"'"'s hooks/face/'; exit 77; }
command -v claude > /dev/null 2>&1 && command -v jq > /dev/null 2>&1 || { echo 'needs claude on PATH for its test kit, and jq'; exit 77; }
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT; H0=$HOME
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"; . "$CHECKS/selftest/fixtures/records.sh"
fail() { echo "console-posted-read: $*" >&2; [ ! -f "$T/out" ] || tail -n 40 "$T/out" >&2; exit 1; }
OLD=owner/code-spec; NEW=owner/shop-state
rr_project "$T/p"; printf 'devagent: core-a | token: core-a | engineer: ben\n' >> .vid/tw/settings; mkdir -p .vid/face/devagents
view() { printf '{"format":1,"written":"2026-12-16T10:00:00Z","name":"core-a","notes":{"saved":"2026-12-16T09:00:00Z","behind":false,"why":""},"about":"%s"}\n' "$1" > .vid/face/devagents/core-a.json; }
view 'the read of ViD'; rr_saved || fail 'the toy could not save'; G state-move $NEW --words 'yes, move them'; [ "$RC" = 0 ] || fail "the move exited $RC"
# at <name>: each file posted on the two places' branches, by the path the panel asks, as one object
at() { : > "$T/at"; for r in $OLD $NEW; do for f in 'console console.json' 'lock lock'; do b=${f%% *}; f=${f#* }
    git --git-dir="$(rr_at $r)" show "refs/heads/vid-state/$b:$f" > "$T/f" 2>/dev/null || continue
    jq -Rs --arg k "repos/$r/contents/$f?ref=vid-state/$b" '{($k): .}' < "$T/f" >> "$T/at"; done; done; { printf 'export const %s: Record<string, string> = ' "$1"; jq -s add "$T/at"; } >> "$T/posted.ts"; }
at MOVED; [ -n "$(rr_head $NEW vid-state/console)" ] && [ -z "$(rr_head $OLD vid-state/console)" ] || fail 'the console is not posted at the new place alone'
view "$(awk 'BEGIN { n = "x \\\" }] "; s = "0123456789abcdef"; for (i = 0; i < 18; i++) s = s s; print n s n }')"; G state-save; [ "$RC" = 0 ] || fail 'the large save failed'; at LARGE
[ "$(wc -c < .vid/face/console.json)" -gt 3145728 ] || fail 'the toy is not over 3 MB'
mkdir -p "$T/vid"; cp -R "$P/hooks" "$P/.claude-plugin" "$T/vid/"; rm -f "$T/vid/.claude-plugin/marketplace.json"
find "$T/vid/hooks" -name '*.test.ts*' ! -name github.test.tsx -exec rm -f {} +; F=$T/vid/hooks/face; cp "$T/posted.ts" "$F/posted.ts"
# the reading's own tests are run where they stand: here the two below alone, so a slow one of theirs on a busy machine fails nothing here
sed 's/^const test = \(.*\) => kit(/const test = \1 => name.startsWith("console-posted-read") \&\& kit(/' "$P/hooks/face/github.test.tsx" > "$F/github.test.tsx"
cat >> "$F/github.test.tsx" <<'TEST_END'

import { LARGE, MOVED } from './posted'
const OLD = 'owner/code-spec'
const NEW = 'owner/shop-state'
const reads = async ($: any, on: any, at: Record<string, string>, more: (h: Hub) => void) => {
  const h = hubOn(on, { [`${ROOT}/PRD.md`]: '# A product\n', [`${ROOT}/.vid/plan/setup`]: AUTO, [`${ROOT}/.vid/tw/settings`]: `repo: owner/elsewhere\nspec-repo: ${OLD}\nstate-repo: ${OLD}\n`, [`${ROOT}/.vid/face/console.json`]: VIDC('2026-12-16T21:19:00Z', 'An old copy') })
  for (const [path, body] of Object.entries(at)) h.at[path] = { body, tag: '"p"' }
  more(h)
  await begin($)
  await pass(h, 5000)
  return { h, s: await look($), file: JSON.parse(at[CONSOLE_AT(NEW)]!) }
}
test('console-posted-read: the console a save posted, found through the lock a move left', async ($, on) => {
  const { h, s, file } = await reads($, on, MOVED, h => (h.at[LIST_AT] = { body: '[]' }))
  expect(h.asked()).toEqual([LOCK_AT(OLD), LOCK_AT(NEW), CONSOLE_AT(NEW), LIST_AT])
  expect([file.kind, file.repo, file.devagents[0].file.about]).toEqual(['vid', CODE, 'the read of ViD'])
  expect([s.line.startsWith('GitHub read 21:20 UTC · ViD posted '), s.has(`ViD console · ${file.title}`), s.has('An old copy')]).toEqual([true, true, false])
})
test('console-posted-read: one over 3 MB, its view read where the DevAgent posts it', async ($, on) => {
  const { h, s, file } = await reads($, on, LARGE, h => views(h, { 'core-a': { sha: 's1', body: DEV('2026-12-16T21:09:00Z') } }))
  expect(h.asked()).toEqual([LOCK_AT(OLD), LOCK_AT(NEW), CONSOLE_AT(NEW), LIST_AT, VIEW_AT('core-a')])
  expect([file.devagents[0].file, file.devagents[0].why]).toEqual([null, 'its own view is on GitHub'])
  expect([s.line.startsWith('GitHub read 21:20 UTC · ViD posted '), s.line.endsWith(' · core-a 21:09'), s.has(`ViD console · ${file.title}`)]).toEqual([true, true, true])
})
TEST_END
RC=0; ( cd "$T/vid" && HOME=$H0 claude plugin test "$T/vid" ) > "$T/out" 2>&1 < /dev/null || RC=$?
[ "$RC" = 0 ] && [ "$(grep -c '^(pass) console-posted-read: ' "$T/out" || true)" = 2 ] && ! grep -q '^(fail)' "$T/out" || fail "the panel's reading: exit $RC"
echo 'console-posted-read: ok'
