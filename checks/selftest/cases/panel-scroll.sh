#!/bin/sh
# Purpose: selftest case — a panel that changes leaves its reader where they were, as far as a kit can prove it (LIVE-PANELS §8; how the
# app holds the place is looked at, fixtures/live-look.sh): hooks/face/scroll.test.tsx alone, in a scratch copy. Convicts unless every
# piece of the two consoles has a name of its own, never its place; an entry more at the top of each list, thirty times, at a large
# project's size, changes no piece but those it names and each tab keeps its last line; a tick with nothing new to draw writes no value a
# drawing reads; a console's new title opens nothing until the console is next opened; and local develop's panel is drawn as it was.
# Gated on the plugin's hooks/face/ beside checks/ and on a claude on PATH. Env: CHECKS.
# selftest-reads: the whole tree — hooks/face/'s sources and its tests of the scrolling
set -eu
P=$(cd "$CHECKS/.." && pwd -P); F="$P/hooks/face"
[ -f "$F/register.tsx" ] || { echo 'needs the plugin'"'"'s hooks/face/'; exit 77; }
command -v claude > /dev/null 2>&1 || { echo 'needs claude on PATH for its test kit'; exit 77; }
fail() { echo "panel-scroll: $*" >&2; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/vid"; cp -R "$P/hooks" "$P/.claude-plugin" "$T/vid/"; rm -f "$T/vid/.claude-plugin/marketplace.json"
find "$T/vid/hooks" -name '*.test.ts*' ! -name scroll.test.tsx -exec rm -f {} +
set +e; ( cd "$T/vid" && claude plugin test "$T/vid" ) > "$T/out" 2>&1 < /dev/null; RC=$?; set -e
p=$(grep -c '^(pass) LIVE-PANELS §8 ' "$T/out" || true)
[ "$RC" = 0 ] && [ "$p" = 19 ] && ! grep -q '^(fail)' "$T/out" || { grep -A 12 '^(fail)' "$T/out" | head -40 >&2; fail "the kit: exit $RC, $p of 19"; }
echo "panel-scroll: $p passed"
