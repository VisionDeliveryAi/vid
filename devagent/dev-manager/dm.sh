#!/bin/sh
# Usage: devagent/README.md says how a person starts the flow.
# Purpose: DevAgent's dev manager script (v0.26.10.24.7 R2, R3). It reads the state and judges nothing; the judging is a fresh
# agent's, devagent/agents/dev-manager.md. All state is on the repository and in the work folder, so any fresh one picks up where the last stopped.
#   dm.sh loop <job note>   one a minute it runs `next`, with no agent; when a line calls for work and no dev manager runs it starts a fresh
#                           one. It stops on the work folder's dm-stop file, at the note's time limit, or when two passes running end with the
#                           line they began with and the records unmoved, saying so in dm-report.txt. With nothing to do or to wait for for 10
#                           minutes it stays, and reads `next` every 5 minutes (v0.26.10.28.6, R3). Every stop is said where ViD reads it: a
#                           stopped report on vid-results/stopped-<k>, and `vid: stopped <why>` on each open issue it holds work for
#   dm.sh check <job note>  what the dev side needs (v0.26.10.28.3 R2), with no model turn: a line for each thing missing, then `ready`, or `<n> missing` and exit 1
#   dm.sh up <job note>     check, then the loop detached: nohup, a session of its own, its output in the work folder's dm-loop.log, its pid and start
#                           stamp in dm-loop.pid; refused while that loop lives; a dm-stop left from before is removed; it returns at once
#   dm.sh down [<job note>] writes dm-stop, which the loop obeys at its next tick, and waits at most 120 seconds for the recorded loop to end; it stops nothing else
#   dm.sh next              one line a ticket, close run (an issue labelled <prefix>run), stage grade (<prefix>grade, v0.26.10.26.1 R7) or deploy okay (<prefix>deploy: staging, v0.26.10.26.2 R8; rehearsal or production, v0.26.10.27.1 R8), the run, grade and deploy issues first, then the tickets by the stage their body's `- stage: <N>` names (none is 0), each by number (FB-8 E2): blocked, left (FB-2 A3: until a reopen after its newest `DM: left:`), claim, work, not-yet, merge or wait, then its number; `none` when no line
#                           FP-P4: `quiet <n>` (§6) for an issue whose newest `vid: quiet` follows the dev side's newest sign there, in its place; `release <n>` (§10) for a
#                           named DevAgent's own ticket with a `vid: move` newer than its newest `vid: released`; `unlabelled <k>` (§9) after a named DevAgent's `none`, the
#                           open tickets with no DevAgent's label and no mark. An issue whose list gives 100 comments, the list's cut, is read whole for these and its marks
#                           DEVAGENT-COMMS §6.1: `work <n>` also for an issue holding a message of ViD's, a comment begun `vid: tell <k> — go|do|note`, that no `DM: taken` quotes
#                           (on a blocked, left or quiet one too), or a taken `do` no `DM: done` quotes, unless a question naming it waits; for an `RM:` answer
#                           to a question of the issue that no `DM: taken` quotes; and its board, an issue labelled <prefix>board: `work` by these, else `wait`
#                           AUTO-START F-012: with only a `note` of ViD's not taken on an accepted ticket, `merge` all the same; the note is `work` once it is merged
#                           AUTO-START R8: with agents: conversation, `stops-soon <minutes> — <the words for its user>` before the rest, once, in the last hour of
#                           time-limit: (of one under two hours, its last half), then, once that hour is over, `stop the time limit: <seconds>s`, alone; the wait ends at each.
#                           start says the warning after its own lines, and the stop alone, starting nothing; done says either before its own lines, its work done whole; one of the three says the warning
#                           `stop <why>`, alone, with a start of either form, when work of ViD's is open and its contract number is above this DevAgent's or
#                           more than one below it (contract/CONTRACT.md, When the numbers differ)
#   dm.sh next --wait [--long]   (FB-8 E4) the conversation's quiet wait: next read again each DM_TICK seconds (60), for at most 540 seconds, or 1800 with
#                           --long, for a wait in the background beside which the turn ends (.waits/<pid> while it lives; one at a time) (under the 10 minutes a
#                           conversation's call may take), and no setting makes it shorter: it uses no model, and each return costs a turn; its lines, at the first that calls for work or a vid-silent line not said yet, else at its time
#                           SELF-UPDATE R7: with agents: conversation, next, and next --wait at each read, first has ViD's plugin look for a new version of itself
#                           (checks/update.sh look, once a day at most); its `update:` lines stand before next's, and the wait answers at once with them
#   dm.sh asked <n> "<question>"   (PH-6) agents: conversation: issue <n> waits on something only this DevAgent's user can give on this machine, said to them
#                           once. Until `dm.sh answered <n>`, its claim, work, not-yet or merge line is `asked <n> <question>`, which calls for nothing, so
#                           next --wait waits for the others' lines; its quiet and release lines stand, and a quiet behind such a line shows in its place.
#                           Kept in the work folder's dm-asked, `<n> <question>` a line, tab between, one an issue, the newest; never saved to the notes.
#                           Said on the issue too, for ViD: `DM: waits on its user — <question>`, once a question, and at answered `DM: goes on`; the line changes only once that is posted
#   dm.sh start <role> <job note> <clone> [<model>]   a fresh claude -p on the role's file and a kept copy of the note, nothing else; prints the agent's id. 0.26.11.1.1 (R2): the role deployer, DP, a builder's tools.
#                           PT-20: a test author, a builder or a fixer is refused while an `RM:` answer on its ticket or its pull request is neither taken
#                           nor quoted, its first line whole, in the job note; any role, while a backup is owed on its ticket (take) and this is not it
#                           0.26.11.1.3 (R5): with agents: conversation in dm-note.txt it starts nothing: the folder and its note, `mode`, then the id, the prompt, the
#                           model, the limits and the hand-back path, for the conversation to run as a fresh helper in its foreground
#   dm.sh here <job note>   (0.26.11.1.3, R5) agents: conversation's start, run once after check: a compaction point where the folder has no settings (FB-8 E4), the loop's own safeguards (a work folder outside ViD's
#                           records, no dollar key, no loop alive there), the note copied to dm-note.txt, each agent of an earlier conversation not
#                           done written up with no hand-back, clones/dm made and the notes brought back (FB-7 B5), and the DM_WORK line for every later call.
#                           With agents: conversation `next`, `done` and `take` save the notes, as the loop does at its ticks
#   dm.sh done <id> <s> ["<words>"]   (0.26.11.1.3, R5) a conversation's helper ended, its final message written to <agent>/handback: done/, and its line in agents.txt; with a
#                           third word, the tool's error words when it was cut off, `stopped` when you or a limit ended it, or `the user's stop`. Then, as take says of an agent with a process,
#                           `left out: <row> | <why>` for each row not done, and what comes next
#   dm.sh stopped <why>     (FB-7 B5) agents: conversation: the conversation's stop, said where ViD reads it as a loop's stop is, and the notes saved. <why> begins `the user's stop` or
#                           `the time limit`, or is word for word that of the `stop <why>` line the last next printed (dm-stop-line, never saved to the notes); any other is refused, and nothing written
#   dm.sh speed-again "side by side"|"several environments"   (AUTO-START R1) a person asks for that feature again: a setup pass for it is due, its tries counted from one again
#   dm.sh live              (BL2-1 D1) agents: conversation: live.txt and runs.txt worked out, and the notes saved when they changed; run.sh runs it at a
#                           run's start and end. Nothing with agents: command, where the loop's tick does it, nor while live.txt says stopped
#   dm.sh view              (LIVE-PANELS §5) its own, started beside a pass, never by a person: a named DevAgent's view made from GitHub (the plugin's one reader of views,
#                           in the work folder's view/) and posted on the code repository's vid-dev/view-<token>, one commit with no parent, view.json alone
#   dm.sh wait <id>         at most 200 seconds: `running` (75), `quiet` (4), `ended: no hand-back` (3), or the final message (0); before any of
#                           these, `note: <line>` for each line a builder added to `up`, beside its job note, since the last wait, at once
#   dm.sh doubts <n>        (the testing strategy, N) the early reader's doubts on ticket n: `reading` or `judging <ids>` (75) while the reader or the test author's
#                           pass works; `judge <k>`, `doubts:` and the k lines, for that pass's job note; `judged <ids>`; `none`; or, settled, the lines below
#   dm.sh doubts <n> settle <clone>   before the head run, once the builder has handed back: `none` at once with no doubt; else at most 200 seconds a
#                           call (`running`, 75), and in all 15 minutes from the builder's end, past which what still works is stopped and its doubts
#                           are open; `judge …` (4) while no pass was started. It merges the pass's commits into the ticket's branch, pushes it, keeps each doubt's
#                           end in doubts-<n>.txt, and prints `settled <n>: …`, `head <commit>`, `retested: <rows>`, `break <row> | <what must come true>` until that break has run once, `doubts:` and the graders' lines
#   dm.sh take <id>         prints the hand-back and marks it taken; the first time, what it left out and what comes next: the rows left, to a fresh one on the
#                           next model of three (order), owed until `start` gives them to it or the ticket's record says `no backup for <id>: <why>`, or `all three models left: <rows>`; the ticket's record gets `model: <agent> <model> | did: … | left: …`
#   dm.sh stop <id>         stops that agent, by its recorded pid
#   dm.sh list              whether the loop lives (its pid and minutes) and each live dev manager (0.26.10.28.8, R5), then what is alive,
#                           each ended agent whose hand-back nobody has taken, `owed <id> …` for each hand-over to a backup not started nor answered, each live run, `note <n> vid: tell <k> — note` for each note of ViD's not taken when its ticket was merged, then `gone <folder>` for each run with no result whose process is gone
#                           (FP-P4 §5: the first `run.sh wait` on it retires it); `none` when nothing of those
#   dm.sh used              the loop's seconds, of its time limit, and the agents' seconds and turns so far (v0.26.10.28.3 R3)
#   dm.sh measure [<runs.txt>]   (VID-98) where the time of the test runs went, of all the runs of the work folder's runs.txt, or of that file, and of the newest 50: the hours of tests, on the
#                           clock and waited, how many tests ran at once and how many could have with no limit on environments, the hours each cause cost, and the files most often the
#                           longest; each figure with the number of runs it is known of. For whoever weighs a queue or another machine: it reads that file alone and decides nothing
#   dm.sh follow [<mark> [--long]]   (0.26.10.28.8 R12) read only, in the work folder: the passes that ended and the loop's stops since the mark, as they
#                           come, at most 540 seconds a call, 1800 with --long; with no mark, the mark now. /vid:vid-devagent shows them in a conversation
#   dm.sh up|here <owner/repo> <name> "<words>"   one name, one live copy: a named start is refused while the name's notes say another work
#                           folder's copy is working or waiting (live.txt's fifth field, the folder's id, kept in dm-folder-id, never saved); the
#                           engineer's own words as a third argument start it over that copy, recorded in dm-report.txt. `here` is refused the same way while
#                           another conversation of this machine that ran it in this very folder is still open (dm-claimed). dm-outcome.txt holds
#                           the last outcome of next or check in a conversation's work folder (end, next, missing or ready), for the plugin's Stop hook
#   dm.sh check|up|here <owner/repo> <name>   (PARALLEL-DEVAGENTS §3) a named start, where ViD keeps a DevAgent registry: two arguments, the first of the
#                           form owner/name and no file. The work folder (DM_WORK, or the current folder) keeps the note, dm-note.txt, written from the
#                           name's manifest on the registry issue (repo:, name:, token:, work:, the manifest's keys, the folder's own agents:), and read
#                           again at each next; check also brings a lost folder's notes back, and says the folder's agents: (up takes command, here
#                           conversation, when it has none). next then reads `wait registry` until a registry issue holds the name, declares the
#                           DevAgent there once, and lists only the issues with its holder label or whose earliest mark is its own (a retiring one's
#                           own marks alone, then its sign-off, `vid: retired <token>`); `stop <why>` and `end <why>` end it (the loop says a stop
#                           where ViD reads it, an end it does not). Its notes are on vid-dev/notes-<token>, its stopped reports
#                           vid-results/stopped-<token>-<k>. A job note's start (no registry) is as before, and ends where a registry issue exists
#   dm.sh mark <n> claimed|started|released [DM|DP]   (PARALLEL-DEVAGENTS §3) the one way a dev manager marks an issue: the mark posted, with its token on a named
#                           start, then read back: `mine` when the earliest mark is its own, else `taken <token>` and exit 1; a claim refused while retiring. FP-P4 §10:
#                           `released`, the release of a moved ticket, read back as `released`; the marks after the newest `vid: released` alone count
#   dm.sh merge <n>         ticket n's pull request merged at the head ViD accepted, as it stands: `merged <head>` (or `merged already`), and the line in the ticket's
#                           record; else `not merged: <why>` and exit 1: no decision accepts the head it has now, it is asked again, a decision or an answer there is not taken, an agent or a run of the ticket still works, a row ruled a known
#                           limit is not in known-limits.txt yet, or GitHub's own words. It touches no clone and no branch, so another ticket's work goes on beside it
#   dm.sh others            (SHARED-LISTS R1) the newest notes of every other DevAgent, a retired one's too, read from GitHub in one try of 60 seconds into the work
#                           folder's others/<token>/ (others/-/: the one with no name), each with its save's time in .saved-at; prints their `stand-in:`
#                           lines, each after its token, or `none`. A read that fails keeps the folder as it was and exits 1. With no name: `none`, nothing read
#   dm.sh beside            its own, started beside a conversation's helpers and runs, never by a person: while one goes on it reads next each DM_BESIDE_TICK
#                           seconds and merges each `merge` line, as the loop does while a pass runs. A ticket merged so shows in list until its clones are gone
# The job note's head, `key: value`: repo: (owner/name), labels-prefix:, work: (the work folder, where this copies it, dm-note.txt), time-limit: (the
# seconds from a start, the loop's or a conversation's, to its stop), agent-time-limit: (one agent's seconds: past them the loop's tick or `wait` stops it by its pid), agent-turn-limit: (one agent's turns,
# its --max-turns), model: (every agent's, MODEL0 below when it has none, v0.26.10.28.3 R4; the effort is EFFORT0 below, no key). The dollar keys before 0.26.10.28.3 are refused by check, up, loop
# and start. agents: (0.26.11.1.3, R5): `command`, each agent a claude -p of its own, as before, and what a note with no agents: line means here; or
# `conversation`, each agent a helper the conversation runs: then check needs no claude, up and loop refuse, and the turn and time limits are the
# conversation's to keep. dm.sh finds the work folder by DM_WORK, or as the current folder. A job note's `ticket: <n>` line names an agent's ticket. agents/<id>/ keeps its
# note, log, hand-back, pid and start; a conversation's agent, `mode` and no pid, its end its done/ alone. agents.txt: role, ticket, model, seconds, turns, tab between, a line an ended agent, and `time-limit` after them for one stopped at its time limit.
# FB-7 B4: `next` ends with `vid-silent <n> <minutes>` for each ticket whose `vid: decide` at its pull request's head has had no decision for over 30 minutes. The loop
# writes it to dm-report.txt once while it stands (dm-loop.silent: the tickets said), and follow shows it beside the stops; nothing is stopped or posted.
# AUTO-START R8: its time limit's warning the same, `stops-soon <minutes> — …`, an hour before the stop, which never comes without it; dm-tlim holds both ways' start, limit and warning.
# FP-P4 §9: an `unlabelled <k>` line the same, once while it stands (dm-loop.unlabelled), and follow shows it as `unlabelled: …`.
# Shorter times, for the self-test: DM_TICK 60, DM_IDLE 600, DM_IDLE_TICK 300, DM_BESIDE_TICK 60, DM_QUIET 1200, DM_WAIT 200, DM_FIRST 30, DM_DOWN 120, DM_SAVE 60, DM_POST 30, DM_VIEW 60 (`off`: no view), DM_VIEW_TIME 120, DM_VIEW_WHOLE 1800, DM_VIEW_WAIT 30, DM_VIEW_LAST 60, DM_DOUBTS 900, DM_OTHERS 60, and net.sh's DM_NET 120, DM_NET_MOVE 600, DM_NET_LONG 3600. DM_AGENT_CLAUDE: a stand-in for claude, for every role but the dev manager.
# serves: dev side (0.26.10.28.4, M9)
set -eu
# FIX-BATCH-T2 (OW-1): a git call to GitHub that moves nothing ends (https: under 1 byte a second for 60 seconds; ssh: a handshake
# or a connection silent for a minute), each only when the user set none, in the environment or in git's own setting for GitHub
if [ -z "${GIT_HTTP_LOW_SPEED_LIMIT:-}" ] && [ -z "$(git config --get-urlmatch http.lowSpeedLimit https://github.com 2>/dev/null || true)" ]; then GIT_HTTP_LOW_SPEED_LIMIT=1; export GIT_HTTP_LOW_SPEED_LIMIT; fi
if [ -z "${GIT_HTTP_LOW_SPEED_TIME:-}" ] && [ -z "$(git config --get-urlmatch http.lowSpeedTime https://github.com 2>/dev/null || true)" ]; then GIT_HTTP_LOW_SPEED_TIME=60; export GIT_HTTP_LOW_SPEED_TIME; fi
if [ -z "${GIT_SSH_COMMAND:-}${GIT_SSH:-}" ] && [ -z "$(git config --get core.sshCommand 2>/dev/null || true)" ]; then GIT_SSH_COMMAND='ssh -o ConnectTimeout=60 -o ServerAliveInterval=15 -o ServerAliveCountMax=4'; export GIT_SSH_COMMAND; fi
die() { net_out || true; echo "dm.sh: $*" >&2; exit 1; }
CMD=${1:-}; [ $# -eq 0 ] || shift
HERE=$(cd "$(dirname "$0")" && pwd -P); ROOT=$(dirname "$(dirname "$HERE")"); TAB=$(printf '\t'); . "$HERE/../own-session.sh"
# every gh call and git's ls-remote, fetch, push, pull and clone with a time limit and one more try (devagent/net.sh). A stop is said in
# dm-report.txt and kept in .net.<pid> (the process's own; its subshells share the pid), which net_out writes on standard error and
# removes: at die, at a conversation step's save and at the process's exit (its EXIT trap; up's own trap calls it too), so it is said
# whatever the call site did with git's or gh's own error words; net_tell keeps a line there alone
NETN=dm.sh; . "$HERE/../net.sh"
net_say() { if [ -f "${W:-}/dm-note.txt" ]; then echo "$(now) $1" >> "$W/dm-report.txt"; fi; net_tell "$1"; }
net_tell() { if [ -f "${W:-}/dm-note.txt" ]; then echo "dm.sh: $1" >> "$W/.net.$$"; else echo "dm.sh: $1" >&9; fi; }
net_out() { [ -n "${W:-}" ] && [ -f "$W/.net.$$" ] || return 0; cat "$W/.net.$$" >&2; rm -f "$W/.net.$$"; }
trap '_x=$? _c=${BASH_COMMAND-exit}; net_out || true; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "dm.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
MODEL0=claude-opus-5-6   # the dev side's one model name, for a job note with no model: (R4)
EFFORT0=medium   # the dev side's one effort, for every agent, whatever its model
# HN, the harness: the tool whose session runs this, codex in a Codex one, else claude; DM_HARNESS names it outright. All that is one tool's own is in
# devagent/harness/<HN>.sh: BACKUP1 and BACKUP2 (the two models a job goes to, after MODEL0 or the note's model:), h_model <name> (a model name of its), SV (what a person types to start DevAgent), h_ready <agents: value> (says what is missing), h_open (the line that opens a
# conversation), h_runs (the two lines `here` prints: the model, and what to do when it will not go on), h_here (a work folder's settings), h_loop (says why there is no loop, and fails), and for agents: command h_start, h_end <agent folder>,
# h_turns <agent folder> and modelof <agent folder>. Of an agent that ended early: h_words <agent folder> (the tool's own words of it, from its log),
# h_turned <agent folder> (true at its turn limit) and h_waits <words> (true for the whole account's limit, no network, an overload or a sign-out, never for
# one model's own limit). h_brief <agent folder> <role> (what a helper must know, added to its note); h_how <agent folder> (how a conversation's is run). MP and MS: this conversation's process, or the tool's
# name where it gives none, and its id; WAKES: a wait's end begins the conversation's next turn
HN=${DM_HARNESS:-claude}; [ -n "${DM_HARNESS:-}${CLAUDECODE:-}" ] || [ -z "${CODEX_THREAD_ID:-}" ] || HN=codex
[ -f "$ROOT/devagent/harness/$HN.sh" ] || die "no harness '$HN' in $ROOT/devagent/harness"; . "$ROOT/devagent/harness/$HN.sh"
# NPRIV: the dev setup record's lines the notes never hold, the host's command lines the deployer writes again before each deploy; read
# by the claim and by the save alike
NPRIV='^(host-login|deploy|production-logs|resources|ready):'
W=${DM_WORK:-$PWD}; N=$W/dm-note.txt
# invid <folder>: the nearest folder at or above it that holds .vid, ViD's records; nothing when none
invid() { d=$1; while :; do [ ! -e "$d/.vid" ] || { echo "$d"; return 0; }; [ "$d" != / ] || return 0; d=$(dirname "$d"); done; }
# oldkeys <note>: the dollar keys of before 0.26.10.28.3 (R3), refused, the new keys named; the pattern's brackets keep their names out of a search of devagent/
oldkeys() { o=$(grep -E '^(spend-limi[t]|agent-budge[t]):' "$1" 2>/dev/null | sed 's/:.*/:/' | paste -sd ' ' -); [ -z "$o" ] || { echo "the job note holds $o, read no longer: give time-limit: (the loop's seconds), agent-time-limit: (one agent's seconds) and agent-turn-limit: (one agent's turns) in its place"; return 1; }; }
workof() { sed -n 's/^work: *//p' "$1" | head -n 1; }
# conv <note> (0.26.11.1.3, R5): the note's agents: is conversation; a note with no agents: line is read as command, as before
conv() { [ "$(sed -n 's/^agents: *//p' "$1" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')" = conversation ]; }
sq() { printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }
# PARALLEL-DEVAGENTS §0, §2.2: the registry body's form this dm.sh reads (devagent-form:), and a name's token, derived as ViD derives it,
# under LC_ALL=C, each byte of a letter outside a-z one -, the same on every machine
DMFORM=2; RN=''; NM=''; TK=''; OV=''
# PD §0: nothing for a token with no letter or digit, which would read as `-`, no one's
dtoken() { _dt=$(printf %s "$1" | LC_ALL=C tr 'A-Z' 'a-z' | LC_ALL=C sed 's/[^a-z0-9-]/-/g' | LC_ALL=C cut -c1-40); case $_dt in *[a-z0-9]*) printf '%s\n' "$_dt" ;; esac; }
# named <args…> (PD §3): two arguments, the first of the form owner/name and no file, are a named start: RN the repository, NM the name, TK its token
named() { [ $# -eq 2 ] && [ ! -e "$1" ] || return 1; case $1 in */*/*|/*|*' '*) return 1 ;; ?*/?*) ;; *) return 1 ;; esac
  RN=$1; NM=$(printf %s "$2" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'); case $NM in *'|'*) die "the name '$NM' holds a |" ;; esac
  TK=$(dtoken "$NM"); [ -n "$TK" ] || die "the name '$2' gives no token"; }
case $CMD in up|loop) [ ! -f "${1:-}" ] || ! conv "$1" || die "the job note says agents: conversation: the conversation runs the passes, one at a time, and there is no loop to start (dm.sh here sets its work folder up)" ;; esac
case $CMD in loop|down) if [ "$CMD" = loop ] || { [ -n "${1:-}" ] && ! named "$@"; }; then [ -f "${1:-}" ] || die "usage: dm.sh $CMD <job note>"; W=$(workof "$1"); [ -d "$W" ] || die "no work folder '$W'"; W=$(cd "$W" && pwd -P); N=$W/dm-note.txt; fi ;; esac
if [ "$CMD" = loop ]; then v=$(invid "$W"); [ -z "$v" ] || die "the work folder is in $v, a folder of ViD's records"; m=$(oldkeys "$1") || die "$m"
  [ "$1" -ef "$N" ] || cp "$1" "$N"; DM_WORK=$W; export DM_WORK; fi
key() { sed -n "s/^$1: *//p" "$N" 2>/dev/null | head -n 1; }
mdl() { m=$(key model | sed 's/[[:space:]]*$//'); echo "${m:-$MODEL0}"; }   # the job note's model:, else the default (R4)
now() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
# alive <agent folder>: its pid lives and is the process that start recorded, never another that took the number
# rsays is|fresh <args…> (P9-3): run.sh's answer, 0 or 1 (gone); any other end is run.sh unable to say, read as alive, RU set, and said once
rsays() { RU=''; _ry=0; sh "$ROOT/devagent/test-manager/run.sh" "$@" || _ry=$?; [ "$_ry" -gt 1 ] || return "$_ry"; RU=1
  [ -n "${RSD:-}" ] || { RSD=1; echo "dm.sh: run.sh $1 could not run (exit $_ry), so whether a process is gone is not known: each is taken as alive" >&2; }; }
