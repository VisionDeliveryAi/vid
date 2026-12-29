#!/bin/sh
# Purpose: /vid next's moves (GitHub manual, GM-2 T10, T4; GM M16 steps 5 to 7): what the call showed kept, each move the owner
# named checked and done in the order named, each saved before the next, and what the call raised kept. Run from the top of ViD's
# repository in GitHub manual alone (lib.sh manual), after vid-read and vid-triggers (the call's steps 3 and 4) and before
# vid-connect's end, inside the call's lock. Every script it calls is marked as the call's own (VID_CALLER=next). It holds no
# rule of a move: each is the script's it calls.
#   call [<move> [-- <move>]…]   in order:
#     1. the call's lines (next.sh triggers, from the records and the call's read, .vid/round/read);
#     2. each move named, in the order named: checked against the listing (a move of the call's lines whose hash is the one the
#        last call raised, GM-4 F4: .vid/decide/queue/raised; else `again`, its move and warning lines printed, and not done); done;
#        the records saved (github.sh state-save) before the next starts. Before each later move the call's lines are made again
#        from the records, with no new read; before each move that runs after another, and before a ticket move, the call's lock renewed (github.sh lock-renew). CALL-COST §8.1 (K19,
#        part 7): a ticket move (publish, amend, withdraw, reopen, team-change) renews and saves once, here: its ticket path
#        (github.sh tw-hand) runs under VID_MOVE_LOCK, borrowing the lock just renewed with no read or renewal of its own and
#        leaving the records to the move's save. CALL-COST §7 (K10, part 7): a team change the last call did not raise is
#        taken in this call when the move names it with its kind, `team-change #<n> <id> added|dropped yes|no "<words>"`, and this
#        call's lines hold that change as named: its kind the one named, its hash the one this call's listing printed (no earlier
#        move of the call changed it), its line naming no other ticket and no `withdraw` warning on it; said first, `first shown
#        in this call, taken on your words: team-change #<n> <id>`, then its move and warning lines. Any other move not raised
#        is shown again, not done, as before. A `done` of a to-do that is a move
#        of the lines is checked as that move. A refusal stops that move alone, naming its step and its words; a save that fails
#        stops the call, the moves after it not done;
#        FB-3 C5 (g): the call never makes the re-plan's own proposal. While one is due and none fresh stands (next.sh triggers'
#        `context proposal due`), it asks, one `proposal due: …` line: what it covers and touches, by count, and how long it takes
#        (BL-B1 R7: .vid/tw/took's newest own line, the seconds the last one took), and (FB-3 E2, FB-4 A3) what its posts lack, engines or settings; the yes is implement-replan, named;
#        BL-B1 R5.3: implement-replan's yes is judged on .vid/next/listed-content, the content the listing raised it with: the same
#        fingerprint (replan.sh content's hash) takes it, with one line `implement-replan -: the proposal was made again; what it does
#        is the same, so your yes stands` when the proposal was analysed again since; another fingerprint shows it again, naming each
#        item of the content that differs. A yes that meets the due line with a content kept (BL-B1) is judged the
#        same way once the apply has made the proposal again: the same fingerprint is said in that one line and applied in the move;
#        another shows it again, naming the items that differ; with none kept the due path is as above;
#     3. after the moves the call's lines (made again when a move ran, and then printed as next.sh short shows them, `counted` lines left out), and what they
#        raise kept in the owner's queue (GM-4 F4: queue.sh raise), each trigger and move a `Q<n>` line; FB-5 A1 (S5): the lines
#        kept in .vid/next/lines (BL-B1 R5.2: with implement-replan raised on a proposal made, its content in .vid/next/listed-content; a
#        due listing keeps the one there; it goes when the proposal is applied or gone), and the call ends there: the owner's list is the vid-sort skill's, the step after.
#   shell <page>   the re-plan page's fixed shell (FB-3 E3), replan-shell.html beside REPLAN-PAGE.html: it shows that page, the data
#                  file the vid-replan skill publishes to the same link; prints `shell <path>`. FB-5 A1: no other page has one
# The moves (GM-2 T10's table), named by kind and subject, never by a number, the owner's words their last argument. GM-4 K11
# (step 6): each runs the script entry of the skill it belongs to; next-move.sh holds only the listing check (A20) and the call's
# order, never a move's rule:
#   publish <step> "<words>" [--title "<title>"]   (T4; vid-tickets, GM-4 K1, J1) github.sh tw-hand publish <step> --words "<words>"
#        [--title "<title>"], the one ticket path: its lock (the call's, borrowed), the export, the sync, the read, the handovers,
#        the admission (plan.sh start, a hold its exit 3), the write and its check, the post and the save, all tw-hand's. Then, once
#        the log holds the post, the warnings the listing showed kept with the words in .vid/next/published (GM-2 §5), and the call's
#        read read again (the new ticket's line and its body as posted). Never refused for a warning. GM-4 F2 (I4): the call's stage
#        is the connect's, opened at its start, never opened here
#   amend #<n> "<words>"   (T5; vid-tickets) github.sh tw-hand amend <n> --words "<words>"; BL-B1 R6 (F-54): all of a call's amend moves in
#        one such call, in the owner's order, each with its own words (`tw-hand amend <n> --words "<w>" <m> --words "<v>"`), one
#        preparation; each checked against the listing first, and a move refused there, or a ticket the call does not amend, refuses alone
#   withdraw #<n> "<words>"   (T6; vid-tickets) github.sh tw-hand withdraw <n> --words "<words>"
#   withdraw t<k> "<words>"   (P9-12; vid-tickets) github.sh tw-hand withdraw t<k> --words "<words>": a task written and not sent, dropped; nothing is
#        posted, and the move task t<k> can still send it. The owner may name it at any time, as they may name task
#   reopen #<n> "<words>"   (GM-4 K1, E6; vid-tickets) github.sh tw-hand reopen <n> --words "<words>", once the call's lines list it
#   engines "<primary> <other>…" "<words>"   (T4; vid-accept-step's, GM-4 F16) results.sh declare --engines "<them>" --words
#        "<words>", the one writer of .vid/tw/handed's engines line: `engines <them> | stand-in: owner at <now>, words "<words>"`
#   own-work on|off "<words>"   (GM-4 K11, L1; GM §6: the phase's first write is one the owner names) the owner's switch of /vid next's
#        step 2, ViD's own work: `setup-answered key=own-work value="on|off" words="<words>" at=<now>` in .vid/plan/setup; next.sh
#        own-work reads it. Step 2 writes nothing until it reads on
#   walk-stage <N> "<words>" | read-walk <N> "<words>" | write-summary <N> "<words>"   (GM-4 K4, GM M16; vid-stage-close) once the call's
#        lines list it: close.sh walk <N> (the brief, then the walker started by walk.sh start, a session of its own no call waits for),
#        close.sh read-walk <N>, close.sh summary <N> (the summary's facts; its words are the skill's); its line then taken out of
#        .vid/next/stage-moves, an event `stage-move` keeping the owner's words
#   answer <#<n>:<k>|Q<n>|change:<n>> [<its answer>…] "<words>"   (T8; vid-answer, GM-4 K6) queue.sh answer, the one entry of every answer: a
#        team question by its place (`there` when the owner answered it on GitHub), any `Q<n>` line with the answer it takes; queue.sh
#        refuses one it does not hold open
#   tell #<n> go|do|note <words file> "<words>"   (vid-tell; the DevAgent communication design §3, §8) tell.sh post <n> <kind> --file
#        <words file> --words "<words>": one message to the team on an open issue of theirs; a move the owner may name at any time, so no
#        line of the listing is asked for it
#   task <key> "<words>"   (vid-tickets; the DevAgent communication design §4.3, §8) github.sh tw-hand task <key> --words "<words>": the task
#        ticket of the file .vid/tw/tasks/<key>.md; a move the owner may name at any time, as tell is
#   decline <what> [<subject>] "<words>"   (T9; vid-answer, GM-4 F4) queue.sh answer … decline "<words>" for each `Q<n>` line of a
#        trigger of that what (and subject) the last call raised and no answer closed
#   done "<kind> <subject>" "<words>"   (T12; vid-answer, GM-4 F4) queue.sh answer … done "<words>" for the `Q<n>` line of that move,
#        or of that critical trigger, the last call raised: off the to-do list
#   team-change #<n> <id> [added|dropped] yes|no "<words>"   (T7; vid-answer) team-change.sh <n> <id> yes|no "<words>", which amends or
#        withdraws each ticket the change reaches through the one ticket path, all of them in one pass (CALL-COST K17); the kind,
#        added or dropped, needed only for a change the last call did not raise (CALL-COST §7), and checked whenever named
#   After any move, each ticket it amended, withdrew or reopened is read back from GitHub (the one read, next.sh read) into
#   .vid/round/read (T10)
#   GM-3 U6, the re-plan's three moves (vid-replan), each checked against the listing as every move is:
#   planning-analysis [<kind> [<subject>]]… [without #<n> <id> | without <step>]…   (U3, U5) the last move named, if named: checked
#        here alone (`checked planning-analysis -: …`, its arguments named); the analysis itself is the vid-replan skill's, which the
#        conversation runs after the call's moves with those arguments, since it writes the candidate. Records nothing
#   implement-replan "<words>" [--review <file>]   (U4) named once a call at most; replan.sh apply --words "<words>" [--review <file>]: --review the fresh
#        agent's review the call makes when the line says the rows ViD's planner adds need one. FB-3 C5 (g): named with no fresh
#        proposal, it makes it and shows it, and applies nothing (its exit 4); named again, it applies what was shown. BL-B1:
#        while a content listed is kept (.vid/next/listed-content), the proposal made again is applied in the same move when it does
#        the same as what was listed, and otherwise shown, nothing applied; the move's line and the `proposal due:` line say so. Its exit 3, a post left owed, is done
#        (the owed post a move of the next call); 4, the proposal stale, is shown again, not done
#   GM-4 F9 (I5): a draft of the door is asked through the owner's queue (queue.sh ask draft) and landed by the owner's answer yes
#   (answer Q<n> yes "<words>"); no move of its own
# Prints a line a move: `done <kind> <subject>: <what>`, under an answer to a change handed in change.sh's lines, indented, `refused <kind> <subject> at <step>: <its words>` (the step's output
#   under it, indented), `again <kind> <subject>: <why>; shown again, not done` (then its move and warning lines), `not done <kind>
#   <subject>: <why>`, `not saved: …`; then `after the moves:` and the lines, when a move ran; then the re-plan's
#   question, when one is due.
#   Exit 0; 1 when the call's lines cannot be made or kept, or a save fails; 2 a usage error, before anything.
#   GM-4 F5, K1: the apply posts through github.sh tw-hand itself; the `post` entry made for it is cut
# FP-P2 OW-5: call first rolls back a landing stopped from outside (lib.sh landing_recover); a failed recovery ends the call with its line.
# Usage: sh checks/next-move.sh call [<move> [-- <move>]…] | shell <page>
# serves: tickets
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
VID_CALLER=next; export VID_CALLER
W=$(mktemp -d); MK=''; MS=''; QD=.vid/decide/queue
trap 'stopsay $? "${LINENO:-}"; rm -rf "$W"' EXIT; sigend
TAB=$(printf '\t')
usage() { sed -n 's/^# Usage: /usage: /p' "$0" >&2; exit 2; }
ref() { STS_=1; echo "ViD next-move: refused — $*" >&2; exit 1; }
one() { printf '%s' "$1" | tr '\t\n' '  ' | tr '"' "'"; }   # the owner's words on one line (GM-2 §5)

