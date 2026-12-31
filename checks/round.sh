#!/bin/sh
# Purpose: ViD's round (v0.26.10.25.1 R4, R5, R10): what the run manager does that needs no judgement, so a long session spends almost nothing
# while nothing is new. It reads no code, runs nothing and starts no agent. The session, skills/vid-run, does what does need judgement.
# FP-P2 REC-1: every save the round makes is checked, the one after a stage's close among them: a save github.sh refuses (another folder
# saved since, or the lock another session's) ends the round `error state-save`, its records kept in the folder.
#   wait   R3's read each VID_WAIT_TICK seconds (else `wait-tick:` in .vid/tw/settings, its last tick cut to the wait's end, else 60), with no model. Prints `new` as soon as something is new from the dev side, or `timeout` after
#          VID_WAIT_MAX seconds (540, under the ten minutes a foreground command may take; with --long 1800, for a conversation that runs it in the
#          background and ends its turn beside it: half of the hour in which the other side's silence alarm and a session's kept context both run out);
#          either way it renews the lock, a long one also on its way, before the lock's 15 minutes are out. With --long, a wait that finds one of its own conversation running is
#          `busy` at once, never a second one behind it; and in GitHub auto prints before it what the dev side shows it works on, `on #<n>: taken by <who> · pull request #<p> open, a draft`. ViD's own posts never end a wait; a walk of ViD's that has ended does, once (walkn_). ECOSYSTEM (EC-3.2, EC-4.4): in a project
#          in an ecosystem (a vid-ecosystem block, or .vid/ecosystem) each tick also makes one GET on the hub, its main (github.sh hub-list
#          --main), which joins the signature, so a hub merge ends a wait `new`; the hub is never read further there. CALL-COST §5.4 (part
#          8): each tick first asks GitHub whether anything changed (github.sh probe: the newest updated issue or pull request, main and the
#          report branches, and the hub's main); nothing since the read before: no read, that read's signature as before.
#   step   renews the lock; reads; fetches if anything is new; stops on an open ticket issue the log does not hold; records each merge, closes its
#          ticket's issue, and writes the interim `closed <step>` when it was the step's last open ticket; withdraws a ticket closed outside ViD
#          (`closed-outside <n> …`, 8.1b R1) and reopens a closed step a reopened ticket reaches (`step-reopened <s> #<n>`, or `closed-stage-rows
#          <s> <N>` for a stage already closed, R3); answers each unanswered `vid: decide <head>`, saving before it posts; the closes owed
#          (close.sh owed, each step's `close.sh decide`), the walk's pending acts (walk.sh pending) and the owner's grade asks (grade.sh step);
#          `summary <N>` for a stage close owed with no summary yet, `plan-stage <N>` while the next stage has no step; the queue's lines
#          (queue.sh sync) and `update` when the progress update is due; the alarms; RUN-STATE.md; the save. 0.26.10.29.5 (DP-1 R2): after the
#          grade asks, `decisions.sh record`, its lines as they are. One line for each thing done and
#          each thing that waits: `decided`, `merged`, `held <row>`, `question <n>`, `note #<n> <k> <first line>` (FB-7 B7), `flag <word>`, `nothing-left` (no ticket open, no task held
#          for its DevAgent and no step can start) or `idle`, and `progress:`. In GitHub auto, at the owner's pause (`run: stopped owner asked to pause`), with nothing out (out_), the last
#          line is `paused: nothing is out: …` in place of all of these: the run ends with no wait. FB-1 B5: in GitHub auto, `retry spec-publish <12>` in place of both while
#          .vid/tw/spec-owed holds a folder publish left unfinished. FB-7 D2: so too `retry tickets`, while .vid/round/retry-tickets
#          stands (a ticket was refused for a file being written, or next stopped for a decision; next clears it) and the writer's gate is open.
#          In GitHub auto a ticket that `writer.sh due` owes an update is not decided, here and by accept: `waits for its update: #<n>`, new work for next;
#          `waits for its update, after "continue": #<n>` in a pause and `waits for its update: #<n>, refused: <why>`, or `…, what it is owed could not be read: <why>`, are not. updue_, below.
#          ECOSYSTEM (EC-3.1, EC-3.7, EC-4.4), in a project in an ecosystem: the hub's read (checks/ecosystem.sh read) right after the code
#          repository's, then the signature, the fetch and the watch's lines; its lines kept in .vid/round/eco; `hub-changed <main>` and
#          `hub-proposal #<n> <head12>` printed as main-changed is, at every step while unjudged, `hub-baseline <main12>` as the read gives it,
#          and each standing line (hub-pending, eco-due, eco-index, eco-provides, eco-seam, unread) once, when the read before lacked it; the
#          hub's main in the signature (a hub move alone fetches no results); a step refused while its stage has an unmet `outside:` line
#          (ecosystem.sh status) is work left, so no `nothing-left` while a step waits on the hub. With neither, no ecosystem.sh, no hub call.
#   next   renews the lock; nothing if the run is stopped, which a recorded pause is; the export (0.26.10.29.5, DP-1 R2: before the owed asks),
#          then with layout: one its publish into the code repository's folder (GM-4 K13, github.sh spec-publish; FB-1 B5: a failed
#          GitHub call there `failed spec-publish <12>: …`, recorded under no key; SPEC-ON-GITHUB R9: its line `ViD github: replaces
#          files edited in <folder>: <paths>` printed as it is);
#          the closes' owed asks; the sync; each line `writer.sh due` owes, in order; in GitHub auto it ends between two of them, `to decide now: #<n>, <k>
#          tickets still to update`, once a decision can be made (due_), and says `to decide now: #<n>` at its end when one can be made then: a step comes next;
#          then each step in plan order `plan.sh start` passes, up to the open-ticket limit, published through github.sh tw-publish (GM-4 K1:
#          the steps every publish takes, the admission first). A save follows each post. `published <n>`; a refusal is
#          a line once, tried again only after the plan or the handed record changed. FP-P3 R7.5: in both its loops (in turn too) a step not
#          started goes out only once `plan.sh ready <step>` prints `ready <step>`; else refused, once, tried again also after
#          .vid/plan/ready changes; CALL-COST §8.2 (part 8): those refused in a call said in one line, `refused start, not ready: <k>
#          step(s) — <step> <step> …; each one's reasons: sh checks/plan.sh ready <step>` (before, a line a step, `refused start <step>:
#          not ready — <its lines>`). A started step's follow-up, fix and reached tickets are never held so.
#   step   FP-P3 R7.5, in GitHub auto: `ready-due <step>` for each step `plan.sh ready due` names: at every step while what `plan.sh ready
#          <step>` prints holds a line but `waiting …` (ViD's own read or settlement owed); a step waiting on the owner alone, once until
#          that print changes (.vid/round/ready-due); something new. A step refused and not ready is work left (no `nothing-left`), unless
#          all it lacks is the owner's answer to an own question (`waiting`). BL-B2 R6: every step's readiness is read once a call, by
#          `plan.sh ready due --states` (scratch .vid/round/rds); a step it does not hold is read by `plan.sh ready <step>` as before.
#          TECH-DESIGN §8, in GitHub auto, where .vid/plan/ready marks a part for a technical design: `design-due <step> <k> <what>`, each line of
#          `plan.sh designs due`, at every step while it is ViD's turn (not while the run is paused), and work left, so no run ends while one is due,
#          its step started or not, nor while a step's design waits for a task's result. A step that lacks only its design is `ready-due` once.
#   read   (GM-4 F3) the one read of GitHub, github.sh round-read, written whole to .vid/round/read (lib.sh put); in GitHub manual with
#          --bodies, the ticket bodies, sub-issues and assignees after it, as /vid next reads them. A read that fails leaves the file as it
#          was, names the failure and exits 1. It prints nothing when the read succeeds (but the changes handed in, below), and writes nothing under .vid/ but .vid/round/
#          (FB-4 B1: in GitHub manual with layout: one, the folder's names and ids among it, github.sh spec-folder; that one failing is said and stops nothing)
#          (FB-3 D2: and its part in .vid/face, where a call named its parts; the read done, the next part, for next.sh triggers writes nothing).
#          ECOSYSTEM (EC-3.1): then, in a project in an ecosystem, the hub's read (step's), its lines in .vid/round/eco for next.sh triggers; one
#          that fails is said on stderr and stops nothing.
#   wait, step, read   (SPEC-ON-GITHUB part 2, R15, R16) with a spec-home: in the settings alone, the changes handed in are read (change.sh read, chr_): in GitHub auto at
#          each step and at each wait's end, which ends `new` on a line of it; in GitHub manual at `read`. Its lines are printed as they are
#          (`change-due <n>` and the others, change.sh's header); no check runs in here: change.sh check is a command of its own, beside the round, and a change whose check runs is not named. What ViD owes on one is work
#          left (no `nothing-left`); one that waits on the owner holds nothing
#   wait, step   (docs/specs/THREE-LAYERS-2-SPEC.md, R8) in GitHub auto, where a request to who writes the spec was made (.vid/tw/asks/log): the step prints
#          ask.sh list's lines as they are, each until it is done, and one that is work left stands against `nothing-left`; the wait ends `new` on
#          `ask-ready <K>`, an answer there and not taken. Both kinds: the end of what the run started beside itself for one, a change's check, the writer or
#          a reading, ends the wait `new` within 5 seconds, once, seen in its files alone (side_); and news in the spec's home, by one GET a tick, has the
#          changes read then, which ends it when a line comes of it (homen_), or an answer to a request that is out there (THREE-LAYERS-3; askhome_). GitHub manual's are the call's (next.sh)
#   asks   (GM-4 E5) next's first part alone: renews the lock, reads, the export, then the owed asks, okays and stage close; next calls it,
#          so GitHub auto is unchanged (a stage close ends next there). In GitHub manual no export (a write to the spec repository, done only
#          inside a move the owner names, GM-2 T1); the owed asks, okays and stage close as in GitHub auto (GM-4 K11: the stage's too).
#          Its lines as close.sh prints them
#   accept <ticket> [<commit>]   (GM-4 E13) the one entry of every GitHub manual decision, /vid:vid-accept-step's: renews the lock;
#          the read and results-fetch first, so a report just pushed is seen; the commit checked on the code repository's main, its
#          first-parent line (git rev-list --first-parent refs/heads/main in .vid/code): one off it is answered `ticket: not yet` with
#          the one line `not on main — <commit>`, no row moved; with no commit, the newest commit of that line at which a result report holds a case of one of
#          the ticket's rows (`refused #<n> no results on main` with none, nothing posted; FB-3 A1.3: at a commit named with none, `refused #<n> no
#          results at <c12>`, but the ticket's unanswered ask there is answered once, FB-6 A2.2: `ticket: not yet`, `no results at this commit — …`
#          (results.sh missing), `decided #<n> <c12> ticket: not yet — no results`; either way a `missing #<n> <c12> — …` line; FB-3 A4: either ends naming the command that records it accepted outside ViD; after either, each of the ticket's report branches left out or refused, `report left out — …`); when the decision
#          would be accepted but for ViD's own review, `review #<n> <c12>`, nothing decided or posted and the ask still owed; results.sh read --ticket <n> --at <c>,
#          decide.sh decide --ticket <n> --at <c> --post (an unanswered ask at c always answered, else posted only when changed), the
#          queue synced and the records saved. On `ticket: accepted` the acceptance is the ticket's merge (E4): decide.sh merged
#          --ticket <n>, `step-<n>-<c12> <n> <c> <c>` in .vid/decide/merges and its id in merged-prs. An accepted ticket asked again
#          is answered `ticket: accepted at <its merge's commit12>; its close runs there`, nothing decided again; a ticket closed
#          as completed is decided as an open one (FB-6 A1), one closed for another reason refused, naming /vid:vid-tickets reopen and withdraw (E6). Lines: `decided #<n> <c12> <the ticket line>`,
#          `accepted #<n> <c12>`, `refused #<n> <why>`; FB-1 C2: after each `decided` line, in step and accept alike, one `weak <row>
#          <#n or pull request> <head 12> — <the row's text>` line for each row of that decision reading `failing, a weak test`, DEC-1: `told <#n or pull request> <head 12> — …` (told_), then `stopped <#n or pull request> <head 12> — <why>` once, when that
#          decision stopped the ticket's step (decide.sh conv_). In GitHub auto it decides the open pull request naming the ticket at its
#          head, as step does, at the owner's word (`decided <p> <head12> …`)
#   accept <ticket> <commit> --outside "<words>" | accept --rows "<ids>" --outside "<words>"   FB-3 A4, both modes: what the owner accepted outside
#          ViD, recorded by their words (decide.sh outside): a ticket, at a commit of main's first-parent line, its merge line as an
#          acceptance's; or rows of no published ticket, with no commit. Nothing posted, but in GitHub auto the ticket's issue is closed
#          with one comment once the records are saved (PH-8, oaclose_), at the next step when GitHub refuses it. PH-9: refused while the
#          commit does not hold the work of a pull request naming the ticket (outopen_), or those could not be read. `left <row>: <why>`, `recorded <k> rows …`,
#          `accepted #<n> <c12>, outside ViD, by the owner's words`, `refused [#<n>] <why>`;
#          of a ticket accepted already, its rows with no acceptance alone, `recorded <k> rows …`, or refused, its failing and held rows named
#   accept --tickets "<n>[@<commit>] …" --outside "<words>"   FB-3 E1: several tickets so, one lock, read and save; each at the commit named, else
#          its accepting decision comment's (github.sh ticket-decided), when main's first-parent line holds it, else at main's newest, its
#          line and its record saying so; one refused stops no other. FB-3 E2: after a record, with no engines on the handed record,
#          `engines not named — /vid:vid-accept-step engines "<primary> <other>…" "<words>"`
#   FB-5 B1 (GitHub manual): <commit> may also be the head of a step's own pull request whose ask stands in .vid/decide/pr-asks (`<p> TAB <n> TAB
#          <commit>`): decided by the same rules from the reports there and ViD's one review, answered on that pull request (a `request` line on
#          the ticket too), nothing on record at it; once that head is merged on main's own line, in step or in the same act, the acceptance is
#          on record at its merge (decide.sh merged --ticket, the merges line with the head and the merge), `accepted #<n> <m12>, the merge of
#          pull request #<p>`, nothing posted. `undecided #<n> <c12> — <why>`, the owner alone at each call: not one commit, an older head, another head
#          merged, a merge off main's line, another of its pull requests open, a task's line changed since its acceptance (P9-7). At a decision's end `lacks #<n> <c12> — …` (B1.8)
# GM-4 E5, in GitHub manual: step, asks and accept run; wait and next (its publishing on its own) refuse at the start (GM-1 S1), in one
# line naming /vid next, exit 2, writing nothing. step there, by GM M8 (only a ticket is decided, at a commit of main): the asks are
# the tickets' (a `vid: decide <7 to 40 characters of a commit>` comment on a published ticket's issue or, FB-5 B1.4, at the head of a pull
# request whose ticket line is that ticket, unanswered while no `vid: decision <it>` follows),
# and step decides none: `decide #<n> <commit>` for each ticket owed a decision (an unanswered ask; a ruling or answer touching its
# newest asked commit), for accept; and for each published ticket, not withdrawn, with no acceptance on record and no such line yet, that is
# accepted already (decide.sh outside --ticket <n> --already --test, its one test), `decide #<n> <c12>`, c12 main's newest commit, at each step
# while it stays so; accept <n> <commit>, the commit on main's first-parent line, records such a ticket's acceptance there (decide.sh outside
# --already, no words), its merge lines as an outside acceptance's, nothing posted but the answer to an unanswered ask of the team's (as an
# accepted ticket's): `accepted #<n> <c12>, every row accepted already`;
# a piece's pull request (its line names no published ticket) asking `vid: decide` is never answered, listed once a head, `context
# unit-ask #<p> <its ticket line's number or -> <head12>`; each merge not recorded goes to .vid/decide/unit-merges (`<p> <ticket line's
# number or -> <head> <merge>`), deciding and closing nothing, `unit-merged <p> <ticket or ->`; a published ticket closed on GitHub, not
# withdrawn and not accepted, is told by next.sh triggers at every call (FB-6 A1.3, `context closed`), never withdrawn, no
# step reopened; no stray stop (it guards the round's own publishing); the alarms ticket-hours, devagent-quiet,
# devagent-stopped and ticket-left (FB-2 A3) not raised; no `update`. GM-4 K4: `summary <N>` writes no facts (the move write-summary does), and the step's walk,
# walk-read and summary lines are kept in .vid/next/stage-moves for the call to list as the owner's moves.
# FB-7 B2: in GitHub auto wait, step, next, asks and accept act one at a time (.vid/round/lock): a second one prints `busy: round.sh <what>,
# since <UTC>, pid <p>`, exits 5 and writes nothing.
# An error names its step and exits 1; a lost lock prints `lock-lost` and exits 3; an open ticket the log does not hold prints `stop stray …` and exits 4, in step and in next, and nothing more is written.
# `stand-in: on` in .vid/tw/settings, off by default and never written by ViD: a held row with only its evidence missing is accepted, a held weak
# test ruled a known limit, each --by stand-in, a line in .vid/tw/stood-in-answers.txt. A held product failure waits, switch or no switch.
# Settings: ticket-hours: (8), quiet-hours: (1), open-tickets:. Records: .vid/decide/merged-prs, refused, flags, accepted-log, saved; .vid/round/, not
# (ECOSYSTEM: .vid/round/eco, the hub read's lines, and .vid/round/hub-tick, the hub main the signature holds, among it).
# FP-P2 OW-5: every subcommand, read among them, first rolls back a landing stopped from outside (lib.sh landing_recover), before it reads
# anything; a failed recovery ends the round with its line.
# serves: tickets (0.26.10.28.4, M9)
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
[ -f .vid/RUN-STATE.md ] && [ -f .vid/tw/settings ] || { echo "ViD round: run it at the top of ViD's repository, in ticket mode" >&2; exit 2; }
trap 'stopsay $? "${LINENO:-}"' EXIT; landing_recover   # FP-P2 OW-5: every subcommand, read among them, rolls back a landing stopped from outside first (lib.sh)
# GM-1 S1: /vid run's loop does not drive a project in GitHub manual; the backstop of the run skill's own refusal, before anything is written
# GM-4 E5: in GitHub manual step, asks and accept run when the call runs them; wait and next's publishing on its own still refuse
if manual; then case ${1:-} in wait|next) echo "ViD round: refused — this project is in GitHub manual: /vid run does not drive it; call /vid next" >&2; exit 2 ;; esac; fi
D=.vid/decide; L=.vid/round; LOG=.vid/tw/log; HAND=.vid/tw/handed; mkdir -p "$L"
# FB-7 B2: one_ <command>, in GitHub auto wait, step, next, asks and accept act one at a time, under .vid/round/lock (lib.sh lock_take), freed at
# exit. One that finds it held by a live process prints `busy: round.sh <what>, since <UTC>, pid <p>`, exits 5 and writes nothing; a wait looks
# for the round until its own limit first, so a session is not called back at once, and goes on with what is left of it. read is not held
WMX=${VID_WAIT_MAX:-540}; [ "${1:-}:${2:-}" != wait:--long ] || WMX=${VID_WAIT_MAX:-1800}
one_() { W0=$(date +%s); _s=0; [ "$1" != wait ] || _s=$WMX; [ "${2:-}" != --long ] || [ ! -d "$L/lock" ] || ! grep -q '^round.sh wait,' "$L/lock/what" 2>/dev/null || ! grep -qx "claude=${CLAUDE_PID:-}" "$L/wait" 2>/dev/null || _s=0
  lock_take "$L/lock" "$_s" || { _n=0; until [ -s "$L/lock/what" ] || [ "$_n" -ge 3 ]; do sleep 1; _n=$((_n + 1)); done   # it names itself just after it takes the lock
    b=$(cat "$L/lock/what" 2>/dev/null); echo "busy: ${b:-round.sh, since $(stamp)}, pid $(cut -d' ' -f1 "$L/lock/h" 2>/dev/null)"; exit 5; }
  trap 'stopsay $? "${LINENO:-}"; lock_free "$L/lock"' EXIT; echo "round.sh $1, since $(stamp)" > "$L/lock/what"
  [ "$1" != wait ] || waits_ "$(date +%s)" $((WMX - $(date +%s) + W0)); }
# waits_ <start> <max>: this wait's record for the watcher and the panel, from its first moment, so a turn that ends beside it finds it; gone at its end. claude= is the
# conversation it wakes: a long wait ends with it, so one opened again is never told that a wait runs which cannot wake it
waits_() { printf 'start=%s\nmax=%s\npid=%s\nclaude=%s\n' "$1" "$2" "$$" "${CLAUDE_PID:-}" > "$L/wait" || exit 1; trap 'stopsay $? "${LINENO:-}"; rm -f "$L/wait"; lock_free "$L/lock"' EXIT; }
case ${1:-} in wait|step|next|asks|accept) manual || one_ "$1" "${2:-}" ;; esac
[ "${1:-}" = read ] || { mkdir -p "$D"; touch "$D/merged-prs" "$D/refused" "$D/flags" "$D/accepted-log" "$D/rulings" "$D/unit-merges"; }   # GM-4 F3: the read writes its file alone
TAB=$(printf '\t'); DID=''
gh_() { VID_CALLER=round sh "$HERE/github.sh" "$@"; }; dec() { sh "$HERE/decide.sh" "$@"; }; wr() { sh "$HERE/writer.sh" "$@"; }   # 0.26.10.29.2 (R12): the round marks its own calls
PX=$(skey labels-prefix)
# why_: why the call whose standard error $L/e holds stopped: its last line; decide.sh's own of where it stopped only when there is no other
why_() { _wy=$(grep -v '^ViD decide: stopped at line ' "$L/e" 2>/dev/null | grep . | tail -n 1); [ -n "$_wy" ] || _wy=$(grep . "$L/e" 2>/dev/null | tail -n 1); printf '%s\n' "$_wy"; }
fail() { [ -n "$2" ] || set -- "$1" 'it stopped, and said nothing of why'; rnr_; n=$(($(cat .vid/round-errors 2>/dev/null || echo 0) + 1)); echo "$n" > "$L/re" || exit 1; put .vid/round-errors < "$L/re" || exit 1; ev "round-error step=$1 count=$n"; rneed; STS_=1; echo "error $1 ($n running): $2"; exit 1; }
# FB-3 D2: a call that ends here leaves its part stopped, with what it needs; not one marked as another script's (VID_CALLER: /vid mode
# says its own stop, and next-move.sh goes on after a read that fails)
rneed() { [ -n "${VID_CALLER:-}" ] || pneed "${1:-a look at the chat, which says why it stopped}"; }
# CALL-COST §8.2 (part 8, AC-4: a long step is never silent): pnow_ <the item>, under the part that stands (lib.sh prog now), the item the
# step or next waits on now; no process while no part is named (no .vid/face/wait: /vid run's own round)
pnow_() { [ -f .vid/face/wait ] || return 0; prog now "$1"; }
stray() { for n in $(tickets); do grep -qE "^(published|asked) $n " "$LOG" 2>/dev/null || { ev "round-stop stray=$n"; echo "stop stray: #$n is an open ticket the log does not hold: a publication's save was lost, so nothing more is published"; exit 4; }; done; }
renew() { rc=0; gh_ lock-renew > "$L/e" 2>&1 || rc=$?; [ "$rc" != 3 ] || { echo 'lock-lost'; exit 3; }; [ "$rc" = 0 ] || fail lock-renew "$(tail -n 1 "$L/e")"; }
# GM-4 F3: rd_, the one read into .vid/round/read, with --bodies in GitHub manual (E4: the sub-issues a merge there is mapped by); read_, the
# round's own, a failure its error
# EW-4.1: rd_ --watch, the step's read, the watch read after it (.vid/round/watch); the wait's tick reads none, so a new finding wakes no wait
rd_() { RB=${1:-}; ! manual || RB=--bodies; gh_ round-read $RB > "$L/rd" 2> "$L/e" && put "$L/read" < "$L/rd" || return 1
  [ -z "$CVF" ] || { : > "$CVF/read"; [ -n "${VID_READ_TICKETS:-}" ] || rm -f "$CVF/posted"; }; }
# CALL-COST §8.1, §4.3 (call-cost part 8): in GitHub manual, CVF, the call's folder (lib.sh vcf), none outside a call. Its `read`, put by rd_
# at each read of this call; its `posted`, the issues a write of this call named, `-` a pull request's post (github.sh gpost), dropped by a whole read. cr_: the
# call's read is made: the mark, the read there, not older than read.prev, its round part read (github.sh rscope_ok's own test, so the
# scoped read is taken). own_ <rd_'s flag or -> [<ticket>…]: an own-work entry's read (step, each accept, asks): with the call's read, a
# scoped read (VID_READ_TICKETS) of the tickets named and what was posted since, none when both are none; else whole, as before.
# ownend_: after the entry, a scoped read of what it posted, so the call's lines after it read GitHub as it holds them
CVF=''; ! manual || CVF=$(vcf) || CVF=''
cr_() { [ -n "$CVF" ] && [ -f "$CVF/read" ] && [ -s "$L/read" ] || return 1; [ -z "$(find "$L/read.prev" -newer "$L/read" 2>/dev/null)" ] || return 1; ! grep -q '^unread	round	' "$L/read"; }
cpo_() { [ -n "$CVF" ] && [ -s "$CVF/posted" ] || return 0; sort -un "$CVF/posted" | tr '\n' ' '; }
sread_() { ( VID_READ_TICKETS=$1; export VID_READ_TICKETS; rd_ ) || fail round-read "$(tail -n 1 "$L/e")"; rm -f "$CVF/posted"; }
own_() { _of=$1; shift; if cr_; then _ot="$* $(cpo_)"; case $_ot in *[0-9]*|*-*) sread_ "$_ot" ;; esac; elif [ "$_of" = - ]; then read_; else read_ "$_of"; fi; }
ownend_() { cr_ || return 0; _ot=$(cpo_); [ -z "$_ot" ] || sread_ "$_ot"; }
# FB-4 B1: folder_, in GitHub manual with one repository, the read of the folder's names and ids (github.sh spec-folder, .vid/round/folder); one that
# fails is said and stops nothing
folder_() { manual && [ "$(skey layout)" = one ] || return 0; gh_ spec-folder > /dev/null 2> "$L/fe" || echo "ViD round: the folder's read failed, and the call goes on without it: $(tail -n 1 "$L/fe")" >&2; }
read_() { rd_ "$@" || fail round-read "$(tail -n 1 "$L/e")"; }
# EC-3.1, EC-3.7 (ECOSYSTEM): hub_, the hub's read (checks/ecosystem.sh read) in step and read, after the code repository's and never
# inside rd_, which the wait's tick runs; only in a project in an ecosystem (lib.sh econ), else no call at all. Its lines kept whole in
# .vid/round/eco (next.sh triggers reads them; HR set); the standing lines a read before it lacked in $L/eco-new. One that fails is said
# on stderr and stops nothing, .vid/round/eco as it was. EC-4.4: the main it read (.vid/hub/seen's), or, when it fails, the main
# the tick's GET lists, in .vid/round/hub-tick, the signature's one source in step and wait alike. Call-cost part 8 (§8.2): in a GitHub
# manual call, read once a call (its call's folder's `hub`, ok or failed): step and the read after it take that read's lines (HR, $L/eh,
# $L/eco-new as it left them), so whichever runs first reads the hub and the other prints as it would have
HR=''; hub_() { econ || return 0; [ -z "$CVF" ] || [ ! -f "$CVF/hub" ] || { [ "$(cat "$CVF/hub")" != ok ] || HR=1; return 0; }; [ -f "$L/eco" ] && cp "$L/eco" "$L/eco-was" || : > "$L/eco-was"
  sh "$HERE/ecosystem.sh" read > "$L/eh" 2> "$L/ee" || { echo "ViD round: the hub's read failed, and the call goes on without it: $(tail -n 1 "$L/ee")" >&2; htick_; [ -z "$CVF" ] || echo failed > "$CVF/hub"; return 0; }
  awk -F'\t' '$1 == "main" { print $2; exit }' .vid/hub/seen > "$L/hub-tick" 2> /dev/null || : > "$L/hub-tick"
  put "$L/eco" < "$L/eh" || exit 1; HR=1; [ -z "$CVF" ] || echo ok > "$CVF/hub"
  grep -E '^(hub-pending|eco-due|eco-index|eco-provides|eco-seam|unread)( |$)' "$L/eh" | while IFS= read -r l; do grep -qxF -- "$l" "$L/eco-was" || printf '%s\n' "$l"; done > "$L/eco-new" || :; }
