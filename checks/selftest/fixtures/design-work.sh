# Purpose: selftest fixture — a ticket-mode toy with a ratified design, for the design round's work copy and the design-follows
# notice. Sourced; env CHECKS and T. `dw_toy <dir>` builds the ticket writer's toy (tw-toy.sh, GitHub auto, the skeleton's round
# done), enters it, and commits a ratified design that joins clean: DESIGN-BRIEF.md (grammar 0.9.2; manifest C00 header, S01 form
# and saved), design/screens/ holding `S01 Save a search.dc.html` (a name with spaces), C00-shell.dc.html and tokens.css; then the
# real commit check and lawfiles, its courts stood in for (a court refuses while .vid/selftest-fail/<court> exists), on. Helpers:
# `dw_s01 <saved text>` prints S01's canvas with its saved state's text; `dw_canvas <id> <state> <req> <text>` prints a one-state
# canvas; `dw_row <id> <screen> <marker>` prints a surface row owed to a ticket; `dw_plan <row>…` writes $T/plan, the recorded plan
# block with those rows placed in S03; `dw_land <why> <words>` drafts the tree's change (review none) and lands it.
. "$CHECKS/selftest/fixtures/tw-toy.sh"
DW_S1='design/screens/S01 Save a search.dc.html'
dw_s01() { printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen S01 state=form reqs=REQ-001 -->\n<section data-element="search-form">the search field, the save button</section>\n<!-- @screen S01 state=saved reqs=REQ-001 -->\n<section data-element="saved-note">%s</section>\n</body></html>\n' "$1"; }
dw_canvas() { printf '<!doctype html>\n<html><head><link rel="stylesheet" href="tokens.css"></head><body>\n<!-- @screen %s state=%s reqs=%s -->\n<section data-element="%s-%s">%s</section>\n</body></html>\n' "$1" "$2" "$3" "$1" "$2" "$4"; }
dw_row() { printf '%s | surface | %s | anonymous | %s | The %s state, as drawn, shows what its brief row pins. | REQ-001, %s | owed: spec-only — ticket | origin: design 2026-12-05 %s\n' "$1" "$2" "$3" "$3" "$3" "$3"; }
dw_plan() { sed -n '/^```vid-plan/,/^```$/p' .vid/RUN-STATE.md | sed '1d;$d' > "$T/plan"; for r in "$@"; do
    sed "s/^\(step S03 .*rows: [^|]*HOS-005\) /\1 $r /; s/^\(needs ROW-006 .*HOS-005\) /\1 $r /" "$T/plan" > "$T/plan.n" && mv "$T/plan.n" "$T/plan"; done; }
dw_land() { printf 'none\n' > "$T/none"; sh "$CHECKS/land.sh" draft --review "$T/none" --why "$1" > "$T/dl" 2>&1 || return 1
  sh "$CHECKS/land.sh" "$(sed -n 's/^draft \([0-9]*\)$/\1/p' "$T/dl")" --words "$2" >> "$T/dl" 2>&1; }
dw_toy() {
  tw_toy "$1"; tw_skel || return 1
  printf '# JobDigest — DESIGN BRIEF\ngrammar: 0.9.2\n\n```vid-design-manifest\nC00 | default | REQ-012 | pins: the header, the footer\nS01 | form | REQ-001 | pins: the search field, the save button\nS01 | saved | REQ-001 | pins: the saved search, its address\n```\n\nThe rest of the brief.\n' > DESIGN-BRIEF.md
  mkdir -p design/screens; dw_s01 'the saved search, its address' > "$DW_S1"
  dw_canvas C00 default REQ-012 'the header, the footer' > design/screens/C00-shell.dc.html
  printf ':root { --ink: #222; }\n' > design/screens/tokens.css
  g add -A && g commit -qm 'the ratified design' || return 1
  mkdir -p checks/hooks
  for c in placement conformance imports seams inventory census design-cite prd harness; do
    printf '#!/bin/sh\n# Purpose: stub court %s\n[ ! -f .vid/selftest-fail/%s ] || { echo "%s refuses" >&2; exit 1; }\necho "%s ok"\n' "$c" "$c" "$c" "$c" > "checks/$c.sh"; done
  cp "$CHECKS/hooks/pre-commit" checks/hooks/pre-commit; cp "$CHECKS/labels.sh" checks/labels.sh; cp "$CHECKS/lawfiles" checks/lawfiles
  g add -A && g commit -qm 'the commit check and its stand-in courts' || return 1
  git config core.hooksPath checks/hooks; }