case ${1:-} in
  shell) [ $# -eq 2 ] && [ -f "$2" ] || usage; D=$(cd "$(dirname "$2")" && pwd); PG=$(basename "$2")
    [ "$PG" = REPLAN-PAGE.html ] || ref "the page is REPLAN-PAGE.html, not $PG"
    cat > "$W/sh" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Re-plan page</title>
<style>
:root { color-scheme: light dark; --bg: #ffffff; }
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) { --bg: #16161a; } }
:root[data-theme="dark"] { --bg: #16161a; }
html, body { margin: 0; height: 100%; background: var(--bg); }
iframe { display: block; border: 0; width: 100%; height: 100%; }
</style>
</head>
<body>
<iframe src="REPLAN-PAGE.html" title="The re-plan page"></iframe>
</body>
</html>
HTML
    put "$D/replan-shell.html" < "$W/sh" || exit 1; echo "shell $D/replan-shell.html"; exit 0 ;;
  call) shift; landing_recover ;;   # FP-P2 OW-5: a landing stopped from outside rolled back first (lib.sh)
  *) usage ;;
esac
# FB-3 D2: a call that ends on a failure leaves the part it was at stopped, with what it needs (PST), kept by the connect's end; on its
# own, where no parts are named, it writes nothing of the panel's
PST='a look at the chat, which says why it stopped'
pend_() { _rc=$?; [ "$_rc" != 1 ] || pneed "$PST"; rm -rf "$W"; }
trap 'stopsay $? "${LINENO:-}"; pend_' EXIT

# the moves named, one file each, an argument a line (a newline or tab in one written as a space), `--` between two
mkdir "$W/m"; NM=0; NEW=1; NIR=0
for a in "$@"; do if [ "$a" = -- ]; then [ "$NEW" = 0 ] || usage; NEW=1; continue; fi
  [ "$NEW" = 0 ] || { NM=$((NM + 1)); : > "$W/m/$NM"; NEW=0; }; printf '%s\n' "$(printf '%s' "$a" | tr '\t\n' '  ')" >> "$W/m/$NM"; done
[ $# -eq 0 ] || [ "$NEW" = 0 ] || usage
arg() { sed -n "$1p" "$F"; }
# the grammar of each, checked before anything is done
i=0; while [ $i -lt "$NM" ]; do i=$((i + 1)); F=$W/m/$i; na=$(grep -c '' "$F"); k=$(arg 1); s=$(arg 2)
  case $k in
    publish) { [ "$na" = 3 ] || { [ "$na" = 5 ] && [ "$(arg 4)" = --title ]; }; } && printf '%s' "$s" | grep -Eq '^[A-Za-z0-9._-]+$' && ! printf '%s' "$s" | grep -Eq '^[0-9]+$' ||
               { echo "ViD next-move: usage — publish <step> \"<words>\" [--title \"<title>\"]: the step by its id, never by a number" >&2; exit 2; } ;;
    engines|done) [ "$na" = 3 ] || { echo "ViD next-move: usage — $k \"<…>\" \"<words>\"" >&2; exit 2; } ;;
    own-work) [ "$na" = 3 ] && case $s in on|off) true ;; *) false ;; esac || { echo 'ViD next-move: usage — own-work on|off "<words>"' >&2; exit 2; } ;;
    tell) [ "$na" = 5 ] && printf '%s' "$s" | grep -Eq '^#?[0-9]+$' && case $(arg 3) in go|do|note) true ;; *) false ;; esac || { echo 'ViD next-move: usage — tell #<n> go|do|note <the words'"'"' file> "<words>"' >&2; exit 2; } ;;
    task) [ "$na" = 3 ] && printf '%s' "$s" | grep -Eq '^t[1-9][0-9]*$' && [ -n "$(arg 3 | tr -d ' \n')" ] || { echo 'ViD next-move: usage — task <key> "<words>"' >&2; exit 2; } ;;
    walk-stage|read-walk|write-summary) [ "$na" = 3 ] && printf '%s' "$s" | grep -Eq '^[0-9]+$' || { echo "ViD next-move: usage — $k <N> \"<words>\": the stage by its number" >&2; exit 2; } ;;   # GM-4 K4
    answer) [ "$na" -ge 3 ] && printf '%s' "$s" | grep -Eq '^(#?[0-9]+:[0-9]+|Q[0-9]+|change:[0-9]+)$' || { echo 'ViD next-move: usage — answer <#<n>:<k>|Q<n>|change:<n>> [<its answer>…] "<words>"' >&2; exit 2; } ;;
    decline) [ "$na" = 3 ] || [ "$na" = 4 ] || { echo 'ViD next-move: usage — decline <what> [<subject>] "<words>"' >&2; exit 2; } ;;
    amend|withdraw|reopen) [ "$na" = 3 ] && { printf '%s' "$s" | grep -Eq '^#?[0-9]+$' || { [ "$k" = withdraw ] && printf '%s' "$s" | grep -Eq '^t[1-9][0-9]*$' && [ -n "$(arg 3 | tr -d ' \n')" ]; }; } || { echo "ViD next-move: usage — $k #<n> \"<words>\"$([ "$k" != withdraw ] || echo ', or withdraw t<k> "<words>" for a task not sent')" >&2; exit 2; } ;;
    # CALL-COST §7 (part 7): the kind, added or dropped, between the id and the answer, named for a change the last call did not raise
    team-change) printf '%s' "$s" | grep -Eq '^#?[0-9]+$' && { { [ "$na" = 5 ] && case $(arg 4) in yes|no) true ;; *) false ;; esac; } ||
        { [ "$na" = 6 ] && case $(arg 4) in added|dropped) true ;; *) false ;; esac && case $(arg 5) in yes|no) true ;; *) false ;; esac; }; } ||
        { echo 'ViD next-move: usage — team-change #<n> <id> [added|dropped] yes|no "<words>"' >&2; exit 2; } ;;
    # GM-3 U6: planning-analysis's arguments are replan.sh scope's to judge; it is the last move named, since its analysis runs after them
    planning-analysis) [ "$i" = "$NM" ] || { echo 'ViD next-move: usage — planning-analysis is the last move named: its analysis runs after the call'"'"'s other moves' >&2; exit 2; } ;;
    implement-replan) [ "$na" = 2 ] || { [ "$na" = 4 ] && [ "$(arg 3)" = --review ]; } || { echo 'ViD next-move: usage — implement-replan "<words>" [--review <file>]' >&2; exit 2; }
      # named once a call, so a second never acts on words given before the first one's findings were shown
      NIR=$((NIR + 1)); [ "$NIR" = 1 ] || { echo 'ViD next-move: usage — implement-replan is named once a call: a second would act on words given before the first one was shown' >&2; exit 2; } ;;
    # GM-4 K11 (step 6): each move named with the skill whose entry it runs
    *) echo "ViD next-move: usage — $k is no move: publish, amend, withdraw, reopen and task (vid-tickets); answer, done, decline and team-change (vid-answer); planning-analysis and implement-replan (vid-replan); engines and own-work (vid-accept-step); tell (vid-tell); walk-stage, read-walk and write-summary (vid-stage-close), each by its kind and subject" >&2; exit 2 ;;
  esac; done