# EC-4.4: hsig_, the hub's main in the signature, so a hub merge wakes a waiting run: .vid/round/hub-tick, which the step's read and
# the wait's tick both write (htick_, github.sh hub-list --main, one GET; one that fails keeps the last main), else .vid/hub/seen's main;
# with no ecosystem, no line
hsig_() { econ || return 0; m=$(cat "$L/hub-tick" 2>/dev/null); [ -n "$m" ] || m=$(awk -F'\t' '$1 == "main" { print $2; exit }' .vid/hub/seen 2>/dev/null); [ -z "$m" ] || echo "hub $m"; }
htick_() { econ || return 0; gh_ hub-list --main 2> /dev/null | awk -F'\t' '$1 == "main" { print $2; exit }' > "$L/hub-tick.n"; if [ -s "$L/hub-tick.n" ]; then mv "$L/hub-tick.n" "$L/hub-tick"; else rm -f "$L/hub-tick.n"; fi; }
# EW-4.7: bsync_, github.sh board-sync while a watcher: line stands: its line (`board #<n> made|edited`), a failure one line that stops nothing
bsync_() { grep -q '^watcher:' .vid/tw/settings 2>/dev/null || return 0; gh_ board-sync 2> "$L/be" || echo "board unwritten — $(tail -n 1 "$L/be")"; }
# EW-4.1, EW-4.2, EW-4.6 (ENGINEERS-WATCH): wsay_, from the read and .vid/round/watch, the lines vid-run and vid-next tell the owner at once:
# `watch unread — <why>` when the watch read failed; `watch-unregistered <k>`, the findings by logins on no watcher: or team-lead: line,
# said once while that count stands; `watch-hold <n> <N>` once for each finding not ruled whose body says `hold: asked for stage <N>`.
# Kept in .vid/round/watch-said
wsay_() { [ -f "$L/watch" ] || [ -f "$L/watch-unread" ] || return 0; touch "$L/watch-said"
  [ ! -s "$L/watch-unread" ] || echo "watch unread — $(cat "$L/watch-unread")"
  k=$(awk -F'\t' '$1 == "unregistered"' "$L/watch" 2>/dev/null | grep -c . || true); o=$(sed -n 's/^unregistered //p' "$L/watch-said" | head -n 1)
  { grep -v '^unregistered ' "$L/watch-said" || true; [ "$k" = 0 ] || echo "unregistered $k"; } > "$L/ws"; [ "$k" = 0 ] || [ "$k" = "$o" ] || echo "watch-unregistered $k"
  awk -F'\t' -v A="$D/queue/answers" -v S="$L/ws" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); X[x[2]] = 1 } while ((getline l < S) > 0) if (l ~ /^hold /) H[substr(l, 6)] = 1; close(S) }
    $1 == "wbody" && $3 ~ /^hold: asked for stage [0-9]+$/ && !(("watch:" $2) in X) && !($2 in H) { H[$2] = 1; n = $3; sub(/^hold: asked for stage /, "", n); print "watch-hold " $2 " " n; print "hold " $2 >> S }' "$L/watch" 2>/dev/null
  put "$L/watch-said" < "$L/ws" || exit 1; }
# what is new from the dev side: unanswered asks, unrecorded merges, blocked questions, a DevAgent's declaration, a ticket left
# GM-4 E1: in GitHub manual (MA) the asks are the tickets', `ask #<n> <commit>` (lib.sh tasks_; FB-5 B1.4: on a step's own pull request too); a merge in unit-merges
# is recorded (E4); an ask adopt_ dealt with, at this head under this first line (.vid/tw/adopts), is no news
# the DevAgent communication design §1, §5.1: unsd_, each deploy report that is pushed while no comment on its open okay says so, in the signature
# as a result once it has stood ten minutes (in GitHub manual at once): DevAgent's own comment, on its way, is what wakes the run first; one
# never made must not leave the report unread. .vid/round/unsaid: `<result> TAB <sha> TAB <first seen>`, from the read alone
unsd_() { awk -F'\t' -v OFS='\t' -v PX="$PX" -v U="$L/unsaid" -v NU="$L/unsaid.n" -v NOW="$(date +%s)" -v W="$(man_)" 'BEGIN { while ((getline l < U) > 0) { split(l, x, "\t"); T[x[1], x[2]] = x[3] } W = W != "" ? 0 : 600; printf "" > NU }
    $1 == "issue" && index("," $3 ",", "," PX "deploy,") { C[$2] = "\001" $4 "\001"; O[++m] = $2 } $1 == "result" && $2 ~ /^deploy-[0-9]+-[0-9]+$/ { split($2, a, "-"); if (a[3] + 0 > K[a[2]] + 0) { K[a[2]] = a[3]; S[a[2]] = $3 } }
    END { for (i = 1; i <= m; i++) { n = O[i]; if (!(n in K) || C[n] ~ ("\001vid: reported (d1|rh|d2|dn)-" K[n] "[^0-9]")) continue; r = "deploy-" n "-" K[n]; t = ((r, S[n]) in T) ? T[r, S[n]] : NOW; print r, S[n], t > NU; if (NOW - t >= W) print "result " r " " S[n] } }' "$L/read" && mv "$L/unsaid.n" "$L/unsaid"; }
sig_() { hsig_; unsd_; { [ -z "$(man_)" ] || tasks_ "$L/read" | awk -F'\t' '{ print "ask #" $1, $2, $3 }'; }; pubs_; awk -F'\t' -v M="$D/merged-prs" -v U="$D/unit-merges" -v MA="$(man_)" -v PX="$PX" -v W=" $(wdn | tr '\n' ' ') " "$QUESF$BLKL"'BEGIN { while ((getline l < M) > 0) m[l] = 1; while ((getline l < U) > 0) { split(l, x, "\t"); m[x[1]] = 1 } while ((getline l < ".vid/tw/adopts") > 0) { split(l, x, "\t"); AD[x[1], x[2], x[3]] = 1 } } !MA && $1 == "open" && $7 + 0 > $8 + 0 && index(W, " " $3 " ") == 0 && !(($3, $2, $4) in AD) { print "ask", $2, $4 } $1 == "merged" && !($2 in m) { print "merged", $2 } $1 == "issue" && blkl($3, PX) != "" { print "question", $2 } $1 == "open" && blkl($6, PX) != "" { print "question", $2 }
  function cnt(h, p,   c, i, n, k) { n = split(h, c, "\001"); for (i = 1; i <= n; i++) if (c[i] ~ p) k++; return k + 0 }
  $1 == "issue" && (index("," $3 ",", RUN) || index("," $3 ",", GRD) || index("," $3 ",", DPL)) { print "reported", $2, cnt($4, "^vid: reported ") }
  function cntq(h,   c, i, n, k) { n = split(h, c, "\001"); for (i = 1; i <= n; i++) if (isq(c[i])) k++; return k + 0 }   # FP-P3 R6: lib.sh isq
  $1 == "issue" { q = cntq($4); if (q) print "qs", $2, q } $1 == "open" { q = cntq($10); if (q) print "qs", $2, q }
  !MA && ($1 == "issue" || $1 == "open" || $1 == "merged") { nc = split($1 == "issue" ? $4 : $1 == "open" ? $10 : $6, nt, "\001"); for (i = 1; i <= nc; i++) if (nt[i] ~ /^[A-Z][A-Z]: / && nt[i] !~ /^(RM: |EN: |DM: taken |DM: not taken |DM: decision from |DM: left: )/ && !isq(nt[i])) print "note #" $2, i, nt[i]; else if (nt[i] ~ /^fact:/) print "fact #" $2, i, nt[i] }   # DR-5: the EN: lines of an engineer and the replies to them are no notes; nor a message taken (checks/tell.sh); one done is (AUTO-START, F-006): it ends the wait
  # what the dev side says of itself, which only the step reads: a DevAgent declared or signed off on the registry issue, and a ticket left
  $1 == "issue" && index("," $3 ",", REG) { k = cnt($4, "^vid: (devagent|retired) "); if (k) print "registry", $2, k }
  !MA && $1 == "issue" { k = cnt($4, "^DM: left: "); if (k) print "left", $2, k }
  $1 == "main" { print "main", $2 }
  NR == 1 { while ((getline l < RSK) > 0) { split(l, x, "\t"); RS_[x[1]] = 1 } }
  $1 == "result" && ($2 ~ /^stopped-/ || ST || ($2 in RS_)) { print "result", $2, $3 }' RUN=",${PX}run," GRD=",${PX}grade," DPL=",${PX}deploy," REG=",${PX}registry," RSK="$L/reports-skipped" ST="$(grep -q '^devagent-stopped ' "$D/flags" 2>/dev/null && echo 1)" "$L/read"; }   # v0.26.10.28.2 (R4): the code repository's main, so a wait notices it
# PD §2.2, §2.4, §2.6 (PARALLEL-DEVAGENTS): regsync_, in GitHub auto with a registry, first in step and next: github.sh registry-sync, its lines
# (`registry #<n> made`, `routing <token> before #<n>`), the records saved once the issue is made, so a lost save never makes a second.
# routing_: routing began (its line in .vid/tw/log); RTK, RTB its bare-mark token and its before number, RTA its at= in seconds
regsync_() { manual && return 0; [ -n "$(devagents)" ] || { rm -f "$L/devagents"; return 0; }; gh_ registry-sync > "$L/rg" 2> "$L/e" || fail registry "$(tail -n 1 "$L/e")"; cat "$L/rg"
  ! grep -q '^registry #[0-9]* made$' "$L/rg" || gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; }
routing_() { ! manual && grep -q '^routing ' "$LOG" 2>/dev/null && [ -n "$(devagents)" ] || return 1; _rl=$(grep '^routing ' "$LOG" | head -n 1); RTK=$(printf '%s\n' "$_rl" | tr ' ' '\n' | sed -n 's/^stage=//p'); RTB=$(printf '%s\n' "$_rl" | tr ' ' '\n' | sed -n 's/^before=//p'); RTA=$(epoch "$(printf '%s\n' "$_rl" | tr ' ' '\n' | sed -n 's/^at=//p')"); }
# PD §2.3: holders_, while routing, each open issue of the four kinds and its holder, `<n> TAB <token, - none, = its label kept> TAB <the tokens of
# its holder labels, comma-joined, - none>` in $L/hn: taken, its earliest mark's token (a bare one the bare-mark token's on an issue up to the
# routing line's before, kept as it is after); untaken, a ticket its step's lane's holder (a fix ticket's step its published line's), a task the DevAgent its published line's to= names, else the stage holder, a run
# under .vid/decide/close/<step>/ its step's lane's holder, any other run, a grade and an okay the stage holder. $L/da the registry
# (lib.sh devagents), $L/sh each plan step's holder, `<step> TAB <token or ->`, by its lane (lib.sh steplane). A `<prefix>dev-<t>` label is a
# holder label only when t is a registry token, registered or retiring (.vid/tw/registry-body), or one in .vid/decide/holder-labels ($L/tks):
# any other, as a person's dev-docs, is no holder label, never removed and never counted. A DevAgent's board (.vid/tell/boards, checks/tell.sh)
# is its DevAgent's, whatever its marks
holders_() { devagents > "$L/da"; { cut -f2 "$L/da"; sed -n 's/^devagent: .*| token: \([^ |]*\).*/\1/p' .vid/tw/registry-body 2>/dev/null; cat "$D/holder-labels" 2>/dev/null; } | grep . > "$L/tks" || :
  for s in $(plan_steps); do printf '%s\t%s\n' "$s" "$(steplane "$s")"; done > "$L/sl"
  awk -F'\t' 'FILENAME == ARGV[1] { n = split($3, a, " "); for (i = 1; i <= n; i++) if (a[i] != "-" && !(a[i] in H)) H[a[i]] = $2; next } { print $1 "\t" (($2 in H) ? H[$2] : "-") }' "$L/da" "$L/sl" > "$L/sh"
  for a in "$D"/close/*/ask "$D"/close/*/*/ask; do [ -f "$a" ] || continue; s=${a#"$D"/close/}; s=${s%%/*}; i=$(sed -n "s/^issue$TAB//p" "$a" | head -n 1); [ -z "$i" ] || printf '%s\t%s\n' "$i" "$s"; done > "$L/ca"
  : > "$L/mv"; BK="${RTK:-}" ST="$(awk -F'\t' '$4 == 1 { print $2; exit }' "$L/da")" awk -F'\t' -v OFS='\t' -v PX="$PX" -v O=" $(onrec | tr '\n' ' ') " -v BB="${RTB:-0}" -v LG="$LOG" -v SH="$L/sh" -v CA="$L/ca" -v TF="$L/tks" -v DF="$L/da" -v MVF="$L/mv" -v SR="$D/step-holders" -v SL="$L/sl" -v BF=.vid/tell/boards '
    BEGIN { while ((getline l < BF) > 0) if (split(l, x, " ") == 2) BD[x[2]] = (x[1] == "-") ? "=" : x[1]; BK = ENVIRON["BK"]; ST = ENVIRON["ST"]; while ((getline l < SR) > 0) if (split(l, x, "\t") >= 3) { OL[x[1]] = x[2]; OH[x[1]] = x[3] } while ((getline l < SL) > 0) { split(l, x, "\t"); CL[x[1]] = x[2] } while ((getline l < TF) > 0) RTS[l] = 1; while ((getline l < DF) > 0) { split(l, x, "\t"); LIV[x[2]] = 1 } while ((getline l < LG) > 0) { n = split(l, x, " "); if (x[1] == "published") for (i = 3; i <= n; i++) if (x[i] ~ /^step=/) PS[x[2]] = substr(x[i], 6); else if (x[i] ~ /^to=/ && x[3] == "kind=task") TO[x[2]] = substr(x[i], 4) }
      while ((getline l < SH) > 0) { split(l, x, "\t"); SHD[x[1]] = x[2] } while ((getline l < CA) > 0) { split(l, x, "\t"); CS[x[1]] = x[2] } }
    $1 != "issue" { next }
    { L = "," $3 ","; t = index(O, " " $2 " ") || index(L, "," PX "ticket,"); r = index(L, "," PX "run,"); g = index(L, "," PX "grade,"); d = index(L, "," PX "deploy,"); if (!(t || r || g || d || ($2 in BD))) next
      cur = ""; m = split($3, lb, ","); for (i = 1; i <= m; i++) if (index(lb[i], PX "dev-") == 1 && (substr(lb[i], length(PX) + 5) in RTS)) cur = cur (cur == "" ? "" : ",") substr(lb[i], length(PX) + 5)
      if ($2 in BD) { print $2, BD[$2], (cur == "" ? "-" : cur); next }
      # FP-P4 §10: only the marks after the newest `vid: released` count; mv, the newest `vid: move <t>` after it; rl, the releases
      h = ""; mv = "-"; rl = 0; k = split($4, c, "\001"); for (i = 1; i <= k; i++) { y = c[i]; sub(/(\\r|\r|[ \t])*$/, "", y)
        if (y ~ /^vid: released( |$)/) { h = ""; mv = "-"; rl++; continue } if (y ~ /^vid: move [^ ]/) { mv = substr(y, 11); sub(/ .*$/, "", mv); continue }
        if (h == "" && y ~ /^vid: (claimed|started)( |$)/) { sub(/^vid: (claimed|started) */, "", y); sub(/ .*$/, "", y); h = (y != "") ? y : ($2 + 0 <= BB + 0 && BK != "") ? BK : "=" } }
      # FP-P4 §10: $L/mv, each ticket taken by a mark, `<n> TAB <the token of its mark> TAB <the lane holder of its step> TAB <the standing move or -> TAB <releases>
      # TAB <the holder of its step recorded at the last label pass, .vid/decide/step-holders, when the lane of the step changed since; - else>`
      if (t && h != "" && h != "=") print $2, h, ((($2 in PS) && (PS[$2] in SHD)) ? SHD[PS[$2]] : "-"), mv, rl, ((($2 in PS) && (PS[$2] in OH) && OL[PS[$2]] != CL[PS[$2]]) ? OH[PS[$2]] : "-") > MVF
      if (h == "") { if ($2 in TO) h = (TO[$2] in LIV) ? TO[$2] : (ST == "" ? "-" : ST); else if (t) h = (($2 in PS) && (PS[$2] in SHD)) ? SHD[PS[$2]] : "-"; else if (r && ($2 in CS)) h = (CS[$2] in SHD) ? SHD[CS[$2]] : "-"; else h = (ST == "" ? "-" : ST) }
      print $2, h, (cur == "" ? "-" : cur) }' "$L/read" > "$L/hn"; }
# lpass_ (PD §2.3), while routing: each issue's holder label set and every other removed (github.sh label, the prefix its own; the label made
# once a token, holder-label, .vid/decide/holder-labels), each set or moved a line `holder <n> <token or -> at=<UTC>` of .vid/decide/holders;
# nothing posted, and an issue already right is not edited. A label move ends no wait: the wake signature reads no label but the blocked one
lpass_() { routing_ || return 0; holders_; touch "$D/holders" "$D/holder-labels"
  while IFS=$TAB read -r n h cur <&7; do [ "$h" != = ] || continue; w=''; [ "$h" = - ] || w=$h; set --; a=''
    [ -z "$w" ] || case ",$cur," in *",$w,"*) ;; *) a=1 ;; esac
    for o in $(printf '%s\n' "$cur" | tr ',' ' '); do [ "$o" = - ] || [ "$o" = "$w" ] || set -- "$@" --remove "dev-$o"; done
    [ -n "$a" ] || [ $# -gt 0 ] || continue
    if [ -n "$a" ]; then grep -qxF "$w" "$D/holder-labels" || { gh_ holder-label "$w" > /dev/null 2> "$L/e" || fail label "$(tail -n 1 "$L/e")"; echo "$w" >> "$D/holder-labels"; }; set -- --add "dev-$w" "$@"; fi
    gh_ label "$n" "$@" > /dev/null 2> "$L/e" || fail label "$(tail -n 1 "$L/e")"; [ -n "$a" ] || [ -z "$w" ] || continue; echo "holder $n ${w:--} at=$(stamp)" >> "$D/holders"; done 7< "$L/hn"; mvpass_; }
# FP-P4 §10: mvpass_, in the label pass: a ticket taken by a mark (holders_' $L/mv) whose step's lane changed since the last label pass
# (.vid/decide/step-holders, `<step> TAB <lane> TAB <token or ->`, written at the end of each pass) and whose mark is the holder recorded
# there, now another DevAgent, and that no
# merged pull request of the read names, gets one comment, `vid: move <the new token>` then `by: RM`; once a move: not while the read shows
# that move standing (after the newest `vid: released`). A lane held by none asks no move; a step with no line, or an older two-field one,
# is only recorded, so a mark that was never its lane holder's (a bare mark before routing) is never asked to move; a lane handed to another
# DevAgent with no plan change moves no taken ticket (PARALLEL-DEVAGENTS §2.1: a DevAgent finishes the issues it marked first)
mvpass_() { while IFS=$TAB read -r n m w mv _rl o <&7; do [ "$w" != - ] && [ "$o" != - ] && [ "$w" != "$o" ] && [ "$m" = "$o" ] && [ "$mv" != "$w" ] || continue
    ! awk -F'\t' -v n="$n" '$1 == "merged" && $3 == n { f = 1 } END { exit !f }' "$L/read" || continue
    printf 'vid: move %s\nby: RM\n' "$w" > "$L/mvc" || exit 1; gh_ comment "$n" --body-file "$L/mvc" > /dev/null 2> "$L/e" || fail post "$(tail -n 1 "$L/e")"; done 7< "$L/mv"
  awk -F'\t' -v OFS='\t' 'NR == FNR { L[$1] = $2; next } { print $1, L[$1], $2 }' "$L/sl" "$L/sh" > "$L/shr" && put "$D/step-holders" < "$L/shr" || exit 1; }
# FP-P4 §10: mwait_, in the alarms while routing: `move-waiting <n> <old token>` while a ticket's `vid: move` stands with no `vid: released` after it
mwait_() { [ -f "$L/mv" ] || return 0; while IFS=$TAB read -r n m _w mv _rl _o <&7; do [ "$mv" != - ] || continue
    nm=$(m="$m" awk -F'\t' 'BEGIN { m = ENVIRON["m"] } $2 == m { print $1; exit }' "$L/da" 2>/dev/null); flag move-waiting "$n $m" "#$n waits for ${nm:-$m} to release it; that DevAgent may not be running"; done 7< "$L/mv"; }
# FB-7 B7: note #<n> <k> <first line>, a plain note of the dev side's in GitHub auto: a comment begun with a role's two letters and a colon, but
# ViD's own (RM:), a question or a left
# FB-3 A2: a left-out report branch's newest commit too, so one put right is fetched
# v0.26.10.28.6 (R3): the dev side's stopped reports, and while devagent-stopped stands every report, so a stop, and the report that clears it, end a wait
man_() { ! manual || echo 1; }
# FB-5 C2: pubs_, in GitHub auto, what stands on each logged publish the read shows open, `publish #<n> <words>` (lib.sh pubwords); in GitHub
# manual the call's `context publish` line says it
pubs_() { manual || pubwords "$L/read" | awk -F'\t' '{ print "publish #" $1 " " $2 }'; }
# GM-4 E2: accepted <n>, the ticket's merge on record in merges (E4's acceptance line, or a merge recorded in GitHub auto): its commit
accepted() { awk -F'\t' -v n="$1" '$2 == n { c = $4 } END { if (c != "") print c }' "$D/merges" 2>/dev/null; }
tickets() { awk -F'\t' -v GC="$(gclosedl)" -v O=" $(onrec | tr '\n' ' ') " -v T=",${PX}ticket," -v U=",${PX}run," -v G=",${PX}grade," -v P=",${PX}deploy," '$1 == "issue" && !index(GC, " " $2 " ") && (index(O, " " $2 " ") || index("," $3 ",", T) || index("," $3 ",", U) || index("," $3 ",", G) || index("," $3 ",", P)) { print $2 }' "$L/read"; }
# GM-4 E2, F13: open_, the open tickets: not accepted (accepted's merge on record), and in GitHub auto too not one whose first merged pull
# request in the read is a recorded merge. CALL-COST §8.2 (part 8): one awk over the tickets, and in the step worked out once, after the
# merges it depends on (opn_, at the alarms: $L/open, OPN), each later call reading it
OPN=''; open_() { [ -z "$OPN" ] || { cat "$L/open"; return 0; }
  tickets | awk -F'\t' -v MA="$(man_)" -v R="$L/read" -v MG="$D/merges" -v OMP="$D/merged-prs" 'BEGIN { while ((getline l < MG) > 0) { split(l, x, "\t"); A[x[2]] = x[4] }
      if (!MA) { while ((getline l < OMP) > 0) P[l] = 1; while ((getline l < R) > 0) { split(l, x, "\t"); if (x[1] == "merged" && !(x[3] in M)) M[x[3]] = x[2] } } }
    A[$1] != "" { next } MA || !(($1 in M) && M[$1] != "" && (M[$1] in P)) { print $1 }'; }
opn_() { OPN=''; open_ > "$L/open" || exit 1; OPN=1; }
plan_steps() { plan_block | sed -n 's/^step \([^ |]*\).*/\1/p'; }
started() { grep '^step-start ' .vid/metrics-events 2>/dev/null | grep -q " step=$1 "; }
# keys: KR, the refusal key (lib.sh rkey: the plan block, the handed record and (v0.26.10.28.2, R4) the newest tw-sync's main, so a ticket refused
# for want of main is tried again), and KS, the stage key (lib.sh stkey, low-1 R3), each computed once and cleared by each loop and each post
# FP-P3 R7.5: and KY, the readiness key, the refusal key with .vid/plan/ready (plan.sh ready's record), never cached: a start refused for
# readiness is tried again once a read or a settlement is recorded
KR=''; KS=''; keys() { [ -n "$KR" ] || KR=$(rkey); [ -n "$KS" ] || KS=$(stkey); KY=$({ echo "$KR"; cat .vid/plan/ready 2> /dev/null || :; } | cksum | tr -d ' '); }
refused() { keys; grep -qxF -e "$1 $KR" -e "$1 $KS" -e "$1 $KY" "$D/refused"; }
# refuse <what> <why> [stage|ready]: recorded under the refusal key, or under the stage key for a start refused for its stage (low-1, R3), or
# under the readiness key for a start refused for readiness (FP-P3 R7.5)
# FP-P3 R7.5: rhold_ <step>, a step not started is published only when plan.sh ready prints `ready <step>`; else its start is refused,
# one line, the lines it lacks as the why. rst_ <step>: 0 ready; 1 not ready, something it lacks RM's (anything but `waiting`); 2 it
# waits on the owner alone
# AC-4: rdn_, before a loop that may publish, the readiness of each plan step not started nor refused, read once into $L/rdn (plan.sh
# ready --states, one load); rhold_ takes a not-ready step's lines from it, and reads a step it holds ready, or does not hold, by plan.sh
# ready <step> itself, as before
rdn_() { : > "$L/rdn"; [ "$C" = 0 ] || [ "$O" -lt "$C" ] || return 0; for _s in $(plan_steps); do started "$_s" || refused "start $_s" || echo "$_s"; done > "$L/rdl"
  [ ! -s "$L/rdl" ] || sh "$HERE/plan.sh" ready --states $(cat "$L/rdl") > "$L/rdn" 2> /dev/null || : > "$L/rdn"; }
rhold_() { if awk -F'\t' -v s="$1" '$1 == "state" && $2 == s && $3 != 0 { f = 1 } END { exit !f }' "$L/rdn" 2> /dev/null; then
    _ro=$(awk -F'\t' -v s="$1" '$1 == "state" && $2 == s { print substr($0, length($1 $2 $3) + 4) }' "$L/rdn")
  else _ro=$(sh "$HERE/plan.sh" ready "$1" 2>&1) && [ "$_ro" = "ready $1" ] && return 0; fi
  refuse "start $1" "not ready — $(printf '%s\n' "$_ro" | paste -sd ';' - | sed 's/;/; /g' | cut -c1-200)" ready; return 1; }
# TECH-DESIGN §8: a step whose design waits for a task's result is work left too: the dev side brings it, not the owner
rst_() { _ro=$(rdq_ "$1") && return 0; printf '%s\n' "$_ro" | grep -qv '^waiting ' && return 1; case $_ro in *' task:'*) return 1 ;; esac; return 2; }
# BL-B2 R6: rdq_ <step>, what plan.sh ready <step> prints (2>&1) and its exit, from the step's lines in $L/rds (plan.sh ready due --states,
# run once by step); a step they do not hold (past the walk, or round's plan or started steps differ), or R5 refused, plan.sh ready itself
rdq_() { awk -F'\t' -v s="$1" '$1 == "state" && $2 == s { f = 1 } END { exit !f }' "$L/rds" 2> /dev/null || { sh "$HERE/plan.sh" ready "$1" 2>&1; return; }
  awk -F'\t' -v s="$1" '$1 == "state" && $2 == s { e = $3; print substr($0, length($1 $2 $3) + 4) } END { exit e }' "$L/rds"; }
# FB-7 D2: a refusal for a file being written now is printed and not kept: the file put back or committed, the next step says `retry tickets`
# FP-P4 §7: its event, `round-refused what=<what> why=<the reason, spaces as ->`, only when that step's newest such event names another reason,
# or none; the refused file keeps its lines as before, since the retry reads them
refuse() { case $2 in *' has an uncommitted change') : > "$L/retry-tickets"; echo "refused $1: $2"; return 0 ;; esac; refused "$1" || { k=$KR; [ "${3:-}" != stage ] || k=$KS; [ "${3:-}" != ready ] || k=$KY; echo "$1 $k" >> "$D/refused"
  rw=$(printf %s "$1" | tr ' ' '-'); ry=$(printf %s "$2" | tr ' \t' '--')
  [ "$(awk -v w="$rw" '$1 == "round-refused" && $2 == "what=" w { y = ""; for (i = 3; i <= NF; i++) if ($i ~ /^why=/) y = $i } END { print y }' .vid/metrics-events 2>/dev/null)" = "why=$ry" ] || ev "round-refused what=$rw why=$ry"
  if [ "${3:-}" = ready ]; then RNR="$RNR ${1#start }"; else echo "refused $1: $2"; fi; }; }
# CALL-COST §8.2 (part 8, AC-4's "the rest in one line"): the starts refused for readiness, recorded and evented a step each as above,
# said in one line at next's end (or before its error): `refused start, not ready: <k> step(s) — <step> <step> …; each one's reasons:
# sh checks/plan.sh ready <step>`
RNR=''; rnr_() { [ -n "$RNR" ] || return 0; set -- $(printf '%s' "$RNR" | tr ' ' '\n'); echo "refused start, not ready: $# step$([ $# = 1 ] || echo s) — $*; each one's reasons: sh checks/plan.sh ready <step>"; RNR=''; }
said() { printf '%s\t%s\t%s\t%s\n' "$(stamp)" "$1" "$2" "$3" >> .vid/tw/stood-in-answers.txt; }
# the switch: never a held product failure
table() { awk -F'\t' '$3 == "held" { print $1 "\t" $4 "\t" ($8 == "" ? "-" : $8) "\t" $6 }' "$D/pr-$1-$2.rows" > "$L/rows"
  while IFS=$TAB read -r r un t3 l <&3; do case $l in *'a product failure'*|'held — the step stopped'*) continue ;; esac   # a step's stop: the owner's alone
    if [ "$un" = 'evidence missing' ] && [ "$t3" = passed ]; then w=accept; c='held, its tests passing, only its evidence missing'; else case $l in *'a weak test'*) w=limit; c='a held weak test' ;; *) continue ;; esac; fi
    dec rule "$r" "$w" --by stand-in > /dev/null 2>&1 && said "$r" "$w" "$c"; done 3< "$L/rows"; }