alive() { p=$(cat "$1/pid" 2>/dev/null) || return 1; rsays is "$p" "$1/lstart"; }   # run.sh's stamp, the same on macOS, Linux, WSL and Git Bash (v0.26.10.25.2.1)
agents() { ls -d "$W"/agents/*/ 2>/dev/null | sed 's|/$||; s|.*/||' || true; }   # the ids (low-1, R6): a caller builds "$W/agents/$i", so a space in the work folder's path stays whole
# runs <agent folder>: alive, by its pid; a conversation's agent (0.26.11.1.3, R5), until its done/
runs() { if [ -f "$1/mode" ]; then [ ! -d "$1/done" ]; else alive "$1"; fi; }
# cdone <agent folder> <seconds>: a conversation's agent written up once, as ended writes one up: done/, its line in agents.txt, the note's model, `-` for turns
cdone() { mkdir "$1/done" 2>/dev/null || return 1; [ -f "$1/handback" ] && grep -q '[^[:space:]]' "$1/handback" || : > "$1/handback"
  printf '%s\t%s\t%s\t%s\t-\n' "$(cat "$1/role")" "$(cat "$1/ticket")" "$(amdl "$1")" "$2" >> "$W/agents.txt"; }
# amdl <agent folder> (PD §3): the model its start fixed, kept in its folder, so a manifest changed since never stops it; an older folder's, the note's
amdl() { cat "$1/model" 2>/dev/null || mdl; }
# --- a model that cannot, or will not, do its job: the next one of three takes it over ---
# order, after <model>: the models a job may run on, the default first, then the tool's two backups, a name once; and the one that follows a model, nothing after the last
order() { printf '%s\n' "$(mdl)" "$BACKUP1" "$BACKUP2" | awk 'NF && !s[$0]++'; }
after() { order | awk -v m="$1" '{ a[NR] = $0 } $0 == m { k = NR } END { if (!k) print a[1]; else if (k < NR) print a[k + 1] }'; }
# rowed <role>: the roles that answer row by row. Any other has one job, done or left whole
rowed() { case $1 in test-author|builder|fixer|grader|stage-grader|second-reviewer) ;; *) return 1 ;; esac; }
# rowsof <job note>: its first rows: line's ids, one a line, nothing for `none`; exit 1 when the note has no such line, or one that holds anything else
rowsof() { awk '{ sub(/\r$/, "") } /^rows:/ { sub(/^rows:[ \t]*/, ""); gsub(/,/, " "); f = 1; n = split($0, w, /[ \t]+/); for (i = 1; i <= n; i++) if (w[i] != "") { if (w[i] !~ /^[A-Z][A-Za-z]*-[0-9A-Za-z-]+$/) { if (w[i] == "none") z = 1; else b = 1 } else { if (!(w[i] in s)) o[++k] = w[i]; s[w[i]] = 1 } } exit }
    END { if (!f || b || (z && k) || (!z && !k)) exit 1; for (i = 1; i <= k; i++) print o[i] }' "$1"; }
# rbrief <agent folder>: how a helper ends its final message, its rows in one of two lines, or one line for a whole job not done, at its own job note's end
rbrief() { [ -f "$1/rows" ] || return 0; [ -s "$1/rows" ] || { printf '\nIf you declined this job, or left it or a part of it out, end your final message with the line `not done: <why, in a few words>`. A job you did whose outcome is bad is done, and gets no such line.\n'; rwords; } >> "$1/note"; [ -s "$1/rows" ] || return 0; { printf '\nEnd your final message with these lines, for the rows %s, each row in one of them:\n' "$(paste -sd ' ' - < "$1/rows")"
    echo '  did: <the ids you did, a space between, or none>'; echo '  not done: <id> | <why, in a few words>   (a line for each row you declined, left out or did in part; no such line when there is none)'
    rwords; } >> "$1/note"; }
rwords() { echo 'Begin the why with question, refuses:, dispute:, red (its test still fails) or waits (on something else) where that is the cause, and with none of these words where you will not or cannot do it.'; }
# rleft <agent folder> <why the whole job failed>: each row its job note asked that the hand-back does not say it did, `<row> | <why>`; an empty hand-back leaves out every row
rleft() { awk -v RF="$1/rows" -v E="$2" 'BEGIN { while ((getline l < RF) > 0) { o[++n] = l; A[l] = 1 } }
      { gsub(/[`*\r]/, ""); sub(/^[ \t>-]*/, "") } /[^ \t]/ { any = 1 } tolower($0) ~ /^did:/ { sub(/^[^:]*:/, ""); k = split($0, w, /[ ,;\t]+/); for (i = 1; i <= k; i++) { sub(/\.$/, "", w[i]); D[w[i]] = 1 } h = 1; next }
      tolower($0) ~ /^not done:/ { sub(/^[^:]*:[ \t]*/, ""); y = $0; if (index(y, "|")) sub(/^[^|]*[|][ \t]*/, "", y); else y = ""; x = $0; sub(/[|].*/, "", x); k = split(x, w, /[ ,;\t]+/); for (i = 1; i <= k; i++) if (w[i] in A) { N[w[i]] = 1; Y[w[i]] = y } }
      END { for (i = 1; i <= n; i++) { r = o[i]; if (r in N) print r " | " (Y[r] == "" ? "no reason given" : Y[r]); else if (!(r in D)) print r " | " (E != "" ? E : h ? "its did: and not done: lines do not name it" : any ? "the hand-back has no did: line" : "the hand-back is empty") } }' "$1/handback"; }
# undone <agent folder>: why a job without rows was not done, by its hand-back's last `not done:` line; nothing without one
undone() { awk '{ gsub(/[`*\r]/, ""); sub(/^[ \t>-]*/, "") } tolower($0) ~ /^not done:/ { sub(/^[^:]*:[ \t]*/, ""); sub(/[ \t]+$/, ""); y = $0; f = 1 } END { if (f && tolower(y) !~ /^none\.?$/) print (y == "" ? "no reason given" : y) }' "$1/handback" | tr '\t|' '  ' | cut -c1-300; }
# ownr: of `<row> | <why>` lines on stdin, the rows whose why goes its own route, to no other model
ownr() { awk '{ r = $0; sub(/^[^|]*[|] */, "", r); r = tolower(r) } r ~ /^(question|refuses:|dispute:|red|waits)([^a-z-]|$)/ && r !~ /^red team/ { sub(/ [|].*/, ""); print }'; }
# why <agent folder>: KC, how its work came to an end: stopped (at a limit, for silence, by the user, or with its conversation), waits (the whole account's
# limit, no network, an overload, signed out), model (all else that ended it early), or nothing when it handed back; KW, the tool's own words
why() { KC=''; if [ -f "$1/words" ]; then KW=$(cat "$1/words"); elif [ -s "$1/handback" ] || [ -f "$1/mode" ]; then KW=''; else KW=$(h_words "$1" | tr '\t\r\n|' '    ' | cut -c1-300); fi
  if [ -z "$KW" ] && [ -s "$1/handback" ]; then return 0; fi
  case $KW in "the user's stop"*) KW=stopped ;; esac; if [ "$KW" = stopped ] || [ -f "$1/stopped" ] || [ -f "$1/time-limit" ] || h_turned "$1"; then KC=stopped; KW=stopped; elif [ -n "$KW" ] && h_waits "$KW"; then KC=waits; else KC=model; KW=${KW:-ended with no text}; fi; }
# once <text> [day]: a line in dm-report.txt, and the word to tell the user, once; with day, once a day
once() { ! grep -F " $1" "$W/dm-report.txt" 2>/dev/null | grep -q "^${2:+$(date -u +%Y-%m-%d)}" || return 0; echo "$(now) $1" >> "$W/dm-report.txt"; echo "tell your user: $1"; }
# trec <n> <line>: a line of the ticket's record, on a line of its own
trec() { case $1 in ''|*[!0-9]*) return 0 ;; esac; mkdir -p "$W/tickets"; [ -z "$(tail -c 1 "$W/tickets/$1.txt" 2>/dev/null)" ] || echo >> "$W/tickets/$1.txt"; printf '%s\n' "$2" >> "$W/tickets/$1.txt"; }
# led <agent folder>: once an agent, at done, take or stop: what it left, who takes that over, and the record's line of the model that did what. A job
# begun before this has no `rows` file and is read as it was: nothing is said
led() { [ -f "$1/rows" ] && mkdir "$1/led" 2>/dev/null || return 0; g_=${1##*/}; g_r=${g_%-*}; g_m=$(amdl "$1"); g_n=$(cat "$1/ticket"); why "$1"; g_l=''; g_o=''; g_w='the whole job'
  g_t='a question, a refuses:, a dispute:, a red test or a wait goes on as the dev manager file says of it, to no other model'
  if [ -s "$1/rows" ]; then g_l=$(rleft "$1" "$([ -z "$KC" ] || echo "$KW")"); g_a=$(printf '%s\n' "$g_l" | sed 's/ |.*//')
    trec "$g_n" "model: $g_ $g_m | did: $(printf '%s\n' "$g_a" | awk 'NR == FNR { L[$0] = 1; next } !($0 in L)' - "$1/rows" | paste -sd ' ' - | grep . || echo none) | left: $(printf '%s\n' "$g_a" | paste -sd ' ' - | grep . || echo none)"
    [ -n "$g_l" ] || { echo "rows: all $(wc -l < "$1/rows" | tr -d ' ') done, by its own word"; return 0; }
    printf '%s\n' "$g_l" | sed 's/^/left out: /'
    g_o=$(printf '%s\n' "$g_l" | ownr)
    g_w=$(printf '%s\n' "$g_a" | awk -v O="$(printf '%s' "$g_o" | tr '\n' ' ')" 'BEGIN { n = split(O, o, " "); for (i = 1; i <= n; i++) S[o[i]] = 1 } !($0 in S)' | paste -sd ' ' -); g_o=$(printf '%s' "$g_o" | paste -sd ' ' -)
    [ -z "$g_o" ] || echo "own route: $g_o: $g_t"
    [ -n "$g_w" ] || return 0
  else [ -n "$KC" ] || { KW=$(undone "$1"); [ -z "$KW" ] || KC=model; g_o=$(printf 'x | %s\n' "$KW" | ownr); }
    trec "$g_n" "model: $g_ $g_m | $([ -n "$KC" ] && echo "failed: $KW" || echo ended)"; [ -n "$KC" ] || return 0; [ -z "$g_o" ] || { echo "own route: $g_w: $KW: $g_t"; return 0; }; fi
  [ "$g_r" != test-reader ] || { echo "next: the ticket goes on without its early reader: $KW"; return 0; }
  g_y=${KW:-$(printf '%s\n' "$g_l" | awk -v w="${g_w%% *}" '$1 == w { sub(/^[^|]*[|] */, ""); print; exit }')}; g_c=$(sq "$(cat "$1/clone")"); g_j="a job note as the first one's"; [ -z "$g_l" ] || g_j="$g_j, its rows: line naming these alone"
  case $g_r in deployer) g_j="$g_j, which has it read first what the record says was done, so that nothing is deployed twice" ;; grader|stage-grader|second-reviewer) g_j="$g_j; but a grade or a sort is made whole again, every row of it, in a fresh blind copy, and the partial one is not used" ;; esac
  case $KC in stopped) echo "stopped: $g_w: by the rule of a stopped agent, on $g_m; no other model"; return 0 ;;
    waits) once "$g_m waits, for the whole account or service: $KW" day; echo "next: $g_w again on $g_m, no sooner than $(isot $(($(date +%s) + 300))): $g_j, then dm.sh start $g_r <job note> $g_c $g_m"; return 0 ;; esac
  g_x=$(after "$g_m")
  # a test author's pass beside the builder is settled from the newest hand-back alone: what one left stays an open doubt, and one that failed whole has one more
  if [ "$g_r" = test-author ] && grep -q '^beside:' "$1/note" && { [ -s "$1/handback" ] || [ "$g_m" != "$(mdl)" ]; }; then echo "next: nobody: $g_w stay open doubts, as dm.sh doubts says them"; return 0; fi
  if [ -n "$g_x" ]; then printf '%s\n%s\n%s\n%s\n' "$g_x" "$([ "$g_w" = 'the whole job' ] || echo "$g_w")" "$g_y" "$(nobk "$1")" > "$1/owed"
    echo "owed until it starts, or until the record says why none does, \`no backup for $g_: <why>\`: no other helper of this ticket starts before"; echo "next: $g_w to one fresh $g_r on $g_x: $g_j, then dm.sh start $g_r <job note> $g_c $g_x"; return 0; fi
  echo "$(allof) left: $g_w"; echo "$(now) $(allof) left $g_w of #$g_n, the last $g_ on $g_m: $g_y" >> "$W/dm-report.txt"
  echo "tell your user now, each row and its reason. It stays open: no report, comment or record says it is done, and no other $g_r is sent for it. Go on with the rest, then leave the ticket as the dev manager file says (A stopped agent)"; }
# owed, in an agent's folder (four lines: the backup, the rows or nothing for a whole job, why, and how many `no backup for` lines its record held then): a hand-over led printed, till start gives it to
# that backup. nobk <agent folder>: those lines now, in the ticket's record, or in dm-report.txt for a job on no ticket. isowed <agent folder>: not started, not answered since, its ticket not merged
nobk() { n_t=$(cat "$1/ticket"); case $n_t in ''|*[!0-9]*) n_f=$W/dm-report.txt ;; *) n_f=$W/tickets/$n_t.txt ;; esac; grep -cE "(^| )no backup for ${1##*/}: *[^ ]" "$n_f" 2>/dev/null || [ -f "$n_f" ] || echo 0; }
isowed() { [ -f "$1/owed" ] && ! grep -qE '^merged( already)? [0-9a-f]{40}' "$W/tickets/$(cat "$1/ticket").txt" 2>/dev/null && [ "$(nobk "$1")" -le "$(sed -n 4p "$1/owed")" ]; }
# owes [<n>]: every hand-over still owed, or ticket n's, a line each
owes() { for i in $(agents); do a=$W/agents/$i; isowed "$a" && { [ -z "${1:-}" ] || [ "$(cat "$a/ticket")" = "$1" ]; } || continue; g_w=$(sed -n 2p "$a/owed"); g_n=$(cat "$a/ticket"); case $g_n in *[!0-9]*) g_f=dm-report.txt ;; *) g_f=tickets/$g_n.txt ;; esac
    echo "owed $i ticket $g_n: ${g_w:-the whole job} to one fresh ${i%-*} on $(sed -n 1p "$a/owed"), not started; start it, or write in $g_f why not: \`no backup for $i: <why>\`"; done; }
# owing <n> <role> <model> <job note>: the first of ticket n's hand-overs that this start takes: the same role, the backup it named, every row of it
owing() { for i in $(agents); do a=$W/agents/$i; [ "${i%-*}" = "$2" ] && isowed "$a" && [ "$(cat "$a/ticket")" = "$1" ] && [ "$(sed -n 1p "$a/owed")" = "$3" ] || continue
    g_w=$(sed -n 2p "$a/owed"); g_l=$([ -z "$g_w" ] || rowsof "$4"); for r in $g_w; do printf '%s\n' "$g_l" | grep -qxF -e "$r" || continue 2; done; echo "$i"; return 0; done; }
allof() { case $(order | wc -l | tr -d ' ') in 3) echo 'all three models' ;; 2) echo 'both models' ;; *) echo 'the one model' ;; esac; }
# ended <agent folder>: an agent gone is written up once: its hand-back kept, its line in agents.txt. A killed agent, or one past its turns, leaves no hand-back
ended() { [ ! -d "$1/done" ] || return 0; [ -f "$1/pid" ] || return 1; alive "$1" && return 1; mkdir "$1/done" 2>/dev/null || return 0
  h_end "$1"
  printf '%s\t%s\t%s\t%s\t%s%s\n' "$(cat "$1/role")" "$(cat "$1/ticket")" "$(modelof "$1")" "$s" "$u" "$([ ! -f "$1/time-limit" ] || printf '\ttime-limit')" >> "$W/agents.txt"; }
stop_() { a=$1; [ ! -f "$a/mode" ] || { [ -d "$a/done" ] || { : > "$a/handback"; : > "$a/stopped"; cdone "$a" $(($(date +%s) - $(cat "$a/start"))) || true; }; return 0; }; alive "$a" || { ended "$a" || true; return 0; }; [ -z "$RU" ] || return 0; p=$(cat "$a/pid"); ! kill -s TERM "$p" 2>/dev/null || : > "$a/stopped"; n=0   # stopped: ended while alive, never a model's own failure
  while alive "$a" && [ "$n" -lt 5 ]; do sleep 1; n=$((n + 1)); done; alive "$a" && [ -z "$RU" ] && kill -s KILL "$p" 2>/dev/null || true; sleep 1; ended "$a" || true; }
# model <agent folder>: a first message showing another model than the note's stops that agent
model() { m=$(modelof "$1"); [ -z "$m" ] || [ "$m" = "$(amdl "$1")" ] && return 0; echo "$m" > "$1/refused"; stop_ "$1"; return 1; }
# --- what keeps test files from running side by side, or several environments from being used, looked at again (AUTO-START R1) ---
# Two features, FS and FE. In the work folder, a line a feature, tab between: `speed`, <feature> <on|off|due|stuck> <why> <who says so: run (run.sh, R2), record or asked>;
# `speed.kept`, <feature> <key> <commit>: the reason a setup pass left in the record, kept at its hand-back, by this script alone; `speed.tries`, <feature> <number> <day> <checksum of
# run: and max-environments:> <why>: the setup passes for it since it last ran, three at most, by this script alone. None goes to the notes: they are this computer's
FS='side by side'; FE='several environments'; ST=3
rk() { tr -d '\r' < "$W/dev-setup.txt" | sed -n "s/^$1:[[:space:]]*//p" | head -n 1 | sed 's/[[:space:]]*$//'; }
sget() { awk -F'\t' -v f="$2" -v c="$3" '$1 == f { print $c; exit }' "$W/$1" 2>/dev/null || true; }
# sput <file> <feature> [<column>…]: its line put in place of the one there, or taken out
sput() { s_f=$W/$1; shift; touch "$s_f"; { awk -F'\t' -v f="$1" '$1 != f' "$s_f"; [ $# = 1 ] || (IFS=$TAB; printf '%s\n' "$*"); } > "$s_f.$$" && mv -f "$s_f.$$" "$s_f"; }
# sline <feature>: the record's line it stands on; sreason <that line>: its words after `none —`
sline() { if [ "$1" = "$FE" ]; then echo "environments-held: $(rk environments-held)"; elif [ "$(rk split)" = files ]; then echo "together: $(rk together)"; else echo "split: $(rk split)"; fi; }
sreason() { printf '%s\n' "$1" | sed -E 's/^[a-z-]+: *//; s/^none *(—|-+|:)? *//'; }
sck() { printf '%s\n' "$(rk run)" "$(rk max-environments)" | cksum | tr ' ' -; }
# sfiles <line>: the files a `needs` names; sblob <commit> <file>: its content there, or absent
sfiles() { case $(sreason "$1") in 'needs '*) sreason "$1" | sed 's/^needs //' | tr ' ,;`"' '\n\n\n\n\n' | sed -e 's|^\./||' -e 's/[.:]$//' | grep . || true ;; esac; }
sblob() { git -C "$W/clones/dm" rev-parse -q --verify "$1:$2" 2>/dev/null || echo absent; }
skey() { k_l=$(sline "$1"); { printf '%s\n' "$k_l"; sck; sfiles "$k_l" | while IFS= read -r k_f; do echo "$k_f $(sblob "$2" "$k_f")"; done; } | cksum | tr ' ' -; }
# smain: SM, main as last fetched, at most every five minutes; a fetch that fails changes nothing. SH: the product runs there: reports of a
# close, or head reports of two pull requests, are on GitHub. The first pull request's alone may be the skeleton's, made before there was a product, and no report says which it was
smain() { m_c=$W/clones/dm; SM=''; SH=''; [ -d "$m_c/.git" ] || return 0; m_t=$(cat "$W/.speed-at" 2>/dev/null || echo 0)
  if [ $(($(date +%s) - ${m_t:-0})) -ge "${DM_SPEED_TICK:-300}" ]; then date +%s > "$W/.speed-at"; git -C "$m_c" fetch -q origin +refs/heads/main:refs/remotes/origin/main > /dev/null 2>&1 || true
    [ -f "$W/.speed-head" ] || ! git -C "$m_c" ls-remote --heads origin 'refs/heads/vid-results/pr-*' 'refs/heads/vid-results/req-*' 2>/dev/null | sed -n 's|.*refs/heads/vid-results/\([a-z]*\)-\([0-9]*\)-.*|\1 \2|p' | sort -u | awk '$1 == "req" { n = 2 } { n++ } END { exit n < 2 }' || : > "$W/.speed-head"; fi
  SM=$(git -C "$m_c" rev-parse -q --verify refs/remotes/origin/main 2>/dev/null) || SM=''; [ ! -f "$W/.speed-head" ] || SH=1; }
# sjudge <feature>: SJ, what its record line says: ok (set, or nothing to judge), off with a true reason, due, or keep, as main cannot be read; SY, why. A true reason is one whose first
# word is needs, cap or memory, as a setup pass left it (its key); too little memory for one more environment is judged by the runs alone (run.sh). SC: the feature has all that max-environments: lets it have, so what a run showed before that calls for nothing
sjudge() { SJ=ok; SC=''; j_l=$(sline "$1"); j_v=${j_l#*:}; j_v=${j_v# }; SY=$(sreason "$j_l")
  if [ "$1" = "$FE" ]; then j_e=$(rk environments); j_m=$(rk max-environments); case $j_e in ''|*[!0-9]*) j_e=1 ;; esac; case $j_m in ''|*[!0-9]*) j_m=3 ;; esac; [ "$j_e" -le "$j_m" ] || j_e=$j_m   # the smaller of the two, as run.sh takes it
    [ "$j_e" -lt 3 ] && [ "$j_e" -lt "$j_m" ] || { SC=1; [ "$j_e" != 1 ] || { SJ=off; SY=cap; }; return 0; }; [ -n "$j_v" ] || return 0; case $SY in memory|memory[!a-z]*) [ "$j_e" != 1 ] || SJ=off; return 0 ;; esac
  else case $j_l in 'together: none'*'its own tool runs '[0-9]*) return 0 ;; 'together: '[2-5]|'together: '[2-5][!0-9]*) [ -z "$(rk shares)" ] || return 0; SY='the record has a number of rows and no shares: line' ;; esac
    [ -n "$j_v" ] || { [ -z "$SH" ] || { SJ=due; SY="the record has no ${j_l%%:*}: line"; }; return 0; }; fi
  case $SY in 'needs '?*|cap|cap[!a-z]*|memory|memory[!a-z]*) ;; *) SJ=due; case $SY in failed*|'the record has'*) ;; *) SY="the record says $j_l" ;; esac; return 0 ;; esac
  [ -n "$SM" ] || { SJ=keep; return 0; }; j_k=$(sget speed.kept "$1" 2); if [ "$j_k" = "$(skey "$1" "$SM")" ]; then { [ "$1" = "$FE" ] && [ "$j_e" != 1 ]; } || SJ=off; return 0; fi
  SJ=due; j_c=$(sget speed.kept "$1" 3); [ -n "$j_c" ] || { SY="its reason was not looked at yet: $SY"; return 0; }
  j_x=$(sfiles "$j_l" | while IFS= read -r j_f; do [ "$(sblob "$j_c" "$j_f")" = "$(sblob "$SM" "$j_f")" ] || { echo "$j_f"; break; }; done); if [ -n "$j_x" ]; then SY="$j_x changed again after the last try"; else SY="the record's line, run: or max-environments: changed after the last try"; fi; }
# snamed <agent folder> <feature>: this setup pass is for it. speed, in its folder: main's commit then, then a feature a line
snamed() { grep -qxF "$2" "$1/speed" 2>/dev/null; }
# ssettle [all]: each setup pass that has ended counted once, when what it left was read (led) and no backup is still to come: three models are one try. No try: a closed conversation,
# the loop's own stop (notry), the user's stop, an account or service that was out. all, before a new pass starts: also one whose hand-back nobody took
ssettle() { for i in $(agents); do a=$W/agents/$i; [ -f "$a/speed" ] && [ ! -d "$a/speed.done" ] && ! runs "$a" || continue; ended "$a" || true
    [ -d "$a/led" ] || [ -f "$a/notry" ] || { [ -n "${1:-}" ] && led "$a" > /dev/null; } || continue
    [ -f "$a/notry" ] || ! isowed "$a" || continue
    mkdir "$a/speed.done" 2>/dev/null || continue; why "$a"; case $KC:$(cat "$a/words" 2>/dev/null) in waits:*|*":the user's stop"*) continue ;; esac; [ ! -f "$a/notry" ] || continue
    t_u=$(undone "$a"); t_b=''; if [ -n "$KC$t_u" ]; then t_b='the setup did not finish'; if [ -f "$a/time-limit" ]; then t_b="$t_b: it used up its time"; elif h_turned "$a"; then t_b="$t_b: it used up its turns"
      elif [ -f "$a/stopped" ] && [ ! -f "$a/refused" ]; then t_b="$t_b: it went silent"; elif [ "$KC" != stopped ] && [ -z "$(after "$(amdl "$a")")" ]; then t_b="$t_b: it failed on every model"; fi; fi
    t_c=$(sed -n 1p "$a/speed"); [ "$t_c" != - ] || t_c=${SM:--}
    for f in "$FS" "$FE"; do snamed "$a" "$f" || continue; t_n=$(sget speed.tries "$f" 2); t_w=$t_b
      if [ -z "$t_b" ]; then sput speed.kept "$f" "$(skey "$f" "$t_c")" "$t_c"; [ "$(sget speed "$f" 4)" = record ] || [ "$(sget speed "$f" 2)" = on ] || sput speed "$f"
        [ ! -f "$W/speed.runs" ] || { grep -v "^$f$TAB" "$W/speed.runs" > "$W/speed.runs.$$" || true; mv -f "$W/speed.runs.$$" "$W/speed.runs"; }
        sjudge "$f"; [ "$SJ" != due ] || t_w=$SY; case $t_w in 'the record has no'*) t_w='the setup ended without an answer' ;; esac; fi
      sput speed.tries "$f" $((${t_n:-0} + 1)) "$(date -u +%Y-%m-%d)" "$(sck)" "$(printf %s "$t_w" | tr '\t\r\n' '   ')"; done; done; }
# sended <agent folder>: at done, take and stop, so that what a run shows from then on is not taken for what the pass has seen
sended() { [ ! -f "$1/speed" ] || [ -d "$1/speed.done" ] || { smain; ssettle; }; }
# sproved <feature>: another work folder that shares this computer's places (run.sh's .asked), of the same repository, where it is on
sproved() { p_r=$(rk repo); for p_f in "${DEVAGENT_ENVIRONMENTS:-${HOME:-/tmp}/.devagent/environments}"/.asked/*; do [ -f "$p_f" ] || continue; p_w=$(cat "$p_f"); [ "$p_w" != "$W" ] && [ -f "$p_w/dev-setup.txt" ] || continue
    [ "$(tr -d '\r' < "$p_w/dev-setup.txt" | sed -n 's/^repo:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]]*$//')" = "$p_r" ] && awk -F'\t' -v f="$1" '$1 == f && $2 == "on" { x = 1 } END { exit !x }' "$p_w/speed" 2>/dev/null || continue; echo "$p_w"; return 0; done; }
# speeds [all]: `speed` made anew, and `setup <feature> [(try <n> of 3)] — <why> [· proved in <folder>]` for each feature that is due, no setup pass for it at work. After the third
# try, still due: stuck, no line, and dm-report.txt says it once. Back to no tries: a run shows it on (run.sh) with nothing due, nor half due (speed.runs: what a second such run would make due), run: or max-environments: changed, or a person asks (speed-again)
speeds() { [ -f "$W/dev-setup.txt" ] || return 0; W=$(cd "$W" && pwd -P); smain; ssettle "${1:-}"
  for f in "$FS" "$FE"; do s_x=''; for i in $(agents); do a=$W/agents/$i; [ ! -d "$a/speed.done" ] && snamed "$a" "$f" || continue; s_x=${s_x:-left}; ! runs "$a" || s_x=works; done; [ "$s_x" != works ] || continue
    s_o=$(sget speed "$f" 2); s_b=$(sget speed "$f" 4); s_n=$(sget speed.tries "$f" 2); s_n=${s_n:-0}; s_y=$(sget speed.tries "$f" 5); sjudge "$f"
    # run: or the cap changed: from one again; not while a pass that may have changed them itself is not counted yet
    if [ -z "$s_x" ] && [ "$s_n" -gt 0 ] && [ "$(sget speed.tries "$f" 4)" != "$(sck)" ]; then s_n=0; sput speed.tries "$f"; fi
    case $f:$SJ:$SC:$s_b:$s_o in "$FS:off::run:"*|"$FE:"*:1:run:due|"$FE:"*:1:run:stuck) s_b='' ;; esac
    case $SJ:$s_b:$s_o in due:*) s_b=record ;; *:run:due|*:run:stuck|*:asked:*|keep:record:due|keep:record:stuck) SY=$(sget speed "$f" 3) ;; keep:*) continue ;; off:*) sput speed "$f" off "$SY" record; continue ;;
      *:run:on) [ "$s_n" = 0 ] || grep -qE "^$f$TAB(not|free)\$" "$W/speed.runs" 2>/dev/null || sput speed.tries "$f"; continue ;; *:run:*) continue ;; *) sput speed "$f"; continue ;; esac
    case $s_n:$s_y in 0:*) ;; *:'the setup did not finish'*) SY=$s_y ;; *:'the setup ended'*) [ "$s_b" != record ] || SY=$s_y ;; esac
    if [ "$s_n" -ge "$ST" ]; then sput speed "$f" stuck "$SY" "$s_b"; once "$f: no more setup passes after $s_n tries, the last on $(sget speed.tries "$f" 3): $SY" > /dev/null; continue; fi
    sput speed "$f" due "$SY" "$s_b"; s_p=$(sproved "$f"); s_t=''; [ "$s_n" = 0 ] || s_t=" (try $((s_n + 1)) of $ST)"; echo "setup $f$s_t — $SY${s_p:+ · proved in $s_p}"; done; }
cmd_again() { case ${1:-} in "$FS"|"$FE") ;; *) die "usage: dm.sh speed-again \"$FS\"|\"$FE\"" ;; esac; [ -f "$W/dev-setup.txt" ] || die "no dev setup record in $W"; sput speed.tries "$1"; sput speed.kept "$1"; sput speed "$1" due 'a person asked for it again' asked; echo "$1: a setup pass is due, its tries counted from one again"; }
# overtime <agent folder> (R3): alive past the note's agent-time-limit:, it is stopped by its recorded pid, and its line in agents.txt marked time-limit
overtime() { l=$(cat "$1/limit" 2>/dev/null || key agent-time-limit); case $l in ''|*[!0-9]*) return 1 ;; esac; [ ! -d "$1/done" ] && alive "$1" && [ $(($(date +%s) - $(cat "$1/start"))) -ge "$l" ] || return 1; : > "$1/time-limit"; stop_ "$1"; }
# limit <key>: the note's whole number, or a refusal naming the key
limit() { v=$(key "$1"); case $v in ''|*[!0-9]*) die "the job note has no $1: as a whole number" ;; esac; echo "$v"; }
folder() { [ -d "$W/agents/${1:-}" ] || die "no agent '${1:-}'"; echo "$W/agents/$1"; }
# silence <agent folder>: seconds since `wait` or `list` last saw the log grow
silence() { z=$(wc -c < "$1/log"); t=$(date +%s); [ "$(sed -n 1p "$1/seen" 2>/dev/null)" = "$z" ] || printf '%s\n%s\n' "$z" "$t" > "$1/seen"; echo $((t - $(sed -n 2p "$1/seen"))); }
# unread <n> <job note> (PT-20): the `RM:` answers on ticket <n> and its open pull request that no `DM: taken` names (ens) and whose first line the job
# note does not quote, a line each; exit 1 when they could not be read
unread() { R=$(key repo); [ -n "$R" ] || return 0
  u_p=$(gh pr list -R "$R" --state open --limit 200 --json number,body --jq '.[] | [.number, (.body | split("\n") | .[0])] | @tsv' 2>/dev/null) && u_a=$(enw "$1" 2>/dev/null) || return 1
  u_p=$(printf '%s\n' "$u_p" | awk -F'\t' -v n="$1" '$2 ~ ("^ticket: #" n "([^0-9]|$)") { print $1; exit }'); u_b=''; [ -z "$u_p" ] || u_b=$(enw "$u_p" 2>/dev/null) || return 1
  printf '%s\n%s\n' "$u_a" "$u_b" | ens | sed -n "s/^U$TAB\(RM: .*\)/\1/p" | while IFS= read -r u_l; do tr '\t' ' ' < "$2" | grep -qF -e "$u_l" || printf '%s\n' "$u_l"; done; }
# 0.26.10.28.8 (R1): a grader's own copy of its job note names the plugin folder, which its frozen role file names by the folder the dev side was in
# become <command…>: the command becomes the agent, in a session of its own, its pid and start stamp recorded
become() { own nohup sh -c 'sh "$2" stamp $$ > "$1/lstart"; echo $$ > "$1/pid"; shift 2; exec "$@"' sh "$A" "$ROOT/devagent/test-manager/run.sh" "$@"; }
cmd_start() { [ $# -eq 3 ] || [ $# -eq 4 ] || die 'usage: dm.sh start <role> <job note> <clone> [<model>]'; R=$1; [ -f "$2" ] || die "no job note at $2"; [ -d "$3" ] || die "no clone at $3"; C=$(cd "$3" && pwd -P); T=edit
  case $R in dev-manager) L=DM ;; setup) L=TM; F=$ROOT/devagent/test-manager/setup.md ;; test-author) L=TA ;; test-analyst) L=AN; T=no-edit ;; builder) L=BU ;; deployer) L=DP ;; fixer) L=FX ;; grader) L=GR ;; stage-grader) L=GR; T=no-edit ;; second-reviewer) L=SR; T=no-edit ;; test-reader) L=TR; T=no-edit ;; *) die "no role $R" ;; esac
  F=${F:-$ROOT/devagent/agents/$R.md}; [ -f "$F" ] || die "no role file $F"; for i in $(agents); do a=$W/agents/$i; [ "$(cat "$a/clone")" != "$C" ] || ! runs "$a" || die "the clone $C holds a live agent, ${a##*/}"; done
  [ "$R" != test-reader ] || { _rt=$(sed -n 's/^ticket: *#*//p' "$2" | head -n 1); [ -z "$(aof "${_rt:--}" TR)" ] || die "ticket #$_rt has had its early reader, one a ticket"
    sed -n '/^- T5 /p;s/^- kind: task$/task/p' "$W/tickets/${_rt:--}-plain.md" 2>/dev/null | awk '{ if ($0 == "task") t = 1; else f = 1 } END { exit !(f && !t) }' || die "ticket #$_rt asks no grade by two readers (T5 in $W/tickets/$_rt-plain.md), so nobody would answer its doubts: no early reader"; }
  # PT-20: an answer of ViD's that came meanwhile is read before one who writes is briefed
  _uw=''; case $R in test-author|builder|fixer) _an=$(sed -n 's/^ticket: *#*//p' "$2" | head -n 1); case $_an in ''|*[!0-9]*) ;; *)
      _un=$(unread "$_an" "$2") || { _un=''; _uw="#$_an's comments could not be read, so an answer of ViD's there may be missing from this job note"; }
      [ -z "$_un" ] || die "no $R started: ViD has answered on #$_an or its pull request, and this job note does not hold it: $_un. Read that comment whole; where this job needs it, quote it in the job note word for word, its first line too; else give it to the role that asked, or reply DM: taken. Then start again" ;; esac ;; esac
  a_l=''; if [ "$R" = setup ]; then a_l=$(speeds all) || a_l=''; fi
  m=$(oldkeys "$N") || die "$m"; TU=$(limit agent-turn-limit); limit agent-time-limit > /dev/null; MD=$(mdl)
  ! rowed "$R" || rowsof "$2" > /dev/null || die "no $R started: its job note has a line of its own, rows: <each row's id, a space between>, or rows: none, and nothing else on it, so that a row the helper leaves out is seen"
  [ $# -eq 3 ] || { order | grep -qxF -e "$4" || die "no $R started on '$4': it runs on $(order | paste -sd ',' - | sed 's/,/, then /g'), the next when one did not do its job"; MD=$4; }
  o_w=''; if [ "$R" != dev-manager ]; then o_n=$(sed -n 's/^ticket: *#*//p' "$2" | head -n 1); o_n=${o_n:--}; o_w=$(owing "$o_n" "$R" "$MD" "$2"); [ -n "$o_w" ] || { o_l=$(owes "$o_n"); [ -z "$o_l" ] || die "no $R started: a backup comes first, on the model named and with every row named
$o_l"; }; fi
  if [ "$R" = setup ] && [ -z "$o_w" ]; then for f in "$FS" "$FE"; do ! grep -qE "^[> ]*setup $f( |\$)" "$2" || printf '%s\n' "$a_l" | grep -q "^setup $f " || die "no setup started: its job note names \`setup $f\`, which is due no longer: run next again"; done; fi
  mkdir -p "$W/agents"; k=$(($(ls "$W/agents" | wc -l) + 1)); while ! mkdir "$W/agents/$R-$k" 2>/dev/null; do k=$((k + 1)); done; A=$W/agents/$R-$k; cp "$2" "$A/note"; printf '\nYour scratch files go in %s/tmp/ and nowhere else, unless your task gives you a folder of your own. Delete nothing outside the clone you work in, that folder and what your role file or this note names.\n' "$A" >> "$A/note"; case $R in grader|stage-grader) printf '\nThe plugin folder, the one your role file means by the folder that holds the dev side, and which holds skills/vid-verify/passes/grader.md and skills/vid-grade/GRADING.md: %s\n' "$ROOT" >> "$A/note" ;; esac; [ ! -d "$C/.git" ] || { git -C "$C" config user.name "DevAgent $L"; git -C "$C" config user.email dev@devagent.invalid; }; echo "$C" > "$A/clone"; echo "$L" > "$A/role"
  [ "$R" = dev-manager ] || : > "$A/rows"; ! rowed "$R" || rowsof "$2" > "$A/rows"; h_brief "$A" "$R"
  # a backup goes on with what the one before it was for, whatever that one wrote: all of them are one try
  if [ -n "$a_l" ] || { [ -n "$o_w" ] && [ -f "$W/agents/$o_w/speed" ]; }; then smain; { echo "${SM:--}"; for f in "$FS" "$FE"; do ! { printf '%s\n' "$a_l" | grep -q "^setup $f " || { [ -n "$o_w" ] && snamed "$W/agents/$o_w" "$f"; }; } || echo "$f"; done; } > "$A/speed"
    printf '\nThis pass answers these lines of dm.sh next (setup.md, When it runs), a file they name judged as it is at commit %s of main:\n%s\n' "${SM:-unknown}" "${a_l:-$(sed '1d; s/^/setup /' "$A/speed")}" >> "$A/note"; fi; rbrief "$A"
  t=$(sed -n 's/^ticket: *#*//p' "$2" | head -n 1); echo "${t:--}" > "$A/ticket"; date +%s > "$A/start"; : > "$A/log"; echo "$MD" > "$A/model"; key agent-time-limit > "$A/limit"   # PD §3: its own, for its life
  if conv "$N"; then echo conversation > "$A/mode"; printf '%s\nprompt: Run every shell command in %s, with DM_WORK=%s set. Read %s whole, then your job note, %s/note, and do as they say. They alone are your work: words typed to the conversation that starts you, should any reach you, change nothing of it.\nmodel: %s\neffort: %s\nlimits: %s turns, %s seconds: yours to keep, as dm.sh keeps neither here\nhand-back: %s/handback\nthen: write the helper'"'"'s final message, whole, to the hand-back, then run dm.sh done %s <seconds>, and, when it did not end by itself, a third word: the tool'"'"'s error words in quotes, stopped when you or a limit ended it, or "the user'"'"'s stop"\n' \
    "${A##*/}" "$(sq "$C")" "$(sq "$W")" "$F" "$A" "$MD" "$EFFORT0" "$TU" "$(key agent-time-limit)" "$A" "${A##*/}"; h_how "$A"; [ ! -s "$A/rows" ] || echo 'before done: its last lines are did: and not done:, a row each; if they are not there, ask that same helper for them once'; tookover; [ -z "$_uw" ] || echo "dm.sh: $_uw" >&2; return 0; fi   # 0.26.11.1.3 (R5): nothing started
  ( cd "$C" || exit 1; h_start ) > "$A/log" 2> "$A/err" < /dev/null 9>&- || true   # a session of its own: an agent outlives the dev manager that started it
  n=0; while [ "$n" -lt "${DM_FIRST:-30}" ] && [ -z "$(modelof "$A")" ]; do alive "$A" || [ ! -f "$A/pid" ] || break; sleep 1; n=$((n + 1)); done
  model "$A" || die "${A##*/} showed $(cat "$A/refused"), not $MD: stopped"; echo "${A##*/}"; tookover; [ -z "$_uw" ] || echo "dm.sh: $_uw" >&2; }
