#!/bin/sh
# Purpose: selftest case — a label naming a screen marker says which screen code to name (BL-B2 R1, F-55 cause 2), checks/labels.sh's
# label_bad on a made-up inventory whose row marks screen P02 (marker P02/form-questions). `applies-to: P02/form-questions` is refused
# with the catch-all reason ending `; if it is a screen marker, name its screen code, P02`; `applies-to: Q99/x` (Q99 marked by no row)
# keeps today's reason, ending `or use | scope: project`, with no hint; `applies-to: P02` passes. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "label-marker-hint: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
( . "$CHECKS/labels.sh" ) > "$T/out" 2>&1 && [ ! -s "$T/out" ] || fail 'checks/labels.sh does not load'; . "$CHECKS/labels.sh"
printf '# Inventory\n\n```vid-inventory\nROW-001 | surface | P02 | anonymous | P02/form-questions | the questions form shows each question | REQ-001 | owed: spec-only — ticket\n```\n' > "$T/INVENTORY.md"
label_items "$T/INVENTORY.md" "$T/none" > "$T/items"
grep -qx P02 "$T/items" || fail 'the join does not hold P02'
bad() { printf -- '- **D-001** the form asks one question a page | why: short | enforced: convention | applies-to: %s\n' "$1" | label_bad "$T/items" > "$T/out"; }
bad 'P02/form-questions'
grep -q '^      P02/form-questions: not a screen code any INVENTORY row marks.*or use | scope: project; if it is a screen marker, name its screen code, P02$' "$T/out" \
  || fail 'the reason for P02/form-questions does not end naming the screen code P02'
bad 'Q99/x'
grep -q '^      Q99/x: not a screen code any INVENTORY row marks.*it bears on instead, or use | scope: project$' "$T/out" || fail 'Q99/x does not keep the reason as it was'
! grep -q 'if it is a screen marker' "$T/out" || fail 'Q99/x, a part before / no row marks, got the hint'
bad 'P02'
[ ! -s "$T/out" ] || fail 'applies-to: P02 was refused'
exit 0
