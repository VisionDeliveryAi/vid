#!/bin/sh
# Purpose: selftest case — the inventory court leaves no broken-pipe line, as the census does (census-no-broken-pipe). A
# surface row whose route an app file links to on several thousand lines, and an inventory larger than a pipe's buffer
# behind a short first line; the court runs with SIGPIPE ignored, as a parent process may pass it down. Convicts unless
# it passes with the route linked (no ORPHAN) and nothing on standard error (a reader closing a pipe early, head or
# grep -q, left its writer a "Broken pipe" there); then the same for the impact reading of that inventory, committed,
# and for a --report whose probe protects a rule and whose golden row names a difference, each id written on ten long
# lines; and for the protected reading of a probe protecting a ROW id written on ten long lines (that reading, which stops
# before the control-sibling reader, alone isolates the reader of a protected ROW row), then for the court itself on it, and for one route and one cited
# test first in lists longer than a pipe's buffer. Env: CHECKS.
# selftest-reads: its fixture alone — runs checks/inventory.sh in its scratch folder
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T"
fail() { echo "inventory-no-broken-pipe: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
git init -q
mkdir -p app checks/extractors
printf '# toy\n\n```vid-placement\napp\n```\n' > CLAUDE.md
printf '#!/bin/sh\n# Purpose: toy route extractor\necho "ok /notes"\n' > checks/extractors/routes.sh
i=0; while [ $i -lt 4000 ]; do printf '<a href="/notes">notes %d</a>\n' $i; i=$((i + 1)); done > app/nav.html
{ printf '# toy\n```vid-inventory\n'
  printf 'ROW-001 | surface | /notes | anonymous | n/a | the notes page is reachable | REQ-001 | owed: prerequisite — x\n'
  printf 'ROW-002 | behavior | REQ-001 | anonymous | n/a | a note survives'; i=0; while [ $i -lt 20000 ]; do printf ' w%d' $i; i=$((i + 1)); done
  printf ' | REQ-001 | owed: prerequisite — x\n'
  printf '```\n'; } > INVENTORY.md
[ "$(wc -c < INVENTORY.md)" -gt 100000 ] || fail 'the inventory is not larger than a pipe buffer'
[ "$(wc -c < app/nav.html)" -gt 100000 ] || fail 'the links are not larger than a pipe buffer'
ST=0; ( trap '' PIPE; sh "$CHECKS/inventory.sh" > "$T/out" 2> "$T/err" ) || ST=$?
[ "$ST" -eq 0 ] || fail "the court failed (exit $ST)"
grep -q 'orphans=0' "$T/out" || fail 'the linked route was not read as linked'
[ ! -s "$T/err" ] || fail 'the court wrote to standard error'
# the impact reading of the same inventory, committed
git add -A; git -c user.email=vid@selftest -c user.name=vid commit -qm 'the toy'
ST=0; ( trap '' PIPE; sh "$CHECKS/inventory.sh" impact > "$T/out" 2> "$T/err" ) || ST=$?
[ "$ST" -eq 0 ] || fail "the impact reading failed (exit $ST)"
[ ! -s "$T/err" ] || fail 'the impact reading wrote to standard error'
# the readers of one id's line (a probe's rule, a golden row's difference), each id written on ten long lines
L=$(i=0; while [ $i -lt 3000 ]; do printf ' w%d' $i; i=$((i + 1)); done)
printf '# toy\n\n```vid-prd\nREQ-001 | functional | T0 | a person writes a note | fail-if: a saved note is lost\n```\n' > PRD.md
{ printf '# toy\n```vid-inventory\n'
  printf 'ROW-001 | behavior | REQ-001 | anonymous | n/a | a note survives | REQ-001 | owed: prerequisite — x | golden: app/nav.html | divergence: DIF-001\n'
  for i in 1 2 3 4 5 6 7 8 9 10; do
    printf 'rule | RULE-001 | every note write is logged%s | echo app | 1 | owed: prerequisite — x\n' "$L"
    printf 'difference | DIF-001 | the old list sorted by name%s | paying-step: S1\n' "$L"
  done
  printf 'hostility | HOS-001 | lose a note | protects: RULE-001 | disable: drop the save | owed: prerequisite — x\n'
  printf '```\n'; } > INVENTORY.md
ST=0; ( trap '' PIPE; sh "$CHECKS/inventory.sh" --report > "$T/out" 2> "$T/err" ) || ST=$?
[ "$ST" -eq 0 ] || fail "the report failed (exit $ST)"
[ ! -s "$T/err" ] || fail 'the report wrote to standard error'
# the protected reading, whose probe protects a ROW id written on ten long lines
{ printf '# toy\n```vid-inventory\n'
  for i in 1 2 3 4 5 6 7 8 9 10; do printf 'ROW-002 | behavior | REQ-001 | anonymous | n/a | a note is listed%s | REQ-001 | owed: prerequisite — x\n' "$L"; done
  printf 'hostility | HOS-001 | lose a note | protects: ROW-002 | disable: drop the save | owed: prerequisite — x\n'
  printf '```\n'; } > INVENTORY.md
ST=0; ( trap '' PIPE; sh "$CHECKS/inventory.sh" protected > "$T/out" 2> "$T/err" ) || ST=$?
[ "$ST" -eq 0 ] || fail "the protected reading failed (exit $ST)"
[ ! -s "$T/err" ] || fail 'the protected reading wrote to standard error'
# the court itself on that inventory: the control-sibling reader of a protected ROW row
ST=0; ( trap '' PIPE; sh "$CHECKS/inventory.sh" > "$T/out" 2> "$T/err" ) || ST=$?
grep -q '^NOTE  ROW-002 — no control sibling' "$T/out" || fail "the protected row is not read ($ST)"
! grep -v '^ViD inventory: rejected' "$T/err" || fail 'the court wrote to standard error on a protected ROW row'
# and its readers of one line of a long list (past a pipe's buffer), that line first: the routes, their rows and the paths a row may cite
W=$(printf '%0400d' 0)
{ printf '#!/bin/sh\n# Purpose: toy route extractor\n'; printf 'awk %sBEGIN { print "ok /a"; for (i = 1; i <= 250; i++) print "ok /page-%s-" i }%s\n' "'" "$W" "'"; } > checks/extractors/routes.sh
mkdir -p tests; printf '# ROW-001\n' > tests/a.sh; V=$(printf '%0200d' 0); i=0; while [ $i -lt 400 ]; do : > "tests/z-$V-$i"; i=$((i + 1)); done
{ printf '# toy\n```vid-inventory\nROW-001 | surface | /a | anonymous | n/a | the first page is reachable | REQ-001 | tests/a.sh\n'
  awk -v w="$W" 'BEGIN { for (i = 2; i <= 250; i++) printf "ROW-%d | behavior | /page-%s-%d | anonymous | n/a | a page | REQ-001 | later: v2\n", i, w, i; print "```" }'; } > INVENTORY.md
git add -A
ST=0; ( trap '' PIPE; sh "$CHECKS/inventory.sh" > "$T/out" 2> "$T/err" ) || ST=$?
grep -q "^GAP  route /page-$W-1 " "$T/out" && ! grep -q "^GAP  route /a \|^GAP  ROW-001 " "$T/out" || fail "the long lists were not read ($ST)"; ! grep -v '^ViD inventory: rejected' "$T/err" || fail 'the court wrote to standard error on long lists'
exit 0