# FB-1 C2: weak_ <posted decision> <#n or pull request> <head 12>, right after a `decided` line: one `weak <row> <#n or pull request>
# <head 12> — <the row's text>` line for each row line of the posted decision reading `failing, a weak test`, so the session runs
# the lesson (vid-accept-step)
weak_() { awk -v w="$2" -v h="$3" 'NR > 2 && index($0, "failing, a weak test") { t = substr($0, length($1) + 2); print "weak " $1 " " w " " h " — " t }' "$1" 2>/dev/null || true; }
# DEC-1: told_ <#n or pull request> <head 12> <step-n or pr-p>, right after a `decided` line at the head the ticket's review was sorted at: one line,
# for the owner alone, of the lines the sort dropped that say a test is weak, or leave a question: `told <#n or pull request> <head 12> —
# <row>: <the reader's words>; …`. Nobody is asked and nothing is held for them. The sort: ViD's own in GitHub manual, else the dev side's report
told_() { if manual; then cat "$D/review/sort-$3-$2-1/sorted.txt" 2>/dev/null; else _i=$(git --git-dir=.vid/code for-each-ref --sort=committerdate --format='%(refname:lstrip=3)' "refs/heads/vid-results/sort-$3-$2-*" 2>/dev/null | tail -n 1)
    [ -z "$_i" ] || git --git-dir=.vid/code show "refs/heads/vid-results/$_i:$_i/sorted.txt" 2>/dev/null; fi | awk -v w="$1" -v h="$2" '$2 == "drop" && $3 == "it" { k = " — " $1 " breached test — "; p = index($0, k); if (!p) { k = " — " $1 " unclear — "; p = index($0, k) } if (!p) next
      x = substr($0, p + length(k)); if (length(x) > 160) { x = substr(x, 1, 160); sub(/ [^ ]*$/, " …", x) } t = t (t == "" ? "" : "; ") $1 ": " x } END { if (t != "") print "told " w " " h " — " t }'; }
# stop_ <stops lines before the step> <#n or pull request> <head 12>, right after a `decided` line (a step's convergence): `stopped <#n or
# pull request> <head 12> — <why>` once, when this step's decision recorded a new stop (.vid/decide/stops), never at a later re-decision
stop_() { awk -F'\t' -v s0="$1" -v w="$2" -v h="$3" 'NR > s0 + 0 && $3 == h { print "stopped " w " " h " — " $6 }' "$D/stops" 2>/dev/null || true; }
# DEC-2: look_, in the owner's own read of GitHub manual: with GitHub's newest update (the read's `anchor`) later than the last look's, or chat
# read since, look.sh collect puts what is new together; with neither it starts no program
look_() { _la=-; _lm=''; [ ! -f "$L/kept/meta" ] || while read -r _lk _lv; do [ "$_lk" != anchor ] || _la=$_lv; done < "$L/kept/meta"; [ ! -f .vid/next/look ] || { read -r _lk _lm < .vid/next/look && _lm=${_lm:-$_lk}; } || :
  [ "$_la" = - ] || [ "$_la" \> "$_lm" ] || [ -s "$L/look/chat" ] || return 0; sh "$HERE/look.sh" collect "$_la" || echo 'look unread — the script failed (the line above)'; }
# FB-5 B1.8 (GitHub manual): lacks_ <ticket> <commit>, at a decision's end: what the team's older form lacked, one line to the owner, never posted:
# results.sh lacks', and $L/dry's `no Decisions section` lines
lacks_() { { sh "$HERE/results.sh" lacks --ticket "$1" --at "$2" 2>/dev/null; grep '^no Decisions section — ' "$L/dry"; } | awk -v n="$1" -v h="$(printf %.12s "$2")" '{ t = t (t == "" ? "" : "; ") $0 } END { if (t != "") print "lacks #" n " " h " — " t }'; }
# ask <ticket> <pr> <head> ask|re: `ask`, a `vid: decide` newer than its answer, is always answered, unchanged or not; `re`, a re-decide a ruling
# or an answer started, is posted only when it differs from the decision posted at that head (v0.26.10.28.6, R4)
# call-cost part 8 (§8.2): an ask's reads (decide.sh's descriptions and blocked label) made once for its decides, in $L/ar (VID_ASK_READS)
askr_() { rm -rf "$L/ar"; VID_ASK_READS=$L/ar; export VID_ASK_READS; }
# AD-4: moved_ <p> <head>, whether pull request p's head is another now, by GitHub's refs/pull/<p>/head, whatever else holds the old one; on a
# host that lists no such ref, whether no ref holds that head: replaced since this call's read, so nothing is decided at it, and the next read has the new one. One git ls-remote of the address the read keeps; one that fails says no
moved_() { _u=$(sed -n "s|^$(skey repo) ||p" "$L/code-url" 2>/dev/null | head -n 1); [ -n "$_u" ] || return 1
  ( NETN='ViD round'; . "$HERE/net.sh"; NET_L=60; git ls-remote "$_u" ) > "$L/lsr" 2> /dev/null && [ -s "$L/lsr" ] &&
    awk -v p="refs/pull/$1/head" -v h="$2" '{ k = (index($1, h) == 1) } $2 == p { f = 1; s = k } k { a = 1 } END { exit (f ? s : a) }' "$L/lsr"; }
# A ticket whose own update is owed is not decided (GitHub auto): the dev side gets the newest words first, then the decision on them. updue_: what
# `writer.sh due` owes a published ticket now, refused or not, in $L/owed, `<n> <the owed line>`; updof_ <n>: n is one of them. waitsay_ <n>: its line, once a step: new
# work for next, but in a pause, where next posts nothing, and for a refused update, which is ViD's session's to settle; in accept (ACP), accept's own. $L/hd: this step's held lines, as $L/a's.
# .vid/decide/waiting: the held re-decides alone, `<ticket> <pull request> <head>`: a ruling is marked read once (ruled_), while an ask stays on GitHub; wkeep_ <lines as $L/a's> writes it
# When `due` itself fails, UF is its words: what is owed is not known then, so each ticket ViD published is held, said with those words, and looked at again at the next step
updue_() { UF=''; GT=''; KR=''; KS=''; wr due > "$L/odue" 2> "$L/e" || { UF=$(tail -n 1 "$L/e"); UF=${UF:-it stopped, and said nothing of why}; onrec | sed 's/$/ unread/' > "$L/owed"; return 0; }; awk '$1 ~ /^(amend|note|tell|withdraw)$/ { print $2, $0 }' "$L/odue" > "$L/owed" || exit 1
  [ ! -s "$L/owed" ] || [ ! -f "$L/retry-tickets" ] || wr gate > "$L/gt" 2>&1 || { GT=$(sed -n '1s/^writer: gate — //p' "$L/gt"); GT=${GT:-the gate is closed}; }; }   # FB-7 D2: nothing to try until the gate opens; asked once, not once a ticket
updof_() { awk -v n="$1" '$1 == n { f = 1 } END { exit !f }' "$L/owed"; }
paused_() { case $(sed -n 's/^run:[[:space:]]*//p' .vid/RUN-STATE.md 2>/dev/null | head -n 1) in 'stopped owner asked to hold after stage '*) return 1 ;; stopped*) return 0 ;; esac; return 1; }   # v0.26.10.26.5 (R3): a hold stops the next stage alone
waitsay_() { _ww=$(awk -v n="$1" '$1 == n { sub(/^[^ ]* /, ""); print; exit }' "$L/owed"); _wy=''
  if [ -n "$UF" ]; then _wy="what it is owed could not be read: $UF"; elif paused_; then _wy='after "continue"'; elif refused "$_ww"; then _wy="refused: $(awk -v w="what=$(printf %s "$_ww" | tr ' ' '-')" '$1 == "round-refused" && $2 == w { y = $3 } END { sub(/^why=/, "", y); gsub(/-/, " ", y); print y }' .vid/metrics-events 2>/dev/null)"
  elif [ -n "$GT" ]; then _wy="refused: $GT"
  elif [ -n "$ACP" ]; then _wy='sh checks/round.sh next first'; else DID=1; fi
  if [ -n "$ACP" ]; then echo "not decided: #$1 waits for its update, $_wy"; else case $_wy in after*) echo "waits for its update, $_wy: #$1" ;; *) echo "waits for its update: #$1${_wy:+, $_wy}" ;; esac; fi; }
wkeep_() { [ -s "$1" ] || [ -s "$D/waiting" ] || return 0; awk -F'\t' '$4 == "re" { print $1, $2, $3 }' "$1" > "$L/wk"; [ -s "$L/wk" ] || [ -s "$D/waiting" ] || return 0; put "$D/waiting" < "$L/wk" || exit 1; }
# hold_, in the step, before any decision: the re-decides kept from before joined to $L/a while their pull request is open at that head and their ticket not
# withdrawn (one whose head is asked again goes by its ask), then the owed tickets' lines taken off it. Every re-decide stands in `waiting` until ruled_ is past.
# .vid/round/tried: `<pull request> <head>` of each line this step tries to decide, so next stops for none of them again
hold_() { [ -s "$L/a" ] || [ -s "$D/waiting" ] || { : > "$L/tried"; return 0; }
  awk -F'\t' -v A="$L/a" -v WF="$D/waiting" -v LF="$LOG" 'BEGIN { while ((getline l < LF) > 0) if (l ~ /^withdrawn /) { split(l, x, " "); W[x[2]] = 1 } while ((getline l < A) > 0) { print l; split(l, x, "\t"); S[x[2]] = 1 } while ((getline l < WF) > 0) { split(l, x, " "); K[x[1], x[2], x[3]] = 1 } }
    $1 == "open" && (($3, $2, $4) in K) && !($2 in S) && !($3 in W) { print $3 "\t" $2 "\t" $4 "\tre" }' "$L/read" > "$L/a1" && mv "$L/a1" "$L/a" || exit 1
  if [ -s "$L/a" ]; then updue_; awk -F'\t' -v O="$L/owed" -v H="$L/hd" 'BEGIN { while ((getline l < O) > 0) { split(l, x, " "); N[x[1]] = 1 } } $1 in N { print > H; next } { print }' "$L/a" > "$L/a1" || exit 1
    wkeep_ "$L/a"; mv "$L/a1" "$L/a" || exit 1; for _hn in $(cut -f1 "$L/hd" | sort -un); do waitsay_ "$_hn"; done; else wkeep_ "$L/a"; fi; tried_; }
tried_() { awk -F'\t' -v H="$L/hd" 'BEGIN { while ((getline l < H) > 0) { split(l, x, "\t"); N[x[2]] = 1 } } !($2 in N) { print $2, $3 }' "$L/a" > "$L/tr" && put "$L/tried" < "$L/tr" || exit 1; }
ACP=''
ask() { t=$1; p=$2; H=$3; h=$(printf %s "$H" | cut -c1-12); m=${4:-ask}; MV=''; ! moved_ "$p" "$H" || { MV=1; echo "not decided: pull request #$p has a newer head than $h"; return 0; }; S0=$(grep -c . "$D/stops" 2>/dev/null || true); askr_
  sh "$HERE/results.sh" read --ticket "$t" --pr "$p" --head "$H" > /dev/null 2> "$L/e" || fail results "$(tail -n 1 "$L/e")"
  dec decide --ticket "$t" --pr "$p" --head "$H" > /dev/null 2> "$L/e" || fail decide "$(why_)"; unr_; dec queue > /dev/null 2>&1
  if [ "$(skey stand-in)" = on ]; then table "$p" "$h"; dec decide --ticket "$t" --pr "$p" --head "$H" > /dev/null 2> "$L/e" || fail decide "$(why_)"; unr_; dec queue > /dev/null 2>&1
    # a ruling just made can owe the ticket an update: asked once more, so nothing is posted before it
    updue_; if updof_ "$t"; then MV=1; printf '%s\t%s\t%s\t%s\n' "$t" "$p" "$H" "$m" >> "$L/hd"; [ "$m" = ask ] || echo "$t $p $H" >> "$D/waiting"; fi; fi
  gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; [ -z "$MV" ] || { waitsay_ "$t"; return 0; }; [ "$m" = re ] || rm -f "$D/posted-pr-$p-$h"   # an ask always gets its answer
  b=''; [ ! -f "$D/posted-pr-$p-$h" ] || b=$(cksum < "$D/posted-pr-$p-$h")
  dec decide --ticket "$t" --pr "$p" --head "$H" --post > /dev/null 2> "$L/e" || fail post "$(why_)"
  a=''; [ ! -f "$D/posted-pr-$p-$h" ] || a=$(cksum < "$D/posted-pr-$p-$h")
  [ "$m" = ask ] || [ "$a" != "$b" ] || return 0; echo "decided $p $h $(sed -n 2p "$D/posted-pr-$p-$h")"; weak_ "$D/posted-pr-$p-$h" "$p" "$h"; told_ "$p" "$h" "pr-$p"; stop_ "$S0" "$p" "$h"; DID=1; }
# touch_ (R4): what the rulings and answers added since the last step touch, in $L/touch: `row <id>` for a ruling's row and a held row's answer,
# `on <n>` for a question's issue or pull request, `ticket <n>` for a finding's ticket. `ruled` holds the two files' line counts; an older
# one-number form that matches their sum reads as nothing new, and any other as everything new. Only the lines there now are read, and
# ruled_ saves these counts, so a line written while the step runs, by its own decisions or by an answer, is the next step's
# PD-7: a third count, the questions newly recorded, answered on GitHub or taken back (.vid/decide/queue/arch), each `on <n>` as an answer is;
# and, in GitHub manual, where a decision is the ticket's, each `on <n>` of a unit mapped to its ticket (decide.sh units) is `on <ticket>` too
touch_() { a1=$(wc -l < "$D/rulings" | tr -d ' '); a2=$(cat "$D/queue/answers" 2>/dev/null | wc -l | tr -d ' '); a3=$(cat "$D/queue/arch" 2>/dev/null | wc -l | tr -d ' '); set -- $(cat "$D/ruled" 2>/dev/null || echo 0)
  w0=${3:-0}; if [ $# -ge 2 ]; then r0=$1; q0=$2; elif [ "${1:-0}" = $((a1 + a2)) ]; then r0=$a1; q0=$a2; else r0=0; q0=0; fi
  { [ "$r0" -ge "$a1" ] || sed -n "$((r0 + 1)),${a1}p" "$D/rulings" | awk -F'\t' 'NF >= 2 && $2 != "" { print "row\t" $2 }'
    [ "$q0" -ge "$a2" ] || sed -n "$((q0 + 1)),${a2}p" "$D/queue/answers" 2>/dev/null | awk -F'\t' '{ n = split($2, x, ":"); if (x[1] == "held") print "row\t" substr($2, 6); else if (x[1] == "question" && n >= 2) print "on\t" x[2]; else if ((x[1] == "finding" || x[1] == "findings") && n >= 2) print "ticket\t" x[2] }'
    [ "$w0" -ge "$a3" ] || sed -n "$((w0 + 1)),${a3}p" "$D/queue/arch" | awk '{ split($1, x, ":"); if (x[1] != "") print "on\t" x[1] }'; } > "$L/touch0"
  : > "$L/un"; ! manual || sh "$HERE/decide.sh" units > "$L/un" 2>/dev/null || : > "$L/un"   # GitHub auto matches a pull request itself (its step's hit)
  awk -F'\t' 'FILENAME == ARGV[1] { U[$1] = $2; next } { print } $1 == "on" && ($2 in U) && U[$2] != $2 { print "on\t" U[$2] }' "$L/un" "$L/touch0" > "$L/touch"
  printf '%s %s %s\n' "$a1" "$a2" "$a3" > "$L/ru" || exit 1; }
# DR-8.3: qscan_, the queue's scan of this read before the step decides its asks, so a question read with its ask holds that decision
qscan_() { sh "$HERE/queue.sh" scan > /dev/null 2> "$L/e" || fail queue "$(tail -n 1 "$L/e")"; }
# the DevAgent communication design §3.4 to §3.7: tell_, after the scan, what came of ViD's messages, from this step's read alone (checks/tell.sh
# read, its lines said): no process while no message was sent and no issue carries the blocked label; in GitHub manual, at the call's read, only
# while a post waits to be read back or a label to come off. A failure stops nothing: the next step reads again
tell_() { if manual; then [ -s .vid/tell/unblock ] || [ -s .vid/tell/pending ] || return 0; else [ -s .vid/tell/log ] || [ -s .vid/tell/pending ] || awk -F'\t' -v PX="$PX" "$BLKL"'$1 == "issue" && blkl($3, PX) != "" { f = 1; exit } END { exit !f }' "$L/read" || return 0; fi
  sh "$HERE/tell.sh" read > "$L/tl" 2> "$L/te" || echo "messages unread — $(tail -n 1 "$L/te")"; [ ! -s "$L/te" ] || cat "$L/te" >&2; [ ! -s "$L/tl" ] || { cat "$L/tl"; DID=1; }; }
# AUTO-START R11 (GitHub auto): speed_, after the reports are read, what a DevAgent's speed feature is now, once a change (checks/speed.sh say)
speed_() { ! manual && [ -s .vid/results/speed.txt ] || return 0; sh "$HERE/speed.sh" say > "$L/sp" || return 0; [ ! -s "$L/sp" ] || { cat "$L/sp"; DID=1; }; }
# the DevAgent communication design §4.1 way 3 (GitHub auto): noticket_ <n>, a number an ask's first line names that is no ticket: none on ViD's
# record, nor labelled one in this read. adopt_ <n> <p> <head>: when ViD made that issue (a run, a grade, an okay it asked, a board), one task
# for the pull request's work (github.sh tw-task: its header `adopts: #<p>`, to the DevAgent that holds the issue, its why the pull request's own
# words), and, once a head, one `do` on it that says how to ask again; any other issue is said once and left. `.vid/tw/adopts` keeps a line
# each, `<n> TAB <p> TAB <head> TAB <the task, held while its DevAgent is not shown to read messages, or ->`; nothing is decided
noticket_() { ! onrec | grep -qx "$1" && ! awk -F'\t' -v n="$1" -v T=",${PX}ticket," '$1 == "issue" && $2 == n && index("," $3 ",", T) { f = 1 } END { exit !f }' "$L/read"; }
adopt_() { _m=$(awk -F'\t' -v n="$1" -v p="$2" -v h="$3" '$1 == n && $2 == p && $3 == h { m = $4 } END { print m }' .vid/tw/adopts 2> /dev/null); case $_m in ''|held) ;; *) return 0 ;; esac
  if ! grep -q "^asked $1 " "$LOG" 2> /dev/null && ! grep -q " $1\$" .vid/tell/boards 2> /dev/null; then adkeep_ "$@" -; echo "not decided: pull request #$2 names #$1, which is no ticket and no issue ViD made"; DID=1; return 0; fi
  if [ "$_m" != held ]; then pnow_ "a task for pull request $2"; gh_ pr-body "$2" > "$L/ab" 2> "$L/e" || fail adopt "$(tail -n 1 "$L/e")"
    tr -d '\r' < "$L/ab" | grep -viE '^ticket: *#[0-9]+ *$' | grep -v '^[[:space:]]*$' | head -n 40 > "$L/aw" || :; [ -s "$L/aw" ] || echo "Pull request #$2 asked for ViD's decision, naming #$1." > "$L/aw"
    echo "What the description of pull request #$2 says it changes works as it says." > "$L/ad"; _c=0
    gh_ tw-task --task "Finish the work pull request #$2 began for #$1" --serves "#$1" --why "$L/aw" --done "$L/ad" --adopts "$2" > "$L/o" 2> "$L/e" || _c=$?
    case $_c in 0) ;; 4) adkeep_ "$@" -; echo "refused a task for pull request #$2: $(tail -n 1 "$L/e")"; DID=1; return 0 ;; *) fail adopt "$(tail -n 1 "$L/e")" ;; esac; DID=1
    _m=$(sed -n 's/^task [^ ]* #\([0-9][0-9]*\)$/\1/p' "$L/o" | tail -n 1); [ -z "$_m" ] || ! grep -q 'published ticket #' "$L/o" || echo "published $_m"
  else _m=$(awk -v a="adopts=$2" '$1 == "published" && $3 == "kind=task" { for (i = 4; i <= NF; i++) if ($i == a) m = $2 } END { print m }' "$LOG"); [ -n "$_m" ] || return 0; fi
  if [ -z "$_m" ]; then adkeep_ "$@" held
  else printf 'Pull request #%s is this task'"'"'s: make its first line "ticket: #%s" and ask again.\n' "$2" "$_m" > "$L/adw"; sh "$HERE/tell.sh" post "$_m" do --file "$L/adw" > "$L/o" 2> "$L/e" || fail adopt "$(tail -n 1 "$L/e")"; cat "$L/o"; DID=1; adkeep_ "$@" "$_m"; fi
  gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; }
adkeep_() { { awk -F'\t' -v n="$1" -v p="$2" '$1 != n || $2 != p' .vid/tw/adopts 2> /dev/null; printf '%s\t%s\t%s\t%s\n' "$@"; } > "$L/adk"; put .vid/tw/adopts < "$L/adk" || exit 1; }
# sent_ <key>: that task was sent once, or dropped by the owner in GitHub manual (task-dropped): the round sends it no more, after a switch back too
sent_() { grep -qE "^(published [0-9]+ kind=task key=$1|task-dropped $1) " "$LOG" 2> /dev/null; }
# tasks1_ (§6.4): each task held for its DevAgent's form that tell.sh read released goes out, then the `do` of the pull request it adopts
tasks1_() { ! manual && [ -s .vid/tell/log ] || return 0
  for _k in $(awk '$1 == "held" { H[$2] = 0 } $1 == "released" && ($2 in H) { H[$2] = 1 } END { for (k in H) if (H[k]) print k }' .vid/tell/log | sort); do { [ -f ".vid/tw/tasks/$_k.md" ] && ! sent_ "$_k" && ! refused "task $_k"; } || continue
    _c=0; gh_ tw-task "$_k" > "$L/o" 2> "$L/e" || _c=$?; case $_c in 0) sed -n 's/^task [^ ]* #\([0-9][0-9]*\)$/published \1/p' "$L/o"; DID=1; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")" ;; 4) refuse "task $_k" "$(tail -n 1 "$L/e")" ;; *) fail post "$(tail -n 1 "$L/e")" ;; esac; done
  ! grep -q "${TAB}held\$" .vid/tw/adopts 2> /dev/null || { grep "${TAB}held\$" .vid/tw/adopts > "$L/adh"; while IFS=$TAB read -r t p H m <&4; do ! awk -F'\t' -v n="$t" -v p="$p" -v h="$H" '$1 == "open" && $2 == p && $3 == n && $4 == h { f = 1 } END { exit !f }' "$L/read" || ! grep -q "^published .* adopts=$p " "$LOG" || adopt_ "$t" "$p" "$H"; done 4< "$L/adh"; }; }
