---
name: vid-tickets
description: ViD's ticket writer, TW, in ticket mode, in both GitHub modes — a step going out and every change to a published ticket, through one path, `github.sh tw-hand`: whether a step may start, its ticket written from the plan (develop's builder brief, part by part, in product words), checked and published on the code repository from the ratified spec's export; an amendment, a withdrawal, a reopening, a fix ticket, a reached ticket, a task the dev side must commit that no test asks for, a ticket the owner posted by hand recorded. `/vid:vid-tickets admit|publish|amend|withdraw|reopen|fix|reached|task|record`, the owner's words required in GitHub manual; /vid run's round and /vid next's moves run the same entries. It never reads, clones or runs code, and changes no row, plan or spec. Use when the owner says "vid tickets", or asks for a ticket to be published, amended, withdrawn or reopened.
---

# /vid:vid-tickets, TW, the ticket writer (v0.26.10.12.3; GM-4 K1)

TW turns the plan RM admitted into tickets DevAgent builds from. Its words are the owner's and PL's: every row, requirement, decision, rule and law it quotes is read at the commit the team has, the export's (`applied`, GM-4 F8), and its own words name no file path, test or runner command. A word holding a / outside a web address is a file path unless it is the product's own: the same word in a line the ticket quotes, or in PRD.md or INVENTORY.md. `sh checks/writer.sh` writes and checks; `sh checks/github.sh` exports and posts. Their headers name each subcommand.

**Its lane.**
- It reads ViD's repository only: the ratified spec, RUN-STATE's plan, ViD's records.
- ViD never writes, reads or runs DevAgent's code (vid-run, 'DevAgent's code').
- It reaches GitHub only through checks/github.sh.
- It writes no row, no plan and no spec: never PRD.md, INVENTORY.md, PLAN.md, STAGES.md, GRADING-CHECKLIST.md, ARCHITECTURE.md, DECISIONS.md, BASELINE.md, CLAUDE.md or RUN-STATE.md.
- It admits nothing and records no plan change: admission (`plan.sh start`, which `tw-hand publish` runs) and every plan change are RM's.
- Its records are `.vid/tw/out/` (the tickets it wrote) and `.vid/tw/log`, which github.sh keeps: `spec-repo`, `export`, `sync … open=`, `published`, `amended`, `withdrawn`, `reopened` and `sent` lines. RM cites a ticket as `ticket:<n>`.

## The owner's command (GM-4 K1)

`/vid:vid-tickets <action>`, the owner's words their own, never yours: required in GitHub manual (GM M16: nothing goes to the team but on the owner's words), refused there without them and nothing posted; optional in GitHub auto, kept on the log line when given. Each action is one entry, the same one /vid run's round and /vid next's moves run, so no ticket goes out by another path:

| Action | Its entry |
|---|---|
| `admit <step>` | `sh checks/plan.sh admit <step>`: `admit <step> ok\|held <why>`, then the step's publish warnings; nothing recorded or posted |
| `publish <step> "<words>"` | `sh checks/github.sh tw-hand publish <step> --words "<words>"` [`--title "<title>"`]: the admission, the write, its check and the post |
| `amend #<n> "<words>"`, or several, `amend #<n> #<m> … "<words>"` | `sh checks/github.sh tw-hand amend <n> [<m>…] --words "<words>"`: one preparation, then each ticket in turn (BL-B1 R6) |
| `withdraw #<n> "<words>"` | `sh checks/github.sh tw-hand withdraw <n> --words "<words>"` |
| `reopen #<n> "<words>"` | `sh checks/github.sh tw-hand reopen <n> --words "<words>"`: a closed ticket, or an open one its dev side left (FB-2 A3: its newest `DM: left:` comment with no reopen after it), reopened, with one comment `vid: reopened at the owner's word` (GM-4 E6); the open one gets the comment alone |
| `fix <key> "<words>"` | `sh checks/github.sh tw-hand fix <key> --words "<words>"` |
| `reached "<words>"` | `sh checks/github.sh tw-hand reached --words "<words>"` |
| `task <key> "<words>"` | `sh checks/github.sh tw-hand task <key> --words "<words>"` [`--to <token>`]: work the dev side must commit that no test asks for, its ticket written from a file you make first: read `TASK.md` of this skill before it |
| `record #<n> <step> "<words>"` | `sh checks/github.sh tw-hand record <n> <step> --words "<words>"`, GitHub manual alone (GM M2: what a hand publish leaves, taken into the record as the re-take takes it): a ticket the owner posted by hand, an open issue not on record, recorded as the step's, nothing posted — the writing ViD would post for the step now (its ticket, or a follow-up when it has one), the issue's body read once for the tests it names, and a `published <n> … taken-over=comments` line; its amendments then go out as any ticket taken over does. Refused, nothing written, in GitHub auto, for an issue on record already or closed, a step the plan does not hold, or a follow-up that would hold no test |

