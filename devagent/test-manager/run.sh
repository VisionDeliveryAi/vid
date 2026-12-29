#!/bin/sh
# Purpose: DevAgent's test manager's run script (v0.26.10.24.1 R4, v0.26.10.24.2 R2, R4, R5, v0.26.10.24.4 R2, R4, R5, v0.26.10.26.2 R8). One reported test run: at a
# named commit, in a clean checkout, in every engine, its report pushed alone on its branch in the form of ViD's contract. It reads
# the dev setup record (setup.md, beside this file) and nothing of ViD's. Each process group it starts is stopped by its
# recorded id. A red-<ticket> ask runs in the primary engine alone and needs its rows: line. `engines:` goes in a report only
# when the run covered every engine the record declares.
#   run.sh run|start --setup <record> --ask <report id without its attempt> --commit <full id> [--select <runner words>]
#                    [--engines "<engine> …"] [--no-product] [--line "<a retested:, stand-in: or rows: line>"]…
#                    [--cases <file>], on red-<ticket> and pr-<n>-<head12> alone: the test author's ends (cases.sh), in the report as cases.txt, word for word
#                    a close chunk (v0.26.10.25.3 R8): --ask req-<issue>-p<k>c<k>, the chunk's rows and engines as given, and no line
#   run.sh run|start --setup <record> --ask req-<issue>-p1cx --commit <full id> --leave-out "<row id> …|none" [--select "<runner words>"]
#                    a stage's rest chunk (v0.26.10.26.1 R7): the cases outside the rows, in the primary engine alone: the suite less the cases of the
#                    rows --leave-out names (every chunk's rows and the deploy-owed rows, v0.26.10.26.7 R7). The runner is told to leave them out by the
#                    record's leave-form:; with none, the whole suite runs and the report drops them. --select stands as given. The report holds none of
#                    them, nor their covers:. With no case left, it holds none, its outer tag closed, and results.txt the line `none left`
#   run.sh run|start --setup <record> --ask req-<issue>-p<k>c<k> --commit <full id> --against <address> [--signin "<role> <address>"]… [--select …] [--engines …]
#                    a staging run's chunk, CS (v0.26.10.26.2 R8): the asked rows against that address, the runner given it as BASE_URL and the sign-ins as
#                    SIGNIN, a "<role> <address>" line each; nothing is started or stopped, no services: or logs: read. CR and CP chunks too (v0.26.10.27.1 R8)
#   run.sh run|start … --ask req-<issue>-p<k>c<k> … --plant-red <row id>…     the labelled plant, for a test alone (v0.26.10.27.1 R8): each case of that row
#                    reads failed in the pushed report, nothing else changed, and results.txt names it, plant: <row id> — …; refused when the row has no case
#   run.sh run|start --setup <record> --here <clone> [--select <runner words>] [--engines "<engine> …"]
#                    the builder's own run: the clone as it stands, or, in parts or in rows, a copy of it made at the start; the primary engine or the ones
#                    named, the same environment, limits, watcher and leftovers check. It fetches nothing, pushes nothing, writes no report; its cases files are named in the result
#   run.sh run|start --setup <record> --ask pr-<n>-<head12> --commit <full id> --faults <list>     list: <row> TAB <patch, from the list's
#                    folder> TAB <control row, or none> TAB <runner words>. One fault at a time, primary engine, a clean checkout; the report is a new attempt
#                    with the newest one's files and faults/<row>/; what could not run has inconclusive.txt, and the next still runs
#   run.sh run|start … --whole     in one environment and one piece, whatever the record's split: says: the setup's measuring and proving runs, and the red run they ride on
#                    With split: files in the record and environments: over 1, a long run is cut into parts, whole test files or a fault each, and up to two helpers, this
#                    script again in the folders <run folder>+2 and +3, take parts while the machine has places to spare; it stays one run, with one report (the units, below)
#   run.sh run|start … --together <n>     1 to 5: rows of test files side by side in each environment, by the record's shares:, in place of the record's together: (the rows, below). 1 is
#                    one test file after another, as on every chunk of a stage's full run; over 1, with --whole, the setup's step 12. A red and a fault run never go in rows
#   run.sh run|start … --ticket <n>, on red-<ticket> and pr-<n>-<head12> alone: the ticket's plain text is kept in the run folder. A red run's result then names each
#                    transition no case name holds, as it does each row. After a change to test files alone a head run runs those files alone (kept:, below)
#   run.sh blind --setup <record> --commit <full id>     prints a fresh folder under the work folder, that tree as one new commit; needs only repo:
#   run.sh grade --setup <record> --ask grade-pr-<n>-<head12> --file <grade.txt> [--second <grade.txt>]     pushes it alone, by: GR first, its commit on origin; with --second, the two readers joined, one line a row (v0.26.10.25.2 R1)
#                    [--doubts <work folder>/doubts-<ticket>.txt] (the testing strategy, N): refused, naming each, while a doubt left to the graders has no answer in the grade,
#                    `doubt <row> [<n>] answered — <why>` or a `breached test` line of its row; the answers go beside it, doubts.txt, never in grade.txt
#   (v0.26.10.27.2: an owner's grade ask the same, a finding's severity after its tag, `--reqs -` for a robustify ask's findings alone)
#   run.sh grade --setup <record> --ask grade-<issue> --commit <full id> --reqs "<REQ id> …" --file <grade.txt>     a stage grade, S1 (v0.26.10.26.1 R7): one reader; its
#                    commit the ask's; one line for each requirement the ask names, none other, none twice, each pass, partial, facade or absent with its reason; findings tagged bug or rule
#   run.sh sort --setup <record> --ask sort-pr-<n>-<head12> --lines <to-sort.txt> --file <sorted.txt>     pushes it alone, by: SR first, its commit on origin, its lines those of to-sort.txt one for one
#   run.sh ready --setup <record> --ticket <n> --pr <p> --head <full id>     before each ask (the testing strategy, amendment 1, R), read only, from origin: `ready`,
#                    exit 0; a `gap <row, or ticket> — <what is missing>` line each, exit 1; not checked, exit 2. Its rules: ready_, below
#   run.sh rows <a part's folder>     a run's own: the tests of a part in rows (rowsgo, below)
#   run.sh wait <run folder> [--long]   at most 200 seconds, or 1800 with --long, for a conversation's wait in the background, beside which its turn ends; prints the result, or `running` and the log's last line; a run gone with no result whose supervisor
#                    file holds a fork failure says it was lost to the host's process limit (v0.26.10.28.2, R1). A run gone with no result is
#                    retired by the wait or the stop that finds it (FP-P4 §5): cleared from its own copy of the record, its groups ended, its stop: run when its
#                    environment was up, then leftovers:, and its lines written as its result, 3 as its exit
#   run.sh slot take <record> <name> run|instance <folder> [<predecessor>] | slot free <name> <folder>     the machine's test environments (v0.26.10.28.2, R1, below), for deploy.sh
#   run.sh stop <run folder>     stops that run, by its pid and its start stamp alone; one that is gone with no result is retired, as wait does
#   run.sh fresh <run folder>    0 when its beat, `beat` in the run folder, the seconds a run writes there every 2 s from its start to its end, is
#                    under 60 s old: a run whose pid this side cannot see is alive while it beats (list, the save, wait, the slot); a beat permits no signal
# The measure: a run that ran tests says in its result, `ran: …`, how many tests ran at once, how many could have with no limit on environments, what cost the rest, and how long it
# waited before it began, in minutes; the run folder's `measure` holds the same in seconds (MEASX, below). It is never in a report and decides nothing; dm.sh measure adds the runs up
# `start` is `run`, detached: it prints the run folder. Exit, and wait's exit: 0 pushed (a head's first run whose head clashes with main by then says so in a second line), or an own run ended; 1 not run (such a head that clashes with main before it: no environment was taken), or `not pushed: vid-results/<id>: <the step>`:
# its report, built in the machine's temporary space, could not be pushed; 2 no results report twice, nothing pushed; 3 stopped by its watcher, a service's death or stop, nothing pushed; 75 still running.
# v0.26.10.24.7: a failed stop: keeps the environment, writes stop-failed in the work folder and stops every later run until a setup pass removes it; a process that cannot be signalled is not gone; stop and wait act on the recorded start alone; a log past log-bytes: (100 MB) keeps its end; memory admission, by the record's measured: and free-memory:.
# BL2-1 D1: each run folder of run and start holds run.txt, the run's own record, a line each, times in UTC: `ask <ask, or here>`, `started <time>`,
# and at its end, by any path that writes its exit, `ended <time>`, `exit <code>` and `report <report id, or ->`. With agents: conversation in the work
# folder's dm-note.txt, a run's start and its end are posted at once (dm.sh live); the loop's tick posts them otherwise
# A run reads the record once, at its start, and keeps it in its folder, setup.txt: only max-environments: is read again, while it waits for an environment
# serves: dev side (0.26.10.28.4, M9)
set -eu
# FIX-BATCH-T2 (OW-1): a git call to GitHub that moves nothing ends (https: under 1 byte a second for 60 seconds; ssh: a handshake
# or a connection silent for a minute), each only when the user set none, in the environment or in git's own setting for GitHub
if [ -z "${GIT_HTTP_LOW_SPEED_LIMIT:-}" ] && [ -z "$(git config --get-urlmatch http.lowSpeedLimit https://github.com 2>/dev/null || true)" ]; then GIT_HTTP_LOW_SPEED_LIMIT=1; export GIT_HTTP_LOW_SPEED_LIMIT; fi
if [ -z "${GIT_HTTP_LOW_SPEED_TIME:-}" ] && [ -z "$(git config --get-urlmatch http.lowSpeedTime https://github.com 2>/dev/null || true)" ]; then GIT_HTTP_LOW_SPEED_TIME=60; export GIT_HTTP_LOW_SPEED_TIME; fi
if [ -z "${GIT_SSH_COMMAND:-}${GIT_SSH:-}" ] && [ -z "$(git config --get core.sshCommand 2>/dev/null || true)" ]; then GIT_SSH_COMMAND='ssh -o ConnectTimeout=60 -o ServerAliveInterval=15 -o ServerAliveCountMax=4'; export GIT_SSH_COMMAND; fi
die() { echo "run.sh: $*${NETW:+ ($NETW)}" >&2; exit 1; }
# mvr <from> <to> (0.26.11.1.4, R6): a rename tried up to 5 times, 1 s apart, since a synced folder may refuse one for a moment; non-zero, the two as
# they were, when every try fails. ViD's own record writes use the same helper; this script loads none of ViD's
mvr() { _mn=1; until mv -f "$1" "$2"; do [ "$_mn" -lt 5 ] || return 1; _mn=$((_mn + 1)); sleep 1; done; }
# BL2-1 D1: utc, the record's time; rended <run folder> <exit> <report>: the end's three lines, once; dmlive: dm.sh live, in a conversation's work folder alone
RD=$(cd "$(dirname "$0")" && pwd -P); . "$RD/../own-session.sh"; utc() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
# every git ls-remote, fetch, push, pull and clone with a time limit and one more try, a stop said on standard error and kept in NETW (devagent/net.sh)
TAB=$(printf '\t'); NETN=run.sh; . "$RD/../net.sh"
rended() { [ -f "$1/run.txt" ] && ! grep -q '^ended ' "$1/run.txt" || return 0; printf 'ended %s\nexit %s\nreport %s\n' "$(utc)" "$2" "$3" >> "$1/run.txt"; }
# dmlive bg: detached, at start, which so never waits on the notes save (phase 8 part 8)
dmlive() { [ "$(sed -n 's/^agents: *//p' "$W/dm-note.txt" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')" = conversation ] || return 0
  if [ -n "${1:-}" ]; then DM_WORK=$W nohup sh "$RD/../dev-manager/dm.sh" live > /dev/null 2>&1 < /dev/null 9>&- & return 0; fi
  DM_WORK=$W sh "$RD/../dev-manager/dm.sh" live > /dev/null 2>&1 < /dev/null || true; }
CMD=${1:-}; [ $# -eq 0 ] || shift
# stamp <pid>: its start, as nothing moves it (v0.26.10.25.2.1, F-003, F-016): the boot's id and /proc's start in ticks on Linux and WSL, where ps's start
# drifts; under Git Bash, whose /proc start moves with its boot time and whose ps has no -o, the two read together, in seconds; else ps's (macOS)
PROC=${VID_PROC:-/proc}; win() { case $(uname -s) in MINGW*|MSYS*|CYGWIN*) return 0 ;; esac; return 1; }
stamp() { if [ -r "$PROC/$1/stat" ]; then t=$(sed 's/^.*) //' "$PROC/$1/stat" | cut -d' ' -f20); if win; then b=$(sed -n 's/^btime //p' "$PROC/stat" 2>/dev/null); echo $((${b:-0} + t / $(getconf CLK_TCK))); else echo "$(cat "$PROC/sys/kernel/random/boot_id" 2>/dev/null):$t"; fi; else ps -o lstart= -p "$1" 2>/dev/null; fi; }
# is <pid> <file>: it lives, and is the process whose stamp the file holds, never another that took the number; under Git Bash within 1 s, the rounding of the two
is() { r=$(cat "$2" 2>/dev/null) && kill -0 "$1" 2>/dev/null && s=$(stamp "$1") && [ -n "$s" ] || return 1; [ "$s" = "$r" ] && return 0; win || return 1; case $r$s in *[!0-9-]*) return 1 ;; esac; [ $((s - r)) -ge -1 ] && [ $((s - r)) -le 1 ]; }
# same <run folder>: its pid lives, and is the process that recorded its start
same() { p=$(cat "$1/pid"); kill -0 "$p" 2>/dev/null && { [ ! -f "$1/lstart" ] || is "$p" "$1/lstart"; }; }
# fresh <run folder>: its beat, the seconds the run writes there at least every 10 s from its start to its end, is under 60 s old. A run in
# another pid space (WSL read from Git Bash) is alive while it beats, whatever kill -0 says; a beat never permits a signal (stop requires same)
fresh() { _b=$(cat "$1/beat" 2>/dev/null) || return 1; case $_b in ''|*[!0-9]*) return 1 ;; esac; _a=$(($(date +%s) - _b)); [ "$_a" -lt 60 ] && [ "$_a" -gt -60 ]; }
# rgo <run folder>: the run goes on, by its process or by its beat: wherever a run is judged alive or gone
rgo() { same "$1" || fresh "$1"; }
# beat: the run's beat, the current time in seconds, whole or not there
beat() { date +%s > "$D/beat.t" && mv -f "$D/beat.t" "$D/beat"; }
# v0.26.10.28.2 (R1, X-1): at most max-environments: (3) test environments up at once on the machine, counted across every agent and builder, whatever its
# work folder, in one folder, DEVAGENT_ENVIRONMENTS (~/.devagent/environments): a file a slot, its lines the holder's kind, its folder and, for a deployer's
# instance that replaces another, its predecessor's. A run is live while it runs with no exit, or while the environment its failed stop: kept stands (its
# `kept`, and the work folder's stop-failed); an instance while its checkout stands and its deploy runs, its target's `live` names it, or a recorded member
# lives; a replacement while it or its predecessor is. A slot is taken in one step, under the folder's lock (a mkdir), so two runs starting together never
# both see room. A lock whose holder is dead is cleared by one waiter at a time (`.lock.steal`), which reads it again first; a live holder's never
HLP=''; SL=${DEVAGENT_ENVIRONMENTS:-${HOME:-/tmp}/.devagent/environments}
rlive() { { [ ! -f "$1/exit" ] && [ -f "$1/pid" ] && rgo "$1"; } || { [ -f "$1/kept" ] && [ -f "$(dirname "$(dirname "$1")")/stop-failed" ]; }; }
ilive() { [ -d "$1/checkout" ] || return 1; _p=$(cat "$1/dp.pid" 2>/dev/null) && is "$_p" "$1/dp.lstart" && return 0; [ "$(cat "${1%/*}/live" 2>/dev/null)" != "${1##*/}" ] || return 0
  _q=$(cat "$1/port" 2>/dev/null || echo 0); [ "${_q:-0}" = 0 ] || ! nc -z -w 1 127.0.0.1 "$_q" > /dev/null 2>&1 || return 0   # its product answering, whatever its group
  for _m in "$1"/m.*; do [ -f "$_m" ] && is "${_m##*/m.}" "$_m" && return 0; done; return 1; }
slive() { _o=''; { read -r _k && read -r _f && { read -r _o || true; }; } < "$1" 2>/dev/null || return 1
  case $_k in run) rlive "$_f" ;; instance) ilive "$_f" || { [ -n "$_o" ] && ilive "$_o"; } ;; *) return 1 ;; esac; }
old() { [ -n "$(find "$1" -prune -mmin +1 2>/dev/null)" ]; }
# hlive <lock>: the lock's holder lives, the process its start stamp names (a dead holder's pid taken by another process is no holder)
hlive() { _p=$(cat "$1/pid" 2>/dev/null || true); [ -n "$_p" ] && [ -s "$1/at" ] && is "$_p" "$1/at"; }
sclear() { if mkdir "$1.steal" 2>/dev/null; then hlive "$1" || { [ ! -s "$1/at" ] && ! old "$1"; } || rm -rf "$1"; rm -rf "$1.steal"
  elif old "$1.steal"; then rm -rf "$1.steal"; fi; }
# ltake <lock>: one try, 0 it is this process's; a lock whose holder is gone is cleared on the way, for the next try
ltake() { if mkdir "$1" 2>/dev/null; then { echo $$ > "$1/pid" && stamp $$ > "$1/at"; } 2>/dev/null && [ "$(cat "$1/pid" 2>/dev/null)" = "$$" ] && return 0
    else hlive "$1" || { [ ! -s "$1/at" ] && ! old "$1"; } || sclear "$1"; fi; return 1; }
slock() { mkdir -p "$SL" 2>/dev/null || return 2; until ltake "$SL/.lock"; do sleep 1; done; }
# 0.26.12.12.0 (PH-3): first asked, first served. One that finds no room leaves .wait/<its name> there: a slot file's three lines, the time it first asked
# and its own max; each later ask writes it again, that time kept while the folder is its own. An earlier waiter counts while it lives (slive) and asked
# within a minute (old); a dead one's file is removed. In their order, one whose own max is above the count could take the room now, so the count goes up by
# one, and one whose max is not holds nobody back; then this one takes its environment if the count is still under its own max. A replacement never waits
# here. WA: the waiters ahead of this one
# stake <max> <name> <kind> <folder> [<predecessor>]: 0 taken, its slot kept by a live holder of that name (a replacement) or one of fewer than max live, the waiters before it counted; 1 none free; 2 no folder
# HLP, a helper's ask alone (below), its work folder's environments:, is the last in the line and is never written there. It takes a place only while nobody waits, fewer
# environments of its work folder are up than that, and none of them is still starting; the machine's last free one too, whoever asked before.
# Each ask but a helper's marks its work folder in .asked, by which dm.sh finds the work folders of this computer (sproved); every ask removes the marks of folders that are gone.
# NOH: why a helper got no place; - while an environment of its work folder is only starting
# LOOK (AUTO-START R4): a look alone, by the same rules, that takes and writes nothing: a number of environments counted as up besides, and the folder's own mark of one starting not counted
LOOK=''; stake() { slock || return 2; _n=${LOOK:-0}; _aw=${4%/*}; _aw=${_aw%/*}; _own=${LOOK:-0}; _bg=''
  for _s in "$SL"/*; do [ -f "$_s" ] && [ "${_s##*/}" != "$2" ] || continue; if slive "$_s"; then _n=$((_n + 1)); case $_k:$_f in run:"$_aw"/runs/*) _own=$((_own + 1)); [ ! -f "$_f/starting" ] || { [ -n "$LOOK" ] && [ "$_f" = "$4" ]; } || _bg=1 ;; esac; else rm -f "$_s"; fi; done
  [ -n "$HLP" ] || { mkdir -p "$SL/.asked" && printf '%s\n' "$_aw" > "$SL/.asked/$(printf %s "$_aw" | cksum | cut -d' ' -f1)"; } 2>/dev/null || :
  for _s in "$SL"/.asked/*; do [ ! -f "$_s" ] || [ -d "$(cat "$_s")" ] || rm -f "$_s"; done
  _r=1; WA=0; _wt=''; if [ -f "$SL/$2" ] && slive "$SL/$2"; then _n=-1; else
    [ "$(sed -n 2p "$SL/.wait/$2" 2>/dev/null)" != "$4" ] || _wt=$(sed -n 4p "$SL/.wait/$2"); case $_wt in ''|*[!0-9]*) _wt=$(date +%s) ;; esac; [ -z "$HLP" ] || _wt=99999999999
    _wq=$(for _s in "$SL"/.wait/*; do [ -f "$_s" ] && [ "${_s##*/}" != "$2" ] || continue; slive "$_s" || { rm -f "$_s"; continue; }; old "$_s" || echo "$(sed -n 4p "$_s") ${_s##*/} $(sed -n 5p "$_s")"; done | LC_ALL=C sort -k1,1n -k2,2 |
      LC_ALL=C awk -v n="$_n" -v t="$_wt" -v me="$2" 'NF == 3 && ($1 + 0 < t + 0 || ($1 + 0 == t + 0 && ($2 "") < (me ""))) { a++; if ($3 + 0 > n + 0) n++ } END { print n + 0, a + 0 }'); _n=${_wq% *}; WA=${_wq#* }; fi
  NOH=''; if [ -z "$HLP" ]; then :; elif [ "$WA" -gt 0 ]; then NOH='somebody waited for one'; elif [ "$_own" -ge "$HLP" ]; then NOH='other runs of this project had them'
  elif [ -n "$_bg" ]; then NOH=-; elif [ "$_n" -ge "$1" ]; then NOH="all were taken (max-environments: $1)"; fi
  if [ -n "$NOH" ]; then :
  elif [ -n "$LOOK" ]; then _r=0
  elif [ "$_n" -lt "$1" ]; then printf '%s\n%s\n%s\n' "$3" "$4" "${5:-}" > "$SL/$2" && { _r=0; rm -f "$SL/.wait/$2"; [ "$3" != run ] || : > "$4/starting"; } 2>/dev/null
  elif [ -z "$HLP" ]; then { mkdir -p "$SL/.wait" && printf '%s\n%s\n%s\n%s\n%s\n' "$3" "$4" "${5:-}" "$_wt" "$1" > "$SL/.wait/$2"; } 2>/dev/null || :; fi; rm -rf "$SL/.lock"; return $_r; }