ruled_() { put "$D/ruled" < "$L/ru" || exit 1; }
# the step close (v0.26.10.25.3, R8, R10): owed once a step's tickets have all merged, asked by next, decided at every step
cl() { sh "$HERE/close.sh" "$@" 2> "$L/e" || fail close "$(tail -n 1 "$L/e")"; }
plan_stage() { sh "$HERE/close.sh" nextplan 2>/dev/null || true; }   # v0.26.10.26.5 (R4)
# P9-7: chg_ <n>, CH the done-when lines of task n changed since its acceptance and not accepted since (decide.sh changed), joined by commas, or none;
# chw_ <them>, for words. mgl_, the merge's own line in merges, once, also when a round stopped before the merge was written down.
# chowed_: the changed lines of each merged task, .vid/decide/changed-owed (`<pr> TAB <ticket> TAB <ids>`, written by merged_ in GitHub auto), are one
# new task, its key the line's fourth field once its file is written. In GitHub auto it goes out; held for its DevAgent, or refused, the line stays and the
# next step tries again, a refusal said once for each reason (.vid/round/changed-said). In GitHub manual, after a switch, it is written alone and waits for
# the owner's word (queue.sh okitems). The line goes once the task was sent, in either mode, or dropped (sent_): no second one is made of it.
# chkey_: the key of the task whose why is this line's
chg_() { CH=''; grep -q "^published $1 kind=task " "$LOG" 2> /dev/null || return 0; CH=$(dec changed "$1" 2> "$L/e"); }
chw_() { printf '%s\n' "$1" | sed 's/,/, /g'; }
mgl_() { grep -q "^$p$TAB$t$TAB" "$D/merges" 2> /dev/null || printf '%s\t%s\t%s\t%s\n' "$p" "$t" "$H" "$M" >> "$D/merges"; }
chkey_() { grep -lxF -- "> $(cat "$L/chy")" .vid/tw/tasks/t*.md 2> /dev/null | sed -n 's/^.*\/\(t[0-9]*\)\.md$/\1/p' | head -n 1; }
chowed_() { [ -s "$D/changed-owed" ] || return 0; cp "$D/changed-owed" "$L/chl"; while IFS=$TAB read -r p t _i _f4 <&4; do pnow_ "a task for what changed in #$t"; _m=''
    echo "Pull request #$p was merged for #$t, and these lines of #$t, changed before the merge, were not shown done: $(chw_ "$_i")." > "$L/chy"; _k=${_f4:-$(chkey_)}
    if [ -z "$_k" ] || ! sent_ "$_k"; then _c=0; set -- "$_k"
      if [ -z "$_k" ]; then _f=.vid/tw/out/issue-$t.md; awk -v I="$_i" 'BEGIN { n = split(I, a, ","); for (i = 1; i <= n; i++) K[a[i]] = 1 } /^> TASK-/ && ($2 in K) { sub(/^> [^ ]* [|] /, ""); print }' "$_f" > "$L/chd"
        set -- --task "$(head -n 1 "$L/chd" | sed 's/\.$//') — the lines changed after its acceptance" --serves "#$t" --why "$L/chy" --done "$L/chd"; ! grep -qx -- '- tooling: yes' "$_f" || set -- "$@" --tooling; fi
      gh_ tw-task "$@" > "$L/o" 2> "$L/e" || _c=$?; _k=${_k:-$(chkey_)}
      [ "$_k" = "$_f4" ] || { awk -F'\t' -v OFS='\t' -v p="$p" -v k="$_k" '$1 == p { $4 = k } { print }' "$D/changed-owed" > "$L/chn" && put "$D/changed-owed" < "$L/chn" || exit 1; }
      case $_c in 0) ;; 4) _w=$(tail -n 1 "$L/e"); grep -qxF -- "$p $_w" "$L/changed-said" 2> /dev/null || { echo "$p $_w" >> "$L/changed-said"; echo "refused a task for $(chw_ "$_i"), changed in #$t after its acceptance: $_w; it stays owed"; DID=1; }; continue ;; *) fail changed "$(tail -n 1 "$L/e")" ;; esac
      _m=$(sed -n 's/^task [^ ]* #\([0-9][0-9]*\)$/\1/p' "$L/o" | tail -n 1); [ -n "$_m" ] || continue; ! grep -q 'published ticket #' "$L/o" || echo "published $_m"; DID=1; fi
    awk -F'\t' -v p="$p" '$1 != p' "$D/changed-owed" > "$L/chn" && put "$D/changed-owed" < "$L/chn" || exit 1; [ -z "$_m" ] || gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; done 4< "$L/chl"; }
merged_() { awk -F'\t' '$1 == "merged"' "$L/read" | sort -t"$TAB" -k2,2n > "$L/m"; while IFS=$TAB read -r x p t H M _r <&3; do grep -qx "$p" "$D/merged-prs" && continue
    cut -f1 "$D/unit-merges" | grep -qx "$p" && continue   # GM-4 E4: a unit's merge GitHub manual recorded is recorded
    if dec merged --pr "$p" > "$L/o" 2>&1; then [ "$t" = - ] || { gh_ close "$t" > /dev/null 2> "$L/e" || fail close "$(tail -n 1 "$L/e")"; }; mgl_; chg_ "$t" || fail merged "$(tail -n 1 "$L/e")"
      [ -z "$CH" ] || grep -q "^$p$TAB" "$D/changed-owed" 2> /dev/null || printf '%s\t%s\t%s\n' "$p" "$t" "$CH" >> "$D/changed-owed"; echo "merged $p"   # P9-7
    elif grep -q 'no decision for pull request' "$L/o"; then ev "round-merged pr=$p decision=none"; ev "decisions-recorded pr=$p n=missing"; echo "merged $p, no decision"
      # the DevAgent communication design §5.3: a task's merge counts with no decision too, as close-step.sh's mrg counts a ticket's: no step's close closes it, so its issue is closed here
      ! grep -q "^published $t kind=task " "$LOG" || { gh_ close "$t" > /dev/null 2> "$L/e" || fail close "$(tail -n 1 "$L/e")"; mgl_; }
    else fail merged "$(tail -n 1 "$L/o")"; fi; echo "$p" >> "$D/merged-prs"; DID=1; done 3< "$L/m"; }
# GM-4 E4 (GitHub manual): umerged_, each merge not recorded into unit-merges, `<p> <its ticket line's number or -> <head> <merge>`:
# no row decided, no issue closed, no close owed
umerged_() { awk -F'\t' '$1 == "merged"' "$L/read" | sort -t"$TAB" -k2,2n > "$L/m"; while IFS=$TAB read -r x p t H M _r <&3; do grep -qx "$p" "$D/merged-prs" && continue
    cut -f1 "$D/unit-merges" | grep -qx "$p" && continue; printf '%s\t%s\t%s\t%s\n' "$p" "$t" "$H" "$M" >> "$D/unit-merges"; echo "unit-merged $p $t"; DID=1; done 3< "$L/m"; }
# FB-5 B1.3, B1.4 (GitHub manual), a step's own pull request: cfull_ <characters of a commit>: the one commit of .vid/code they begin, a full id as it is;
# nothing with none or more than one. ta_: the asks owed an answer, `<n> TAB <full commit> TAB <- or the pull request>` in $L/ta, in $L/tu `<n> TAB <it>` those
# that name no one commit. und_: B1.6's line, said to the owner alone at each call. pra_ <n> <commit>: the pull request that ask stands on in
# pr-asks. other_ <n> <p>: B1.5, another open pull request of the read, a draft too, that names the ticket or a sub-issue of it
cfull_() { [ "${#1}" != 40 ] || { echo "$1"; return 0; }; git --git-dir=.vid/code rev-parse --disambiguate="$1" 2>/dev/null | git --git-dir=.vid/code cat-file --batch-check='%(objectname) %(objecttype)' 2>/dev/null | awk '$2 == "commit" { c = $1; k++ } END { if (k == 1) print c }'; }
ta_() { : > "$L/ta"; : > "$L/tu"; tasks_ "$L/read" > "$L/t0"; while IFS=$TAB read -r v_n v_c v_p <&8; do v_f=$(cfull_ "$v_c"); if [ -n "$v_f" ]; then printf '%s\t%s\t%s\n' "$v_n" "$v_f" "$v_p" >> "$L/ta"; else printf '%s\t%s\n' "$v_n" "$v_c" >> "$L/tu"; fi; done 8< "$L/t0"; }
UQ=''; und_() { [ -n "$UQ" ] || echo "undecided #$1 $(printf %.12s "$2") — $3"; }
pra_() { awk -F'\t' -v n="$1" -v c="$2" '$2 == n && $3 == c { p = $1 } END { if (p != "") print p }' "$D/pr-asks" 2>/dev/null; }
other_() { awk -F'\t' -v n="$1" -v p="$2" 'NR == FNR { if ($1 == "sub" && $2 == n) S[$4] = 1; next } $1 == "open" && $2 != p && ($3 == n || ($3 in S)) { print $2; exit }' "$L/read" "$L/read"; }
# prasks_: pr-asks kept, one line a pull request, `<p> TAB <n> TAB <the commit its newest ask names>`; $L/pa this read's, with its head and 1 when
# answered. prune_: a line goes once its ticket is accepted and the ask answered, the ticket withdrawn, or the pull request closed unmerged. pans_ <p>: answered now
prasks_() { touch "$D/pr-asks"; askall_ "$L/read" | awk -F'\t' '$3 != "-"' > "$L/p0"; : > "$L/pa"
  while IFS=$TAB read -r v_n v_c v_p v_k v_H <&8; do if [ "$v_c" != "$v_H" ]; then v_f=$(awk -F'\t' -v p="$v_p" -v c="$v_c" '$1 == p && index($3, c) == 1 { print $3; exit }' "$D/pr-asks"); [ -n "$v_f" ] || v_f=$(cfull_ "$v_c"); v_c=${v_f:-$v_c}; fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$v_p" "$v_n" "$v_c" "$v_H" "$v_k" >> "$L/pa"; done 8< "$L/p0"; prune_; }
prune_() { awk -F'\t' -v OFS='\t' -v LG="$LOG" -v MG="$D/merges" -v UM="$D/unit-merges" -v RDF="$L/read" -v PAF="$L/pa" 'BEGIN { while ((getline l < LG) > 0) { split(l, x, " "); if (x[1] == "published") P[x[2]] = 1; else if (x[1] == "withdrawn") delete P[x[2]] }
      while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[4] != "") A[x[2]] = 1 } while ((getline l < UM) > 0) { split(l, x, "\t"); U[x[1]] = 1 } while ((getline l < RDF) > 0) { split(l, x, "\t"); if (x[1] == "merged") U[x[2]] = 1 }
      while ((getline l < PAF) > 0) { split(l, x, "\t"); N[x[1]] = 1; if (!((x[2] in A) && (x[5] == 1 || x[3] != x[4]))) print x[1], x[2], x[3] } }
    !($1 in N) && ($1 in U) && ($2 in P) && !($2 in A) { print $1, $2, $3 }' "$D/pr-asks" > "$L/pn" || exit 1; cmp -s "$L/pn" "$D/pr-asks" || put "$D/pr-asks" < "$L/pn" || exit 1; }
pans_() { awk -F'\t' -v OFS='\t' -v p="$1" '$1 == p { $5 = 1 } { print }' "$L/pa" > "$L/pa2" && mv "$L/pa2" "$L/pa" || exit 1; }
# prec_ [<n>] [own]: the acceptance of a head accepted on its pull request recorded at its merge, as GitHub auto records one, no post: only when the head
# merged is the one accepted and the merge is on main's own line; else B1.6's line, and B1.5's while another is open, but at the owner's own command
prec_() { [ -s "$D/pr-asks" ] || return 0; cp "$D/pr-asks" "$L/pk"; while IFS=$TAB read -r v_p v_n v_c <&8; do [ -z "${1:-}" ] || [ "$v_n" = "$1" ] || continue; [ -z "$(accepted "$v_n")" ] || continue
    v_h=$(printf %.12s "$v_c"); v_k=$(awk -F'\t' -v p="$v_p" '$1 == p { print $5 }' "$L/pa"); v_H=$(awk -F'\t' -v p="$v_p" '$1 == p { print $4 }' "$L/pa"); v_u=$(awk -F'\t' -v p="$v_p" '$1 == p { l = $3 "\t" $4 } END { if (l != "") print l }' "$D/unit-merges")
    [ -n "$v_k" ] || [ ! -f "$D/posted-step-$v_n-$v_h" ] || v_k=1   # out of the read, answered
    if [ -z "$v_u" ]; then [ "$v_H" = "$v_c" ] || [ "$v_k" = 1 ] || und_ "$v_n" "$v_c" "asked on pull request #$v_p at an older head: its head is $(printf %.12s "$v_H"); asked again there, it is decided"; continue; fi
    v_H=${v_u%%"$TAB"*}; v_M=${v_u#*"$TAB"}; v_l=$(cat "$D/last-step-$v_n" 2>/dev/null); v_a=''
    [ "$(sed -n 2p "$D/posted-step-$v_n-$v_h" 2>/dev/null)" = 'ticket: accepted' ] && [ "$(sed -n 2p "$D/step-$v_n-$v_h.txt" 2>/dev/null)" = 'ticket: accepted' ] && v_a=1
    if [ "$v_H" != "$v_c" ]; then if [ -n "$v_a" ]; then und_ "$v_n" "$v_c" "accepted at that head; pull request #$v_p was merged at another, $(printf %.12s "$v_H"): not on record"; elif [ "$v_k" != 1 ]; then und_ "$v_n" "$v_c" "asked on pull request #$v_p at an older head; it was merged at $(printf %.12s "$v_H")"; fi; continue; fi
    [ -n "$v_a" ] || continue   # owed its decision (mdec_), or answered not yet
    [ "$v_l" = "$v_c" ] || { und_ "$v_n" "$v_c" "accepted at that head, and decided since at $(printf %.12s "$v_l"): not on record"; continue; }
    git --git-dir=.vid/code rev-list --first-parent refs/heads/main 2>/dev/null | grep -qxF -e "$v_M" || { und_ "$v_n" "$v_c" "accepted at that head; the merge of pull request #$v_p, $(printf %.12s "$v_M"), is not on main's own line: not on record"; continue; }
    v_q=''; [ "${2:-}" = own ] || v_q=$(other_ "$v_n" "$v_p"); [ -z "$v_q" ] || { und_ "$v_n" "$v_c" "accepted at that head and merged; pull request #$v_q of it is open too: on record once it is merged or closed, or by /vid:vid-accept-step $v_n"; continue; }
    # P9-7: a task's line changed after its acceptance: not on record, the ticket open
    chg_ "$v_n" || { PE=$(tail -n 1 "$L/e"); return 1; }; [ -z "$CH" ] || { und_ "$v_n" "$v_c" "accepted at that head and merged; $(chw_ "$CH") changed since: results sent after the change, and a new ask, decide it"; continue; }
    dec merged --ticket "$v_n" > "$L/o" 2>&1 || { PE=$(tail -n 1 "$L/o"); return 1; }; printf 'step-%s-%s\t%s\t%s\t%s\n' "$v_n" "$v_h" "$v_n" "$v_c" "$v_M" >> "$D/merges"; echo "step-$v_n-$v_h" >> "$D/merged-prs"
    echo "accepted #$v_n $(printf %.12s "$v_M"), the merge of pull request #$v_p"; DID=1; done 8< "$L/pk"; prune_; }
# tkclose_ (the DevAgent communication design §4.6, GitHub manual): an accepted task is no step's, so no step close closes its issue: closed here,
# once (its event `close-ticket-closed step=task issue=<n>`), `ticket-closed #<n>`; one GitHub refused to close, `ticket-open #<n>`, tried again at each step
tkclose_() { for v_t in $(awk '$1 == "published" && $3 == "kind=task" { K[$2] = 1 } $1 == "withdrawn" { delete K[$2] } END { for (n in K) print n }' "$LOG" 2> /dev/null | sort -n); do
    awk -F'\t' -v n="$v_t" '$2 == n { f = 1 } END { exit !f }' "$D/merges" 2> /dev/null && ! grep -qE "^close-ticket-closed step=task issue=$v_t( |\$)" .vid/metrics-events 2> /dev/null || continue
    if gh_ close "$v_t" > /dev/null 2>&1; then ev "close-ticket-closed step=task issue=$v_t"; echo "ticket-closed #$v_t"; DID=1; else echo "ticket-open #$v_t"; fi; done; return 0; }
# GM-4 E13 (GitHub manual): mdec_, `decide #<n> <commit>` for each ticket owed a decision: an unanswered ask (ta_), or a ruling or
# answer since the last step touching its newest asked commit (last-step-<n>): its rows, its ticket, its evidence. FB-5 B1.5: at a pull
# request's head, none while another of the ticket's is open
owed_() { v_q=''; v_s=$(pra_ "$1" "$2"); [ -z "$v_s" ] || [ -n "$(accepted "$1")" ] || v_q=$(other_ "$1" "$v_s"); if [ -z "$v_q" ]; then echo "decide #$1 $2"; else und_ "$1" "$2" "asked on pull request #$v_s; pull request #$v_q of it is open too, so nothing is decided unasked: /vid:vid-accept-step $1 $(printf %.12s "$2") decides it"; fi; }
mdec_() { ta_; while IFS=$TAB read -r m_n m_c _m <&9; do owed_ "$m_n" "$m_c"; done 9< "$L/ta" | awk '!s[$0]++'
  while IFS=$TAB read -r m_n m_c <&9; do und_ "$m_n" "$m_c" "$NOONE"; done 9< "$L/tu"
  for f in $(ls "$D" 2>/dev/null | sed -n 's/^last-step-\([0-9][0-9]*\)$/\1/p' | sort -n); do grep -q "^$f$TAB" "$L/ta" && continue; c=$(head -n 1 "$D/last-step-$f"); h=$(printf %s "$c" | cut -c1-12)
    grep -qE "^(withdrawn) $f " "$LOG" 2>/dev/null && continue; [ -z "$(accepted "$f")" ] || continue
    awk -F'\t' -v n="$f" -v RF="$D/step-$f-$h.rows" -v EF=".vid/results/step-$f-$h.txt" 'BEGIN { hit = 0 } { if ($1 == "row") { R[$2] = 1; b = $2; sub(/-T[0-9]+$/, "", b); R[b] = 1 } else if ($2 == n) hit = 1 }
      END { if (!hit) { while ((getline l < RF) > 0) { split(l, y, "\t"); b = y[1]; sub(/-T[0-9]+$/, "", b); if ((y[1] in R) || (b in R)) hit = 1 } while (!hit && (getline l < EF) > 0) { gsub(/[^A-Za-z0-9-]+/, " ", l); m = split(l, y, " "); for (i = 1; i <= m; i++) if (y[i] in R) hit = 1 } } exit !hit }' "$L/touch" && owed_ "$f" "$c"; done; }
# GitHub manual: mall_, `decide #<n> <c12>` for each published ticket, not withdrawn, with no acceptance on record (merges, accepted-at)
# and no decide or undecided line this step ($L/md, mdec_'s), that decide.sh's one test finds accepted already; c12, main's newest commit. R12-SPEED
# part C: the writings read in one awk, decide.sh started for the two kinds alone it can say yes to; its no is 1 with nothing said, all else a failure
# P2-3: a ticket neither reached nor a follow-up (its writing's first `- kind: ` and `- follows: ` lines) is owed ViD's own
# review, so never accepted already; nor is one still asked to show an item of .vid/plan/later (lib.sh's laterof; the testing strategy, part K: it is read
# at the ticket's decision). The rule stands in decide.sh (outside --already) and in round.sh (mall_): changed in both, or in neither
mall_() { _mc=$(git --git-dir=.vid/code rev-parse -q --verify refs/heads/main 2>/dev/null | cut -c1-12); [ -n "$_mc" ] || return 0
  for _mn in $(laterof > "$L/lo"; awk -v LO="$L/lo" 'BEGIN { while ((getline l < LO) > 0) { split(l, x, "\t"); LT[x[1]] = 1 } } $1 == "published" { p[$2] = 1 } $1 == "withdrawn" { delete p[$2] } END { for (n in p) { if (n in LT) continue; F = ".vid/tw/out/issue-" n ".md"; k = w = ""; gk = gw = 0
      while ((getline l < F) > 0) { if (!gk && index(l, "- kind: ") == 1) { k = substr(l, 9); gk = 1 } if (!gw && index(l, "- follows: ") == 1) { w = substr(l, 12); gw = 1 } }
      close(F); if (k == "reached" || w != "") print n } }' "$LOG" 2>/dev/null | sort -n); do
    [ -z "$(accepted "$_mn")" ] || continue; ! awk -v n="$_mn" '$2 == n { f = 1 } END { exit !f }' "$D/accepted-at" 2>/dev/null || continue
    ! grep -qE "^(decide|undecided) #$_mn " "$L/md" || continue   # once a step: an ask's own line, decided or held, stands for it
    _mr=0; dec outside --ticket "$_mn" --already --test > /dev/null 2> "$L/e" || _mr=$?
    case $_mr in 0) echo "decide #$_mn $_mc" ;; *) [ "$_mr" = 1 ] && [ ! -s "$L/e" ] || fail outside "$(tail -n 1 "$L/e")" ;; esac; done; return 0; }
# GM-4 E1 (GitHub manual): uask_ (FIX-BATCH-T2 F-34: through lib.sh's uasks_, the one reading), a piece's pull request (FB-5 B1.5: its line names no published ticket) asking `vid: decide` at its head, never answered: listed once a head
uask_() { touch "$D/unit-asks"; uasks_ "$L/read" | while IFS=$TAB read -r p t h _a; do grep -qxF "$p $h" "$D/unit-asks" && continue
    echo "$p $h" >> "$D/unit-asks"; echo "context unit-ask #$p $t $h"; done; }
# 0.26.10.29.5 (DP-1 R2): a merge with no decision of ViD's states no decisions ViD reads (decisions-recorded n=missing, as a description
# with no section); record_, the dev side's decisions of the merges recorded and of the deploy reports read, into DECISIONS.md (decisions.sh
# record): its lines as they are, `decisions recorded`, `decisions refused pr=<p> …` (RM's own defect) or `decisions wait draft=<n>`
record_() { sh "$HERE/decisions.sh" record > "$L/dr" 2> "$L/e" || fail decisions "$(cat "$L/dr" "$L/e" | tail -n 1)"; cat "$L/dr"; ! grep -qE '^(decisions|fact) (recorded|refused) ' "$L/dr" || DID=1; }
# v0.26.10.27.3 (8.1b R1): a published ticket not withdrawn, not open in the read and no merged pull request naming it (merges, merged-prs
# with the read's merged lines, merged-tickets): its issue read once by tw-outside; CLOSED is withdrawn closed-outside, and its open pull
# request, no longer decided, gets one comment
cow() { awk '$1 == "withdrawn" && $3 == "decision=closed-outside" { print $2 }' "$LOG" 2>/dev/null | sort -u; }
# 0.26.10.29.2 (R3): wdn, every withdrawn ticket, closed outside or by a plan change: its pull request is never decided again (sig_, step)
wdn() { awk '$1 == "withdrawn" { print $2 }' "$LOG" 2>/dev/null | sort -u; }
outside_() { awk '$1 == "published" { p[$2] = 1 } $1 == "withdrawn" { delete p[$2] } END { for (n in p) print n }' "$LOG" 2>/dev/null | sort > "$L/pub"
  awk -F'\t' '$1 == "issue" { print $2 }' "$L/read" | sort -u > "$L/oi"
  { cut -f2 "$D/merges" 2>/dev/null; awk -F'\t' -v M="$D/merged-prs" 'BEGIN { while ((getline l < M) > 0) m[l] = 1 } $1 == "merged" && ($2 in m) { print $3 }' "$L/read"; cut -f1 "$D/merged-tickets" 2>/dev/null; } | sort -u > "$L/mt"
  # call-cost part 8 (§5.5): every candidate in one tw-outside (its searches and states batched), each its own line; one it could not read, none
  comm -23 "$L/pub" "$L/oi" | comm -23 - "$L/mt" > "$L/oc0"; : > "$L/oo"; [ ! -s "$L/oc0" ] || gh_ tw-outside $(cat "$L/oc0") > "$L/oo" 2> "$L/e" || :
  for n in $(sed -n 's/^closed-outside \([0-9][0-9]*\)$/\1/p' "$L/oo"); do
    s=$(awk -v n="$n" '$1 == "published" && $2 == n { for (i = 3; i <= NF; i++) if ($i ~ /^step=/) s = substr($i, 6) } END { print s }' "$LOG"); echo "closed-outside $n $s"; DID=1; done
  for n in $(cow); do awk -F'\t' -v n="$n" '$1 == "open" && $3 == n { print $2 }' "$L/read" | while read -r p; do grep -qx "$p" "$D/outside-commented" 2>/dev/null && continue
      printf 'vid: ticket #%s was closed outside ViD and is withdrawn; its rows come in a new ticket.\n' "$n" > "$L/oc"; gh_ decide-post "$p" "$L/oc" > /dev/null 2>&1 && echo "$p" >> "$D/outside-commented"; done; done; }
# v0.26.10.27.3 (8.1b R3): once a ticket, its step reopened as a landing does (land.sh R5): the `closed <s>` line dropped, the newest
# close ask withdrawn, no handed line; a step of a closed stage stays closed, the owner told once
reopen_() { touch "$D/reopened"; DU=''; for n in $(cow); do
    s=$(awk -v n="$n" '$1 == "published" && $2 == n { for (i = 3; i <= NF; i++) if ($i ~ /^step=/) s = substr($i, 6) } END { print s }' "$LOG"); [ -n "$s" ] || continue
    g=$(sed -n 's/^- stage: \([0-9]*\).*/\1/p' ".vid/tw/out/issue-$n.md" 2>/dev/null | head -n 1)
    # BL2-1 §11: closed once (any stage-closed line), not close-end.sh's newest candidate: step closes are not asked again once a candidate exists
    if [ -n "$g" ] && grep -q "^stage-closed $g " "$HAND" 2>/dev/null; then grep -qx "$n" "$D/reopened" || { echo "$n" >> "$D/reopened"; echo "closed-stage-rows $s $g"; }; continue; fi
    # the state, not the round it was seen in: closed while the writer owes the step a new ticket
    grep -q "^closed $s " "$HAND" 2>/dev/null || continue
    # owed: `new step <s>`, or `new skeleton` for the skeleton's own step
    [ -n "$DU" ] || DU="$(wr due 2>/dev/null | tr '\n' '|')|"; SK=$(plan_block | awk -F' [|] ' '{ for (i = 2; i <= NF; i++) if ($i == "kind: skeleton") { s = $1; sub(/^[ \t]*step[ \t]+/, "", s); print s; exit } }')
    case "|$DU" in *"|new step $s|"*) ;; *"|new skeleton|"*) [ "$s" = "$SK" ] || continue ;; *) continue ;; esac
    k=''; for j in $(ls "$D/close/$s" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f "$D/close/$s/$j/ask" ] && k=$j; done   # the withdrawn mark first, then the closed line dropped
    if [ -n "$k" ]; then [ -f "$D/close/$s/$k/withdrawn" ] || printf 'closed-outside #%s %s\n' "$n" "$(stamp)" > "$D/close/$s/$k/withdrawn"
    elif [ -f "$D/close/$s/ask" ] && [ ! -f "$D/close/$s/withdrawn" ]; then printf 'closed-outside #%s %s\n' "$n" "$(stamp)" > "$D/close/$s/withdrawn"; fi   # an ask not yet in a numbered folder
    grep -v "^closed $s " "$HAND" > "$L/h" || true; cat "$HAND" > "$L/h0"; put "$HAND" < "$L/h" || exit 1
    ev "close-reopened step=$s ticket=$n"; echo "step-reopened $s #$n"; DID=1; done; }
# PD §4: a flag's key is its whole line, `<word> <on>`, so an <on> of several words (a DevAgent's token and its report) is one flag; the event's on= has its spaces as -
# CODEX-REPAIRS R3: a fourth argument, a DevAgent's token or empty for the one that does stage work, ends its words with ` · start: <lib.sh's devstart>`, where that gives one
flag() { F="$F$1 $2
"; grep -qxF "$1 $2" "$D/flags" && return 0; if [ $# -gt 3 ]; then _fs=$(devstart "$4"); [ -z "$_fs" ] || set -- "$1" "$2" "${3:+$3 }· start: $_fs"; fi; echo "$1 $2" >> "$D/flags"; ev "flag word=$1 on=$(printf %s "$2" | tr ' ' '-')"; echo "$(stamp) round: FLAG $1 $2${3:+: $3}" >> .vid/HEARTBEAT.md; echo "flag $1 $2${3:+: $3}"; manual || echo "say to the owner now, as text: this flag, in its row's words: $1 $2"; }   # FB-7 B3
# unr_: a decision made without a file of a disputed criterion's (lib.sh disputes) says so, by the file's name
unr_() { F=${F:-}; sed -n 's/^ViD: \([^ ]*\) could not be read: /\1 /p' "$L/e" | sort -u > "$L/ur"; [ ! -s "$L/ur" ] ||
  flag dispute-unread "$(cut -d ' ' -f 1 "$L/ur" | paste -sd ' ' -)" "$(cut -d ' ' -f 2- "$L/ur" | paste -sd '|' - | sed 's/|/; /g')"; }
# FP-P4 §6: qpost_ <the flag's word and token> <its items> <since>: a devagent-quiet newly raised (no such line in the flags before) is
# said on each issue of its items, two lines: `vid: quiet`, then `no sign from the dev side since <UTC>`. Once a raise: none while it stands
qpost_() { grep -q "^$1 " "$D/flags" && return 0; printf 'vid: quiet\nno sign from the dev side since %s\n' "$3" > "$L/qc" || exit 1
  for i in $(printf %s "$2" | tr ',#' '  '); do gh_ comment "$i" --body-file "$L/qc" > /dev/null 2> "$L/e" || fail post "$(tail -n 1 "$L/e")"; done; }
# stopped_ (v0.26.10.28.6, R3): the dev side's newest report, by its commit's time, when it is a stopped one: its id and the stop's words
stopped_() { s=$(git --git-dir=.vid/code for-each-ref --sort=-refname --sort=-committerdate --format='%(refname:lstrip=3)' 'refs/heads/vid-results/' 2>/dev/null | head -n 1)
  case $s in stopped-*) w=$(git --git-dir=.vid/code show "refs/heads/vid-results/$s:$s/results.txt" 2>/dev/null | sed -n 's/^stopped: *//p' | head -n 1); printf '%s\t%s\n' "$s" "${w:-no reason given}" ;; esac; }