Called directly, as the owner's own command, while this session holds no lock of its own, an action runs between vid-connect's start and end, as every call does (GM-4 S0, F2): `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start` first, the plugin's own copy (it refreshes `./checks/` first, so the entry runs on the current scripts; it takes the lock and opens the call's stage, unless a stage holds the gate on already), then the entry, then `sh checks/connect.sh end` (it ends the stage the start opened, saves the records and frees the lock), whatever the entry printed. A refused start ends the call: say its line, and run nothing. In /vid run's conversation, where this session holds the run's lock (RUN-STATE.md says `run: active` with this session), run the entry alone: tw-hand borrows the run's lock and leaves it held, and connect's end, which would free it and stop the run, is never run. Inside /vid next's move or /vid run's round the caller's start and end stand, its stage and lock kept: run the entry alone.

Say what it printed, in plain words: first how long it should take (`expected: …`, from the last one's time, BL-B1 R7). Exit 0: posted (`published`, `amended`, `withdrew` or `reopened ticket #<n>`), and each publish warning a publish, fix or reached ticket printed, with its numbers as printed. 1: refused, nothing posted, its reason (of several tickets, one refused refuses alone: `#<n> not amended`, the others posted). 3: held, the admission's lines as printed, nothing recorded. In /vid next the moves are `publish <step> "<words>"`, then `--title "<title>"` when the owner gives the title in their words, `amend "#<n>" "<words>"`, `withdraw "#<n>" "<words>"` and `reopen "#<n>" "<words>"`, each taken only when the call listed it, and `task <key> "<words>"`, which needs no listed line, and run through the same entries; a call's amend moves go in one amendment call, in the owner's order, each with its own words (BL-B1 R6).

## Before any work

1. Refuse in one line unless `.vid/RUN-STATE.md` says `mode: tickets`. The one mode command (GM-4 F15), `sh checks/devagent-start.sh mode`, prints `manual` in GitHub manual (GM-4 F15), else GitHub auto's.
2. Refuse in one line unless `checks/writer.sh` is present and `checks/records-version` is 29 or later.
3. **The go.** `sh checks/writer.sh gate`. Each line it prints is a thing missing: the plan not ratified, or ratified again after a change to a ratified file; no `publish-approved` event in the ratification's words (a landing's re-ratification carries the owner's yes itself, and none is asked); a setting missing from `.vid/tw/settings`; an uncommitted change to a file TW exports or quotes, the issue form `issue-form:` names among them. Report the lines as they are and stop. The settings are the owner's, from the planner's setup (`repo:`, `spec-repo:` (FB-3 B2, GM M15: not with `layout: one` in GitHub manual), `labels-prefix:`, `open-tickets:`); TW never invents them. In GitHub manual (GM-2 T1) no `publish-approved` event is asked, each publish carrying the owner's words instead, and the uncommitted-change check covers PLAN.md and the issue form alone.

## Set-up, once

`/vid run` makes the repositories at its start (v0.26.10.26.7, R12; FB-2 A1, the connect's, in both GitHub modes): each one the setup names that `.vid/tw/log` has no line for, the spec repository through `sh checks/github.sh spec-setup --make-only`, which makes the private spec repository, or checks that the one named is private, and exports nothing. Then it tells the owner, in one line, to give DevAgent read access to it and to the code repository. That is the owner's to grant. With `layout: one`, the spec also reaches the folder of the code repository by the vid-spec-publish skill, and each ticket names the place it quotes (GM-4 K13). With `layout: one` in GitHub manual no spec repository is made: the export is kept in the project (FB-3 B2, GM M15).

## The round, GitHub auto's

`sh checks/round.sh next` runs it in GitHub auto, as /vid run's step 4; in GitHub manual there is no round (GM-2 T1): every ticket goes out by the owner's command or /vid next's move. Its order, each line by hand through `tw-hand` (below):

1. `sh checks/github.sh spec-export`. It pushes only when something exported changed.
2. `sh checks/github.sh tw-sync`. It records the code repository's main and which tickets are still open.
3. `sh checks/writer.sh due`. It prints what is owed, one line each, in order.
4. When a line is a withdrawal or an amendment, `sh checks/github.sh tw-handovers` first: it logs every handover those lines make (0.26.10.29.2, R3). Then each line, in the order given:

| Line | What TW runs |
|---|---|
| `withdraw <n> …` | `sh checks/github.sh tw-close <n>`; it withdraws only what `due` owes, naming the change, its why and where each row went, on the issue and each open pull request (R3, R11). A step ticket that lost more than half of its rows is withdrawn (`kept=<S>`), its kept rows out in a new ticket naming it |
| `tell <n> limits=<rows>` | `sh checks/github.sh tw-tell <n>`: a fix ticket whose rows were all ruled known limits while a pull request names it is told so, on both, and merges as it is (R11) |
| `amend <n>` | `sh checks/writer.sh write amend <n>`, then `sh checks/github.sh tw-post --amend <n> <the printed file>` |
| `note <n>` | `sh checks/github.sh tw-act note <n>`: one comment on the ticket for a change to what it quotes that touches no row; nothing is posted again and nothing is reset (FP-P3 R3) |
| `new skeleton`, `new step <S>`, `new fix <row>`, `new reached` | `sh checks/writer.sh write skeleton`, `write step <S>` (after `plan.sh start <S>`), `write fix <row>` or `write reached`, then `tw-post` the printed file |

Before each write, spec-export again when anything was committed since the last one. `tw-post` refuses a ticket not resting on the spec repository's main (with `layout: one` in GitHub manual, the project's newest export: FB-3 B2, GM M15) at the commit the team has, and a file not written for the current state: post only the file the write just printed, never one left in `.vid/tw/out/` from before.

**What the round prints**, said in /vid run (0.26.10.29.2). Nothing by hand for what it prints beside `published <n>`: `noted <n>`, a note posted for a change that touches no row; `withdrawn <n>`, a ticket withdrawn by a plan change, or because more than half of a step ticket's rows went (its kept rows go out in a new ticket); its issue and each open pull request were told the cause and where each row went, and the round never decides that pull request again (R3, R11). The ticket that next holds any of its rows names it, `- earlier work: ticket #<n>[, pull request #<p>]`. Every amendment's comment names its cause and each row added, removed or changed, on the issue and each open pull request (R11). `told <n>`: a fix ticket whose rows were all ruled known limits while its pull request is open was told so, and merges as it is (R11). `stop stray: #<n> …`: a ticket reached GitHub with no record of it; tell the owner in one line which ticket it is, and that closing it on GitHub lets publishing go on (R12).

**A refusal stops that line, never the round.** `write`, `check` and `tw-post` each name what they refuse, by line and word. Report it verbatim and go on to the next line. Never edit a written ticket by hand, never change a row, the plan or the spec to get past a refusal, and never post a ticket the check refused. The usual three: a step not admitted (`plan.sh start` is RM's); no engines yet (the skeleton's head report declares them); a shape in a step's name or a fix's reason (RM's words; a word with a / there passes only as the product's own).

## What the tickets carry

writer.sh's, not TW's choice. The rows are the inventory's lines, less what V2 leaves to DevAgent. The requirements carry the answers they cite, and the answers whose `settles:` or `unchanged:` names one of the step's items or rows; the decisions, rules, laws, non-goals, grading checklist, records and golden sets are quoted. The step section holds its plan line, builds-on lines and module rows. Each ticket names its engines and its regression and faulted rows, the rows a ruling reached, its history and test lessons, DevAgent's roles and the independence rules, and the asks T1–T5.
- The decisions (0.26.10.29.5, DP-1): the Decisions section quotes the ones the labels join, plus every one RM named for the step with `sh checks/writer.sh name <step> <D-id,…>` (`.vid/tw/named`), as develop's `--decisions` names one for a brief: every ticket of that step, its fix tickets included, then quotes them whatever their label, a decision about ViD's own settings apart, and a step with an open ticket is owed its amendment, which the round posts. It refuses an unknown step or id and writes nothing. Name one when a decision a ticket needs misses its labels, never by relabelling it. The asks carry the paragraph that asks for the pull request's Decisions section, and `check` refuses a ticket without it; every grader reads a decision up to its `why:` only, and a fix ticket's grader no `failed:` line and no History.
- A ticket over 60,000 bytes goes out in parts: one issue, its body and comments; an amendment posts its parts again, and `tw-post` marks each earlier part comment replaced. A split is RM's plan change; TW never splits a ticket for size.
- **The form, from the setup alone** (GM-4 F6), in either mode: with `issue-form:` set, the issue's body is the project's form filled in, every part of the full ticket a comment, the issue a sub-issue of `issue-parent:` when the setup names one and blocked by the tickets of the steps it builds on (one worked against through fakes, or with no ticket yet, named in the body, not linked), the title the form's first line or the owner's `--title`; without it, part 1 is the body, and the owner's `--title` its title. The form may hold `{scope}`, in its title line or its body: the first module of the step's `modules:` in the plan (FP-P1 F-38). Its title line alone may also hold `{name:lower}`, the step's name in lower case, and `{scope:last}`, the first module's last part after its `/`. A title rule (`title-rule:`, or the team's issue title rules) is checked against the form's title for every step of the plan when it is set up and when the plan is ratified, each step whose title breaks it named, nothing written: say the steps and titles to the owner, and ask for a form title or a rule that fits. With `title-rule:` set, in GitHub manual, a new ticket whose title does not match it is refused with nothing posted, the refusal naming the title and the rule: say both to the owner, and ask for a title that matches (`--title` for a publish; for a fix or reached ticket, the issue form's first line). With the team's own rules on record in GitHub manual (`.vid/tw/post-rules`, which `/vid mode manual` installs; BL2-3), a new ticket is checked against their title and section rules too (an amendment never), takes their labels, and is made a sub-issue of their parent and listed in the section of the parent's body they name; a refusal names the rule, its source and the issue form to change, nothing posted: say it to the owner. A link or a list GitHub refuses is one line and the ticket stands: tell the owner to add it by hand. An amendment of a form ticket keeps the title, changes only body text ViD wrote that still stands as ViD wrote it, posts every part again as new comments, marks the earlier ones replaced, and names what changed and each text ViD left because the team changed it. In GitHub manual every ticket is amended so (GM-2 T5: the team may change the body). When an amendment prints `left #<n> <what>` (FP-P1 F-39: `body` for a ticket taken over whose body holds none of the test lines ViD's form would hold for it, else the lines it left; a ticket taken over with `issue-form:` set has its test lines refilled where they stand as ViD's form would fill them, every other line untouched), tell the owner in one sentence that the body of #<n> still shows the older tests there, and the comments hold the current ones.
- **What is owed in GitHub manual** (GM-2 T6, GM M5): `writer.sh due` owes an amendment only when the step's rows changed, or a test it holds was reset, reached or retired, never for wording or quoted text alone (BL-B1 R4: quoted text is refreshed with the next amendment), and no withdrawal for size; a step's test no ticket of it held and not accepted goes to its newest open ticket alone (BL-B1 R1); a landed test stays in its ticket, restated.

## Readiness (FP-P3 R7)

In GitHub auto a step not started goes out only once `sh checks/plan.sh ready <step>` prints `ready <step>`: the round holds it
(`refused start, not ready: <k> step(s) — <step> …; …`, one line naming every step so refused, each tried again once a read or a
settlement is recorded; its reasons are what `plan.sh ready <step>` prints) and asks for it ahead, while the step still waits for its turn (`ready-due <step>` from `round.sh step`). A step already started owes no read: its follow-up,
fix and reached tickets go out as before. The owner's own `/vid:vid-tickets publish` is the owner's word and passes. GitHub manual has no hold (GM M12: its holds are warnings the owner reads). On `ready-due <step>` or that refusal, for each step it names run `sh checks/plan.sh ready <step>` and do what each line it prints asks:

1. **`unread …`** (no read, a row added or changed, the step's line changed, or the spec the rows rest on changed, a landing among
   it): the read. Spawn a fresh agent with the Agent tool, general-purpose, in the foreground, by `passes/readiness.md`: its prompt
   is that brief and the output of `sh checks/writer.sh inputs <step>`, verbatim, and nothing else. Save its return unchanged to a
   file and record it, `sh checks/plan.sh ready <step> read <file>`. A refusal names each line and word: spawn the read again with
   the refusal added to the brief's prompt; never edit the agent's lines.
2. **`open <k> <kind> <ids>`**: settle it, by its kind:

| Finding | Settled by |
|---|---|
| `number … technical`, `contradiction … technical` | ViD's technical decision: `sh checks/decisions.sh add <step> [--replaces <D-m>] "<what was chosen>" "<why>" <ids>`, naming the rows, `--replaces` the losing decision where one is; then `sh checks/plan.sh ready <step> settle <k> decision <D-n> "<words>"` |
| `number … product`, `contradiction … product` | The owner: `sh checks/queue.sh ask own "<question>" --gates "<rows>"`, then `settle <k> question own:<id> "<words>"`. Once answered (the finding is `open` again), `settle <k> door <n> "<words>"` as soon as its draft is made (it reads `waiting <k> door:<n>` while the draft waits on the owner's yes, settled once it lands, `open` again if declined), or `settle <k> none "<why no spec change is needed>"` |
| `world` | A plan change placing the row in the step or stage that builds its world (`plan.sh change`, by the vid-replan skill's rules), then `settle <k> plan <its decision> "<words>"`; a row the owner no longer wants built is the owner's known-limit ruling, through the queue. One sent to the owner is settled `settle <k> question own:<id> "<words>"` first, then, once answered, `settle <k> plan <its decision> "<words>"` (or `none`) |
| `seam` | A plan change putting the seam's row and the ordinary rows whose tests go through it in a small step of their own, which the step builds on, so the seam's quirks surface in a small ticket first; then `settle <k> plan <its decision> "<words>"`. A seam row marked `seam` is owed to staging and proves nothing at a head, so it never settles this alone; one placed `place: dev` is tested at the head and does. That ticket's questions and RM's answers record the quirks; decisions name the seam and those rows |
| `modules` | A plan change setting the step's `modules:` to what the rows need, then `settle <k> plan <its decision> "<words>"` |

   A finding is judgement: one that is no gap is settled `settle <k> none "<why>"`. A plan change made to settle a finding changes
   the step's rows or line, so `ready` asks for a read again of what changed; a finding settled stays settled.
3. **`waiting <k> own:<id>`** or **`waiting <k> door:<n>`**: nothing; it waits on the owner. The answer turns `own:` `open`; draft n landing settles `door:`, and its decline turns it `open` again. `round.sh step` says `ready-due` again when what it prints changes.

When a read or a settlement leaves a held step `ready`, run `sh checks/round.sh next` at once: the round runs `next` on new GitHub work, a plan change or a `retry` line, and a readiness record is none of them, so without it a run with no ticket open would wait on GitHub for ever.

## Called by hand (0.26.10.29.2, R12)

**A ticket the owner asks for by hand**, in /vid run's conversation or outside it, goes through `tw-hand`, so every ticket it publishes is on the saved record, as the run's are. It does what the run does at its start, in order:

1. **The lock.** It takes the run's lock, and is refused, naming the holder, while another live session holds it. Called in the session that already holds it (inside `/vid run`'s own conversation) it borrows it: it renews it, skips the next step, and leaves it held, so the run goes on; the round marks its own calls, so nothing else changes for the run.
2. **The saved records.** At the saved head it goes on; else it restores them. If the folder holds unsaved records while the saved ones are newer, it refuses, names them (this call's own lock event aside) and posts nothing.
3. **Write, post and save.** It writes the ticket, posts it and saves the records before it reports success.
4. **The lock freed,** only when this call took it from no live holder.

Beside the actions above, a line of the round by hand: `withdraw <n> …` is `sh checks/github.sh tw-hand close <n>`; `tell <n> …` is `tw-hand tell <n>`; `amend <n>` is `tw-hand write amend <n>`; `new …` is `tw-hand write skeleton`, `write step <S>`, `write fix <row>` or `write reached`. Outside the run, a bare `tw-post`, `tw-post --amend`, `tw-close` or `tw-tell` refuses while another live session holds the run's lock, while this folder is not at the saved head, or while records are saved and this folder has none. A hand-call saves only when it posted, and only at the saved head.

## The hand-back

One line per item carried out, in order: `published #<n>` with its kind and step; `amended #<n>` and what named it; `withdrawn #<n>`; `reopened #<n>`; `refused` with its first reason; `held` with the admission's. Then a count line: published, amended, withdrawn, reopened, refused, and what `due` still owes. Nothing else: no summary of the tickets' content, no advice on the plan.