manual || ref 'the moves are GitHub manual'"'"'s (/vid next): this project is not in it'
[ -f .vid/round/read ] || ref "no read of this call (.vid/round/read): the call's read comes first (vid-read)"
# CALL-COST §5.1 (part 2): the read check's lines its read kept (github.sh rfsay), printed once by the call after it
[ ! -s .vid/tw/read-said ] || { cat .vid/tw/read-said; rm -f .vid/tw/read-said; }
# lines <file>: the call's lines, next.sh triggers from the records
lines() { sh "$HERE/next.sh" triggers > "$1" 2> "$W/te" && return 0; sed 's/^/    /' "$W/te" >&2; return 1; }
prog on 'Working out what changed'   # FB-3 D2
lines "$W/L" || ref "the call's lines could not be made (next.sh triggers): no move is done"
cp "$W/L" "$W/L0"   # CALL-COST §7 (part 7): this call's listing, as step 4 printed it (the same lines, no write between), for a move first shown here
# FB-3 C5 (g): duep <lines>: the one question of an own proposal due and not made; nothing is made here, the move named makes it
duep() { _c=$(awk -F'\t' '$1 == "context" && $2 == "proposal" && $3 == "due" { print $4; exit }' "$1"); [ -n "$_c" ] || return 0
  _s=$(took last own)   # BL-B1 R7: .vid/tw/took's newest own line (lib.sh took)
  if [ -n "$_s" ]; then _s="the last one took $_s seconds"; else _s="it writes each of the $(printf '%s' "$_c" | sed -n 's/.* of \([0-9]*\) open tickets .*/\1/p') open tickets again, some minutes"; fi
  # FB-3 E2, FB-4 A3: what the apply's posts lack, as the listed implement-replan says it
  _n=$(awk -F'\t' '$1 == "move" && $2 == "implement-replan" { x = $5; if (sub(/.*; missing for its posts: /, "", x)) print x; exit }' "$1"); [ -z "$_n" ] || _s="$_s; missing for its posts: $_n"
  # BL-B1: with a content kept as listed, a yes applies the proposal made again when it does the same (mv_apply)
  _y='makes it and shows it, and applies nothing'; if grep -q "^move${TAB}implement-replan${TAB}" "$1" && [ -s .vid/next/listed-content ] && [ -f .vid/next/proposal/target ]; then
    _y='makes it again and applies it if it does the same as what was listed, else shows it and applies nothing'; fi
  echo "proposal due: the re-plan's own proposal is not made. Make it now? It $_c; $_s. implement-replan \"<your words>\" $_y; named again, it applies what was shown"; }

