#!/bin/sh
# Purpose: selftest case — DevAgent's loop when the model of a pass fails, on the fake gh with a stand-in claude and shortened times. A pass cut off with no
# hand-back is followed by one on the first backup, and one that hands back sets the default again; one that never starts, as nothing is left to do, is not told of; three cut off in a row, one a model, with the records unmoved
# halt the loop with that reason, and with them moved it begins on the default again. The whole account's limit is waited for at the idle tick, on the same
# model, told once, and halts nothing. A pass past its turns, or stopped for silence, changes no model and still counts as a pass that moved nothing; so does one after which only a
# `model:` line is new in the ticket's record. Skips where devagent/ is absent. Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh, devagent/harness/claude.sh — the files it reads by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; T=$(cd "$(mktemp -d)" && pwd -P); L=''; trap '[ -z "$L" ] || kill "$L" 2>/dev/null || true; rm -rf "$T"' EXIT
unset CLAUDECODE CLAUDE_PID CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID DM_HARNESS 2>/dev/null || true
. "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "devagent-backup-loop, $C: $*" >&2; cat "$T/passes" "$W/dm-report.txt" "$T/loop" >&2 2>/dev/null; exit 1; }
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; git -C "$T/s" -c user.email=a@b -c user.name=a commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; gh issue create -R owner/code --title t1 --body x --label ticket > /dev/null
M0=$(sed -n 's/^MODEL0=\([^ ]*\).*/\1/p' "$DM"); M1=$(sed -n 's/^BACKUP1=\([^ ]*\).*/\1/p' "$RT/devagent/harness/claude.sh"); M2=$(sed -n 's/.* BACKUP2=\([^ ]*\).*/\1/p' "$RT/devagent/harness/claude.sh")
# the stand-in: its k-th pass ends as line k of $T/script says, the last line again and again: ok, cut, limit, turns or hang; `+rec` first adds a line to the ticket's record, `+model` a model: line, `+block` blocks the ticket
cat > "$T/bin/claude" <<'C'
#!/bin/sh
m=$(printf '%s\n' "$*" | sed 's/.*--model \([^ ]*\).*/\1/'); echo "$m $(date +%s)" >> "$BK/passes"; k=$(wc -l < "$BK/passes" | tr -d ' '); w=$(sed -n "${k}p" "$BK/script"); [ -n "$w" ] || w=$(tail -n 1 "$BK/script")
printf '{"type":"system","subtype":"init","model":"%s"}\n' "$m"; mkdir -p "$DM_WORK/tickets"
case $w in *+block) gh issue edit 1 -R owner/code --add-label blocked > /dev/null; echo blocked > "$BK/blocked" ;; *+rec) echo "step $k" >> "$DM_WORK/tickets/1.txt" ;; *+model) echo "model: builder-$k $m | did: none | left: ROW-1" >> "$DM_WORK/tickets/1.txt" ;; esac
r() { printf '{"type":"result","subtype":"%s","is_error":%s,"duration_ms":7,"num_turns":3,"result":"%s"}\n' "$1" "$2" "$3"; }
case $w in ok*) r success false done ;; *+block) r success true 'flagged, with nothing left to do' ;; cut*) r success true 'flagged by the provider' ;; limit*) r success true 'You have hit your weekly limit, resets 9am' ;; turns*) r error_max_turns true '' ;; hang*) exec sleep 300 ;; esac
C
chmod +x "$T/bin/claude"; BK=$T; DM_TICK=1; DM_IDLE_TICK=6; export BK DM_TICK DM_IDLE_TICK
# lp <name> <how each pass ends, a word each>: the loop run on them until it stops; go: the same, still running
go() { C=$1; W=$T/w-$1; mkdir -p "$W"; shift; printf '%s\n' "$@" > "$T/script"; : > "$T/passes"; printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 600\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$T/note"; cp "$T/note" "$W/dm-note.txt"; DM_WORK=$W; export DM_WORK
  sh "$DM" loop "$T/note" > "$T/loop" 2>&1 < /dev/null & L=$!; }
end() { n=0; while kill -0 "$L" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt 150 ] || fail 'the loop did not stop'; sleep 1; done; wait "$L" 2>/dev/null || true; L=''; }
ran() { [ "$(cut -d' ' -f1 "$T/passes" | tr '\n' ' ')" = "$1 " ] || fail "the passes ran on other models than $1"; }
why() { grep -qF "the loop stopped: $1" "$W/dm-report.txt" || fail "it did not stop with: $1"; }
go backup cut ok ok; end; ran "$M0 $M1 $M0"; why 'a pass ended twice with the line it began with'; [ "$(grep -c "$M0 did not end its pass as dev manager: flagged by the provider; $M1, a backup, runs the next" "$W/dm-report.txt")" = 1 ] || fail 'the change of model is not said, once'
[ ! -f "$W/tickets/1.txt" ] || ! grep -q '^model: ' "$W/tickets/1.txt" || fail 'a pass of the dev manager wrote a model: line'
go unstarted cut+block; n=0; until grep -qx blocked "$T/blocked" 2>/dev/null && ! kill -0 "$(cat "$W"/agents/dev-manager-1/pid)" 2>/dev/null; do n=$((n + 1)); [ "$n" -lt 60 ] || fail 'the first pass did not end'; sleep 1; done; sleep 6; echo now > "$W/dm-stop"; end; ran "$M0"
! grep -q 'nothing left to do; .*, a backup, runs the next' "$W/dm-report.txt" || fail 'a backup is said to run a pass that never started'; gh issue edit 1 -R owner/code --remove-label blocked > /dev/null
go three cut; end; ran "$M0 $M1 $M2"; why "all three models ended a dev manager's pass with no hand-back and nothing moved, the last $M2: flagged by the provider"
go blind cut+model; end; ran "$M0 $M1 $M2"; why 'all three models'
go moved cut cut+rec cut cut; end; ran "$M0 $M1 $M2 $M0 $M1 $M2"; why 'all three models'
go model ok+model; end; ran "$M0 $M0"; why 'a pass ended twice with the line it began with'
go turns turns; end; ran "$M0 $M0"; why 'a pass ended twice with the line it began with'
DM_QUIET=2; export DM_QUIET; go silence hang; end; ran "$M0 $M0"; why 'a pass ended twice with the line it began with'; unset DM_QUIET
go limit cut limit limit limit; n=0; until [ "$(wc -l < "$T/passes")" -ge 4 ]; do kill -0 "$L" 2>/dev/null || fail 'a limit on the account stopped the loop'; n=$((n + 1)); [ "$n" -lt 120 ] || fail 'the loop did not try again after a limit'; sleep 1; done
echo now > "$W/dm-stop"; end; [ "$(sed 1d "$T/passes" | cut -d' ' -f1 | sort -u)" = "$M1" ] || fail 'a limit on the account changed the model'; awk 'NR > 2 && $2 - p < 6 { b = 1 } { p = $2 } END { exit b }' "$T/passes" || fail 'the next pass did not wait for the idle tick'
[ "$(grep -c "$M1 waits, for the whole account or service: You have hit your weekly limit, resets 9am" "$W/dm-report.txt")" = 1 ] || fail 'the wait is not said once'
exit 0