# sfree <name> <folder>: that slot, given back
sfree() { [ -f "$SL/$1" ] || return 0; slock || return 0; { [ "$(sed -n 2p "$SL/$1")" = "$2" ] && rm -f "$SL/$1"; } 2>/dev/null || true; rm -rf "$SL/.lock"; }
# smax <record>: its max-environments:, 3 when it has none
smax() { v=$(sed -n 's/^max-environments: *//p' "$1" | head -n 1 | tr -d ' \r'); case $v in '') echo 3 ;; *[!0-9]*|0*) return 1 ;; *) echo "$v" ;; esac; }
# CASEX: a cases file's cases, a line each: P, the case's name and passed|failed|setup|errored|skipped (setup: a failure or an error whose message begins so), as ViD reads them;
# with F, its test file too, by the case's file, or with none its classname, and its seconds, nothing when the runner gave no time
DECF='function chr(n) { return (n > 8 && n < 127) ? sprintf("%c", n) : "?" }
  function hex(s,   i, v) { v = 0; for (i = 1; i <= length(s); i++) v = v * 16 + index("0123456789abcdef", tolower(substr(s, i, 1))) - 1; return v }
  function dec(s) { gsub(/&lt;/, "<", s); gsub(/&gt;/, ">", s); gsub(/&quot;/, "\"", s); gsub(/&apos;/, "\047", s)
    while (match(s, /&#[0-9]+;/)) s = substr(s, 1, RSTART - 1) chr(substr(s, RSTART + 2, RLENGTH - 3) + 0) substr(s, RSTART + RLENGTH)
    while (match(s, /&#[xX][0-9a-fA-F]+;/)) s = substr(s, 1, RSTART - 1) chr(hex(substr(s, RSTART + 3, RLENGTH - 4))) substr(s, RSTART + RLENGTH)
    gsub(/&amp;/, "\\&", s); return s }
'
CASEX="$DECF"'function attr(t, a,   v, q, p) { if (!match(t, "[ \t\n\r]" a "[ \t\n\r]*=[ \t\n\r]*[\"\047]")) return ""; q = substr(t, RSTART + RLENGTH - 1, 1); v = substr(t, RSTART + RLENGTH); p = index(v, q); return dec(substr(v, 1, p - 1)) }
  function setup(m) { if (m !~ /[^ \t\n\r]/) { m = $0; sub(/^[^>]*>/, "", m) } sub(/^[ \t\n\r]+/, "", m); sub(/^[^ \t]*(Error|Exception|Failed|Failure):[ \t]*/, "", m); return m ~ /^setup:/ }
  function end() { if (c) print P "\t" n "\t" (k == 4 ? "errored" : k == 3 ? "setup" : k == 2 ? "failed" : k == 1 ? "skipped" : "passed") (F ? "\t" fl "\t" sc : ""); c = 0 } BEGIN { RS = "<" } NR == 1 { next }
  /^testcase([ \t\n\r\/>]|$)/ { end(); n = attr(" " $0, "name"); gsub(/[\t\r\n]/, " ", n); k = 0; c = 1
    if (F) { fl = attr(" " $0, "file"); if (fl == "") fl = attr(" " $0, "classname"); sub(/^\.\//, "", fl); gsub(/[\t\r\n]/, " ", fl); sc = attr(" " $0, "time"); if (sc != "") sc += 0 }; if ($0 ~ /^[^>]*\/>/) end(); next }
  /^\/testcase/ { end(); next } c && /^(failure|error|skipped)([ \t\n\r\/>]|$)/ { x = /^skipped/ ? 1 : setup(attr(" " $0, "message")) ? 3 : /^error/ ? 4 : 2; if (x > k) k = x } END { end() }'
# fits <repository> <main> <head>: git's own merge of the head and main, in objects alone: 0 when it is clean, 1 when it is not, the clashing paths printed in
# a line. A commit that is not there (no main yet), a git too old to try it and any other end: nothing said, 0, and the work goes on; GitHub has the last word, at the merge
fits() { for _fc in "$2" "$3"; do git -C "$1" cat-file -e "$_fc^{commit}" 2>/dev/null || return 0; done; _fr=0; _fo=$(git -C "$1" merge-tree --write-tree --name-only "$2" "$3" 2>/dev/null) || _fr=$?
  [ "$_fr" = 1 ] || return 0; printf '%s\n' "$_fo" | awk 'NR == 1 { next } $0 == "" { exit } { printf "%s%s", s, $0; s = ", " }'; return 1; }
# ready (the testing strategy, amendment 1, R): the ask's rule checked before `vid: decide <head>` (../agents/dev-manager.md, the ask), and every
# row a case, read only from origin into a copy in the machine's temporary space, removed at its end; it starts nothing. It names only what ViD's
# decision at that head gives too, and nothing it may not, with one exception, `gap ticket — conflicts with main: <paths>`: ViD never says that a head clashes with main now: no head report (none at the head, its newest attempt not whole, or naming another
# commit); a row of the plain ticket's Rows, or a journey's transition, with no case of it in any engine, in any attempt at that head (not a known limit, a deploy-owed,
# retired or could-not-run-there row, nor a rule row with no covers: above 0, whose reason is its covers: line); and, of a row whose cases all passed in
# every engine, by the format's rules for a fault: a break of it at this head its test misses; a needed fault (a faulted row's, the skeleton's, a retested
# row's, or that of a row no case of which failed in a red run, once each red run there can be read) with no folder at this head and no proof that stands from an earlier report of the pull request, one asked at a head ViD never decided among them; a
# needed fault left inconclusive, its control named when that did not pass in the head report, with no such proof and no failed case of it in a red run;
# the grade a ticket asking T5 or a task owes (not a reached ticket, not a follow-up); of that grade's lines, while no sort report is there, a weak test
# (`breached test`) with no break of it at the grade's own head, and the sort, once a line is `breached product`, `unclear`, or of a deploy-owed row,
# each of a row not a known limit and not disputed. It never says whether a red is a good one, nor reads a covers: count beyond 0
# Of a row whose line names cases, `a break for each of its cases [1] [3]`, it asks one thing first: whether a break was made for each, all in this head's newest report or in one
# earlier report that still stands, each in its own folder, `<row>-case-<n>`: else `no break of its case [<n>]`, the ones this head's newest report lacks. What a break is worth is read
# as above, by that case's own tests, as ViD does; a control's needs no forbidden-effect line. Two limits: it looks up no earlier ticket, and it asks more than ViD of a row proven
# before a note named one case more, or before a named case was shown elsewhere
# tk_ <plain ticket>: what it holds, a line each: kind, follows:, T5, engines, rows (marks, transitions), faulted rows, rows that could not run there; `cas`, the cases a row's line
# names, with `reached` for a line under Rows a ruling reached, which asks them once the row is retested; `ctl`, a row's control cases; `far`, a row so named that is none of the
# ticket's own. A note's lines under `Faulted rows, as they now stand:` replace the row's, the newest last
tk_() { LC_ALL=C awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t\r]+$/, "", s); return s }
    function casl(l) { if (!match(l, /: a break for each of its cases( [[][0-9]+[]])+,/)) return ""; l = substr(l, RSTART, RLENGTH - 1); sub(/^[^[]*/, "", l); return l }
    function ctls(l,   o) { o = ""; while (match(l, /[[][0-9]+[]][ \t]*control:/)) { o = o " " substr(l, RSTART, index(substr(l, RSTART), "]")); l = substr(l, RSTART + RLENGTH) } return o }
    function say(l, how,   w) { split(l, w, " "); sub(/:$/, "", w[2]); if (!(w[2] in CS)) co[++nc] = w[2]; CS[w[2]] = casl(l); CH[w[2]] = how; return w[2] }
    { sub(/\r$/, "") } $0 == "Faulted rows, as they now stand:" { nw = 1; next }
    nw && /^- [A-Z]+-[0-9]+:/ { print "flt\t" say($0, "-"); next } nw && !/^[ \t]*$/ && !/^[->]/ { nw = 0 }
    /^> .*[|] *cases:/ { a = tr(substr($1, 3)); b = tr($2); if (a !~ /^[A-Z]+-[0-9]/) a = b; if (!(a in CO) || s == "Rows") CO[a] = ctls($0) }
    /^- T5 / { print "t5" } /^## / { s = substr($0, 4); next }
    s == "Header" && /^- kind: / { print "kind\t" tr(substr($0, 9)); next } s == "Header" && /^- follows: / { print "follows"; next }
    s == "Engines" && /^- (primary|also): / { sub(/^- [a-z]+: /, ""); print "eng\t" tr($0); next }
    s == "Rows" && /^> / { a = tr(substr($1, 3)); b = tr($2); id = (a ~ /^[A-Z]+-[0-9]/) ? a : b; o[++n] = id; t = 0; p = index($0, "transitions:")
      if (p) { r = " " substr($0, p + 12); while ((q = index(r, " " (t + 1) ". ")) > 0) { r = substr(r, q + 1); t++ } } N[id] = t; next }
    s == "Rows" && match($0, /^- [^ ]+ marks: /) { split($0, w, " "); m = substr($0, RLENGTH + 1); gsub(/\t/, " ", m); M[w[2]] = m; next }
    s == "Rows" && /^- [A-Z]+-[0-9]+ could not run there: / { split($0, w, " "); print "unrun\t" w[2]; next }
    s == "Faulted rows" && /^- [A-Z]+-[0-9]/ { print "flt\t" say($0, "-"); next }
    s == "Rows a ruling reached" && /^- [A-Z]+-[0-9]/ && casl($0) != "" { say($0, "reached"); next }
    END { for (i = 1; i <= nc; i++) if (CS[co[i]] != "") { print "cas\t" co[i] "\t" CS[co[i]] "\t" CH[co[i]]; if (CO[co[i]] != "") print "ctl\t" co[i] "\t" CO[co[i]]; if (!(co[i] in N)) print "far\t" co[i] }
      for (i = 1; i <= n; i++) printf "row\t%s\t%s\t%d\n", o[i], (M[o[i]] == "" ? "-" : M[o[i]]), N[o[i]] }' "$1"; }
ready_() { _s=''; _n=''; _p=''; _h=''; RU='usage: run.sh ready --setup <record> --ticket <n> --pr <p> --head <full id>'
  rno() { echo "run.sh: ready: $*; not checked" >&2; exit 2; }
  while [ $# -gt 0 ]; do [ $# -ge 2 ] || rno "$RU"; case $1 in --setup) _s=$2 ;; --ticket) _n=$2 ;; --pr) _p=$2 ;; --head) _h=$2 ;; *) rno "$RU" ;; esac; shift 2; done
  case $_n in ''|*[!0-9]*) rno "$RU" ;; esac; case $_p in ''|*[!0-9]*) rno "$RU" ;; esac
  case $_h in ''|*[!0-9a-f]*) rno 'the head must be a full id' ;; esac; [ "${#_h}" -eq 40 ] || rno 'the head must be a full id'
  [ -f "$_s" ] || rno "no dev setup record at '$_s'"; W=$(cd "$(dirname "$_s")" && pwd -P)
  REPO=$(sed -n 's/^repo: *//p' "$_s" | head -n 1 | tr -d '\r'); [ -n "$REPO" ] || rno 'the record has no repo: line'
  TK=$W/tickets/$_n-plain.md; [ -f "$TK" ] || rno "no plain ticket at $TK"; H=$(printf %s "$_h" | cut -c1-12)
  X=$(mktemp -d "${TMPDIR:-/tmp}/vid-ready.XXXXXX") || rno 'no folder could be made in the temporary space'; trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$X"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "run.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
  git init -q --bare "$X/r" > /dev/null 2>&1 || rno "git init failed in $X"
  o=$(git ls-remote --heads "$REPO" "vid-results/pr-$_p-*" "vid-results/grade-pr-$_p-*" "vid-results/sort-pr-$_p-*" "vid-results/red-$_n-*" refs/heads/main 2>/dev/null) || rno "the results branches of $REPO could not be read${NETW:+ ($NETW)}"
  printf '%s\n' "$o" | awk '$2 ~ /^refs\/heads\/vid-results\// { print substr($2, 12) }' > "$X/refs"
  if [ -s "$X/refs" ]; then git -C "$X/r" fetch -q "$REPO" $(sed 's|.*|+refs/heads/&:refs/heads/&|' "$X/refs") > /dev/null 2>&1 || rno "the results branches of $REPO could not be fetched${NETW:+ ($NETW)}"; fi
  rg() { git -C "$X/r" "$@"; }
  FC=''; if printf '%s\n' "$o" | awk '$2 == "refs/heads/main" { f = 1 } END { exit !f }'; then rg fetch -q "$REPO" +refs/heads/main:refs/heads/main "$_h" > /dev/null 2>&1 || rno "main and the head $H of $REPO could not be fetched${NETW:+ ($NETW)}"
    FC=$(fits "$X/r" refs/heads/main "$_h") || FC="gap ticket — conflicts with main: $FC"; fi
  tk_ "$TK" > "$X/in"
  KD=$(sed -n 's/^kind	//p' "$X/in" | head -n 1); E=$(sed -n 's/^eng	//p' "$X/in" | tr '\n' ' ')
  [ ! -f "$W/known-limits.txt" ] || awk 'NF { print "kl\t" $1 }' "$W/known-limits.txt" >> "$X/in"
  # the head report: its newest attempt at this head, as ViD takes it: its folder alone on the branch, by: TM, this commit, a retested: line of
  # row ids, a cases file closing its outer tag for each engine. Taken, HS=read; not, HS=none, a gap. A fault folder in it with neither
  # inconclusive.txt nor a cases file closing its outer tag for the primary engine leaves HS=unsure: ViD may refuse the report, so no line on it
  # or its rows. Every cases file of the report is read, an engine the ticket does not ask too, whose failure fails a row. The attempts before it at this
  # head, those so taken, stand beside it (_a, 0 the newest): each row is read, in each engine, from the newest that holds a case of it, as ViD reads it
  HS=none; k=$(sed -n "s/^vid-results\/pr-$_p-$H-\([0-9][0-9]*\)\$/\1/p" "$X/refs" | sort -n | tail -n 1)
  closes() { t=$(grep -Eo '<testsuites?[ \t>/]' "$1" | head -n 1 | sed 's/[^a-z]*$//') && [ -n "$t" ] && grep -q "</${t#<}>" "$1"; }
  each() { for e in $E; do rg show "$R:$i/cases-$e.xml" > "$X/c" 2>/dev/null && closes "$X/c" || return 1; done; }
  taken() { i=$1; R=refs/heads/vid-results/$i; HR=none; EA=$E
    if [ -z "$(rg ls-tree -r --name-only "$R" | grep -v "^$i/" | head -n 1)" ] && rg show "$R:$i/results.txt" 2>/dev/null | tr -d '\r' > "$X/res" && [ "$(head -n 1 "$X/res")" = 'by: TM' ] && [ "$(sed -n 's/^commit: *//p' "$X/res" | head -n 1)" = "$_h" ] &&
      ! sed -n 's/^retested: *//p' "$X/res" | sed -E 's/[[:space:]]*[|][[:space:]]*why:.*$//' | tr ' ' '\n' | grep -v '^$' | grep -Evq '^[A-Z]+-[0-9][A-Za-z0-9-]*$'; then
      [ "$KD" != skeleton ] || EA=$(sed -n 's/^engines: *//p' "$X/res" | head -n 1); HR=read; [ -n "$EA" ] || HR=none
      for e in $EA; do rg show "$R:$i/cases-$e.xml" > "$X/c" 2>/dev/null && closes "$X/c" || { HR=none; break; }; done
      for d in $(rg ls-tree --name-only "$R:$i/faults" 2>/dev/null); do rg cat-file -e "$R:$i/faults/$d/inconclusive.txt" 2>/dev/null ||
          { rg show "$R:$i/faults/$d/cases-${EA%% *}.xml" > "$X/c" 2>/dev/null && closes "$X/c"; } || [ "$HR" = none ] || HR=unsure; done; fi; }
  _a=0; [ -z "$k" ] || for _j in $(sed -n "s/^vid-results\/pr-$_p-$H-\([0-9][0-9]*\)\$/\1/p" "$X/refs" | sort -rn); do taken "pr-$_p-$H-$_j"
    if [ "$_a" = 0 ]; then HS=$HR; E=$EA; [ "$HS" = read ] || break; elif [ "$HR" = unsure ]; then HS=unsure; break; elif [ "$HR" = none ]; then continue; fi
    for e in $(rg ls-tree --name-only "$R:$i" | sed -n 's/^cases-\(.*\)\.xml$/\1/p'); do rg show "$R:$i/cases-$e.xml" 2>/dev/null | LC_ALL=C awk -v P="c	$_a	$e" "$CASEX" >> "$X/in"; done
    sed -n 's/^covers: *//p' "$X/res" | awk -v a="$_a" '{ print "cov\t" a "\t" $1 "\t" $2 }' >> "$X/in"
    sed -n 's/^retested: *//p' "$X/res" | sed 's/[|].*//' | tr ' ' '\n' | awk -v a="$_a" 'NF { print "ret\t" a "\t" $1 }' >> "$X/in"; _a=$((_a + 1)); done
  # the breaks: the reports of the pull request that hold any, or a retested: line, this head's newest attempt first (0), then its earlier ones, then each
  # earlier head's, newest first, its retested: lines after its last attempt; of an attempt, only the folders a later one of its head does not hold unchanged. A
  # line each, by report: `rep`, its cases file's cases (`o`), each folder's control (`fd`), inconclusive.txt (`fi`), cases (`fc`) and forbidden-effect lines (`fx`). And each of those reports with a whole cases file for each engine, those whose folders a later one holds too: `all`,
  # its place, the newest 0, and whether it is at this head; `had`, each of its folders; `ad`, a row retested since the reports after it
  if [ "$HS" = read ]; then P1=${E%% *}; _k=0; _q=-1; _ph=''; mkdir "$X/a"; : > "$X/rt"; red_() { [ ! -s "$X/rt" ] || awk -v k="$_k" -v q="$_q" '{ print "or\t" k "\t" $1; print "ad\t" q "\t" $1 }' "$X/rt" >> "$X/in"; : > "$X/rt"; }
    for i in "pr-$_p-$H-$k" $(rg for-each-ref --sort=-committerdate --format='%(refname:lstrip=3)' "refs/heads/vid-results/pr-$_p-*" | awk -v c="pr-$_p-$H-$k" -v h="pr-$_p-$H-" '$0 != c { b = $0; sub(/-[^-]*$/, "", b); n = $0; sub(/.*-/, "", n); if (!(b in s)) { s[b] = ++m; B[m] = b } L[s[b], ++N[s[b]]] = $0; V[s[b], N[s[b]]] = n + 0 }
        END { for (p = 1; p <= 2; p++) for (i = 1; i <= m; i++) if ((B[i] "-" == h) == (p == 1)) while (1) { x = 0; for (j = 1; j <= N[i]; j++) if (!D[i, j] && (!x || V[i, j] > V[i, x])) x = j; if (!x) break; D[i, x] = 1; print L[i, x] } }'); do
      R=refs/heads/vid-results/$i; _hh=${i%-*}; [ "$_hh" = "$_ph" ] || { red_; : > "$X/seen"; _ph=$_hh; }; rg ls-tree "$R:$i/faults" 2>/dev/null | cut -d' ' -f3 > "$X/fl" || : > "$X/fl"
      ! each || { _q=$((_q + 1)); awk -F'\t' -v q="$_q" -v h="$([ "$_hh" = "pr-$_p-$H" ] && echo h || echo a)" 'BEGIN { print "all\t" q "\t" h } { print "had\t" q "\t" $2 }' "$X/fl" >> "$X/in"; }
      [ "$_hh" = "pr-$_p-$H" ] || rg show "$R:$i/results.txt" 2>/dev/null | tr -d '\r' | sed -n 's/^retested: *//p' | sed 's/[|].*//' | tr ' ' '\n' | grep . >> "$X/rt" || :
      grep -vxFf "$X/seen" "$X/fl" > "$X/new" || :; [ -s "$X/new" ] || continue; cat "$X/new" >> "$X/seen"; [ "$i" = "pr-$_p-$H-$k" ] || _k=$((_k + 1))
      rg archive "$R" "$i" 2>/dev/null | tar -xf - -C "$X/a" 2>/dev/null || rno "the report $i could not be read"; A=$X/a/$i; echo "rep	$_k	$([ "$_hh" = "pr-$_p-$H" ] && echo h || echo a)" >> "$X/in"
      [ "$_k" = 0 ] || for f in "$A"/cases-*.xml; do [ ! -f "$f" ] || { e=${f##*/cases-}; LC_ALL=C awk -v P="o	$_k	${e%.xml}" "$CASEX" "$f" >> "$X/in"; }; done
      while IFS=$(printf '\t') read -r _o d; do printf 'fd\t%s\t%s\t%s\n' "$_k" "$d" "$(head -n 1 "$A/faults/$d/control.txt" 2>/dev/null | tr -d ' \r')"
        if [ -f "$A/faults/$d/inconclusive.txt" ]; then printf 'fi\t%s\t%s\n' "$_k" "$d"; elif [ -f "$A/faults/$d/cases-$P1.xml" ]; then LC_ALL=C awk -v P="fc	$_k	$d" "$CASEX" "$A/faults/$d/cases-$P1.xml"
          { LC_ALL=C awk "$DECF"'{ print dec($0) }' "$A/faults/$d/cases-$P1.xml" | grep -Eo 'vid-forbidden-effect: [A-Za-z0-9-]+' || :; } | sort -u | awk -v k="$_k" -v d="$d" '{ print "fx\t" k "\t" d "\t" $2 }'; fi; done < "$X/new" >> "$X/in"; rm -rf "$A"; done; red_
    # the red runs: a case that failed there may be its row's red, which stands beside an inconclusive break
    for i in $(sed -n "s/^vid-results\/\(red-$_n-[0-9]*\)\$/\1/p" "$X/refs"); do R=refs/heads/vid-results/$i; [ "$(rg show "$R:$i/results.txt" 2>/dev/null | head -n 1 | tr -d '\r')" = 'by: TM' ] && rg show "$R:$i/cases-$P1.xml" > "$X/c" 2>/dev/null && closes "$X/c" || { echo rbad >> "$X/in"; continue; }
      LC_ALL=C awk -v P="rc	$i" "$CASEX" "$X/c" >> "$X/in"; done; fi
  # the ticket's one grade, as ViD reads it: the oldest grade branch's newest attempt, its folder alone, by: GR and a commit of that head; any
  # other, GR=unsure, no line on the grade or the sort
  GR=''; SO=''; GH=''; g=$(rg for-each-ref --sort=committerdate --format='%(refname:lstrip=3)' "refs/heads/vid-results/grade-pr-$_p-*" | head -n 1)
  if [ -n "$g" ]; then GR=unsure; g=${g%-*}; g=$g-$(sed -n "s/^vid-results\/$g-\([0-9][0-9]*\)\$/\1/p" "$X/refs" | sort -n | tail -n 1); R=refs/heads/vid-results/$g; c=${g%-*}; c=${c##*-}
    if [ -z "$(rg ls-tree -r --name-only "$R" | grep -v "^$g/" | head -n 1)" ] && rg show "$R:$g/grade.txt" 2>/dev/null | tr -d '\r' > "$X/gr" && [ "$(head -n 1 "$X/gr")" = 'by: GR' ]; then
      case $(sed -n 's/^commit: *//p' "$X/gr" | head -n 1) in "$c"*) GR=1; GH=$c; sed 's/^/g	/' "$X/gr" >> "$X/in" ;; esac; fi; fi
  ! grep -q '^vid-results/sort-pr-' "$X/refs" || SO=1
  LC_ALL=C awk -F'\t' -v HS="$HS" -v GR="$GR" -v SO="$SO" -v E="$E" -v GN="$([ -n "$GH" ] && [ "$GH" = "$H" ] && echo 1)" 'function norm(s) { gsub(/[-_.]/, "-", s); return s }
    function hit(n, id,   o, p, a, b, s) { id = norm(id); o = 1; while ((p = index(substr(n, o), id)) > 0) { a = o + p - 1; b = (a > 1) ? substr(n, a - 1, 1) : ""; s = substr(n, a + length(id), 1); if (b !~ /[A-Za-z0-9]/ && s !~ /[A-Za-z0-9]/) return 1; o = a + 1 } return 0 }
    # at(e, r): the attempt at this head, 0 the newest, the row is read from in the engine e; from(a, r), whether an engine reads it from the attempt a;
    # covered(r): the covers: line of each attempt an engine the ticket asks reads the rule row from is above 0, or of the newest when none holds it
    function at(e, r,   q, a) { if ((e, r) in AM) return AM[e, r]; a = -1; for (q = 1; q <= oc[0]; q++) if (oe[0, q] == e && (a < 0 || oa[q] < a) && hit(on[0, q], r)) a = oa[q]; return AM[e, r] = a }
    function from(a, r,   q) { for (q = 1; q <= oc[0]; q++) if (oa[q] == a && hit(on[0, q], r) && at(oe[0, q], r) == a) return 1; return 0 }
    function covered(r,   j, a, n) { n = 0; for (j = 1; j <= ne; j++) { a = at(en[j], r); if (a < 0) continue; n++; if (!((a, r) in cov) || cov[a, r] + 0 <= 0) return 0 } return n ? 1 : (((0, r) in cov) && cov[0, r] + 0 > 0) }
    # t3(k, r): the row passed in the report k, every case of it in every engine the ticket asks, none failed in another
    function t3(k, r,   j, q, g) { if ((k, r) in T3) return T3[k, r]; for (j = 1; j <= ne; j++) { g = 0; for (q = 1; q <= oc[k]; q++) if (oe[k, q] == en[j] && hit(on[k, q], r) && (k || oa[q] == at(en[j], r))) { if (os[k, q] == "passed") g = 1; else return T3[k, r] = 0 } if (!g) return T3[k, r] = 0 }
      for (q = 1; q <= oc[k]; q++) if (!index(" " E " ", " " oe[k, q] " ") && os[k, q] ~ /^(failed|errored)$/ && hit(on[k, q], r) && (k || oa[q] == at(oe[k, q], r))) return T3[k, r] = 0; return T3[k, r] = 1 }
    # own1(d, r): what the name of a test holds that is of the very case the folder d names, for a row whose line names cases
    function own1(d, r,   n) { if (!(r in cas) || (n = fcase(d)) == "-") return ""; gsub(/[^0-9]/, "", n); return "(^|[^a-z])case[^a-z0-9]*0*" n "([^0-9]|$)|(^|[^a-z0-9])" tolower(r) "[ \t]+([[][0-9]+[]][ \t]*)*[[]" n "[]]" }
    function scan(k, d, r, V,   q) { sn = sf = sb = 0; for (q = 1; q <= fc[k, d]; q++) if (hit(fn[k, d, q], r) && (V == "" || tolower(fn[k, d, q]) ~ V)) { sn++; if (fs[k, d, q] == "failed") sf++; else if (fs[k, d, q] != "passed") sb++ } }
    # break1(k, d, r, b): the break d of the report k on the row r of the journey b, as ViD reads it: missed, proven, inc, or nothing; CW, the control that did not pass in its report
    function break1(k, d, r, b,   c, t, n, f, V) { CW = ""; if ((k, d) in fi) return "inc"; c = fctl[k, d]; V = own1(d, r); scan(k, d, r, V); if (r != b && !sf) { for (t = 1; t <= nt[b]; t++) if (b "-T" t != r) { scan(k, d, b "-T" t); if (sf) return "" } scan(k, d, r, V) }
      if (!sn || sb) return "inc"; if (!sf) return "missed"; n = sn; f = sf; if (mk[b] ~ /[ ;]protection[ ;]/ && !index(" " ctl[b] " ", " " fcase(d) " ") && !((k, d, r) in fx) && !((k, d, b) in fx)) return "inc"
      if (c == "") return (KD == "skeleton") ? "proven" : "inc"; if (!t3(k, c)) { CW = c; return "inc" } if (c == r || c == b) { scan(k, d, c); return (sb || sn <= sf) ? "inc" : "proven" } scan(k, d, c); return (!sn || sf || sb) ? "inc" : "proven" }
    # breaks(k, r, b): of every break of the row in the report k, one its test misses first, then one it caught; BD, the folder; none, nothing, and HB whether it has any
    function breaks(k, r, b,   j, d, v, w, m, x) { w = ""; m = 0; BD = BC = ""; HB = 0; for (j = 1; j <= nd[k]; j++) { d = fd[k, j]; if (own(d) != r && own(d) != b) continue; HB = 1; v = break1(k, d, r, b); x = (v == "missed") ? 3 : (v == "proven") ? 2 : (v == "inc") ? 1 : 0; if (x > m) { m = x; w = v; BD = d; BC = CW } } return w }
    function own(d,   p) { if (d in OW) return OW[d]; for (p = length(d); p > 1; p--) if ((p == length(d) || substr(d, p + 1, 1) == "-") && (substr(d, 1, p) in ID)) return OW[d] = substr(d, 1, p); return OW[d] = "" }
    # stands(r, b): 1 when a break the row caught in an earlier report stands: none after it missed, and the row not retested since; 2 when only one left inconclusive does
    function stands(r, b,   k, v, i) { i = 0; if (((0, r) in ot) || ((0, b) in ot)) return 0; for (k = 1; k <= nk; k++) { if (!here[k] && ((r in rt) || (b in rt))) return 0; v = t3(k, r) ? breaks(k, r, b) : ""; if (v == "proven") return 1; if (v == "missed" || ((k, r) in ot) || ((k, b) in ot)) return i; if (v == "inc") i = 2 } return i }
    # fcase(d): the case a folder names, `[3]` of <row>-case-3, or nothing that a list of cases holds; unmade(r): the cases of the row its line names of which no break was made,
    # by the newest report, or nothing when one report still standing has a folder for each: none from before the row was retested
    function fcase(d) { d = tolower(d); return match(d, /-case[-_ ]*0*[0-9]+/) ? "[" num(substr(d, RSTART, RLENGTH)) "]" : "-" }
    function num(x) { gsub(/[^0-9]/, "", x); return x + 0 }
    function unmade(r,   q, j, n, a, m, m0) { n = split(cas[r], a, " "); for (q = 0; q <= nq; q++) { if (q && !hq[q] && (r in rt)) break; m = ""; for (j = 1; j <= n; j++) if (!((q, r, a[j]) in made)) m = m " " a[j]; if (m == "") return ""; if (!q) m0 = m; if ((q, r) in ad) break } return m0 }
    function red(r,   q, f, e) { if (KD == "skeleton") return 0; for (q = 1; q <= nrc; q++) { if (ri[q] != ri[q - 1]) { if (f && !e) return 1; f = e = 0 } if (hit(rn[q], r)) { if (rs[q] == "failed") f = 1; if (rs[q] == "errored" || rs[q] == "setup") e = 1 } } return f && !e }
    $1 == "kind" { KD = $2 } $1 == "follows" { FU = 1 } $1 == "t5" { T5 = 1 } $1 == "row" { o[++nr] = $2; mk[$2] = " " $3 " "; nt[$2] = $4; ID[$2] = 1; for (t = 1; t <= $4; t++) ID[$2 "-T" t] = 1 }
    $1 == "cas" { cas[$2] = $3; crc[$2] = ($4 == "reached") } $1 == "ctl" { ctl[$2] = $3 } $1 == "far" { o[++nr] = $2; mk[$2] = " - "; ID[$2] = far[$2] = 1 }
    $1 == "all" { nq = $2; hq[$2] = ($3 == "h") } $1 == "had" { made[$2, own($3), fcase($3)] = 1 } $1 == "ad" { ad[$2, $3] = 1 }
    $1 == "flt" { fl[$2] = 1 } $1 == "unrun" { un[$2] = 1 } $1 == "kl" { kl[$2] = 1 } $1 == "c" { q = ++oc[0]; oa[q] = $2; oe[0, q] = $3; on[0, q] = norm($4); os[0, q] = $5 }
    $1 == "o" { q = ++oc[$2]; oe[$2, q] = $3; on[$2, q] = norm($4); os[$2, q] = $5 } $1 == "rep" { nk = $2; here[$2] = ($3 == "h") } $1 == "or" { ot[$2, $3] = 1 } $1 == "rbad" { RB = 1 } $1 == "rc" { rn[++nrc] = norm($3); ri[nrc] = $2; rs[nrc] = $4 }
    $1 == "fd" { fd[$2, ++nd[$2]] = $3; fctl[$2, $3] = $4 } $1 == "fi" { fi[$2, $3] = 1 } $1 == "fx" { fx[$2, $3, $4] = 1 } $1 == "fc" { q = ++fc[$2, $3]; fn[$2, $3, q] = norm($4); fs[$2, $3, q] = $5 }
    $1 == "cov" { cov[$2, $3] = $4 } $1 == "ret" { ra[++nra] = $2; rr[nra] = $3 } $1 == "g" { gl[++ng] = $2 }
    END { ne = split(E, en, " "); for (i = 1; i <= nra; i++) { if (!ra[i]) rt[rr[i]] = 1; else if (!nt[rr[i]]) { if (from(ra[i], rr[i])) rt[rr[i]] = 1 } else for (t = 1; t <= nt[rr[i]]; t++) if (from(ra[i], rr[i] "-T" t)) rt[rr[i] "-T" t] = 1 }
      if (HS == "read" && KD == "skeleton") for (i = 1; i <= nr; i++) for (t = (nt[o[i]] ? 1 : 0); t <= nt[o[i]]; t++) { r = t ? o[i] "-T" t : o[i]; if ((t3(0, r) && breaks(0, r, o[i]) == "proven") || stands(r, o[i]) == 1) SK = 1 }
      if (HS == "none") print "gap ticket — no head report"
      else if (HS == "read") for (i = 1; i <= nr; i++) { b = o[i]; m = mk[b]; if (m ~ /[ ;](owed-[a-z-]*|seam)[ ;]/ || m ~ /^ retired;/ || (b in kl) || (b in un)) continue
        rule = (m ~ /[ ;]rule[ ;]/); cv = rule && covered(b); n = nt[b] + 0
        for (t = (n ? 1 : 0); t <= n; t++) { r = t ? b "-T" t : b; if (r in kl) continue; any = 0; for (q = 1; q <= oc[0]; q++) if (hit(on[0, q], r)) { any = 1; break }
          if (!any) { if ((!rule || cv) && !(b in far)) print "gap " r " — no case of it in the results"; continue }
          if (!t3(0, r) || (rule && !cv)) continue
          v = breaks(0, r, b); w = BC; hb = HB; if (v == "missed") { print "gap " r " — its fault not proven" (BD == r ? "" : ", faults/" BD) ": its test still passes with the break in"; continue }
          re = ((r in rt) || (b in rt)); if ((r in cas) && (re || !crc[r]) && (x = unmade(r)) != "") { print "gap " r " — no break of its case" x; continue } if (b in far) continue
          if (v == "proven" || SK || ((KD == "reached" || KD == "task") && !re)) continue   # retested, each transition owes its own proof: a break proves those it failed alone
          if (!re && KD != "skeleton" && !(r in fl) && !(b in fl) && (RB || red(r))) continue   # a row with no red owes its fault too
          x = stands(r, b); if (x == 1 || (v == "" && hb && !re) || ((v == "inc" || x == 2) && red(r))) continue
          print "gap " r " — " (v == "inc" ? "fault inconclusive" (w == "" ? "" : ": its control " w " did not pass in this head\047s report, or has no case there") : "no fault folder" (hb ? ": its journey\047s break fails another transition, and retested each needs its own proof" : "")) } }
      if (KD != "reached" && !FU && (T5 || KD == "task")) { if (GR == "") print "gap ticket — no grade report"
        else if (GR == 1 && !SO) { for (j = 1; j <= ng; j++) { l = gl[j]; if (l ~ /^(by|commit|finding):/ || index(l, "disputed: ") || split(l, w2, " ") < 2) continue; x = w2[1]; b = x; sub(/-T[0-9]+$/, "", b); if ((x in kl) || (b in kl)) continue
          if (w2[2] == "unclear" || (w2[2] == "breached" && (w2[3] != "test" || mk[b] ~ /[ ;](owed-[a-z-]*|seam)[ ;]/))) sr = 1; else if (w2[2] == "breached" && GN && HS == "read" && (x in ID) && !broken(x, b)) print "gap " x " — a weak test by the grade, with no break of it planted at this head" }
          if (sr) print "gap ticket — no sort report" } } }
    function broken(r, b,   j, k, v) { for (j = 1; j <= nd[0]; j++) if (own(fd[0, j]) == r || own(fd[0, j]) == b) return 1; for (k = 1; k <= nk; k++) if (here[k] && t3(k, r)) { v = breaks(k, r, b); if (v == "proven" || v == "missed") return v == "proven" } return 0 }' "$X/in" > "$X/gaps"
  [ -z "$FC" ] || printf '%s\n' "$FC" >> "$X/gaps"
  if [ -s "$X/gaps" ]; then cat "$X/gaps"; exit 1; fi; echo ready; exit 0; }
# a run works from REC, the record as it was read at its start and kept in the run folder's setup.txt: a record changed or removed later changes nothing
key() { printf '%s\n' "$REC" | sed -n "s/^$1: *//p" | head -n 1; }
lims() { SIL=$(key silent-seconds); SIL=${SIL:-1200}; SUL=$(key startup-seconds); SUL=${SUL:-3600}; LIM=$(key run-seconds); LIM=${LIM:-86400}
  SVE=$(key service-seconds); SVE=${SVE:-15}; LB=$(key log-bytes); LB=${LB:-104857600}; AW=0; WHY=''; LEFT=''; }
cap() { WHY="stopped: $2, last output at $LO
analyst due: cap stop=$1 last-output=$LO"; }
# step <start|tests|stop> <command>: its own process group, its output in the log, but start's in start.log: the product
# inherits that, and only what the tests print counts as not silent. One tick a second, counted, so a host sleep never
# counts. The watcher, on the step's own output, sets WHY and takes the group down. RC is the command's exit.
step() { O=$LOG; [ "$1" != start ] || O=$D/start.log; own sh -c 'cd "$1" && exec sh -c "$2"' sh "$CO" "$2" >> "$O" 2>&1 < /dev/null 9>&-
  echo "$P" >> "$D/groups"; stamp "$P" > "$D/g.$P" || true; SI=0; SU=0; SZ=$(wc -c < "$O"); LO=$(date -u '+%Y-%m-%dT%H:%M:%SZ'); SV=0
  while kill -0 "$P" 2>/dev/null; do sleep 1; AW=$((AW + 1)); SU=$((SU + 1)); SV=$((SV + 1)); B=$(wc -c < "$O")
    if [ "$B" != "$SZ" ]; then SZ=$B; SI=0; LO=$(date -u '+%Y-%m-%dT%H:%M:%SZ'); else SI=$((SI + 1)); fi
    if [ "$B" -gt "$LB" ]; then tail -c "$LB" "$O" > "$O.end"; cat "$O.end" > "$O"; rm -f "$O.end"; SZ=$(wc -c < "$O"); OFF=0; SO=0; fi
    [ -z "$OF" ] || [ -n "$HALT" ] || par || HALT=gone
    [ "$1" = stop ] && { [ "$SU" -lt "$SUL" ] || break; continue; }
    if [ -n "$HALT" ]; then WHY='stopped: by stop'
    elif [ "$SI" -ge "$SIL" ]; then cap silent "silent for ${SIL}s"
    elif [ "$1" = start ] && [ "$SU" -ge "$SUL" ]; then cap startup "start-up past ${SUL}s"
    elif [ "$AW" -ge "$LIM" ]; then cap limit "the run limit, ${LIM}s"
    elif [ "$1" = tests ] && [ -z "$AGAINST" ] && [ -n "$(key services)" ] && [ "$SV" -ge "$SVE" ]; then SV=0
      o=$( (cd "$CO" && sh -c "$(key services)") 2>/dev/null | head -n 1 || true); [ -z "$o" ] || WHY="stopped: service $o"; fi
    [ -z "$WHY" ] || break
  done
  if kill -0 "$P" 2>/dev/null; then kill -s TERM -- "-$P" 2>/dev/null || true; sleep 1; kill -s KILL -- "-$P" 2>/dev/null || true; fi
  RC=0; wait "$P" 2>/dev/null || RC=$?; }
# sweep: everything the run started has stopped; what has not is stopped now, by its group, and named. A process that cannot be signalled is there, not gone
there() { kill -s 0 -- "-$1" 2>/dev/null || kill -s 0 -- "-$1" 2>&1 | grep -q 'not permitted'; }
# endg <group>: ended, TERM and then KILL; 0 when it is still there
endg() { kill -s TERM -- "-$1" 2>/dev/null || true; sleep 1; kill -s KILL -- "-$1" 2>/dev/null || true; sleep 1; there "$1"; }
sweep() { for g in $(cat "$D/groups"); do there "$g" || continue
    if endg "$g"; then LEFT="${LEFT:-leftovers:} group $g not gone"; else LEFT="${LEFT:-leftovers:} stopped group $g"; fi; done
  : > "$D/groups"; rm -f "$D"/g.*; [ -z "$(key leftovers)" ] || { o=$( (cd "$CO" && sh -c "$(key leftovers)") 2>/dev/null | head -n 5 || true)
    [ -z "$o" ] || LEFT="${LEFT:-leftovers:} $o"; }; }
# down: the environment's stop:. An empty one is a failed one, never a stop. Failed, it is 1: the environment is kept, its words in GONE, its exit in EC,
# and stop-failed holds every later run
down() { _st=$(key stop); if [ -z "$(printf %s "$_st" | tr -d '[:space:]')" ]; then RC=1; _f="failed, it is empty in this run's record"; else step stop "$_st"; _f="failed, exit $RC"; fi
  [ "$RC" -ne 0 ] || { rm -f "$D/up"; return 0; }
  GONE="stopped: stop: $_f; the environment is kept, and no run goes until a setup pass mends it and removes $W/stop-failed"; EC=3; LEFT='leftovers: the environment, kept'; echo "$GONE" > "$W/stop-failed"; : > "$D/kept"; return 1; }
# mine <group>: a dead run's group is still its own, never a number used again since: its leader has the start stamp the run kept, g.<group>; the leader
# or its stamp gone, a member of it began while the run still beat (beat, or last once its writer ended). 1 another's; 2 it cannot be told, and the result says so
mine() { if [ -s "$D/g.$1" ] && kill -0 "$1" 2>/dev/null; then is "$1" "$D/g.$1"; return $?; fi; _q=$(ps -A -o pgid= -o etime= 2>/dev/null) && [ -n "$_q" ] || return 2
  printf '%s\n' "$_q" | awk -v g="$1" -v n="$(date +%s)" -v l="$(cat "$D/last" "$D/beat" 2>/dev/null | sort -n | tail -n 1)" '$1 == g { k = split($2, a, /[-:]/)
    if (n - a[k] - 60 * a[k - 1] - 3600 * a[k - 2] - 86400 * a[k - 3] <= l + 5) y = 1 } END { exit y ? 0 : 2 }'; }
# clear_ <run folder>: a run that died is cleared from its own record: the groups it started first, a start: that outlived it among them, then stop: when an
# environment was begun (up), then leftovers:. Its helpers' folders come before all that. It prints the result's lines
clear_() ( D=$1; W=$(cd "$D/../.." && pwd -P); REC=$(cat "$D/setup.txt"); LOG=$D/log; HALT=''; AGAINST=''; OF=''; lims
  hend; for h in "$D"+[23]; do [ ! -f "$h/kept" ] || cat "$W/stop-failed" 2>/dev/null || true; done
  RUN_ID=$(sed -n 1p "$D/id" 2>/dev/null); CO=$(sed -n 2p "$D/id" 2>/dev/null); [ -n "$RUN_ID" ] || { echo "${LEFT:-leftovers: none}"; exit 0; }
  for g in $(cat "$D/groups" 2>/dev/null); do there "$g" || continue; _m=0; mine "$g" || _m=$?
    case $_m in 0) ! endg "$g" || LEFT="${LEFT:-leftovers:} group $g not gone" ;; 2) LEFT="${LEFT:-leftovers:} group $g, which may be this run's" ;; esac; done; : > "$D/groups"
  if [ -f "$D/up" ]; then ENGINE=$(sed -n 1p "$D/up"); NO_PRODUCT=$(sed -n 2p "$D/up"); RESULTS=$(sed -n 3p "$D/up"); SELECTION=''; CASE_LIMIT=$(key case-limit); export ENGINE RESULTS SELECTION CASE_LIMIT NO_PRODUCT RUN_ID
    date +%s > "$D/last"; down || { printf '%s\n' "$GONE" "$LEFT"; exit 0; }; echo 'its environment was taken down'; fi
  sweep; echo "${LEFT:-leftovers: none}" )
# par: a helper's run goes on
par() { same "$OF" && [ ! -f "$OF/exit" ]; }
# hend: a run's helpers, its folders +2 and +3, are stopped, each by its own pid and start stamp, and their stop: waited for; one that is gone is cleared.
# What one left is told in LEFT
hend() { for h in "$D"+[23]; do [ -f "$h/pid" ] || continue
    until [ -f "$h/exit" ]; do if same "$h"; then kill -s TERM "$(cat "$h/pid")" 2>/dev/null || true; else retire "$h" || true; fi; [ -f "$h/exit" ] || sleep 1; done
    _l=$(sed -n 's/^leftovers: //p' "$h/result" | grep -vx none | head -n 1 || true); [ -z "$_l" ] || LEFT="${LEFT:-leftovers:} $_l"; done; }
# retire <run folder>: a run gone with no end is cleared and given one, its line its result and 3 its exit, by one caller at a time, which holds
# `clearing`; 1 while another is at it, or when the run shows itself again. A folder of an older version, with no setup.txt, is retired alone.
# v0.26.10.28.2 (R1): a supervisor that could not fork dies, its fork error in its supervisor file: the cause is said
goneword() { c=$(grep -Ei 'fork(: retry)?: resource temporarily unavailable|fork failed|cannot fork|dofork|errno 11' "$1/supervisor" 2>/dev/null | head -n 1 | cut -c1-160 || true)
  [ -z "$c" ] || c=": lost to the host's process limit ($c)"; echo "stopped: the run at $1 is gone, with no result$c"; }
retire() { ltake "$1/clearing" || return 1; _x=1; if [ -f "$1/exit" ]; then _x=0; else sleep 3; rgo "$1" || _x=0; fi
  if [ "$_x" = 0 ] && [ ! -f "$1/exit" ]; then m=$(goneword "$1")
    if [ -f "$1/setup.txt" ]; then m="$m
$(clear_ "$1")"; else m="$m
its environment was not looked at: the run is an older version's, with no record of its own"; fi
    # BL2-1 D1: its end in run.txt, posted at once in a conversation (W, its work folder), and only then its exit file, so a waiter returns after the post
    printf '%s\n' "$m" > "$1/result"; rended "$1" 3 - || true; W=$(cd "$1/../.." && pwd -P); dmlive; echo 3 > "$1/exit"; fi
  rm -rf "$1/clearing"; return "$_x"; }
# whole <report>: a report counts when it holds a case and ends with the closing tag of what it first opened: a killed
# runner's does not
# clean <report>: less the control characters XML does not allow. A runner that quotes a file it could not read puts them in, and a NUL among
# them makes grep take the report for a binary file, so a whole report read as none
clean() { [ ! -s "$1" ] || { LC_ALL=C tr -d '\000-\010\013\014\016-\037' < "$1" > "$1.t" && mvr "$1.t" "$1"; }; }
# v0.26.10.26.7 (R7): a rest chunk's report, and a part's (NC), may hold no case, when every case is a row's: its outer tag still closes (or closes itself)
whole() { case ${NC:+req-0-p1cx}$ASK in req-*-p1cx*) [ -s "$1" ] || return 1 ;; *) LC_ALL=C grep -aq "<testcase" "$1" 2>/dev/null || return 1 ;; esac; t=$(LC_ALL=C grep -aEo "<testsuites?" "$1" | head -n 1); [ -n "$t" ] || return 1
  tail -c 40 "$1" | tr -d " \n\r\t" | grep -q "</${t#<}>$" || { ! LC_ALL=C grep -aq "<testcase" "$1" && [ "$(LC_ALL=C grep -aEo '<testsuites?[ >/]' "$1" | grep -c .)" = 1 ] && tail -c 40 "$1" | tr -d " \n\r\t" | grep -q '/>$'; }; }   # self-closing: the outer tag alone
# XF: what the readers of a cases file share
XF='function norm(s) { gsub(/[-_.]/, "-", s); return s }
  function hit(n, id,   o, p, a, b, c) { o = 1; while ((p = index(substr(n, o), id)) > 0) { a = o + p - 1; b = (a > 1) ? substr(n, a - 1, 1) : ""; c = substr(n, a + length(id), 1); if (b !~ /[A-Za-z0-9]/ && c !~ /[A-Za-z0-9]/) return 1; o = a + 1 } return 0 }
  function chr(n) { return (n > 8 && n < 127) ? sprintf("%c", n) : "?" }
  function hex(s,   i, v) { v = 0; for (i = 1; i <= length(s); i++) v = v * 16 + index("0123456789abcdef", tolower(substr(s, i, 1))) - 1; return v }
  function dec(s) { gsub(/&lt;/, "<", s); gsub(/&gt;/, ">", s); gsub(/&quot;/, "\"", s); gsub(/&apos;/, "\047", s)
    while (match(s, /&#[0-9]+;/)) s = substr(s, 1, RSTART - 1) chr(substr(s, RSTART + 2, RLENGTH - 3) + 0) substr(s, RSTART + RLENGTH)
    while (match(s, /&#[xX][0-9a-fA-F]+;/)) s = substr(s, 1, RSTART - 1) chr(hex(substr(s, RSTART + 3, RLENGTH - 4))) substr(s, RSTART + RLENGTH)
    gsub(/&amp;/, "\\&", s); return s }
  function tagend(r,   i, c, q) { q = ""; for (i = 1; i <= length(r); i++) { c = substr(r, i, 1); if (q != "") { if (c == q) q = "" } else if (c == "\"" || c == "\047") q = c; else if (c == ">") return i } return 0 }
  function at(t, a,   v, q, p) { if (!match(t, "[ \t\r\n]" a "[ \t\r\n]*=[ \t\r\n]*[\"\047]")) return ""; q = substr(t, RSTART + RLENGTH - 1, 1); v = substr(t, RSTART + RLENGTH); p = index(v, q); return dec(substr(v, 1, p - 1)) }
  function name(t) { return at(t, "name") }'
# JOINX: a cases file's cases alone, each as the runner wrote it, for one outer tag; with SF, a list of test files, those of its files (KP 1) or the others (KP 0)
JOINX="$XF"'
  function fl(t,   f) { f = at(t, "file"); if (f == "") f = at(t, "classname"); sub(/^\.\//, "", f); gsub(/[\t\r\n]/, " ", f); return f }
  BEGIN { if (SF != "") while ((getline l < SF) > 0) S[l] = 1; RS = "<" } NR == 1 { next }
  !c && /^testcase[ \t\r\n\/>]/ { c = 1; cd = 0; e = tagend($0); t = substr($0, 1, e); p = (SF == "" || (fl(t) in S) == (KP + 0)); if (substr($0, e - 1, 1) == "/") { if (p) print "<" t; c = 0 } else if (p) printf "<%s", $0; next }
  !c { next } cd || /^!\[CDATA\[/ { if (p) printf "<%s", $0; cd = !index($0, "]]>"); next }
  /^\/testcase[ \t\r\n]*>/ { if (p) print "</testcase>"; c = 0; next } { if (p) printf "<%s", $0 }'
# rowsgo <unit folder>: the tests step of a part that goes in rows, up to five calls of run: at one moment in one environment, each with its own list of test files
# (rows/<i>.files, by divide), results file and LANE. When the last has ended, one call more runs the rest, by itself: the part's own list less every file that gave a case in
# a row's whole report, or, for a part that is all but a list, NOT_FILES, that list and those files. Then one report of all. A row whose report is not whole, or holds a file that is
# not its own, counts for nothing, its covers: lines neither, and leaves rows/<i>.not. The rest's report not whole, or with a file already done: no report, and the pass is made again, one after another
rowsgo() { U=$1; RU=$U/rows; RF=$U/../..; K=${U##*/}; REC=$(cat "$RF/setup.txt"); ASK=''; NC=1; RUNC=$(key run); LB=$(key log-bytes); LB=${LB:-104857600}; TO=$RESULTS; : > "$RU/done.t"; ps_=''
  N=$(cat "$RU/n"); i=1; while [ "$i" -le "$N" ]; do echo "row $i: $(paste -sd , - < "$RU/$i.files" | sed 's/,/, /g')"
    ( ONLY_FILES=$(cat "$RU/$i.files"); NOT_FILES=''; RESULTS=$RU/$i.xml; LANE=$i; exec sh -c "$RUNC" ) >> "$RU/$i.log" 2>&1 & ps_="$ps_ $!"; i=$((i + 1)); done
  # what the watcher sees of the rows: a line a minute, or twice within a shorter silent-seconds:, while one of them still writes
  I=$(key silent-seconds); I=$((${I:-1200} / 2)); [ "$I" -le 60 ] || I=60; t=0; z=0; while :; do a=''; for p in $ps_; do ! kill -0 "$p" 2>/dev/null || a=1; done; [ -n "$a" ] || break; sleep 1; t=$((t + 1)); [ "$t" -ge "$I" ] || continue; t=0
    b=$(cat "$RU"/[1-5].log | wc -c | tr -d ' '); [ "$b" = "$z" ] || echo "the rows are at work, at $(utc)"; z=$b
    for l in "$RU"/[1-5].log; do [ "$(wc -c < "$l")" -le "$LB" ] || { tail -c "$LB" "$l" > "$RU/end"; cat "$RU/end" > "$l"; }; done; done
  # what a dead row's runner left at work is ended, or it would go on beside the rest: all of this step's process group, which this script leads, but itself
  for s in TERM KILL; do p=$(ps -A -o pid= -o pgid= 2>/dev/null | awk -v g=$$ '$2 == g && $1 != g { print $1 }'); w=''; for p in $p; do ! kill -s "$s" "$p" 2>/dev/null || w=1; done; [ -n "$w" ] || break; sleep 1; done
  set --; i=1; while [ "$i" -le "$N" ]; do x=$RU/$i.xml; echo "== row $i"; clean "$x"; w=''
    if ! whole "$x"; then w='no whole report'; else LC_ALL=C awk -v F=1 -v P=c "$CASEX" "$x" | cut -f4 | LC_ALL=C sort -u > "$RU/$i.ran"
      o=$(LC_ALL=C grep -vxF -f "$RU/$i.files" "$RU/$i.ran" | sed 's/^$/a case that names no file/' | head -n 1); [ -z "$o" ] || w="$o is not of it"; fi
    if [ -z "$w" ]; then cat "$RU/$i.log"; cat "$RU/$i.ran" >> "$RU/done.t"; set -- "$@" "$x"; else : > "$RU/$i.not"; sed 's/^covers: /not counted: &/' "$RU/$i.log"; echo "row $i counts for nothing, its test files run by themselves: $w"; fi; i=$((i + 1)); done
  IFS=$TAB read -r _ M < "$RF/plan/$K"; ONLY_FILES=''; NOT_FILES=''; g=1; LANE=1; RESULTS=$RU/rest.xml
  if [ "$M" = only ]; then ONLY_FILES=$(LC_ALL=C grep -vxF -f "$RU/done.t" "$RF/plan/$K.files" || true); [ -n "$ONLY_FILES" ] || g=''; else NOT_FILES=$(cat "$RF/plan/$K.files" "$RU/done.t" 2>/dev/null || true); fi
  if [ -n "$g" ]; then echo '== the rest, by itself'; sh -c "$RUNC" || true; clean "$RESULTS"; whole "$RESULTS" || { echo 'the rest wrote no whole report'; return 0; }
    o=$(LC_ALL=C awk -v F=1 -v P=c "$CASEX" "$RESULTS" | cut -f4 | LC_ALL=C grep -xF -f "$RU/done.t" | head -n 1); [ -z "$o" ] || { echo "the rest ran $o, which a row had run"; return 0; }; set -- "$@" "$RESULTS"; fi
  { echo '<testsuites>'; for x in "$@"; do LC_ALL=C awk "$JOINX" "$x"; done; echo '</testsuites>'; } > "$RU/all.xml"; mv -f "$RU/done.t" "$RU/done"; mv -f "$RU/all.xml" "$TO"; }
case $CMD in
  rows) rowsgo "$1"; exit 0 ;;   # a run's own, for a part of it
  ready) ready_ "$@" ;; stamp) stamp "$1"; exit 0 ;; is) is "$1" "$2" && exit 0; exit 1 ;; fresh) fresh "$1" && exit 0; exit 1 ;;
  slot) case ${1:-} in take) [ $# -eq 5 ] || [ $# -eq 6 ] && [ -f "$2" ] && { [ "$4" = run ] || [ "$4" = instance ]; } || die 'usage: run.sh slot take <record> <name> run|instance <folder> [<predecessor>]'
        M=$(smax "$2") || die "the record's max-environments: could not be read as a whole number, 1 or more, in $2"; rc=0; stake "$M" "$3" "$4" "$5" "${6:-}" || rc=$?; exit "$rc" ;;
      free) [ $# -eq 3 ] || die 'usage: run.sh slot free <name> <folder>'; sfree "$2" "$3"; exit 0 ;;
      *) die 'usage: run.sh slot take|free …' ;; esac ;;
  wait) [ -d "${1:-}" ] || die "no run folder ${1:-}"; n=0; w_s=200; if [ "${2:-}" = --long ]; then w_s=1800; W=$(cd "$1/../.." && pwd -P); mkdir -p "$W/.waits"; echo "$(($(date +%s) + w_s)) run ${CLAUDE_PID:--}" > "$W/.waits/$$"; trap '_x=$? _c=${BASH_COMMAND-exit}; rm -f "$W/.waits/$$"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "run.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT; fi
    while [ "$n" -lt "$w_s" ]; do [ "$w_s" = 200 ] || [ -z "${CLAUDE_PID:-}" ] || kill -0 "$CLAUDE_PID" 2>/dev/null || break
      if [ -f "$1/exit" ]; then cat "$1/result"; exit "$(cat "$1/exit")"; fi
      # FP-P4 §5: a run with a pid gone with no result is retired by this wait, so it is ended and dm.sh list names it no more
      rgo "$1" || [ -f "$1/exit" ] || { [ -f "$1/pid" ] || { goneword "$1"; exit 3; }; ! retire "$1" || continue; }
      sleep 2; n=$((n + 2)); done
    echo "running: $(tail -n 1 "$1/log" 2>/dev/null || true)"; exit 75 ;;
  stop) [ -f "${1:-}/pid" ] || die "no run at ${1:-}"; [ ! -f "$1/exit" ] || die "the run at $1 has ended"
    n=0; while ! same "$1" && fresh "$1" && [ "$n" -lt 6 ]; do sleep 1; n=$((n + 1)); done   # a run just killed: its beat ends within seconds
    if same "$1"; then kill -s TERM "$(cat "$1/pid")"; exit 0; fi
    ! fresh "$1" || die "the run at $1 is not signalled: its pid is not its start, though its beat is fresh: its process is not one this side can signal"
    until [ -f "$1/exit" ] || retire "$1"; do sleep 1; done; cat "$1/result"; exit 0 ;;
  run|start|blind|grade|sort) ;; *) die 'usage: run.sh run|start|blind|grade|sort|ready|wait|stop|slot …, see its head' ;;
esac
HALT=''; trap 'HALT=stop' TERM INT
SETUP=''; ASK=''; COMMIT=''; SELECTION=''; ENGINES=''; NO_PRODUCT=''; LINES=''; D=''; HERE=''; FAULTS=''; FILE=''; PATCH=''; SECOND=''; LEAVE=''; REQS=''; AGAINST=''; SIGNIN=''; PLANT=''; ENDS=''; DBT=''; OF=''; WHOLE=''; TICK=''; FIRST=''; TOG=''
parse() { while [ $# -gt 0 ]; do [ "$1" = --no-product ] && { NO_PRODUCT=1; shift; continue; }; [ "$1" = --whole ] && { WHOLE=1; shift; continue; }
    [ $# -ge 2 ] || die "$1 needs a value"
    case $1 in --setup) SETUP=$2 ;; --ask) ASK=$2 ;; --commit) COMMIT=$2 ;; --select) SELECTION=$2 ;; --engines) ENGINES=$2 ;; --here) HERE=$2 ;; --faults) FAULTS=$2 ;; --file) FILE=$2 ;; --second) SECOND=$2 ;; --lines) SUGG=$2 ;; --leave-out) LEAVE=$2 ;; --reqs) REQS=$2 ;; --cases) ENDS=$2 ;; --doubts) DBT=$2 ;; --against) AGAINST=$2 ;; --plant-red) PLANT="${PLANT:+$PLANT }$2" ;;
      --signin) printf '%s\n' "$2" | grep -Eqx '[A-Za-z][A-Za-z0-9_-]* https?://[^[:space:]]+' || die "--signin is \"<role> <address>\", not '$2'"; SIGNIN="${SIGNIN:+$SIGNIN
}$2" ;;
      --dir) D=$2 ;; --of) OF=$2 ;; --ticket) TICK=$2 ;; --together) case $2 in [1-5]) TOG=$2 ;; *) die "--together is 1 to 5: $2" ;; esac ;; --line) _li=${2#*:}; case $2 in retested:*) _li=$(printf "%s\n" "$_li" | sed -E "s/[[:space:]]*[|][[:space:]]*why:[[:space:]]*(weak|wrong|changed)[[:space:]]*\$//") ;; esac; case $2 in retested:*|rows:*) ! printf "%s\n" $_li | LC_ALL=C grep -qv "^[A-Z][A-Z]*-[0-9][A-Za-z0-9-]*\$" || die "row ids alone on this line: $2" ;; stand-in:*) ;; *) die "not a report line: $2" ;; esac
        LINES="$LINES$2
" ;;
      *) die "unknown $1" ;; esac; shift 2; done; }
