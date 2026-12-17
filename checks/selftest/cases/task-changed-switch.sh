#!/bin/sh
# Purpose: selftest case — a task of ViD's own not sent when the project is switched between GitHub auto and GitHub manual (P9-7, P9-12), on the messages'
# toy and the fake gh. First, two tasks held in auto for their DevAgent's form, one of them released and refused since: each dropped by the owner in
# manual, and sent by no step back in auto, nor said to wait for that DevAgent. Then, through /vid mode itself, the new tasks of two merged tasks' changed
# lines: switched to manual, nothing goes out, each is on the owner's list with its two moves and holds the project's end; the one sent and the one
# dropped hold it no more, at once and after a step, and leave the list. Back in auto, that work done: neither is made again. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true; unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; mkdir -p "$T/r"
fail() { echo "task-changed-switch: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/task.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
CO=.vid/decide/changed-owed; W=$T/w2; rows='ROW-003=pass ROW-004-T1=pass ROW-004-T2=pass ROW-004-T3=pass ROW-004=pass'
ends() { sh "$CHECKS/close.sh" endconds > "$T/out" 2> /dev/null || :; }
owed() { ends; _o=no; ! grep -q "^4 $1, changed in .*has no task yet" "$T/out" || _o=yes; [ "$_o" = "$2" ] || fail "$3"; }
tasks() { grep -c '^published [0-9]* kind=task ' .vid/tw/log || true; }; nis() { ls "$G/issues" | grep -c .; }
lst() { sh "$CHECKS/queue.sh" sync > /dev/null 2>&1 || :; sh "$CHECKS/queue.sh" backlog > "$T/out" 2>&1 || :; }
auto_() { grep -v 'key=github-mode' .vid/plan/setup > "$T/su"; cat "$T/su" > .vid/plan/setup; rm -f .vid/tw/applied; }
lim() { { grep -v '^open-tickets:' .vid/tw/settings; echo "open-tickets: $1"; } > "$T/st"; cat "$T/st" > .vid/tw/settings; }
mode_() { _t=$1; shift; printf 'none\n' > "$T/review"; sh "$CHECKS/github.sh" lock-free > /dev/null 2>&1 || :; sh "$CHECKS/mode.sh" "$_t" --review "$T/review" "$@" > "$T/out" 2>&1 || fail "the switch to $_t failed"; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock after the switch'; }

tk_toy "$T/toy"
# held for the form, then dropped in GitHub manual: t31 before the DevAgent took a message, t32 after, its post refused by the limit (a refusal stands
# until a record moves: the handed line)
for k in t31 t32; do tk_file "$k" none "Mend script $k" 'A deploy finishes.'; tk_ok tw-hand task "$k"; grep -q "^held $k " "$LG" || fail "the fixture: $k is not held"; done
te_manual; tk_ok tw-hand withdraw t31 --words 'not worth it'; auto_; lst; [ "$(grep -c '^B.*A task for the dev side waits until' "$T/out")" = 1 ] || fail 'the dropped task is said to wait for its DevAgent, or the other is not'
lim 0; say "$(sed -n 's/^- //p' .vid/tell/boards)" 'DM: taken "vid: tell 1 — note"'; rd step; grep -q '^released t32 ' "$LG" || fail 'the fixture: t32 is not released'; te_manual; tk_ok tw-hand withdraw t32 --words 'nor this one'; auto_; lim 3; tw_hand 'engines chromium firefox'; rd step
[ "$(tasks)" = 0 ] || { cp .vid/tw/log "$T/out"; fail 'a task dropped in GitHub manual is sent back in GitHub auto'; }

# t1 accepted, changed and merged while no ticket may go out; t2 the same, its line as merged_ leaves it when the round stops there
git clone -q "$T/code.git" "$W" 2>/dev/null; tk_file t1 none 'Make the deploy say why' 'A deploy finishes.' 'A deploy that stops says where.'; tk_ok tw-hand task t1; N=$(tk_n t1)
git -C "$W" checkout -q -B host1 origin/main; echo one > "$W/host1.txt"; git -C "$W" add -A; g -C "$W" commit -q -m one; git -C "$W" push -q origin host1 2>/dev/null; H=$(git -C "$W" rev-parse HEAD); h=$(printf %.12s "$H")
printf 'ticket: #%s\n\nDecisions: none\n' "$N" > "$T/pb"; P=$(gh pr create -R "$R" --head host1 --base main --title t --body-file "$T/pb" | sed 's/.*\///')
send() { rm -rf "$T/x"; mkdir -p "$T/x"; cp -R "$T/r/$1" "$T/x/"; git -C "$T/x" init -q; git -C "$T/x" add -A; g -C "$T/x" commit -qm "$1"; git -C "$T/x" push -q -f "$T/code.git" "HEAD:refs/heads/vid-results/$1"; }
rr_put "pr-$P-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\nengines: chromium firefox\nenvironments: 2' "$H")"; for e in chromium firefox; do rr_put "pr-$P-$h-1" "cases-$e.xml" "$(rr_cases TASK-1-1=pass TASK-1-2=pass $rows)"; done; send "pr-$P-$h-1"
rr_put "grade-pr-$P-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nTASK-1-1 kept — seen\nTASK-1-2 kept — seen' "$H")"; send "grade-pr-$P-$h-1"
printf 'vid: decide %s\nby: MR\n' "$H" > "$T/c"; gh pr comment "$P" -R "$R" --body-file "$T/c" > /dev/null; rd step; grep -qx 'ticket: accepted' ".vid/decide/posted-pr-$P-$h" || fail 'the fixture: t1 is not accepted'
tk_file t2 none 'Make the deploy say who' 'A deploy finishes.' 'A stopped deploy says who started it.'; tk_ok tw-hand task t2; N2=$(tk_n t2)
sleep 1; tk_file t1 none 'Make the deploy say why' 'A deploy finishes.' 'A stopped deploy says why it stopped.'; tk_ok tw-hand amend "$N"; sleep 1
gh pr merge "$P" -R "$R" --merge --match-head-commit "$H" > /dev/null; lim 0; rd step; grep -q '^refused a task for TASK-1-2, ' "$T/out" || fail 'the fixture: the new task is not refused'; lim 3; printf '92\t%s\tTASK-2-2\n' "$N2" >> "$CO"; k0=$(tasks); n0=$(nis)

for k in layout team split repo spec-repo slack-channels state-repo issue-form issue-parent plan-page; do grep -q "key=$k " .vid/plan/setup || printf 'setup-answered key=%s value="the toy" words="the toy, answered" at=2026-11-03T09:00:00Z\n' "$k" >> .vid/plan/setup; done
printf 'layout: separate\nsplit: journey\nslack-channels: none\nstate-repo: owner/vid-state\n' >> .vid/tw/settings; mode_ manual --devagent 'it is stopped' --applied "$(git rev-parse HEAD)" --words 'yes, by hand'
rd step; A=$(awk -F'\t' -v p="$P" '$1 == p { print $4 }' "$CO"); B=$(awk -F'\t' '$1 == 92 { print $4 }' "$CO"); [ "$(tasks)" = "$k0" ] && [ "$(nis)" = "$n0" ] || fail 'GitHub manual sent a task without the owner'"'"'s word'
[ -n "$A" ] && [ -n "$B" ] && [ -s ".vid/tw/tasks/$A.md" ] && [ -s ".vid/tw/tasks/$B.md" ] || { cp "$CO" "$T/out"; fail 'the new tasks are not written, or their lines do not name them'; }
owed TASK-1-2 yes 'the end does not wait for the owner'"'"'s word'; owed TASK-2-2 yes 'the end does not wait for the second'
lst; for k in "$A" "$B"; do sed -n '/My to do/,/^2 /p' "$T/out" | grep -q "task $k \"<your words>\", or withdraw $k \"<your words>\" to drop it" || fail "$k is not on the owner's list with its moves"; done
cp "$CO" "$T/co"; tk_ok tw-hand task "$A" --words 'send it'; M=$(tk_n "$A"); [ -n "$M" ] || fail 'not sent'; owed TASK-1-2 no 'sent, and the end still waits for it'; owed TASK-2-2 yes 'the other waits no more'
tk_ok tw-hand withdraw "$B" --words 'leave it'; owed TASK-2-2 no 'dropped, and the end still waits for it'; lst; ! grep -q "task $A \"\|task $B \"" "$T/out" || fail 'sent or dropped, and still on the list'
rd step; [ ! -s "$CO" ] || { cp "$CO" "$T/out"; fail 'a line stays after the step'; }

# back in auto, no step having run in manual since, the work of the one sent merged
cp "$T/co" "$CO"; printf '93\t%s\t%s\t%s\n' "$M" "$H" "$H" >> .vid/decide/merges; mode_ auto --words 'yes, back to auto'; k0=$(tasks); rd step; rd step
[ "$(tasks)" = "$k0" ] && [ ! -s "$CO" ] || { tail -n 5 .vid/tw/log > "$T/out"; fail 'a task sent or dropped in GitHub manual is made again in GitHub auto'; }
echo 'task-changed-switch: ok'
