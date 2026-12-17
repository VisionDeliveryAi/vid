#!/bin/sh
# Purpose: selftest case — the panel reads GitHub and writes nothing (LIVE-PANELS §10). The sources: in hooks/face/, its tests aside,
# github.ts alone starts a program, at two places: gh, by one of its four ways, with `api`, a header, the last tag and the path, no
# method, field or input among them; and `checks/watch.sh refresh`. No file there starts, sends or fetches in another way, writes a file
# (but recorder.ts, its one write, face-r20-calls) or names a command that takes ViD's lock. The kit: hooks/face/github.test.tsx alone,
# in a scratch copy: its tests of this name press everything in both consoles over each failure of GitHub's, every program started a
# read, no file written, and nothing of gh's own words drawn, sent or logged; every other test of the reading passes beside them.
# Gated on the plugin's hooks/face/ beside checks/ and, for the kit, on a claude on PATH. Env: CHECKS.
# selftest-reads: the whole tree — hooks/face/'s sources and its tests of the reading
set -eu
P=$(cd "$CHECKS/.." && pwd -P); F="$P/hooks/face"
[ -f "$F/github.test.tsx" ] || { echo 'needs the plugin'"'"'s hooks/face/'; exit 77; }
fail() { echo "panel-never-writes: $*" >&2; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# code alone: each line less its comment
for f in "$F"/*.ts "$F"/*.tsx; do case $f in *.test.tsx|*.d.ts) continue ;; esac
  sed -e 's#^[[:space:]]*//.*##' -e 's#^[[:space:]]*{/\*.*\*/}##' "$f" | sed "s#^#${f##*/}: #" >> "$T/code"; done
grep -E '\$\.process\b|\bprocess\.(run|spawn|open)' "$T/code" > "$T/starts" || fail 'the search found no start at all: it reads nothing'
[ "$(cut -d: -f1 "$T/starts" | sort -u)" = github.ts ] && [ "$(wc -l < "$T/starts" | tr -d ' ')" = 2 ] || fail "a program is started elsewhere than github.ts's two places: $(cat "$T/starts")"
grep -qF '$.process.run([...GH[i]!, ...rest], { timeoutMs: LIMIT })' "$T/starts" || fail 'the read is not started as gh api'
grep -qF "\$.process.run(['sh', \`\${\$.plugin.root}/checks/watch.sh\`, 'refresh'], { cwd: folder, timeoutMs: REFRESH })" "$T/starts" || fail 'the refresh is not watch.sh refresh alone'
grep -qxF "github.ts: const GH = [['gh'], ['/opt/homebrew/bin/gh'], ['/usr/local/bin/gh'], ['wsl', '-e', 'gh']]" "$T/code" || fail 'gh is started in another way'
grep -qF "const rest = ['api', '-i', '-H', \`Accept: \${accept}\`, ...(tag ? ['-H', \`If-None-Match: \${tag}\`] : []), path]" "$T/code" || fail "gh's call is not the one read"
grep '^github.ts: ' "$T/code" | grep -nE "['\"\`](-X|--method|-f|-F|--field|--raw-field|--input)" && fail 'a call carries a method, a field or an input'
grep -E '\$\.(http|agent|mcp|tool\.call|worktree)\b' "$T/code" && fail 'the panel sends or fetches in another way'
grep -E '\$\.fs\.(write|remove|mkdir|rename|copy)' "$T/code" | grep -v '^recorder.ts: ' && fail 'the panel writes a file'
grep -E 'github\.sh|lock-(take|free|renew)|connect\.sh' "$T/code" && fail "the panel reaches ViD's own scripts"
command -v claude > /dev/null 2>&1 || { echo 'panel-never-writes: the sources ok; the rest needs claude on PATH for its test kit'; exit 77; }
mkdir -p "$T/vid"; cp -R "$P/hooks" "$P/.claude-plugin" "$T/vid/"; rm -f "$T/vid/.claude-plugin/marketplace.json"
find "$T/vid/hooks" -name '*.test.ts*' ! -name github.test.tsx -exec rm -f {} +
n=$(grep -c "^test('panel-never-writes: " "$F/github.test.tsx" || true); [ "$n" = 2 ] || fail "the panel's tests hold $n of this case's, not 2"
set +e; ( cd "$T/vid" && claude plugin test "$T/vid" ) > "$T/out" 2>&1 < /dev/null; RC=$?; set -e
p=$(grep -c '^(pass) panel-never-writes: ' "$T/out" || true)
[ "$RC" = 0 ] && [ "$p" = "$n" ] && ! grep -q '^(fail)' "$T/out" || { grep -A 12 '^(fail)' "$T/out" | head -40 >&2; fail "the kit: exit $RC, $p of $n"; }
echo "panel-never-writes: ok ($(grep -c '^(pass)' "$T/out") tests of the reading)"