# FB-7 B1: owes_, the issues the dev side owes, a number a line, from the round's read and ViD's own records (no call): a ticket not blocked, not
# left and with no merge, but one whose pull request's head has an ask with no decision, or a decision whose open rows are all held; and each run,
# grade and okay ViD asked (ask_), open and not blocked, whose record is neither done, passed, closed nor with the owner (an open line of the queue)
owes_() { awk -F'\t' -v T=",${PX}ticket," -v PX="$PX" -v R=" $(onrec | tr '\n' ' ') " -v O=" $(open_ | tr '\n' ' ') " -v D="$D" "$BLKL"'
    function held(f,   l, x, h, o) { while ((getline l < (f ".rows")) > 0) { split(l, x, "\t"); if (x[3] == "held") h = 1; else if (x[3] !~ /^(accepted|owed|passing|known limit|accepted by ruling|its state stands)$/) o = 1 } close(f ".rows")
      while ((getline l < (f ".txt")) > 0) { if (l ~ /^decisions missing/) o = 1; if (l ~ /^(architecture )?question open — /) h = 1 } close(f ".txt"); return h && !o }   # PD-7: a head held for a question alone is not owed (by the line of before too)
    $1 == "open" && $3 != "-" { if (blkl($6, PX) != "" || $7 + 0 > $8 + 0 || $8 + 0 > 0 && held(D "/pr-" $2 "-" substr($4, 1, 12))) V[$3] = 1 }
    $1 == "merged" { V[$3] = 1 }
    $1 == "issue" && index(O, " " $2 " ") && (index(R, " " $2 " ") || index("," $3 ",", T)) && blkl($3, PX) == "" { w = 0; m = split($4, c, "\001"); for (i = 1; i <= m; i++) { if (c[i] ~ /^DM: left: /) w = 1; else if (c[i] == "vid: reopened at the owner'"'"'s word") w = 0 } if (!w) I[$2] = 1 }
    END { for (n in I) if (!(n in V)) print n }' "$L/read"
  awk -F'\t' -v PX="$PX" "$BLKL"'$1 == "issue" && blkl($3, PX) == "" { print $2 }' "$L/read" > "$L/oi"
  for a in "$D"/close/*/*/ask "$D"/stage/*/*/ask "$D"/stage/*/*/s1ask "$D"/stage/*/*/cs/ask "$D"/stage/*/*/cr/ask "$D"/stage/*/*/cp/ask \
    "$D"/stage/*/*/d1/ask "$D"/stage/*/*/rh/ask "$D"/stage/*/*/d2/ask "$D"/stage/*/*/dn-*/ask "$D"/grade/*/ask; do [ -f "$a" ] || continue
    i=$(sed -n "s/^issue$TAB//p" "$a" | head -n 1); [ -n "$i" ] && grep -qx "$i" "$L/oi" && ask_ "$a" "$i" && echo "$i"; done; return 0; }
# ask_ <ask> <issue>: the dev side's move on that ask. A run's: a chunk not read (no chunks yet, or one absent or incomplete), in no open line and waiting on no fix (PB-5)
ask_() { w=${1%/*}; k=${w#"$D"/}; case $k in stage/*) k=stage-${k#stage/}; p=$(echo "$w" | cut -d/ -f1-5) ;; close/*) k=${k#close/}; p=$w; grep -q "^closed ${k%/*} " "$HAND" 2>/dev/null && return 1 ;; *) p=$w ;; esac
  [ ! -f "$p/withdrawn" ] || return 1
  case $1 in */s1ask) [ ! -f "$w/s1done" ] && [ ! -f "$w/s1withdrawn" ] && ! qop "close:$k:lost:s1"; return ;; */grade/*) for x in done withdrawn lost; do [ ! -f "$w/$x" ] || return 1; done; return 0 ;; esac
  # a production okay whose recovery was asked after it passed is the dev side's until it is recovered (closed)
  for x in done passed withdrawn closed lost; do [ ! -f "$w/$x" ] || { [ "${w##*/}$x" = d2passed ] && [ -f "$w/recovery-asked" ]; } || return 1; done
  case ${w##*/} in d1|rh|d2|dn-*) ! qop "close:$k:" && ! qop "production-lost:$2"; return ;; esac
  [ -s "$w/chunks" ] || return 0
  awk -F'|' -v P="close:$k:lost:" -v Q="$D/queue/items" -v WF="$w/waits-fix" 'BEGIN { while ((getline l < Q) > 0) { split(l, x, "\t"); if (index(x[1], P) == 1) { y = substr(x[1], length(P) + 1); sub(/:.*/, "", y); W[y] = 1 } } while ((getline l < WF) > 0) { split(l, x, "\t"); W[x[1]] = 1 } }
    ($2 == "absent" || $2 == "incomplete") && !($1 in W) { f = 1 } END { exit !f }' "$w/chunks"; }
# qop <start>: an open line of the owner's queue whose key begins so
qop() { awk -F'\t' -v p="$1" 'index($1, p) == 1 { f = 1 } END { exit !f }' "$D/queue/items" 2>/dev/null; }
# PD §4: NUMF, awk functions: num(<a report id or a number>), its number (the first of its parts between hyphens that is digits alone; a
# pull request's report the pull request's); stok(<a stopped- id>, <the bare-mark token>), whose stop it is by its exact form: all before its
# last -<k> after stopped-, so stopped-a-1-2 is a-1's and never a's; a bare stopped-<k> the bare-mark token's
NUMF='function num(x,   p, k, i) { k = split(x, p, "-"); for (i = 1; i <= k; i++) if (p[i] ~ /^[0-9]+$/) return p[i]; return x }
  function stok(x, bk,   y) { y = substr(x, 9); if (y ~ /^[0-9]+$/) return bk; if (match(y, /-[0-9]+$/)) return substr(y, 1, RSTART - 1); return "" }'
# claimed_ <token>: that DevAgent's newest start, `<epoch> <UTC>`: the claim commit on its notes branch (contract M-116; the last fetch's, no call).
# started_ <token> <stop id>: that start is later than that stop. stopt_: of each devagent-stopped flag read, whose stop it is (stok), nothing for the nameless one's
claimed_() { TZ=UTC git --git-dir=.vid/code log -1 --format='%ct %cd' --date=format-local:%Y-%m-%dT%H:%M:%SZ --basic-regexp --grep='^dev notes — the name claimed$' "refs/heads/vid-dev/notes${1:+-$1}" -- 2>/dev/null || :; }
started_() { _sa=$(claimed_ "$1"); _sb=$(git --git-dir=.vid/code log -1 --format=%ct "refs/heads/vid-results/$2" -- 2>/dev/null) || _sb=''; [ -n "$_sa" ] && [ -n "$_sb" ] && [ "${_sa% *}" -gt "$_sb" ]; }
stopt_() { awk "$NUMF"'$1 == "devagent-stopped" { print ((NF > 2) ? $2 : stok($2, "")) }'; }
# named_ (PD §4), while routing, the three alarms per DevAgent, each telling the owner alone. $L/nt, `<number> TAB <token>`: each issue's holder
# by this step's label pass ($L/hn; one kept as it is by its one holder label), else, for one no longer open, its newest holder line; each
# pull request its ticket's. ticket-hours: each open ticket from the later of its publish and its newest holder line, `ticket-hours <n>
# <token>`; devagent-quiet <token> <items>: what each registered or retiring DevAgent owes (owes_, by holder) and its own sign
# (.vid/round/dev-<token>, dev_); devagent-stopped <token> <id>: its newest report among its own stops (stok) and the reports on its work,
# when that is a stop, so a later report on its work clears it and nobody else's does. Its newest start, $L/sa `<token> TAB <epoch>`
# (claimed_), clears a stop older than it, and is its sign when later than the last one
named_() { [ -s "$L/hn" ] || holders_
  awk -F'\t' -v OFS='\t' -v HF="$D/holders" -v MG="$D/merges" 'BEGIN { while ((getline l < HF) > 0) { split(l, x, " "); if (x[1] == "holder") { if (x[3] == "-") delete K[x[2]]; else K[x[2]] = x[3] } } }
    FILENAME == ARGV[1] { if ($2 != "-" && $2 != "=") K[$1] = $2; else if ($2 == "=" && $3 != "-" && $3 !~ /,/) K[$1] = $3; else delete K[$1]; next }
    ($1 == "open" || $1 == "merged") && $3 != "-" { P[$2] = $3 }
    END { while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[1] ~ /^[0-9]+$/ && !(x[1] in P)) P[x[1]] = x[2] } for (n in K) print n, K[n]; for (p in P) if (P[p] in K) print p, K[P[p]] }' "$L/hn" "$L/read" > "$L/nt"
  for n in $(open_); do a=$(awk -v n="$n" '$1 == "published" && $2 == n' "$LOG" | tail -n 1 | tr ' ' '\n' | sed -n 's/^at=//p'); [ -n "$a" ] || continue; e=$(epoch "$a")
    m=$(awk -v n="$n" '$1 == "holder" && $2 == n { a = $4 } END { sub(/^at=/, "", a); print a }' "$D/holders" 2>/dev/null); [ -z "$m" ] || { em=$(epoch "$m"); [ "$em" -le "$e" ] || e=$em; }
    [ $((N - e)) -gt "$H1" ] || continue; t=$(awk -F'\t' -v n="$n" '$1 == n { print $2; exit }' "$L/nt"); flag ticket-hours "$n${t:+ $t}" '' ${t:+"$t"}; done
  owes_ | sort -n > "$L/ow0"; awk -F'\t' '$2 == "live" || $2 == "waiting" || $2 == "retiring" { print $1 }' "$L/devagents" 2>/dev/null > "$L/tk"
  : > "$L/sa"; while read -r t <&6; do q=$(t="$t" awk -F'\t' 'BEGIN { t = ENVIRON["t"] } FILENAME == ARGV[1] { K[$1] = $2; next } K[$1] == t { print "#" $1 }' "$L/nt" "$L/ow0" | paste -sd, -)
    dev_ "$q" "$t" || exit 1; s=$(cut -f1 "$L/dev-$t" | head -n 1)
    a=$(claimed_ "$t")
    if [ -n "$a" ]; then printf '%s\t%s\n' "$t" "${a% *}" >> "$L/sa"; [ "${a% *}" -le "$(epoch "$s")" ] || { s=${a#* }; sed "1s/^[^$TAB]*/$s/" "$L/dev-$t" > "$L/f" && put "$L/dev-$t" < "$L/f" || exit 1; }; fi
    [ -z "$q" ] || [ $((N - $(epoch "$s"))) -le "$Q1" ] || { qpost_ "devagent-quiet $t" "$q" "$s"; t="$t" awk -v q="$q" 'BEGIN { t = ENVIRON["t"] } !($1 == "devagent-quiet" && $2 == t) { print; next } !d++ { print "devagent-quiet", t, q }' "$D/flags" > "$L/f" && put "$D/flags" < "$L/f" || exit 1; flag devagent-quiet "$t $q" "no sign since $s" "$t"; }; done 6< "$L/tk"
  # a bare stopped-<k> committed at or before routing's at= is the nameless DevAgent's, said by the flag before routing: no one's here
  git --git-dir=.vid/code for-each-ref --sort=-refname --sort=-committerdate --format='%(refname:lstrip=3)%09%(committerdate:unix)' 'refs/heads/vid-results/' > "$L/rr" 2>/dev/null || : > "$L/rr"
  BK="${RTK:-}" awk -F'\t' -v RA="${RTA:-0}" -v SA="$L/sa" "$NUMF"'BEGIN { BK = ENVIRON["BK"]; while ((getline l < SA) > 0) { split(l, x, "\t"); A[x[1]] = x[2] } } FILENAME == ARGV[1] { K[$1] = $2; next } FILENAME == ARGV[2] { W[$1] = 1; next }
    $1 ~ /^stopped-[0-9]+$/ && $2 + 0 <= RA + 0 { next }
    $1 ~ /^stopped-/ { t = stok($1, BK); if (t != "" && (t in W) && !(t in S)) { S[t] = 1; if (A[t] + 0 <= $2 + 0) print t "\t" $1 } next } { t = K[num($1)]; if (t != "") S[t] = 1 }' "$L/nt" "$L/tk" "$L/rr" > "$L/stp"
  while IFS=$TAB read -r t i <&6; do w=$(git --git-dir=.vid/code show "refs/heads/vid-results/$i:$i/results.txt" 2>/dev/null | sed -n 's/^stopped: *//p' | head -n 1); flag devagent-stopped "$t $i" "${w:-no reason given}" "$t"; done 6< "$L/stp"; }
# dev_ <what it owes>: the dev side's sign in .vid/round/dev, `<UTC> TAB <what it owes>` and a `<what> TAB <value>` line for each thing only it makes
# (a pull request's head and draft state, a merge, a report's commit, its comments' first lines on an issue or a pull request). The time is when a
# line new or changed was first seen, or, with nothing owed, now. One no longer read keeps its line: an issue ViD closes is no sign
dev_() { awk -F'\t' -v OFS='\t' 'function its(h,   c, i, n, k) { n = split(h, c, "\001"); for (i = 1; i <= n; i++) if (c[i] ~ /^(vid: (claimed|started|reported|lost|decide|recovered|stopped)( |$)|[A-Z][A-Z]: |Question:|fact: .*[|] touches: )/ && c[i] !~ /^(RM|EN): /) k = k "\001" c[i]; return k }   # DR-5: the EN: line of an engineer is no sign of the dev side
    FNR == NR { if ($1 == "publish") X[$2] = 1; next }
    $1 == "open" && $3 != "-" && !($2 in X) { print "open " $2, $4 " " $5 } $1 == "merged" && $3 != "-" { print "merged " $2, 1 } $1 == "result" { print "result " $2, $3 }
    $1 == "open" || $1 == "issue" || $1 == "merged" { k = its($1 == "issue" ? $4 : $1 == "open" ? $10 : $6); if (k != "") print "said " $2, k }' "$L/read" "$L/read" > "$L/dv"
  _df=$L/dev; if [ -n "${2:-}" ]; then _df=$L/dev-$2; t="$2" BK="${RTK:-}" awk -F'\t' "$NUMF"'BEGIN { t = ENVIRON["t"]; BK = ENVIRON["BK"] } FILENAME == ARGV[1] { K[$1] = $2; next } { split($1, w, " ") } w[1] == "result" && w[2] ~ /^stopped-/ { if (stok(w[2], BK) == t) print; next } K[num(w[2])] == t' "$L/nt" "$L/dv" > "$L/dv2" && mv "$L/dv2" "$L/dv" || return 1; fi   # PD §4: one DevAgent's own signs, into dev-<token>
  touch "$_df"; awk -F'\t' -v OFS='\t' -v Z="$(stamp)" -v W="$1" 'FILENAME == ARGV[1] { if (FNR == 1) t = $1; else { V[$1] = $2; o[++n] = $1 } next } { if (!($1 in V)) { o[++n] = $1; s = 1 } else if (V[$1] != $2) s = 1; V[$1] = $2 }
    END { print (t == "" || s || W == "") ? Z : t, W; for (i = 1; i <= n; i++) print o[i], V[o[i]] }' "$_df" "$L/dv" > "$L/dn" && put "$_df" < "$L/dn"; }
# PD §2.4, §2.5, §5, §6 (PARALLEL-DEVAGENTS): reg_, the registry's alarms in GitHub auto, from registry-sync's states (.vid/round/devagents):
# devagent-waiting <token> (the stage holder from the start, any other once routing began), devagent-retiring and devagent-retired <token>,
# each once while it stands; rule-a <token> over its ceiling (plan.sh rule-a); while routing, bare-mark <n> for each open issue of the four kinds published after routing began (above the
# routing line's before) holding a bare mark, and open-tickets <n> <m> while open-tickets: is below the live DevAgents holding lanes
reg_() { [ -s "$L/devagents" ] || return 0; devagents > "$L/da"; RG=''; ! routing_ || RG=1; SH0=$(awk -F'\t' '$4 == 1 { print $2; exit }' "$L/da")
  while IFS=$TAB read -r t st nm; do case $st in
      waiting) [ -n "$RG" ] || [ "$t" = "$SH0" ] || continue; flag devagent-waiting "$t" "$nm is registered but has not started: start it in its own work folder, on any computer with ViD's plugin, with $(devstart "$t")" ;;
      retiring) flag devagent-retiring "$t" "$nm was taken out of the registry: it takes nothing new, finishes its taken work and signs off; one that never runs again stays retiring, its taken work waiting for it" "$t" ;;
      retired) flag devagent-retired "$t" "$nm signed off and is retired" ;; esac; done < "$L/devagents"
  # PD §6: rule A's warning, a DevAgent over its ceiling (plan.sh rule-a), with a registry
  sh "$HERE/plan.sh" rule-a > "$L/ra" 2>/dev/null || : > "$L/ra"; awk -F'\t' 'NF == 4 && $2 + 0 > $3 + 0' "$L/ra" > "$L/rb"
  while IFS=$TAB read -r t n c nm; do flag rule-a "$t" "$nm holds $n rows of started steps not yet settled, over $c: a warning; nothing is refused"; done < "$L/rb"
  [ -n "$RG" ] || return 0
  awk -F'\t' -v PX="$PX" -v BB="$RTB" -v O=" $(onrec | tr '\n' ' ') " '$1 == "issue" && $2 + 0 > BB + 0 { L = "," $3 ","; if (!(index(O, " " $2 " ") || index(L, "," PX "ticket,") || index(L, "," PX "run,") || index(L, "," PX "grade,") || index(L, "," PX "deploy,"))) next
      k = split($4, c, "\001"); for (i = 1; i <= k; i++) { y = c[i]; sub(/(\\r|\r|[ \t])*$/, "", y); if (y == "vid: claimed" || y == "vid: started") { print $2; break } } }' "$L/read" > "$L/bm"
  while read -r n; do flag bare-mark "$n" "#$n carries a mark with no name, from an old install: have its engineer stop that DevAgent and update it"; done < "$L/bm"
  C=$(skey open-tickets); m=$(awk -F'\t' 'FILENAME == ARGV[1] { if ($2 == "live") V[$1] = 1; next } ($2 in V) && $3 != "-" { m++ } END { print m + 0 }' "$L/devagents" "$L/da")
  case $C in ''|*[!0-9]*) ;; *) [ "$C" -eq 0 ] || [ "$C" -ge "$m" ] || flag open-tickets "$C $m" "only $C tickets may be open at once, for $m DevAgents: some will wait; the line is yours to change" ;; esac; }
