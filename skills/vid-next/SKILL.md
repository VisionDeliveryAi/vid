---
name: vid-next
description: GitHub manual — one call, which the owner makes by hand: connect, read GitHub (and Slack when set up), then show what is not yet with the team, the team's changes, the re-plan triggers in their tiers, the warnings and the moves; then do the moves the owner names in the call, in the owner's order, and sort the owner's list, in the panel beside the chat. Use when the owner says "vid next", or "/vid next <moves>".
---

# /vid:vid-next

The call's order, nothing more: every tier, warning, count, check and every move's rule is in a script or a called skill.

0. **The mode.** `sh "${CLAUDE_PLUGIN_ROOT}/checks/devagent-start.sh" mode`, the one mode command (GM-4 F15). `none`,
   with no `ratified` line in `.vid/plan/ratified` (FB-2 A2: no plan was ever approved): invoke the `vid-plan` skill (the Skill
   tool) and do its sitting, the setup questions first. At its page end the turn, asking for the owner's words; nothing is written to GitHub.
   The owner's yes is the sitting's GitHub manual route, `/vid mode manual … --words "<the owner's yes>"` (the `vid-mode` skill);
   then go on at step 1. If the owner answers that ViD's own DevAgent works the tickets, the sitting ends as in GitHub auto: say in
   one line that /vid:vid-run works this project, and end. Otherwise, unless it prints `manual`, say in one line that this project
   is not in GitHub manual and the verb that fits, and end: `auto`, /vid:vid-run works its tickets; `team`, an old answer of the
   retired team mode, /vid:vid-mode manual moves it over (FB-1 C1). Nothing is written.
1. **Connect.** Invoke the `vid-connect` skill (the Skill tool) and do its connect, for every caller. Where it ends the call,
   end. Its start opens the call's stage: every move below runs in it. The panel beside the chat shows the call's parts as they
   run; the scripts say them (FB-3 D2).
2. **ViD's own work by its rules, on the call's read** (CALL-COST §8.1, §9). First the call's one read, step 3's,
   `sh "${CLAUDE_PLUGIN_ROOT}/checks/round.sh" read`, made now, before own work, whether own work is on or off: the entries below read
   it, each with a scoped read of its own tickets and of what it posted, and none makes a whole read of its own. Then the owner's
   switch: `sh "${CLAUDE_PLUGIN_ROOT}/checks/next.sh" own-work`.
   - Unless it prints `on`: say in one line that ViD's own work is off, with the move that turns it on, `own-work on "<your words>"`, and run nothing more here but the owner's own answers (ADR-1b): `sh "${CLAUDE_PLUGIN_ROOT}/checks/architecture.sh" owed --answered`, each `decisions architecture` line it prints done as the vid-accept-step skill says. Each `context ask` line step 5 shows is then said with its command, and each `context unit-ask` line with its words (a piece's ask: its step's ticket and that ticket's command, or that it names none, and where the team's rules are), as the vid-accept-step skill says them. A `context closed` line is said so with own work on too.
   - With it on, these in order, one line each. A skill is invoked only for a line of its kind the entries printed, and those lines are said as it says them:
     - `sh "${CLAUDE_PLUGIN_ROOT}/checks/round.sh" step`; when it printed a line of a ticket's decision, a `decide` line among them, or a `decisions architecture` line: Invoke the `vid-accept-step` skill (the Skill tool), then `sh "${CLAUDE_PLUGIN_ROOT}/checks/round.sh" accept <n> <commit>` for each `decide` line it printed;
     - Invoke the `vid-step-close` skill (the Skill tool) only for the close's lines those printed;
     - Invoke the `vid-stage-close` skill (the Skill tool) only for the stage's lines those printed, the end among them;
     - Invoke the `vid-deploy` skill (the Skill tool) only for the okays' and the deploys' lines those printed;
     - Invoke the `vid-grade` skill (the Skill tool) only for the grade asks' lines those printed;
     - `sh "${CLAUDE_PLUGIN_ROOT}/checks/round.sh" asks`: the owed asks, okays and stage close, the step's close among them, each said as its skill says, that skill invoked first when no earlier line was of its kind.
     Never say that a ticket or a step is complete, or can be decided, from a report or a count: the vid-accept-step skill's trial says it.
     None of those five skills is invoked for a kind with no line: say "nothing owed" for those kinds, in one line. A line whose kind is unclear: invoke the skill it may be of, then say it.
