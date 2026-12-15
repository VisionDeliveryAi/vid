#!/bin/sh
# Purpose: selftest case — call-cost part 8 (CALL-COST §8.1, §4.3): GitHub manual's own work reads the call's read. On GitHub manual's
# toy and the fake gh (fixtures/accept.sh), own work on and a step ticket asked at a commit of main, a call made in part 9's order
# (connect start, round.sh read, round.sh step, round.sh accept of the ticket, round.sh asks, connect end), each GitHub round read
# counted by call-cost.sh's shims: one whole read in the call (H = 1), step, the accept and the asks reading the call's read with
# scoped reads (VID_READ_TICKETS) of the ticket and of what they posted; their lines as a call with whole reads prints them (the
# decide line, the acceptance, the close asked), and the call's read at its end, after the posted decision and the asked close, the
# same as a whole read of GitHub then. A call in today's order (step, accept, asks, then the read): two whole reads (step's and the
# read's). An ask on the step's own pull request, answered there alone: no issue is written, and the call's read is still read again after
# it, so the call's next lines list the ask no more. A direct accept outside a call (no call's folder) still reads whole. Env: CHECKS.
# selftest-reads: its fixture alone — it runs the scripts and reads only what they write, the fake gh's state and the shims' counts
set -eu
unset VID_CALLER VID_CALL_DIR VID_READ_TICKETS 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/ask-pull.sh"; . "$CHECKS/selftest/fixtures/call-cost.sh"
fail() { echo "manual-own-reads: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; ac_plan || fail 'the plan could not be recorded'
sh "$CHECKS/github.sh" lock-free > /dev/null 2>&1 || fail 'the lock could not be freed'
# own work on, the owner's move in a call of its own
sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail 'the first call did not start'; sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail "the first call's read failed"
sh "$CHECKS/next-move.sh" call own-work on 'Yes, do your own work now' > "$T/out" 2>&1 || true; grep -q '^done own-work on' "$T/out" || fail 'own work could not be turned on'
sh "$CHECKS/connect.sh" end > "$T/out" 2>&1 || fail 'the first call did not end'
printf 'engines alpha | stand-in: results reader\n' >> .vid/tw/handed
cc_shims "$T/shims"; : > "$T/sum"
# part <label> <command…>: one part of the call, counted; its output in $T/out, its count line added to $T/sum
part() { _l=$1; shift; cc_run "$_l" "$@" > /dev/null; cat "$T/cc.out" "$T/cc.err" > "$T/out"; echo "$CC_LINE" >> "$T/sum"; [ "$CC_RC" = 0 ] || fail "$_l exited $CC_RC"; }
hsum() { awk '{ for (i = 2; i <= NF; i++) if ($i ~ /^H=/) h += substr($i, 3) } END { print h + 0 }' "$T/sum"; }
# norm <read>: a read's lines, its time lines left out and each time in a line as T (the fake gh answers an issue's update time as the
# time it is read), sorted
norm() { grep -v -e '^read-at	' -e '^at	' "$1" | sed 's/[0-9]\{4\}-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z/T/g' | LC_ALL=C sort; }
# accepts: each decide line of step's output, accepted
accepts() { sed -n 's/^decide #\([0-9]*\) \([0-9a-f]*\)$/\1 \2/p' "$T/step.out" > "$T/dl"; [ -s "$T/dl" ] || fail 'step listed no decide line'
  while read -r n c; do part accept sh "$CHECKS/round.sh" accept "$n" "$c"; cat "$T/out" >> "$T/own"; done < "$T/dl"; }

# 1. part 9's order: the read first, then own work
ac_good "$AC_C"; ac_ask "$AC_C"; h=$(printf %s "$AC_C" | cut -c1-12); c0=$(ac_comments); : > "$T/own"
part connect-start sh "$CHECKS/connect.sh" start
part read sh "$CHECKS/round.sh" read
part step sh "$CHECKS/round.sh" step; cp "$T/out" "$T/step.out"; cat "$T/out" >> "$T/own"
accepts
part asks sh "$CHECKS/round.sh" asks; cat "$T/out" >> "$T/own"
cp .vid/round/read "$T/call-read"
part connect-end sh "$CHECKS/connect.sh" end
cp "$T/own" "$T/out"
grep -qx "decide #$AC_N $AC_C" "$T/own" || fail 'step listed no decide line for the ask'
grep -qx "accepted #$AC_N $h" "$T/own" || fail 'the accept did not accept the ticket'
grep -q '^asked [0-9]* close S02$' "$T/own" || fail "the step's close was not asked"
[ "$(ac_comments)" = $((c0 + 1)) ] && ac_last | grep -qx 'ticket: accepted' || fail 'the decision was not posted on the ticket'
cp "$T/sum" "$T/out"; [ "$(hsum)" = 1 ] || fail "the call in part 9's order made $(hsum) whole round reads, not 1"; sed 's/^/part-9 order: /' "$T/sum"
# the call's read at its end is GitHub as it then stood: a whole read now, outside any call, the same
VID_CALLER=round sh "$CHECKS/github.sh" round-read --bodies > "$T/whole" 2> "$T/out" || fail 'a whole read after the call failed'
norm "$T/call-read" > "$T/a"; norm "$T/whole" > "$T/b"; diff "$T/a" "$T/b" > "$T/out" || fail "the call's read at its end is not GitHub as it stood (diff above: < the call's, > a whole read)"
grep -q "	$AC_N	" "$T/a" || fail "the call's read holds no line of the ticket"

# 2. today's order: own work first, then the read; a new ask on the ticket at a later commit
tk_dev 'a later step'; C2=$(git -C "$T/dev" rev-parse HEAD); ac_good "$C2"; ac_ask "$C2"; : > "$T/sum"; : > "$T/own"
part connect-start sh "$CHECKS/connect.sh" start
part step sh "$CHECKS/round.sh" step; cp "$T/out" "$T/step.out"; cat "$T/out" >> "$T/own"
if grep -q '^decide #' "$T/step.out"; then accepts; fi
part asks sh "$CHECKS/round.sh" asks
part read sh "$CHECKS/round.sh" read
part connect-end sh "$CHECKS/connect.sh" end
cp "$T/sum" "$T/out"; [ "$(hsum)" = 2 ] || fail "the call in today's order made $(hsum) whole round reads, not 2 (step's and the read's)"; sed 's/^/today'"'"'s order: /' "$T/sum"

# 3. an ask on the step's own pull request: the answer goes there alone, and the call's read after it is GitHub as it stands
ap_pull own "$(printf 'ticket: #%s\n\nDecisions: none' "$AC_N")"; ap_rep "$AP_P" "$AP_H"; ac_grade "$AP_H"; ap_ask "$AP_P" "$AP_H"; c0=$(ac_comments); : > "$T/sum"
part connect-start sh "$CHECKS/connect.sh" start
part read sh "$CHECKS/round.sh" read
part step sh "$CHECKS/round.sh" step; grep -qx "decide #$AC_N $AP_H" "$T/out" || fail 'the ask on the own pull request is not owed'
part accept sh "$CHECKS/round.sh" accept "$AC_N" "$AP_H"
[ "$(ap_replies "$AP_P")" = 1 ] && [ "$(ac_comments)" = "$c0" ] || fail 'the ask was not answered on its pull request alone'
part asks sh "$CHECKS/round.sh" asks
sh "$CHECKS/next.sh" triggers > "$T/L" 2> "$T/out" || fail 'next.sh triggers failed'
cp .vid/round/read "$T/call-read"; part connect-end sh "$CHECKS/connect.sh" end
grep '^context' "$T/L" > "$T/out" || :; ! grep -q "^context	ask	#$AC_N	$AP_h" "$T/L" || fail 'an ask answered on its pull request alone is still listed: the call reads what it read before the answer'
VID_CALLER=round sh "$CHECKS/github.sh" round-read --bodies > "$T/whole" 2> "$T/out" || fail 'a whole read after the call failed'
norm "$T/call-read" > "$T/a"; norm "$T/whole" > "$T/b"; diff "$T/a" "$T/b" > "$T/out" || fail "the call's read after an answer on a pull request is not GitHub as it stood (diff above: < the call's, > a whole read)"
cp "$T/sum" "$T/out"; [ "$(hsum)" = 1 ] || fail "the call with the ask on a pull request made $(hsum) whole round reads, not 1"; sed 's/^/pull request: /' "$T/sum"

# 4. a direct accept outside a call: no call's folder, a whole read as before
GD=$(git rev-parse --absolute-git-dir); [ ! -d "$GD/vid-call" ] || fail "a call's folder is left after the call's end"
sh "$CHECKS/github.sh" lock-take ac > /dev/null 2>&1 || fail 'the lock could not be taken'
: > "$T/sum"; cc_run accept sh "$CHECKS/round.sh" accept "$AC_N" "$AC_C" > /dev/null; cat "$T/cc.out" "$T/cc.err" > "$T/out"; echo "$CC_LINE" >> "$T/sum"
cat "$T/sum" >> "$T/out"; [ "$(hsum)" = 1 ] || fail "a direct accept outside a call made $(hsum) whole round reads, not 1"; sed 's/^/outside a call: /' "$T/sum"
exit 0
