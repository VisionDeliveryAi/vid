#!/bin/sh
# Purpose: selftest case — a ticket whose own update is owed is not decided (WAITS-SPEC, R5 and R7), checks/round.sh in GitHub auto on fixtures/waits.sh:
# what is owed is the ticket writer's own answer on true records, and the posting alone is scripted.
# After a landing an ask on an owed ticket is not decided, `waits for its update: #<n>`, whatever is owed (amend, note, withdraw; tell is tw-limits-pr's), one that owes nothing is
# in the same step, and the owed one is decided once its update is out. A decision to make again after an owner's answer waits likewise, in .vid/decide/waiting,
# also in a folder that lost .vid/round, and once; it is dropped when its ticket is withdrawn meanwhile or its pull request has a newer head. While paused the line says
# `after "continue"`, no wait wakes for it, and a ticket that owes nothing is decided. The call for one ticket, accept, refuses in one line. A refused update is said
# with why at each step and wakes no wait; so is a `due` that fails, for each ticket to decide, and the next step looks again. Env: CHECKS.
# selftest-limit: 3600 s — six tickets on true records, `due` asked at every step: 520 s of processor time
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/waits.sh"
fail() { echo "step-waits-update: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ok() { grep -qxF -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
w() { rm -f $D/queue/unsaid; VID_WAIT_MAX=1 VID_WAIT_TICK=1 rd wait; tail -n 1 "$T/out"; }
wt_project || fail 'the toy could not be made'; for t in a b c d; do wt_ticket $t || fail "no ticket $t"; done; wt_ticket e "$AC_N"
# owed, each kind, and one that owes nothing
wt_owe amend "$N_a" "$N_d"; wt_owe note "$N_c"; sh "$CHECKS/writer.sh" due > "$T/out" 2>&1; for t in "amend $N_a" "amend $N_d" "note $N_c" "withdraw $N_e kept=S02"; do ok "$t"; done; [ "$(grep -c . "$T/out")" = 4 ] || fail "more is owed than the scene's"
for t in a b c d e; do eval "ap_ask \$P_$t \$H_$t"; done; rd step; [ "$RC" = 0 ] || fail "the step exited $RC"
for t in a c d e; do eval "n=\$N_$t p=\$P_$t"; ok "waits for its update: #$n"; no "^decided $p "; [ "$(ap_replies "$p")" = 0 ] && [ "$(dl "$p")" = 0 ] || fail "#$n was decided before its update"; done
grep -q "^decided $P_b $h_b " "$T/out" || fail 'the ticket that owes nothing was not decided'; no '^idle$'; no '^nothing-left$'
# the call for one ticket
rd accept "$N_a"; ok "not decided: #$N_a waits for its update, sh checks/round.sh next first"; no '^decided'; [ "$(ap_replies "$P_a")" = 0 ] || fail 'accept decided an owed ticket'
# the updates out, then decided, each once
for i in 1 2 3 4; do rd next; [ "$RC" = 0 ] || fail "next exited $RC"; rd step; [ "$(grep -c . "$T/acted")" -lt 4 ] || break; done; [ "$(sort -u "$T/acted" | grep -c .)" = 4 ] && [ "$(grep -c . "$T/acted")" = 4 ] || fail 'the updates are not out, once each'
[ "$(ap_replies "$P_e")" = 0 ] || fail 'a withdrawn ticket was decided'; for t in a c d; do eval "p=\$P_$t"; [ "$(ap_replies "$p")" = 1 ] || fail "pull request $p was answered $(ap_replies "$p") times"; done; [ ! -s $D/waiting ] || fail 'an ask was kept in waiting'
# a decision to make again: kept, also when .vid/round is lost, and made once when the update is out
wt_owe amend "$N_a"; a0=$(dl "$P_a"); b0=$(dl "$P_b"); wt_rule "$P_a"; wt_rule "$P_b"; rd step; ok "waits for its update: #$N_a"; [ "$(cat $D/waiting)" = "$N_a $P_a $H_a" ] || fail "waiting holds: $(cat $D/waiting)"
[ "$(dl "$P_a")" = "$a0" ] && [ "$(dl "$P_b")" -gt "$b0" ] || fail 'the owed one alone waits'
rd step; ok "waits for its update: #$N_a"; [ "$(dl "$P_a")" = "$a0" ] || fail 'the next step made it before the update'
git --git-dir=.vid/state.git show main:decide/waiting > "$T/sv" 2>/dev/null || find .vid "$T" -name waiting -not -path "*/p/.vid/decide/*" > "$T/sv"; [ -s "$T/sv" ] || fail 'waiting is not in the saved records'
mv .vid/round "$T/round-lost"; mkdir .vid/round; wt_paid; rd step; [ "$(dl "$P_a")" -gt "$a0" ] && [ ! -s $D/waiting ] || fail 'the decision was lost with the folder'
a0=$(dl "$P_a"); rd step; [ "$(dl "$P_a")" = "$a0" ] || fail 'it was made twice'
# withdrawn meanwhile, or replaced by a newer head: dropped
wt_owe amend "$N_a" "$N_c"; wt_rule "$P_a"; wt_rule "$P_c"; rd step; [ "$(grep -c . $D/waiting)" = 2 ] || fail 'two are not kept'; a0=$(dl "$P_a"); c0=$(dl "$P_c"); wt_paid
printf 'withdrawn %s at=2026-11-20T09:00:00Z\n' "$N_a" >> .vid/tw/log; ap_push c; rd step; [ "$(dl "$P_a")" = "$a0" ] || fail 'a withdrawn ticket was decided'; [ "$(dl "$P_c")" = "$c0" ] || fail 'a replaced head was decided'; [ ! -s $D/waiting ] || fail "still waiting: $(cat $D/waiting)"
# refused: said with why at each step, and no wait wakes for it
echo "$N_d" > "$T/refuse"; wt_owe amend "$N_d"; ap_ask "$P_d" "$H_d"; rd step; ok "waits for its update: #$N_d"; rd next; grep -q "^refused amend $N_d: " "$T/out" || fail 'the update was not refused'; no '^to decide now'
for i in 1 2; do rd step; ok "waits for its update: #$N_d, refused: the ticket holds a word the check refuses"; done; [ "$(ap_replies "$P_d")" = 1 ] || fail 'decided with its update refused'; x=$(w); [ "$x" = timeout ] || fail "the wait woke: $x"
# a file the tickets are made from is being written: nothing to try until it is done, so no wait wakes
: > .vid/round/retry-tickets; : > "$T/refuse"; echo 'writer: gate — PRD.md has an uncommitted change' > "$T/gate"; : > $D/refused; rd step; ok "waits for its update: #$N_d, refused: PRD.md has an uncommitted change"; x=$(w); [ "$x" = timeout ] || fail "the wait woke while the file is written: $x"; rm -f "$T/gate" .vid/round/retry-tickets
# what is owed cannot be read: said with why and with the ticket, by the step and by the call, the rest of the step done, no wait woken; looked at again at the next step
wt_paid; mv .vid/plans "$T/plans-away"; UW='what it is owed could not be read: ViD writer: no recorded plan (sh checks/plan.sh change create …)'; wt_rule "$P_b"; b0=$(dl "$P_b"); d0=$(ap_replies "$P_d")
for i in 1 2; do rd step; [ "$RC" = 0 ] || fail "the step exited $RC"; for t in "$N_b" "$N_d"; do ok "waits for its update: #$t, $UW"; done; grep -q '^progress: ' "$T/out" || fail 'the rest of the step was not done'; done
x=$(w); [ "$x" = timeout ] || fail "the wait woke with nothing to read: $x"; rd accept "$N_d"; ok "not decided: #$N_d waits for its update, $UW"; [ "$(dl "$P_b")" = "$b0" ] && [ "$(ap_replies "$P_d")" = "$d0" ] || fail 'decided with what is owed not known'
mv "$T/plans-away" .vid/plans; rd step; [ "$(dl "$P_b")" -gt "$b0" ] && [ "$(ap_replies "$P_d")" -gt "$d0" ] || fail 'not decided at the next step'; wt_owe amend "$N_d"; ap_ask "$P_d" "$H_d"
# paused: it waits for the continue, no wait wakes, the others are decided
: > "$T/refuse"; sh "$CHECKS/queue.sh" control pause 'pause it' > "$T/out" 2>&1 || fail 'no pause'; ap_ask "$P_b" "$H_b"; b0=$(ap_replies "$P_b"); rd step
ok "waits for its update, after \"continue\": #$N_d"; [ "$(ap_replies "$P_b")" -gt "$b0" ] || fail 'a ticket that owes nothing was not decided in a pause'; rd accept "$N_d"; ok "not decided: #$N_d waits for its update, after \"continue\""
rd next; ok 'stopped: nothing is published'; no '^to decide now'; rd step; x=$(w); [ "$x" = timeout ] || fail "the wait woke in a pause: $x"
sh "$CHECKS/queue.sh" control continue 'continue' > "$T/out" 2>&1 || fail 'no continue'; rd step; ok "waits for its update: #$N_d"; rd next; ok "to decide now: #$N_d"; rd step; [ "$(ap_replies "$P_d")" = $((d0 + 2)) ] || fail 'not decided after the continue'
echo 'step-waits-update: ok'