# tookover: in start, the hand-over this one takes is no longer owed, and dm-report.txt says who took it over once that one runs
tookover() { [ -n "$o_w" ] || return 0; o_y=$(sed -n 3p "$W/agents/$o_w/owed"); rm -f "$W/agents/$o_w/owed"; [ ! -f "$W/agents/$o_w/speed" ] || mkdir -p "$W/agents/$o_w/speed.done"; if [ -f "$A/mode" ] || [ -n "$(modelof "$A")" ] || alive "$A"; then once "$(amdl "$W/agents/$o_w") did not do its job: $o_y; $MD, a backup, takes over what it left"; fi; }
cmd_wait() { A=$(folder "${1:-}"); n=0; [ ! -f "$A/mode" ] || [ -d "$A/done" ] || { ups "$A" || true; echo running; exit 75; }   # a conversation's agent, not done (0.26.11.1.3, R5)
  while [ "$n" -lt "${DM_WAIT:-200}" ]; do model "$A" || { echo "stopped: it showed $(cat "$A/refused")"; exit 5; }; overtime "$A" || true
    if ended "$A"; then ups "$A" || true; if [ -s "$A/handback" ]; then cat "$A/handback"; exit 0; fi; echo 'ended: no hand-back'; [ ! -f "$A/time-limit" ] || echo "stopped at its time limit, $(cat "$A/limit" 2>/dev/null || key agent-time-limit) s"; exit 3; fi; ! ups "$A" || { echo running; exit 75; }
    [ "$(silence "$A")" -lt "${DM_QUIET:-1200}" ] || { echo quiet; exit 4; }; sleep 2; n=$((n + 2)); done; echo running; exit 75; }
# --- the testing strategy, part N: the early reader's doubts, beside the builder, which never waits for them ---
# ups <agent folder>: the notes a builder sent up while it works, the whole lines of `up` beside its job note, each given once
ups() { [ -s "$1/up" ] || return 1; u_k=$(cat "$1/up.n" 2>/dev/null || echo 0); u_m=$(wc -l < "$1/up" | tr -d ' '); [ "$u_m" -gt "$u_k" ] || return 1
  sed -n "$((u_k + 1)),${u_m}p" "$1/up" | sed 's/^/note: /'; echo "$u_m" > "$1/up.n"; }
# aof <n> <role label> [<pattern>]: ticket n's agents of that role, the oldest first, those alone whose job note holds a line of the pattern
aof() { for i in $(agents | sed 's/.*-\([0-9]*\)$/\1 &/' | sort -n | cut -d' ' -f2); do a=$W/agents/$i
    if { [ "$2" = '*' ] || [ "$(cat "$a/role" 2>/dev/null)" = "$2" ]; } && [ "$(cat "$a/ticket" 2>/dev/null)" = "$1" ] && { [ -z "${3:-}" ] || grep -q "$3" "$a/note"; }; then echo "$i"; fi; done; }
# agend <agent folder>: when it ended, in seconds: its log's last write, or a conversation's agent's done/
agend() { f=$1/log; [ ! -f "$1/mode" ] || f=$1/done; stat -c %Y "$f" 2>/dev/null || stat -f %m "$f"; }
# dstop <id>: a pass or a reader past the head run's limit, stopped and said, as `stop` does
dstop() { stop_ "$W/agents/$1"; led "$W/agents/$1" > /dev/null; rm -f "$W/agents/$1/owed"; : > "$W/agents/$1/taken"; echo "$(now) stopped $1: the head run waits for it no longer" >> "$W/dm-report.txt"; }
# dread: the early reader's doubts into DL, each once; a line that begins as one and has not its form is said, and left out
dread() { LC_ALL=C awk '{ gsub(/\t/, " "); sub(/\r$/, ""); sub(/^ *([-*>] +)?/, "") } !/^doubt / { next } { k = split($0, f, " [|] ") }
      k < 3 || f[1] !~ /^doubt [A-Z][A-Za-z]*-[0-9][A-Za-z0-9-]* (\[[+]?[0-9]+\]|\([0-9]+\))$/ || f[2] !~ /[^ ]/ || f[3] !~ /[^ ]/ { print "dm.sh: no doubt in its form: " $0 > "/dev/stderr"; next } !s[$0]++' "$W/agents/$RD/handback" > "$DL"; }
# dstate: DS, where ticket n's doubts stand (RD its reader, PS the test author's passes beside the builder not settled yet, PD the newest on the doubts), the
# reader's doubts in DL, each once: `doubt <row> [<n>]|(<n>) | <what> | <repair>`, a list's mark before it or not
dstate() { PS=''; for dq in $(aof "$dn" TA '^beside:'); do grep -qs "^pass	$dq\$" "$DF" || PS="$PS${PS:+ }$dq"; done; PD=$(aof "$dn" TA '^doubts:' | tail -n 1); : > "$DL"; DS=none
  if [ -n "$RD" ]; then if runs "$W/agents/$RD"; then DS=reading; return 0; fi; ended "$W/agents/$RD" || true
    dread 2>/dev/null; fi
  for dq in $PS; do ! runs "$W/agents/$dq" || { DS=judging; return 0; }; ended "$W/agents/$dq" || true; done
  if [ -f "$DF" ]; then [ -z "$PS" ] || DS=judged; elif [ -s "$DL" ] && [ -z "$PD" ]; then DS=judge; elif [ -n "$PS" ]; then DS=judged; fi; }
djudge() { dread; echo "judge $(wc -l < "$DL" | tr -d ' ')"; echo 'doubts:'; cat "$DL"; }
# dbroke: the rows whose doubt's break has had its fault run: its patch is there, and a run that ended pushed (its exit 0), whose list names that
# patch (run.sh keeps each patch's path whole there), made the row's fault after it
dbroke() { awk -F'\t' '$1 == "break" { split($2, f, " "); print f[2] }' "$DF" | while read -r dr; do p=faults/$dn/$dr.patch; [ ! -f "$W/$p" ] || find "$W/runs" -path "*/faults/$dr/cases-*" -newer "$W/$p" 2>/dev/null | while read -r df; do
    [ "$(cat "${df%/faults/*}/exit" 2>/dev/null)" = 0 ] || continue
    ! awk -F'\t' -v r="$dr" -v p="$p" '$1 == r && ("/" $2) ~ ("/" p "$") { f = 1 } END { exit !f }' "${df%/faults/*}/list" 2>/dev/null || { echo "$dr"; break; }; done; done; }
# dshow [<head>]: a settled ticket's lines, from its file: the counts; the head, when this call's merge moved it; the repaired rows, for the head report; each
# break's row and what must come true, until its fault run was made, so a later head is not asked it again; the open doubts left, for the graders' job note
dshow() { LC_ALL=C awk -F'\t' -v n="$dn" -v h="${1:-}" -v RUN=" $(dbroke | tr '\n' ' ')" '$1 == "pass" { next } $1 == "retest" { if (!($2 in S)) { S[$2] = 1; R = R " " $2 } next } { k = $2; sub(/^doubt /, "", k); r = k; sub(/ .*/, "", r) }
    $1 == "repaired" { a++ } $1 == "stands" { b++ } $1 == "break" { c++; w = $2; sub(/^[^|]*[|] wrong: */, "", w); sub(/ [|] [^|]*$/, "", w); if (!index(RUN, " " r " ")) B = B "break " r " | " w "\n" } $1 == "grade" { c++; G = G $2 "\n" }
    END { printf "settled %s: %d repaired, %d stand%s, %d open\n", n, a, b, (b == 1 ? "s" : ""), c; if (h != "") print "head " h; if (R != "") print "retested:" R; printf "%s", B; if (G != "") printf "doubts:\n%s", G }' "$DF"; }
# doubts <n> [settle <clone>]: the head of this file
cmd_doubts() { dn=${1:-}; dn=${dn#\#}; case $dn:${2:-} in *[!0-9]*:*|:*) die "$DU" ;; *:|*:settle) ;; *) die "$DU" ;; esac; DF=$W/doubts-$dn.txt
  RD=$(aof "$dn" TR | head -n 1); DL=$W/.doubts.$$; dstate; if [ -f "$DF" ] && { [ -z "${2:-}" ] || [ "$DS" = none ]; }; then rm -f "$DL"; dshow; return 0; fi   # a later pass, after a head run, is merged as the first was
  if [ -z "${2:-}" ]; then r=0; case $DS in reading) echo reading; r=75 ;; judging) echo "judging $PS"; r=75 ;; judge) djudge ;; judged) echo "judged $PS" ;; *) echo none ;; esac; rm -f "$DL"; return "$r"; fi
  [ "$DS" != none ] || { rm -f "$DL"; echo none; return 0; }   # a ticket without doubts waits for nothing
  db=$(aof "$dn" BU | tail -n 1); { [ -n "$db" ] && ! runs "$W/agents/$db"; } || { rm -f "$DL"; die "the builder of #$dn has not handed back"; }
  de=$(($(agend "$W/agents/$db") + ${DM_DOUBTS:-900})); dw=0
  while :; do case $DS in reading|judging|judge) ;; *) break ;; esac
    if [ "$(date +%s)" -ge "$de" ]; then if [ "$DS" = reading ]; then dstop "$RD"; fi; for dq in $PS; do ! runs "$W/agents/$dq" || dstop "$dq"; done; dstate; break; fi
    if [ "$DS" = judge ]; then djudge; rm -f "$DL"; return 4; fi
    [ "$dw" -lt "${DM_WAIT:-200}" ] || { rm -f "$DL"; echo running; return 75; }; sleep 1; dw=$((dw + 1)); dstate; done
  [ -s "$DL" ] || [ -n "$PS" ] || { rm -f "$DL"; echo none; return 0; }; dw=''; [ ! -f "$DF" ] || dw=1
  # each pass's commits, all the test author's, merged on the branch as the builder left it, in the clone given, then pushed once
  C=${3:-}; [ -n "$C" ] && [ -e "$C/.git" ] || { rm -f "$DL"; die "$DU"; }; H0=''; OK=''
  for dq in $PS; do da=$W/agents/$dq; [ -s "$da/handback" ] && h=$(git -C "$(cat "$da/clone")" rev-parse -q --verify HEAD 2>/dev/null) || continue
    if [ -z "$H0" ]; then { git -C "$C" fetch -q origin "+refs/heads/ticket-$dn:refs/remotes/origin/ticket-$dn" && git -C "$C" checkout -q --detach "refs/remotes/origin/ticket-$dn"; } 2>/dev/null || { rm -f "$DL"; die "the branch ticket-$dn could not be read in $C: run this again"; }; H0=$(git -C "$C" rev-parse HEAD); fi
    git -C "$C" fetch -q "$(cat "$da/clone")" HEAD 2>/dev/null || continue
    if git -C "$C" merge-base --is-ancestor "$h" HEAD; then [ -z "$(git -C "$C" log -1 --format=%H --fixed-strings --grep="pass $dq on #$dn" HEAD)" ] || OK="$OK $dq"; continue; fi   # merged before, this call cut short
    if [ -n "$(git -C "$C" log --no-merges --format='%H' "HEAD..$h" --invert-grep --grep='^Role: TA$')" ]; then echo "dm.sh: $dq's clone holds a commit that is not the test author's: nothing of it is merged" >&2; continue; fi
    if git -C "$C" -c user.name='DevAgent DM' -c user.email=dev@devagent.invalid merge -q --no-ff -m "Merge the test author's pass $dq on #$dn" -m 'Role: DM' "$h" > /dev/null 2>&1; then OK="$OK $dq"
    else git -C "$C" merge --abort 2>/dev/null || true; echo "dm.sh: $dq's commit does not merge: nothing of it is taken" >&2; fi; done
  if [ -z "$OK" ]; then h=''; else h=$(git -C "$C" rev-parse HEAD); git -C "$C" push -q origin "HEAD:refs/heads/ticket-$dn" 2>/dev/null || { rm -f "$DL"; die "the repaired tests of #$dn could not be pushed: run this again"; }; fi
  # each doubt's end, by the pass's hand-back: repaired once its commit is in, standing with its reason, else open: a row's first of a wrong product is
  # its break's, but a deploy-owed row's, which takes none, and every other the graders'
  ok=''; case " $OK " in *" ${PD:--} "*) ok=1 ;; esac; HB=/dev/null; [ -z "$PD" ] || HB=$W/agents/$PD/handback
  if [ -n "$dw" ]; then cat "$DF"; else LC_ALL=C awk -v HB="$HB" -v PL="$W/tickets/$dn-plain.md" -v ok="$ok" 'function key(x) { sub(/ [|] .*/, "", x); return x }
    BEGIN { while ((getline l < HB) > 0) { gsub(/\t/, " ", l); sub(/\r$/, "", l); sub(/^ *([-*>] +)?/, "", l); if (split(l, f, " ") < 4 || f[1] != "doubt") continue; w = f[4]; gsub(/[^a-z]/, "", w); k = f[1] " " f[2] " " f[3]; E[k] = w; y = substr(l, length(k) + 2); sub(/^[^ ]+ */, "", y); sub(/^(—|-|:) */, "", y); Y[k] = y }
      while ((getline l < PL) > 0) if (match(l, /^- [^ ]+ marks: /) && l ~ /[ ;](owed-[a-z]+|seam)([ ;]|$)/) { split(l, f, " "); OW[f[2]] = 1 } }
    { k = key($0); split(k, f, " "); r = f[2]; w = "grade"; if (E[k] == "repaired" && ok != "") w = "repaired"; else if (E[k] == "stands" && Y[k] != "") w = "stands"; else if ($0 ~ /^[^|]*[|] wrong: / && !(r in OW) && !(r in B)) { B[r] = 1; w = "break" }
      print w "\t" $0 "\t" Y[k] }' "$DL"; fi > "$DF.t"
  # the rows its merged passes say they repaired, a doubt's or a test the builder says refuses a right product, and each pass settled, so none is taken twice
  for dq in $OK; do LC_ALL=C awk '{ sub(/\r$/, ""); sub(/^ *([-*>] +)?/, "") } $1 ~ /^(doubt|refuses)$/ && $4 ~ /^repaired[^a-z]*$/ { print "retest\t" $2 }' "$W/agents/$dq/handback"; done >> "$DF.t"
  for dq in $PS; do printf 'pass\t%s\n' "$dq"; done >> "$DF.t"; mv "$DF.t" "$DF"; rm -f "$DL"; dshow "$h"; }
DU='usage: dm.sh doubts <n> [settle <a clone of the repository>]'
# list (0.26.10.28.8, R5): first whether the loop lives, `loop: alive, pid <p>, for <m> min` or `loop: not running`, and each live dev manager,
# `dev manager: <id>, alive, for <m> min`; then the agents, runs and `none` as before. Read only, no model turn, no GitHub call
mins() { s0=$(sed -n 1p "$1" 2>/dev/null) || { echo '?'; return; }; case $s0 in ''|*[!0-9]*) echo '?' ;; *) echo $((($(date +%s) - s0) / 60)) ;; esac; }
cmd_list() { if lalive; then echo "loop: alive, pid $LP, for $(mins "$W/dm-loop.start") min"; else echo 'loop: not running'; fi
  for i in $(agents); do a=$W/agents/$i; case ${a##*/} in dev-manager-*) ! alive "$a" || echo "dev manager: ${a##*/}, alive, for $(mins "$a/start") min" ;; esac; done
  o=''; for i in $(agents); do a=$W/agents/$i; case $i in dev-manager-*) continue ;; esac; if runs "$a"; then echo "alive $i ticket $(cat "$a/ticket") clone $(cat "$a/clone")"; o=1
    else ended "$a" || true; [ -f "$a/taken" ] || { echo "ended $i ticket $(cat "$a/ticket") $([ -s "$a/handback" ] && echo "hand-back $a/handback" || echo 'no hand-back')"; o=1; }; fi; done
  l_o=$(owes); [ -z "$l_o" ] || { printf '%s\n' "$l_o"; o=1; }
  # FP-P4 §5: a run with a pid, no exit and its process gone is `gone <folder>`, after the live ones, as run.sh's wait reads it gone
  G=''; for r in "$W"/runs/*/; do [ -f "$r/pid" ] && [ ! -f "$r/exit" ] || continue; o=1; if rsame "${r%/}"; then echo "run ${r%/}"; else G="$G${r%/}
"; fi; done; printf '%s' "$G" | while IFS= read -r g; do echo "gone $g"; done
  # a ticket merged beside a pass, while a clone of its agents stands: that pass's or the next one's to clean up
  for l_m in $(grep -lE '^merged .*, while .* worked$' "$W"/tickets/*.txt 2>/dev/null | sed 's|.*/||; s|\.txt$||' | sort -n); do for i in $(aof "$l_m" '*'); do c=$(cat "$W/agents/$i/clone" 2>/dev/null || true); case $c in */clones/dm) continue ;; */clones/*|*/blind/*) ;; *) continue ;; esac; [ -d "$c" ] || continue; echo "merged $l_m, its clones still here"; o=1; break; done; done
  # a note of ViD's that a merge went before, until the record says it is taken
  l_n=$(for l_m in $(grep -l '^untaken tell ' "$W"/tickets/*.txt 2>/dev/null); do for i in $(sed -n 's/^untaken tell //p' "$l_m"); do grep -qx "taken tell $i" "$l_m" || { l_x=${l_m##*/}; echo "note ${l_x%.txt} vid: tell $i — note"; }; done; done); [ -z "$l_n" ] || { printf '%s\n' "$l_n"; o=1; }
  [ -n "$o" ] || echo none; }
# rsame <run folder> (FP-P4 §5): its pid lives, and is the process its start stamp names when it has one, as run.sh's own `same` reads it;
# or its beat is fresh (run.sh fresh): a run in another pid space, which kill -0 cannot see, is alive while it beats. Nothing is signalled on a beat
rsame() { _rp=$(cat "$1/pid" 2>/dev/null) && kill -0 "$_rp" 2>/dev/null && { [ ! -f "$1/lstart" ] || rsays is "$_rp" "$1/lstart"; } && return 0
  rsays fresh "$1"; }