parse "$@"
# a helper, --of its run's folder, is started by that run with the run's own words: its faults are the run's list, an own run's clone the run's frozen copy
[ -z "$OF" ] || { ENDS=''; [ -z "$FAULTS" ] || FAULTS=$OF/list; [ -z "$HERE" ] || { HERE=''; ASK=own; COMMIT=$(cat "$OF/commit"); }; }
ids() { [ -n "$1" ] && ! printf '%s\n' $1 | LC_ALL=C grep -qv "^[A-Z][A-Z]*-[0-9][A-Za-z0-9-]*\$"; }
[ -z "$LEAVE" ] || case $ASK in req-*-p1cx) [ "$LEAVE" = none ] || ids "$LEAVE" || die "--leave-out holds row ids alone, or none: $LEAVE" ;; *) die "--leave-out is a rest chunk's alone, req-<issue>-p1cx" ;; esac
[ -z "$REQS" ] || case $CMD:$ASK in grade:grade-[0-9]*) [ "$REQS" = - ] || ids "$REQS" || die "--reqs holds requirement ids alone, or - for a robustify ask: $REQS" ;; *) die "--reqs is a stage grade's alone, grade-<issue>" ;; esac
[ -z "$ENDS" ] || { case $CMD:$ASK in run:red-*|start:red-*|run:pr-*|start:pr-*) [ -z "$FAULTS$HERE" ] ;; *) false ;; esac || die '--cases goes with the red run and the head run alone'; [ -f "$ENDS" ] || die "no cases file at $ENDS"; }
[ -z "$DBT" ] || { case $CMD:$ASK in grade:grade-pr-*) [ -f "$DBT" ] || die "no doubts file at $DBT" ;; *) die "--doubts goes with a head's grade alone, grade-pr-<n>-<head12>" ;; esac; }
[ -z "$TICK" ] || { case $CMD:$ASK in run:red-*|start:red-*|run:pr-*|start:pr-*) [ -z "$FAULTS$HERE" ] ;; *) false ;; esac || die '--ticket goes with the red run and the head run alone'; case $TICK in *[!0-9]*) die "--ticket is a ticket's number: $TICK" ;; esac; }
[ -z "$SIGNIN" ] || [ -n "$AGAINST" ] || die '--signin goes with --against alone'
[ -z "$PLANT" ] || case $CMD:$ASK in run:req-*-p1cx|start:req-*-p1cx|run:req-*|start:req-*) printf '%s\n' "$ASK" | grep -Eqx 'req-[0-9]+-p[0-9]+c[0-9]+' || die "--plant-red is a close chunk's alone, req-<issue>-p<k>c<k>"
    ids "$PLANT" || die "--plant-red holds a row id: $PLANT"; [ -z "$FAULTS$HERE$LINES" ] || die '--plant-red goes on a close chunk alone' ;; *) die "--plant-red is a close chunk's alone, req-<issue>-p<k>c<k>" ;; esac