3. **Read.** The call's read, made at step 2's start: say each line it printed, in plain words; its watch and board lines as step 6 says them.
   The call needs the vid-read skill's entry alone (CALL-COST §9): Invoke the `vid-read` skill (the Skill tool) only when the read
   exited 1 or printed a line saying that a part could not be read (the folder's, the hub's or the watch's), and say those as it says, or a
   `look` line: its section "The look", the agent started now, while the call goes on, and its answer taken before step 7.
   On exit 1 `.vid/round/read` is as it was, and the call goes on. One other case loads it, at step 1: a connect that reads Slack channels
   does so by its Slack steps, and GitHub's read is not made there. The read's `unread` lines come with step 4's lines.
   Its lines that begin `change-`, a change to the spec somebody handed in (SPEC-ON-GITHUB part 2): Invoke the `vid-answer` skill (the Skill tool) and do
   what its section "A change somebody handed in" says for each, own work on or off, before step 4: the check of each one due, one at a time. A `changes unread` line is said in one line.
4. **Triggers, warnings, moves.** `sh "${CLAUDE_PLUGIN_ROOT}/checks/next.sh" triggers --short`, the vid-triggers skill's entry: its
   lines as it prints them, in plain words, keeping each number as printed; an `unread` line says what could not be read, and why.
   Invoke the `vid-triggers` skill (the Skill tool) only when it printed a `context folder` or a `context publish` line, and say those as it says (CALL-COST §9).
   A `context waiting-question` or `context dispute` line is done at this call, before step 5, own work on or off: Invoke the `vid-answer` skill (the Skill tool) and do its `waiting-question` or `dispute` row; an `answered-question` line of the sync the same, by its own row.
   A `context ask-…` line, a request to who writes the spec (THREE-LAYERS, step 2), is done at this call too, before step 5: `${CLAUDE_PLUGIN_ROOT}/skills/vid-answer/ASKING.md`, its line for it. The call waits for the writer and the reader, and says so in one line.
   In a system of an ecosystem its lines hold the hub's too (ECOSYSTEM
   EC-3.7): `context hub-changed` and `context hub-proposal` are judged at this call, each by the command its line names
   (`ecosystem.sh judged`, `judged-pr`), shown at every call until judged, and `context hub-baseline` is said once; `hub-pending`,
   `eco-due`, `eco-index`, `eco-provides` and `eco-seam` are triggers in their tiers.
5. **Show.** The lines as `next.sh triggers --short` printed them. With no move named, `sh "${CLAUDE_PLUGIN_ROOT}/checks/next-move.sh" call`:
   it keeps what was shown in the owner's queue and prints the re-plan's question when one is due: a `proposal due` line, its yes the
   move it names. No list is said in the chat: the panel has it, once sorted (step 7). A `warning rules` line is said to the owner
   in one sentence (BL2-3 §7): `none`, the team's rules for ViD's posts are not on record; `changed`, the files or checks it names
   may have changed them; so is a `warning blocked-by` one: the ticket, the tickets to take off its Blocked by by hand on GitHub, and why.
   For the rules, on their yes, `/vid mode manual` (the `vid-mode` skill) takes stock and reads them again.