# R10: each once until it clears
alarms() { opn_; F=''; N=$(date +%s); H1=$(($(skey ticket-hours | grep . || echo 8) * 3600)); Q1=$(($(skey quiet-hours | grep . || echo 1) * 3600))
  # FB-3 A2: a report branch left out, in both modes: flagged to the owner until it is put right, or gone
  if [ -s "$L/reports-skipped" ]; then sh "$HERE/results.sh" skipped > "$L/sk" || exit 1; while IFS=$TAB read -r i w; do flag report-skipped "$i" "$w"; done < "$L/sk"; fi
  # GM-4 E5: in GitHub manual ticket-hours, devagent-quiet, devagent-stopped and ticket-left watch no DevAgent of ViD's: not raised
  if ! manual; then
  if routing_; then named_; mwait_; else   # PD §4: while routing, per DevAgent; else as before
  for n in $(open_); do a=$(awk -v n="$n" '$1 == "published" && $2 == n' "$LOG" | tail -n 1 | tr ' ' '\n' | sed -n 's/^at=//p'); [ -z "$a" ] || [ $((N - $(epoch "$a"))) -le "$H1" ] || flag ticket-hours "$n" '' ''; done
  # FB-7 B1: the one alarm: the dev side owes something and has given no sign for quiet-hours. Said once; a standing flag's items follow what is owed
  q=$(owes_ | sort -n | sed 's/^/#/' | paste -sd, -); dev_ "$q" || exit 1; s=$(cut -f1 "$L/dev" | head -n 1)
  [ -z "$q" ] || [ $((N - $(epoch "$s"))) -le "$Q1" ] || { qpost_ devagent-quiet "$q" "$s"; awk -v q="$q" '$1 != "devagent-quiet" { print; next } !d++ { print "devagent-quiet", q }' "$D/flags" > "$L/f" && put "$D/flags" < "$L/f" || exit 1; flag devagent-quiet "$q" "no sign since $s" ''; }
  # v0.26.10.28.6 (R3): the dev side stopped, its newest report a stopped one; a later report of any kind clears it, and a later start of the DevAgent it names
  s=$(stopped_); i=${s%%	*}; t=$(echo "devagent-stopped $i" | stopt_); [ -z "$s" ] || started_ "$t" "$i" || flag devagent-stopped "${s%%	*}" "${s#*	}" "$t"
  fi
  # FB-2 A3: a ticket DevAgent left, each open one whose newest `DM: left: <why>` comment has no reopen after it; a reopen clears it
  awk -F'\t' -v O=" $(open_ | tr '\n' ' ') " '$1 == "issue" && index(O, " " $2 " ") { m = split($4, c, "\001"); w = ""; for (i = 1; i <= m; i++) { if (c[i] ~ /^DM: left: /) w = substr(c[i], 11); else if (c[i] == "vid: reopened at the owner'"'"'s word") w = "" } if (w != "") print $2 "\t" w }' "$L/read" > "$L/lf"
  while IFS=$TAB read -r n w; do flag ticket-left "$n" "$w"; done < "$L/lf"
  [ -z "$(devagents)" ] || reg_; fi
  A=$(awk -F'\t' '$2 == "accepted" || $2 == "accepted by ruling" { c++ } END { print c + 0 }' "$D/state" 2>/dev/null); A=${A:-0}
  # the alarm's own count: with them, the rows accepted before that passed again, or wait on a run asked again (no evidence yet, or left as they were); one that fails or is held is a loss
  _kp=$(grep '^row ' .vid/tw/handed 2>/dev/null | awk -F'\t' '/^row / { split($0, h, " "); w[h[2]] = h[3]; next } { b = $1; sub(/-T[0-9]+$/, "", b) } $2 ~ /^accepted( by ruling)?$/ || ($2 == "passing" && $1 !~ /^TASK-/) || ($2 ~ /^(evidence missing|its state stands)$/ && w[b] ~ /^accepted(-by-ruling)?$/) { c++ } END { print c + 0 }' - "$D/state" 2>/dev/null); _kp=${_kp:-0}; echo "$N $_kp" >> "$D/accepted-log"
  P=$(awk -v t=$((N - 3600)) '$1 >= t && $2 > m { m = $2 } END { print m + 0 }' "$D/accepted-log"); [ $((P - _kp)) -lt 20 ] || flag row-drop accepted
  # FP-P4 §7: raised before the clear, with the others, so it stands while the queue's sync names its row: one event each way
  for r in $(sed -n 's/^unreleased //p' "$L/q" 2>/dev/null); do flag answer-not-released "$r"; done
  printf '%s' "$F" > "$L/fk"; awk 'FILENAME == ARGV[1] { K[$0] = 1; next } !($0 in K)' "$L/fk" "$D/flags" > "$L/fc"
  if [ -s "$L/fc" ]; then awk 'FILENAME == ARGV[1] { K[$0] = 1; next } ($0 in K)' "$L/fk" "$D/flags" > "$L/f"; put "$D/flags" < "$L/f" || exit 1
    while IFS= read -r x; do ev "flag-cleared word=${x%% *} on=$(printf %s "${x#* }" | tr ' ' '-')"; done < "$L/fc"; fi
  # a stop its DevAgent's later start cleared is said, `started <token>`, unless another stop of it stands; one a report alone cleared is not
  grep '^devagent-stopped ' "$L/fc" | while IFS= read -r x; do t=$(printf '%s\n' "$x" | stopt_); ! started_ "$t" "${x##* }" || stopt_ < "$L/fk" | grep -qxF -e "$t" || echo "started${t:+ $t}"; done | sort -u
  I=$(grep -cE '^(died|round-error|round-stop) ' .vid/metrics-events 2>/dev/null); _ps=$(awk -F'\t' '$2 == "passing" && $1 !~ /^TASK-/ { c++ } END { print c + 0 }' "$D/state" 2>/dev/null)   # a task's line passes with no row accepted before
  echo "progress: accepted=$A open=$(open_ | notask | grep -c .) incidents=$I$([ "${_ps:-0}" = 0 ] || echo " passed-again=$_ps (accepted before, and passed again since)")"; }
held_() { for p in $(awk -F'\t' '$1 == "open" { print $2 "|" substr($4, 1, 12) }' "$L/read"); do f=$D/pr-${p%|*}-${p#*|}.rows; [ -f "$f" ] && awk -F'\t' '$3 == "held" { print $1 }' "$f"; done
  # GM-4 E2: the newest decision of each ticket with an ask, in both modes, an accepted one aside
  for n in $(ls "$D" 2>/dev/null | sed -n 's/^last-step-\([0-9][0-9]*\)$/\1/p'); do [ -z "$(accepted "$n")" ] || continue; f=$D/step-$n-$(cut -c1-12 "$D/last-step-$n").rows; [ ! -f "$f" ] || awk -F'\t' '$3 == "held" { print $1 }' "$f"; done; }
skeep() { if grep -q "^$1:" "$L/rs"; then sed "s/^$1:.*/$1: $2/" "$L/rs" > "$L/rs2"; else sed "1a\\
$1: $2" "$L/rs" > "$L/rs2"; fi || return 1; [ -s "$L/rs2" ] && mv "$L/rs2" "$L/rs"; }   # never an empty RUN-STATE (R6)
# 0.26.10.28.4 (9.3 R2): the now: and held: lines through the run record's one writer, read inside its lock
rskeep() { cat > "$L/rs" || return 1; skeep now "$NW" || return 1; skeep held "${H:--}" || return 1; cat "$L/rs"; }
state_() { H=$(held_ | sort -u | paste -sd ' ' -); NW="accepted=$A open=$(open_ | notask | grep -c .)"; rs_edit rskeep || exit 1; }
# v0.26.10.28.6 (R6): a wait records its start and its limit in .vid/round/wait, and removes it at its end, so the watcher counts it as activity;
# one a signal ends may leave it, and the watcher reads it as nothing past the limit and its margin
# BL-B5: at the wait's start, before its first read, ViD's console's file (next-page.sh console, GitHub auto alone: wait refuses in GitHub
# manual), so a round whose next saved nothing still reaches it; a write that failed is said once, `console failed — <why>`, and so is a post of it that did
# (github.sh cpost), each from its own file
# BL2-1 D3.4: the DevAgents' views (next-page.sh devagents, which reads GitHub through watch.sh views) are read apart from the wait, in
# GitHub auto with a DevAgent registered (DVON): at the wait's start and at each tick, when none runs, one is started detached, in a
# process group of its own (setsid, else perl's setsid, else the shell's job control), its output to nothing, its pid, start stamp
# (lib.sh pstamp) and start in seconds in .vid/face/devagents/run, and never waited for; one alive past VID_VIEWS_MAX seconds (600) has
# its recorded group stopped (the group its pid leads, that pid checked by its stamp, never a name): TERM, and a second later KILL to the
# group whether its leader has ended or not, so a child that outlives TERM goes too; and the next tick or wait starts
# another. dvfin_: a read that ended (its ended line, not the one last shown) since the console was last written writes the console
# again (next-page.sh console; at the wait's start the console's own write does it), and a failed one is said once a wait, its line
# as it ended (`views unread — <why>`). So the wait's outcome, its time and its stop never wait on the views
DVF=.vid/face/devagents; DVON=''; DVSAID=''
dvfin_() { [ -n "$DVON" ] || return 0; _e=$(cat "$DVF/ended" 2>/dev/null) || return 0; [ -n "$_e" ] && [ "$_e" != "$(cat "$DVF/shown" 2>/dev/null)" ] || return 0
  [ "${1:-}" = nowrite ] || sh "$HERE/next-page.sh" console > /dev/null 2>&1 || :; printf '%s\n' "$_e" > "$DVF/shown" 2>/dev/null || :
  [ "$(printf '%s\n' "$_e" | cut -f2)" = 0 ] || [ -n "$DVSAID" ] || { printf '%s\n' "$_e" | cut -f3-; DVSAID=1; }; }
dvgo_() { [ -n "$DVON" ] || return 0; mkdir -p "$DVF" 2>/dev/null || return 0
  if [ -s "$DVF/run" ]; then IFS=$TAB read -r _p _ps _t0 < "$DVF/run" || :
    if [ -n "$_p" ] && palive "$_p" "$_ps"; then case $_t0 in ''|*[!0-9]*) _t0=0 ;; esac; [ $(($(date +%s) - _t0)) -ge "${VID_VIEWS_MAX:-600}" ] || return 0
      kill -s TERM -- "-$_p" 2>/dev/null || kill -TERM "$_p" 2>/dev/null || :; sleep 1; kill -s KILL -- "-$_p" 2>/dev/null || { ! palive "$_p" "$_ps" || kill -KILL "$_p" 2>/dev/null; } || :; rm -f "$DVF/run"; return 0; fi; fi
  if command -v setsid > /dev/null 2>&1; then setsid sh "$HERE/next-page.sh" devagents < /dev/null > /dev/null 2>&1 &
  elif command -v perl > /dev/null 2>&1; then perl -e 'use POSIX (); POSIX::setsid(); exec @ARGV or exit 127' sh "$HERE/next-page.sh" devagents < /dev/null > /dev/null 2>&1 &
  else set -m; sh "$HERE/next-page.sh" devagents < /dev/null > /dev/null 2>&1 & set +m; fi
  _p=$!; printf '%s\t%s\t%s\n' "$_p" "$(pstamp "$_p")" "$(date +%s)" > "$DVF/run" 2>/dev/null || :; }
# onit_, at the wait's end in GitHub auto, from the round's last read: `on #<n>: …` for each open ticket, close run, grade and okay the dev side shows
# work on: who took it (the first mark no release or `DM: left:` follows) and each open pull request that names it, a draft said so
onit_() { ! manual && [ -f "$L/read" ] || return 0; open_ > "$L/ono" || return 0
  awk -F'\t' 'FILENAME == ARGV[1] { O[$1] = 1; next }
    $1 == "issue" && ($2 in O) { t = ""; m = split($4, c, "\001"); for (i = 1; i <= m; i++) { y = c[i]; sub(/(\\r|\r|[ \t])*$/, "", y)
        if (y ~ /^vid: (claimed|started)( |$)/) { sub(/^vid: (claimed|started) */, "", y); sub(/ .*$/, "", y); if (t == "") t = "taken by " (y == "" ? "the dev side" : y) } else if (y ~ /^(vid: released( |$)|DM: left:)/) t = "" }
      if (t != "") { W[$2] = t; K[$2] = 1 } }
    $1 == "open" && ($3 in O) { P[$3] = P[$3] " · pull request #" $2 " open" ($5 == "true" ? ", a draft" : ""); K[$3] = 1 }
    END { for (n in K) { l = W[n] P[n]; sub(/^ · /, "", l); print "on #" n ": " l } }' "$L/ono" "$L/read" | sort -t"#" -k2n; }
# chr_ (SPEC-ON-GITHUB part 2, R15, R16): the changes to the spec others handed in, read by change.sh read, its lines printed; no process of it with no
# home named. CHD: a line was printed; CHL: ViD owes work on one, by the newest state of each in change.sh's log, one
# whose check runs, which no line names, among them. A read that failed is said once until one succeeds, and ends no wait
chr_() { CHD=''; CHL=''; CHU=''; grep -q '^spec-home:' .vid/tw/settings 2>/dev/null || return 0
  for _f in .vid/change-*.lock; do if ! crshd_ "$_f"; then :; elif [ -d "$_f" ]; then lclear "$_f"; else rm -f "$_f"; fi; done   # the signs of a check that crashed: this read names its change
  sh "$HERE/change.sh" read > "$L/ch" 2> "$L/che" || { grep -q '^changes unread ' "$L/ch" || echo "changes unread — $(tail -n 1 "$L/che")" >> "$L/ch"; }
  CHL=$(awk '{ S[$2] = $1 } END { for (n in S) if (S[n] ~ /^(seen|checked|review|yes)$/) { print 1; exit } }' .vid/tw/changes/log 2>/dev/null)
  grep '^changes unread ' "$L/ch" > "$L/chu" || :; [ ! -s "$L/chu" ] || CHU=1; if [ ! -s "$L/chu" ]; then rm -f "$L/ch-unread"; elif ! cmp -s "$L/chu" "$L/ch-unread"; then cat "$L/chu"; cat "$L/chu" > "$L/ch-unread"; fi
  grep -v '^changes unread ' "$L/ch" > "$L/cho" || :; [ ! -s "$L/cho" ] || { cat "$L/cho"; CHD=1; }; }
# reqs_ (docs/specs/THREE-LAYERS-2-SPEC.md, R8), GitHub auto: the planner's requests to who writes the spec, ask.sh list's lines; no process of it without one. ASD: a line
# was printed; ASL: one is work left. reqr_, the wait's own look: an answer lies in the folder of the one that is out, by a read of files alone, and it is to be taken
reqs_() { ASD=''; ASL=''; [ -s .vid/tw/asks/log ] || return 0; sh "$HERE/ask.sh" list > "$L/rql" 2> "$L/rqe" || echo "requests unread — $(tail -n 1 "$L/rqe")" >> "$L/rql"
  [ ! -s "$L/rql" ] || { cat "$L/rql"; ASD=1; }; [ -z "$ASD$(sh "$HERE/ask.sh" list --left 2> /dev/null)" ] || ASL=1; }
reqr_() { [ -s .vid/tw/asks/log ] || return 1; _ak=$(awk '{ S[$2] = $0 } END { for (k in S) if (S[k] ~ /^out / && S[k] !~ / writer=home /) { l = S[k]; sub(/^.* folder="/, "", l); sub(/".*$/, "", l); print l; exit } }' .vid/tw/asks/log); [ -n "$_ak" ] && [ -s "$_ak/.vid/asked/answer" ] || return 1
  sh "$HERE/ask.sh" list 2> /dev/null | grep '^ask-ready ' > "$L/rqr"; }
# crsh_: a change's check crashed since the changes were last read: its sign, .vid/change-<n>.failed.lock (change.sh cmd_check), or its lock with its holder gone
crshd_() { [ -e "$1" ] || return 1; case $1 in *.new.lock) return 1 ;; esac; ! lheld "$1"; }
crsh_() { for _f in .vid/change-*.lock; do ! crshd_ "$_f" || return 0; done; return 1; }
# hlp_, at the wait's start: HA, empty unless a fresh agent is owed an answer (a request out with a helper, a reading or a review due): the count of .vid/metrics-events'
# lines, then this session's agents at work (hooks/record.sh's agent-start with no agent-stop after it). hend_: one of them has stopped since, whatever it left
hlp_() { HA=''; cat .vid/tw/changes/log .vid/tw/asks/log 2>/dev/null | awk '{ S[$2] = $0 } END { for (k in S) if (S[k] ~ /^review / || S[k] ~ /^out .* writer=helper /) f = 1; exit !f }' || return 0
  HA=$(awk -v s="session=${CLAUDE_CODE_SESSION_ID:-}" '$1 == "agent-start" && (s == "session=" || $2 == s) { L[$3] = 1 } $1 == "agent-stop" { delete L[$3] } END { for (k in L) a = a " " k; if (a != "") print NR a }' .vid/metrics-events 2>/dev/null) || HA=''; }
hend_() { [ -n "$HA" ] && awk -v h="$HA" 'BEGIN { n = split(h, a, " "); for (i = 2; i <= n; i++) L[a[i]] = 1 } NR > a[1] + 0 && $1 == "agent-stop" && ($3 in L) { f = 1; exit } END { exit !f }' .vid/metrics-events 2>/dev/null; }
# side_: what the run started beside itself for a change or a request has ended since the last look at them (chr_'s $L/ch, reqs_'s $L/rql): a check's
# outcome in change.sh's log or its crash, a writer's failure in ask.sh's, a reading's `answer`, the writer's, an agent that stopped with none. No GitHub, and a process only once a log is newer. nap_ <s>: a
# tick's sleep, 5 seconds at a time where there is any of it; 0 as soon as side_ is
# askhome_ (THREE-LAYERS-3, R4): the newest line of ask.sh's log is an answer given in the spec's home, as change.sh read just took it, and nobody has worked on it
askhome_() { awk '$1 == "out" { H[$2] = / writer=home / } { l = $0; k = $2 } END { exit !(H[k] && l !~ / own=/) }' .vid/tw/asks/log; }
newer_() { [ -s "$1" ] && { [ ! -e "$2" ] || [ "$1" -nt "$2" ]; }; }
side_() { ! newer_ .vid/tw/changes/log "$L/ch" || case $(tail -n 1 .vid/tw/changes/log) in 'asked '*|'review '*|'yes '*|'back '*) return 0 ;; esac
  ! newer_ .vid/tw/asks/log "$L/rql" || case $(tail -n 1 .vid/tw/asks/log) in 'back '*) return 0 ;; 'question '*|'nothing '*) ! askhome_ || return 0 ;; esac
  for _f in .vid/tw/changes/*/*/answer; do ! newer_ "$_f" "$L/ch" || return 0; done; for _f in .vid/tw/asks/*/answer "${_ak:-.}/.vid/asked/answer"; do ! newer_ "$_f" "$L/rql" || return 0; done; crsh_ || hend_; }
nap_() { [ -s .vid/tw/changes/log ] || [ -s .vid/tw/asks/log ] || { sleep "$1"; return 1; }; _n=$1; while [ "$_n" -gt 5 ]; do sleep 5; _n=$((_n - 5)); ! side_ || return 0; done; sleep "$_n"; side_; }
# homen_: the home's newest update (HMN, the tick's own GET there) is another than the one the changes were last read for, .vid/round/home-tick: they are read now, and 0
# when a line came of it, HR then, so the wait's end reads them no second time. News that is nothing to do, ViD's own posts among it, costs that one read and no turn; a read that failed is made again at the next tick
homen_() { [ -n "$HMN" ] && [ "$HMN" != "$(cat "$L/home-tick" 2> /dev/null)" ] || return 1; ! side_ || return 0; chr_; [ -s "$L/chu" ] || printf '%s\n' "$HMN" > "$L/home-tick" || exit 1
  HR=$CHD; [ -n "$HR" ]; }
# walkn_ (RUN-FIXES-22, 7), GitHub auto: a walk whose walker has ended and whose return is unread, not told yet, ends the wait, once: walk.sh ended's lines, `<stage> <candidate>
# <start>`, those told kept in .vid/round/walk-told, which the step writes too (cmd_step). No process of it while no start of a walk stands unread; no GitHub
walkn_() { _wk=''; for _f in "$D"/stage/*/*/w1/*/pid; do [ ! -f "$_f" ] || [ -f "${_f%pid}read" ] || _wk=1; done; [ -n "$_wk" ] || return 1
  sh "$HERE/walk.sh" ended > "$L/wte" 2> /dev/null || return 1; awk -v F="$L/walk-told" 'BEGIN { while ((getline l < F) > 0) K[l] = 1 } !($0 in K) { f = 1 } END { exit !f }' "$L/wte" || return 1; put "$L/walk-told" < "$L/wte" || exit 1; }
cmd_wait() { _ak=''; HR=''; hlp_; if [ "$(ghmode)" = auto ] && [ -f "$HERE/next-page.sh" ]; then { devagents 2>/dev/null || :; } | cut -f1 | grep -qv '^-$' && DVON=1; dvfin_ nowrite
    sh "$HERE/next-page.sh" console > /dev/null 2>&1 || :; for _f in .vid/console.failed .vid/console-post.failed; do [ ! -s "$_f" ] || echo "console failed — $(sed -n '1s/^[^ ]* //p' "$_f")"; done; dvgo_; fi
  # PT-14: a question printed to be said since the last wait, still open: named once more, and no wait begun, as a wait keeps the chat silent for minutes; or the next in its turn (queue.sh turn)
  if [ -s "$D/queue/unsaid" ]; then _u=$(sh "$HERE/queue.sh" turn 2> "$L/e") || fail queue "$(tail -n 1 "$L/e")"; [ -z "$_u" ] || { echo "say first: $_u"; return 0; }; fi
  TS=''; [ -n "${VID_WAIT_TICK:-}" ] || TS=$(sed -n 's/^wait-tick: *\([1-9][0-9]*\) *$/\1/p' .vid/tw/settings | tail -n 1); T=${VID_WAIT_TICK:-${TS:-60}}; t0=$(date +%s); M=$((WMX - t0 + W0)); rn=$t0; [ "$M" -le 540 ] || [ "$T" -le 540 ] || T=540; while :; do [ "$M" -le 540 ] || [ -z "${CLAUDE_PID:-}" ] || kill -0 "$CLAUDE_PID" 2>/dev/null || { r=timeout; break; }; tick_; [ $(($(date +%s) - rn + T)) -lt "${VID_WAIT_RENEW:-600}" ] || { wrenew_; rn=$(date +%s); }; sig_ > "$L/now"; if ! cmp -s "$L/now" "$L/seen"; then r=new; break; fi; if homen_ || reqr_ || side_ || walkn_; then r=new; break; fi; [ $(($(date +%s) - t0 + T)) -le "$M" ] || { r=timeout; _w=$((M - $(date +%s) + t0)); [ -n "$TS" ] && [ "$_w" -gt 0 ] || break; T=$_w; TS=''; }; ! nap_ "$T" || { r=new; break; }; dvfin_; dvgo_; done; dvfin_; wrenew_; [ -n "$HR" ] || chr_; [ -z "$CHD" ] || r=new; ! reqr_ || { cat "$L/rqr"; r=new; }; onit_; echo "$r"; }
# CALL-COST §5.4 (part 8): tick_, the wait's tick — github.sh probe first (the newest updated issue or pull request, main and the reports;
# with a hub its main, the tick's one hub GET, into .vid/round/hub-tick as htick_'s); all it prints but the hub and the home the same as .vid/round/probe
# (the step's read's, else this wait's last read's) is nothing changed on GitHub: no read, the read before stands and the signature is
# made from it as before. Else, or a probe that fails, the round read as before (and htick_ when the probe failed), and the probe kept
tick_() { _pr=0; HMN=''; gh_ probe > "$L/pb" 2> /dev/null || _pr=$?; while IFS= read -r _l; do case $_l in 'home	'*) HMN=$_l ;; esac; done < "$L/pb"
  if [ "$_pr" = 0 ]; then ! econ || { awk -F'\t' '$1 == "hub" { print $2; exit }' "$L/pb" > "$L/hub-tick.n"; if [ -s "$L/hub-tick.n" ]; then mv "$L/hub-tick.n" "$L/hub-tick"; else rm -f "$L/hub-tick.n"; fi; }
    grep -vE '^(hub|home)	' "$L/pb" > "$L/pb1" || :; [ -s "$L/pb1" ] && cmp -s "$L/pb1" "$L/probe" && return 0; fi
  read_; if [ "$_pr" = 0 ]; then put "$L/probe" < "$L/pb1" || exit 1; else rm -f "$L/probe"; htick_; fi; }
# wrenew_, the wait's renewal (github.sh lock-renew --wait: no sign-in check unless a call fails, the state repository's address kept in
# .vid/round/state-url, so one push); a renewal that fails drops that address, so the next is made whole; as renew otherwise
wrenew_() { rc=0; gh_ lock-renew --wait > "$L/e" 2>&1 || rc=$?; [ "$rc" = 0 ] || rm -f "$L/state-url"; [ "$rc" != 3 ] || { echo 'lock-lost'; exit 3; }; [ "$rc" = 0 ] || fail lock-renew "$(tail -n 1 "$L/e")"; }
fetch_() { gh_ results-fetch > /dev/null 2> "$L/e" || fail results-fetch "$(tail -n 1 "$L/e")"; FT=1; }
# seen_ (FB-7 B7), at a step's end, once its save is made: what is new now kept as seen, and the notes of that same list the last one lacks printed, each once
# but an ask held for its ticket's update is seen: only the update frees it (next's `to decide now`), so it wakes no wait
seen_() { sig_ | awk -v H="$L/hd" 'BEGIN { while ((getline l < H) > 0) { split(l, x, "\t"); if (x[4] == "ask") K["ask " x[2] " " x[3]] = 1 } } !/^ask / || ($0 in K)' > "$L/sn" || true; grep '^note ' "$L/sn" | while IFS= read -r l; do grep -qxF -- "$l" "$L/seen" 2>/dev/null || printf '%s\n' "$l"; done > "$L/nt"; [ ! -s "$L/nt" ] || { cat "$L/nt"; DID=1; }
  put "$L/seen" < "$L/sn" || exit 1; }
# EC-3.1 (ECOSYSTEM, §13): the step's order — the read, the hub's read, the signature, the fetch, wsay_; csig_, the signature but its hub line
# against the last step's, so a hub move alone fetches no results. While a stop or a silence of a DevAgent with a name is flagged the step fetches all the same: its new start is in no read
csig_() { [ -f "$L/seen" ] || return 1; grep -v '^hub ' "$L/now" > "$L/n1" || :; grep -v '^hub ' "$L/seen" > "$L/s1" || :; cmp -s "$L/n1" "$L/s1"; }
# tkleft_ (the DevAgent communication design §6.4, §10 part 6), GitHub auto: a task ticket still held for its DevAgent's form, or issued in this step and so
# not in its read: work left, so the step never says nothing-left and /vid run goes on
tkn_() { manual || grep -c '^published [0-9]* kind=task ' "$LOG" 2> /dev/null || :; }
tkleft_() { ! manual || return 1; [ "$(tkn_)" = "$TK0" ] || return 0; awk '$1 == "held" { H[$2] = 1 } $1 == "released" { delete H[$2] } END { for (k in H) f = 1; exit !f }' .vid/tell/log 2> /dev/null; }
# dsgn_ (TECH-DESIGN §8), GitHub auto, only where .vid/plan/ready holds a part marked for a technical design (hdsn_, which starts no process): each
# line of plan.sh designs due, `design-due <step> <k> <what>`, said at every step while it is ViD's turn, and work left; one that waits is not in
# it, but one that waits for a task's result is work left, whatever its step's state (rst_ sees only a step not started). While the run is paused, by the test a landing makes (land.sh cmd_land, its first refusals), nothing is said and the work stays left. A
# list that could not be read is said as an error, still work left, and the step goes on: one bad mark holds up no other step
hdsn_() { [ -f .vid/plan/ready ] || return 1; while read -r _w _s _k _d _o; do [ "$_w $_d" != 'finding design' ] || return 0; done < .vid/plan/ready; return 1; }
dsgn_() { hdsn_ || return 0
  case $(sh "$HERE/plan.sh" gate 2> /dev/null) in on*) ;; *) left=1; return 0 ;; esac
  case $(sed -n 's/^run:[[:space:]]*//p' .vid/RUN-STATE.md | head -n 1) in active*|waiting*|'stopped owner asked to hold after stage '*) ;; *) left=1; return 0 ;; esac
  sh "$HERE/plan.sh" designs due > "$L/dsd" 2> "$L/e" || { echo "error designs: $(tail -n 1 "$L/e")"; left=1; return 0; }
  ! grep '^design-due ' "$L/dsd" || { DID=1; left=1; }
  [ -n "$left" ] || ! sh "$HERE/plan.sh" designs 2> /dev/null | grep -qE '^design [^ ]+ [0-9]+ (waiting )?task:' || left=1; }
# AUTO-START R9: offer_, in GitHub auto, after the step's sync, so any other new question goes first: ViD's one offer of automated mode a project, once the
# plan is ratified, never where the mode was ever switched. queue.sh keeps it (ask own … --for auto) and says it in its turn. One that could not be asked
# stops nothing: the next step asks it. OFFER: its words, the owner's
OFFER='**May I run in automated mode?** Then I answer the questions that would be yours, go on, and keep a list you can take answers back from. I still leave to you: going live, taking a site down, publishing, money and accounts, new repositories, deleting data, running two stages at once, and any change that weakens a promise of your product or adds a new one. **Yes:** I switch it on now. **No:** I ask you each question, as today. You can say "automated mode on" or "automated mode off" at any time.'
offer_() { [ -s .vid/plan/ratified ] && ! cut -f5 "$D/queue/own" 2>/dev/null | grep -qx auto && ! cut -f2 "$D/queue/answers" 2>/dev/null | grep -qx 'control:auto' && ! manual && [ "$(ghmode)" = auto ] || return 0
  if sh "$HERE/queue.sh" ask own "$OFFER" --gates nothing --for auto > "$L/of" 2> "$L/e"; then grep -v '^asked ' "$L/of"; DID=1; else echo "ViD round: automated mode could not be offered now: $(tail -n 1 "$L/e")" >&2; fi; }
# out_, for a step of a run the owner paused (GitHub auto): 0 while something is out, so the session watches on: a ticket, a task or another ask open until its merge is recorded
# (openw_), one published in this step, which its read lacks; a grade asked; a task held for its DevAgent's form; a request for the spec sent, its writer or its reader at work; a
# change's check or reading at work, or said by this step to be started. A read of these that failed counts as out. What only waits on the owner, or to be sent, is not
openw_() { open_ | awk -v L=" $(sh "$HERE/grade.sh" lost 2>/dev/null | tr '\n' ' ') " 'index(L, " " $1 " ") == 0'; }
pubn_() { grep -c '^published ' "$LOG" 2> /dev/null || :; }
out_() { [ -z "$(openw_)" ] && [ "$(pubn_)" = "$PB0" ] && [ -z "$CHU" ] && ! grep -qE '^unread	(round|issue)	' "$L/read" || return 0
  for _of in .vid/tell/log .vid/tw/asks/log .vid/tw/changes/log; do [ ! -s "$_of" ] || [ -r "$_of" ] || return 0; done
  _og=$(sh "$HERE/grade.sh" out 2> /dev/null) && [ -z "$_og" ] || return 0
  for _ok in $(awk '$1 == "held" { H[$2] = 1 } $1 == "released" { delete H[$2] } END { for (k in H) print k }' .vid/tell/log 2> /dev/null); do sent_ "$_ok" || return 0; done
  if [ -s .vid/tw/asks/log ]; then _og=$(sh "$HERE/ask.sh" list --out 2> /dev/null) && [ -z "$_og" ] || return 0; fi
  hlp_; [ -z "$HA" ] || return 0
  [ ! -s .vid/tw/changes/log ] || ! awk '{ S[$2] = $1 } END { for (n in S) if (S[n] ~ /^(seen|checked|review)$/) f = 1; exit !f }' .vid/tw/changes/log || return 0
  [ -z "$CHD" ] || ! grep -qE '^change-(due|review) ' "$L/ch" || return 0; for _f in .vid/change-*.lock; do ! lheld "$_f" || return 0; done; return 1; }
