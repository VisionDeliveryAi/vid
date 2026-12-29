---
name: vid-stage-close
description: The stage's end in ticket mode, in both GitHub modes — once every step of a stage is in and its candidate named, ViD asks the stage's full run and grade (in GitHub manual ViD makes the grade itself), starts and reads the walk of the staged product, writes the stage's summary in plain product words and closes the stage; with nothing left, it computes the completion report. Through `close.sh`, `walk.sh` and `end.sh`. `/vid:vid-stage-close <stage>` does whichever is next now, or says what is missing; `walk`, `read-walk` and `summary <stage>` do one alone; `drop <stage> "<words>"` calls off its full run at the owner's word; `end` computes the end. /vid run's round and /vid next's step 2 and moves run the same entries. Use when the owner says "vid stage-close", or asks for a stage's end now.
---

# /vid:vid-stage-close (GM-4 K4)

The order of a stage's end and how each line is said, nothing more: when a stage's run and grade are due, when its walk is due,
what closes a stage, what completes the run and every refusal are the scripts' (`checks/close.sh`, `checks/walk.sh`,
`checks/end.sh`; each header says them). The staging and production okays are the vid-deploy skill's; the owner's rulings on the
stage's findings, the vid-answer skill's.

## The owner's commands

- `/vid:vid-stage-close <stage>`: `sh checks/close.sh stage <N>` (GM-4 K4), the stage's end's one entry in both modes. It does
  whichever is next by the close's conditions: it asks the stage's full run and grade when they are due, starts the walk when it is
  due or reads it once its walker ended, writes the summary's facts, or closes the stage. Otherwise it posts and writes nothing,
  and says what is missing. The full run closes the steps whose tickets it holds; one added or merged after it was named gets a
  close of its own (the vid-step-close skill), and the stage waits while a ticket merged after it left older tests no run has covered.
- `/vid:vid-stage-close walk <stage>`: `sh checks/close.sh walk <N>`; `/vid:vid-stage-close read-walk <stage>`:
  `sh checks/close.sh read-walk <N>`; `/vid:vid-stage-close summary <stage>`: `sh checks/close.sh summary <N>`. Each does that one
  alone, or says why it is not due.
- `/vid:vid-stage-close drop <stage> "<words>"`: `sh checks/close.sh drop <N> "<words>"` (PD-6), when the owner says, in any words, that a
  stage's full run is to stop or not to be made now: their own words, never yours, a delegate's or a stood-in answer. The run, its
  grade and a staging okay still out are told and closed. The stage is not closed: its run is asked again once work of the stage
  merges, or when the owner takes it back, `/vid:vid-stage-close drop <stage> off` (`sh checks/close.sh drop <N> off`). Say both to
  the owner, and that a later stage's own run waits until this stage has closed.
- `/vid:vid-stage-close end`: `sh checks/end.sh complete`, in either mode.

1. **The lock.** Inside /vid run's own conversation (this session holds the run's lock), and inside /vid next (the call's start
   holds it), run the entry alone: the lock stays held. Anywhere else, the vid-connect skill's start first,
   `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start`, and its end after, `sh checks/connect.sh end`, however the entry ends (GM-4 S0). While another
   session holds the lock, the start says so, and nothing is asked.
2. **The entry.** Say each line it prints, as below and as "The stage's lines" say. A refusal exits 1: nothing was posted or
   written.

| Line | What you do |
|---|---|
| `refused stage <N>: <what is missing>` | Say the reason as it stands: a row failing, the stage's run or grade not passed, closed already at its commit, no candidate due, no run to drop or the test site carrying it already, no walk due or none to read, the handed record naming no engines yet |
| `dropped <N> <c>`, `drop-off <N> <c>` (PD-6) | The run is called off, or that is taken back: say it once, with what follows, as the command above says |
| `walk-brief <N> <folder>`, `walk-started <N> <pid>` | The walk's brief is written and its walker started by `walk.sh start`, a session of its own: say so in one line. Nothing waits for it; its walk is read once it ends |
| `facts <N> <k> at <path>`, then `summary <N>` | Write the summary beside those facts, as the `summary <N>` row below says; with a `watch` fact (ENGINEERS-WATCH EW-4.8), its line `watch: checked … — P …; findings …` word for word, and the watch items open and ruled, none of which holds the close |

A stage's close waits for the test-site tests of its own steps, an outside service among them with its step's stage (FB-4 A2),
never for a test of the practice release or of production, which those runs prove, nor again for an outside service the
developers could reach (`place: dev`), accepted with its step.

## The stage's lines, in both modes

