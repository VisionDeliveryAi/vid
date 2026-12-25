---
name: vid-tech-design
description: A technical design for a part of the product nobody has said how to build, in ticket mode, in both GitHub modes, in four parts, each usable alone — the look (a fresh agent reads the plan for promises whose way of building is written nowhere), the owner's word (the owner says in any words that a part needs a design, and that is enough), working one out, and its answer. Internal but for the owner's `/vid:vid-tech-design <step>` (a design for that step) and `/vid:vid-tech-design plan` (look at the whole plan now). Use when the owner says, in any words, that a part needs a technical design, is to be worked out before it is built, or is not working out, or takes one back.
---

# /vid:vid-tech-design

A part of the product that nobody has said how to build gets a design on paper first. A *mark* says that a part needs one. The marks,
their form, what each waits for and whose turn it is are `sh checks/plan.sh designs` (its header says each); what a part must have to be
marked by ViD is `passes/reader.md`, read there and never copied. A caller's text names the part it calls and holds none of its work.

| Part | Called with | Gives |
|---|---|---|
| **The look** | a plan, the recorded one or a candidate, and the steps to judge or all | marks in the record, or lines in the candidate's file; nothing else |
| **The owner's word** | the owner's sentence | the same mark, or the line kept until there is a plan; the message on what it took |
| **Working one out** | a mark; or, with no plan yet or none wanted, what is to be worked out, in the owner's words or another skill's with the promise named | a checked design, `proposals/<step>-<k>.md`, or `proposals/<name>.md` with no mark |
| **Taking one in** | any design as a file or link, and the owner's words | the spec changed: the vid-incorporate skill, the one door, for ViD's design, the team's and the owner's own alike, marked or not |

Each question to the owner, in every part, has the vid-answer skill's form ("The form of a question"); words given below for one are what it asks.

**Called by the owner.** `/vid:vid-tech-design plan` is the look over every step not started. `/vid:vid-tech-design <step>`: where
`sh checks/plan.sh designs` shows a mark of that step not settled, "Working one out" goes on with it, or "The answer" where one is given;
else it is "The owner's word" with the part named, its quote "a technical design of <the step's name>". Inside /vid run's own conversation
it uses the run's lock and leaves it held; anywhere else the vid-connect skill's start first and its end after, however the call ends.
While another session holds the lock, the start says so: note nothing, and tell the owner to say it in the conversation the run is in.

## The look

1. **The list.** `sh checks/plan.sh designs plan` to a file; for a candidate, `designs plan --block <its block>`. It prints the plan's
   block, `judge:` the steps not started, and `owner: <words>` for each `- Needs a technical design:` line of BASELINE.md no mark quotes.
   *A candidate* below is also the recorded plan, listed by `designs plan`, when `implement-replan` is about to make its own proposal.
2. **The owner's lines first,** whichever tests changed. Each `owner:` line becomes a mark's line by "The owner's word". The recorded
   plan: record them, `sh checks/plan.sh designs read --hand <file>`. A candidate: they open the candidate's file. With no step to judge
   ("When it looks"), only these are marked, and no reader runs; the candidate's file then ends `steps=0 designs=<its lines>`.
3. **The reader.** Spawn a fresh agent (the Agent tool, general-purpose, no model override) with
   skills/vid-tech-design/passes/reader.md, the file of step 1 without its `owner:` lines, the spec files that brief names, in the
   project's folder, and, where not every step is to be judged, the names of those that are; nothing else.
   Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.
   Where the session holds ViD's lock, `sh checks/github.sh lock-renew` before it. Save its lines to a file, unchanged.
4. **Judge each line** against the spec, beside the marks there are (`sh checks/plan.sh designs`). It guides: ViD may leave one out, by
   ` | left: <why>` at the end of the line, and changes nothing else in it; the owner's page shows the reason. What the owner chose to
   build without is left while its promise stands as it did, in whatever words it is quoted.
5. **Record.** The recorded plan: `sh checks/plan.sh designs read <file>`. A candidate: its lines go to `.vid/next/designs`, after the
   owner's, the last line's `designs=` counting every line above it; the page shows them and the apply records them, never before.
   A refusal names the line: spawn the reader again with the same files and that refusal, and nothing of its first output.

A mark refuses no ratification. In GitHub auto it is settled in writing before the first ticket of its step; in GitHub manual nothing
waits by itself, and a warning says it before the ticket goes out.

## When it looks