# next: one line a ticket, from gh, the record, the agents. The newest of `vid: decide <head>` and `vid: decision <head>` for the pull request's head says what is due; anything for another head is no answer
DMPQ='.[] | [.number, .headRefName, .isDraft, .headRefOid, ([.labels[].name] | join(",")), (.body | split("\n") | .[0]), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), (([.comments[] | select(.body | startswith("vid: decision "))] | last | .body) // ""), .updatedAt, (.author.login // "-"), ([.comments[] | (.createdAt // "")] | join("\u0001"))] | @tsv'
DMMQ='.[] | [.number, .headRefOid, (.mergeCommit.oid // "-"), (.body | split("\n") | .[0])] | @tsv'
DMIQ='.[] | [.number, ([.labels[].name] | join(",")), ([.comments[].body | split("\n") | .[0]] | join("\u0001")), .updatedAt, ([(.body // "") | split("\n") | .[] | select(startswith("- chunk ")) | ltrimstr("- chunk ") | split(",") | .[0]] | join(" ")), (([(.body // "") | split("\n") | .[] | select(startswith("- stage: ")) | ltrimstr("- stage: ") | split(",") | .[0]] | .[0]) // "0"), ((.body // "") | split("\n") | .[0])] | @tsv'
# wsr (ENGINEERS-WATCH EW-0): the search that leaves the watch issues out of the two open-issue reads a limit cuts, next's list and the stop's read,
# the watch label <prefix>watch quoted when it holds `:`; the registry's two complete reads cut nothing and take none
wsr() { case ${P}watch in *:*) printf -- '-label:"%swatch"' "$P" ;; *) printf -- '-label:%swatch' "$P" ;; esac; }
# ENGINEERS-WATCH DR-4: DMPQ and DMIQ gain a last column, each comment's `by:` line when its first line begins `EN: decision ` (else empty),
# \001-joined in the order of their first lines; DMWQ, a comment's first line and that `by:` line, for the whole read before a merge
DMEQ='([.comments[] | if (.body | startswith("EN: decision ")) then ((.body | split("\n") | map(rtrimstr("\r")) | .[1:] | map(select(startswith("by: "))) | .[0]) // "") else "" end] | join("\u0001"))'
DMPQ=${DMPQ%'] | @tsv'}", $DMEQ] | @tsv"; DMIQ=${DMIQ%'] | @tsv'}", $DMEQ] | @tsv"
# DMIQ's last column: the contract's number on the issue's labels, the highest their descriptions end with, `ViD: … (contract <n>)`, 0 for none
DMLQ='(([.labels[] | (.description // "") | select(test("^ViD: .* \\(contract [0-9]+\\)$")) | capture("\\(contract (?<n>[0-9]+)\\)$").n | tonumber] | max) // 0)'
DMIQ=${DMIQ%'] | @tsv'}", $DMLQ] | @tsv"
DMWQ='.[] | [((.body // "") | split("\n") | .[0]), (if ((.body // "") | startswith("EN: decision ")) then ((.body | split("\n") | map(rtrimstr("\r")) | .[1:] | map(select(startswith("by: "))) | .[0]) // "") else "" end)] | @tsv'
# PD §3: the registry issue among the open issues, read whole (DMRQ: their numbers), and an issue's comments' first lines, read whole (DMCQ); DMIQ's
# seventh column is each issue's body's first line, which a job-note start reads for a registry issue
DMRQ='.[] | select(.pull_request == null) | select(((.body // "") | split("\n") | .[0] | rtrimstr("\r")) == "vid: registry") | .number'
DMCQ='.[] | .body | split("\n") | .[0]'
# emark <n> (PD §0, §3): from an issue's comments' first lines on stdin, the token of its earliest mark: a named mark's own; a bare one, the bare-mark
# token's on an issue numbered at most the registry's `before`, else `-`, no one's; nothing when it has no mark
# FP-P4 §10: only the marks after the issue's newest `vid: released` are read: with none after it, the issue is untaken
emark() { DMB="$(key bare-marks)" awk -v n="$1" 'BEGIN { b = ENVIRON["DMB"] } { sub(/\r$/, "") } /^vid: released( [a-z0-9-]+)?$/ { e = ""; next }
    e == "" && /^vid: (claimed|started)( [a-z0-9-]+)?$/ { if (NF == 3) e = $3; else { split(b, x, " "); w = x[3]; sub(/^#/, "", w); e = ((x[1] != "" && x[2] == "before" && n + 0 <= w + 0) ? x[1] : "-") } }
    END { if (e != "") print e }'; }
# mvst (FP-P4 §10): from an issue's comments' first lines on stdin, two words: the token of a `vid: move <token>` newer than the newest `vid: released`
# (a release asked), and the token of the newest move while no mark follows the newest release (the move's target, the one DevAgent that may claim it); `-` for none
mvst() { awk '{ sub(/\r$/, "") } /^vid: move [a-z0-9-]+$/ { m = $3; mn = NR } /^vid: released( [a-z0-9-]+)?$/ { r = NR; k = 0 } /^vid: (claimed|started)( [a-z0-9-]+)?$/ { k = 1 }
    END { print ((mn > r) ? m : "-"), ((m != "" && !k) ? m : "-") }'; }
# quietp (FP-P4 §6): from an issue's comments' first lines on stdin, true when its newest `vid: quiet` comes after the dev side's newest sign there, as ViD's
# round reads a sign of the dev side: a mark, a report, a loss, an ask, a recovery or a stop of ViD's forms, a two-letter role's line but RM's and EN's, a question
quietp() { awk '{ sub(/\r$/, "") } $0 == "vid: quiet" { q = NR } /^(vid: (claimed|started|reported|lost|decide|recovered|stopped)( |$)|[A-Z][A-Z]: |Question:)/ && !/^(RM|EN): / { d = NR } END { exit !(q > d) }'; }
# kfix [<agents>] (PD §3): the kept note's own keys for a named start, repo:, name:, token: and work:, with the manifest's keys it holds; the folder's
# agents: line kept, or the one given when it has none. Refused in a folder another name's kept note holds; a job note's copy there gives way
kfix() { a=$(sed -n 's/^agents: *//p' "$N" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//'); a=${a:-${1:-}}; o=$(sed -n 's/^token: *//p' "$N" 2>/dev/null | head -n 1)
  [ -z "$o" ] || [ "$o" = "$TK" ] || die "this work folder, $W, is $(key name)'s: start $NM in a folder of its own"
  q=$N.$$; { printf 'repo: %s\nname: %s\ntoken: %s\nwork: %s\n' "$RN" "$NM" "$TK" "$W"; [ -z "$o" ] || grep -vE '^(repo|name|token|work|agents):' "$N" || true; [ -z "$a" ] || printf 'agents: %s\n' "$a"; } > "$q"; mv "$q" "$N"; }
# mani <body file> (PD §2.2): from the registry issue's body, the kept note's keys of the manifest line whose name is NM exactly: labels-prefix:,
# bare-marks:, then the line's own, `stage` and `retiring` as `stage: yes` and `retiring: yes`; exit 1 when no line names it. A name or a
# token reaches awk through the environment (PD §0), never -v, which reads a backslash in it as an escape
mani() { DMN="$NM" awk 'BEGIN { nm = ENVIRON["DMN"] } function tr(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
  /^labels-prefix:/ { P = tr(substr($0, 15)) } /^bare-marks:/ { B = tr(substr($0, 12)) }
  /^devagent:/ { k = split(substr($0, 10), f, "|"); if (tr(f[1]) != nm || M) next; M = 1
    for (i = 2; i <= k; i++) { x = tr(f[i]); if (x == "stage" || x == "retiring") o = o x ": yes\n"; else if (match(x, /^[a-z-]+:/)) o = o substr(x, 1, RLENGTH) " " tr(substr(x, RLENGTH + 1)) "\n" } }
  END { if (!M) exit 1; printf "labels-prefix: %s\n", P; if (B != "") printf "bare-marks: %s\n", B; printf "%s", o }' "$1"; }
# reg [ro] (PD §2.4, §3): a named start's registry issue, found once by a complete list of the open issues (its number kept in dm-registry.txt), then
# read by that number; its manifest written into the kept note when it changed; then, not for check's read (ro), the declaration, once, after the
# token's newest `vid: retired`, unless it is retiring. It prints `wait registry`, `stop <why>` or `end <why>` and returns 1 when the call goes no
# further. RG is the issue, RS 1 when the token's newest line there is its `vid: retired`, and RV the number its devagent-form: says, empty for none
reg() { RN=$(key repo); NM=$(key name); TK=$(key token); RF=$W/dm-registry.txt; G=$W/.reg.$$; RG=$(sed -n 1p "$RF" 2>/dev/null || true); RS=0; RV=''
  if [ -z "$RG" ]; then RG=$(gh api "repos/$RN/issues?state=open&per_page=100" --paginate --jq "$DMRQ") || die 'the repository could not be read'
    RG=$(printf '%s\n' "$RG" | grep -E '^[0-9]+$' | sort -n | head -n 1 || true); [ -n "$RG" ] || { echo 'wait registry'; return 1; }; echo "$RG" > "$RF"; fi
  gh issue view "$RG" -R "$RN" --json body --jq .body > "$G" || { rm -f "$G" "$RF"; die "the registry issue #$RG could not be read: it is looked for again at the next read"; }
  [ "$(sed -n 1p "$G" | tr -d '\r')" = 'vid: registry' ] || { rm -f "$G" "$RF"; echo 'wait registry'; return 1; }
  f=$(sed -n 's/^devagent-form: *//p' "$G" | head -n 1 | tr -d '\r '); case $f in ''|*[!0-9]*) f=$DMFORM ;; *) RV=$f ;; esac
  [ "$f" -le "$DMFORM" ] || { rm -f "$G"; echo "stop the registry issue #$RG is of devagent-form $f, and this DevAgent reads form $DMFORM: update ViD's plugin on this machine, then start it again"; return 1; }
  m=$(mani "$G") || { rm -f "$G"; if [ -n "$(key engineer)" ]; then echo "end the registry no longer holds $NM"; else echo 'wait registry'; fi; return 1; }; rm -f "$G"
  t=$(printf '%s\n' "$m" | sed -n 's/^token: *//p' | head -n 1); [ "$t" = "$TK" ] || { echo "stop the registry gives $NM the token '$t', not $TK, the one its name gives: the owner puts it right in ViD's setup"; return 1; }
  a=$(key agents); q=$N.$$; { printf 'repo: %s\nname: %s\ntoken: %s\nwork: %s\n' "$RN" "$NM" "$TK" "$(cd "$W" && pwd -P)"; printf '%s\n' "$m" | grep -v '^token:'; [ -z "$a" ] || printf 'agents: %s\n' "$a"; } > "$q"
  if cmp -s "$q" "$N"; then rm -f "$q"; else mv "$q" "$N"; fi
  # AUTO-START R8: the first read of a start that has a limit keeps it for that start; the folder's own note may hold an older one
  [ ! -s "$W/dm-tlim" ] || [ -n "$(tl 3)" ] || { t_k=$(tnum); [ -z "$t_k" ] || tset 3 "$t_k"; }
  gh api "repos/$RN/issues/$RG/comments" --paginate --jq "$DMCQ" > "$G.c" || { rm -f "$G.c"; die "the registry issue #$RG's comments could not be read"; }
  x=$(tr -d '\r' < "$G.c" | DMT="$TK" awk 'BEGIN { t = ENVIRON["DMT"] } $0 == "vid: devagent " t || index($0, "vid: devagent " t " |") == 1 { d = NR } $0 == "vid: retired " t { r = NR } END { print (d + 0 > r + 0 ? "d" : (r + 0 > 0 ? "r" : "-")) }'); rm -f "$G.c"
  [ "$x" != r ] || RS=1; [ -n "${1:-}" ] || [ "$x" = d ] || [ "$(key retiring)" = yes ] || { printf 'vid: devagent %s | engineer: %s\nby: DM\n' "$TK" "$(key engineer)" > "$G.d"
    gh issue comment "$RG" -R "$RN" --body-file "$G.d" > /dev/null || { rm -f "$G.d"; die "the declaration could not be posted on the registry issue #$RG"; }; rm -f "$G.d"; }; return 0; }
# busy (PD §2.1): a pass of this folder runs: an agent or a helper not ended, or a run
busy() { for i in $(agents); do ! runs "$W/agents/$i" || return 0; done; for r in "$W"/runs/*/; do [ -f "$r/pid" ] && [ ! -f "$r/exit" ] && rsame "${r%/}" && return 0; done; return 1; }
# signoff (PD §2.1): a retiring DevAgent, no open issue's earliest mark its own and no pass running: `vid: retired <token>` on the registry issue, once, and its end
signoff() { [ "$RS" = 1 ] || { printf 'vid: retired %s\nby: DM\n' "$TK" > "$W/.ret.$$"; gh issue comment "$RG" -R "$RN" --body-file "$W/.ret.$$" > /dev/null || { rm -f "$W/.ret.$$"; die "the sign-off could not be posted on the registry issue #$RG"; }; rm -f "$W/.ret.$$"; }
  echo "end $NM is retired: no open issue holds its mark, and it said so on the registry issue #$RG"; }
# mark <n> claimed|started [DM|DP] (PD §3): the one way a dev manager marks an issue: `vid: claimed <token>` or `vid: started <token>` (bare on a job
# note's start), then `by: DM` or `by: DP`; then the issue's comments read back: `mine` when the earliest mark is its own, else `taken <token>` and exit 1,
# with nothing more posted. A claim is refused while the manifest says retiring
cmd_mark() { u='usage: dm.sh mark <n> claimed|started|released [DM|DP]'; n=${1:-}; k=${2:-}; b=${3:-DM}; case $n in ''|*[!0-9]*) die "$u" ;; esac; case $k in claimed|started|released) ;; *) die "$u" ;; esac; case $b in DM|DP) ;; *) die "$u" ;; esac
  R=$(key repo); [ -n "$R" ] || die "no repo: in $N"; TK=$(key token)
  if [ -n "$TK" ]; then x=$(reg) || die "no mark on #$n: ${x:-the registry issue could not be read}"; [ "$k" != claimed ] || [ "$(key retiring)" != yes ] || die "$(key name) is retiring: it takes nothing new, so no claim on #$n"; fi
  f=$W/.mark.$$; printf 'vid: %s%s\nby: %s\n' "$k" "${TK:+ $TK}" "$b" > "$f"; gh issue comment "$n" -R "$R" --body-file "$f" > /dev/null || { rm -f "$f"; die "the mark could not be posted on #$n"; }; rm -f "$f"
  # FP-P4 §10: a release read back, `released`, once the issue holds it
  if [ "$k" = released ]; then i=0; while [ "$i" -lt 3 ]; do [ "$i" = 0 ] || sleep 2; i=$((i + 1)); c=$(gh api "repos/$R/issues/$n/comments" --paginate --jq "$DMCQ") || die "#$n's comments could not be read back"
      printf '%s\n' "$c" | tr -d '\r' | grep -qxF "vid: released${TK:+ $TK}" && { aless "$n"; echo released; return 0; }; done; echo "not released: #$n does not show the release"; return 1; fi
  i=0; e=''; while [ "$i" -lt 3 ] && [ -z "$e" ]; do [ "$i" = 0 ] || sleep 2; i=$((i + 1)); c=$(gh api "repos/$R/issues/$n/comments" --paginate --jq "$DMCQ") || die "#$n's comments could not be read back"; e=$(printf '%s\n' "$c" | emark "$n"); done
  if [ -z "$TK" ] && [ "$e" = - ]; then echo mine; return 0; fi; if [ -n "$TK" ] && [ "$e" = "$TK" ]; then echo mine; return 0; fi; echo "taken ${e:--}"; return 1; }
# runl: a close run's line (v0.26.10.25.3 R8): blocked by its label; work while a chunk of its body has no `vid: reported <chunk>-<k>`, or a `vid: again <chunk>`
# newer than its newest, unless the record's newest `lost <chunk> <k>` came after the k-th again, the last; else wait. A stage grade is one chunk, s1, and a comment begun
# `vid: refused` newer than its newest report calls for its next attempt too, as an again does, but is not counted as one (v0.26.10.26.1 R7). A staging okay is one chunk, d1:
# a `vid: refused d1-<k>` or a ViD comment begun `vid: failed at` newer than its newest report calls for its next attempt as a refusal does (v0.26.10.26.2 R8).
# v0.26.10.27.1 R8: a deploy okay's body begins `okay: rehearsal`, one chunk rh, worked as d1 is, or `okay: production`, one chunk d2, whose next attempt only a
# `vid: again d2` or `vid: refused d2-<k>` calls for; and RM's `Production failed at …` or `Production's deploy of … has not reported` newer than the newest
# `vid: recovered` calls for work, the recovery, whatever its reports. FB-2 A4: a body begun `okay: down` is a take-down, one chunk dn, worked as d1 is. v0.26.10.28.2 (R2): a close run's chunk whose record holds a `lost <chunk> <k>` with no
# `said lost <chunk> <k>` calls for work, the comment that says it, even when every chunk else waits
runl() { case ",$(printf '%s' "$I" | cut -f2)," in *",${P}blocked,"*) echo blocked; return ;; esac
  printf '%s\n' "$I" | cut -f3 | tr '\001' '\n' | awk -v ch="$(printf '%s' "$I" | cut -f5)" -v rec="$W/tickets/$n.txt" 'BEGIN { m = split(ch, c, " ") }
    { for (i = 1; i <= m; i++) { if ($0 ~ ("^vid: reported " c[i] "-[0-9]+$")) r[i] = NR; if ($0 == "vid: again " c[i]) { a[i] = NR; A[i]++ } if (c[i] == "s1" && $0 ~ /^vid: refused( |$)/ || (c[i] == "d1" || c[i] == "rh" || c[i] == "dn") && $0 ~ ("^vid: (refused " c[i] "-[0-9]+|failed at )") || c[i] == "d2" && $0 ~ /^vid: refused d2-[0-9]+/) a[i] = NR }
      if ($0 ~ /^Production failed at |^Production.s deploy of /) q = NR; if ($0 ~ /^vid: recovered /) v = NR }
    END { if (c[1] == "d2" && q > v) { print "work"; exit } while ((getline l < rec) > 0) { split(l, x, " "); if (x[1] == "lost") { L[x[2]] = x[3]; U[x[2] " " x[3]] = 1 } if (x[1] == "said" && x[2] == "lost") delete U[x[3] " " x[4]] }
      for (u in U) { split(u, y, " "); if (y[1] ~ /^p[0-9]+c([0-9]+|x)$/) { print "work"; exit } }
      for (i = 1; i <= m; i++) if (!((c[i] in L) && L[c[i]] == A[i] + 0) && (!r[i] || a[i] > r[i])) { print "work"; exit } print "wait" }'; }
# WORDF (PD-5, PT-22): the words of a comment's first line, as ViD reads them: typed(<a line of a list>), the line
# end off, a tab a space, a backslash one; wkey(<words>), what a message and the line that takes it are compared by
WORDF='function typed(x) { gsub(/\\\\/, "\002", x); sub(/(\\r|\r)+$/, "", x); gsub(/\\t|\t/, " ", x); gsub(/\002/, "\\", x); return x } function wkey(x,   y) { while ((y = typed(x)) != x) x = y; return x }'
# ens [<pull request>] (DR-4, DR-8.4): from `<where> TAB <first line> TAB <by: line>` on stdin, the comments of a ticket and its pull request, a
# line `U <first line>` for each `EN: decision` whose by: login is the manifest's engineer: that no `DM: taken "<its first line>"` names, and each answer
# of ViD's, an `RM:` line quoting a question (DEVAGENT-COMMS §6.1 item 3: begun `RM: Question:`, or an earlier comment's first line there after `RM: `), that
# no such `DM: taken` after it there, or on the other of the two, names; and a line `N <where> <first line> <login>` for each `EN: decision` by anyone else that no
# `DM: not taken "<its first line>"` answers. Names are declared, never read from GitHub's authors; a DevAgent with no engineer: (a job note's
# start) takes and answers none
ens() { LC_ALL=C awk -F'\t' -v eg="$(key engineer)" "$WORDF"'{ $2 = typed($2); w[NR] = $1; f[NR] = $2; g[NR] = wkey($2); b[NR] = $3
    if (index($2, "DM: taken \"") == 1 && substr($2, length($2)) == "\"") { q = wkey(substr($2, 12, length($2) - 12)); t[q] = 1; LT[$1, q] = NR }
    V[$1] = 1; if (!(($1, g[NR]) in S)) S[$1, g[NR]] = NR
    if (index($2, "DM: not taken \"") == 1 && substr($2, length($2)) == "\"") x[wkey(substr($2, 16, length($2) - 16))] = 1 }
  END { for (i = 1; i <= NR; i++) { if (index(f[i], "EN: decision ") == 1) { if (eg == "") continue; by = b[i]; sub(/^by:[ ]*/, "", by); sub(/[ \t]+$/, "", by)
      if (by == eg) { if (!(g[i] in t)) print "U\t" f[i] } else if (!(g[i] in x)) print "N\t" w[i] "\t" f[i] "\t" (by == "" ? "-" : by) }
    else if (index(f[i], "RM: ") == 1 && (index(f[i], "RM: Question:") == 1 || (w[i], substr(g[i], 5)) in S && S[w[i], substr(g[i], 5)] < i)) {
      tk = LT[w[i], g[i]] + 0 > i; for (z in V) if (z != w[i] && (z, g[i]) in LT) tk = 1; if (!tk) print "U\t" f[i] } } }'; }
# rma <n> (DEVAGENT-COMMS §6.1 item 3): an issue's comments' first lines on stdin, true when one is an answer of ViD's not taken, as ens reads it
rma() { tr '\t' ' ' | sed "s/^/$1$TAB/; s/\$/$TAB/" | ens | grep -q "^U${TAB}RM: "; }
# tellw (DEVAGENT-COMMS §3, §6.1 items 1 and 2): an issue's comments' first lines on stdin, true when a message of ViD's there, `vid: tell <k> — go|do|note`,
# calls for work: no `DM: taken "<that line>"`, or a `do` with no `DM: done "<that line>"`. While a question naming it, `Question: vid: tell <k> …`,
# has no `RM:` answer and no `DM: withdrawn` after it, the message waits, and calls for nothing. With `less`, a `note` is left out;
# with `notes`, it prints the number of each `note` not taken
tellw() { LC_ALL=C awk -v z="${1:-}" "$WORDF"'{ $0 = wkey($0) } /^vid: tell [0-9]+ — (go|do|note)$/ { if (z != "less" || $0 !~ / note$/) M[$3] = $0 }
    index($0, "DM: taken \"") == 1 && substr($0, length($0)) == "\"" { T[wkey(substr($0, 12, length($0) - 12))] = 1 }
    index($0, "DM: done \"") == 1 && substr($0, length($0)) == "\"" { D[wkey(substr($0, 11, length($0) - 11))] = 1 }
    index($0, "Question: vid: tell ") == 1 { Q[$0] = $4 } index($0, "RM: ") == 1 { delete Q[wkey(substr($0, 5))] }
    index($0, "DM: withdrawn \"") == 1 && substr($0, length($0)) == "\"" { delete Q[wkey(substr($0, 16, length($0) - 16))] }
    END { for (q in Q) A[Q[q]] = 1; if (z == "notes") { for (k in M) if (M[k] ~ / note$/ && !(M[k] in T)) print k; exit }
      for (k in M) if (!(k in A) && (!(M[k] in T) || M[k] ~ / do$/ && !(M[k] in D))) exit 0; exit 1 }'; }
# enl <n> <issue row> [<pull request> <its row>]: next's lists of them, as ens reads them
enl() { printf '%s\n' "$2" | awk -F'\t' -v w="$1" '{ m = split($3, a, "\001"); split($8, b, "\001"); for (i = 1; i <= m; i++) print w "\t" a[i] "\t" b[i] }'
  [ -z "${3:-}" ] || printf '%s\n' "$4" | awk -F'\t' -v w="$3" '{ m = split($7, a, "\001"); split($12, b, "\001"); for (i = 1; i <= m; i++) print w "\t" a[i] "\t" b[i] }'; }
# enw <n>: an issue's or pull request's comments read whole, as ens reads them (a list's stop at 100 an issue)
enw() { n_w=$(gh api "repos/$R/issues/$1/comments" --paginate --jq "$DMWQ") || return 1; printf '%s\n' "$n_w" | awk -v w="$1" '{ print w "\t" $0 }'; }
# ent <ens's lines>: the `DM: not taken` answers, by next itself, once each: posted only when the comments read whole hold none
ent() { printf '%s\n' "$1" | awk -F'\t' '$1 == "N"' | while IFS="$(printf '\t')" read -r _ w l by; do
    gh api "repos/$R/issues/$w/comments" --paginate --jq "$DMCQ" 2>/dev/null | tr -d '\r' | grep -qxF "DM: not taken \"$l\"" && continue
    printf 'DM: not taken "%s"\n%s is not this DevAgent'"'"'s engineer\n' "$l" "$by" > "$W/.ent.$$"; gh issue comment "$w" -R "$R" --body-file "$W/.ent.$$" > /dev/null 2>&1 || echo "$(now) the DM: not taken answer could not be posted on #$w" >> "$W/dm-report.txt"; rm -f "$W/.ent.$$"; done; }
# askq <n> (PH-6): the question issue <n> waits on this DevAgent's user for, else nothing; in a conversation alone, where there is a user to ask
askq() { [ -s "$W/dm-asked" ] && conv "$N" || return 0; awk -F'\t' -v n="$1" '$1 == n { print $2; exit }' "$W/dm-asked"; }
# aless <n>: dm-asked less the issue's line: a released ticket that comes back is asked about afresh
aless() { [ -s "$W/dm-asked" ] || return 0; awk -F'\t' -v n="$1" '$1 != n' "$W/dm-asked" > "$W/dm-asked.$$" && mv -f "$W/dm-asked.$$" "$W/dm-asked"; }
# cmd_asked <asked|answered> <n> [<question>] (PH-6): the issue's line in dm-asked written, in place of an older one, or taken out (by mark's released too),
# once its comment is on the issue (TEST-RUN-OPT 15): the same question again posts nothing; a post that fails leaves dm-asked as it was
cmd_asked() { conv "$N" || die "$1 is for a job note with agents: conversation: with agents: command a pass has no user to ask"; n=${2:-}; case $n in ''|*[!0-9]*) n='' ;; esac
  a_q=$(printf '%s' "${3:-}" | tr '\t\r\n' '   ' | sed 's/^ *//; s/ *$//'); a_f=$W/dm-asked
  if [ "$1" = asked ]; then [ -n "$n" ] && [ -n "$a_q" ] || die 'usage: dm.sh asked <issue number> "<what you asked your user>"'
  else [ -n "$n" ] || die 'usage: dm.sh answered <issue number>'; [ -n "$(askq "$n")" ] || die "nothing was asked on #$n"; fi
  R=$(key repo); [ -n "$R" ] || die "no repo: in $N"
  { [ ! -f "$a_f" ] || awk -F'\t' -v n="$n" '$1 != n' "$a_f"; [ "$1" = answered ] || printf '%s\t%s\n' "$n" "$a_q"; } > "$a_f.$$" || die "$a_f could not be written"
  if [ "$1" = answered ]; then a_w='DM: goes on'; elif [ "$(askq "$n")" = "$a_q" ]; then a_w=''; else a_w="DM: waits on its user — $a_q"; fi
  if [ -n "$a_w" ]; then f=$W/.asked.$$; printf '%s\nby: DM\n' "$a_w" > "$f"; gh issue comment "$n" -R "$R" --body-file "$f" > /dev/null || { rm -f "$f" "$a_f.$$"; die "it could not be said on #$n: nothing changed here, so make the same call again"; }; rm -f "$f"; fi
  mv -f "$a_f.$$" "$a_f" || die "$a_f could not be written"
  if [ "$1" = asked ]; then echo "#$n waits on the user's answer"; else echo "#$n is answered: its line is back in next"; fi; }
# differ <the issue list> (the contract, When the numbers differ): in next, the stop when ViD's number is one this DevAgent does not know: above
# its own, DMFORM, or below the one before it. ViD's is the highest of the labels' on its open work and the registry's (RV), as the registry is
# rewritten after the labels, and 2 when neither says one; with no work of ViD's open nothing is judged
differ() { d_n=$(awk -F'\t' -v m="${RV:-0}" -v l=",${P}ticket," -v r=",${P}run," -v g=",${P}grade," -v y=",${P}deploy," -v b=",${P}board," '{ x = "," $2 "," }
    index(x, l) || index(x, r) || index(x, g) || index(x, y) || index(x, b) { w = 1; if ($9 + 0 > m + 0) m = $9 } END { if (w) print (m + 0 ? m + 0 : 2) }' "$1"); [ -n "$d_n" ] || return 1
  if [ "$d_n" -gt "$DMFORM" ]; then echo "stop ViD writes contract $d_n here (its work labels), and this DevAgent knows $DMFORM: update ViD's plugin on this machine, then start it again"
  elif [ "$d_n" -lt $((DMFORM - 1)) ]; then echo "stop ViD writes contract $d_n here (its work labels), and this DevAgent knows $DMFORM and $((DMFORM - 1)): ViD is to be updated first"; else return 1; fi; }
cmd_next() { RV=''; TK=$(key token); if [ -n "$TK" ]; then reg || return 0; [ -f "$W/dm-claimed" ] || { c_e=0; claim || c_e=$?; case $c_e in 1) echo "end $CW"; return 0 ;; 2) die 'the notes on GitHub could not be read to claim the name' ;; esac; }; fi; RT=$(key retiring); MI=0; WN=''; BW=''; R=$(key repo); P=$(key labels-prefix); [ -n "$R" ] || die "no repo: in $N"; o=''; VS=''; say() { [ -z "$NO" ] || [ "$1" = merge ] || set -- work; o=1; s_q=''; case $1 in claim|work|not-yet|merge) s_q=$(askq "$n") ;; esac
      if [ -z "$s_q" ]; then echo "$1 $n"; elif [ -n "$QT" ] && [ -z "$BD" ]; then echo "quiet $n"; else printf 'asked %s %s\n' "$n" "$s_q"; fi; }; F=$W/.next.$$; gh pr list -R "$R" --state open --limit 200 --json number,headRefName,isDraft,headRefOid,labels,body,comments,updatedAt,author --jq "$DMPQ" > "$F.o" && gh pr list -R "$R" --state merged --limit 20 --search 'sort:updated-desc' --json number,headRefOid,mergeCommit,body --jq "$DMMQ" > "$F.m" && gh issue list -R "$R" --state open --limit 1000 --search "$(wsr)" --json number,labels,comments,updatedAt,body --jq "$DMIQ" > "$F.i" || { rm -f "$F".?; die 'the repository could not be read'; }
  # PD §3: a job note's start where ViD keeps a registry ends; past a full list, the open issues are read whole for it
  if [ -z "$TK" ]; then x=$(awk -F'\t' '{ sub(/\r$/, "", $7) } $7 == "vid: registry" { print $1; exit }' "$F.i"); if [ -z "$x" ] && [ "$(wc -l < "$F.i")" -ge 1000 ]; then x=$(gh api "repos/$R/issues?state=open&per_page=100" --paginate --jq "$DMRQ") || { rm -f "$F".?; die 'the repository could not be read'; }; fi
    [ -z "$x" ] || { rm -f "$F".?; echo "end this project has a DevAgent registry: start with $R <name>"; return 0; }; fi
  ! differ "$F.i" || { rm -f "$F".?; return 0; }
  SU=''; [ "$RT" = yes ] || SU=$(speeds) || SU=''; [ -z "$SU" ] || printf '%s\n' "$SU"
  for n in $(awk -F'\t' -v l=",${P}ticket," -v r=",${P}run," -v g=",${P}grade," -v y=",${P}deploy," -v b=",${P}board," '{ a = index("," $2 ",", r) || index("," $2 ",", g) || index("," $2 ",", y) || index("," $2 ",", b) } a || index("," $2 ",", l) { print (a ? 0 : 1), (a ? 0 : $6 + 0), $1 }' "$F.i" | sort -k1,1n -k2,2n -k3,3n | cut -d ' ' -f 3); do WN="$WN $n"; I=$(awk -F'\t' -v n="$n" '$1 == n' "$F.i")
    # FP-P4 §6, §10: the comments' first lines, read whole when the list gives 100, its cut; QT: an unanswered `vid: quiet`; MP, MT: mvst's two words
    CL=$(printf '%s\n' "$I" | cut -f3 | tr '\001' '\n'); [ "$(printf '%s\n' "$I" | cut -f3 | awk -F'\001' '{ print NF }')" -lt 100 ] || CL=$(gh api "repos/$R/issues/$n/comments" --paginate --jq "$DMCQ") || { rm -f "$F".?; die "#$n's comments could not be read whole"; }
    QT=''; ! printf '%s\n' "$CL" | quietp || QT=1; MP=-; MT=-; BD=''; case ",$(printf '%s' "$I" | cut -f2)," in *",${P}board,"*) BD=1 ;; esac; NO=''
    # PD §3: a named start lists an issue with its holder label or whose earliest mark is its own (retiring: its own marks, and its board); another's mark is wait
    if [ -n "$TK" ]; then e=$(printf '%s\n' "$CL" | emark "$n"); [ "$e" != "$TK" ] || MI=$((MI + 1)); case ",$(printf '%s' "$I" | cut -f2)," in *",${P}dev-$TK,"*) h=1 ;; *) h='' ;; esac
      if [ "$RT" = yes ]; then [ "$e" = "$TK" ] || { [ -n "$BD" ] && [ -n "$h" ]; } || continue; elif [ -z "$h" ] && [ "$e" != "$TK" ]; then continue; fi; [ -z "$e" ] || [ "$e" = "$TK" ] || { say wait; continue; }
      # FP-P4 §10: a move with no mark after the newest release is its target's alone to claim
      x=$(printf '%s\n' "$CL" | mvst); MP=${x% *}; MT=${x#* }; [ "$MT" = - ] || [ "$MT" = "$TK" ] || { say wait; continue; }; fi
    # DEVAGENT-COMMS §6.1 items 1 and 2: a message of ViD's that calls for work comes before everything else on the issue, its labels and `left:` included;
    # on a ticket ViD moved and this DevAgent still holds (`release`, below), it is the new holder's
    # NO (AUTO-START F-012): only a note is not taken there: a merge due is printed all the same, and anything else reads work, as before
    { [ -n "$TK" ] && [ "$MP" != - ] && [ "$MP" != "$TK" ] && [ "$e" = "$TK" ]; } || ! printf '%s\n' "$CL" | tellw || { NO=1; [ -z "$BD" ] && ! printf '%s\n' "$CL" | tellw less; } || { NO=''; say work; continue; }
    # item 4: its board, never claimed: an answer not taken, else wait, which leaves `unlabelled` to be said as after `none`
    [ -z "$BD" ] || { if printf '%s\n' "$CL" | rma "$n"; then say work; else echo "wait $n"; BW="${BW}wait $n
"; fi; continue; }
    # FP-P4 §6: an unanswered `vid: quiet` on a close run, grade or okay, before its own line
    case ",$(printf '%s' "$I" | cut -f2)," in *",${P}run,"*|*",${P}grade,"*|*",${P}deploy,"*) [ -z "$QT" ] || { say quiet; continue; }
      # item 3: an answer of ViD's not taken there, but while the blocked label stands
      case ",$(printf '%s' "$I" | cut -f2)," in *",${P}blocked,"*) ;; *) ! printf '%s\n' "$CL" | rma "$n" || { say work; continue; } ;; esac ;; esac
    case ",$(printf '%s' "$I" | cut -f2)," in *",${P}run,"*) say "$(runl)"; continue ;; *",${P}grade,"*) I=$(printf '%s\n' "$I" | awk -F'\t' -v OFS='\t' '{ $5 = "s1"; print }'); say "$(runl)"; continue ;;
      *",${P}deploy,"*) b=$(gh issue view "$n" -R "$R" --json body --jq .body) || { rm -f "$F".?; die "the okay #$n could not be read"; }
        case $(printf '%s\n' "$b" | head -n 1) in 'okay: rehearsal') ck=rh ;; 'okay: production') ck=d2 ;; 'okay: down '*) ck=dn ;; *) ck=d1 ;; esac   # FB-2 A4: a take-down, dn
        I=$(printf '%s\n' "$I" | awk -F'\t' -v OFS='\t' -v k="$ck" '{ $5 = k; print }'); say "$(runl)"; continue ;; esac
    awk -F'\t' -v n="$n" '$4 ~ ("^ticket: #" n "([^0-9]|$)") { f = 1 } END { exit !f }' "$F.m" && { [ -z "$NO" ] || say work; continue; }; L=$(awk -F'\t' -v n="$n" '$6 ~ ("^ticket: #" n "([^0-9]|$)")' "$F.o" | head -n 1); PN=$(printf '%s' "$L" | cut -f1); H=$(printf '%s' "$L" | cut -f4)
    # FP-P4 §10: its own ticket that ViD moved, a `vid: move` newer than its newest release, is released; FP-P4 §6: then an unanswered `vid: quiet`,
    # but for a ticket accepted at its pull request's head, whose merge line wins (FP-P4 §2: accepted means merge now)
    [ -z "$TK" ] || [ "$MP" = - ] || [ "$MP" = "$TK" ] || [ "$e" != "$TK" ] || { say release; continue; }; [ -z "$QT" ] || accd || { say quiet; continue; }
    case ",$(printf '%s' "$I" | cut -f2)," in *",${P}blocked,"*) say blocked; continue ;; esac
    # FB-2 A3: left while the record holds `left:` and no `vid: reopened at the owner's word` comes after the newest `DM: left:` comment (with none, after none)
    ! grep -q '^left:' "$W/tickets/$n.txt" 2>/dev/null || printf '%s\n' "$I" | cut -f3 | tr '\001' '\n' | awk '/^DM: left: / { r = 0 } $0 == "vid: reopened at the owner'"'"'s word" { r = 1 } END { exit !r }' || { say left; continue; }
    if [ -n "$TK" ]; then [ -n "$e" ] || { say claim; continue; }; else printf '%s\n' "$I" | cut -f3 | tr '\001' '\n' | grep -qx 'vid: claimed' || { say claim; continue; }; fi
    # DR-4, DR-8.4: an untaken decision of its engineer, or an answer of ViD's to a question not taken (DEVAGENT-COMMS §6.1 item 3), is work, also while a head is asked; another's is answered and holds nothing
    # one that looks untaken in the lists (their comments stop at 100) is read again from the ticket's and the pull request's comments whole
    # the same when a list holds 100, its cut: one past it is looked for there
    EX=$(enl "$n" "$I" "$PN" "$L" | ens); if printf '%s\n' "$EX" | grep -q '^U' || printf '%s\n%s\n' "$(printf '%s\n' "$I" | cut -f3)" "$(printf '%s\n' "$L" | cut -f7)" | awk -F'\001' 'NF >= 100 { f = 1 } END { exit !f }'; then n_a=$(enw "$n") && n_b=$([ -z "$PN" ] || enw "$PN") || { rm -f "$F".?; die "#$n's or #$PN's comments could not be read whole"; }
      EX=$(printf '%s\n%s\n' "$n_a" "$n_b" | ens); fi; ent "$EX"; ! printf '%s\n' "$EX" | grep -q '^U' || { say work; continue; }
    [ -n "$PN" ] || { say work; continue; }
    printf '%s\n' "$L" | cut -f7 | tr '\001' '\n' > "$F.c"; d=$(grep -nx "vid: decide $H" "$F.c" | tail -n 1 | cut -d: -f1); e=$(grep -nx "vid: decision $H" "$F.c" | tail -n 1 | cut -d: -f1)
    if [ -z "$d$e" ]; then say work
    elif [ "${d:-0}" -gt "${e:-0}" ]; then u=wait; m=$(silent); [ -z "$m" ] || [ -n "$NO" ] || VS="${VS}vid-silent $n $m
