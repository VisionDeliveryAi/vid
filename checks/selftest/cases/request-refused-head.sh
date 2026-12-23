#!/bin/sh
# Purpose: selftest case — a test asked at a commit whose head report was refused (SP-F82), on GitHub manual's toy and the fake gh
# (fixtures/ask-pull.sh). GitHub auto: the sort asks `ROW-001 test it` at a head whose report is refused for its form; the evidence there
# names the cases that report holds, and those of the red run. At the next head, its report read, the same cases: `request not met — …`;
# a case added: no such line. With no file of cases in the refused report, the red run's names alone stand. GitHub manual the same, its report refused at the
# commit that asked. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
fail() { echo "request-refused-head: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
DS=$CHECKS/decide.sh; W='add a case that a second digest is refused'; G='ROW-001 breached test — it checks nothing'
ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'
dec() { sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1; sh "$CHECKS/results.sh" read --ticket "$N" "$@" > "$T/ev" 2> "$T/out" || fail "$S: the read failed"
  for _o in '' --post; do sh "$DS" decide --ticket "$N" "$@" $_o > "$T/out" 2>&1 || fail "$S: the decision failed"; done; }
nm() { grep -qxF "request not met — ROW-001: no test was added since $R ($W — $G)" "$T/out"; }
# GitHub manual: a report with a file that is not whole
S=manual; N=$AC_N; sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the read of the round failed'
rr_put m1 results.txt "$(printf 'by: A\ncommit: %s' "$AC_C")"; rr_put m1 u.xml "$(rr_cases ROW-001=pass ROW-012=pass | sed 's#</testsuite>##')"; ac_send m1
ac_grade "$AC_C" "$G" 'ROW-012 kept — seen'; ac_sort "$AC_C" "ROW-001 test it — $W — $G"
dec --at "$AC_C"; grep -q '^requests open' "$T/out" && ! grep -q '^report head m1' "$T/ev" || { cp "$T/ev" "$T/out"; fail 'manual: the request is not asked at a refused report'; }; R=$(printf %.12s "$AC_C")
tk_dev next; C=$(git -C "$T/dev" rev-parse HEAD); ac_report m2 A "$C" 'u.xml=ROW-001=pass ROW-012=pass'; dec --at "$C"; nm || fail 'manual: the same cases, and the request is taken as met'
# a refused report beside one that is read, at one commit: its cases are named too
rr_put m3 results.txt "$(printf 'commit: %s' "$C")"; rr_put m3 u.xml "$(rr_cases ROW-001-c=pass)"; ac_send m3; dec --at "$C"
grep -qx 'case	ROW-001	ROW-001-c' "$T/ev" || { cp "$T/ev" "$T/out"; fail 'manual: a refused report beside a read one hides its cases'; }
printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
sc() { S=$1; N=$(gh_issue "Step S03 $S"); { mn_ticket "$N" S03 step ROW-001 ROW-012; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"; printf 'published %s kind=step step=S03 rows=ROW-001,ROW-012 at=2026-11-18T09:00:00Z\n' "$N" >> .vid/tw/log
  ap_pull "t-$S" "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; H=$AP_H; h=$AP_h
  rr_put "red-$N-1" results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-001 ROW-012' "$AC_RED")"; rr_put "red-$N-1" cases-alpha.xml "$(rr_cases ROW-001=fail:a ROW-012=fail:b)"; ac_send "red-$N-1"
  rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\n%s\nROW-012 kept — seen' "$H" "$G")"; ac_send "grade-pr-$P-$h-1"; rr_put "sort-pr-$P-$h-1" sorted.txt "$(printf 'by: SR\ncommit: %s\nROW-001 test it — %s — %s' "$H" "$W" "$G")"; ac_send "sort-pr-$P-$h-1"; }
hd() { rr_put "pr-$P-$h-1" results.txt "$(printf 'by: %s\ncommit: %s' "$1" "$H")"; shift; [ $# = 0 ] || rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases "$@")"; ac_send "pr-$P-$h-1"; dec --pr "$P" --head "$H"; }
asked() { grep -q '^report head .* refused ' "$T/ev" && grep -q '^requests open' "$T/out" || fail "$S: the request is not asked at a refused report"; R=$h; ap_push "t-$S"; H=$AP_H; h=$AP_h; }
sc none; hd XX ROW-001=pass ROW-001-b=pass ROW-012=pass; grep -qx 'case	ROW-001	ROW-001-b' "$T/ev" || fail 'none: the evidence does not name the refused report'"'"'s cases'; asked
hd TM ROW-001=pass ROW-001-b=pass ROW-012=pass; nm && [ "$(sed -n 2p "$T/out")" = 'ticket: accepted' ] || fail 'none: the same cases, and the request is taken as met'
sc added; hd XX ROW-001=pass ROW-012=pass; asked; hd TM ROW-001=pass ROW-001-second=pass ROW-012=pass; ! grep -q '^request not met' "$T/out" && [ "$(sed -n 2p "$T/out")" = 'ticket: accepted' ] || fail 'added: a test added is said not to be'
sc empty; hd TM; asked; hd TM ROW-001=pass ROW-012=pass; nm || fail 'empty: with no file of cases, the red run'"'"'s names do not stand'
exit 0