# no <step> <words>: the move refused at its step, its output under it
NOK=''; no() { NOK=1; echo "refused $MK $MS at $1: $2"; [ ! -s "$W/so" ] || grep -v '^[[:space:]]*$' "$W/so" | head -n 20 | sed 's/^/    /'; : > "$W/so"; }
# step <what> <command…>: the command run, its output kept; a failure refuses the move at that step, its words its last line
step() { _w=$1; shift; "$@" > "$W/so" 2>&1 && return 0; no "$_w" "$(grep -v '^[[:space:]]*$' "$W/so" | tail -n 1)"; return 1; }
# raised <kind> <subject>: the queue keys of what the last call raised for that move (`move <kind> <subject>`) or trigger
# (`trigger <what> [<subject>]`), each with its raising, `<key>@<since>` a line (GM-4 F4, .vid/decide/queue/raised)
raised() { awk -F'\t' -v w="$1" -v k="$2" -v s="${3-}" 'BEGIN { x = (w == "move") ? 3 : 4 }
  { n = split($1, a, ":"); if (a[1] != w || a[2] != k) next; sb = $1; for (i = 1; i <= x; i++) sub(/^[^:]*:/, "", sb); if (s != "" && sb != s) next; print $1 "@" $2 "\t" a[3] "\t" a[4] }' "$QD/raised" 2> /dev/null; }
# chk <kind> <subject>: 0 when the call's lines hold the move with the hash the last call raised (or, shown, implement-replan's due line); 1 no such move now; 2 changed
chk() { _h=$(awk -F'\t' -v k="$1" -v s="$2" '$1 == "move" && $2 == k && $3 == s { print $4; exit }' "$W/L")
  _o=$(raised move "$1" "$2" | cut -f2 | head -n 1)
  [ -n "$_h" ] || { WHY="it is no move of the call's lines now"; return 1; }
  # CALL-COST §7 (part 7): a team change named with its kind is taken only as the read found it: the kind its line names
  if [ "$1" = team-change ] && [ -n "$TK" ]; then _k=$(tckind "$2")
    [ "$_k" = "$TK" ] || { WHY="the read found ${_k:-no added or dropped} ${2#* } on ${2%% *}, not $TK"; return 2; }; fi
  if [ -z "$_o" ]; then WHY='the listing the owner saw did not show it'
    # CALL-COST §7 (part 7): a team change named with its kind, as this call's listing showed it, taken here (FIRST); else shown again
    if [ "$1" = team-change ] && [ -n "$TK" ]; then fsc "$2" "$_h" && { FIRST=1; return 0; }; fi; return 2; fi
  # FB-3 C5 (g): an implement-replan whose line is the due one only makes and shows, whatever the listing held (replan.sh apply's exit 4)
  [ "$1" != implement-replan ] || ! grep -q "^context${TAB}proposal${TAB}due${TAB}" "$W/L" || return 0
  if [ "$1" = implement-replan ] && [ -s .vid/next/listed-content ] && [ -f .vid/next/proposal/target ]; then lcj || return 2; return 0; fi
  [ "$(printf %.12s "$_h")" = "$_o" ] || { WHY='what it would do, or its warnings, changed since the listing'; return 2; }; return 0; }
# CALL-COST §7 (part 7): tckind <#n id>, the kind (added or dropped) the call's team-change line for it names; fsc <#n id> <hash>, a
# team change no earlier call raised, taken in this call when exactly as found: its hash the one this call's listing printed
# ($W/L0), its line naming no ticket but #n, no `withdraw` warning on it; else 1, WHY saying which
tckind() { awk -F'\t' -v s="$1" '$1 == "move" && $2 == "team-change" && $3 == s { x = $5; sub(/^takes in or declines: /, "", x); sub(/ .*/, "", x); print x; exit }' "$W/L"; }
fsc() { _l=$(awk -F'\t' -v s="$1" '$1 == "move" && $2 == "team-change" && $3 == s { print $4; exit }' "$W/L0")
  [ "$_l" = "$2" ] || { WHY="$WHY, and it changed since this call's listing showed it$( [ -n "$_l" ] && [ "$RAN" ] && echo ': an earlier move of this call changed what it would do, or its warnings' )"; return 1; }
  _x=$(awk -F'\t' -v s="$1" '$1 == "move" && $2 == "team-change" && $3 == s { x = $5; while (match(x, /#[0-9]+/)) { t = substr(x, RSTART, RLENGTH); x = substr(x, RSTART + RLENGTH); if (t != n && !(t in o)) { o[t] = 1; l = l (l == "" ? "" : ", ") t } } print l; exit }' n="${1%% *}" "$W/L")
  [ -z "$_x" ] || { WHY="$WHY, and its yes reaches another ticket ($_x)"; return 1; }
  ! awk -F'\t' -v s="$1" '$1 == "warning" && $2 == "team-change" && $3 == s && $4 == "withdraw" { f = 1 } END { exit !f }' "$W/L" || { WHY="$WHY, and its yes withdraws ${1%% *}"; return 1; }; }
# lcj: BL-B1 R5.3 (F-52): implement-replan's yes judged on the content the listing kept (.vid/next/listed-content): 0 the same
# fingerprint, SAME the one line when the proposal was made again since; 2 another, WHY naming each item of the content that differs
lcj() { sh "$HERE/replan.sh" content > "$W/cn" 2> /dev/null || : > "$W/cn"; _fl=$(head -n 1 .vid/next/listed-content | cut -f1); _pl=$(head -n 1 .vid/next/listed-content | cut -f2)
  if [ "$(git hash-object "$W/cn" | cut -c1-12)" = "$_fl" ]; then
    [ "$(cat .vid/next/proposal/hash .vid/next/proposal/target 2> /dev/null | git hash-object --stdin | cut -c1-12)" = "$_pl" ] || SAME='the proposal was made again; what it does is the same, so your yes stands'; return 0; fi
  sed 1d .vid/next/listed-content > "$W/lc"; _d=$(awk -F'\t' 'FILENAME == ARGV[1] { O[$1] = $2; K[++n] = $1; next } { N[$1] = $2; if (!($1 in O)) K[++n] = $1 }
    END { for (i = 1; i <= n; i++) if (O[K[i]] != N[K[i]]) o = o (o == "" ? "" : ", ") K[i]; print o }' "$W/lc" "$W/cn")
  WHY="what it would do changed since the listing: ${_d:-its content could not be read}"; return 2; }
# open_ <key>: the queue holds the item open (no answer closed it)
open_() { ! awk -F'\t' -v k="$1" '$2 == k { f = 1 } END { exit !f }' "$QD/answers" 2> /dev/null; }
mvlines() { awk -F'\t' -v k="$1" -v s="$2" '($1 == "move" || $1 == "warning") && $2 == k && $3 == s' "$W/L"; }
# rread <why>: the call's read read again after a move posted, through the one read (GM-4 F3, next.sh read, round.sh read's), so the
# next move and the page read GitHub as it holds the tickets now; a read that fails leaves the call's read as it was, said once
# CALL-COST §5.3 (part 2): rread <why> <tickets>, the read scoped (github.sh round-read's rscope): the tickets named, `-` none, and any
# the call's read holds no line of read afresh with the pull-request lists, every other line kept from the call's read
rread() { VID_READ_TICKETS=${2:--} sh "$HERE/next.sh" read > "$W/rr" 2>&1 || echo "    the call's read could not be read again after $1: it stays as it was before the move ($(grep -v '^[[:space:]]*$' "$W/rr" | tail -n 1))"; }
# radd <n>: after a publish, the new ticket's `ticket` line and its body as GitHub holds them, by the one read
radd() { rread "#$1's publish" -; }
# GM-4 K1 (J1): hand <kind> <n or step> <its options…>: the move through the one ticket path, github.sh tw-hand, the vid-tickets
# skill's entry (its preparation, its checks, the post and the save its own), the owner's words given; its output kept, HRC its exit,
# HL the log's line count before it
hand() { HL=$(grep -c '' .vid/tw/log 2> /dev/null || echo 0); HRC=0; sh "$HERE/github.sh" tw-hand "$@" > "$W/so" 2>&1 || HRC=$?; }
# logged <what> <n>: the log holds a `<what> <n>` line since the move began
logged() { awk -v n0="$HL" -v w="$1" -v n="$2" 'NR > n0 && $1 == w && $2 == n { f = 1 } END { exit !f }' .vid/tw/log 2> /dev/null; }
lastl() { grep -v '^[[:space:]]*$' "$W/so" | tail -n 1; }

# rback <the log's line count before the move>: when the move amended, withdrew or reopened a ticket (its `amended`, `withdrawn` or `reopened` lines in the
# log since), the call's read read again through the one read (rread), so the next move and the page read each issue as GitHub holds
# it; a withdrawn one the read leaves out, as the log withdraws it
rback() { _rt=$(awk -v n0="$1" 'NR > n0 && ($1 == "amended" || $1 == "withdrawn" || $1 == "reopened") { print $2 }' .vid/tw/log 2> /dev/null | sort -un | paste -sd ' ' -); [ -n "$_rt" ] || return 0; rread 'the move' "$_rt"; }   # CALL-COST §5.3: those tickets scoped
# GM-4 K1 (J1): amend, withdraw and reopen through tw-hand; done once the log holds the act, though a later part of it failed
# BL-B1 R6 (F-54): mv_amends, the call's amend moves from this one on, in the owner's order, in one tw-hand amend call (one preparation),
# each with its own words; each later one checked against the listing as its own move is, a refused check refusing it alone, and
# marked done here (AMV), so the loop skips it; a ticket the call does not amend is refused alone, with the line naming it
mv_amends() { _ml=''; _j=$i; set --
  while [ "$_j" -le "$NM" ]; do _f=$W/m/$_j; if [ "$(sed -n 1p "$_f")" = amend ]; then _s="#$(sed -n 2p "$_f" | sed 's/^#//')"
      if [ "$_j" != "$i" ]; then AMV="$AMV $_j"; _c=0; chk amend "$_s" || _c=$?
        if [ "$_c" = 1 ]; then echo "not done amend $_s: $WHY"; _j=$((_j + 1)); continue; fi
        if [ "$_c" = 2 ]; then echo "again amend $_s: $WHY; shown again, not done"; mvlines amend "$_s"; _j=$((_j + 1)); continue; fi; fi
      _ml="$_ml ${_s#\#}"; set -- "$@" "${_s#\#}" --words "$(sed -n 3p "$_f")"; fi; _j=$((_j + 1)); done
  hand amend "$@"; _k=$(printf '%s\n' $_ml | grep -c .); _no=
  for N in $_ml; do MS="#$N"; _w=$(sed -n "s/^[[:space:]]*ViD github: #$N not amended: //p" "$W/so" | tail -n 1)
    if ! logged amended "$N"; then NOK=1; _no=1; echo "refused amend $MS at the ticket path: ${_w:-$(lastl)}"
    elif [ "$HRC" = 0 ] || [ "$_k" -gt 1 ]; then echo "done amend $MS: amended in the owner's words"
    else echo "done amend $MS: amended and recorded; then refused: $(lastl)"; fi; done
  [ -z "$_no" ] || grep -v '^[[:space:]]*$' "$W/so" | head -n 20 | sed 's/^/    /'
  grep '^left #[0-9]' "$W/so" || :; : > "$W/so"; }   # FP-P1 F-39: what an amendment left in the body, as tw-hand says it
mv_tick() { _l=$1; _d=$2; N=${MS#\#}; hand "$MK" "$N" --words "$(arg 3)"
  logged "$_l" "$N" || { no 'the ticket path' "$(lastl)"; return 0; }
  if [ "$HRC" = 0 ]; then echo "done $MK $MS: $_d in the owner's words"; else echo "done $MK $MS: $_d and recorded; then refused: $(lastl)"; fi
  grep '^left #[0-9]' "$W/so" || :; }   # FP-P1 F-39: what an amendment left in the body, as tw-hand says it
mv_team() { N=${MS%% *}; N=${N#\#}; ID=$(arg 3); if [ "$na" = 6 ]; then AN=$(arg 5); WD=$(arg 6); else AN=$(arg 4); WD=$(arg 5); fi; NA=$(grep -c '' .vid/next/team-answers 2> /dev/null || echo 0); PRC=0
  VID_FIRST_SHOWN=$FIRST sh "$HERE/team-change.sh" "$N" "$ID" "$AN" "$WD" > "$W/so" 2>&1 || PRC=$?   # CALL-COST §7: the record says so
  awk -F'\t' -v n0="$NA" -v n="$N" -v id="$ID" 'NR > n0 && $1 == n && $3 == id { f = 1 } END { exit !f }' .vid/next/team-answers 2> /dev/null || { no 'the team change' "$(grep -v '^[[:space:]]*$' "$W/so" | tail -n 1)"; return 0; }
  if [ "$PRC" = 0 ]; then echo "done team-change $MS: $AN, in the owner's words"; else echo "done team-change $MS: $AN recorded; then: $(grep -v '^[[:space:]]*$' "$W/so" | tail -n 1)"; fi
  [ ! -s "$W/so" ] || grep -v '^[[:space:]]*$' "$W/so" | sed 's/^/    /'; }
mv_publish() { S=$MS; WD=$(arg 3); if [ "$na" -ge 5 ]; then set -- --title "$(arg 5)"; else set --; fi
  hand publish "$S" --words "$WD" "$@"
  N=$(awk -v n0="$HL" 'NR > n0 && $1 == "published" { print $2 }' .vid/tw/log 2> /dev/null | tail -n 1)
  # tw-hand's exit 3 is the admission's hold, its line printed
  [ -n "$N" ] || { if [ "$HRC" = 3 ]; then no 'the admission' "$(lastl)"; else no 'the ticket path' "$(lastl)"; fi; return 0; }
  PE=$(lastl); WS=$(awk -F'\t' -v s="$S" '$1 == "warning" && $2 == "publish" && $3 == s { printf "%s%s %s", p, $4, $5; p = " | " }' "$W/L")
  mkdir -p .vid/next; printf '%s\t%s\t%s\t%s\t%s\n' "$N" "$S" "${WS:--}" "$(now)" "$(one "$WD")" >> .vid/next/published
  radd "$N"
  if [ "$HRC" = 0 ]; then echo "done publish $S: #$N posted, in the owner's words"; else echo "done publish $S: #$N posted and recorded; then refused: $PE"; fi
  }
# vid-tell: one message to the team through tell.sh post, its `told` line the move's
mv_tell() { K3=$(arg 3); F4=$(arg 4); WD=$(arg 5); step 'the message' sh "$HERE/tell.sh" post "${MS#\#}" "$K3" --file "$F4" --words "$WD" || return 0; echo "done tell $MS: $(tail -n 1 "$W/so")"; }
# a task ticket published through the ticket path, its number the move's
mv_task() { hand task "$MS" --words "$(arg 3)"; N=$(awk -v k="key=$MS" '$1 == "published" && $3 == "kind=task" && $4 == k { n = $2 } END { if (n != "") print n }' .vid/tw/log 2> /dev/null)
  logged published "$N" || { no 'the ticket path' "$(lastl)"; return 0; }
  if [ "$HRC" = 0 ]; then echo "done task $MS: #$N"; else echo "done task $MS: #$N published and recorded; then refused: $(lastl)"; fi; }
# P9-12: withdraw t<k>, a task not sent (its MK here is drop: no line of the call lists it, so none is checked)
mv_drop() { MK=withdraw; hand withdraw "$MS" --words "$(arg 3)"; logged task-dropped "$MS" || { no 'the ticket path' "$(lastl)"; return 0; }
  if [ "$HRC" = 0 ]; then echo "done withdraw $MS: dropped, never sent, in the owner's words"; else echo "done withdraw $MS: dropped and recorded; then refused: $(lastl)"; fi; }
# GM-4 F16: the engines through results.sh declare, the one writer of the handed record's engines line, with the owner's words
mv_engines() { E=$(arg 2); WD=$(arg 3)
  step 'the engines' sh "$HERE/results.sh" declare --engines "$E" --words "$WD" || return 0; echo "done engines $E: on record, the owner its stand-in"; grep '^close ' "$W/so" || :; }   # AUTO-START R10: each close that is out, changed or not
# GM-4 K11 (L1): own work's switch, the owner's words recorded as a setup line
mv_ownwork() { WD=$(arg 3); [ -n "$(printf '%s' "$WD" | tr -d '[:space:]')" ] || { no 'the words' "own work is switched only in the owner's words"; return 0; }
  mkdir -p .vid/plan; printf 'setup-answered key=own-work value="%s" words="%s" at=%s\n' "$MS" "$(one "$WD")" "$(now)" >> .vid/plan/setup
  echo "done own-work $MS: in the owner's words; /vid next's step 2 $( [ "$MS" = on ] && echo 'does ViD'"'"'s own work from the next call' || echo 'writes nothing')"; }
# GM-4 K4 (GM M16): the stage's walk and summary, moves the owner names, each close.sh's action of the vid-stage-close skill (walk,
# read-walk, summary <N>); once done, its line is taken out of .vid/next/stage-moves, so the call lists it no more
mv_stage() { WD=$(arg 3); [ -n "$(printf '%s' "$WD" | tr -d '[:space:]')" ] || { no 'the words' "the stage's moves go only on the owner's words"; return 0; }
  case $MK in walk-stage) _a=walk; _l=walk ;; read-walk) _a=read-walk; _l=walk-read ;; *) _a=summary; _l=summary ;; esac
  step "the stage's $_a" sh "$HERE/close.sh" "$_a" "$MS" || return 0; cp "$W/so" "$W/sto"
  { grep -vx "$_l $MS" .vid/next/stage-moves 2> /dev/null || true; } > "$W/smv"; put .vid/next/stage-moves < "$W/smv" || true
  ev "stage-move kind=$MK stage=$MS words=\"$(one "$WD")\""
  case $MK in walk-stage) if grep -q '^walk-helper ' "$W/sto"; then echo "done walk-stage $MS: $(grep '^walk-helper ' "$W/sto")"; else echo "done walk-stage $MS: the walker started (pid $(sed -n 's/^walk-started [0-9]* //p' "$W/sto")), a session of its own; no call waits for it"; fi ;;
    read-walk) echo "done read-walk $MS: $(grep -v '^[[:space:]]*$' "$W/sto" | tail -n 1)" ;;
    *) echo "done write-summary $MS: $(grep '^facts ' "$W/sto" | tail -n 1); its summary, in plain product words from those facts, is the vid-stage-close skill's" ;; esac; : > "$W/so"; }