"
    else b=$(printf '%s\n' "$L" | cut -f8 | awk '{ gsub(/\\n/, "\n") } 1'); if [ "$(printf '%s\n' "$b" | sed -n 2p)" = 'ticket: accepted' ]; then
        # DR-4: before merge, the pull request's and its ticket's comments read whole: an untaken decision past a list's 100 is work
        n_a=$(enw "$PN") && n_b=$(enw "$n") || { rm -f "$F".?; die "#$PN's or #$n's comments could not be read whole"; }; EX=$(printf '%s\n%s\n' "$n_a" "$n_b" | ens); ent "$EX"; if printf '%s\n' "$EX" | grep -q '^U'; then say work; else say merge; fi; continue
      elif ! printf '%s\n' "$b" | grep -q '^stopped — ' && { printf '%s\n' "$b" | sed -e '1,2d' -e 's/^[^ ]* //' | grep -qE '^(failing|evidence missing)' || printf '%s\n' "$b" | sed '1,2d' | grep -qE '^(decisions missing|requests open)'; }; then say not-yet; continue; else u=wait; fi; fi   # a stopped ticket waits on the owner, whatever its other lines; 0.26.10.29.5 (DP-1 R1): a missing Decisions section is a same-head route too; TS-2 F: the requests' one hold is the test author's
    [ -n "$d$e" ] || continue; for i in $(agents); do a=$W/agents/$i; [ "$(cat "$a/ticket")" = "$n" ] && alive "$a" && u=work; done; say $u; done
  # PD §2.1: the sign-off only with every open issue read (under the list's 1000, as ViD's round read), none whose earliest mark is its own, its work issues'
  # comments read whole (ownall), no pass running, and nothing on its board to take (o)
  # FP-P4 §9: a named DevAgent with nothing listed counts the open tickets with no DevAgent's label and no mark: `unlabelled <k>` after `none`
  UL=0; if [ -n "$TK" ] && [ -z "$o" ]; then UL=$(awk -F'\t' -v l=",${P}ticket," -v d=",${P}dev-" 'index("," $2 ",", l) && !index("," $2, d) { print $1 }' "$F.i" | while read -r x; do
      [ -n "$(awk -F'\t' -v n="$x" '$1 == n { print $3 }' "$F.i" | tr '\001' '\n' | emark "$x")" ] || echo "$x"; done | wc -l | tr -d ' '); fi
  printf %s "$BW" > "$W/.board"; FL=$(wc -l < "$F.i" | tr -d ' '); rm -f "$F".?; if [ -n "$TK" ] && [ "$RT" = yes ] && [ "$MI" = 0 ] && [ -z "$o" ] && [ "$FL" -lt 1000 ] && ! busy && ! ownall; then signoff; return 0; fi; [ -n "$o" ] || { [ -n "$BW$SU" ] || echo none; [ "$UL" = 0 ] || echo "unlabelled $UL"; }; printf %s "$VS"; }
# accd (FP-P4 §2, §6): in next, the ticket's pull request's newest decision is `ticket: accepted` for its head H, with no `vid: decide` of that head after it
accd() { [ -n "$PN" ] || return 1; _ab=$(printf '%s\n' "$L" | cut -f8 | awk '{ gsub(/\\n/, "\n") } 1')
  [ "$(printf '%s\n' "$_ab" | sed -n 1p)" = "vid: decision $H" ] && [ "$(printf '%s\n' "$_ab" | sed -n 2p)" = 'ticket: accepted' ] || return 1
  printf '%s\n' "$L" | cut -f7 | tr '\001' '\n' | awk -v d="vid: decide $H" -v e="vid: decision $H" '$0 == d { x = NR } $0 == e { y = NR } END { exit !(y > x) }'; }
# ownall (PD §2.1): before a sign-off, each open work issue next listed (WN) read whole, its comments paged, as the list gives an issue's first
# 100 alone: true when one's earliest mark is its own
ownall() { for n in $WN; do c=$(gh api "repos/$R/issues/$n/comments" --paginate --jq "$DMCQ") || die "#$n's comments could not be read"; [ "$(printf '%s\n' "$c" | emark "$n")" != "$TK" ] || return 0; done; return 1; }
# silent (FB-7 B4): in next, the minutes ViD has not answered the ask at this head, over 30, by the time of the first ask since its newest decision
silent() { t=$(printf '%s\n' "$L" | cut -f11 | tr '\001' '\n' | sed -n "$(awk -v e="${e:-0}" -v k="vid: decide $H" 'NR > e && $0 == k { print NR; exit }' "$F.c")p")
  [ -n "$t" ] || return 0; z=$(date -u -j -f '%Y-%m-%dT%H:%M:%SZ' "$t" +%s 2>/dev/null || date -u -d "$t" +%s 2>/dev/null) || return 0; z=$(($(date +%s) - z)); [ "$z" -le 1800 ] || echo $((z / 60)); }
# cmd_merge <n> [<while>]: the head of this file. With <while>, what goes on beside it, the call is besides': a head GitHub refused once is left to the
# pass, whose rules meet a conflict, and its `not merged <head>` line in the record says so; GitHub's silence is no refusal
cmd_merge() { n=${1:-}; n=${n#\#}; case $n in ''|*[!0-9]*) die 'usage: dm.sh merge <n>' ;; esac; R=$(key repo); [ -n "$R" ] || die "no repo: in $N"; m_t=$W/tickets/$n.txt; m_k=$W/known-limits.txt; [ -f "$m_k" ] || m_k=/dev/null
  L=$(gh pr list -R "$R" --state open --limit 200 --json number,headRefName,isDraft,headRefOid,labels,body,comments,updatedAt,author --jq "$DMPQ") || die 'the repository could not be read'
  L=$(printf '%s\n' "$L" | awk -F'\t' -v n="$n" '$6 ~ ("^ticket: #" n "([^0-9]|$)")' | head -n 1); PN=$(printf '%s' "$L" | cut -f1); H=$(printf '%s' "$L" | cut -f4)
  if [ -z "$PN" ] && grep -qE '^merged( already)? ' "$m_t" 2>/dev/null; then echo "merged already: $(grep -E '^merged( already)? ' "$m_t" | tail -n 1)"; return 0; fi
  accd || { echo "not merged: no open pull request of #$n is accepted at the head it has now"; return 1; }
  m_p=$(enw "$PN") && m_i=$(enw "$n") || die "#$PN's or #$n's comments could not be read whole"   # past the list's 100, and what came since next read them
  printf '%s\n' "$m_p" | awk -F'\t' -v d="vid: decide $H" -v e="vid: decision $H" '{ sub(/(\\r|\r)$/, "", $2) } $2 == d { x = NR } $2 == e { y = NR } END { exit !(y > x) }' || { echo "not merged: $H is asked again, and not decided yet"; return 1; }
  ! printf '%s\n%s\n' "$m_p" "$m_i" | ens | grep -q '^U' || { echo "not merged: a decision or an answer on #$PN or #$n is not taken yet"; return 1; }
  for i in "$W"/runs/*/; do i=${i%/}; [ -f "$i/pid" ] && [ ! -f "$i/exit" ] || continue; case $(rtv "$i" ask) in "pr-$PN-"*|"red-$n"|"red-$n-"*) ;; *) continue ;; esac
    ! rsame "$i" || { echo "not merged: the run $i of #$n still goes on: stop it first"; return 1; }; done
  for i in $(agents); do [ "$(cat "$W/agents/$i/ticket" 2>/dev/null)" = "$n" ] && runs "$W/agents/$i" || continue; echo "not merged: $i still works on #$n: stop it first"; return 1; done
  m_l=$(printf '%s\n' "$L" | cut -f8 | awk '{ gsub(/\\n/, "\n") } 1' | awk -v K="$m_k" 'BEGIN { while ((getline l < K) > 0) { split(l, x, " "); k[x[1]] = 1 } } $2 == "known" && $3 ~ /^limit/ && !($1 in k) { printf "%s%s", s, $1; s = " " }')
  [ -z "$m_l" ] || { echo "not merged: known limits not in known-limits.txt yet: $m_l"; return 1; }
  [ -z "${2:-}" ] || ! grep -q "^not merged $H" "$m_t" 2>/dev/null || { echo "not merged: GitHub refused $H before"; return 1; }
  # GitHub merges no draft: one still a draft is taken out of it here; when that is refused, the merge is too, with GitHub's reason
  [ "$(printf '%s' "$L" | cut -f3)" != true ] || gh pr ready "$PN" -R "$R" > /dev/null 2>&1 || true
  m_a=''; m_c=0; m_e=$(gh pr merge "$PN" -R "$R" --merge --match-head-commit "$H" --body 'Role: MR' 2>&1) || m_c=$?; mkdir -p "$W/tickets"
  if [ "$m_c" != 0 ]; then [ "$(gh pr view "$PN" -R "$R" --json state --jq .state 2>/dev/null)" != MERGED ] || m_a=' already'
    if [ -z "$m_a" ]; then m_e=$(printf '%s\n' "$m_e" | grep . | tail -n 1); [ "$m_c" = 124 ] || echo "not merged $H: $m_e" >> "$m_t"; echo "not merged: ${m_e:-GitHub gave no answer}"; return 1; fi; fi
  for i in $(aof "$n" '*'); do : > "$W/agents/$i/taken"; done   # an ended one's hand-back is taken, and not acted on: the merge's step 1
  grep -qE "^merged( already)? $H" "$m_t" 2>/dev/null || echo "merged$m_a $H${2:+, while $2 worked}" >> "$m_t"
  # AUTO-START F-012: a note not taken there stays in list, as ViD may close the issue before next reads it again
  for i in $(printf '%s\n' "$m_i" | cut -f2 | tellw notes); do grep -qx "untaken tell $i" "$m_t" || echo "untaken tell $i" >> "$m_t"; done; echo "merged$m_a $H"; }
# besides <next's lines> <what works now>: each accepted ticket merged beside the pass, in next's order; what is not merged stays the pass's, its reason
# in dm-report.txt, each once (AUTO-START F-012)
besides() { for b_n in $(printf '%s\n' "$1" | sed -n 's/^merge \([0-9][0-9]*\)$/\1/p'); do if b_r=$( ( cmd_merge "$b_n" "$2" ) 2>&1 ); then echo "$(now) #$b_n was merged while $2 worked: ViD accepted it" >> "$W/dm-report.txt"
    else b_r=$(printf '%s\n' "$b_r" | grep . | tail -n 1 | sed 's/^not merged: //; s/^dm\.sh: //'); case $b_r in 'GitHub refused '*' before') b_r=$(sed -n 's/^not merged [0-9a-f]*: //p' "$W/tickets/$b_n.txt" | tail -n 1) ;; esac
      b_r="#$b_n is accepted and could not be merged beside other work: ${b_r:-no reason given}"; grep -qF " $b_r" "$W/dm-report.txt" 2>/dev/null || echo "$(now) $b_r" >> "$W/dm-report.txt"; fi; done; }
# bkick, cmd_beside: a conversation reads nothing while a helper or a run of its goes on in its foreground, so this one does, detached as its view is, one at a
# time (.beside: its pid and stamp). It ends within a tick of the last helper's and run's end, at the conversation's stop or its process's end; the next
# start, or a run's start, begins another. A helper past its time limit, never said done, is no work to stand beside. .beside-next: no read before this time, whichever of them comes to it
bwork() { for b_i in $(agents); do [ -f "$W/agents/$b_i/mode" ] && [ ! -d "$W/agents/$b_i/done" ] || continue
    b_l=$(cat "$W/agents/$b_i/limit" 2>/dev/null); case $b_l in ''|*[!0-9]*) b_l=10800 ;; esac; [ $(($(date +%s) - $(cat "$W/agents/$b_i/start" 2>/dev/null || echo 0))) -lt "$b_l" ] || continue; echo "$b_i"; return 0; done
  for b_i in "$W"/runs/*/; do [ -f "$b_i/pid" ] && [ ! -f "$b_i/exit" ] && rsame "${b_i%/}" || continue; b_i=${b_i%/}; echo "run ${b_i##*/}"; return 0; done; return 1; }
bmay() { conv "$N" && [ "$(sed -n 1p "$W/live.txt" 2>/dev/null | cut -f2)" != stopped ] && [ "$(cat "$W/dm-outcome.txt" 2>/dev/null)" != end ] && { [ -z "$(key token)" ] || [ -f "$W/dm-claimed" ]; } && bwork; }
bkick() { bmay > /dev/null || return 0; b_d=$W/.beside
  if ! mkdir "$b_d" 2>/dev/null; then b_p=$(cat "$b_d/pid" 2>/dev/null || true); if [ -n "$b_p" ]; then ! rsays is "$b_p" "$b_d/at" || return 0; else [ -n "$(find "$b_d" -maxdepth 0 -mmin +1 2>/dev/null)" ] || return 0; fi
    rm -rf "$b_d"; mkdir "$b_d" 2>/dev/null || return 0; fi
  [ -s "$W/.beside-next" ] || echo $(($(date +%s) + ${DM_BESIDE_TICK:-60})) > "$W/.beside-next"
  ( DM_WORK=$W; export DM_WORK; own nohup sh "$HERE/dm.sh" beside > /dev/null 2>&1 < /dev/null 9>&- ) || true; }
cmd_beside() { [ -d "$W/.beside" ] || die 'beside is started by dm.sh itself, beside a helper or a run'; sh "$ROOT/devagent/test-manager/run.sh" stamp $$ > "$W/.beside/at" 2>/dev/null || true; echo $$ > "$W/.beside/pid"
  while b_w=$(bmay) && { [ -z "${CLAUDE_PID:-}" ] || kill -0 "$CLAUDE_PID" 2>/dev/null; }; do
    if [ "$(date +%s)" -ge "$(cat "$W/.beside-next" 2>/dev/null || echo 0)" ]; then echo $(($(date +%s) + ${DM_BESIDE_TICK:-60})) > "$W/.beside-next"; ! x=$(cmd_next) || besides "$x" "$b_w"; fi
    sleep "${DM_TICK:-60}"; done; [ "$(cat "$W/.beside/pid" 2>/dev/null)" != $$ ] || rm -rf "$W/.beside"; }
# silences <next's lines> (FB-7 B4): the loop's word of it in dm-report.txt, once while it stands
silences() { f=$W/dm-loop.unlabelled; v=$(printf '%s\n' "$1" | sed -n 's/^unlabelled //p' | head -n 1)   # FP-P4 §9: the unlabelled line, once while it stands
  if [ -z "$v" ]; then rm -f "$f"; elif [ ! -f "$f" ]; then echo "$(now) $v tickets carry no DevAgent's label: ViD labels them from its running /vid run, which may not be running." >> "$W/dm-report.txt"; : > "$f"; fi
  f=$W/dm-loop.silent; v=$(printf '%s\n' "$1" | sed -n 's/^vid-silent //p'); [ -n "$v" ] || { rm -f "$f"; return 0; }
  printf '%s\n' "$v" | while read -r n m; do grep -qx "$n" "$f" 2>/dev/null || echo "$(now) ViD has not answered #$n for $m minutes: its session may have stopped. Look at the conversation that runs /vid run." >> "$W/dm-report.txt"; done
  printf '%s\n' "$v" | cut -d' ' -f1 > "$f"; }
# calls <next's lines>: the first line that calls for work; FP-P4 §2: a merge line before any other; then a setup line (AUTO-START R1), before the next long run; FP-P4 §6, §10: quiet and release call for work
calls() { { printf '%s\n' "$1" | grep -E '^merge ' || true; printf '%s\n' "$1" | grep -E '^setup ' || true; printf '%s\n' "$1" | grep -E '^(claim|work|not-yet|merge|quiet|release) ' || true; } | head -n 1; }
# waits <next's lines> (DEVAGENT-COMMS §6.1 item 4): something is waited on: a wait line that is not its board's, whose own next keeps in .board; a board stands for good
waits() { [ -f "$W/.board" ] || : > "$W/.board"; printf '%s\n' "$1" | grep '^wait ' | grep -qvxF -f "$W/.board"; }
# newsilent <next's lines> (FB-8 E4): a vid-silent ticket the wait has not returned yet is among them; those that stand are kept where the loop keeps its own, dm-loop.silent
newsilent() { f=$W/dm-loop.silent; v=$(printf '%s\n' "$1" | sed -n 's/^vid-silent \([0-9]*\) .*/\1/p'); [ -n "$v" ] || { rm -f "$f"; return 1; }; r1=1; for n in $v; do grep -qx "$n" "$f" 2>/dev/null || r1=0; done; printf '%s\n' "$v" > "$f"; return "$r1"; }
# waited <seconds> <what>: this wait's record, .waits/<pid>, `<when it ends at the latest> <what> <the conversation it wakes>`: while it lives the Stop hook lets the turn end beside it
# (hooks/devagent-stop.sh). The wait ends with that conversation, so one opened again is never told that a wait runs which cannot wake it. The records of waits that are gone, or past their end, go with it; .waits is never saved to the notes.
# It writes its own before it looks for another: of two begun at once both may give way, never both wait. A tool that wakes no conversation (WAKES) has none: its wait is run in the foreground
waited() { [ -n "$WAKES" ] || return 0; mkdir -p "$W/.waits"; w_n=$(date +%s); for w_f in "$W"/.waits/*; do [ -f "$w_f" ] || continue; w_u=$(sed -n '1s/^\([0-9][0-9]*\) .*/\1/p' "$w_f" 2>/dev/null) || true
    [ "$w_n" -le $((${w_u:-0} + 120)) ] && kill -0 "${w_f##*/}" 2>/dev/null || rm -f "$w_f"; done; echo "$((w_n + $1)) $2 ${CLAUDE_PID:--}" > "$W/.waits/$$"
  w_l=$(grep -l " $2 ${CLAUDE_PID:--}\$" "$W"/.waits/* 2>/dev/null | grep -v "/$$\$" | head -n 1 || true); [ -z "$w_l" ] || { rm -f "$W/.waits/$$"; echo "waiting already, pid ${w_l##*/}: end the turn"; exit 0; }; }
# upd (SELF-UPDATE R7): the plugin's look for a new version, for a conversation's DevAgent; its lines, or nothing. It never fails
upd() { ! conv "$N" || [ ! -f "$ROOT/checks/update.sh" ] || (cd "$W" && sh "$ROOT/checks/update.sh" look 2> /dev/null 9>&-) || true; }
# next_wait (FB-8 E4): a read that fails is tried again at the next tick, as the loop tries it; the last one failing is the wait's failure
# With --long, 1800: for a conversation that runs it in the background and ends its turn beside it
next_wait() { [ -n "$(key repo)" ] || die "no repo: in $N"; e=$(($(date +%s) + ${DM_SELFTEST_NEXT:-$1})); n_u=''; while :; do r=0; [ -n "$n_u" ] || n_u=$(upd); X=$(cmd_next) || r=1; n_l=$(climit); [ -z "$n_u$n_l" ] || break; [ "$r" = 1 ] || { q=0; newsilent "$X" || q=1; [ "$q" = 1 ] && [ -z "$(calls "$X")" ] && ! printf '%s\n' "$X" | grep -qE '^(stop|end) '; } || break
    vkick; t=$((e - $(date +%s))); [ "$t" -gt 0 ] || break; [ "$1" -le 540 ] || [ -z "${CLAUDE_PID:-}" ] || kill -0 "$CLAUDE_PID" 2>/dev/null || break; [ "$t" -lt "${DM_TICK:-60}" ] || t=${DM_TICK:-60}; sleep "$t"; done; [ -z "$n_u" ] || printf '%s\n' "$n_u"; nlines; }
# climit, nlines (AUTO-START R8): the time limit's line for a conversation's next, and next's lines with it: its stop alone, its warning before them, neither
# beside an `end` or a `stop` of theirs; a read that failed is no reason to hold it back
climit() { ! conv "$N" || tlim; }
nlines() { if [ "$r" != 0 ]; then [ -n "$n_l" ] || return 1; X=''; fi; ! printf '%s\n' "$X" | grep -qE '^(stop|end) ' || n_l=''; case $n_l in 'stop '*) X='' ;; esac; { printf '%s\n' "$n_l"; printf '%s\n' "$X"; } | grep . || true; }
# --- the time limit (AUTO-START R8): one way for the loop and for a conversation, whose own next, waiting or not, start and done ask it; the reads beside a helper do not ---
# dm-tlim, never saved to the notes, four lines: the start's time; the job note it was given, empty for a name; the limit kept, a named start's from the first read
# that has one, so a manifest changed never moves it (a job note's is read each time); and `<limit> <when>`, once the warning was shown
tl() { sed -n "$1p" "$W/dm-tlim" 2>/dev/null || true; }
tset() { for t_i in 1 2 3 4; do if [ "$t_i" = "$1" ]; then printf '%s\n' "$2"; else printf '%s\n' "$(tl "$t_i")"; fi; done > "$W/dm-tlim.$$" && mv -f "$W/dm-tlim.$$" "$W/dm-tlim"; }
# tstart [<job note>]: a start, from which the seconds count again
tstart() { rm -f "$W/dm-tlim"; tset 1 "$(date +%s)"; [ -z "${1:-}" ] || tset 2 "$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1")"; }
# tsay <climit's line>: said by start or done, and a warning counted as shown, as next counts its own
tsay() { [ -z "$1" ] || echo "$1"; case $1 in stops-soon*) twarned ;; esac; }
tnum() { key time-limit | tr -d ' \r' | sed 's/^0*\([0-9]\)/\1/'; }
# tlim: nothing, or `stops-soon <minutes> — <the words>` in the last hour (of a limit under two hours, its last half) until twarned says it was shown, or, once that
# is as long ago as that hour, `stop the time limit: <seconds>s`: a clock that jumped past the limit warns first, too. reg keeps the limit
tlim() { [ -s "$W/dm-tlim" ] || tstart; t_l=$(tl 3); [ -n "$t_l" ] || t_l=$(tnum)
  t_0=$(tl 1); case $t_0:$t_l in :*|*:|*[!0-9:]*) return 0 ;; esac; t_w=3600; [ "$t_l" -ge 7200 ] || t_w=$((t_l / 2)); t_n=$(date +%s); [ $((t_n - t_0)) -ge $((t_l - t_w)) ] || return 0
  t_a=$(tl 4 | sed -n "s/^$t_l //p"); if [ -n "$t_a" ]; then [ $((t_n - t_a)) -lt "$t_w" ] || echo "stop the time limit: ${t_l}s"; return 0; fi
  tsoon "$t_w"; }
# tsoon <seconds left>, in tlim: the warning. tstill: for a view of the loop opened after it was written, with what is left of it
tsoon() { t_m=$((($1 + 59) / 60)); t_o=almost; [ $((t_n - t_0)) -lt "$t_l" ] || t_o=over
  echo "stops-soon $t_m — I have run for $t_o $(tspan "$t_l") and stop in $(tpl "$t_m" minute), as set. Nothing is lost. To start me again after that, type $(tline) in this folder."; }
tstill() { t_a=$(tl 4); [ -n "$t_a" ] || return 0; t_l=${t_a% *}; t_a=${t_a#* }; t_0=$(tl 1); t_n=$(date +%s); t_w=3600; [ "$t_l" -ge 7200 ] || t_w=$((t_l / 2)); t_w=$((t_a + t_w - t_n)); [ "$t_w" -gt 0 ] || t_w=0; t_s=$(tsoon "$t_w"); echo "stops-soon: $(now) ${t_s#* — }"; }
twarned() { t_l=$(tl 3); tset 4 "${t_l:-$(tnum)} $(date +%s)"; }
tpl() { if [ "$1" = 1 ]; then echo "1 $2"; else echo "$1 $2s"; fi; }
tspan() { if [ "$1" -ge 86400 ] && [ $(($1 % 86400)) = 0 ]; then tpl $(($1 / 86400)) day; elif [ "$1" -ge 7200 ]; then tpl $((($1 + 1800) / 3600)) hour; else tpl $((($1 + 59) / 60)) minute; fi; }
# tline: the line that starts this DevAgent again, typed in a conversation in its work folder (SV, the harness's)
tline() { if [ -n "$(key token)" ]; then t_k=$(key name); case $t_k in *[!A-Za-z0-9._-]*) t_k=$(sq "$t_k") ;; esac; echo "$SV $(key repo) $t_k"; else t_k=$(tl 2); echo "$SV $(sq "${t_k:-$N}")"; fi; }
# tover <a stop's words>: what to tell the person at the time limit's stop; nothing at another
tover() { t_s=$(printf '%s\n' "$1" | sed -n 's/^the time limit: \([0-9][0-9]*\)s$/\1/p'); [ -n "$t_s" ] || return 0; t_s=$(tspan "$t_s"); case $t_s in '1 '*) t_v=is ;; *) t_v=are ;; esac
  echo "DevAgent has stopped: its $t_s $t_v over. Nothing is lost; what was open goes on after a start. Type $(tline) in this folder."; }
# oneday <job note>: a job note that keeps the default of before, told once a folder
oneday() { [ "$(sed -n 's/^time-limit:[[:space:]]*//p' "$1" | head -n 1 | tr -d ' \r')" = 86400 ] || return 0; o_w='time-limit: is one day, the old default. Write 604800 for 7 days.'
  grep -qF "$o_w" "$W/dm-report.txt" 2>/dev/null || { echo "$o_w"; echo "$(now) $o_w" >> "$W/dm-report.txt"; }; }