[ -z "$AGAINST" ] || { case $CMD:$ASK in run:req-*-p1cx|start:req-*-p1cx) die 'a staging run has no rest chunk' ;; run:req-*|start:req-*) ;; *) die "--against is a staging run's chunk's alone, req-<issue>-p<k>c<k>" ;; esac
  [ -z "$LINES$NO_PRODUCT$HERE$FAULTS$LEAVE" ] || die 'a staging run carries no line and no --no-product, and is no own or fault run'
  printf '%s\n' "$AGAINST" | grep -Eqx 'https?://[^[:space:]]+' || die "--against is not an address, http://… or https://…: '$AGAINST'"; BASE_URL=$AGAINST; export BASE_URL SIGNIN; }
RS=$SETUP; [ -z "$D" ] || [ ! -f "$D/setup.txt" ] || RS=$D/setup.txt; [ -f "$RS" ] || die "no dev setup record at '$SETUP': run the setup first"; REC=$(cat "$RS")
KEYS='repo engines environments case-limit start stop run'; case $CMD in blind|grade|sort) KEYS=repo ;; esac; [ "$KEYS" = repo ] || [ ! -f "$(dirname "$SETUP")/stop-failed" ] || die "$(cat "$(dirname "$SETUP")/stop-failed")"; for k in $KEYS; do [ -n "$(key "$k")" ] || die "the record has no $k: line"; done
W=$(cd "$(dirname "$SETUP")" && pwd -P); SETUP=$W/$(basename "$SETUP"); PE=$(key engines); PE=${PE%% *}
[ "$KEYS" = repo ] || MAXE=$(smax "$RS") || die "the record's max-environments: could not be read as a whole number, 1 or more"
d=$W; while :; do [ ! -e "$d/.vid" ] || die "the work folder is in $d, a folder of ViD's records"; [ "$d" != / ] || break; d=$(dirname "$d"); done
[ -z "$TICK" ] || [ -f "$W/tickets/$TICK-plain.md" ] || die "no plain ticket at $W/tickets/$TICK-plain.md"
REPO=$(key repo); full() { case $1 in *[!0-9a-f]*|'') die 'the commit must be a full id' ;; esac; [ "${#1}" -eq 40 ] || die 'the commit must be a full id'; }
# attempts: the newest attempt at $ASK; when git cannot read the branches, its words, whole, and exit 1, so every caller says why (F-005);
# the read's stop lines (fd 9) are among the words, and said on stderr when a second try answered
attempts() { o=$(git ls-remote --heads "$REPO" "vid-results/$ASK-*" 2>&1 9>&1) || { echo "the results branches of $REPO could not be read: $(printf '%s' "$o" | tr '\n' ' ')"; return 1; }; { printf '%s\n' "$o" | grep '^run.sh: ' >&2 || true; }; printf '%s\n' "$o" | sed -n "s|.*refs/heads/vid-results/$ASK-\([0-9][0-9]*\)\$|\1|p" | sort -n | tail -n 1; }
# bring <k>: that attempt's branch into the checkout, which was cloned at the run's start and lacks one pushed since; one it cannot bring shows at its reading
bring() { git -C "$CO" fetch -q "$REPO" "+refs/heads/vid-results/$ASK-$1:refs/remotes/origin/vid-results/$ASK-$1" >> "$LOG" 2>&1 || true; }
# mkrep makes R, the report's repository, in a new folder of the machine's temporary space, never the run folder (a synced mount may refuse
# a repository there); pushrep builds it, pushes it and removes the folder, each step that fails named in PW, which the caller's result says
mkrep() { PW=''; RT=$(mktemp -d "${TMPDIR:-/tmp}/vid-report.XXXXXX" 2>/dev/null) || { PW="no folder could be made in the temporary space ${TMPDIR:-/tmp}"; return 1; }; R=$RT/report; mkdir "$R" || { rm -rf "$RT"; PW="no folder could be made in $RT"; return 1; }; }
pushrep() { PW=''; if ! git -C "$R" init -q > /dev/null 2>&1; then PW="git init failed in $R"; elif ! git -C "$R" add "$ID" > /dev/null 2>&1; then PW='git add failed'
  elif ! git -C "$R" -c user.name="DevAgent $1" -c user.email=dev@devagent.invalid commit -qm "$ID" -m "Role: $1" > /dev/null 2>&1; then PW='git commit failed'
  else n=0; until git -C "$R" push -q "$REPO" "HEAD:refs/heads/vid-results/$ID" > /dev/null 2>&1; do n=$((n + 1)); [ -z "$NETW" ] || { PW=$NETW; break; }; [ "$n" -lt 3 ] || { PW='the push was refused 3 times'; break; }; sleep 3; done; fi
  rm -rf "$RT"; [ -z "$PW" ]; }
if [ "$CMD" = blind ]; then full "$COMMIT"; mkdir -p "$W/blind"; B=$(mktemp -d "$W/blind/copy.XXXXXX")
  git clone -q "$REPO" "$B" 2>/dev/null || die "$REPO could not be cloned"; git -C "$B" cat-file -e "$COMMIT^{commit}" 2>/dev/null || die "$COMMIT is not on origin"
  git -C "$B" -c advice.detachedHead=false checkout -q "$COMMIT"; rm -rf "$B/.git"; git -C "$B" init -q; git -C "$B" add -A -f
  git -C "$B" -c user.name=DevAgent -c user.email=dev@devagent.invalid commit -qm 'the blind copy' > /dev/null; echo "$B"; exit 0; fi
# the two readers' join (v0.26.10.25.2 R1), mechanical: nothing can judge whether two wordings are one clause
JOIN='function vd(l,   w) { w = substr(l, index(l, " ") + 1); if (w ~ /^breached product( |$)/) return 3; if (w ~ /^breached test( |$)/) return 2; if (w ~ /^unclear( |$)/) return 1; if (w ~ /^kept( |$)/) return 0; return -1 }
  function no(w) { print "ViD run: refused: " w > "/dev/stderr"; bad = 1; exit 1 }
  FNR == 1 { f++; if ($0 != "by: GR") no("a grade file does not begin by: GR"); next }
  /^commit: / { c[f] = (c[f] == "") ? $2 : c[f]; next }
  /^finding: / { fd[f, ++nf[f]] = $0; next }
  !NF { next }
  { if (vd($0) < 0) no("a line has no verdict: " $0); if (($1 in l1) && f == 1 || ($1 in l2) && f == 2) no("a row is there twice: " $1); if (f == 1) { l1[$1] = $0; o[++n] = $1 } else { l2[$1] = $0; m++ } }
  END { if (bad) exit 1; if (c[1] != c[2]) no("the two name different commits"); if (n != m) no("the two name different rows"); for (i = 1; i <= n; i++) if (!(o[i] in l2)) no("the two name different rows: " o[i])
    print "by: GR"; print "commit: " c[1]
    for (i = 1; i <= n; i++) { r = o[i]; x = l1[r]; y = l2[r]; a = vd(x); b = vd(y)
      if (!a || !b) print ((a || !b) ? x : y); else if (x == y) print x; else print ((b > a) ? y " — also: " substr(x, length(r) + 2) : x " — also: " substr(y, length(r) + 2)) }
    for (i = 1; i <= nf[1]; i++) print fd[1, i]; for (i = 1; i <= nf[2]; i++) print fd[2, i] }'
# a stage grade's form (v0.26.10.26.1 R7), as ViD reads it: every asked requirement once, with one of the four words and its reason, and nothing else but findings
S1='BEGIN { n = split(Q, q, " "); for (i = 1; i <= n; i++) a[q[i]] = 1 }
  function no(w) { print "run.sh: " w "; nothing pushed" > "/dev/stderr"; bad = 1; exit 1 }
  NR == 1 || /^commit: / || !NF { next }
  /^finding: (bug|rule)( (high|medium|low))? — ./ { next }
  /^finding:/ { no("a finding not tagged bug or rule, or its severity not high, medium or low: " $0) }
  { if (!($1 in a)) no("a line for no requirement asked: " $0); if ($1 in s) no("a requirement there twice: " $1); s[$1] = 1
    if (substr($0, length($1) + 2) !~ /^(pass|partial|facade|absent) — ./) no("a line with none of pass, partial, facade or absent and its reason: " $0) }
  END { if (bad) exit 1; for (i = 1; i <= n; i++) if (!(q[i] in s)) no("no line for " q[i]) }'
# FB-8 E3: a grade's or a sort's files are taken with no CR at a line's end, in copies; a file with none is taken as it is, and no file given is changed
nocr() { [ -f "$1" ] && LC_ALL=C awk '/\r$/ { f = 1; exit } END { exit !f }' "$1" || { printf '%s\n' "$1"; return 0; }; mkdir -p "$IN/$2"; LC_ALL=C awk '{ sub(/\r$/, "") } 1' "$1" > "$IN/$2/$(basename "$1")"; printf '%s\n' "$IN/$2/$(basename "$1")"; }
# the testing strategy, N: undoubt <file> <folder>: a head's grade without its answers to the doubts its job note named, kept in $IN/answers, so every reader
# of a grade reads what it always did. unanswered: each doubt of --doubts left to the graders with neither an answer nor a `breached test` line of its row, or of a transition of it, in either reader's file
undoubt() { grep -q '^doubt ' "$1" 2>/dev/null || { printf '%s\n' "$1"; return 0; }; grep '^doubt ' "$1" >> "$IN/answers"; mkdir -p "$IN/$2"; grep -v '^doubt ' "$1" > "$IN/$2/$(basename "$1")" || true; printf '%s\n' "$IN/$2/$(basename "$1")"; }
unanswered() { LC_ALL=C awk -v AN="$IN/answers" -v GR="$IN/read" 'BEGIN { FS = "\t"; while ((getline l < AN) > 0) if (match(l, /^doubt [^ ]+ [^ ]+ answered (—|-) *[^ ]/)) { split(l, f, " "); A[f[1] " " f[2] " " f[3]] = 1 } while ((getline l < GR) > 0) if (l ~ /^[^ ]+ breached test( |$)/) { sub(/ .*/, "", l); B[l] = 1; sub(/-T[0-9]+$/, "", l); B[l] = 1 } }
    $1 == "grade" { k = $2; sub(/ [|] .*/, "", k); split(k, f, " "); if (!(k in A) && !(f[2] in B)) { print "run.sh: no answer to: " $2; x = 1 } } END { exit !x }' "$DBT"; }
case $CMD in grade|sort) IN=$(mktemp -d) || die 'no temporary folder'; trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$IN"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "run.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT; GF=$FILE; GL=${SUGG:-}; FILE=$(nocr "$FILE" f); SECOND=$(nocr "$SECOND" s); SUGG=$(nocr "${SUGG:-}" l) ;; esac
case $CMD:$ASK in grade:grade-pr-*) : > "$IN/answers"; FILE=$(undoubt "$FILE" uf); SECOND=$(undoubt "$SECOND" us); cat "$FILE" ${SECOND:+"$SECOND"} > "$IN/read" 2> /dev/null || true ;; esac
if [ "$CMD" = grade ]; then [ -f "$FILE" ] || die "no grade file at '$FILE'"; [ "$(head -n 1 "$FILE")" = 'by: GR' ] || die "a grade's first line is by: GR"
  C=$(sed -n 's/^commit: *//p' "$FILE" | head -n 1); full "$C"
  case $ASK in grade-pr-*) case $ASK in grade-pr-*-"$(printf %s "$C" | cut -c1-12)") ;; *) die "$ASK is not the grade of $C" ;; esac ;;
    *) printf '%s\n' "$ASK" | grep -Eqx 'grade-[0-9]+' || die "$ASK is neither a head's grade, grade-pr-<n>-<head12>, nor a stage's, grade-<issue>"
      [ -z "$SECOND" ] || die 'a stage grade has one reader'; full "$COMMIT"; [ "$C" = "$COMMIT" ] || die "the grade names $C, not the ask's commit $COMMIT; nothing pushed"
      [ -n "$REQS" ] || die 'a stage grade needs --reqs, the requirements its ask names'; Q=$REQS; [ "$Q" != - ] || Q=''; LC_ALL=C awk -v Q="$Q" "$S1" "$FILE" || exit 1 ;; esac
  D=$W/runs/grade-$$; mkdir -p "$D"; git clone -q "$REPO" "$D/c" 2>/dev/null || die "$REPO could not be cloned"
  git -C "$D/c" cat-file -e "$C^{commit}" 2>/dev/null || die "$C is not on origin; nothing pushed"
  if [ -n "$SECOND" ]; then [ -f "$SECOND" ] || die "no grade file at '$SECOND'"; LC_ALL=C awk "$JOIN" "$FILE" "$SECOND" > "$D/joined" || die 'the two readers cannot be joined; nothing pushed'; FILE=$D/joined; fi
  [ -z "$DBT" ] || ! unanswered >&2 || die 'the grade leaves those doubts unanswered; nothing pushed'
  K=$(attempts) || die "$K"; ID=$ASK-$((${K:-0} + 1)); mkrep || die "not pushed: vid-results/$ID: $PW"; { mkdir "$R/$ID" && cp "$FILE" "$R/$ID/grade.txt" && { [ ! -s "$IN/answers" ] || cp "$IN/answers" "$R/$ID/doubts.txt"; }; } || { rm -rf "$RT"; die "not pushed: vid-results/$ID: the report could not be written in $R"; }; pushrep GR || die "not pushed: vid-results/$ID: $PW"; echo "pushed vid-results/$ID"; exit 0; fi