cmd_step() { manual || vround start || :; TK0=$(tkn_); PB0=$(pubn_); : > "$L/hd"; prog on "ViD's own work"; FT=''; renew; own_ --watch; hub_; sig_ > "$L/now"; { csig_ && ! grep -qE '^devagent-((stopped|quiet) [^ ]+ |stopped stopped-.*-[0-9]+$)' "$D/flags" 2> /dev/null; } || fetch_; wsay_
  manual || stray   # GM-4 E5: it guards the round's own publishing, which GitHub manual's call does not do
  regsync_; lpass_   # PD §2.2, §2.3: the registry issue first, then the label pass
  manual || bsync_   # EW-4.7: the watch board, after the registry's sync, in GitHub auto (in GitHub manual at the call's read)
  # v0.26.10.28.2 (R4): `main-changed` when the code repository's main differs from the last step's (never at the first), so vid-run runs next
  MN=$(grep '^main ' "$L/now" || true); MS=$(grep '^main ' "$L/seen" 2>/dev/null || true); [ -z "$MN" ] || [ -z "$MS" ] || [ "$MN" = "$MS" ] || { ev "round-main-changed main=${MN#main }"; echo main-changed; DID=1; }
  # EC-3.7 (ECOSYSTEM): `hub-changed <main>` and `hub-proposal #<n> <head12>`, as main-changed, so vid-run goes on to judge (while unjudged,
  # every step); `hub-baseline <main12>` as the read says it; each standing line once, when this read has it and the one before did not
  if [ -n "$HR" ]; then grep -E '^hub-baseline ' "$L/eh" || :; ! grep -E '^(hub-changed|hub-proposal) ' "$L/eh" || DID=1; [ ! -s "$L/eco-new" ] || { cat "$L/eco-new"; DID=1; }; fi
  # an ask, or a ruling or answer made since the last step: rule leaves no comment, so a decided head it touches is decided again (R4,
  # v0.26.10.28.6: only the open pull requests it touches, by their head's rows, their ticket, or the issue or pull request asked on;
  # on results fetched first, and posted only when the decision changed)
  # GM-4 E5: in GitHub manual the merges are E4's, a ticket closed early is told (E6), and nothing is decided: each ticket owed a
  # decision is a `decide` line for round.sh accept (E13)
  if manual; then prasks_; umerged_; prec_ || fail merged "$PE"; tkclose_; chowed_; qscan_; touch_; mdec_ > "$L/md"; cat "$L/md"; mall_; uask_; ruled_; else
  pnow_ 'the merges'; merged_; chowed_; oaclose_; outside_; reopen_; qscan_; touch_; awk -F'\t' -v OFS='\t' -v D="$D" -v TF="$L/touch" -v W=" $(wdn | tr '\n' ' ') " 'BEGIN { while ((getline l < TF) > 0) { split(l, x, "\t"); if (x[1] == "row") { R[x[2]] = 1; b = x[2]; sub(/-T[0-9]+$/, "", b); R[b] = 1 } else if (x[1] == "on") O[x[2]] = 1; else K[x[2]] = 1 } }
    function hit(p, t, h,   f, l, y, r, b, n, i) { if ((p in O) || (t in O) || (t in K)) return 1; f = D "/pr-" p "-" h ".rows"; while ((getline l < f) > 0) { split(l, y, "\t"); r = y[1]; b = r; sub(/-T[0-9]+$/, "", b); if ((r in R) || (b in R)) { close(f); return 1 } } close(f)
      # the head evidence too: a row a landing reset out of the rows file can still stand in its grade lines
      f = ".vid/results/pr-" p "-" h ".txt"; while ((getline l < f) > 0) { gsub(/[^A-Za-z0-9-]+/, " ", l); n = split(l, y, " "); for (i = 1; i <= n; i++) if (y[i] in R) { close(f); return 1 } } close(f); return 0 }
    $1 == "open" && $3 != "-" && index(W, " " $3 " ") == 0 { if ($7 + 0 > $8 + 0) print $3, $2, $4, "ask"; else if ($8 + 0 > 0 && hit($2, $3, substr($4, 1, 12))) print $3, $2, $4, "re" }' "$L/read" > "$L/a"
  hold_; [ ! -s "$L/a" ] || [ -n "$FT" ] || fetch_; while IFS=$TAB read -r t p H m <&3; do ! noticket_ "$t" || { adopt_ "$t" "$p" "$H"; continue; }; pnow_ "deciding #$t's pull request $p"; ask "$t" "$p" "$H" "$m"; done 3< "$L/a"; ruled_; wkeep_ "$L/hd"; [ ! -s "$L/hd" ] || tried_; fi
  tell_; tasks1_
  for r in $(held_ | sort -u); do echo "held $r"; done; sig_ | grep '^question '
  grep '^publish ' "$L/now" | while IFS= read -r l; do grep -qxF -- "$l" "$L/seen" 2>/dev/null || echo "$l"; done   # FB-5 C2: once a change
  pnow_ 'the closes owed and read'; cl round "$L/ow2" "$L/cleft"; speed_; pnow_ 'the walk and the grade asks'; ! sh "$HERE/walk.sh" pending "$L/wte" > "$L/wp" 2>/dev/null || manual || put "$L/walk-told" < "$L/wte" || true; cat "$L/wp"
  sh "$HERE/grade.sh" step 2> "$L/e" || fail grade "$(tail -n 1 "$L/e")"   # v0.26.10.27.2: the owner's grade asks, read
  manual || { chr_; [ -z "$CHD" ] || DID=1; }   # SPEC-ON-GITHUB part 2: before the sync, so a question asked or ended is in it; GitHub manual's is the call's read
  ASD=''; ASL=''; [ ! -s .vid/tw/asks/log ] || manual || { reqs_; [ -z "$ASD" ] || DID=1; }
  record_   # 0.26.10.29.5 (DP-1 R2): after the merges and the deploy reports this step read, before a stage summary's facts
  # v0.26.10.26.5: `summary <N>` while a close is owed with no summary yet (its facts written); `plan-stage <N+1>` while the next stage has no step
  # GM-4 K4 (GM M16): in GitHub manual the walk and the summary are moves the owner names: `summary <N>` writes no facts here, and
  # this step's `walk <N>`, `walk-read <N>` and `summary <N>` lines are kept in .vid/next/stage-moves, whole, for the call's listing
  # (next.sh: walk-stage, read-walk, write-summary)
  sed -n 's/^close-stage //p' "$L/ow2" | while read -r x; do c=$(ls ".vid/decide/stage/$x" | grep -E '^[0-9]+$' | sort -n | tail -n 1); [ -s ".vid/decide/stage/$x/$c/summary.md" ] || { manual || cl summary --stage "$x" > /dev/null; echo "summary $x"; }; done > "$L/sm"; cat "$L/sm"
  if manual; then mkdir -p .vid/next; { grep -E '^walk [0-9]+$' "$L/ow2"; grep -E '^walk-read [0-9]+$' "$L/wp"; grep -E '^summary [0-9]+$' "$L/sm"; } > "$L/smv" || true; put .vid/next/stage-moves < "$L/smv" || exit 1; fi
  PS=$(plan_stage); [ -z "$PS" ] || echo "plan-stage $PS"   # v0.26.10.26.4: walk-read <N>, the walker ended
  sh "$HERE/queue.sh" sync --say > "$L/q" 2> "$L/e" || fail queue "$(tail -n 1 "$L/e")"; grep -v '^unreleased ' "$L/q"; offer_
  U=$(cat "$D/queue/update-at" 2>/dev/null); c=$(plan_block | cksum | tr -d ' '); case "$U" in '') u=1 ;; *) [ $(($(date +%s) - ${U%% *})) -ge 3600 ] || [ "${U#* }" != "$c" ] && u=1 || u='' ;; esac
  manual || [ -z "$u" ] || { echo "$(date +%s) $c" > "$L/ua" || exit 1; put "$D/queue/update-at" < "$L/ua" || exit 1; echo update; echo 'say to the owner now, as text: the status, whole (`sh checks/queue.sh status`, then the `next:` line of `sh checks/queue.sh backlog`)'; }   # GM-4 E5: the call shows its own lines
  pnow_ 'the alarms and the records'; alarms; state_; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; if [ -f OVERVIEW.md ] || [ -d .vid/pages/overview ]; then sh "$HERE/overview.sh" page --if-changed 2> /dev/null || :; fi; seen_; rm -f .vid/round-errors
  pnow_ "each step's readiness"
  # PD §5: while routing, a step of a lane no DevAgent holds is work left, refused or not
  left=''; KR=''; KS=''; NH=''; ! routing_ || { [ -s "$L/sh" ] || holders_; NH=1; }
  # BL-B2 R6: in GitHub auto, readiness read once (R5, naming the steps .vid/round/ready-due keeps) for rst_, the ready-due lines and the drop
  RDS=''; : > "$L/rds"; manual || { sh "$HERE/plan.sh" ready due --states $(cut -d' ' -f1 "$L/ready-due" 2> /dev/null) > "$L/rds" 2> /dev/null && RDS=1 || : > "$L/rds"; }
  # EC-4.4 (ECOSYSTEM): and a refused step whose stage has an unmet outside: line (ecosystem.sh status prints `unmet`), so the round never ends
  # nothing-left while a step waits on the hub; asked only when STAGES.md holds an outside: line (lib.sh ecout)
  for s in $(plan_steps); do started "$s" && continue; [ -z "$NH" ] || [ "$(awk -F'\t' -v s="$s" '$1 == s { print $2 }' "$L/sh")" != - ] || { left=1; continue; }
    # FP-P3 R7.5: in GitHub auto a step not ready is work left, RM's read or settlement, unless all it lacks is the owner's answer to an
    # own question; the holds below are read only for a ready step
    if [ -z "$left" ] && ! manual; then rst_ "$s"; case $? in 1) left=1; continue ;; 2) continue ;; esac; fi
    if refused "start $s"; then ! ecout || ! sh "$HERE/ecosystem.sh" status "$s" 2> /dev/null | grep -q '^unmet ' || left=1; else left=1; fi; done
  manual || { dsgn_; [ -z "$CHL$ASL" ] || left=1; }
  # FP-P3 R7.5: in GitHub auto, `ready-due <step>` for plan.sh ready due's steps; something new, so /vid run reads the step and runs next
  # after it. A step whose readiness still owes ViD's own work (plan.sh ready prints any line but `waiting …`) is said at every step,
  # so a line not acted on is said again; one waiting on the owner alone, or lacking only a technical design (`open <step>:<k> design …`,
  # dsgn_'s, no work of the step's own), once until what plan.sh ready prints for it changes
  # (.vid/round/ready-due keeps `<step> <the print's cksum>`). A step
  # not listed keeps its line only while still in the plan, not started and not ready (not among those due); once ready, started
  # or gone its line is dropped, so the same print said again later (unread spec after a second change) is said again
  if ! manual; then if [ -n "$RDS" ]; then grep '^ready-due ' "$L/rds" > "$L/rdd" || :; else sh "$HERE/plan.sh" ready due > "$L/rdd" 2> /dev/null || : > "$L/rdd"; fi; : > "$L/rdk"
    while read -r _w _s <&3; do [ "$_w" = ready-due ] || continue; _k="$_s $(rdq_ "$_s" | cksum | tr -d ' ')"; echo "$_k" >> "$L/rdk"
      if rdq_ "$_s" 2> /dev/null | grep -qvE '^(waiting |open [^ ]+:[0-9]+ design( |$))'; then echo "ready-due $_s"; DID=1; else grep -qxF -- "$_k" "$L/ready-due" 2> /dev/null || { echo "ready-due $_s"; DID=1; }; fi; done 3< "$L/rdd"
    plan_steps > "$L/rdp"; { awk 'FILENAME == ARGV[1] { N[$1] = 1; next } !($1 in N)' "$L/rdk" "$L/ready-due" 2> /dev/null | while read -r _s _c; do
        if grep -qxF -- "$_s" "$L/rdp" && ! started "$_s" && ! rdq_ "$_s" > /dev/null 2>&1 < /dev/null; then echo "$_s $_c"; fi; done; cat "$L/rdk"; } | put "$L/ready-due" || exit 1; fi
  # FB-1 B5: in GitHub auto, while .vid/tw/spec-owed holds a folder publish left unfinished (and not refused since), `retry spec-publish
  # <12>` in place of idle and nothing-left, so /vid run goes on to next, which tries it again
  SO=''; if ! manual && [ -s .vid/tw/spec-owed ] && [ "$(skey layout)" = one ]; then SO=$(head -n 1 .vid/tw/spec-owed); X12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' "$LOG" 2>/dev/null); ! refused "spec-publish $X12" || SO=''; fi
  # FB-7 D2: a ticket refused for a file being written, and the gate open now: `retry tickets`, so /vid run goes on to next
  # the owner's pause, GitHub auto: with nothing out the run ends here, whatever else this step printed; with something out it watches on, never nothing-left
  PO=''; if ! manual && grep -q '^run:[[:space:]]*stopped owner asked to pause' .vid/RUN-STATE.md; then if out_; then PO=out; else PO=none; fi; fi
  if [ "$PO" = none ]; then echo 'paused: nothing is out: sort, save, free the lock, and end with no wait'
  elif [ -n "$SO" ]; then echo "retry spec-publish $SO"
  elif ! manual && [ -f "$L/retry-tickets" ] && wr gate > /dev/null 2>&1; then echo 'retry tickets'
  elif [ -z "$PO" ] && [ -z "$(openw_)" ] && [ -z "$left" ] && [ -z "$PS" ] && [ -z "$(wr due 2>/dev/null)" ] && [ ! -s "$L/cleft" ] && [ -z "$(sh "$HERE/grade.sh" out 2>/dev/null)" ] && ! tkleft_; then echo nothing-left; elif [ -z "$DID" ]; then echo idle; fi; }
# 0.26.10.29.2 (R3): the handovers of what is owed are logged before any ticket is written, so their order never matters. GM-4 K1:
# each owed line goes out by tw-hand's own steps, github.sh tw-act (the write, a fix or reached ticket's warnings, the post), under
# the round's lock, after its export, sync and read
# With `stop`, next's first pass in GitHub auto: after each line posted with two or more still to go, GitHub read again, once (a read that fails stops nothing), and with a
# decision free to make (free_), `to decide now: #<n>, <k> tickets still to update`, .vid/round/retry-tickets, and next ends there (DST): the step
# decides and says `retry tickets`. Every such next posted a line first, so it ends; with one line left or none it goes on, and nowsay_ says it at next's end
due_() { _du=${1:-}; ! manual || _du=''; DUE=1; _di=0; : > "$L/dpost"; KR=''; KS=''; wr due > "$L/due" 2> "$L/e" || fail due "$(tail -n 1 "$L/e")"; ! grep -qE '^(withdraw|amend) ' "$L/due" || gh_ tw-handovers > /dev/null 2> "$L/e" || fail handovers "$(tail -n 1 "$L/e")"; while IFS= read -r w <&3; do _di=$((_di + 1)); refused "$w" && continue; pnow_ "the ticket owed: $w"; AOK=''; set -- $w
    case $1 in withdraw|tell|amend|note) act_ "$w" "$1" "$2" ;;   # 0.26.10.29.2 (R11): tell; FP-P3 R3: note
      new) shift; act_ "$w" new "$@" ;; esac
    [ -n "$AOK" ] || continue; echo "$_di" >> "$L/dpost"; [ -n "$_du" ] || continue
    _dk=0; sed "1,${_di}d" "$L/due" > "$L/dl"; while IFS= read -r _dw; do refused "$_dw" || _dk=$((_dk + 1)); done < "$L/dl"; [ "$_dk" -ge 2 ] && rd_ || continue; free_; [ -s "$L/free" ] || continue
    : > "$L/retry-tickets"; echo "$(nowsay_), $_dk tickets still to update"; DST=1; break; done 3< "$L/due"; }
# free_, in $L/free, each ticket whose decision could be made now: an ask no step tried (.vid/round/tried), or a kept re-decide (.vid/decide/waiting), its pull request
# open at that head, the ticket not withdrawn, and no line of the last due still owed it, refused or to come. nowsay_: `to decide now: #<n> …`, when there is one
free_() { : > "$L/free"; _fo=''; [ -z "$DUE" ] || while IFS=$TAB read -r _fk _fx <&4; do [ "$_fk" != open ] || { _fo=1; break; }; done 4< "$L/read"; [ -n "$_fo" ] || return 0   # no program started for a read that has no open pull request
  awk -F'\t' -v LF="$LOG" -v TF="$L/tried" -v WF="$D/waiting" -v DF="$L/due" -v PF="$L/dpost" 'BEGIN { while ((getline l < LF) > 0) if (l ~ /^withdrawn /) { split(l, x, " "); W[x[2]] = 1 } while ((getline l < TF) > 0) T[l] = 1; while ((getline l < WF) > 0) Q[l] = 1; while ((getline l < PF) > 0) P[l + 0] = 1
      while ((getline l < DF) > 0) { i++; split(l, x, " "); if (!(i in P) && x[1] ~ /^(amend|note|tell|withdraw)$/) O[x[2]] = 1 } }
    $1 == "open" && $3 != "-" && !($3 in W) && !($3 in O) && (($7 + 0 > $8 + 0 && !(($2 " " $4) in T)) || (($3 " " $2 " " $4) in Q)) && !s[$3]++ { print $3 }' "$L/read" > "$L/free"; }
nowsay_() { ! manual || return 0; free_; [ ! -s "$L/free" ] || echo "to decide now: $(sed 's/^/#/' "$L/free" | paste -sd ' ' -)"; }
# pubk_: a reached-rows ticket's `published <n>` says what the ticket is, by its line in the log; any other line as it came
pubk_() { while IFS= read -r _pl; do _pk=''; case $_pl in 'published '*) _pk=$(awk -v n="${_pl#published }" '$1 == "published" && $2 == n && $3 == "kind=reached" { s = $4; r = $5 } END { if (s != "") { sub(/^step=/, "", s); sub(/^rows=/, "", r); k = split(r, x, ","); print s ": " k " row" (k == 1 ? "" : "s") } }' "$LOG") ;; esac
    echo "$_pl${_pk:+ — the reached-rows ticket of ${_pk} to run again, as a change reached them; it builds no new step}"; done; }
# act_ <the owed line> <tw-act's arguments>: posted, its lines and a save; a write tw-act refuses (4) the round's refusal, retried on
# change; any other failure the round's error
act_() { _w=$1; shift; KR=''; KS=''; ac=0; gh_ tw-act "$@" > "$L/o" 2> "$L/e" || ac=$?
  case $ac in 0) AOK=1; sed -n -e 's/.*published ticket #\([0-9]*\).*/published \1/p' -e 's/.*amended ticket #\([0-9]*\).*/amended \1/p' -e 's/.*withdrew ticket #\([0-9]*\).*/withdrawn \1/p' -e 's/.*told ticket #\([0-9]*\).*/told \1/p' -e 's/.*noted ticket #\([0-9]*\).*/noted \1/p' "$L/o" | pubk_; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")" ;;
    4) refuse "$_w" "$(tail -n 1 "$L/e")" ;;
    *) fail post "$(tail -n 1 "$L/e")" ;; esac; }
# GM-4 E5: asks_, next's first part: the export, then the owed asks, okays and stage close; 1 when a stage close ended it (next's
# return 0 there). In GitHub manual no export; the owed asks, okays and stage close as in GitHub auto (GM-4 K11), the walk the owner's move
asks_() {
  if ! manual; then
  # 0.26.10.29.5 (DP-1 R2): the export before any owed ask is posted, so a grade asked after a merge reads that merge's decisions
  gh_ spec-export > /dev/null 2> "$L/e" || fail spec-export "$(tail -n 1 "$L/e")"
  # GM-4 K13: with one repository, the export mirrored into the code repository's folder after it (nothing more when published already,
  # one line while the code repository has no main); a refusal is the round's one line, retried on change, never a stop of its tickets
  # keyed on the newest export too, so a new export is tried at once and a refused one waits for a change
  if [ "$(skey layout)" = one ]; then X12=$(awk '$1 == "export" { v = $2 } END { print substr(v, 1, 12) }' "$LOG" 2>/dev/null)
    # FB-1 B5: a failed GitHub call (exit 5) is `failed spec-publish <12>: …`, recorded under no key, so the next call tries it again;
    # FB-2 B1: any GitHub or git network call of spec-publish that fails is exit 5, and only a rule's refusal (exit 1) is keyed
    refused "spec-publish $X12" || { spc=0; gh_ spec-publish > "$L/sp" 2> "$L/e" || spc=$?; grep '^ViD github: replaces files edited in ' "$L/sp" || :   # SPEC-ON-GITHUB R9
      case $spc in 0) ;; 5) echo "failed spec-publish $X12: $(tail -n 1 "$L/e")" ;; *) refuse "spec-publish $X12" "$(tail -n 1 "$L/e")" ;; esac; }; fi; fi   # the second fi: GitHub auto alone (GM-4 E5)
  cl owed > "$L/ow"; while read -r w s x <&3; do [ "$w" = walk ] || pnow_ "asking $w $s"; case $w in stage) cl ask --stage "$s" ;; okay) case $s in rehearsal) cl okay --rehearsal "$x" ;; production) cl okay --production "$x" ;; *) cl okay --stage "$x" ;; esac ;; cs) cl ask --cs "$s" ;; cr) cl ask --cr "$s" ;; cp) cl ask --cp "$s" ;; walk) continue ;;
      close-stage) [ -s ".vid/decide/stage/$s/$(ls ".vid/decide/stage/$s" | grep -E '^[0-9]+$' | sort -n | tail -n 1)/summary.md" ] || continue; cl close-stage --stage "$s"; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; return 1 ;;   # v0.26.10.26.5 (R1): nothing more in this call
      *) cl ask "$s" ;; esac; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; done 3< "$L/ow"; return 0; }
cmd_asks() { renew; own_ -; asks_ || true; }
# PD §2.3: next_ is next's work; at its end the label pass, on a read taken again when the log grew, so a ticket published here is labelled
# call-cost part 8 (§4.4): GitHub auto's round's folder (lib.sh vround), made new at step's start, taken over by the next of the same
# session (else made new) and removed at its end, every exit; the scripts both run keep the sign-in, the addresses and the parts there
pwn_() { grep -cE '^(published|withdrawn) ' "$LOG" 2>/dev/null || :; }
cmd_next() { DST=''; DUE=''; vround use || :; trap 'stopsay $? "${LINENO:-}"; vround end; lock_free "$L/lock"' EXIT; next_; [ -n "$DST" ] || nowsay_; rnr_; routing_ || return 0; [ "$(wc -l < "$LOG" | tr -d ' ')" = "${NL0:-}" ] || read_; lpass_; }
next_() { renew; read_; stray; regsync_; NL0=$(wc -l < "$LOG" | tr -d ' '); ! paused_ || { echo 'stopped: nothing is published'; return 0; }
  asks_ || return 0
  # CALL-COST §5.3 (part 8): the second sync only when due_ logged a publish or a withdrawal since the first; else the first's open tickets stand
  gh_ tw-sync > "$L/o" 2> "$L/e" || fail tw-sync "$(tail -n 1 "$L/e")"; cp "$L/o" "$L/o1" || exit 1; rm -f .vid/round/retry-tickets; P0=$(pwn_); due_ stop; [ -z "$DST" ] || return 0
  if [ "$(pwn_)" != "$P0" ]; then gh_ tw-sync > "$L/o" 2> "$L/e" || fail tw-sync "$(tail -n 1 "$L/e")"; else cp "$L/o1" "$L/o" || exit 1; fi; O=$(sed -n 's/.*open tickets //p' "$L/o" | tr ',' '\n' | notask | grep -c '^[0-9]'); C=$(skey open-tickets); C=${C:-0}
  if routing_; then turn_; return 0; fi   # PD §5: while routing, in turn
  KR=''; KS=''; rdn_; for s in $(plan_steps); do started "$s" && continue; refused "start $s" && continue; [ "$C" = 0 ] || [ "$O" -lt "$C" ] || break
    rhold_ "$s" || continue   # FP-P3 R7.5: readiness first
    # GM-4 K1: the publish through the steps every publish takes (github.sh tw-publish: the admission, the write, its check, the post);
    # held (3) a refusal of its start, as plan.sh start's was; admitted with the write refused (4), due_ writes it again and refuses it
    pnow_ "publishing step $s"; pc=0; gh_ tw-publish "$s" > "$L/o" 2>&1 || pc=$?
    case $pc in 0) sed -n 's/.*published ticket #\([0-9]*\).*/published \1/p' "$L/o"; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; due_; O=$((O + 1)) ;;
      3) grep -v '^ViD github: held — ' "$L/o" > "$L/oh" || true; refuse "start $s" "$(tr '\n' ' ' < "$L/oh" | cut -c1-200)" "$(grep -q 'holds rows outside stages' "$L/oh" && echo stage)" ;;   # low-1 (R3): a stage refusal waits for its stage
      4) due_; O=$((O + 1)) ;;
      *) fail post "$(tail -n 1 "$L/o")" ;; esac; done; }
# PD §5 (PARALLEL-DEVAGENTS): turn_, while routing, next's new steps: the limit as before (open-tickets:, the open tickets $O against $C), only
# the order changes. A step whose lane no DevAgent holds is refused once, `no DevAgent holds lane <l>`, judged again when the plan, the
# handed record or the registry changes (lib.sh rkey). Then one step at a time, for the live DevAgent holding lanes (declared, registered)
# that holds the fewest open tickets (by the label pass's holders, a ticket out of that read by its step's holder; those published here
# counted), ties in the registry's order: its first step in plan order not started and not refused, published as before; a held one
# refused and the next tried; one with none left is passed over, until the limit or none has one. A DevAgent not declared is not served
turn_() { holders_; KR=''; KS=''
  for s in $(plan_steps); do started "$s" && continue; refused "start $s" && continue; [ "$(awk -F'\t' -v s="$s" '$1 == s { print $2 }' "$L/sh")" = - ] || continue
    refuse "start $s" "no DevAgent holds lane $(awk -F'\t' -v s="$s" '$1 == s { print $2 }' "$L/sl")"; done
  awk -F'\t' 'FILENAME == ARGV[1] { if ($2 == "live") V[$1] = 1; next } ($2 in V) && $3 != "-" { print $2 }' "$L/devagents" "$L/da" > "$L/lv"
  sed -n 's/.*open tickets //p' "$L/o" | tr ',' '\n' | notask | grep '^[0-9]' > "$L/on" || :
  awk -F'\t' -v LG="$LOG" 'BEGIN { while ((getline l < LG) > 0) { n = split(l, x, " "); if (x[1] == "published") for (i = 3; i <= n; i++) if (x[i] ~ /^step=/) PS[x[2]] = substr(x[i], 6) } }
    FILENAME == ARGV[1] { if ($2 != "-" && $2 != "=") H[$1] = $2; else if ($2 == "=" && $3 != "-" && $3 !~ /,/) H[$1] = $3; next } FILENAME == ARGV[2] { SH[$1] = $2; next } FILENAME == ARGV[3] { C[$1] = 0; O[++k] = $1; next }
    { t = ($1 in H) ? H[$1] : SH[PS[$1]]; if (t in C) C[t]++ } END { for (i = 1; i <= k; i++) print O[i] "\t" C[O[i]] }' "$L/hn" "$L/sh" "$L/lv" "$L/on" > "$L/cnt"
  rdn_; : > "$L/ex"; while [ "$C" = 0 ] || [ "$O" -lt "$C" ]; do
    t=$(awk -F'\t' 'FILENAME == ARGV[1] { X[$1] = 1; next } !($1 in X) && (b == "" || $2 + 0 < m) { b = $1; m = $2 + 0 } END { print b }' "$L/ex" "$L/cnt"); [ -n "$t" ] || break; got=''
    for s in $(t="$t" awk -F'\t' 'BEGIN { t = ENVIRON["t"] } $2 == t { print $1 }' "$L/sh"); do started "$s" && continue; refused "start $s" && continue
      rhold_ "$s" || continue   # FP-P3 R7.5: readiness first
      pnow_ "publishing step $s"; pc=0; gh_ tw-publish "$s" > "$L/o" 2>&1 || pc=$?
      case $pc in 0) sed -n 's/.*published ticket #\([0-9]*\).*/published \1/p' "$L/o"; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; due_; O=$((O + 1)); got=1; break ;;
        3) grep -v '^ViD github: held — ' "$L/o" > "$L/oh" || true; refuse "start $s" "$(tr '\n' ' ' < "$L/oh" | cut -c1-200)" "$(grep -q 'holds rows outside stages' "$L/oh" && echo stage)" ;;
        4) due_; O=$((O + 1)); got=1; break ;;
        *) fail post "$(tail -n 1 "$L/o")" ;; esac; done
    if [ -n "$got" ]; then t="$t" awk -F'\t' -v OFS='\t' 'BEGIN { t = ENVIRON["t"] } $1 == t { $2 = $2 + 1 } { print }' "$L/cnt" > "$L/cn2" && mv "$L/cn2" "$L/cnt"; else echo "$t" >> "$L/ex"; fi; done; bofr_; }
