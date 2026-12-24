---
name: vid-answer
description: Every answer of the owner's in ticket mode, in both GitHub modes, through one entry, `checks/queue.sh answer`, with the owner's words — a held row, the team's product questions, a ticket's or a stage's findings, a close that could not finish, a stand-in, a duty not done, a draft of the door, a trigger or a move a call raised, the compaction question; and the backlog, the owner's one list in their order, `/vid:vid-answer backlog`. `/vid:vid-answer <Q<n> or #<n>:<k>> <answer> "<words>"`; /vid run and /vid next call it for the same. Use when the owner answers a question ViD asked, rules a held row or a finding, says yes or no to a draft, or asks what waits on them or for the backlog.
---

# /vid:vid-answer

The answer's order and how its lines are said, nothing more: what each answer takes, what it records and posts, and every
refusal are `checks/queue.sh`'s (its header says each). Every answer goes through `sh checks/queue.sh answer`, from every caller
and in every mode (GM-4 K6); no other path records one.

## The owner's command

`/vid:vid-answer <Q<n> or #<n>:<k>> <answer> "<words>"`, the owner's words their own, never yours.

1. **The lock.** Inside /vid run's own conversation (this session holds the run's lock): run the read and the entry alone (2 and 3), and the lock stays
   held, so the run goes on. Anywhere else: the vid-connect skill's start first, and its end after, however the call ends. While
   another session holds the lock, the start says so, and nothing is answered.
2. **The read.** The vid-read skill's one read, `sh checks/round.sh read`, under the lock step 1 holds, before the answer, in every
   case: the answer then checks the question as it was listed against GitHub's words now (GM M16), and an answer to words that
   changed is shown again, nothing posted.
3. **The answer.** `sh checks/queue.sh answer <Q<n>|<n>:<k>> <answer> "<their words>"`, one argument each, quoted. Say what it
   printed in plain words: what was recorded, what was posted, or what was refused and why. A refusal records nothing.
   **An answer that lands a draft** (the `yes` of a draft's `Q<n>` line, which runs `sh checks/land.sh <n>`, or of a question on the architecture, which lands its own draft, or of a change somebody handed in, alone or among a
   call's moves) can take longer than one command may run (a landing took about eleven minutes in a run on Windows, and the
   tool allows ten): start it with `run_in_background: true`, under no `timeout` of your own, and wait until its task ends
   (its notice) before anything else touches the spec files or ViD's records: under /vid run no round step, `round.sh` or
   save runs meanwhile; never stop it, by a limit or by hand. Then say its output as any answer's (FIX-BATCH-T2 OW-5). An answer
   task that ends with no `landed` line is followed, before anything else, by `sh checks/land.sh recover`, its line said as it
   prints it (FP-P2 OW-5: a landing stopped from outside is rolled back, or nothing is done when none is marked).
   In GitHub auto a `landed` line is followed, before anything else, by the vid-tech-design skill's look, for the steps not started
   with a new or changed test that holds a hard promise, or where `sh checks/plan.sh designs plan` prints an `owner:` line, as that skill's
   "When it looks" says; with neither, no look.
4. **A `door:` line.** The answer changes rows: the change goes through the door, the vid-fix skill's ticket-mode branch, run here
   on the words the line gives. It drafts and asks; it lands nothing. A `door:` line that names `/vid:vid-tech-design` goes to that
   skill instead, "The answer", and never to the vid-fix skill. With a `spec-writer:` line in `.vid/tw/settings` the door, by its first
   sentence, is `${CLAUDE_PLUGIN_ROOT}/skills/vid-answer/ASKING.md`: a request in place of the change, and what to do at each `ask-…` line.
5. **What waits.** After an answer, its one line: `sh checks/queue.sh sorted --line`. When the owner asks what waits, `sh checks/queue.sh list`: each
   open line, `Q<n>`, its key, the answers it takes and its words, in plain words, with the answers it takes as the script gives them; then
   `sh checks/queue.sh backlog`, and end with its `next:` line. How much was asked of them, by stage, and what was asked twice on the same row or
   item: the `questions to the owner` lines of `sh checks/queue.sh cost`.

## The backlog (FB-3 D1)

