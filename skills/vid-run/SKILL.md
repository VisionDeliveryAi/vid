---
name: vid-run
description: Run a ticket-mode project as one long session — decide each ask, record each merge, re-plan, publish the next tickets, and wait with no model while nothing is new, with ViD's records on GitHub so that a session or its folder can be lost and a new one resumes. `/vid run <state repo>` in an empty folder restores first. Use when the owner says "vid run", "run the tickets", or wants ticket mode to go on.
---

# /vid run

One long session runs the tickets to the end. It writes no code, reads none (see "DevAgent's code") and starts no run: DevAgent starts every run, on what ViD asks on the ticket. `checks/round.sh` does what needs no judgement. You do what does: re-planning, answering from the spec, and telling the owner.

**A session that dies stays dead until someone runs `/vid run` again** (the owner types `/vid:vid-run`). Nothing restarts it. The watcher tells the owner, and that is all it does.

## Before any work

**The skills.** First invoke the `vid-connect`, `vid-read`, `vid-tickets`, `vid-accept-step`, `vid-step-close`, `vid-stage-close`, `vid-deploy`, `vid-answer`, `vid-replan`, `vid-triggers`, `vid-grade`, `vid-spec-publish` and `vid-sort` skills (the Skill tool), and again whenever a session takes over: Claude Code restores after a compaction only the skills that were invoked.

**The plan, first** (FB-2 A2). Without `--state` (an empty folder restores first, and its plan is in the records), when `.vid/plan/ratified` holds no `ratified` line, no plan was ever approved: invoke the `vid-plan` skill (the Skill tool) and do its sitting, the setup questions first, before the start below. At its page the sitting waits for the owner's words. End the turn there, asking for them; nothing is published and no lock is held. On the owner's yes the sitting's "The owner's words" ratifies and records the go, as it always has; then the start below. If the owner answers that a team of people works the tickets, the sitting's GitHub manual route runs (the `vid-mode` skill): then say in one line that `/vid:vid-next` drives this project, and end. A ratification that lapsed later, after a change to a ratified file, keeps the run's own path: a project already planned never re-enters the sitting here.

**The start.** The vid-connect skill's run's start: `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start --run`, with `--state <state repo>` in an empty folder, and again whenever a session takes over. Where it ends the run, end.

Every event this skill names is written with `sh checks/event.sh '<event>'`. Rewrite `.vid/RUN-STATE.md` at each step that changes what it says.

## The loop

Run `round.sh wait` and `round.sh step` yourself, in the foreground, in this turn; never from a script of your own, nor in the background. Every `round.sh` call runs with the Bash tool's timeout at 600000. A command that passes its time, or runs in the background, never ends your turn: go on at 1, and look at it each time. A landing in the background alone is waited on, as "After any owner message" says. A question to the owner is text in the chat beside its `Q<n>` line, never a box or any call that waits for the answer, and the round goes on at once: only what that question's line gates waits. Once at each session's start: `sh checks/round.sh step`, then, unless it printed `stop`, `sh checks/round.sh next`. Then, again and again:

1. `sh checks/round.sh wait`, in the foreground, with the Bash tool's timeout at 600000. It blocks with no model, for at most 9 minutes, and prints `new` or `timeout`, after an `on #<n>: …` line for each open ticket the dev side has taken or opened a pull request for: what you say of its work rests on these; or, at once and with no wait, `say first: Q<n> …`, the questions printed for the owner since the last wait: say each now, whole, if your text has not, then run the wait again. A line `console failed — <why>` before it, say in one line. A wait never ends your turn: on `timeout`, go to 2. In the desktop app the ViD console beside the chat shows the owner ViD's decisions, the project, the findings and each stage's summary, written at each save and each wait's start, and each registered DevAgent's view as read from GitHub, with when DevAgent last posted it there: the wait starts that read apart from itself and never waits for it, so its outcome and time are the same; a line `views unread — <why>` before it, say in one line. The owner answers in the chat, as always.
2. `sh checks/round.sh step`: the round's read of GitHub is the vid-read skill's one read (`round.sh`'s own, GM-4 F3). Read its lines, and act on them. **Say them before the next command** (FB-7 B3): the owner sees your text alone, never what a command prints. What a row has you tell, say or print, and each `Q<n>` line new in RUN-STATE.md, whole (the question, its choices, what it recommends where it does), is your text in the chat before anything more is run, so `step` ends its Bash call; a line `say to the owner now, as text: …`, any command's, is said so at once; a finding's line, `read before asking: …`, is read first, by the vid-answer skill's "A clear high or medium finding", and said only if it stays the owner's; a held row's, by its `held <row>` line, and always said:

| Line | What you do |
|---|---|
| `decided <p> <head> ticket: …`, `merged <p>`, `decisions recorded pr=<p> …`, `decisions recorded deploy=<id> …`, `decisions wait draft=<n>`, `decisions unread …`, `decisions export failed: …`, `decisions refused …`, `decisions architecture …`, `fact …`, `held <row>`, `closed-outside <n> <step>`, `closed-stage-rows <s> <N>`, `step-reopened <s> #<n>`, `split <row>`, `stopped <#n or pull request> <head 12> — <why>` | The vid-accept-step skill's lines for them, in /vid run |
| `main-changed` (v0.26.10.28.2) | The code repository's main changed (an empty repository's first commit, most often): `sh checks/round.sh next` now, as on new work (4), so a ticket refused for want of main is tried again |
| `hub-changed <main>`, `hub-proposal #<n> <head12>` (ECOSYSTEM EC-3.7) | The hub moved: judge it now, as main-changed goes on. Read `.vid/round/hub` against this system's own spec and record each verdict once: a merged change with `sh checks/ecosystem.sh judged <main> [--pending <path> …] [--drop <path> "<the owner's words>"]` (a path that matters here stands as `hub-pending`, which the owner answers through the vid-incorporate skill); a proposal with `sh checks/ecosystem.sh judged-pr #<n> <head> fine\|breaks "<why>"`, which posts the verdict on the hub's pull request. Then `sh checks/round.sh next` |
| `hub-baseline <main12>`, `hub-pending <main12> <path>`, `eco-due <id> v<n> <date>`, `eco-index`, `eco-provides <id> v<n> [<why>]` (bare for a REQ row differing from its defined-at commit, a why for each other reason), `eco-seam <SEAM-id> <why>`, `unread <path>:<line> — <why>` (EC-3.6) | The vid-triggers skill's lines for them (3). A baseline: tell the owner once, in one line, that the hub is read from that commit on |
| `question <n> <k>` | The vid-answer skill's line for it, in /vid run |
| `note #<n> <k> <first line>` (FB-7 B7) | The vid-answer skill's line for it, in /vid run |
| `dispute <n> <k> — <its line>` | The vid-answer skill's line for it, in /vid run |
| `waiting-question OQ-<n> <rows> — <its words>` | The vid-answer skill's line for it, in /vid run |
| `answered-question OQ-<n> <rows> — <its answer>` | The vid-answer skill's line for it, in /vid run |
| `waiting-comment-failed <n>` (phase 7, T3-4) | Nothing: the comment telling #<n> that its question waits on the owner could not be posted; the next round step's sync posts it. It stops nothing |
| `finding <ticket> <severity> <words>` | The vid-answer skill's line for it, in /vid run |
| `close <step>`, `asked <n> close <step>`, `closed <step>`, `close-again <step> <chunk>`, `close-lost …`, `close-red …`, `failing <row>`, `close-fix <step> <rows>`, `close-done <step>`, `close-twice <step> <row>`, `close-shrink <step> <rows>`, `close-numbers <step> <k> …`, `regression <close> <n>` | The vid-step-close skill's lines for them, in /vid run |
| `stage <N>`, `asked <n> close stage-<N>`, `asked <n> grade stage-<N>`, `candidate <N> <c>`, `stage-c3 <N> passed`, `close-held <run> <row>`, `close-unrun <run> <chunk> <rows> #<ticket>`, `s1 <N> read`, `s1-refused <N> <k>`, `walk <N>`, `walk-read <N>`, a stage's finding `stage:<N>:…`, `close-stage <N>`, `summary <N>`, `summary-refused <N> <why>`, `stage-closed <N> at <commit12>`, `held after stage <N>: the run stops` | The vid-stage-close skill's lines for them, in /vid run |
| `grade-ask <n> read <k>: …`, `vs <n> <REQ> <word> — <reason>`, `grade-ask-refused <n> <k>`, `grade-again <n>`, `grade-lost <n>` | The vid-grade skill's lines for them, in /vid run |
| `okay staging <N>`, `asked <n> okay stage-<N>`, `d1 <N> passed`, `staged <N>`, `d1-failed <N> <step>`, `d1-refused <N> <k>`, `close-again staging-<N> d1`, `d1-again <N>`, `d1-item <N> …`, `d1-tooling <N> <step> #<m>`, `rh-tooling …`, `d2-tooling …`, `dn-tooling …`, `door d1-failed <N> #<i> at <step>`, `door differs <N> #<i>: …`, `cs <N>`, `asked <n> cs stage-<N>`, `paid <row>`, `stage-cs <N> passed`, `stand-in <N> <row> — …`, `staging-again <N>`, `hold <N> Q<m>`, `setup hold: …`, `okay rehearsal <N>`, `cr <N>`, `okay production <N>`, `cp <N>`, `production-yes-asked <N> <c>`, `logs <N>: …`, `production-duty <N> <duty>: …`, `not-needed d2 <N>: …`, `cs-closed #<n>`, `recovery-asked <N> #<n>`, `recovered <N> #<n> at <commit>`, `production-lost <N> #<n>`, `in production <N> at <commit>` | The vid-deploy skill's lines for them, in /vid run |
| `plan-stage <N>` | The vid-replan skill's line for it, in /vid run |
| The owner's "use production data on staging", or "made-up data on staging" | The vid-deploy skill's, in /vid run |
| The owner's "hold after this stage" | The vid-stage-close skill's, in /vid run |
| `context-window Q<m>` (v0.26.10.26.7) | The vid-answer skill's line for it, in /vid run |
| `door: /vid fix — …` | The door, the vid-fix skill's ticket-mode branch, run here on the words the line gives |
| `landed <n> at <commit>: …`, `reopened <step>`, `withdrawn <step> <k>`, `withdrawn stage-<N> <c>`, `ask-open <step> <i>`, `ask-open stage-<N> <i>`, `stage <k>` | The vid-fix skill's line for them, in /vid run |
| `plan-refused <step>: <why>` | The vid-replan skill's line for it, in /vid run |
| `update` | Print `sh checks/queue.sh status` unchanged, then the `next:` line of `sh checks/queue.sh backlog` (the vid-answer skill, the backlog); then run the Slack read of vid-connect's Slack step, its age line, each named channel since its mark and the owner's mentions there, and say its lines |
| `publish #<n> <words>` (FB-5 C2) | The vid-triggers skill's line for it, in /vid run |
| `flag devagent-quiet <items>: no sign since <UTC>` (FB-7 B1) | Tell the owner once, in one line: `No sign from the dev side since <UTC>: it owes <items>. Start it with /vid:vid-devagent <job note> in a new conversation in its work folder, the default, or with the command line, dm.sh up <job note> in the background, which needs agents: command in the note, or check that it runs.` It stops nothing |
| `flag devagent-stopped <id>: <why>` (v0.26.10.28.6) | Tell the owner once, in one line: `The dev side stopped: <why>. Start it again with /vid:vid-devagent <job note> in a new conversation in its work folder, the default, or with the command line, dm.sh up <job note> in the background, which needs agents: command in the note.` Its newest report is a stopped one; a later report clears it. It stops nothing, and ViD starts nothing |
| `watch-hold <n> <N>` (ENGINEERS-WATCH EW-4.6) | Tell the owner at once, in one line: watch finding #<n> asks to hold stage <N>'s close; it holds nothing until the owner says so, and then the vid-answer skill's `sh checks/queue.sh ask own "<the finding>" --gates "<the stage's rows>" --for watch:<n>` |
| `watch-unregistered <k>` (EW-4.2) | Tell the owner once, in one line: <k> watch findings are by logins on no `watcher:` line and are not read; adding the engineer is the vid-plan skill's `sh checks/planner.sh setup watcher …` |
| `watch unread — <why>` (EW-4.1) | Tell the owner in one line: the watch issues could not be read; the last read stands |
| `board #<n> made`, `board #<n> edited`, `board unwritten — <why>` (EW-4.7) | Nothing to say for made or edited (the engineers' board is kept while a `watcher:` line stands); unwritten, one line to the owner |
| `registry #<n> made`, `routing <token> before #<n>` (PARALLEL-DEVAGENTS §2.2, §2.6) | Tell the owner once, in one line: the registry issue #<n> is on the code repository, where each DevAgent declares itself; or routing began with the stage holder's declaration, so every DevAgent's start line, `/vid:vid-devagent <owner/repo> <name>`, now holds. It stops nothing |
| `flag devagent-waiting <token>: …` (PD §2.4) | Tell the owner once, in one line: the DevAgent is registered but has not started; its start line is `/vid:vid-devagent <owner/repo> <name>` in a new conversation in its work folder, the default, or, with the command line, `sh <dm.sh> up <owner/repo> <name>` there in the background, which needs `agents: command` in that folder's `dm-note.txt` (PD §15). Its tickets stay labelled for it and wait; to give its lanes to another, the registry is answered again, `sh checks/planner.sh setup devagent "<the whole registry>" --words "<their words>"`. It stops nothing |
| `flag devagent-retiring <token>: …`, `flag devagent-retired <token>: …` (PD §2.4) | Tell the owner once, in one line: the DevAgent left the registry and finishes its taken work before it signs off (one that never runs again stays retiring, its taken work waiting for it: start it with its start line to finish); or it signed off and is retired. It stops nothing |
| `flag bare-mark <n>: …` (PD §2.5) | Tell the owner once, in one line: #<n> carries a mark with no name, from an old install, after the switch to the registry: its engineer stops that DevAgent and updates it, then starts it with its start line, `/vid:vid-devagent <owner/repo> <name>`. It stops nothing |
| `flag open-tickets <n> <m>: …` (PD §5) | Tell the owner once, in one line, as it says: only <n> tickets may be open at once for <m> DevAgents, so some will wait; the `open-tickets:` line of `.vid/tw/settings` is the owner's to change: no setup question asks it. It stops nothing |
| `flag rule-a <token>: …` (PD §6) | Tell the owner once, in one line, as it says: that DevAgent holds more rows of started steps not yet settled than the ceiling; a warning, nothing is refused. It stops nothing |
| `flag devagent-stopped <token> <id>: <why>`, `flag devagent-quiet <token> <items>: no sign since <UTC>`, `flag ticket-hours <n> <token>` (PD §4, while routing) | As the lines for them above, for that one DevAgent, by its name in the registry: start it again with its start line, `/vid:vid-devagent <owner/repo> <name>` in a new conversation in its work folder, the default (or, with the command line, `sh <dm.sh> up <owner/repo> <name>` in the background, which needs `agents: command` in that folder's `dm-note.txt`), never a job note; its lanes move to another only by the registry answered again, `sh checks/planner.sh setup devagent "<the whole registry>" --words "<their words>"`. It stops nothing, and ViD starts nothing |
| `tell-unread <k> #<n> <minutes>`, `tell-undone <k> #<n> <minutes>`, `tell-form <task> proved` | The vid-tell skill's line for it. It stops nothing |
| `told <k> #<n> …` beside `published <n>` for a pull request that named no ticket | Nothing: ViD made a task of its work and told the dev side how to ask again (the vid-tickets skill, `TASK.md`). It is on the owner's list under Waiting |
| `not decided: pull request #<p> names #<n>, …`, `refused a task for pull request #<p>: <why>` | Tell the owner in one line; said once for each head. The dev side's pull request needs a ticket on its first line (the vid-tickets skill, `TASK.md`). It stops nothing |
| `not decided: pull request #<p> has a newer head than <c12>` | Nothing: the next read decides the new head (the vid-accept-step skill's line for it) |
| `flag ticket-left <n>: <why>` (FB-2 A3) | Tell the owner once, in one line: `DevAgent left ticket #<n>: <why>. When what it needs is in place, /vid:vid-tickets reopen #<n> "<your words>" has it taken up again.` It stops nothing |
| `flag <word> <what>` | Say it to the owner in plain words, once. It stops nothing |
| `ready-due <step>`, `refused start, not ready: <k> step(s) — <step> <step> …; …` (FP-P3 R7.5; one line for every step refused so, CALL-COST part 8) | The vid-tickets skill's Readiness section, in /vid run, for each step named: read and settle what `sh checks/plan.sh ready <step>` prints, then `sh checks/round.sh next` once the step is `ready` |
| `design-due <step> <k> <what>` | The vid-tech-design skill's piece for that `<what>`, then `sh checks/round.sh step` again: the line comes at every step while it is ViD's turn, and not while it waits. Invoke the skill only when its text is not in this session, as in 3. The first time a mark is said, one line to the owner: what is worked out on paper before it is built, and that "build it without" skips it. Only that step and what builds on it wait |
| `door: /vid:vid-tech-design <step> <k> — …` | The vid-tech-design skill, "The answer", run here on the words the line gives |
| `refused <what>: <why>` | The vid-replan skill's line for it, in /vid run |
| `error spec-export (<n> running): ViD github: refused — the spec is not saved on GitHub yet: <why>` | The vid-connect skill, "The records and the spec, saved" |
| `error state-save …` saying that the spec's home `is not as this folder left it` | A genuine block, below, at once: the vid-connect skill, "The records and the spec, saved" |
| `ViD github: replaces files edited in <folder>: <paths>` | The vid-spec-publish skill, step 4: its words to the owner |
| `error <step> …` | Read it, and go on. A third error running is a stop, below |
| `lock-lost` | Stop at once, and write nothing |
| `busy: round.sh <what>, since <UTC>, pid <p>` (FB-7 B2) | Look again at 1; once it has been the same for 20 minutes, tell the owner in one line what hangs and since when, and go on looking. It stops nothing |
| `stop <why>` | A genuine block, below. Nothing more is published until the owner has seen it |
| `nothing-left` | The vid-stage-close skill's line for it, in /vid run: its `complete`, its `unmet <n>`, and a `nothing-left` before the final close, each end the run as the stops below say |
| `idle` | Back to 1 |

3. **Re-plan** after a step that printed something new: the vid-triggers skill's lines, `sh checks/next.sh triggers --short`, said (GM-4 K9). Invoke the `vid-triggers` skill only when its text is not in this session (the start loads it, and a compaction keeps it): a skill is loaded only on a line of its kind, and once (CALL-COST §9). A line that calls for a re-plan, its or the round's, is the `vid-replan` skill's GitHub auto paragraph: the run manager's own re-plan, `plan.sh change`, by the rules every change is made by, read where they stand.
4. `sh checks/round.sh next`, when a step reported something new, `main-changed`, `retry tickets` or `retry spec-publish <12>` among it, or the plan changed: the vid-tickets skill's round, which publishes what the plan now lets go out; say each line it prints as that skill says. The owner's own `/vid:vid-tickets` call in this conversation borrows the run's lock and leaves it held, as that skill says.

5. **Sort** (FB-5 A1), after a step that raised or changed an item of the owner's list: the vid-sort skill's sort, its one line said (Invoke the `vid-sort` skill only when its text is not in this session, as in 3); with nothing new, changed or moved it reads and sorts nothing.

**After any owner message** (v0.26.10.26.7, R3), act on it, say in one line what you did, then go on at 2. When it says, in any words, that a part
needs a technical design, is to be worked out before it is built or is not working out, or takes one back: the vid-tech-design skill, "The owner's word". An answer that lands
a draft runs in the background (the vid-answer skill's step 3): until its task ends (its notice), go on at nothing, neither 2
nor any other step, since every step reads or saves the spec files and ViD's records the landing is writing. That wait ends
your turn with nothing else run, the lock kept, no stop and nothing saved or freed: the landing's notice starts your next
turn; say its output and go on at 2 (FIX-BATCH-T2 OW-5). The owner's yes to moving the records is the vid-connect skill's
"Moving the records", run between two steps and waited for the same way. Asking the owner never ends your turn. Only the stops below, and
that wait, end it. When everything left waits on the owner, the hold's Q line included, that is the waiting stop: the `vid-sort` skill first, then write `run: waiting`, save, free the lock, and end. The owner's answer, a bare "continue" too, then starts the run again. The same holds when the vid-fix or vid-add skill's ticket-mode branch hands back: back to the loop at 2.

**The owner's queue** and every answer, the owner's own, under their delegation or from the spec, are the vid-answer skill's: each goes through it, and is acted on at once.

**The owner's `/vid grade`** (v0.26.10.27.2) runs here, as `/vid fix` does: the vid-grade skill's ticket-mode branch, in /vid run, in the owner's words.

**A change to rows during the run** (v0.26.10.25.5) comes through one door alone, the vid-fix skill's ticket-mode branch, which /vid add, /vid stage and /vid incorporate draft through: what comes through it, its draft, its ask and its landing are that branch's.

The owner's "pause" is `sh checks/queue.sh control pause "<their words>"`, and "continue" is `control continue`: while paused, nothing is published or asked, and every decision and merge goes on. A continue with no pause to end, while the setup hold holds, ends the hold (v0.26.10.26.2); while the hold's `Q<m>` line is open, the owner's continue is that line's answer (the vid-deploy skill's). When the owner asks where things stand, print `sh checks/queue.sh status` unchanged, never a table of your own.

**What you say to the dev side** outside a ticket, an answer and an okay is a message, the `vid-tell` skill's (the Skill tool, when its text is not in this session): one kind of three, in product words, through `sh checks/tell.sh post`. Work that needs a commit and that no test asks for is a task ticket, which you issue yourself (the vid-tickets skill, `TASK.md`); you never ask the owner to pass it on. You post nothing free-form on GitHub, and no comment by any other way.

**Your own defects and lessons.** An `error` line: `sh checks/queue.sh defect <step> "<what it said>"`, and one plain line to the owner. A decision reading `failing, a weak test`: the vid-accept-step skill's lesson, in /vid run.

**Claims.** Say what happened from what the records show: progress is rows accepted, from `progress:`, and nothing you can't point to. Of anything asked of the dev side, say *asked*, never *told* or *under way*, until a sign after it. Each progress claim rests on an observation, through `sh checks/watchdog.sh`, as develop's does. A session default you decide while the owner is away (a limit, a wait, a setting you pick) is `sh checks/watchdog.sh note '<what and why>'`, in the heartbeat, as develop's (skills/vid-develop/SKILL.md § "Long-run supervision (§8)"), so a morning review reads it from the records (0.26.10.29.5, DP-1 R6).

## DevAgent's code

ViD never writes, reads or runs DevAgent's code (0.26.10.28.4, M5). From DevAgent's side it reads only: the results reports; issues, pull requests, their comments and labels; whether a commit is in the code repository and what it descends from; the deploy reports; and, for the walk, the running product on staging. `.vid/code`, made by `sh checks/github.sh results-fetch`, holds the reports and the commits, with no file of the code: each fetch proves it, and a copy that holds a code file is removed and the fetch refused. Of a report branch ViD reads and fetches its own folder alone, whatever else the branch holds; a branch with no such folder is left out and flagged (`flag report-skipped`). A merge is read through its pull request: title, body, comments and ViD's decision; never its files or its diff.

## The only stops

Before each but a lost lock, the `vid-sort` skill, so the owner's list is as the run leaves it.

- **The run complete,** the vid-stage-close skill's `complete`: `sh checks/github.sh state-save`, `sh checks/github.sh lock-free`, and end, leaving `run: complete` as it was written.
- **Everything left waits on the owner, the end's `unmet <n>`, or a `nothing-left` before the final close:** `run: waiting` with a `Q<n>` line saying what waits, record `run state=waiting`, `sh checks/github.sh state-save`, `sh checks/github.sh lock-free`, and end. The owner resumes with `/vid:vid-run`.
- **A genuine block, a `stop` line, or a third error running:** `run: stopped <reason>`, the same record, the save, `lock-free`, and end.
- **A lost lock:** `run: stopped lost the lock`, on no write to GitHub. End.

Nothing else ends the session. A long wait is no stop. A question or a held row on one ticket stops that ticket alone.

**You never:** write or change code or tests; read DevAgent's code; start or ask for anything but through the forms of a ticket; answer a product question the spec does not answer; rule a held row without the owner's word (their delegation is their word, recorded `--by delegate`); restart a session; push to the code repository (the vid-spec-publish skill's one request to GitHub, the spec folder's pull request, is its one exception: nothing is pushed from this machine); publish a release.
