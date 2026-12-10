#!/bin/sh
# Purpose: selftest case — a seam row's `shared:` field changes no court (a guard). A toy INVENTORY.md with one seam row,
# written once as is and once with `| shared: the warehouse system` after its `peer:`, in one directory. Convicts unless
# checks/inventory.sh (default, --report, --strict) and checks/seams.sh (a staged client line, the seam owed, then probed)
# print the same, less the file's path, and exit the same with the field and without it, and each reads the row (inventory.sh
# names the owed seam, seams.sh refuses its client line while owed and passes it once probed). Env: CHECKS.
# selftest-reads: its fixture alone — a toy inventory it writes; it runs the courts and reads no shipped file
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "shared-seam-courts: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
mkdir -p "$T/p/app"; cd "$T/p"; git init -q; printf '```vid-placement\napp/\n```\n' > CLAUDE.md
# inv <probe> <the field or nothing>
inv() { printf '# toy\n```vid-inventory\ngrammar: 0.9.3\nseam | SEAM-004 | orderstore | the order records | chosen: D-003 | credentials: held | probe: %s | evidence: owed | quirks: none yet | peer: outside%s | match: orderstorelib\n```\n' "$1" "$2" > INVENTORY.md; }
printf '# Purpose: the order client\nimport orderstorelib\n' > app/orders.py
for pr in owed 'probed(2026-11-02)'; do
  for v in without with; do f=''; [ "$v" = without ] || f=' | shared: the warehouse system'
    inv "$pr" "$f"; git add -A
    for m in '' --report --strict; do RC=0; sh "$CHECKS/inventory.sh" $m > "$T/$v$m" 2>&1 || RC=$?; echo "exit $RC" >> "$T/$v$m"; done
    RC=0; sh "$CHECKS/seams.sh" > "$T/$v.seams" 2>&1 || RC=$?; echo "exit $RC" >> "$T/$v.seams"
    for m in '' --report --strict .seams; do sed "s|$T/p/||g; s|$T/p||g" "$T/$v$m" > "$T/$v$m.n"; done
  done
  for m in '' --report --strict .seams; do
    cmp -s "$T/with$m.n" "$T/without$m.n" || { diff "$T/without$m.n" "$T/with$m.n" > "$T/out" || :; fail "${m:-inventory.sh} differs with shared: (probe $pr)"; }
  done
  # the toy is live: an owed seam's client line is refused, a probed one's passes
  if [ "$pr" = owed ]; then grep -q '^OWED  SEAM-004 ' "$T/with" || { cp "$T/with" "$T/out"; fail 'inventory.sh did not read the shared seam row as owed'; }
    grep -q 'SEAM-004' "$T/with.seams" && grep -qx 'exit 1' "$T/with.seams" || { cp "$T/with.seams" "$T/out"; fail "the owed seam's client line passed"; }
  else grep -qx 'exit 0' "$T/with.seams" || { cp "$T/with.seams" "$T/out"; fail "the probed seam's client line was refused"; }; fi
done
echo 'shared-seam-courts: ok'