One list of everything open, kept with the records in both GitHub modes: `.vid/decide/queue/backlog`, which
`checks/queue.sh` alone writes. The panel beside the chat draws it as the vid-sort skill last sorted it (FB-5 A1). `/vid:vid-answer backlog`
says it where there is no panel, with no lock and no read: `sh checks/queue.sh backlog`, My to do, Waiting, Changed and The rest, numbered, each
to-do with the ids it covers, then its `next:` line, then, in GitHub manual, the plan and each team, all said as printed, in plain words.

- **What is in it.** Each `Q<n>` line, added and closed by the script at every sync; in GitHub manual each issue assigned to the
  owner; and what comes up as you work, which no script sees (a person waited for, a push, a decision owed), added by you at once:
  `sh checks/queue.sh backlog add "<words>" [--who <who>] [--next "<next action>"] [--note "<note>"]`, a `B<n>`.
- **What you work on** is the `next:` line, the first of My to do (with no sort yet, the top open item, neither waiting nor aside). A new
  thing lands at the end, not sorted yet, and interrupts nothing: never ask it on its own, and never put it above a line the owner placed.
- **As the work goes** you keep it true: `sh checks/queue.sh backlog set <id> --state doing` (one item at most), `waiting` with
  `--note` saying on whom and since when, `--next`, `--who`, and `--state done` for a `B<n>`. A `Q<n>` closes by its answer alone.
- **Order, and what is set aside,** are the owner's, changed only on the owner's say: `backlog set <id> --place top|after <id>`, which moves
  its line in the sort too and keeps it there until it closes, and `--state aside`, which takes it out of My to do at once.
- **An answer pressed in the panel** comes as the owner's words, `<number> · <title>: <answer> (<ids>)`: answer by the ids, never by the number alone;
  "Put it off" is `--state aside` on each.
- It posts nothing and records no answer. Every answer ends with the `next:` line.

## The owner's queue (v0.26.10.25.3)

Whatever waits on the owner is a `Q<n>` line in RUN-STATE, written by `round.sh step` in GitHub auto and by /vid next's call in
GitHub manual: a held row, a question only the owner can answer, a ticket's findings, a close that could not finish, a draft,
and in GitHub manual each trigger and move the call raised. Every answer goes through `sh checks/queue.sh answer Q<n> …`, with the
owner's words, and is acted on at once:

- a held row: `a` accept, `b <N>` more rounds, `c` a known limit, `d` amend, `e` a follow-up (the row a known limit of its ticket, and a `door:` line for a new row of the same promise in the row's own step). Its line gives its severity, `medium` for a product failure and `low` for a weak test or missing evidence. The recommendation's rule: tests passing with only the evidence missing, (a); a weak test whose break the corrected test still misses, (c); a product failure or a row passing at its head, (b) with 1 more round, or (d) where your reading finds the criterion at fault; a row held by its step's stop (`held — the step stopped`), the stop's analysis's (the vid-accept-step skill's `stopped` line). Amend and a follow-up print a `door:` line: the change goes through `/vid fix`'s door (above). A task's line (`TASK-…`) has no follow-up, and its `d` prints a `task:` line instead: change the task's file in the owner's words and amend its ticket, as the line says, at once; that amendment clears it (the vid-tickets skill, `TASK.md`);
- a question: the owner's words, posted as the `RM:` answer, or `there "<words>"` when the owner answered it on GitHub;
- ViD's own question (FB-1 B2, `own:<id>`, "ViD's question: …"): the owner's words, posted nowhere; it prints a `door:` line, and the draft is made with that answer through the door.
  The question of a technical design is the owner's, or their delegate's, never `--by RM` or `--by stand-in`, and its `door:` line names `/vid:vid-tech-design` (step 4);
- findings: `<finding> fix|row|known|no`, one by one; `known` reaches every later ticket, and `fix` and `row` print a `door:` line: SP drafts the new row the finding needs, whose ticket's red shows the defect. Before recommending `row` or `fix`, read the finding against the effective text (`sh checks/prd.sh --effective PRD.md`) and the owner's answers: one resting on a replaced text, or against an answer, is recommended `no`, naming the amendment or the answer (FP-P4 §13);
- a close: a red chunk `limit` (its fix ticket is written already); a lost chunk, a row red again after its fix (`again` is another fix ticket) or a fix loop that did not shrink `again` or `limit`; a staging deploy, the rehearsal, a production deploy, the rest chunk or S1 lost `again`; a walk `again`, or `close without the walk` where its line offers it;
- a draft (v0.26.10.25.5): `yes "<their words>"` lands it, `no` declines it;
- a change to the spec somebody handed in (`change:<n>`): `yes "<their words>"` takes it in, `no "<their words>"` sends its writer those words and closes it.
  The owner's, or their delegate's, never `--by RM` or `--by stand-in`: "A change somebody handed in", below;
