#!/bin/sh
# Purpose: selftest case — in GitHub auto a problem the second reviewer confirmed (a `test it` line of the sort) holds its ticket's first
# decision, once, on GitHub manual's toy switched to auto and the fake gh (fixtures/ask-pull.sh). Every run green: `not yet`, one `request
# <row> — <its words>` line, `requests open`, the head on record (.vid/decide/requested-step-<n>), the evidence naming the cases of the
# requested row alone; read again unasked, held still. A later head: the test added and green, accepted, nothing said of it; none added,
# accepted, `request not met — …`; the test red, `not yet`, not stopped for going backwards, its row not told reopened, then accepted once
# fixed; another row reopened beside it, stopped for that one. The same head asked again: accepted, the request said not met, and read
# again unasked, accepted still. A `note it` line alone holds nothing. A row failing beside it: one `not yet` with both. Decided by the
# ViD before this one (a sort read, no request said): nothing held, nothing said; accepted there, accepted still. Requests asked in GitHub
# manual, before a switch, are others: the sort's hold once. Accepted outside ViD
# while held: `decide.sh unmet` tells the line before, no fix line comes of it; with the test added it tells nothing. In GitHub manual
# the requested row red at the next commit is no stop, and unmet tells its line. dm.sh next: `not-yet` for a decision held by its
# requests alone, `wait` while the ticket is stopped (skipped where devagent/ is absent). Env: CHECKS.
# selftest-limit: 2400 s — 238 s (plugin) at a load near 8, its first measured run (a case of many tickets: room for a loaded machine)
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"
fail() { echo "auto-requests-hold: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
DS=$CHECKS/decide.sh; D=.vid/decide; W='add a case that a second digest is refused'; G='ROW-001 breached product — a second one is saved'
RQ="request ROW-001 — $W — $G"; OPEN='requests open — each request above asks for one added test, this once: a later ask is not held by it'
# dm.sh next, its list of work
if [ -d "$CHECKS/../devagent" ]; then ( mkdir "$T/dm"; T=$T/dm; DM=$CHECKS/../devagent/dev-manager/dm.sh
  git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; rr_git -C "$T/s" commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main
  gh_fake; DM_WORK=$T/work; export DM_WORK; mkdir -p "$DM_WORK/tickets"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$DM_WORK" > "$DM_WORK/dm-note.txt"
  gh issue create -R owner/code --title t1 --body x --label ticket > /dev/null; gh issue comment 1 -R owner/code --body 'vid: claimed' > /dev/null
  git -C "$T/s" checkout -q -b t-1; rr_git -C "$T/s" commit -q --allow-empty -m t-1; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/t-1; H=$(git -C "$T/s" rev-parse HEAD); gh pr create -R owner/code --head t-1 --base main --title x --body 'ticket: #1' > /dev/null
  dec() { printf 'vid: decide %s\nby: MR\n' "$H" > "$T/b"; gh pr comment 2 -R owner/code --body-file "$T/b" > /dev/null; printf 'vid: decision %s\nticket: not yet\nROW-001 accepted\n%s\n' "$H" "$2" > "$T/b"; gh pr comment 2 -R owner/code --body-file "$T/b" > /dev/null
    sh "$DM" next > "$T/out" 2>&1 || fail 'dm.sh next failed'; grep -qx "$1 1" "$T/out" || fail "dm.sh next is not $1: $2"; }
  dec not-yet "$RQ
$OPEN"
  dec wait "$RQ
$OPEN
trend — 4 of 4 decisions: 1 of 2 rows accepted
stopped — the budget is spent, 4 of 4: each row not accepted waits on the owner's ruling" ) || exit 1; fi
ac_project "$T/p" || fail 'the toy could not be made'; ac_own S03 ROW-001 ROW-012; ac_plan || fail 'the plan could not be recorded'
# GitHub manual first: the requested row red at the next commit, no stop; unmet tells the line at the request's own commit
ac_report m1 'A. Person' "$AC_C" 'u.xml=ROW-001=pass ROW-012=pass'; ac_ask "$AC_C"; ac_grade "$AC_C" "$G" 'ROW-012 kept — seen'; ac_sort "$AC_C" "ROW-001 test it — $W — $G"
ac_round accept "$AC_N"; ac_last | grep -qxF "$RQ" || fail 'manual: the request is not asked'; m12=$(printf %.12s "$AC_C")
sh "$DS" unmet --ticket "$AC_N" --at "$AC_C" > "$T/out" 2>&1 || fail 'manual: unmet failed'; [ "$(cat "$T/out")" = "request not met — ROW-001: no test was added since $m12 ($W — $G)" ] || fail 'manual: unmet does not tell the line, and it alone'
tk_dev 'a red test'; C=$(git -C "$T/dev" rev-parse HEAD); ac_report m2 'A. Person' "$C" 'u.xml=ROW-001=pass ROW-001-second=fail:two ROW-012=pass'; ac_ask "$C"; ac_round accept "$AC_N"; ac_last > "$T/out"
grep -q '^ROW-001 failing, a product failure' "$T/out" && ! grep -q '^stopped — ' "$T/out" && grep -q '^trend — 2 of 4 decisions: 1 of 2 rows accepted, 2 at ' "$T/out" && ! grep -q 'reopened' "$T/out" || fail 'manual: the requested test red stops the ticket, or its row is told reopened'
sh "$DS" unmet --ticket "$AC_N" --at "$C" > "$T/out" 2>&1 || fail "manual: unmet failed at the next commit"; [ ! -s "$T/out" ] || fail 'manual: unmet tells a request a test answers'
rm -rf $D/counts $D/halted $D/state $D/rulings   # the rows start anew for the scenes in auto
printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
# sc <scene>: a ticket of its own and its pull request. hd <case>…: the head's report. nh: a new head. srt <line>…: the one grade, and its sort
sc() { S=$1; N=$(gh_issue "Step S03 $S"); { mn_ticket "$N" S03 step ROW-001 ROW-012; printf '\n## Engines\n\n- primary: alpha\n\n## Faulted rows\n\nnone\n'; } > ".vid/tw/out/issue-$N.md"; printf 'published %s kind=step step=S03 rows=ROW-001,ROW-012 at=2026-11-18T09:00:00Z\n' "$N" >> .vid/tw/log
  case $S in green|again|red|stays|outside) ac_true "$N" || fail "$S: the ticket could not be put on record as published" ;; esac   # those a round decides
  ap_pull "t-$S" "$(printf 'ticket: #%s\n\nDecisions: none' "$N")"; P=$AP_P; H=$AP_H; h=$AP_h
  rr_put "red-$N-1" results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-001 ROW-012' "$AC_RED")"; rr_put "red-$N-1" cases-alpha.xml "$(rr_cases ROW-001=fail:a ROW-012=fail:b)"; ac_send "red-$N-1"; }
hd() { rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s' "$H")"; rr_put "pr-$P-$h-1" cases-alpha.xml "$(rr_cases "$@")"; ac_send "pr-$P-$h-1"; }
nh() { ap_push "t-$S"; H=$AP_H; h=$AP_h; }
srt() { rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\n%s\nROW-012 unclear — which page?' "$H" "$G")"; ac_send "grade-pr-$P-$h-1"; rr_put "sort-pr-$P-$h-1" sorted.txt "$(printf 'by: SR\ncommit: %s\n' "$H"; printf '%s\n' "$@")"; ac_send "sort-pr-$P-$h-1"; }
T1="ROW-001 test it — $W — $G"; N1='ROW-012 note it — a note — ROW-012 unclear — which page?'
# ask: the ask and the round's answer; in the scenes that need no round, the read and the decision it makes, as it makes them
ask() { case $S in green|again|red|stays) ap_ask "$P" "$H"; ac_round accept "$N"; [ "$RC" = 0 ] || fail "$S: the ask's round exited $RC"; cp "$T/out" "$T/rd" ;;
    *) sh "$CHECKS/github.sh" results-fetch > /dev/null; sh "$CHECKS/results.sh" read --ticket "$N" --pr "$P" --head "$H" > /dev/null 2> "$T/out" || fail "$S: the read failed"
      for _o in '' --post; do sh "$DS" decide --ticket "$N" --pr "$P" --head "$H" $_o > "$T/out" 2>&1 || fail "$S: the decision failed"; done; echo "decided $P $h $(sed -n 2p "$T/out")" > "$T/rd" ;; esac; ap_lastp "$P" > "$T/out"; }
is() { [ "$(sed -n 1p "$T/out")" = "vid: decision $H" ] && [ "$(sed -n 2p "$T/out")" = "ticket: $1" ] && grep -q "^decided $P $h ticket: $1" "$T/rd" || fail "$S: $2: not $1"; }
held() { is 'not yet' "$1"; [ "$(grep -cxF "$RQ" "$T/out")" = 1 ] && [ "$(grep -c '^request' "$T/out")" = 2 ] && grep -qxF "$OPEN" "$T/out" && [ "$(cat "$D/requested-step-$N")" = "$h" ] || fail "$S: $1: the request is not asked once, or not on record"; R=$h; }
quiet() { ! grep -q '^request' "$T/out" || fail "$S: $1: a request line"; }
unmet() { grep -qxF "request not met — ROW-001: no test was added since $R ($W — $G)" "$T/out" && [ "$(grep -c '^request' "$T/out")" = 1 ] || fail "$S: $1: the request is not said not met, once"; }
first() { sc "$1"; hd ROW-001=pass ROW-012=pass; srt "$T1" "$N1"; ask; held 'the first head'; }
# green: held once, then the test added
first green; grep -qx 'ROW-001 accepted' "$T/out" && grep -qx 'ROW-012 accepted' "$T/out" || fail 'green: the rows are not accepted'; E=.vid/results/pr-$P-$h.txt
[ "$(grep -c '^case	' "$E")" = 1 ] && grep -qx 'case	ROW-001	ROW-001' "$E" && grep -q '^finding: note — ' "$E" || fail 'green: the evidence does not name the cases of the requested row, and those alone'
c0=$(ap_replies "$P"); ac_round accept "$N"; [ "$(ap_replies "$P")" = "$c0" ] && grep -qx "decided $P $h ticket: not yet" "$T/out" || fail 'green: the same head unasked is accepted, or posted again'
nh; hd ROW-001=pass ROW-001-second=pass ROW-012=pass; ask; is accepted 'the test added'; quiet 'the test added'
# none added
first none; nh; hd ROW-001=pass ROW-012=pass; ask; is accepted 'none added'; unmet 'none added'; grep -qx 'ROW-001 accepted' "$T/out" || fail 'none: the row is not accepted'
rm -f .vid/round/read; sh "$DS" unmet --ticket "$N" --at "$H" > "$T/out" 2>&1 || fail 'none: unmet failed'; unmet 'unmet, with no read of the round'
# the same head asked again
first again; ask; is accepted 'the same head asked again'; unmet 'the same head asked again'; c0=$(ap_replies "$P"); ac_round accept "$N"; [ "$(ap_replies "$P")" = "$c0" ] && grep -qx "decided $P $h ticket: accepted" "$T/out" || fail 'again: read again unasked, it is held anew'
# the added test red, then the fix
first red; nh; hd ROW-001=pass ROW-001-second=fail:two ROW-012=pass; ask; is 'not yet' 'the test red'; quiet 'the test red'; grep -q '^ROW-001 failing, a product failure' "$T/out" && ! grep -q '^stopped — ' "$T/out" && ! grep -q 'reopened' "$T/out" || fail 'red: the ticket is stopped, or the row told reopened'
nh; hd ROW-001=pass ROW-001-second=pass ROW-012=pass; ask; is accepted 'the fix'; quiet 'the fix'
# a note alone
sc note; hd ROW-001=pass ROW-012=pass; srt "ROW-001 note it — a note — $G" "$N1"; ask; is accepted 'a note alone'; quiet 'a note alone'; [ ! -f "$D/requested-step-$N" ] && ! grep -q '^case	' ".vid/results/pr-$P-$h.txt" || fail 'note: a note is on record as a request'
# a row failing beside it
sc beside; hd ROW-001=pass ROW-012=fail:x; srt "$T1" "$N1"; ask; held 'a row failing beside'; grep -q '^ROW-012 failing' "$T/out" || fail 'beside: the failing row is not said'
nh; hd ROW-001=pass ROW-001-second=fail:two ROW-012=pass; ask; is 'not yet' 'the request red, the other fixed'; ! grep -q 'held — \|^stopped' "$T/out" || fail 'beside: the requested row is held at its first failure'
nh; hd ROW-001=pass ROW-001-second=pass ROW-012=pass; ask; is accepted 'both fixed'
sh "$DS" unmet --ticket "$N" --at "$H" > "$T/out" 2>&1 || fail 'beside: unmet failed'; [ ! -s "$T/out" ] || fail 'beside: with no read of the round, unmet goes by an earlier head of the pull request'
# decided by the ViD before: the sort read, no request said
old() { E=.vid/results/pr-$P-$h.txt; grep -v '^request: \|^case	' "$E" > "$T/e" && cat "$T/e" > "$E"; : > "$D/requested-step-$N"; }
first before; old; nh; hd ROW-001=pass ROW-012=pass; ask; is accepted 'decided before this ViD'; quiet 'decided before this ViD'
first same; old; DF=$D/pr-$P-$h.txt; grep -v '^request' "$DF" > "$T/e"; cat "$T/e" > "$DF"; ask; is accepted 'decided at this head before this ViD, not yet for another reason'; quiet 'decided at this head before this ViD'
sc stays; hd ROW-001=pass ROW-012=pass; srt "ROW-001 note it — a note — $G" "$N1"; ask; is accepted 'before'; srt "$T1" "$N1"; ac_round accept "$N"; grep -qx "decided $P $h ticket: accepted" "$T/out" || fail 'stays: a head accepted before this ViD is held'
# asked in GitHub manual before the switch, of ViD's own review: the sort's requests are others
sc switched; printf '%s\n' "$m12" > "$D/requested-step-$N"; printf 'vid: decision x\n' > "$D/step-$N-$m12.txt"; hd ROW-001=pass ROW-012=pass; srt "$T1" "$N1"; ask; held 'after a switch'
# accepted outside ViD while held: told first, and no fix line
first outside; gh pr merge "$P" -R owner/code --merge --match-head-commit "$H" > /dev/null; M=$(git --git-dir="$T/code.git" rev-parse main); sh "$CHECKS/round.sh" read > /dev/null 2>&1 || fail 'outside: the read failed'
sh "$DS" unmet --ticket "$N" --at "$M" > "$T/out" 2>&1 || fail 'outside: unmet failed'; unmet 'told before the record'; cp .vid/tw/handed "$T/h0"
ac_round accept "$N" "$M" --outside 'we took it'; grep -q "^accepted #$N .*, outside ViD" "$T/out" || fail 'outside: not recorded'; ! grep -q '^fix ' .vid/tw/handed && ! grep -qi 'unmet' .vid/tw/handed || fail 'outside: a fix line came of it'
first outside2; nh; hd ROW-001=pass ROW-001-second=pass ROW-012=pass; sh "$CHECKS/github.sh" results-fetch > /dev/null; sh "$CHECKS/round.sh" read > /dev/null 2>&1; sh "$DS" unmet --ticket "$N" --at "$M" > "$T/out" 2>&1 || fail 'outside2: unmet failed'; [ ! -s "$T/out" ] || fail 'outside2: a request a test answers is told'
# another row reopened beside the requested one: stopped for that one
first other; nh; hd ROW-001=pass ROW-001-second=fail:two ROW-012=fail:x; ask; is 'not yet' 'another row reopened'; grep -q '^stopped — it went backwards, 0 of 2 accepted, 2 before: ' "$T/out" && grep -q '; reopened: ROW-012$' "$T/out" || fail 'other: another row reopened is no stop, or the requested one is told with it'
echo 'auto-requests-hold: ok'