if [ "$CMD" = sort ]; then [ -f "$FILE" ] && [ -f "${SUGG:-}" ] || die "no sorted file at '$FILE', or no lines at '${SUGG:-}'"
  x=$(LC_ALL=C grep -m 1 -E '(^[^ ]+ |— also: )(unclear — |(unclear|breached (product|test)) — scope: )disputed: [^ ]' "$SUGG" | cut -d' ' -f1 || :); [ -z "$x" ] || die "$x's line disputes its criterion: ViD asks the owner, so it is left out of the lines to sort"   # the testing strategy, part O
  [ "$(head -n 1 "$FILE")" = 'by: SR' ] || die "a sort's first line is by: SR"; C=$(sed -n 's/^commit: *//p' "$FILE" | head -n 1); full "$C"; case $ASK in sort-pr-*-"$(printf %s "$C" | cut -c1-12)") ;; *) die "$ASK is not the sort of $C" ;; esac; LC_ALL=C awk 'FNR <= 2 { next } NR == FNR { q[++n] = $1; t[n] = $0; next } { i++; if (i > n || index($0, q[i] " ") != 1 || substr($0, length($0) - length(t[i]) - 4) != " — " t[i]) b = 1 } END { exit !(i == n + 0 && !b) }' "$SUGG" "$FILE" || die "the lines of $GF are not those of $GL, one for one"
  D=$W/runs/grade-$$; mkdir -p "$D"; git clone -q "$REPO" "$D/c" 2>/dev/null || die "$REPO could not be cloned"
  git -C "$D/c" cat-file -e "$C^{commit}" 2>/dev/null || die "$C is not on origin; nothing pushed"
  K=$(attempts) || die "$K"; ID=$ASK-$((${K:-0} + 1)); mkrep || die "not pushed: vid-results/$ID: $PW"; { mkdir "$R/$ID" && cp "$FILE" "$R/$ID/sorted.txt"; } || { rm -rf "$RT"; die "not pushed: vid-results/$ID: the report could not be written in $R"; }; pushrep SR || die "not pushed: vid-results/$ID: $PW"; echo "pushed vid-results/$ID"; exit 0; fi
if [ -n "$FAULTS" ]; then grep -q '[^[:space:]]' "$FAULTS" 2>/dev/null || die "no fault in a list at '$FAULTS': with no needed fault there is no fault run"; [ -z "$ENGINES$LINES$SELECTION$NO_PRODUCT$HERE" ] || die '--faults takes the head report, the commit and its list alone'
  case $ASK in pr-*-*) ;; *) die 'a fault run adds to a head report' ;; esac; ENGINES=$PE; LD=$(cd "$(dirname "$FAULTS")" && pwd -P); fi
if [ -n "$HERE" ]; then
  [ -z "$ASK$COMMIT$LINES$NO_PRODUCT" ] || die '--here takes the record, a selection and engines alone: it reports nothing'
  [ -e "$HERE/.git" ] || die "no clone at $HERE"; HERE=$(cd "$HERE" && pwd -P)
  case $HERE in "$W"/*) ;; *) die "the clone $HERE is not under the work folder $W" ;; esac
  [ -n "$(key entry)" ] || die 'the record names no entry: yet: a setup pass first'; ENGINES=${ENGINES:-$PE}
else
  full "$COMMIT"; [ -n "$ASK" ] || die 'no --ask'
  case $ASK in pr-*-*) [ "${ASK##*-}" = "$(printf %s "$COMMIT" | cut -c1-12)" ] || die "$ASK is not this commit's head report" ;;
    req-*-p1cx) printf '%s\n' "$ASK" | grep -Eqx 'req-[0-9]+-p1cx' || die "$ASK is not a rest chunk's ask, req-<issue>-p1cx"
      [ -z "$LINES$NO_PRODUCT" ] || die 'a close run carries no retested:, stand-in: or rows: line, and has the product running'; [ -n "$LEAVE" ] || die 'a rest chunk needs --leave-out, the row ids its line leaves out, or none'
      [ -z "$ENGINES" ] || [ "$ENGINES" = "$PE" ] || die "a rest chunk is in the primary engine, $PE, alone"; ENGINES=$PE ;;
    req-*) printf '%s\n' "$ASK" | grep -Eqx 'req-[0-9]+-p[0-9]+c[0-9]+' || die "$ASK is not a close chunk's ask, req-<issue>-p<k>c<k>"
      [ -z "$LINES" ] || die 'a close run carries no retested:, stand-in: or rows: line' ;;
    red-*) [ -z "$ENGINES" ] || [ "$ENGINES" = "$PE" ] || die "a red run is in the primary engine, $PE, alone"; ENGINES=$PE
      [ -z "$NO_PRODUCT" ] || die 'a red run has the product running'
      printf '%s' "$LINES" | grep -q '^rows: ' || die "a red run needs its rows: line" ;; esac
fi
for e in $ENGINES; do case " $(key engines) " in *" $e "*) ;; *) die "the record declares no engine $e" ;; esac; done
if [ "$CMD" = start ]; then
  D=$W/runs/$(date -u '+%Y%m%dT%H%M%SZ')-$$; mkdir -p "$D"; printf 'ask %s\nstarted %s\n' "${ASK:-here}" "$(utc)" > "$D/run.txt"   # BL2-1 D1
  printf '%s\n' "$REC" > "$D/setup.txt"
  beat   # its first beat before start returns
  own nohup sh "$0" run --dir "$D" "$@" > "$D/supervisor" 2>&1 < /dev/null 9>&-
  echo "$P" > "$D/pid"; dmlive bg; echo "$D"; exit 0
fi
[ -n "$D" ] || { D=$W/runs/$(date -u '+%Y%m%dT%H%M%SZ')-$$; mkdir -p "$D"; printf '%s\n' "$REC" > "$D/setup.txt"; }
echo $$ > "$D/pid"; stamp $$ > "$D/lstart.t" && mvr "$D/lstart.t" "$D/lstart"   # whole or not there: a half-written start reads as no start, never another's
# the beat, every 2 s while this run's process lives and has written no exit (finish writes it last); gone with the run, the last one kept in `last`
beat; RP=$$; ( trap - TERM INT; while kill -0 "$RP" 2>/dev/null && [ ! -f "$D/exit" ]; do beat || true; sleep 2; done; mv -f "$D/beat" "$D/last" ) > /dev/null 2>&1 < /dev/null 9>&- &
[ -f "$D/run.txt" ] || [ -n "$OF" ] || { printf 'ask %s\nstarted %s\n' "${ASK:-here}" "$(utc)" > "$D/run.txt"; dmlive; }   # BL2-1 D1: start wrote it, and posted it, for a detached run
[ -z "$TICK" ] || [ -n "$OF" ] || cp "$W/tickets/$TICK-plain.md" "$D/ticket.md" || die "the plain ticket $TICK could not be copied"
[ -z "$ENDS" ] || cp "$ENDS" "$D/cases.txt" || die "the cases file $ENDS could not be copied"   # as it stands now, whatever a later correction makes of it
LOG=$D/log; : > "$LOG"; : > "$D/times"; : > "$D/groups"; : > "$D/covers"; CO=$D/checkout
RUN_ID=run$(date +%s)$$; printf '%s\n' "$RUN_ID" "${HERE:-$CO}" > "$D/id"; NC=''; RF=${OF:-$D}; CASE_LIMIT=$(key case-limit); ALL=$(key engines); [ -n "$ENGINES" ] || ENGINES=$ALL
# the selection's form: bare names go into the record's select-form:, at <words>; runner words, a path, or a record with no form stand
form() { F=$(key select-form); case $F in *'<words>'*) case $1 in ''|-*|*/*|*::*) ;; *) printf '%s' "${F%%<words>*}$1${F#*<words>}"; return ;; esac ;; esac; printf '%s' "$1"; }
# bare: a selection given in the record's own select-form: is the row ids it holds, so it can be cut and go in rows, and form puts them in once; only a list of row ids, else as given
bare() { F=$(key select-form); case $F in *'<words>'*) ;; *) return 0 ;; esac; _a=${F%%'<words>'*}; _b=${F#*'<words>'}; case $SELECTION in "$_a"*"$_b") ;; *) return 0 ;; esac
  _i=${SELECTION#"$_a"}; _i=${_i%"$_b"}; ! ids "$(printf %s "$_i" | tr '|,' '  ' | sed 's/ or / /g')" || { SELECTION=$_i; RAW=$_i; }; }
# the rest chunk's own words: the ids left out, joined, go into the record's leave-form:, at <words:JOIN>; no such words, exit 1
leave() { F=$(key leave-form); case $F in *'<words:'*'>'*) ;; *) return 1 ;; esac
  _a=${F%%'<words:'*}; _b=${F#*'<words:'}; _j=${_b%%'>'*}; _o=''; for _i in $LEAVE; do _o=${_o:+$_o$_j}$_i; done; printf '%s' "$_a$_o${_b#*'>'}"; }
RAW=$SELECTION; case $ASK in req-*-p1cx) [ -n "$SELECTION" ] || [ "$LEAVE" = none ] || SELECTION=$(leave) || { LEAVEALL=1; echo "the whole suite runs, the rows' cases dropped from the report: the record's leave-form: names no words" >> "$LOG"; } ;;
  *) bare; SELECTION=$(form "$SELECTION") ;; esac
ONLY_FILES=''; NOT_FILES=''; LANE=1; export ENGINE RESULTS SELECTION CASE_LIMIT NO_PRODUCT RUN_ID ONLY_FILES NOT_FILES LANE
lims
# tm <kind> <from> [<unit>]: a line of the run folder's times, `<kind> TAB <from> TAB <now> TAB <unit or ->`, seconds since 1970. In a run's own folder: place and memory, its waits
# before its environment; mem, a later wait for memory; start; tests, a pass of a unit's tests; pass, the unit's newest one counts; run, all of one_run. In a helper's the
# same but the first two. T0: the run was first given its environment; WT, a wait not over yet, its kind and start; UN, the unit, or again
T0=''; WT=''; UN=-; tm() { printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$(date +%s)" "${3:--}" >> "$D/times"; }
waited() { [ -z "$WT" ] || tm $WT; WT=''; }
finish() { waited; [ -n "$OF" ] || [ -f "$D/measure" ] || awk -F'\t' '$1 == "place" { p += $3 - $2 } $1 == "memory" { m += $3 - $2 } END { for (i = 1; i <= 13; i++) printf "-\t"; printf "%d\t%d\n", p, m }' "$D/times" > "$D/measure"
  if [ -z "$OF" ]; then hend; rm -rf "$D/frozen"; elif [ ! -f "$D/kept" ]; then rm -rf "$D/checkout"; fi; { printf '%s\n' "$2" "${LEFT:-leftovers: none}"; [ ! -f "$D/notes" ] || cat "$D/notes"; if [ -n "$OF" ]; then :; elif [ "$1" -eq 0 ]; then cat "$D/sorted"; else tail -n 20 "$LOG"; fi; } > "$D/result"
  _rp=-; [ "$1" != 0 ] || [ -n "$HERE" ] || _rp=${ID:--}; rended "$D" "$1" "$_rp"; [ -n "$OF" ] || dmlive; echo "$1" > "$D/exit"; cat "$D/result"; exit "$1"; }   # BL2-1 D1: the report, a pushed one's alone; posted before its exit, so a wait ends after the post
AS=$HERE; if [ -n "$HERE" ]; then CO=$HERE; else
  # a helper's clone takes what the run's own holds from there; an own run's is its frozen copy
  if [ "$ASK" = own ] && [ -n "$OF" ]; then REPO=$OF/frozen; fi
  git clone -q ${OF:+--reference-if-able "$OF/checkout"} "$REPO" "$CO" >> "$LOG" 2>&1 || finish 1 "not run: $REPO could not be cloned"
  git -C "$CO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || finish 1 "not run: $COMMIT is not on origin; nothing pushed"
  git -C "$CO" -c advice.detachedHead=false checkout -q "$COMMIT" >> "$LOG" 2>&1
  # a head's first run is made on one that fits main: a clash is met here, before an environment is taken, and looked for again once its report is pushed. A
  # later run at that head is a repeat, and the head, graded perhaps, stays; a red, a fault and a close run judge a commit that is fixed already
  case $ASK in pr-*-*) if [ -z "$OF" ] && [ -z "$FAULTS" ] && K=$(attempts) && [ -z "$K" ]; then FIRST=1; x=$(fits "$CO" origin/main "$COMMIT") || finish 1 "not run: the head conflicts with main: $x"; fi ;; esac
fi
# DROP: a cases file less every testcase whose name matches an id of L: the id within it, - _ and . the same, no letter or digit next to it
DROP="$XF"'
  { s = s $0 "\n" }
  END { n = split(L, q, " "); for (i = 1; i <= n; i++) q[i] = norm(q[i]); o = ""
    while (match(s, /<testcase[ \t\r\n\/>]/)) { o = o substr(s, 1, RSTART - 1); s = substr(s, RSTART); e = tagend(s); if (!e) break
      if (substr(s, e - 1, 1) == "/") z = e; else { z = index(s, "</testcase>"); if (!z) break; z += 10 }
      m = norm(name(substr(s, 1, e))); k = 0; for (i = 1; i <= n; i++) if (hit(m, q[i])) k = 1
      if (!k) o = o substr(s, 1, z); s = substr(s, z + 1) }
    printf "%s", o s }'
# PLANTX: the plant, a cases file with each testcase of a row of L made to read failed, its opening tag kept; each row hit is written to HF
PLANTX="$XF"'
  { s = s $0 "\n" }
  END { n = split(L, q, " "); for (i = 1; i <= n; i++) { r[i] = q[i]; q[i] = norm(q[i]) } o = ""
    while (match(s, /<testcase[ \t\r\n\/>]/)) { o = o substr(s, 1, RSTART - 1); s = substr(s, RSTART); e = tagend(s); if (!e) break
      if (substr(s, e - 1, 1) == "/") z = e; else { z = index(s, "</testcase>"); if (!z) break; z += 10 }
      m = norm(name(substr(s, 1, e))); k = 0; for (i = 1; i <= n; i++) if (hit(m, q[i])) { k = i; print r[i] >> HF }
      if (!k) o = o substr(s, 1, z); else { t = substr(s, 1, e); if (substr(t, e - 1, 1) == "/") t = substr(t, 1, e - 2) ">"
        o = o t "<failure message=\"a labelled plant (--plant-red " r[k] "): made to read failed\">a labelled plant, for the test alone: the case ran as it ran; nothing else changed</failure></testcase>" }
      s = substr(s, z + 1) }
    printf "%s", o s }'
# admit: first a test environment of the machine's (v0.26.10.28.2, R1), once a run, waited for while max-environments: are up, but a staging run's chunk
# (--against), which starts nothing; then, with another run in its environment, this one waits for the measured memory plus 2 GB; the first is never held back
SLOT=''
capm() { _m=$(sed -n 's/^max-environments: *//p' "$SETUP" 2>/dev/null | head -n 1 | tr -d ' \r'); case $_m in ''|*[!0-9]*|0*) ;; *) MAXE=$_m ;; esac; }   # 0.26.10.29.1 (R4): the record's own line, read once a tick, so a cap raised while it waits counts at once; no whole number read keeps the cap it had
# room [<n>]: the memory for n environments, one when none is said
room() { m=$(key measured | awk '{ print $2 }'); [ -n "$m" ] && [ -n "$(key free-memory)" ] || return 0; [ "$(sh -c "$(key free-memory)" 2>/dev/null || echo 0)" -ge $((m * ${1:-1} + 2048)) ]; }
SLN=run-$$-$(printf %s "$D" | cksum | cut -d' ' -f1)
admit() { [ -n "$AGAINST$SLOT" ] || { SLOT=$SLN; _w=''
    while :; do capm
      _rc=0; stake "$MAXE" "$SLOT" run "$D" || _rc=$?; [ "$_rc" != 0 ] || break; [ "$_rc" = 1 ] || finish 1 "not run: the machine's environments could not be counted in $SL"
      [ ! -f "$W/stop-failed" ] || finish 1 "not run: $(cat "$W/stop-failed")"; [ -z "$HALT" ] || finish 3 'stopped: by stop, while it waited for a test environment'
      [ "$_w" = "$MAXE" ] || { echo "waiting for a test environment: $MAXE are up on this machine (max-environments: $MAXE), $WA ahead of this one" >> "$LOG"; _w=$MAXE; }; [ -n "$WT" ] || WT="place $(date +%s)"; sleep 5; done; waited; }
  f=''; while ! room; do o=''; for r in "$W"/runs/*/; do [ "${r%/}" != "$D" ] && [ -f "$r/admitted" ] && [ ! -f "$r/exit" ] && rgo "$r" && o=1; done
      [ ! -f "$W/stop-failed" ] || finish 1 "not run: $(cat "$W/stop-failed")"; [ -n "$o" ] && [ -z "$HALT" ] || break; [ -n "$f" ] || { echo 'waiting for memory' >> "$LOG"; f=1; WT=mem; [ -n "$T0" ] || WT=memory; WT="$WT $(date +%s)"; }; sleep 5; done
  waited; T0=${T0:-$(date +%s)}; : > "$D/admitted"; more; }
# look <n> (AUTO-START R4): with this run's own place taken, would a helper get one now, for n environments in all? LK, free or why not. It holds nothing back
look() { LK=free; NOH=''; if room "$1"; then HLP=$EN; [ "$HLP" -ge "$1" ] || HLP=$1; LOOK=$(($1 - 2)); capm; stake "$MAXE" "$SLN-look" run "$D" || LK=${NOH:-the environments of this machine could not be counted}; HLP=''; LOOK=''; else LK='too little memory was free'; fi
  [ "$LK" != - ] || LK='another environment of this project was only starting'; }
# judged (AUTO-START R2): a head run or a close's part, the runs that show whether test files go side by side and several environments are used. more: once, as such a run
# begins, MORE, whether one environment more than the record's environments: would have had a place and the memory
judged() { [ -z "$HERE$FAULTS$AGAINST$NO_PRODUCT$WHOLE$OF" ] && [ "$TOG" != 1 ] || return 1; case $ASK in pr-*|req-*) ;; *) return 1 ;; esac; }
MORE=''; more() { [ -z "$MORE" ] && judged || return 0; m_l=$LK; look $(($(envs) + 1)); MORE=$LK; LK=$m_l; }
# envn: the run's number of environments, the smaller of environments: and max-environments:, both from its own copy of the record; elim, that limit, nothing when it has none; envs: three at most
elim() { _x=$(key max-environments | tr -d ' \r'); case $_x in *[!0-9]*|0*) _x='' ;; esac; echo "$_x"; }
envn() { _e=$(key environments); case $_e in ''|*[!0-9]*|0*) _e=1 ;; esac; _x=$(elim); [ -z "$_x" ] || [ "$_e" -le "$_x" ] || _e=$_x; echo "$_e"; }
envs() { _e=$(envn); [ "$_e" -le 3 ] || _e=3; echo "$_e"; }
# one_run <engine> <results>: a clean tree with $PATCH on it, environment up, selection, down, once more if no report; GONE says why none, EC its exit
# TRY: how often a missing report is tried. CV and TL: where that pass's covers: lines and the environment's log go
TRY=2; one_run() { [ -n "$OF" ] || admit; _or=$(date +%s); one_ "$@"; tm run "$_or" "$UN"; }
# RW: this part goes in rows, by the script's own word `rows`, once: rows/done.t is there from the moment they began
RW=''; sq() { printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }
tests_() { _ts=$(date +%s); _tc=$(key run); if [ -n "$RW" ]; then if [ ! -f "$U/rows/done.t" ]; then _tc="exec sh $(sq "$RD/run.sh") rows $(sq "$U")"; else : > "$U/rows/done"; echo 'its rows gave no whole report' > "$U/rows/why"; fi; fi; step tests "$_tc"; tm tests "$_ts" "$UN"; }
one_() { ENGINE=$1; RESULTS=$2; n=0; GONE=''
  while :; do n=$((n + 1)); rm -f "$RESULTS"
    [ -n "$AS" ] || { git -C "$CO" reset -q --hard; git -C "$CO" clean -qxffd; [ -z "$PATCH" ] || git -C "$CO" apply "$PATCH" >> "$LOG" 2>&1; }
    echo "== $ENGINE, pass $n, selection ${SELECTION:-all}, at $(date -u '+%Y-%m-%dT%H:%M:%SZ')" | tee -a "$D/start.log" >> "$LOG"
    OFF=$(wc -c < "$LOG"); SO=$(wc -c < "$D/start.log")
    if [ -n "$AGAINST" ]; then echo "against $AGAINST: nothing started" >> "$LOG"; tests_
    else printf '%s\n' "$ENGINE" "$NO_PRODUCT" "$RESULTS" > "$D/up"; : > "$D/starting"; _ts=$(date +%s); step start "$(key start)"; tm start "$_ts"; rm -f "$D/starting"
      if [ "$RC" -ne 0 ] || [ -n "$WHY" ]; then { tail -c +"$((SO + 1))" "$D/start.log" | tail -n 19; [ -n "$WHY" ] || echo "the environment did not start: exit $RC"; } >> "$LOG"
      else tests_; fi
      [ -z "$(key logs)" ] || (echo "== pass $n"; cd "$CO" && sh -c "$(key logs)") >> "$TL" 2>&1 || true; fi
    w=$WHY; WHY=''
    [ -n "$AGAINST" ] || down || return 0; sweep
    [ -z "$w" ] || { GONE=$w; EC=3; return 0; }
    clean "$RESULTS"; if whole "$RESULTS"; then tm pass "$_ts" "$UN"; tail -c +"$((OFF + 1))" "$LOG" | grep -a '^covers: [^ ]* [0-9]*$' >> "$CV" || true; return 0; fi
    [ "$n" -lt "$TRY" ] || { _g=none; [ ! -s "$RESULTS" ] || _g='one cut short or with no test in it'; GONE="no results report: $ENGINE wrote $_g, twice; nothing pushed; its last lines:"; EC=2; return 0; }
    echo "$ENGINE wrote no results report; once more" >> "$LOG"
  done; }
# --- the units of a run: each one engine, one part of an engine's test files, or one fault, done whole by one environment. The run does them one after the other,
# the longest first; with `split: files` in the record, up to two helpers, run.sh itself in the folders +2 and +3 beside the run's, take those nobody has begun.
# plan/<k>: `<engine> TAB all|only|not|alone|fault:<line>`, its test files in plan/<k>.files; plan/order, the order; plan/<k>.void, one whose engine runs again in
# one piece; plan/<k>.at, when a part planned after the run began was. units/<k>, made by whoever takes it (by, at): cases.xml and covers, and ok once it ended whole, or lost and why
NU=0; IDS=''; LV=0; HU=0; UL=$(printf '%s\n' $ENGINES | awk '!s[$0]++'); mkdir -p "$RF/plan" "$RF/units"
SPF=''; [ "$(key split)" != files ] || [ -n "$AGAINST$NO_PRODUCT" ] || SPF=1
EN=$(envs)
# NOC: why the run is not cut into parts for several environments, for its measure; CUT, that it is
CUT=''; NOC=''; if [ -n "$AGAINST" ]; then NOC=--against; elif [ "$EN" = 1 ]; then NOC='environments: 1'; elif [ -n "$WHOLE" ]; then NOC=--whole; elif [ -n "$NO_PRODUCT" ]; then NOC=--no-product; elif [ -z "$SPF" ]; then NOC='no split:'; fi
[ -n "$SPF" ] && [ -z "$WHOLE" ] || EN=1
# secs <engine>: `<engine> TAB <test file> TAB <seconds> TAB <1 when alone>`, of each test file of the checkout with a known case the selection takes, longest first: the newest
# known seconds of each case, a file with none left out: from the reports of the newest 60 vid-results/ branches the checkout holds, by commit time, then from the newest 60 cases files under runs/, so
# that a new work folder knows them too and its own runs win. A branch with no such file, or none that can be read, gives nothing. Nothing when the selection is not row ids: IDS, the ids; LV, they are left out
secs() { { gc for-each-ref --sort=-committerdate --count=60 --format='%(refname:lstrip=4)' refs/remotes/origin/vid-results/ | awk '{ r[NR] = $0 } END { for (i = NR; i; i--) print r[i] }' |
      while IFS= read -r _f; do gc show "origin/vid-results/$_f:$_f/cases-$1.xml" | LC_ALL=C awk -v F=1 -v P=c "$CASEX" || :; done
    ls -d "$W"/runs/*/cases-"$1".xml 2>/dev/null | tail -n 60 | while IFS= read -r _f; do LC_ALL=C awk -v F=1 -v P=c "$CASEX" "$_f"; done; } | LC_ALL=C awk -F'\t' -v L="$IDS" -v LV="$LV" "$XF"'
    BEGIN { n = split(L, q, " "); for (i = 1; i <= n; i++) q[i] = norm(q[i]) }
    { if (!($2 in H)) { m = norm($2); H[$2] = 0; for (i = 1; i <= n; i++) if (hit(m, q[i])) { H[$2] = 1; break } } if ($4 != "" && H[$2] != LV + 0) T[$4 "\t" $2] = $5 }
    END { for (k in T) { f = k; sub(/\t.*/, "", f); S[f] += T[k] } for (f in S) if (S[f] > 0) print f "\t" S[f] }' | while IFS=$TAB read -r _f _s; do [ ! -f "$CO/$_f" ] || { case " $(key alone) " in *" $_f "*) _a=1 ;; *) _a=0 ;; esac
      printf '%s\t%s\t%s\t%s\n' "$1" "$_f" "$_s" "$_a"; }; done | LC_ALL=C sort -t "$TAB" -k3,3rn -k2,2; }