# PD-22: bofr_, at turn_'s end, `beside-offer <N+1> beside <N>: …`, one line, for the owner: a DevAgent live and holding lanes has no open issue, nothing
# went out for it, and a step of its lanes in the next stage builds on nothing unfinished (plan.sh ahead). None at the open-ticket limit, before the
# test site has passed once, with a hold after the stage, once stage N has its candidate or the owner's word is on record for it; nor for a DevAgent a
# step of the stage in work is about to go to (its readiness is ViD's or the dev side's to settle, rst_). Said until asked: once ViD's own
# question for the stage is on record (queue.sh ask own … --for beside:<N>), no more
bofr_() { awk -F'\t' 'FILENAME == ARGV[1] { H[$2] = 1; if ($2 == "=") { n = split($3, a, ","); for (i = 1; i <= n; i++) H[a[i]] = 1 } next } $2 + 0 == 0 && !($1 in H) { print $1 }' "$L/hn" "$L/cnt" > "$L/idl"
  [ -s "$L/idl" ] && [ -f STAGES.md ] && { [ "$C" = 0 ] || [ "$O" -lt "$C" ]; } || return 0
  _bn=$(sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' .vid/RUN-STATE.md | head -n 1); [ -n "$_bn" ] && ! grep -qE "^(held-after:.*|beside: $_bn)\$" .vid/RUN-STATE.md || return 0
  ! grep -q "^candidate $_bn " .vid/tw/handed && grep -q -e '^staged ' -e '^setup-hold off ' .vid/tw/handed || return 0
  ! cut -f5 "$D/queue/own" 2>/dev/null | grep -qx "beside:$_bn" && ! cut -f2,3 "$D/queue/answers" 2>/dev/null | grep -qxE "control:beside.(on|off) $_bn" || return 0
  sh "$HERE/plan.sh" ahead > "$L/ah" 2>/dev/null && grep -q '^ahead' "$L/ah" || return 0
  keys; : > "$L/ibz"; for s in $(sed -n "s/^now$TAB//p" "$L/ah"); do grep -qxF "start $s $KY" "$D/refused" 2>/dev/null || continue; _br=0; rst_ "$s" || _br=$?
    [ "$_br" = 2 ] || awk -F'\t' -v s="$s" '$1 == s { print $2 }' "$L/sh" >> "$L/ibz"; done
  awk -F'\t' -v n="$_bn" 'FILENAME == ARGV[1] { Z[$1] = 1; next } FILENAME == ARGV[2] { if (!($1 in Z)) I[$1] = 1; next } FILENAME == ARGV[3] { N[$2] = $1; next } FILENAME == ARGV[4] { SH[$1] = $2; next }
    $1 == "ahead" && (SH[$2] in I) { o = o (o == "" ? "" : " | ") $2 " " $3 ", lane " $4 ", " N[SH[$2]] " free · " ($5 == "-" ? "shares no part with the steps in work" : "shares " $5) ($6 == "-" ? "" : " · built against a stand-in for " $6) }
    END { if (o != "") print "beside-offer " n + 1 " beside " n ": " o " · if stage " n " finds something in a part it uses, that part is done again" }' "$L/ibz" "$L/idl" "$L/da" "$L/sh" "$L/ah"; }
# FB-3 A4: outs --ticket <n> --at <commit> | --rows "<ids>": the record (decide.sh outside), a ticket's merge lines as an acceptance writes
# them; OD, something was recorded. outf: then the queue and the records saved, once, and (FB-3 E2) the engines asked when none is named
# PH-9: outopen_ <n> <commit>: 0 when the commit holds the work of every pull request naming the ticket or a sub-issue of it (other_'s match): each
# open one's head, each merged one's merge commit, from the read and, in GitHub manual, unit-merges; none naming it is so only from a read whose
# pull requests, and sub-issues under it, were read. Else 1, and why in OPW. A commit .vid/code lacks is not held
outopen_() { OPW=''; awk -F'\t' -v OFS='\t' -v n="$1" -v MA="$(man_)" -v U="$D/unit-merges" 'BEGIN { S[n] = 1 } NR == FNR { if ($1 == "sub" && $2 == n) S[$4] = 1; next }
      $1 == "unread" && ($2 == "round" || ($2 == "sub" && ($3 in S))) { print "unread", "-", "-" } $1 == "open" && ($3 in S) { print "open", $2, $4 } $1 == "merged" && ($3 in S) { print "merged", $2, $5; G[$2] = 1 }
      END { if (MA) while ((getline l < U) > 0) { split(l, x, "\t"); if ((x[2] in S) && !(x[1] in G)) print "merged", x[1], x[4] } }' "$L/read" "$L/read" > "$L/opw" || OPW=unread
  [ -z "$OPW" ] && ! grep -q '^unread' "$L/opw" || { OPW='its pull requests could not be read from GitHub now: accept again at the next step'; return 1; }
  while IFS=$TAB read -r _ok _op _ox <&6; do ! git --git-dir=.vid/code merge-base --is-ancestor "$_ox" "$2" 2>/dev/null || continue
    if [ "$_ok" = open ]; then OPW="its pull request #$_op is open and $(printf %.12s "$2") does not hold its work: merge it, then accept at its merge; or close it, if the work came another way"
    else OPW="$(printf %.12s "$2") does not hold its pull request #$_op, merged at $(printf %.12s "$_ox"): accept at that commit or a later one"; fi; return 1; done 6< "$L/opw"; return 0; }
# PH-8: .vid/decide/outside, `<n> accepted`, one ticket accepted outside ViD a line, written by outs, or once from an earlier ViD's accepted-outside event.
# oaclose_, in GitHub auto, at outf's end and in each step, acts on each still `accepted`: its issue not open in the read, or its comment there
# already (the mark that outlives a lost folder: an open one was reopened, and stays open): `<n> closed`, nothing done; its recorded commit
# without its work (outopen_): `<n> left`, said once; else the issue closed, then the comment, then `<n> closed`. A close GitHub refuses is
# said on stderr, goes last and is tried at the next step, with no comment. At most OAM closes a call, and none after one refused: a close and
# its comment are about 3 s together, and a project updated may hold many; the others wait for the next steps. OAC: a line changed. Nothing
# on a read that failed
OAM=5
OASAY='vid: accepted — the owner accepted this ticket outside ViD, at '
oaset_() { { awk -v n="$1" '$1 != n' "$D/outside" 2>/dev/null; echo "$1 $2"; } > "$L/oa" && put "$D/outside" < "$L/oa" || exit 1; }
OAC=''; oaclose_() { OAC=''; ! manual || return 0
  awk -v F="$D/outside" 'BEGIN { while ((getline l < F) > 0) { split(l, x, " "); H[x[1]] = 1 } } $1 == "accepted-outside" && $2 ~ /^ticket=[0-9]+$/ { n = substr($2, 8); if (!(n in H)) { H[n] = 1; print n } }' .vid/metrics-events > "$L/oe" 2>/dev/null || :
  for _on in $(cat "$L/oe"); do oaset_ "$_on" accepted; OAC=1; done
  grep -q ' accepted$' "$D/outside" 2>/dev/null && [ -f "$L/read" ] && ! grep -q '^unread	round	' "$L/read" || return 0; _oq=0
  for _on in $(awk '$2 == "accepted" { print $1 }' "$D/outside"); do _oc=$(accepted "$_on"); [ -n "$_oc" ] || continue
    if awk -F'\t' -v n="$_on" -v k="$OASAY" '$1 == "issue" && $2 == n { f = !index("\001" $4, "\001" k) } END { exit !f }' "$L/read"; then
      if ! outopen_ "$_on" "$_oc"; then echo "#$_on stays open: $OPW"; oaset_ "$_on" left; OAC=1; DID=1; continue; fi
      [ "$_oq" -lt "$OAM" ] || continue; _oq=$((_oq + 1))
      gh_ close "$_on" > /dev/null 2> "$L/e" || { _oq=$OAM; oaset_ "$_on" accepted; echo "ViD round: #$_on, accepted outside ViD, could not be closed on GitHub, and is tried again at the next step: $(tail -n 1 "$L/e")" >&2; continue; }
      printf '%s%s. Nothing more is asked of it.\n' "$OASAY" "$(printf %.12s "$_oc")" > "$L/oc"; gh_ comment "$_on" --body-file "$L/oc" > /dev/null 2>&1 || :; fi
    oaset_ "$_on" closed; OAC=1; done; }
# outs <decide.sh outside's words>: an acceptance outside ViD. A ticket on record already (M, its accepted commit) keeps its own: decide.sh
# records only its rows with no acceptance, or refuses, and no merge line and no closing of its issue follow
OD=''; NT=''; M=''; outs() { r=0; dec outside "$@" --words "$OW" > "$L/o" 2> "$L/e" || r=$?; case $r in 0) ;; 1) grep -q '^ViD decide: refused — ' "$L/e" || fail outside "$(tail -n 1 "$L/e")"; echo "refused ${n:+#$n }$(sed -n 's/^ViD decide: refused — //p' "$L/e" | head -n 1)"; return 0 ;; *) fail outside "$(tail -n 1 "$L/e")" ;; esac
  cat "$L/o"; OD=1; if [ -n "$n" ] && [ -z "$M" ]; then printf 'step-%s-%s\t%s\t%s\t%s\n' "$n" "$h" "$n" "$C" "$C" >> "$D/merges"; echo "step-$n-$h" >> "$D/merged-prs"; oaset_ "$n" accepted; echo "accepted #$n $h, outside ViD, by the owner's words${NT:+, $NT}"; fi; }
outf() { [ -n "$OD" ] || return 0
  dec queue > /dev/null 2>&1; sh "$HERE/queue.sh" sync > /dev/null 2> "$L/e" || fail queue "$(tail -n 1 "$L/e")"; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; DID=1; ! engnone || echo "$ENGASK"
  [ -n "$RS" ] || oaclose_; [ -z "$OAC" ] || gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; }
# GM-4 E13: accept <ticket> [<commit>], the one entry of every decision in GitHub manual; in GitHub auto a pull request's head
NOONE='not one commit of the code repository begins so: nothing is decided; a fuller commit is asked'
# mpost <ticket> <text> [<pull request>]: on the ticket, or on that pull request
mpost() { printf '%s\n' "$2" > "$L/mp" || exit 1; if [ "${3:--}" = - ]; then gh_ comment "$1" --body-file "$L/mp" > /dev/null 2> "$L/e"; else gh_ decide-post "$3" "$L/mp" > /dev/null 2> "$L/e"; fi || fail post "$(tail -n 1 "$L/e")"; }
acuse() { echo 'usage: sh checks/round.sh accept <ticket> [<commit>] | accept <ticket> <commit> --outside "<words>" | accept --rows "<ids>" --outside "<words>" | accept --tickets "<n>[@<commit>] …" --outside "<words>"' >&2; exit 2; }
# outfp: main's first-parent line, the newest first, in $L/fp. outp <n>: ticket n is published and not withdrawn
outfp() { git --git-dir=.vid/code rev-list --first-parent refs/heads/main > "$L/fp" 2>/dev/null || : > "$L/fp"; }
outp() { awk -v n="$1" '$1 == "published" && $2 == n { p = 1 } $1 == "withdrawn" && $2 == n { p = 0 } END { exit !p }' "$LOG" 2>/dev/null; }
cmd_accept() { OS=''; OW=''; RS=''; RW=''; TS=''; TL=''; n=''; c=''; k=0; while [ $# -gt 0 ]; do case $1 in --outside) [ $# -ge 2 ] || acuse; OS=1; OW=$2; shift 2 ;; --rows) [ $# -ge 2 ] || acuse; RS=1; RW=$2; shift 2 ;; --tickets) [ $# -ge 2 ] || acuse; TS=1; TL=$2; shift 2 ;; -*) acuse ;; *) k=$((k + 1)); case $k in 1) n=${1#\#} ;; 2) c=$1 ;; *) acuse ;; esac; shift ;; esac; done
  # FB-3 A4: rows in no published ticket, accepted outside ViD: the owner's words alone, no commit
  if [ -n "$RS" ]; then [ -n "$OS" ] && [ "$k$TS" = 0 ] || acuse; renew; outs --rows "$RW"; outf; return 0; fi
  # FB-3 E1: several tickets accepted outside ViD, each at its commit of main, in one read and one save
  if [ -n "$TS" ]; then [ -n "$OS" ] && [ "$k" = 0 ] || acuse; printf '%s\n' "$TL" | tr ' \t,' '\n\n\n' | sed 's/^#//' | grep . > "$L/tl" || acuse
    ! grep -vqE '^[0-9]+(@[0-9a-f]{7,40})?$' "$L/tl" || acuse; renew; own_ - $(sed 's/@.*//' "$L/tl"); fetch_; if manual; then prasks_; umerged_; fi; outfp; : > "$L/td"
    while IFS= read -r x <&4; do n=${x%%@*}; c=''; case $x in *@*) c=${x#*@} ;; *) if outp "$n" && [ -z "$(accepted "$n")" ]; then gh_ ticket-decided "$n" > "$L/o" 2> "$L/e" || fail ticket-decided "$(tail -n 1 "$L/e")"; c=$(cut -f2 "$L/o"); [ "$c" != - ] || c=''; fi ;; esac; printf '%s\t%s\n' "$n" "$c" >> "$L/td"; done 4< "$L/tl"
    while IFS=$TAB read -r n c <&4; do outp "$n" || { echo "refused #$n no published ticket that is not withdrawn"; continue; }
      M=$(accepted "$n"); NT=''; C=''; [ -z "$c" ] || C=$(git --git-dir=.vid/code rev-parse -q --verify "$c^{commit}" 2>/dev/null || echo "$c")
      if [ -z "$C" ] || ! grep -qxF -e "$C" "$L/fp"; then NT="at main's newest commit ($([ -n "$C" ] && echo "$(printf %.12s "$C") is not on main" || echo 'no commit was named'))"; C=$(head -n 1 "$L/fp"); fi
      [ -n "$C" ] || { echo "refused #$n main holds no commit"; continue; }
      [ -n "$M" ] || outopen_ "$n" "$C" || { echo "refused #$n $OPW"; continue; }
      h=$(printf %.12s "$C"); if [ -n "$NT" ]; then outs --ticket "$n" --at "$C" --note "$NT"; else outs --ticket "$n" --at "$C"; fi; done 4< "$L/td"
    outf; return 0; fi
  case $n in ''|*[!0-9]*) acuse ;; esac; [ -z "$OS" ] || [ -n "$c" ] || acuse
  renew; own_ - "$n"; fetch_; qscan_   # call-cost part 8 (§8.1): the call's read, its ticket and pull requests read again (own_)
  if manual; then prasks_; umerged_; fi   # GM-4 E4: the units merged since the last step, so the Decisions-section gate reads them; FB-5 B1.4: and the asks on its own pull requests
  outp "$n" || { echo "refused #$n no published ticket that is not withdrawn"; return 0; }
  # FB-3 A4: the ticket accepted outside ViD, at a commit of main, by the owner's words, in both modes; nothing is posted
  if [ -n "$OS" ]; then outfp
    M=$(accepted "$n"); C=$(git --git-dir=.vid/code rev-parse -q --verify "$c^{commit}" 2>/dev/null || echo "$c"); h=$(printf %.12s "$C"); grep -qxF -e "$C" "$L/fp" || { echo "refused #$n $h is not on main"; return 0; }
    [ -n "$M" ] || outopen_ "$n" "$C" || { echo "refused #$n $OPW"; return 0; }
    outs --ticket "$n" --at "$C"; outf; return 0; fi
  if ! manual; then   # GitHub auto: the open pull request naming the ticket, at its head, as step decides it
    awk -F'\t' -v n="$n" '$1 == "open" && $3 == n { print $2 "\t" $4 "\t" (($7 + 0 > $8 + 0) ? "ask" : "re"); exit }' "$L/read" > "$L/ap"; [ -s "$L/ap" ] || { echo "refused #$n no open pull request names it"; return 0; }
    IFS=$TAB read -r p H am < "$L/ap"; [ -z "$c" ] || case $H in "$c"*) ;; *) echo "refused #$n $c is not the head of pull request $p, $(printf %s "$H" | cut -c1-12)"; return 0 ;; esac
    ACP=1; : > "$L/hd"; updue_; ! updof_ "$n" || { waitsay_ "$n"; return 0; }
    # an unanswered ask at the head is always answered; else the decision is posted only when it changed
    ask "$n" "$p" "$H" "$am"; [ -n "$DID$MV" ] || { h=$(printf %s "$H" | cut -c1-12); echo "decided $p $h $(sed -n 2p "$D/posted-pr-$p-$h")"; weak_ "$D/posted-pr-$p-$h" "$p" "$h"; }; return 0; fi
  G() { git --git-dir=.vid/code "$@"; }; G rev-list --first-parent refs/heads/main > "$L/fp" 2>/dev/null || : > "$L/fp"
  # FB-5 B1.4: a head accepted on its pull request and merged since is on record first
  x=own; [ -z "$c" ] || x=$(awk -F'\t' -v n="$n" -v c="$c" '$2 == n && index($3, c) == 1 { print "own"; exit }' "$D/pr-asks"); UQ=1; prec_ "$n" "$x" || fail merged "$PE"; UQ=''
  ta_; AQ=$(awk -F'\t' -v n="$n" '$1 == n && $3 == "-" { print $2 }' "$L/ta")   # the ticket's unanswered ask, when it has one
  # the ask by the characters the call's lines show it by is that ask, its full commit, even one .vid/code lacks; or an ask's that stands in pr-asks
  if [ -n "$c" ]; then x=$(awk -F'\t' -v n="$n" -v c="$c" '$1 == n && index($2, c) == 1 { print $2; exit }' "$L/ta"); [ -n "$x" ] || x=$(awk -F'\t' -v n="$n" -v c="$c" '$2 == n && index($3, c) == 1 { print $3; exit }' "$D/pr-asks"); c=${x:-$c}; fi
  # an accepted ticket: each unanswered ask answered at the commit asked, where it was asked, nothing decided again; with no ask, nothing posted
  M=$(accepted "$n"); if [ -n "$M" ]; then m12=$(printf %s "$M" | cut -c1-12); awk -F'\t' -v n="$n" '$1 == n' "$L/ta" > "$L/tb"
    while IFS=$TAB read -r _n C p <&9; do mpost "$n" "$(printf 'vid: decision %s\nticket: accepted at %s; its close runs there' "$C" "$m12")" "$p"; : > "$D/posted-step-$n-$(printf %s "$C" | cut -c1-12)"; [ "$p" = - ] || pans_ "$p"; done 9< "$L/tb"; prune_
    if [ -n "$DID" ]; then sh "$HERE/queue.sh" sync > /dev/null 2> "$L/e" || fail queue "$(tail -n 1 "$L/e")"; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; fi
    echo "accepted #$n at $m12; its close runs there"; return 0; fi
  x=$(awk -F'\t' -v n="$n" -v c="$c" 'c != "" && $1 == n && (index($2, c) == 1 || index(c, $2) == 1) { print $2; exit }' "$L/tu"); [ -z "$x" ] || { und_ "$n" "$x" "$NOONE"; return 0; }
  # a ticket accepted already (decide.sh's one test, as step lists it), at a commit of main's first-parent line: its acceptance on
  # record there, no words, no row moved; its merge lines as an outside acceptance writes them; nothing posted but each unanswered ask's
  # answer. Any other is decided as today
  if [ -n "$c" ]; then C=$(G rev-parse -q --verify "$c^{commit}" 2>/dev/null || true)
    if [ -n "$C" ] && grep -qxF -e "$C" "$L/fp" && dec outside --ticket "$n" --already --test > /dev/null 2>&1; then h=$(printf %.12s "$C")
      dec outside --ticket "$n" --at "$C" --already > "$L/o" 2> "$L/e" || fail outside "$(tail -n 1 "$L/e")"
      printf 'step-%s-%s\t%s\t%s\t%s\n' "$n" "$h" "$n" "$C" "$C" >> "$D/merges"; echo "step-$n-$h" >> "$D/merged-prs"
      # the team's unanswered asks of it answered at once, as an accepted ticket's are: at the commit asked, where asked
      awk -F'\t' -v n="$n" '$1 == n' "$L/ta" > "$L/tb"; while IFS=$TAB read -r _n _c _p <&9; do mpost "$n" "$(printf 'vid: decision %s\nticket: accepted at %s; its close runs there' "$_c" "$h")" "$_p"; : > "$D/posted-step-$n-$(printf %.12s "$_c")"; [ "$_p" = - ] || pans_ "$_p"; done 9< "$L/tb"; prune_
      dec queue > /dev/null 2>&1; sh "$HERE/queue.sh" sync > /dev/null 2> "$L/e" || fail queue "$(tail -n 1 "$L/e")"; gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"
      echo "accepted #$n $h, every row accepted already"; DID=1; return 0; fi; fi
  PA=''; [ -z "$c" ] || PA=$(pra_ "$n" "$c")   # FB-5 B1.4: the pull request the named head's ask stands on
  # a ticket closed on GitHub before its acceptance, not as completed (FB-6 A1: one so closed has its issue line): K1's two commands (E6), and FB-3 E1's third
  if [ -z "$PA" ] && awk -F'\t' -v n="$n" '$1 == "unread" && $2 == "closed" && $3 == n { f = 1 } END { exit !f }' "$L/read"; then echo "refused #$n its issue could not be read: try again"; return 0; fi
  [ -n "$PA" ] || awk -F'\t' -v n="$n" '$1 == "issue" && $2 == n { f = 1 } END { exit !f }' "$L/read" || { echo "refused #$n closed on GitHub before its acceptance: /vid:vid-tickets reopen #$n \"<your words>\" reopens it, /vid:vid-tickets withdraw #$n \"<your words>\" withdraws it, /vid:vid-accept-step $n <commit> accepted \"<your words>\" records it as accepted outside ViD"; return 0; }
  # E13: with no commit, the newest commit of main's first-parent line at which a result report holds a case of one of the ticket's
  # rows (FB-3 A1.3, results.sh at), an unanswered ask or not; the
  # round's own decide lines name their commit
  if [ -z "$c" ]; then c=$(sh "$HERE/results.sh" at "$n" 2> "$L/e") || fail results "$(tail -n 1 "$L/e")"
    [ -n "$c" ] || { echo "refused #$n no results on main; accepted outside ViD: /vid:vid-accept-step $n <commit> accepted \"<your words>\""; sh "$HERE/results.sh" skipped --ticket "$n"; return 0; }; fi
  C=$(G rev-parse -q --verify "$c^{commit}" 2>/dev/null || true); [ -n "$C" ] || C=$c; h=$(printf %s "$C" | cut -c1-12)
  # E1: a commit off main's first-parent line moves no row
  # answered only to the ticket's unanswered ask at it; a direct call names it and posts nothing
  # FB-5 B1.4: but a head asked on its own pull request, that pull request's head now, or the one merged
  if [ -n "$PA" ]; then x=$({ awk -F'\t' -v p="$PA" '$1 == p { print $4 }' "$L/pa"; awk -F'\t' -v p="$PA" '$1 == p { print $3 }' "$D/unit-merges"; } | tail -n 1); [ "$x" = "$C" ] || { und_ "$n" "$C" "asked on pull request #$PA at an older head: its head is $(printf %.12s "$x")"; return 0; }
    ! awk -F'\t' -v p="$PA" '$1 == p { f = 1 } END { exit !f }' "$L/pa" || ! moved_ "$PA" "$C" || { echo "not decided: pull request #$PA has a newer head than $h"; return 0; }
  elif ! grep -qx "$C" "$L/fp"; then [ "$C" = "$AQ" ] || { echo "refused #$n $h is not on main"; return 0; }
    mpost "$n" "$(printf 'vid: decision %s\nticket: not yet\nnot on main — %s\n' "$C" "$C"; ! gclosed "$n" || echo "$CLOSEDL")"; : > "$D/posted-step-$n-$h"
    echo "decided #$n $h ticket: not yet — not on main"; DID=1; return 0; fi
  sh "$HERE/results.sh" at "$n" "$C" > "$L/at" 2> "$L/e" || fail results "$(tail -n 1 "$L/e")"
  # FB-6 A2.2: no results there: the ticket's unanswered ask is answered, once, with what is missing; a direct call and a pull request's ask post nothing
  if [ ! -s "$L/at" ]; then mw=$(sh "$HERE/results.sh" missing --ticket "$n" --at "$C" 2> "$L/e") || fail results "$(tail -n 1 "$L/e")"; sh "$HERE/results.sh" skipped --ticket "$n" --at "$C" > "$L/sk"
    if [ -z "$PA" ] && [ "$C" = "$AQ" ]; then { printf 'vid: decision %s\nticket: not yet\nno results at this commit — %s\n' "$C" "$mw"; [ -n "$(skey team-rules)" ] || cat "$L/sk"; ! gclosed "$n" || echo "$CLOSEDL"; } > "$L/mt"
      mpost "$n" "$(cat "$L/mt")"; : > "$D/posted-step-$n-$h"; echo "decided #$n $h ticket: not yet — no results"; DID=1
    elif [ -n "$PA" ]; then echo "refused #$n no results at $h, the head of pull request #$PA"; else echo "refused #$n no results at $h; accepted outside ViD: /vid:vid-accept-step $n $h accepted \"<your words>\""; fi
    echo "missing #$n $h — $mw"; cat "$L/sk"; return 0; fi
  sh "$HERE/results.sh" read --ticket "$n" --at "$C" > /dev/null 2> "$L/e" || fail results "$(tail -n 1 "$L/e")"
  # FB-3 A1.3: a decision that would be accepted but for ViD's own review: nothing decided, nothing posted, the ask still owed
  askr_; dec decide --ticket "$n" --at "$C" --dry > "$L/dry" 2> "$L/e" || fail decide "$(why_)"; ! grep -qx review "$L/dry" || { echo "review #$n $h"; return 0; }
  S0=$(grep -c . "$D/stops" 2>/dev/null || true); dec decide --ticket "$n" --at "$C" > /dev/null 2> "$L/e" || fail decide "$(why_)"; unr_; dec queue > /dev/null 2>&1
  gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"; if [ -n "$PA" ]; then AP=''; ! grep -qxF "$n$TAB$C$TAB$PA" "$L/ta" || AP=1; else AP=''; [ "$C" != "$AQ" ] || AP=1; fi; [ -z "$AP" ] || rm -f "$D/posted-step-$n-$h"   # an ask always gets its answer
  b=''; [ ! -f "$D/posted-step-$n-$h" ] || b=$(cksum < "$D/posted-step-$n-$h")
  dec decide --ticket "$n" --at "$C" --post > /dev/null 2> "$L/e" || fail post "$(why_)"
  # FB-5 B1.4: the ticket's own ask at the same head has its answer there
  if [ -n "$PA" ]; then pans_ "$PA"; [ "$C" != "$AQ" ] || { AP=1; { cat "$D/posted-step-$n-$h"; [ "$(sed -n 2p "$D/posted-step-$n-$h")" != 'ticket: not yet' ] || ! gclosed "$n" || echo "$CLOSEDL"; } > "$L/mt"; gh_ comment "$n" --body-file "$L/mt" > /dev/null 2> "$L/e" || fail post "$(tail -n 1 "$L/e")"; }; fi
  [ "$(cat "$D/review/none-step-$n" 2>/dev/null)" != "$C" ] || rm -f "$D/review/none-step-$n"   # the review that found no pull request is answered: the next ask looks again
  a=$(cksum < "$D/posted-step-$n-$h"); TL=$(sed -n 2p "$D/posted-step-$n-$h")
  if [ "$TL" = 'ticket: accepted' ] && [ -z "$PA" ]; then dec merged --ticket "$n" > "$L/o" 2>&1 || fail merged "$(tail -n 1 "$L/o")"   # E4: the acceptance is its merge
    printf 'step-%s-%s\t%s\t%s\t%s\n' "$n" "$h" "$n" "$C" "$C" >> "$D/merges"; echo "step-$n-$h" >> "$D/merged-prs"; fi
  # FB-5 B1.4: merged already, its acceptance on record at its merge in this act
  : > "$L/rec"; if [ "$TL" = 'ticket: accepted' ] && [ -n "$PA" ]; then prec_ "$n" own > "$L/rec" || fail merged "$PE"; fi
  tkclose_
  sh "$HERE/queue.sh" sync > /dev/null 2> "$L/e" || fail queue "$(tail -n 1 "$L/e")"   # K6: a held row a Q line
  gh_ state-save > /dev/null 2> "$L/e" || fail state-save "$(tail -n 1 "$L/e")"
  if [ "$a" != "$b" ] || [ -n "$AP" ]; then echo "decided #$n $h $TL"; weak_ "$D/posted-step-$n-$h" "#$n" "$h"; told_ "#$n" "$h" "step-$n"; stop_ "$S0" "#$n" "$h"; fi
  if [ "$TL" = 'ticket: accepted' ]; then if [ -z "$PA" ]; then echo "accepted #$n $h"; else cat "$L/rec"; fi; fi; lacks_ "$n" "$C"; DID=1; }
CMD=${1:-}
cmd_read() { [ $# -eq 0 ] || { echo 'usage: sh checks/round.sh read' >&2; exit 2; }; prog on 'Reading GitHub'; rd_ || { rneed 'a look at the chat: GitHub could not be read'; sed 's/^/    /' "$L/e" >&2; echo 'ViD round: the read failed (the lines above) — .vid/round/read is as it was' >&2; STS_=1; exit 1; }; hub_; GMR=''; ! manual || { GMR=1; wsay_; bsync_; tell_; }; folder_; [ -z "$GMR" ] || [ -n "${VID_CALLER:-}${VID_READ_TICKETS:-}" ] || { look_; chr_; }; prog on 'Working out what changed'; }   # SPEC-ON-GITHUB part 2: not in a read beneath another script, whose output nobody sees
case $CMD in wait) cmd_wait ;; step) cmd_step; _rc=$?; ownend_; exit "$_rc" ;; next) cmd_next ;; asks) cmd_asks; _rc=$?; ownend_; exit "$_rc" ;; accept) shift; cmd_accept "$@"; _rc=$?; ownend_; exit "$_rc" ;; read) shift; cmd_read "$@" ;; *) echo 'usage: sh checks/round.sh wait|step|next|asks|accept <ticket> [<commit>]|accept <ticket> <commit> --outside "<words>"|accept --rows "<ids>" --outside "<words>"|accept --tickets "<n>[@<commit>] …" --outside "<words>"|read' >&2; exit 2 ;; esac