# GM-4 K6: the answer, the owner's queue's one entry (queue.sh answer), its arguments as named
mv_answer() { set -- "${MS#\#}"; _j=2; while [ "$_j" -lt "$na" ]; do _j=$((_j + 1)); set -- "$@" "$(arg "$_j")"; done
  step 'the answer' sh "$HERE/queue.sh" answer "$@" || return 0; echo "done answer $MS: $(grep -v '^[[:space:]]*$' "$W/so" | tail -n 1)"; sed -n 's/^change-[a-z]* /    &/p' "$W/so"; }
# GM-4 F4: a decline answers each open `Q<n>` line of a trigger of that what (and subject) the last call raised
mv_decline() { WD=$(arg "$na"); DS=''; [ "$na" != 4 ] || DS=$(arg 3); raised trigger "$MS" "$DS" | cut -f1 > "$W/dk"; n=0
  while IFS= read -r _k; do open_ "$_k" || continue; step 'the decline' sh "$HERE/queue.sh" answer "$_k" decline "$WD" < /dev/null || return 0; n=$((n + 1)); done < "$W/dk"
  [ "$n" -gt 0 ] || { no 'the decline' "no $MS trigger${DS:+ for $DS} the last call raised waits on you: none is raised, or each is answered already"; return 0; }
  echo "done decline $MS${DS:+ $DS}: $n declined, in the owner's words"; }