# known <engine>: secs, and each file of the record's alone: with no known time, 0 and 2 beside it
known() { { [ "$IDS" = - ] || secs "$1"; } > "$D/secs-$1"; cat "$D/secs-$1"; for _f in $(key alone); do [ ! -f "$CO/$_f" ] || cut -f2 "$D/secs-$1" | grep -qxF "$_f" || printf '%s\t%s\t0\t2\n' "$1" "$_f"; done; }
# PLANX: the parts. T, the seconds of all engines together: a part is worth the larger of G (5 minutes, or 30 while no second environment is free) and T/3, and an engine has its own divided by that, rounded, 1 to 3. The
# longest file goes to the engine's last part, each other to the lightest. The last part is never a list, but all but the others' files, so a file nobody knows runs, once.
# The alone: files make a part of their own, for the run alone, when there is another part to run beside, or would be with a second environment free; one of them with no known time (.new) may give no case
PLANX='function wr(e, m) { print e "\t" m > (DR "/" u); close(DR "/" u) } function add(f) { print f > (DR "/" u ".files") }
  $4 { A[$1, ++NA[$1]] = $2; if ($4 == 2) W[$2] = 1; next } { N[$1]++; F[$1, N[$1]] = $2; S[$1, N[$1]] = $3; M[$1] += $3; T += $3 }
  END { g = T / 3; if (g < G) g = G; ne = split(E, en, " "); u = U0 + 0; tot = 0
    for (i = 1; i <= ne; i++) { e = en[i]; n = int(M[e] / g + 0.5); if (n > 3) n = 3; if (n > N[e]) n = N[e]; if (n < 1) n = 1; P[e] = n; tot += n }
    for (i = 1; i <= ne; i++) { e = en[i]; n = P[e]; if (tot < 2 && G < 1800) NA[e] = 0
      for (j = 1; j <= n; j++) L[j] = 0
      for (q = 1; q <= N[e]; q++) { b = n; if (q > 1) { b = 1; for (j = 2; j <= n; j++) if (L[j] < L[b]) b = j } L[b] += S[e, q]; B[q] = b }
      for (j = 1; j <= n; j++) { u++; k = 0; for (q = 1; q <= N[e]; q++) if ((B[q] == j) == (j < n)) { add(F[e, q]); k++ }
        if (j == n) for (q = 1; q <= NA[e]; q++) { add(A[e, q]); k++ }
        wr(e, j < n ? "only" : k ? "not" : "all"); print L[j] "\t" u }
      if (NA[e]) { u++; for (q = 1; q <= NA[e]; q++) { add(A[e, q]); if (A[e, q] in W) print A[e, q] > (DR "/" u ".new") } wr(e, "alone"); print "-1\t" u } } }'
addu() { NU=$((NU + 1)); printf '%s\t%s\n' "$1" "$2" > "$D/plan/$NU"; echo "$NU" >> "$D/plan/order"; }
# left [alone]: a unit nobody has begun; alone, those of the files that load the machine on purpose too, which the run alone does, last. claim [alone] takes it, in C
left() { while read -r _c; do [ -d "$RF/units/$_c" ] || [ -f "$RF/plan/$_c.void" ] || { [ -z "${1:-}" ] && grep -q "${TAB}alone\$" "$RF/plan/$_c"; } || { C=$_c; return 0; }; done < "$RF/plan/order"; return 1; }
claim() { while left "${1:-}"; do ! mkdir "$RF/units/$C" 2>/dev/null || { echo "$D" > "$RF/units/$C/by"; date +%s > "$RF/units/$C/at"; return 0; }; done; return 1; }
# --- rows: test files side by side in one environment. In a head run, a close's chunk and an own run, with together: and shares: in the record, each part's test files are divided before it starts into
# up to together: rows (five at most), one call of run: each. Files that use the same thing are in the same row, also when a third ties two things together, so no two that clash meet.
# A file stands in a row only when shares:, run in the checkout at the start of each run, says what it uses, and not `everything`, when its time is known, and when it is neither on alone: nor in
# again-seen. All others run by themselves, once the rows have ended (rowsgo, above). As one after another as ever: a red and a fault run, --whole, --against, --no-product, the
# short run after a change to test files alone, a part with under 2 minutes for its rows or with fewer than two, one whose rows gave no whole report, a record with no measured:; of these last the result says it, and why. --together <n> takes the record's
# number's place: 1 is none; over 1 it makes rows with --whole too, whatever the time and with no measured:. The run folder holds together, the number, shares, what
# the command said, and rowable, `<engine> TAB <test file> TAB <seconds> TAB <names>` of each file that may stand in a row
SHX='FILENAME == ARGV[1] { sub(/\r$/, ""); i = index($0, "\t"); if (!i) next; f = substr($0, 1, i - 1); sub(/^\.\//, "", f); n = split(substr($0, i + 1), a, /[ \t]+/)
    for (i = 1; i <= n; i++) if (a[i] != "") { K[f] = 1; if (a[i] == "everything") X[f] = 1; else if (a[i] != "nothing") N[f] = N[f] " " a[i] } next }
  FILENAME == ARGV[2] { X[$0] = 1; next } !$4 && $3 > 0 && ($2 in K) && !($2 in X) { print $1 "\t" $2 "\t" $3 "\t" N[$2] }'
# shared: the shares: command, at most two minutes, in the checkout; 1, SHW saying why, when it gives nothing to go by
SHW=''; shared() { SHW=''; _c=$(key shares); [ -n "$_c" ] || { SHW='the record has no shares:'; return 1; }
  own sh -c 'cd "$1" && exec sh -c "$2"' sh "$CO" "$_c" > "$D/shares" 2>> "$LOG" < /dev/null 9>&-; echo "$P" >> "$D/groups"; stamp "$P" > "$D/g.$P" || true
  _i=0; while kill -0 "$P" 2>/dev/null && [ "$_i" -lt "${VID_SHARES_SECONDS:-120}" ] && [ -z "$HALT" ]; do sleep 1; _i=$((_i + 1)); done
  if kill -0 "$P" 2>/dev/null; then endg "$P" || true; wait "$P" 2>/dev/null || true; SHW="the record's shares: ran past its limit, ${VID_SHARES_SECONDS:-120}s"; return 1; fi
  _x=0; wait "$P" 2>/dev/null || _x=$?; [ "$_x" = 0 ] || { SHW="the record's shares: failed, exit $_x"; return 1; }; }
# rowable: whether this run may go in rows, and which files may stand in one
rowable() { _t=${TOG:-$(key together)}; case ${_t%%[!0-9]*} in ''|0*|1) return 0 ;; [2-5]) _t=${_t%%[!0-9]*} ;; *) _t=5 ;; esac
  case $ASK in red-*) return 0 ;; esac; [ -z "$KEEP$AGAINST$NO_PRODUCT" ] || return 0; [ -n "$TOG" ] || { [ -z "$WHOLE" ] && [ -n "$SPF" ] || return 0; }
  if [ -z "$TOG$(key measured)" ]; then SHW='the record has no measured:'; elif [ -z "$SPF" ]; then SHW='the record has no split: files'; elif [ "$IDS" = - ]; then SHW='the selection is not row ids'; elif shared; then
    for E in $UL; do [ -f "$D/secs-$E" ] || secs "$E" > "$D/secs-$E"; cat "$D/secs-$E"; done > "$D/secs"; _s=$W/again-seen; [ -f "$_s" ] || _s=/dev/null
    LC_ALL=C awk -F'\t' "$SHX" "$D/shares" "$_s" "$D/secs" > "$D/rowable"; echo "$_t${TOG:+ asked}" > "$D/together"; return 0; fi
  [ -n "$HALT" ] || echo "one test file after another: $SHW" | tee -a "$LOG" >> "$D/notes"; }
# divide: the unit C's rows, in its folder: rows/<i>.files, and rows/n, how many, only when there are two; else rows/why, the reason. Files tied by a name are one piece; those pieces
# go first, the longest first, each to the shortest row; then the files that share nothing, the same way
DIVX='BEGIN { LM = 120 }   # seconds, the same number as in sided: under it at most about a minute and a half can be won, not worth a test that may pass only because of its neighbour
  function root(x) { while (G[x] != x) x = G[x]; return x }
  function put(r,   b, j) { b = 1; for (j = 2; j <= N; j++) if (Q[j] + 0 < Q[b] + 0) b = j; for (j = 1; j <= n; j++) if (R[j] == r) { print f[j] > (DR "/" b ".files"); C[b] = 1 } Q[b] += T[r] }
  FILENAME == ARGV[1] { L[$0] = 1; next } $1 != E || (M == "only" && !($2 in L)) || (M == "not" && ($2 in L)) { next }
  { f[++n] = $2; s[n] = $3; t += $3; G[n] = n; k = split($4, a, " "); for (i = 1; i <= k; i++) { h[n] = 1; if (a[i] in O) G[root(O[a[i]])] = n; else O[a[i]] = n } }
  END { WF = DR "/why"; if (!n) { print "no test file that may stand beside another has a known time" > WF; exit }
    if (!A && t < LM) { printf "%d s of tests that may stand side by side, under %d\n", int(t), LM > WF; exit } for (i = 1; i <= n; i++) { R[i] = root(i); T[R[i]] += s[i]; if (h[i]) H[R[i]] = 1 }
    for (p = 1; p >= 0; p--) while (1) { b = 0; for (i = 1; i <= n; i++) if (R[i] == i && !D[i] && (i in H) == p && (!b || T[i] > T[b])) b = i; if (!b) break; D[b] = 1; put(b) }
    for (j = 1; j <= N; j++) if (C[j]) m++; if (m > 1) print m > (DR "/n"); else print "all that may stand side by side use the same thing, or it is one file" > WF }'
divide() { RW=''; [ -f "$RF/together" ] || return 0; mkdir -p "$U/rows"; read -r _t _a < "$RF/together" || true; _f=$RF/plan/$C.files; [ -f "$_f" ] || _f=/dev/null
  LC_ALL=C awk -F'\t' -v E="$UE" -v M="$UM" -v N="$_t" -v A="$_a" -v DR="$U/rows" "$DIVX" "$_f" "$RF/rowable"; [ ! -f "$U/rows/n" ] || RW=1; }
# work: the unit C, here; GONE says why it gave nothing, none for a fault whose patch did not apply
work() { U=$RF/units/$C; UN=$C; IFS=$TAB read -r UE UM < "$RF/plan/$C"; NC=''; ONLY_FILES=''; NOT_FILES=''; CV=$U/covers; : > "$CV"; TL=$D/timeline-$UE.log; [ -z "$OF" ] || TL=$U/timeline
  case $UM in fault:*) sed -n "${UM#fault:}p" "$RF/list" > "$U/line"; IFS=$TAB read -r ROW PATCH CTRL SELECTION < "$U/line" || true; SELECTION=$(form "$SELECTION")
      git -C "$CO" reset -q --hard; git -C "$CO" clean -qxffd; GONE=''; AW=0
      if ! git -C "$CO" apply --check "$PATCH" >> "$LOG" 2>&1; then echo 'the patch did not apply' > "$U/inconclusive.txt"; return 0; fi ;;
    only|alone) NC=1; ONLY_FILES=$(cat "$RF/plan/$C.files") ;; not) NC=1; NOT_FILES=$(cat "$RF/plan/$C.files") ;; esac
  case $UM in only|not|all) divide ;; esac; one_run "$UE" "$U/cases.xml"; RW=''; NC=''; ONLY_FILES=''; NOT_FILES=''; }
if [ -n "$OF" ]; then   # a helper: a place on the machine for one unit at a time, given back after each, looked for every 10 seconds and never queued for
  : > "$D/sorted"; EN=$(envs)
  go_() { [ -z "$HALT" ] && par && [ ! -f "$OF/nomore" ] && [ ! -f "$W/stop-failed" ] && left; }
  # free_: fewer environments are up than the machine allows, so memory alone holds this one back
  free_() { _u=0; for _s in "$SL"/*; do [ ! -f "$_s" ] || ! slive "$_s" || _u=$((_u + 1)); done; [ "$_u" -lt "$MAXE" ]; }
  while go_; do capm; _rc=1; if [ -f "$OF/admitted" ] && [ ! -f "$OF/starting" ]; then
      if room; then HLP=$EN; _rc=0; stake "$MAXE" "$SLN" run "$D" || _rc=$?; HLP=''; else NOH='too little memory was free'; if free_; then WT="mem $(date +%s)"; fi; fi
      case $_rc:$NOH in 0:*|*:|*:-) ;; *) echo "$NOH" > "$OF/noh" ;; esac; fi
    if [ "$_rc" != 0 ]; then n=0; while [ "$n" -lt 10 ] && go_; do sleep 1; n=$((n + 1)); done; waited; continue; fi
    GONE=''; : > "$D/admitted"; if claim; then : > "$OF/placed"; LOG=$RF/units/$C/log; : > "$LOG"; work; LOG=$D/log
      if [ -z "$GONE" ]; then : > "$U/ok"; elif [ -z "$HALT" ]; then printf '%s\n' "$GONE" | sed -e '1!d' -e 's/; nothing pushed.*//' > "$U/lost.t"; : > "$OF/nomore"; mv -f "$U/lost.t" "$U/lost"; fi; fi
    [ -f "$D/kept" ] || { rm -f "$D/admitted" "$D/starting"; sfree "$SLN" "$D"; }
    [ -z "$GONE" ] || finish "$EC" "$GONE"; done
  finish 0 "a helper of $OF, ended"; fi
# own_: the unit C, by the run itself: what ends it ends the run, but for a fault, which is inconclusive
own_() { work; if [ -n "$GONE" ]; then [ ! -f "$D/kept" ] || finish 3 "$GONE"
    case $UM in fault:*) [ -z "$HALT" ] || finish 3 'stopped: by stop'; [ ! -f "$W/stop-failed" ] || finish 3 "$GONE"; rm -f "$U/cases.xml"; printf '%s\n' "$GONE" | sed -e '1!d' -e 's/; nothing pushed.*//' > "$U/inconclusive.txt" ;;
      *) finish "$EC" "$GONE" ;; esac; fi; : > "$U/ok"; }
# judge <unit>: a part's cases are of its own test files, by each case's file; else run: does not keep to the record's line, and nothing is pushed. A listed file with
# no case may have gone unrun: its engine runs again in one piece
judge() { IFS=$TAB read -r j_e j_m < "$D/plan/$1"; case $j_m in only|alone|not) ;; *) return 0 ;; esac
  LC_ALL=C awk -v F=1 -v P=c "$CASEX" "$D/units/$1/cases.xml" | cut -f4 | LC_ALL=C sort -u > "$D/units/$1/files"
  j_x=$(LC_ALL=C awk -v M="$j_m" 'FILENAME == ARGV[1] { L[$0] = 1; next } $0 == "" || ($0 in L) == (M == "not") { print ($0 == "" ? "a case that names no file" : $0); exit }' "$D/plan/$1.files" "$D/units/$1/files")
  [ -z "$j_x" ] || finish 1 "not pushed: run: does not keep to the record's split: files, in $j_e: $j_x ran in a part it is not of; have the setup look at it (step 11)"
  [ "$j_m" = not ] || [ -n "$KEEP" ] || { j_x=$(cat "$D/units/$1/files" "$D/plan/$1.new" 2>/dev/null | LC_ALL=C grep -vxF -f - "$D/plan/$1.files" | head -n 1 || true); [ -z "$j_x" ] || { for j_u in $(cat "$D/plan/order"); do [ "$(cut -f1 "$D/plan/$j_u")" != "$j_e" ] || : > "$D/plan/$j_u.void"; done
    echo "one piece: $j_e runs again whole: $j_x gave no case in its part" | tee -a "$LOG" >> "$D/notes"; addu "$j_e" all; date +%s > "$D/plan/$NU.at"; }; }; }
# gather: what has ended since the last look, between two units of the run's own: a helper's log joins the run's; a unit it lost, or that it held when it went, is done here
gather() { for h in "$D"+[23]; do [ ! -f "$h/kept" ] || finish 3 "$(cat "$W/stop-failed" 2>/dev/null || echo "stopped: a helper's stop: failed")"; done
  for g_u in $(cat "$D/plan/order"); do g_d=$D/units/$g_u; [ -d "$g_d" ] && [ ! -f "$g_d/seen" ] || continue; g_w=$(cat "$g_d/by" 2>/dev/null || true)
    if [ "$g_w" != "$D" ]; then
      if [ ! -f "$g_d/ok" ] && [ ! -f "$g_d/lost" ]; then g_l=''; for h in "$D"+[23]; do [ -z "$g_w" ] || [ "$g_w" = "$h" ] || continue; [ -d "$h" ] && [ ! -f "$h/exit" ] || continue; same "$h" && g_l=1 || retire "$h" || g_l=1; done
        [ -z "$g_l" ] || continue; [ -f "$g_d/ok" ] || [ -f "$g_d/lost" ] || echo 'its helper is gone' > "$g_d/lost"; fi
      [ ! -f "$g_d/log" ] || cat "$g_d/log" >> "$LOG"; [ ! -f "$g_d/timeline" ] || cat "$g_d/timeline" >> "$D/timeline-$(cut -f1 "$D/plan/$g_u").log"
      if [ -f "$g_d/lost" ]; then : > "$D/nomore"; if [ ! -f "$D/plan/$g_u.void" ]; then echo "unit lost: $(cat "$g_d/lost"), run again" >> "$D/notes"; mv "$g_d" "$g_d.lost"; mkdir "$g_d"; echo "$D" > "$g_d/by"; cp "$g_d.lost/at" "$g_d/at" 2>/dev/null || true; C=$g_u; own_; fi; fi; fi
    [ -f "$D/plan/$g_u.void" ] || judge "$g_u"; : > "$g_d/seen"; done; }
# pend [alone]: a unit not seen whole yet
pend() { for p_u in $(cat "$D/plan/order"); do [ -f "$D/units/$p_u/seen" ] || [ -f "$D/plan/$p_u.void" ] || { [ -z "${1:-}" ] && grep -q "${TAB}alone\$" "$D/plan/$p_u"; } || return 0; done; return 1; }
# hwait: the helpers have ended, each by itself, no unit being left
hwait() { for h in "$D"+[23]; do [ -d "$h" ] || continue; until [ -f "$h/exit" ]; do [ -z "$HALT" ] || finish 3 'stopped: by stop'; same "$h" || retire "$h" || true; [ -f "$h/exit" ] || sleep 1; done; done; }
# helpers <the run's own words>: as many as there are units for, at most environments: less the run's own; started once the run has its own environment
todo() { n=0; for _u in $(cat "$D/plan/order"); do [ -f "$D/plan/$_u.void" ] || grep -q "${TAB}alone\$" "$D/plan/$_u" || n=$((n + 1)); done; [ "$n" -gt 1 ] && [ "$EN" -gt 1 ]; }
helpers() { _i=2
  while [ "$_i" -le "$EN" ] && [ "$_i" -le "$n" ]; do _h=$D+$_i; mkdir "$_h"; cp "$D/setup.txt" "$_h/setup.txt"; date +%s > "$_h/beat"
    own nohup sh "$0" run "$@" --dir "$_h" --of "$D" > "$_h/supervisor" 2>&1 < /dev/null 9>&-; echo "$P" > "$_h/pid"; _i=$((_i + 1)); done; }
# sided: an own run that may go in rows: an engine with two files or more that may stand side by side, and as many seconds as divide asks, or a --together over 1. Not with --whole, whose
# results the setup compares: it is neither copied nor run again
sided() { [ -z "$WHOLE" ] && [ -f "$D/together" ] || return 1; read -r _t _a < "$D/together" || true
  LC_ALL=C awk -F'\t' -v A="$_a" '{ n[$1]++; t[$1] += $3 } END { for (e in n) if (n[e] > 1 && (A || t[e] >= 120)) x = 1; exit !x }' "$D/rowable"; }
# freeze: an own run in parts, or in rows, runs from a copy of the clone, so that an edit meanwhile reaches neither it nor its second run: its tracked files as they stand, and the new ones not ignored
freeze() { git clone -q "$HERE" "$D/frozen" && git -C "$HERE" -c diff.noprefix=false -c diff.mnemonicPrefix=false diff --no-color --no-ext-diff --no-textconv --binary HEAD > "$D/frozen.patch" &&
    { [ ! -s "$D/frozen.patch" ] || git -C "$D/frozen" apply --index --whitespace=nowarn "$D/frozen.patch"; } && git -C "$HERE" ls-files -z -o --exclude-standard > "$D/frozen.new" &&
    { [ ! -s "$D/frozen.new" ] || { COPYFILE_DISABLE=1 tar -C "$HERE" -cf "$D/frozen.tar" --null -T "$D/frozen.new" && tar -C "$D/frozen" -xf "$D/frozen.tar"; }; } && git -C "$D/frozen" add -A -f . &&
    git -C "$D/frozen" -c user.name=DevAgent -c user.email=dev@devagent.invalid -c commit.gpgsign=false commit -q --no-verify --allow-empty -m 'the frozen copy' && rm -f "$D/frozen.patch" "$D/frozen.new" "$D/frozen.tar" &&
    git -C "$D/frozen" rev-parse HEAD > "$D/commit" && CO=$D/checkout && git clone -q "$D/frozen" "$CO" && AS='' && printf '%s\n' "$RUN_ID" "$CO" > "$D/id"; }