# sig <line>: the line and the tickets' records. A line can come back with a new head or decision after a pass that moved it; a pass that moved nothing leaves this as it was, its model: lines (led) aside
sig() { { printf '%s\n' "$1"; cat "$W"/tickets/*.txt 2>/dev/null | grep -v '^model: ' || true; } | cksum; }
halt() { trap '' TERM INT; LS=stopped; LW=$1; echo "$(now) the loop stopped: $1" >> "$W/dm-report.txt"; date +%s >> "$W/dm-loop.start"; for i in $(agents); do a=$W/agents/$i; [ -d "$a/done" ] || ! runs "$a" || : > "$a/notry"; [ ! -f "$a/pid" ] || stop_ "$a"; done; for r in "$W"/runs/*/; do [ -f "$r/pid" ] && [ ! -f "$r/exit" ] || continue; sh "$ROOT/devagent/test-manager/run.sh" stop "${r%/}" 2>/dev/null || true; done; said "$1"; notes_save; vlast; rm -f "$W/dm-claimed"; exit 0; }
# haltq <why> (PD §3): the end the registry gives (the name dropped, a job note's start where a registry is, a retirement said): the line in
# dm-report.txt and the notes saved, but no stopped report and no `vid: stopped`, which ViD would read as the stop of a DevAgent it routes to
haltq() { trap '' TERM INT; LS=stopped; LW=$1; echo "$(now) the loop stopped: $1" >> "$W/dm-report.txt"; date +%s >> "$W/dm-loop.start"; for i in $(agents); do a=$W/agents/$i; [ -d "$a/done" ] || ! runs "$a" || : > "$a/notry"; [ ! -f "$a/pid" ] || stop_ "$a"; done; notes_save; vdrop; rm -f "$W/dm-claimed"; exit 0; }
# hasmain <url> (PD §2.4): the code repository has main. Before it has, no branch is pushed to it (GitHub keeps the first as its default branch), and
# that is said once in dm-report.txt (1); a read that fails or is stopped is 2, a no for this save alone, which a save tells as a failed one
hasmain() { [ ! -f "$W/clones/dm/.git/dm-main" ] || return 0; x=$(git ls-remote "$1" refs/heads/main 2>/dev/null) || return 2
  if [ -n "$x" ]; then : > "$W/clones/dm/.git/dm-main" 2>/dev/null || true; return 0; fi
  grep -qF ' the code repository has no main yet:' "$W/dm-report.txt" 2>/dev/null || echo "$(now) the code repository has no main yet: DevAgent's notes and stopped reports wait until it has; the skeleton's ticket pushes main's first commit" >> "$W/dm-report.txt"; return 1; }
# nbr (PD §3): the notes branch, vid-dev/notes, or vid-dev/notes-<token> for a named start
nbr() { t=${TK:-$(key token)}; echo "vid-dev/notes${t:+-$t}"; }
# said <why> (v0.26.10.28.6, R3): a stop said where ViD reads it, open work or none. The stopped report, `stopped-<k>/results.txt` (by: DM, the stop's
# words as dm-report.txt has them), on its own branch vid-results/stopped-<k>, made with no work tree; then `vid: stopped <why>` on each open issue
# labelled for ViD's work that holds a claim or a start of this dev side. Each failure is a line of dm-report.txt, never a second halt
# PD §3: a named start's report is stopped-<token>-<k>, k over that exact form, and `vid: stopped` goes on each issue whose earliest mark is its own;
# PD §2.4: no report while the code repository has no main
said() { C=$W/clones/dm; U=$(git -C "$C" remote get-url origin 2>/dev/null) || { echo "$(now) the stop could not be said: no clone of the repository" >> "$W/dm-report.txt"; return 0; }; TK=$(key token); s=stopped${TK:+-$TK}
  s_hm=0; hasmain "$U" || s_hm=$?; [ "$s_hm" != 2 ] || { echo "$(now) the stopped report was not pushed: the code repository could not be read" >> "$W/dm-report.txt"; net_tell 'the stopped report was not pushed: the code repository could not be read'; }
  if [ "$s_hm" = 0 ]; then k=$(git -C "$C" ls-remote --heads "$U" "vid-results/$s-*" 2>/dev/null | sed -n "s|.*refs/heads/vid-results/$s-\([0-9][0-9]*\)\$|\1|p" | sort -n | tail -n 1); k=$((${k:-0} + 1)); id=$s-$k
  r=$(printf 'by: DM\nstopped: %s\nat: %s\n' "$1" "$(now)" | git -C "$C" hash-object -w --stdin) && t=$(printf '100644 blob %s\tresults.txt\n' "$r" | git -C "$C" mktree) && t=$(printf '040000 tree %s\t%s\n' "$t" "$id" | git -C "$C" mktree) \
    && c=$(git -C "$C" -c user.name='DevAgent DM' -c user.email=dev@devagent.invalid commit-tree "$t" -m "$id" -m 'Role: DM') && git -C "$C" push -q "$U" "$c:refs/heads/vid-results/$id" 2>/dev/null \
    || echo "$(now) the stopped report could not be pushed" >> "$W/dm-report.txt"; fi
  R=$(key repo); P=$(key labels-prefix); [ -n "$R" ] || return 0
  gh issue list -R "$R" --state open --limit 1000 --search "$(wsr)" --json number,labels,comments,updatedAt,body --jq "$DMIQ" > "$W/.said.$$" 2>/dev/null || { rm -f "$W/.said.$$"; echo "$(now) the open issues could not be read to say the stop" >> "$W/dm-report.txt"; return 0; }
  printf 'vid: stopped %s\nby: DM\n' "$1" > "$W/.said.$$.c"
  for n in $(if [ -n "$TK" ]; then awk -F'\t' -v l=",${P}ticket," -v u=",${P}run," -v g=",${P}grade," -v y=",${P}deploy," '(index("," $2 ",", l) || index("," $2 ",", u) || index("," $2 ",", g) || index("," $2 ",", y)) { print $1 }' "$W/.said.$$" | while read -r x; do
      [ "$(awk -F'\t' -v n="$x" '$1 == n { print $3 }' "$W/.said.$$" | tr '\001' '\n' | emark "$x")" != "$TK" ] || echo "$x"; done
    else awk -F'\t' -v l=",${P}ticket," -v u=",${P}run," -v g=",${P}grade," -v y=",${P}deploy," '(index("," $2 ",", l) || index("," $2 ",", u) || index("," $2 ",", g) || index("," $2 ",", y)) { m = split($3, c, "\001"); for (i = 1; i <= m; i++) if (c[i] == "vid: claimed" || c[i] == "vid: started") { print $1; break } }' "$W/.said.$$"; fi); do
    gh issue comment "$n" -R "$R" --body-file "$W/.said.$$.c" > /dev/null 2>&1 || { echo "$(now) the stop could not be said on #$n" >> "$W/dm-report.txt"; [ -z "$NETW" ] || break; }; done; rm -f "$W/.said.$$" "$W/.said.$$.c"; }
# DevAgent's own records on vid-dev/notes of the code repository (v0.26.10.25.1 R9), so a lost folder comes back: saved each tick of a pass, at its end and at a halt, a commit only when something changed;
# BL2-1 D1: and at any tick or conversation step where live.txt or runs.txt changed
# PD §3: a named start's on vid-dev/notes-<token>; PD §2.4: nothing while the code repository has no main
# envl <folder> [<file for what is left out>]: the test environment, what the dev setup record's command lines run in the work folder (by the path
# its kept note names, and its own): each file so named, and the files of each folder, less node_modules and .git. Left out, each named in the
# file given, one a line: what holds a secret, by its name or by a private key in its text; a folder of over 500 files; and a file a command
# line runs outside the work folder, which another computer has not (a system's own program and ViD's plugin are no such file)
envl() { e_o=${2:-/dev/null}; [ -f "$1/dev-setup.txt" ] || return 0; e_w=$(cd "$1" && pwd -P); e_n=$(workof "$1/dm-note.txt" 2>/dev/null)
  tr -d '\r' < "$1/dev-setup.txt" | grep -E '^[a-z-]+: ' | grep -vE "$NPRIV" | EA="$e_w/" EB="${e_n%/}/" awk 'BEGIN { p[1] = ENVIRON["EA"]; p[2] = ENVIRON["EB"]; for (k = 1; k <= 2; k++) { p[k + 2] = p[k]; if (!gsub(/ /, "\001", p[k + 2])) p[k + 2] = "" } }
    { sub(/^[a-z-]+: */, ""); gsub(/\\ /, "\001"); for (k = 1; k <= 4; k++) if (length(p[k]) > 1) { s = $0; o = ""
        while (i = index(s, p[k])) { o = o substr(s, 1, i - 1); q = i > 1 ? substr(s, i - 1, 1) : ""; s = substr(s, i + length(p[k])); x = s
          if ((q == "\"" || q == "'"'"'") && (j = index(s, q))) { x = substr(s, 1, j - 1); s = substr(s, j); sub(/\/.*/, "", x) } else { q = ""; sub(/[\/ \t"'"'"'`;|&()<>=:,].*/, "", x) }
          gsub(/\001/, " ", x); if (x != "" && !(x in S)) { S[x] = 1; print "in " x } if (q == "") sub(/^[^ \t"'"'"'`;|&()<>=:,]*/, "", s) } $0 = o s }
      n = split($0, a, /[ \t"'"'"'`;|&()<>=:,]+/); for (j = 1; j <= n; j++) if (a[j] ~ /^\/./ && !(a[j] in O)) { O[a[j]] = 1; print "out " a[j] } }' > "$W/.envl.$$"
  while read -r e_k e_x; do case $e_k:$e_x in in:.*|in:runs|in:clones|in:view|in:export|in:agents|in:jobs|in:grades|in:tickets|in:production|in:staging|in:rehearsal|in:faults|in:others) ;;
      in:*) if [ -f "$1/$e_x" ]; then echo "$e_x"; elif [ -d "$1/$e_x" ]; then ( cd "$1" && find "$e_x" \( -name node_modules -o -name .git \) -prune -o -type f -print | head -n 501 ) > "$W/.envf.$$"
          if [ "$(grep -c . "$W/.envf.$$")" -gt 500 ]; then echo "$e_x/, over 500 files" >> "$e_o"; else cat "$W/.envf.$$"; fi; fi ;;
      out:/bin/*|out:/sbin/*|out:/usr/*|out:/opt/*|out:/dev/*|out:/etc/*|out:/System/*|out:/Library/*|out:/Applications/*|out:/nix/*|out:"$ROOT"/*|out:*/.claude/*) ;;
      out:*) [ ! -f "$e_x" ] || echo "${e_x##*/}, outside the work folder" >> "$e_o" ;; esac; done < "$W/.envl.$$" | nosec "$1" "$e_o"; rm -f "$W/.envl.$$" "$W/.envf.$$"; }
# nosec <folder> <file for what is left out>: the paths it reads, less each that holds a secret, and each over 1 MB, which no save takes and is not read here
nosec() { while IFS= read -r e_f; do case ${e_f##*/} in .env*|*.pem|*.key|*.p12|id_*) echo "$e_f, a secret" >> "$2" ;; *) printf '%s\n' "$e_f" ;; esac; done > "$W/.envn.$$"; [ -s "$W/.envn.$$" ] || { rm -f "$W/.envn.$$"; return 0; }
  ( cd "$1" && LC_ALL=C tr '\n' '\0' < "$W/.envn.$$" | LC_ALL=C xargs -0 sh -c 'find "$@" -prune -type f -size +1048576c -print' x 2>/dev/null ) > "$W/.envk.$$" || true
  if [ -s "$W/.envk.$$" ]; then sed 's/$/, over 1 MB/' "$W/.envk.$$" >> "$2"; grep -vxFf "$W/.envk.$$" "$W/.envn.$$" > "$W/.envm.$$" || true; mv "$W/.envm.$$" "$W/.envn.$$"; fi
  ( cd "$1" && LC_ALL=C tr '\n' '\0' < "$W/.envn.$$" | LC_ALL=C xargs -0 grep -laE -e '-----BEGIN ([A-Z0-9]+ )*PRIVATE KEY' /dev/null 2>/dev/null ) > "$W/.envk.$$" || true
  sed 's/$/, a secret/' "$W/.envk.$$" >> "$2"; if [ -s "$W/.envk.$$" ]; then grep -vxFf "$W/.envk.$$" "$W/.envn.$$" || true; else cat "$W/.envn.$$"; fi; rm -f "$W/.envn.$$" "$W/.envk.$$"; }
# nlist <folder> [<file for what is left out>] (ENGINEERS-WATCH EW-7.1): the records a save commits and notes_back restores, one path a line, the one list: the job note, the
# registry's number, the dev setup record, agents.txt, tickets/, each ticket's settled doubts (doubts-<n>.txt), known-limits.txt, dm-report.txt (a save keeps its newest lines, under 1 MB), live.txt and runs.txt (BL2-1 D1), again-seen, the test files that failed in company and passed alone (run.sh), and the
# deployer's state, production/, staging/ and rehearsal/: their markers (live, down, hosted) and, of each instance folder those name, commit, prev,
# backup, addr and port, never a checkout, data, a backup, a dump or a log; each ticket's requests-, cases- and no-red- lists, faults/ and the test environment (envl),
# so a DevAgent that moves to another computer can run its tests there. Nothing else is ever committed; a record a role file adds joins the list here
nlist() { ( cd "$1" 2>/dev/null || exit 0; for f in dm-note.txt dm-registry.txt dev-setup.txt agents.txt known-limits.txt dm-report.txt live.txt runs.txt again-seen doubts-[0-9]*.txt; do [ ! -f "$f" ] || echo "$f"; done
  [ ! -d tickets ] || find tickets -type f | LC_ALL=C sort
  for s in production staging rehearsal; do for m in live down hosted; do [ ! -f "$s/$m" ] || echo "$s/$m"; done
    cat "$s/live" "$s/down" "$s/hosted" 2>/dev/null | tr -d '\r' | LC_ALL=C sort -u | while IFS= read -r i; do case $i in ''|.*|*/*) continue ;; esac
      for x in commit prev backup addr port; do [ ! -f "$s/$i/$x" ] || echo "$s/$i/$x"; done; done; done )
  { ( cd "$1" 2>/dev/null || exit 0; for f in requests-*.txt cases-*.txt no-red-*.txt; do [ ! -f "$f" ] || echo "$f"; done; [ ! -d faults ] || find faults -type f | LC_ALL=C sort ) | nosec "$1" "${2:-/dev/null}"; envl "$@"; } | awk '!S[$0]++'; }
# EW-7.1: the save is made on the notes head as GitHub holds it, fetched before each save, so a refused commit never stays in the history; a listed
# file over 1 MB is left out of that save, its message `dev notes — left out: <file>`. EW-7.2: a save refused, or that left a file out, is said once on
# the open ticket the pass works (ntell); the next whole save is heard on each ticket told (nsaved). Its index is made afresh from the list at each save
# BL2-1 D1: one save at a time in the work folder (nlock), as a run's end in a conversation saves beside the conversation's own steps; what
# DevAgent alone knows is worked out under the lock (livew), so the read of the run folders, live.txt's rewrite, runs.txt's append and its fold
# are one process's at a time; a lock whose holder is gone, or is this process, is taken over,
# and so is one that names nobody (no pid, or an empty one) once its folder is unchanged for over a minute; one held past 120 s skips this save
# Phase 8 part 8: a save is bounded. nbud sets its budget, DM_SAVE (60 s), for the lock's wait and its own GitHub calls (net.sh's NET_U), and
# the posts' (npost, DM_POST, 30 s) for ntell's and nsaved's, each tried once; `nbud end` ends both with the save
notes_save() { nbud; nlock || { nbud end; return 0; }; livew; n_rc=0; nsave || n_rc=$?; rm -rf "$W/.notes.lock"; nbud end; vkick; return "$n_rc"; }
nbud() { NET_US=''; NPU=''; if [ -z "${1:-}" ]; then NET_U=$(($(date +%s) + ${DM_SAVE:-60})); NET_UB="the notes save's ${DM_SAVE:-60} s"; else NET_U=''; NET_UB=''; fi; }
npost() { p_u=$NET_U; p_b=$NET_UB; p_s=$NET_US; [ -n "${NPU:-}" ] || NPU=$(($(date +%s) + ${DM_POST:-30})); NET_U=$NPU; NET_UB="the posts' ${DM_POST:-30} s"; NET_US=''; NET_R1=1; }
npend() { NET_U=$p_u; NET_UB=$p_b; NET_US=$p_s; NET_R1=''; }
nlock() { l_k=0; while ! mkdir "$W/.notes.lock" 2>/dev/null; do l_h=$(cat "$W/.notes.lock/pid" 2>/dev/null || true)
    if [ -n "$l_h" ] && { [ "$l_h" = $$ ] || ! rsays is "$l_h" "$W/.notes.lock/at"; } || { [ -z "$l_h" ] && [ -n "$(find "$W/.notes.lock" -prune -mmin +1 2>/dev/null)" ]; }; then rm -rf "$W/.notes.lock"; continue; fi
    l_k=$((l_k + 1)); if [ "$l_k" -ge 120 ] || { [ -n "$NET_U" ] && [ "$(date +%s)" -ge "$NET_U" ]; }; then net_say "the notes save was skipped: another save in this folder held the lock (pid ${l_h:-?}); the next save makes it"; return 1; fi; sleep 1; done
  sh "$ROOT/devagent/test-manager/run.sh" stamp $$ > "$W/.notes.lock/at" 2>/dev/null || true; echo $$ > "$W/.notes.lock/pid"; }
# lsync [stop] (BL2-1 D1): under the lock, live.txt and runs.txt worked out, and saved when either differs from the notes as GitHub last held them
# (a save that failed is tried again); with stop, nothing when live.txt says stopped once the lock is taken (dm.sh live: a stop stands)
lsync() { nbud; nlock || { nbud end; return 0; }; if [ -z "${1:-}" ] || [ "$(sed -n 1p "$W/live.txt" 2>/dev/null | cut -f2)" != stopped ]; then livew; ! lchg || nsave || true; fi; rm -rf "$W/.notes.lock"; nbud end; vkick; }
lchg() { [ -d "$W/.notes.git" ] || return 0; for l_f in live.txt runs.txt; do [ -f "$W/$l_f" ] || continue; l_a=$(git --git-dir="$W/.notes.git" rev-parse -q --verify "refs/heads/notes:$l_f" 2>/dev/null) || return 0
    [ "$l_a" = "$(git --git-dir="$W/.notes.git" hash-object -- "$W/$l_f" 2>/dev/null)" ] || return 0; done; return 1; }
# livew (BL2-1 D1): live.txt rewritten whole, tab-separated: `state <working|waiting|stopped> <since> <why or -> <the folder's id>`; then, but under a stop, `agent <role>
# <ticket or -> <started>` for each agent alive now (runs: in the loop by its pid, in a conversation until its done/), in start order, and `run <run folder>
# <ask> <started>` for each run going now: run.txt with no end, no exit, and its pid the process its stamp names (rsame). LS is the loop's state and LW
# its stop's words; with no LS, a conversation's: working while an agent of its is not done, else waiting. `since` stays while the state does.
# runs.txt: a line for each run that ended, appended once (its folder's posted/): `<run folder> <ask> <report or -> <started> <ended> <seconds> <exit>`,
# or `gone` as its exit and the time it was seen gone as its end, for a run with a pid, no end, no exit and its process dead. Only a folder whose runner
# wrote run.txt counts. After the seven stand the fields of the run's `measure` (run.sh, MEASX), one `-` for a run with none. Past 2,000 run lines the oldest are folded into the first line, `before <count> <seconds>`, so it stays under the 1 MB save limit
LS=''; LW=''
isot() { date -u -r "$1" '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date -u -d "@$1" '+%Y-%m-%dT%H:%M:%SZ'; }
rtv() { sed -n "s/^$2 //p" "$1/run.txt" 2>/dev/null | head -n 1 | tr -d '\r\t'; }
# isec <from> <to>: the seconds between two of the records' UTC times
isec() { awk -v a="$1" -v b="$2" 'function e(t,  y, m) { y = substr(t, 1, 4) + 0; m = substr(t, 6, 2) + 0; if (m <= 2) { y--; m += 12 }
    return ((365 * y + int(y / 4) - int(y / 100) + int(y / 400) + int((153 * (m - 3) + 2) / 5) + substr(t, 9, 2)) * 86400 + substr(t, 12, 2) * 3600 + substr(t, 15, 2) * 60 + substr(t, 18, 2)) }
  BEGIN { s = e(b) - e(a); print (s < 0 ? 0 : s) }'; }
livew() { [ -d "$W" ] || return 0; l_n=$(now); l_s=$LS; if [ -z "$l_s" ]; then l_s=waiting; for l_i in $(agents); do [ ! -f "$W/agents/$l_i/mode" ] || [ -d "$W/agents/$l_i/done" ] || l_s=working; done; fi
  l_w=-; [ "$l_s" != stopped ] || l_w=$(printf '%s' "${LW:--}" | tr '\t\r\n' '   '); l_o=$(sed -n 1p "$W/live.txt" 2>/dev/null | tr -d '\r')
  l_t=$l_n; [ "$l_s" = stopped ] || [ "$(printf '%s\n' "$l_o" | cut -f1-2)" != "state$TAB$l_s" ] || l_t=$(printf '%s\n' "$l_o" | cut -f3)
  l_d=$(fid) || l_d=-; { printf 'state\t%s\t%s\t%s\t%s\n' "$l_s" "$l_t" "$l_w" "$l_d"; [ "$l_s" = stopped ] || {
    for l_i in $(agents); do l_a=$W/agents/$l_i; runs "$l_a" || continue; printf '%s %s\n' "$(cat "$l_a/start" 2>/dev/null || echo 0)" "$l_i"; done | sort -n -k1,1 | while read -r l_e l_i; do
      printf 'agent\t%s\t%s\t%s\n' "$(cat "$W/agents/$l_i/role" 2>/dev/null || echo -)" "$(cat "$W/agents/$l_i/ticket" 2>/dev/null || echo -)" "$(isot "$l_e")"; done
    for l_r in "$W"/runs/*/; do l_r=${l_r%/}; [ -f "$l_r/run.txt" ] && [ -f "$l_r/pid" ] && [ ! -f "$l_r/exit" ] && [ -z "$(rtv "$l_r" ended)" ] && rsame "$l_r" || continue
      printf 'run\t%s\t%s\t%s\n' "${l_r##*/}" "$(rtv "$l_r" ask)" "$(rtv "$l_r" started)"; done; }; } > "$W/live.txt.$$" && mv "$W/live.txt.$$" "$W/live.txt"
  for l_r in "$W"/runs/*/; do l_r=${l_r%/}; [ -f "$l_r/run.txt" ] && [ ! -d "$l_r/posted" ] || continue; l_e=$(rtv "$l_r" ended)
    if [ -n "$l_e" ]; then l_x=$(rtv "$l_r" exit); l_p=$(rtv "$l_r" report); elif [ -f "$l_r/pid" ] && [ ! -f "$l_r/exit" ] && ! rsame "$l_r"; then l_e=$l_n; l_x=gone; l_p=-; else continue; fi
    l_t=$(rtv "$l_r" started); mkdir "$l_r/posted" 2>/dev/null || continue; l_m=$(sed -n 1p "$l_r/measure" 2>/dev/null | tr -d '\r' || true)
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "${l_r##*/}" "$(rtv "$l_r" ask)" "${l_p:--}" "${l_t:--}" "$l_e" "$(isec "${l_t:-$l_e}" "$l_e")" "${l_x:-?}" "${l_m:--}" >> "$W/runs.txt"; done
  [ -f "$W/runs.txt" ] || return 0; l_c=$(grep -cv "^before$TAB" "$W/runs.txt" || true); [ "${l_c:-0}" -gt 2000 ] || return 0
  awk -F'\t' -v OFS='\t' -v k=$((l_c - 2000)) '$1 == "before" { b += $2; s += $3; next } { if (++n <= k) { b++; s += $6 } else o[++m] = $0 } END { print "before", b + 0, s + 0; for (i = 1; i <= m; i++) print o[i] }' "$W/runs.txt" > "$W/runs.txt.$$" && mv "$W/runs.txt.$$" "$W/runs.txt"; }
# measure [<runs.txt>] (VID-98): the runs' measures added up, all and the newest 50. kn: a field known, a number; ad: added up by name, its runs counted; a rate is of the runs that have both its figures
cmd_measure() { m_f=${1:-$W/runs.txt}; [ -f "$m_f" ] || die "no $m_f: no test run has ended here"
  tr -d '\r' < "$m_f" | awk -F'\t' 'function kn(i) { return $i ~ /^[0-9.]+$/ } function ad(k, i) { if (kn(i)) { V[k] += $i; N[k]++ } } function h(k) { return N[k] ? sprintf("%.1f", V[k] / 3600) " (" N[k] ")" : "- (0)" }
    function rate(k) { return V[k "b"] > 0 ? sprintf("%.1f", V[k "a"] / V[k "b"]) " (" N[k "a"] ")" : "- (0)" }
    $1 == "before" { B += $2; next } NF < 7 { next } { o[++n] = $0 }
    function say(from, name,   i, j, k, x, b) { split("", V); split("", N); split("", G); split("", GS); split("", Y); split("", YS)
      for (i = from; i <= n; i++) { $0 = o[i]; ad("t", 8); ad("c", 9); ad("wp", 21); ad("wm", 22); if (kn(8) && kn(9)) { ad("aa", 8); ad("ab", 9) } if (kn(8) && kn(14)) { ad("la", 8); ad("lb", 14) }
        ad("one", 15); if (kn(15) && $16 != "-") { ad("not", 15); Y[$16]++; YS[$16] += $15 } ad("few", 17); ad("mem", 18); ad("st", 19); ad("idle", 20); if (kn(12) && $13 != "-") { G[$13]++; GS[$13] += $12 } }
      printf "%s: %d read\n  hours of tests %s, on the clock %s, waited before %s for an environment, %s for memory\n", name, n - from + 1, h("t"), h("c"), h("wp"), h("wm")
      printf "  at once %s; with no limit on environments %s\n  hours lost: %s one behind another, %s of them in runs not cut", rate("a"), rate("l"), h("one"), h("not")
      for (x = " ("; ; x = ", ") { b = ""; for (k in Y) if (b == "" || YS[k] > YS[b] || (YS[k] == YS[b] && k < b)) b = k; if (b == "") break; printf "%s%s %.1f (%d)", x, b, YS[b] / 3600, Y[b]; delete Y[b] } if (x != " (") printf ")"
      printf "; %s too few environments; %s memory; %s starts, stops and second tries; idle %s\n", h("few"), h("mem"), h("st"), h("idle")
      for (j = 1; j <= 5; j++) { b = ""; for (k in G) if (b == "" || G[k] > G[b] || (G[k] == G[b] && (GS[k] > GS[b] || (GS[k] == GS[b] && k < b)))) b = k; if (b == "") break
        printf "  longest in %d: %s, %.1f minutes on average\n", G[b], b, GS[b] / G[b] / 60; delete G[b] } }
    END { print "hours; after each figure, in brackets, the runs it is known of" (B ? "; " B " older runs are folded, their figures gone" : ""); say(1, "all runs"); if (n > 50) say(n - 49, "the newest 50 runs") }'; }
# ngit: the local notes repository, its HEAD the notes, kept at what GitHub holds (made as before)
# An index an older version left there goes first: git's fetch reads it, and fails on a corrupt one
ngit() { rm -f "$W/.notes.git/index" "$W/.notes.git/save-list"; [ -d "$W/.notes.git" ] || { git init -q --bare "$W/.notes.git" && git --git-dir="$W/.notes.git" config core.bare false && git --git-dir="$W/.notes.git" symbolic-ref HEAD refs/heads/notes; } 2>/dev/null; }
# fid: this work folder's id, made once at random (no machine name, path or user), in dm-folder-id, a file of the folder's own that
# nlist never names, so it is never saved to the notes nor restored from them
fid() { [ -s "$W/dm-folder-id" ] || { f_i=$(od -An -N8 -tx1 /dev/urandom 2>/dev/null | tr -d ' \n'); case $f_i in ????????????????) ;; *) f_i=$(awk -v p=$$ 'BEGIN { srand(); printf "%08x%08x", int(rand() * 4294967295), (p * 2654435761) % 4294967295 }') ;; esac
    printf '%s\n' "$f_i" > "$W/dm-folder-id.$$" && mv -f "$W/dm-folder-id.$$" "$W/dm-folder-id"; } || return 1; sed -n 1p "$W/dm-folder-id"; }
# claim [start|save]: one name, one live copy. The notes' live.txt read as GitHub holds it: working or waiting under another folder's id refuses (1,
# CW the reason), unless OV holds the engineer's own words, which the claim records in dm-report.txt; working or waiting under this folder's id
# goes on, a start's (here, up) with a commit of its own; the words start over the copy the first read found alone, never one that claimed since. Otherwise this folder's id is saved to the notes in a commit whose parent is the very head checked, pushed only while that is still
# the head (never rebuilt on a newer one); a head that moved is read again and judged again. dm-claimed marks a claim made. ViD reads a start from the commit's words (contract M-116), so a save's says that it is one. 2: the notes could
# not be read or claimed; 3: the code repository has no main, so no notes are pushed and the start goes on as before
claim() { CW=''; c_w0='dev notes — the name claimed'; [ "${1:-}" != save ] || c_w0="$c_w0 by a save"; c_n=0; c_k=''; NB=$(nbr); c_u=$(gh repo view "$(key repo)" --json url --jq .url 2>/dev/null) || return 2; c_me=$(fid) || return 2; ngit || return 2; c_g() { git --git-dir="$W/.notes.git" "$@"; }
  while :; do c_x=$(git ls-remote "$c_u" refs/heads/main "refs/heads/$NB" 2>/dev/null) || return 2; printf '%s\n' "$c_x" | grep -q '[[:space:]]refs/heads/main$' || return 3
    c_h=''; c_l=''; if printf '%s\n' "$c_x" | grep -q "[[:space:]]refs/heads/$NB\$"; then c_g fetch -q "$c_u" "+refs/heads/$NB:refs/remotes/claim" 2>/dev/null || return 2
      c_h=$(c_g rev-parse -q --verify refs/remotes/claim) || return 2; c_l=$(c_g show "$c_h:live.txt" 2>/dev/null | sed -n 1p | tr -d '\r'); fi
    c_s=$(printf '%s\n' "$c_l" | cut -f2); c_i=$(printf '%s\n' "$c_l" | cut -f5); c_o=''; [ "$c_n" -gt 0 ] || case $c_s in working|waiting) c_k=$c_i ;; *) c_k=- ;; esac
    case $c_s in working|waiting) if [ "$c_i" = "$c_me" ] && [ "${1:-}" != start ]; then cmine; return 0; fi
      if [ -n "$c_i" ] && [ "$c_i" != "$c_me" ]; then c_w=$(TZ=UTC c_g log -1 --format=%cd --date=format-local:%Y-%m-%dT%H:%M:%SZ "$c_h" 2>/dev/null || echo '?')
        if [ -z "$(printf '%s' "${OV:-}" | tr -d '[:space:]')" ] || [ "$c_k" != "$c_i" ]; then CW="$(key name) runs in another work folder: its notes say $c_s there, last saved at $c_w. Stop it there first; once it is stopped, or its machine is gone, start it again here with your own words: dm.sh here (or up) $(sq "$(key repo)") $(sq "$(key name)") \"<your own words>\""; return 1; fi
        c_o="$(now) started over the copy of another work folder (folder $c_i, its notes $c_s, last saved at $c_w), on the engineer's words: $(printf '%s' "$OV" | tr '\t\r\n' '   ')"; fi ;; esac
    c_t=$W/.notes.git/claim-index; rm -f "$c_t"; if [ -n "$c_h" ]; then GIT_INDEX_FILE=$c_t c_g read-tree "$c_h" || return 2; else GIT_INDEX_FILE=$c_t c_g read-tree --empty || return 2; fi
    if [ -n "$c_h" ] && c_g cat-file -e "$c_h:dev-setup.txt" 2>/dev/null; then c_b=$(c_g show "$c_h:dev-setup.txt" | { grep -vE "$NPRIV" || true; } | c_g hash-object -w --stdin) && GIT_INDEX_FILE=$c_t c_g update-index --add --cacheinfo "100644,$c_b,dev-setup.txt" || return 2; fi
    c_b=$(printf 'state\twaiting\t%s\t-\t%s\n' "$(now)" "$c_me" | c_g hash-object -w --stdin) && GIT_INDEX_FILE=$c_t c_g update-index --add --cacheinfo "100644,$c_b,live.txt" || return 2
    if [ -n "$c_o" ]; then c_b=$({ [ -z "$c_h" ] || c_g show "$c_h:dm-report.txt" 2>/dev/null || true; printf '%s\n' "$c_o"; } | c_g hash-object -w --stdin) && GIT_INDEX_FILE=$c_t c_g update-index --add --cacheinfo "100644,$c_b,dm-report.txt" || return 2; fi
    c_r=$(GIT_INDEX_FILE=$c_t c_g write-tree) && c_c=$(c_g -c user.name='DevAgent DM' -c user.email=dev@devagent.invalid commit-tree "$c_r" ${c_h:+-p "$c_h"} -m "$c_w0" -m 'Role: DM') || { rm -f "$c_t"; return 2; }; rm -f "$c_t"
    if c_g push -q "$c_u" "$c_c:refs/heads/$NB" 2>/dev/null; then c_g update-ref refs/heads/notes "$c_c" 2>/dev/null || true; [ -z "$c_o" ] || printf '%s\n' "$c_o" >> "$W/dm-report.txt"; cmine; return 0; fi
    c_n=$((c_n + 1)); [ "$c_n" -lt 5 ] && [ -z "$NETW" ] || return 2; done; }
# sclaim: a named start's claim (here, up): made afresh at each start; refused, the start stops and says why; before main it goes on, as before
sclaim() { [ -n "$TK" ] || return 0; rm -f "$W/dm-claimed"; c_e=0; claim start || c_e=$?; case $c_e in 1) outc end; die "not started: $CW" ;; 2) die 'not started: the notes on GitHub could not be read to claim the name; try again' ;; esac; }
# conversation: dm-claimed names the conversation that made the claim, as Claude Code gives it (CLAUDE_PID, CLAUDE_CODE_SESSION_ID): its process, its
# session, its process's start stamp; empty where Claude Code gives none, or with agents: command, whose loop is guarded by its own pid. cother, before
# here changes anything: true when that is another conversation than this one and its process lives. A tool that gives no process of a conversation
# (MP its name, as Codex) leaves its name and the conversation's id: another id is another conversation, open for all anyone here can tell
cmine() { : > "$W/dm-claimed"; [ -n "$MP" ] && conv "$N" || return 0; { echo "$MP"; echo "$MS"; case $MP in *[!0-9]*) ;; *) sh "$ROOT/devagent/test-manager/run.sh" stamp "$MP" ;; esac; } > "$W/dm-claimed" 2>/dev/null || : > "$W/dm-claimed"; }
cother() { [ -n "$MP" ] && [ -s "$W/dm-claimed" ] || return 1; o_p=$(sed -n 1p "$W/dm-claimed"); o_s=$(sed -n 2p "$W/dm-claimed"); [ "$MS" = - ] || [ "$o_s" != "$MS" ] || return 1; case $o_p in *[!0-9]*) return 0 ;; "$MP") return 1 ;; esac
  q=$(mktemp) || return 1; sed 1,2d "$W/dm-claimed" > "$q"; r=0; rsays is "$o_p" "$q" || r=1; rm -f "$q"; [ -z "$RU" ] || r=1; return "$r"; }
owhere() { case $o_p in *[!0-9]*) echo "was started in another conversation on this machine, $o_p's $o_s, in this same work folder, and whether that one is still open cannot be seen from here" ;; *) echo 'runs in another conversation on this machine, in this same work folder' ;; esac; }
# outc <word>: in a conversation's work folder, the last outcome of next or check, which the Stop hook reads: end, next, missing or ready
outc() { o_w=${2:-$W}; [ -d "$o_w" ] && conv "$o_w/dm-note.txt" || return 0; printf '%s\n' "$1" > "$o_w/dm-outcome.txt.$$" && mv -f "$o_w/dm-outcome.txt.$$" "$o_w/dm-outcome.txt" || true; }
# cwords: a refused claim's reason in dm-report.txt, once while it stands
cwords() { tail -n 1 "$W/dm-report.txt" 2>/dev/null | grep -qF "not saved: $CW" || echo "$(now) not saved: $CW" >> "$W/dm-report.txt"; }
# ntree (PH-5): in nsave, the notes' tree from nlist's files, its id in n_t, the records over 1 MB in n_lo, what else is left out in n_sk; or 1, its words in n_w. One wc for every size, one
# hash-object for every ordinary file, by its path under the work folder, and one update-index, whose index is in n_d, a folder of the machine's temporary
# folder, so a synced work folder sees the objects' writes alone. Two files are put in their own way: dm-report.txt past 1 MB, its newest lines; the dev
# setup record, less the host's command lines the deployer writes again before each deploy. The folder's own files are unchanged
ntree() { : > "$n_d/left"; nlist "$W" "$n_d/left" > "$n_d/list"; n_sk=$(awk '{ printf "%s%s", (NR > 1 ? "; " : ""), $0 }' "$n_d/left"); ( cd "$W" && LC_ALL=C tr '\n' '\0' < "$n_d/list" | xargs -0 wc -c 2> /dev/null ) > "$n_d/sizes" || true
  # each file's way: ord, big (left out), tail, less, one (a name git's list of paths would read less its last carriage return); `none`, no size read: gone since the list, or not to be read
  LC_ALL=C awk -v sz="$n_d/sizes" 'BEGIN { while ((getline l < sz) > 0) { split(l, a, " "); sub(/^[ \t]*[0-9]+ /, "", l); s[l] = a[1] } }
    { w = "ord"; if (!($0 in s)) w = "none"; else if ($0 == "dm-report.txt" && s[$0] > 1048575) w = "tail"; else if (s[$0] > 1048576) w = "big"; else if ($0 == "dev-setup.txt") w = "less"; else if ($0 ~ /\r$/) w = "one"
      print w " " $0 }' "$n_d/list" > "$n_d/ways" || return 1
  : > "$n_d/info"; { grep -v '^ord ' "$n_d/ways" || true; } > "$n_d/own"; sed -n 's/^ord //p' "$n_d/ways" > "$n_d/ord"
  while read -r n_k n_f; do n_b=''; case $n_k in none) [ -f "$W/$n_f" ] || continue ;; big) case $n_f in tickets/*|production/*|staging/*|rehearsal/*) n_lo="${n_lo:+$n_lo, }$n_f" ;; */*) n_sk="${n_sk:+$n_sk; }$n_f, over 1 MB" ;; *) n_lo="${n_lo:+$n_lo, }$n_f" ;; esac; continue ;;
      tail) n_b=$(tail -c 1048575 "$W/$n_f" | sed 1d | ng hash-object -w --stdin) || n_b='' ;; less) n_b=$({ grep -vE "$NPRIV" "$W/$n_f" || true; } | ng hash-object -w --stdin) || n_b='' ;; one) n_b=$(ng hash-object -w -- "$W/$n_f") || n_b='' ;; esac
    [ -n "$n_b" ] || { n_w="$n_f could not be put in the notes"; return 1; }; printf '100644 %s\t%s\n' "$n_b" "$n_f" >> "$n_d/info"; done < "$n_d/own"
  ( cd "$W" && git --git-dir=.notes.git --work-tree=. hash-object -w --stdin-paths < "$n_d/ord" ) > "$n_d/ids" 2> "$n_d/err" || { nwhy; return 1; }
  while IFS= read -r n_f; do if [ -x "$W/$n_f" ]; then echo 100755; else echo 100644; fi; done < "$n_d/ord" > "$n_d/modes"   # a program stays one
  paste "$n_d/ids" "$n_d/ord" | paste -d ' ' "$n_d/modes" - | grep -E '^100(644|755) [0-9a-f]{40,}' >> "$n_d/info"
  n_t=$(GIT_INDEX_FILE=$n_d/index; export GIT_INDEX_FILE; { ng update-index --index-info < "$n_d/info" && ng write-tree; } 2> "$n_d/err") || { nwhy; return 1; }; }