# GM-3 U6: the re-plan's three moves, each the script's that holds its rules
mv_analysis() { _a=$(i=1; while [ "$i" -lt "$na" ]; do i=$((i + 1)); printf ' %s' "$(arg "$i")"; done)
  echo "checked planning-analysis -: as the listing showed it; the vid-replan skill runs the analysis after the call's moves, with ${_a:+the arguments$_a}${_a:-no arguments}"; }
mv_apply() { WD=$(arg 2); if [ "$na" = 4 ]; then set -- --review "$(arg 4)"; else set --; fi; PRC=0; DY=''
  grep -q "^context${TAB}proposal${TAB}due${TAB}" "$W/L" && [ -s .vid/next/listed-content ] && DY=1
  sh "$HERE/replan.sh" apply --words "$WD" "$@" > "$W/so" 2>&1 || PRC=$?
  # BL-B1: a yes that met the due line, a content kept, is judged on it once the apply made the proposal again: the
  # same fingerprint stands, said in R5.3's one line, and is applied in this move; another shows it again, naming what differs
  if [ "$PRC" = 4 ] && [ -n "$DY" ] && [ -f .vid/next/proposal/target ]; then SAME=''; LR=0; lcj || LR=$?
    if [ "$LR" = 2 ]; then echo "again implement-replan -: $(grep -v '^[[:space:]]*$' "$W/so" | tail -n 1 | sed 's/^ViD replan: refused — //'); $WHY; shown again, not done"; : > "$W/so"; mvlines planning-analysis -; return 0; fi
    if [ -n "$SAME" ]; then echo "implement-replan -: $SAME"; PRC=0; sh "$HERE/replan.sh" apply --words "$WD" "$@" > "$W/so" 2>&1 || PRC=$?; fi; fi
  case $PRC in
    0|3) rm -f .vid/next/listed-content; if [ "$PRC" = 0 ]; then echo "done implement-replan -: applied in the owner's words"; else echo "done implement-replan -: applied in the owner's words; a post is left owed, a move of the next call"; fi
       grep -v '^[[:space:]]*$' "$W/so" | sed 's/^/    /'; : > "$W/so" ;;
    4) echo "again implement-replan -: $(grep -v '^[[:space:]]*$' "$W/so" | tail -n 1 | sed 's/^ViD replan: refused — //'); shown again, not done"; : > "$W/so"; mvlines planning-analysis -; return 0 ;;
    *) no 'the apply' "$(grep -v '^[[:space:]]*$' "$W/so" | tail -n 1)"; return 0 ;;
  esac; }