# joined <engine> <to>: its units' cases, as the runner wrote them, in one outer tag; those of one unit, that file itself
joined() { _q=''; for _u in $(sort -n "$D/plan/order"); do [ -f "$D/plan/$_u.void" ] || [ "$(cut -f1 "$D/plan/$_u")" != "$1" ] || { _q="$_q $_u"; cat "$D/units/$_u/covers" >> "$D/covers"; }; done
  set -- "$2" $_q; if [ $# = 2 ]; then cp "$D/units/$2/cases.xml" "$1"; return; fi
  _t=$1; shift; { echo '<testsuites>'; for _u in "$@"; do LC_ALL=C awk "$JOINX" "$D/units/$_u/cases.xml"; done; echo '</testsuites>'; } > "$_t"; }
lessrows() { [ -z "$LEAVE" ] || [ "$LEAVE" = none ] || { LC_ALL=C awk -v L="$LEAVE" "$DROP" "$1" > "$1.t" && mvr "$1.t" "$1"; }; }
# again: a test that failed in company. In a head run or a close's chunk (an own run: below), the run does once more, by itself, each test file that failed in a row, however many, with one environment too,
# and, when a helper was used, those that failed beside other environments alone, when they are at most three. A file's second results stand only when every case the first run held and did not skip passes in the second; else its first stay, whole.
# The first are kept, first-<engine>.xml, and the report says it: again: <engine> <test file> — <k> failed beside other environments, <m> by itself,
# or, of a file in a row, beside other tests, and there, and in an own run, also: no whole result by itself, its first standing. One that
# stood so before on this project (again-seen, in the work folder) is due an analyst: a test that cannot stand company is a defect.
# A file in again-seen is kept out of the rows from then on.
# In an own run without --whole too, with one rule in place of the three: they run again when they hold at most half of the seconds of the first run, all engines together (HALFX, just half told apart from a rounding). Else, or
# when a case that ran has no time, or one that failed no file, none does, the first results stand, and the result says so; `failed` in the run folder names them, `<engine> TAB <test file>`
HALFX='FILENAME == ARGV[1] { X[$0] = 1; if ($2 == "") u = 1; next } $3 != "skipped" && $5 == "" { u = 1 } { A += $5; if (($1 "\t" $4) in X) B += $5 } END { exit !(!u && 2 * B <= A + 0.000001) }'
AGX='FILENAME == ARGV[1] { if ($4 != f || $3 == "skipped") next; a[$2]++; if ($3 != "passed") k++; next } $4 != f { next } { if ($3 != "skipped") b[$2]++; if ($3 == "passed") p[$2]++; else if ($3 != "skipped") { x[$2] = 1; m++ } }
  END { r = "stands"; for (n in a) { if (b[n] < a[n]) { r = "missing"; break } if (p[n] < a[n] || (n in x)) r = "fails" } print r, k + 0, m + 0 }'
# COVX: covers less what the second run of an engine takes the place of. Files: that engine's test files whose second results stand, its cases in both runs, the second run's
# covers: lines, its parts' first ones, covers. A rule row with cases in those files alone has the second count in place of the first; one with none there keeps the first
# alone; of one with cases in others too, or none by its name, both stay and the lowest is reported
COVX="$XF"'FILENAME == ARGV[1] { S[$0] = 1; next } FILENAME == ARGV[2] { n[++m] = norm($2); q[m] = ($4 in S); next }
  FILENAME == ARGV[5] { if (X[$0] > 0) X[$0]--; else print; next }
  { split($0, w, " "); r = w[2]; if (!(r in K)) { a = b = 0; for (i = 1; i <= m; i++) if (hit(n[i], norm(r))) { if (q[i]) a = 1; else b = 1 } K[r] = (a == b) ? 1 : a ? 2 : 0 } }
  FILENAME == ARGV[3] { if (K[r]) { N[r] = 1; o = o $0 "\n" } next } K[r] == 2 && (r in N) { X[$0]++ } END { printf "%s", o }'
again() { for k in $MINE; do [ ! -s "$D/units/$k/rows/done" ] || sed "s/^/$(cut -f1 "$D/plan/$k")$TAB/" "$D/units/$k/rows/done"; done > "$D/inrows"
  [ "$HU" -gt 0 ] || [ -s "$D/inrows" ] || return 0; case $ASK in pr-*|req-*) ;; *) [ -n "$HERE" ] && [ -z "$WHOLE" ] || return 0 ;; esac
  for E in $UL; do LC_ALL=C awk -v F=1 -v P="$E" "$CASEX" "$D/cases-$E.xml"; done > "$D/first"; LC_ALL=C awk -F'\t' '$3 ~ /^(failed|errored|setup)$/ { print $1 "\t" $4 }' "$D/first" | LC_ALL=C sort -u > "$D/failed"
  # a file of the record's alone: ran with the helpers ended, so its first result is its own
  for k in $(cat "$D/plan/order"); do [ -f "$D/plan/$k.void" ] || ! grep -q "${TAB}alone\$" "$D/plan/$k" || sed "s/^/$(cut -f1 "$D/plan/$k")$TAB/" "$D/plan/$k.files"; done > "$D/lone"; LC_ALL=C grep -vxF -f "$D/lone" "$D/failed" > "$D/failed.t" || true; mv -f "$D/failed.t" "$D/failed"
  LC_ALL=C grep -vxF -f "$D/inrows" "$D/failed" > "$D/failed.e" || true; _n=$(cut -f2 "$D/failed.e" | sort -u | wc -l | tr -d ' '); if [ "$HU" = 0 ] || { [ -z "$HERE" ] && { [ "$_n" -gt 3 ] || cut -f2 "$D/failed.e" | grep -qx ''; }; }; then : > "$D/failed.e"; fi
  { cat "$D/failed.e"; LC_ALL=C grep -xF -f "$D/inrows" "$D/failed" || true; } | LC_ALL=C sort > "$D/failed.t"; mv -f "$D/failed.t" "$D/failed"; [ -s "$D/failed" ] || return 0
  if [ -n "$HERE" ] && ! LC_ALL=C awk -F'\t' "$HALFX" "$D/failed" "$D/first"; then
    echo "seen beside others only: $(cut -f2 "$D/failed" | LC_ALL=C sort -u | wc -l | tr -d ' ') test files failed and were not run again ($D/failed); run the one you turn to first with --whole, in the engine it failed in (--engines), before you look for its cause" >> "$D/notes"; return 0; fi; NC=1
  for E in $UL; do awk -F'\t' -v e="$E" '$1 == e { print $2 }' "$D/failed" > "$D/again.files"; [ -s "$D/again.files" ] || continue; ONLY_FILES=$(cat "$D/again.files"); X=$D/again-$E.xml; CV=$D/covers.again; : > "$CV"; TL=$D/timeline-$E.log; TRY=1; UN=again; one_run "$E" "$X"; TRY=2
    [ ! -f "$D/kept" ] || finish 3 "$GONE"; [ -z "$HALT" ] || finish 3 'stopped: by stop'; [ -z "$GONE" ] || { echo "the second run by itself, $E: $GONE" >> "$LOG"; : > "$X"; }
    lessrows "$X"; awk -F'\t' -v e="$E" '$1 == e' "$D/first" > "$D/f1"; LC_ALL=C awk -v F=1 -v P="$E" "$CASEX" "$X" > "$D/f2"; : > "$D/stands"; cp "$D/cases-$E.xml" "$D/first-$E.xml"
    while IFS= read -r f; do r=$(LC_ALL=C awk -F'\t' -v f="$f" "$AGX" "$D/f1" "$D/f2"); set -- $r; _w=environments; ! LC_ALL=C grep -qxF "$E$TAB$f" "$D/inrows" || _w=tests
      [ "$1" != missing ] || { echo "the second run by itself, $E: a case of $f is missing; its first results stay" >> "$LOG"; [ "$_w$HERE" = environments ] || echo "again: $E $f — $2 failed beside other $_w, no whole result by itself" >> "$D/again"; continue; }
      echo "again: $E $f — $2 failed beside other $_w, $3 by itself" >> "$D/again"; [ "$1" != stands ] || echo "$f" >> "$D/stands"; done < "$D/again.files"
    if [ -s "$D/stands" ]; then { echo '<testsuites>'; LC_ALL=C awk -v SF="$D/stands" -v KP=0 "$JOINX" "$D/first-$E.xml"; LC_ALL=C awk -v SF="$D/stands" -v KP=1 "$JOINX" "$X"; echo '</testsuites>'; } > "$D/cases-$E.xml"; 
      for k in $(cat "$D/plan/order"); do [ -f "$D/plan/$k.void" ] || [ "$(cut -f1 "$D/plan/$k")" != "$E" ] || cat "$D/units/$k/covers"; done > "$D/covers.first"; cat "$D/f1" "$D/f2" > "$D/f3"
      LC_ALL=C awk -F'\t' "$COVX" "$D/stands" "$D/f3" "$CV" "$D/covers.first" "$D/covers" > "$D/covers.t" && mvr "$D/covers.t" "$D/covers"; cat "$D/stands" >> "$D/stood"; fi
    grep -q "^again: $E " "$D/again" 2>/dev/null || rm -f "$D/first-$E.xml"; done; NC=''; ONLY_FILES=''
  [ ! -s "$D/stood" ] || { touch "$W/again-seen"; sort -u "$D/stood" | while IFS= read -r f; do ! grep -qxF "$f" "$W/again-seen" || echo "analyst due: again $f"; done >> "$D/notes"; sort -u "$D/stood" "$W/again-seen" > "$D/seen.t"; mvr "$D/seen.t" "$W/again-seen"; }
  [ ! -s "$D/again" ] || cat "$D/again" >> "$D/notes"; }
# measure: where the run's time went (VID-98), one line in plain words, and in the run folder's `measure`, tab between, `-` where it cannot be known, seconds: the tests, the clock, the
# environments, the first start, the longest test file in one engine (a fault run's longest fault) and its name, the least the run could take (one start and that file), then what lies between
# that and the clock, each cause no more than is left: files one behind another, why the run was not cut (`-` when it was), too few environments, memory, starts, stops and second tries; then idle,
# and the waits before for an environment and for memory. EV is 0 for a run against an address, which has no environment. MEASX's lines: `u <unit> <mode> <planned> <taken> <1 when it counts> <its fault>`; `t <0, or the helper's number> <a line of times>`; `c <unit> <engine> <CASEX's>`
MEASX='function r(x) { return x == "-" ? x : sprintf("%.1f", x) } function mn(x) { return x == "-" ? x : sprintf("%.1f", x / 60) } function per(a, b) { return (a == "-" || b == "-" || b <= 0) ? "-" : sprintf("%.1f", a / b) }
  function take(x) { if (L == "-") return "-"; if (x > L) x = L; if (x < 0) x = 0; L -= x; return x }
  BEGIN { FS = "\t"; LE = T0 + 0 }
  $1 == "u" { M[$2] = $6; FN[$2] = $7; if ($3 != "alone" && $5 != "") { a = $4 + 0; if (a < LE) a = LE; if ($5 > a) { FEW += $5 - a; LE = $5 + 0 } } next }
  $1 == "t" { h = $2; x = $3; a = $4 + 0; d = $5 - a; if (x == "place") WP += d; if (x == "memory") WM += d; if (x == "mem") { ma[++nm] = a; mb[nm] = $5 + 0; mh[nm] = h }
    if (x == "start") { if (!sa || a < sa) { sa = a; ST = d } if (!h && !os++) OWN = d } if (x == "tests") { LT[h, $6] = d; if ($5 + 0 > E) E = $5 + 0 } if (x == "pass" && !h && M[$6]) OWN += LT[h, $6]
    if (x == "run") { if ($6 != "again" && $5 + 0 > PE[h]) PE[h] = $5 + 0; if (!h) { ra[++nr] = a; rb[nr] = $5 + 0 } } next }
  { T += $7; if ($5 == "skipped") next; if ($7 == "") nt = 1; if (FA == "" && $6 == "") nf = 1; S[FA == "" ? $3 " " $6 : "fault " FN[$2]] += $7 }
  END { LG = 0; LN = "-"; for (k in S) if (LN == "-" || S[k] > LG || (S[k] == LG && k < LN)) { LG = S[k]; LN = k } if (nt || nf) { LG = LN = "-"; if (nt) T = "-" }
    C = E - T0; if (EV) { EV = 0; for (h in PE) EV++ }
    for (i = 1; i <= nm; i++) { if (mb[i] > E) mb[i] = E; if (mb[i] > ma[i] && (MM[mh[i]] += mb[i] - ma[i]) > MEM) MEM = MM[mh[i]] }
    for (i = 1; i <= nr; i++) { if (rb[i] > E) rb[i] = E; if (rb[i] > ra[i]) ON += rb[i] - ra[i] } for (h in PE) if (PE[h] > PL) PL = PE[h]; for (h in PE) ID += PL - PE[h]
    LS = (LG == "-") ? "-" : ST + LG; if (LS != "-" && LS > C) LS = C; L = (LS == "-") ? "-" : C - LS; m = take(MEM + 0); s = take(ON - OWN); f = take(FEW + 0)
    printf "%s\t%s\t%d\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%d\t%d\n", r(T), r(C), EV, r(ST), r(LG), LN, r(LS), r(L), (WHY == "" ? "-" : WHY), r(f), r(m), r(s), r(ID), WP, WM > MF
    printf "ran: %s minutes of tests in %s, %s at once, %s; with no limit on environments %s, %s at once (longest: %s%s). Lost: %s one behind another%s, %s too few environments, %s memory, %s starts, stops and second tries; idle %s. Waited before: %s for an environment, %s for memory\n", mn(T), mn(C), per(T, C),
      (EV ? EV " environment" (EV > 1 ? "s" : "") : "no environment"), mn(LS), per(T, LS), LN, (LN == "-" ? "" : ", " mn(LG)), mn(L), (WHY == "" ? "" : " (not cut: " WHY ")"), mn(f), mn(m), mn(s), mn(ID), mn(WP), mn(WM) }'
measure() { m_e=1; [ -z "$AGAINST" ] || m_e=0; m_w=$NOC; [ -n "$CUT$m_w" ] || { if [ -n "$FAULTS" ]; then m_w='one fault'; elif [ "$IDS" = - ]; then m_w='no row ids'; elif [ "${LK:-free}" != free ]; then m_w="no second environment: $LK"; else m_w='one part'; fi; }
  { for k in $(sort -n "$D/plan/order"); do m_f=''; [ -z "$FAULTS" ] || m_f=$(cut -f1 "$D/units/$k/line"); m_c=''; [ -f "$D/plan/$k.void" ] || m_c=1
      printf 'u\t%s\t%s\t%s\t%s\t%s\t%s\n' "$k" "$(cut -f2 "$D/plan/$k")" "$(cat "$D/plan/$k.at" 2>/dev/null || true)" "$(cat "$D/units/$k/at" 2>/dev/null || true)" "$m_c" "$m_f"; done
    for h in "$D" "$D"+[23] "$D"/keep/helper[23]; do case $h in "$D") m_n=0 ;; *) m_n=${h#"${h%?}"} ;; esac; [ ! -f "$h/times" ] || sed "s/^/t$TAB$m_n$TAB/" "$h/times"; done
    for k in $MINE; do [ ! -f "$D/units/$k/cases.xml" ] || LC_ALL=C awk -v F=1 -v P="c$TAB$k$TAB$(cut -f1 "$D/plan/$k")" "$CASEX" "$D/units/$k/cases.xml"; done
  } | LC_ALL=C awk -v T0="$T0" -v EV="$m_e" -v WHY="$m_w" -v FA="$FAULTS" -v MF="$D/measure" "$MEASX"; }
# rowsaid: a run that may go in rows says of each part that did not why (rows/why), then what went in rows, how many of them counted for nothing (not whole), and what went by itself, in minutes of tests, first results alone; of the second, what no line of shares: and no alone: names. When these hold more than
# 10 minutes and a quarter of the tests' time, `sort due:`, for the set-up's shares: to be looked at; the run folder's `unsorted` names them. It decides nothing and is in no report
RWX='FILENAME == ARGV[1] { I[$0] = 1; next } FILENAME == ARGV[2] { i = index($0, "\t"); f = substr($0, 1, i - 1); sub(/^\.\//, "", f); if (i && substr($0, i + 1) ~ /[^ \t\r]/) K[f] = 1; next }
  BEGIN { n = split(AL, a, " "); for (i = 1; i <= n; i++) K[a[i]] = 1 }
  { t = $5 + 0; A += t; if (($1 "\t" $4) in I) { R += t; if (!r[$4]++) nr++; next } if ($4 != "" && !b[$4]++) nb++; if ($4 == "" || ($4 in K)) next; U += t; if (!u[$4]++) { nu++; print $4 > UF } }
  END { if (N) printf "rows: %d, %s%d files, %.1f minutes of tests; by themselves: %d files, %.1f minutes, of them %d that nobody has sorted, %.1f\n", N, (NW ? NW " not whole, " : ""), nr, R / 60, nb, (A - R) / 60, nu, U / 60
    if (U > 600 && U > A / 4) printf "sort due: %d files\n", nu }'
rowsaid() { [ -f "$D/together" ] || return 0; _nw=0; : > "$D/rows.n"; for k in $MINE; do _r=$D/units/$k/rows; if [ -s "$_r/why" ]; then echo "one test file after another: $(cut -f1 "$D/plan/$k") — $(cat "$_r/why")"; elif [ -f "$_r/n" ]; then
      cat "$_r/n" >> "$D/rows.n"; for _x in "$_r"/[1-5].not; do [ ! -f "$_x" ] || _nw=$((_nw + 1)); done; fi; done; sort -n "$D/rows.n" | tail -n 1 > "$D/rows.t"; mv -f "$D/rows.t" "$D/rows.n"
  for k in $MINE; do [ ! -f "$D/units/$k/cases.xml" ] || LC_ALL=C awk -v F=1 -v P="$(cut -f1 "$D/plan/$k")" "$CASEX" "$D/units/$k/cases.xml"; done | LC_ALL=C awk -F'\t' -v N="$(cat "$D/rows.n")" -v NW="$_nw" -v AL="$(key alone)" -v UF="$D/unsorted" "$RWX" "$D/inrows" "$D/shares" -; }
# speed (AUTO-START R2): what a judged run shows of the two features, for dm.sh next and for the report. In the work folder: `speed`, a line a feature, tab between: its name, on, off or due,
# why, and who says so, run or record (dm.sh); `speed.runs`, `<feature> TAB <mark>`, what counts only when two long runs in a row show it, which a setup pass for the feature clears (dm.sh).
# So it is with a due that a run showed: no later run takes its place with on or off before that pass.
# A run too short for a feature changes nothing of it, nor one whose record has changed meanwhile. sput <feature> <state> <why>; mk <feature> <mark>: 0 at the second in a row; unmk
sput() { touch "$W/speed"; case $2 in on|off) ! awk -F'\t' -v f="$1" '$1 == f && $2 == "due" && $4 != "record" { x = 1 } END { exit !x }' "$W/speed" || return 0 ;; esac; { awk -F'\t' -v f="$1" '$1 != f' "$W/speed"; printf '%s\t%s\t%s\trun\n' "$1" "$2" "$(printf %s "$3" | tr '\t\r\n' '   ')"; } > "$D/speed.t"; mvr "$D/speed.t" "$W/speed"; }
mk() { printf '%s\t%s\n' "$1" "$2" >> "$W/speed.runs"; [ "$(grep -cxF "$1$TAB$2" "$W/speed.runs")" -ge 2 ]; }
unmk() { [ -f "$W/speed.runs" ] || return 0; { grep -vxF "$1$TAB$2" "$W/speed.runs" || true; } > "$D/speed.t"; mvr "$D/speed.t" "$W/speed.runs"; }
# GAINX: the seconds that one environment more would have ended this run earlier: its files' seconds, longest first, each to the emptiest lane; a lane is a row of one environment
GAINX='function ends(L,   i, j, b, m) { for (j = 1; j <= L; j++) Q[j] = 0; for (i = 1; i <= NR; i++) { b = 1; for (j = 2; j <= L; j++) if (Q[j] < Q[b]) b = j; Q[b] += S[i] } m = 0; for (j = 1; j <= L; j++) if (Q[j] > m) m = Q[j]; return m }
  { S[NR] = $1 } END { print int(ends(E * R) - ends((E + 1) * R)) }'
speedl() { grep -E '^(split|together|shares|alone|run|environments|environments-held|max-environments):' "$1"; }
speed() { judged && [ "$(speedl "$SETUP")" = "$(speedl "$D/setup.txt")" ] || return 0; s_e=$(envs); s_n=$(cat "$D/rows.n" 2>/dev/null || true)
  for k in $MINE; do [ ! -f "$D/units/$k/cases.xml" ] || LC_ALL=C awk -v F=1 -v P="$(cut -f1 "$D/plan/$k")" "$CASEX" "$D/units/$k/cases.xml"; done | awk -F'\t' '{ S[$1 "\t" $4] += $5 } END { for (f in S) print int(S[f]) }' | sort -rn > "$D/seconds"
  s_t=$(awk '{ t += $1 } END { print t + 0 }' "$D/seconds"); f='side by side'; s_d=$(sed -n 's/^sort due: \([0-9]*\) files$/\1/p' "$D/sorted")
  if [ -f "$D/together" ]; then if grep -qE '^rows: .* not whole, |^one test file after another: .* its rows gave no whole report$' "$D/sorted"; then s_w=''; ! mk "$f" not || s_w=1; else s_w=0; [ -z "$s_n" ] || unmk "$f" not; fi
    if [ -n "$s_d" ]; then sput "$f" due "$s_d test files could not be sorted"; elif [ "$s_w" = 1 ]; then sput "$f" due 'the tests were not whole side by side'; elif [ "$s_w$s_n" != 0 ] && [ "$s_w" = 0 ]; then sput "$f" on "$s_n at once"; fi
  elif [ "$s_t" -ge 120 ]; then case $SHW in *shares:*|*measured:*) sput "$f" due "$SHW" ;; *) case $(key together) in 'none'*'its own tool runs '[0-9]*) sput "$f" on "its own tool runs $(key together | sed 's/.*its own tool runs //')" ;; esac ;; esac; fi
  f='several environments'; [ -n "$SPF" ] && [ "$IDS" != - ] || return 0; s_h=$(key environments-held); s_g=''; s_o=''
  if [ "$s_e" -lt 3 ] && [ "$s_e" -lt "$MAXE" ] && [ "$(awk -v E="$s_e" -v R="${s_n:-1}" "$GAINX" "$D/seconds")" -ge 300 ]; then case $MORE:$s_h in free:) s_g=1 ;; free:memory*) ! mk "$f" free || s_g=1 ;; *) unmk "$f" free
      # one environment, no hold and none more to be had: said at the second such run in a row; three tries that failed stay said
      [ "$s_e$s_h" != 1 ] || grep -q "^$f${TAB}stuck$TAB.*${TAB}run\$" "$W/speed" 2>/dev/null || ! mk "$f" one || s_o=$MORE ;; esac; fi
  [ "$HU" = 0 ] || unmk "$f" one
  if [ -n "$s_g" ]; then sput "$f" due 'there was room for one more environment, but it was never set up'
  elif [ "$HU" -gt 0 ]; then sput "$f" on "$((HU + 1)) at once"
  elif [ -n "$s_o" ]; then sput "$f" off "$s_o"
  elif [ -n "$MC" ] && [ "$s_t" -ge 600 ] && mk "$f" one; then [ "${LK:-free}" = free ] || [ -f "$D/noh" ] || echo "$LK" > "$D/noh"; sput "$f" off "$(cat "$D/noh" 2>/dev/null || echo 'it was over before one could start')"; fi; }
# said: the report's lines of them, and of the time: the same three words, or stuck, a due that three setup passes did not mend (dm.sh keeps speed.tries: feature, number, day, …).
# With a limit of one environment, that is the reason, whatever stands; without it, nor a hold for the cap, a `cap` that dm.sh wrote is of a record changed since this run began, and is not said
said() { judged || return 0; for f in 'side by side' 'several environments'; do [ "$f:$(elim)" != 'several environments:1' ] || { echo "speed: $f | off | cap"; continue; }; s_n=$(awk -F'\t' -v f="$f" '$1 == f { print $2 " tries, last " $3; exit }' "$W/speed.tries" 2>/dev/null || true)
    s_c=''; case $f:$(key environments-held) in 'several environments:'*cap*|'side by side:'*) ;; *) s_c=1 ;; esac
    awk -F'\t' -v f="$f" -v n="$s_n" -v c="$s_c" '$1 == f { s = $2; y = $3; if (c && s == "off" && y ~ /^cap([^a-z]|$)/) exit; if ((s == "due" || s == "stuck") && n + 0 >= 3) { s = "stuck"; y = n " — " y } else if (s == "stuck") s = "due"; print "speed: " f " | " s " | " y; exit }' "$W/speed" 2>/dev/null || true; done
  awk -F'\t' '$1 != "-" && $2 != "-" && $1 + 0 > 0 { printf "took: %d of %d\n", $2, $1; exit }' "$D/measure" 2>/dev/null || true; }
