#!/bin/sh
# Purpose: selftest case — CONTRACTS-1 A, the contract block's court. `ecosystem.sh court <file>` checks each vid-contract block
# of the file beside its vid-ecosystem block, offline, the one file alone: a good file (a block of the system's own I-12 v1, a copy
# of I-07 v1 it consumes) holds, silent; each breach of the block's form is refused with its `ECOSYSTEM  <path>:<line> — <why>`
# line — no interface: line, a second one, an unindented line of no kind, an operation with no example, an example naming nothing,
# an example id twice, a name twice, an unclosed block, two blocks naming one version, a block whose interface: no provides: or
# consumes: line names, a block in a file with no vid-ecosystem block, the refusal's heading on stderr naming both blocks; a file
# with no block at all is not concerned.
# checks/lawfiles names `ARCHITECTURE.md vid-contract`; through the real pre-commit hook (stub courts, fixtures/stub-courts.sh;
# the real lawfiles and ecosystem.sh) a block change committed with a code file is refused as a law change, and alone it lands.
# Made-up data only. Env: CHECKS.
# selftest-reads: the files checks/lawfiles — the law file it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "contract-court: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
H=0123456789abcdef0123456789abcdef01234567
L1="https://github.com/acme-eco/hub/blob/$H/interfaces/I-07/interface.md"
eco() { printf '```vid-ecosystem\necosystem: acme-eco/hub\nsystem: shop\nprovides: I-12 v1 — REQ-001\nconsumes: I-07 v1 >= orders-client 1.2.0 via SEAM-001 — %s\n```\n' "$L1"; }
own() { printf '```vid-contract\ninterface: I-12 v1\noperation get-receipt — returns a paid order'"'"'s receipt\n  in: an order number; out: its receipt\nexample EX-1 | get-receipt\n  in: N-1; out: the receipt of N-1\n```\n'; }
copy() { printf '```vid-contract\ninterface: I-07 v1\noperation place-order — places an order\n  in: the items; out: its number\nmessage order-placed — sent when an order is kept\nexample EX-1 | place-order\n  in: SKU-9; out: N-1\nexample EX-2 | order-placed\n  after EX-1: N-1\n```\n'; }
good() { printf '# Shop — ARCHITECTURE\n\nThe shop sells.\n\n'; eco; printf '\n'; own; printf '\n'; copy; }
court() { ( cd "$T" && sh "$CHECKS/ecosystem.sh" court "$1" ) > "$T/out" 2>&1; }
good > "$T/good.md"
court "$T/good.md" || fail 'the good file (its own block and a copy) was refused'
[ ! -s "$T/out" ] || fail 'the court spoke on a good file'
printf '# Desk — ARCHITECTURE\n\nNo block here.\n' > "$T/none.md"; court "$T/none.md" || fail 'a file with no block was refused'; [ ! -s "$T/out" ] || fail 'the court spoke on a file with no block'
# ln <pattern> [<n-th>]: the line number of the n-th line of $T/bad.md matching the pattern
ln() { grep -n -- "$1" "$T/bad.md" | sed -n "${2:-1}p" | cut -d: -f1; }
bad() { # <what> <line number> <why fragment>; $T/bad.md written
  [ -n "$2" ] || fail "$1: the scene is wrong, no line to name"
  if court "$T/bad.md"; then fail "$1: passed"; fi
  grep -qF -- "ECOSYSTEM  $T/bad.md:$2 — " "$T/out" || fail "$1: no ECOSYSTEM line names $T/bad.md:$2"
  grep -qF -- "$3" "$T/out" || fail "$1: the refusal does not say '$3'"; }
