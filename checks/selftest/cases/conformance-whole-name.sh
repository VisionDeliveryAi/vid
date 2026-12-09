#!/bin/sh
# Purpose: selftest case — the forbidden-word court (checks/conformance.sh) matches a term of BASELINE.md's vid-forbidden block
# only as a whole name: the character before it and the one after it, where there is one, is neither a letter, a digit, `_` nor
# `-`; case is still ignored, and a lockfile is still read. With the terms `redis`, `electron` and `express`: `"redis": "^4"`, `import redis`,
# `import REDIS`, a lockfile line `redis 4.6.0` and `require("express")` are refused; `"ioredis": "^5"`, `my_redis_cache`, `redis2`, `electron-to-chromium`
# and `expression` pass; a term holding a backslash, `Foo\Bar`, is refused as it stands. Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "conformance-whole-name: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
cd "$T"; git init -q
printf '# Baseline\n\n```vid-allowed-extensions\n.md .json .py .js .txt .lock\n```\n\n```vid-forbidden\nredis\nelectron\nexpress\n```\n' > BASELINE.md
g add -A; g commit -qm root
# one <file> <line> <want rc>: the line alone staged in the file; the court's exit must be the one wanted
one() { mkdir -p "${1%/*}"; printf '%s\n' "$2" > "$1"; g add -f "$1"; RC=0; sh "$CHECKS/conformance.sh" > "$T/out" 2>&1 || RC=$?
  [ "$RC" = "$3" ] || fail "'$2' in $1 gave $RC, not $3"; g rm -q --cached -f "$1"; rm -f "$1"; }
one app/package.json '  "redis": "^4",' 1; grep -q "forbidden term 'redis'" "$T/out" || fail 'the whole name was refused without its words'
one app/main.py 'import redis' 1
one app/main.py 'import REDIS' 1
one app/deps.lock 'redis 4.6.0' 1
one app/package.json '  "ioredis": "^5",' 0
one app/main.py 'my_redis_cache = None' 0
one app/main.py 'redis2 = None' 0
one app/package.json '  "electron-to-chromium": "^1",' 0
one app/main.js 'const app = require("express")' 1
one app/main.py 'value = expression' 0
# a term holding a backslash is read as it stands
printf '# Baseline\n\n```vid-allowed-extensions\n.md .php\n```\n\n```vid-forbidden\n%s\n```\n' 'Foo\Bar' > BASELINE.md; g add BASELINE.md; g commit -qm term
one app/main.php 'use Foo\Bar;' 1
one app/main.php 'use Foo\Barn;' 0
exit 0
