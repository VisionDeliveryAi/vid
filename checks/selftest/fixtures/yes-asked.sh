# Purpose: selftest fixture — an open init that is asked for the owner's yeses (docs/specs/YES-ASKED-22-SPEC.md), for yes-asked and yes-commit. Sourced (Env: CHECKS, T).
# ya_tree <dir> [<fields of the init's start event>, else `yeses=1`]: fixtures/spec-only.sh's tree, with a PRD of three features (prd-094-good.md), nothing committed, its test list read. fa <args…>: face.sh in the session
# sess-A, its output in $T/out, its exit in RC. put <sitting>: written with a good lines file. ask <sitting> [<more of end's arguments>]: put, then ended. plan <folder> <stage lines…>: a plan of stages tried
# in .vid/tmp/<folder>, with the tree's PRD.md and INVENTORY.md; no line: the plan of one stage. hook <message> <what must hold>: a commit, `yes` when it must go in, else the words its refusal must hold.
unset VID_CALLER CODEX_THREAD_ID CLAUDECODE CLAUDE_CODE_SESSION_ID 2> /dev/null || true
. "$CHECKS/selftest/fixtures/spec-only.sh"
ya_tree() { so_tree "$1"; awk '/^## Ratifications/ { print "### 2026-08-30 — final review"; print ""; print "review: final, round 1, 0 findings, read: PRD.md ARCHITECTURE.md DECISIONS.md BASELINE.md INVENTORY.md GRADING-CHECKLIST.md"; print "" } { print }' "$CHECKS/selftest/fixtures/prd-094-good.md" > PRD.md
  mkdir -p .vid/tmp; echo "stage name=init state=start session=x ${2-yeses=1} at=2026-01-01T00:00:00Z" > .vid/metrics-events
  mkdir -p .vid/reviews; echo 'read: ROW-001 ROW-002 ROW-003 ROW-004 ROW-005 RULE-001 HOS-001 checklist' > .vid/reviews/strength-1.md; printf 'read: table\nnone\n' > .vid/reviews/strength-t.md
  sh "$CHECKS/inventory.sh" lens --read .vid/reviews/strength-1.md .vid/reviews/strength-t.md > "$T/out" 2>&1 || fail 'the readings of the toy are not kept'; }
fa() { RC=0; CLAUDE_CODE_SESSION_ID=sess-A sh "$CHECKS/face.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
lines() { case $1 in
  pause-1) printf 'section thesis\nitem T1 | A daily digest\nsection contract\nitem DIM-mech-digest | One digest a day\nrecommend | Needs it\nempty findings | none\n' ;;
  design-approval) printf 'section decides\nitem D1 | Two screens\nempty findings | none\nempty alone | none\n' ;;
  product) printf 'section product\nitem P1 | This is the product. Shall ViD record it?\nrecommend | Yes\n' ;;
  tests) printf 'section counted\nitem rows | Tests\nvalue | 3\nempty look | none\nempty kinds | none\nempty alone | none\n' ;;
  tests-review) printf 'empty findings | none\nempty alone | none\n' ;;
  stages-own) printf 'section alone\nitem S0 | A technical first stage?\n' ;;
  stages) printf 'section cuts\nitem one | Two stages\nvalue | 5 and 2\nsection stages\nitem s | All of it\nempty which | one\nempty open | none\nempty findings | none\n' ;; esac; }
put() { lines "$1" > "$T/l"; fa write "$1" "$T/l"; [ "$RC" = 0 ] && grep -q "\"sitting\":\"$1\".*\"state\":\"waiting\"" .vid/face/sitting.json || fail "$1 is not written"; }
ask() { put "$1"; fa end "$@"; [ "$RC" = 0 ] || fail "$1, asked: its end is refused"; }
plan() { _p=.vid/tmp/$1; shift; rm -rf "$_p"; mkdir -p "$_p"; cp PRD.md INVENTORY.md "$_p/"; [ $# = 0 ] || { printf '# Stages\n\n```vid-stages\n'; printf '%s\n' "$@"; printf '```\n'; } > "$_p/STAGES.md"; }
hook() { RC=0; so_commit "$1" 'Owner: A-001 as asked' > "$T/out" 2>&1 || RC=$?
  if [ "$2" = yes ]; then [ "$RC" = 0 ] || fail "$1: the commit is refused"; else [ "$RC" != 0 ] && tail -n 1 .vid/hook-times | grep -q ' by=\([^ ]*,\)*yes-asked' && grep -qF "ViD pre-commit: rejected — $2" "$T/out" || fail "$1: not refused with “$2”"; fi; }