after() { awk -v p="$1" -v l="$2" '{ print } $0 == p && !d { print l; d = 1 }'; }
good | sed '/^interface: I-12 v1$/d' > "$T/bad.md"; bad 'no interface: line' "$(ln '^```vid-contract')" 'no interface: line'
( cd "$T" && sh "$CHECKS/ecosystem.sh" court "$T/bad.md" ) > /dev/null 2> "$T/err" || :
grep -qF "$T/bad.md's vid-ecosystem or vid-contract block does not hold" "$T/err" || { cp "$T/err" "$T/out"; fail 'the refusal'"'"'s heading on stderr does not name the vid-contract block'; }
good | after 'interface: I-12 v1' 'interface: I-12 v2' > "$T/bad.md"; bad 'a second interface: line' "$(ln '^interface: I-12 v2')" 'a second interface: line'
good | after 'example EX-1 | get-receipt' 'owner: someone' > "$T/bad.md"; bad 'an unindented line of no kind' "$(ln '^owner: someone')" 'not a line of the vid-contract block'
good | after 'interface: I-12 v1' 'operation cancel-order — cancels an order' > "$T/bad.md"; bad 'an operation with no example' "$(ln '^operation cancel-order')" 'cancel-order has no example'
good | after 'example EX-1 | get-receipt' 'example EX-9 | refund' > "$T/bad.md"; bad 'an example naming nothing' "$(ln '^example EX-9')" 'names refund'
good | after 'example EX-1 | get-receipt' 'example EX-1 | get-receipt' > "$T/bad.md"; bad 'an example id twice' "$(ln '^example EX-1 | get-receipt' 2)" 'a second EX-1'
good | after 'interface: I-12 v1' 'message get-receipt — sent when a receipt is kept' > "$T/bad.md"; bad 'a name twice' "$(ln '^operation get-receipt')" 'get-receipt'
grep -qF 'a second' "$T/out" || fail 'a name twice: the refusal does not say it is a second'
good | sed '$d' > "$T/bad.md"; bad 'an unclosed block' "$(grep -c '' "$T/bad.md")" 'not closed'
{ good; printf '\n'; copy; } > "$T/bad.md"; bad 'two blocks naming one version' "$(ln '^```vid-contract' 3)" 'a second vid-contract block naming I-07 v1'
good | sed 's/^interface: I-12 v1$/interface: I-12 v2/' > "$T/bad.md"; bad 'a block no provides: or consumes: line names' "$(ln '^```vid-contract')" 'names I-12 v2'
{ printf '# Shop — ARCHITECTURE\n\n'; copy; } > "$T/bad.md"; bad 'a block in a file with no vid-ecosystem block' "$(ln '^```vid-contract')" 'no vid-ecosystem block'
# the block is law: a change with code refused as a law change, alone it lands
grep -qx 'ARCHITECTURE.md vid-contract' "$CHECKS/lawfiles" || fail 'checks/lawfiles does not name ARCHITECTURE.md vid-contract'
mkdir "$T/r"; cd "$T/r"
. "$CHECKS/selftest/fixtures/stub-courts.sh"
cp "$CHECKS/lawfiles" "$CHECKS/ecosystem.sh" "$CHECKS/lib.sh" checks/
good > ARCHITECTURE.md
g add -A && g commit -qm 'the real lawfiles and ecosystem court, the block' --no-verify
hook() { sh checks/hooks/pre-commit > "$T/out" 2>&1; }
sed 's/^  in: N-1; out: the receipt of N-1$/  in: N-1; out: the receipt of N-1, with its total/' ARCHITECTURE.md > A.x && mv A.x ARCHITECTURE.md
grep -q 'with its total' ARCHITECTURE.md || fail 'the scene is wrong: the block did not change'
stage 'code beside the block'; g add ARCHITECTURE.md
if hook; then fail 'a vid-contract block change committed with a code file was not refused'; fi
grep -q 'ARCHITECTURE.md (vid-contract)' "$T/out" || fail 'the refusal does not name ARCHITECTURE.md (vid-contract)'
grep -q 'refused by: .*law-standalone' "$T/out" || fail 'not refused by law-standalone'
g reset -q; g checkout -q -- app/x.txt; g add ARCHITECTURE.md
hook || fail 'the block change alone was refused'
exit 0
