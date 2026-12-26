#!/bin/sh
# Purpose: selftest case — next stops between two updates for a decision (WAITS-SPEC, R6), checks/round.sh in GitHub auto on fixtures/waits.sh: what is owed
# is the ticket writer's own answer on true records, and the posting alone is scripted. Five tickets are
# owed an update, and one is asked while the first goes out: next goes on until that ticket's own update is out, then says `to decide now: #<n>, <k> tickets still
# to update` and ends; the step decides it and says `retry tickets`; the next call sends the rest, each once. With one line left it finishes first and says `to decide now:
# #<n>` at its end. It stops for no ask a step tried, for none of a withdrawn ticket, and for none whose update was refused; a decision to make again that waits does stop it. A read of
# GitHub that fails stops nothing. Env: CHECKS.
# selftest-limit: 3600 s — five tickets on true records, `due` asked at every step
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/waits.sh"
fail() { echo "next-stops-to-decide: $*" >&2; cat "$T/out" "$T/acted" >&2 2>/dev/null; exit 1; }
ok() { grep -qxF -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
acted() { [ "$(tr '\n' ' ' < "$T/acted")" = "$1" ] || fail "sent: $(tr '\n' ' ' < "$T/acted")not $1"; }
# asks <n> <name>: the ask of that ticket comes while ticket <n>'s update goes out
asks() { eval "printf 'vid: decide %s\nby: MR\n' \"\$H_$2\" > \"\$T/ask-$2\"; echo \"gh pr comment \$P_$2 -R owner/code --body-file \$T/ask-$2 > /dev/null\" > \"\$T/hook-$1\""; }
wt_project || fail 'the toy could not be made'; printf 'withdrawn %s at=2026-11-19T09:00:00Z\n' "$AC_N" >> .vid/tw/log; for t in a b c d e; do wt_ticket $t || fail "no ticket $t"; done; rd step
# five owed, c asked while the first goes out: a, b and c go out, then it stops
wt_owe amend "$N_a" "$N_b" "$N_c" "$N_d" "$N_e"; asks "$N_a" c; rd next; [ "$RC" = 0 ] || fail "next exited $RC"
ok "to decide now: #$N_c, 2 tickets still to update"; acted "amend $N_a amend $N_b amend $N_c "; no '^published'; no '^refused start'; [ "$(ap_replies "$P_c")" = 0 ] || fail 'next decided'
rd step; grep -q "^decided $P_c $h_c " "$T/out" && ok 'retry tickets' || fail 'the step did not decide and call next again'
rd next; acted "amend $N_a amend $N_b amend $N_c amend $N_d amend $N_e "; no '^to decide now'; [ "$(ap_replies "$P_c")" = 1 ] || fail 'not decided once'; rd step; no '^retry tickets$'
# one line left when it is free: it finishes, then says it
: > "$T/acted"; wt_owe note "$N_a" "$N_b" "$N_d"; asks "$N_a" b; rd next; acted "note $N_a note $N_b note $N_d "; ok "to decide now: #$N_b"; no 'still to update'; rd step; [ "$(ap_replies "$P_b")" = 1 ] || fail 'not decided after the end'
# an ask a step tried and could not decide stops nothing: here the reports could not be read at that step
: > "$T/acted"; ap_ask "$P_d" "$H_d"; mv "$T/chk/results.sh" "$T/chk/results-real.sh"; printf '#!/bin/sh\necho "no reading now" >&2; exit 1\n' > "$T/chk/results.sh"; rd step; [ "$RC" = 1 ] || fail 'the step did not fail'; mv "$T/chk/results-real.sh" "$T/chk/results.sh"
grep -qx "$P_d $H_d" .vid/round/tried || fail 'the step did not keep what it tried'; wt_owe amend "$N_a" "$N_b" "$N_c" "$N_e"; rd next; acted "amend $N_a amend $N_b amend $N_c amend $N_e "; no '^to decide now'; rd step; [ "$(ap_replies "$P_d")" = 1 ] || fail 'the tried ask was not decided at the next step'
# a withdrawn ticket's ask, and one whose update is refused in this call
: > "$T/acted"; printf 'withdrawn %s at=2026-11-20T09:00:00Z\n' "$N_e" >> .vid/tw/log; echo "$N_a" > "$T/refuse"; wt_owe amend "$N_a" "$N_b" "$N_c" "$N_d"; ap_ask "$P_a" "$H_a"; asks "$N_b" e; rd next
no '^to decide now'; acted "amend $N_b amend $N_c amend $N_d "; grep -q "^refused amend $N_a: " "$T/out" || fail 'the update was not refused'; [ "$(ap_replies "$P_a")" = 0 ] || fail 'decided with its update refused'; grep -v "^withdrawn $N_e " .vid/tw/log > "$T/tl"; cat "$T/tl" > .vid/tw/log; : > "$T/refuse"; wt_paid; rd step
# a decision to make again, held: it stops next as an ask does, and is made
: > "$T/acted"; : > $D/refused; wt_owe amend "$N_a" "$N_b" "$N_c" "$N_d"; wt_rule "$P_a"; rd step; ok "waits for its update: #$N_a"; c0=$(dl "$P_a"); rd next; ok "to decide now: #$N_a, 3 tickets still to update"; acted "amend $N_a "; rd step; [ "$(dl "$P_a")" -gt "$c0" ] && ok 'retry tickets' || fail 'the held decision was not made'
# GitHub not read between two updates: they go on
: > "$T/acted"; asks "$N_b" b; mv "$T/hook-$N_b" "$T/hk"; { cat "$T/hk"; echo "touch $T/unread"; } > "$T/hook-$N_b"; mkdir -p "$T/ur"; printf '#!/bin/sh\n[ "$1" != round-read ] || [ ! -f "%s/unread" ] || { echo "no answer" >&2; exit 1; }\nexec sh "%s/chk/github-w.sh" "$@"\n' "$T" "$T" > "$T/ur/g"; mv "$T/chk/github.sh" "$T/chk/github-w.sh"; cp "$T/ur/g" "$T/chk/github.sh"
rd next; acted "amend $N_b amend $N_c amend $N_d "; no 'still to update'
echo 'next-stops-to-decide: ok'
