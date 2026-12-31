#!/bin/sh
# Purpose: ViD's one voice to the owner in ticket mode (v0.26.10.25.3, R1–R7). It keeps what waits on the owner as RUN-STATE's
# `Q<n>` lines, the form observe.sh reads, from ViD's records alone: held rows, the dev side's questions, a ticket's findings, a close
# that could not finish. It reads no code. Run at the top of ViD's repository.
#   sync                 the open-questions section and its `questions:` key, from the records; prints `question <n> <k>` for a
#                        dev-side question with no answer and no line, `finding <ticket> <severity> <words>` once each, `unreleased <row>`;
#                        v0.26.10.26.3 (R3): `regression <step>/<ask> <n>` once for each close whose numbers give regressions introduced above 0
#                        0.26.11.1.3 (R4): the section is the queue's alone: its own Q lines and the session's planning Q lines are kept,
#                        a <!-- … --> comment too, and any other line is dropped, each named on standard error
#                        FP-P4 §12: a held row's Q line that needs no answer is closed (`queue-closed`), its words kept until
#                        `sync --say` prints them once; an open pull request whose head waits on its decision keeps its lines
#                        An open question of PRD.md that a planned row waits on (`owed: owner-decision — OQ-<n> pending`) and no asked draft answers:
#                        `waiting-question OQ-<n> <rows,> — <its words>`, at each sync till one does: ViD makes that draft at once (the vid-answer skill)
#                        A planned row that still waits on a question PRD.md holds RESOLVED: `answered-question OQ-<n> <rows,> — <the answer's id and the
#                        question>`, at each sync till a draft that repairs the row is asked
#   turn                 (round.sh wait; the list first made again when an answer is newer than it) one question at a time, GitHub auto: the one that is out, named once more, or, with none out, the next of those that wait;
#                        then `wait their turn (<k>): Q<n> …`; nothing when none is to be said
#   said Q<n> …|all      these were said, so no wait names them again: the one that is out, once ViD's text has said it (vid-run runs it before the wait), or
#                        with it two about one thing, or every one, at the owner's word
#   waiting              those lines alone, and the `dispute` lines (below), read only (next.sh triggers, in GitHub manual)
#   recommend Q<n> <letter> "<why>" [--fault criterion|product]   the session's own recommendation for a held row, and what its reading of the criterion finds at fault
#   ask <n>:<k> <file> | sent-back <n>:<k> "<why>"   (the testing strategy, part O) a disputed criterion, `Question: criterion — …`, which sync prints as
#                                              `dispute <n> <k> — <its line>` till ViD has read it: with a proof the owner's item, by ViD's reading in the file
#                                              (cmd_dispute); without one sent back, its why posted, closed. answer loosen|stands "<words>", the owner's alone;
#                                              the draft of those words, made --for it, lands by `draft:<n> --by RM yes "question:<n>:<k>"` as dcrit allows
#   graded <ticket> <evidence file>            (decide.sh) the grade's own lines that dispute a criterion, recorded the same way
#   ask <n>:<k>                                a dev-side question only the owner can answer becomes a `Q<n>` line; v0.26.10.26.7 (R8): and
#                                              one `RM: this question waits on the owner (Q<n>)…` comment on <n>, the question's text never quoted,
#                                              posted by the next `sync` while the question is still open, never once it is answered
#   ask draft <n>                              (v0.26.10.25.5) a counted change, drafted by checks/land.sh draft, asked once: yes lands it
#                                              (checks/land.sh <n>), no declines it; a held row's amend (a task's line: a `task:` line) and a finding's fix or row print a
#                                              `door:` line, for /vid fix's ticket-mode branch to draft
#   ask decision "<question>" --for <D-a>[,<D-b>] --review <file> [--plan <block>] [--ends <ids>] [--at own:<id>]   (ADR-1b) a correction of
#                                              the architecture drafted in the working tree, for decisions a merge or a deploy brought, made one question
#                                              that stops no work (architecture.sh ask): its tests counted and named, the tree put back, then its line
#                                              in .vid/decide/queue/own, `… nothing <question> decision:<form>:<ids>`; `asked Q<n> own <id>[ form <n>]`.
#                                              --at: the same question in new words. answer Q<n> [--form <n>] yes|no|leave "<words>": to the words of a
#                                              form, 1 with none named; one to older words recorded nowhere; the owner's or the delegate's, recorded
#                                              with a seventh column, `form <n>`; a yes lands in the same call (architecture.sh land)
#   ask own "<question>" [--gates "<rows, all remaining work, or nothing>"]   (FB-1 B2) ViD's own product question, raised by the session (a
#                                              /vid fix review, say) before any draft; one gating nothing holds no stage, only the project's end: recorded in .vid/decide/queue/own, synced, `asked
#                                              Q<n> own <id>`; an item `own:<id>` until answered "<words>", which posts nothing and prints
#                                              `door: /vid fix — the owner answered ViD's question own:<id>: <words> · draft with that answer`;
#                                              one that a part's technical design was settled to (.vid/plan/ready, the mark's newest settlement
#                                              `question own:<id>`): the owner's alone alone, and
#                                              `door: /vid:vid-tech-design <step> <k> — the owner: <words>`
#   answer change:<n> [--by delegate] yes|no "<words>"   (SPEC-ON-GITHUB part 2) a change to the spec somebody handed in and that was checked: yes
#                                              takes it in (change.sh land, its lines and its exit), no sends its writer the words and closes it (change.sh no);
#                                              never by RM or a stand-in, and only to the question as the owner was last shown it
#   changes                                    (the same) `<n> TAB <state> TAB <words>` of each change that waits, read only (next.sh triggers)
#   answer <Q<n>|<n>:<k>> [--by RM|delegate|stand-in] … held row: a | b <N> | c | d | e "<words>" (e: a known limit and a follow-up row); question: "<words>", posted as `RM:` (not the owner's own: they name a text of the spec, or say `new choice`, else refused; in automated mode that is delegate's alone, with `, adds no promise`); findings:
#                                              <finding> fix|row|known|no "<words>"; close: again|limit "<words>". Recorded with who and an event.
#                                              PD-11: a finding of an accepted ticket, or of a stage's grade or walk: waits "<why it is no harm and breaks no
#                                              promise>", no door line; it joins the one review at its stage's end, a later `row` of the owner's taking it out;
#                                              a held row's `e` puts the new row in a step of the next stage, in the last stage in the row's own step
#                                              The testing strategy: a finding `row` or `fix` by RM only as byspec allows, a stage's grade line `same <its
#                                              finding's key>` by RM, `draft:<n> --by RM yes "<ids>"` only as dspec allows (made --for later:<row>:<parts>, `yes` alone), else the draft is asked; a
#                                              stage's low findings, one item `stage:<N>:<c>:lows`: act <numbers>|none "<words>", and their draft
#                                              `draft:<n> --by RM yes "<that key>"` only as dact allows
#   GM-4 F4 (D6): with `owner-questions: all` in .vid/tw/settings (the switch to GitHub manual writes it), every question is the
#                                              owner's: one only seen is a `Q<n>` line too, sync prints no `question <n> <k>` for it, and
#                                              sync posts no waits-on-the-owner comment. One scan, one key <n>:<k> (k the comment's place),
#                                              one answer record, in every mode; an answer is a comment whose first line is `RM: ` and the
#                                              question's line whole. A question answered `there "<words>"` was answered on GitHub by the
#                                              owner: recorded, nothing posted. Every answer needs the owner's words; a second is refused
#   raise <lines file>                         (GM-4 F4) what a /vid next call raised, from its `next.sh triggers` lines: each critical or
#                                              important trigger shown or counted unchanged or declined, and each move, a line of
#                                              .vid/decide/queue/raised (written whole), so each is a `Q<n>` line until it is answered or
#                                              no longer raised; a critical trigger answers decline or done "<words>", an important one
#                                              decline "<words>", a move done "<words>" (off the to-do list). A trigger's key holds its tier
#                                              and evidence key (next.sh evkeys), a move's its hash, so a change is a new line. A call whose
#                                              lines hold an unread line (but due's) keeps what it no longer raises. Call-cost part 6 (K20):
#                                              inside a GitHub manual call (its folder in place, lib.sh vcf) it writes no list: the list is
#                                              made once a call, at the sort (next-page.sh write keeps it, a part of the call)
#   list                                       (GM-4 K6, I6) sync, then each open `Q<n>` line: `Q<n> TAB <key> TAB <the answers it takes>
#                                              TAB <its words>`, in the section's order
#   list --short                               (FB-3 C5) the same lines as shown, one line a trigger kind and a move kind
#   backlog                                    (FB-3 D1) the owner's one list, .vid/decide/queue/backlog; FB-5 A1 (S5): as text, My to do,
#                                              Waiting, Changed and The rest as the sort stands now, then each open item `<id> TAB
#                                              <state> TAB <who> TAB <words> TAB <next action> TAB <note> TAB <where>`, then `next: <1.n> ·
#                                              <title> · <do>`, the first to-do (with no sort, the list's top item neither waiting nor
#                                              aside: its id, words, next action and who); in GitHub manual then next-page.sh text's
#                                              sections 5 and on. It reads ViD's records; no lock of GitHub's and no read
#   backlog add "<words>" [--who <who>] [--next "<…>"] [--note "<…>"]   an item of the owner's or the session's own, a B<n>, at the end
#   backlog set <id> [--state to do|doing|waiting|aside|done] [--who <who>] [--next "<…>"] [--note "<…>"] [--place top|after <id>]
#                                              one item doing at most; done is refused on a Q<n>, which its answer closes; FB-5 A1: a
#                                              placing moves the item's line in the sort too, and marks it placed
#   open                                       (FB-5 A1, S1) each open item with what it was at the last sort, for the vid-sort skill; the
#                                              columns are cmd_open's; then `open <n> · <k> not sorted · <m> moved`
#   sort <file|->                              (FB-5 A1, S2) the vid-sort skill's sort, whole or refused, each reason named: the one writer
#                                              of .vid/decide/queue/sorted; `flag: …` lines; then the call's one line
#   sorted [--line]                            (FB-5 A1) the sort as it stands now, read only, for next-page.sh; cmd_sorted's form; --line,
#                                              the call's one line alone
#   closes                                     (GM-4 F10) read only: each open close item of kind twice or shrink, `close-<kind> TAB <key>`
#   control pause|continue "<words>"           `run: stopped owner asked to pause` or `run: active`, recorded; in GitHub auto a pause prints the step that looks whether anything is out
#   control auto on|off "<the owner's words>" | control auto list   automated mode, in GitHub auto alone: while `answers: auto <UTC>` stands in RUN-STATE,
#                                              answer --by delegate is taken, but for what is the owner's alone (autown); on says what waits, off and
#                                              list what was decided for them since, numbered, each with its key and what rests on it, and what is left
#                                              While it is on a sync and an ask print each new question to be read first, and the wait alone (turn) gives one to say
#   back <key> ["<the owner's words>"]         an answer given in their place, taken back: with no words what rests on it and what undoing costs,
#                                              nothing changed; with them, the question open again where nothing landed, was accepted, closed or
#                                              posted from it, else their words in its place and a `door:` line. ViD's answer whole in answers-back:
#                                              `<UTC> TAB <key> TAB undone|correction TAB <their words> TAB <the line it was in answers>`
#   control beside on <N> "<words>" | beside off "<words>"   (PD-22) the owner's word that stage N, the one after the stage in work, is built beside
#                                              it, theirs alone (no --by); off starts nothing more of it. ask own … --for beside:<the stage in work>
#                                              asks them, once a stage. ask own … --for auto (AUTO-START R9), round.sh's alone: may ViD run in automated mode; asked once a
#                                              project, never in GitHub manual nor once the mode was ever switched, gating nothing, the owner's alone: answer Q<n> yes|no
#                                              "<words>", a yes the code of control auto on; any switch closes it. Once named by a wait it gives up the place for a question
#   control seed production|synthetic "<words>" (0.26.11.1.1, R6) the owner's word for staging's data, theirs alone (no --by), with who
#                                              and when; production refused before a production deploy has passed
# 0.26.11.1.1: a D1 refused twice for a duty not done is also answered known "<words>" (the owner's: .vid/decide/duties-known); a
#   passed D2's duty missing or not done is `pduty:<issue>:<duty>`, the owner's known; a seam row not marked real at staging is
#   `stand-in`, the owner's limit "<words>" (paid against it) or again (D1 and CS afresh); a staging that stays up is up in addresses
# 0.26.11.1.3 (R3): a D1 refused twice for a real check is `notreal`, answered again, or, the owner's alone, known or row "<words>"
#   (.vid/decide/real-known); a `finding: real` line is no finding item and no stage-close blocker: its real: answer settles it
# docs/specs/R12-SMALL-SPEC.md (P8-4): a row a named person signs is `signoff:<row>` once its gate is reached, answered signed "<their words>", the
#   owner's alone, which prints the door's line; it stands until the row is signed or a draft made --for it is asked (sg_items)
#   status                                     (GM-1 S1) opens with the mode's line, `mode: develop`, `mode: GitHub auto`, `… manual`
#                                              or, an old answer (FB-1 C1), `mode: GitHub team (retired: /vid mode manual)`; then where things stand, one fixed block; v0.26.10.26.3 (R1): then the stage, now, left, tests,
#                                              the test state, debt, landings, cost, hardening and estimate lines, from the records alone;
#                                              0.26.10.29.5 (DP-1 R4): its delegated answers are every answer not given by the owner
#                                              (lib.sh notowner), then `merged with no decisions stated: #<p>, …` and
#                                              `decisions refused: #<p>, …`, each `none` when there is none
#   addresses <N>                              (v0.26.10.28.8, R7) stage N's newest candidate's addresses, read only: `test site: <a>, up`,
#                                              `…, taken down after its run` or `test site: not known yet`; `rehearsal copy:` the same;
#                                              `live copy: <a>` once D2 passed. The status's stage line ends with the same. FB-2 A4: `…, taken
#                                              down at the owner's word` once a take-down of it was read down, and no live copy line then
#   cost [<step>]                              (v0.26.10.26.3, R2) a line a published ticket under its step: published to accepted, heads,
#                                              accepted at the first decision, held, accepted to closed; then ViD's rounds
#   defect <step> "<words>"                    ViD's own defect, an entry in .vid/VID-FINDINGS.md, counted
#   lesson <rows,…> "<cause>" [--kind weak|wrong]   a `lesson` line in the handed record, for the next ticket of those rows: of a weak test, or,
#                                              `wrong`, of one changed because it refused a right product, its words beginning so
# v0.26.10.25.4: close items are each step's newest ask's (R3), a red one's line with the three numbers (R4), a row red again after a fix
# answered again (another fix ticket) or limit; the status's fix line. 0.26.10.29.2 (R7): a close asked again after its fix whose red
# rows did not shrink, `shrink <the close before it>@<rows now,> <rows now> · before: <rows then>` (keyed by its rows, so a later one is
# its own question), answered the same way.
# Records: .vid/decide/queue/ (ids, answers, titles, questions, asking, own, recommend, seen, updated, backlog, sorted, sorted.prev), .vid/tw/known-findings.
# FP-P2 OW-5: answer first rolls back a landing stopped from outside (lib.sh landing_recover), before reading anything, and again at once
# after a land.sh <n> it runs that did not end 0, before its sync: a landing child stopped while the answer lives is recovered there.
# serves: tickets (0.26.10.28.4, M9)
set -u
LC_ALL=C; export LC_ALL
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"   # 0.26.10.28.4 (9.3 R3): the shared helpers, lib.sh beside this file
[ -f .vid/RUN-STATE.md ] || { echo "ViD queue: run it at the top of ViD's repository" >&2; exit 2; }
case "${1:-} ${2:-}" in answer\ *|'control beside') landing_recover ;; esac   # FP-P2 OW-5: answer rolls back a landing stopped from outside first, before reading anything (lib.sh); the owner's word on two stages at once too, which a later roll-back would undo
D=.vid/decide; Q=$D/queue; RS=.vid/RUN-STATE.md; RD=.vid/round/read; HAND=.vid/tw/handed; TAB=$(printf '\t'); SOH=$(printf '\001'); BY=''   # who answers: set by answer alone, never read from the environment (v0.26.10.28.8)
# GM-4 E12 (GM M3: every pending change reaches the team only through the apply): sfile <file>, a spec file as the team has it, in
# GitHub manual at the applied commit (lib.sh applied), else the working file, nothing when there is none; shas <file>, it is there
sfile() { if manual; then _sa=$(applied); [ -n "$_sa" ] && git show "$_sa:./$1" 2>/dev/null; else cat "$1" 2>/dev/null; fi; return 0; }
shas() { if manual; then _sa=$(applied); [ -n "$_sa" ] && git cat-file -e "$_sa:./$1" 2>/dev/null; else [ -f "$1" ]; fi; }
# GM-4 F3: one read in every mode, .vid/round/read; in GitHub manual it holds the ticket bodies, sub-issues and assignees too
case ${1:-} in closes|waiting|changes) ;; *) mkdir -p "$Q" .vid/round; for _f in ids answers questions recommend seen; do [ -e "$Q/$_f" ] || touch "$Q/$_f"; done ;; esac   # closes, waiting and changes read only; made once, never touched after: relist reads when answers changed
# QW: the call's own folder for the files it rebuilds at each call (the rows' and the tickets' joins, the status's and the cost's
# working files), removed on exit, so no save of .vid/decide carries them; a file read across calls stays a record in $Q. Their
# copies an earlier version left in $Q are removed, so no save carries them either
case ${1:-} in closes|waiting|changes) QW=$(mktemp -d) ;; *) QW=$(mktemp -d "$PWD/$D/tmp.XXXXXX") || exit 1
    for _f in plr0 plr hd ds rst tix steps open tixs ord dl eo evd tw ct cpa aa cost rg; do rm -f "$Q/$_f"; done ;; esac || exit 1; trap 'rm -rf "$QW"' EXIT
# ownerq (GM-4 F4, D6): every question is the owner's, the setting the switch to GitHub manual writes; in GitHub manual with no
# `owner-questions:` line at all too (a project switched before the setting was written), the switch to auto alone taking it out
ownerq() { grep -qx 'owner-questions: all' .vid/tw/settings 2>/dev/null && return 0; manual && ! grep -q '^owner-questions:' .vid/tw/settings 2>/dev/null; }
die() { echo "ViD queue: $*" >&2; exit 1; }
# intostep <ticket or pull request>: where a row drafted for that ticket goes (a step's convergence), told at the ruling: ` · into step <S>,
# sent in its follow-up ticket after #<n>` (GitHub auto: the open ticket never takes it), or ` · into step <S>, placed by the re-plan`
tkof() { awk -v n="$1" '$1 == "published" && $2 == n { f = 1 } END { exit !f }' .vid/tw/log 2>/dev/null && { echo "$1"; return 0; }; awk -F'\t' -v p="$1" '($1 == "open" || $1 == "merged") && $2 == p { print $3; exit }' "$RD" 2>/dev/null; }
intostep() { _t=$1; _s=$(awk -v n="$_t" '$1 == "published" && $2 == n { for (i = 3; i <= NF; i++) if ($i ~ /^step=/) s = substr($i, 6) } END { print s }' .vid/tw/log 2>/dev/null)
  [ -n "$_s" ] || { _t=$(awk -F'\t' -v p="$_t" '($1 == "open" || $1 == "merged") && $2 == p { print $3; exit }' "$RD" 2>/dev/null); _s=$(awk -v n="$_t" '$1 == "published" && $2 == n { for (i = 3; i <= NF; i++) if ($i ~ /^step=/) s = substr($i, 6) } END { print s }' .vid/tw/log 2>/dev/null); }
  [ -n "$_s" ] || return 0; if manual; then printf ' · into step %s, placed by the re-plan' "$_s"; else printf ' · into step %s, sent in its follow-up ticket after #%s' "$_s" "$_t"; fi; }
# PD-11: tkof <ticket or pull request>, its ticket. intonext <the same>, for a row that is no longer this step's (a stopped step's `e`): a step of the next stage, or,
# with none after it, intostep's words. accd <ticket>: its work is accepted, by ViD's first such decision or a merge on record
intonext() { _nt=$(tkof "$1"); _nx=$(wst "${_nt:--}"); [ -z "$_nx" ] || _nx=$(nextst "$_nx"); if [ -z "$_nx" ]; then intostep "$1"; elif manual; then printf ' · placed by the re-plan, in a step of stage %s' "$_nx"; else printf ' · into a step of stage %s, moved by the owner' "$_nx"; fi; }
accd() { { cut -d' ' -f2 "$D/accepted-at"; cut -f2 "$D/merges"; } 2>/dev/null | grep -qxF "$1"; }
PX=$(skey labels-prefix)
# items: `<key> TAB <gates> TAB <the item's words>`, each open item once, from the records as they stand
# GM-4 E2: and the newest decision of each ticket with an ask (last-step-<n>), in both modes, an accepted one (its merge in merges) aside;
# E3: in GitHub manual a landed row stays in its ticket (the results reader's one list holds what counts from an amendment)
# FP-P4 §12: an open pull request whose head waits on its decision keeps its newest decision's lines (last-pr-<p>); each held line's
# source, `held:<row> TAB <pr-<p> or step-<n>> TAB <ticket> TAB <the answers to it then>`, in $Q/hs0, for the sync's closing of a line that needs no answer
# THOW: what changes a held line of a task, no row of the spec, so never /vid fix (the DevAgent communication design §4.5): its own amendment,
# a format of the task's number, its ticket's and, in GitHub manual, THWM, for awk and for the answer alike
THOW='change .vid/tw/tasks/t%s.md in those words, then sh checks/github.sh tw-hand amend %s%s, which clears the line'; THWM=' --words "<those words>"'
held_items() { : > "$Q/hs0"; { awk -F'\t' '$1 == "open" { print "pr-" $2 "\t" $3 "\t" substr($4, 1, 12) }' "$RD" 2>/dev/null
    for _n in $(ls "$D" 2>/dev/null | sed -n 's/^last-step-\([0-9][0-9]*\)$/\1/p'); do ! awk -F'\t' -v n="$_n" '$2 == n { f = 1 } END { exit !f }' "$D/merges" 2>/dev/null || continue; printf 'step-%s\t%s\t%s\n' "$_n" "$_n" "$(cut -c1-12 "$D/last-step-$_n")"; done
  } | while IFS=$TAB read -r p t h; do f=$D/$p-$h.rows; [ -f "$f" ] || { h=$(cut -c1-12 "$D/last-$p" 2>/dev/null); f=$D/$p-$h.rows; [ -n "$h" ] && [ -f "$f" ]; } || continue
    pt=$(awk -v n="$t" '$1 == "published" && $2 == n { for (i = 3; i <= NF; i++) if ($i ~ /^at=/) { print substr($i, 4); exit } }' .vid/tw/log 2>/dev/null | head -n 1)
    hw=''; ! manual || { pt=''; hw=$THWM; }; case $p in step-*) pt='' ;; esac   # GM-4 E3: a ticket's own decision drops no landed row, in either mode
    awk -F'\t' -v t="$t" -v P="$p" -v SRC="$Q/hs0" -v PT="$pt" -v LF="$D/landed" -v RF="$Q/recommend" -v AF="$Q/answers" -v UF="$D/rulings" -v HOW="$THOW" -v HW="$hw" "$LANDF"'BEGIN { if (PT != "") landf(t, ".vid/tw/log", LS); while ((getline l < LF) > 0) { split(l, x, " "); LT[x[1]] = x[3] } while ((getline l < UF) > 0) { split(l, x, "\t"); if (x[3] == "reset" && x[2] ~ /^TASK-/) TA[x[2]] = x[1] } while ((getline l < RF) > 0) { split(l, x, "\t"); R[x[1]] = x[2] " — " x[3] (x[4] == "" ? "" : " · ViD read the criterion: " (x[4] == "criterion" ? "it is at fault, not the product" : "it holds, and the product is at fault")) }
        while ((getline l < AF) > 0) { split(l, x, "\t"); NA[x[2]]++; r = x[2]; sub(/^held:/, "", r); b = r; sub(/-T[0-9]+$/, "", b); if (x[3] == "d" && !((b in LT) && LT[b] > x[1]) && !((r in TA) && TA[r] >= x[1])) AM[x[2]] = 1 } }
      { b = $1; sub(/-T[0-9]+$/, "", b) } (b in LT) && PT != "" && LT[b] > PT && !((b in LS) && LS[b] != "gone") { next }   # v0.26.10.25.5 R4: a landed row leaves a ticket published before its landing, but a loosened criterion (lib.sh landf)
      $3 == "held" { print "held:" $1 "\t" P "\t" t "\t" (NA["held:" $1] + 0) >> SRC }
      $3 == "held" && ("held:" $1 in AM) { print "held:" $1 "\t#" t "\theld " $1 " · #" t " · " (($1 ~ /^TASK-/) ? "the owner changes what it asks: " sprintf(HOW, substr($1, 6, index(substr($1, 6), "-") - 1), t, HW) : "amended by the owner: SP drafts it through /vid fix, and its draft is asked as its own line"); next }
      $3 == "held" { w = $6; sub(/^held — /, "", w); sub(/ — also: .*$/, "", w); a = ($4 == "evidence missing" && $8 == "passed"); weak = index($6, "a weak test") && index($6, "not proven"); prod = index($6, "a product failure") || index($6, "passes at this head")
        r = ("held:" $1 in R) ? R["held:" $1] : a ? "a — its tests pass and its evidence alone is missing" : weak ? "c — the corrected test still misses its break" : "b — 1 more round"
        print "held:" $1 "\t#" t "\theld " $1 " · #" t " · " w " · severity: " (index((index($6, " — earlier:") ? substr($6, 1, index($6, " — earlier:")) : $6), "a product failure") ? "medium" : "low") " · how far? " (a ? "(a) accept by ruling " : "") "(b) N more rounds (c) a known limit" ($1 ~ /^TASK-/ ? " (d) change what the task asks" : " (d) amend (e) a follow-up") " · recommended: " r }' "$f"; done; }
# GM-4 F4 (D6): when every question is the owner's, one only seen is a line too
# DR-8.2 (ENGINEERS-WATCH): the team lead's ruling, a watch finding of kind evidence by the `team-lead:` login (its watch line's author) whose
# about: names the question's key (q#<n>:<k>) and which holds ruling:, read from .vid/round/watch, shown as ViD's recommendation
q_items() { awk -F'\t' -v A="$Q/answers" -v QD="$Q" -v M="$(ownerq && echo 1)" -v WF=.vid/round/watch -v TL="$(skey team-lead | tr 'A-Z' 'a-z')" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 }
      while (TL != "" && (getline l < WF) > 0) { m = split(l, x, "\t"); if (x[1] == "watch") LD[x[2]] = (tolower(x[3]) == TL); else if (x[1] == "wbody" && LD[x[2]]) { v = l; sub(/^[^\t]*\t[^\t]*\t/, "", v)
          if (v ~ /^kind: /) KD[x[2]] = substr(v, 7); else if (v ~ /^about: /) AB[x[2]] = " " substr(v, 8) " "; else if (v ~ /^ruling: /) RU[x[2]] = substr(v, 9) } }
      for (i in RU) if (KD[i] == "evidence") { t = AB[i]; while (match(t, /q#[0-9]+:[0-9]+/)) { k = substr(t, RSTART + 2, RLENGTH - 2); if (!(k in LI) || i + 0 > LI[k] + 0) { LI[k] = i; LR[k] = RU[i] } t = substr(t, RSTART + RLENGTH) } } }
    function crw(k,   f, l, a, w) { f = QD "/dispute/" k; sub(/:/, "-", f); while ((getline l < f) > 0) { w = l; sub(/: .*$/, "", w); a[w] = substr(l, length(w) + 3) } close(f); if (a["now"] == "") return ""
      return " · " a["criterion"] " now: " a["now"] " · ViD\047s new words: " a["new"] (a["other-id"] == "" ? "" : " · " a["other-id"] " now: " a["other-now"] " · as it would read if it gives way: " a["other"]) " · ViD recommends: " a["recommend"] " · for example: " a["example"] " · answer loosen or stands" (a["other-id"] == "" ? "" : " (stands: " a["other-id"] " gives way)") }   # part O
    ($4 == "asked" || (M && $4 == "seen")) && !("question:" $1 in D) { print "question:" $1 "\t#" substr($1, 1, index($1, ":") - 1) "\t" $3 crw($1) (($1 in LR) ? " · ViD recommends: " LR[$1] " (the team lead\047s ruling)" : "") }' "$Q/questions"; }
# FB-1 B2: ViD's own questions (ask own), `<id> TAB <asked> TAB <gates> TAB <question>` a line of $Q/own; each unanswered one an item
# ADR-1b: one on the architecture (ask decision), its fifth field `decision:<form>:<ids>`, is open until its newest form is answered (the answers'
# seventh column) or every decision it asks about is read (architecture.sh read, which withdraws it). odec <key>: its form, exit 1 for another
odec() { case $1 in own:*) awk -F'\t' -v i="${1#own:}" '$1 == i && $5 ~ /^decision:[0-9]+:/ { split($5, d, ":"); print d[2]; f = 1; exit } END { exit !f }' "$Q/own" 2>/dev/null ;; *) return 1 ;; esac; }
# isoffer <key>: ViD's one offer of automated mode (AUTO-START R9), its fifth field `auto`
isoffer() { case $1 in own:*) awk -F'\t' -v i="${1#own:}" '$1 == i && $5 == "auto" { f = 1 } END { exit !f }' "$Q/own" 2>/dev/null ;; *) return 1 ;; esac; }
o_items() { [ -f "$Q/own" ] || return 0; awk -F'\t' -v MN="$(manual && echo 1)" -v A="$Q/answers" -v EV=.vid/metrics-events -v RUN="$RS" -v HF="$HAND" 'BEGIN { while ((getline l < A) > 0) { n = split(l, x, "\t"); D[x[2]] = 1; f = (n >= 7) ? x[7] : "form 1"; D[x[2] " " f] = 1 }
      while ((getline l < EV) > 0) if (index(l, "architecture-read ids=") == 1) { split(l, x, " "); n = split(substr(x[2], 5), a, ","); for (i = 1; i <= n; i++) R[a[i]] = 1 } }
    $5 ~ /^decision:[0-9]+:/ { split($5, d, ":"); n = split(d[3], a, ","); r = 0; for (i = 1; i <= n; i++) if (a[i] in R) r++; if (r < n && !(("own:" $1 " form " d[2]) in D)) print "own:" $1 "\t" $3 "\tViD'"'"'s question: " $4 " (" d[3] ")"; next }
    # PD-22: the next stage beside the one in work, asked for stage N (`beside:<N>`): moot, and off the list, once N has its candidate, is not the stage in work, or its word is on record; so is one asked of a cut that is no more (`beside:cut`, land.sh)
    $5 ~ /^beside:/ && !b { b = 1; while ((getline l < RUN) > 0) { split(l, x, /[ \t]+/); if (x[1] == "stage:" && cu == "") cu = x[2]; if (x[1] == "beside:") bw = x[2] } if (bw == cu) cu = "-"; while ((getline l < HF) > 0) { split(l, x, " "); if (x[1] == "candidate") CN[x[2]] = 1 } }
    $5 ~ /^beside:/ && (substr($5, 8) != cu || (cu in CN)) { next }
    $5 == "auto" && (MN || ("control:auto" in D)) { next }   # AUTO-START R9: the offer of automated mode, closed by any switch, and never in GitHub manual
    NF >= 4 && !(("own:" $1) in D) { print "own:" $1 "\t" $3 "\tViD'"'"'s question: " $4 }' "$Q/own"; }
# a ticket's findings: its newest evidence file's `finding:` lines; a line for the ticket, and one for each high one. 0.26.11.1.3 (R3): a
# `finding: real` line is none of them: its staging okay's `real:` answer settles it, never the owner's finding ruling
fnd() { case $1 in step-*) _fk=$1 ;; *) _fk=pr-$1 ;; esac; ls -t .vid/results/"$_fk"-*.txt 2>/dev/null | head -n 1 | xargs -I{} sed -n '/^finding: real — /d; s/^finding: //p' {} 2>/dev/null; }
# The testing strategy, part D: a low finding waits for the one review at its stage's end. LOWF: awk's low(w), a line whose rank is low. sstg: each step's
# stage (close.sh step-stages), read once a call; wst <ticket>: the stage, not closed, of the ticket's step, whose end its low ones wait for (none: they are
# asked as they come); nextst <N>: the next stage not closed, its steps planned yet or not, where the work on stage N's low ones goes (none in the last); lowto <N>: the same in GitHub auto, whose draft places it
# RULF (PD-11): awk's loading of the answers of file A: D, the keys ruled; WT, those ViD set aside after acceptance (`waits`), which wait for the same review, each with its outcome, which keeps the finding's words
RULF='while ((getline l < A) > 0) { split(l, x, "\t"); if (x[3] == "waits") { WT[x[2]] = x[6]; delete D[x[2]] } else { D[x[2]] = 1; delete WT[x[2]] } }'
LOWF='function low(w) { sub(/^finding: /, "", w); return w ~ /^(bug|rule) low — / }'
sstg() { [ -f "$QW/sst" ] || sh "$HERE/close.sh" step-stages > "$QW/sst" 2>/dev/null || :; }
wst() { _ws=$(awk -v n="$1" '$1 == "published" && $2 == n { s = ""; for (i = 3; i <= NF; i++) if ($i ~ /^step=/) s = substr($i, 6) } $1 == "withdrawn" && $2 == n { s = "" } END { print s }' .vid/tw/log 2>/dev/null); [ -n "$_ws" ] || return 0; sstg
  _ws=$(awk -F'\t' -v s="$_ws" '$1 == s { print $2; exit }' "$QW/sst"); [ -z "$_ws" ] || grep -q "^stage-closed $_ws " "$HAND" 2>/dev/null || echo "$_ws"; }
lowto() { manual || nextst "$1"; }
nextst() { sstg; awk -v n="$1" -v H="$HAND" 'BEGIN { while ((getline l < H) > 0) if (l ~ /^stage-closed /) { split(l, x, " "); C[x[2] + 0] = 1 }
      while ((getline l < "STAGES.md") > 0) { if (l ~ /^```/) b = (l ~ /^```vid-stages/); if (b && match(l, /^[ \t]*STAGE-[0-9]+/)) { l = substr(l, 1, RLENGTH); sub(/^.*-/, "", l); S[l + 0] = 1 } } }
    { S[$2 + 0] = 1 } END { m = ""; for (s in S) if (s + 0 > n + 0 && !(s in C) && (m == "" || s + 0 < m)) m = s + 0; if (m != "") print m }' "$QW/sst"; }
# GM-4 E2: and each ticket's findings, by its newest evidence file (step-<n>-<c12>), in both modes
prs_() { awk -F'\t' '($1 == "open" || $1 == "merged") && $3 != "-" { print $2 "\t" $3 }' "$RD" 2>/dev/null >> "$Q/prs"; for _n in $(ls "$D" 2>/dev/null | sed -n 's/^last-step-\([0-9][0-9]*\)$/\1/p'); do printf 'step-%s\t%s\n' "$_n" "$_n"; done >> "$Q/prs"; sort -u "$Q/prs" > "$Q/prs.t" || exit 1; put "$Q/prs" < "$Q/prs.t" || exit 1; }
f_items() { prs_; while IFS=$TAB read -r p t; do fnd "$p" > "$Q/f.$p"; [ -s "$Q/f.$p" ] || continue
    ws=''; ! awk -v t="$t" -v A="$Q/answers" "$LOWF BEGIN { $RULF }"' { k = "finding:" t ":" NR } (low($0) || $1 == "note" || (k in WT)) && !(k in D) { f = 1; exit } END { exit !f }' "$Q/f.$p" || ws=$(wst "$t")
    awk -v t="$t" -v WS="$ws" -v A="$Q/answers" "BEGIN { $RULF }"'
      { k = "finding:" t ":" NR; if (k in D) next; s = ($2 ~ /^(high|medium|low)$/) ? $2 : ($1 == "note") ? "low" : "none"; if (WS != "" && (k in WT)) { wt++; next } c[s]++; if (s == "low" && WS != "") next; o++; if (s == "high") print k "\tnothing\tfinding of #" t ", high · " $0 " · rule it: fix, a row, known, or no · .vid/decide/queue.html" }
      END { if (o) print "findings:" t "\tnothing\tfindings of #" t " · " c["high"] + 0 " high, " c["medium"] + 0 " medium" (WS == "" ? ", " c["low"] + 0 " low" : "") (c["none"] ? ", " c["none"] " with no rank" : "") (WS != "" ? " · " (c["low"] ? c["low"] " low" (wt ? " and " : "") : "") (wt ? wt " set aside" : "") " wait" (c["low"] + wt == 1 ? "s" : "") " for the end of stage " WS : "") " · rule each: fix, a row, known, or no · .vid/decide/queue.html" }' "$Q/f.$p"; done < "$Q/prs"; }
nk() { k0=''; for d in $(ls "$D/close/$1" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f "$D/close/$1/$d/ask" ] && k0=$d; done; echo "$k0"; }
# v0.26.10.26.1: a stage's newest candidate's items too, `close:stage-<N>/<c>:…`; its rest chunk and S1, lost, answered again alone
# 0.26.10.29.2 (R2): none of a candidate a re-cut withdrew; (R7) a close with a shrink item open asks that question alone, its red items
# held back until it is answered. (0.26.11.1.4, R2) a stage close's lost line shows the newest earlier answer for the same stage, kind and
# chunk, whatever its candidate and loss count (the answers file is appended, so its last match), shown only: never sent as why:
snc() { c0=''; for d in $(ls "$D/stage/$1" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do [ -f "$D/stage/$1/$d/ask" ] && c0=$d; done; echo "$c0"; }
cdir() { case $1 in stage-*) x=${1#stage-}; echo "$D/stage/${x%%/*}/${x#*/}" ;; *) echo "$D/close/$1" ;; esac; }
# FB-7 A3: lwords <newbuild file> (close.sh's newbuild), what an answer of limit does, for a full run's or a staging run's question
lwords() { printf 'after limit: the tests stay on the later runs and are named in each stage'"'"'s summary'
  awk '$1 == "merged" { m[++n] = "#" $2 } $1 == "open" { o[++k] = "#" $2 } END { if (n) { w = m[1]; for (i = 2; i <= n; i++) w = w (i == n ? " and " : ", ") m[i]; printf "; this build will not close the stage: %s, merged since, make%s a new one, with its full run, deploy, staging run and walk", w, (n == 1 ? "s" : "") }
    for (i = 1; i <= k; i++) printf "; %s is open: if it merges before the stage closes, it makes a new build", o[i] }' "$1" 2>/dev/null || true; }
# FB-7 A2: wton <folder>, for each row its run's reds wait on and no fix line of it holds, `<row> <the newest ticket that holds it, not withdrawn,
# whose merge the run's commit does not hold, #<n>>`, or `<row> -` (another close's fix, not published)
wton() { grep -vxF -e '' "$1/waits" 2>/dev/null | while read -r _wr; do ! grep -q "^$_wr$TAB" "$1/acted" 2>/dev/null || continue; _wx=$(sed -n "s/^commit$TAB//p" "$1/ask" | head -n 1)
    awk -v r="$_wr" '$1 == "published" || $1 == "amended" { f = 0; for (i = 3; i <= NF; i++) if ($i ~ /^rows=/) { q = substr($i, 6); f = 1 } if ($1 == "published") { R[$2] = f ? q : ""; o[$2] = ++k } else if (f && ($2 in R)) R[$2] = q } $1 == "withdrawn" { delete R[$2] } END { for (t in R) if (index("," R[t] ",", "," r ",")) print o[t], t }' .vid/tw/log 2>/dev/null | sort -rn | cut -d' ' -f2 | while read -r _wt; do
      _wm=$(awk -F'\t' -v t="$_wt" -v M="$D/merged-prs" 'BEGIN { while ((getline l < M) > 0) m[l] = 1 } $2 == t && ($1 in m) && $4 != "-" { print $4; exit }' "$D/merges" 2>/dev/null)
      [ -n "$_wm" ] && { [ "$_wm" = "$_wx" ] || git --git-dir=.vid/code merge-base --is-ancestor "$_wm" "$_wx" 2>/dev/null; } || { echo "$_wr #$_wt"; break; }; done | grep . || echo "$_wr -"; done; }
c_items() { { for s in $(ls "$D/close" 2>/dev/null); do k=$(nk "$s"); [ -n "$k" ] && [ ! -f "$D/close/$s/$k/withdrawn" ] && ! grep -q "^closed $s " "$HAND" 2>/dev/null && echo "$s $k"; done
    for x in $(ls "$D/stage" 2>/dev/null); do k=$(snc "$x"); [ -n "$k" ] && [ ! -f "$D/stage/$x/$k/withdrawn" ] && echo "stage-$x $k" && echo "stage-$x $k/d1" && echo "stage-$x $k/cs" && echo "stage-$x $k/w1" && echo "stage-$x $k/rh" && echo "stage-$x $k/cr"; [ -z "$k" ] || ! grep -q '^tooling ' "$D/stage/$x/$k/withdrawn" 2>/dev/null || echo "stage-$x $k"; for o in $(ls "$D/stage/$x" 2>/dev/null | grep -E '^[0-9]+$'); do echo "stage-$x $o/d2"; echo "stage-$x $o/cp"; done; done; } | while read -r s k; do F=$(cdir "$s/$k"); f=$F/items; [ -f "$f" ] || continue
    # PH-2: a stage's run that passed asks nothing of its chunks: what it asked before went unanswered, and stands in its file alone
    PD=''; case $s/$k in stage-*/*/cs|stage-*/*/cr|stage-*/*/cp) [ ! -f "$F/passed" ] || PD=1 ;; stage-*/*/*) ;; stage-*/*) [ ! -f "$F/passed" ] || PD=1 ;; esac
    LW=''; FX=''; case $s/$k in stage-*/*/cs) nb=${F%/cs}/newbuild ;; stage-*/*/*) nb='' ;; stage-*/*) nb=$F/newbuild ;; *) nb='' ;; esac; [ -z "$nb" ] || { LW=" · $(lwords "$nb")"; FX=$(sed -n 's/^fix //p' "$nb" 2>/dev/null | paste -sd ';' -); }
    WT=''; [ ! -s "$F/waits" ] || WT=$(wton "$F" | paste -sd ';' -)
    awk -v WT="$WT" -v LW="$LW" -v FX="$FX" -v PD="$PD" -v s="$s" -v sk="$s/$k" -v NB="$(cat "$F/numbers" 2>/dev/null)" -v A="$Q/answers" -v SM="$F/same" -v IF="$f" -v DEV="$(if manual; then echo 'the team'; else echo DevAgent; fi)" 'function lets(w,   n, a, i, r, o, S, x, m, t, y) { m = split(FX, x, ";"); n = split(w, a, " "); o = ""; for (i = 1; i <= n; i++) { r = a[i]; sub(/^[^:]*:/, "", r); for (t = 1; t <= m; t++) if (index(x[t], r " ") == 1 && !((y = substr(x[t], length(r) + 2)) in S)) { S[y] = 1; o = o (o == "" ? "#" : ", #") y } } return o == "" ? "" : "; limit also lets in " o ", its fix" }
    function fxs(w,   n, a, i, r, m, x, t, o, y, S, c) { m = split(WT, x, ";"); n = split(w, a, " "); o = ""; c = 0; for (i = 1; i <= n; i++) { r = a[i]; sub(/^[^:]*:/, "", r); y = ""; for (t = 1; t <= m; t++) if (index(x[t], r " ") == 1) y = substr(x[t], length(r) + 2); if (y == "") c++; else if (!(r in S)) { S[r] = 1; o = o "; " r " waits on " (y == "-" ? "another close\047s fix" : y) } }
      return (o == "") ? "a fix ticket is written for them" : (c ? "a fix ticket is written for the others" : "no fix ticket is written") o }
    function nz(e, p) { sub(/:[0-9]+$/, "", e); if (match(e, /^close:stage-[^\/]+\/[0-9]+/)) { p = substr(e, 1, RLENGTH); sub(/\/[0-9]+$/, "", p); e = p substr(e, RLENGTH + 1) } return e }
    BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1; if (s ~ /^stage-/ && x[2] ~ /^close:stage-.*:lost:/) AB[nz(x[2])] = " · answered before (" x[1] ", " x[5] "): " x[3] (x[4] == "" ? "" : " \"" x[4] "\"") } while ((getline l < SM) > 0) SA[l] = 1; while ((getline l < IF) > 0) if (l ~ /^shrink /) { split(l, y, " "); if (!(("close:" sk ":shrink:" y[2]) in D)) SH = 1 } close(IF) }
    PD && ($1 == "red" || $1 == "twice" || $1 == "shrink" || ($1 == "lost" && $2 ~ /^p[12]c/)) { next }
    { k = "close:" sk ":" $1 ":" $2 (($NF ~ /^#[0-9]+$/) ? ":" substr($NF, 2) : ""); if (k in D) next; ab = ($1 == "lost" && (nz(k) in AB)) ? AB[nz(k)] : ""; if ($1 == "red" && SH) next; if ($NF ~ /^#[0-9]+$/) $NF = ""; w = substr($0, length($1 $2) + 3)
      if ($1 == "red") print k "\tstep " s "\tthe close of " s ", chunk " $2 ", failing: " w (NB == "" ? "" : " · " NB) " · " fxs(w) "; answer limit to rule them known limits" (LW == "" ? "" : LW lets(w))
      else if ($1 == "twice") print k "\tstep " s "\tthe close of " s ", " $2 " failed again after its fix: " w (NB == "" ? "" : " · " NB) " · answer again for another fix ticket, or limit" LW
      else if ($1 == "shrink") { sub(/ · before: /, " · red at the close before it: ", w); print k "\tstep " s "\tthe close of " s " did not shrink after its fix: red now: " w (NB == "" ? "" : " · " NB) " · answer again for a fix ticket, or limit to rule the rows red now known limits" LW }   # 0.26.10.29.2 (R7)
      else if (sk ~ /\/w1$/) { sub(/^twice: /, "", w); sub(/^— /, "", w); print k "\t" s "\tthe walk W1 of " s ": " ($1 == "refused" ? "its return refused twice: " : "not done — ") w " · answer again: the walker starts again, at the same staged commit" ($1 != "refused" && w ~ /^(browser: none( |$)|nothing could be used: |no signed-in claude command on this computer)/ ? "; or, yours alone, close without the walk: the stage closes with the walk a known limit" : "") }   # 0.26.10.28.6 (R1 (b))
      else if (sk ~ /\/d2$/) print k "\t" s "\tthe production deploy of " s ": " w ab " · answer again"
      else if ($1 == "notreal") print k "\t" s "\tthe staging deploy D1 of " s ": " w " · answer again once it is fixed, for " DEV " to report again; or, yours alone, known \"<words>\" for a known limit of this project, or row \"<words>\" for a new row"   # 0.26.11.1.3 (R3)
      else if ($1 == "notdone") print k "\t" s "\tthe staging deploy D1 of " s ": " w " · answer again; or, yours alone, known \"<words>\": the duty a known limit of this project"   # 0.26.11.1.1 (R3)
      else if ($1 == "stand-in") { n0 = s; sub(/^stage-/, "", n0); print k "\t" s "\tstand-in " n0 " " $2 " — " w " · yours alone: answer limit \"<words>\" to pay it against the stand-in, a known limit, or again once the real service is on, to deploy and run staging afresh at this candidate" }   # 0.26.11.1.1 (R4)
      else if ($2 == "d1" || $2 == "rh") print k "\t" s "\tthe " ($2 == "rh" ? "rehearsal RH" : "staging deploy D1") " of " s ": " ($1 == "lost" ? "lost twice" : $1 == "refused" ? "its report refused twice: " substr(w, 8) : $1 == "failed" ? "failed twice at " substr(w, 4) ", which DevAgent says needs no product change" : "failed at " substr(w, 4) ", needing a product change, and its row was declined") ab " · answer again" (($1 == "declined") ? " to okay the same commit again" : "")
      else if ($2 == "p1cx" || $2 == "s1") print k "\t" s "\tthe close of " s ", " ($2 == "s1" ? "its grade S1" : "its rest chunk p1cx") ", lost twice" ab " · answer again"
      else print k "\tstep " s "\tthe close of " s ", chunk " $2 ", lost twice; its rows could not run: " w ab (($1 == "lost" && ($2 in SA)) ? " · the same as the attempt before, at this commit, so a bare again reads the same · answer again with what must change first, which DevAgent is told, or limit" : " · answer again, or limit") ($1 == "lost" ? LW : "") }' "$f"; done; }
# v0.26.10.25.5 (R1, R3): a draft asked, its count in words, until it lands or the owner says no
d_items() { for x in $(ls "$D/drafts" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do X=$D/drafts/$x; [ -f "$X/asked" ] && [ ! -f "$X/landed" ] && [ ! -f "$X/declined" ] && [ ! -f "$X/replaced" ] || continue
    w=$(cat "$X/state" 2>/dev/null); printf 'draft:%s\tthe spec\tdraft %s by SP: %s · %s%s · answer yes to land it, or no\n' "$x" "$x" "$(cat "$X/why")" "$(cat "$X/words" 2>/dev/null)" "${w:+ · $w}"; done; }
# SPEC-ON-GITHUB part 2, R17: a change to the spec somebody handed in, `change:<n>`, from change.sh's records alone (.vid/tw/changes/log, the newest
# state of each counting). chst_ [<n>]: `<n> TAB <state> TAB <its folder> TAB <what tells this asking from another>` of each that is not over,
# nothing with no home named. chw_ <its
# folder>: the question as change.sh wrote it (question), on one line. ch_items: each that asks, till its state says otherwise, whatever was
# answered; $QW/chids the askings listed. $Q/shown: those the owner was shown, by a step's line to say or a call's end: an answer is to words they
# saw, so one to an asking not in it is refused, and that refusal shows nothing by itself: an answer given with it was given before
CHF=.vid/tw/changes
chst_() { [ ! -s "$CHF/log" ] || ! grep -q '^spec-home:' .vid/tw/settings 2>/dev/null || awk -v F="$CHF" -v w="${1:-}" '$2 ~ /^#[0-9]+$/ { n = substr($2, 2); if (!(n in S)) O[++k] = n; S[n] = $1; H[n] = $3; A[n] = $0 }
  END { for (i = 1; i <= k; i++) { n = O[i]; if ((w == "" || w == n) && S[n] ~ /^(seen|checked|review|asked|yes)$/) { gsub(/\t/, " ", A[n]); print n "\t" S[n] "\t" F "/" n "/" H[n] "\t" n " " A[n] } } }' "$CHF/log"; }
chw_() { tr '\t\r' '  ' < "$1/question" 2>/dev/null | awk 'NR == 1 { sub(/^change: #[0-9]+ /, "") } NF { sub(/ +$/, ""); o = o (o == "" ? "" : " · ") $0 } END { print o }'; }
ch_items() { : > "$QW/chids"; chst_ | while IFS=$TAB read -r n s f a; do [ "$s" = asked ] || continue; w=$(chw_ "$f"); [ -n "$w" ] || continue
    printf '%s\n' "$a" >> "$QW/chids"; printf 'change:%s\tnothing\tchange #%s to the spec: %s · answer yes to take it in, or no\n' "$n" "$n" "$w"; done; }
# chsay_ <Q n> <key> <words>, GitHub auto: an asking not shown yet is said, one asked again included, in its words now
chsay_() { ! manual || return 0; _ca=$(grep "^${2#change:} " "$QW/chids"); ! grep -qxF -- "$_ca" "$Q/shown" 2>/dev/null || return 0
  { { [ ! -s "$Q/say" ] || grep -v "^$1$TAB" "$Q/say" || [ $? = 1 ]; } && printf '%s\t%s\n' "$1" "$3"; } > "$QW/sy" && put "$Q/say" < "$QW/sy" || :; }   # one that could not be written leaves the list as it was, and is said at the next sync: it is not in shown yet
# cmd_changes: `<n> TAB <state> TAB <words>` of each change that waits, for next.sh triggers; it writes nothing
cmd_changes() { chst_ | while IFS=$TAB read -r n s f a; do case $s in seen|checked) w="handed in, to be checked: sh checks/change.sh check $n" ;; review) w='waits for its review by a fresh agent' ;;
    yes) w='has its yes and is not in yet' ;; *) w=$(chw_ "$f"); w="${w:-its question is missing} · answer change:$n yes \"<words>\", or no \"<words>\"" ;; esac; printf '%s\t%s\t%s\n' "$n" "$s" "$w"; done; }
# v0.26.10.26.4 (R2): every finding of a stage, `key TAB stage TAB candidate TAB source TAB words`: each line of every candidate's
# findings (S1's grades and finding: lines; an unmatched case keyed by its name, once) and of its W1's (but a withdrawn walk's); and
# each moved here by `later <M>`, once this stage is the current one, at its newest candidate (`-`: none yet)
s_all() { for x in $({ ls "$D/stage" 2>/dev/null; [ ! -s "$Q/moves" ] || cut -f2 "$Q/moves"; } | sort -nu); do for c in $(ls "$D/stage/$x" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do F=$D/stage/$x/$c; [ -f "$F/named" ] || continue
      [ ! -f "$F/findings" ] || awk -v x="$x" -v c="$c" '{ if ($1 == "unmatched") print "stage:" x ":case:" $2 "\t" x "\t" c "\tthe rest chunk\t" $0; else print "stage:" x ":" c ":" NR "\t" x "\t" c "\t" ($1 == "grade" ? "S1" : "S1") "\t" $0 }' "$F/findings"
      [ ! -f "$F/w1/findings" ] || awk -F'\t' -v x="$x" -v c="$c" '{ w = $2; sub(/^W1 /, "", w); print "stage:" x ":" c ":w" NR "\t" x "\t" c "\tW1\t" w }' "$F/w1/findings"; done
    m=$(ls "$D/stage/$x" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | while read -r c; do [ -f "$D/stage/$x/$c/named" ] && echo "$c"; done | tail -n 1); [ -n "$m" ] || [ ! -s "$Q/moves" ] || [ "$(wcs)" -lt "$x" ] || m=-   # PD-11: as the stage begins, while its steps can still take it
    [ -z "$m" ] || awk -F'\t' -v x="$x" -v c="$m" '$2 == x { print "stage:" x ":moved:" $1 "\t" x "\t" c "\tmoved from " $4 "\t" $3 }' "$Q/moves" 2>/dev/null; done | awk -F'\t' '!s[$1]++'; }
s_items() { lw_items; s_all | awk -F'\t' -v A="$Q/answers" -v RF="$Q/recommend" "$LOWF BEGIN { $RULF"' while ((getline l < RF) > 0) { split(l, x, "\t"); R[x[1]] = x[2] " — " x[3] } }
    !($1 in D) && !($1 in WT) && !low($5) { print $1 "\tstage " $2 "\tstage " $2 "'"'"'s finding (" $4 ", candidate " $3 "): " $5 " · rule it: row, no, known, or later <M>" (($1 in R) ? " · recommended: " R[$1] : "") }'; }
# lw_items (part D): a stage's low findings, one item `stage:<N>:<c>:lows` at its newest candidate, from the list cmd_blockers keeps there
# (<c>/lows, `<number> TAB <key, - once it stands no more> TAB <words>`), once that candidate's grade is read, or none was asked, and its walk
# has its outcome; lunr <lows file>: its lines with no ruling
lunr() { awk -F'\t' -v A="$Q/answers" "BEGIN { $RULF }"' $2 != "-" && !($2 in D)' "$1"; }
lw_items() { for x in $(ls "$D/stage" 2>/dev/null | sort -n); do c=$(snc "$x"); F=$D/stage/$x/$c; [ -n "$c" ] && [ -s "$F/lows" ] && [ -f "$F/named" ] && [ ! -f "$F/withdrawn" ] || continue; [ ! -f "$F/s1ask" ] || [ -f "$F/s1done" ] || continue
    [ -f "$F/w1/done" ] || [ -f "$F/w1/none" ] || [ -f "$F/w1/limit" ] || continue; k=stage:$x:$c:lows
    # n lines with no ruling, as lunr reads them; wn (PD-11), the numbers of those ViD set aside: they are no low ones, and the owner hears which they are
    n=$(awk -F'\t' -v A="$Q/answers" "BEGIN { $RULF }"' $2 != "-" && !($2 in D) { n++; if ($2 in WT) { w = w (w == "" ? "" : ",") $1; k++ } } END { print n + 0 ":" w (k && k < n ? "; low: the others" : "") }' "$F/lows"); wn=${n#*:}; n=${n%%:*}; [ "$n" -gt 0 ] || continue
    if manual; then w=$(nextst "$x"); w="those you name are placed by the re-plan (planning-analysis)$([ -n "$w" ] && echo ", in a step of stage $w" || echo ', before this stage closes')"; else w=$(lowto "$x"); if [ -n "$w" ]; then w="those you name are worked on in stage $w, and this stage closes without them"; else w='working on any of them makes a new build before the stage closes, and what is low and new in it is one more such question'; fi; fi
    printf '%s\tstage %s\tstage %s: %s %sfinding%s to review at once%s · answer act <numbers> for those to work on, or act none; the rest are accepted · %s%s\n' "$k" "$x" "$x" "$n" "$([ -n "$wn" ] || echo 'low ')" "$([ "$n" = 1 ] || echo s)" "${wn:+, set aside by ViD after the work was accepted: $wn}" "$w" "$(awk -F'\t' -v k="$k" '$1 == k { r = " · recommended: " $2 " — " $3 } END { print r }' "$Q/recommend")"; done; }
# v0.26.10.27.1 (R3, R6): the owner's production yes, `production:<N>:<c>:<rh issue>`, open until a yes (a no keeps it open, declined),
# superseded once its candidate is no longer the newest closed one; an interrupted production deploy, `production-lost:<issue>`
p_items() { L0=$(sed -n 's/^stage-closed \([0-9]*\) | stand-in: RM at [0-9a-f]* candidate \([0-9]*\).*/\1\/\2/p' "$HAND" 2>/dev/null | tail -n 1)
  for f in $(ls "$D"/stage/*/*/yes 2>/dev/null); do x=${f%/yes}; x=${x#$D/stage/}; [ "$x" = "$L0" ] || continue; IFS=$TAB read -r k w < "$f"; X=$(cat "$D/stage/$x/commit"); p=$(awk -F'\t' 'NF { c = $1 } END { print c }' "$D/production" 2>/dev/null)
    if [ -n "$p" ] && [ "$p" != none ] && [ "$p" != "$X" ] && ! git --git-dir=.vid/code merge-base --is-ancestor "$p" "$X" 2>/dev/null; then continue; fi
    awk -F'\t' -v k="$k" '$2 == k && $3 == "yes" { f = 1 } END { exit f }' "$Q/answers" || continue; n=$(awk -F'\t' -v k="$k" '$2 == k && $3 == "no" { f = 1 } END { print f + 0 }' "$Q/answers")
    la=$(liveaddr); if [ -n "$la" ]; then la=" · Production runs now at $la."; elif [ -f "$D/stage/$x/cs/issue-closed" ] && ! stays "$D/stage/$x"; then la=' · The test site was taken down after its run.'; fi   # v0.26.10.28.8 (R7)
    printf '%s\tproduction\t%s%s%s%s\n' "$k" "$w" "$la" "$([ "$n" = 1 ] && echo ' · declined: the owner may still say yes')" "$(! oopen || echo ' · A grade of the whole product is offered first: answer grade, or yes without it.')"; done
  [ -f "$D/production-lost" ] && awk -F'\t' '{ l[$1] = $0; if (!($1 in o)) o[$1] = ++n } END { for (i in l) print o[i] "\t" l[i] }' "$D/production-lost" | sort -n | cut -f2- | while IFS=$TAB read -r i n c st; do k=production-lost:$i
    [ "$st" != settled ] || continue; grep -q "^[^	]*	$k	" "$Q/answers" && continue   # v0.26.10.27.3: the newest line of each, hidden once settled
    printf '%s\tproduction\tProduction'"'"'s deploy (#%s, stage %s) %s: DevAgent is asked what production runs now · %s\n' "$k" "$i" "$n" "$([ "$st" = reported ] && echo 'failed, and no recovery was reported' || echo 'has not reported')" "$( { [ "$st" = started ] || awk -F'\t' -v i="$i" '$1 == "issue" && $2 == i && index($4, "vid: started") { f = 1 } END { exit !f }' "$RD" 2>/dev/null; } && echo 'it started: only DevAgent'"'"'s vid: recovered settles it' || echo 'answer known "<the commit production runs>", or known none')"; done; return 0; }
# v0.26.10.27.4 (R4): the grade offered before the first go-live, on every production item while production has no commit and the
# owner has answered neither grade nor yes ($Q/offer: `grade <ask>` or `yes`); ohold: that grade ask neither withdrawn nor read with
# every finding ruled, which refuses every production yes, on any item
pcom() { awk -F'\t' 'NF && $1 != "none" { c = $1 } END { print c }' "$D/production" 2>/dev/null; }
oopen() { [ ! -f "$Q/offer" ] && [ -z "$(pcom)" ]; }
ohold() { n=$(sed -n 's/^grade //p' "$Q/offer" 2>/dev/null); [ -n "$n" ] && [ ! -f "$D/grade/$n/withdrawn" ] || return 1; [ -f "$D/grade/$n/done" ] || return 0; g_items | grep -q "^grade:$n:"; }
# v0.26.10.27.2 (R1, R2): an owner's grade ask's findings, `grade:<n>:<j>` (j its line of the read), each grade but pass and each finding
# line, from the ask's commit alone (a vs word shown in its requirement's item), ranked high, absent, facade, medium, partial, low, then
# findings with no severity; and `grade:<n>:lost`, while the ask is lost
g_items() { for n in $(ls "$D/grade" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do X=$D/grade/$n
    [ ! -f "$X/lost" ] || [ -f "$X/withdrawn" ] || printf '0\t%s\t0\tgrade:%s:lost\tgrade #%s\tgrade ask #%s could not be read: no report came, asked again once · answer again for another ask, or no to withdraw it\n' "$n" "$n" "$n" "$n"
    [ -f "$X/done" ] && [ -f "$X/read" ] || continue; vs=$(sed -n "s/^vs$TAB//p" "$X/ask" | head -n 1)
    awk -F'\t' -v n="$n" -v vs="$vs" -v A="$Q/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 } R["high"] = 1; R["absent"] = 2; R["facade"] = 3; R["medium"] = 4; R["partial"] = 5; R["low"] = 6 }
      NR == 1 { next } { k = "grade:" n ":" (NR - 1); if (k in D) next }
      $1 == "grade" && $3 != "pass" { print R[$3] "\t" n "\t" NR "\t" k "\tgrade #" n "\tgrade ask #" n ": " $2 " " $3 " — " $4 ($5 != "" ? " · vs " vs ": " $5 " — " $6 : "") " · rule it: row, fix, no, or known" }
      $1 == "finding" { w = $2; v = w; sub(/^finding: [a-z]+ ?/, "", v); v = (v ~ /^(high|medium|low) /) ? substr(v, 1, index(v, " ") - 1) : ""; print ((v in R) ? R[v] : 7) "\t" n "\t" NR "\t" k "\tgrade #" n "\tgrade ask #" n "'"'"'s " w " · rule it: row, fix, no, or known" }' "$X/read"; done | sort -t"$TAB" -k1,1n -k2,2n -k3,3n | cut -f4-; }   # ranked across every ask, a lost one first
# v0.26.10.26.7 (R2, W-2): the setup hold is a question like any other wait, answered by continue
# v0.26.10.28.8 (R9): with no stage after the held one (no STAGES.md, one stage, or its last), no stage is named that does not exist
hstage() { sed -n 's/^candidate \([0-9][0-9]*\) .*/\1/p' "$HAND" | sort -n | head -n 1; }
# GM-4 K5 (D4: no stage is held in GitHub manual): there, no hold's line, here or in the status (cmd_status)
h_items() { ! manual || return 0; holding || return 0; n=$(hstage); if [ "$((n + 1))" -le "$(qfin)" ]; then printf 'hold:%s\tstage %s\tstage %s waits until staging has passed once · answer continue to build on\n' "$n" "$((n + 1))" "$((n + 1))"
  else printf 'hold:%s\tnothing\tstaging has not passed once yet; stage %s is the last stage, so nothing waits on it · answer continue to clear the hold\n' "$n" "$n"; fi; }
# v0.26.10.26.7 (R13, W-15): the compaction question, while .claude/settings.json sets no autoCompactWindow and no context-window event answers it;
# GM-4 K6: never in GitHub manual, whose calls are short
x_items() { ! manual || return 0; grep -q '"autoCompactWindow"' .claude/settings.json 2>/dev/null && return 0; grep -q '^context-window ' .vid/metrics-events 2>/dev/null && return 0
  printf 'context:window\tnothing\tmay ViD set this project'"'"'s compaction point to 300,000 tokens, so this session compacts before its context grows costly? · answer yes or no\n'; }
# 0.26.11.1.1 (R3): each duty a passed production deploy left missing or not done, `pduty:<issue>:<duty>`, until the owner's known or a
# later passed production report (by its okay's asked time) saying it done
u_items() { for f in $(ls "$D"/stage/*/*/d2*/read 2>/dev/null); do [ "$(head -n 1 "$f" | cut -f2)" = passed ] || continue; i=$(sed -n "s/^issue$TAB//p" "${f%/read}/ask" | head -n 1); a=$(sed -n "s/^asked$TAB//p" "${f%/read}/ask" | head -n 1)
    awk -F'\t' -v i="$i" -v a="$a" '$1 == "duty" { print a "\t" i "\t" $2 "\t" $3 "\t" $4 }' "$f"; done | sort | awk -F'\t' -v A="$Q/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 } }
    { k = "pduty:" $2 ":" $3 } $4 == "done" { for (j in O) if (U[j] == $3) delete O[j]; next } ($4 == "missing" || $4 == "not done") && !(k in D) { O[k] = ++n; U[k] = $3; W[k] = ($4 == "missing") ? "not answered" : $5 }
    END { for (k in O) print O[k] "\t" k "\tproduction\tproduction duty " U[k] ": " W[k] " · yours alone: answer known \"<words>\", or a later production deploy reports it done" }' | sort -n | cut -f2-; }
# GM-4 F4: what a /vid next call raised (cmd_raise), `<key> TAB <since> TAB <tier|move> TAB <words>` a line of $Q/raised, each an
# item `<key>@<since>` until it is answered or no longer raised; since the raise it first came at, so one raised again after a call
# that no longer raised it is asked afresh
r_items() { [ -f "$Q/raised" ] || return 0; awk -F'\t' -v A="$Q/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 } }
  { k = $1 "@" $2; if (k in D) next; s = $1; sub(/^[^:]*:[^:]*:[^:]*:/, "", s); if ($1 ~ /^trigger:/) sub(/^[^:]*:/, "", s)
    if ($3 == "move") print k "\t" s "\tthe move " $4 " · name it in /vid next, or answer done \"<words>\" to take it off your to-do list"
    else print k "\t" s "\t" $4 " · answer decline \"<words>\"" ($3 == "critical" ? ", or done \"<words>\" to take it off your to-do list" : "") }' "$Q/raised"; }
# GM-4 K13 (J4): in GitHub auto, the spec's folder pull request the newest `spec-published` line of .vid/tw/log names, while the read
# shows it open: DevAgent merges only what ViD accepted, so it is the owner's to merge, and the line closes once the read no longer
# shows it open (merged). In GitHub manual the ticket names it instead (the writer's), so none here
sp_items() { ! manual || return 0; [ -f "$RD" ] || return 0
  _sl=$(awk '$1 == "spec-published" { l = $0 } END { print l }' .vid/tw/log 2>/dev/null); [ -n "$_sl" ] || return 0
  printf '%s\n' "$_sl" | awk -v RD="$RD" '{ p = index($0, " words=\""); if (p) $0 = substr($0, 1, p - 1); for (i = 2; i <= NF; i++) { split($i, a, "="); V[a[1]] = substr($i, length(a[1]) + 2) } }   # FB-1 B6: up to the owner'"'"'s words
    END { if (V["pr"] !~ /^[0-9]+$/) exit; while ((getline l < RD) > 0) { split(l, x, "\t"); if (x[1] == "open" && x[2] == V["pr"]) o = 1 } if (!o) exit
      print "specpr:" V["pr"] "\tnothing\tthe spec published into " V["path"] " waits in pull request #" V["pr"] " (export " V["export"] ") on the code repository · merge it there: DevAgent merges only what ViD accepted · the line closes once the read shows it merged" }'; }
# PD §2.4: in GitHub auto, each DevAgent declared on the registry issue and neither registered nor dropped (github.sh registry-sync's states,
# .vid/round/devagents), `devagent-unknown:<token>`, with its move, the setup; it takes no answer and closes once the name is in the registry
n_items() { ! manual || return 0; [ -f .vid/round/devagents ] || return 0
  awk -F'\t' '$2 == "unknown" { print "devagent-unknown:" $1 "\tnothing\ta DevAgent named " $1 " started but is not in the registry · add it through the setup, sh checks/planner.sh setup devagent \"<the whole registry>\" --words \"<your words>\"; the line closes once it is registered" }' .vid/round/devagents; }
# --- EW-4 (ENGINEERS-WATCH): the watch findings, from .vid/round/watch (github.sh round-read --watch, the registered logins' findings
# alone) and ViD's records under .vid/decide/watch/<n>/: ruled (the body as ruled), rm (the RM: comments posted, a kind a line, three at
# most), known (answered known at once), proposal.md (a decision's owner copy); .vid/decide/watch/known-at, `<words> TAB <when>`
WF=.vid/round/watch; WD=$D/watch
won() { grep -q '^watcher:' .vid/tw/settings 2>/dev/null; }
# wfields: each finding read, `<n> TAB <kind> TAB <stage> TAB <promise, else saw> TAB <same-as> TAB <about> TAB <hold> TAB <saw> TAB <promise>`
# wsrc (EW-4.3): the read's watch lines, a ruled finding's replaced by its body as ruled (.vid/decide/watch/<n>/ruled), so its words, and
# every later ruling's fields, are what was ruled; an edit after the ruling is never read
wsrc() { awk -F'\t' -v WD="$WD" '$1 == "watch" { n = $2; f = WD "/" n "/ruled"; if ((getline l < f) > 0) { close(f); while ((getline l < f) > 0) print l; close(f); R[n] = 1; next } close(f) }
    ($1 == "watch" || $1 == "wbody") && ($2 in R) { next } { print }' "$WF"; }
wfields() { [ -f "$WF" ] || return 0; wsrc | awk -F'\t' -v OFS='\t' 'function out() { if (n != "") print n, F["kind"], F["stage"], (F["promise"] != "" ? F["promise"] : F["saw"]), F["same-as"], F["about"], F["hold"], F["saw"], F["promise"] }
    $1 == "watch" { out(); n = $2; split("", F); next } $1 == "wbody" && $2 == n { v = $0; sub(/^[^\t]*\t[^\t]*\t/, "", v); k = v; sub(/:.*/, "", k); if (index(v, k ": ") == 1 && !(k in F)) F[k] = substr(v, length(k) + 3) } END { out() }'; }
# wtgt (EW-4.4, EW-4.5): each finding attached to another item, `<n> TAB <its key>`: a same-as, or an evidence finding's about:, naming an
# anchored `watch #<m>` (watch:<m>), a key of the owner's list (finding:12:3, held:ROW-3, own:2…), its Q number, or a question's card id
# (q#<n>:<k>); the first that names one. A same-as naming none of them is no double: the finding is an item of its own
wtgt() { won && [ -f "$WF" ] || return 0; wfields | awk -F'\t' -v I="$Q/ids" 'BEGIN { while ((getline l < I) > 0) { split(l, x, "\t"); K[x[1]] = 1; QN[x[2]] = x[1] } }
    function res(v,   t, n, i, y) { if (match(v, /(^|[ ,;])watch #[0-9]+/)) { y = substr(v, RSTART, RLENGTH); sub(/^[^w]*watch #/, "", y); return "watch:" y }
      n = split(v, t, /[ ,;]+/); for (i = 1; i <= n; i++) { y = t[i]; if (y ~ /^q#[0-9]+:[0-9]+$/) y = "question:" substr(y, 3); if (y ~ /^Q[0-9]+$/ && (y in QN)) return QN[y]; if (y in K) return y } return "" }
    { r = ""; if ($5 != "" && $5 != "none") r = res($5); if (r == "" && $2 == "evidence") r = res($6); if (r != "" && r != "watch:" $1) print $1 "\t" r }'; }
wcs() { sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$RS" | head -n 1 | grep . || echo 0; }
wlast() { awk -F'\t' -v k="watch:$1" '$2 == k { v = $3 } END { print v }' "$Q/answers"; }
# w_items: an item `watch:<n>` for each finding read not answered (a `later <M>` ruling open again once stage M is reached), not answered
# known at once, not attached to another (same-as: watch #<m>, or evidence about one), not replaced by ViD's own question (ask own --for)
w_items() { won && [ -f "$WF" ] || return 0; wfields > "$Q/wf"; wtgt > "$Q/wt"; for f in "$WD"/*/known; do [ -f "$f" ] || continue; f=${f%/known}; echo "${f##*/}"; done > "$Q/wk"
  awk -F'\t' -v A="$Q/answers" -v O="$Q/own" -v RF="$Q/recommend" -v KF="$Q/wk" -v WT="$Q/wt" -v CS="$(wcs)" '
    function rul(k) { return k == "defect" ? "fix, row, known, no or later <stage>" : (k == "gap" || k == "rule") ? "row, known, no or later <stage>" : k == "decision" ? "incorporate, keep, no or later <stage>" : k == "question" ? "your answer, or later <stage>" : "fix, row, known, no or later <stage>" }
    BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); if (x[2] ~ /^watch:/) LA[substr(x[2], 7)] = x[3] } while ((getline l < O) > 0) { split(l, x, "\t"); if (x[5] ~ /^watch:/) OW[substr(x[5], 7)] = 1 }
      while ((getline l < RF) > 0) { split(l, x, "\t"); if (x[1] ~ /^watch:/) RC[substr(x[1], 7)] = x[2] " — " x[3] } while ((getline l < KF) > 0) KN[l] = 1
      while ((getline l < WT) > 0) { split(l, x, "\t"); SA[x[1]] = 1; if (x[2] ~ /^watch:/) EV[substr(x[2], 7)] = EV[substr(x[2], 7)] " #" x[1] } }
    { N[++m] = $1; K[$1] = $2; S[$1] = $3; W[$1] = $4
      }
    END { for (i = 1; i <= m; i++) { n = N[i]; if (K[n] == "evidence" || (n in SA) || (n in OW) || (n in KN)) continue
        if (n in LA) { if (LA[n] !~ /^later [0-9]+$/) continue; split(LA[n], y, " "); if (CS + 0 < y[2] + 0) continue }
        print "watch:" n "\tnothing\twatch #" n " · " K[n] " · stage " S[n] " · " W[n] (EV[n] != "" ? " · evidence:" EV[n] : "") ((n in RC) ? " · ViD recommends: " RC[n] : "") " · rule it: " rul(K[n]) } }' "$Q/wf"; }
# wpost <n> <kind> <text>: one RM: comment on watch issue n, once a kind, three at most over every kind (EW-4.8); a `later` ruling posts
# none, so the ruling that settles it at its stage is posted as the ruling; wclose <n>: the issue closed
wpost() { mkdir -p "$WD/$1"; touch "$WD/$1/rm"; ! grep -qx "$2" "$WD/$1/rm" || return 1; [ "$(grep -c . "$WD/$1/rm")" -lt 3 ] || return 1
  printf '%s\n' "$3" > "$Q/wp"; sh "$HERE/github.sh" comment "$1" --body-file "$Q/wp" > /dev/null 2>&1 || return 1; echo "$2" >> "$WD/$1/rm"; }
wclose() { sh "$HERE/github.sh" close "$1" > /dev/null 2>&1 || :; }
wend() { wpost "$1" close "RM: closed — $2" && wclose "$1"; return 0; }
# wknown <promise> <saw>: the date it was made known (known-at), `-` when it is known with no date on record; nothing when it is not known
wknown() { awk -F'\t' -v p="$1" -v s="$2" -v KA="$WD/known-at" 'BEGIN { while ((getline l < KA) > 0) { split(l, x, "\t"); D[x[1]] = x[2] } }
    { w = $0; if (index(w, "watch: ") == 1) w = substr(w, 8); else { n = split(w, f, " — "); w = (n >= 2) ? f[2] : "" } if (w != "" && (w == p || w == s)) { print ((w in D) ? D[w] : "-"); exit } }' .vid/tw/known-findings 2>/dev/null; }
# wsync, in every sync: a finding known already answered at once (RM: known since <date>) with no item; a ruled one's landing (the draft made
# --for it landed: the draft, its commit, its rows) and its close (its added rows accepted, or its draft declined) as RM: comments; an
# attached finding closed once the item it supports is ruled
wsync() { won && [ -f "$WF" ] || return 0; wfields > "$Q/wf"; mkdir -p "$WD"
  while IFS=$TAB read -r n kd st w sa ab ho saw pr <&7; do [ ! -f "$WD/$n/known" ] && [ -z "$(wlast "$n")" ] || continue
    m=$(wknown "$pr" "$saw"); [ -n "$m" ] || continue; if [ "$m" = - ]; then t='RM: known already'; else t="RM: known since $m"; fi
    if wpost "$n" known "$t"; then stamp > "$WD/$n/known"; wclose "$n"; fi; done 7< "$Q/wf"
  for d in "$WD"/*/; do n=${d%/}; n=${n##*/}; case $n in *[!0-9]*) continue ;; esac; a=$(wlast "$n"); case $a in fix|row|incorporate) ;; *) continue ;; esac; grep -qx close "$d/rm" 2>/dev/null && continue
    for f in $(grep -lxF "watch:$n" "$D"/drafts/*/for 2>/dev/null); do X=${f%/for}; x=${X##*/}
      if [ -f "$X/landed" ]; then rw=$(awk -F'\t' '$1 == "added" { printf "%s%s", (k++ ? " " : ""), $2 }' "$X/sets" 2>/dev/null); c=$(head -n 1 "$X/landed" 2>/dev/null | cut -c1-12)
        wpost "$n" landing "RM: landed — draft $x${c:+, commit $c}, rows ${rw:-none}" || :
        ok=1; for r in $rw; do s=$(sed -n "s/^row $r \([^ |]*\).*/\1/p" "$HAND" 2>/dev/null | tail -n 1); case $s in accepted|accepted-by-ruling|paid|known-limit) ;; *) ok='' ;; esac; done
        [ -z "$ok" ] || wend "$n" "rows ${rw:-none} of draft $x accepted"
      elif [ -f "$X/declined" ]; then wend "$n" "its draft $x was declined"; fi; done; done
  wtgt | while IFS=$TAB read -r e t; do case $t in watch:*) a=$(wlast "${t#watch:}"); case $a in ''|later\ *) continue ;; esac ;;
      *) awk -F'\t' -v k="$t" '$2 == k { f = 1 } END { exit !f }' "$Q/answers" || continue ;; esac
    grep -qx close "$WD/$e/rm" 2>/dev/null || wend "$e" "the item it supports, $t, is answered"; done; return 0; }
# wline: the status's and the stage summary's line, from the logs' checks (each card id's family by its form) and the findings read
wline() { won || return 0; cat "$WF" 2>/dev/null | awk -F'\t' -v DF=DECISIONS.md 'BEGIN { while ((getline l < DF) > 0) if (match(l, /\*\*D-[0-9]+\*\*/)) { id = substr(l, RSTART + 2, RLENGTH - 4); if (l ~ /origin:[ \t]*dev-side/) DS[id] = 1 } }
    $1 == "wlog" { c++; v[$5]++; id = $4; f = (id ~ /^(pr|un)#/) ? "B" : (id ~ /^D-[0-9]+$/) ? ((id in DS) ? "B" : "P") : (id ~ /^q#/) ? "P" : (id ~ /^si /) ? "T" : (id ~ /^ac#/) ? "A" : (id ~ /^own /) ? "O" : ""; if (f != "") F[f]++ }
    $1 == "watch" { fc++; n = $2 } $1 == "wbody" && $2 == n && $3 ~ /^kind: / { K[substr($3, 7)]++ }
    END { printf "watch: checked %d (fine %d, doubt %d, raised %d) — P %d, B %d, T %d, A %d, O %d; findings %d — defect %d, gap %d, rule %d, decision %d, question %d, evidence %d\n", c, v["fine"], v["doubt"], v["raised"], F["P"], F["B"], F["T"], F["A"], F["O"], fc, K["defect"], K["gap"], K["rule"], K["decision"], K["question"], K["evidence"] }'; }
# sg_items (docs/specs/R12-SMALL-SPEC.md, P8-4): in both GitHub modes, each row of the spec as the team has it whose evidence a named person signs
# (inventory.sh signoffs), not signed, once its gate is reached: a stage's once that stage's or a later one's candidate is named (the final stage's, for a
# stage past it), the staging deploy's once a stage's full run passed, the rehearsal's and the production deploy's once a stage but stage 0 closed.
# `signoff:<row>` stands whatever the answers hold, until the row is signed or an open draft was made --for it, so an answer whose draft was
# declined or never made is asked again; in GitHub manual, one signed (or taken out) at HEAD and not at the applied commit says it waits for the apply
sg_items() { sfile INVENTORY.md > "$QW/inv"; grep -qi 'owed:[[:space:]]*sign-off' "$QW/inv" || return 0; sg_rd inv || return 0; : > "$QW/inh.so"; _sh=''
  if manual && _sh=$(git rev-parse -q --verify HEAD) && [ "$_sh" != "$(applied)" ]; then git show "$_sh:./INVENTORY.md" > "$QW/inh" 2>/dev/null && sg_rd inh || return 0; else _sh=''; fi
  { ls "$D"/stage/*/*/passed 2>/dev/null | sed -n '1s/.*/passed/p'; sed -n 's/^\(candidate [0-9][0-9]*\) .*/\1/p; s/^\(stage-closed [1-9][0-9]*\) .*/\1/p' "$HAND" 2>/dev/null; for _sx in $(dwait); do sed -n 's/^signoff:/draft /p' "$D/drafts/$_sx/for" 2>/dev/null; done; } > "$QW/sgs"
  awk -F'\t' -v SG="$QW/sgs" -v HS="$QW/inh.so" -v MH="$_sh" -v FS0="$(qfin)" 'BEGIN { mx = -1; while ((getline l < SG) > 0) { split(l, x, " "); if (x[1] == "passed") P = 1; else if (x[1] == "candidate") { if (x[2] + 0 > mx) mx = x[2] + 0 } else if (x[1] == "stage-closed") C = 1; else DR[x[2]] = 1 }
      while ((getline l < HS) > 0) { split(l, x, "\t"); H[x[1]] = x[5] } }
    $5 != "unsigned" || ($1 in DR) { next }
    { if ($4 ~ /^stage /) { m = substr($4, 7) + 0; r = (mx >= m || mx >= FS0 + 0); g = "stage " m; w = "before release " m " closes" } else if ($4 ~ /2$/) { r = P; g = "the staging deploy"; w = "before the test site is deployed" }
      else if ($4 ~ /1$/) { r = C; g = "the rehearsal"; w = "before the rehearsal of the live deploy" } else { r = C; g = "production"; w = "before the live product is deployed" } if (!r) next
      if (MH != "" && H[$1] != "unsigned") print "signoff:" $1 "\t" g "\t" $1 " (" $3 ") is " (H[$1] == "signed" ? "signed" : "taken out") " and waits for the next apply"
      else print "signoff:" $1 "\t" g "\t" $1 " waits for " $2 " to sign " $3 " " w " · answer signed \"<their words>\"" }' "$QW/inv.so"; }
sg_rd() { sh "$HERE/inventory.sh" signoffs "$QW/$1" > "$QW/$1.so" 2> "$QW/sge" || { echo "ViD queue: the sign-offs cannot be read (checks/inventory.sh signoffs): $(grep -v '^[[:space:]]*$' "$QW/sge" | head -n 1)" >&2; return 1; }; }
# The testing strategy, part O: um_items, each problem ViD confirmed that its fix ticket was accepted without a test of too (.vid/decide/unmet, its
# line `owner`; um_items limit, those ruled a known limit): the owner's, whatever the answers hold, until they answer or its row lands anew. No third ticket is made of it but at their word
um_items() { [ -s "$D/unmet" ] && [ -f .vid/tw/log ] || return 0; sstg; awk -F'\t' -v ST="${1:-owner}" -v LF="$D/landed" -v SF="$QW/sst" -v RF="$Q/recommend" 'BEGIN { while ((getline l < LF) > 0) { split(l, x, " "); if (x[3] > L[x[1]]) L[x[1]] = x[3] } while ((getline l < SF) > 0) { split(l, x, "\t"); G[x[1]] = x[2] } while ((getline l < RF) > 0) { split(l, x, "\t"); R[x[1]] = x[2] " — " x[3] } }
    FILENAME == ARGV[1] { n = split($0, x, " "); if (x[1] == "published") for (i = 3; i <= n; i++) if (x[i] ~ /^fix=/) T[substr(x[i], 5)] = x[2]; else if (x[i] ~ /^step=/) S[x[2]] = substr(x[i], 6); next }
    $6 == ST && L[$2] <= $7 { if (!($2 in W)) O[++m] = $2; t = T[$1]; B[$2] = G[S[t]]; W[$2] = $2 ": no test shows " $8 " · asked on #" $5 " and again on #" t ", each accepted without it · the row stays accepted, and the stage waits for your word" }
    END { for (i = 1; i <= m; i++) { r = O[i]; print "unmet:" r "\t" (B[r] == "" ? "nothing" : "stage " B[r]) "\t" W[r] ((("unmet:" r) in R) ? " · ViD recommends: " R["unmet:" r] : "") " · answer test \"<words>\", one more ticket asks for it, or limit \"<words>\", a known limit" } }' .vid/tw/log "$D/unmet"; }
# umrec <row>: its line of .vid/decide/unmet that waits on the owner. umset <key> <word>: that line's word now
umrec() { awk -F'\t' -v r="$1" '$2 == r && $6 == "owner" { l = $0 } END { if (l != "") print l }' "$D/unmet" 2>/dev/null; }
umset() { awk -F'\t' -v OFS='\t' -v k="$1" -v s="$2" -v w="$(stamp)" '$1 == k { $6 = s; $7 = w } { print }' "$D/unmet" > "$Q/um" && put "$D/unmet" < "$Q/um" || exit 1; }
items() { wtgt > "$Q/wa"; { held_items; q_items; o_items; f_items; c_items; s_items; p_items; u_items; d_items; g_items; h_items; x_items; r_items; sp_items; n_items; w_items; sg_items; um_items; ch_items; } |
    awk -F'\t' -v OFS='\t' -v WA="$Q/wa" 'BEGIN { while ((getline l < WA) > 0) { split(l, x, "\t"); if (x[2] !~ /^watch:/) E[x[2]] = E[x[2]] " #" x[1] } } ($1 in E) { $3 = $3 " · evidence: watch" E[$1] } { print }'; }   # EW-4.5
num() { awk -F'\t' -v k="$1" '$1 == k { print $2; exit }' "$Q/ids"; }
nextq() { n=$(sed -n 's/^questions:.*next Q\([0-9][0-9]*\).*/\1/p' "$RS" | head -n 1); m=$(awk -F'\t' '{ sub(/^Q/, "", $2); if ($2 + 0 > m) m = $2 + 0 } END { print m + 1 }' "$Q/ids"); a=$(awk '/^## Open product questions/ { on = 1; next } on && /^## / { exit } on && /^- Q[0-9]+ / { sub(/^- Q/, ""); sub(/ .*/, ""); if ($0 + 0 > m) m = $0 + 0 } END { print m + 1 }' "$RS"); for x in "$m" "$a"; do [ "${n:-0}" -ge "$x" ] || n=$x; done; echo "$n"; }
# qclose (FP-P4 §12): a held row's Q line gone from the items with no answer since it was saved is closed and said: the newest decision of its pull request
# (or ticket) no longer holds the row, `why=released` (passed with its fault proven only when it reads accepted or passing; line check:
# a failing row is no longer held); its pull request closed unmerged, `why=moved` (to the DevAgent of the ticket's
# newest `vid: move <token>`), or `why=closed` with no move on it, only on a whole read (its main line; until
# then the line is kept for the next sync). Its words wait in
# $Q/closed-say until a `sync --say` prints them
qclose() { [ -f "$Q/heldsrc" ] || return 0
  while IFS=$TAB read -r k p t na; do grep -q "^$k$TAB" "$Q/it0" && continue; [ "$(awk -F'\t' -v k="$k" '$2 == k { c++ } END { print c + 0 }' "$Q/answers")" -le "${na:-0}" ] || continue   # review r1 (5): an answer since the line was saved
    n=$(num "$k"); [ -n "$n" ] || continue; r=${k#held:}; pp=${p#pr-}
    h=$(cut -c1-12 "$D/last-$p" 2>/dev/null); s=$(awk -F'\t' -v r="$r" '$1 == r { print $3 "|" $5; exit }' "$D/$p-$h.rows" 2>/dev/null); why=''
    case $s in held'|'*|'') ;; accepted'|'proven*|passing'|'proven*) why=released; w="$n needs no answer: $r passed with its fault proven at $h." ;; *) why=released; w="$n needs no answer: $r is no longer held at $h." ;; esac
    if [ -z "$why" ]; then case $p in pr-*) ;; *) continue ;; esac   # review r1 (4): a merged pull request's row is said only when released, above
      awk -F'\t' -v p="$pp" '$1 == "merged" && $2 == p { f = 1 } END { exit !f }' "$RD" 2>/dev/null && continue; awk -F'\t' -v p="$pp" '$1 == p { f = 1 } END { exit !f }' "$D/merges" 2>/dev/null && continue
      grep -q "^main$TAB" "$RD" 2>/dev/null || { printf '%s\t%s\t%s\t%s\n' "$k" "$p" "$t" "${na:-0}" >> "$Q/hs0"; continue; }; awk -F'\t' -v p="$pp" '$1 == "open" && $2 == p { f = 1 } END { exit !f }' "$RD" 2>/dev/null && continue
      tk=$(awk -F'\t' -v t="$t" '$1 == "issue" && $2 == t { m = split($4, c, "\001"); for (i = 1; i <= m; i++) if (c[i] ~ /^vid: move [^ ]+/) { split(c[i], x, " "); v = x[3] } } END { print v }' "$RD" 2>/dev/null)
      if [ -n "$tk" ]; then nm=$(devagents 2>/dev/null | awk -F'\t' -v k="$tk" '$2 == k { print $1; exit }'); why=moved; w="$n needs no answer here: its ticket moved to ${nm:-$tk}."
      else why=closed; w="$n needs no answer here: its pull request #$pp was closed unmerged."; fi; fi
    ev "queue-closed $n why=$why"; printf '%s\t%s\n' "$n" "$w" >> "$Q/closed-say"; done < "$Q/heldsrc"; }
cmd_sync() { wsync; items > "$Q/it0" || exit 1; qclose; put "$Q/heldsrc" < "$Q/hs0" || exit 1; put "$Q/items" < "$Q/it0" || exit 1; : > "$Q/lines"
  while IFS=$TAB read -r k g w; do n=$(num "$k"); if [ -z "$n" ]; then n=Q$(nextq); printf '%s\t%s\t%s\n' "$k" "$n" "$(stamp)" >> "$Q/ids"; ev "queue-asked $n what=${k%%:*}"; manual || printf '%s\t%s\n' "$n" "$w" >> "$Q/say"; fi
    case $k in change:*) chsay_ "$n" "$k" "$w" ;; esac
    a=$(awk -F'\t' -v k="$k" '$1 == k { print $3; exit }' "$Q/ids"); printf -- '- %s · asked %s · gates %s · %s\n' "$n" "$a" "$g" "$w" >> "$Q/lines"; done < "$Q/items"
  # the section: our lines, and the session's own planning questions as they were; 0.26.11.1.3 (R4): it is the queue's alone, so any
  # other line in it (but a <!-- … --> comment) is dropped, each named on standard error
  qsec() { cat > "$Q/rs0" || return 1; awk -F'\t' '{ print $2 }' "$Q/ids" > "$Q/ours"; k=$(( $(grep -c . "$Q/lines") + $(awk -v O="$Q/ours" 'BEGIN { while ((getline l < O) > 0) o[l] = 1 } /^## Open product questions/ { on = 1; next } on && /^## / { exit } on && /^- Q[0-9]+ / && !($2 in o) { n++ } END { print n + 0 }' "$Q/rs0") )); nq=$(nextq)
  awk -v L="$Q/lines" -v O="$Q/ours" -v K="questions: $k open · next Q$nq" 'BEGIN { while ((getline l < O) > 0) ours[l] = 1 }
    /^questions:/ { print K; kd = 1; next }
    /^## Open product questions/ { print; print ""; while ((getline l < L) > 0) print l; on = 1; next } on && /^## / { on = 0 }
    on && (c || /<!--/) { c = !index($0, "-->"); print; next }
    on && /^- Q[0-9]+ / { q = $2; if (q in ours) next; print; next } on && !NF { next }
    on { print "ViD queue: dropped from the question section, not a question line: " $0 > "/dev/stderr"; next } { print }' "$Q/rs0" > "$Q/rs" || return 1
  grep -q '^questions:' "$Q/rs" || sed "1a\\
questions: $k open · next Q$nq" "$Q/rs" > "$Q/rs2" && mv "$Q/rs2" "$Q/rs" 2>/dev/null; grep -q '^## Open product questions' "$Q/rs" || { printf '\n## Open product questions\n\n' >> "$Q/rs"; cat "$Q/lines" >> "$Q/rs"; } || return 1; cat "$Q/rs"; }
  rs_edit qsec || exit 1   # 0.26.10.28.4 (9.3 R2): through the run record's one writer
  ownerq || awk -F'\t' -v A="$Q/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 } } $4 == "seen" && !("question:" $1 in D) { print "question " substr($1, 1, index($1, ":") - 1) " " substr($1, index($1, ":") + 1) }' "$Q/questions"
  dspsay   # part O: ViD's to read, in both modes
  cmd_regress | while IFS= read -r l; do grep -qxF "$l" "$Q/seen" || { echo "$l" >> "$Q/seen"; echo "$l"; }; done   # v0.26.10.26.3 (R3): once a close
  for f in "$Q"/f.*; do [ -f "$f" ] || continue; p=${f##*.}; t=$(awk -F'\t' -v p="$p" '$1 == p { t = $2 } END { print t }' "$Q/prs"); [ -n "$t" ] || continue; awk -v t="$t" -v SN="$Q/seen" 'BEGIN { while ((getline l < SN) > 0) S[l] = 1 } { s = ($2 ~ /^(high|medium|low)$/) ? $2 : ($1 == "note") ? "low" : "unranked"; if (s == "low") next; w = $0; sub(/^[^—]*— /, "", w); w = substr(w, 1, 60); if (s == "unranked" && (("finding " t " low " w) in S)) next; print "finding " t " " s " " w }' "$f"; done | while IFS= read -r l; do grep -qxF "$l" "$Q/seen" || { echo "$l" >> "$Q/seen"; echo "$l"; }; done
  # an answer the owner gave on a held row that the next decision still holds (but amend)
  awk -F'\t' '$5 == "owner" && $2 ~ /^held:/ && $3 != "d" { sub(/^held:/, "", $2); print $2 "\t" $1 }' "$Q/answers" | while IFS=$TAB read -r r when; do
    grep -q "^held:$r$TAB" "$Q/items" && awk -F'\t' -v r="$r" -v w="$when" '$4 == r && $1 > w && $5 == "held" { f = 1 } END { exit !f }' "$D/log" && echo "unreleased $r"; done; wqsay; wqans; bl_sync; return 0; }
# wqs: each question of PRD.md still open that rows of the plan wait on, in PRD.md's order: `OQ-<n> TAB <rows,> TAB <its words> TAB <state>`, the state asked <draft>
# (an asked draft answers it, its carrier RESOLVED there), declined <draft>, the newest asked one, or -. A row the handed record holds settled waits for nothing
# wqs RESOLVED: the same of each question PRD.md holds RESOLVED that such a row still says it waits on; asked: an asked draft takes that wait out of its rows
wqs() { WK=${1:-VID-QUESTION}; [ -f .vid/tw/settings ] && [ -f PRD.md ] && grep -q 'owed:[[:space:]]*owner-decision' INVENTORY.md 2>/dev/null || return 0
  for x in $(ls "$D/drafts" 2>/dev/null | grep -E '^[0-9]+$' | sort -n); do X=$D/drafts/$x; [ -f "$X/asked" ] && [ ! -f "$X/landed" ] && [ ! -f "$X/replaced" ] && { [ "$WK" = RESOLVED ] || [ -f "$X/files/PRD.md" ]; } || continue
    _st=asked; [ ! -f "$X/declined" ] || _st=declined; if [ "$WK" = RESOLVED ]; then [ ! -f "$X/files/INVENTORY.md" ] || ! [ "$_st" = asked ] || git show "$(cat "$X/base" 2>/dev/null):INVENTORY.md" 2>/dev/null | awk -v x="$x" '/owner-decision/ { while (match($0, /OQ-[0-9]+/)) { q = substr($0, RSTART, RLENGTH); if (FILENAME == ARGV[1]) B[q] = 1; else delete B[q]; $0 = substr($0, RSTART + RLENGTH) } } END { for (q in B) print q "\tasked " x }' - "$X/files/INVENTORY.md"; continue; fi; sed -n "s/^RESOLVED: (\(OQ-[0-9]*\)).*/\1$TAB$_st $x/p" "$X/files/PRD.md"; done > "$QW/wd"
  plan_block | awk -F'|' "$RNG"' /^[ \t]*step[ \t]/ { for (i = 2; i <= NF; i++) { x = $i; gsub(/^[ \t]+/, "", x); if (x !~ /^rows:/) continue; m = split(substr(x, 6), t, /[ ,\t]+/); for (j = 1; j <= m; j++) if (t[j] != "") { q = split(rng(t[j]), e, " "); for (k = 1; k <= q; k++) print e[k] } } }' > "$QW/wp"
  awk -v PL="$QW/wp" -v WD="$QW/wd" -v HD="$HAND" -v K="$WK: (OQ-" 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    BEGIN { while ((getline l < PL) > 0) P[l] = 1; while ((getline l < WD) > 0) { split(l, a, "\t"); if (!(a[1] in S) || S[a[1]] !~ /^asked/ || a[2] ~ /^asked/) S[a[1]] = a[2] }
      while ((getline l < HD) > 0) { split(l, a, " "); if (a[1] == "row") H[a[2]] = a[3] } }
    FILENAME == ARGV[1] { if (/^```vid-inventory/) { b = 1; next } if (/^```/) b = 0; if (!b || !/owner-decision/) next; n = split($0, f, "|"); id = tr(f[1]); if (id ~ /^(rule|difference|exception|suppression|hostility|seam)$/) id = tr(f[2])
      if (!(id in P) || H[id] ~ /^(accepted|accepted-by-ruling|known-limit|owed|paid)$/) next
      for (i = 2; i <= n; i++) { x = tr(f[i]); if (x ~ /^owed:[ \t]*owner-decision/ && match(x, /OQ-[0-9]+/)) { q = substr(x, RSTART, RLENGTH); R[q] = R[q] (R[q] == "" ? "" : ",") id } } next }
    index($0, K) == 1 { q = substr($0, length(K) - 2); sub(/\).*/, "", q); if (!(q in R) || (q in DN)) next; DN[q] = 1; w = substr($0, length(K) + length(q) - 1); gsub(/\t/, " ", w); print q "\t" R[q] "\t" tr(w) "\t" ((q in S) ? S[q] : "-") }' INVENTORY.md PRD.md; }
# dspsay (part O): `dispute <n> <k> — <its line>` for each disputed criterion ViD has not read; dspnew: the same with those of the call's read not recorded yet,
# scanned in this call's own folder, so it writes nothing (the verb waiting)
dspsay() { ! grep -q "$TAB""to-read\$" "$Q/questions" 2>/dev/null || awk -F'\t' -v A="$Q/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 } } $4 == "to-read" && !("question:" $1 in D) { print "dispute " $2 " " substr($1, index($1, ":") + 1) " — " $3 }' "$Q/questions"; }
dspnew() { grep -q 'Question: criterion — ' "$RD" "$Q/questions" 2>/dev/null || return 0; ( mkdir "$QW/dq" || exit 1; Q0=$Q; Q=$QW/dq; for _f in questions answers; do cat "$Q0/$_f" > "$Q/$_f" 2>/dev/null || :; done; : > "$Q/keyform"; cmd_scan; dspsay ); }
wqsay() { wqs | while IFS=$TAB read -r _q _rs _w _st; do case $_st in asked*) continue ;; declined*) _st="; draft ${_st#* } asked it, and the owner said no: $(awk -F'\t' -v k="draft:${_st#* }" '$2 == k { w = $4 } END { print w }' "$Q/answers")" ;; *) _st='' ;; esac; echo "waiting-question $_q $_rs — $_w$_st"; done; }
wqans() { wqs RESOLVED | while IFS=$TAB read -r _q _rs _w _st; do case $_st in asked*) ;; *) echo "answered-question $_q $_rs — $_w" ;; esac; done; }
# says (FB-7 B3), GitHub auto: a question's words to say in the chat, under the command that bears it (`ask`, a step's sync --say), one question at a
# time. A command's output is not seen by the owner, so each said so is named once more by the next wait before it blocks (turn, called by round.sh wait).
# $Q/asking: the Q numbers that are out, a line each: one, or more where `said` recorded that they were said together. One holds the place while it is open
# and neither set aside nor waiting on a person; a stage's hold (hold:<n>), which ends by itself, and the offer of automated mode, only until a wait has named it. $Q/unsaid: those a wait still has to name: the one out, once more, and each that waits its turn, which
# leaves it only once named. The next is the one that holds up the most (qopen), then the oldest. A finding or a held row is printed to be read at once,
# and is said in its turn if it is still open then. In automated mode each new one is so, and no command but the wait gives one to say: ViD has looked by then
# csays (FP-P4 §12): a `sync --say`'s closing words, each once, in both modes
csays() { [ -s "$Q/closed-say" ] || return 0; while IFS=$TAB read -r n w; do echo "say to the owner now, as text: $w"; done < "$Q/closed-say"; : > "$Q/closed-say"; }
# qopen: `<Q n> TAB <1 all the work, 2 a stage or production, 3 less, 4 nothing, 5 the offer of automated mode; 0 set aside or waiting on a person> TAB <key> TAB <words>` of each item of the last sync
qopen() { awk -F'\t' -v OFS='\t' -v I="$Q/ids" -v B="$BL" -v W="$Q/own" 'BEGIN { while ((getline l < W) > 0) { split(l, x, "\t"); if (x[5] == "auto") AO["own:" x[1]] = 1 } while ((getline l < I) > 0) { split(l, x, "\t"); N[x[1]] = x[2] } while ((getline l < B) > 0) { split(l, x, "\t"); if (x[3] == "aside" || x[3] == "waiting") F[x[1]] = 1 } }
    ($1 in N) { n = N[$1]; print n, ((n in F) ? 0 : ($1 in AO) ? 5 : $2 == "all remaining work" ? 1 : $2 ~ /^(stage |production$)/ ? 2 : $2 == "nothing" ? 4 : 3), $1, $3 }' "$Q/items" 2>/dev/null; }
# qturn <say|wait>: what is to be said now; the files are written after it, so a call that is cut off says one again and loses none. A project with no
# `asking` yet was told all that `unsaid` holds: those are out, together. A change somebody handed in is named by a wait only while its words are those of the last sync (chok)
# chok: `<n>` of each such change, the askings in $QW/chids; chshown: those on stdin are recorded as shown
chok() { : > "$QW/qk"; grep -q "${TAB}change:" "$QW/qo" || return 0; ch_items > "$QW/qi"; grep '^change:' "$Q/items" | grep -xF -f "$QW/qi" | sed 's/^change:\([0-9]*\).*/\1/' > "$QW/qk" || :; }
chshown() { while IFS= read -r _c; do grep "^$_c " "$QW/chids" | grep -vxF -f "$Q/shown" >> "$Q/shown" || :; done; }
qturn() { touch "$Q/unsaid" "$Q/say"; [ -e "$Q/asking" ] || put "$Q/asking" < "$Q/unsaid" || exit 1; qopen > "$QW/qo"; : > "$QW/qc"; : > "$QW/qk"; [ "$1" = say ] || chok
  _am=''; [ "$1" != say ] || [ -z "$(autosince)" ] || _am=1; awk -F'\t' -v M="$1" -v AM="$_am" -v QO="$QW/qo" -v AF="$Q/asking" -v UF="$Q/unsaid" -v SF="$Q/say" -v AN="$QW/qa" -v UN="$QW/qu" -v CF="$QW/qc" -v KF="$QW/qk" '
    function add(n) { if (!(n in U)) { U[n] = 1; UO[++nu] = n } } function now(n) { print "say to the owner now, as text: " n ": " ((n in SW) ? SW[n] : W[n]); if (K[n] ~ /^change:/) print substr(K[n], 8) > CF; said = 1 }
    BEGIN { printf "" > AN; printf "" > UN; while ((getline l < QO) > 0) { n = split(l, x, "\t"); E[x[1]] = 1; R[x[1]] = x[2]; K[x[1]] = x[3]; W[x[1]] = x[4] } while ((getline l < KF) > 0) CK["change:" l] = 1
      while ((getline l < AF) > 0) if ((l in E) && !(l in A)) { A[l] = 1; AO[++na] = l } while ((getline l < UF) > 0) if (l in E) add(l)
      for (l in A) if (R[l] && ((K[l] !~ /^hold:/ && R[l] != 5) || (l in U))) out++   # a hold of a stage that ends by itself, and the offer of automated mode, need no answer: named, each gives up the place
      if (M == "say") while ((getline l < SF) > 0) { n = l; sub(/\t.*/, "", n); if (!(n in E)) continue; w = substr(l, length(n) + 2)
        if ((n in A) && !AM) { SW[n] = w; if (R[n]) now(n); add(n) } else if (AM || K[n] ~ /^(findings?|stage):/ || K[n] ~ /^held:[^T]/) { print "read before asking: " n ": " w; RF[++nr] = n; delete A[n] } else { SW[n] = w; if (!(n in U)) kept = 1; add(n) } }
      if (!out && !AM) { b = ""; for (i = 1; i <= nu; i++) { n = UO[i]; if (R[n] && !(n in A) && (M == "say" || K[n] !~ /^change:/ || K[n] in CK) && (b == "" || R[n] < R[b])) b = n }
        if (b != "") { for (i in A) G[i] = 1; split("", A); A[b] = 1; na = 1; AO[1] = b; if (M == "say") now(b); else if (K[b] in CK) print substr(K[b], 8) > CF } }   # G: set aside after it was said, so not new again
      if (M == "wait") for (i = 1; i <= nu; i++) { n = UO[i]; if ((n in A) && R[n]) { o = o (o == "" ? "" : " ") n; G[n] = 1; said = 1 } } if (o != "") print o
      for (i = 1; i <= nu; i++) { n = UO[i]; if (!(n in A) && R[n]) { t = t " " n; c++ } } if (c && (said || kept)) print "wait their turn (" c "):" t
      for (i = 1; i <= nr; i++) add(RF[i]); for (i = 1; i <= na; i++) if (AO[i] in A) print AO[i] > AN; for (i = 1; i <= nu; i++) if (!(UO[i] in G)) print UO[i] > UN }' < /dev/null || exit 1
  [ ! -s "$QW/qc" ] || { touch "$Q/shown"; chshown < "$QW/qc"; }
  put "$Q/asking" < "$QW/qa" && put "$Q/unsaid" < "$QW/qu" || exit 1; [ "$1" = wait ] || : > "$Q/say"; }
# relist, before a wait's question: an answer newer than the list (or of its second), so the list is made again, and one settled is named no more.
# What a sync says once goes unsaid here, and is kept to be said by the next step's
relist() { [ -f "$Q/answers" ] && ! [ "$Q/items" -nt "$Q/answers" ] || return 0; touch "$Q/seen"; cp "$Q/seen" "$QW/sn0" || exit 1; cmd_sync > /dev/null 2>&1 || exit 1; put "$Q/seen" < "$QW/sn0" || exit 1; }
says() { manual || { [ ! -s "$Q/say" ] && [ ! -s "$Q/unsaid" ]; } || qturn say; }
# cmd_said Q<n> …|all: these were said now, the one out, or others beside it: two about one thing, or every one, at the owner's word. None is named as new after it
cmd_said() { [ $# -gt 0 ] || die 'usage — said Q<n> …|all'; ! manual || die 'said is GitHub auto'"'"'s: GitHub manual keeps no question back'; qopen > "$QW/qo"
  if [ "$*" = all ]; then cut -f1 "$QW/qo"; else printf '%s\n' "$@"; fi > "$QW/qn"; while IFS= read -r n; do cut -f1 "$QW/qo" | grep -qxF -- "$n" || die "$n is no open question; nothing recorded"; done < "$QW/qn"
  chok; touch "$Q/shown"; awk -F'\t' 'FILENAME == ARGV[1] { N[$1] = 1; next } FILENAME == ARGV[2] { C["change:" $1] = 1; next } ($1 in N) && ($3 in C) { print substr($3, 8) }' "$QW/qn" "$QW/qk" "$QW/qo" | chshown
  { cat "$Q/asking" 2>/dev/null; cat "$QW/qn"; } | awk '!s[$0]++' > "$QW/qa"; { cat "$Q/unsaid" 2>/dev/null || :; } | awk -v F="$QW/qn" 'BEGIN { while ((getline l < F) > 0) N[l] = 1 } !($0 in N)' > "$QW/qu"
  { cat "$Q/say" 2>/dev/null || :; } | awk -F'\t' -v F="$QW/qn" 'BEGIN { while ((getline l < F) > 0) N[l] = 1 } !($1 in N)' > "$QW/qs"
  put "$Q/asking" < "$QW/qa" && put "$Q/unsaid" < "$QW/qu" && put "$Q/say" < "$QW/qs" || exit 1; echo "said $(paste -sd ' ' - < "$QW/qn")"; }
# qout: the status's line, which question is out and which wait their turn; nothing while none waits
qout() { ! manual && [ -s "$Q/unsaid" ] && [ -e "$Q/asking" ] || return 0; qopen | awk -F'\t' -v AF="$Q/asking" -v UF="$Q/unsaid" 'BEGIN { while ((getline l < AF) > 0) A[l] = 1; while ((getline l < UF) > 0) U[l] = 1 } !$2 { next }
    ($1 in A) { a = a " " $1; next } ($1 in U) { t = t " " $1 } END { if (t != "") print "asked now:" (a == "" ? " none" : a) " · wait their turn:" t }'; }
# --- FB-3 D1: the backlog, the owner's one list, in their order. $Q/backlog, tab-separated: `<id> <key> <state> <who> <words> <next
# action> <note> <since> <ended or ->`, saved with .vid/decide in both GitHub modes. Ids: Q<n>, a queue line; B<n>, an item of the
# owner's or the session's own. This script is its one writer, under a lock of this machine (.vid/backlog.lock); the panel's
# standing and its list (FB-5 A1, next-page.sh write) are made again after each write that changed it
BL=$Q/backlog; BLW=''
bl_on() { [ -f .vid/tw/settings ]; }
bl_lock() { lock_take .vid/backlog.lock 60 || { echo "ViD queue: the backlog's lock is held by a live process ($(cut -d' ' -f1 .vid/backlog.lock/h 2>/dev/null)); the backlog was not written" >&2; return 1; }; }
bl_put() { if [ -s "$1" ] && ! cmp -s "$1" "$BL"; then put "$BL" < "$1" || { lock_free .vid/backlog.lock; exit 1; }; BLW=1; fi; lock_free .vid/backlog.lock; [ -z "$BLW" ] || { sh "$HERE/face.sh" standing > /dev/null 2>&1 || :; so_list; }; BLW=''; }
# bl_sync, the end of every sync: each item of the queue not in the file is added at its end, `to do`, the owner's, its next action
# the answers it takes; compared by its stable part (trigger:<what>:<subject>, move:<kind>:<subject>, else its key), so one whose
# evidence changed keeps its place and its marks, its Q number and words fresh (its next action too, unless it was set). A line of the
# queue gone is done, its note the answer's words, or `no longer there`. In GitHub manual each issue the read shows assigned to the
# owner, with no question of the queue on it, is an item, closed by a whole read without it; one the owner ended is added again only
# once a whole read lacked it
# FB-5 C2: in both modes each publish pull request of the read (pubwords) is an item too, publish:<n>, its words what stands on it, closed by
# a read of the pull requests in which it is open no more
# FP-P1 F-44: in GitHub manual each pull request the read shows asking the owner's review is an item, review:<p>, as an assigned issue is
# The DevAgent communication design, §3.4: in GitHub auto a message of ViD's not read in time, one read and not done, and a task held for its
# DevAgent's form are items too (checks/tell.sh items: tell:<k>, tell-do:<k>, tell-form:<task>), waiting, the DevAgent's, closed once that is over.
# They are shown under Waiting by themselves, and under My to do where one waits on the owner (cmd_sorted), so no sort judges them: cmd_open and the sort's checks leave them out (istl)
# The offer of automated mode (isoffer's test) is no item: it stays a question, said in its turn in the script's own words; one an older list holds is closed
# §4.7, in both modes: each open task ticket is such an item too, tell-task:<n>, closed at its merge with the note `merged`: then one line under
# Changed until the next sort. taskitems: `tell TAB tell-task:<n> TAB <who> TAB <words>` an open task, `taskmerged TAB <n>` a merged one
# okitems (§5.3): what a tooling fault leaves for the owner: a task written and not sent in GitHub manual, tell-post:<key>, till it is published,
# or dropped (P9-12), its okay ruled `again` or not, and so the task of a merged task's changed lines (changed-owed, P9-7); the task for slow test files; a take-down whose task is merged, tell-again:<target>, till one is asked again
# tdrop <key>: the owner dropped that task (github.sh tw-hand withdraw t<k>) and it was not sent since
tdrop() { awk -v k="$1" '$1 == "task-dropped" && $2 == k { f = 1 } $1 == "published" && $3 == "kind=task" && $4 == "key=" k { f = 0 } END { exit !f }' .vid/tw/log 2>/dev/null; }
taskn() { awk -v k="key=$1" '$1 == "published" && $3 == "kind=task" && $4 == k { n = $2 } END { print n }' .vid/tw/log 2>/dev/null; }   # that task's ticket, or nothing
okitems() { [ -d .vid/tw/tasks ] || return 0; ! manual || for _f in "$Q"/own-*/task; do [ -s "$_f" ] || continue; _k=$(cat "$_f"); awk -v k="key=$_k" '$1 == "published" && $3 == "kind=task" && $4 == k { f = 1 } END { exit !f }' .vid/tw/log 2>/dev/null && continue   # ADR-1b: a no's task
    printf 'tell\ttell-post:%s\tyou\tViD wrote task %s for the team, to put back what you said no to; it goes out on your word: the move task %s "<your words>"\n' "$_k" "$_k" "$_k"; done
  [ ! -s "$D/changed-owed" ] || ! manual || awk -F'\t' -v OFS='\t' 'BEGIN { while ((getline l < ".vid/tw/log") > 0) { split(l, x, " "); if (x[1] == "published" && x[3] == "kind=task") S[substr(x[4], 5)] = 1; if (x[1] == "task-dropped") S[x[2]] = 1 } }
    $4 != "" && !($4 in S) { i = $3; gsub(/,/, ", ", i); print "tell", "tell-post:" $4, "you", "ViD wrote task " $4 " for the team: " i ", changed in #" $2 " after its acceptance and not shown done when it was merged; it goes out on your word: the move task " $4 " \"<your words>\", or withdraw " $4 " \"<your words>\" to drop it; the project does not end till it is sent or dropped" }' "$D/changed-owed"
  ! manual || [ ! -s "$D/slow-files" ] || { _k=$(tail -n 1 "$D/slow-files" | cut -f3); [ -n "$(taskn "$_k")" ] || tdrop "$_k" || printf 'tell\ttell-post:%s\tyou\tViD wrote task %s for the team, to make slow test files faster: %s; it goes out on your word: the move task %s "<your words>", or withdraw %s "<your words>" to drop it\n' "$_k" "$_k" "$(awk -F'\t' -v k="$_k" '$3 == k { printf "%s%s", (n++ ? ", " : ""), $1 }' "$D/slow-files")" "$_k" "$_k"; }   # docs/specs/SLOW-TESTS-SPEC.md, section 4
  for _f in "$D"/stage/*/*/d1*/task "$D"/stage/*/*/rh*/task "$D"/stage/*/*/d2*/task "$D"/stage/*/*/dn-*/task; do [ -s "$_f" ] || continue; _k=$(cut -d' ' -f1 "$_f"); _p=$(awk -v k="key=$_k" '$1 == "published" && $3 == "kind=task" && $4 == k { n = $2 } END { print n }' .vid/tw/log 2>/dev/null); _i=$(sed -n "s/^issue$TAB//p" "${_f%/task}/ask")
    if [ -z "$_p" ]; then ! manual || tdrop "$_k" || printf 'tell\ttell-post:%s\tyou\tViD wrote task %s for the team, from the report on okay #%s; it goes out on your word: the move task %s "<your words>", or withdraw %s "<your words>" to drop it%s\n' "$_k" "$_k" "$_i" "$_k" "$_k" "$(! grep -q '^tooling: *yes' ".vid/tw/tasks/$_k.md" 2>/dev/null || echo '; no okay goes out till its fix is merged or it is dropped')"; continue; fi
    case ${_f%/task} in */dn-*-*) continue ;; */dn-staging) _g=staging; _w='the test site' ;; */dn-production) _g=production; _w='the live copy' ;; *) continue ;; esac
    { awk -F'\t' -v n="$_p" '$2 == n { f = 1 } END { exit !f }' "$D/merges" 2>/dev/null || cut -f1 "$D/merged-tickets" 2>/dev/null | grep -qx "$_p"; } || continue; _a=$(sed -n "s/^asked$TAB//p" "${_f%/task}/ask")
    for _o in "$D"/stage/*/*/dn-"$_g"/ask; do [ ! "$(sed -n "s/^asked$TAB//p" "$_o")" \> "$_a" ] || continue 2; done
    printf 'tell\ttell-again:%s\tyou\tthe fix that stopped the take-down of %s is merged, #%s: ask for it again in your words, with the take-down command, naming %s\n' "$_g" "$_w" "$_p" "$_g"; done; }
taskitems() { [ -d .vid/tw/tasks ] && [ -n "$(taskns)" ] || return 0; devagents > "$Q/bd"
  awk -v DF="$Q/bd" -v RDF="$RD" -v MG="$D/merges" -v MT="$D/merged-tickets" -v PX="$(skey labels-prefix)" -v MAN="$(! manual || echo 1)" 'BEGIN { while ((getline l < DF) > 0) { split(l, x, "\t"); NM[x[2]] = x[1] } while ((getline l < MG) > 0) { split(l, x, "\t"); M[x[2]] = 1 } while ((getline l < MT) > 0) { split(l, x, "\t"); M[x[1]] = 1 }
      while ((getline l < RDF) > 0) { split(l, x, "\t"); if (x[1] != "issue") continue; m = split(x[3], a, ","); for (i = 1; i <= m; i++) if (index(a[i], PX "dev-") == 1) H[x[2]] = substr(a[i], length(PX) + 5) } }
    $1 == "withdrawn" { W[$2] = 1 } $1 == "published" && $3 == "kind=task" { O[++k] = $2; for (i = 4; i <= NF; i++) if (index($i, "to=") == 1) TO[$2] = substr($i, 4) }
    END { for (i = 1; i <= k; i++) { n = O[i]; if (n in W) continue; if (n in M) { print "taskmerged\t" n; continue }
        t = (n in H) ? H[n] : TO[n]; nm = ((t in NM) && NM[t] != "-") ? NM[t] : ""; w = ""; f = ".vid/tw/out/issue-" n ".md"; getline w < f; close(f); sub(/^# Task ticket [^:]*: /, "", w); gsub(/\t/, " ", w); sub(/[ .]+$/, "", w)
        if (w !~ /^[A-Z][A-Z0-9]/) w = tolower(substr(w, 1, 1)) substr(w, 2); print "tell\ttell-task:" n "\t" (MAN ? "the team" : nm == "" ? "DevAgent" : nm) "\tViD asked " (MAN ? "the team" : nm == "" ? "the DevAgent" : nm) " to " w ", #" n } }' .vid/tw/log; }
bl_sync() { bl_on && bl_lock || return 0; cat "$BL" 2>/dev/null > "$Q/bo" || :; : > "$Q/bm"   # FB-5 A1: an item's new id, followed in the sort
  { [ ! -f "$RD" ] || { echo read; awk -F'\t' '$1 == "unread" && $2 == "round" { print "part" } $1 == "open" { print "open\t" $2 }' "$RD"; pubwords "$RD" | awk '{ print "pub\t" $0 }'; }
    [ ! -s .vid/tell/log ] || sh "$HERE/tell.sh" items | sed "s/^/tell$TAB/"; taskitems; okitems; } > "$Q/bp"
  { cut -f1 "$Q/items"; awk -F'\t' '$1 ~ /^Q/ && $3 != "done" { print $2 }' "$Q/bo"; } | sort -u | while IFS= read -r k; do printf '%s\t' "$k"; ans "$k"; done > "$Q/ba"
  awk -F'\t' -v OFS='\t' -v BM="$Q/bm" -v IT="$Q/items" -v ID="$Q/ids" -v AF="$Q/answers" -v BA="$Q/ba" -v RD="$(manual && [ -f "$RD" ] && echo "$RD")" -v PB="$Q/bp" -v OW="$Q/own" -v NOW="$(stamp)" '
    function stab(k,   a) { if (k ~ /^trigger:/) { split(k, a, ":"); sub(/^[^:]*:[^:]*:[^:]*:[^:]*:/, "", k); sub(/@[0-9]+$/, "", k); return "trigger:" a[2] ":" k }
      if (k ~ /^move:/) { split(k, a, ":"); sub(/^[^:]*:[^:]*:[^:]*:/, "", k); sub(/@[0-9]+$/, "", k); return "move:" a[2] ":" k } return k }
    function why(k, since) { return (k in AW) && AA[k] >= since ? AW[k] : "no longer there" }
    BEGIN { while ((getline l < ID) > 0) { split(l, x, "\t"); I[x[1]] = x[2] } while ((getline l < BA) > 0) { split(l, x, "\t"); N[x[1]] = x[2] }
      while ((getline l < AF) > 0) { split(l, x, "\t"); k = x[2]; w = (x[4] != "" && x[4] != "-") ? x[4] : (x[3] != "" && x[3] != "-") ? x[3] : "answered"
        AW[k] = w; AA[k] = x[1]; if (k ~ /^finding:[0-9]+:/) { split(k, a, ":"); AW["findings:" a[2]] = w; AA["findings:" a[2]] = x[1] } }
      while ((getline l < OW) > 0) { split(l, x, "\t"); if (x[5] == "auto") OFR["own:" x[1]] = 1 }
      while ((getline l < IT) > 0) { split(l, x, "\t"); k = x[1]; if (k in OFR) continue; if (k ~ /^question:/) { split(k, a, ":"); QN[a[2]] = 1 } s = stab(k); if (s in K) continue
        sub(/^[^\t]*\t[^\t]*\t/, "", l); gsub(/\t/, " ", l); K[s] = k; W[s] = l; O[++no] = s }
      if (RD != "") { whole = 1; while ((getline l < RD) > 0) { n = split(l, x, "\t"); if (x[1] == "unread") whole = 0; if (x[1] == "assigned" && !(x[2] in AS)) { AS[x[2]] = "#" x[2] " " x[5]; AO[++na] = x[2] }
          if (x[1] == "review" && !(x[2] in RV)) { v = tolower(x[4]); gsub(/_/, " ", v); RV[x[2]] = "#" x[2] " " x[5] ": " x[3] " asks your review" ((x[4] != "-" && x[4] != "") ? "; you last " v : ""); RO[++nr] = x[2] } } close(RD) }   # FP-P1 F-44
      while ((getline l < PB) > 0) { split(l, x, "\t"); if (x[1] == "read") PR = 1; if (x[1] == "part") PR = 0; if (x[1] == "open") PO[x[2]] = 1; if (x[1] == "pub") { PW[x[2]] = "pull request #" x[2] ": " x[3]; PN[++np] = x[2] }
        if (x[1] == "taskmerged") TM["tell-task:" x[2]] = 1; if (x[1] == "tell") { TW[x[2]] = x[4]; TH[x[2]] = x[3]; TN[++nq] = x[2] } } }   # FB-5 C2
    { if ($1 ~ /^B[0-9]+$/ && substr($1, 2) + 0 > mb) mb = substr($1, 2) + 0
      if ($3 != "done" && $1 ~ /^Q/) { s = stab($2)
        if (s in K) { if ($2 ~ /^own:/ && $6 ~ /yes[|]no[|]leave "<words>"$/) $6 = N[K[s]]   # ADR-1b: the form it is answered to now
          if (K[s] != $2) { if ($6 == N[$2]) $6 = N[K[s]]; $2 = K[s]; if ($1 != I[$2]) print $1, I[$2] > BM; $1 = I[$2] } $5 = W[s]; U[s] = 1 }
        else { if ($2 in OFR) print $1, "-" > BM; $3 = "done"; $7 = why($2, $8); $9 = NOW } }
      if ($2 ~ /^assigned:/) { n = substr($2, 10)
        if (n in AS) { U["assigned:" n] = 1; $5 = AS[n] } else if (whole) { $2 = "assigned-over:" n; if ($3 != "done") { $3 = "done"; $7 = "no longer assigned to you"; $9 = NOW } } }
      if ($2 ~ /^review:/) { n = substr($2, 8)   # FP-P1 F-44
        if (n in RV) { U["review:" n] = 1; $5 = RV[n] } else if (whole) { $2 = "review-over:" n; if ($3 != "done") { $3 = "done"; $7 = "no longer asks your review"; $9 = NOW } } }
      if ($2 ~ /^publish:/) { n = substr($2, 9); if (n in PW && $3 == "done" && $5 != PW[n]) $2 = "publish-over:" n; else if (n in PW) { U[$2] = 1; $5 = PW[n] } else if (PR && !(n in PO)) { $2 = "publish-over:" n; if ($3 != "done") { $3 = "done"; $7 = "open no more"; $9 = NOW } } }   # FB-5 C2
      if ($2 ~ /^tell/ && $3 != "done") { if ($2 in TW) { U[$2] = 1; $4 = TH[$2]; $5 = TW[$2] } else { $3 = "done"; $7 = ($2 in TM) ? "merged" : "no longer so"; $9 = NOW } }
      print }
    END { for (i = 1; i <= no; i++) { s = O[i]; if (!(s in U)) print I[K[s]], K[s], "to do", "you", W[s], N[K[s]], "-", NOW, "-" }
      for (i = 1; i <= na; i++) { n = AO[i]; if (!(("assigned:" n) in U) && !(n in QN)) print "B" ++mb, "assigned:" n, "to do", "you", AS[n], "look at #" n " on GitHub", "-", NOW, "-" }
      for (i = 1; i <= np; i++) { n = PN[i]; if (!(("publish:" n) in U)) print "B" ++mb, "publish:" n, "to do", "you", PW[n], "look at #" n " on GitHub", "-", NOW, "-" }
      for (i = 1; i <= nq; i++) { k = TN[i]; if (!(k in U)) print "B" ++mb, k, "waiting", TH[k], TW[k], "-", "-", NOW, "-" }
      for (i = 1; i <= nr; i++) { n = RO[i]; if (!(("review:" n) in U)) print "B" ++mb, "review:" n, "to do", "you", RV[n], "look at #" n " on GitHub", "-", NOW, "-" } }' "$Q/bo" > "$Q/bn" || { lock_free .vid/backlog.lock; exit 1; }
  so_ids; bl_put "$Q/bn"; }
bl_next() { if [ -f "$SO" ]; then cmd_sorted | awk '$1 == "unsorted" { u++ } $1 == "line" { on = ($2 == "todo" && !t); if (on) n = $3 } on && $1 == "title" { t = substr($0, 7) } on && $1 == "do" { d = substr($0, 4) }   # FB-5 A1: the next one is the first to-do
    END { print "next: " (t ? n " · " t " · " d : "none · " (u ? u " not sorted yet" : "nothing is yours now")) }'; return 0; fi
  awk -F'\t' '$3 == "done" { next } { o++ } ($3 != "waiting" && $3 != "aside") || ($2 ~ /^tell/ && $4 == "you") { printf "next: %s · %s · %s · %s\n", $1, $5, $6, $4; f = 1; exit }
  END { if (!f) print "next: none · " (o ? "every open item is waiting or set aside" : "nothing is open") }' "$BL" 2>/dev/null || echo 'next: none · nothing is open'; }
bl_w() { printf '%s' "$1" | tr '\t\n\r' '   ' | sed 's/^ *//; s/ *$//'; }
cmd_backlog() { bl_on || die 'the backlog is ticket mode'"'"'s: there is no .vid/tw/settings here'
  v=${1:-}; [ $# -eq 0 ] || shift
  case $v in
    '') so_text; bl_next; ! manual || { bt=$(sh "$HERE/next-page.sh" text 2>/dev/null) && printf '%s\n' "$bt"; }; return 0 ;;   # FB-5 A1 (S5)
    add) w=$(bl_w "${1:-}"); [ -n "$w" ] || die 'usage — backlog add "<words>" [--who <who>] [--next "<…>"] [--note "<…>"]'; shift; id='' ;;
    set) id=${1:-}; [ $# -ge 3 ] || die 'usage — backlog set <id> [--state <state>] [--who <who>] [--next "<…>"] [--note "<…>"] [--place top|after <id>]'; shift; w='' ;;
    *) die 'backlog, backlog add "<words>" or backlog set <id> …' ;; esac
  bs=''; bw=''; bx=''; bn=''; bp=''
  while [ $# -gt 0 ]; do [ $# -ge 2 ] || die "$1 has no value"; case $1 in
    --who) bw=$(bl_w "$2"); bw=${bw:--} ;; --next) bx=$(bl_w "$2"); bx=${bx:--} ;; --note) bn=$(bl_w "$2"); bn=${bn:--} ;;
    --state) [ "$v" = set ] || die 'an item is added to do'; case $2 in 'to do'|doing|waiting|aside|'done') bs=$2 ;; *) die "'$2' is no state: to do, doing, waiting, aside or done" ;; esac ;;
    --place) [ "$v" = set ] || die 'an item is added at the end'; case $2 in top) bp=top ;; after) [ $# -ge 3 ] || die '--place after <id>'; bp="after $3"; shift ;; *) die '--place top, or after <id>' ;; esac ;;
    *) die "unknown $1" ;; esac; shift 2; done
  bl_lock || exit 1; cat "$BL" 2>/dev/null > "$Q/bo" || :
  if [ "$v" = add ]; then id=B$(awk -F'\t' '$1 ~ /^B[0-9]+$/ && substr($1, 2) + 0 > m { m = substr($1, 2) + 0 } END { print m + 1 }' "$Q/bo")
    { cat "$Q/bo"; printf '%s\town:%s\tto do\t%s\t%s\t%s\t%s\t%s\t-\n' "$id" "$id" "${bw:-you}" "$w" "${bx:--}" "${bn:--}" "$(stamp)"; } > "$Q/bn"; bl_put "$Q/bn"; echo "added $id"; bl_next; return 0; fi
  # the open item of that id, else the newest done one; its line's number in the file
  bi=$(awk -F'\t' -v i="$id" '$1 == i { d = NR; if ($3 != "done") { o = NR } } END { print (o ? o : d) + 0 }' "$Q/bo"); bk=$(sed -n "${bi}p" "$Q/bo" 2>/dev/null)
  br() { lock_free .vid/backlog.lock; die "$*"; }
  [ "$bi" != 0 ] || br "no item $id in the backlog"
  case $id in Q*) [ "$(printf '%s' "$bk" | cut -f3)" != 'done' ] || br "$id is done: its line was closed"
      [ "$bs" != 'done' ] || br "$id is closed by its answer: sh checks/queue.sh answer $id $(ans "$(printf '%s' "$bk" | cut -f2)")" ;; esac
  ba=0; case $bp in after*) x=${bp#after }; [ "$x" != "$id" ] || br "$id cannot stand after itself"; ba=$(awk -F'\t' -v i="$x" '$1 == i && $3 != "done" { n = NR } END { print n + 0 }' "$Q/bo"); [ "$ba" != 0 ] || br "no open item $x in the backlog" ;; esac
  BS=$bs BW=$bw BX=$bx BN=$bn awk -F'\t' -v OFS='\t' -v i="$bi" -v p="${bp%% *}" -v a="$ba" -v NOW="$(stamp)" 'BEGIN { S = ENVIRON["BS"]; W = ENVIRON["BW"]; X = ENVIRON["BX"]; N = ENVIRON["BN"] }
    { if (NR == i) { if (W != "") $4 = W; if (X != "") $6 = X; if (N != "") $7 = N; if (S != "") { if (S == "done") { if ($3 != "done") $9 = NOW } else $9 = "-"; $3 = S } me = $0 }
      else if (S == "doing" && $3 == "doing") $3 = "to do"
      R[NR] = $0 }
    END { R[i] = me; if (p == "top") print me; for (j = 1; j <= NR; j++) { if (j != i || p == "") print R[j]; if (p == "after" && j == a) print me } }' "$Q/bo" > "$Q/bn" || br 'the backlog could not be written'
  [ -z "$bs" ] || so_set "$id"; [ -z "$bp" ] || so_place "$id" ${bp%% *} ${bp#* }
  bl_put "$Q/bn"; echo "set $id"; bl_next; }
# --- FB-5 A1 (S2): the sort of the list into the owner's sections, $Q/sorted, the vid-sort skill's judgement kept: `sorted <UTC>`, then a
# block a line, `line <section> <ids or ->` and its parts, then `release` and `name` lines. This script is its one writer. Its own
# lines in it: `raise <n>`, the calls counted when it was made, and in each block `sum <id> <checksum> <state>`, the item's words
# (every count of days left out) and its state then. The file is not touched as items close: cmd_sorted says what stands now
SO=$Q/sorted
# SOA: awk, with BL the backlog: its open items in order, OI[1..no]; by id, ST state, WH who, WD words, NX next action, NT note, KY key, CK
# checksum; and words(s), the words in s
SOA='function ck(w, s,   i, h, g, c) { gsub(/[0-9]+ days?( ago)?/, "", w); w = w "\001" s; h = 7; g = 11; for (i = 1; i <= length(w); i++) { c = OD[substr(w, i, 1)]; h = (h * 31 + c) % 2147483647; g = (g * 131 + c) % 2147483629 } return h "." g }
  function words(s,   a) { return split(s, a, " ") } function istl(i) { return KY[i] ~ /^tell/ }
  BEGIN { for (i = 1; i < 256; i++) OD[sprintf("%c", i)] = i
    while ((getline l < BL) > 0) { n = split(l, x, "\t"); if (n >= 9 && x[3] == "done" && x[7] == "merged" && x[2] ~ /^tell-task:/) { MD[++nmd] = x[1]; MW[nmd] = x[5]; MA[nmd] = x[9] } if (n < 8 || x[3] == "done") continue; if (!(x[1] in ST)) OI[++no] = x[1]; KY[x[1]] = x[2]; ST[x[1]] = x[3]; WH[x[1]] = x[4]; WD[x[1]] = x[5]; NX[x[1]] = x[6]; NT[x[1]] = x[7]; CK[x[1]] = ck(x[5], x[8]) } }'
NPW=''; SOD=''; so_list() { NPW=1; [ -z "$SOD" ] || return 0; sh "$HERE/next-page.sh" write > /dev/null 2>&1 || :; }   # the panel's list (.vid/face/list.json), never failing the queue; SOD, the raise's in a call: none (call-cost part 6)
# so_ids: the ids bl_sync changed ($Q/bm, `<old> TAB <new>`), followed in the sort; under the backlog's lock. `<old> TAB -`, the offer of automated mode, an item no more: the
# line that held it keeps that id alone, so its number stays unused; its words, which may be the offer's, go, and what else stood in it is to sort again
so_ids() { [ -s "$Q/bm" ] && [ -f "$SO" ] || return 0
  awk -v M="$Q/bm" 'BEGIN { while ((getline l < M) > 0) { split(l, x, "\t"); N[x[1]] = x[2] } }
    $1 == "line" || $1 == "release" || $1 == "name" { off = 0 } off { next }
    $1 == "line" { n = split($3, a, ","); for (i = 1; i <= n; i++) if ((a[i] in N) && N[a[i]] == "-") { print "line", $2, a[i]; print ""; off = 1; next } }
    $1 == "line" { n = split($3, a, ","); o = ""; for (i = 1; i <= n; i++) o = o (i > 1 ? "," : "") ((a[i] in N) ? N[a[i]] : a[i]); print "line", $2, o; next }
    $1 == "sum" && ($2 in N) { $2 = N[$2] } { print }' "$SO" > "$Q/so" || return 0; cmp -s "$Q/so" "$SO" || { put "$SO" < "$Q/so" && BLW=1; }; return 0; }
# so_set <id>: a state set since the sort, the same one too: its `sum` line's state is `-` until the next sort; under the same lock
so_set() { [ -f "$SO" ] || return 0; awk -v I="$1" '$1 == "sum" && $2 == I { $4 = "-" } { print }' "$SO" > "$Q/so" || return 0; cmp -s "$Q/so" "$SO" || { put "$SO" < "$Q/so" && BLW=1; }; return 0; }
# so_place <id> top|after [<id>]: the owner's placing, in the sort too: its line moved among its section's lines and marked `placed`
so_place() { [ -f "$SO" ] || return 0
  awk -v I="$1" -v P="$2" -v X="${3:-}" 'function in_(ids, i,   a, n, j) { n = split(ids, a, ","); for (j = 1; j <= n; j++) if (a[j] == i) return 1; return 0 }
    $1 == "line" { b = ++nb; SEC[b] = $2; D[b] = $3; H[b] = $0; next } $1 == "release" || $1 == "name" { tl = tl $0 "\n"; next } $0 == "" { next }
    !b { hd = hd $0 "\n"; next } $1 == "placed" { PL[b] = 1; next } { T[b] = T[b] $0 "\n" }
    function out(j) { printf "\n%s\n%s%s", H[j], (PL[j] ? "placed\n" : ""), T[j] }
    END { for (j = 1; j <= nb; j++) { if (in_(D[j], I)) m = j; if (X != "" && in_(D[j], X)) at = j }
      printf "%s", hd; if (m) { PL[m] = 1; if (P == "top") { for (j = 1; j <= nb && !bf; j++) if (SEC[j] == SEC[m]) bf = j } else if (at && at != m && SEC[at] == SEC[m]) af = at }
      for (j = 1; j <= nb; j++) { if (j == bf) out(m); if (j != m || (!bf && !af)) out(j); if (j == af) out(m) }
      if (tl != "") printf "\n%s", tl }' "$SO" > "$Q/so" || return 0; cmp -s "$Q/so" "$SO" || { put "$SO" < "$Q/so" && BLW=1; }; return 0; }
# cmd_sorted: the sort as it stands now, read only, the one place its rules are: `sorted <UTC>`, `state sorted|stale|none`, `unsorted <id>`
# for each open item raised or changed since, then each line as it is drawn, `line <section> <n, or -> <ids>` and its parts. A todo line
# counts whole: one changed item takes it; closed, it goes, its number unused; every open item aside or waiting, one of them since the
# sort, it is drawn under later or waiting. After the next call (a raise since) no `new` and no changed line's words
# One of the designs' own lines that waits on the owner's word (its who `you`: a task written in GitHub manual, a take-down to ask again) is under My to do,
# after the sort's, never under Waiting: youl, its line, its first words the title and the rest what to do
YOUL='function youl(i, w, n,   p) { p = match(w, /[;:] /); return "line todo 1." n " " i "\ntitle " (p ? substr(w, 1, p - 1) : w) "\ndo " (p ? substr(w, p + 2) : w) "\nthen it leaves this list by itself once done\n" }'
cmd_sorted() { bl_on || die 'the sort is ticket mode'"'"'s: there is no .vid/tw/settings here'
  [ -f "$SO" ] || { echo 'state none'; awk -F'\t' "$YOUL"'$3 == "done" { if ($7 == "merged" && $2 ~ /^tell-task:/) c = c "line changed - " $1 "\nwhat " $5 ": merged\n"; next } $2 ~ /^tell/ && $4 == "you" { t = t youl($1, $5, ++y); next } $2 ~ /^tell/ { t = t "line waiting - " $1 "\nwho " $4 "\nwhat " $5 "\n"; next } { print "unsorted " $1 } END { printf "%s%s", t, c }' "$BL" 2>/dev/null; return 0; }
  awk -v BL="$BL" -v G="$(cat "$Q/raises" 2>/dev/null || echo 0)" "$SOA$YOUL"'
    function part(b, k,   i) { for (i = 1; i <= np[b]; i++) if (index(P[b, i], k " ") == 1) return substr(P[b, i], length(k) + 2); return "" }
    $1 == "sorted" { at = $2; next } $1 == "raise" { rs = $2; next } $1 == "release" || $1 == "name" { tl = tl $0 "\n"; next } $0 == "" { next }
    $1 == "line" { b = ++nb; SEC[b] = $2; D[b] = $3; next } $1 == "sum" { SC[b, $2] = $3; SS[b, $2] = $4; next } b { P[b, ++np[b]] = $0 }
    END { later = (G + 0 > rs + 0)
      for (b = 1; b <= nb; b++) { n = (D[b] == "-") ? 0 : split(D[b], a, ","); o = 0; stale = 0; off = 0; wt = 0; since = 0; live = ""; num = "-"
        for (j = 1; j <= n; j++) { i = a[j]; if (!(i in ST)) continue; o++; if (SC[b, i] != CK[i]) { stale++; continue }
          live = live (live == "" ? "" : ",") i; s = ST[i]; sub(/ /, "-", s); if (s == "aside" || s == "waiting") { off++; if (s == "waiting") wt++; if (s != SS[b, i]) since = 1 } }
        if (SEC[b] == "todo") { num = "1." (++nt); if (!o || stale) continue; sec = "todo"; ids = live
          if (off == o && since) { sec = wt ? "waiting" : "later"; num = "-" } }
        else { sec = SEC[b]; ids = live; if (n && live == "") continue; if (!n) { ids = "-"; if (sec == "changed" && later) continue } }
        m = split(live, a, ","); for (j = 1; j <= m; j++) IN[a[j]] = 1
        out = out "line " sec " " num " " ids "\n"
        if (SEC[b] == "todo" && sec != "todo") { nt_ = ""; wh_ = ""; for (j = 1; j <= m; j++) { i = a[j]; if (nt_ == "" && NT[i] != "-") nt_ = NT[i]; if (wh_ == "" && WH[i] != "you" && WH[i] != "-") wh_ = WH[i] }   # the first said of its items
          w = part(b, "title")
          if (sec == "waiting") out = out (wh_ == "" ? "" : "who " wh_ "\n") "what " w "\n" (nt_ == "" ? "" : "since " nt_ "\n")
          else out = out "what " w "\nthen " (nt_ == "" ? "put off" : "put off: " nt_) "\n"; continue }
        for (j = 1; j <= np[b]; j++) { if (later && (index(P[b, j], "new ") == 1 || (sec == "changed" && P[b, j] !~ /^placed/))) continue; out = out P[b, j] "\n" } }
      for (j = 1; j <= no; j++) if (!(OI[j] in IN)) { if (istl(OI[j]) && WH[OI[j]] == "you") out = out youl(OI[j], WD[OI[j]], ++nt); else if (istl(OI[j])) out = out "line waiting - " OI[j] "\nwho " WH[OI[j]] "\nwhat " WD[OI[j]] "\n"; else u = u "unsorted " OI[j] "\n" }
      for (j = 1; j <= nmd; j++) if (MA[j] >= at) out = out "line changed - " MD[j] "\nwhat " MW[j] ": merged\n"   # a task merged since the sort
      printf "sorted %s\nstate %s\n%s%s%s", at, (u == "" ? "sorted" : "stale"), u, out, tl }' "$SO"; }
# so_line: the call's one line of the sort
so_line() { cmd_sorted | awk '$1 == "state" { s = $2 } $1 == "unsorted" { u++ } $1 == "line" { on = ($2 == "todo"); if (on) n++ } $1 == "title" && on && t == "" { t = substr($0, 7) }
  END { o = n ? n " thing" (n > 1 ? "s" : "") " for you; first: " t : ""; if (u) o = o (o == "" ? "" : "; ") "not sorted: " u; print (o == "" ? "nothing is yours now" : o) }'; }
# cmd_sorted's one option, --line: so_line alone
# cmd_open: each open item, `<id> TAB <new|changed|moved|same> TAB <state> TAB <who> TAB <words> TAB <its key, what raised it> TAB <next
# action> TAB <note> TAB <the line the last sort gave it, or ->`: changed, its words; moved, its state, set
# since, the same one too; then the counts
cmd_open() { bl_on || die 'the list is ticket mode'"'"'s: there is no .vid/tw/settings here'
  if [ -f "$SO" ]; then cat "$SO"; fi | awk -v BL="$BL" "$SOA"'
    $1 == "line" { b = ++nb; w = $2; if ($2 == "todo") w = w " 1." (++nt); L[b] = w; next } $1 == "placed" { PL[b] = 1 } $1 == "title" && b { TT[b] = substr($0, 7) } $1 == "what" && b && !(b in TT) { WT[b] = substr($0, 6) }
    $1 == "sum" { AT[$2] = b; SC[$2] = $3; SS[$2] = $4 }
    END { for (j = 1; j <= no; j++) { i = OI[j]; if (istl(i)) { nt_++; continue } s = ST[i]; sub(/ /, "-", s); m = !(i in SC) ? "new" : (SC[i] != CK[i]) ? "changed" : (SS[i] != s) ? "moved" : "same"; if (m == "new" || m == "changed") k++; if (m == "moved") v++
        w = "-"; if (i in AT) { b = AT[i]; w = L[b] (PL[b] ? " placed" : "") " · " ((b in TT) ? TT[b] : WT[b]) }
        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n", i, m, ST[i], WH[i], WD[i], KY[i], NX[i], NT[i], w }
      printf "open %d · %d not sorted · %d moved\n", no - nt_, k, v }'; }
# cmd_sort <file|->: the vid-sort skill's sort, taken whole or refused whole, each reason named: an open item in no line or two, an id not
# open, a line with no item where one is owed, a todo not whole. Everything else is a flag, and the sort is written: a length, a word of
# ViD's own in a shown part (all but message and details), more than seven to-dos, an unknown section or part (left out), a line put
# before one the owner placed (written after it). The mark `placed` is carried, and its place; a to-do copied unchanged, put off or
# waiting since, is written where it is drawn; `new` and a changed line's words the last sort said for the same ids are left out, but
# at a sort that corrects it, nothing raised or changed between. The one before is kept as sorted.prev
cmd_sort() { bl_on || die 'the sort is ticket mode'"'"'s: there is no .vid/tw/settings here'
  [ $# -eq 1 ] || die 'usage — sort <file|->'; [ "$1" = - ] || [ -f "$1" ] || die "no file $1"; prog now 'sorting your list'
  if [ "$1" = - ]; then cat; else cat "$1"; fi > "$Q/si"; bl_lock || exit 1
  { sfile INVENTORY.md | awk '$2 == "|" && $1 ~ /^[A-Z][A-Z0-9]*-[0-9]+$/ { print $1 }' || :; } > "$Q/sv"; : > "$Q/sr"; : > "$Q/sf"; [ -f "$SO" ] || : > "$Q/s0"; [ ! -f "$SO" ] || cat "$SO" > "$Q/s0"
  awk -v BL="$BL" -v OLD="$Q/s0" -v IV="$Q/sv" -v RF="$Q/sr" -v FF="$Q/sf" -v NOW="$(stamp)" -v G="$(cat "$Q/raises" 2>/dev/null || echo 0)" "$SOA"'
    function bad(w) { print w > RF } function flag(w) { print "flag: " w > FF }
    function nm(b) { return (b in V) && ((b, "title") in V) ? V[b, "title"] : D[b] }
    function is(b, k) { return ((b, k) in V) && V[b, k] != "" }
    function own(w,   n, a, i, t, o) { o = ""; n = split(w, a, /[^A-Za-z0-9-]+/)
      for (i = 1; i <= n; i++) { t = a[i]; u = t; sub(/-T[0-9]+$/, "", u); if (u in INV || (t ~ /^[QB][0-9]+$/ && t in ST) || (length(t) >= 12 && t !~ /[^0-9a-f]/)) o = o (o == "" ? "" : ", ") t }
      if (w ~ /(^|[^A-Za-z0-9_.\/])\/vid([: ]|$)/) o = o (o == "" ? "" : ", ") "/vid"; return o }
    function shown(b, k, w,   o) { o = own(w); if (o != "") flag(D[b] ": its " k " holds " o ", a word of ViD'"'"'s own: write it in product words") }
    function long(b, k, w, m,   n) { n = words(w); if (n > m) flag(D[b] ": its " k " has " n " words, over " m) }
    BEGIN { while ((getline l < IV) > 0) INV[l] = 1; n = split("todo waiting changed vid later team suggested left-out plan", x, " "); for (i = 1; i <= n; i++) SECS[x[i]] = 1
      n = split("placed title do new what ask about choice choose message then who since details", x, " "); for (i = 1; i <= n; i++) PART[x[i]] = 1
      while ((getline l < OLD) > 0) { split(l, x, " "); if (x[1] == "raise") ORS_ = x[2] + 0
        if (x[1] == "sum") { OSC[x[2]] = x[3]; OSS[x[2]] = x[4] } else if (ob && l != "" && x[1] != "line" && x[1] != "placed" && x[1] != "release" && x[1] != "name") OT[ob] = OT[ob] l "\n"
        if (x[1] == "new" || (x[1] == "what" && osec == "changed")) { n = split(od, y, ","); for (i = 1; i <= n; i++) SAID[y[i], x[1], substr(l, length(x[1]) + 2)] = 1 }
        if (x[1] == "line") { osec = x[2]; n = split(x[3], y, ","); for (i = 1; i <= n; i++) OB[y[i]] = ob + 1 }
        if (x[1] == "line") { ob++; od = x[3]; n = split(od, y, ","); for (i = 1; i <= n; i++) OORD[y[i]] = (x[2] == "todo") ? ob : 0 } if (x[1] == "placed") { n = split(od, y, ","); for (i = 1; i <= n; i++) if (y[i] != "-") OPL[y[i]] = 1 } } }
    { sub(/\r$/, ""); gsub(/\t/, " "); sub(/^ +/, ""); sub(/ +$/, "") } $0 == "" { next }
    $1 == "sorted" || $1 == "raise" || $1 == "sum" { next }
    { r = $0; sub(/^[^ ]+ */, "", r) }
    $1 == "line" { if (!($2 in SECS)) { flag("\"" $2 "\" is no section: the line is left out"); b = 0; next }
      b = ++nb; SEC[b] = $2; d = r; sub(/^[^ ]+ */, "", d); gsub(/ /, "", d); if (d == "") d = "-"; D[b] = d; next }
    $1 == "release" || $1 == "name" { tl = tl $0 "\n"; if ($1 == "release" && own(r) != "") flag("release: it holds " own(r) ", a word of ViD'"'"'s own: write it in product words"); next }
    !($1 in PART) || !b { if (b || !($1 in PART)) flag("\"" $1 "\" is no part of a line: left out"); next }
    $1 == "placed" { PLC[b] = 1; next } r == "" { next }
    { P[b, ++np[b]] = $1 " " r; V[b]; V[b, $1] = r; if ($1 == "ask") { na[b]++; nc[b, na[b]] = 0 } if ($1 == "choice") nc[b, na[b]]++; if (na[b] && ($1 == "choice" || $1 == "message")) AOK[b] = 1
      if ($1 != "message" && $1 != "details") shown(b, $1, r)
      if ($1 == "title" || $1 == "do") long(b, $1, r, 10); if ($1 == "what") long(b, $1, r, 55); if ($1 == "ask") long(b, $1, r, 20); if ($1 == "about") long(b, $1, r, 30); if ($1 == "choice") CH[b, na[b], nc[b, na[b]]] = r; if ($1 == "then") long(b, $1, r, 35) }
    # said(b, k, w): every id of the block had these words there at the last sort
    function said(b, k, w,   n, a, j) { n = split(D[b], a, ","); for (j = 1; j <= n; j++) if (!((a[j], k, w) in SAID)) return 0; return n }
    # oper(b, j): the ask is an operation on staging or production, its choice the owner full words for it: the queue holds it so, or a choice names
    # the target and any other only puts it off
    function oper(b, j,   n, a, i, c, w, t) { n = split(D[b], a, ","); for (i = 1; i <= n; i++) if (KY[a[i]] ~ /^production(-lost)?:/) return 1
      for (c = 1; c <= nc[b, j]; c++) { w = tolower(CH[b, j, c]); if (w ~ /^(put (it|this) off|not (now|yet)|wait|later|no)([^a-z]|$)/) continue; if (t || w !~ /(^|[^a-z])(staging|production|test site|go(es|ing)? live|live (copy|product|site))([^a-z]|$)/) return 0; t = 1 } return t }
    # again: the last sort is over: a call raised since, or an item is new, changed, moved or closed since; else this one corrects it
    function again(   i, j, s) { if (G + 0 > ORS_ + 0) return 1; for (i in OSC) if (!(i in ST)) return 1
      for (j = 1; j <= no; j++) { i = OI[j]; if (istl(i)) continue; s = ST[i]; sub(/ /, "-", s); if (OSC[i] != CK[i] || OSS[i] != s) return 1 } return 0 }
    # off(b): a to-do copied unchanged, every item of it put off or waiting, one of them since the last sort: later or waiting, as it is drawn
    function off(b,   n, a, j, i, s, w, snc, t, o) { n = split(D[b], a, ","); o = OB[a[1]]; if (!o) return ""; for (j = 1; j <= np[b]; j++) t = t P[b, j] "\n"; if (t != OT[o]) return ""
      for (j = 1; j <= n; j++) { i = a[j]; s = ST[i]; if (OB[i] != o || OSC[i] != CK[i] || (s != "aside" && s != "waiting")) return ""; if (s == "waiting") w = 1; if (s != OSS[i]) snc = 1 }
      return snc ? (w ? "waiting" : "later") : "" }
    function setp(b, k, w) { P[b, ++np[b]] = k " " w; V[b, k] = w }
    END { for (b = 1; b <= nb; b++) { if (D[b] == "-") { if (SEC[b] != "changed" && SEC[b] != "vid") bad("a " SEC[b] " line holds no item") }
        else { n = split(D[b], a, ","); for (j = 1; j <= n; j++) { i = a[j]; if (!(i in ST)) bad(i " is not open"); else if (++CN[i] == 2) bad(i " is in two lines") ; if (i in OPL) PLC[b] = 1 } }
        if (SEC[b] == "todo") { nt++; k = ""; if (!is(b, "title")) k = k ", title"; if (!is(b, "do")) k = k ", do"; if (!is(b, "what")) k = k ", what"; if (!is(b, "then")) k = k ", then"; if (!AOK[b]) k = k ", an ask with a choice or a message"
          if (k != "") bad("the todo line " D[b] " lacks " substr(k, 3)) }
        if (na[b] > 2) flag(D[b] ": " (na[b] == 3 ? "three" : na[b]) " asks, over two"); for (j = 1; j <= na[b]; j++) if (nc[b, j] > 3) flag(D[b] ": " (nc[b, j] == 4 ? "four" : nc[b, j]) " choices in one ask, over three")
        for (j = 0; j <= na[b]; j++) if (!oper(b, j)) for (c = 1; c <= nc[b, j]; c++) long(b, "choice", CH[b, j, c], 30) }
      for (j = 1; j <= no; j++) if (!(OI[j] in CN) && !istl(OI[j])) bad(OI[j] " is in no line: " WD[OI[j]])
      if (nt > 7) flag(nt " to-dos, over seven")
      for (b = 1; b <= nb; b++) { if (SEC[b] != "todo" || !PLC[b]) continue; n = split(D[b], a, ","); w = 0; for (j = 1; j <= n; j++) if (a[j] in OPL && OORD[a[j]]) w = OORD[a[j]]; if (!w) continue
        for (c = 1; c < b; c++) { if (SEC[c] != "todo" || PLC[c]) continue; n = split(D[c], a, ","); f = 0; for (j = 1; j <= n; j++) if (OORD[a[j]] && OORD[a[j]] < w) f = 1; if (!f) flag("\"" nm(c) "\" stands before \"" nm(b) "\", which the owner placed") } }
      for (b = 1; b <= nb; b++) { if (SEC[b] != "todo" || (sx = off(b)) == "") continue; SEC[b] = sx; w = V[b, "title"]; n = split(D[b], a, ","); wh = ""; nt_ = ""; for (j = 1; j <= n; j++) { i = a[j]; if (nt_ == "" && NT[i] != "-") nt_ = NT[i]; if (wh == "" && WH[i] != "you" && WH[i] != "-") wh = WH[i] }
        np[b] = 0; if (sx == "waiting") { if (wh != "") setp(b, "who", wh); setp(b, "what", w); if (nt_ != "") setp(b, "since", nt_) } else { setp(b, "what", w); setp(b, "then", "put off" (nt_ == "" ? "" : ": " nt_)) } }
      # a placed to-do in its place: before every line that did not stand before it at the last sort; the first placed first
      for (b = 1; b <= nb; b++) { R[b] = b; W_[b] = 0; if (SEC[b] != "todo") continue; n = split(D[b], a, ","); for (j = 1; j <= n; j++) { if (OORD[a[j]] && (!W_[b] || OORD[a[j]] < W_[b])) W_[b] = OORD[a[j]]; if (a[j] in OPL && OORD[a[j]]) KP[b] = 1 } }
      for (b = 1; b <= nb; b++) if (SEC[b] == "todo") { SL[++ns] = b; if (!KP[b]) Z[++nz] = b }
      while (1) { m = 0; for (b = 1; b <= nb; b++) if (KP[b] && !DN[b] && (!m || W_[b] < W_[m])) m = b; if (!m) break; DN[m] = 1
        for (at = 1; at <= nz; at++) if (!(W_[Z[at]] && W_[Z[at]] < W_[m])) break; for (j = nz; j >= at; j--) Z[j + 1] = Z[j]; Z[at] = m; nz++ }
      for (j = 1; j <= ns; j++) R[SL[j]] = Z[j]
      ag = again()
      printf "sorted %s\nraise %s\n", NOW, G
      for (c = 1; c <= nb; c++) { b = R[c]; if (ag && SEC[b] == "changed" && D[b] == "-" && said(b, "what", V[b, "what"])) continue
        printf "\nline %s %s\n%s", SEC[b], D[b], (PLC[b] ? "placed\n" : "")
        for (j = 1; j <= np[b]; j++) { k = P[b, j]; sub(/ .*/, "", k); w = substr(P[b, j], length(k) + 2); if (ag && (k == "new" || (k == "what" && SEC[b] == "changed")) && said(b, k, w)) continue; print P[b, j] }
        n = split(D[b], a, ","); for (j = 1; j <= n; j++) if (a[j] in ST) { s = ST[a[j]]; sub(/ /, "-", s); print "sum " a[j] " " CK[a[j]] " " s } }
      if (tl != "") printf "\n%s", tl }' "$Q/si" > "$Q/so" || { lock_free .vid/backlog.lock; die 'the sort could not be read'; }
  if [ -s "$Q/sr" ]; then lock_free .vid/backlog.lock; while IFS= read -r l; do echo "ViD queue: the sort is refused — $l" >&2; done < "$Q/sr"; so_line; exit 1; fi
  if [ -f "$SO" ]; then put "$SO.prev" < "$SO" || { lock_free .vid/backlog.lock; exit 1; }; fi
  put "$SO" < "$Q/so" || { lock_free .vid/backlog.lock; exit 1; }; lock_free .vid/backlog.lock; so_list; cat "$Q/sf"; so_line; }
# so_text: My to do, Waiting, Changed and The rest as text (S5), from what stands
so_text() { sl=''; ! manual || sl=.vid/next/lines   # the call's counts, in GitHub manual
  : > "$QW/mt"; [ ! -s .vid/tell/log ] || sh "$HERE/tell.sh" text > "$QW/mt" || :   # the Messages section, after Changed; none while no message was sent
  cmd_sorted | awk -v BL="$BL" -v CL="$sl" -v MT="$QW/mt" "$SOA"'
    BEGIN { while (CL != "" && (getline l < CL) > 0) { split(l, x, "\t"); if (x[1] == "count") C[x[2]] = x[3] }
      M["to-place"] = "in no step yet"; M["added"] = "new in the spec"; M["retired"] = "retired, with the team still"; M["restated"] = "quoted otherwise in a ticket"; M["reset"] = "reset by a change of the spec"; M["unpublished"] = "in no ticket yet"; M["waiting"] = "waiting for your answer" }
    function ids(d) { gsub(/,/, ", ", d); return d == "-" ? "" : " (" d ")" }
    function v(b, k) { return ((b, k) in V) ? V[b, k] : "" }
    function say(h, s,   b, o) { o = ""; for (b = 1; b <= nb; b++) if (SEC[b] == s && (v(b, "what") != "" || v(b, "title") != "")) o = o "  - " (s == "later" && v(b, "then") != "" ? v(b, "then") ": " : "") (v(b, "what") != "" ? v(b, "what") : v(b, "title")) ids(D[b]) "\n"; if (o != "") printf "  %s\n%s", h, o }
    $1 == "state" { st = $2; next } $1 == "unsorted" { U[$2] = 1; nu++; next } $1 == "sorted" || $1 == "release" || $1 == "name" { next }
    { r = $0; sub(/^[^ ]+ */, "", r) }
    $1 == "line" { b = ++nb; SEC[b] = $2; N[b] = $3; D[b] = $4; CT[$2]++; next }
    b { P[b, ++np[b]] = $1 "\t" r; V[b, $1] = r }
    END { if (st == "none" && nu && !CT["todo"]) print "1 My to do: not sorted yet"; else if (!CT["todo"]) print "1 My to do: " (nu ? "nothing sorted; " nu " not sorted yet" : "nothing is yours now")
      else { print "1 My to do (" CT["todo"] ")"
        for (b = 1; b <= nb; b++) { if (SEC[b] != "todo") continue; print N[b] " " v(b, "title") ids(D[b]); if (v(b, "new") != "") print "    new: " v(b, "new"); print "    " v(b, "do"); print "    " v(b, "what")
          for (j = 1; j <= np[b]; j++) { split(P[b, j], x, "\t"); k = x[1]; w = substr(P[b, j], length(k) + 2)
            if (k == "ask") { print "    ? " w; c = 0 } else if (k == "about") print "      " w; else if (k == "choice") print "      " (++c) ". " w
            else if (k == "choose") { n = w; sub(/ .*/, "", n); sub(/^[^ ]+ */, "", w); print "      ViD would choose " n ": " w } else if (k == "message") print "      to send: " w }
          print "    then: " v(b, "then"); if (v(b, "details") != "") print "    details: " v(b, "details") } }
      print "2 Waiting" (CT["waiting"] ? " (" CT["waiting"] ")" : ": none"); for (b = 1; b <= nb; b++) if (SEC[b] == "waiting") print "  - " (v(b, "who") == "" ? "" : v(b, "who") ": ") v(b, "what") (v(b, "since") == "" ? "" : " · since " v(b, "since")) ids(D[b])
      for (b = 1; b <= nb; b++) if (SEC[b] == "changed" && v(b, "what") != "") nch++
      print "3 Changed" (nch ? " (" nch ")" : ": none"); for (b = 1; b <= nb; b++) if (SEC[b] == "changed" && v(b, "what") != "") print "  - " v(b, "what") ids(D[b])
      nx = 4; while ((getline l < MT) > 0) { print (nx == 4 ? "4 " : "") l; nx = 5 }   # as the panel numbers them
      print nx " The rest"; say("what ViD does", "vid"); say("yours later", "later"); say("goes to the team by itself", "team"); say("suggested", "suggested"); say("weighed and left out", "left-out")
      if (nu) print "  not sorted yet: " nu
      if (C["total"]) { o = ""; nk = split("to-place added retired restated reset unpublished waiting", KN, " "); for (j = 1; j <= nk; j++) if (C[KN[j]]) o = o (o == "" ? "" : ", ") C[KN[j]] " " M[KN[j]]; print "  tests not yet with the team: " C["total"] " (" o ")" }
      for (b = 1; b <= nb; b++) { n = split(D[b], a, ","); for (j = 1; j <= n; j++) W[a[j]] = (SEC[b] == "todo") ? N[b] : (SEC[b] == "waiting") ? "Waiting" : (SEC[b] == "changed") ? "Changed" : (SEC[b] == "plan") ? "The plan" : "The rest" }
      if (no) print "  Everything ViD holds (" no "): id, state, who, words, next action, note, where"
      for (j = 1; j <= no; j++) { i = OI[j]; printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\n", i, ST[i], WH[i], WD[i], NX[i], NT[i], ((i in U) || !(i in W)) ? "not sorted yet" : W[i] } }'; }
# v0.26.10.26.7 (R2, R13): the hold's and the compaction question's lines, once; only the sync verb prints them, so a silent
# sync inside ask or answer never marks one seen unprinted
announce() { awk -F'\t' '$1 ~ /^hold:/ { k = $1; sub(/^hold:/, "", k); print "hold " k }' "$Q/items" | while IFS= read -r l; do grep -qxF "$l" "$Q/seen" || { echo "$l" >> "$Q/seen"; echo "$l $(num "hold:${l#hold }")"; }; done
  ! grep -q '^context:window	' "$Q/items" || grep -qx 'context-window' "$Q/seen" || { echo 'context-window' >> "$Q/seen"; echo "context-window $(num context:window)"; }; return 0; }
# dev-side questions, from the round's read: a comment whose first line begins `Question:`, or a role's prefix and `question`
# (never `RM: `), keyed <n>:<k>, k the comment's place; answered by a comment whose first line is `RM: ` and the question's line
# whole (GM-4 F4: one scan in every mode), each issue once: its open, merged, issue or assigned line (an issue assigned to the
# owner beyond the issue read's limit is in the assigned read alone). A known key whose words the team changed takes its new words
# (GM M16: shown again). GitHub manual's records from before the one key form are moved to it first (qmig)
# DR-8.1 (ENGINEERS-WATCH): a question whose first line begins `Question: architecture —` is recorded `asked` at once, in both modes (one
# edited into one too); its record, unanswered, never takes new words
# The testing strategy, part O: one that raises a disputed criterion (lib.sh crit) is recorded `to-read`, in both modes:
# ViD reads it first (cmd_dispute, the verbs ask and sent-back), and once it is the owner's its words are kept as an architecture question's are
# PT-21: `DM: withdrawn "<a question's first line>"` after it on its issue takes it back: recorded `answered`, with no answer, so it leaves the owner's list and
# holds nothing. PD-7: each question's key is a line of .vid/decide/queue/arch when recorded, reworded, answered on GitHub or taken back, so the step decides its ticket again. The same line asked after the withdrawal is a new question
cmd_scan() { qmig;  awk -F'\t' -v Q="$Q/questions" -v CH="$Q/qchg" -v AR="$Q/arch" -v A="$Q/answers" "$QUESF
$CRITF
$WORDF"'BEGIN { while ((getline l < Q) > 0) { split(l, x, "\t"); K[x[1]] = x[3]; KS[x[1]] = x[4] } while ((getline l < A) > 0) { split(l, x, "\t"); X[x[2]] = 1 } while ((getline l < AR) > 0) ON[l] = 1; close(AR); printf "" > CH }
    function due(k, st) { return st != "answered" && !(("question:" k) in X) && !(k in ON) }   # open, and never in arch: recorded by a ViD that held no acceptance for it
    function arch(w) { return index(w, "Question: architecture —") == 1 }
    function nz(w) { w = wkey(w); sub(/[ \r]+$/, "", w); return w }   # what a withdrawal and a question are compared by
    function sc(n, h,   c, i, m, RMS, WD, wd, k, w) { if (n in DONE) return; DONE[n] = 1; m = split(h, c, "\001"); for (i = 1; i <= m; i++) { c[i] = typed(c[i]); if (c[i] ~ /^RM: /) RMS[wkey(c[i])] = 1
          if (index(c[i], "DM: withdrawn \"") == 1) { w = nz(c[i]); if (w ~ /"$/) { WD[nz(substr(w, 16, length(w) - 16))] = i; wd = 1 } } }
        for (i = 1; i <= m; i++) if (isq(c[i])) { k = n ":" i; a = (wkey("RM: " c[i]) in RMS || WD[nz(c[i])] > i) ? "answered" : "seen"
          # PD-5: a record of before, its words in the table form: the same question, its state kept, closed when an answer in the words is there
          if ((k in K) && K[k] != c[i] && wkey(K[k]) == wkey(c[i])) { st = (("question:" k) in X || crit(c[i])) ? KS[k] : (a == "answered") ? a : KS[k]; if (st != KS[k] || due(k, st)) print k >> AR; print k "\t" c[i] "\t" st > CH; K[k] = c[i]; KS[k] = st; continue }
          if (k in K) { if (K[k] != c[i] && !((arch(K[k]) || (crit(K[k]) && KS[k] == "asked")) && KS[k] != "answered" && !(("question:" k) in X))) { st = a; if (!(("question:" k) in X)) { if (a != "answered" && (arch(c[i]) || crit(c[i]))) st = crit(c[i]) ? "to-read" : "asked"; print k >> AR } print k "\t" c[i] "\t" st > CH }
            else if (K[k] == c[i] && a == "answered" && KS[k] != "answered" && !crit(c[i]) && !(("question:" k) in X)) { print k "\t" c[i] "\t" a > CH; print k >> AR }   # PD-7: answered on GitHub by hand
            else if (K[k] == c[i] && due(k, KS[k])) print k >> AR; continue }
          if (a == "seen") { if (arch(c[i]) || crit(c[i])) a = crit(c[i]) ? "to-read" : "asked"; print k >> AR } print k "\t" n "\t" c[i] "\t" a >> Q }
        # those on record: at its place still, or its comment gone and those after it one place lower
        if (wd) for (k in K) if (index(k, n ":") == 1 && k ~ /:m?[0-9]+$/ && KS[k] != "answered" && !(("question:" k) in X)) { w = K[k]; i = substr(k, length(n) + 2) + 0; if (c[i] != w) { if (isq(c[i]) && !arch(w) && !crit(w)) continue; i -= (i > 0) }
          if (WD[nz(w)] > i) { print k "\t" w "\tanswered" > CH; print k >> AR } } }
    $1 == "open" { sc($2, $10) } $1 == "merged" { sc($2, $6) } $1 == "issue" || $1 == "assigned" { sc($2, $4) }' "$RD" 2>/dev/null
  [ -s "$Q/qchg" ] || return 0; awk -F'\t' -v OFS='\t' -v CH="$Q/qchg" 'BEGIN { while ((getline l < CH) > 0) { split(l, x, "\t"); W[x[1]] = x[2]; A[x[1]] = x[3] } }
    ($1 in W) { $3 = W[$1]; if (A[$1] == "answered") $4 = "answered"; else if (A[$1] == "asked" || A[$1] == "to-read") $4 = A[$1]; else if ($4 == "answered" || $4 == "to-read") $4 = "seen" } { print }' "$Q/questions" > "$Q/qq" && put "$Q/questions" < "$Q/qq"; }
# qmig (GM-4 F4): GitHub manual's question records from before the one key form (<n>:<k>, k the place among the issue's questions,
# with :q and + forms for a collision) moved to it (k the comment's place), once, with the read's help: each record found on its
# issue by its words, at its own place first; one the read does not hold keyed <n>:m<k>, so no comment's place takes it. A grade's key (<n>:g<row>) has
# no old form, and a project that began in GitHub auto (qauto) had no other than the one form: those stay as they are. .vid/decide/queue/keyform
# records that it was done. qmback puts back, at any scan and in both modes, the keys an earlier ViD moved wrongly so, whatever else still holds the old one
qauto() { [ "$(sed -n 's/^setup-answered key=github-mode value="\([a-z]*\)".*/\1/p' .vid/plan/setup 2>/dev/null | head -n 1)" != manual ]; }
qmig() { qmback; [ ! -f "$Q/keyform" ] && manual && [ -f "$RD" ] || return 0; _qa=0; ! qauto || _qa=1
  awk -F'\t' -v au="$_qa" "$QUESF$WORDF"'   # FP-P3 R6: lib.sh isq, the one question test
    function sc(n, h,   c, i, m) { if (n in DONE) return; DONE[n] = 1; m = split(h, c, "\001"); for (i = 1; i <= m; i++) if (isq(c[i])) { w = wkey(c[i]); AT[n ":" i] = w; if (!((n SUBSEP w) in P)) P[n SUBSEP w] = n ":" i } }
    FILENAME == ARGV[1] { if ($1 == "open") sc($2, $10); else if ($1 == "merged") sc($2, $6); else if ($1 == "issue" || $1 == "assigned") sc($2, $4); next }
    { k = $1; n = $2; w = wkey($3); nk = (index(k, n ":g") == 1 || ((k in AT) && AT[k] == w)) ? k : ((n SUBSEP w) in P) ? P[n SUBSEP w] : au ? k : n ":m" substr(k, length(n) + 2); if (nk in U) nk = nk "+"; U[nk] = 1; print k "\t" nk }' "$RD" "$Q/questions" > "$Q/qm" || return 0
  keymv "$Q/qm"; date -u '+%Y-%m-%dT%H:%M:%SZ' > "$QW/km" && put "$Q/keyform" < "$QW/km" || exit 1; }
# qmback: <n>:m<k> back to <n>:<k>, a grade's always, the others where the project began in GitHub auto. The same question recorded again at its own
# place since, and not answered there, is that one: its record goes, and its Q line. Another one there, or one answered twice: both stay as they are
qmback() { grep -qE '^[0-9]+:m[g0-9]' "$Q/questions" 2>/dev/null || return 0; _qa=0; ! qauto || _qa=1; : > "$QW/kg"
  awk -F'\t' -v au="$_qa" -v A="$Q/answers" -v G="$QW/kg" "$WORDF"'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 } } FNR == 1 { ps++ } ps == 1 { W[$1] = $3; next }
    { k = $1; p = length($2) + 2; if (substr(k, p, 1) != "m" || !(au || substr(k, p + 1, 1) == "g")) next; nk = $2 ":" substr(k, p + 1)
      if (nk in W) { if (wkey(W[nk]) != wkey($3) || (("question:" nk) in D)) next; print nk > G } print k "\t" nk }' "$Q/questions" "$Q/questions" > "$QW/kb" || return 0
  [ -s "$QW/kb" ] || return 0; keymv "$QW/kb" "$QW/kg"; }
# keymv <map, `<key> TAB <its new key>` a line> [<file of keys whose record goes first>]: a question's key changed in every record that holds it: the question,
# its Q line, its answer and what was taken back, the backlog, the doors, the moves, arch, waited, .vid/next/questions, its dispute's file, the drafts' and the
# handed changes' for:, the requests' for:, requested-dispute. No line is added or lost in answers or arch, which .vid/decide/ruled counts. Not renamed: what
# goes by the Q number or the item (asking, unsaid, sorted, the ruled questions' folders), and what each read or sync writes anew. The question last, so a call
# cut off does the rest again
keymv() { awk -F'\t' '$1 != $2' "$1" > "$QW/kv"; [ -s "$QW/kv" ] || return 0; : > "$QW/kd"; [ -z "${2:-}" ] || cat "$2" > "$QW/kd"
  # kv_ <file> <the field holding the bare key, or 0> [one]: written again only when a key in it changed; elsewhere a field that is question:<key>, alone or in a list; one: a line once
  kv_() { [ -s "$1" ] || return 0; awk -F'\t' -v OFS='\t' -v M="$QW/kv" -v GF="$QW/kd" -v c="$2" -v one="${3:-}" -v ids="$([ "$1" != "$Q/ids" ] || echo 1)" -v qs="$([ "$1" != "$Q/questions" ] || echo 1)" '
      BEGIN { while ((getline l < M) > 0) { split(l, x, "\t"); K[x[1]] = x[2] } while ((getline l < GF) > 0) G[l] = 1 }
      function re(s,   o, k) { o = ""; while (match(s, /question:[0-9]+:[A-Za-z0-9.+:-]+/)) { k = substr(s, RSTART + 9, RLENGTH - 9); o = o substr(s, 1, RSTART + 8) ((k in K) ? K[k] : k); s = substr(s, RSTART + RLENGTH) } return o s }
      (qs && ($1 in G)) || (ids && index($1, "question:") == 1 && (substr($1, 10) in G)) { next }
      { if (c && ($c in K)) $c = K[$c]; for (i = 1; i <= NF; i++) if (index($i, "question:") && $i ~ /^(for:)? *[a-z]+:[^ ,]+( *, *[a-z]+:[^ ,]+)*$/) { z = re($i); if (z != $i) $i = z } if (!one || !s[$0]++) print }' "$1" > "$QW/kn" || exit 1
    cmp -s "$QW/kn" "$1" || put "$1" < "$QW/kn" || exit 1; }
  # a file per question: all aside first, as one's new name may be another's old one; a file there already under the new name stands
  while IFS=$TAB read -r _ko _kn; do _kf=$Q/dispute/${_ko%%:*}-${_ko#*:}; [ ! -f "$_kf" ] || mv -f "$_kf" "$Q/dispute/.to-${_kn%%:*}-${_kn#*:}" || exit 1; done < "$QW/kv"
  for _kf in "$Q/dispute"/.to-*; do [ -f "$_kf" ] || continue; _kt=$Q/dispute/${_kf##*/.to-}; if [ -f "$_kt" ]; then rm -f "$_kf"; else mv -f "$_kf" "$_kt" || exit 1; fi; done
  for _kf in "$Q/ids" "$Q/answers" "$Q/answers-back" "$Q/backlog" "$Q/doors" "$Q/moves" "$Q/bk" "$Q/seen"; do kv_ "$_kf" 0; done
  for _kf in "$Q/arch" "$Q/waited" .vid/next/questions; do kv_ "$_kf" 1; done; for _kf in "$D"/requested-dispute-*; do kv_ "$_kf" 3; done
  for _kf in "$D"/drafts/*/for .vid/tw/changes/*/*/draft/for; do kv_ "$_kf" 0 one; done; for _kf in .vid/tw/asks/*/request; do kv_ "$_kf" 0; done; kv_ "$Q/questions" 1; }
# rdhas <n>: the call's read holds a line for issue or pull request <n> (open, merged, issue or assigned)
rdhas() { awk -F'\t' -v n="$1" '($1 == "open" || $1 == "merged" || $1 == "issue" || $1 == "assigned") && $2 == n { f = 1 } END { exit !f }' "$RD" 2>/dev/null; }
# qcur <n>:<k>: the question at that place in the call's read, as the scan reads it, its words as typed; exit 1 when the read holds none there
qcur() { awk -F'\t' -v n="${1%%:*}" -v k="${1#*:}" "$QUESF$WORDF"'($1 == "open" && $2 == n && h == "") { h = $10 } ($1 == "merged" && $2 == n && h == "") { h = $6 } (($1 == "issue" || $1 == "assigned") && $2 == n && h == "") { h = $4 }
    END { m = split(h, c, "\001"); if (k + 0 < 1 || k + 0 > m) exit 1; x = typed(c[k + 0]); if (!isq(x)) exit 1; print x }' "$RD" 2>/dev/null; }
wsame() { WA=$1 WB=$2 awk "$WORDF"'BEGIN { exit wkey(ENVIRON["WA"]) != wkey(ENVIRON["WB"]) }'; }   # two lines are the same words, in either form
qn() { awk -F'\t' -v q="$1" '$2 == q { print $1; exit }' "$Q/ids"; }
# kn <line>: a finding's line among the known ones; KT, for the answer's last field, says whether this answer put it there (cmd_back reads it)
KT=''; kn() { if grep -qxF -- "$1" .vid/tw/known-findings 2>/dev/null; then KT="known before: $1"; else echo "$1" >> .vid/tw/known-findings; KT="known: $1"; fi; }
# tkeep <key>: the line `<Q<n>> TAB <title> TAB <its asks>` of the item as the sort shows it now, into $QW/tl: rec adds it to $Q/titles with the answer (DELIVERY-PAGES-SPEC D5), since
# the sort drops an item once it closes. A finding of a ticket is its group's item. Nothing here fails an answer: an item the sort does not show has no line, and one that cannot be written is left out
tkeep() { [ -f "$SO" ] || return 0; _tq=$(num "$1"); [ -n "$_tq" ] || case $1 in finding:*) _tq=${1#finding:}; _tq=$(num "findings:${_tq%%:*}") ;; esac; [ -n "$_tq" ] || return 0
  ( cmd_sorted ) 2>/dev/null | awk -v I="$_tq" '$1 == "line" { on = 0; n = split($4, a, ","); for (i = 1; i <= n; i++) if (a[i] == I) on = 1; next } on { v = substr($0, length($1) + 2); gsub(/\t/, " ", v) }
    on && ($1 == "title" || ($1 == "what" && t == "")) { t = v } on && $1 == "ask" { q = q (q == "" ? "" : " ") v } END { if (t != "") print I "\t" t "\t" q }' > "$QW/tl" 2>/dev/null || :; return 0; }
rec() { printf '%s\t%s\t%s\t%s\t%s\t%s%s\n' "$(stamp)" "$1" "$2" "$3" "$4" "$5" "${6:+$TAB$6}" >> "$Q/answers"; ev "queue-answered what=${1%%:*} by=$4"
  [ ! -s "$QW/tl" ] || { { cat "$QW/tl" >> "$Q/titles"; } 2>/dev/null || :; rm -f "$QW/tl"; }
  for _qf in "$Q/unsaid" "$Q/asking"; do [ ! -s "$_qf" ] || { grep -vxF -e "$(num "$1")" "$_qf" > "$QW/us" || :; put "$_qf" < "$QW/us" || :; }; done; }   # PT-14: answered, it is named at no wait and frees the place; one that could not be written fails no answer: the wait names only what is still open
# unblk <n>: the blocked label off when no question of <n> is unanswered, a ticket and its pull requests judged as one (lib.sh QTKF): off <n>, and off the
# others of them the read shows it on. 0 taken off, 1 a question stands, 2 it could not be taken off (the verb `unblock <n>`, checks/tell.sh's); unblock,
# the same after an answer, never failing it
unblk() { _ub=$(awk -F'\t' -v n="$1" -v R="$RD" -v Q="$Q/questions" -v A="$Q/answers" -v PX="$(skey labels-prefix)" "$QTKF
$BLKL"'BEGIN { qtk(R, Q, A); t = qof(n); if (t in OQ) exit 1; print n
      while ((getline l < R) > 0) { split(l, x, "\t"); if (x[2] != n && !S[x[2]] && qof(x[2]) == t && blkl(x[1] == "issue" ? x[3] : x[1] == "open" ? x[6] : "", PX) != "") { S[x[2]] = 1; print x[2] } } }') || return 1
  _uf=0; for _un in $_ub; do sh "$HERE/github.sh" label "$_un" --remove blocked > /dev/null 2>&1 || _uf=2; done; return $_uf; }
unblock() { unblk "$1" || true; }
# v0.26.10.28.8: who answered — owner (the default: the owner's own words), RM (from the spec),
# delegate (RM in the owner's place, in automated mode), or stand-in (the round's, for an absent answerer), recorded as
# given; what is the owner's alone refuses every one but the owner
# EW-4.5: a watch finding's ruling word and later's stage are its operands, a question finding's answer none
# GM-4 K6: wcheck <key> <the answer…>: every owner's answer carries the owner's words, the arguments after its own operands (a
# question's there, a held row's letter and b's N, a finding's number and ruling, a stage finding's later and its M, a lost
# production's known and its commit, every other kind's one); none refused. Only an answer --by delegate, RM or stand-in is not
# the owner's (an answer in the owner's place is recorded as one)
wcheck() { _k=$1; shift; case $_k in own:*) _n=0 ;; question:*) _n=0; [ "${1:-}" != there ] || _n=1; ! crq "$_k" || _n=$((_n + 1)) ;; held:*) _n=1; [ "${1:-}" != b ] || _n=2 ;;
    findings:*|finding:*|production-lost:*) _n=2 ;; watch:*) case ${1:-} in fix|row|known|no|incorporate|keep) _n=1 ;; later) _n=2 ;; *) _n=0 ;; esac ;; stage:*) _n=1; case ${1:-} in later|act) _n=2 ;; esac ;; *) _n=1 ;; esac; ! isoffer "$_k" || _n=1
  [ $# -gt "$_n" ] || die "the answer to $QT needs the owner's words"; shift "$_n"
  [ -n "$(printf '%s' "$*" | tr -d ' \t\n')" ] || die "the answer to $QT needs the owner's words"; }
# adec <key> [--form <n>] yes|no|leave "<words>" (ADR-1b): the answer to a question on the architecture, the owner's alone, to the
# words of one form (1 with none named): recorded with it, or refused and recorded nowhere, the question shown as it stands. A yes lands in the
# same call (architecture.sh land), or keeps and lands once what it waits for is over; QT carries what came of it to the answer's last line
adec() { k=$1; shift; _fn=$(odec "$k"); _fa=1; case $BY in RM|stand-in) die "$QT is a question on the architecture: the owner's alone (no --by $BY)" ;; esac
  [ "${1:-}" != --form ] || { _fa=${2:-}; [ $# -ge 2 ] && shift 2 || shift; case $_fa in ''|*[!0-9]*) die 'usage — answer Q<n> [--form <n>] yes|no|leave "<words>"' ;; esac; }
  _fq=$(o_items | awk -F'\t' -v k="$k" '$1 == k { print $3 }'); [ -n "$_fq" ] || die "$QT is answered already, or withdrawn"
  [ "$_fa" = "$_fn" ] || { cmd_sync > /dev/null; die "$QT's words are not the ones form $_fa had: it stands at form $_fn, shown again, nothing recorded — $_fq · answer --form $_fn yes, no or leave \"<words>\""; }
  v=${1:-}; [ $# -eq 0 ] || shift; case $v in yes|no|leave) ;; *) die "$QT takes yes, no or leave, with the owner's words; words that correct its text are its next form (ask decision … --at $k)" ;; esac
  w=$(printf '%s' "$*" | tr '\t\n\r' '   '); [ -n "$(printf '%s' "$w" | tr -d ' ')" ] || die "the answer to $QT needs the owner's words"
  case $v in yes) o=yes ;; no) o='no, the team puts it back' ;; *) o='left out of the architecture' ;; esac; rec "$k" "$v" "$w" "$BY" "$o" "form $_fn"
  case $v in yes) sh "$HERE/architecture.sh" land "$k" > "$QW/land" 2>&1 || landing_recover; cat "$QW/land"; _l=$(grep -v '^[[:space:]]*$' "$QW/land" | tail -n 1); QT="$QT · ${_l:-its landing was stopped: sh checks/architecture.sh land $k goes on}" ;;
    no) _l=$(sh "$HERE/architecture.sh" owed --answered | grep " $k: " || :); [ -z "$_l" ] || { printf '%s\n' "$_l"; QT="$QT · $_l"; } ;; esac; }
# The testing strategy, part C: a clear high or medium finding becomes a row without a question. prn: the PRD's items in force, less those of a
# later phase, an id a line; fs1 <N>: the stage's first candidate whose S1 was read; CLR: the three parts of ViD's words, as one pattern
prn() { sh "$HERE/prd.sh" --effective PRD.md 2>/dev/null | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); sub(/AMENDED$/, "", k); for (i = 2; i <= NF; i++) if ($i ~ /phase:[ \t]*later/) next; if (k ~ /^[A-Z]+-[0-9]+$/) print k }'; }
fs1() { ls "$D/stage/$1" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | while read -r _c; do [ ! -f "$D/stage/$1/$_c/s1done" ] || { echo "$_c"; break; }; done; }
CLR='^breaks [A-Z]+-[0-9]+( \([0-9]+\))?: [^|]*[^| ] *[|] *no row: [^|]*[^| ] *[|] *no answer against'
# byspec <key> <the finding's line> <words>: why this finding is the owner's and not ViD's to rule `row`, or nothing
byspec() { _bl=${2#finding: }; case $1 in finding:*) ;; stage:*:case:*|stage:*:moved:*) echo 'it is no finding of the stage'"'"'s grade or walk at its first candidate'; return 0 ;; stage:*) [ "$_bl" != "$2" ] || { echo 'a line of the grade is settled by ViD through same alone'; return 0; } ;; *) echo 'no such finding'; return 0 ;; esac
  case $_bl in 'bug high — '*|'bug medium — '*|'rule high — '*|'rule medium — '*) ;; *) echo 'its rank is neither high nor medium'; return 0 ;; esac
  ! awk -F'\t' -v k="$1" '$2 == k && $5 != "RM" { f = 1 } END { exit !f }' "$Q/answers" || { echo 'it was ruled already, and not by ViD'; return 0; }
  case $1 in stage:*) _bc=${1#stage:}; _bn=${_bc%%:*}; _bc=${_bc#*:}; [ "${_bc%%:*}" = "$(fs1 "$_bn")" ] && [ "${_bc%%:*}" = "$(snc "$_bn")" ] || { echo "the stage is past its first candidate whose grade was read, so it is asked with your recommendation, and that working on it repeats the stage's end"; return 0; } ;; esac
  printf '%s\n' "$3" | grep -Eq "$CLR" || { echo 'the words must be "breaks <id>[ (<n>)]: <how> | no row: <the nearest row read, or none near> | no answer against"'; return 0; }
  _bi=${3#breaks }; _bi=${_bi%%[: ]*}; prn | grep -qx "$_bi" || echo "$_bi is no item of the PRD in force now"; }
# PD-11: waits_ <key> <the finding's line> <its stage, not closed> <words>: a finding that came once the work was accepted, no harm and no broken promise by ViD's
# reading, set aside: it joins the one review at its stage's end (cmd_blockers), with no door line and no question before it. Refused, nothing recorded
waits_() { [ -n "$3" ] && ! grep -q "^stage-closed $3 " "$HAND" 2>/dev/null || die "$1 can wait for no stage's end: it is in no step of a stage still open; nothing recorded"
  case $1 in finding:*) _wt=${1#finding:}; accd "${_wt%%:*}" || die "#${_wt%%:*} is not accepted yet: a finding waits only once the work is; rule it row, known or no; nothing recorded" ;;
    stage:*:case:*|stage:*:moved:*) die "$1 is the owner's: row, no, known or later <M>; nothing recorded" ;; *) case $2 in 'finding: '*) ;; *) die "$1 is a line of the grade, a requirement not kept: it does not wait; nothing recorded" ;; esac ;; esac
  [ -n "$(printf '%s' "$4" | tr -d ' \t\n')" ] || die 'waits "<why it is no harm and breaks no promise>"'
  ! awk -F'\t' -v k="$1" '$2 == k { v = $3 } END { exit (v == "") }' "$Q/answers" || die "$1 was ruled already; nothing recorded"
  _wm=$(nextst "$3"); rec "$1" waits "$(printf '%s' "$4" | tr '\t\n' '  ')" "$BY" "waits for the end of stage $3: $(printf '%s' "$2" | tr '\t\n' '  ')"; case $1 in finding:*) _wt=${1#finding:}; _wk="findings:${_wt%%:*} ${_wt#*:}" ;; *) _wk=$1 ;; esac
  echo "waits $1 — ${2#finding: } ($4) · $([ -n "$_wm" ] && echo "for stage $_wm, chosen at stage $3's end" || echo "stage $3 is the last: asked at its end, to work on it then or leave it a known limit") · to have it now instead: answer $_wk row \"<the owner's words>\""; }
# dfit <n> "<files it may hold>": what in draft <n> makes it the owner's to answer, or nothing: a file beside those, a deletion, a design file,
# a map, a line of the spec taken out or changed, a row reset, reached or made a record, a review that is not none, a row that waits for a
# signature or for the owner's word on a limit nobody set
dfit() { X=$D/drafts/$1; for _f in deleted design map; do [ ! -e "$X/$_f" ] || { echo "it holds more than new rows ($_f)"; return 0; }; done; [ -f "$X/files/INVENTORY.md" ] || { echo 'it adds no row'; return 0; }
  for _f in $(ls "$X/files"); do case " $2 " in *" $_f "*) ;; *) echo "it changes $_f"; return 0 ;; esac
    [ "$_f" = NOTES.md ] || ! git show "$(cat "$X/base"):$_f" 2>/dev/null | diff - "$X/files/$_f" | grep -q '^<' || { echo "it changes or takes out a line of $_f"; return 0; }; done
  awk -F'\t' '$1 != "added" { x = 1 } { n++ } END { exit !(n && !x) }' "$X/sets" || { echo 'it does more than add rows (a row reset, reached or made a record)'; return 0; }
  [ "$(tr -d ' \t\n' < "$X/review")" = none ] || { echo 'its review found something'; return 0; }
  _f=$(git show "$(cat "$X/base"):INVENTORY.md" 2>/dev/null | diff - "$X/files/INVENTORY.md" | sed -n 's/^> .*[|][ \t]*[Oo][Ww][Ee][Dd]:[ \t]*sign-off[^a-z].*/a row of it waits for a signature/p; s/^> .*[|][ \t]*[Oo][Ww][Ee][Dd]:[ \t]*owner-decision.*/a row of it holds a limit nobody set/p' | head -n 1); [ -z "$_f" ] || echo "$_f"; }
# dspec <n>: why draft <n> is not ViD's to land by the spec, or nothing: every key it answers was ruled by ViD, and dfit. Another kind of key
# ViD itself may rule is a line of the case, dfit's conditions holding for it as they stand
dspec() { X=$D/drafts/$1; [ -s "$X/for" ] || { echo 'it names no finding it answers'; return 0; }
  while IFS= read -r _k; do case $_k in '') ;;
      finding:*|stage:*) awk -F'\t' -v k="$_k" '$2 == k { v = $3; w = $4; b = $5 } END { print b "|" v "|" w }' "$Q/answers" | grep -Eq "^RM[|](row|fix)[|]${CLR#^}" || { echo "$_k was not ruled by ViD from the spec"; return 0; } ;;
      # the testing strategy, part K: a part of a row that only a deploy gate shows, its new row: deploy-owed rows alone, the first row as it is
      later:*) printf '%s\n' "$_k" | grep -Eq '^later:[A-Z][A-Z0-9]*-[0-9]+:([(][0-9]+[)]|\[[0-9]+\])+$' || { echo "$_k names no part of a row, as later:ROW-7:[3]"; return 0; }
        ! awk '{ print $2 }' "$X/sets" | while read -r _r; do grep "^$_r " "$X/files/INVENTORY.md" | grep -Eq '[|] *owed: paid by /vid deploy gate [123]' || echo "$_r"; done | grep -q . || { echo 'it adds a row no deploy gate pays'; return 0; } ;;
      *) echo "$_k is no finding ViD ruled"; return 0 ;; esac; done < "$X/for"; dfit "$1" 'INVENTORY.md GRADING-CHECKLIST.md NOTES.md'; }
# dact <n> <an act answer's key>: why draft <n> is not landed by what the owner themselves chose there (part D), or nothing, their words then in $QW/aw: each
# finding it answers named in one such answer, its file PRD.md with that answer's one row in their words (and the append's own review line, when it found nothing), PLAN.md with its rows' moves alone, and dfit
dact() { X=$D/drafts/$1; _l=${2#stage:}; _l=${_l%:lows}; _l=$D/stage/${_l%%:*}/${_l#*:}/lows; [ -s "$X/for" ] || { echo 'it names no finding it answers'; return 0; }; [ -f "$_l" ] || { echo "there is no such review, $2"; return 0; }
  rm -f "$QW/aw"; awk -F'\t' -v k="$2" '$2 == k && $5 == "owner" && $3 ~ /^act [0-9]/' "$Q/answers" > "$QW/acts"; while IFS=$TAB read -r _at _ak _av _aw _ab _ao; do printf '%s\n' "${_av#act }" | tr ',' '\n' | awk -F'\t' -v L="$_l" '{ N[$1] = 1 } END { while ((getline l < L) > 0) { split(l, x, "\t"); if (x[1] in N) print x[2] } }' > "$QW/ak"
    grep . "$X/for" | grep -qvxF -f "$QW/ak" || { printf '%s\n' "$_aw" > "$QW/aw"; printf '%s\n' "$_ao" | sed -n 's/.* into stage \([0-9]*\)$/\1/p' > "$QW/am"; }; done < "$QW/acts"
  [ -f "$QW/aw" ] || { echo "it answers a finding the owner did not choose in one answer of theirs to $2"; return 0; }; _am=$(cat "$QW/am"); _w=$(dfit "$1" "INVENTORY.md GRADING-CHECKLIST.md NOTES.md PRD.md${_am:+ PLAN.md}"); [ -z "$_w" ] || { echo "$_w"; return 0; }
  _a=''; if [ -f "$X/files/PRD.md" ]; then git show "$(cat "$X/base"):PRD.md" | diff - "$X/files/PRD.md" | sed -n 's/^> //p' | grep -v -e '^[[:space:]]*$' -e '^### ' -e '^```' | awk '!r && /^review: delta, (round [0-9]+, )?0 findings?[ \t]*$/ { r = 1; next } { print }' > "$QW/pa" || :   # one review line of an append that found nothing, which the hook asks of every append
    _a=$(awk -v WF="$QW/aw" 'BEGIN { getline w < WF } { n++ } /^A-[0-9]+ [|]/ && index($0 " |", " | A: " w " |") { a = $1 } END { if (n == 1) print a }' "$QW/pa"); [ -n "$_a" ] || { echo 'it changes PRD.md by more than that answer, in the words given'; return 0; }; fi
  [ -n "$_am" ] || return 0; { [ ! -f "$X/files/PLAN.md" ] || git show "$(cat "$X/base"):PLAN.md" | diff - "$X/files/PLAN.md" | sed -n 's/^> //p'; } | sort > "$QW/pm"
  awk -F'\t' -v m="$_am" -v a="$_a" '{ print $2 " | moved: STAGE-" m " " a }' "$X/sets" | sort | cmp -s - "$QW/pm" || echo "its rows are not all moved to stage $_am, where the work was said to go, or PLAN.md changes otherwise"; }
# The testing strategy, part O: a disputed criterion. Its record, $Q/dispute/<n>-<k>, made as it becomes the owner's: criterion, its row; line and new-line,
# the row's whole line now and with ViD's new words; now and new, those words; other-id, other-line, other-now and other the same of the criterion or
# PRD item its proof names; recommend; example. crat <n>:<k>: its state, exit 1 for another question; crq <key>: it is the owner's, or was
crat() { awk -F'\t' -v i="$1" "$CRITF"'$1 == i && crit($3) { print $4; f = 1; exit } END { exit !f }' "$Q/questions"; }
crq() { _cq=${1#question:}; [ "$_cq" != "$1" ] && [ -f "$Q/dispute/${_cq%%:*}-${_cq#*:}" ]; }
# crline <id>: an item's line as it stands: a row's, an attack row's or a rule's in INVENTORY.md, else the PRD's in force; crwords: the words of such lines that
# are its criterion, the line with those taken out first (stdin, `<the rest> TAB <the words>`)
crline() { awk -F'|' -v r="$1" 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s } /^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } b && (tr($1) == r || tr($2) == r) { print; exit }' INVENTORY.md | grep . || sh "$HERE/prd.sh" --effective PRD.md 2>/dev/null | awk -F'|' -v r="$1" '{ k = $1; gsub(/[ \t]/, "", k); sub(/AMENDED$/, "", k) } k == r { print; exit }'; }
crwords() { awk '{ n = split($0, f, /[ \t]*[|][ \t]*/); c = (f[1] ~ /^(ROW|HOS)-[0-9]+$/) ? 6 : (f[1] ~ /^(hostility|rule|difference|exception|suppression|seam)$/) ? 3 : 0
    if (!c) { sub(/^[^|]*[|] */, ""); print "-\t" $0; next } r = ""; w = f[c]; for (i = 1; i <= n; i++) if (i > c && index(f[i], "cases:") == 1) w = w " | " f[i]; else if (i != c) r = r f[i] " | "; print r "\t" w }'; }   # its numbered cases too; a PRD item: the whole of it
# cmd_dispute <n>:<k> <file> (the verb ask, for such a line): ViD's reading of it, a file of the lines recommend: loosen|stands — <why>, example: <one, in
# product words>, new: <the criterion's line, whole, its new words in place> and, when the proof is another criterion or a PRD item, other: <that
# one's line, whole, as it reads if it gives way instead>. Each differs from the line now in the criterion's words alone, so the yes covers no more
cmd_dispute() { _i=$1; _f=${2:-}; case $(crat "$_i") in to-read) ;; asked) die "#$_i is the owner's already" ;; *) die "#$_i is closed: a line answered or sent back is not asked again; a new proof is a new line" ;; esac
  [ -f "$_f" ] || die "#$_i is a disputed criterion: usage — ask $_i <file>, your reading of it: recommend: loosen|stands — <why>, example:, new: and, when its proof is another item, other:"
  _l=$(awk -F'\t' -v i="$_i" '$1 == i { print $3; exit }' "$Q/questions"); _r=$(awk -v l="$_l" "$CRITF"'BEGIN { print crow(l) }'); _b=${_r%-T[0-9]*}; _p=$(awk -v l="$_l" 'BEGIN { sub(/^Question: criterion — [^ ]+ ([[][0-9]+[]] )?— */, "", l); if (match(l, /^[A-Z]+-[0-9]+/)) print substr(l, 1, RLENGTH) }')
  _o=$(awk -F'\t' -v A="$Q/answers" -v l="$_l" 'BEGIN { while ((getline x < A) > 0) { split(x, a, "\t"); D[a[2]] = a[3] } } $3 == l && (("question:" $1) in D) { print "#" $1 " (" D["question:" $1] ")"; exit }' "$Q/questions"); [ -z "$_o" ] || die "the same proof was answered already, $_o: send it back with that answer"
  grep -m 1 -E '^recommend: (loosen|stands) — .' "$_f" > "$QW/cr" || die "$_f has no line recommend: loosen|stands — <why>"
  grep -m 1 '^example: .' "$_f" > "$QW/ce" || die "$_f has no example: line"; : > "$QW/cd"
  for _w in "new $_b" ${_p:+"other $_p"}; do _id=${_w#* }; _w=${_w%% *}; _was=$(crline "$_id"); if [ "$_w" = other ]; then { [ -n "$_was" ] && [ "$_id" != "$_b" ]; } || continue; fi   # a decision or an answer gives no way here
    [ -n "$_was" ] || die "#$_i names no criterion: $_r is no line of the spec; send it back"
    _is=$(sed -n "s/^$_w: *//p" "$_f" | head -n 1); [ -n "$_is" ] || die "$_f has no $_w: line, $_id's whole line as it would read$([ "$_w" = new ] || echo ': the proof is that item, so the answer says which of the two gives way')"
    printf '%s\n%s\n' "$_was" "$_is" | tr '\t' ' ' | crwords > "$QW/cw"
    [ "$(cut -f1 "$QW/cw" | uniq | grep -c .)" = 1 ] || die "the $_w: line changes more of $_id than the words of its criterion: that is a change of its own, asked as one"
    [ "$(cut -f2 "$QW/cw" | uniq | grep -c .)" = 2 ] || die "the $_w: line changes no word of $_id's criterion"
    if [ "$_w" = new ]; then printf 'criterion: %s\nline: %s\nnew-line: %s\n' "$_id" "$_was" "$_is"; cut -f2 "$QW/cw" | sed '1s/^/now: /; 2s/^/new: /'
    else printf 'other-id: %s\nother-line: %s\nother-new-line: %s\n' "$_id" "$_was" "$_is"; cut -f2 "$QW/cw" | sed '1s/^/other-now: /; 2s/^/other: /'; fi >> "$QW/cd"; done
  cat "$QW/cr" "$QW/ce" | tr '\t' ' ' >> "$QW/cd"; mkdir -p "$Q/dispute" && put "$Q/dispute/${_i%%:*}-${_i#*:}" < "$QW/cd" || exit 1; }
# cmd_graded <ticket> <its evidence file> (decide.sh): each grade line of it that disputes a criterion, recorded once as the question
# `Question: criterion — <row> — <its proof>`, its key <ticket>:g<row>, or g<row>.2 and on for a new proof of that row's, ViD's to read as one in a comment is
cmd_graded() { [ $# -eq 2 ] && [ -f "$2" ] || die 'usage — graded <ticket> <evidence file>'
  awk -F'\t' -v OFS='\t' -v n="$1" 'FILENAME == ARGV[1] { K[$1] = 1; if ($2 == n && $1 ~ /:g/) L[$3] = 1; next } /^disputed: / { l = substr($0, 11); gsub(/\t/, " ", l); r = l; sub(/ .*/, "", r); l = "Question: criterion — " l; if (l in L) next; L[l] = 1; k = n ":g" r; for (i = 2; k in K; i++) k = n ":g" r "." i; K[k] = 1; print k, n, l, "to-read" }' "$Q/questions" "$2" > "$QW/gq"; cat "$Q/questions" "$QW/gq" > "$QW/gn" && put "$Q/questions" < "$QW/gn"; }
# crpost <n>:<k> <its line> <the words>: its answer on its issue, as any question's
crpost() { printf 'RM: %s\n\n%s\n' "$2" "$3" > "$Q/post"; sh "$HERE/github.sh" comment "${1%%:*}" --body-file "$Q/post" > /dev/null || die "the answer on #${1%%:*} could not be posted"; }
# cmd_sentback <n>:<k> "<why>": the one end ViD itself gives such a line, while it is ViD's to read
cmd_sentback() { _i=${1:-}; _i=${_i#question:}; [ $# -eq 2 ] && [ -n "$(printf '%s' "$2" | tr -d ' \t\n')" ] || die 'usage — sent-back <n>:<k> "<why: what its proof lacks>"'
  crat "$_i" > /dev/null || cmd_scan; _s=$(crat "$_i") || die "no disputed criterion $_i: sent-back is for a line Question: criterion — alone"; case $_s in to-read) ;; asked) die "#$_i is the owner's to answer, loosen or stands" ;; *) die "#$_i is closed already" ;; esac
  l=$(awk -F'\t' -v i="$_i" '$1 == i { print $3; exit }' "$Q/questions"); crpost "$_i" "$l" "Sent back, no proof: $2"; rec "question:$_i" sent-back "$2" RM 'sent back'; cmd_sync > /dev/null; echo "sent back #$_i"; }
# cransw <n>:<k> [there] loosen|stands "<words>": the owner's own answer to a disputed criterion (no RM, stand-in or delegate), posted as any question's
cransw() { i=$1; n=${i%%:*}; shift; how=posted; [ "${1:-}" != there ] || { how=there; shift; }; v=${1:-}; [ $# -eq 0 ] || shift
  case $BY in RM|stand-in|delegate) die "#$i is a disputed criterion: the owner's alone (no --by $BY)" ;; esac; case $(crat "$i") in asked) ;; to-read) die "#$i is ViD's to read first: ask it, or send it back" ;; *) die "#$i is closed already" ;; esac
  ! awk -F'\t' -v k="question:$i" '$2 == k { f = 1 } END { exit !f }' "$Q/answers" || die "#$i is answered already"
  case $v in loosen|stands) ;; *) die "#$i takes loosen or stands, with the owner's words" ;; esac; [ -n "$(printf '%s' "$*" | tr -d ' \t\n')" ] || die "the answer to #$i needs the owner's words"
  l=$(awk -F'\t' -v i="$i" '$1 == i { print $3; exit }' "$Q/questions"); CF=$Q/dispute/$n-${i#*:}; row=$(sed -n 's/^criterion: //p' "$CF"); g=$row; nl=new-line; [ "$v" = loosen ] || { g=$(sed -n 's/^other-id: //p' "$CF"); nl=other-new-line; }
  if [ "$how" = posted ]; then if rdhas "$n"; then case ${i#*:} in g*) ;; *) c=$(qcur "$i") && [ "$c" = "$l" ] || die "#$i's question is gone from #$n: nothing posted or recorded; close it with there $v \"<words>\"" ;; esac; fi
    crpost "$i" "$l" "$([ "$v" = loosen ] && echo "The criterion is loosened, and its new words come in the ticket" || echo "The criterion stands${g:+; $g gives way, and its new words come in the ticket}"): $*"; fi
  rec "question:$i" "$v" "$(printf '%s' "$*" | tr '\t\n' '  ')" "$BY" "$([ "$how" = there ] && echo 'answered there' || echo answered)"; [ "$how" = there ] || unblock "$n"
  [ -z "$g" ] || { echo "question:$i" >> "$Q/doors"; echo "door: /vid fix — the disputed criterion #$i: $g takes the words the owner saw, the line $nl: of $CF ($WHO: $*) · draft it alone with --for question:$i, then sh checks/queue.sh answer draft:<n> --by RM yes \"question:$i\""; }; }
# dcrit <n> question:<n>:<k>: why draft <n> is not landed on that answer, or nothing, its words then in $QW/aw: made for it alone, by the owner's own
# answer, the one line changed the one the owner saw, to the words they saw, with PRD.md's one row of the answer in their words, its review none. A PRD item's line may differ in what an amendment
# must hold and no owner was shown (prd-apply.sh, prd.sh): AMENDED after its id, its `arms:` account, last, and that answer's own id at the end of `source:`
dcrit() { X=$D/drafts/$1; _i=${2#question:}; CF=$Q/dispute/${_i%%:*}-${_i#*:}; [ -f "$CF" ] && [ "$(cat "$X/for" 2>/dev/null)" = "$2" ] || { echo "it is not made for $2 alone"; return 0; }
  _v=$(awk -F'\t' -v k="$2" '$2 == k && $5 == "owner" { print $3 "\t" $4 }' "$Q/answers"); _w=${_v#*"$TAB"}; case ${_v%%"$TAB"*} in loosen) _g=$(sed -n 's/^criterion: //p' "$CF"); _n=$(sed -n 's/^new-line: //p' "$CF"); _ol=$(sed -n 's/^line: //p' "$CF") ;;
    stands) _g=$(sed -n 's/^other-id: //p' "$CF"); _n=$(sed -n 's/^other-new-line: //p' "$CF"); _ol=$(sed -n 's/^other-line: //p' "$CF") ;; *) echo "the owner gave no answer to $2"; return 0 ;; esac; [ -n "$_g" ] || { echo "the criterion stands, and nothing gives way"; return 0; }
  for _f in deleted design map plan; do [ ! -e "$X/$_f" ] || { echo "it holds more than those words ($_f)"; return 0; }; done; for _f in $(ls "$X/files"); do case $_f in INVENTORY.md|PRD.md) ;; *) echo "it changes $_f"; return 0 ;; esac; done
  [ "$(tr -d ' \t\n' < "$X/review")" = none ] || { echo 'its review found something'; return 0; }
  for _f in INVENTORY.md PRD.md; do [ ! -f "$X/files/$_f" ] || git show "$(cat "$X/base"):$_f" 2>/dev/null | diff - "$X/files/$_f" | grep '^[<>]' || :; done | grep -v -e '^[<>][[:space:]]*$' -e '^> ### ' -e '^> ```' | awk '!r && /^> review: delta, (round [0-9]+, )?0 findings?[ \t]*$/ { r = 1; next } { print }' > "$QW/dc"
  awk -v g="$_g" -v n="$_n" -v o="$_ol" -v w="$_w" 'function am(s) { if (p) { sub(/^[A-Z]+-[0-9]+[ \t]+AMENDED[ \t]*[|]/, id " |", s); sub(/ [|] arms: [0-9]+ (retained|strengthened|withdrawn|moved)( [A-Z]+-[0-9]+)?(, [0-9]+ (retained|strengthened|withdrawn|moved)( [A-Z]+-[0-9]+)?)*$/, "", s); s = s " |"
      if (aid != "" && !index(n, aid) && match(s, "[|] source: [^|]*, " aid " [|]")) s = substr(s, 1, RSTART + RLENGTH - length(aid) - 5) substr(s, RSTART + RLENGTH - 2); s = substr(s, 1, length(s) - 2) } return s } BEGIN { p = (o !~ /^(ROW|HOS)-/ && o !~ /^(hostility|rule|difference|exception|suppression|seam) *[|]/); id = n; sub(/[ \t|].*/, "", id); n = am(n) } { l = substr($0, 3) } /^> / && l ~ /^A-[0-9]+ [|]/ && index(l " |", " | A: " w " |") { a++; aid = l; sub(/ .*/, "", aid); next } /^> / { m = l; sub(/ [|] law-changed: [^|]*$/, "", m); if (index(m, id " ") == 1) m = am(m); if (m == n) { k++; next } } /^< / && l == o && !p { u++; next } { x = 1 }
      END { if (x || k != 1 || a > 1 || u != !p) print "it changes more, or other, than the words the owner saw for " g }' "$QW/dc" > "$QW/dw"; [ ! -s "$QW/dw" ] || { cat "$QW/dw"; return 0; }
  printf '%s\n' "$_w" > "$QW/aw"; }
# The testing strategy, part O: an answer ViD gives the team by itself names the text it rests on, or says `new choice`. ntext <words>: they do:
# an id that stands in the spec as the team has it, a file of the spec by its name, or those two words
ASKT='before your default stands: what does this leave out, and which text on the same subject says otherwise?'
ntext() { ! printf '%s\n' "$1" | grep -qi 'new choice' || return 0; _nr=HEAD; ! manual || _nr=$(applied)
  printf '%s\n' "$1" | grep -oE '[A-Z][A-Z0-9]*-[0-9]+' | sort -u > "$Q/nid" || :; [ ! -s "$Q/nid" ] || ! for _nf in PRD.md DECISIONS.md INVENTORY.md ARCHITECTURE.md STAGES.md; do sfile "$_nf"; done | grep -qwF -f "$Q/nid" || return 0
  [ -n "$_nr" ] && printf '%s\n' "$1" | tr -c 'A-Za-z0-9_./-' '\n' | sed 's/[.]*$//' | grep '[.]' | sort -u > "$Q/nid" || return 1
  git ls-tree -r --name-only "$_nr" 2>/dev/null | awk -v F="$Q/nid" 'BEGIN { while ((getline l < F) > 0) W[l] = 1 } { b = $0; sub(/.*\//, "", b) } ($0 in W) || (b in W) { f = 1 } END { exit !f }'; }
# dsq_ <own:<id>> (TECH-DESIGN §8): `<step> <k>` of the part marked for a technical design whose newest settlement is that question, or nothing
dsq_() { [ ! -f .vid/plan/ready ] || awk -v q="$1" '$1 == "finding" && $4 == "design" { k = $2 " " $3; if (!(k in D)) { D[k] = 1; O[++n] = k } } $1 == "settled" { S[$2 " " $3] = $4 " " $5 }
  END { for (i = 1; i <= n; i++) if (S[O[i]] == "question " q) { print O[i]; exit } }' .vid/plan/ready; }
# Automated mode, what stays the owner's. autoalone <key>: the kind of question it is when no answer to it may be given in their place, or nothing.
# autown <key> <the answer…>: why this answer to another may not be, or nothing. What no script can tell (money, an account, a repository, a deletion or a
# publishing somebody asks about in words, a promise weakened by an answer's words) is held by the vid-answer skill's text alone
# took <key>: the owner took back what was answered in their place here, and has not answered since: the newest line of the key itself is `back:<key>`. A finding
# goes by its ticket, since its number is its place in the newest report, a stage's key by its stage, a stage's list by the findings on it too
took() { _tp=''; case $1 in finding:*|findings:*) _tp=${1#*:}; _tp="finding:${_tp%%:*}:" ;; stage:*:*) _tp=${1#stage:}; _tl=${_tp#*:}; _tp="stage:${_tp%%:*}:"
      case $_tl in *:lows) _tn=${_tp#stage:}; _tp="$_tp $(cut -f2 "$D/stage/${_tn%:}/${_tl%:lows}/lows" 2>/dev/null | sed -n 's/^\(finding:[^:]*:\).*/\1/p' | sort -u | tr '\n' ' ')" ;; esac ;; esac
  awk -F'\t' -v k="$1" -v p="$_tp" 'BEGIN { n = split(p, P, " ") } { x = $2; b = sub(/^back:/, "", x); h = (x == k); for (i = 1; i <= n; i++) if (index(x, P[i]) == 1) h = 1; if (h) S[x] = b } END { for (x in S) if (S[x]) f = 1; exit !f }' "$Q/answers"; }
autoalone() { if took "$1"; then echo 'an answer taken back'; return 0; fi; ! isoffer "$1" || { echo 'the switch of automated mode'; return 0; }; case $1 in production:*|production-lost:*|pduty:*) echo production ;; hold:*) echo 'running two stages at once' ;; signoff:*) echo 'a signature' ;; close:*/cs:stand-in:*) echo 'a stand-in for a real service' ;;
    change:*) echo 'a change to the spec' ;; own:*) if odec "$1" > /dev/null; then echo 'a decision on the architecture'; elif awk -F'\t' -v i="${1#own:}" '$1 == i && $5 ~ /^beside:[0-9]+$/ { f = 1 } END { exit !f }' "$Q/own" 2>/dev/null; then echo 'running two stages at once'; elif [ -n "$(dsq_ "$1")" ]; then echo 'a technical design'; fi ;;
    question:*) if crq "$1"; then echo 'a disputed criterion'; else _qi=${1#question:}; ! cat "$D"/stage/*/*/d2/ask 2>/dev/null | grep -qxF "issue$TAB${_qi%%:*}" || echo 'a question on a production okay'; fi ;; esac; }
autown() { _ok=$1; shift
  case $_ok:${1:-} in held:*:d|held:*:e|unmet:*:test) echo "it changes a test or adds one, the owner's alone" ;; close:*:limit|unmet:*:limit) echo "a limit takes in what did not pass, a weaker promise, the owner's alone" ;; watch:*:incorporate) echo "what somebody proposes for the spec is a new promise, the owner's alone" ;;
    stage:*:lows:act) _al=${_ok#stage:}; ! awk -F'\t' -v A="$Q/answers" "BEGIN { $RULF }"' $2 != "-" && !($2 in D) && ($2 in WT) { f = 1 } END { exit !f }' "$D/stage/${_al%%:*}/$(echo "$_al" | cut -d: -f2)/lows" 2>/dev/null || { echo "the list holds findings set aside, which may be more than low: which are worked on is the owner's choice"; return 0; }
      [ "${2:-}" = none ] || echo "work on low findings is what no promise asks for, the owner's alone: act none, or their choice" ;;
    watch:*:row|watch:*:fix|stage:*:row|stage:*:fix|grade:*:row|grade:*:fix) shift; autobrk "$*" ;; finding*) case ${2:-} in row|fix) shift 2; autobrk "$*" ;; known|no|waits) ! printf '%s\n' "$*" | grep -Eq "^[0-9]+ (known|no|waits) breaks (REQ|INV)-[0-9]" || echo "to leave a broken promise as it is is a weaker promise, the owner's alone" ;; esac ;;
    own:*|question:*) ! printf '%s\n' "$*" | grep -qi 'new choice' || printf '%s\n' "$*" | grep -qi 'new choice, adds no promise' || echo "a new choice that adds to the spec, or changes a decision, a test or the plan, is the owner's alone; one that does none of it and is undone for nothing says \`new choice, adds no promise\`" ;;
    draft:*:yes) [ ! -f "$D/drafts/${_ok#draft:}/base" ] || autodr "$D/drafts/${_ok#draft:}" ;; esac; }
autobrk() { printf '%s\n' "$1" | grep -Eq "$CLR" || { echo "a finding becomes work in the owner's place only where the product breaks a promise that stands, the words \"breaks <id>[ (<n>)]: <how> | no row: <the nearest row read, or none near> | no answer against\"; what would be new or stronger is the owner's"; return 0; }
  _bi=${1#breaks }; _bi=${_bi%%[: ]*}; prn | grep -qx "$_bi" || echo "$_bi is no item of the PRD in force now, so it is the owner's"; }
cmd_answer() { [ $# -ge 2 ] || die 'usage — answer <Q<n>|<n>:<k>|<key>> [--by RM|delegate|stand-in] … "<words>"'; t=$1; QT=$1; shift; BY=owner; BYG=''; [ "$1" = --by ] && { BY=$2; BYG=1; shift 2; }
  case $BY in owner|RM|delegate|stand-in) ;; *) die "--by $BY: the owner (no --by), RM, delegate, or stand-in (the round's, for an absent answerer)" ;; esac
  # a Q line by its name, an item by its key (as the move runner names one), or a question by <n>:<k>
  qmig; case $t in Q[0-9]*) k=$(qn "$t"); [ -n "$k" ] || die "$t is no line of the queue" ;; draft:[0-9]*|change:[0-9]*) k=$t ;; *:*) if [ -n "$(num "$t")" ]; then k=$t; else k=question:$t; fi ;; *) die "no question $t" ;; esac; tkeep "$k"
  [ "$BY" = owner ] || ! took "$k" || die "$QT is not answered: the owner took an answer back here, so it is theirs alone; nothing recorded"
  [ "$BY" != delegate ] || { w=$(autoalone "$k"); [ -z "$w" ] || w="$w is the owner's alone"; [ -n "$w" ] || w=$(autono); [ -n "$w" ] || w=$(autown "$k" "$@"); [ -z "$w" ] || die "$QT is not answered: $w; nothing recorded"; }   # automated mode
  # a choice of ViD's own is on the owner's list while the mode is on, so never RM's, whose answers a text of the spec gives
  case $BY:$k in RM:own:*|RM:question:*) [ -n "$(autono)" ] || { ! printf '%s\n' "$*" | grep -qi 'new choice' && { [ "${k%%:*}" = question ] || ntext "$*"; }; } || die "$QT is not answered: while automated mode is on, --by RM is for what a text of the spec says, named; a choice of your own goes on the owner's list, --by delegate; nothing recorded" ;; esac
  ! odec "$k" > /dev/null || { adec "$k" "$@"; echo "answered $QT"; return 0; }   # ADR-1b
  case $BY in RM) WHO='ViD, by the spec' ;; delegate) WHO="ViD, in the owner's place" ;; stand-in) WHO='a stand-in' ;; *) WHO='the owner' ;; esac   # whose words a door line gives: a landing copies that line into its commits
  WHW="in the owner's words"; [ "$BY" = owner ] || WHW="($WHO)"
  [ "$BY" != owner ] || wcheck "$k" "$@"   # GM-4 K6: the owner's answer carries the owner's words; a delegated one as given
  case $k in
    # FB-1 B2: ViD's own question, its answer recorded and nothing posted; the door drafts with it
    own:*) [ -n "$(printf '%s' "$*" | tr -d ' \t\n')" ] || die "the answer to $QT needs the owner's words"
      ! awk -F'\t' -v k="$k" '$2 == k { f = 1 } END { exit !f }' "$Q/answers" || die "$QT is answered already"
      ! awk -F'\t' -v i="${k#own:}" '$1 == i && $5 == "beside:cut" { f = 1 } END { exit !f }' "$Q/own" || die "$QT is not answered: the stages were cut again since this was asked; nothing recorded"   # land.sh bsend
      bq=$(awk -F'\t' -v i="${k#own:}" '$1 == i && $5 ~ /^beside:[0-9]+$/ { print substr($5, 8); exit }' "$Q/own"); if [ -n "$bq" ]; then [ "$BY" = owner ] || die "two stages at once is the owner's word alone, never $BY's: nothing recorded"   # PD-22
        rec "$k" - "$*" owner answered; echo "answered: a yes starts stage $((bq + 1)) beside stage $bq with sh checks/queue.sh control beside on $((bq + 1)) \"<their words>\"; a no starts nothing, and it is not asked again"; echo "answered $QT"; return 0; fi
      if isoffer "$k"; then [ -z "$BYG" ] || die "automated mode is the owner's alone to switch, in their own words: no --by; nothing recorded"   # AUTO-START R9
        o_items | cut -f1 | grep -qxF "$k" || die "$QT asks nothing now: automated mode was switched since, or this is GitHub manual; nothing recorded"
        bq=$1; _ofk=$k; shift; case $bq in yes) cmd_auto on "$*" ;; no) echo 'answered: I ask you each question, as today; this is not offered again' ;; *) die 'automated mode: yes or no, then their words' ;; esac
        rec "$_ofk" "$bq" "$(printf '%s' "$*" | tr '\t\n\r' '   ')" owner answered; echo "answered $QT"; return 0; fi
      ds=$(dsq_ "$k"); [ -z "$ds" ] || case $BY in RM|stand-in) die "$QT is the question of a technical design: the owner's alone (no --by $BY); nothing recorded" ;; esac
      rec "$k" - "$*" "$BY" answered; if [ -n "$ds" ]; then echo "door: /vid:vid-tech-design $ds — $WHO: $*"; else echo "door: /vid fix — $WHO answered ViD's question $k: $* · draft with that answer"; fi
      # EW-4.6: a question raised for a watch finding (ask own --for watch:<n>): its answer an RM: comment on that issue
      wn=$(awk -F'\t' -v i="${k#own:}" '$1 == i && $5 ~ /^watch:[0-9]+$/ { print substr($5, 7); exit }' "$Q/own"); [ -z "$wn" ] || wpost "$wn" ruling "$(printf 'RM: answered —\n\n%s' "$*")" || : ;;
    specpr:*) die "$QT takes no answer: merge pull request #${k#specpr:} on GitHub; its line closes once the read shows it merged" ;;   # GM-4 K13 (J4)
    signoff:*) [ "$BY" = owner ] || die "a sign-off is the owner's word alone, never $BY's"; [ "${1:-}" = signed ] || die 'a sign-off: signed "<their words>"'; shift   # P8-4: recorded, the row signed through the door
      l=$(sg_items | awk -F'\t' -v k="$k" '$1 == k { print $3 }'); case $l in '') die "$QT waits for no signature now: it is signed, or a draft that signs it is asked" ;; *'waits for the next apply') die "$QT takes no answer: $l" ;; esac
      rec "$k" signed "$*" "$BY" 'to the door: SP signs its row'; echo "door: /vid fix — a sign-off received: ${k#signoff:} (the owner: $*) · add \` · signed <YYYY-MM-DD>\` to the end of its owed: sign-off field, the day they give or today, and change nothing else · draft it with --for $k" ;;
    # part O: a problem no test shows, at its second ticket: one more ticket at the owner's word, or a known limit, through the door where the row
    # numbers it; a part a later step was to show is given up with it
    unmet:*) case $BY in owner|delegate) ;; *) die "what no test shows is the owner's word, never $BY's" ;; esac
      r=${k#unmet:}; v=${1:-}; [ $# -gt 0 ] && shift; l=$(umrec "$r"); [ -n "$l" ] || die "$QT is answered already"
      um() { printf '%s\n' "$l" | cut -f"$1"; }; uk=$(um 1); up=$(um 3); un=$(um 4); uw=$(um 8)
      case $v in
        test) t=$(awk -v k="fix=$uk" '$1 == "published" && index($0 " ", " " k " ") { for (i = 3; i <= NF; i++) if ($i ~ /^step=/) s = substr($i, 6); n = $2 } END { print n " of " s }' .vid/tw/log)
          rec "$k" test "$*" "$BY" 'one more ticket asks for it'; umset "$uk" test
          f="fix $r | no test shows $uw | unmet #$t, asked once more by $WHO"; printf '%s | stand-in: queue\n' "$f" >> "$HAND"
          { cat "$D/unmet"; printf '%s\t%s\t%s\t%s\t%s\tfix\t%s\t%s\n' "$(printf '%s' "$f" | cksum | cut -d' ' -f1)" "$r" "$up" "$un" "${t%% *}" "$(stamp)" "$uw"; } > "$Q/um" && put "$D/unmet" < "$Q/um" || exit 1 ;;
        limit) for p in $(printf '%s\n' "$up" | tr ',' ' '); do [ "$p" != - ] && awk -F'\t' -v r="$r" -v p="$p" '$1 == r && $2 == p && $4 == "open" { f = 1 } END { exit !f }' .vid/plan/later 2>/dev/null || continue
            sh "$HERE/plan.sh" later ruled "$r:$p" --words "$*" > /dev/null || die "$r $p could not be given up in .vid/plan/later"; done
          rec "$k" limit "$*" "$BY" "$([ "$un" = - ] && echo ruled || echo 'to the door: SP writes its limit')"; umset "$uk" limit
          if [ "$un" = - ]; then f="$r: no test shows $uw"; grep -qxF "$f" .vid/tw/known-findings 2>/dev/null || echo "$f" >> .vid/tw/known-findings
          else echo "$k" >> "$Q/doors"; echo "door: /vid fix — a known limit of $r, $un alone: $uw ($WHO: $*) · its amendment, and the line \`$r | limit: A-<n> $un\` of PLAN.md, the row kept as it is · draft it with --for $k"; fi ;;
        *) die 'a problem no test shows: test "<words>" or limit "<words>"' ;; esac ;;
    devagent-unknown:*) die "$QT takes no answer: add ${k#devagent-unknown:} through the setup (sh checks/planner.sh setup devagent); its line closes once it is registered" ;;   # PD §2.4
    held:*) r=${k#held:}; v=$1; shift; case $r:$v in TASK-*:e) die "$r is a line of a task, no test of the spec, so it has no follow-up: b <N>, c or d" ;; esac
      case $v in a) w=accept ;; b) w="more ${1:-1}"; [ $# -gt 0 ] && shift ;; c|e) w=limit ;; d) w=amend ;; *) die 'a held row: a, b <N>, c, d or e' ;; esac
      sh "$HERE/decide.sh" rule "$r" $w --by "$BY" > /dev/null || die "the ruling on $r was refused"; rec "$k" "$v" "$*" "$BY" "$([ "$v" = e ] && echo follow-up || echo "${w%% *}")"
      [ "$v" != d ] || case $r in TASK-*) echo "task: $r $WHW: $* — $(tk=${r#TASK-}; tk=${tk%%-*}; hw=''; ! manual || hw=$THWM; printf "$THOW" "$tk" "$(awk -v k="key=t$tk" '$1 == "published" && $4 == k { n = $2 } END { print n }' .vid/tw/log)" "$hw")" ;; *) echo "door: /vid fix — amend ${r%-T[0-9]*} $WHW: $*" ;; esac
      # e (a step's convergence): a known limit of this ticket, and a new row for the same promise in the next stage (PD-11), in the last in the row's own step
      [ "$v" != e ] || { tk=$(awk -F'\t' -v r="$r" '$1 == r { print $4 }' "$D/state" | sed 's/^step-//'); echo "door: /vid fix — a follow-up of ${r%-T[0-9]*}: a new row for its promise, ${r%-T[0-9]*} now a known limit of its ticket ($WHO: $*)$(intonext "$tk")"; } ;;
    # GM-4 F4: one answer path in every mode: posted as `RM: <the question's line>` and the words, or `there`, answered on GitHub by
    # the owner, posting nothing; a second answer refused
    question:*) i=${k#question:}; n=${i%%:*}; ! crat "$i" > /dev/null || { cransw "$i" "$@"; echo "answered $QT"; return 0; }; how=posted; [ "${1:-}" != there ] || { how=there; shift; }
      ! awk -F'\t' -v k="$k" '$2 == k { f = 1 } END { exit !f }' "$Q/answers" || die "#$i is answered already: $(awk -F'\t' -v k="$k" '$2 == k { print $6 " at " $1 }' "$Q/answers" | tail -n 1)"
      ! awk -F'\t' -v i="$i" '$1 == i && $4 == "answered" { f = 1 } END { exit !f }' "$Q/questions" || die "#$i is closed: answered on #$n, or taken back there by whoever asked it (DM: withdrawn); nothing posted or recorded"   # PT-21
      AQ=''; ! awk -F'\t' -v i="$i" '$1 == i && index($3, "Question: architecture —") == 1 { f = 1 } END { exit !f }' "$Q/questions" || AQ=1   # DR-8.1
      [ -z "$AQ" ] || case $BY in RM|stand-in|delegate) die "#$i is an architecture question: the owner's alone (no --by $BY)" ;; esac
      [ "$BY" = owner ] || ! cat "$D"/stage/*/*/d2/ask 2>/dev/null | awk -F'\t' -v n="$n" '$1 == "issue" && $2 == n { f = 1 } END { exit !f }' || die "a question on a production okay is the owner's alone"; l=$(awk -F'\t' -v i="$i" '$1 == i { print $3; exit }' "$Q/questions"); [ -n "$l" ] || die "no question $i"
      ! c=$(qcur "$i") || ! wsame "$c" "$l" || l=$c   # PD-5: a record in the table form, not scanned since: the words typed
      # GM M16: an answer is held back only where it would post against words that changed. With the read holding no line for #n
      # (closed or merged since), it is answered as before; with its comment gone, `there` closes it and a posted one is refused;
      # with its words changed, it is shown again and nothing is posted or recorded
      # DR-8.3, DR-8.4: an architecture question's words never change while it is unanswered: another question at its place is its comment gone;
      # in GitHub auto, `there` is refused while its comment is in the read (it would post nothing for DevAgent to take)
      if rdhas "$n" && [ -n "$AQ" ] && c=$(qcur "$i") && [ "$c" = "$l" ] && [ "$how" = there ] && ! manual; then die "#$i is an architecture question whose comment is still read: answer it with your words, posted for DevAgent to take; there is for one whose comment is gone"; fi
      if rdhas "$n"; then if c=$(qcur "$i") && { [ -z "$AQ" ] || [ "$c" = "$l" ]; }; then [ "$c" = "$l" ] || { cmd_scan; cmd_sync > /dev/null; die "#$i's question changed since it was listed, now: $c — shown again, nothing posted or recorded"; }
        else [ "$how" = there ] || die "#$i's question is gone from #$n (its comment deleted): nothing posted or recorded; close it with there \"<words>\" if it was answered there"; fi; fi
      [ "$BY" = owner ] || [ "$how" = there ] || ntext "$*" || die "the answer to #$i names no text of the spec it rests on, and does not say \`new choice\`; $ASKT Nothing posted or recorded"
      if [ "$how" = posted ]; then printf 'RM: %s\n\n%s\n' "$l" "$*" > "$Q/post"; sh "$HERE/github.sh" comment "$n" --body-file "$Q/post" > /dev/null || die "the answer on #$n could not be posted"; fi
      rec "$k" "$([ "$how" = there ] && echo there || echo -)" "$*" "$BY" "$([ "$how" = there ] && echo 'answered there' || { [ "$BY" = owner ] && echo answered || echo delegated; })"; [ "$how" = there ] || unblock "$n"; echo "answered #$i $how"
      [ -z "$AQ" ] || echo "door: /vid fix — the architecture question $i: $* · draft ARCHITECTURE.md and DECISIONS.md with --for question:$i" ;;   # DR-8.5
    # GM-4 F4: what a /vid next call raised (raise): a trigger declined, or a critical one's to-do done; a move's to-do done
    # EW-4.5 (ENGINEERS-WATCH): a watch finding, by its kind: defect fix|row|known|no, gap and rule row|known|no, decision incorporate "<what
    # to take>"|keep "<why>"|no, question "<answer>"; any of them later <a stage not yet closed>; evidence none. The body as read now is the
    # one ruled (.vid/decide/watch/<n>/ruled), and the ruling an RM: comment in ViD's words; one with no door closes the issue
    watch:*) n=${k#watch:}; wfields > "$Q/wf"; l=$(awk -F'\t' -v n="$n" '$1 == n' "$Q/wf"); [ -n "$l" ] || die "#$n is no watch finding the read holds"
      kd=$(printf '%s\n' "$l" | cut -f2); w=$(printf '%s\n' "$l" | cut -f4); a0=$(wlast "$n")
      case $a0 in '') ;; later\ *) [ "$(wcs)" -ge "${a0#later }" ] || die "$QT is ruled $a0 already" ;; *) die "$QT is ruled already: $a0" ;; esac
      [ "$kd" != evidence ] || die "#$n is evidence: it is shown on the item its about: names, and closed when that item is ruled"
      v=${1:-}; case $v in fix|row|known|no|incorporate|keep|later) shift ;; *) [ "$kd" = question ] || die "a $kd finding: $(w_items | awk -F'\t' -v k="$k" '$1 == k { sub(/.* · rule it: /, "", $3); print $3; exit }')"; v=answer ;; esac
      case "$kd:$v" in defect:fix|defect:row|gap:row|rule:row|*:known|*:no|decision:incorporate|decision:keep|*:later|question:answer) ;; *) die "a $kd finding is not ruled $v" ;; esac
      case "$kd:$v" in question:known|question:no) die "a question finding takes your answer, or later <stage>" ;; decision:known) die "a decision finding: incorporate, keep, no or later <stage>" ;; esac
      if [ "$v" = later ]; then M=${1:-}; [ $# -gt 0 ] && shift; case $M in ''|*[!0-9]*) die 'later <M>: a stage number' ;; esac
        ! grep -q "^stage-closed $M " "$HAND" 2>/dev/null || die "later $M: stage $M is closed"; [ "$M" -gt "$(wcs)" ] || die "later $M: stage $M is not after the current stage"; v="later $M"; fi
      mkdir -p "$WD/$n"; [ -s "$WD/$n/ruled" ] || { awk -F'\t' -v n="$n" '($1 == "watch" || $1 == "wbody") && $2 == n' "$WF" > "$Q/wr" && put "$WD/$n/ruled" < "$Q/wr"; } || exit 1   # EW-4.3: the body at the first ruling, never rewritten
      case $v in
        fix|row) case $kd in defect) d="a new row for watch #$n: $w ($WHO: $*) · draft it with --for watch:$n; a bug row joins the regressions once accepted" ;;
            gap) d="a new row for watch #$n: $w ($WHO: $*) · draft it with --for watch:$n, or /vid:vid-add for new behaviour" ;;
            *) d="a rule row with covers:, armed in every later ticket, for watch #$n: $w ($WHO: $*) · draft it with --for watch:$n" ;; esac
          rec "$k" "$v" "$*" "$BY" 'to the door: SP drafts its row'; echo "$k" >> "$Q/doors"; wpost "$n" ruling "RM: ruled $v — a new row is drafted for it through the spec's change" || :; echo "door: /vid fix — $d" ;;
        known) grep -qxF "watch: $w" .vid/tw/known-findings 2>/dev/null || echo "watch: $w" >> .vid/tw/known-findings; printf '%s\t%s\n' "$w" "$(stamp)" >> "$WD/known-at"
          rec "$k" known "$*" "$BY" ruled; wpost "$n" ruling 'RM: ruled known — a known limit, kept with the known findings' || :; wend "$n" 'ruled known' ;;
        no) rec "$k" no "$*" "$BY" ruled; wpost "$n" ruling 'RM: ruled no — not taken' || :; wend "$n" 'ruled no' ;;
        keep) rec "$k" keep "$*" "$BY" ruled; wpost "$n" ruling 'RM: ruled keep — the spec stays as it is' || :; wend "$n" 'ruled keep' ;;
        incorporate) { printf '# The owner'"'"'s copy of the proposal of watch #%s\n\n' "$n"; sed -n 's/^wbody	[0-9]*	proposal: //p' "$WD/$n/ruled"; printf '\nWhat to take, %s: %s\n\nRuled %s, from watch #%s: %s\n' "$WHW" "$*" "$(stamp)" "$n" "$w"; } > "$Q/wq"
          put "$WD/$n/proposal.md" < "$Q/wq" || exit 1; rec "$k" incorporate "$*" "$BY" 'to the door: /vid:vid-incorporate'; wpost "$n" ruling 'RM: ruled incorporate — the proposal goes into the spec through its incorporation' || :
          echo "door: /vid:vid-incorporate $WD/$n/proposal.md --for watch:$n" ;;   # EW-4.8: its draft made --for the finding, so its landing and close are seen
        later*) rec "$k" "$v" "$*" "$BY" "moved to stage ${v#later }" ;;   # recorded, no comment (EW-4.8)
        answer) rec "$k" answer "$*" "$BY" answered; wpost "$n" ruling "$(printf 'RM: answered —\n\n%s' "$*")" || :; wend "$n" 'answered'
          echo "door: /vid fix — the owner answered watch #$n: $* · draft with that answer, when it changes rows" ;;
      esac; echo "ruled watch:$n $v" ;;
    trigger:*) v=${1:-}; [ $# -gt 0 ] && shift; case $v in decline) w=declined ;; done) case $k in trigger:*:critical:*) w=done ;; *) die 'an important trigger: decline "<words>"' ;; esac ;; *) die 'a trigger: decline "<words>", or done "<words>" for a critical one' ;; esac
      rec "$k" "$v" "$*" "$BY" "$w"; echo "$w $(num "$k")" ;;
    move:*) [ "${1:-}" = done ] || die 'a move: done "<words>" takes it off the to-do list; the move itself is named in /vid next'; shift; rec "$k" done "$*" "$BY" done; echo "done $(num "$k")" ;;
    findings:*|finding:*) tk=${k#*:}; tk=${tk%%:*}; f=$1; v=$2; shift 2; case $v in fix|row|known|no|waits) ;; *) die 'a finding: fix, row, known or no; or, its ticket accepted, waits' ;; esac
      p=$(awk -F'\t' -v t="$tk" '$2 == t { p = $1 } END { print p }' "$Q/prs" 2>/dev/null); [ -n "$p" ] || p=$(awk -F'\t' -v t="$tk" '($1 == "open" || $1 == "merged") && $3 == t { print $2; exit }' "$RD"); l=$(fnd "$p" | sed -n "${f}p"); [ -n "$l" ] || die "no finding $f of #$tk"
      case $BY:$v in RM:fix|RM:row) w=$(byspec "finding:$tk:$f" "$l" "$*"); [ -z "$w" ] || die "finding $f of #$tk is the owner's: $w; nothing recorded" ;; esac
      if [ "$v" = waits ]; then waits_ "finding:$tk:$f" "finding: $l" "$(wst "$tk")" "$*"; else
      [ "$v" != known ] || kn "$l"; rec "finding:$tk:$f" "$v" "$*" "$BY" "$([ "$v" = no ] || [ "$v" = known ] && echo ruled || echo 'to the door: SP drafts its row')" "$KT"
      case $v in fix|row) echo "finding:$tk:$f" >> "$Q/doors"; echo "door: /vid fix — a new row for the finding of #$tk: $l ($WHO: $*) · draft it with --for finding:$tk:$f$(intostep "$tk")" ;; esac; fi ;;
    production:*) [ "$BY" = owner ] || die 'the production yes is the owner'"'"'s alone'; v=${1:-}; [ $# -gt 0 ] && shift; case $v in yes|no|grade) ;; *) die 'production: yes, no or grade' ;; esac
      if [ "$v" = grade ]; then oopen || die 'no grade is offered here: answered already, or production has a commit'   # v0.26.10.27.4 (R4)
        sfile PRD.md > "$Q/prd"; LV=$(model prd "$Q/prd" 2>/dev/null | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); l = 0; for (i = 3; i <= NF; i++) if ($i ~ /phase:[ \t]*later/) l = 1 } k ~ /^REQ-[0-9]/ && !l { print k }' | sort -u | paste -sd ' ' -)
        # the ask at the item's own candidate
        PC=$(cat "$D/stage/$(echo "$k" | cut -d: -f2)/$(echo "$k" | cut -d: -f3)/commit" 2>/dev/null); sh "$HERE/grade.sh" ask --reqs "$LV" ${PC:+--commit "$PC"} > "$Q/ga" 2>&1 || die "the grade could not be asked: $(tail -n 1 "$Q/ga")"; n=$(sed -n 's/^asked \([0-9]*\) grade .*/\1/p' "$Q/ga")
        echo "grade $n" > "$Q/offer"; rec "$k" grade "$*" "$BY" "grade ask #$n"; ev "production-grade ask=$n"; echo "asked $n grade before the first go-live"; grep '^review ' "$Q/ga" || :   # FB-3 A1.6: in GitHub manual ViD makes it
      else if [ "$v" = yes ]; then ! ohold || die "the production yes waits: the grade before the first go-live, ask #$(sed -n 's/^grade //p' "$Q/offer"), is out or has findings unruled"; [ -f "$Q/offer" ] || ! oopen || echo yes > "$Q/offer"; fi
      rec "$k" "$v" "$*" "$BY" "$([ "$v" = yes ] && echo approved || echo declined)"; [ "$v" != yes ] || ev "production-yes stage=$(echo "$k" | cut -d: -f2) candidate=$(echo "$k" | cut -d: -f3)"; fi ;;
    production-lost:*) [ "$BY" = owner ] || die 'what production runs is the owner'"'"'s word, or DevAgent'"'"'s'; i=${k#production-lost:}; v=${1:-}; [ "$v" = known ] || die 'known "<commit>" or known none'; shift; cm=${1:?}; shift
      # a deploy that started and has not reported, by the snapshot or by the issue as it stands now, is DevAgent's to settle
      st=$(awk -F'\t' -v i="$i" '$1 == i { print $4 }' "$D/production-lost" | tail -n 1); [ "$st" != settled ] || die "#$i is settled already"
      if [ "$st" = started ] || awk -F'\t' -v i="$i" '$1 == "issue" && $2 == i && index($4, "vid: started") { f = 1 } END { exit !f }' "$RD" 2>/dev/null; then die "#$i started: only DevAgent's vid: recovered settles it"; fi
      p0=$(awk -F'\t' 'NF { c = $1 } END { print c }' "$D/production" 2>/dev/null); [ "$cm" != none ] || [ -z "$p0" ] || [ "$p0" = none ] || die 'known none is for a first deploy, before any production'
      L=$(awk -F'\t' -v i="$i" '$1 == i { print $2 "/" $3 }' "$D/production-lost" | tail -n 1); printf '%s\t%s\t%s\n' "$([ "$cm" = none ] && echo none || git --git-dir=.vid/code rev-parse "$cm" 2>/dev/null || echo "$cm")" "known #$i" "$(stamp)" >> "$D/production"
      echo "known $cm" > "$Q/kc" || exit 1; put "$D/stage/$L/d2/closed" < "$Q/kc" || exit 1; rm -f "$D/stage/$L/d2/atcand"; printf '%s\t%s\tsettled\n' "$i" "$(echo "$L" | tr / '\t')" >> "$D/production-lost"
      X0=$(sed -n "s/^commit$TAB//p" "$D/stage/$L/d2/ask"); w0="production of $(printf %.12s "$X0") reconciled at $(printf %.12s "$cm"): again re-arms its okay #$((i * 1000))"; grep -qxF "$w0" "$D/stage/$L/d2/items" 2>/dev/null || echo "$w0" >> "$D/stage/$L/d2/items"; printf 'vid: withdrawn. This deploy is abandoned; do not deploy it.\nby: RM\n' > "$Q/post"; sh "$HERE/github.sh" comment "$i" --body-file "$Q/post" > /dev/null 2>&1 || true; sh "$HERE/github.sh" close "$i" > /dev/null 2>&1 || true   # v0.26.10.27.3: its again item now
      rec "$k" known "$cm $*" "$BY" settled ;;
    grade:*:lost) v=${1:-}; [ $# -gt 0 ] && shift; x=$(printf %s "$k" | cut -d: -f2); case $v in again) sh "$HERE/grade.sh" again "$x" > /dev/null || die "ask $x was not lost"; rec "$k" again "$*" "$BY" 'asked again' ;;
        no) sh "$HERE/grade.sh" withdraw "$x" > /dev/null; rec "$k" no "$*" "$BY" withdrawn ;; *) die 'a lost grade ask: again or no' ;; esac ;;
    grade:*) v=${1:-}; [ $# -gt 0 ] && shift; x=$(printf %s "$k" | cut -d: -f2); j=$(printf %s "$k" | cut -d: -f3); w=$(sed -n "$((j + 1))p" "$D/grade/$x/read" | cut -f2- | tr '\t' ' ')
      case $v in   # v0.26.10.27.2 (R2): 7.4's answers but later, for a grade ask belongs to no stage
        row|fix) t=row; case $w in *'finding: rule'*) t='rule row, its places counted in covers:, armed in every later ticket' ;; *'finding: bug'*) t='row, a regression row once accepted' ;; esac
          rec "$k" "$v" "$*" "$BY" 'to the door: SP drafts its row'; echo "$k" >> "$Q/doors"; echo "door: /vid fix — a new $t, for grade ask #$x's line: $w ($WHO: $*) · draft it with --for $k" ;;
        no) rec "$k" no "$*" "$BY" ruled ;;
        known) kn "$w"; rec "$k" known "$*" "$BY" ruled "$KT" ;;
        *) die 'a grade finding: row, fix, no, or known' ;; esac ;;
    # part D: the low findings of a stage, chosen at once; nothing recorded unless every number is a line of the list with no ruling
    stage:*:*:lows) case $BY in owner|delegate) ;; *) die "which low findings are worked on is the owner's choice, never $BY's; nothing recorded" ;; esac; x=$(printf %s "$k" | cut -d: -f2); c=$(printf %s "$k" | cut -d: -f3)
      [ "${1:-}" = act ] && [ $# -ge 2 ] || die 'the low findings of a stage: act <numbers, as 3,7>|none "<words>"'; nu=$2; shift 2; ow=$(printf '%s' "$*" | tr '\t\n' '  '); [ -n "$(printf '%s' "$ow" | tr -d ' ')" ] || die "the answer to $QT needs the owner's words"
      lunr "$D/stage/$x/$c/lows" > "$QW/lu" 2>/dev/null || :; [ -s "$QW/lu" ] || die "$QT has no low finding left to rule"
      case $nu in none) : > "$QW/ln" ;; ''|*[!0-9,]*|,*|*,|*,,*) die "act $nu: the numbers of the list, as 3,7, or none; nothing recorded" ;; *) printf '%s\n' "$nu" | tr ',' '\n' > "$QW/ln" ;; esac
      nb=$(awk -F'\t' -v L="$QW/lu" 'BEGIN { while ((getline l < L) > 0) { split(l, x, "\t"); I[x[1]] = 1 } } !($1 in I) { print $1; exit }' "$QW/ln"); [ -z "$nb" ] || die "$nb is no line of the list with no ruling ($(cut -f1 "$QW/lu" | paste -sd ',' -)); nothing recorded"
      m=$(lowto "$x"); ks=''; ws=''; rec "$k" "act $nu" "$ow" "$BY" "$([ "$nu" = none ] && echo ruled || echo "to the door: SP drafts their rows${m:+, into stage $m}")"
      while IFS=$TAB read -r n lk lw; do if grep -qx "$n" "$QW/ln"; then rec "$lk" row "$ow" "$BY" 'to the door: SP drafts its row'; echo "$lk" >> "$Q/doors"; ks=$ks,$lk; ws="$ws; ${lw#finding: }"
        else kn "$lw"; rec "$lk" known "$ow" "$BY" ruled "$KT"; fi; done < "$QW/lu"
      if [ -n "$m" ]; then w="into a step of stage $m, moved by the owner"; elif manual; then w=$(nextst "$x"); w="placed by the re-plan${w:+, in a step of stage $w}"; else w="a ticket's into that ticket's step, the stage's into a step of stage $x"; fi
      [ -z "$ks" ] || echo "door: /vid fix — a new row for each finding chosen at stage $x's end: ${ws#; } ($WHO: $ow) · one draft, with --for ${ks#,} · $w · $([ "$BY" = owner ] && echo "it lands on this answer: answer draft:<n> --by RM yes \"$k\"" || echo 'its draft is asked')" ;;
    stage:*) v=${1:-}; [ $# -gt 0 ] && shift; w=$(s_all | awk -F'\t' -v k="$k" '$1 == k { print $5; exit }'); x=$(printf %s "$k" | cut -d: -f2)
      case $v in
        same) [ "$BY" = RM ] || die "same is ViD's own (--by RM): rule $QT row, no, known or later <M>"; o=${1:-}; [ $# -gt 0 ] && shift   # one problem, one answer: the grade line, settled by the finding that explains it
          [ -n "$(printf '%s' "$*" | tr -d ' \t')" ] || die 'same <the finding'"'"'s key> "<why it is the same>"'
          case $w in 'grade '*' partial — '*|'grade '*' facade — '*) ;; *) die "$QT is the owner's: same settles a grade line that says partial or facade alone; nothing recorded" ;; esac
          case $o in "${k%:*}":[0-9]*) ;; *) die "$QT is the owner's: $o is no finding of the same candidate's grade; nothing recorded" ;; esac
          case $(s_all | awk -F'\t' -v k="$o" '$1 == k { print $5; exit }') in 'finding: '*) ;; *) die "$QT is the owner's: $o is no finding of the same candidate's grade; nothing recorded" ;; esac
          rec "$k" "same $o" "$*" "$BY" 'settled by that finding' ;;
        row|fix) [ "$BY" != RM ] || { w0=$(byspec "$k" "$w" "$*"); [ -z "$w0" ] || die "$QT is the owner's: $w0; nothing recorded"; }
          t=row; case $w in *'finding: rule '*) t='rule row, its places counted in covers:' ;; *'finding: bug '*) t='row, a regression row once accepted' ;; esac
          rec "$k" "$v" "$*" "$BY" 'to the door: SP drafts its row'; echo "$k" >> "$Q/doors"; echo "door: /vid fix — a new $t for stage $x's finding: $w ($WHO: $*) · draft it with --for $k" ;;
        waits) waits_ "$k" "$w" "$x" "$*" ;;
        no) rec "$k" no "$*" "$BY" ruled ;;
        known) kn "$w"; rec "$k" known "$*" "$BY" ruled "$KT" ;;
        later) M=${1:-}; [ $# -gt 0 ] && shift; case $M in ''|*[!0-9]*) die 'later <M>: a stage number' ;; esac; [ "$M" -gt "$x" ] || die "later $M: stage $M is not after stage $x"
          sfile STAGES.md | sed -n '/^```vid-stages/,/^```$/p' | awk -F'|' -v m="$M" '{ k = $1; gsub(/[ \t]/, "", k); sub(/^STAGE-0*/, "", k); if (k == "") k = 0 } k == m && $1 ~ /STAGE-/ { f = 1 } END { exit !f }' || die "later $M: no stage $M in STAGES.md"
          printf '%s\t%s\t%s\tstage %s\n' "$k" "$M" "$w" "$x" >> "$Q/moves"; rec "$k" "later $M" "$*" "$BY" "moved to stage $M" ;;
        *) die 'a stage finding: row, fix, no, known, waits, or later <M>' ;; esac ;;
    context:window) v=${1:-}; [ $# -gt 0 ] && shift; case $v in   # v0.26.10.26.7 (R13): yes writes the setting; the event either way
        yes) mkdir -p .claude; if [ ! -f .claude/settings.json ] || [ "$(tr -d ' \t\r\n' < .claude/settings.json)" = '{}' ] || [ ! -s .claude/settings.json ]; then printf '{\n  "autoCompactWindow": 300000\n}\n' | put .claude/settings.json
            else awk '!d && index($0, "{") { i = index($0, "{"); print substr($0, 1, i); print "  \"autoCompactWindow\": 300000,"; r = substr($0, i + 1); if (r ~ /[^ \t]/) print r; d = 1; next } { print }' .claude/settings.json > "$Q/cs" && put .claude/settings.json < "$Q/cs"; fi
          ev 'context-window requested=300000'; rec "$k" yes "$*" "$BY" 'set to 300000' ;;
        no) ev 'context-window requested=declined'; rec "$k" no "$*" "$BY" declined ;; *) die 'the compaction question: yes or no' ;; esac ;;
    hold:*) v=${1:-}; [ $# -gt 0 ] && shift; [ "$v" = continue ] || die 'the setup hold: continue'; holding || die 'the setup hold is off already'
      if grep -q '^run: *stopped owner asked to pause' "$RS"; then cmd_control continue "$*"; exit 0; fi   # a recorded pause first: continue ends it, the hold stays
      hold_off "$*"; rec "$k" continue "$*" "$BY" 'hold off' ;;   # v0.26.10.26.7 (R2)
    draft:*) x=${k#draft:}; X=$D/drafts/$x; v=${1:-}; [ $# -gt 0 ] && shift; case $v in
        yes) LW=${*:-yes}; aw=$*; LB=''
          if [ "$BY" = RM ]; then [ -f "$X/base" ] || die "no draft $x"; for z in landed declined replaced; do [ ! -f "$X/$z" ] || die "draft $x is $z already"; done
            case "$*" in question:*) wd=$(dcrit "$x" "$*"); [ -n "$wd" ] || { LW=$(cat "$QW/aw"); aw=$LW; } ;;   # part O
              stage:*:*:lows) wd=$(dact "$x" "$*"); [ -n "$wd" ] || { LW=$(cat "$QW/aw"); aw=$LW; } ;;   # part D: the owner chose these, in words the landing keeps as theirs
              *) LB=1; wd=$(dspec "$x"); [ -n "$*" ] || ! grep -qv '^later:' "$X/for" 2>/dev/null || wd='no requirement it breaks is named' ;; esac
            [ -z "$wd" ] || { : > "$X/asked"; cmd_sync > /dev/null; echo "asked $(num "$k") draft $x"; says; die "draft $x is the owner's to answer, and is asked: $wd; nothing landed"; }; : > "$X/asked"; fi   # asked: a landing that waits for a continue stays in the list
          set -- "$x" --words "$LW"; case $BY in delegate|stand-in) set -- "$@" --by "$BY" ;; esac; [ -z "$LB" ] || { set -- "$@" --by RM; echo "$LW" > "$X/byspec"; }; rc=0; sh "$HERE/land.sh" "$@" > "$Q/land" 2>&1 || rc=$?; cat "$Q/land"
          [ "$rc" = 0 ] || landing_recover   # FP-P2 OW-5: a landing child stopped while this answer lives is rolled back here, before the sync
          case $rc in 0) : > "$X/state"; rec "$k" yes "$aw" "$BY" landed ;; 3) echo 'waits for continue: say yes again after continuing' > "$Q/xs" || exit 1; put "$X/state" < "$Q/xs" || exit 1; ev "queue-waits what=draft n=$x" ;;
            4) w=$(sed -n 's/^ViD land: .*HEAD moved since draft [0-9]* was drafted on [0-9a-f]*\(: .* changed in [0-9a-f]*\).*/\1/p' "$Q/land" | head -n 1)   # SC-11: the files and the commit that staled it
              echo "stale: HEAD moved since it was drafted$w, and SP redrafts it" > "$Q/xs" || exit 1; put "$X/state" < "$Q/xs" || exit 1; ev "queue-stale what=draft n=$x" ;; *) echo "refused, nothing landed: $(grep -m 1 'refused' "$Q/land" | sed 's/^ViD land: refused — //')" > "$Q/xs" || exit 1; put "$X/state" < "$Q/xs" || exit 1; ev "queue-refused what=draft n=$x" ;; esac
          cmd_sync > /dev/null; [ "$rc" = 0 ] || exit "$rc" ;;
        no) : > "$X/declined"; rec "$k" no "$*" "$BY" declined
          for _c in $(sed -n 's/^question://p' "$X/for" 2>/dev/null); do ! crat "$_c" > /dev/null || echo "$_c" >> "$Q/arch"; done ;; *) die 'a draft: yes or no' ;; esac ;;   # part O: its criterion stands, so its ticket is decided again
    # SPEC-ON-GITHUB part 2, R17: yes runs change.sh land, no change.sh no, which record and post; the item goes by the change's own state
    change:*) x=${k#change:}; v=${1:-}; [ $# -gt 0 ] && shift; case $v in yes|no) ;; *) die 'a change: yes or no' ;; esac
      case $BY in RM|stand-in) die "$QT is a change to the spec somebody handed in: its yes and its no are the owner's alone (no --by $BY)" ;; esac
      ch_items > "$QW/ci"; _ca=$(grep "^$x " "$QW/chids") || die "change #$x asks nothing now; nothing recorded"
      grep -qxF -- "$_ca" "$Q/shown" 2>/dev/null || die "$QT asks something else than the owner was last shown, or was not shown yet; nothing recorded. It is put to them as it stands at the round's next step, or at the call's end: take their answer after that — asked now: $(awk -F'\t' -v k="$k" '$1 == k { print $3 }' "$QW/ci")"
      _cw=${*:-$v}; if [ "$v" = no ]; then set -- "$x" "$_cw"; else v=land; set -- "$x" --words "$_cw"; [ "$BY" = owner ] || set -- "$@" --by "$BY"; fi; rc=0; sh "$HERE/change.sh" "$v" "$@" > "$Q/land" 2>&1 || rc=$?; cat "$Q/land"
      [ "$rc" = 0 ] || landing_recover; ns=$(chst_ "$x" | cut -f2)
      [ "$ns" = asked ] || rec "$k" "$([ "$v" = no ] && echo no || echo yes)" "$_cw" "$BY" "$(case $v:$rc:$ns in (no:*) echo 'not taken' ;; (land:0:*) echo landed ;; (*:yes) echo 'not in yet' ;; (*:review) echo 'to be reviewed, and asked again' ;; (*) echo 'closed, not in' ;; esac)"
      cmd_sync > /dev/null; [ "$rc" = 0 ] || exit "$rc" ;;
    pduty:*) [ "$BY" = owner ] || die "a production duty's known is the owner's alone, never $BY's"; [ "${1:-}" = known ] && [ -n "${2:-}" ] || die 'a production duty: known "<words>"'; shift
      rec "$k" known "$*" "$BY" ruled ;;   # 0.26.11.1.1 (R3)
    close:*/cs:stand-in:*) [ "$BY" = owner ] || die "a stand-in row is the owner's alone, never $BY's"; v=${1:-}; [ $# -gt 0 ] && shift; s=$(printf %s "$k" | cut -d: -f2); r=$(printf %s "$k" | cut -d: -f4); CF=$(cdir "$s")   # 0.26.11.1.1 (R4)
      case $v in limit) [ -n "$*" ] || die 'limit "<words>": why it is paid against a stand-in'; n0=$(printf %s "$k" | cut -d: -f5)
          { grep -v "^row $r " "$HAND" || true; printf 'row %s paid | stand-in: CS #%s against a stand-in, a known limit: %s (the owner)\n' "$r" "$n0" "$(printf '%s' "$*" | tr '\n|' '  ')"; } > "$Q/h" || exit 1; put "$HAND" < "$Q/h" || exit 1; x0=${s#stage-}; ev "stage-paid stage=${x0%%/*} row=$r issue=$n0 by=limit" ;;
        again) echo "$r" >> "$CF/stand-in-again" ;; *) die 'a stand-in row: limit "<words>" or again' ;; esac
      grep -v "^stand-in $r " "$CF/items" > "$Q/ci" || true; put "$CF/items" < "$Q/ci" || exit 1; rec "$k" "$v" "$*" "$BY" ruled ;;
    close:*/d1:notreal:*) v=${1:-}; [ $# -gt 0 ] && shift; CF=$(cdir "$(printf %s "$k" | cut -d: -f2)"); rn=$(printf %s "$k" | cut -d: -f4); ri=$(sed -n "s/^issue$TAB//p" "$CF/ask" | head -n 1)   # 0.26.11.1.3 (R3)
      case $v in again) echo 'allow refused' >> "$CF/again" ;;
        known|row) [ "$BY" = owner ] || die "a real check's $v is the owner's alone, never $BY's"; [ -n "$*" ] || die "$v \"<words>\""
          printf '%s\t%s\t%s\t%s\t%s\n' "$ri-$rn" "$(printf '%s' "$*" | tr '\t\n' '  ')" "$BY" "$(stamp)" "$v" >> "$D/real-known"
          [ "$v" != row ] || { echo "$k" >> "$Q/doors"; echo "door: /vid fix — a new row for the real check #$ri-$rn (the owner: $*) · draft it with --for $k"; } ;;
        *) die 'a real check not done: again, known "<words>" or row "<words>"' ;; esac
      grep -v "^notreal $rn " "$CF/items" > "$Q/ci" || true; put "$CF/items" < "$Q/ci" || exit 1; rec "$k" "$v" "$*" "$BY" ruled ;;
    close:*/d1:notdone:*) v=${1:-}; du=$(printf %s "$k" | cut -d: -f4); [ "$v" = known ] || { [ "$v" = again ] || die 'a duty not done: again, or known "<words>"'; echo 'allow refused' >> "$(cdir "$(printf %s "$k" | cut -d: -f2)")/again"; }   # 0.26.11.1.1 (R3)
      CF=$(cdir "$(printf %s "$k" | cut -d: -f2)"); if [ "$v" = known ]; then [ "$BY" = owner ] || die "a duty's known is the owner's alone, never $BY's"; shift; [ -n "$*" ] || die 'known "<words>"'
        printf '%s\t%s\t%s\t%s\n' "$du" "$(printf '%s' "$*" | tr '\t\n' '  ')" "$BY" "$(stamp)" >> "$D/duties-known"; ev "duty-known duty=$du by=$BY"; else shift; fi
      grep -v "^notdone $du " "$CF/items" > "$Q/ci" || true; put "$CF/items" < "$Q/ci" || exit 1; rec "$k" "$v" "$*" "$BY" ruled ;;
    close:*) v=$1; shift; s=$(printf %s "$k" | cut -d: -f2); ch=$(printf %s "$k" | cut -d: -f4)
      CF=$(cdir "$s"); case $v in again) case $k in close:*/w1:*|close:*/d2:*) echo "allow again" >> "$CF/again" ;; close:*/d1:*|close:*/rh:*) echo "allow $(printf %s "$k" | cut -d: -f3)" >> "$CF/again" ;; close:*:lost:*|close:*:twice:*) case $k in close:*:lost:*) ! grep -qxF "$ch" "$CF/same" 2>/dev/null || [ -n "$*" ] || die "chunk $ch read the same as the attempt before, at this commit: a bare again reads the same — answer again \"<what must change first>\", which DevAgent is told, or limit"   # 0.26.10.28.10 (R2)
            [ -z "$*" ] || printf '%s\t%s\n' "$ch" "$(printf '%s' "$*" | tr '\t\n' '  ')" >> "$CF/againwhy" ;; esac; echo "allow $ch" >> "$CF/again" ;;
          close:*:shrink:*) echo 'allow shrink' >> "$CF/again" ;;   # 0.26.10.29.2 (R7): the fix line, the rows red twice too; answered, its red items, held back, come again at the next decide
          *) die 'again is for a lost chunk or a row red again after its fix; a red one has its fix ticket, or a limit' ;; esac ;;
        close) case $k in close:*/w1:*) ;; *) die 'close without the walk answers a walk that could not be made alone' ;; esac   # 0.26.10.28.6 (R1 (b)); FB-7 C1: no browser, or nothing the product let it use; or no signed-in claude
          [ "$*" = 'without the walk' ] || die 'the answer is: close without the walk'
          [ "$BY" = owner ] || die "close without the walk is the owner's answer alone, never $BY's"
          for o in done withdrawn none limit; do [ ! -f "$CF/$o" ] || die "this walk has ended already ($o): nothing to close"; done   # one outcome alone, never a second
          ws=$(ls "$CF" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -n 1); [ -n "$ws" ] && [ "$(cut -f1 "$CF/$ws/read" 2>/dev/null)" = not-done ] || ws=''; case ${ws:+$(cut -f2 "$CF/$ws/read")} in 'browser: none') wl='no browser on this machine' ;; 'nothing could be used: '*) wl=$(cut -f2 "$CF/$ws/read") ;; 'no signed-in claude command on this computer'*) wl='no signed-in claude command on this computer' ;;
            *) die 'close without the walk answers a walk not done for want of a browser or of a signed-in claude command, or of which nothing could be used, alone: answer again' ;; esac
          printf 'walk not done: %s\nthe owner, %s\n' "$wl" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" > "$Q/wl" || exit 1; put "$CF/limit" < "$Q/wl" || exit 1
          sh "$HERE/walk.sh" pending > /dev/null 2>&1 || true; ev "walk-limit stage=$(printf %s "$s" | sed 's/^stage-//; s/\/.*//') candidate=$(printf %s "$s" | cut -d/ -f2) by=owner" ;;   # the CS issue kept open for the walk closes
        limit) LT=$(c_items | awk -F'\t' -v k="$k" '$1 == k { print $3; exit }' | sed -n 's/.* · \(after limit: .*\)$/\1/p')   # FB-7 A3: what it does, said with the answer too
          lw=$(printf '%s' "$*" | tr '\t\n' '  '); case $k in close:*/w1:*) die "a walk holds no row: answer again" ;; esac; case $ch in p1cx|s1|d1) die "the rest chunk, S1 and D1 hold no row: answer again" ;; esac; case $k in close:*:twice:*) rs=$ch ;; close:*:shrink:*) rs=$(sed -n "s/^shrink $ch \(.*\) · before: .*/\1/p" "$CF/items" | tail -n 1) ;; *) rs=$(sed -n "s/^[a-z]* $ch //p" "$CF/items" | sed 's/ · .*//' | tr ' ' '\n' | sed 's/^[^:]*://' | grep '^[A-Z]' | awk '!s[$0]++') ;; esac; for r in $rs; do sh "$HERE/decide.sh" rule "$r" limit ${lw:+"$lw"} --by "$BY" > /dev/null 2>&1 && continue
            ts=$(awk -F'\t' -v r="$r" 'index($1, r "-T") == 1 { print $1 }' "$D/state"); [ -n "$ts" ] || die "the ruling on $r was refused"; for x in $ts; do sh "$HERE/decide.sh" rule "$x" limit ${lw:+"$lw"} --by "$BY" > /dev/null || die "the ruling on $x was refused"; done; done ;; *) die 'a close: again or limit (or, for a walk with no browser, no signed-in claude command or of which nothing could be used, close without the walk)' ;; esac
      case $k in close:*:twice:*) grep -v "^twice $ch " "$CF/items" > "$Q/ci" || true ;; close:*:shrink:*) grep -v -e "^shrink $ch " -e '^red ' "$CF/items" > "$Q/ci" || true ;; *) grep -v " $ch\( \|$\)" "$CF/items" > "$Q/ci" || true ;; esac; put "$CF/items" < "$Q/ci" || exit 1; rec "$k" "$v" "$*" "$BY" ruled; [ -z "${LT:-}" ] || echo "$LT" ;;
  esac; echo "answered $QT"; }
# --- v0.26.10.26.3 (stage 7.3; R1–R3): the table's lines, the cost of each ticket, the regression tripwire. ViD's records alone ---
# EP: an awk function, an ISO UTC time to seconds; HM: seconds as `<h> h <m> m`
EP='function ep(s,   y, m, d, a) { if (s !~ /^[0-9]{4}-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z?$/) return -1; y = substr(s, 1, 4) + 0; m = substr(s, 6, 2) + 0; d = substr(s, 9, 2) + 0; if (m <= 2) { y--; m += 12 }
    a = int(365.25 * (y + 4716)) + int(30.6001 * (m + 1)) + d - 2440588 - 1524 + 2 - int(y / 100) + int(int(y / 100) / 4); return a * 86400 + substr(s, 12, 2) * 3600 + substr(s, 15, 2) * 60 + substr(s, 18, 2) }
  function hm(x) { return int(x / 3600) " h " int((x % 3600) / 60) " m" }
  function kv(l, k,   n, a, i) { n = split(l, a, " "); for (i = 1; i <= n; i++) if (index(a[i], k "=") == 1) return substr(a[i], length(k) + 2); return "" }'
# rjoin: $QW/rst, `<row> TAB <state> TAB <stage> TAB <class> TAB <marks> TAB <fault-proven 1|0>` for each row of planner.sh rows: its handed
# `row` line where one stands, else its newest decision (.vid/decide/state); a journey with neither, its transitions' (failing or held if any
# is, accepted only when every one is). States in one word: accepted-by-ruling, known-limit, evidence-missing; `-` for none
rjoin() { mustread "$QW/plr0" planner rows; grep -v '^#' "$QW/plr0" > "$QW/plr"; cat "$HAND" > "$QW/hd" 2>/dev/null || : > "$QW/hd"; cat "$D/state" > "$QW/ds" 2>/dev/null || : > "$QW/ds"
  awk -F'\t' 'FILENAME == ARGV[1] { if ($0 ~ /^row /) { split($0, a, " "); w = a[3]; sub(/\|.*/, "", w); H[a[2]] = w; FP[a[2]] = (index($0, " fault-proven ") > 0) } next }
    FILENAME == ARGV[2] { s = $2; gsub(/ /, "-", s); S[$1] = s; next }
    $2 == "tr" { TR[$3] = TR[$3] " " $1; next } $2 == "row" { O[++n] = $1; G[$1] = $5; C[$1] = $6; M[$1] = $7 }
    END { for (i = 1; i <= n; i++) { r = O[i]; s = "-"; if (r in H) s = H[r]; else if (r in S) s = S[r]; else if (TR[r] != "") { m = split(TR[r], t, " "); f = 0; h = 0; ok = 0; d = 0
          for (k = 1; k <= m; k++) { x = (t[k] in S) ? S[t[k]] : "-"; if (x == "failing") f = 1; else if (x == "held") h = 1; else if (x ~ /^(accepted|accepted-by-ruling|owed|passing)$/) ok++; if (x != "-") d = 1 }
          s = f ? "failing" : h ? "held" : (m && ok == m) ? "accepted" : d ? "evidence-missing" : "-" }
        print r "\t" s "\t" G[r] "\t" C[r] "\t" M[r] "\t" (FP[r] + 0) } }' "$QW/hd" "$QW/ds" "$QW/plr" > "$QW/rst" 2>/dev/null || : > "$QW/rst"; }
# tix: $QW/tix, `<ticket> TAB <kind> TAB <step> TAB <published at> TAB <rows, space-separated> TAB <withdrawn 1|0> TAB <rows as published>`, by
# .vid/tw/log, its newest rows and its first; no task (lib.sh notask)
tix() { awk "$EP"' $1 == "published" || $1 == "amended" { t = $2; if (!(t in K)) O[++n] = t; if ($1 == "published" && !(t in P)) { P[t] = kv($0, "at"); R0[t] = kv($0, "rows"); gsub(/,/, " ", R0[t]) } K[t] = kv($0, "kind"); S[t] = kv($0, "step"); R[t] = kv($0, "rows"); gsub(/,/, " ", R[t]) }
    $1 == "withdrawn" { W[$2] = 1 } END { for (i = 1; i <= n; i++) { t = O[i]; print t "\t" K[t] "\t" S[t] "\t" P[t] "\t" R[t] "\t" (W[t] + 0) "\t" R0[t] } }' .vid/tw/log 2>/dev/null | notask > "$QW/tix" || : > "$QW/tix"; }
# ctime <step>: the step's close, in seconds, while its handed `closed` line stands: the newest close-closed event, or for C3's line
# (stage 7.1) the passed stage-c3 event of the stage folder whose ask names that issue; nothing while it is open
ctime() { l=$(grep "^closed $1 " "$HAND" 2>/dev/null | tail -n 1); [ -n "$l" ] || return 0; i=$(printf '%s\n' "$l" | sed -n 's/.*stand-in: C3 #\([0-9][0-9]*\).*/\1/p')
  if [ -n "$i" ]; then for a in "$D"/stage/*/*/ask; do [ -f "$a" ] && awk -F'\t' -v i="$i" '$1 == "issue" && $2 == i { f = 1 } END { exit !f }' "$a" || continue; x=${a%/ask}; c=${x##*/}; x=${x%/*}; n=${x##*/}
      awk "$EP"' $1 == "stage-c3" && kv($0, "stage") == N && kv($0, "ask") == C && kv($0, "result") == "passed" { t = ep(kv($0, "at")) } END { if (t != "") print t }' N="$n" C="$c" .vid/metrics-events 2>/dev/null; return 0; done
  else awk "$EP"' $1 == "close-closed" && kv($0, "step") == S { t = ep(kv($0, "at")) } END { if (t != "") print t }' S="$1" .vid/metrics-events 2>/dev/null; fi; }
# cmd_cost [<step>]: one line a published ticket, under its step (R2), then the questions to the owner, then ViD's rounds
# qcount (the testing strategy, part O): the questions put to the owner, a line a stage, `questions to the owner · stage <N>: <n>, asked twice on
# the same row or item <m>[ (<which>)]`, those of no stage last; none asked, no line. Each key of the owner's list once, and once more for each
# time it was asked again after an answer; a held row, a problem no test shows, a sign-off, a close's row and a question of the dev side that
# names a row are asked on that row (the first it names), any other on its own item. Its stage is the row's, its ticket's step's, or the one its key names. A trigger, a move,
# what takes no answer, and what ViD answered itself are none
qcount() { [ -s "$Q/ids" ] || return 0; sstg; rjoin; [ -f "$RD" ] && cat "$RD" > "$QW/qd" || : > "$QW/qd"
  awk -F'\t' -v A="$Q/answers" -v QF="$Q/questions" -v PR="$QW/plr" -v ST="$QW/sst" -v LG=.vid/tw/log -v IT="$Q/items" -v RD="$QW/qd" -v MG="$D/merges" 'function rowin(s) { return match(s, /[A-Z]+-[0-9]+/) ? substr(s, RSTART, RLENGTH) : "" }
    BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); if (x[5] == "owner" || x[5] == "delegate") N[x[2]]++; else V[x[2]] = 1 } while ((getline l < QF) > 0) { split(l, x, "\t"); W[x[1]] = x[3] } while ((getline l < IT) > 0) { split(l, x, "\t"); OP[x[1]] = 1 }
      while ((getline l < PR) > 0) { split(l, x, "\t"); if (x[2] == "row") RG[x[1]] = x[5] } while ((getline l < ST) > 0) { split(l, x, "\t"); SS[x[1]] = x[2] } while ((getline l < RD) > 0) { split(l, x, "\t"); if ((x[1] == "open" || x[1] == "merged") && x[3] ~ /^[0-9]+$/) P[x[2]] = x[3] }
      while ((getline l < MG) > 0) { split(l, x, "\t"); if (x[2] ~ /^[0-9]+$/) P[x[1]] = x[2] } while ((getline l < LG) > 0) { n = split(l, x, " "); if (x[1] == "published") for (i = 3; i <= n; i++) if (x[i] ~ /^step=/) T[x[2]] = SS[substr(x[i], 6)] } }
    { k = $1; if (k ~ /^(trigger|move|specpr|devagent-unknown):/ || (!(k in N) && (k in V))) next
      n = split(k, a, ":"); s = k; g = ""; if (a[1] ~ /^(held|unmet|signoff)$/) s = rowin(a[2]); else if (a[1] == "close") { if (n > 2 && (r = rowin(a[n])) != "" && (r in RG)) s = r; g = (a[2] ~ /^stage-/) ? substr(a[2], 7) + 0 : SS[substr(a[2], 1, index(a[2] "/", "/") - 1)] }
      else if (a[1] == "stage" || a[1] == "production") g = a[2]; else if (a[1] ~ /^(question|findings?)$/) { t = (a[2] in P) ? P[a[2]] : a[2]; g = T[t]; w = (a[1] == "question") ? W[a[2] ":" a[3]] : ""; while ((r = rowin(w)) != "") { if (r in RG) { s = r; break } w = substr(w, index(w, r) + length(r)) } }
      if (s in RG) g = RG[s]; if (g == "") g = "-"; c = N[k] + 0; if (c == 0 || (k in OP)) c++; if (!(g in G)) { G[g] = 1; O[++m] = g } C[g] += c; if (!((g, s) in K)) I[g] = I[g] "\t" s; K[g, s] += c }
    END { for (i = 2; i <= m; i++) { x1 = O[i]; for (j = i - 1; j > 0 && (O[j] == "-" || (x1 != "-" && O[j] + 0 > x1 + 0)); j--) O[j + 1] = O[j]; O[j + 1] = x1 }
      for (i = 1; i <= m; i++) { g = O[i]; n = split(substr(I[g], 2), a, "\t"); w = ""; d = 0; for (j = 1; j <= n; j++) if (K[g, a[j]] > 1) { d++; w = w (w == "" ? "" : ", ") a[j] } print "questions to the owner · " (g == "-" ? "of no stage" : "stage " g) ": " C[g] ", asked twice on the same row or item " d (w == "" ? "" : " (" w ")") } }' "$Q/ids"; }
cmd_cost() { tix; : > "$QW/ct"; for s in $(cut -f3 "$QW/tix" | sort -u); do c=$(ctime "$s"); [ -n "$c" ] || ! grep -q "^closed $s " "$HAND" 2>/dev/null || c=-1; [ -z "$c" ] || printf '%s\t%s\n' "$s" "$c" >> "$QW/ct"; done
  { for f in .vid/results/pr-*-*.txt; do [ -f "$f" ] && sed -n '1s/^ticket \([0-9][0-9]*\), pull request \([0-9][0-9]*\), .*/P \2 \1/p' "$f"; done; awk '{ print "P " $1 " " $2 }' "$D/accepted-at" 2>/dev/null
    for f in "$D"/pr-*-*.txt; do [ -f "$f" ] && [ "$(sed -n 2p "$f")" = 'ticket: accepted' ] || continue; b=${f##*/pr-}; b=${b%.txt}; echo "A ${b%%-*} ${b#*-}"; done; } > "$QW/cpa" 2>/dev/null
  cat "$D/accepted-at" > "$QW/aa" 2>/dev/null || : > "$QW/aa"; cat "$D/log" > "$QW/dl" 2>/dev/null || : > "$QW/dl"
  awk -F'\t' "$EP"' function base(r) { sub(/-T[0-9]+$/, "", r); return r } function ok(s) { return s ~ /^(accepted|accepted by ruling|owed)$/ }
    FILENAME == ARGV[1] { if ($0 ~ /^P /) { split($0, a, " "); PT[a[2]] = a[3] } else { split($0, a, " "); AH[a[2] " " a[3]] = 1 } next }
    FILENAME == ARGV[2] { split($0, a, " "); if (!(a[2] in AT)) { AT[a[2]] = ep(kv($0, "at")); ATS[a[2]] = kv($0, "at"); AHD[a[2]] = a[3] } next }
    FILENAME == ARGV[3] { CT[$1] = $2; next }
    FILENAME == ARGV[4] { if (!($2 in PT)) next; t = PT[$2]; L[t, ++nl[t]] = $0; next }
    { t = $1; if (ONE != "" && $3 != ONE) next; if (!($3 in SN)) { SN[$3] = 1; SO[++ns] = $3 } TS[$3] = TS[$3] " " t; K[t] = $2; PB[t] = ep($4); RW[t] = ($7 != "") ? $7 : $5 }
    END { for (j = 1; j <= ns; j++) { s = SO[j]; m = split(TS[s], ts, " "); la = -1; unk = 0
        for (k = 1; k <= m; k++) { t = ts[k]; ac[t] = 0; acc[t] = ""; split("", HS); nh = 0; first = ""; done = 0; split("", HD); split("", FB); split("", HB)
          for (i = 1; i <= nl[t]; i++) { split(L[t, i], x, "\t"); if (first == "") first = x[1] " " x[3]; if ((t in ATS) ? (x[1] > ATS[t]) : (done && !(x[2] " " x[3] == dp && x[1] == dw))) break; if (!((x[2] " " x[3]) in HS)) { HS[x[2] " " x[3]] = 1; nh++ }
            if (x[1] " " x[3] == first) FB[x[4]] = x[5]; if (x[5] == "held") HD[base(x[4])] = 1
            if (!done && ((t in AHD) ? (x[3] == AHD[t]) : ((x[2] " " x[3]) in AH))) { done = 1; dp = x[2] " " x[3]; dw = x[1] } }
          if (t in AT) { acc[t] = AT[t]; ac[t] = 1 } else if (done) ac[t] = 2
          nr = split(RW[t], rr, " "); na = 0; for (q = 1; q <= nr; q++) { r = rr[q]; if (r in FB) { if (ok(FB[r])) na++; continue } tn = 0; to = 0; for (z in FB) if (index(z, r "-T") == 1) { tn++; if (ok(FB[z])) to++ } if (tn && to == tn) na++ }
          h = 0; for (z in HD) h++
          PA[t] = (ac[t] == 1) ? hm(acc[t] - PB[t]) : (ac[t] == 2) ? "unknown" : "not yet"; HE[t] = nh; FA[t] = na " of " nr; HO[t] = h
          if (s in CT) { if (ac[t] == 1 && acc[t] <= CT[s] && acc[t] > la) la = acc[t]; if (ac[t] == 2) unk = 1 } }
        print s; for (k = 1; k <= m; k++) { t = ts[k]
          if (!(s in CT)) c = "open"; else if (ac[t] == 1 && CT[s] >= 0 && acc[t] > CT[s]) c = "after the close"; else if (ac[t] == 0) c = "not accepted"; else if (unk || la < 0 || CT[s] < 0) c = "unknown"; else c = hm(CT[s] - la)
          print "  " s " #" t " " K[t] " · published to accepted " PA[t] " · heads " HE[t] " · accepted at the first decision " FA[t] " · held " HO[t] " · accepted to closed " c } } }' \
    "$QW/cpa" "$QW/aa" "$QW/ct" "$QW/dl" ONE="${1:-}" "$QW/tix"
  [ -n "${1:-}" ] || qcount
  echo "ViD · rounds $(cat "$D/accepted-log" 2>/dev/null | grep -c . || true)"; }
# cmd_regress: R3 — `<close> TAB <n>` for each close whose numbers give regressions introduced above zero, a step's (<step>/<ask>) or a
# stage's (stage-<N>/<ask>, 7.1's folders); with `carried`, only each step's or stage's newest numbered close, while that step is open
cmd_regress() { for x in "$D"/close/*/* "$D"/stage/*/*; do [ -s "$x/numbers" ] || continue; n=$(sed -n 's/^regressions introduced \([0-9][0-9]*\).*/\1/p' "$x/numbers"); k=${x##*/}; s=${x%/*}; s=${s##*/}
    case $x in "$D"/stage/*) s=stage-$s ;; esac; printf '%s\t%s\t%s\n' "$s" "$k" "${n:-0}"; done | sort -t"$TAB" -k1,1 -k2,2n > "$QW/rg"
  if [ "${1:-}" = carried ]; then awk -F'\t' '{ N[$1] = $3; K[$1] = $2 } END { for (s in N) if (N[s] > 0) print s "\t" K[s] "\t" N[s] }' "$QW/rg" | sort | while IFS=$TAB read -r s k n; do
      case $s in stage-*) ls "$D/stage/${s#stage-}"/*/passed > /dev/null 2>&1 && continue ;; *) grep -q "^closed $s " "$HAND" 2>/dev/null && continue ;; esac; printf '%s close %s: %s\n' "$s" "$k" "$n"; done
  else awk -F'\t' '$3 > 0 { print "regression " $1 "/" $2 " " $3 }' "$QW/rg"; fi; }
# st_lines: R1's lines of the status, after 7.1's
st_lines() { rjoin; tix; P0=$(plan_block "$RS"); BF=$(sed -n 's/^strategy:[[:space:]]*//p' "$RS" | head -n 1 | sed 's/[[:space:]]*$//')
  cur=1; nm=''; if shas STAGES.md; then cur=$(sh "$HERE/stages.sh" current 2>/dev/null || echo 1); nm=$(sfile STAGES.md | sed -n '/^```vid-stages/,/^```$/p' | awk -F'|' -v c="$cur" '{ k = $1; gsub(/[ \t]/, "", k); sub(/^STAGE-0*/, "", k); if (k == "") k = 0 } k == c { n = $2; gsub(/^[ \t]+|[ \t]+$/, "", n); print n; exit }'); fi
  sc=$(sed -n 's/^stage-closed \([0-9][0-9]*\) | stand-in: .*/\1/p' "$HAND" 2>/dev/null | sort -u | grep -c . || true)   # TOY-1: a stage closed, never a full run passed
  echo "stage: $cur${nm:+ — $nm}$(shas STAGES.md || echo ' — one stage, no STAGES.md') · stages closed $sc"
  # the plan's steps: id, name, kind; the open tickets (the round's read)
  printf '%s\n' "$P0" | awk -F'\t' 'FILENAME == ARGV[1] { I[++ni] = $1; next } function ex(w,   o, a, b, p, x, y, i, v) { if (!index(w, "..")) return w; a = substr(w, 1, index(w, "..") - 1); b = substr(w, index(w, "..") + 2)
        p = a; sub(/[0-9]+$/, "", p); x = substr(a, length(p) + 1) + 0; y = substr(b, length(p) + 1) + 0; o = ""; for (i = 1; i <= ni; i++) if (substr(I[i], 1, length(p)) == p && substr(I[i], length(p) + 1) ~ /^[0-9]+$/) { v = substr(I[i], length(p) + 1) + 0; if (v >= x && v <= y) o = o " " I[i] } return substr(o, 2) }
      { l = $0; sub(/^[ \t]*/, "", l) } l ~ /^step[ \t]/ { n = split(l, a, "|"); id = a[1]; sub(/^step[ \t]+/, "", id); gsub(/[ \t]+$/, "", id); nm = ""; kd = "-"; rw = ""
      for (i = 2; i <= n; i++) { f = a[i]; gsub(/^[ \t]+|[ \t]+$/, "", f); if (f ~ /^name:/) { nm = f; sub(/^name:[ \t]*/, "", nm) } else if (f ~ /^kind:/) { kd = f; sub(/^kind:[ \t]*/, "", kd) } else if (f ~ /^rows:/) { sub(/^rows:[ \t]*/, "", f); m = split(f, w, " "); for (k = 1; k <= m; k++) rw = rw (rw == "" ? "" : " ") ex(w[k]) } }
      print id "\t" nm "\t" kd "\t" rw }' "$QW/plr" - > "$QW/steps"
  awk -F'\t' -v GC="$(gclosedl)" -v R=" $(onrec | tr '\n' ' ') " -v T=",${PX}ticket," '$1 == "issue" && !index(GC, " " $2 " ") && (index(R, " " $2 " ") || index("," $3 ",", T)) { print $2 }' "$RD" 2>/dev/null > "$QW/open"   # FB-3 C3
  # FX-27: a fix or a reached ticket's rows were accepted before it was out: one counts there once decided since, or once the ticket is accepted
  awk -F'\t' -v AT="$D/accepted-at" 'BEGIN { while ((getline l < AT) > 0) { split(l, x, " "); AC[x[2]] = 1 } }
    FILENAME == ARGV[1] { S[$1] = $2; next } FILENAME == ARGV[2] { N[$1] = $2; next } FILENAME == ARGV[3] { T[$1] = $0; next }
    FILENAME == ARGV[4] { b = $1; sub(/-T[0-9]+$/, "", b); if ($6 > W[b]) W[b] = $6; next }
    ($1 in T) { split(T[$1], x, "\t"); m = split(x[5], r, " "); a = 0; for (i = 1; i <= m; i++) if (S[r[i]] ~ /^(accepted|accepted-by-ruling|owed|passing|paid)$/ && (x[2] !~ /^(fix|reached)$/ || ($1 in AC) || W[r[i]] > x[4])) a++
      o = o (o == "" ? "" : " · ") "#" $1 " " x[3] (x[3] in N ? " " N[x[3]] : "") ": " a " of " m " rows accepted" } END { print "now: " (o == "" ? "no open ticket" : o) }' "$QW/rst" "$QW/steps" "$QW/tix" "$QW/ds" "$QW/open"
  # left, and the debt's owed rows: each row once, in the first bucket that holds it; a step is started by its ticket or its step-start
  { cat "$QW/tix"; grep '^step-start ' .vid/metrics-events 2>/dev/null || true; } > "$QW/tixs"
  awk -F'\t' -v c="$cur" 'FILENAME == ARGV[1] { if ($0 ~ /^closed /) { split($0, a, " "); CL["closed " a[2]] = 1 } next } FILENAME == ARGV[2] { if ($0 ~ /^step-start /) { for (i = split($0, r, " "); i > 0; i--) if (r[i] ~ /^step=/) PS[substr(r[i], 6)] = 1; next } if ($6 == 0) for (i = split($5, r, " "); i > 0; i--) IN[r[i]] = 1; PS[$3] = 1; next }
    FILENAME == ARGV[3] { if (!($1 in PS) && !(("closed " $1) in CL)) ns++; next }
    $4 ~ /^(record|limit)$/ { next }
    { s = $2; dw = ($5 ~ /(^| )(owed-staging|owed-production|owed-rehearsal|seam)( |$)/) && s !~ /^(paid|known-limit)$/; lt = ($4 == "later" || $3 == "later" || ($3 ~ /^[0-9]+$/ && $3 + 0 > c + 0))
      if (s == "failing") f++; else if (s == "held") h++; else if (dw) d++; else if (lt && s !~ /^(accepted|accepted-by-ruling|owed|passing|paid|known-limit)$/) l++
      else if (s ~ /^(accepted|accepted-by-ruling|owed|passing|paid|known-limit)$/) next; else if (s != "-" || ($1 in IN)) u++; else z++ }
    END { printf "left: steps not started %d · rows failing %d · held %d · not yet decided %d · in no ticket %d · apart: deploy-owed %d · later stages %d\n", ns, f, h, u, z, d, l }' "$QW/hd" "$QW/tixs" "$QW/steps" "$QW/rst"
  # tests: the environments declared, the newest close's red rows by chunk
  nc=$(awk "$EP"' $1 == "close-asked" { print kv($0, "step") "/" kv($0, "ask") }' .vid/metrics-events 2>/dev/null | while read -r x; do [ -f "$D/close/$x/result" ] && echo "$x"; done | tail -n 1)
  [ -n "$nc" ] || nc=$(for s in $(ls "$D/close" 2>/dev/null); do k=$(ls "$D/close/$s" | grep -E '^[0-9]+$' | sort -n | while read -r j; do [ -f "$D/close/$s/$j/result" ] && echo "$j"; done | tail -n 1); [ -z "$k" ] || echo "$s/$k"; done | tail -n 1)
  rc=''; [ -z "$nc" ] || rc=$(awk -F'|' '$2 == "red" { n = split($4, w, " "); o = ""; for (i = 1; i <= n; i++) { r = w[i]; sub(/^[^:]*:/, "", r); if (!((r, $1) in s)) { s[r, $1] = 1; o = o " " r } } printf "%s%s%s", (k++ ? "; " : ""), $1, o }' "$D/close/$nc/chunks" 2>/dev/null)
  [ -n "$rc" ] || [ -z "$nc" ] || [ -s "$D/close/$nc/chunks" ] || rc=$(awk -F'\t' '$2 == "red" { printf "%s%s", (n++ ? " " : "red: "), $1 }' "$D/close/$nc/result")
  st=$(sed -n 's/^stacks=//p' .vid/budget 2>/dev/null | tail -n 1); en=$(sed -n 's/^engines \([^|]*\)|.*/\1/p' "$HAND" 2>/dev/null | tail -n 1 | sed 's/ *$//')
  echo "tests: environments declared ${st:-none}${en:+ · engines $en} · the newest close: ${nc:-none}${nc:+ ${rc:-no red}}"
  # the test state: evidence read only from tickets published after the row's newest landing (.vid/tw/log's order)
  awk -v n=0 '$1 == "published" { P[$2] = ++n } $1 == "landed" { ++n; m = split(kv($0, "ids"), a, ","); for (j = 1; j <= m; j++) if (a[j] != "") print a[j] "\t" n } $1 == "amended" { ++n; m = split(kv($0, "restated"), a, ","); for (j = 1; j <= m; j++) if (a[j] != "") print "#" $2 " " a[j] "\t" n "\t" kv($0, "at") } function kv(l, k,   q, b, i) { q = split(l, b, " "); for (i = 1; i <= q; i++) if (index(b[i], k "=") == 1) return substr(b[i], length(k) + 2); return "" }
    END { for (t in P) print "#" t "\t" P[t] }' .vid/tw/log 2>/dev/null > "$QW/ord" || : > "$QW/ord"
  # each evidence file in the order of its head's first decision (.vid/decide/log): a row's T3 is its newest
  cat "$D/log" > "$QW/dl" 2>/dev/null || : > "$QW/dl"; awk -F'\t' '!(($2 " " $3) in O) { O[$2 " " $3] = ++n; print $2 "-" $3 "\t" n "\t" $1 }' "$QW/dl" > "$QW/eo"
  for f in .vid/results/pr-*-*.txt; do [ -f "$f" ] || continue; t=$(sed -n '1s/^ticket \([0-9][0-9]*\),.*/\1/p' "$f"); b=${f##*/pr-}; b=${b%.txt}; o=$(awk -F'\t' -v b="$b" '$1 == b { print $2 "\t" $3 }' "$QW/eo"); w=${o#*"$TAB"}; o=${o%%"$TAB"*}; [ -n "$t" ] && awk -F'\t' -v t="$t" -v o="${o:-0}" -v w="$w" 'NF == 6 && $1 ~ /^[A-Z]+-/ { print t "\t" o "\t" $0 "\t" w }' "$f"; done > "$QW/evd"
  awk -F'\t' 'FILENAME == ARGV[1] { if ($1 ~ /^#/) { P[substr($1, 2)] = $2; AT[substr($1, 2)] = $3 } else if ($2 > LD[$1]) LD[$1] = $2; next } FILENAME == ARGV[2] { $0 = $0; id = $3; b = id; sub(/-T[0-9]+$/, "", b); if ((b in LD) && !(($1 in P) && P[$1] > LD[b]) && !(P[$1 " " b] > LD[b] && $9 > AT[$1 " " b])) next; if ((id in LD) && !(($1 in P) && P[$1] > LD[id]) && !(P[$1 " " b] > LD[id] && $9 > AT[$1 " " b])) next   # a landed transition, by its own id; a loosened row that stays in its ticket (lib.sh landf), from a head first decided after its amendment
        if ($5 == "red") R2[id] = 1; if ($7 ~ /^proven/) FP[id] = 1; if (!(id in TO) || $2 + 0 >= TO[id]) { TO[id] = $2 + 0; T3[id] = ($6 == "passed") } next }
    FILENAME == ARGV[3] { if ($2 == "tr") TR[$3] = TR[$3] " " $1; next }
    function has(A, r,   m, x, k) { if (TR[r] == "") return (r in A) && A[r]; m = split(TR[r], x, " "); for (k = 1; k <= m; k++) if (!((x[k] in A) && A[x[k]])) return 0; return 1 }
    $4 ~ /^(record|limit)$/ { next } { n++; if (has(R2, $1)) a++; if (has(T3, $1)) p++; if (has(FP, $1) || ($6 == 1 && !($1 in LD))) q++ }
    END { printf "test state: of %d rows · red seen at T2 %d · T3 passed %d · fault proven %d\n", n, a, p, q }' "$QW/ord" "$QW/evd" "$QW/plr" "$QW/rst"
  # the debt: rows whose state is owed, by kind (an undecided deploy-owed row is left's); held rows with their Q lines, deferred rows (breadth first), the regressions carried
  ow=$(awk -F'\t' '$4 ~ /^(record|limit)$/ || $2 != "owed" { next } { for (k = split("staging production rehearsal", K, " "); k > 0; k--) if ($5 ~ ("(^| )owed-" K[k] "( |$)")) c[K[k]]++ } END { printf "staging %d · production %d · rehearsal %d", c["staging"], c["production"], c["rehearsal"] }' "$QW/rst")
  hl=$(awk -F'\t' 'FILENAME == ARGV[1] { if ($1 ~ /^held:/) { r = substr($1, 6); sub(/-T[0-9]+$/, "", r); Q[r] = Q[r] (Q[r] == "" ? "" : ",") $2 } next } $2 == "held" { o = o (n++ ? ", " : "") $1 ($1 in Q ? " " Q[$1] : " no Q line") } END { printf "%d%s", n, (n ? " (" o ")" : "") }' "$Q/ids" "$QW/rst")
  df=0; if [ "$BF" = breadth-first ]; then cat .vid/tw/log > "$QW/tw" 2>/dev/null || : > "$QW/tw"; df=$(awk -F'\t' "$EP"' FILENAME == ARGV[1] { K[$1] = $3; for (i = split($4, r, " "); i > 0; i--) if (r[i] !~ /\.\./) ST[r[i]] = $1; next } FILENAME == ARGV[2] { if ($0 ~ /^(published|amended) / && K[kv($0, "step")] != "hardening") for (i = split(kv($0, "rows"), r, ","); i > 0; i--) FT[r[i]] = 1; next }
      ($1 in ST) && K[ST[$1]] == "hardening" && ($1 in FT) && $2 !~ /^(accepted|accepted-by-ruling|known-limit)$/ { n++ } END { print n + 0 }' "$QW/steps" "$QW/tw" "$QW/rst"); fi
  rg=$(cmd_regress carried | paste -sd ',' - | sed 's/,/, /g')
  echo "debt: owed $ow · held $hl · deferred $df · regressions ${rg:-none}"
  # landings: rows reset over the run, from each landed draft's saved sets
  lr=0; lt=0; ln=0; for x in "$D"/drafts/*; do [ -f "$x/landed" ] || continue; ln=$((ln + 1)); lr=$((lr + $(awk -F'\t' '$1 == "reset" && $3 != "transition"' "$x/sets" 2>/dev/null | grep -c . || true))); lt=$((lt + $(awk -F'\t' '$1 == "reset" && $3 == "transition"' "$x/sets" 2>/dev/null | grep -c . || true))); done
  echo "landings: $ln landed · rows reset $lr · transitions reset $lt"
  # cost: the steps closed since the last update, their tickets' lines; the median published-to-accepted time
  cmd_cost > "$QW/cost"; cl=$(awk -F'\t' -v l="$L" '$2 >= 0 && $2 >= l { print $1 }' "$QW/ct" | paste -sd ' ' -)
  awk -F'\t' "$EP"' FILENAME == ARGV[2] { split($0, a, " "); if (!(a[2] in A)) A[a[2]] = ep(kv($0, "at")); next } FILENAME == ARGV[3] { if ($1 in A) { d[++n] = A[$1] - ep($4) } else u++; next }
    END { for (i = 2; i <= n; i++) { x = d[i]; k = i - 1; while (k > 0 && d[k] > x) { d[k + 1] = d[k]; k-- } d[k + 1] = x }
      printf "cost: steps closed since the last update %s · median published to accepted %s of %d tickets · %d with no accepted-at\n", (CL == "" ? "none" : CL), (n ? hm(d[int((n + 1) / 2)]) : "none"), n, u }' CL="$cl" "$QW/aa" "$QW/tix"
  for s in $cl; do grep "^  $s #" "$QW/cost"; done
  if [ "$BF" = breadth-first ]; then awk -F'\t' 'FILENAME == ARGV[1] { if ($3 == "hardening") { for (i = split($4, r, " "); i > 0; i--) HS[r[i]] = $1 } next }
      ($1 in HS) && $2 !~ /^(accepted|accepted-by-ruling|owed|paid|known-limit)$/ { n++; K[HS[$1]] = 1 } END { for (s in K) k++; printf "hardening: %d rows in %d steps not accepted\n", n, k }' "$QW/steps" "$QW/rst"
  else echo 'hardening: none, depth first'; fi
  echo 'estimate: none in ticket mode: DevAgent'"'"'s pace is its own (V2 §3.7)'; }
# qnums: the owner's items' Q numbers, ` (Q4, Q7, Q9)`, in number order; nothing when there is none
qnums() { [ -s "$Q/items" ] || return 0; cut -f1 "$Q/items" | while IFS= read -r k; do num "$k"; done | grep . | sort -t Q -k2,2n | paste -sd ',' - | sed 's/,/, /g; s/^/ (/; s/$/)/'; }
# orn <value> [<word>]: the value, or a word for nothing, "none" by default, so no field is a bare colon (0.26.10.28.5, R3)
orn() { if [ -n "$1" ]; then printf '%s' "$1"; else printf '%s' "${2:-none}"; fi; }
# qfin: the final stage, STAGES.md's highest (stage 1 with none), as close.sh's finals reads it
qfin() { shas STAGES.md || { echo 1; return; }; sfile STAGES.md | sed -n '/^```vid-stages/,/^```$/p' | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); if (k ~ /^STAGE-/) { sub(/^STAGE-0*/, "", k); if (k == "") k = 0; m = k } } END { print m + 0 }'; }
# mline (GM-1 S1): the status's first line, the project's mode: develop, or GitHub auto or manual (lib.sh ghmode); FB-1 C1: team retired
mline() { if [ "$(sed -n 's/^mode:[[:space:]]*//p' .vid/RUN-STATE.md | head -n 1 | sed 's/[[:space:]]*$//')" != tickets ]; then echo 'mode: develop'; return 0; fi
  case $(ghmode) in auto) echo 'mode: GitHub auto' ;; team) echo 'mode: GitHub team (retired: /vid mode manual)' ;; manual) echo 'mode: GitHub manual' ;; *) echo 'mode: GitHub, who works the tickets not recorded' ;; esac; }
# FB-7 B1: qdev, the status's line while the round's devagent-quiet stands: what the dev side owes, and the age of its last sign. A flag that
# names a DevAgent (PD §4) has a line of its own, from that one's sign, .vid/round/dev-<token>: .vid/round/dev is no longer written then
qdev() { sed -n 's/^devagent-quiet //p' "$D/flags" 2>/dev/null | while read -r dn dw; do case $dn in '#'*) df=.vid/round/dev; dn='' ;; *) df=.vid/round/dev-$dn; dn=" $dn," ;; esac
    [ -s "$df" ] || continue; IFS=$TAB read -r dt dw < "$df"; [ -n "$dw" ] || continue
    da=$(( $(date +%s) - $(epoch "$dt") )); echo "waits on: the dev side,$dn $dw: no sign for $((da / 3600)) h $(((da % 3600) / 60)) m"; done; }
cmd_status() { E=$(sed -n 's/^run-start //p' .vid/decide/queue/started 2>/dev/null); [ -n "$E" ] || { E=$(date +%s); echo "run-start $E" > "$Q/started"; }
  L=$(cat "$Q/updated" 2>/dev/null || echo 0); mline; echo '== where things stand'
  echo "tickets: open $(awk -F'\t' -v GC="$(gclosedl)" -v R=" $(onrec | tr '\n' ' ') " -v T=",${PX}ticket," '$1 == "issue" && !index(GC, " " $2 " ") && (index(R, " " $2 " ") || index("," $3 ",", T)) { print $2 }' "$RD" 2>/dev/null | notask | grep -c .) · merged $(cat "$D/merged-prs" 2>/dev/null | grep -c . || true) · items for the owner $(cat "$Q/items" 2>/dev/null | grep -c . || true)$(qnums) · steps waiting $(orn "$(c=$(rkey); k=$(stkey); awk -v c="$c" -v k="$k" '$1 == "start" && ($NF == c || $NF == k) { print $2 }' "$D/refused" 2>/dev/null | sort -u | paste -sd ' ' -)")"
  echo "rows: $(orn "$(awk -F'\t' '{ c[$2]++; if ($2 == "passing" && $1 !~ /^TASK-/) a++ } END { for (s in c) printf "%s%s %d%s", (n++ ? " · " : ""), s, c[s], (s == "passing" && a ? " (" (a < c[s] ? a " of them " : "") "accepted before, and passed again since)" : "") }' "$D/state" 2>/dev/null)")"
  echo "steps closed: $(orn "$(sed -n 's/^closed \([^ ]*\) .*/\1/p' "$HAND" 2>/dev/null | paste -sd ' ' -)") · closes out: $(orn "$(sh "$HERE/close.sh" out 2>/dev/null | cut -d' ' -f2 | paste -sd ' ' -)")"
  fo=0; fm=0; for t in $(awk '$1 == "published" && / kind=fix / { print $2 }' .vid/tw/log 2>/dev/null | sort -u); do if awk -F'\t' -v t="$t" '$2 == t { f = 1 } END { exit !f }' "$D/merges" 2>/dev/null; then fm=$((fm + 1)); elif ! grep -q "^withdrawn $t " .vid/tw/log; then fo=$((fo + 1)); fi; done
  echo "fixes: tickets open $fo · merged $fm$(for s in $(ls "$D/close" 2>/dev/null); do k=$(ls "$D/close/$s" | grep -E '^[0-9]+$' | sort -rn | while read -r j; do [ -s "$D/close/$s/$j/numbers" ] && { echo "$j"; break; }; done); [ -z "$k" ] || printf ' · %s close %s: %s' "$s" "$k" "$(cat "$D/close/$s/$k/numbers")"; done)"
  # R5 (v0.26.10.26.1): a stage with a candidate, or what keeps it from being due
  [ ! -d "$D/stage" ] || rjoin   # v0.26.10.26.2: the paid count reads the rows as they stand now
  SLG=''; for x in $(ls "$D/stage" 2>/dev/null); do c=$(snc "$x"); F=$D/stage/$x/$c; [ -n "$c" ] && [ -f "$F/named" ] || continue
    c3=out; [ ! -f "$F/passed" ] || c3=green; [ -f "$F/passed" ] || [ ! -f "$F/done" ] || c3=red; [ ! -f "$F/withdrawn" ] || { c3='withdrawn by a re-cut'; ! grep -q '^tooling ' "$F/withdrawn" || c3='withdrawn for a tooling fix'; ! grep -q '^dropped ' "$F/withdrawn" || c3="dropped on the owner's word"; }   # 0.26.10.29.2 (R2)
    G1=$F/s1; [ -f "$F/s1ask" ] || G1=$D/stage/$x/s1   # no S1 at this candidate: the stage's grades stand
    m=$(awk -F'\t' '$1 == "reqs" { print split($2, a, " ") }' "$F/s1ask" 2>/dev/null); [ -f "$F/s1ask" ] || m=$(grep -c . "$G1" 2>/dev/null); g=$(grep -c . "$G1" 2>/dev/null); p=$(awk -F'\t' '$2 == "pass"' "$G1" 2>/dev/null | grep -c .)
    # v0.26.10.26.2 (R7): D1, CS and the paid rows of stages up to this one
    d1=''; if [ -f "$F/d1/passed" ]; then d1=passed; elif [ -f "$F/d1/closed" ]; then grep -qE '^(failed|tooling) ' "$F/d1/closed" && d1=failed || d1=withdrawn; elif [ -f "$F/d1/ask" ]; then d1=out; elif [ -f "$F/passed" ]; then d1=due; fi
    cs=''; if [ -f "$F/cs/passed" ]; then cs=green; elif [ -f "$F/cs/withdrawn" ]; then cs=withdrawn; elif [ -f "$F/cs/done" ]; then cs=red; elif [ -f "$F/cs/ask" ]; then cs=out; fi
    py=$(awk -F'\t' -v x="$x" '$3 ~ /^[0-9]+$/ && $3 + 0 <= x + 0 && $5 ~ /(^| )(owed-staging|seam)( |$)/ { m++; if ($2 == "paid") p++ } END { print p + 0 " of " m + 0 }' "$QW/rst" 2>/dev/null)
    # v0.26.10.26.4 (R6): W1, and the stage's findings ruled
    w1=''; W=$F/w1; ws=$(ls "$W" 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tail -n 1); if [ -s "$W/done" ]; then w1="done — $(head -n 1 "$W/done")"; elif [ -f "$W/done" ]; then w1=done; elif [ -f "$W/withdrawn" ]; then w1=withdrawn
      elif [ -f "$W/none" ]; then w1="none — $(head -n 1 "$W/none")"   # 0.26.10.28.6 (R1): no screens, no journey
      elif [ -f "$W/limit" ]; then w1="$(sed -n 1p "$W/limit") ($(sed -n 2p "$W/limit"))"   # R1 (b): the known limit, in its words, with who and when
      elif [ -n "$ws" ] && [ -f "$W/$ws/read" ]; then case $(cut -f1 "$W/$ws/read") in not-done) grep -qxF 'allow again' "$W/again" 2>/dev/null && w1=due || w1='not done' ;; refused) grep -q '^refused walk twice' "$W/items" 2>/dev/null && w1=refused || w1=due ;; *) w1=due ;; esac; elif [ -n "$ws" ] && [ -s "$W/$ws/pid" ]; then w1=out; elif [ -n "$ws" ]; then w1=due; elif [ -f "$F/cs/passed" ]; then w1=due; fi
    fr=$(s_all | awk -F'\t' -v x="$x" -v A="$Q/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, y, "\t"); D[y[2]] = 1 } } $2 == x { n++; if ($1 in D) r++ } END { print r + 0 " of " n + 0 }')
    echo "stage $x: candidate $c at $(printf %.12s "$(cat "$F/commit" 2>/dev/null)") · C3 $c3 · S1 ${g:-0} of ${m:-0} graded, ${p:-0} pass · findings $(cat "$F/findings" 2>/dev/null | grep -c . || true)${d1:+ · D1 $d1}${cs:+ · CS $cs} · paid ${py:-0 of 0}${w1:+ · W1 $w1} · findings $fr ruled$(stclose "$x")$(stprod "$F" "$x")$(addrs "$F" "$x" | awk '{ printf " · %s", $0 }')"; SLG=1; done
  [ -z "${SLG:-}" ] || echo "(C3 the stage's full run · S1 its grade · D1 the staging deploy · CS the staging run · W1 the walk)"   # the codes' legend, once, as close.sh and its parts name them
  np=$(sh "$HERE/close.sh" nextplan 2>/dev/null); [ -z "$np" ] || echo "stage $np: not yet planned"
  if ! manual && holding; then n=$(hstage); if [ "$((n + 1))" -le "$(qfin)" ]; then echo "setup hold: the next stage waits until staging has passed once; the owner's continue builds on"
    else echo "setup hold: staging has not passed once yet; stage $n is the last stage, so nothing waits on it; the owner's continue clears it"; fi; fi   # v0.26.10.28.8 (R9)
  bs=$(bside); [ -z "$bs" ] || echo "stage $((bs + 1)): in work beside stage $bs on the owner's word; it closes after stage $bs: there is one test site, and the stages close in order"   # PD-22
  sh "$HERE/close.sh" why 2>/dev/null | sed 's/^/stage /'
  echo "open questions: $(orn "$(awk -F'\t' '{ k = $1; sub(/:.*/, "", k); c[k]++ } END { for (s in c) printf "%s%s %d", (n++ ? " · " : ""), s, c[s] }' "$Q/items" 2>/dev/null)")"; qout
  wqs | while IFS=$TAB read -r _q _rs _w _st; do case $_st in asked*) _st="asked with draft ${_st#* }" ;; declined*) _st="declined with draft ${_st#* }" ;; *) _st='not asked yet' ;; esac
    echo "rows wait for the owner: $(echo "$_rs" | sed 's/,/, /g') on $_q, $_w ($_st)"; done
  wqs RESOLVED | while IFS=$TAB read -r _q _rs _w _st; do echo "rows still wait on an answered question: $(echo "$_rs" | sed 's/,/, /g') on $_q, $_w"; done
  # 0.26.10.29.5 (DP-1 R4): every answer not given by the owner, lib.sh's notowner, the set the stage facts and the completion report read
  # (the round's own stand-in rulings on held rows included); each with who gave it, the delegate's apart as before
  _as=$(autosince); [ -z "$_as" ] || manual || echo "automated mode: on since $_as, $(awk -F'\t' '$2 == "control:auto" && $3 == "on" { n = 0; next } $5 == "delegate" && $2 !~ /^control:/ && $2 !~ /:lows$/ { n++ } END { print n + 0 }' "$Q/answers") answers given for you"
  DA=$(notowner | awk -F'\t' 'BEGIN { OFS = "\t" } { if ($3 == "") $3 = "-"; if ($4 == "") $4 = "(no words)"; print }' | while IFS=$TAB read -r when k v w by; do e=$(epoch "$when"); [ "$e" -ge "$L" ] && echo "  $k — $w$(if [ "$by" = delegate ]; then echo ' · answered for you, under your delegation'; else echo " · by $by"; fi)"; done)   # v0.26.10.28.8 (F-004): the delegate's apart
  if [ -n "$DA" ]; then echo "delegated answers since the last update:"; printf '%s\n' "$DA"; else echo 'delegated answers since the last update: none'; fi
  # 0.26.10.29.5 (DP-1 R4): the merges whose decisions ViD did not record, from decisions.sh record's events (decisions-recorded pr=<p> n=<k>):
  # a body with no Decisions section (n=missing) and a record a hook refused (n=refused; a deploy report's by its id), each once, or none
  drec() { awk -v W="$1" '$1 == "decisions-recorded" { p = ""; n = ""; for (i = 2; i <= NF; i++) { if ($i ~ /^pr=/) p = "#" substr($i, 4); if ($i ~ /^deploy=/) p = "deploy " substr($i, 8); if ($i ~ /^n=/) n = substr($i, 3) } if (p != "" && n == W && !s[p]++) printf "%s%s", (c++ ? ", " : ""), p }' .vid/metrics-events 2>/dev/null; }
  echo "merged with no decisions stated: $(orn "$(drec missing)")"; echo "decisions refused: $(orn "$(drec refused)")"
  # 0.26.10.29.2 (R8): each plan change since the last update, its kind and its why, from the plan-change events and their decisions, as
  # develop's progress prints them; a change its decision records refused is not listed. The fields are read before the quoted why
  # alone (plan.sh writes no `"` inside it), so a why's own words never read as a field, and the why is joined as it stands
  PC=$(awk '$1 == "plan-change" { a = $NF; sub(/^at=/, "", a); p = index($0, " why=\""); h = p ? substr($0, 1, p - 1) : $0; y = p ? substr($0, p + 6) : ""; sub(/".*/, "", y)
      n = split(h, f, " "); w = ""; d = "-"; for (i = 2; i <= n; i++) { if (f[i] ~ /^what=/) w = substr(f[i], 6); if (f[i] ~ /^decision=/) d = substr(f[i], 10) }
      print a "\t" w "\t" d "\t" y }' .vid/metrics-events 2>/dev/null | while IFS=$TAB read -r a w d y; do e=$(epoch "$a"); [ "$e" -ge "$L" ] || continue
      ! grep -qx 'result=refused' ".vid/plans/decisions/$d.why" 2>/dev/null || continue; printf '%s%s\n' "${w:-a change}" "${y:+ — \"$y\"}"; done)
  echo "plan changes since the last update: $(printf '%s\n' "$PC" | grep -c . || true)${PC:+ · $(printf '%s\n' "$PC" | awk '{ printf "%s%s", (NR > 1 ? "; " : ""), $0 }')}"
  echo "flags: $(orn "$(awk '{ printf "%s%s %s", (n++ ? " · " : ""), $1, $2 }' "$D/flags" 2>/dev/null)" 'no flags')"; qdev; s=$(( $(date +%s) - E )); echo "elapsed: $((s / 3600)) h $(((s % 3600) / 60)) m"
  echo "grade asks: $(sh "$HERE/grade.sh" out 2>/dev/null | grep -c . || true) out · $(g_items | grep -v '^grade:[0-9]*:lost' | grep -c . || true) findings to rule"   # v0.26.10.27.2 (R4)
  wline   # EW-4.8 (ENGINEERS-WATCH): the watch's line, while a watcher: line stands
  sh "$HERE/speed.sh" status   # AUTO-START R11: each DevAgent's speed features, and R5's written size of a close's parts
  # v0.26.10.27.4 (R7); 0.26.10.28.5 (R3): no count of unmet conditions before the final stage has a candidate
  fz=$(qfin); fc=$(snc "$fz"); if [ -z "$fc" ] || [ ! -f "$D/stage/$fz/$fc/named" ]; then echo "end: not yet, stage $(orn "$(sed -n 's/^stage:[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$RS" | head -n 1)" 1) of $fz"
  else n=$(sh "$HERE/close.sh" endconds 2>/dev/null | grep -c . || true); if [ "${n:-0}" = 0 ]; then echo 'end: complete'; else echo "end: $n conditions unmet"; fi; fi
  if ohold; then echo "offer: the grade before the first go-live, ask #$(sed -n 's/^grade //p' "$Q/offer"), holds every production yes"; elif oopen && p_items | grep -q .; then echo 'offer: a grade of the whole product before the first go-live, waiting on the owner'; fi
  st_lines   # v0.26.10.26.3 (R1): after 7.1's lines
  echo "the findings page: one page of the held rows with their records; ask to open it in your browser"; [ -n "${VID_STATUS_KEEP:-}" ] || { date +%s > "$Q/up" || exit 1; put "$Q/updated" < "$Q/up" || exit 1; }; }
# v0.26.10.28.8 (R7): a candidate's addresses, as its passed deploy reports carry them, read where close.sh reads them: the test site
# (a passed D1's staging line), the rehearsal copy (a passed RH's copy line), the live copy (liveaddr). Each with its state: the test site
# is taken down once its staging run's issue closes (cs/issue-closed, or a withdrawn CS), the rehearsal copy once CR's does; one not
# reported yet is not known yet, never guessed. Only the address: no sign-in value. addrs <candidate folder> <stage>
# stays <candidate folder> (0.26.11.1.1, R1): its passed D1 says its staging stays up between deploys
stays() { [ -f "$1/d1/passed" ] && grep -q "^stays${TAB}up\$" "$1/d1/read" 2>/dev/null; }
aread() { [ -f "$1/passed" ] && sed -n "s/^$2$TAB//p" "$1/read" 2>/dev/null | head -n 1; }
# FB-2 A4: dndn <candidate folder> <target> <since>, a take-down of that target there read down (close.sh's dn-<target>/down), asked at or
# after since; ldown, the live copy taken down since production's commit was last recorded: then no live copy line
dndn() { for O in "$1/dn-$2" "$1/dn-$2"-*; do [ -f "$O/down" ] && ! [ "$(sed -n "s/^asked$TAB//p" "$O/ask")" \< "$3" ] && return 0; done; return 1; }
ldown() { t=$(awk -F'\t' 'NF { t = $3 } END { print t }' "$D/production" 2>/dev/null); [ -n "$t" ] || return 1; for O in "$D"/stage/*/*; do ! dndn "$O" production "$t" || return 0; done; return 1; }
addrs() { a=$(aread "$1/d1" staging); if [ -z "$a" ]; then echo 'test site: not known yet'; elif dndn "$1" staging "$(sed -n "s/^asked$TAB//p" "$1/d1/ask" 2>/dev/null)"; then echo "test site: $a, taken down at the owner's word"; elif stays "$1"; then echo "test site: $a, up"; elif [ -f "$1/cs/issue-closed" ] || [ -f "$1/cs/withdrawn" ]; then echo "test site: $a, taken down after its run"; else echo "test site: $a, up"; fi
  a=$(aread "$1/rh" copy); [ -z "$a" ] || { if [ -f "$1/cr/passed" ] || [ -f "$1/cr/withdrawn" ]; then echo "rehearsal copy: $a, taken down after its run"; else echo "rehearsal copy: $a, up"; fi; }
  # the live copy: while production runs this candidate's commit (close.sh records it at a passed D2 and at a recovery, before CP reads
  # it), its own D2 read's address; else, the stage in production (a later stage's go-live included), production's newest address
  ! ldown || return 0; X0=$(cat "$1/commit" 2>/dev/null); if [ -n "$X0" ] && [ "$(pnow)" = "$X0" ]; then a=$(sed -n "s/^production$TAB//p" "$1/d2/read" 2>/dev/null | head -n 1); [ -n "$a" ] || a=$(liveaddr); echo "live copy: ${a:-not known yet}"; return 0; fi
  awk -v x="$2" '$1 == "production" && $2 >= x { f = 1 } END { exit !f }' "$HAND" 2>/dev/null && [ "$(pnow)" != none ] || return 0; a=$(liveaddr); echo "live copy: ${a:-not known yet}"; }
# pnow: what production runs now, as .vid/decide/production's newest line gives it: a commit, none (a recovery found it running nothing), or empty
pnow() { awk -F'\t' 'NF { c = $1 } END { print c }' "$D/production" 2>/dev/null; }
# liveaddr: once a stage is in production (the handed record's production line, as stprod reads it), production's address, read as
# close.sh's CP reads it when its own D2 names none: the newest D2 read's production line; nothing before a first go-live
liveaddr() { grep -q '^production [0-9]* | ' "$HAND" 2>/dev/null && [ "$(pnow)" != none ] || return 0; for f in $(ls -t "$D"/stage/*/*/d2*/read 2>/dev/null); do a=$(sed -n "s/^production$TAB//p" "$f" | head -n 1); [ -z "$a" ] || { echo "$a"; return 0; }; done; }
# v0.26.10.27.1 (R7): the stage line's production: RH, CR, the yes, D2, CP, and in production
stprod() { G0=$1; o=''; [ -f "$G0/rh/ask" ] || [ -f "$G0/d2/ask" ] || { grep -q "^production [0-9]* | " "$HAND" 2>/dev/null && awk -v x="$2" '$1 == "production" && $2 >= x { f = 1 } END { exit !f }' "$HAND" && printf ' · in production'; return 0; }
  if [ -f "$G0/rh/nobackup" ]; then o="$o · RH no backup"; elif [ -f "$G0/rh/passed" ]; then o="$o · RH passed"; elif [ -f "$G0/rh/closed" ]; then o="$o · RH failed"; elif [ -f "$G0/rh/ask" ]; then o="$o · RH out"; fi
  if [ -f "$G0/cr/passed" ]; then o="$o · CR green"; elif [ -f "$G0/cr/done" ]; then o="$o · CR red"; elif [ -f "$G0/cr/ask" ]; then o="$o · CR out"; fi
  if [ -f "$G0/yes" ]; then k0=$(cut -f1 "$G0/yes"); v0=$(awk -F'\t' -v k="$k0" '$2 == k { v = $3 } END { print v }' "$Q/answers"); o="$o · ${v0:-asked}"; fi
  if [ -f "$G0/d2/closed" ]; then o="$o · D2 $(cut -d' ' -f1 "$G0/d2/closed")"; elif [ -f "$G0/d2/passed" ]; then o="$o · D2 passed"; elif [ -f "$G0/d2/ask" ]; then o="$o · D2 out"; fi
  if [ -f "$G0/cp/passed" ]; then o="$o · CP green"; elif [ -f "$G0/cp/done" ]; then o="$o · CP red"; elif [ -f "$G0/cp/ask" ]; then o="$o · CP out"; fi
  awk -v x="$2" '$1 == "production" && $2 >= x { f = 1 } END { exit !f }' "$HAND" 2>/dev/null && o="$o · in production"; printf '%s' "$o"; }
# v0.26.10.26.5 (R6): the stage line's close: `closed at <c12>` (and `corrected since its close at <c12>`), or the unmet conditions by
# number; `held after <N>` while a hold is recorded
stclose() { sc=$(sed -n "s/^stage-closed $1 | stand-in: RM at \([0-9a-f]*\) candidate .*/\1/p" "$HAND" 2>/dev/null | tail -n 1); scc=$(sed -n "s/^stage-closed $1 | stand-in: RM at [0-9a-f]* candidate \([0-9]*\).*/\1/p" "$HAND" 2>/dev/null | tail -n 1)
  if [ -n "$sc" ]; then printf ' · closed at %s' "$sc"; ! sh "$HERE/close.sh" corrected "$1" > /dev/null 2>&1 || printf ' · corrected since its close at %s' "$sc"; fi
  if [ -z "$sc" ] || [ "$scc" != "$(snc "$1")" ]; then u=$(sh "$HERE/close.sh" conds "$1" 2>/dev/null | awk '{ print $1 }' | sort -un | paste -sd ',' - | sed 's/,/, /g'); [ -z "$u" ] || printf ' · the close waits on %s' "$u"; fi
  [ "$(sed -n 's/^held-after:[[:space:]]*//p' "$RS" | head -n 1)" != "$1" ] || printf ' · held after %s' "$1"; }
# v0.26.10.26.2 (R2): the setup hold holds while a candidate is named and no D1 has passed, until the owner's continue ends it
hold_off() { HB=${BY:-owner}; echo "setup-hold off | stand-in: $HB $*" >> "$HAND"; rec control:hold off "$*" "$HB" done; ev "setup-hold state=off by=$HB"; echo "setup hold: off"; }   # v0.26.10.28.8 (F-004): who said continue
holding() { grep -q '^candidate [0-9]' "$HAND" 2>/dev/null && ! grep -q '^staged ' "$HAND" && ! grep -q '^setup-hold off ' "$HAND"; }
# v0.26.10.26.5 (R1 conditions 5 and 6; a sign-off is none of them: close-end.sh's `unsigned` holds the close for it): blockers --stage <N> --tickets <file> --rows <file> --steps "<steps>": `5 <key>` for each finding of the
# stage, or of its tickets, without the owner's ruling (a row or fix ruled since this release counts once a draft made --for it landed or was
# declined; one before it, once no draft waits); `6 <key>` for each open item naming the stage: a question on its tickets, a close's or the
# walk's item of its steps or candidates, a draft of its rows waiting
dwait() { for x in $(ls "$D/drafts" 2>/dev/null | grep -E '^[0-9]+$'); do X=$D/drafts/$x; [ -f "$X/asked" ] && [ ! -f "$X/landed" ] && [ ! -f "$X/declined" ] && [ ! -f "$X/replaced" ] && echo "$x"; done; }
cmd_blockers() { N=''; TF=/dev/null; RF=/dev/null; ST=''; while [ $# -ge 2 ]; do case $1 in --stage) N=$2 ;; --tickets) TF=$2 ;; --rows) RF=$2 ;; --steps) ST=$2 ;; *) die "unknown $1" ;; esac; shift 2; done; [ -n "$N" ] || die 'usage — blockers --stage <N> …'
  prs_
  # part K: `5 later:<row>:<parts>` for each part of a row still to be shown by a step of the stage
  ! grep -q "$TAB""open$TAB" .vid/plan/later 2>/dev/null || { sh "$HERE/plan.sh" later list --stage "$N" > "$QW/lt" 2>/dev/null || echo '5 later:a part of a row:(its record could not be read)'; awk -F'\t' '$4 == "open" { print "5 later:" $1 ":" $2 }' "$QW/lt"; }
  # part D: the stage's low findings with no ruling are one line, its list kept at the newest candidate: a number once given is never moved or given again
  : > "$QW/lw"; { s_all | awk -F'\t' -v n="$N" -v LW="$QW/lw" -v A="$Q/answers" "$LOWF BEGIN { $RULF }"' $2 == n { if (low($5) || ($1 in WT)) print $1 "\t" $5 >> LW; print $1 }'; while IFS=$TAB read -r p t; do grep -qx "$t" "$TF" || continue; fnd "$p" > "$QW/fl"
      w=''; ! awk -v t="$t" -v A="$Q/answers" "$LOWF BEGIN { $RULF }"' low($0) || $1 == "note" || (("finding:" t ":" NR) in WT) { f = 1; exit } END { exit !f }' "$QW/fl" || [ "$(wst "$t")" != "$N" ] || w=1; awk -v t="$t" -v w="$w" -v LW="$QW/lw" -v A="$Q/answers" "$LOWF BEGIN { $RULF }"' { k = "finding:" t ":" NR; print k; l = $0; gsub(/\t/, " ", l); if (w && (low($0) || $1 == "note" || (k in WT))) print k "\t" l >> LW }' "$QW/fl"; done < "$Q/prs"; } | sort -u > "$Q/bk"
  c=$(snc "$N"); LF=$D/stage/$N/$c/lows; if [ -n "$c" ]; then [ -f "$LF" ] || : > "$QW/l0"; [ ! -f "$LF" ] || cat "$LF" > "$QW/l0"
    awk -F'\t' -v A="$Q/answers" -v L0="$QW/l0" -v S="waits for the end of stage $N: finding: " "BEGIN { $RULF }"' !($1 in D) && !($1 in W) { W[$1] = $2; O[++n] = $1 }
      # PD-11: one set aside stays on the list when a newer evidence file no longer holds it, or holds another at its number
      END { for (k in WT) if (k ~ /^finding:/ && index(WT[k], S) == 1) { w = substr(WT[k], length(S) + 1); if (!(k in W)) { W[k] = w; O[++n] = k } else if (W[k] != w) W[k] = w " · and now, at its number: " W[k] }
        while ((getline l < L0) > 0) { split(l, x, "\t"); if (x[1] + 0 > m) m = x[1] + 0; if (x[2] != "-" && !(x[2] in D)) { if ((x[2] in W) && W[x[2]] == x[3]) G[x[2]] = 1; else x[2] = "-" } print x[1] "\t" x[2] "\t" x[3] }
        for (i = 1; i <= n; i++) if (!(O[i] in G)) print ++m "\t" O[i] "\t" W[O[i]] }' "$QW/lw" > "$QW/l1"; cmp -s "$QW/l0" "$QW/l1" || put "$LF" < "$QW/l1" || exit 1
    lunr "$QW/l1" > "$QW/lu"; if [ -s "$QW/lu" ]; then cut -f2 "$QW/lu" > "$QW/lk"; grep -vxF -f "$QW/lk" "$Q/bk" > "$QW/b2" || :; put "$Q/bk" < "$QW/b2" || exit 1; echo "5 stage:$N:$c:lows"; fi; fi
  W0=$(dwait | head -n 1)
  while read -r k; do a=$(awk -F'\t' -v k="$k" '$2 == k { v = $3 } END { print v }' "$Q/answers"); [ -n "$a" ] && [ "$a" != waits ] || { echo "5 $k"; continue; }
    case $a in row|fix) if grep -qxF "$k" "$Q/doors" 2>/dev/null; then ok=''; for f in $(grep -lxF "$k" "$D"/drafts/*/for 2>/dev/null); do X=${f%/for}; { [ -f "$X/landed" ] || [ -f "$X/declined" ]; } && ok=1; done; [ -n "$ok" ] || echo "5 $k"
        else [ -z "$W0" ] || echo "5 $k"; fi ;; esac; done < "$Q/bk"
  # part O: a disputed criterion ViD has not read, or whose new words are not in the ticket yet
  disputes | awk -F'\t' -v T="$TF" 'BEGIN { while ((getline l < T) > 0) t[l] = 1 } ($1 in t) && ($3 == "read" || $3 == "loosen") && !s[$4]++ { print "6 question:" $4 }'
  # part O: one ruled a known limit of a numbered part holds its stage until the draft that writes it landed or was declined
  um_items limit | while IFS=$TAB read -r k g w; do [ "$g" = "stage $N" ] && grep -qxF "$k" "$Q/doors" 2>/dev/null || continue; ok=''
    for f in $(grep -lxF "$k" "$D"/drafts/*/for 2>/dev/null); do X=${f%/for}; { [ -f "$X/landed" ] || [ -f "$X/declined" ]; } && ok=1; done; [ -n "$ok" ] || echo "5 $k"; done
  items > "$Q/ib"; while IFS=$TAB read -r k g w; do case $k in
      question:*) t=${k#question:}; t=${t%%:*}; { grep -qx "$t" "$TF" || awk -F'\t' -v t="$t" '($1 == "open" || $1 == "merged") && $2 == t { print $3 }' "$RD" 2>/dev/null | grep -qxF -f "$TF" || cat "$D/stage/$N"/[0-9]*/ask "$D/stage/$N"/[0-9]*/s1ask "$D/stage/$N"/[0-9]*/d1/ask "$D/stage/$N"/[0-9]*/cs/ask 2>/dev/null | awk -F'\t' -v t="$t" '$1 == "issue" && $2 == t { f = 1 } END { exit !f }'; } && echo "6 $k" ;;   # its tickets', or its candidates' asks
      close:stage-$N/*) echo "6 $k" ;;
      unmet:*) [ "$g" != "stage $N" ] || echo "5 $k" ;;   # part O
      # FB-1 B2: ViD's own question, unless what it gates is rows alone, none of them the stage's (a transition by its journey)
      own:*) ! odec "$k" > /dev/null || continue   # ADR-1b: one on the architecture stops no stage
        [ "$g" != nothing ] || continue   # one that gates nothing holds no stage; the project's end waits for it, as for each open question
        printf '%s\n' "$g" | tr ', ' '\n\n' | grep . | sed 's/-T[0-9][0-9]*$//' > "$Q/og"; if grep -qvE '^[A-Z][A-Z0-9]*-[0-9]+(-T[0-9]+)?$' "$Q/og" || grep -qxF -f "$Q/og" "$RF"; then echo "6 $k"; fi ;;
      close:*) sc=${k#close:}; sc=${sc%%/*}; sc=${sc%%:*}; case " $ST " in *" $sc "*) echo "6 $k" ;; esac ;;
      draft:*) x=${k#draft:}; X=$D/drafts/$x; { awk '{ print $2 }' "$X/sets" 2>/dev/null | grep -qxF -f "$RF" || awk -v st=" $ST " "$RNG"' $1 == "step" && index(st, " " $2 " ") { n = split($0, w, /[ ,|]+/); for (i = 1; i <= n; i++) { q = split(rng(w[i]), e, " "); for (k = 1; k <= q; k++) print e[k] } }' "$X/plan" 2>/dev/null | grep -qxF -f "$(awk '$1 == "added" { print $2 }' "$X/sets" > "$Q/da"; echo "$Q/da")"; } && echo "6 $k" ;;   # its rows the stage's, or a row it adds placed in the stage's steps
    esac; done < "$Q/ib"; return 0; }
# R3: the hold after this stage: `held-after: <N>` in RUN-STATE, N the current stage; refused on the final stage and with one stage
cmd_hold() { shas STAGES.md || die 'no hold with one stage: the project has no STAGES.md'; cur=$(sh "$HERE/stages.sh" current 2>/dev/null || echo 1)
  last=$(sfile STAGES.md | sed -n '/^```vid-stages/,/^```$/p' | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); if (k ~ /^STAGE-/) { sub(/^STAGE-0*/, "", k); if (k == "") k = 0; m = k } } END { print m }')
  [ "$cur" != "$last" ] || die "no hold on the final stage, $cur"; grep -q '^held-after:' "$RS" && die "a hold is recorded already: $(grep '^held-after:' "$RS")"
  rs_edit awk -v n="$cur" '{ print } /^run:/ && !d { print "held-after: " n; d = 1 }' || exit 1; rec control:hold "after $cur" "$*" owner done
  sh "$HERE/event.sh" "stage-hold n=$cur state=asked words=\"$(printf %s "$*" | tr '"' "'")\"" > /dev/null 2>&1 || true
  echo "held after stage $cur$([ -z "$(bside)" ] || echo " · stage $((cur + 1)), in work beside it, starts nothing more; its tickets already out go on")"; }
# seed production|synthetic "<words>" (0.26.11.1.1, R6): the owner's alone, no --by; production refused before production exists
cmd_seed() { for a in "$@"; do [ "$a" != --by ] || die "the seed of staging is the owner's word alone: no --by"; done; v=${1:-}; [ $# -gt 0 ] && shift
  case $v in production|synthetic) ;; *) die 'control seed production|synthetic "<their words>"' ;; esac; [ -n "$*" ] || die 'control seed: the owner'"'"'s words'
  p=$(pnow); [ "$v" = synthetic ] || { [ -n "$p" ] && [ "$p" != none ]; } || die 'there is no production data yet'
  rec control:seed "$v" "$*" owner done; ev "staging-seed seed=$v by=owner"; echo "seed: $v"; }
# automated mode (the header's control auto and back). autosince: since when it is on, or nothing. NAMEF: awk's names(<words>, <key>), the words name that
# key, whole. autolist on|off: what was decided for the owner since it was switched on last, from answers: a number a line, one taken back keeping its own
autosince() { sed -n 's/^answers:[[:space:]]*auto \([^ ]*\).*/\1/p' "$RS" 2>/dev/null | head -n 1; }
NAMEF='function names(w, k,   i, a, b) { while ((i = index(w, k)) > 0) { a = (i == 1) ? "" : substr(w, i - 1, 1); b = substr(w, i + length(k)); if (a !~ /[A-Za-z0-9:-]/ && b !~ /^([A-Za-z0-9]|[:-][A-Za-z0-9])/) return 1; w = b } return 0 }'
autolist() { cmd_scan; cmd_sync > /dev/null; _al=''; [ -z "$2" ] || { _al=$(( $(date +%s) - $(epoch "$2") )); if [ "$_al" -ge 3600 ]; then _al="$((_al / 3600)) h $(((_al % 3600) / 60)) min"; else _al="$((_al / 60)) min"; fi; }
  if [ "$1" = on ]; then echo "Automated mode is on. It has been on for $_al."; else echo "Automated mode is off.${_al:+ It was on for $_al.}"; fi
  awk -F'\t' "$NAMEF"'$2 == "control:auto" { if ($3 == "on") { n = 0; d = 0; s = 1 } next } !s || $2 ~ /^control:/ || $2 ~ /:lows$/ { next }
      $2 ~ /^back:/ || index($6, "taken back") == 1 { K[++n] = $2; sub(/^back:/, "", K[n]); B[n] = 1; next } $5 == "delegate" { K[++n] = $2; V[n] = $3; W[n] = $4; d++ }
      function plain(v,   a) { split(v, a, " "); return (v == "-" || v == "there" || v == "answer") ? "answered" : (v == "known" || v == "c" || v == "limit") ? "a known limit" : (v == "row" || v == "fix") ? "to be fixed" : (a[1] == "later") ? "for stage " a[2] : (v == "waits") ? "waits for its stage\047s end" : (v == "a") ? "accepted" : (v == "b" || v == "again") ? "once more" : (v == "d") ? "its words to be changed" : (v == "e") ? "a known limit, and a new test for it" : (v == "no") ? "not taken" : v }
      END { if (!s) exit; print "Decided for you: " (d ? d : "nothing"); for (i = 1; i <= n; i++) { if (B[i]) { print i ". taken back [" K[i] "]"; continue } z = i; r = ""; m = 0; for (j = i + 1; j <= n; j++) if (!B[j] && names(W[j], K[i])) { r = r (r == "" ? "" : ", ") j; m++ }
          print i ". " (W[i] == "" ? "(no words)" : W[i]) " — " plain(V[i]) " [" K[i] "]" (r == "" ? "" : " Rests on this: number" (m > 1 ? "s " : " ") r ".") } if (z) print "To take one back, say \"not number " z "\"." }' "$Q/answers"
  autowait; echo "Left for you: $(orn "$(grep -c . "$QW/aw_" | grep -vx 0)" nothing)"; autosay; }
# autowait: the open items, less a held row ruled since its newest decision, in $QW/aw_. autosay [mark]: `- Q<n>: <its words>` a line; mark: those that are the owner's alone by their kind said as such
autowait() { awk -F'\t' -v SF="$D/state" 'BEGIN { while ((getline l < SF) > 0) { split(l, x, "\t"); S["held:" x[1]] = x[2] } } !($1 in S) || S[$1] == "held"' "$Q/items" > "$QW/aw_"; }
autosay() { while IFS=$TAB read -r _wk _wg _ww; do _wa=''; [ -z "${1:-}" ] || _wa=$(autoalone "$_wk"); echo "- $(num "$_wk")${_wa:+ (yours alone, $_wa)}: $_ww"; done < "$QW/aw_"; }
cmd_auto() { for a in "$@"; do [ "$a" != --by ] || die "automated mode is the owner's alone to switch, in their own words: no --by"; done; v=${1:-}; [ $# -eq 0 ] || shift; w=$(printf '%s' "$*" | tr '\t\n\r' '   '); since=$(autosince)
  case $v in list) if [ -n "$since" ]; then autolist on "$since"; else autolist off ''; fi; return 0 ;; on|off) [ -n "$(printf %s "$w" | tr -d ' ')" ] || die "control auto $v: the owner's words are missing" ;; *) die 'control auto on|off "<the owner'"'"'s words>", or control auto list' ;; esac
  if [ "$v" = off ]; then [ -n "$since" ] || die 'automated mode is off already'; rs_edit sed '/^answers:/d' || exit 1; rec control:auto off "$w" owner done; ev 'auto-answers state=off by=owner'; autolist off "$since"; return 0; fi
  case $(ghmode) in manual|team) die "automated mode is GitHub auto's alone: here every question is the owner's" ;; esac; bl_on || die 'automated mode is for a project whose tickets go to a team: there is no .vid/tw/settings here'
  [ -z "$since" ] || die "automated mode is on already, since $since"; since=$(stamp)
  autoset() { awk -v t="$since" '/^answers:/ { next } { print } /^run:/ && !d { print "answers: auto " t; d = 1 } END { if (!d) print "answers: auto " t }'; }
  rs_edit autoset || exit 1; rec control:auto on "$w" owner done; ev 'auto-answers state=on by=owner'; cmd_scan; cmd_sync > /dev/null; autowait; n=$(grep -c . "$QW/aw_" || :)
  echo 'Automated mode is on. From now I answer the questions that would be yours, and keep a list for you.'
  echo 'I still leave to you: going live, taking a site down, publishing, money and accounts, new repositories, deleting data, running two stages at once, and any change that weakens a promise of your product or adds a new one.'
  echo "Waiting now: $n question$([ "$n" = 1 ] || echo s)$([ "$n" = 0 ] || echo '. I look at each, and leave a risk to you:')"; autosay mark; echo 'Say "automated mode off" at any time.'; }
# cmd_back <key> ["<words>"]. BC: why nothing opens again, for an answer something came of; empty, it is undone whole, and nothing but it
cmd_back() { for a in "$@"; do [ "$a" != --by ] || die "an answer given in the owner's place is the owner's to take back, in their own words: no --by"; done; { [ $# -eq 1 ] || [ $# -eq 2 ]; } || die 'usage — back <key> ["<the owner'"'"'s words>"]'; k=$1
  w=$(printf '%s' "${2:-}" | tr '\t\n\r' '   '); [ $# -eq 1 ] || [ -n "$(printf %s "$w" | tr -d ' ')" ] || die "back: the owner's words are missing"; case $k in control:*|back:*|*:lows) die "$k is no answer to one question: name the key the list gives" ;; esac
  bn=$(awk -F'\t' -v k="$k" '$2 == k { n = NR } END { print n }' "$Q/answers"); [ -n "$bn" ] || die "no answer to $k is on record"; bf() { sed -n "${bn}p" "$Q/answers" | cut -f"$1"; }
  [ "$(bf 5)" = delegate ] || die "$k was not answered in the owner's place (by $(bf 5)): nothing is taken back"; bv=$(bf 3); BC=''; bd=''; : > "$QW/bt"
  for f in $(grep -lxF -- "$k" "$D"/drafts/*/for 2>/dev/null); do X=${f%/for}; x=${X##*/}; if [ -f "$X/landed" ]; then BC="draft $x landed from it"
      awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "added") R[$2] = 1; next } { n = split($0, x, " ") } x[1] == "published" || x[1] == "amended" { for (i = 3; i <= n; i++) if (index(x[i], "rows=") == 1) { m = split(substr(x[i], 6), r, ","); for (j = 1; j <= m; j++) if (r[j] in R) { print "ticket #" x[2]; break } } }' "$X/sets" .vid/tw/log >> "$QW/bt" 2>/dev/null || :
    elif [ ! -f "$X/declined" ] && [ ! -f "$X/replaced" ]; then bd="$bd $x"; fi; done; bt=$(sort -u "$QW/bt" | awk '{ printf ", %s", $0 }')
  [ -n "$BC" ] || case $k in
    held:*) _bp=$(awk -F'\t' -v r="${k#held:}" '$1 == r { print $4 }' "$D/state"); ! cat "$D/accepted-at" "$D/merges" 2>/dev/null | awk -v p="$_bp" '(p ~ /^step-/) ? "step-" $2 == p : $1 == p { f = 1 } END { exit !f }' || BC='its ticket is accepted' ;;
    finding:*) _bt=${k#finding:}; [ -n "$(wst "${_bt%%:*}")" ] || BC='its stage is closed' ;; grade:*:lost) BC='it was acted on at once' ;; grade:*) ;;
    stage:*) _bt=${k#stage:}; ! grep -q "^stage-closed ${_bt%%:*} " "$HAND" 2>/dev/null || BC='its stage is closed' ;;
    own:*) ! odec "$k" > /dev/null || BC='it settled a decision on the architecture'; ! awk -F'\t' -v i="${k#own:}" '$1 == i && $5 ~ /^watch:[0-9]+$/ { f = 1 } END { exit !f }' "$Q/own" || BC='the answer is posted on GitHub' ;; watch:*) case $bv in later*) ;; *) BC='it was acted on at once' ;; esac ;; draft:*) [ "$bv" = no ] || BC='it landed' ;; question:*) BC='the answer is posted on GitHub' ;; *) BC='it was acted on at once' ;; esac
  case $bv in later*) ! cut -f2 "$Q/answers" | grep -qxF "stage:${bv#later }:moved:$k" || BC="stage ${bv#later } has ruled it" ;; esac
  if [ $# -eq 1 ]; then echo "$k, decided for you: $(bf 4) ($bv)"
    awk -F'\t' -v n="$bn" -v k="$k" "$NAMEF"'NR > n && $5 == "delegate" && names($4, k) { print "rests on it: " $2 " — " $4; f = 1 } END { exit !f }' "$Q/answers" || [ -n "$bd$BC" ] || echo 'rests on it: nothing'; for x in $bd; do echo "rests on it: draft $x, not landed"; done
    if [ -n "$BC" ]; then echo "undoing costs: a correction, for $BC$bt; the question does not open again"; else echo "undoing costs: $(for x in $bd; do printf 'draft %s is thrown away, ' "$x"; done)nothing was built from it, and the question is open again"; fi
    echo "Nothing is changed. To take it back: sh checks/queue.sh back $k \"<their words>\"; what rests on it stands until it is taken back too"; return 0; fi
  if [ -n "$BC" ]; then bh=correction; case $k in held:*) awk -F'\t' -v OFS='\t' -v r="${k#held:}" 'FNR == 1 { p++ } p == 1 { if ($2 == r && $5 == "delegate") n = FNR; next } FNR == n { $5 = "owner" } { print }' "$D/rulings" "$D/rulings" > "$QW/ru" && put "$D/rulings" < "$QW/ru" || exit 1 ;; esac
  else bh=undone; case $k in held:*) sh "$HERE/decide.sh" rule "${k#held:}" back > /dev/null || die "$k was not taken back; nothing recorded" ;; draft:*) rm -f "$D/drafts/${k#draft:}/declined" ;; esac
    # what the answer wrote goes with it: its known line unless another answer that stands holds the same, and only where an answer put it there; its move; its door; its drafts
    _bl=$(bf 7); case $_bl in known*) _bl=${_bl#known: }; _bl=${_bl#known before: }; if L="$_bl" awk -F'\t' -v n="$bn" '$7 == "known: " ENVIRON["L"] { p = 1 } ($7 == "known: " ENVIRON["L"] || $7 == "known before: " ENVIRON["L"]) && NR != n && $2 !~ /^back:/ { s = 1 } END { exit !(p && !s) }' "$Q/answers"; then grep -vxF -- "$_bl" .vid/tw/known-findings > "$QW/kf" || :; put .vid/tw/known-findings < "$QW/kf" || exit 1; fi ;; esac
    [ ! -f "$Q/moves" ] || { awk -F'\t' -v k="$k" '$1 != k' "$Q/moves" > "$QW/mv" && put "$Q/moves" < "$QW/mv" || exit 1; }; [ ! -f "$Q/doors" ] || { grep -vxF -- "$k" "$Q/doors" > "$QW/do" || :; put "$Q/doors" < "$QW/do" || exit 1; }
    for x in $bd; do X=$D/drafts/$x; ks=$(grep . "$X/for" | grep -vxF -- "$k" | paste -sd , - || :); if [ -z "$ks" ]; then : > "$X/declined"; else echo "a new one, without $k" > "$X/replaced"; echo "door: /vid fix — draft $x again, without what $k asked for · draft it with --for $ks"; fi; done; fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$(stamp)" "$k" "$bh" "$w" "$(sed -n "${bn}p" "$Q/answers")" >> "$Q/answers-back"; bw=$(bf 4)
  W="$w" awk -F'\t' -v OFS='\t' -v n="$bn" -v h="$bh" 'NR == n { $5 = "owner"; if (h == "undone") $2 = "back:" $2; else { $4 = ENVIRON["W"]; $6 = "taken back: a correction" } } { print }' "$Q/answers" > "$QW/an" && put "$Q/answers" < "$QW/an" || exit 1
  ev "answer-back what=${k%%:*} how=$bh by=owner"; bk=$k; _bq=$w; cmd_scan; cmd_sync > /dev/null
  # open again, it is said again, in its turn: its line in unsaid, or its ticket's or its stage's list's where it has none of its own
  if [ "$bh" = undone ]; then _bu=${bk#finding:}; for _bu in "$bk" "findings:${_bu%%:*}" $(cd "$D/stage" 2>/dev/null && grep -l "$TAB$bk$TAB" */*/lows 2>/dev/null | sed 's|^\(.*\)/\(.*\)/lows$|stage:\1:\2:lows|'); do
    grep -q "^$_bu$TAB" "$Q/items" || continue; grep -qxF "$(num "$_bu")" "$Q/unsaid" 2>/dev/null || num "$_bu" >> "$Q/unsaid"; break; done; fi
  if [ "$bh" = undone ]; then echo "taken back: $bk. The question is open again"; else echo "taken back: $bk. Nothing opens again, for $BC: the owner's words stand in its place"
    echo "door: /vid fix — a correction: $bk was answered in the owner's place, \"$bw\", and the owner takes that back: $_bq · $BC$bt"; fi; }
# PD-22: two stages in work at once. bside: the stage a `beside: <N>` line of RUN-STATE opens the next one beside, while N is the stage in work, else nothing
# (no program is started: the status and a stage's line read it in every project)
bside() { _bs=''; _bb=''; [ ! -f "$RS" ] || while read -r _bk _bv _; do case $_bk in stage:) _bs=${_bs:-$_bv} ;; beside:) _bb=${_bb:-$_bv} ;; '##') break ;; esac; done < "$RS"; [ -z "$_bb" ] || [ "$_bb" != "$_bs" ] || echo "$_bb"; }
# beside on <N> "<words>" | beside off "<words>": the owner's word alone, for the two stages they name (N the stage after the one in work); no --by
cmd_beside() { u='control beside on <the next stage> "<the owner'"'"'s words>", or control beside off "<their words>"'; for a in "$@"; do [ "$a" != --by ] || die "two stages at once is the owner's word alone: no --by, nothing recorded"; done
  v=${1:-}; [ $# -eq 0 ] || shift; case $v in on|off) ;; *) die "$u" ;; esac
  ! manual || die 'GitHub manual holds no step for its stage: publish it as a move, its warnings say what it risks'
  tix_=$(sed -n 's/^mode:[[:space:]]*//p' "$RS" | head -n 1); [ "${tix_%% *}" = tickets ] && shas STAGES.md || die 'one stage alone is in work here: the project has no STAGES.md, or is not in ticket mode'
  cur=$(sh "$HERE/stages.sh" current 2>/dev/null || echo 1); nx=$((cur + 1)); z=" · stage $nx's tickets already out go on"
  if [ "$v" = off ]; then [ $# -eq 1 ] && [ -n "$(printf '%s' "$1" | tr -d ' \t\n')" ] || die "beside off needs the owner's words ($u)"
    [ -n "$(bside)" ] || die "two stages at once is not on"; rs_edit sed '/^beside:/d' || exit 1; rec control:beside "off $cur" "$1" owner done; ev "stage-beside n=$cur state=off"
    echo "stage $nx beside stage $cur: off$z · no new step of it starts before stage $cur has its candidate"; return 0; fi
  n=${1:-}; case $n in ''|*[!0-9]*) die "name the stage to start: $u" ;; esac; [ $# -eq 2 ] && [ -n "$(printf '%s' "$2" | tr -d ' \t\n')" ] || die "beside on needs the owner's words ($u)"
  last=$(sfile STAGES.md | sed -n '/^```vid-stages/,/^```$/p' | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); if (k ~ /^STAGE-/) { sub(/^STAGE-0*/, "", k); if (k == "") k = 0; m = k } } END { print m }')
  [ "$cur" != "$last" ] || die "stage $cur is the last stage: none comes after it"; [ "$n" -eq "$nx" ] || die "stage $cur is in work: the next stage is $nx, never one further"
  ! grep -q '^held-after:' "$RS" || die "a hold is recorded, $(grep '^held-after:' "$RS"): the owner's continue ends it first"
  [ -z "$(bside)" ] || die "stage $nx beside stage $cur is on already"
  ! grep -q "^candidate $cur " "$HAND" 2>/dev/null || die "stage $cur has its candidate: stage $nx's steps wait for it no more"
  bs_() { grep -v '^beside:' | awk -v n="$cur" '{ print } /^run:/ && !d { print "beside: " n; d = 1 }'; }; rs_edit bs_ || exit 1; rec control:beside "on $cur" "$2" owner done; ev "stage-beside n=$cur state=on"
  echo "stage $nx beside stage $cur: on · a step of stage $nx starts once every step it builds on is finished$(grep -q -e '^staged ' -e '^setup-hold off ' "$HAND" 2>/dev/null || echo ' and the test site has passed once') · stage $cur closes first"
  sh "$HERE/plan.sh" ahead 2>/dev/null | awk -F'\t' -v n="$nx" '$1 == "ahead" { a = a (a == "" ? "" : "; ") $2 " " $3 ($5 == "-" ? "" : " (shares " $5 ")") ($6 == "-" ? "" : " (against a stand-in for " $6 ")") } $1 == "waits" { w = w (w == "" ? "" : "; ") $2 " on " $5 }
    END { if (a != "") print "nothing unfinished under: " a; if (w != "") print "waits: " w; if (a w == "") print "no step of stage " n " is left to start: plan it first, if it has none" }'; }
cmd_control() { v=${1:-}; shift; case $v in pause) w='stopped owner asked to pause' ;; continue) w=active ;; hold) cmd_hold "$@"; return 0 ;; seed) cmd_seed "$@"; return 0 ;; beside) cmd_beside "$@"; return 0 ;; auto) cmd_auto "$@"; return 0 ;; *) die 'control pause|continue|hold|seed|beside|auto' ;; esac
  # v0.26.10.26.5 (R3): continue ends the hold once its stage has closed, whatever run: says, with the count of merges staging runs past the
  # held stage's newest closed candidate that no production deploy covers
  # BL2-1 §11: closed once (any stage-closed line), not close-end.sh's newest candidate, as connect.sh's hold: the hold was reached at the first close
  hn=$(sed -n 's/^held-after:[[:space:]]*//p' "$RS" | head -n 1); if [ "$v" = continue ] && [ -n "$hn" ] && grep -q "^stage-closed $hn " "$HAND" 2>/dev/null; then
    cc=$(sed -n "s/^stage-closed $hn | stand-in: RM at \([0-9a-f]*\) .*/\1/p" "$HAND" | tail -n 1); dc=''; for f in $(ls -t "$D"/stage/*/*/d1/passed 2>/dev/null); do dc=$(sed -n "s/^commit$TAB//p" "${f%/passed}/ask"); [ -n "$dc" ] && break; done
    n=0; [ -z "$cc" ] || [ -z "$dc" ] || n=$(git --git-dir=.vid/code rev-list --count --first-parent "$cc..$dc" 2>/dev/null || echo 0)
    unhold() { grep -v '^held-after:' | sed "s/^run:.*/run: active/"; }; rs_edit unhold || exit 1; rec control:continue "hold off $hn" "$*" "${BY:-owner}" done; sh "$HERE/event.sh" "stage-hold n=$hn state=off" > /dev/null 2>&1 || true
    echo "hold after stage $hn: off · staging runs $n merges past the held stage's closed candidate that no production deploy covers"; echo "run: active"; return 0; fi
  # a continue that ends no pause, while the hold holds, ends the hold; it never sets the run's state otherwise
  if [ "$v" = continue ] && ! grep -q '^run: *stopped' "$RS" && holding; then hold_off "$*"; k=hold:$(sed -n 's/^candidate \([0-9][0-9]*\) .*/\1/p' "$HAND" | sort -n | head -n 1); rec "$k" continue "$*" owner 'hold off'; return 0; fi
  rs_edit sed "s/^run:.*/run: $w/" || exit 1; rec "control:$v" "$v" "$*" "${BY:-owner}" done; ev "run state=$( [ "$v" = pause ] && echo stopped || echo active ) by=${BY:-owner}"; echo "run: $w"; [ "$v" != pause ] || manual || echo 'next: sh checks/round.sh step, before any wait'; }
cmd_defect() { s=$1; shift; F=.vid/VID-FINDINGS.md; [ -f "$F" ] || printf '# ViD findings\n\nViD'"'"'s own defects, as the round met them.\n' > "$F"; k="$s: $(printf %s "$*" | cut -c1-80)"
  if grep -qF "## $k" "$F"; then awk -v k="## $k" '$0 == k { print; getline; n = $3 + 1; print "- seen: " n; next } { print }' "$F" > "$Q/vf" || exit 1; put "$F" < "$Q/vf" || exit 1; else printf '\n## %s\n- seen: 1\n- first: %s\n- words: %s\n' "$k" "$(stamp)" "$*" >> "$F"; fi
  ev "vid-defect step=$s"; echo "defect $k"; }
# the kind is the cause's own first words, so the ticket says it as it says the cause; weak is said by none, as before
cmd_lesson() { _lu='usage — lesson <rows,…> "<cause>" [--kind weak|wrong]'; [ $# = 2 ] || [ $# = 4 ] || die "$_lu"; _lc=$2; _lk=''; case $2 in ''|--*) die "$_lu" ;; esac
  if [ $# = 4 ]; then [ "$3" = --kind ] || die "$_lu"; case $4 in weak) ;; wrong) _lc="refused a right product: $2"; _lk=' kind=wrong' ;; *) die "$_lu" ;; esac; fi
  grep -qF "lesson $1 | $_lc |" "$HAND" 2>/dev/null || echo "lesson $1 | $_lc | stand-in: RM" >> "$HAND"; ev "lesson rows=$1$_lk"; echo "lesson $1"; }   # fields: kind=
# GM-4 F4: raise <lines file>, what a /vid next call raised: its triggers (shown, or counted unchanged or declined) and its moves,
# each with its evidence key (next.sh evkeys, the key the tiers compare) or its hash; $Q/raised written whole, $Q/raises the count
cmd_raise() { [ $# -eq 1 ] && [ -f "$1" ] || die 'usage — raise <the call'"'"'s lines file>'; g=$(( $(cat "$Q/raises" 2>/dev/null || echo 0) + 1 ))
  sh "$HERE/next.sh" evkeys "$1" > "$Q/rk" 2> "$Q/rke" || die "the evidence keys could not be made (next.sh evkeys): $(tail -n 1 "$Q/rke")"
  KP=''; ! awk -F'\t' '$1 == "unread" && $2 != "due" { f = 1 } END { exit !f }' "$1" || KP=1   # a call read in part forgets nothing
  awk -F'\t' -v OFS='\t' -v RK="$Q/rk" -v OLD="$Q/raised" -v G="$g" -v KP="$KP" 'BEGIN { while ((getline l < OLD) > 0) { split(l, x, "\t"); S[x[1]] = x[2]; OL[++no] = l; OK[no] = x[1] } }
    function one(k, t, w) { if (k in N) return; N[k] = 1; print k, ((k in S) ? S[k] : G), t, w }
    $1 == "trigger" || $1 == "quiet" { getline e < RK; split(e, E, "\t"); if ($1 == "quiet" && $6 == "minor") next; one("trigger:" $3 ":" $2 ":" substr(E[4], 1, 12) ":" $4, $2, $2 " trigger " $3 " " $4 ": " $5); next }
    $1 == "move" { one("move:" $2 ":" substr($4, 1, 12) ":" $3, "move", $2 " " $3 ": " $5) }
    END { if (KP) for (i = 1; i <= no; i++) if (!(OK[i] in N)) print OL[i] }' "$1" > "$Q/ra" || exit 1
  ! manual || ! vcf > /dev/null || SOD=1   # call-cost part 6 (K20): in a GitHub manual call the list is the sort's, made once a call
  put "$Q/raised" < "$Q/ra" || exit 1; echo "$g" > "$Q/rn" && put "$Q/raises" < "$Q/rn" || exit 1; NPW=''; cmd_scan; cmd_sync > /dev/null; [ ! -s "$QW/chids" ] || cat "$QW/chids" >> "$Q/shown"; [ -n "$NPW" ] || so_list   # FB-5 A1: the board is of this call's read and lines, whatever the list did
  echo "raised $(grep -c . "$Q/raised" || true), $(awk -F'\t' -v g="$(cat "$Q/raises")" '$2 == g' "$Q/raised" | grep -c . || true) new"; }
# GM-4 K6, I6: ans <key>, the answers a Q line takes, as answer takes them; a close's as its kind takes them (phase 8 part 8): a red chunk limit alone; a deploy D1, D2, the rehearsal,
# the rest chunk or S1 lost again alone; a walk close without the walk only where its line offers it
ans() { if _ao=$(odec "$1"); then echo "$([ "$_ao" = 1 ] || echo "--form $_ao ")yes|no|leave \"<words>\""; return 0; fi; ! isoffer "$1" || { echo 'yes|no "<words>"'; return 0; }; case $1 in held:*) echo 'a | b <N> | c | d | e "<words>"' ;; question:*) if crq "$1"; then echo 'loosen|stands "<words>"'; else echo '"<words>" | there "<words>"'; fi ;; findings:*|finding:*) echo '<finding> fix|row|known|no "<words>"' ;;
    production-lost:*) echo 'known <commit>|none "<words>"' ;; production:*) echo 'yes|no|grade "<words>"' ;; grade:*:lost) echo 'again|no "<words>"' ;; grade:*) echo 'row|fix|no|known "<words>"' ;;
    stage:*:*:lows) echo 'act <numbers>|none "<words>"' ;; stage:*) echo 'row|fix|no|known "<words>" | later <M> "<words>"' ;; context:window|draft:*|change:*) echo 'yes|no "<words>"' ;; hold:*) echo 'continue "<words>"' ;; pduty:*) echo 'known "<words>"' ;;
    unmet:*) echo 'test|limit "<words>"' ;;
    signoff:*) if awk -F'\t' -v k="$1" '$1 == k && $3 ~ /waits for the next apply$/ { f = 1 } END { exit !f }' "$Q/items" 2>/dev/null; then echo 'none: the next apply takes it to the team'; else echo 'signed "<their words>"'; fi ;;   # P8-4
    close:*/cs:stand-in:*) echo 'limit|again "<words>"' ;; close:*/d1:notreal:*) echo 'again|known|row "<words>"' ;; close:*/d1:notdone:*) echo 'again|known "<words>"' ;;
    close:*/w1:refused:*) echo 'again "<words>"' ;;
    close:*/w1:*) if awk -F'\t' -v k="$1" '$1 == k && index($3, "; or, yours alone, close without the walk: the stage closes with the walk a known limit") { f = 1 } END { exit !f }' "$Q/items" 2>/dev/null; then echo 'again "<words>" | close without the walk'; else echo 'again "<words>"'; fi ;;
    close:*:red:*) echo 'limit "<words>"' ;; close:*/d1:*|close:*/rh:*|close:*/d2:*|close:*:lost:p1cx|close:*:lost:p1cx:*|close:*:lost:s1|close:*:lost:s1:*) echo 'again "<words>"' ;; close:*) echo 'again|limit "<words>"' ;; trigger:*:critical:*) echo 'decline|done "<words>"' ;; trigger:*) echo 'decline "<words>"' ;; move:*) echo 'done "<words>"' ;; specpr:*) echo 'none: merged on GitHub' ;; devagent-unknown:*) echo 'none: added through the setup' ;; *) echo '"<words>"' ;; esac; }
# FB-3 C5: list --short, the same lines as shown: the open lines of one trigger kind, or of one move kind, on one line, `<Q numbers> TAB
# trigger:<what>|move:<kind> TAB <the one answer> TAB <count>: <Q n> <subject>, …: <evidence>; …`; a kind of one line as list prints it
cmd_list() { [ $# -eq 0 ] || { [ $# -eq 1 ] && [ "$1" = --short ]; } || die 'usage — list [--short]'; cmd_scan; cmd_sync > /dev/null
  while IFS=$TAB read -r k g w; do printf '%s\t%s\t%s\t%s\n' "$(num "$k")" "$k" "$(ans "$k")" "$w"; done < "$Q/items" > "$Q/ls"; [ $# -gt 0 ] || { cat "$Q/ls"; return 0; }
  awk -F'\t' '
    { O[++n] = $0; split($2, a, ":"); if (a[1] != "trigger" && a[1] != "move") next
      x = (a[1] == "move") ? 3 : 4; s = $2; for (i = 1; i <= x; i++) sub(/^[^:]*:/, "", s); sub(/@[0-9]+$/, "", s); k = a[1] ":" a[2]; K[n] = k; C[k]++
      p = (a[1] == "move") ? "the move " a[2] " " s ": " : a[3] " trigger " a[2] " " s ": "; e = $4; if (index(e, p) == 1) e = substr(e, length(p) + 1); sub(/ · (answer|name it in) [^·]*$/, "", e)
      Q[k] = Q[k] (Q[k] == "" ? "" : " ") $1; if (a[3] == "critical") CR[k] = 1; if ((k, e) in G) G[k, e] = G[k, e] ", " $1 " " s; else { G[k, e] = $1 " " s; M[k]++; E[k, M[k]] = e } }
    END { for (i = 1; i <= n; i++) { k = K[i]; if (k == "" || C[k] == 1) { print O[i]; continue } if (k in D) continue; D[k] = 1; w = k; sub(/^[a-z]*:/, "", w)
        o = ""; for (j = 1; j <= M[k]; j++) o = o (j > 1 ? "; " : "") G[k, E[k, j]] ": " E[k, j]
        print Q[k] "\t" k "\t" (k ~ /^move:/ ? "done \"" w " <subject>\" \"<words>\"" : "decline " w " \"<words>\"" ((k in CR) ? " | done \"" w " <subject>\" \"<words>\"" : "")) "\t" C[k] ": " o } }' "$Q/ls"; }
# waits, after the sync's cmd_sync: the dev side hears, once, that its question waits on the owner: each question still open as the list
# reads it (asked, no answer), not told yet ($Q/waited), never its text, which cmd_scan would read as the answer; none when every
# question is the owner's. One answered before this sync is never told; a failed post is tried again at the next sync
waits() { ownerq && return 0; awk -F'\t' -v A="$Q/answers" 'BEGIN { while ((getline l < A) > 0) { split(l, x, "\t"); D[x[2]] = 1 } } $4 == "asked" && !(("question:" $1) in D) { print $1 }' "$Q/questions" | while IFS= read -r i; do
    ! grep -qxF "$i" "$Q/waited" 2>/dev/null || continue; m=$(num "question:$i"); [ -n "$m" ] || continue
    printf 'RM: this question waits on the owner (%s); go on with what it does not block.\n' "$m" > "$QW/post"
    if sh "$HERE/github.sh" comment "${i%%:*}" --body-file "$QW/post" > /dev/null 2>&1; then echo "$i" >> "$Q/waited"; ev "queue-waiting n=${i%%:*} q=$m"; else echo "waiting-comment-failed ${i%%:*}"; fi; done; }
# v0.26.10.27.4 (R2): keys, what waits, read only: `<key> TAB <Q n> TAB <words>` a line
CMD=${1:-}; [ $# -eq 0 ] || shift
case $CMD in
  scan) cmd_scan ;; watchline) wline ;;   # EW-4.8: the summary's line   # DR-8.3: the questions recorded before the step decides its asks
  sync) cmd_scan; cmd_sync; waits; announce; [ "${1:-}" != --say ] || { says; csays; } ;; raise) cmd_raise "$@" ;; list) cmd_list "$@" ;;
  backlog) cmd_backlog "$@" ;;   # FB-3 D1
  unblock) case ${1:-} in ''|*[!0-9]*) die 'usage — unblock <n>' ;; esac; unblk "$1"; exit $? ;;   # checks/tell.sh
  sent-back) cmd_sentback "$@" ;; graded) cmd_graded "$@" ;;   # part O
  turn) manual || { relist; qturn wait; } ;; said) cmd_said "$@" ;;   # one question at a time
  open) cmd_open ;; sort) cmd_sort "$@" ;; sorted) case "$*" in '') cmd_sorted ;; --line) bl_on || die 'the sort is ticket mode'"'"'s: there is no .vid/tw/settings here'; so_line ;; *) die 'usage — sorted [--line]' ;; esac ;;   # FB-5 A1
  closes) c_items | awk -F'\t' '{ split($1, a, ":"); if (a[3] == "twice" || a[3] == "shrink") print "close-" a[3] "\t" $1 }' ;;
  keys) items > "$Q/ky" || exit 1; while IFS=$TAB read -r k g w; do printf '%s\t%s\t%s\n' "$k" "$(num "$k" | grep . || echo -)" "$w"; done < "$Q/ky" ;; cost) cmd_cost "$@" ;; answer) cmd_answer "$@" ;; back) cmd_back "$@" ;; status) cmd_status ;; waiting) wqsay; dspnew ;; addresses) case ${1:-} in ''|*[!0-9]*) die 'usage — addresses <stage>' ;; esac; c=$(snc "$1"); if [ -n "$c" ]; then addrs "$D/stage/$1/$c" "$1"; else echo 'test site: not known yet'; fi ;; control) cmd_control "$@" ;; blockers) cmd_blockers "$@" ;; defect) cmd_defect "$@" ;; lesson) cmd_lesson "$@" ;;
  # part O: --fault, for a held row of the spec: what ViD's reading of its criterion finds at fault
  changes) cmd_changes ;;   # SPEC-ON-GITHUB part 2
  recommend) case ${1:-} in watch:*) k=$1 ;; *) k=$(qn "${1:-}") ;; esac; _fl=''; [ "${4:-}" != --fault ] || { _fl=${5:-}; case $k:$_fl in held:TASK-*|[!h]*) die '--fault is for a held row of the spec' ;; *:criterion|*:product) ;; *) die 'recommend Q<n> <letter> "<why>" --fault criterion|product' ;; esac; }
    case $k in held:*|stage:*|watch:*|unmet:*) printf '%s\t%s\t%s%s\n' "$k" "${2:-}" "${3:-}" "${_fl:+$TAB$_fl}" >> "$Q/recommend"; echo "recommended ${2:-} for $1" ;; *) die "${1:-} is no held row's, stage finding's, watch finding's or unshown problem's line" ;; esac ;;
  ask) if [ "${1:-}" = own ]; then shift; qw=$(printf '%s' "${1:-}" | tr '\t\n\r' '   '); [ $# -gt 0 ] && shift; gt='all remaining work'   # FB-1 B2
      if [ "${1:-}" = --gates ]; then gt=$(printf '%s' "${2:-}" | tr '\t\n\r' '   '); [ $# -ge 2 ] && shift 2 || shift; fi
      # EW-4.6 (ENGINEERS-WATCH): --for watch:<n>, a watch finding's hold through the owner's gate: its item leaves the list, replaced
      wf_=''; if [ "${1:-}" = --for ]; then wf_=${2:-}; case $wf_ in watch:[0-9]*) ;; beside:[0-9]*) case ${wf_#beside:} in *[!0-9]*) die 'ask own --for takes watch:<n>, beside:<stage> or auto' ;; esac
          ! cut -f5 "$Q/own" 2>/dev/null | grep -qx "$wf_" || die "asked already: the stage after ${wf_#beside:} is offered once; the owner may still start it in their own words" ;;   # PD-22
        auto) gt=nothing; [ "$(ghmode)" = auto ] || die "automated mode is GitHub auto's alone: nothing is offered here"
          ! cut -f2 "$Q/answers" 2>/dev/null | grep -qx 'control:auto' && ! cut -f5 "$Q/own" 2>/dev/null | grep -qx auto || die 'asked already: automated mode is offered once a project, and never once it was switched; the owner may still switch it in their own words' ;;   # AUTO-START R9
        *) die 'ask own --for takes watch:<n>, beside:<stage> or auto' ;; esac; [ $# -ge 2 ] && shift 2 || shift; fi
      [ $# -eq 0 ] || die 'usage — ask own "<question>" [--gates "<rows or all remaining work>"] [--for watch:<n>|beside:<stage>|auto]'
      [ -n "$(printf '%s' "$qw" | tr -d ' ')" ] || die 'ask own: the question has no words'; [ -n "$(printf '%s' "$gt" | tr -d ' ')" ] || die 'ask own: --gates names nothing'
      touch "$Q/own"; id=$(o_items | awk -F'\t' -v q="ViD's question: $qw" '$3 == q { sub(/^own:/, "", $1); print $1; exit }')   # the same question open: asked once
      if [ -z "$id" ]; then id=$(awk -F'\t' '$1 + 0 > m { m = $1 + 0 } END { print m + 1 }' "$Q/own"); printf '%s\t%s\t%s\t%s%s\n' "$id" "$(stamp)" "$gt" "$qw" "${wf_:+	$wf_}" >> "$Q/own"; fi   # its queue-asked event at the sync
      cmd_sync > /dev/null; echo "asked $(num "own:$id") own $id"; says; exit 0; fi
    # ADR-1b: ask decision "<question>" --for <ids> --review <file> …: architecture.sh ask keeps the words; then the line, and the tree put back
    if [ "${1:-}" = decision ]; then shift; sh "$HERE/architecture.sh" ask "$@" > "$QW/ad" 2> "$QW/ae" || { cat "$QW/ae" >&2; exit 1; }; _l=$(tail -n 1 "$QW/ad"); id=${_l%%"$TAB"*}; nf=$(printf '%s\n' "$_l" | cut -f2); qw=$(printf '%s\n' "$_l" | cut -f4)
      touch "$Q/own"; printf '%s\t%s\tnothing\t%s\tdecision:%s:%s\n' "$id" "$(stamp)" "$qw" "$nf" "$(printf '%s\n' "$_l" | cut -f3)" > "$QW/oq"
      awk -F'\t' -v i="$id" -v L="$QW/oq" 'BEGIN { getline l < L } $1 == i { print l; d = 1; next } { print } END { if (!d) print l }' "$Q/own" > "$QW/on" && put "$Q/own" < "$QW/on" || exit 1
      sh "$HERE/architecture.sh" owed --answered > /dev/null 2>&1 || :   # the line is in: the tree put back, an older form's draft set aside
      [ "$nf" = 1 ] || manual || printf '%s\tits words changed: %s\n' "$(num "own:$id")" "$qw" >> "$Q/say"   # told once
      cmd_sync > /dev/null; echo "asked $(num "own:$id") own $id$([ "$nf" = 1 ] || echo " form $nf")"; says; exit 0; fi
    if [ "${1:-}" = draft ]; then X=$D/drafts/${2:-}; [ -f "$X/base" ] && [ -f "$X/words" ] || die "no draft ${2:-} with a count (sh checks/land.sh draft)"; : > "$X/asked"; ev "queue-draft n=$2"; cmd_sync > /dev/null; echo "asked $(num "draft:$2") draft $2"; says; exit 0; fi
    i=${1:-}; awk -F'\t' -v i="$i" '$1 == i { f = 1 } END { exit !f }' "$Q/questions" || { cmd_scan; awk -F'\t' -v i="$i" '$1 == i { f = 1 } END { exit !f }' "$Q/questions"; } || die "no question $i"   # one of the call's read, not recorded yet
    ! crat "$i" > /dev/null || { ( cmd_dispute "$i" "${2:-}" ) || exit 1; }   # part O
    awk -F'\t' -v i="$i" -v OFS='\t' '$1 == i { $4 = "asked" } { print }' "$Q/questions" > "$Q/qq" || exit 1; put "$Q/questions" < "$Q/qq" || exit 1; cmd_sync > /dev/null; m=$(num "question:$i"); echo "asked $m"; says ;;
  *) echo 'usage: sh checks/queue.sh sync|turn|said|waiting|raise|list|backlog|open|sort|sorted|closes|recommend|ask|answer|back|control|status|addresses|cost|defect|lesson' >&2; exit 2 ;; esac
