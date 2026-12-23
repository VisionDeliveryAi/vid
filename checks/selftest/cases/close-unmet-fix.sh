#!/bin/sh
# Purpose: selftest case — a step's close waits for the fix ticket of a request no test met (PT-18; the testing strategy, part O), in GitHub auto and
# in GitHub manual, on the writer's toy and the fake gh. S01's one ticket is merged and its acceptance left a line in .vid/decide/unmet: no close
# is owed while the writer owes that ticket, nor while it is out, `step` refused naming the row; once it merged, the close is owed and asked at its
# merge. A close that was out before the line came, as in a project of the release before, and is read green does not close the step: `close-waits`,
# its issue closed, said once however often it is read; it is owed again once the ticket merged, at that merge, and then closes the step. One merged
# between the run's commit and its reading is run again too. A line of another step, one already met, and one whose row is a known limit hold nothing,
# and a step closed before the line came stays closed. Env: CHECKS.
# selftest-reads: its fixtures alone — TW's toy, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
MODE=''; GS=$CHECKS/github.sh; CS=$CHECKS/close.sh; R=owner/code; TB=$(printf '\t'); D=.vid/decide; U=$D/unmet
fail() { echo "close-unmet-fix ($MODE): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
cs() { RC=0; sh "$CS" "$@" > "$T/out" 2>&1 || RC=$?; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
owed() { cs owed; [ "$RC" = 0 ] || fail 'owed failed'; ok '^close S01$'; }; free() { cs owed; [ "$RC" = 0 ] || fail 'owed failed'; no '^close S01$'; }
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
# ask: the owed close asked, its issue I and its commit A; green: its report, read
ask() { cs step S01; [ "$RC" = 0 ] || fail 'the owed close was not asked'; got; }
got() { I=$(sed -n 's/^asked \([0-9]*\) close S01$/\1/p' "$T/out"); [ -n "$I" ] || fail 'no ask'; A=$(sed -n 's/^commit: //p' "$T/gh/issues/$I/body"); }
green() { Q=req-$I-p1c1-1; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s' "$A")"; rr_put "$Q" cases-alpha.xml "$(rr_cases ROW-003=pass)"; send "$Q"; cs step S01; }
# mg <ticket>: its merge at a new commit of main, which is X
mg() { rm -rf "$T/m"; git clone -q "$T/code.git" "$T/m" 2>/dev/null; git -C "$T/m" -c user.name=a -c user.email=a@b commit -q --allow-empty -m "merge of $1"; git -C "$T/m" push -q origin HEAD:main; X=$(git -C "$T/m" rev-parse HEAD); git --git-dir=.vid/code fetch -q "$T/code.git" '+refs/heads/*:refs/heads/*' 2>/dev/null || sh "$GS" results-fetch > /dev/null 2>&1 || :
  if [ "$MODE" = manual ]; then k=step-$1-$(printf %.12s "$X"); else k=$((100 + $1)); fi; echo "$k" >> $D/merged-prs; printf '%s\t%s\t%s\t%s\n' "$k" "$1" "$X" "$X" >> $D/merges; }
# um <words> [<state> [<not handed>] [<ticket>]]: the line of ROW-003 that ticket 1's acceptance left, its key K; ft: its ticket published, its number F
um() { L="fix ROW-003 | no test shows $1 | unmet #1 of S01, sort-1"; K=$(printf '%s' "$L" | cksum | cut -d' ' -f1); [ -n "${3:-}" ] || echo "$L | stand-in: decision" >> .vid/tw/handed; printf '%s\tROW-003\t(1)\t(1)\t%s\t%s\t2026-11-09T11:00:00Z\t%s\n' "$K" "${4:-1}" "${2:-fix}" "$1" >> $U; }
ft() { gh issue create -R $R --title "Fix $K" --body fix > /dev/null; F=$(ls "$T/gh/issues" | sort -n | tail -n 1); sed "s/^- number: 1/- number: $F/; s/^- kind: skeleton/- kind: fix/" .vid/tw/out/issue-1.md > ".vid/tw/out/issue-$F.md"; printf 'published %s kind=fix step=S01 rows=ROW-003 fix=%s at=2026-11-09T12:00:00Z\n' "$F" "$K" >> .vid/tw/log; }
# back: the step as before any close
back() { rm -rf $D/close/S01 $U; grep -v '^closed S01 \|^fix ' .vid/tw/handed > "$T/h" || :; cat "$T/h" > .vid/tw/handed; grep -v ' kind=fix ' .vid/tw/log > "$T/h"; cat "$T/h" > .vid/tw/log; }
for MODE in auto manual; do T=$T0/$MODE-t; mkdir -p "$T/r"; . "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"
  tw_toy "$T/p"; sh "$GS" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p .vid/round $D .vid/tw/out; printf 'close-chunk-minutes: 20\nclose-wait-minutes: 600\n' >> .vid/tw/settings
  gh issue create -R $R --title Skeleton --body 'the skeleton' > /dev/null
  printf '# t\n\n## Header\n\n- number: 1\n- kind: skeleton\n\n## Rows\n\n> ROW-003 | behavior | a | b | n/a | x | REQ-001 | o\n- ROW-003 marks: none\n' > .vid/tw/out/issue-1.md
  printf 'published 1 kind=skeleton step=S01 rows=ROW-003 at=2026-11-09T10:00:00Z\n' >> .vid/tw/log; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
  [ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual, the self-test" at=2026-11-09T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
  mg 1; owed
  # lines that hold nothing: one met, one of a ticket of another step, one whose row is a known limit
  um 'a page is short' met there; owed; printf 'published 8 kind=step step=S02 rows=ROW-004 at=2026-11-09T10:00:00Z\nwithdrawn 8 decision=closed-outside at=2026-11-09T10:30:00Z\n' >> .vid/tw/log; um 'a page is long' fix '' 8; owed; rm $U; grep -v ' a page is long ' .vid/tw/handed > "$T/h"; cat "$T/h" > .vid/tw/handed
  um 'a page is empty'; printf 'ROW-003\tknown limit\n' > $D/state; owed; rm $D/state $U; grep -v ' a page is empty ' .vid/tw/handed > "$T/h"; cat "$T/h" > .vid/tw/handed
  # the line, its ticket still to come: not owed, refused by its row; out: neither; merged: asked at its merge, and closed
  um 'a page is lost'; sh "$CHECKS/writer.sh" due > "$T/out" 2>/dev/null; ok "^new fix $K\$"; free; cs step S01; [ "$RC" = 1 ] || fail 'a close asked before the fix ticket'; ok '^refused S01: .*ROW-003'; [ ! -d $D/close/S01 ] || fail 'a refused close wrote an ask'
  ft; free; mg "$F"; owed; ask; [ "$A" = "$X" ] || fail 'the ask is not at the merge of the fix ticket'; green; ok '^closed S01$'
  um 'a line after the close'; free; ft; free; grep -q '^closed S01 ' .vid/tw/handed || fail 'a closed step was opened'
  # a close out already as the line comes: green, it waits
  back; ask; um 'a page is late'; green; ok '^close-waits S01 ROW-003$'; ok '^close-done S01$'; no '^closed S01'; [ "$(cat "$T/gh/issues/$I/state")" = CLOSED ] || fail 'the ask read stays open'
  cs decide S01; no '^close-waits'; no '^closed S01'; free; ft; free; cs decide S01; no '^closed S01'; mg "$F"; cs decide S01; no '^closed S01'; owed; ask; [ "$A" = "$X" ] && [ -f $D/close/S01/2/ask ] || fail 'the close is not asked again at the merge of the fix ticket'; green; ok '^closed S01$'
  # its ticket merged after the run's commit, before the run is read
  back; ask; um 'a page is wide'; ft; mg "$F"; green; ok '^close-waits S01 ROW-003$'; no '^closed S01'; got; [ "$A" = "$X" ] || fail 'not asked again at the later merge, in that same call'; green; ok '^closed S01$'
  ct_posts "$MODE"; cd "$T0"; done
echo 'close-unmet-fix: ok'