# --- after a change to test files alone, only those run. In a head run told its ticket, with split: files, the results of the test files that did not change are taken
# from this pull request's newest report at an earlier commit this one contains, itself with nothing kept, when all of this holds; else the whole selection runs and the log says why:
# every changed file is a test file, changed, with cases there, or new, none deleted and no merge between; no other file names one; the run that made those
# cases, its folder still here, had this selection, this record but for its numbers of environments and memory, these scripts of the work folder and this ticket above
# what ViD said since; and each row asked, a journey's transitions each, has a case in every engine. What runs: the changed and the new files, and each with a case that did
# not pass there, whole. The report says it: kept: <report id> — <n> cases of <m> test files that did not change; run here: <test file>, …
# scripts: the checksum of each file in the work folder's folders the record's commands name; `cannot` when one cannot be told: the work folder
# named alone, a step up, or a variable the command sets itself
SCR='{ s = $0; o = ""; while (match(s, /[$][{]?[A-Za-z_][A-Za-z0-9_]*[}]?/)) { n = substr(s, RSTART, RLENGTH); gsub(/[${}]/, "", n); if (!(n in ENVIRON) && !(n ~ /^(ENGINE|RESULTS|SELECTION|CASE_LIMIT|NO_PRODUCT|RUN_ID|ONLY_FILES|NOT_FILES|LANE)$/)) print "cannot"; o = o substr(s, 1, RSTART - 1) ((n in ENVIRON) ? ENVIRON[n] : ""); s = substr(s, RSTART + RLENGTH) } s = o s
    gsub(/["\047]/, "", s); if (s ~ /(^|[^A-Za-z0-9_.])[.][.]($|[^A-Za-z0-9_.])/) print "cannot"
    while ((p = index(s, "/" B)) > 0) { s = substr(s, p + length(B) + 1); c = substr(s, 1, 1); if (c ~ /[A-Za-z0-9_.-]/) continue; if (c != "/") { print "cannot"; continue } c = substr(s, 2); sub(/[\/ \t;:,()&|<>].*/, "", c); print (c == "" ? "cannot" : c) } }'
scripts() { _l=$(for _k in start stop run services logs leftovers; do key "$_k"; done | sed "s|~/|\$HOME/|g" | LC_ALL=C awk -v B="${W##*/}" "$SCR" | LC_ALL=C sort -u)
  for _c in $_l; do [ "$_c" != runs ] && [ -d "$W/$_c" ] || { echo cannot; continue; }; ( cd "$W" && find "$_c" -type f -exec cksum {} + | LC_ALL=C sort ); done; }
asked() { printf '%s\n' "$RAW"; }; recs() { grep -Ev '^(environments|max-environments|measured|free-memory):' "$1"; }; above() { sed '/^## What ViD said since/,$d' "$1"; }
kno() { KW=$1; return 1; }
gc() { git -C "$CO" -c core.quotepath=off "$@" 2>/dev/null; }
keep_() { [ -n "$SPF" ] && [ -z "$WHOLE" ] || return 1; case $ASK in pr-*) ;; *) return 1 ;; esac; KD_=$D/keep; mkdir -p "$KD_"
  [ -f "$D/ticket.md" ] || { kno 'no --ticket'; return 1; }; [ "$IDS" != - ] || { kno 'the selection is not row ids'; return 1; }
  b_p=${ASK%-*}; KB=''; for b in $(gc for-each-ref --sort=-version:refname --sort=-committerdate --format='%(refname:lstrip=4)' "refs/remotes/origin/vid-results/$b_p-*"); do
    case $b in "$ASK"-*) continue ;; esac; gc show "origin/vid-results/$b:$b/results.txt" | tr -d '\r' > "$KD_/results" || true; KC=$(sed -n 's/^commit: *//p' "$KD_/results" | head -n 1)
    [ -n "$KC" ] && [ "$KC" != "$COMMIT" ] && ! grep -q '^kept: ' "$KD_/results" && gc merge-base --is-ancestor "$KC" "$COMMIT" || continue; KB=$b; break; done
  [ -n "$KB" ] || { kno 'no earlier whole report of this pull request at a commit this one contains'; return 1; }
  [ -z "$(gc rev-list --merges "$KC..$COMMIT")" ] || { kno "a merge since $KB"; return 1; }
  gc diff --no-renames --name-status "$KC" "$COMMIT" > "$KD_/diff" || { kno 'the change could not be read'; return 1; }
  : > "$KD_/c"; for E in $UL; do gc show "origin/vid-results/$KB:$KB/cases-$E.xml" > "$KD_/cases-$E.xml" || { kno "$KB has no $E"; return 1; }; LC_ALL=C awk -v F=1 -v P="$E" "$CASEX" "$KD_/cases-$E.xml" >> "$KD_/c"; done
  # what each changed file is; no unchanged file names it, by its name without its endings
  _x=$(LC_ALL=C awk -F'\t' 'FILENAME == ARGV[1] { if ($4 == "") { print "a case there names no file"; exit } T[$4] = 1; next } $1 == "M" && ($2 in T) || $1 == "A" { next } { print $2 " is no test file changed or new"; exit }' "$KD_/c" "$KD_/diff"); [ -z "$_x" ] || { kno "$_x"; return 1; }
  cut -f2 "$KD_/diff" > "$KD_/changed"; while IFS= read -r f; do _m=${f##*/}; _m=${_m%%.*}; [ -n "$_m" ] || { kno "$f has no name"; return 1; }
    _x=$(gc grep -lwF -e "$_m" "$COMMIT" -- | sed 's/^[0-9a-f]*://' | LC_ALL=C grep -vxF -f "$KD_/changed" | head -n 1 || true); [ -z "$_x" ] || { kno "$_x names $f"; return 1; }; done < "$KD_/changed"
  # the run that made the cases: a head run, never a fault run, which copies them
  KF=''; for r in $(ls "$W/runs" | sort -r); do r=$W/runs/$r; [ "$r" != "$D" ] && [ -f "$r/run.txt" ] && [ ! -f "$r/list" ] && grep -qx "ask ${KB%-*}" "$r/run.txt" || continue
    _i=$(sed -n 's/^report //p' "$r/run.txt" | head -n 1); [ "${_i%-*}" = "${KB%-*}" ] && [ "${_i##*-}" -le "${KB##*-}" ] || continue; _x=1; for E in $UL; do cmp -s "$r/cases-$E.xml" "$KD_/cases-$E.xml" || _x=''; done; [ -z "$_x" ] || { KF=$r; break; }; done
  [ -n "$KF" ] || { kno "the run that made $KB is not here"; return 1; }; for f in setup.txt asked scripts ticket.md; do [ -f "$KF/$f" ] || { kno "the run that made $KB kept no $f"; return 1; }; done
  cmp -s "$KF/asked" "$D/asked" || { kno "another selection than $KB"; return 1; }; ! grep -qx cannot "$D/scripts" || { kno 'the scripts of the record cannot be told'; return 1; }
  cmp -s "$KF/scripts" "$D/scripts" || { kno "a script of the record changed since $KB"; return 1; }
  [ "$(recs "$KF/setup.txt")" = "$(recs "$D/setup.txt")" ] || { kno "the record changed since $KB"; return 1; }; [ "$(above "$KF/ticket.md")" = "$(above "$D/ticket.md")" ] || { kno "the ticket changed since $KB"; return 1; }
  { cat "$KD_/changed"; awk -F'\t' '$3 != "passed" { print $4 }' "$KD_/c"; } | LC_ALL=C sort -u > "$KD_/run"; [ -s "$KD_/run" ] || { kno 'nothing changed'; return 1; }
  LC_ALL=C awk -F'\t' 'FILENAME == ARGV[1] { R[$0] = 1; next } !($4 in R)' "$KD_/run" "$KD_/c" > "$KD_/kept"; [ -s "$KD_/kept" ] || { kno 'no file of it is unchanged'; return 1; }
  # a rule row's count is kept only when no file that runs now has a case of it, and dropped when they all do
  sed -n 's/^covers: //p' "$KD_/results" | LC_ALL=C awk -F'\t' -v R="$KD_/run" "$XF"'BEGIN { while ((getline l < R) > 0) Q[l] = 1 } FILENAME == ARGV[1] { n[++m] = norm($2); q[m] = ($4 in Q); next }
    { split($0, w, " "); a = b = 0; for (i = 1; i <= m; i++) if (hit(n[i], norm(w[1]))) { if (q[i]) a = 1; else b = 1 } if (a == b) { print "?"; exit } if (b) print "covers: " $0 }' "$KD_/c" - > "$KD_/covers"
  ! grep -qx '?' "$KD_/covers" || { kno 'the count of a rule row cannot be told apart'; return 1; }
  for f in $(key alone); do echo "$f"; done > "$KD_/alone"; for E in $UL; do for m in only alone; do [ "$m" = alone ] && _x='' || _x=-v; LC_ALL=C grep $_x -xF -f "$KD_/alone" "$KD_/run" > "$KD_/f" || true; [ -s "$KD_/f" ] || continue; addu "$E" "$m"; cp "$KD_/f" "$D/plan/$NU.files"; done; done; }
# rows_ <row id>…: each, or a journey's transitions, as the plain ticket kept has them
rows_() { { [ ! -f "$D/ticket.md" ] || tk_ "$D/ticket.md"; } | LC_ALL=C awk -F'\t' -v I="$*" '$1 == "row" { N[$2] = $4 } END { n = split(I, q, " "); for (i = 1; i <= n; i++) { if (!N[q[i]]) print q[i]; for (t = 1; t <= N[q[i]]; t++) print q[i] "-T" t } }'; }
# noname <cases> <rows>: the first of CASEX's lines; prints each row no case name holds
noname() { LC_ALL=C awk -F'\t' "$XF"'FILENAME == ARGV[1] { n[++m] = norm($2); next } { for (i = 1; i <= m; i++) if (hit(n[i], norm($1))) next; print $1 }' "$1" "$2"; }
# kept_: the kept cases beside the ones that ran, and the report's line; 1, KW saying why, when what ran does not make it whole
kept_() { : > "$KD_/now"; for _u in $(cat "$D/plan/order"); do LC_ALL=C awk -v F=1 -v P="$(cut -f1 "$D/plan/$_u")" "$CASEX" "$D/units/$_u/cases.xml" >> "$KD_/now"; done
  _x=$(LC_ALL=C awk -F'\t' 'FILENAME == ARGV[1] { N[$1 "\t" $4] = 1; A[$4] = 1; next } FILENAME == ARGV[2] { if ($1 == "A" && !($2 in A)) { print $2; exit } C[$2] = 1; next } FILENAME == ARGV[3] { R[$0] = 1; next } ($4 in R) && !(($1 "\t" $4) in N) { print $4; exit }' "$KD_/now" "$KD_/diff" "$KD_/run" "$KD_/c")
  [ -z "$_x" ] || { kno "$_x gave no case"; return 1; }; rows_ $IDS > "$KD_/rows"
  for E in $UL; do { awk -F'\t' -v e="$E" '$1 == e' "$KD_/kept" "$KD_/now"; } > "$KD_/e"; _x=$(noname "$KD_/e" "$KD_/rows" | head -n 1); [ -z "$_x" ] || { kno "$_x has no case in $E"; return 1; }; done
  for E in $UL; do { echo '<testsuites>'; LC_ALL=C awk -v SF="$KD_/run" -v KP=0 "$JOINX" "$KD_/cases-$E.xml"; LC_ALL=C awk "$JOINX" "$D/cases-$E.xml"; echo '</testsuites>'; } > "$KD_/j" && cp "$KD_/j" "$D/cases-$E.xml"; done; cat "$KD_/covers" >> "$D/covers"
  KL="kept: $KB — $(wc -l < "$KD_/kept" | tr -d ' ') cases of $(cut -f4 "$KD_/kept" | sort -u | wc -l | tr -d ' ') test files that did not change; run here: $(paste -sd , - < "$KD_/run" | sed 's/,/, /g')"; echo "$KL" >> "$D/notes"; }
# plan_ [<G>]; fit_ (AUTO-START R4): of a run that 5 minutes a part would cut, this run's own place first, then one look; with no second one free its parts are made again, 30 minutes or more each. An
# own run is copied before it waits. LK, why it was not cut then
plan_() { for E in $UL; do [ "$EN" = 1 ] || known "$E"; done | LC_ALL=C awk -F'\t' -v E="$(printf '%s' "$UL" | tr '\n' ' ')" -v U0="$NU" -v DR="$D/plan" -v G="${1:-300}" "$PLANX" | LC_ALL=C sort -t "$TAB" -k1,1rn -k2,2n | cut -f2 >> "$D/plan/order"; NU=$(wc -l < "$D/plan/order" | tr -d ' '); }
copied() { [ -d "$D/frozen" ] || freeze >> "$LOG" 2>&1 || finish 1 "not run: the clone $HERE could not be copied for a run in parts or in rows"; }
MC=''; LK=''; fit_() { f_n=$NU; plan_; todo || return 0; MC=1; [ -z "$HERE" ] || copied; admit; [ -n "$LK" ] || look 2; [ "$LK" != free ] || return 0
  while [ "$NU" -gt "$f_n" ]; do rm -f "$D/plan/$NU" "$D/plan/$NU".*; NU=$((NU - 1)); done; awk -v n="$f_n" 'NR <= n' "$D/plan/order" > "$D/plan/o"; mv -f "$D/plan/o" "$D/plan/order"; plan_ 1800; }
KEEP=''; KW=''; KL=''
if [ -n "$FAULTS" ]; then K=$(attempts) || finish 1 "not run: $K"; [ -n "$K" ] || finish 1 'not run: no head report at this head to add faults to'; mkdir -p "$D/faults"; awk -F'\t' -v OFS='\t' -v LD="$LD" 'NF > 1 && $2 != "" && $2 !~ /^\// { $2 = LD "/" $2 } 1' "$FAULTS" > "$D/list"   # each patch's path whole, as read below
# a control that did not pass in the head report itself leaves ViD's reading of the fault inconclusive, so no fault runs until each has one that did
  bring "$K"; git -C "$CO" show "origin/vid-results/$ASK-$K:$ASK-$K/cases-$PE.xml" 2>/dev/null | LC_ALL=C awk -v P=c "$CASEX" > "$D/t3"
  x=$(LC_ALL=C awk -F'\t' "$XF"'FILENAME == ARGV[1] { n[++m] = norm($2); s[m] = $3; next } $1 != "" && $3 != "" && $3 != "none" { p = b = 0; for (i = 1; i <= m; i++) if (hit(n[i], norm($3))) { if (s[i] == "passed") p = 1; else if (s[i] != "skipped") b = 1 } if (!p || b) printf "%s%s of %s", (k++ ? ", " : ""), $3, $1 }' "$D/t3" "$D/list")
  [ -z "$x" ] || finish 1 "not run: a control did not pass in this head's report $ASK-$K, or has no case there, so ViD could read no fault by it: $x; name a row that passed there, or the row's own id when it has more than one case"
  k=0; while IFS=$TAB read -r ROW _; do k=$((k + 1)); [ -z "$ROW" ] || addu "$PE" "fault:$k"; done < "$D/list"
else   # by test files only when the selection is row ids and there may be more than one environment
  IDS=$(printf %s "$RAW" | tr '|,' '  ' | sed 's/ or / /g'); case $ASK in req-*-p1cx) LV=1; IDS=''; [ -n "$RAW" ] && IDS=- || [ -n "${LEAVEALL:-}" ] || [ "$LEAVE" = none ] || IDS=$LEAVE ;; *) ids "$IDS" || IDS=- ;; esac
  case $ASK in pr-*) asked > "$D/asked"; scripts > "$D/scripts" ;; esac
  if keep_; then KEEP=1; else [ -z "$KW" ] || echo "nothing kept, the whole selection runs: $KW" >> "$LOG"; fit_; fi; rowable
fi
while :; do   # once; again, whole, when a run that kept results could not make a whole report
  CUT=''; ! todo || CUT=1; if [ -n "$HERE" ] && { [ -n "$CUT" ] || sided; }; then copied; fi
  if [ -n "$CUT" ]; then admit; [ -f "$D/nomore" ] || helpers "$@"; fi
  while :; do [ -z "$HALT" ] || finish 3 'stopped: by stop'; gather; if claim; then own_; continue; fi
    if pend; then sleep 1; continue; fi; hwait; gather; if claim alone; then own_; continue; fi; pend alone || break; done
  [ -z "$FAULTS" ] || break; for E in $UL; do joined "$E" "$D/cases-$E.xml"; done; [ -n "$KEEP" ] && ! kept_ || break
  echo "nothing kept, the whole selection runs: $KW" | tee -a "$LOG" >> "$D/notes"; KEEP=''; : > "$D/covers"; for k in $(cat "$D/plan/order"); do : > "$D/plan/$k.void"; done; for h in "$D"+[23]; do [ ! -d "$h" ] || mv "$h" "$KD_/helper${h##*+}"; done; fit_; rowable; for k in $(cat "$D/plan/order"); do [ -f "$D/plan/$k.void" ] || date +%s > "$D/plan/$k.at"; done; done
MINE=''; for k in $(cat "$D/plan/order"); do [ -f "$D/plan/$k.void" ] || MINE="$MINE $k"; done; HU=$(for k in $MINE; do cat "$D/units/$k/by"; done | grep -vxF "$D" | sort -u | wc -l | tr -d ' ')
# no helper did a part, for want of a place through the whole run: said once, with the last reason
for h in "$D"+[23]; do [ ! -f "$h/exit" ] || [ -f "$D/noh" ] || [ "$(cat "$h/exit")" = 0 ] || head -n 1 "$h/result" > "$D/noh"; done   # one that ended before it asked
[ ! -d "$D+2" ] || [ -f "$D/placed" ] || echo "not spread: this run had one test environment and no second one of this machine: $(cat "$D/noh" 2>/dev/null || echo 'it was over before one could start')" | tee -a "$LOG" >> "$D/notes"
if [ -z "$FAULTS" ]; then for E in $UL; do whole "$D/cases-$E.xml" || finish 2 "no results report: $E wrote none with a test in it; nothing pushed; its last lines:"; done
  # the rest chunk (v0.26.10.26.1 R7): each case whose name matches a row left out, by the format's matching, leaves the report, and that row's covers: line
  if [ -n "$LEAVE" ] && [ "$LEAVE" != none ]; then for f in "$D"/cases-*.xml; do lessrows "$f"; done
    LC_ALL=C awk -v L="$LEAVE" 'BEGIN { n = split(L, q, " "); for (i = 1; i <= n; i++) x[q[i]] = 1 } !($2 in x)' "$D/covers" > "$D/covers.t" && mvr "$D/covers.t" "$D/covers"; fi
  again
  # the labelled plant (v0.26.10.27.1 R8): each case of a planted row reads failed; a row with no case plants nothing, and nothing is pushed
  if [ -n "$PLANT" ]; then : > "$D/planted"; for f in "$D"/cases-*.xml; do LC_ALL=C awk -v L="$PLANT" -v HF="$D/planted" "$PLANTX" "$f" > "$f.t" && mvr "$f.t" "$f"; done
    for r in $PLANT; do grep -qx "$r" "$D/planted" || finish 1 "not pushed: the plant's row $r has no case in this run"; done
    for r in $PLANT; do LINES="${LINES}plant: $r — a labelled plant, for the test alone: its cases made to read failed, nothing else changed
"; done; fi
else for k in $(cat "$D/plan/order"); do U=$D/units/$k; IFS=$TAB read -r ROW PATCH CTRL SELECTION < "$U/line" || true; F=$D/faults/$ROW; rm -rf "$F"; mkdir -p "$F"
    if [ -f "$U/inconclusive.txt" ]; then cp "$U/inconclusive.txt" "$F/"; else cp "$U/cases.xml" "$F/cases-$PE.xml"; [ "$CTRL" = none ] || echo "$CTRL" > "$F/control.txt"; fi; done; fi
# the sort: one tag a line. Broken cases by their first message, and develop's setup trigger; a slow test file is ViD's to count, at its closes
sortc() { awk -v SE="${1:-}" 'BEGIN { RS = "<" }
  function attr(s, k, v) { if (!match(s, " " k "=\"[^\"]*\"")) return ""
    v = substr(s, RSTART + length(k) + 3, RLENGTH - length(k) - 4); sub(/(&#(10|[xX][aA]);|\n).*/, "", v); return v }
  function done_() { if (name == "") return; T[res]++; if (bm != "") { c = ++C[bm]; if (c <= 5) N[bm] = N[bm] (c > 1 ? ", " : "") name; bm = "" }
    if ((res == "failed" || res == "errored") && sec > 60) waited++; name = "" }
  /^testcase / { done_(); name = attr($0, "name"); sec = attr($0, "time") + 0; res = "passed"; next }
  /^(failure|error)[ >\/]/ { m = attr($0, "message"); if (m == "") { m = $0; sub(/^[^>]*>/, "", m); sub(/\n.*/, "", m) }; gsub(/0x[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]+/, "0x", m)
    res = ($0 ~ /^error/ || m ~ /^setup:/) ? "errored" : "failed"; if (m ~ /^setup:/) S++; bm = (m == "" ? "(no message)" : m); G[bm]++; next }
  /^skipped[ >\/]/ { res = "skipped" }
  END { done_(); printf "cases: %d passed, %d failed, %d errored, %d skipped\n", T["passed"], T["failed"], T["errored"], T["skipped"]; fflush()
    for (m in G) printf "broken: %d %s\n", G[m], m | "sort -t: -k2 -rn"; close("sort -t: -k2 -rn"); fflush(); for (m in N) printf "broken cases: %s%s — %s\n", N[m], (C[m] > 5 ? ", and " (C[m] - 5) " more" : ""), m
    if (waited >= 5) printf "analyst due: setup cases=%d\n", waited; if (SE != "") print S + 0 > SE }'; }
cat "$D"/cases-*.xml "$D"/faults/*/cases-*.xml 2>/dev/null | sortc "$D/setup-errors" > "$D/sorted"
# the analyst: no fault run asks for it
[ -z "$FAULTS" ] || { { grep -v '^analyst due:' "$D/sorted" || true; } > "$D/s2"; mvr "$D/s2" "$D/sorted"; }
# R12 (v0.26.10.25.3): a pull request's head runs' setup: errors, counted across its runs in the work folder, setup-errors: at 5, whatever
# their time, the analyst is due, once a pull request; a run whose own setup trigger fired says nothing more
case $ASK in pr-*-*) [ -n "$FAULTS" ] || { SF=$W/setup-errors; touch "$SF"
  u=$(awk -v p="${ASK%-*}" -v e="$(cat "$D/setup-errors" 2>/dev/null || echo 0)" -v o="$SF.t" '$1 == p { t = $2; k = $3; a = $4; next } { print > o }
    END { t += e; k++; if (a == "" && t >= 5) { a = "asked"; d = 1 } print p, t, k, a > o; if (d) print "analyst due: setup errors=" t " runs=" k }' "$SF"); mvr "$SF.t" "$SF"
  [ -z "$u" ] || grep -q '^analyst due: setup' "$D/sorted" || echo "$u" >> "$D/sorted"; } ;; esac
# a red run names each row of its rows: line, and each transition of a journey among them, that no case name holds
case $ASK in red-*) for E in $UL; do LC_ALL=C awk -v P="$E" "$CASEX" "$D/cases-$E.xml"; done > "$D/names"; rows_ $(printf '%s' "$LINES" | sed -n 's/^rows: *//p') > "$D/rows"; noname "$D/names" "$D/rows" | sed 's/^/no case named /' >> "$D/sorted" ;; esac
[ -z "$FAULTS" ] || for F in "$D"/faults/*; do r=${F##*/}; if [ -f "$F/inconclusive.txt" ]; then echo "fault $r inconclusive: $(cat "$F/inconclusive.txt")"
  else echo "fault $r: $(sortc < "$F/cases-$PE.xml" | sed -n 's/^cases: //p')"; fi; done >> "$D/sorted"
[ -z "$HALT" ] || finish 3 'stopped: by stop'
! grep -q "^tests$TAB" "$D"/times "$D"+[23]/times 2>/dev/null || measure >> "$D/sorted"
[ -n "$FAULTS" ] || rowsaid >> "$D/sorted"
speed
[ -z "$HERE" ] || finish 0 "own run, reported to nobody, nothing pushed:$(printf " $D/cases-%s.xml" $ENGINES)"
K=$(attempts) || finish 1 "not pushed: $K"; ID=$ASK-$((${K:-0} + 1)); mkrep || finish 1 "not pushed: vid-results/$ID: $PW"
# a step of the report's writing that fails is said in the result, as pushrep's are
rnot() { rm -rf "$RT"; finish 1 "not pushed: vid-results/$ID: the report could not be written in $R"; }
if [ -n "$FAULTS" ]; then bring "$K"; { git -C "$CO" archive "origin/vid-results/$ASK-$K" | tar -x -C "$R"; } && mvr "$R/$ASK-$K" "$R/$ID" && mkdir -p "$R/$ID/faults" || rnot
  for F in "$D"/faults/*; do if [ -f "$F/inconclusive.txt" ] && [ -d "$R/$ID/faults/${F##*/}" ]; then continue; fi; rm -rf "$R/$ID/faults/${F##*/}" && cp -R "$F" "$R/$ID/faults/" || rnot; done; pushrep TM || finish 1 "not pushed: vid-results/$ID: $PW"; finish 0 "pushed vid-results/$ID"; fi
EL=''; [ "$(printf '%s\n' $ENGINES | sort -u)" != "$(printf '%s\n' $ALL | sort -u)" ] || EL="engines: $ALL
"
NL=''; case $ASK in req-*-p1cx) cat "$D"/cases-*.xml 2>/dev/null | grep -q '<testcase' || NL='none left
' ;; esac   # v0.26.10.26.7 (R7): every case is a row's, whether the runner left them out or the drop did
mkdir -p "$R/$ID" || rnot
{ echo 'by: TM'; echo "commit: $COMMIT"; printf '%s' "$EL"; echo "environments: $(envn)"; sort -k2,2 -k3,3n "$D/covers" | awk '!s[$2]++'; [ ! -s "$D/again" ] || cat "$D/again"; [ -z "$KL" ] || echo "$KL"; said; printf '%s' "$LINES$NL"; } > "$R/$ID/results.txt" || rnot
for E in $ENGINES; do cp "$D/cases-$E.xml" "$R/$ID/" || rnot; [ ! -f "$D/first-$E.xml" ] || cp "$D/first-$E.xml" "$R/$ID/" || rnot; done
[ -z "$ENDS" ] || cp "$D/cases.txt" "$R/$ID/cases.txt" || rnot
pushrep TM || finish 1 "not pushed: vid-results/$ID: $PW"
[ -z "$FIRST" ] || { git -C "$CO" fetch -q origin +refs/heads/main:refs/remotes/origin/main > /dev/null 2>&1 || true; x=$(fits "$CO" origin/main "$COMMIT") || finish 0 "pushed vid-results/$ID
the head conflicts with main now: $x"; }
finish 0 "pushed vid-results/$ID"
exit
