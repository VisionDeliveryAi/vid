#!/bin/sh
# Purpose: selftest case — the stage court whose own script fails to run fails, and says it could not run (SC-12). On the toy
# two-stage product (fixtures/stages.sh), three broken copies of stages.sh: a stray apostrophe in its awk program (a shell syntax
# error), an awk program that does not parse, and a variable never set. On each, `check`, `check --work`, `scope`, `stage-of`,
# `counts` and `table` exit non-zero and say the court could not run (check on stdout, as `STAGES  …`, which the planner's check
# reads as a flag; the others on stderr). Unbroken, each passes; a cut that does not hold still exits 1 with its own refusal, and a
# usage error 2, neither saying the court could not run. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/'s scripts into its scratch folder
# selftest-reads: the files checks/stages.sh — the script it copies and breaks
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/stages.sh"
fail() { echo "stages-own-failure: $*" >&2; cat "$T/out" "$T/err" >&2 2>/dev/null; exit 1; }
mkdir -p "$T/r/checks"; cd "$T/r"; git init -q; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/
st_prd; st_inv; S1='STAGE-1 | the basics | features: FEAT-01 FEAT-02'; S2='STAGE-2 | sharing | features: FEAT-03'; B='split: REQ-003 -> STAGE-2'
st_stages "$S1" "$S2" "$B" 'row: ROW-006 -> STAGE-2'; git add -A
go() { RC=0; sh checks/stages.sh "$@" > "$T/out" 2> "$T/err" || RC=$?; }
NR='could not run: its own script failed'
all() { # <what is broken, or empty>
  for a in check 'check --work' 'scope --upto 1' 'stage-of ROW-003' counts table; do go $a
    if [ -z "$1" ]; then [ "$RC" = 0 ] && ! grep -q "$NR" "$T/out" "$T/err" || fail "unbroken, \`$a\` exited $RC"; continue; fi
    [ "$RC" != 0 ] || fail "with $1, \`$a\` exited 0"
    case $a in check*) grep -q "^STAGES  the stage court $NR" "$T/out" || fail "with $1, \`$a\` does not say the court could not run" ;;
      *) grep -q "^ViD stages: the stage court $NR" "$T/err" || fail "with $1, \`$a\` does not say the court could not run" ;; esac; done; }
brk() { awk -v L="$1" '/^    # the inventory block: rows in order/ { print L; n++ } { print } END { exit n != 1 }' "$CHECKS/stages.sh" > checks/stages.sh || fail 'stages.sh holds no line to break'; }
all ''
brk "    # the row's (own) words"; all 'a stray apostrophe'
brk '    } } ) (' ; all 'an awk program that does not parse'
awk '/^resolve\(\)/ { print; print "  : \"$NEVER_SET\""; n++; next } { print } END { exit n != 1 }' "$CHECKS/stages.sh" > checks/stages.sh || fail 'stages.sh holds no resolve'; all 'a variable never set'
awk '/^resolve\(\)/ { print; print "  _z=$(echo \"$NEVER_SET\")"; n++; next } { print } END { exit n != 1 }' "$CHECKS/stages.sh" > checks/stages.sh || fail 'stages.sh holds no resolve'
for a in check 'check --work'; do go $a; [ "$RC" != 0 ] && grep -q "^STAGES  the stage court $NR" "$T/out" || fail "with a variable never set inside a substitution, \`$a\` exited $RC, or does not say the court could not run"; done
# its own refusals as before
cp "$CHECKS/stages.sh" checks/stages.sh; go check --other; [ "$RC" = 2 ] && ! grep -q "$NR" "$T/out" "$T/err" || fail "a usage error exited $RC, or says the court could not run"
st_stages "$S1" "$S2" "$B"; git add -A; go check
[ "$RC" = 1 ] && grep -q '^STAGES  ROW-006 derives from items of stages' "$T/out" && ! grep -q "$NR" "$T/out" "$T/err" || fail "a cut that does not hold exited $RC, or says the court could not run"
exit 0