# nwhy: git's first line but a warning, each path it quotes cut to its last name, as the words are posted on a ticket
nwhy() { n_w=$(grep -v '^warning: ' "$n_d/err" | head -n 1 | sed "s|'[^']*[/\\\\]\([^'/\\\\]*\)'|'\1'|g"); }
nsave() { U=$(git -C "$W/clones/dm" remote get-url origin 2>/dev/null) || return 0; n_hm=0; hasmain "$U" || n_hm=$?; [ "$n_hm" != 2 ] || ntell 'the code repository could not be read'; [ "$n_hm" = 0 ] || return 0; NB=$(nbr); NG=$W/.notes.git; ng() { git --git-dir="$NG" --work-tree="$W" "$@"; }
  ngit || { ntell 'the local notes repository could not be made'; return 0; }
  # a named DevAgent's first save after main claims the name, by claim's rule; refused, it saves nothing
  if [ -n "$(key token)" ] && [ ! -f "$W/dm-claimed" ]; then n_c=0; claim save || n_c=$?; case $n_c in 1) cwords; return 0 ;; 2) ntell 'the notes head could not be read'; return 0 ;; esac; NB=$(nbr); fi
  n_h=$(git ls-remote "$U" "refs/heads/$NB" 2>/dev/null) || { ntell 'the notes head could not be read'; return 0; }; n_h=$(printf '%s\n' "$n_h" | cut -f1 | head -n 1)
  if [ -n "$n_h" ]; then ng fetch -q "$U" "+refs/heads/$NB:refs/remotes/notes" 2> /dev/null || { ntell 'the notes head could not be fetched'; return 0; }; fi
  # a named copy another folder started over with the engineer's words saves nothing more: its claim is dropped, so its next step claims, and ends
  if [ -n "$n_h" ] && [ -n "$(key token)" ]; then n_l=$(ng show "$n_h:live.txt" 2>/dev/null | sed -n 1p | tr -d '\r'); n_i=$(printf '%s\n' "$n_l" | cut -f5)
    case $(printf '%s\n' "$n_l" | cut -f2) in working|waiting) if [ -n "$n_i" ] && [ "$n_i" != "$(fid)" ]; then rm -f "$W/dm-claimed"; CW="$(key name) runs in another work folder now: its notes name another folder's copy"; cwords; return 0; fi ;; esac; fi
  n_lo=''; n_sk=''; n_t=''; n_w=''; n_d=$(mktemp -d) || { ntell 'no temporary folder could be made for the notes'; return 0; }
  ntree || n_t=''; rm -rf "$n_d"; [ -n "$n_t" ] || { ntell "${n_w:-the notes tree could not be written}"; return 0; }; n_r=''
  if { [ -n "$n_h" ] && [ "$(ng rev-parse "$n_h^{tree}" 2> /dev/null)" = "$n_t" ]; } || { [ -z "$n_h" ] && [ -z "$(ng ls-tree "$n_t")" ]; }; then n_c=$n_h
  else n_m='dev notes'; [ -z "$n_lo$n_sk" ] || n_m="dev notes — left out: $n_lo${n_lo:+${n_sk:+; }}$n_sk"; n_c=$(ng -c user.name='DevAgent DM' -c user.email=dev@devagent.invalid commit-tree "$n_t" ${n_h:+-p "$n_h"} -m "$n_m" -m 'Role: DM') || { ntell 'the notes commit could not be made'; return 0; }
    ng push -q "$U" "$n_c:refs/heads/$NB" > /dev/null 2> "$NG/push.err" || { n_e=$(cat "$NG/push.err" 2> /dev/null || true); n_r=$(printf '%s\n' "$n_e" | sed -n 's/^remote: *//p' | grep . | tail -n 1); [ -n "$n_r" ] || n_r=$(printf '%s\n' "$n_e" | grep . | tail -n 1); n_r=${NETW:-${n_r:-the push was refused}}; }; rm -f "$NG/push.err"; fi
  [ -n "$n_r" ] || [ -z "$n_c" ] || ng update-ref refs/heads/notes "$n_c" 2> /dev/null || true
  # left out by rule: named once in dm-report.txt, no failure of the save
  [ "$n_sk" = "$(cat "$W/.notes.left" 2>/dev/null)" ] || { [ -z "$n_sk" ] || echo "$(now) left out of the notes, so another computer has it not: $n_sk" >> "$W/dm-report.txt"; printf '%s\n' "$n_sk" > "$W/.notes.left"; }
  if [ -n "$n_r" ]; then ntell "$n_r"; elif [ -n "$n_lo" ]; then ntell "left out: $n_lo"; else nsaved; fi; return 0; }
# LIVE-PANELS §5: the DevAgent's view, posted for the panels. In the work folder's view/ (never saved to the notes): watch-note.txt (repo: alone) and
# .vid-watch, the reader's; <token>.json, the view; `posted`, `<commit> <the view's checksum>` this folder posted last; `next`, no other before this
# time; `fails`, how many in a row; `run`, the one under way (its pid and start stamp). Only a named DevAgent posts one, from the folder whose claim
# stands (dm-claimed), and never after its stop or its end.
# vkick: one started beside the pass, its own process group and no descriptor kept, once in DM_VIEW (60 s); the reader reads nothing more while
# GitHub did not move. The folder `run` is made here, so two steps of a conversation never start two
vkick() { [ "$LS" != stopped ] && vmay || return 0; ! conv "$N" || [ "$(cat "$W/dm-outcome.txt" 2>/dev/null)" != end ] || return 0
  v_d=$W/view; v_t=$(date +%s); mkdir -p "$v_d" 2>/dev/null || return 0; [ "$v_t" -ge "$(cat "$v_d/next" 2>/dev/null || echo 0)" ] || return 0
  vtake || return 0; echo $((v_t + ${DM_VIEW:-60})) > "$v_d/next"
  ( DM_WORK=$W; export DM_WORK; own nohup sh "$HERE/dm.sh" view > /dev/null 2>&1 < /dev/null 9>&- ) || true; }
vmay() { [ "${DM_VIEW:-}" != off ] && [ -n "$(key token)" ] && [ -f "$W/dm-claimed" ] && [ -f "$ROOT/checks/watch.sh" ]; }
# vruns: the one under way lives, by rsays' rule; one that gave no pid yet does for a minute
vruns() { v_p=$(cat "$W/view/run/pid" 2>/dev/null || true); if [ -n "$v_p" ]; then rsays is "$v_p" "$W/view/run/at"; else [ -d "$W/view/run" ] && [ -z "$(find "$W/view/run" -maxdepth 0 -mmin +1 2>/dev/null)" ]; fi; }
# vtake: `run` made, or a gone one's taken over, by one at a time (run.take), so that none takes it from the one just before; vfree: its own alone
vtake() { ! mkdir "$W/view/run" 2>/dev/null || return 0; ! vruns || return 1
  mkdir "$W/view/run.take" 2>/dev/null || { [ -z "$(find "$W/view/run.take" -maxdepth 0 -mmin +1 2>/dev/null)" ] || rmdir "$W/view/run.take" 2>/dev/null || true; return 1; }
  v_k=1; if ! vruns; then rm -rf "${W:?}/view/run"; ! mkdir "$W/view/run" 2>/dev/null || v_k=0; fi; rmdir "$W/view/run.take" 2>/dev/null || true; return "$v_k"; }
vfree() { [ "$(cat "$W/view/run/pid" 2>/dev/null)" != $$ ] || rm -rf "${W:?}/view/run"; }
vmine() { sh "$ROOT/devagent/test-manager/run.sh" stamp $$ > "$W/view/run/at" 2>/dev/null || true; echo $$ > "$W/view/run/pid"; }
cmd_view() { [ -d "$W/view/run" ] || die 'view is started by dm.sh itself, beside a pass'; vmine; ( vpost ) || true; vfree; }
# vpost [last]: the read, then the post, only where it differs from what stands but for its times. All of it within DM_VIEW_TIME (120 s), or DM_VIEW_WHOLE
# (1800 s) when the reader reads all there is, at the first and once in 24 hours: a comments' and a commits' call for every ticket and pull request. With
# last, a stop's: within DM_VIEW_LAST (60 s), and never that whole read
vpost() { v_d=$W/view; v_tk=$(key token); v_r=refs/heads/vid-dev/view-$v_tk; v_l=${DM_VIEW_TIME:-120}; [ -z "${1:-}" ] || v_l=${DM_VIEW_LAST:-60}; v_o=''; v_c=$(cat "$v_d/.vid-watch/read/cfull" 2>/dev/null || echo 0); case $v_c in ''|*[!0-9]*) v_c=0 ;; esac
  if [ -n "${1:-}" ]; then v_o=--kept; elif [ $(($(date +%s) - v_c)) -ge 86340 ]; then v_l=${DM_VIEW_WHOLE:-1800}; fi
  net_say() { :; }; NET_U=$(($(date +%s) + v_l)); NET_UB="its $v_l s"; NET_US=''; NET_R1=1
  U=$(git -C "$W/clones/dm" remote get-url origin 2>/dev/null) || return 0; v_m=0; hasmain "$U" || v_m=$?; [ "$v_m" != 1 ] || return 0; [ "$v_m" = 0 ] || { vfail 'the code repository could not be read'; return 0; }
  printf 'repo: %s\n' "$(key repo)" > "$v_d/watch-note.txt" || return 0
  NET_L=$v_l; v_m=0; v_w=$(cd "$v_d" && unset VID_CALL_DIR && net_call 'the read' short sh "$ROOT/checks/watch.sh" views --only "$v_tk" $v_o 2>/dev/null) || v_m=$?; NET_L=''
  case $v_m:$v_w in 0:*'another views read holds the lock'*) return 0 ;; 0:*) ;; 124:*) vfail "GitHub was not read within $v_l s"; return 0 ;; *) vfail "$(printf '%s\n' "${v_w:-watch.sh ended early}" | tail -n 1 | sed 's/^views unread — //')"; return 0 ;; esac
  v_f=$v_d/$v_tk.json; [ -s "$v_f" ] || return 0   # the registry names no such DevAgent
  v_h=$(awk -v r="$v_r" '$2 == r { print $1; exit }' "$v_d/.vid-watch/views-refs"); v_s=$(LC_ALL=C sed -e 's/"written":"[^"]*"//' -e 's/"asOf":"[^"]*"//' "$v_f" | cksum)
  if [ -z "$v_h" ] || [ "$(cat "$v_d/posted" 2>/dev/null)" != "$v_h $v_s" ]; then v_g=$v_d/post.git; rm -rf "${W:?}/view/post.git"
    v_n=$(git init -q --bare "$v_g" && v_b=$(git --git-dir="$v_g" hash-object -w --no-filters -- "$v_f") && v_b=$(printf '100644 blob %s\tview.json\n' "$v_b" | git --git-dir="$v_g" mktree) \
      && git --git-dir="$v_g" -c user.name='DevAgent DM' -c user.email=dev@devagent.invalid commit-tree "$v_b" -m 'dev view' -m 'Role: DM') 2>/dev/null || { rm -rf "${W:?}/view/post.git"; vfail 'its commit could not be made'; return 0; }
    vmay || return 0; v_m=0; v_w=$(git --git-dir="$v_g" push -q "--force-with-lease=$v_r:$v_h" "$U" "$v_n:$v_r" 2>&1) || v_m=$?; rm -rf "${W:?}/view/post.git"
    [ "$v_m" = 0 ] || { vfail "$(vwhy "$v_w" "$v_m")"; return 0; }; printf '%s %s\n' "$v_n" "$v_s" > "$v_d/posted"; fi
  rm -f "$v_d/fails"; }
# vwhy <a push's words> <its exit>: the first line GitHub says, else git's line of the refusal, else its last
vwhy() { [ "$2" != 124 ] || { echo 'the push gave no answer'; return 0; }; v_e=$(printf '%s\n' "$1" | sed -n 's/^remote: *//p' | grep . | head -n 1); [ -n "$v_e" ] || v_e=$(printf '%s\n' "$1" | grep -E '^fatal: | ! \[' | head -n 1); [ -n "$v_e" ] || v_e=$(printf '%s\n' "$1" | grep . | tail -n 1)
  printf '%s\n' "${v_e:-the push was refused}" | sed -e 's/^ *//' -e 's/ *$//'; }
# vfail <why>: said once while it stands, for the report is in the notes and each change there calls for the next read; tried again after 1, 2, 4 minutes
# and so on, at most 30
vfail() { v_n=$(cat "$W/view/fails" 2>/dev/null || echo 0); case $v_n in ''|*[!0-9]*) v_n=0 ;; esac; v_n=$((v_n + 1)); echo "$v_n" > "$W/view/fails"; v_b=${DM_VIEW:-60}; v_i=1
  while [ "$v_i" -lt "$v_n" ] && [ "$v_i" -lt 6 ]; do v_b=$((v_b * 2)); v_i=$((v_i + 1)); done; [ "$v_b" -le $((${DM_VIEW:-60} * 30)) ] || v_b=$((${DM_VIEW:-60} * 30)); echo $(($(date +%s) + v_b)) > "$W/view/next"
  [ "$v_n" != 1 ] || echo "$(now) DevAgent's view could not be posted: $1; it is tried again, at most 30 minutes apart" >> "$W/dm-report.txt"; }
# vkept: a whole read is kept. vwait, at a stop or an end: the one under way waited for, at most DM_VIEW_WAIT (30 s), and not at all while its first read
# has not ended, for nothing is being posted yet; then stopped by its recorded pid with what it started (one just begun gives its pid first). One that
# rsays could not answer for is never signalled, and its `run` stays
vkept() { [ -f "$W/view/.vid-watch/read/cfull" ]; }
vwait() { v_i=0; while [ -d "$W/view/run" ] && vruns; do v_x=${DM_VIEW_WAIT:-30}; vkept || v_x=0; [ -n "$v_p" ] || v_x=$((v_x + 5))
    if [ "$v_i" -ge "$v_x" ]; then [ -z "${RU:-}" ] || [ -z "$v_p" ] || return 0; [ -z "$v_p" ] || net_kill "$v_p"; break; fi; sleep 1; v_i=$((v_i + 1)); done; rm -rf "${W:?}/view/run"; }
# vlast: at a stop, its notes saved: one made and posted, so the view does not say working for ever; with no whole read kept none can be made in time,
# and one line says so
vlast() { vmay && [ -d "$W/view" ] || return 0; vwait; vkept || { echo "$(now) DevAgent's view does not say this stop: its first read of GitHub had not ended" >> "$W/dm-report.txt"; return 0; }
  vtake || return 0; vmine; ( vpost last ) || true; vfree; }
# vdrop: at an end the registry gives (the name dropped, or signed off) no view can be made: this folder's own goes, with a lease on the commit it
# posted last, so another folder's, posted since, stays; three tries, then a line
vdrop() { vmay && [ -d "$W/view" ] || return 0; vwait; [ -s "$W/view/posted" ] || return 0; v_h=$(cut -d' ' -f1 "$W/view/posted"); v_r=refs/heads/vid-dev/view-$(key token); U=$(git -C "$W/clones/dm" remote get-url origin 2>/dev/null) || return 0
  if ( net_say() { :; }; NET_U=$(($(date +%s) + ${DM_VIEW_LAST:-60})); NET_US=''; NET_R1=1; v_i=0
    while v_o=$(git ls-remote "$U" "$v_r" 2>/dev/null) || v_o=unread; [ -n "$v_o" ] && { [ "$v_o" = unread ] || [ "${v_o%%"$TAB"*}" = "$v_h" ]; }; do [ "$v_i" -lt 3 ] || exit 1; [ "$v_i" = 0 ] || sleep 2
      v_i=$((v_i + 1)); ! git -C "$W/clones/dm" push -q "--force-with-lease=$v_r:$v_h" "$U" ":$v_r" 2>/dev/null || exit 0; done ); then rm -f "$W/view/posted"
  else echo "$(now) DevAgent's view could not be taken away: the branch ${v_r#refs/heads/} stays on GitHub" >> "$W/dm-report.txt"; fi; }
ntok() { n_o=$(key token); echo "${n_o:--}"; }
# ntell <reason>: dm-report.txt's line, once while that reason stands (.notes.why, gone at a whole save), as the report is in the notes and a line at
# each save would make a commit at each; then `vid: notes not saved <token> — <reason>` on the pass's ticket (dm-notes.ticket, the newest claim or
# work line's) while it is open, once while the failure stands: dm-notes.failed holds the tickets told. With no open ticket, nothing is posted
ntell() { npost; ntell_ "$1"; npend; net_tell "the notes were not saved: $1; the next save tries again"; }
ntell_() { [ "$(cat "$W/.notes.why" 2>/dev/null)" = "$1" ] || { echo "$(now) the notes could not be saved: $1" >> "$W/dm-report.txt"; printf '%s\n' "$1" > "$W/.notes.why"; }; n_k=$(cat "$W/dm-notes.ticket" 2>/dev/null || true); case $n_k in ''|*[!0-9]*) return 0 ;; esac
  ! grep -qx "$n_k" "$W/dm-notes.failed" 2>/dev/null || return 0; [ "$(gh issue view "$n_k" -R "$(key repo)" --json state --jq .state 2>/dev/null)" = OPEN ] || return 0
  printf 'vid: notes not saved %s — %s\nby: DM\n' "$(ntok)" "$1" > "$W/.nns.$$"; if gh issue comment "$n_k" -R "$(key repo)" --body-file "$W/.nns.$$" > /dev/null 2>&1; then echo "$n_k" >> "$W/dm-notes.failed"
  else echo "$(now) the notes not saved could not be said on #$n_k" >> "$W/dm-report.txt"; fi; rm -f "$W/.nns.$$"; }
# nsaved: a whole save, `vid: notes saved <token>` on each ticket told, open or closed, and dm-notes.failed cleared (a ticket not reached kept)
nsaved() { npost; nsaved_; npend; }
nsaved_() { rm -f "$W/.notes.why"; [ -s "$W/dm-notes.failed" ] || { rm -f "$W/dm-notes.failed"; return 0; }; printf 'vid: notes saved %s\nby: DM\n' "$(ntok)" > "$W/.nns.$$"; : > "$W/.nnf.$$"
  sort -nu "$W/dm-notes.failed" | while IFS= read -r n_k; do gh issue comment "$n_k" -R "$(key repo)" --body-file "$W/.nns.$$" > /dev/null 2>&1 || echo "$n_k" >> "$W/.nnf.$$"; done
  if [ -s "$W/.nnf.$$" ]; then mv "$W/.nnf.$$" "$W/dm-notes.failed"; else rm -f "$W/.nnf.$$" "$W/dm-notes.failed"; fi; rm -f "$W/.nns.$$"; }
# pt <next's lines>: the pass's ticket, the first claim or work line's, kept in dm-notes.ticket for ntell
pt() { n_k=$(printf '%s\n' "$1" | sed -nE 's/^(claim|work) ([0-9]+)$/\2/p' | head -n 1); [ -z "$n_k" ] || echo "$n_k" > "$W/dm-notes.ticket"; }
# notes_back (EW-7.1): a lost folder's list back from its notes branch, nothing off it. The dev setup record and the environment's text files name
# this folder where they named the old one, and the measure, the old machine's, is gone, so the setup pass makes one before the next run
notes_back() { [ ! -f "$W/dev-setup.txt" ] && [ ! -d "$W/tickets" ] || return 0; U=$(gh repo view "${RN:-$(key repo)}" --json url --jq .url) || return 0; NB=$(nbr); T=$W/.notes.back; NET_K=move; git clone -q --single-branch -b "$NB" "$U" "$T" 2>/dev/null || { NET_K=''; rm -rf "$T"; return 0; }; NET_K=''
  nlist "$T" | while IFS= read -r f; do mkdir -p "$W/$(dirname "$f")"; cp "$T/$f" "$W/$f"; done
  if [ -f "$W/dev-setup.txt" ]; then o_d=$(workof "$T/dm-note.txt" 2>/dev/null); o_d=${o_d%/}
    case $(cd "$W" && pwd -P) in *[!A-Za-z0-9/._+@%-]*) [ -z "$o_d" ] || echo "$(now) the test environment still names $o_d, its old folder: this folder's path has a space or another sign that a command line reads, so the setup pass writes its command lines again" >> "$W/dm-report.txt"; o_d='' ;; esac
    [ -z "$o_d" ] || { echo dev-setup.txt; envl "$T"; } | while IFS= read -r f; do LC_ALL=C grep -qIF "$o_d" "$W/$f" 2>/dev/null || continue
      LC_ALL=C OD=$o_d NW=$(cd "$W" && pwd -P) awk 'BEGIN { o = ENVIRON["OD"]; w = ENVIRON["NW"] } { s = $0; r = ""; while (i = index(s, o)) { t = substr(s, i + length(o)); r = r substr(s, 1, i - 1) (t ~ /^[A-Za-z0-9._-]/ ? o : w); s = t } print r s }' "$W/$f" > "$W/.nb.$$" && cat "$W/.nb.$$" > "$W/$f"; done
    grep -v '^measured:' "$W/dev-setup.txt" > "$W/.nb.$$" || true; cat "$W/.nb.$$" > "$W/dev-setup.txt"; rm -f "$W/.nb.$$"; fi
  rm -rf "$T"; echo "$(now) the notes came back from $NB" >> "$W/dm-report.txt"; }
# others (SHARED-LISTS R1 to R3): the other DevAgents' notes, in a local repository of their own, so that no save of this one's waits or is touched; never
# in nlist, and left out of envl. others/ is made whole in .others.new, then put in its place
cmd_others() { o_m=$(key token); [ -n "$o_m" ] || { echo none; return 0; }; o_g=$W/.others.git; o_n=$W/.others.new; o_w="the other DevAgents' notes could not be read, so others/ stays as it was"
  NET_U=$(($(date +%s) + ${DM_OTHERS:-60})); NET_UB="the read's ${DM_OTHERS:-60} s"; NET_R1=1
  o_u=$(gh repo view "$(key repo)" --json url --jq .url 2>/dev/null) && [ -n "$o_u" ] || die "$o_w: GitHub did not give the repository's address"
  [ -d "$o_g" ] || git init -q --bare "$o_g" || die "$o_w: no local repository could be made"
  o_e=$(git --git-dir="$o_g" fetch -q --depth 1 --no-tags --prune "$o_u" '+refs/heads/vid-dev/notes*:refs/others/notes*' 2>&1) || { [ -z "$o_e" ] && o_r=$(git ls-remote "$o_u" 'refs/heads/vid-dev/notes*' 2>/dev/null) && [ -z "$o_r" ]; } || { rm -rf "$o_g"; die "$o_w: $(printf '%s\n' "${o_e:-the fetch failed}" | tail -n 1)"; }   # no notes branch yet: a shallow fetch fails with no word. Made afresh the next time: a fetch cut off can leave a lock there
  rm -rf "$o_n"; mkdir "$o_n" && TZ=UTC git --git-dir="$o_g" for-each-ref --format='%(refname) %(committerdate:format-local:%Y-%m-%dT%H:%M:%SZ)' refs/others > "$o_g/list" || die "$o_w: the work folder could not be written"
  while read -r o_r o_t; do case $o_r in refs/others/notes) o_k=- ;; refs/others/notes-*[a-z0-9]*) o_k=${o_r#refs/others/notes-} ;; *) continue ;; esac; case $o_k in "$o_m"|*[!a-z0-9-]*) continue ;; esac
    rm -f "$o_g/index"; mkdir "$o_n/$o_k" && git --git-dir="$o_g" --work-tree="$o_n/$o_k" read-tree --reset -u "$o_r" && echo "$o_t" > "$o_n/$o_k/.saved-at" || { rm -rf "$o_n"; die "$o_w: the notes of $o_k could not be laid out"; }; done < "$o_g/list"
  rm -rf "$W/.others.old"; [ ! -d "$W/others" ] || mv "$W/others" "$W/.others.old"; mv "$o_n" "$W/others" || { [ ! -d "$W/.others.old" ] || mv "$W/.others.old" "$W/others"; die "$o_w: the new folder could not be put in its place"; }; rm -rf "$W/.others.old"
  o_l=$(for o_d in "$W"/others/*/; do o_d=${o_d%/}; [ ! -f "$o_d/dev-setup.txt" ] || tr -d '\r' < "$o_d/dev-setup.txt" | sed -n "s/^stand-in:/${o_d##*/} &/p"; done); printf '%s\n' "${o_l:-none}"; }
clone_dm() { C=$W/clones/dm; [ -d "$C" ] || { mkdir -p "$W/clones"; git clone -q "$(gh repo view "${RN:-$(key repo)}" --json url --jq .url)" "$C" || die 'the repository could not be cloned'; }; }
# dmfail: the loop's pass ended with no hand-back, by its model (KC model) or for a cause to wait for (waits); neither counts among the passes that ended
# twice with the same line. PW, what dm-report.txt says of it once that pass has started. PM, the model of the next pass: the next of the order until a hand-back sets the default again; MB, the records before the first
# of these passes: once every model failed with them unmoved the loop halts, and with them moved it begins on the default again
dmfail() { f_m=$(amdl "$W/agents/$DM"); if [ "$KC" = waits ]; then once "$f_m waits, for the whole account or service: $KW" day; NR=$(($(date +%s) + ${DM_IDLE_TICK:-300})); return 0; fi
  PM=$(after "$f_m"); if [ -n "$PM" ]; then PW="$f_m did not end its pass as dev manager: $KW; $PM, a backup, runs the next"; return 0; fi
  [ "$(sig '')" != "$MB" ] || { DM=''; halt "$(allof) ended a dev manager's pass with no hand-back and nothing moved, the last $f_m: $KW"; }; MB=''; }
cmd_loop() { x=$(h_loop) || die "not started: $x"; T0=$(date +%s); echo "$T0" > "$W/dm-loop.start"; IDLE=$T0; DM=''; BEGAN=''; SAME=0; NR=''; NV=0; PM=''; PW=''; MB=''; C=$W/clones/dm; trap 'halt "stopped by a signal"' TERM INT
  q=$(mktemp); cp "$N" "$q"; notes_back; cat "$q" > "$N"; rm -f "$q"; clone_dm; if [ -n "$(key token)" ]; then tstart; else tstart "$1"; fi
  while :; do [ ! -f "$W/dm-stop" ] || halt "the stop file: $(cat "$W/dm-stop")"; for i in $(agents); do overtime "$W/agents/$i" || true; done; L=$(tlim); case $L in 'stop '*) halt "${L#stop }" ;; ?*) echo "$(now) $L" >> "$W/dm-report.txt"; twarned ;; esac
    LS=waiting; [ -z "$DM" ] || LS=working; lsync; net_out   # BL2-1 D1: every tick, idle ones too: working from the tick a pass starts, waiting from the one that finds it ended
    if [ -n "$DM" ] && alive "$W/agents/$DM"; then [ "$(silence "$W/agents/$DM")" -lt "${DM_QUIET:-1200}" ] || stop_ "$W/agents/$DM"; notes_save
      [ "$(date +%s)" -lt "$NV" ] || { NV=$(($(date +%s) + ${DM_BESIDE_TICK:-60})); ! x=$(cmd_next) || { silences "$x"; besides "$x" "$DM"; }; }   # FB-7 B4: ViD silent while a pass runs; and an acceptance acted on then
      sleep "${DM_TICK:-60}"; continue; fi
    # R3: idle (its board's wait alone is idle too), it stays and reads `next` at the longer tick; the stop file and the time limit are still read at every tick
    if [ -z "$DM" ] && [ -n "$NR" ] && [ "$(date +%s)" -lt "$NR" ]; then sleep "${DM_TICK:-60}"; continue; fi; NR=''
    X=$(cmd_next) || { sleep "${DM_TICK:-60}"; continue; }; silences "$X"; NV=$(($(date +%s) + ${DM_BESIDE_TICK:-60})); A=$(calls "$X")
    if [ -n "$DM" ]; then ended "$W/agents/$DM" || true; : > "$W/agents/$DM/taken"; LS=waiting; notes_save; why "$W/agents/$DM"; case $KC in model|waits) dmfail ;; *) [ -n "$KC" ] || { PM=''; MB=''; }; if [ -n "$A" ] && [ "$(sig "$A")" = "$BEGAN" ]; then SAME=$((SAME + 1)); else SAME=0; fi ;; esac; DM=''; IDLE=$(date +%s); [ "$SAME" -lt 2 ] || halt "a pass ended twice with the line it began with: $A"; fi
    S=$(printf '%s\n' "$X" | sed -n 's/^stop //p' | head -n 1); [ -z "$S" ] || halt "$S"; S=$(printf '%s\n' "$X" | sed -n 's/^end //p' | head -n 1); [ -z "$S" ] || haltq "$S"   # PD §3, between passes alone
    if [ -n "$NR" ]; then sleep "${DM_TICK:-60}"; continue; fi   # the pass that ended has something to wait for
    if [ -n "$A" ]; then BEGAN=$(sig "$A"); [ -n "$MB" ] || MB=$(sig ''); pt "$A"; q=$(mktemp); DM=$(cmd_start dev-manager "$N" "$C" ${PM:+"$PM"} 2> "$q") || { e=$(cat "$q"); rm -f "$q"; sm=$(printf '%s\n' "$e" | sed -n 's/^dm\.sh: dev-manager-[0-9]* showed \(.*\), not .*: stopped$/\1/p' | tail -n 1)   # R6: this start's own words, the model its first message showed
      [ -z "$sm" ] && halt "no dev manager could start${e:+: $(printf '%s' "$e" | tail -n 1 | sed 's/^dm\.sh: //')}" || halt "no dev manager could start: its first message showed the model $sm, not $(mfix "$sm")"; }; rm -f "$q"; [ -z "$PW" ] || once "$PW"; PW=''; IDLE=$(date +%s); LS=working; lsync
    elif waits "$X"; then IDLE=$(date +%s)
    elif [ $(($(date +%s) - IDLE)) -ge "${DM_IDLE:-600}" ]; then NR=$(($(date +%s) + ${DM_IDLE_TICK:-300})); fi
    sleep "${DM_TICK:-60}"; done; }