# GM-4 F4: done answers the open `Q<n>` line of that move, or that critical trigger, the last call raised: off the to-do list
mv_done() { WD=$(arg 3); DK=${MS%% *}; DS=${MS#* }; [ "$DS" != "$MS" ] || DS=''
  { raised move "$DK" "$DS"; raised trigger "$DK" "$DS" | awk -F'\t' '$2 == "critical"'; } | cut -f1 | while IFS= read -r _k; do open_ "$_k" && echo "$_k"; done > "$W/dk"
  [ -s "$W/dk" ] || { no 'the to-do' "\"$MS\" is no to-do on your list: the last call raised no such move or critical trigger, or it is answered already"; return 0; }
  while IFS= read -r _k; do step 'the to-do' sh "$HERE/queue.sh" answer "$_k" done "$WD" < /dev/null || return 0; done < "$W/dk"; echo "done done $MS: off the to-do list, in the owner's words"; }

tmove() { case $MK in publish|amend|withdraw|drop|reopen|team-change) return 0 ;; esac; return 1; }   # a ticket move (K19)
i=0; RAN=''; AMV=''; while [ $i -lt "$NM" ]; do i=$((i + 1)); F=$W/m/$i; na=$(grep -c '' "$F"); MK=$(arg 1); MS=$(arg 2); TK=''; FIRST=''
  case " $AMV " in *" $i "*) continue ;; esac   # BL-B1 R6: an amend move already done in the call's one amendment
  [ -z "$RAN" ] || lines "$W/L" || { PST='a look at the chat: what changed could not be worked out again, so the moves after it were not done'; STS_=1; echo "not done $MK $MS: the call's lines could not be made again; the moves after it are not done"; exit 1; }
  case $MK in
    planning-analysis|implement-replan) MS=- ;;
    answer) case $MS in Q*|change:*) ;; *) MS="#${MS#\#}" ;; esac ;; withdraw) case $MS in t*) MK=drop ;; *) MS="#${MS#\#}" ;; esac ;; amend|reopen|tell) MS="#${MS#\#}" ;; team-change) MS="#${MS#\#} $(arg 3)" ;;
  esac
  case $MK in
    publish|amend|withdraw|reopen|team-change|planning-analysis|implement-replan|walk-stage|read-walk|write-summary) rc=0; SAME=''
      [ "$MK" != team-change ] || [ "$na" != 6 ] || TK=$(arg 4); chk "$MK" "$MS" || rc=$?
      # GM-3 U6: an implement-replan the lines no longer list has no fresh proposal now: planning-analysis says why
      if [ "$rc" = 1 ] && [ "$MK" = implement-replan ]; then echo "again implement-replan -: no proposal is ready to apply now; planning-analysis says why; shown again, not done"; mvlines planning-analysis -; continue; fi
      if [ "$rc" = 1 ]; then echo "not done $MK $MS: $WHY"; continue; fi
      if [ "$rc" = 2 ]; then echo "again $MK $MS: $WHY; shown again, not done"; mvlines "$MK" "$MS"; continue; fi
      # planning-analysis: checked, and done by the vid-replan skill after the call's moves; nothing here records or saves
      if [ "$MK" = planning-analysis ]; then mv_analysis; continue; fi
      [ -z "$SAME" ] || echo "$MK $MS: $SAME"   # BL-B1 R5.3: the one line
      # CALL-COST §7 (part 7): a team change this call found, taken on the owner's words and said so, its move and warning lines its evidence
      [ -z "$FIRST" ] || { echo "first shown in this call, taken on your words: $MK $MS"; mvlines "$MK" "$MS"; } ;;
    # a to-do that is a move of the call's lines is checked as its move is; a trigger's, and a decline, answer the queue's line,
    # whose key holds the evidence the owner saw (GM-4 F4)
    done) DK=${MS%% *}; DS=${MS#* }; [ "$DS" != "$MS" ] || DS=''
      if awk -F'\t' -v k="$DK" -v s="$DS" '$1 == "move" && $2 == k && $3 == s { f = 1 } END { exit !f }' "$W/L"; then rc=0; chk "$DK" "$DS" || rc=$?
        if [ "$rc" != 0 ]; then echo "again $MK $MS: $WHY; shown again, not done"; mvlines "$DK" "$DS"; continue; fi; fi ;;
  esac
  # the call's lock renewed before each move that runs after another, so a long call keeps it; CALL-COST §8.1 (K19, part 7): and
  # before a ticket move, the first too, its one renewal (its ticket path borrows it)
  [ -z "$RAN" ] && ! tmove || sh "$HERE/github.sh" lock-renew > "$W/lr" 2>&1 || { PST="a look at the chat: the call's lock could not be renewed, so the moves after it were not done"; sed 's/^/    /' "$W/lr"; STS_=1; echo "not done $MK $MS: the call's lock could not be renewed; the moves after it are not done"; exit 1; }
  : > "$W/so"; RAN=1; NL0=$(grep -c '' .vid/tw/log 2> /dev/null || echo 0)
  # CALL-COST §8.1 (K19, part 7): a ticket move's ticket path borrows the lock renewed above and leaves the records to the save below
  if tmove; then VID_MOVE_LOCK=1; export VID_MOVE_LOCK; else unset VID_MOVE_LOCK; fi
  case $MK in publish) mv_publish ;; engines) mv_engines ;; own-work) mv_ownwork ;; tell) mv_tell ;; task) mv_task ;; answer) mv_answer ;; decline) mv_decline ;; done) mv_done ;; amend) mv_amends ;; withdraw) mv_tick withdrawn withdrawn ;; drop) mv_drop ;; reopen) mv_tick reopened reopened ;; team-change) mv_team ;;
    implement-replan) mv_apply ;; walk-stage|read-walk|write-summary) mv_stage ;; esac
  unset VID_MOVE_LOCK; rback "$NL0"
  sh "$HERE/github.sh" state-save > "$W/sv" 2>&1 || { PST='a look at the chat: the records were not saved, so the moves after it were not done'; sed 's/^/    /' "$W/sv"; STS_=1; echo "not saved: the records after $MK $MS could not be saved ($(tail -n 1 "$W/sv")); the moves after it are not done"; exit 1; }
