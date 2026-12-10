#!/bin/sh
# Purpose: selftest case — the placement court lets a root config file through whatever it is written in. With a
# placement map of app/ alone, a staged `tool.config.ts` at the root passes (a root config file is always allowed);
# a root `app.ts` and a `lib/tool.config.ts` (a config file under a folder the map does not hold) are still refused by
# name. Env: CHECKS.
# selftest-reads: its fixture alone — runs checks/placement.sh in its scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
fail() { echo "placement-root-config: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
g() { git -c user.email=vid@selftest -c user.name=vid "$@"; }
git init -q
printf '# project\n\n```vid-placement\napp/\n```\n' > CLAUDE.md
g add -A; g commit -qm root
printf 'export default {}\n' > tool.config.ts; g add tool.config.ts
RC=0; sh "$CHECKS/placement.sh" > "$T/out" 2>&1 || RC=$?
[ "$RC" = 0 ] || fail "a root tool.config.ts was refused ($RC)"
g reset -q tool.config.ts
mkdir lib
for f in app.ts lib/tool.config.ts; do
  printf 'export default {}\n' > "$f"; g add "$f"
  RC=0; sh "$CHECKS/placement.sh" > "$T/out" 2>&1 || RC=$?
  [ "$RC" = 1 ] && grep -q "'$f' is outside the placement map" "$T/out" || fail "$f was let through ($RC)"
  g reset -q "$f"
done
exit 0