# mfix <model> (PD §3): where a model is put right: the job note, or, for a named start, the owner's setup of the registry
mfix() { if [ -n "$(key token)" ]; then echo "the registry's model for $(key name), $(mdl); the owner sets model: $1 for it in ViD's plan setup, at its DevAgent question, the exact name the first message shows, or leaves model: out for $MODEL0"
  else echo "the job note's $(mdl); write the line model: $1 in the job note, the exact name the first message shows, or leave model: out for $MODEL0"; fi; }
# wfs: a GitHub sign-in that says its scopes and lacks `workflow` may not push a workflow file, when git goes to GitHub by https with that sign-in: a
# line of check's, which holds nothing back, as only a repository whose workflow files DevAgent writes needs it. A sign-in that shows no scopes says nothing
wfs() { gh auth status 2>&1 | awk '/^[^ \t]/ { h = ($1 == "github.com"); a = 1; p = "" } !h { next } /Logged in to / { a = 1; p = "" } /Active account: false/ { a = 0 } /Git operations protocol: / { p = $NF }
      /Token scopes: / && a { f = 1; ok = (p == "ssh" || /[^a-z:_]workflow([^a-z:_]|$)/) } END { exit !(f && !ok) }' || return 0
  echo "note: this GitHub sign-in may not push workflow files (.github/workflows/): where DevAgent is to write one, first run gh auth refresh -h github.com -s workflow"; }
# check <job note> (R2): what the dev side needs, read with no model turn and nothing started; a line for each thing missing
cmd_check() { if named "$@"; then check_named; return; fi; [ -f "${1:-}" ] || die 'usage: dm.sh check <job note>'; f=$1; k=0; miss() { echo "missing: $*"; k=$((k + 1)); }
  a=$(sed -n 's/^agents: *//p' "$f" | head -n 1 | sed 's/[[:space:]]*$//'); case $a in ''|command|conversation) ;; *) miss "the job note's agents:, conversation or command (not '$a')" ;; esac
  h_ready "$a"
  R=$(sed -n 's/^repo: *//p' "$f" | head -n 1)
  if ! net_has gh; then miss 'gh on the PATH'; elif ! gh auth status > /dev/null 2>&1; then miss 'gh signed in (gh auth status)'
  elif [ -n "$R" ]; then q=$(gh repo view "$R" --json viewerPermission --jq .viewerPermission 2>/dev/null || true); case $q in WRITE|MAINTAIN|ADMIN) ;; *) miss "write access to $R, the note's repo: (gh gives ${q:-no answer})" ;; esac; wfs; fi
  docker info > /dev/null 2>&1 || miss 'Docker answering (docker info)'
  net_has git || miss 'git on the PATH'
  grep -q '^labels-prefix:' "$f" || miss "the job note's labels-prefix:"
  for x in repo work; do [ -n "$(sed -n "s/^$x: *//p" "$f" | head -n 1)" ] || miss "the job note's $x:"; done
  for x in time-limit agent-time-limit agent-turn-limit; do case $(sed -n "s/^$x: *//p" "$f" | head -n 1) in ''|*[!0-9]*) miss "the job note's $x:, a whole number" ;; esac; done
  m=$(oldkeys "$f") || miss "$m"
  # 0.26.10.28.8 (R6): a model: that cannot be a name a first message shows (a short name, or one without the claude- prefix) is refused here,
  # before the first dev manager's start stops on it; a name of the right form is not judged further
  x=$(sed -n 's/^model: *//p' "$f" | head -n 1 | sed 's/[[:space:]]*$//'); [ -z "$x" ] || h_model "$x" || miss "the job note's model:, the exact name a first message shows, as $MODEL0 (not '$x')"
  w=$(workof "$f"); if [ -n "$w" ]; then if [ ! -d "$w" ]; then miss "the work folder $w"; else v=$(invid "$(cd "$w" && pwd -P)"); [ -z "$v" ] || miss "a work folder outside ViD's records: $w is in $v"; fi; fi
  [ "$k" = 0 ] || { echo "$k missing"; outc missing "$w"; return 1; }; echo ready; outc ready "$w"; }
# check <owner/repo> <name> (PD §3): what a named start needs, as a job note's check reads it, from the kept note; a lost folder's notes brought back
# first, so its agents: answer comes back; the registry read with no declaration: a name not held yet is a wait, said, and a form or token refused is missing
check_named() { k=0; miss() { echo "missing: $*"; k=$((k + 1)); }; W=$(cd "$W" && pwd -P); N=$W/dm-note.txt
  v=$(invid "$W"); [ -z "$v" ] || { miss "a work folder outside ViD's records: $W is in $v"; echo "$k missing"; outc missing; return 1; }
  kfix; [ -d "$W/.notes.git" ] || { notes_back; kfix; }; a=$(key agents | sed 's/[[:space:]]*$//')
  case $a in ''|command|conversation) ;; *) miss "the work folder's agents:, conversation or command (not '$a')" ;; esac
  h_ready "$a"
  if ! net_has gh; then miss 'gh on the PATH'; elif ! gh auth status > /dev/null 2>&1; then miss 'gh signed in (gh auth status)'
  else q=$(gh repo view "$RN" --json viewerPermission --jq .viewerPermission 2>/dev/null || true); case $q in WRITE|MAINTAIN|ADMIN) ;; *) miss "write access to $RN (gh gives ${q:-no answer})" ;; esac; wfs
    # a computer that never ran this project: gh's sign-in alone does not let git read the repository, which the notes and every clone come by
    case $q in WRITE|MAINTAIN|ADMIN) x=$(gh repo view "$RN" --json url --jq .url 2>/dev/null || true); [ -z "$x" ] || ( GIT_TERMINAL_PROMPT=0; export GIT_TERMINAL_PROMPT; git ls-remote "$x" HEAD ) > /dev/null 2>&1 || miss "git reading $RN with this sign-in (gh auth setup-git lets git use gh's)" ;; esac
    r=0; x=$(reg ro) || r=1; case $x in 'wait registry') x=$(sed -n 1p "$W/dm-registry.txt" 2>/dev/null || true); echo "waiting: no registry issue on $RN holds $NM yet: the loop, or next --wait, waits for one${x:+; its registry issue #$x is there without this name: look for a mistyped one}" ;; 'stop '*|'end '*) miss "${x#* }" ;; *) [ "$r" = 0 ] || miss "the registry issue on $RN read" ;; esac; fi
  docker info > /dev/null 2>&1 || miss 'Docker answering (docker info)'
  net_has git || miss 'git on the PATH'
  x=$(key model | sed 's/[[:space:]]*$//'); [ -z "$x" ] || h_model "$x" || miss "the registry's model: for $NM, the exact name a first message shows, as $MODEL0 (not '$x')"
  echo "agents: ${a:-not set}"; [ "$k" = 0 ] || { echo "$k missing"; outc missing; return 1; }; echo ready; outc ready; }
# here <job note> (0.26.11.1.3, R5): agents: conversation's start, with the loop's own start safeguards; prints the DM_WORK line for every later call
# PD §3: here <owner/repo> <name>, a named start's, in the work folder: its kept note, agents: conversation unless the folder's says command
cmd_here() { if named "$@"; then W=$(cd "$W" && pwd -P); N=$W/dm-note.txt; v=$(invid "$W"); [ -z "$v" ] || die "the work folder is in $v, a folder of ViD's records"
    HC="this work folder's agents: is command: its loop runs the passes: dm.sh up $(sq "$RN") $(sq "$NM")"; [ "$(key agents)" != command ] || die "$HC"; ! lalive || die "a loop runs in $W, pid $LP: dm.sh down first"
    if cother; then [ -n "$(printf '%s' "${OV:-}" | tr -d '[:space:]')" ] || die "not started: $NM $(owhere). Close that conversation first; once it is closed, start it again here with your own words: dm.sh here $(sq "$RN") $(sq "$NM") \"<your own words>\""
      echo "$(now) started over another conversation in this work folder, on the engineer's words: $(printf '%s' "$OV" | tr '\t\r\n' '   ')" >> "$W/dm-report.txt"; fi; kfix conversation
  else [ -f "${1:-}" ] || die 'usage: dm.sh here <job note>, or dm.sh here <owner/repo> <name>'; conv "$1" || die "here is for a job note with agents: conversation; this one's agents run through the claude command: dm.sh up"
  W=$(workof "$1"); [ -d "$W" ] || die "no work folder '$W'"; W=$(cd "$W" && pwd -P); N=$W/dm-note.txt; v=$(invid "$W"); [ -z "$v" ] || die "the work folder is in $v, a folder of ViD's records"
  m=$(oldkeys "$1") || die "$m"; ! lalive || die "a loop runs in $W, pid $LP: dm.sh down first"; [ "$1" -ef "$N" ] || cp "$1" "$N"; fi
  # FB-8 E4: the conversation's compaction point, with its model and effort, in a folder made before the start's first command wrote it; a settings file there is never changed
  h_here
  # no helper outlives its conversation: one not done when the last one closed is written up, ended with no hand-back (lane review)
  for i in $(agents); do a=$W/agents/$i; [ -f "$a/mode" ] && [ ! -d "$a/done" ] || continue; : > "$a/handback"; : > "$a/stopped"; : > "$a/notry"; cdone "$a" $(($(date +%s) - $(cat "$a/start"))) || true; echo "${a##*/} was not done when the conversation closed: ended, no hand-back"; done
  # FB-7 B5: the notes back and clones/dm, as the loop's start makes them. A folder that saved notes itself is not a lost one, and is left as it
  # stands; the note given stands over an older one the notes hold
  if [ -n "$TK" ]; then [ -d "$W/.notes.git" ] || { notes_back; [ "$(key agents)" != command ] || die "$HC"; kfix conversation; }
  else [ -d "$W/.notes.git" ] || { q=$(mktemp); cp "$N" "$q"; notes_back; cat "$q" > "$N"; rm -f "$q"; }; fi; clone_dm; sclaim   # one name, one live copy
  if [ -n "$TK" ]; then tstart; else tstart "$1"; oneday "$N"; fi; h_runs
  echo "DM_WORK=$(sq "$W"); export DM_WORK"; echo "the work folder is set up: the line above goes before every later dm.sh call"; }
# done <id> <seconds> (0.26.11.1.3, R5): a conversation's agent ended, its hand-back written
cmd_done() { A=$(folder "${1:-}"); u='usage: dm.sh done <id> <seconds, a whole number> ["<the tool'"'"'s error words>"|stopped|"the user'"'"'s stop"]'; [ -f "$A/mode" ] || die "${1:-} runs through the claude command: its end is read from its process"; case ${2:-} in ''|*[!0-9]*) die "$u" ;; esac; [ $# -le 3 ] || die "$u"
  cdone "$A" "$2" || die "${1:-} is done already"; [ -z "$(printf '%s' "${3:-}" | tr -d '[:space:]')" ] || printf '%s\n' "$3" | tr '\t\r\n|' '    ' | cut -c1-300 | sed 's/ *$//' > "$A/words"; tsay "$(climit)"; echo "${A##*/} done: its hand-back is $A/handback"; led "$A"; sended "$A"; }
# csave, stopped <why> (FB-7 B5): a conversation's notes saved, and its stop said; with agents: command the loop does both
csave() { ! conv "$N" || notes_save || true; net_out; }
cmd_stopped() { conv "$N" || die 'stopped is for a job note with agents: conversation: a loop says its own stop'; [ -n "${1:-}" ] || die 'usage: dm.sh stopped "<why>"'
  # the three reasons alone: the user's word, the time limit, or next's own stop line, kept in dm-stop-line, dropped as the next one begins
  case $1 in "the user's stop"*|'the time limit'*) ;; *) [ "$1" = "$(cat "$W/dm-stop-line" 2>/dev/null)" ] || { s_o=$(owes); die "not stopped: a conversation stops at its user's word (dm.sh stopped \"the user's stop\"), at its time limit (dm.sh stopped \"the time limit: <seconds>s\"), or at a stop line of next, in that line's own words. A row's test, code, fault, grade or sort goes to a fresh helper of its role, whatever you think of it; a step of your own you will not do is left as the dev manager file says; what only your user can give is asked. Then go on: dm.sh next${s_o:+
$s_o}"; } ;; esac
  [ -n "$(key repo)" ] || die "no repo: in $N"; echo "$(now) the conversation stopped: $1" >> "$W/dm-report.txt"; n0=$(rlines); said "$1"; LS=stopped; LW=$1; s_x=$(sed "1,${n0}d" "$W/dm-report.txt" | grep -vF ' the code repository has no main yet:' | grep -v -e ' gave no answer in [0-9]* s; trying once more$' -e " DevAgent's view " || true); notes_save; vlast; rm -f "$W/dm-claimed"   # PD §2.4: no report before main is no failure
  tover "$1"; [ -z "$s_x" ] || { printf '%s\n' "$s_x"; return 1; }; echo "the stop is said: $1"; }   # said's lines in dm-report.txt are what failed (s_x: the save's main read sets x)
# lalive: the loop dm-loop.pid records lives, the process its start stamp names
lalive() { [ -f "$W/dm-loop.pid" ] || return 1; LP=$(sed -n 1p "$W/dm-loop.pid"); q=$(mktemp) || return 1; sed 1d "$W/dm-loop.pid" > "$q"; r=0; rsays is "$LP" "$q" || r=1; rm -f "$q"; return "$r"; }   # the stamp in a temporary file outside the work folder, so list writes nothing there (R5)
# up <job note> (R2): check, then `dm.sh loop` detached, exactly as a loop started by hand: nothing of the note or the environment is changed
# SELF-UPDATE R7: before that, ViD's plugin looks for a new version, and up is handed, once (DM_HANDED), to the dm.sh of a newer folder it names
# PD §3: up <owner/repo> <name>, a named start's, in the work folder: its kept note is the loop's note, agents: command unless the folder's says conversation
cmd_up() { x=$(h_loop) || die "not started: $x"; u_h=${DM_HANDED:-}; unset DM_HANDED; if [ -z "$u_h" ] && [ -f "$ROOT/checks/update.sh" ]; then u_w=$W; [ ! -f "${1:-}" ] || u_w=$(workof "$1"); [ -d "$u_w" ] || u_w=$PWD
      (cd "$u_w" && sh "$ROOT/checks/update.sh" look 2> /dev/null) || true; u_n=$(cd "$u_w" && sh "$ROOT/checks/update.sh" newest 2> /dev/null) || u_n=''
      if [ -n "$u_n" ] && [ -f "$u_n/devagent/dev-manager/dm.sh" ]; then echo "DevAgent starts on ViD's newer version, $u_n"; DM_HANDED=1; export DM_HANDED; if [ -n "${OV:-}" ]; then exec sh "$u_n/devagent/dev-manager/dm.sh" up "$1" "$2" "$OV"; else exec sh "$u_n/devagent/dev-manager/dm.sh" up "$@"; fi; fi; fi
  if named "$@"; then cmd_check "$@" || die 'not started: the lines above name what is missing'; W=$(cd "$W" && pwd -P); N=$W/dm-note.txt
    [ "$(key agents)" != conversation ] || die "this work folder's agents: is conversation: the conversation runs the passes, one at a time, and there is no loop to start (dm.sh here $(sq "$RN") $(sq "$NM") sets it up)"
    kfix command; NT=$N; SL="sh $HERE/dm.sh down $(sq "$RN") $(sq "$NM"), in $W"
  else [ -f "${1:-}" ] || die 'usage: dm.sh up <job note>, or dm.sh up <owner/repo> <name>'; cmd_check "$1" || die 'not started: the lines above name what is missing'
  W=$(cd "$(workof "$1")" && pwd -P); NT=$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1"); SL="sh $HERE/dm.sh down $NT"; fi
  u_t=$(sed -n 's/^time-limit:[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$NT" | head -n 1); [ "${u_t:-0}" -le 1209600 ] || echo "note: time-limit: is above 14 days: when ViD is updated meanwhile, the folder this loop runs from may be removed 14 days later; start it again after an update"
  [ -n "$TK" ] || oneday "$NT"
  # one up at a time: .up.lock, held from the liveness check to the recorded pid; a standing one is never
  # removed by another up, which refuses and names it (one a killed up left is removed by hand)
  mkdir "$W/.up.lock" 2>/dev/null || die "another dm.sh up is starting a loop in $W now, or one was stopped midway: remove $W/.up.lock if no dm.sh up runs"
  trap '_x=$? _c=${BASH_COMMAND-exit}; rmdir "$W/.up.lock" 2>/dev/null; net_out || true; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "dm.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT
  ! lalive || die "a loop runs already in $W, pid $LP: dm.sh down first"
  sclaim   # one name, one live copy, claimed before the loop starts
  rm -f "$W/dm-stop" "$W/dm-loop.pid"   # the stop file an earlier down left would halt the new loop at its first tick
  own nohup sh -c '{ echo $$; sh "$2" stamp $$; } > "$1.t" && mv "$1.t" "$1"; shift 2; exec "$@"' sh "$W/dm-loop.pid" "$ROOT/devagent/test-manager/run.sh" sh "$HERE/dm.sh" loop "$NT" > "$W/dm-loop.log" 2>&1 < /dev/null 9>&-
  n=0; while [ ! -s "$W/dm-loop.pid" ] && [ "$n" -lt 20 ]; do sleep 1; n=$((n + 1)); done; [ -s "$W/dm-loop.pid" ] || die "the loop did not start: $W/dm-loop.log"
  echo "the loop runs, pid $(sed -n 1p "$W/dm-loop.pid"), its output in $W/dm-loop.log. Stop it with: $SL"; }
# down [<job note>] (R2): the stop file, then at most 120 seconds for the recorded loop to end; nothing is signalled
cmd_down() { echo "down at $(now)" > "$W/dm-stop"; lalive || { echo "the stop file is written; no loop dm.sh up recorded runs in $W"; return 0; }
  n=0; while lalive && [ "$n" -lt "${DM_DOWN:-120}" ]; do sleep 1; n=$((n + 1)); done
  ! lalive || { echo "the loop, pid $LP, still runs after $n s; it stops at its next tick"; return 1; }; echo "the loop, pid $LP, ended"; }
# used (R3): the loop's seconds since its start, or to its halt, of its time-limit; the agents' seconds and turns, the ended from agents.txt, the live so far
cmd_used() { t=$(date +%s); a=$(sed -n 1p "$W/dm-loop.start" 2>/dev/null || true); b=$(sed -n 2p "$W/dm-loop.start" 2>/dev/null || true); echo "loop: $([ -n "$a" ] && echo $((${b:-$t} - a)) || echo -) s of $(key time-limit | grep . || echo -) s"
  S=0; U=0; k=0; for i in $(agents); do x=$W/agents/$i; [ ! -d "$x/done" ] && runs "$x" || continue; k=$((k + 1)); S=$((S + t - $(cat "$x/start"))); U=$((U + $(h_turns "$x" | grep . || echo 0))); done
  cat "$W/agents.txt" 2>/dev/null | awk -F'\t' -v S="$S" -v U="$U" -v k="$k" '{ S += $4; U += $5; n++ } END { printf "agents: %d s, %d turns; %d ended, %d running\n", S, U, n, k }'; }
# follow [<mark>] (0.26.10.28.8, R12): the conversation's view of the loop, /vid:vid-devagent's. Read only: it writes nothing in the work folder,
# starts and stops nothing, and runs no model; a signal ends it alone. A pass is one dev manager, ended once the loop marks it taken; a stop is
# a `the loop stopped:` line of dm-report.txt (a pass's own report section there is not one). With no mark it prints whether the loop lives
# (a warning of its time limit that stands then, too) and `mark: <k>:<n>:<UTC>` (the newest pass written up, the lines of dm-report.txt read, when it was taken), and returns. With one it looks every DM_FOLLOW_TICK seconds (5)
# and returns as soon as a pass has ended, a stop is written or the loop is gone, or after DM_FOLLOW seconds (540, under the 10 minutes a
# conversation's call may take) with `nothing new`. Each pass, at most 5 a call: `pass <id> ended: ticket #<n>` (the tickets its agents and
# records worked on, else those its hand-back names), its hand-back's first 3 lines, each cut at 200 characters, and `pushed:` the
# vid-results branches its agents' logs name; each stop `stop: <line>`, at most 5; `loop: not running`; and the mark, at the last thing
# shown, so what one call leaves out the next shows at once
# (agents by their ids, never by their paths in a word list, so a work folder whose path holds a space is read whole)
# fpasses <after> [cut]: the passes ended past <after>; with cut (the loop gone), also one a halt cut off: written up (done), never taken
fpasses() { ls "$W/agents" 2>/dev/null | sed -n 's/^dev-manager-\([0-9][0-9]*\)$/\1/p' | while read -r k; do f=$W/agents/dev-manager-$k; { [ -f "$f/taken" ] || { [ -n "${2:-}" ] && [ -d "$f/done" ]; }; } && [ "$k" -gt "$1" ] && echo "$k"; done | sort -n || true; }
rlines() { if [ -f "$W/dm-report.txt" ]; then wc -l < "$W/dm-report.txt" | tr -d ' '; else echo 0; fi; }
# fhalts <after> <to> <since>: the numbers of the stop lines of dm-report.txt past line <after>, up to line <to>, written at <since> (UTC) or later:
# a fresh work folder's loop brings back the saved dm-report.txt after the mark was taken, and its old stops are not this loop's.
# With a fourth argument the stop lines alone; with none, ViD's silences (FB-7 B4) and the unlabelled lines (FP-P4 §9) and the time limit's warning too
fhalts() { [ -f "$W/dm-report.txt" ] || return 0; awk -v a="$1" -v b="$2" -v s="$3" -v o="${4:-}" -v u=" tickets carry no DevAgent" 'NR > a && NR <= b && $1 >= s && (index($0, " the loop stopped: ") || o == "" && (index($0, $1 " ViD has not answered #") == 1 || $2 == "stops-soon" || $2 ~ /^[0-9]+$/ && index($0, $1 " " $2 u) == 1)) { print NR }' "$W/dm-report.txt"; }
tks() { grep -E '^[0-9]+$' | sort -nu | sed 's/^/#/' | paste -sd ',' - | sed 's/,/, /g'; }
# fpass <dev manager's folder>: its end is the loop's taken, else the halt's write-up (done); with no hand-back there, the halt cut it off
fpass() { a=$1; E=$a/taken; v=ended; [ -e "$E" ] || { E=$a/done; [ -s "$a/handback" ] || v='cut off by the stop'; }
  P=$(find "$W/agents" -mindepth 2 -maxdepth 2 -name start -newer "$a/start" ! -newer "$E" 2>/dev/null | sed 's|/start$||; s|.*/||'); t=$({ for x in $P; do cat "$W/agents/$x/ticket" 2>/dev/null; done; find "$W/tickets" -name '*.txt' -newer "$a/start" ! -newer "$E" 2>/dev/null | sed 's|.*/||; s|\.txt$||'; } | tks)
  [ -n "$t" ] || t=$(grep -oiE 'tickets? #[0-9]+' "$a/handback" 2>/dev/null | sed 's/.*#//' | tks)   # a pass that only waited on an agent it did not start: the tickets its hand-back names as such, never a pull request's number
  case $t in '') t='no ticket named' ;; *,*) t="tickets $t" ;; *) t="ticket $t" ;; esac; echo "pass ${a##*/} $v: $t"
  if [ -s "$a/handback" ]; then head -n 3 "$a/handback" | cut -c1-200 | sed 's/^/  /'; else echo '  no hand-back'; fi
  # a report's id ends in its number: the role file's own forms (vid-results/req-<n>-…), which every dev manager reads, are not reports
  r=$(for x in "${a##*/}" $P; do grep -ohE 'pushed vid-results/[A-Za-z0-9._-]+' "$W/agents/$x/log" 2>/dev/null || true; done | sed 's/^pushed //' | grep -E '[0-9]$' | awk '!s[$0]++' | head -n 5 | paste -sd ',' - | sed 's/,/, /g'); echo "  pushed: ${r:-nothing}"; }
# the mark, <k>:<n>:<UTC>: past every pass already written up (an earlier loop's cut-off one included), the report's lines, and when it was taken
cmd_follow() { m=${1:-}; if [ -z "$m" ]; then k=$(fpasses 0 cut | tail -n 1); if lalive; then echo "loop: alive, pid $LP"; tstill; else echo 'loop: not running'; fi; echo "mark: ${k:-0}:$(rlines):$(now)"; return 0; fi
  K=${m%%:*}; r0=${m#*:}; NL=${r0%%:*}; S0=${r0#*:}
  case $K:$NL in *[!0-9:]*|:*|*:) die "usage: dm.sh follow [<mark>], a mark as follow printed it" ;; esac; case $S0 in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z) ;; *) die "usage: dm.sh follow [<mark>], a mark as follow printed it" ;; esac
  e=$(($(date +%s) + ${DM_FOLLOW:-540}))
  while :; do P=$(fpasses "$K"); n=$(rlines); H=$(fhalts "$NL" "$n" "$S0"); [ -z "$P" ] && [ -z "$H" ] || break; lalive || break
    [ "$(date +%s)" -lt "$e" ] || { echo "nothing new for ${DM_FOLLOW:-540} s; the loop runs, pid $LP"; echo "mark: $K:$n:$S0"; return 0; }; sleep "${DM_FOLLOW_TICK:-5}"; done
  # the loop gone: everything it wrote before it ended is read again (a halt written just before it), and a pass its halt cut off is shown too
  LA=1; lalive || { LA=''; P=$(fpasses "$K" cut); n=$(rlines); H=$(fhalts "$NL" "$n" "$S0"); }
  MORE=''; c=0; for k in $P; do c=$((c + 1)); [ "$c" -le 5 ] || break; fpass "$W/agents/dev-manager-$k"; K=$k; done; [ "$c" -le 5 ] || { echo 'and more passes: the next call shows them'; MORE=1; }
  c=0; for h in $H; do c=$((c + 1)); [ "$c" -le 5 ] || break; l=$(sed -n "${h}p" "$W/dm-report.txt"); case $l in *' the loop stopped: '*) echo "stop: $l"; tover "${l#* the loop stopped: }" | sed 's/^/  /' ;; *' stops-soon '*) echo "stops-soon: ${l%% *} ${l#* — }" ;; *" tickets carry no DevAgent's label: "*) echo "unlabelled: $l" ;; *) echo "vid-silent: $l" ;; esac; NL=$h; done; [ "$c" -le 5 ] || { echo 'and more stops: the next call shows them'; MORE=1; }
  [ "$c" -gt 5 ] || NL=$n
  # a loop that ended on dm.sh's own refusal (a clone that failed at its start, say) writes no stop line: its log's last line says why.
  # Said only once nothing is held back, so a call that stops at its cap is followed by the next, which returns at once
  # (and only when no stop line was written since the mark: an error the loop recovered from is no reason for its stop)
  if [ -z "$LA" ] && [ -z "$MORE" ]; then echo 'loop: not running'; l=$(tail -n 1 "$W/dm-loop.log" 2>/dev/null | cut -c1-300); [ -n "$(fhalts 0 "$n" "$S0" stops)" ] || case $l in 'dm.sh: '*) echo "  last words of its log: $l" ;; esac; fi; echo "mark: $K:$NL:$S0"; }
case $CMD in
  loop) cmd_loop "$@" ;; check) cmd_check "$@" ;; up) [ $# -ne 3 ] || [ -e "$1" ] || { OV=$3; set -- "$1" "$2"; }; cmd_up "$@" ;; down) cmd_down ;; next) [ ! -f "$W/dm-claimed" ] || cother || cmine; rm -f "$W/dm-stop-line"; if [ "${1:-}" = --wait ]; then n_s=540; [ "${2:-}" != --long ] || { n_s=1800; waited 1800 next; }; n_x=0; X=$(next_wait "$n_s") || n_x=1; rm -f "$W/.waits/$$"; printf '%s\n' "$X" | grep '^update: ' || true; [ "$n_x" = 0 ] || exit 1; X=$(printf '%s\n' "$X" | grep -v '^update: ' || true); else upd; r=0; X=$(cmd_next) || r=1; n_l=$(climit); X=$(nlines) || exit 1; fi; printf '%s\n' "$X"; case $X in stops-soon*) twarned ;; esac; ! conv "$N" || { pt "$X"; n_l=$(printf '%s\n' "$X" | sed -n 's/^stop //p' | tail -n 1); [ -z "$n_l" ] || printf '%s\n' "$n_l" > "$W/dm-stop-line"; }; if printf '%s\n' "$X" | grep -q '^end '; then outc end; csave; ! conv "$N" || vdrop; else outc next; csave; fi ;; asked|answered) cmd_asked "$CMD" "$@" ;; mark) r=0; cmd_mark "$@" || r=$?; csave; exit "$r" ;; merge) r=0; cmd_merge "${1:-}" || r=$?; csave; exit "$r" ;; beside) cmd_beside ;; others) cmd_others ;; start) s_lim=$(climit); case $s_lim in 'stop '*) echo "$s_lim"; exit 0 ;; esac; cmd_start "$@"; tsay "$s_lim"; csave; bkick ;; wait) cmd_wait "$@" ;; list) cmd_list ;; here) [ $# -ne 3 ] || [ -e "$1" ] || { OV=$3; set -- "$1" "$2"; }; cmd_here "$@" ;; 'done') cmd_done "$@"; csave ;; stopped) cmd_stopped "$@" ;;
  take) A=$(folder "${1:-}"); ended "$A" || die "${1:-} is still alive"; cat "$A/handback"; led "$A"; sended "$A"; : > "$A/taken"; csave ;;
  stop) A=$(folder "${1:-}"); stop_ "$A"; [ -z "${RU:-}" ] || die "${A##*/} is not stopped: run.sh could not say that its process is still its own, so nothing was signalled"; led "$A"; sended "$A"; : > "$A/taken"; echo "$(now) stopped ${A##*/}: what it started for a look may still stand" >> "$W/dm-report.txt" ;;
  doubts) if cmd_doubts "$@"; then _dr=0; else _dr=$?; fi; csave; exit "$_dr" ;; used) cmd_used ;; measure) cmd_measure "$@" ;; follow) if [ "${2:-}" = --long ]; then DM_FOLLOW=${DM_FOLLOW:-1800}; fi; cmd_follow "${1:-}" ;; view) cmd_view ;;
  speed-again) cmd_again "${1:-}"; csave ;;
  live) conv "$N" || exit 0; [ "$(sed -n 1p "$W/live.txt" 2>/dev/null | cut -f2)" != stopped ] || exit 0; lsync stop; bkick ;;   # BL2-1 D1: a stop stands until the conversation's next step, looked at again under the lock
  *) die 'usage: dm.sh loop|check|up|down|here|next|mark|merge|others|asked|answered|start|wait|done|stopped|take|stop|doubts|list|used|measure|follow|live|speed-again …, see its head' ;;
esac
exit