6. **The moves named.** With `/vid next <moves>`, in place of step 5's call (a call whose moves hold an answer that lands
   a draft or takes in a change, or `implement-replan`, whose apply lands the plan change through `land.sh`'s step, runs with
   `run_in_background: true`, under no `timeout`, waited on until its task ends, as the vid-answer skill's step 3 says):
   `sh "${CLAUDE_PLUGIN_ROOT}/checks/next-move.sh" call <move> [-- <move>]…`, each move as the owner named it, in the
   owner's order, `--` between two, one argument each, quoted (a bare `#` would open a shell comment), the owner's words the
   last. Each move is named by its kind and its subject, never by a number:
   - `publish …`: the `vid-tickets` skill's move, named as that skill gives it; in GitHub manual its step is read first, as that skill's Readiness says; a `beside` warning names the parts a step of the next stage shares with work still out: say it with the move;
   - `amend …`: the `vid-tickets` skill's move, named as that skill gives it;
   - `withdraw …`: the `vid-tickets` skill's move, named as that skill gives it: `#<n>`, a ticket, or `t<k>`, a task not sent, which needs no line of
     the listing;
   - `reopen …`: the `vid-tickets` skill's move, named as that skill gives it;
   - `task …`: the `vid-tickets` skill's move, named as that skill gives it: work the team must commit that no test asks for, its file's words
     shown to the owner first; it needs no line of the listing;
   - `team-change …`: the `vid-answer` skill's move, named as that skill gives it;
   - `answer …`: the `vid-answer` skill's move, named as that skill gives it (a draft of the door is answered there too);
   - `done …`: the `vid-answer` skill's move, named as that skill gives it;
   - `decline …`: the `vid-answer` skill's move, named as that skill gives it;
   - `engines …`: the `vid-accept-step` skill's move, named as that skill gives it;
   - `own-work …`: the `vid-accept-step` skill's move, named as that skill gives it;
   - `tell …`: the `vid-tell` skill's move, named as that skill gives it: one message to the team on an issue of theirs, its words
     shown to the owner first; it needs no line of the listing;
   - `walk-stage …`: the `vid-stage-close` skill's move, named as that skill gives it;
   - `read-walk …`: the `vid-stage-close` skill's move, named as that skill gives it;
   - the read's watch lines (ENGINEERS-WATCH): `watch-hold <n> <N>` and `watch-unregistered <k>`, told at once in one line as vid-run's
     table says, and `board #<n> made|edited` (the engineers' board, kept at each call while a `watcher:` line stands), said only when unwritten;
   - `write-summary …`: the `vid-stage-close` skill's move, named as that skill gives it (its summary written as that skill says);
   - `planning-analysis …`: the `vid-replan` skill's move, named as that skill gives it;
   - `implement-replan …`: the `vid-replan` skill's move, named as that skill gives it; what its listed line says is missing for its
     posts (the `needs` lines of `replan.sh`) is said with it, with each command, before the owner's yes (FB-4 A3).
     A `team-first-lanes <name> | <area>` line its apply prints is said: the team gets its first steps in the new plan, its
     area as the setup holds it; offer to set the area, which the owner's words do with
     `sh "${CLAUDE_PLUGIN_ROOT}/checks/planner.sh" setup team "<name> | <area> | <strict|core> | <people>" --words "<their words>"`
     (it replaces that team's line).

   The owner says that a part needs a technical design: the `vid-tech-design` skill, "The owner's word". It needs no line
   of the listing. Each `go-owed <n>` that `sh "${CLAUDE_PLUGIN_ROOT}/checks/plan.sh" designs due` prints is said among the call's lines,
   at every call until it is sent, with its move `tell "#<n>" go`: the ticket's work was stopped for a design that is settled now.

   Invoke each named move's skill (the Skill tool) first, unless this call has invoked it already. Never pass a move the owner did not name, and never words that are not theirs. Say each line it prints, in plain words:
   what was done; what was refused, at which step and in what words; what is shown again and why (not done: the owner names
   it again if they still want it); then the lines after the moves.

   **A team change this call found** (CALL-COST §7). A move no earlier call showed is shown again, not done, with one exception:
   a team change named with its kind, added or dropped, as the vid-answer skill gives it, when this call's read found exactly
   that change (the kind named, nothing changed since this call's lines showed it, its yes reaching no other ticket and not
   withdrawing it). It is done in this call: say its line `first shown in this call, taken on your words: team-change #<n> <id>`
   and the move and warning lines after it, its evidence, before what was done. Add the kind only as the owner named it; never
   add one to a move they named without it.

   **The analysis.** Invoke the `vid-replan` skill (the Skill tool) only when the script printed `checked
   planning-analysis`, with that move's arguments as the owner named them, after the other moves and before step 7; then the
   call's listing made again from the new proposal: `sh "${CLAUDE_PLUGIN_ROOT}/checks/next-move.sh" call`, with no move, its
   lines said as step 5 says them. The listing printed before the analysis offers the moves as they stood without it; this one
   keeps the analysis's own move in the owner's queue, so `/vid next implement-replan "<their words>"` applies it next call.
   **The overview's texts.** After the approval's last commit, or once the landing has reported `landed`, where the project
   has an OVERVIEW.md and this is no spec folder: `${CLAUDE_PLUGIN_ROOT}/skills/vid-view/TEXTS.md`.
7. **Sort,** in a call with moves or without, after the moves and the analysis's listing. Invoke the `vid-sort` skill (the Skill tool): it sorts what the call
   left open into the owner's panel. Say its one line, the last of the call's but the end's; a sort that could not be made stops nothing.
8. **Save.** vid-connect's end: the records saved, the lock freed. Run it however the call ends once the start held the
   lock, a failure included. Say the end's `call:` line, as it prints it, as the call's last line: how long the call took and
   how many GitHub calls it made.

**After the call,** once vid-connect's end has saved the records and freed the lock: when it made a re-plan proposal, the
`vid-replan` skill's show of it, its section "The re-plan page". Where there is no panel, `/vid:vid-answer backlog` (`sh checks/queue.sh backlog`) says the list, when the owner asks.
A question of theirs to answer, asked about in the chat, is said in the vid-answer skill's form ("The form of a question").

**The team's copy.** Say the end's `team-plan` line as vid-connect's end says it, its link with a `made` line. In a call whose
end said `team-plan made`, `team-plan written` or `team-plan unwritten`, the plan by team changed: name its page,
`.vid/pages/team-plan.html`, the same plan as the team reads it on the branch `vid-plan`, for the owner to share; with
`unwritten` the branch is behind, and the page is the way to share it. It is published as a private page only on the owner's
word, as every page is.

Nothing goes to the code repository, the spec repository or Slack but what a move named in the call posts, the plan by
team, which vid-connect's end writes to the code repository's branch `vid-plan`, and the vid-slack skill's send, which posts
to Slack only on the owner's own `approve S-<n>` and then `send S-<n>`. A message to the team is such a move, `tell`: never a comment
of your own writing.