| Moment | Steps judged | Its caller |
|---|---|---|
| The first plan, both modes | all | vid-plan, "The review", beside the placement review, once `planner.sh check` is clean |
| A plan ratified again in vid-plan | those with a new or changed test that ViD sees to hold a hard promise (the reader's first condition); none, no reader | the same |
| A landing, GitHub auto | the same, of the steps not started | vid-answer, after the `landed` line, before the round goes on |
| A re-plan, GitHub manual | the same, with the tests changed since the applied version, a reworded one among them | vid-replan: on the candidate, beside the placement review; and before `implement-replan` makes its own proposal, on the plan as recorded, its lines to `.vid/next/designs` too |
| `/vid:vid-tech-design plan` | every step not started | the owner |

An ordinary fix that changes no hard promise brings no look, and never one over the whole plan.

## A mark by hand

ViD writes one line of the reader's form itself and records it with `sh checks/plan.sh designs read --hand <file>`: at the owner's word
(below), and as the work shows it. There the three conditions of `passes/reader.md` hold, a means that is written but shown not to hold
counting as not said, its quote the record's line with the id of the test or requirement, at one of these:
- the analysis of a stopped step names the way it is built as the cause;
- a test of a hard promise is held after its fixes, or passes only below the promised size;
- a question of the dev side changes the means of a promise that other steps rest on;
- a design did not hold (`sh checks/plan.sh designs` says `not-held`).

ViD's recommendation on the failing test is then `d`, amend, by the design. Open tickets go on as they are; the owner rules, as always.

## The owner's word

The owner says a sentence in any conversation. Find what it is about.

A sentence that a part needs a technical design, is to be worked out before it is built, or is not working out in the way it is built, asks for a mark. Do not judge whether it is needed: the owner's word is enough. How a screen looks is not this. A sentence that takes one back ends it.

Find the part in the plan (each step with its name and tests) and, where the names do not settle it, in the tests' words. Name the step that first builds what the owner means, and those of its tests the words are about; where none can be singled out, all of the step's. One thing split over several steps is one part: the first of them. When the words fit two different things, ask one question that names both in plain words, and record nothing yet. When no step holds it, say so.

For a mark, the line:

    design <step> | owner | tests: <ids> | quote: "<the owner's words, whole>" (owner) | looked for: none | reaches: <steps, data or contract> | question: <what the design must answer>

The step is the first of them that is not accepted yet; when all are, the last. In a project with no plan recorded, and for a part a change is only now adding, the words are kept as one line in BASELINE.md's Owner hints, `- Needs a technical design: "<the owner's words, whole>"`.

**Record it first,** by `sh checks/plan.sh designs read --hand <file>`; anything else is said after. ViD never drops it and never argues
it. Where a mark of ViD's own that shares a test waits, end its wait before: a question, answered with these words; a draft, declined
(`sh checks/queue.sh answer draft:<n> no "<their words>"`); its proposal goes to the maker of the new one. Said again for the same
thing: say that it is on the list, and mark nothing. With something new in it: mark it, end the older one's wait the same way, settle it
`sh checks/plan.sh ready <step> settle <k> none "said again as <the new k>"`, and say so.

**The kept line,** by when it is said:

| Said while | What keeps it |
|---|---|
| vid-init works, from the architecture question to the stage cut | the line, committed with the spec; after the spec commit, by itself, its message ending `Owner: "<their words>"` |
| vid-add, vid-incorporate or vid-stage shapes a change | a part the recorded plan holds: marked at once. A part only the change brings: the line, in the same draft or commit |
| vid-plan, before the plan is recorded | the line, in the working tree until vid-plan's own commits; marked once the plan is recorded |
| any other time | marked at once; with no plan recorded, the line, committed by itself as above |

A line committed by itself: `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" copy held` right before it and `copy push` after it; anything
either prints, or a failure: `${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/COPY.md`.

In local develop the line is kept as a hint, and ViD says that designs are worked out in the GitHub modes: no mark, no command of this skill.

**Tell the owner** straight after, before anything else is done for it, in one message, with the parts in brackets that apply:

> Noted: "<the step's name>" gets a technical design. [Not started, GitHub auto: It and what builds on it wait until you have said yes to the design; the rest goes on.] [GitHub manual: Nothing waits by itself.] [Already accepted: It is built and stays as it is; the design's tests come in as a change, with tickets of their own.] [Before a plan: I kept your words; it is marked when the plan is made, and you will see it on the plan page.] I work it out on paper and ask you once. Say "build it without" to take this back.

Kept as a line, it is worked out only once the plan has marked it. Marked, once that message is out: in GitHub auto, the round takes it up (`design-due`); in GitHub manual,
"Working one out" starts in the same conversation, unless the owner says the team does it.

**Taking it back** is "build it without", in any words: "The answer". Before a plan, the line is taken out, committed as it went in.

**Already under way.** The step has a ticket out: published in `.vid/tw/log`, not withdrawn there, and not in `.vid/decide/merges`. The
mark is recorded; then, in the same message and before any work on the design, ask one question, in one sentence of what is under way: "<the part> is being built now, in ticket #<n>. Should it
stop until the design is settled, or go on?" With no answer it goes on. No ticket is withdrawn for a design. On "stop", for each open
ticket of the step, the words in a file:
- GitHub auto, `sh checks/tell.sh post <n> do --file <f>`:
  > Stop the work on this ticket and keep what you have. The owner wants the way <the part> is built worked out on paper first. Post one question here that asks whether the work may go on, with the blocked label, and wait for its answer.

  Its question is neither answered nor passed to the owner while a mark of its step is not settled (the vid-answer skill's `question` row).
  It takes hold at the dev side's next look; what is running then may finish.
- GitHub manual, the message shown in the question, so that "stop" is the owner's word for it, `sh checks/tell.sh post <n> do --file <f> --words "<their words>"`:
  > Stop the work on this ticket and keep what you have. The owner wants the way <the part> is built worked out on paper first. We tell you here when it may go on.

**Going on again,** once the mark is settled and any change of the ticket has reached it. GitHub auto: the question's answer,
`sh checks/queue.sh answer <n>:<k> --by RM "<go on, by the ticket as it stands now; the text it rests on>"`. GitHub manual: a message, on
the words that settled it, `sh checks/tell.sh post <n> go --file <f> --words "<their words>"`:
  > The way <the part> is built is settled. You may go on with this ticket, as it stands now.

`sh checks/plan.sh designs due` prints `go-owed <n>` for a ticket still stopped once its step has no mark left to settle; /vid next says
it at every call until it is sent: now, or, where the change still waits for the apply, right after that.

**Already accepted.** Nothing is reopened. The design's tests and decisions come in as any change does, and the plan gives them their tickets.

## Working one out

Called with a mark, or with none (below). In GitHub auto the round says `design-due <step> <k> <what>`; in GitHub manual the
owner's command or answer starts it, and `sh checks/plan.sh designs due` prints the same line. One line's `<what>` is one piece;
after a piece the round runs on. `settle …` below is `sh checks/plan.sh ready <step> settle <k> …`.

| `<what>` | The piece | Ends with |
|---|---|---|
| `write` | A fresh agent with skills/vid-tech-design/passes/maker.md, the mark's line (`finding <step> <k> design …` in `.vid/plan/ready`) and the spec writes the proposal | `proposals/<step>-<k>.md` committed alone |
| `check` | A second fresh agent with skills/vid-tech-design/passes/check.md, the spec and the proposal alone. Findings: one repair, by a fresh maker given the proposal and the findings; no second check. Then the tests and decisions (below) | the proposal committed with its parts "What still stands against it" and "Tests and decisions" |
| `ask` | The page and the question (below) | the question on the owner's list, the mark settled `question own:<id>` |
| `answer own:<id>` | The owner answered: "The answer" | settled, or a new `write` |
| `measured <key>` | The task's result is in: `write` again, over the same file, with the result | as `write` |
| `declined <n>` | The draft of the owner's own record was declined: ask which they want, a design by ViD or build it without | a new `write`, or settled |

**The agents.** General-purpose, fresh for each pass, with no model override, given what the brief's `receives:` lists and nothing
else: never your own idea of the answer. Before each one, where the session holds ViD's lock, `sh checks/github.sh lock-renew`.
Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.
ViD reads and runs no code of the team's for a design.

**The proposal** is the maker's document as it returned it, with ViD's two parts after `check`. A proposal is no law, so it is
committed without the owner's word, alone. Its last line, once it has taken up an answer, a result or a declined draft, names each:
`taken: <own:<id>|task:<key>|draft:<n>>[, …]`. Write it with the rewriting that took it up, keep the names already there, and keep
it last: by that line and its headings the next session knows what is due. A `write` over an older proposal, or a correction that
sends it back to `check`, drops ViD's two parts, so that it is checked again; where the promise cannot be kept beside another, the maker stops there, and that is a product choice for the owner.

**The tests and decisions,** after the check, as the vid-incorporate skill's §3 and §4 work them out, the strength pass included,
up to and without their ratification and with no number reserved: the spec files stand as HEAD holds them first, and are put back
so after. Then write into the proposal:
- `## What still stands against it`: each finding the repair did not answer, in one plain line, or `nothing`;
- `## Tests and decisions`: the words of each new or changed test with its failures, its step, and each decision line. A new test or
  line carries no number: numbers are given when it is taken in, as other changes may land first.

**A means that needs a measurement.** Usually none waits: the riskiest piece becomes the small first step, at real size, which the
rest builds on. Only where the means cannot be chosen without the figure, a task ticket (skills/vid-tickets/TASK.md), its done-when
line naming the figure, and `settle <k> task <key> "<words>"`. A test that cannot run at the promised size in its step is placed
whole in a later step, or owed to staging or production; only parts of one are carried (`sh checks/plan.sh later`).

**The page and the question** (`ask`). Write `.vid/pages/DESIGN-<step>-<k>.md`: "For the owner", what still stands against it and
the tests and decisions in product words, then the rest under `::: fold The whole design` and `:::`. Draw it with
`sh checks/page.sh .vid/pages/DESIGN-<step>-<k>.md`. The message gives the page and holds "For the owner" and what still stands,
whole. Then
`sh checks/queue.sh ask own "<question>" --gates "<the mark's tests>"`, and at once
`settle <k> question own:<id> "<words>"`. The question:

> How should we do this: <the step's name>? <one sentence: the means>. Yes takes it into the spec, with <t> tests and <d> decisions. Or say what you want otherwise, or "build it without".

Where a ticket was stopped for it in GitHub manual, it ends: "Yes also tells the team to go on with ticket #<n>, once the change is in it."

**Whatever a design needs from the owner** is asked by `queue.sh ask own`, at once, and the mark settled `question own:<id>` in the
same breath: the design itself, a product choice, which of two things they mean. The round is silent while they think, and the
answer comes back here.

**Without a mark** (no plan yet, or none wanted: the owner's words on what is to be worked out, or another skill's with the promise
named): the same maker, check and repair, in one go, those words in place of the mark's line; the file is `proposals/<name>.md`.
Before there is a test inventory its tests stay sentences. Its page is shown, no question is asked, and it ends there: taking the
file in is the vid-incorporate skill's, at the owner's word. Before init's spec commit the file is left uncommitted, as that
skill's §0 says.

## The answer

It is the owner's alone; ViD never says yes to a design by itself, nor does a stand-in.

- **With a `spec-writer:` line in `.vid/tw/settings`,** taking a design in, the two **Yes** and **I have one** below, is a request, verb `incorporate`, item and key `own:<id>`, its record committed first:
  `${CLAUDE_PLUGIN_ROOT}/skills/vid-answer/ASKING.md` in place of the vid-incorporate skill. The draft it ends in is landed and settled as below.
- **Yes:** the vid-incorporate skill on the proposal, its draft made with `--for own:<id>`, then the landing on that same yes:
  `sh checks/queue.sh answer draft:<n> yes "<their words>"`, in the
  background as the vid-answer skill's step 3 says. The draft is never asked. Only once it has landed:
  `settle <k> door <n> "shown by <rows> — <words>"`, with the numbers the landed tests have. Until then the answer stays due, so a
  landing cut off, paused or stale is taken up again by the next step. A draft for that question already made
  (`own:<id>` in `.vid/decide/drafts/<n>/for`, neither declined nor replaced) is used, not made again: landed, only the settlement
  is left. A stale one is drafted again with `--replaces <n>` and landed on the same yes, its tests and decisions unchanged. One
  refused for good is declined (`sh checks/queue.sh answer draft:<n> no "<the reason>"`), the reason said, the proposal corrected,
  its `taken:` line naming the answer, then `check` and `ask` anew. Where the vid-incorporate skill made no draft, its reviews having
  changed a test or a decision, the same skill's §5 says what is asked.
- **Build it without,** given to the question or in any message: `settle <k> none "<their words>"`. Given while the question waits,
  it is first recorded as the question's answer. A draft of the design still waiting is declined first,
  `sh checks/queue.sh answer draft:<n> no "<their words>"`: left open, it would hold up every other technical decision.
- **I have one:** the vid-incorporate skill takes their record in as any owner's record, with that skill's own questions; once its
  draft is made, `settle <k> door <n> "shown by <rows> — <words>"`. Say which of the maker's seven points the record leaves open;
  ask no design of them.
- **No, with what they want otherwise:** `write` again with their words, then `check` and `ask`.
- **No, and nothing else:** ask which of the two they mean: another way, or build it without.
- **To a product choice** the design met: `write` again with their words.

When a settlement leaves a held step `ready` in GitHub auto, `sh checks/round.sh next` runs at once, as after a readiness
settlement: with no ticket open, nothing else would send it out.
