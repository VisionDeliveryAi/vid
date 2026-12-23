#!/bin/sh
# Purpose: selftest case — a proof that cannot be made here is not tried again and again (the testing strategy, part K), in GitHub manual and,
# the toy switched, in GitHub auto (fixtures/ask-pull.sh). At a second head that reads a row `evidence missing` for the same reason, the
# decision says `again <row> — can this be shown here at all?`, and the row stays evidence missing; the first one says nothing of it, nor
# one of another reason, nor the same head decided again, nor the row once it was answered in between. Env: CHECKS.
# selftest-limit: 900 s — 10 decisions on the fake gh, at the rate of auto-requests-hold
# selftest-reads: its fixture alone — the toy, the fake gh and the records it writes
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
MODE=manual; D=.vid/decide; DS=$CHECKS/decide.sh
fail() { echo "decide-again ($MODE): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'
tk() { N=$(gh_issue 'Step S04'); { mn_ticket "$N" S04 step ROW-002 ROW-018; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"
  printf 'published %s kind=step step=S04 rows=ROW-002,ROW-018 at=2026-11-18T09:00:00Z\n' "$N" >> .vid/tw/log; P=''; }
nc() { if [ "$MODE" = manual ]; then tk_dev "more of $N"; C=$(git -C "$T/dev" rev-parse HEAD); else if [ -z "$P" ]; then ap_pull "t-$N" "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; else ap_push "t-$N"; fi; C=$AP_H; fi; h=$(printf %.12s "$C"); }
rep() { if [ "$MODE" = manual ]; then ac_report "m$N-$h" 'A. Person' "$C" "u.xml=$*"; else rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s' "$C")"; rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases "$@")"; ac_send "pr-$P-$h-1"; fi; }
ask() { if [ "$MODE" = manual ]; then AC_N=$N; ac_ask "$C"; ac_round accept "$N"; ac_last > "$T/out"; else
    sh "$CHECKS/github.sh" results-fetch > /dev/null; sh "$CHECKS/results.sh" read --ticket "$N" --pr "$P" --head "$C" > /dev/null 2> "$T/out" || fail 'the read failed'; sh "$DS" decide --ticket "$N" --pr "$P" --head "$C" --post > "$T/out" 2>&1 || fail 'the decision failed'; ap_lastp "$P" > "$T/out"; fi
  [ "$(sed -n 2p "$T/out")" = 'ticket: not yet' ] && grep -q '^ROW-018 .*evidence missing — ' "$T/out" || fail "$1: not evidence missing"; }
L='again ROW-018 — can this be shown here at all?'
none() { ! grep -q '^again ROW-018' "$T/out" || fail "$1: the question is there"; }
said() { [ "$(grep -cxF "$L" "$T/out")" = 1 ] || fail "$1: the question is not there, once"; }
runs() { tk; nc; rep ROW-002=pass; ask first; none first
  if [ "$MODE" = auto ]; then rm -f "$D/posted-pr-$P-$h"; ask 'the same head'; none 'the same head'; fi
  nc; if [ "$MODE" = manual ]; then rep ROW-002=pass ROW-018=skip; else rep ROW-002=pass ROW-018=pass; fi; ask 'another reason'; none 'another reason'
  nc; rep ROW-002=pass; ask 'the same reason'; said 'the same reason'
  printf '2026-11-19T09:00:00Z\t%s\tanswered\tas the owner said\n' "$h" >> $D/rows/ROW-018.txt; nc; rep ROW-002=pass; ask 'after an answer'; none 'after an answer'; }
runs
MODE=auto; printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
rm -rf $D/counts $D/halted $D/state $D/rows; mkdir -p $D/rows; touch $D/counts $D/halted $D/state; runs
echo 'decide-again: ok'
