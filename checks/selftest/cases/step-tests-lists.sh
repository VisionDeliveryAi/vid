#!/bin/sh
# Purpose: selftest case — a ticket's two lists of older tests (docs/specs/STEP-TESTS-SPEC.md, R1, R4, R5, R7), as the writer makes them and the
# decision reads them. On the ticket writer's toy: both lists of a step's, a fix, a reached and a task ticket together are, row by row, the one
# whole list the same ticket has in the old form, read as the closes read them (lib.sh tkrows); a check of a product-wide rule runs at the ticket at
# 30 s, with no time known and with cases of 0 s, is left at 31 s, and at 31 s runs all the same once a ruling reaches it; an old ticket amended
# keeps one list, and so does a task written once its stage's candidate is named, or serving no stage; a row accepted once and red now is left to the
# closes, in a step's ticket and in a task's, one never accepted is on no list, and an old ticket takes in neither. A ticket of any
# kind keeps one whole list, but for a row red now, once a step of its rows is closed, and two while they are open, whatever full run is named (docs/specs/FLOW-WAITS-SPEC.md, A4); a test of a later stage is never left; its amendment names the rows that came to it. On the results toy: a left row that a
# report shows red, or names on retested:, is on the ticket's list for good: missing at the next head, through a second pull request too, it holds
# the ticket, and shown green it lets it go; the decision's last line counts the rows left. A left row's record survives a save and a restore. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/task.sh — a task's file and its helpers
set -eu
unset CLAUDE_CODE_SESSION_ID VID_SAVE_AT VID_LOCK_COLD 2>/dev/null || true
T0=$(mktemp -d); T=$T0/a; mkdir -p "$T"; trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
fail() { echo "step-tests-lists: $*" >&2; cat "$T/out" "$T/werr" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/tw-toy.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
. "$CHECKS/lib.sh"
W=$CHECKS/writer.sh; GS=$CHECKS/github.sh; RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; TAB=$(printf '\t'); L='Left to the closes'
part() { awk -v s="## $2" '$0 == s { on = 1; next } on && /^## / { exit } on' "$1" | sed -n 's/^- \([A-Z]*-[0-9]*\).*/\1/p' | paste -sd ' ' -; }
is() { [ "$(part "$1" "$2")" = "$3" ] || fail "$4: $2 holds $(part "$1" "$2"), not $3"; }
# one <n> <file>: ticket n in the old form, as it went out before: the same ticket written again from a file without the section
one() { F=.vid/tw/out/issue-$1.md; cp "$F" "$T/keep"; awk -v s="## $L" '/^## / { o = ($0 == s) } !o' "$T/keep" > "$F"; F1=$(sh "$W" write amend "$1" 2> "$T/werr") || fail "#$1 in the old form could not be amended"; ! grep -qx "## $L" "$F1" || fail "#$1, out with one list, was amended with two"; cp "$F1" "$2"; cat "$T/keep" > "$F"; }
# both <file with two> <file with one> <what>: the closes read the same rows from both
both() { a=$( { part "$1" 'Regression rows'; part "$1" "$L"; } | tr ' ' '\n' | grep . | sort -u | paste -sd ' ' -); b=$(part "$2" 'Regression rows' | tr ' ' '\n' | sort -u | paste -sd ' ' -); [ -n "$b" ] && [ "$a" = "$b" ] || fail "$3: its two lists hold $a, and one whole list $b"
  [ "$(tkrows "$1" | grep -v '^TASK-' | sort -u)" = "$(tkrows "$2" | grep -v '^TASK-' | sort -u)" ] || fail "$3: a close reads other rows from two lists than from one"; }
tw_toy "$T/toy"; sed '/^ROW-003 /s/$/ | cases: [1] one address; [2] an address with a plus sign/' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; g commit -qam cases; tw_ratify 'Yes, publish it' || fail 'no ratification'
tw_skel || fail 'the skeleton round failed'; tw_start S02 || fail 'S02 was refused'; tw_post step S02 || fail "S02's ticket was refused"
is "$TW_F" "$L" 'ROW-003 ROW-004' "S02's ticket"; grep -qx "Not run on this ticket, and not passed here. The next close that covers this ticket, its step's or its stage's, runs each of them, and does not end while one is red." "$TW_F" || fail 'the sentence of the section'
for r in 'ROW-001 accepted' 'ROW-005 accepted' 'ROW-008 accepted' 'ROW-012 accepted' 'ROW-013 accepted' 'ROW-015 accepted' 'ROW-016 accepted' 'HOS-001 accepted fault-proven' 'HOS-002 accepted' 'SEAM-002 owed' 'DIF-002 owed' 'RULE-001 accepted' 'RULE-002 accepted' 'RULE-003 accepted' 'RULE-004 accepted' 'RULE-005 accepted'; do tw_hand "row $r"; done
tw_closed S02 owed; tw_close "$TW_N"; sh "$GS" tw-sync > /dev/null 2>&1
# the times: the report behind S02's decision, on the code repository: RULE-001 30 s, RULE-002 31 s in two cases, RULE-003 no time, RULE-004 cases of 0 s
H=$(git --git-dir="$T/code.git" rev-parse main); H12=$(printf %s "$H" | cut -c1-12); I=pr-20-$H12-1
rs() { git -C "$T" init -q "$T/x$1"; cp -R "$T/r/pr-20-$H12-$1" "$T/x$1/"; git -C "$T/x$1" add -A; rr_git -C "$T/x$1" commit -qm r; git -C "$T/x$1" push -q "$T/code.git" "HEAD:refs/heads/vid-results/pr-20-$H12-$1"; }
rr_put "$I" cases-chromium.xml '<testsuite name="t"><testcase name="RULE_001_every_page" time="30"/><testcase name="RULE-002 a" time="16"/><testcase name="RULE-002 b" time="15"/><testcase name="RULE-003 x"/><testcase name="RULE-004 x" time="0"/><testcase name="RULE-004 y" time="0.0"/><testcase name="RULE-005 x" time="1"/><testcase name="HOS-001 x" time="2"/></testsuite>'; rr_put "$I" results.txt "$(printf 'by: TM\ncommit: %s' "$H")"; rs 1
# a second attempt that names another commit, which no decision read, and a third that holds one row: each other row's time is the first's
I=pr-20-$H12-2; rr_put "$I" cases-chromium.xml '<testsuite name="t"><testcase name="RULE-001 x" time="99"/><testcase name="RULE-002 x" time="1"/></testsuite>'; rr_put "$I" results.txt "$(printf 'by: TM\ncommit: %s' 0123456789abcdef0123456789abcdef01234567)"; rs 2
I=pr-20-$H12-3; rr_put "$I" cases-chromium.xml '<testsuite name="t"><testcase name="RULE-005 x" time="2"/></testsuite>'; rr_put "$I" results.txt "$(printf 'by: TM\ncommit: %s' "$H")"; rs 3
sh "$GS" results-fetch > "$T/out" 2>&1 || fail 'the reports were not fetched'; mkdir -p .vid/decide .vid/results; for r in RULE-001 RULE-002 RULE-003 RULE-004 RULE-005 HOS-001; do printf '2026-11-09T10:00:00Z\t20\t%s\t%s\taccepted\n' "$H12" "$r" >> .vid/decide/log; done
printf 'ticket 2, pull request 20, head %s\nreport head %s read: chromium 8 passed, 0 failed, 0 errored, 0 skipped;\n' "$H" "$I" > ".vid/results/pr-20-$H12.txt"
# a step's ticket; ROW-003, which it would leave to the closes, has an item it shows, so it runs at the ticket, and stays on the other list too: when the item goes, the closes still run it
sh "$CHECKS/plan.sh" later 'ROW-003:[2]' S03 'only the mail page shows it' > "$T/out" 2>&1 || fail 'the item was refused'
tw_start S03 || fail 'S03 was refused'; tw_post step S03 || fail "S03's ticket was refused"; N3=$TW_N; F3=$TW_F
is "$F3" 'Regression rows' 'HOS-001 RULE-004 RULE-005 ROW-003' "S03's ticket"; case " $(part "$F3" "$L") " in *' ROW-001 '*) fail 'a plain accepted row is listed' ;; *' ROW-003 '*' ROW-005 '*) ;; *) fail 'the journey, or a row the ticket shows an item of, is not left' ;; esac
one "$N3" "$T/one"; both "$F3" "$T/one" "S03's ticket"
# a rule's time, and a ruling that reaches the slow one: S04's ticket
tw_hand 'row ROW-002 accepted'; tw_closed S03 accepted; tw_close "$N3"; sh "$GS" tw-sync > /dev/null 2>&1; tw_start S04 || fail 'S04 was refused'; tw_post step S04 || fail "S04's ticket was refused"; F4=$TW_F; N4=$TW_N
for r in RULE-001 RULE-003 RULE-005; do case " $(part "$F4" 'Regression rows') " in *" $r "*) ;; *) fail "$r, quick or of no known time, does not run at the ticket" ;; esac; done
case " $(part "$F4" "$L") " in *' RULE-002 '*) ;; *) fail 'a check of 31 s runs at the ticket' ;; esac
one "$N4" "$T/one"; both "$F4" "$T/one" "S04's ticket"
# an old ticket amended for good keeps its one list
O4=.vid/tw/out/issue-$N4.md; cp "$O4" "$T/new"; cp "$T/one" "$O4"; FO=$(sh "$W" write amend "$N4" 2> "$T/werr") || fail 'the old ticket was not amended'; ! grep -qx "## $L" "$FO" || fail 'an old ticket has two lists'; [ "$(part "$FO" 'Regression rows')" = "$(part "$T/one" 'Regression rows')" ] || fail "an old ticket's list changed"; cat "$T/new" > "$O4"
# a ticket with two lists written again once a check of it takes 40 s: the amendment's comment names the row apart, now left to the closes
rr_put "pr-21-$H12-1" cases-chromium.xml '<testsuite name="t"><testcase name="RULE-001 x" time="40"/></testsuite>'; rr_put "pr-21-$H12-1" results.txt "$(printf 'by: TM\ncommit: %s' "$H")"; mkdir "$T/x21"; cp -R "$T/r/pr-21-$H12-1" "$T/x21/"; git -C "$T/x21" init -q; git -C "$T/x21" add -A; rr_git -C "$T/x21" commit -qm r; git -C "$T/x21" push -q "$T/code.git" "HEAD:refs/heads/vid-results/pr-21-$H12-1"; sh "$GS" results-fetch > /dev/null 2>&1
printf '2026-11-09T11:00:00Z\t21\t%s\tRULE-001\taccepted\n' "$H12" >> .vid/decide/log; printf 'ticket 3, pull request 21, head %s\nreport head pr-21-%s-1 read: chromium 1 passed, 0 failed, 0 errored, 0 skipped;\n' "$H" "$H12" > ".vid/results/pr-21-$H12.txt"
FA=$(sh "$W" write amend "$N4" 2> "$T/werr") || fail "S04's ticket was not written again"; grep -hq '^tell Rows to run again: none added; none left out; RULE-001 now left to the closes\.$' .vid/tw/out/* || { grep -h 'Rows to run' .vid/tw/out/* > "$T/out"; fail 'the amendment does not say the row is now left to the closes'; }
for r in RULE-001 RULE-002; do case " $(part "$FA" "$L") " in *" $r "*) ;; *) echo "left: $(part "$FA" "$L")" > "$T/out"; fail "the amended ticket does not leave $r" ;; esac; done
grep -v "${TAB}21${TAB}" .vid/decide/log > "$T/l"; cat "$T/l" > .vid/decide/log
# red <file> <what>: ROW-005 failing and ROW-006 held, each accepted once, are left to the closes and run nowhere here; ROW-007, never accepted, is on no list
red() { for r in ROW-005 ROW-006; do case " $(part "$1" "$L") " in *" $r "*) ;; *) echo "left: $(part "$1" "$L")" > "$T/out"; fail "$2 does not leave $r, red now" ;; esac; done
  case " $(part "$1" 'Regression rows') " in *' ROW-005 '*|*' ROW-006 '*) fail "$2 runs a row that is red now" ;; esac; case " $(part "$1" "$L") $(part "$1" 'Regression rows') " in *' ROW-007 '*) fail "$2 lists a row never accepted" ;; esac; }
reds() { cp .vid/tw/handed "$T/hs"; printf 'ROW-005\nROW-006\n' > .vid/decide/record; tw_hand 'row ROW-005 failing'; tw_hand 'row ROW-006 held'; tw_hand 'row ROW-007 failing'; }; unreds() { cat "$T/hs" > .vid/tw/handed; rm -f .vid/decide/record; }
reds; FR=$(sh "$W" write amend "$N4" 2> "$T/werr") || fail "S04's ticket was not written while rows are red"; red "$FR" "S04's ticket"
one "$N4" "$T/o1"; ! grep -q '^- ROW-00[567]$' "$T/o1" || fail 'an old ticket takes in a row that is red now'; unreds
# R9, as docs/specs/FLOW-WAITS-SPEC.md (A4) has it. whole <file> <n> <what>: ticket n as written now leaves no row, and its regression rows are the one whole list
whole() { cp "$1" "$T/w0"; is "$T/w0" "$L" '' "$3"; one "$2" "$T/w1"; both "$T/w0" "$T/w1" "$3"; }   # a copy: the old form is written at the same path
# told <file> <n> <what>: the amendment's comment names each row that was left on ticket n as it stands and runs now
told() { _w=$(part ".vid/tw/out/issue-$2.md" "$L" | tr ' ' '\n' | grep -vxF -f "$(part ".vid/tw/out/issue-$2.md" 'Regression rows' | tr ' ' '\n' > "$T/rr"; echo "$T/rr")" | sort | paste -sd ' ' -); _g=$(sed -n 's/^tell Rows to run again: \(.*\) added; none left out\.$/\1/p' "${1%.md}.meta" | tr ' ' '\n' | sort | paste -sd ' ' -)
  [ -n "$_w" ] && [ "$_g" = "$_w" ] || { cat "${1%.md}.meta" > "$T/out"; fail "$3: the comment names $_g, not $_w"; }; }
am() { FM=$(sh "$W" write amend "$1" 2> "$T/werr") || fail "#$1 was not written again: $2"; }
# S04's ticket, its step open: it leaves the same rows whatever full run is named, by its stage's candidate line, a later stage's, or the file alone; a row red now stays left
am "$N4" 'none named'; L4=$(part "$FM" "$L"); [ -n "$L4" ] || fail "S04's ticket leaves nothing"
for c in 'candidate 1' 'candidate 2' file; do cp .vid/tw/handed "$T/hc"; if [ "$c" = file ]; then mkdir -p .vid/decide/stage/1/1; : > .vid/decide/stage/1/1/named; else tw_hand "$c"; fi
  am "$N4" "$c"; is "$FM" "$L" "$L4" "S04's ticket, $c"; one "$N4" "$T/one"; both "$FM" "$T/one" "S04's ticket, $c"
  reds; am "$N4" "$c, rows red"; red "$FM" "S04's ticket, $c"; unreds; rm -rf .vid/decide/stage/1; cat "$T/hc" > .vid/tw/handed; done
am "$N4" 'as before'; [ -n "$(part "$FM" "$L")" ] || fail "S04's ticket leaves nothing with no full run named"
# opened: S02 and S03 not closed, as at a red close of theirs; reclosed: closed again
opened() { cp .vid/tw/handed "$T/ho"; grep -v '^closed S0[23] ' "$T/ho" > .vid/tw/handed; }; reclosed() { tw_hand 'closed S02'; tw_hand 'closed S03'; }
# a fix ticket, and a reached one: two lists while the step of their rows is open, one whole list once it is closed, with no full run named, and once one is
opened
FL='fix ROW-001 | ROW-001: x in chromium | close #90 of S02: none'; tw_hand 'row ROW-001 failing'; tw_hand "$FL"; tw_post fix "$(printf '%s' "$FL" | cksum | cut -d' ' -f1)" || fail 'the fix ticket was refused'
[ -n "$(part "$TW_F" "$L")" ] && [ -n "$(part "$TW_F" 'Regression rows')" ] || fail 'the fix ticket has not both lists'; one "$TW_N" "$T/one"; both "$TW_F" "$T/one" 'the fix ticket'; NF=$TW_N
tw_hand 'reached RULE-002 REQ-001'; tw_hand 'reached ROW-008 REQ-001'; tw_post reached || fail 'the reached ticket was refused'; case " $(part "$TW_F" 'Regression rows') " in *' RULE-002 '*) ;; *) fail 'a slow check a ruling reached does not run at its ticket' ;; esac
case " $(part "$TW_F" 'Regression rows') " in *' ROW-008 '*) ;; *) fail 'a reached plain row does not run at its ticket' ;; esac; one "$TW_N" "$T/one"; both "$TW_F" "$T/one" 'the reached ticket'; NR=$TW_N; [ -n "$(part "$TW_F" "$L")" ] || fail 'the reached ticket leaves nothing while its steps are open'
cp .vid/tw/handed "$T/hc"; tw_hand 'candidate 1'; for n in "$NF" "$NR"; do am "$n" 'its full run named'; [ -n "$(part "$FM" "$L")" ] || fail "#$n, its step open, leaves nothing once its stage's full run is named"; done; cat "$T/hc" > .vid/tw/handed
reclosed; for n in "$NF" "$NR"; do am "$n" 'its step closed'; whole "$FM" "$n" "#$n, its step closed"; am "$n" 'its step closed'; told "$FM" "$n" "#$n, its step closed"; done
# a task ticket: two lists before its stage's candidate is named; one whole list, and none left, once it is, or when it serves no stage
. "$CHECKS/selftest/fixtures/task.sh"; tsk() { F=$(sh "$W" write task "$1" 2> "$T/werr" | tail -n 1); [ -n "$F" ] || fail "the task $1 was not written"; cp "$F" "$2"; sh "$W" check "$2" > "$T/out" 2>&1 || :; }
tk_file t1 'stage 1' 'Make the deploy finish' 'A deploy finishes every step.'; tk_file t2 none 'Make the deploy finish' 'A deploy finishes every step.'; tsk t1 "$T/t1"; tsk t2 "$T/t2"
reds; tsk t1 "$T/t4"; red "$T/t4" 'the task'; unreds
mkdir -p .vid/decide/stage/1/1; : > .vid/decide/stage/1/1/named; tsk t1 "$T/t3"; rm -rf .vid/decide/stage/1
is "$T/t1" 'Regression rows' 'RULE-001 RULE-003 HOS-001 RULE-004 RULE-005' 'the task'; case " $(part "$T/t1" "$L") " in *' RULE-002 '*) ;; *) fail 'the task leaves no slow check' ;; esac
for x in t2 t3; do [ -z "$(part "$T/$x" "$L")" ] && grep -qx "## $L" "$T/$x" || fail "$x: a task no full run is to come for leaves rows"; both "$T/t1" "$T/$x" 'the task ticket'; done
# a row left that a report shows red: its record goes with a save and comes back with a restore
rep() { rm -rf "$T/r/$1"; rr_put "$1" results.txt "$(printf 'by: TM\ncommit: %s' "$2")"; I0=$1; shift 2; rr_put "$I0" cases-chromium.xml "$(rr_cases "$@")"; rm -rf "$T/x"; mkdir "$T/x"; cp -R "$T/r/$I0" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; rr_git -C "$T/x" commit -qm r; git -C "$T/x" push -q "$T/code.git" "HEAD:refs/heads/vid-results/$I0"; sh "$GS" results-fetch > /dev/null 2>&1; }
hd() { ( cd "$T/dev" && git -c user.name=a -c user.email=a@b commit -q --allow-empty -m "$1" && git push -q origin main ); H=$(git --git-dir="$T/code.git" rev-parse main); H12=$(printf %s "$H" | cut -c1-12); }
hd h1; rep "pr-30-$H12-1" "$H" RULE-001=pass ROW-005=fail:gone; sh "$RS" read --ticket "$N4" --pr 30 --head "$H" > "$T/out" 2>&1 || fail 'the report was not read'; grep -q "^ROW-005${TAB}regression${TAB}n/a${TAB}failed" "$T/out" || fail 'a left row a report shows red is no regression row of the ticket'
sh "$GS" state-save > "$T/out" 2>&1 || fail 'the save failed'; mkdir "$T/b"; cd "$T/b"; sh "$GS" state-restore owner/code-spec > "$T/out" 2>&1 || fail 'the restore failed'; sh "$GS" results-fetch > /dev/null 2>&1
cp "$T/toy/.vid/tw/out/issue-$N4.md" .vid/tw/out/ 2>/dev/null || :; hd2() { cd "$T/toy"; hd "$1"; cd "$T/b"; }; hd2 h2; rep "pr-31-$H12-1" "$H" RULE-001=pass
sh "$RS" read --ticket "$N4" --pr 31 --head "$H" > "$T/out" 2>&1 || fail 'the restored folder read no report'; grep -q "^ROW-005${TAB}regression${TAB}n/a${TAB}missing" "$T/out" || fail 'after a save and a restore, through a second pull request, the row the ticket broke is no longer asked'
# a follow-up of S04, its step open and its stage's full run named, two lists; an accepted row of a later stage on the first, never left; closed, the whole list; then a step of the next stage, which leaves its rows
cd "$T/toy"; tw_close "$N4"; for n in "$NF" "$NR"; do tw_close "$n"; done; sh "$GS" tw-sync > /dev/null 2>&1; sed '/^ROW-002 /s/$/ | cases: [1] one; [2] two/' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; awk '{ print } /^row: ROW-004 -> / { print "row: RULE-002 -> STAGE-2" }' STAGES.md > "$T/i"; cat "$T/i" > STAGES.md; g commit -qam more; pt_rs 's/^\(step S03 .*\) RULE-001\.\.RULE-003 /\1 RULE-001 RULE-003 /; s/^\(step S05 .*rows: ROW-017\) /\1 RULE-002 /'; sh "$CHECKS/plan.sh" change other 'RULE-002 waits for stage 2' --trigger initial --expect 'S05 holds it' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'no second ratification'
sh "$GS" spec-export > /dev/null 2>&1; FU=$(sh "$W" write step S04 2> "$T/werr") || fail 'the follow-up was not written'; [ -n "$(part "$FU" "$L")" ] || fail 'the follow-up leaves nothing with no full run named'
tw_hand 'candidate 1'; FU=$(sh "$W" write step S04 2> "$T/werr") || fail 'the follow-up was not written'; [ -n "$(part "$FU" "$L")" ] || fail 'the follow-up leaves nothing once a full run is named'
case " $(part "$FU" 'Regression rows') " in *' RULE-002 '*) ;; *) fail "a slow test of a later stage does not run at the ticket" ;; esac; case " $(part "$FU" "$L") " in *' RULE-002 '*) fail 'a test of a later stage is left' ;; esac
cp .vid/tw/handed "$T/hc"; tw_closed S04; FU=$(sh "$W" write step S04 2> "$T/werr") || fail 'the follow-up was not written'; cat "$T/hc" > .vid/tw/handed; is "$FU" "$L" '' 'the follow-up'; case " $(part "$FU" 'Regression rows') " in *' ROW-003 ROW-004 '*) ;; *) fail 'the follow-up runs not the whole list' ;; esac
tw_closed S04; tw_hand 'row ROW-001 accepted'; tw_hand 'staged 1'; tw_start S05 || { cat "$T/start" > "$T/out"; fail 'S05 was refused'; }; FU=$(sh "$W" write step S05 2> "$T/werr") || fail "S05's ticket was not written"; [ -n "$(part "$FU" "$L")" ] || fail "a step of the next stage leaves nothing"
# the results toy, decided head by head: #3 leaves ROW-009, a golden-path row, and ROW-008 and ROW-007
T=$T0/c; mkdir -p "$T"; cd "$T0"; . "$CHECKS/selftest/fixtures/tickets.sh"; rr_hold; rr_good
awk '$0 == "## Regression rows" { print; print "\nnone\n\n## Left to the closes\n\nNot run.\n\n- ROW-007\n- ROW-008\n- ROW-009\n"; s = 1; next } /^## / { s = 0 } !s' .vid/tw/out/issue-3.md > "$T/i"; cat "$T/i" > .vid/tw/out/issue-3.md; cp -R .vid "$T/vid0"
OK='ROW-001=pass ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass'
at() { P=$1; c=$2; X0=$3; shift 3; A=pr-$P-$(printf %s "$c" | cut -c1-12)-1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2\n%s' "$c" "$X0")"; rr_put "$A" cases-alpha.xml "$(rr_cases "$@")"; for y in ROW-002-T1 HOS-001 ROW-009; do rr_put "$A" faults/$y/control.txt ROW-001; done
  rr_put "$A" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-001=pass)"; rr_put "$A" faults/HOS-001/cases-alpha.xml "$(rr_cases 'HOS-001=fail:x&#10;vid-forbidden-effect: HOS-001' ROW-001=pass)"; rr_put "$A" faults/ROW-009/cases-alpha.xml "$(rr_cases ROW-009=fail:x ROW-001=pass)"; rr_send "$A"
  sh "$RS" read --ticket 3 --pr "$P" --head "$c" > "$T/rd" 2>&1 || fail "the report at $c was not read"; sh "$DS" decide --ticket 3 --pr "$P" --head "$c" > "$T/out" 2>&1 || fail 'decide failed'; }
ln() { grep -q "$1" "$T/out" || fail "no line: $1"; }; nl() { ! grep -q "$1" "$T/out" || fail "a line: $1"; }
mkdir -p "$T/gh/prs/6/comments"
at 4 "$RR_H" '' $OK; ln '^ticket: accepted$'; nl '^ROW-00[789] '; [ "$(tail -n 1 "$T/out")" = 'left to the closes — 3 older tests, not run at this ticket' ] || fail 'the last line of the decision'
# back <scene>: the results toy as before its first report. red at one head, not in the next report, green at a third, through a second pull request
back() { rm -rf .vid; cp -R "$T/vid0" .vid; }
back; at 4 "$RR_H" '' $OK ROW-009=fail:broke; ln '^ROW-009 failing'; ln '^ticket: not yet$'; [ "$(cat .vid/results/armed-3.txt)" = ROW-009 ] || fail 'the row shown red is not kept for the ticket'
[ "$(tail -n 1 "$T/out")" = 'left to the closes — 2 older tests, not run at this ticket' ] || fail 'the row on the list is still counted as left'
at 4 "$RR_H2" '' $OK; ln '^ROW-009 evidence missing'; ln '^ticket: not yet$'; nl '^ROW-00[78] '
at 6 "$C3" '' $OK; ln '^ROW-009 evidence missing'; ln '^ticket: not yet$'
at 6 "$C4" '' $OK ROW-009=pass; G=grade-pr-6-$(printf %s "$C4" | cut -c1-12)-1; rr_put "$G" grade.txt "$(git --git-dir=.vid/code show "refs/heads/vid-results/grade-pr-4-$RR_H12-1:grade-pr-4-$RR_H12-1/grade.txt" | sed "s/^commit: .*/commit: $C4/; s/^SEAM-001 .*/SEAM-001 kept — seen/; /^finding:/d")"; rr_send "$G"
at 6 "$C4" '' $OK ROW-009=pass; ln '^ROW-009 passing$'; ln '^ticket: accepted$'
at 6 "$C5" '' $OK; ln '^ROW-009 evidence missing'; ln '^ticket: not yet$'
# red at another step's close, its fix still out: shown red here too, it holds no ticket, so no two fix tickets wait for each other
back; O9=.vid/decide/close/S09/1; mkdir -p $O9; printf 'issue\t97\ncommit\t%s\nasked\t2026-11-09T09:00:00Z\nchunk\tp1c1\talpha\tROW-009\n' "$RR_H" > $O9/ask; printf 'ROW-009\tx in alpha\n' > $O9/acted; at 4 "$RR_H" '' $OK ROW-009=fail:broke; ln '^ROW-009 its state stands'; ln '^ticket: accepted$'
# and the fix's own decision, not merged yet, stays the row's newest: its merge puts the row right
back; mkdir -p $O9; printf 'issue\t97\ncommit\t%s\nasked\t2026-11-09T09:00:00Z\nchunk\tp1c1\talpha\tROW-009\n' "$RR_H" > $O9/ask; printf 'ROW-009\tx in alpha\n' > $O9/acted; mkdir -p .vid/decide; printf 'ROW-009\taccepted\taccepted\t8\t0123456789ab\tx\n' >> .vid/decide/state
at 4 "$RR_H" '' $OK ROW-009=fail:broke; ln '^ROW-009 its state stands'; [ "$(grep '^ROW-009' .vid/decide/state)" = "ROW-009${TAB}accepted${TAB}accepted${TAB}8${TAB}0123456789ab${TAB}x" ] || { grep '^ROW-009' .vid/decide/state > "$T/out"; fail "the decision takes the place of the fix's"; }
# a row the ticket ran for an item it shows, red by the time a note takes the item away, and left to the closes in the note's writing: left, not lost
mkdir -p "$T/n/.vid/tw/out"; cd "$T/n"; printf 'published 9 kind=step step=S09 rows=ROW-001\nnoted 9 x\n' > .vid/tw/log
printf '# t\n\n## Read this first\n\n*Also shown here*\n\n- ROW-007 [2]: x.\n\n## Regression rows\n\n- RULE-001\n- ROW-007\n\n## Left to the closes\n\nNot run.\n\n- ROW-005\n\n## Faulted rows\n\nnone\n' > .vid/tw/out/issue-9.md
printf '# t\n\n## Regression rows\n\n- RULE-001\n\n## Left to the closes\n\nNot run.\n\n- ROW-005\n- ROW-007\n' > .vid/tw/out/noted-9.md; tkw 9 > "$T/k9"; is "$T/k9" 'Regression rows' RULE-001 'the noted ticket'; is "$T/k9" "$L" 'ROW-005 ROW-007' 'the noted ticket'
sed '/^- ROW-007$/d' .vid/tw/out/noted-9.md > "$T/i"; cat "$T/i" > .vid/tw/out/noted-9.md; tkw 9 > "$T/k9"; is "$T/k9" "$L" ROW-005 'a noted ticket that leaves no other row'; cd "$T/p"
# named on retested: at one head, with no result of it, and missing at the next
back; at 4 "$RR_H" 'retested: ROW-009' $OK; ln '^ROW-009 evidence missing'; ln '^ticket: not yet$'; at 4 "$RR_H2" '' $OK; ln '^ROW-009 evidence missing'; ln '^ticket: not yet$'
# a left row that ran and passed, or stopped before it began, puts nothing on the list
back; at 4 "$RR_H" '' $OK ROW-009=pass 'ROW-008=err:setup: no door'; ln '^ticket: accepted$'; [ ! -e .vid/results/armed-3.txt ] || fail "a row that ran green is on the ticket's list"
echo 'step-tests-lists: ok'
