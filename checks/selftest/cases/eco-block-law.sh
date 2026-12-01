#!/bin/sh
# Purpose: selftest case — EC-2.1, the block is law (docs/specs/ECOSYSTEM.md, eco-block-law). checks/lawfiles names
# `ARCHITECTURE.md vid-ecosystem`; under the real pre-commit hook with stub courts (fixtures/stub-courts.sh), the real
# lawfiles and ecosystem.sh: Shop's vid-ecosystem block added beside a code change is refused as any law change
# (law-standalone, the hook naming `ARCHITECTURE.md (vid-ecosystem)`); the block alone lands; a moved pin (v1 to v2) with
# code is refused, alone it lands; a change to ARCHITECTURE.md's prose outside the block rides with code as today.
# Made-up data only. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/r"; cd "$T/r"
fail() { echo "eco-block-law: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/stub-courts.sh"
cp "$CHECKS/lawfiles" "$CHECKS/ecosystem.sh" "$CHECKS/lib.sh" checks/
printf '# Shop — ARCHITECTURE\n\nThe shop sells.\n' > ARCHITECTURE.md
g add -A && g commit -qm 'the real lawfiles and ecosystem court' --no-verify
L='https://github.com/acme-eco/hub/blob/0123456789abcdef0123456789abcdef01234567/interfaces/I-07/interface.md'
block() { printf '# Shop — ARCHITECTURE\n\nThe shop sells.\n\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\nconsumes: I-07 %s >= orders-client 1.2.0 via SEAM-001 — %s\n```\n' "$1" "$L" > ARCHITECTURE.md; }
hook() { sh checks/hooks/pre-commit > "$T/out" 2>&1; }
mixed() { # <what>: ARCHITECTURE.md already written; a code change beside it must be refused as a law change
  stage "$1"; g add ARCHITECTURE.md
  if hook; then fail "$1: a vid-ecosystem block change mixed with code was not refused"; fi
  grep -q 'ARCHITECTURE.md (vid-ecosystem)' "$T/out" || fail "$1: the refusal does not name ARCHITECTURE.md (vid-ecosystem)"
  grep -q 'refused by: .*law-standalone' "$T/out" || fail "$1: not refused by law-standalone"
  g reset -q; g checkout -q -- app/x.txt; }
alone() { g add ARCHITECTURE.md; hook || fail "$1: the block change alone was refused"; g commit -qm "$1" --no-verify; }
block v1; mixed 'the block added'; alone 'the block added'
block v2; mixed 'the pin moved'; alone 'the pin moved'
sed 's/^The shop sells\.$/The shop sells, and ships./' ARCHITECTURE.md > A.x && mv A.x ARCHITECTURE.md; stage 'prose'; g add ARCHITECTURE.md
hook || fail 'a prose change outside the block, with code, was refused'
exit 0