In GitHub auto the entries are also `close.sh ask --stage`, `summary` and `close-stage`, `walk.sh` and `end.sh complete` through
/vid run's round (`round.sh step` and `next`), unchanged; in GitHub manual through /vid next's step 2 (`round.sh step` and `asks`)
and the moves below. /vid run loads this skill at its start and says these lines as it says them.

| Line | What you do |
|---|---|
| `stage <N>`, `asked <n> close stage-<N>`, `asked <n> grade stage-<N>`, `candidate <N> <c>` (v0.26.10.26.1) | Nothing by hand: the round names the stage's candidate, main's newest merge, once every step of the stage has merged and its rows are accepted, ruled or owed; it asks C3, the full run, and S1, the stage grade. Say the candidate to the owner, once |
| `close-held <run> <row>` (FB-7 A1) | Say it once, in plain words: the run is held, not read as passed: that test's words changed after the run was asked, and what they ask now is not yet decided at this build. Nothing by hand |
| `close-unrun <run> <chunk> <rows> #<ticket or unpublished>` (PB-5) | Say it once, in one line: the tests of those rows could not run on the test site twice, so ViD writes a fix ticket for them itself, and the stage waits for the build after it. No question; nothing by hand |
| `stage-c3 <N> passed`, `s1 <N> read`, `s1-refused <N> <k>` | Say a green C3 and the grades once; a refused S1 report is posted back to GR by the round. The stage's findings are counted in the status, and the owner rules them from 0.26.10.26.4 |
| `review stage-<N> <c12>` (FB-3 A1.6) | The stage's grade was asked of ViD itself (GitHub manual) and is not made yet, whichever mode the project is in now: make it at once, as "The stage's own grade" below says, while the team's full run is out; it is said again at each read until it is recorded |
| `walk-helper <N> <folder>`, or `helper <folder>` from `walk.sh start` | No signed-in `claude` command is here, so a helper of this conversation walks. Start one fresh helper agent in the background with exactly "Read walker.md and brief.md in <folder> whole, and walk as they say; write walk.txt there, and only when nothing more is to come, `end` as its last line.", nothing else. Say in one line that a helper walks the stage. Go on; never walk it yourself, never sign in, nor ask for it. `walk-read <N>` comes once its walk is whole, or three hours after its start |
| `walk-helper-stop <N> <folder>` | A newer candidate of the stage took the test site: stop the helper you started for that folder, if it still runs. Its walk is not read |
| `walk <N>` (v0.26.10.26.4) | Write the brief, `sh checks/walk.sh brief --stage <N>`, and start the walker, `sh checks/walk.sh start --stage <N>`: a session of its own on `claude-opus-5-5`, in the brief's folder outside the project, with nothing of yours. Never walk it yourself, and never tell it more than its brief. `w1 not-done <address> does not answer` instead of `started` (FB-7 C2): the staging's address was asked once and gave no answer, so no walker started: a `Q<n>` line, as the next row says. `helper <folder>` instead: the row above. `the walker ended at once: <why>`: no walker runs; say it, and `walk-read <N>` comes next, as for a walker that ended. In GitHub manual, only through the owner's move (below) |
| `walk-read <N>` | The walker ended: `sh checks/walk.sh read --stage <N>` (in GitHub manual, through the owner's move). Say the `w1 done` line once, as it stands: `w1 done: walk <u> of <n> items used, <s> stopped by the product: <ids>` (FB-7 C1) is never told as every item passed; `a helper of ViD's own conversation walked` in it is said too; `w1 not-done <why>` is a `Q<n>` line (often no browser: say so plainly), whose `again` walks the same staged commit again; a refused return starts the walker once more, and a second is a `Q<n>` line. When `<why>` is `browser: none`, `nothing could be used: <what stopped it>` (FB-7 C1: the product stopped every item), or begins `no signed-in claude command on this computer` (a helper walked, and its return was refused twice), the owner may answer instead "close without the walk" (0.26.10.28.6): the owner's alone, so run `sh checks/queue.sh answer Q<n> close without the walk` only on the owner's own words, never `--by RM` or as a stood-in answer; the walk becomes a known limit, "walk not done: no browser on this machine", "walk not done: nothing could be used: …" or "walk not done: no signed-in claude command on this computer", with who and when, and the stage closes without it. A not-done for any other reason (an unreachable address, a failed sign-in) has `again` alone. A stage whose rows up to it cite no screen, with no journey of its own, owes no walk: no `walk <N>` comes, and its walk is recorded "no walk: this stage has no screens and no journey" |
| A stage's finding, `stage:<N>:…` | A `Q<n>` line for each, from S1, the rest chunk and W1, but the low ones, which are one line after the walk (`stage:<N>:<c>:lows`); one that harms nobody and breaks no promise waits for that same line, and a clear high or medium one at the first candidate you rule yourself (all three: the vid-answer skill). One the owner is asked is said in that skill's form ("The form of a question"). The owner answers the rest `row "<words>"` (or `fix`), `no`, `known`, or `later <M>` (a later stage, which asks it again as it begins), each through the vid-answer skill. `row` prints a `door:` line: run the vid-fix skill's ticket-mode branch on it. You may recommend, `sh checks/queue.sh recommend Q<n> <answer> "<why>"`. 7.5's close needs none open |
| `close-stage <N>`, `summary <N>` (v0.26.10.26.5) | The stage's six conditions hold at its candidate. Write `<c>/summary.md` from `<c>/facts.txt`, in plain product words with no row ids: **Working now:** each `working` requirement by name · **Went back:** each `went-back` fact by its requirement's name, or "nothing" when there is none · **Decided for you:** each `decided` line, one line each, with its id: every answer given in the owner's place since the newest close (yours, a delegate's or a stand-in's, held-row rulings and the round's own stand-in rulings included, each with who gave it), each DECISIONS.md line added, the dev side's among them, each dev-side line (`origin: dev-side`) with how it stands with the architecture, its fourth field in plain words (ADR-1b: a reading's why, "in the architecture since <date>", "asked to be put back, task #<n>" or "not sent yet", "put back, task #<n>", "left out of the architecture, your answer", "waits for your answer, Q<n>", "your yes is not in yet"), and no command; one with no fourth field was never read against the architecture, and it alone ends with the command that takes it in, `/vid:vid-incorporate DECISIONS.md "take D-<n> into the architecture"` with its own id; and each `model_proposed` PRD answer added (0.26.10.29.5, DP-1 R4). That command is the stage end's catch for a decision never read: ARCHITECTURE.md is the owner's law, so the owner runs it, and ViD never changes the architecture alone · **Known limits** (FB-7 A3; a heading of its own): one line for each `limit` line, by its requirement's name: what it does not do, what the owner said, and its newest results, in plain words · **Designs** (a heading of its own; no such part when there is no `design` line): each `design` line in plain words, what was to be worked out and whether it held, is not yet shown or did not hold, with the tests that say so; for one that did not hold, that ViD marks it again (the vid-tech-design skill, "A mark by hand"). No summary is refused for it, and the stage closes as today · **How it went** (a heading of its own; the testing strategy, part P): each `number` line as it stands, the first five under "To decide by", the rest under "Beside them"; `not recorded` stays so, never 0, and none is a verdict on the stage · **Outside the patterns** (a heading of its own, or "none"), as "How it went, and outside the patterns" below says. A `walk` line (0.26.10.28.6) is said as it stands, word for word: why the stage had no walk, the walk not done and who answered when, that a helper walked it, or how many items were used and which the product stopped (FB-7 C1). The stage closes once the summary exists (`next` in GitHub auto; `round.sh asks`, or `/vid:vid-stage-close <N>`, in GitHub manual); `summary-refused <N> <why>` says what it missed, and the summary is asked again. In GitHub manual, only through the owner's move `write-summary` (below) or the owner's own `/vid:vid-stage-close` command, which is the owner naming it |
| `stage-closed <N> at <commit12>`, `held after stage <N>: the run stops` | Tell the owner in one line, with the summary, then print `sh checks/queue.sh status`, and go on. A hold's stop stops only the next stage: corrections of stage N go on |
| `slow-tests <N> <k> files #<n>` (or `held`), `published <n>` | The slowest test files of this close, three at most, are over the project's limits (`slow-files:` in the settings) and were slow before: one task ticket asks the dev side to look at them, each promise unchanged. Say it once, in one line, as: three test files take over 5 minutes each time; one task looks at them. `held`: it goes out once its DevAgent takes the message that it is coming; in GitHub manual, by the move `task <key>`, which the owner names or leaves (`withdraw <key>` drops it). `slow-tests <N> refused: <why>`, `not sent: <why>` or `not read: <why>`: say that no ticket was made, and why; the stage closes all the same, and the next close looks again |
| `nothing-left` | Once the final stage is closed (v0.26.10.27.4): `sh checks/end.sh complete`, which computes completion from the records and writes `.vid/decide/completion.md`. `complete`: tell the owner in plain words what the report says and where it is. `unmet <n>`: say what is unmet. Before the final close, `nothing-left` is no end. In /vid run each ends the run as its stops say. Never write `run: complete` yourself: only `end.sh` writes it, and in GitHub manual it writes none (below). The report is no production okay |

## How it went, and outside the patterns

- **The first stage built with the testing strategy** (its tickets hold readiness reads, and no earlier stage's summary has *How it went*): when the owner named an older
  stage or project to compare with, its counts stand beside this stage's in one table there, and a line says it is one stage against
  another, not a trial. Counts you were not given are not guessed.
- **Outside the patterns:** each `taken` line of the facts is a finding taken as work. Read its requirement against
  `${CLAUDE_PLUGIN_ROOT}/templates/PATTERNS.md`, and name, one line each in plain words, the findings whose requirement uses none of its patterns, or whose
  pattern's recipe has no line that would have shown them, with the kind of failure. Then read the same part of the earlier stages' summaries
  (`.vid/decide/stage/*/*/summary.md`): a kind named for the second time is appended once to `.vid/VID-FINDINGS.md`, in the form of
  `${CLAUDE_PLUGIN_ROOT}/templates/VID-FINDINGS.md`, its *Where* `templates/PATTERNS.md`, for ViD's next release
  (`sh checks/event.sh 'vid-finding n=<n> area=skill file=templates/PATTERNS.md'`). A recipe never changes inside a project.

## GitHub auto

**The owner's "hold after this stage"**, in /vid run: `sh checks/queue.sh control hold "<their words>"`: stage N+1 is admitted no
further, stage N builds on to its close, and the run stops there. Their "continue" after the close ends it and prints how many
merges staging runs past the held stage's closed candidate.

## GitHub manual (GM M16, D4)

- **The stage's own grade** (FB-3 A1.6): no grade is asked of the team. One fresh grader, as develop has one a pass, grades the stage's
  requirements from the changes of the pull requests, contained in the candidate, of the tickets holding their rows, read through
  GitHub; ViD keeps and runs none of the code. At `review stage-<N> <c12>`:
  1. `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh prepare stage-<N>`. `recorded <id>`: nothing was there to read, so
     every requirement reads `absent — unread: …`; say so, and stop. `brief <id> <path>`: go on. The brief holds the reviewer's pass,
     skills/vid-accept-step/passes/review.md.
  2. Spawn one fresh `vid:grader` agent (the Agent tool, no model override) with the repository's path and that brief file, and
     nothing else: it reads the brief, the spec files the brief names and the changes through `sh checks/review.sh show <id> …`, and
     writes one file, `.vid/round/review/<id>/grade.txt`. Run it in the foreground (`run_in_background: false`);
     where the Agent tool has no such option and reports the agent when it ends, the turn may end to wait for that report, but run
     step 3 only after it comes. Never open what it read.
  3. `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh record <id> .vid/round/review/<id>/grade.txt`. `recorded <id>`: say it once; the next read of the stage
     takes the grade and its findings (`s1 <N> read`), as the rows above say. Refused, or the agent wrote no file: one fresh agent
     more, with the same brief alone; failing again, say the line as it stands: the grade is due at the next call.

  A requirement with no pull request to read is a finding the owner rules (`absent — unread: …`), never a wait. After any entry here,
  `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh due` lists what is still due.
- **The walk and the summary are moves the owner names** (GM M16: the stage's end is done at the moves named). When step 2 prints
  `walk <N>`, `walk-read <N>` or `summary <N>`, the call lists the move `walk-stage <N>`, `read-walk <N>` or `write-summary <N>`,
  which runs this skill's `walk`, `read-walk` or `summary` action; nothing starts and nothing is written until the owner names it.
  The walker is a session of its own, started by `walk.sh start`, or, at `walk-helper`, a helper you start as its row says, and no call waits for it: a later call lists `read-walk <N>` once
  it ended. In GitHub auto the run does them by itself, as above.
- **A published step's stage is its ticket's** (D4): the stage its published ticket's header names, as the planner reads it.
- **The end**, decided for the owner: `end.sh complete` writes the completion report in both modes, and in GitHub manual leaves
  out the `run: complete` line and its event, for the owner may still change the spec through the door at any later call.

## The moves, in /vid next

Each is named by its kind and its stage, the owner's words the last, and runs only when the call listed it:

- `walk-stage <N> "<words>"`: `close.sh walk <N>`. `done walk-stage <N>: the walker started (pid <p>), …`: say that the walk is
  under way in a session of its own, and that a later call reads it. `done walk-stage <N>: walk-helper <N> <folder>`: do as the
  `walk-helper` row says.
- `read-walk <N> "<words>"`: `close.sh read-walk <N>`. `done read-walk <N>: <the walk's line>`: say the walk's line as the
  `walk-read <N>` row above says it.
- `write-summary <N> "<words>"`: `close.sh summary <N>`. `done write-summary <N>: facts …`: write `summary.md` beside the
  `facts.txt` that line names, as the `summary <N>` row above says; the stage closes at the next call's `round.sh asks`, or at
  `/vid:vid-stage-close <N>`.
- `refused <move> <N> at the stage's <action>: refused stage <N>: …`: nothing was started or written; say the reason as it stands.
