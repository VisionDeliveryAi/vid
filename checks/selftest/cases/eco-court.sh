#!/bin/sh
# Purpose: selftest case — EC-2.2, the ecosystem court (docs/specs/ECOSYSTEM.md, eco-court). `ecosystem.sh court <file>`
# checks the vid-ecosystem block's form alone, one file, offline: Shop's good block (a provides: line, an interface pin, an
# outside pin) holds, silent; a file with no block is not concerned; each bad line is refused with its place and why — an
# unknown key, a second system:, no ecosystem: line, a consumes: whose package names no lowest release, a link at a short commit, a link into
# another repository, a provides: naming no requirement, an unclosed block. Run with no gh on PATH and from an empty folder
# (it reads the network and no other file). With no argument it reads the staged ARCHITECTURE.md, not the working tree.
# Through the real pre-commit hook (stub courts, fixtures/stub-courts.sh; the real lawfiles and ecosystem.sh): a bad block
# staged is refused by=ecosystem with the court's line; the good block lands as today's law commit of ARCHITECTURE.md
# (standalone); the court stays silent and does not run for a commit not staging ARCHITECTURE.md. Made-up data only.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "eco-court: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
H=0123456789abcdef0123456789abcdef01234567
L1="https://github.com/acme-eco/hub/blob/$H/interfaces/I-07/interface.md"; L2="https://github.com/acme-eco/hub/blob/$H/outside/billing.md"
good() { printf '# Shop — ARCHITECTURE\n\nThe shop sells.\n\n```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\nprovides: I-12 v1 — REQ-001 REQ-002\nconsumes: I-07 v1 >= orders-client 1.2.0 via SEAM-001 — %s\nconsumes: outside/billing via SEAM-002 — %s\n```\n' "$L1" "$L2"; }
good > "$T/good.md"
# offline and one file: no gh on PATH, run from an empty folder
mkdir "$T/empty" "$T/nobin"; for b in sh awk sed tr cat grep head mktemp rm dirname pwd cut; do p=$(command -v "$b" 2>/dev/null) && ln -s "$p" "$T/nobin/$b" 2>/dev/null || :; done
court() { ( cd "$T/empty" && PATH="$T/nobin" sh "$CHECKS/ecosystem.sh" court "$1" ) > "$T/out" 2>&1; }
court "$T/good.md" || fail 'the good block was refused'
[ ! -s "$T/out" ] || fail 'the court spoke on a good block'
printf '# Desk — ARCHITECTURE\n\nNo block here.\n' > "$T/none.md"; court "$T/none.md" || fail 'a file with no block was refused'; [ ! -s "$T/out" ] || fail 'the court spoke on a file with no block'
after() { awk -v l="$1" '{ print } /^system: shop$/ { print l }'; }   # a line put after system:
bad() { # <what> <line number> <why fragment>; $T/bad.md written
  if court "$T/bad.md"; then fail "$1: passed"; fi
  grep -qF -- "$T/bad.md:$2 — " "$T/out" || fail "$1: no line names $T/bad.md:$2"
  grep -qF -- "$3" "$T/out" || fail "$1: the refusal does not say '$3'"; }
good | after 'owner: someone' > "$T/bad.md"; bad 'an unknown key' 8 'not a line of the vid-ecosystem block'
good | after 'system: desk' > "$T/bad.md"; bad 'a second system:' 8 'a second system: line'
good | sed '/^ecosystem:/d' > "$T/bad.md"; bad 'no ecosystem: line' 5 'the block has no ecosystem: line'
good | sed 's/ >= orders-client 1.2.0/ >= orders-client/' > "$T/bad.md"; bad 'a consumes: whose package names no lowest release' 9 'consumes: is not <id> v<n> >= <package> <lowest release>'
good | sed "s#/blob/$H/interfaces#/blob/0123456/interfaces#" > "$T/bad.md"; bad 'a short commit' 9 'cites no hub blob link at a 40-hex commit'
good | sed "s#acme-eco/hub/blob/$H/outside#acme-eco/other/blob/$H/outside#" > "$T/bad.md"; bad 'another repository' 10 'not the hub acme-eco/hub'
good | sed 's/^provides: I-12 v1 — REQ-001 REQ-002$/provides: I-12 v1 — the orders/' > "$T/bad.md"; bad 'a provides: naming no requirement' 8 'names no REQ ids'
good | sed '$d' > "$T/bad.md"; bad 'an unclosed block' 10 'not closed'
# no argument: the staged ARCHITECTURE.md
mkdir "$T/r"; cd "$T/r"
. "$CHECKS/selftest/fixtures/stub-courts.sh"
cp "$CHECKS/lawfiles" "$CHECKS/ecosystem.sh" "$CHECKS/lib.sh" checks/
printf '# Shop — ARCHITECTURE\n\nThe shop sells.\n' > ARCHITECTURE.md
g add -A && g commit -qm 'the real lawfiles and ecosystem court' --no-verify
good > ARCHITECTURE.md; g add ARCHITECTURE.md; after 'system: desk' < ARCHITECTURE.md > A.x && mv A.x ARCHITECTURE.md
sh checks/ecosystem.sh court > "$T/out" 2>&1 || fail 'with no argument the court read the working tree, not the staged block'
g add ARCHITECTURE.md; if sh checks/ecosystem.sh court > "$T/out" 2>&1; then fail 'with no argument a bad staged block passed'; fi
grep -qF 'ARCHITECTURE.md:8 — a second system: line' "$T/out" || fail 'the staged refusal does not name ARCHITECTURE.md:8'
# through the hook: refused by=ecosystem; the good block lands alone
if sh checks/hooks/pre-commit > "$T/out" 2>&1; then fail 'a bad block was committed through the hook'; fi
grep -qF 'ARCHITECTURE.md:8 — a second system: line' "$T/out" || fail 'the hook does not show the court'"'"'s line'
grep -q 'refused by: .*ecosystem' "$T/out" || fail 'the hook did not refuse by ecosystem'
good > ARCHITECTURE.md; g add ARCHITECTURE.md
sh checks/hooks/pre-commit > "$T/out" 2>&1 || fail 'the good block, alone, was refused by the hook'
g commit -qm 'the block' --no-verify
stage 'code alone'; sh checks/hooks/pre-commit > "$T/out" 2>&1 || fail 'a code commit was refused'
grep -qi 'ecosystem' "$T/out" && fail 'the court spoke on a commit not staging ARCHITECTURE.md'
exit 0
