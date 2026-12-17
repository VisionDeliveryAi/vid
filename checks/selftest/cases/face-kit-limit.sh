#!/bin/sh
# Purpose: selftest case — the panel's own tests hold under load. The text half: hooks/face/world.ts, which
# register.test.tsx and console.test.tsx share, gives every one of their tests
# the test kit's per-test limit of 60 s in one place (the kit's own is 5 s), each test's line kept as `test('<name>'`,
# and reckons the run file's times and the panel's default clock from one time fixed as each test starts, so no delay
# changes what a test reads. The kit half: a scratch mod with two tests of 5.5 s each, run by Claude Code's test kit
# (claude plugin test): the one given `timeoutMs: 20000` passes, the one given none fails at 5000 ms — the option the
# panel relies on is honoured, and still needed. Gated on the plugin's hooks/face/ beside checks/ (a project keeps no
# copy) and, for the kit half, on a claude on PATH. Env: CHECKS.
# selftest-reads: the files hooks/face/world.ts, hooks/face/register.test.tsx, hooks/face/console.test.tsx — the files it reads by name
set -eu
P=$(cd "$CHECKS/.." && pwd -P); F=$P/hooks/face/world.ts; R=$P/hooks/face/register.test.tsx; C=$P/hooks/face/console.test.tsx
[ -f "$R" ] || { echo 'needs the plugin'"'"'s hooks/face/'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "face-kit-limit: $*" >&2; exit 1; }
# the text half: the kit's test imported under another name, the shared file's own test giving the limit once; both files take theirs from it
[ -f "$F" ] && [ -f "$C" ] || fail 'no hooks/face/world.ts or console.test.tsx'
for f in "$R" "$C"; do
  grep -qE "^import \{.*[{ ,]test[ ,}].*\} from './world'" "$f" && ! grep -E '(timeoutMs|Date\.now\(\)|[{ ,]test[ ,}].*claude-code/testing)' "$f" || fail "${f##*/} does not take its tests from world.ts alone"
done
grep -qE "^import \{[^}]*[{ ,]test as [A-Za-z_]+[ ,}][^}]*\} from 'claude-code/testing'" "$F" || fail "the kit's test is not imported under another name: a test could run under its 5 s"
[ "$(grep -c 'timeoutMs' "$F")" = 1 ] && grep -q 'timeoutMs: 60000' "$F" || fail 'the 60 s limit is not given once, in one place'
grep -q '^export const test = ' "$F" || fail 'the file defines no test of its own that gives the limit'
[ "$(cat "$R" "$C" | grep -c "^test('")" -ge 200 ] || fail "the tests' lines lost their test('<name>' form"
# one time a test: fixed as it starts, read by the default clock and by the run file's times
[ "$(grep -c 'Date\.now()' "$F")" = 1 ] && grep -q 'NOW = Date\.now()' "$F" || fail 'the real clock is read other than once, as each test starts'
grep -qF "on('clock.now', () => ({ value: NOW }))" "$F" || fail "the panel's default clock does not read the test's one time"
grep -q '^export const utc = .*NOW - ' "$F" || fail "the run file's times are not reckoned from the test's one time"
grep -q 'RUNNING = RUN(' "$F" && grep -q 'STOPPED = RUN(' "$F" && ! grep -qE '^(export )?const (RUNNING|STOPPED) = ' "$F" || fail "RUNNING and STOPPED are not reckoned as each test starts"
# the kit half
command -v claude >/dev/null 2>&1 || { echo 'needs claude on PATH for its test kit'; exit 77; }
M=$T/mod; mkdir -p "$M/hooks"; HOME=$T/home; export HOME; mkdir -p "$HOME"
printf '{ "modules": ["./m.tsx"] }\n' > "$M/hooks/hooks.json"
printf 'export default function register(_$: any) {}\n' > "$M/hooks/m.tsx"
cat > "$M/hooks/m.test.tsx" <<'TSX'
import { expect, test } from 'claude-code/testing'
const wait = (ms: number) => new Promise(r => setTimeout(r, ms))
test('slow, given a limit', { timeoutMs: 20000 }, async () => { await wait(5500); expect(1).toBe(1) })
test('slow, given none', async () => { await wait(5500); expect(1).toBe(1) })
TSX
set +e; ( cd "$M" && claude plugin test "$M" ) > "$T/out" 2>&1 < /dev/null; set -e
grep -q '^(pass) slow, given a limit' "$T/out" || { tail -n 12 "$T/out" >&2; fail 'a 5.5 s test given timeoutMs: 20000 did not pass: the kit no longer honours the option'; }
grep -q '^(fail) slow, given none' "$T/out" && grep -q 'timed out after 5000 ms' "$T/out" || { tail -n 12 "$T/out" >&2; fail 'a 5.5 s test given no limit was not stopped at 5000 ms: the kit'"'"'s default changed'; }
echo 'face-kit-limit: ok'
