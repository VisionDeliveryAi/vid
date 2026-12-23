#!/bin/sh
# Purpose: selftest case — a failure or case the owner gave up (`limit: A-NNN (2)` beside its row in PLAN.md; the testing strategy, part K) stands in
# the row's ticket under *Not shown here*, with the answer that gave it up, in GitHub auto and GitHub manual (fixtures/life.sh). With no such
# part the ticket has no section, as before. The row stays in the ticket, and the test author's `later: A-NNN` is an end for that part. An item of the same
# part on record is not said twice. Given up once the ticket is out, it is told: by one note in GitHub auto, by the next amendment in GitHub manual. Env: CHECKS.
# selftest-reads: the toy its fixture builds, and devagent/test-manager/cases.sh where the plugin has it
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; M=''
. "$CHECKS/selftest/fixtures/life.sh"
fail() { echo "waived-part-told: $M: $*" >&2; cat "$T/out" "$T/werr" "$T/post" 2> /dev/null | tail -n 40 >&2; exit 1; }
ns() { lf_part "$1" 'Not shown here'; }
waive() { pt_after 'standing work' "ROW-001 | limit: A-001 $1"; g add -A; g commit -qm "the owner gives up $1"; lf_apply; tw_ratify 'Yes, leave that out' || fail 'no ratification'; }
L2='- ROW-001 (2), one search gets two digests on the same day: given up by the product owner, in the answer A-001; no test of it is asked.'
L3='- ROW-001 [3], the mail service sends one digest twice: given up by the product owner, in the answer A-001; no test of it is asked.'
for M in auto manual; do lf_toy "$T0/$M"; cp PLAN.md "$T/plan"
  sh "$CHECKS/github.sh" spec-export > "$T/out" 2>&1 && tw_start S02 || fail 'S02 was not started'; F=$(sh "$CHECKS/writer.sh" write step S02 2> "$T/werr") || fail 'S02 was not written'; ! grep -q 'Read this first' "$F" || fail 'a ticket with nothing given up has the section'
  waive '(2)[3]'; { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > "$T/out" 2>&1 || fail 'no export'; F=$(sh "$CHECKS/writer.sh" write step S02 2> "$T/werr") || fail 'S02 was not written'; cp "$F" "$T/out"
  [ "$(ns "$F")" = "$L2
$L3" ] && grep -q '^> ROW-001 | ' "$F" || fail 'the parts given up are not told'
  C=$CHECKS/../devagent/test-manager/cases.sh; if [ -f "$C" ]; then { printf 'ROW-001 (1) | fails: t1\nROW-001 (2) | later: A-001\nROW-001 [1] | tried: t1\nROW-001 [2] | tried: t2\nROW-001 [3] | later: A-001\n'; } > "$T/cases.txt"
    sh "$C" "$F" "$T/cases.txt" > "$T/out" 2>&1 || :; ! grep -q 'ROW-001' "$T/out" || fail 'the answer is no end for a part given up'; fi
  printf 'ROW-001\t(2)\tS04\truled\ta day must pass\tthe owner: leave it\nROW-001\t[2]\tS04\topen\ta day must pass\t-\n' > .vid/plan/later; F=$(sh "$CHECKS/writer.sh" write step S02 2> "$T/werr") || fail 'S02 was not written'; cp "$F" "$T/out"
  [ "$(ns "$F" | grep -c '(2)')" = 1 ] && ns "$F" | grep -qxF -- "$L2" && ns "$F" | grep -q '^- ROW-001 \[2\], .* Shown at step S04\.$' || fail 'a part on record too is said twice, or another is lost'; rm .vid/plan/later
  # given up once the ticket is out
  cat "$T/plan" > PLAN.md; g commit -qam 'nothing given up'; lf_apply; tw_ratify 'Yes, as before' || fail 'no ratification'; { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > "$T/out" 2>&1 || fail 'no export'; tw_post step S02 || fail "S02's ticket failed"; N=$TW_N
  waive '(2)'; { sh "$CHECKS/github.sh" spec-export && sh "$CHECKS/github.sh" tw-sync; } > /dev/null 2>&1 || fail 'no export'; sh "$CHECKS/writer.sh" due > "$T/out" 2>&1 || fail 'due failed'
  if [ "$M" = auto ]; then grep -qx "note $N" "$T/out" && ! grep -q "^amend $N" "$T/out" || fail 'a part given up owes no note'; sh "$CHECKS/github.sh" tw-act note "$N" > "$T/out" 2>&1 || fail 'the note could not be posted'
    X=$T/gh/issues/$N/comments; X=$X/$(ls "$X" | sort -n | tail -n 1); cp "$X" "$T/out"; grep -qxF -- "- Not shown here, added: ${L2#- }" "$X" || fail 'the note does not tell it'
  else F=$(sh "$CHECKS/writer.sh" write amend "$N" 2> "$T/werr") || fail 'the amendment was not written'; [ "$(ns "$F")" = "$L2" ] || fail 'the amendment does not tell it'; fi; cd "$T0"; done
echo 'waived-part-told: ok'