- a watch finding (ENGINEERS-WATCH EW-4.5, `watch:<n>`, an engineer's finding on a watch issue), by its kind: a defect `fix`, `row`,
  `known` or `no`; a gap or a rule `row`, `known` or `no`; a decision `incorporate "<what to take>"` (ViD keeps the owner's copy of the
  proposal and prints `door: /vid:vid-incorporate <its path>`), `keep "<why>"` or `no`; a question, the owner's answer, posted back; any
  of them `later <a stage not yet closed>`; evidence takes none (it shows on the item its `about:` names and closes with it). `fix` and
  `row` print a `door:` line drafted `--for watch:<n>`. ViD posts at most three RM: comments on the issue, in its own words: at the
  ruling, at the landing, at the close. A finding saying `hold: asked for stage <N>` (the round's `watch-hold <n> <N>`) holds nothing
  until the owner says so: then `sh checks/queue.sh ask own "<the finding>" --gates "<the stage's rows>" --for watch:<n>` replaces the
  item, and its answer is posted on the issue;
- an architecture question (ENGINEERS-WATCH DR-8, `Question: architecture —`): the owner's alone (never `--by RM` or `--by stand-in`);
  the team lead's ruling, when there is one, shows as ViD's recommendation; in GitHub auto `there` only once its comment is gone. The
  answer prints a `door:` line: the draft changes ARCHITECTURE.md and DECISIONS.md both;
- a disputed criterion (`Question: criterion — …`, or a grade's line that disputes one): the owner's alone, never `--by RM`, `--by stand-in` or `--by delegate`, and never a default. `sync` prints it
  `dispute <n> <k> — <its line>` till you have read it (below). `loosen "<their words>"`: the criterion takes your new words; `stands "<their words>"`: it stays, and the product is changed, or, where the item says so, the
  other item gives way. Say it in product words: what the criterion says now, what it would say, your recommendation, the example. A `door:` line is one draft of exactly those words, `--for question:<n>:<k>`, landed on that same yes
  with no second question: `sh checks/queue.sh answer draft:<d> --by RM yes "question:<n>:<k>"`. Refused, since it changes more or its review found something, it is asked: tell the owner, as of any draft. Until the words are in the
  ticket (GitHub manual: applied) the row reads `question open`, uncounted;
- a decision of the team's that changes the architecture (ADR-1b, `own:<id>`, its answers `yes|no|leave "<words>"`): the owner's, or their
  delegate's, never `--by RM` or `--by stand-in`. `yes`: the document says so from now on, landed in the same call; `no`: the team puts the
  product back; `leave`: built, and left out of the document. The answer is to the words the owner was last told, so give their form,
  `--form <n>`, as the list gives it; one to older words is refused and recorded nowhere: show the question as it stands, and ask again. Words
  that correct its text are no answer: they are its next form (the vid-fix skill). A yes that waits (another draft, a fresh proposal, a
  pause) keeps and lands after; one whose words no longer fit, and a no's two steps, are the vid-accept-step skill's lines;
- a problem no test shows (`unmet:<row>`): ViD confirmed it, the ticket made for it was accepted without a test of it too, and no third is made by itself.
  Say in product words what can go wrong unseen, with your recommendation. `test "<words>"`: one more ticket asks for it; `limit "<words>"`: a known limit, and
  where the row numbers that failure or case a `door:` line writes the limit for it alone. The row stays accepted; the stage waits;
- a trigger a call raised (GM-4 F4): `decline "<words>"`, and for a critical one `done "<words>"`; a move it raised: `done "<words>"`.

**An answer under the owner's delegation** (v0.26.10.28.8). When the owner has told you, in their own words, to answer in their place (every question, or one kind), each answer you give that way is `sh checks/queue.sh answer Q<n> --by delegate …`, never the bare form: the bare form records the owner's own answer, given in their own words. An answer the spec gives stays `--by RM`. Under delegation the owner's alone stays refused: the production yes, a question on a production okay, what production runs, and "close without the walk". The status's delegated answers list each one, so the owner can read them back: every answer not given by the owner, by RM, a delegate or a stand-in, held-row rulings included, read from the same records as the stage summary's facts and the completion report's section 8 (0.26.10.29.5, DP-1 R4).

**Before your default stands, one question.** Of every answer you give a builder, a test author or the team by yourself, ask: *what does this leave out, and which text on the same subject says otherwise?* Read that text. The answer then names the text it rests on, or says `new choice`, when the spec holds none. `sh checks/queue.sh answer <n>:<k> --by RM` (or `--by delegate`) with neither is refused, and nothing is posted.

**A clear high or medium finding** of a ticket or a stage is yours to rule, with no question, once you have read it. All three must hold, each read, none assumed: it breaks a requirement or a rule of the spec as it stands (`sh checks/prd.sh --effective PRD.md`), named by its id; no row of INVENTORY.md covers it, built or planned; no answer of the owner is against it. Then:

- **The ruling:** `sh checks/queue.sh answer Q<n> --by RM [<finding>] row "breaks <id>[ (<n>)]: <how> | no row: <the nearest row read, or none near> | no answer against"`.
- **The owner's:** one you are not sure of on any of the three, told with your recommendation; one with no rank, an unmatched case, a watch finding, one of a grade the owner asked for; and a stage's at any candidate after the first whose grade was read, told with its cost: working on it repeats the stage's end.
- **A `grade` line** is the owner's, but one that says `partial` or `facade` and that a finding of the same grade explains whole: `sh checks/queue.sh answer Q<n> --by RM same <the finding's key> "<why it is the same>"`.
- **The draft:** one for every finding cleared in the same pass, through the vid-fix skill's door, landed with `sh checks/queue.sh answer draft:<n> --by RM yes "<the ids it breaks>"` in place of the ask. So does one made `--for later:<row>:<parts>`, whose rows a deploy gate pays, with no ids after `yes`. Refused, it is asked by that same command: tell the owner, as of any draft. One whose row holds a limit nobody set is always the owner's.
- **In /vid run,** one line once it lands: `A new test for #<ticket>'s finding: <the finding, in product words>. It breaks <the requirement's name>, and nothing tested it.`

**A stage's low findings**, its tickets' and its own, are one item after its walk, `stage:<N>:<c>:lows`. Read its list, `.vid/decide/stage/<N>/<c>/lows` (number, key, words), and recommend the few you would work on: `sh checks/queue.sh recommend Q<n> "act 3,7" "<why>"`. Tell the owner those in product words, then the others as a numbered list, and where the work goes, as the item ends. Their answer is `sh checks/queue.sh answer Q<n> act <numbers|none> "<their words>"`; those not named are accepted. Its `door:` line is one draft for all those named, landed on their own answer with no second question: `sh checks/queue.sh answer draft:<n> --by RM yes "stage:<N>:<c>:lows"`; refused, it is asked.

## A change somebody handed in (SPEC-ON-GITHUB part 2)

A change to the spec, prepared by somebody else or on another machine, waits in the spec's home on GitHub. In both GitHub modes ViD checks it, asks the
owner, and takes it in only on their yes. It holds up nothing: not the tickets, not the team's decisions, not the round. With no home named none of these lines comes.

| Line | What you do |
|---|---|
| `change-due <n>` | Start `sh checks/change.sh check <n>`, a command of its own with `run_in_background: true`, under no `timeout`; one at a time, the others after it. In /vid run go on with the round at once: never wait for it, and act on what it printed when its notice comes. In /vid next wait until its task ends, before step 4, and say so in one line when it takes long. While it runs the change is not named; start no second one beside it. One that ends 1 failed itself, not the change: say why in one line; the next read names it again |
| `change-review <n> <folder>` | A fresh agent reviews the change in that folder against the spec as it is now, by the review the vid-fix skill's step 3 names, its answer saved to `<folder>/answer`, which ends the round's wait: `none`, or its findings. In /vid run it works beside the round; the line comes again till it is done, and one at work is not started again. Then, only while that folder is still there, `sh checks/change.sh reviewed <n> <folder>/answer <folder>`, the folder as the line gave it: a folder that is gone means the writer handed in another version, whose own check and review come, and this answer is thrown away. Findings go back to the writer, `none` makes it the owner's question |
| `asked <n>` | Its question is a `Q<n>` line at the round's next step, or among the call's lines: tell the owner in product words who wrote it, why, what it changes, and what others said of it. Never answer it yourself |
| `change-yes <n>` | It has its yes and is not in: what stopped it was not the change. Mend that first when it is yours. Then `sh checks/change.sh land <n>`, with no words of yours, since the yes on record is the one it lands on; run it and wait for it as step 3 says of a landing |
| `change-place <n> <ids>`, or `change-place <n> <ids or -> — <flags>` | GitHub auto: the plan is yours to mend first; the yes stands. New tests `<ids>`: write the plan block in a file, as `${CLAUDE_PLUGIN_ROOT}/skills/vid-plan/PLACING.md` says, and give it as `--plan <file>`. With `<flags>`, what the plan says wrong once the change is in: a step or a `needs` line that names a test the change took out, or a new one, is the block's. A `standing` or `class` flag of a line of PLAN.md is that file's, as when the product keeps its first data and `standing rehearsal` still says `none:`, or a line names a test that is gone: write the whole of PLAN.md as it should stand, in a file outside the tree, by the vid-plan skill's "The standing rows", and give it as `--plan-md <file>`; the tree's own PLAN.md stays as it is. Never ask the change's writer for either. Then `sh checks/change.sh land <n> [--plan <file>] [--plan-md <file>]`, both together when both are wanted, and each again at every try, as the row above. The same flag again after that: tell the owner, and go on with the rest |
| `change-back <n> — <why>` | Tell the owner in one line, always, as GitHub mails nobody about their own words: the change went back to its writer, and why |
| `change-in <n> <commit>` | Tell the owner in one line that it is in. In GitHub manual it is pending, as any change of the spec is, till it is applied. In GitHub auto go on as after a `landed` line (step 3) |
| `change-gone <n>` | Tell the owner in one line: its writer took it back, or somebody closed it |
| `change-other <n> <title>` | Tell the owner in one line: a pull request in the spec's home that is no change ViD can read. ViD leaves it alone |
| `changes unread — <why>` | Say it in one line. It stops nothing |

The owner's yes is to the question as they were shown it. When the change or what is said of it moved since, the answer is refused, nothing is recorded, and
`asked now: …` gives the question as it stands. It is put to them at the round's next step, or at the end of the call: show it then, and take their answer to it;
an answer they gave before that is never used again.

## In /vid run: the round's lines

| Line | What you do |
|---|---|
| `question <n> <k>` | Read comment `<k>` of issue or pull request `<n>`. If the spec answers it: `sh checks/queue.sh answer <n>:<k> --by RM "<the answer, with the text it rests on>"`, which posts it begun `RM:`, marks it delegated and takes the blocked label off when nothing else stands. If only the owner can say: `sh checks/queue.sh ask <n>:<k>`, which makes it a `Q<n>` line. Every other ticket goes on. One that changes the way a promise is kept on which other steps rest is also a mark: the vid-tech-design skill, "A mark by hand". One that asks whether work stopped for a technical design may go on is neither answered nor asked while a mark of its step is not settled (`sh checks/plan.sh designs`); then it is answered `--by RM`, as that skill says |
| `dispute <n> <k> — <its line>` | Read the comment whole; a `<k>` that begins `g` is a line of the ticket's grade. A proof is one of two: a text of the spec, quoted, by which the product is right and the criterion refuses it; or a fact, what it asks cannot be done with the real service, tool or machine, tried and shown. "Too strict", "too hard" and "nobody asked for this" are none. **No proof:** `sh checks/queue.sh sent-back <n>:<k> "<why>"`, which posts the why and closes it: the product is changed. **A proof:** read the criterion three ways: each number, limit, name and order in it has a source; its failure names the harm, not one way to prevent it; "every", "only", "never", "nothing" and "unchanged" hold against the other items. Then `sh checks/queue.sh ask <n>:<k> <file>`, the file's lines `recommend: loosen\|stands — <why>`, `example: <one, in product words>`, `new: <the row's whole line, the fewest words of its criterion loosened>` and, when the proof is another criterion or a requirement, `other: <that one's whole line, as it reads if it gives way instead>`. It is the owner's item then: tell them at once. The same line again is refused, sent back with the answer it had; a new proof is a new line |
| `note #<n> <k> <first line>` (FB-7 B7) | Read comment `<k>` whole, and say in one line what it says and what you did about it, or that it asks nothing of ViD; when it says an ask cannot be met or takes a claim back, act on that before anything more is asked there; when it begins `DM: waits on its user — `, tell the owner the question, and that #<n> waits until it is answered in the dev side's own conversation: ViD cannot answer it |
| `read before asking: Q<n>: …` | Read the finding first, at once: a clear high or medium one you rule (above); what stays the owner's you then say, whole, with your recommendation. A held row: its criterion first, as the vid-accept-step skill's `held <row>` line says |
| `finding <ticket> <severity> <words>` | A high one, or one whose words say the spec contradicts itself: tell the owner at once, unless it is yours to rule (above), and go on. The rest wait for the status at the step's close, but a ticket's whose stage has its candidate named are told at once: the stage's close waits for them. |
| `waiting-question OQ-<n> <rows> — <its words>` | Those tests go in no ticket until the owner answers this question of PRD.md. Put it to them at once: one draft by the vid-fix skill's door, the answer you propose as its own `A-` row, the carrier `RESOLVED`, the rows as they stand once answered, then its ask. The owner's one yes answers it; another answer is a new draft (`--replaces <n>`). After a no with no other answer draft nothing: the rows wait, and their stage with them |
| `answered-question OQ-<n> <rows> — <its answer>` | PRD.md holds the answer and those rows still say they wait, so they go in no ticket. Repair them at once: one draft by the vid-fix skill's door, each row as that answer settles it |
| `context-window Q<m>` (v0.26.10.26.7) | Ask the owner once, in plain words: may ViD set this project's compaction point to 300,000 tokens, so this session compacts before its context grows costly? And go on; their yes or no is `sh checks/queue.sh answer Q<m> yes\|no "<their words>"` |

**The compaction question** is a `Q<n>` line (v0.26.10.26.7, R13): unless `.claude/settings.json` sets `autoCompactWindow`, or a `context-window` event records the owner's answer, `queue.sh sync` makes it one and prints `context-window Q<m>` once. Ask it then, in plain words, as that line; the owner's answer is `sh checks/queue.sh answer Q<m> yes|no "<their words>"`, which writes the setting on a yes and the event either way. Never ask it outside the line. GitHub manual makes no compaction question (GM-4 K6): its calls are short, and `queue.sh` makes none there.

## In /vid next: the answer, decline, done and team-change moves

Every question is the owner's in GitHub manual (D6, the setting the switch writes): the call answers none from the spec. The
owner's answers, named in the call and passed to `next-move.sh call` as the vid-next skill's step 6 passes every move, each run
`queue.sh answer`:

- `answer "#<n>:<k>" "<words>"`, a team question by its place, or `answer "#<n>:<k>" there "<words>"` when the owner answered it
  on GitHub; `answer Q<n> <its answer> "<words>"` for any open `Q<n>` line, with the answer `queue.sh list` gives it (a draft's
  `yes`, landed by the door's landing, included); `answer change:<n> yes|no "<words>"` for a change somebody handed in;
- `decline <what> ["<subject>"] "<words>"`: each open line of a trigger of that what (and subject) the last call raised, declined.
- `done "<kind> <subject>" "<words>"`: a to-do of the list done in the owner's words, its `Q<n>` line answered `done`;
- `team-change "#<n>" <id> yes "<words>"`, or `no`: the team's change to a published ticket's test taken in or declined; a yes
  amends or withdraws each ticket it reaches through the vid-tickets skill's one path, `github.sh tw-hand` (GM-4 F5), all in one
  pass, a no is one comment on it. Named with its kind, `team-change "#<n>" <id> added|dropped yes|no "<words>"`, it is taken in
  the call whose read just found that change, though no earlier call showed it, when it is exactly as found (CALL-COST §7).

Each open `Q<n>` line, with the answers it takes, is `queue.sh list --short`'s, one line a kind (`queue.sh list` gives each on its own), for the
session: the owner's list is the panel's, sorted by the vid-sort skill. A `door:` line among the call's lines goes through the door, as above.