done

if [ "$NM" -gt 0 ]; then [ -z "$RAN" ] || lines "$W/L" || ref "the call's lines after the moves could not be made (next.sh triggers)"
  [ -z "$RAN" ] || { echo 'after the moves:'; grep -v "^counted$TAB" "$W/L" > "$W/Ls"; sh "$HERE/next.sh" short "$W/Ls"; }; fi   # FB-3 C5: one line a kind
prog on 'Your list'   # FB-3 D2
duep "$W/L"
# FB-5 A1 (S4, S5): the call's last lines kept for the owner's list (next-page.sh); the list itself is the vid-sort skill's, after this
mkdir -p .vid/next; put .vid/next/lines < "$W/L" || { PST='a look at the chat: the lines of the call could not be kept'; ref "the call's lines could not be kept (.vid/next/lines)"; }
# GM-4 F4: what the call raised kept in the owner's queue, each trigger and move a `Q<n>` line
sh "$HERE/queue.sh" raise "$W/L" > "$W/so" 2>&1 || { PST='a look at the chat: your list could not be kept'; sed 's/^/    /' "$W/so" >&2; ref 'what the call raised could not be kept (queue.sh raise)'; }
# BL-B1 R5.2: when the listing raises implement-replan with a proposal made, its content kept as listed (.vid/next/listed-content): its
# first line the fingerprint it raised and 12 hex of the proposal's hash and target (which analysis it was), then replan.sh content's
# lines; a listing that shows it due keeps the one there (BL-B1), the proposal still made; else none is kept
if grep -q "^move${TAB}implement-replan${TAB}" "$W/L" && ! grep -q "^context${TAB}proposal${TAB}due${TAB}" "$W/L" && [ -f .vid/next/proposal/target ] && sh "$HERE/replan.sh" content > "$W/cn" 2> /dev/null; then
  { printf '%s\t%s\n' "$(git hash-object "$W/cn" | cut -c1-12)" "$(cat .vid/next/proposal/hash .vid/next/proposal/target 2> /dev/null | git hash-object --stdin | cut -c1-12)"; cat "$W/cn"; } | put .vid/next/listed-content || ref 'the listed proposal could not be kept (.vid/next/listed-content)'
elif grep -q "^move${TAB}implement-replan${TAB}" "$W/L" && grep -q "^context${TAB}proposal${TAB}due${TAB}" "$W/L" && [ -f .vid/next/proposal/target ]; then :
else rm -f .vid/next/listed-content; fi
exit 0
