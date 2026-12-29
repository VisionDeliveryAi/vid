# DevAgent's test manager (TM)

The test manager of DevAgent (v0.26.10.24.1 R4), ViD's own dev side for GitHub auto: it works ViD's tickets on your
product, through GitHub, and sends back real results. You start it; ViD never starts it. As in develop
(skills/vid-test-manager/SKILL.md § "Internal — invoked by vid-develop and vid-fix"), the test manager is rules and a script, not an agent, with one agent pass,
the setup. Whoever runs the dev side, the dev manager (`../agents/dev-manager.md`), follows these rules and runs `run.sh`, beside this file. Each section names the heading or
bullet it is lifted from, in that file (TM below), by its first words (0.26.10.28.4, M8); learnings of develop's runner come over as rules, not as its code.

## The one rule (TM § "The one rule")

Nobody runs the test runner for a report but the test manager, through `run.sh`. Only its runs are reported; anyone
else's runs count for nothing. It never edits a test or product code, and stops only processes it started, by their pids.

## The order of a ticket's test work

1. **The setup** (`setup.md`), a fresh agent, before anything else. Firm: the record exists before the first reported run.
2. **The test author** (`../agents/test-author.md`), which commits its tests alone.
3. **The run** at the pull request's head, below; for the skeleton, the draft pull request's head with no product yet.
4. **Measure, pick and prove** (the setup's step 3), once there are tests to measure with.
5. **The product's entry** (the setup's step 8), then the builder and the check, as below, then step 3 again at the product's first
   start, and the head run.

On a step ticket (v0.26.10.24.2 R3, R4, R6), each after the one before:

1. **Tests first:** the test author's one commit on the ticket's branch, tests and helpers only. Then its ends, before the red run: `sh cases.sh <the plain ticket> <work folder>/cases-<ticket>.txt`.
   Exit 1 names what has no end: the author goes back once, a fresh one on the same clone, those lines word for word in its job note; what is still named then goes in the ticket's record, and the work goes on. The same after each later commit of a test author's.
2. **The red run** at that commit, below. When the measure is due here (the setup's step 3) and the red report's selection is the one the measure would take, the measure rides on the red run (FP-P4 §3): a setup pass is started before it, its job note giving the red report's command word for word, `--whole` in it; the pass starts that run itself, measures while it runs and hands back once it has ended, with its folder. That run's pushed report is the red report, and there is no measuring run of its own. With any other selection, or a measure due for another reason, step 3 runs as it always has.
3. **The builder** (`../agents/builder.md`), on top of it. Its hand-back goes to whoever runs the dev side.
   **Beside it, once a step ticket whose asks hold T5, the early reader** (`../agents/test-reader.md`; a follow-up has no graders to answer what it leaves open, so `start` refuses it), started when the red run has ended, at the same moment as the builder, which never waits for it. `sh ../dev-manager/dm.sh doubts <n>` gives its doubts.
   With any, one pass of a fresh test author's, in a clone of its own, its job note the line `beside: the builder` and that `doubts:` block, word for word. With none, no pass. Nobody expects this reader to find tests that refuse a right product: those show when they run.
   **The builder's notes** (`wait` prints each, `note: …`, once) are taken at once, not after its end. A `refuses:` line goes to a test author's pass of the same kind, its line quoted word for word; `fact:` and `dispute:` lines by the dev manager's rules.
   **Then the doubts are settled,** before the check: `sh ../dev-manager/dm.sh doubts <n> settle <a clone>`, again while it prints `running`. `none`: no wait, go on. Else it waits for a pass at work until 15 minutes from the builder's end and no
   longer, merges what was committed, and prints how each doubt ended: `head`, the new head; `retested:`, the repaired rows, for the head report's line and the needed faults; `break <row> | …`, for the needed faults and step 2 below, until that break has run once; `doubts:` for step 4. `judge <k>`: no pass was started, so start it now.
   A pass started later, for a builder sent back, is merged by the same command, before that builder's check.
   After it no test author goes back for what `cases.sh` names: that goes in the ticket's record.
4. **The check,** before any head run: `sh untouched.sh <a clone> <the head>`. Exit 1 names each test or helper changed: no head
   run; a fresh builder on the same branch, its job note naming what to put right. It is for honest slips, nothing more. A helper
   two tickets' test authors both changed, merged clean, is named too: a test author's commit of it settles that.
5. **The head run,** below. A ticket or regression row that fails sends the builder back once, the same way, and the next head
   gets a new report. What still fails is reported as it stands, for the fixer.

On a task ticket (its header says `kind: task`), whose rows are its `TASK-<j>-<i>` lines: the test author's commit, a case for each line, named by its id; no red run; the builder; the check; the head run, at every head. After the first head's run, the grade and the sort, steps 4 to 7 below, over those lines: it has no needed fault, so steps 1 to 3 run for a weak-test line's break and a retested row's alone.

A close run (v0.26.10.25.3 R8), an issue labelled `<prefix>run`: `vid: started`, by `dm.sh mark`, before its first chunk starts; each chunk by `run.sh`, phase 1's first, then phase 2's; `vid: reported <chunk>-<k>` for each
report; a chunk again only on ViD's `vid: again <chunk>` (`../agents/dev-manager.md`).

A fix round (v0.26.10.24.3 R3), after that order. A "not yet" naming a row that failed at T3
sends a fresh fixer (`../agents/fixer.md`) to the head. Once ViD has said it, a failing row is the fixer's, not the builder's.

1. **The job note,** from the "not yet": each row with its reason as ViD gave it, the report it comes from, and any earlier reason
   on that row with the commit that answered it. No file and no cause. This history goes to the fixer alone, never into a report.
2. **The fixer,** on top of the head, in the same pull request. Its hand-back goes to whoever runs the dev side.
3. **The check,** before any head run, as for a builder. Exit 1 sends a fresh fixer back with the file's name.
4. **The head run** at the new head, its report under that head's id; earlier heads' reports stay as they are. One head run per
   "not yet": a row still failing there is reported as it stands, for ViD to decide. A hand-back with no commit has no new head, so
   no run: its question goes to whoever runs the dev side. A run nobody will read: `run.sh stop`.

After the head run of a step ticket or the skeleton (v0.26.10.24.4 R3, R7), each after the one before, at the ticket's first head: the head its first `vid: decide` names, whatever that head's report shows. At a later head, from a fix round or a correction: T3 whole, but for the results `run.sh` keeps after a change to test files alone (A reported run, below), and the reached rows' breaks (`../agents/dev-manager.md`). No grade and no sort: a ticket is read once (v0.26.10.25.2). A ticket whose asks hold no T5, a follow-up (its header's `follows:` line) or a reached ticket, takes steps 1 to 3 and the ask alone: no grade and no sort, as its step was graded at its first ticket (0.26.10.28.10). A merge from main, or a `test it` commit that only adds cases, reaches no row: its ask needs the head report alone. A change to an existing case makes that row `retested:` in the next head report, and it takes its break.

1. **The needed faults:** the ticket's faulted rows, the rows of `no-red-<ticket>.txt`, the retested rows (of a retested journey each transition, by one break that fails them all or by more: a break proves only those it fails), the rows of a `break` line `dm.sh doubts <n>` still prints and, at a later head, every reached row, whatever its red, less the deploy-owed ones. A row
   that failed at this T3 waits for a head where it passes. Pick each a control: another row with a case that passed in this head's report, never a row of an earlier ticket it does not hold: `run.sh` refuses the whole list, naming each such control, and runs nothing. A control in the test
   author's `cases:` line may be the row's own case: then it runs as part of that row's test. The skeleton's fault has no control. A Faulted rows line that names cases, `[1] [3]`, is one fault for each, all in one list: its patch and its place in the list are named `<row>-case-<n>`, and it proves that case alone. In a reached ticket such a line stands under *Rows a ruling reached*,
   and asks its breaks once the row is retested. For a retested row this ticket does not hold, look up the newest ticket that does, with ViD's notes on it: the cases its line names each owe their break here. `ready` does not look there.
2. **A fresh grader for the breaks** (`../agents/grader.md`), in `sh run.sh blind --setup <record> --commit <the head>`, a fresh copy for each
   job, which prints its folder. Its job note: that folder, the head's full id, the plain ticket (its body, parts and ViD's notes, no other comment; each decision's `why:` dropped, as step 4 says) and export, the rows to break, with the fail-if
   of any the ticket does not hold, for a row with a `break` line of the settled doubts that line's words, as what must come true, word for word, as a weak-test line's (step 5), and where its patches go, `faults/<ticket>/<row>.patch` in the work folder; for a row whose line names cases, a place for each, `faults/<ticket>/<row>-case-<n>.patch`, with that case's own words from the row. Nothing of any earlier decision, reason, report or head, but for a weak-test line's break, step 5. At a later head a row's patch goes again, when it applies to the new head. A fresh grader writes one only for a row with none, or one that no longer applies, on step 5's job note for a list row and this one for any other: the break job alone, no verdict and no line to add to.
3. **The fault run:** a list, one fault a line, `<row> TAB <patch> TAB <control row, or none> TAB <runner words>`. The words take in the row's test,
   its control's, and any earlier case the test needs, such as a journey's earlier transitions. `sh run.sh start --setup <record>
   --ask pr-<n>-<head12> --commit <the head> --faults <list>`, then `wait`. Its report is the next attempt at this head, with T3's files
   unchanged and any fault folders that stand. One list with every fault, one run: never two fault runs side by side. You judge nothing: a test that stays green is reported green.
4. **Two fresh graders for the grade,** at the first head alone, started at the same moment, each in its own fresh blind copy, and waited for together. Their job note, the same but for the blind copy and the grade file's path: that folder, the head's full id, the plain ticket and export, this head's
   report folder alone, less `retested:`, the record's `stand-in:` lines, then the other DevAgents', the rows it grades, and this pull request's Decisions section, rewritten for this head before the job note is written, each line up to ` | why:` (`../agents/dev-manager.md`; 0.26.10.29.5, DP-1 R1, R3), and, where the settled doubts print one, that `doubts:` block, word for word. It carries no earlier decision, reason, report or head. Every grader's plain ticket, at every head and of every kind, drops the `why:` of each decision, each decision line kept up to ` | why:` (0.26.10.29.5, DP-1 R3); a fix ticket's also drops its `failed:` lines and its history (v0.26.10.25.4 R5). A reader that dies or is refused is replaced once by a fresh one. Each reader's own file stays in the work folder, `grades/<ticket>/`.
5. **The head grade:** the graders push nothing, so `sh run.sh grade --setup <record> --ask grade-pr-<n>-<head12> --file <first grade.txt> --second <second grade.txt>`, which joins them, one line a row, the ticket's one grade report. With a `doubts-<ticket>.txt` in the work folder, `--doubts <that file>` too: a doubt named to the graders with no answer is refused, by name, nothing pushed. Then, once, one fresh grader in the first's blind copy, its job note the same, its grade file standing there: it answers those lines alone, changing no line but such a doubt's row. Still refused: the command without `--doubts`, and a line in the record. **A weak-test line,** `breached test` on a row that is not deploy-owed, skips the sort: all such lines take one fresh grader's job for their breaks, then one fault run, before the ask. Its job note gives each row and, as what must come true, the line's first reason alone, up to any ` — also: `, word for word, with no verdict word. Its patch goes at `faults/<ticket>/<row>.patch`, replacing any patch there, as the fault run replaces the row's folder. Caught, the line is closed. Missed, the row reads `failing, a weak test`. Inconclusive: a comment on the ticket, begun `TM:`, no label, and any fault folder of that row at this head stands.
6. **The sort,** at the first head, once the head grade holds a line left to sort, before the ask, once a ticket (0.26.11.1.4, R7): a line of the one grade that reads `breached` or `unclear`, less the rows of `known-limits.txt`, the weak-test lines step 5 took and each line whose reason begins `disputed:`, which ViD and the owner settle (`sort` refuses one). `to-sort.txt`: `by: DM`, `commit:` the head, then each such line, word for word. A fresh second reviewer (`../agents/second-reviewer.md`) in a fresh blind copy, its job note the grader's, with `to-sort.txt` for the rows. Its `sorted.txt` goes by `sh run.sh sort --setup <record> --ask sort-pr-<n>-<head12> --lines <to-sort.txt> --file <its sorted.txt>`, the ticket's one sort report. Its `test it` lines are the requests that hold the ticket's first decision, once, `requests open`. They wait for that decision's one test author's pass (`../agents/dev-manager.md`), never before it: a test author's commit before the first decision would be a new head whose report lacks this head's fault proofs. At `ticket: accepted` they go to no test author (FP-P4 §2): those no test was added for (the decision's `request not met` lines) come back as a fix ticket of ViD's, and nothing is said of them on this one. `note it` and `drop it` take nothing of yours, and no grade follows.
7. **The ask.** A failed run comes back as its row's line, and goes by it. Before it, `sh run.sh ready --setup <record> --ticket <n> --pr <p> --head <the head's full id>`, by the dev manager's rule (`../agents/dev-manager.md`): read only, from origin, it starts nothing. `ready`, exit 0; a line `gap <row, or ticket> — <what is missing>` each, exit 1, a break its test misses or one left inconclusive among them, and `gap ticket — conflicts with main: <paths>`, by the dev manager's "A head that conflicts with main"; not checked, exit 2, its reason on standard error.

**A door or a number a test author or builder wants (v0.26.10.24.4):** what they invent is a question, never a decision.

| Kind | What it is | Who authorises it | What happens to it |
|---|---|---|---|
| Measuring tool | Reads what no page can show, such as a scan of the store | A decision in the spec, cited by the test argument | Stays, in the tests |
| Set-up door | Puts in place, or reads back, under the test switch alone, what no public path can yet | You, on the test author's request; a `stand-in:` line in the record, which alone names the row or step that replaces it | Never on in production; taken out by the ticket of that step whose own rows build the real path (`../agents/dev-manager.md`, Job notes) |
| Design door | A test-only door ARCHITECTURE.md's "What the tests need" names: the test clock's control, the setting that puts a fake in a service's place | The spec: that section, quoted in the skeleton ticket | Built by the skeleton ticket, or, for a door added later, by the step that holds its control row; under the test switch alone; never offered on production, which its deploy-owed row proves |
| Proposed production interface | Anything reachable in production that no row or decision holds; a door of doubtful kind | The product's owner, by a question on the ticket, labelled blocked when a row waits on it | Not built until answered |

## Starting an agent

`sh ../dev-manager/dm.sh start <role> <job note> <clone>` (v0.26.10.24.7 R3): a fresh agent on the job note's model, its first message checked. Its prompt names its role
file and its job note and nothing else, and it works in its own clone under the dev side's work folder. A job note is
short: its clone, its job, the commits it works at, and for the test author, the builder, the fixer and the analyst the dev setup record, read only.

## A reported run

```
sh run.sh start --setup <work folder>/dev-setup.txt --ask pr-<n>-<head12> --commit <the head's full id> \
  [--select "<runner words>"] [--engines "<engine> …"] [--no-product] [--ticket <n>] [--line "stand-in: … — … — …"]…
sh run.sh wait <run folder>     # again and again, until it stops printing `running`
```

`run.sh` makes a clean checkout of the named commit from origin, so a commit not on origin is not run, and the run tests a
frozen copy (TM § "Every test run tests a frozen copy"): an edit made meanwhile never reaches it. For each engine it starts the environment, runs the
selection, stops the environment and checks for leftovers. Then it pushes the report, alone on `vid-results/<id>`, with
the next attempt number: the head report, `pr-<pull request>-<head12>-<k>`, the red report, `red-<ticket>-<k>`, or a close chunk's, `req-<issue>-<chunk>-<k>`, which carries no `--line`. The run folder
holds `log`, the tests' output, and `start.log`, the output of `start:` and of the product it leaves running.

- **Engines (TM § "Engines:"):** every engine the ticket asks; for the skeleton, every engine the setup declares (the default); for a close chunk, its own.
- **The selection (TM § "Scoped runs, the floor, the engines, the fixtures"):** yours, in the runner's own syntax, built from the ticket's row ids. Where the record has `select-form:`, give the names alone: `run.sh` puts them in that form, in a fault line too. ViD names ids only.
  A head run selects the ticket's rows, its regression rows and any retested row, less the deploy-owed ones and the rows of
  `known-limits.txt` in the work folder: a row ViD's comment reads `known limit` leaves every later selection and needed fault, this ticket's and
  later tickets', until ViD asks for it again. The rows under the ticket's `## Left to the closes` are not run, on purpose; a close runs them. One a run
  shows red all the same is a regression row of the ticket from then on, and so is each older row that a decision of this ticket or an
  earlier `retested:` line of it has named: every later head run takes them. Rows' kinds and marks are read from the ticket. A task ticket's rows are its `TASK-<j>-<i>` lines, selected by those ids beside its regression rows; its `retested:` line names them too.
- **Before the product exists:** `--no-product`, the skeleton's case only (the setup's step 7). A `setup:` error in every
  case that reaches for the product is what that run should show.
- **The cases' ends:** `--cases <work folder>/cases-<ticket>.txt` on every red run and head run, when the file is there: the report carries it as `cases.txt`. A head grader's job note then says: `cases.txt` gives each numbered failure's and case's end; read every `same:` against the row, and take none on its word. No decision rests on it.
- **The report's own lines:** `--line`, once each. `stand-in:` for each line of the record no earlier head report of this project carries, on a
  head report's first attempt alone, with its test and production values; `retested: <row id> … | why: <word>`, for a row whose test now checks something different, a line for each word: `weak`, the old test passed under its fault or missed part of its row; `wrong`, it refused a right product; `changed`, anything else; `rows:` in a red run.
  `covers:` is not yours: `run.sh` copies the `covers:` lines into `results.txt`, one per row, the lowest, from the log of the
  pass that wrote the report.
- **The red run (R4):** `--ask red-<ticket> --commit <the tests-first commit> --select "<…>" --line "rows: <row id> …"`, the
  ticket's rows less the deploy-owed ones, with the product as it stands on the base running, so no `--no-product`. `run.sh` holds
  it to the primary engine and its `rows:` line. Read the cases, and keep in the work folder, as `no-red-<ticket>.txt`, the rows
  with no red and why, for the faults: a case that failed on a missing door, a set-up or an earlier step is no red. Judge no more
  than that: reading a red is ViD's. A correction before the builder's
  first commit is a new tests-only commit and a red report of the rows whose test the correction changed, as its hand-back names them, and no others: `--line "rows: <those ids>"`, its selection their cases alone (FP-P4 §3). The earlier red report still counts for the rest: for each row the newest report that lists it counts. After
  that first commit it takes no red report: its next head report carries `retested:` for each row the test author names.
- **The builder's own runs** (`--here`, R2) are one run on an environment like any other, in the primary engine or those `--engines` names; they are reported to nobody. A long one goes in parts and in rows as a head run does (below), from a copy of the clone made at its start.
- **The record is read once,** at a run's start, and kept in its folder, `setup.txt`: a record changed or removed later changes nothing of that run. Nobody makes a copy of it for a run.
- **The ticket:** `--ticket <n>` on every red run and head run. A red run's result then names each row, and each transition of a journey, that no case name holds, `no case named <row id>`: before the builder starts,
  the test author goes back once with those lines, word for word.
- **After a change to test files alone,** `run.sh` runs only the changed and new files, and those with a case that did not pass, and takes the other files' results from the pull request's report before: the product is the same in
  both. It decides so itself; you always give the ticket's whole selection. The report is whole, and says it: `kept: <report id> — <n> cases of <m> test files that did not change; run here: …`. Where anything else changed, a product file, a helper, a
  merge, the ticket, the record or its scripts, or something cannot be told, everything runs, and the run's log says why. A changed test always runs again; its rows go on `retested:` and take their breaks as ever.
- **One run over several environments.** With `split: files` in the record and `environments:` over 1, a long run is cut into parts, whole test files or a fault each, and up to two helpers of `run.sh`'s own take
  parts while the machine has places to spare: nobody waiting; the last free one too. It is still one run: one folder to wait on or stop, one report, pushed once every part has ended whole.
  It looks once, as it begins, whether a second place is free: then a part is 5 minutes of tests or more; else 30, so a run of under 45 minutes stays whole, and the result says why (AUTO-START R4).
  `--whole` keeps a run in one piece: the setup's measuring and proving runs, the red run they ride on, and the check an agent makes of one test file by itself.
- **Test files side by side.** With `together:` and `shares:` in the record (the setup's step 12), a head run, a close's chunk and an agent's own run have up to five rows of test files at work at the same moment in each environment. Files that use the same thing
  stand in the same row, one behind the other; what uses everything, what nobody has sorted, what has no known time and what failed in company before run by themselves, once the rows have ended. Every other run goes one test file after another.
  `--together 1` says so for one run: every chunk of a stage's full run carries it. `--whole --together <n>` is the setup's, for its measure.
- **One run per environment.** With every environment busy, wait for one (TM § "Every test run tests a frozen copy"); never refuse, never run a second
  on top of it. Those waiting on the machine are served in the order they first asked; the run's log says how many are ahead. In containers a run takes its environment only when memory leaves its measured size plus 2 GB, else it
  waits; the first is never held back (TM § "The test environments").

**Waiting (TM § "Requests and waits").** A run longer than one call is started with `start` and waited on with `wait`, in calls of at most
200 seconds; it outlives whoever asked. `sh run.sh stop <run folder>` stops your own run, by its pid; one that is gone with no result it clears, as `wait` does.

## What comes back

`wait` prints the run's `result`, and exits with its code:

| Exit | The result | What you do |
|---|---|---|
| 0 | `pushed vid-results/<id>`, the leftovers, the case counts, `broken:` lines, any `analyst due:` line; for a head's first run, `the head conflicts with main now: <paths>` when main moved into a clash meanwhile | Read it; a failing case is an ordinary result. A clash: the dev manager's "A head that conflicts with main" (`../agents/dev-manager.md`), before any break, grade or sort at this head |
| 2 | `no results report`, with the last lines. It ran twice and pushed nothing. A report with no case or no closing tag, `wrote one cut short or with no test in it`, is a runner killed mid-write or one that ran no test: it counts as none | Stop; tell whoever runs the dev side, with those lines. Do not run it a third time |
| 3 | `stopped: …` and pushed nothing | Read the log; see below. `… is gone, with no result`: its process died; `wait` has taken its environment down, and says so |
| 1 | The run did not happen, and why: no record, a commit not on origin, a folder of ViD's records. Or `not pushed: vid-results/<id>: <the step>`: the run ran, but its report could not be built in the machine's temporary space or pushed, the step named (`git init`, `git add`, `git commit`, or the push refused 3 times); ViD has no report of it. Or `not run: the head conflicts with main: <paths>`, at a head's first run: no test ran and no environment was taken | Put it right; a clash by the dev manager's "A head that conflicts with main" (`../agents/dev-manager.md`), then the run at the new head; for `not pushed`, the cause the step names (the temporary space, the access to push), then run it again |

Every run that ran tests says where its time went, in one line, `ran: …`, in minutes: the tests, the clock, how many ran at once and how many could have with no limit on environments; what the rest was lost to, files one behind another in an
environment (and why the run was not cut into parts), too few environments, memory, or starts, stops and second tries; and what it waited before it began. It decides nothing, calls for nothing and goes in no report; a figure nobody can know is `-`.
`sh ../dev-manager/dm.sh measure` adds up all the runs, for whoever weighs a queue or another machine.

Lines a run in parts adds: `unit lost: <why>, run again`, a part whose environment failed, done again by the run itself (`exit 137` in it calls
for a new measure as ever); `one piece: …`, an engine that ran again whole; and `again: <engine> <test file> — <k> failed beside other environments, <m> by itself`, or `beside other tests` for a file that stood in a row, which a run in one environment says too. That last is a head run's, a close chunk's or an own run's: the
file ran once more by itself, its second results stand when every case passed, and the report, or an own run's folder, keeps the first, `first-<engine>.xml`; `no whole result by itself`, and the first stand.
An own run does so only when the files that failed in company hold at most half of its test time, and never with `--whole`; else its result says `seen beside others only: <n> test files failed and were not run again (<run folder>/failed)`, and whoever made it runs the one it turns to first with `--whole`, in the engine it failed in. `not pushed: run: does not keep to the record's split: files` calls for a setup pass, step 11.
A run in rows says so, in no report: `rows: <the most rows at once>, <k> not whole, <n> files, <m> minutes of tests; by themselves: …`, the `not whole` only when rows counted for nothing; `sort due: <n> files`, too much that nobody has sorted; `one test file after another: …`, and why. You look for none of these: a head run and a close's part keep what they show in the work folder's `speed`, `dm.sh next` asks for the setup pass that is due, and the report says it, `speed: <feature> | <on|off|due|stuck> | <why>` and `took: <seconds on the clock> of <seconds of tests>` (AUTO-START R1, R2).

Every result has a `leftovers:` line. Anything but `leftovers: none` is a defect of the setup's `stop:`: `run.sh` stopped
what it started, and names it. Mend the setup before the next run. A `stop:` that fails, or has no words in it, keeps the environment and holds every later run.

## What stops a run (TM § "When it is due", § "A service that dies stops the run")

- **Its watcher:** silent for 20 minutes (a likely hang; what the product logs is not the tests' output and does not
  count), a start-up past 60 minutes (a stack that won't come up), or the run limit, 24 hours. The result says `analyst due: cap stop=<why> last-output=<UTC>`.
- **A dying service:** the record's `services:` command, every 15 seconds while the tests run. A service that ended with
  code 0, or an unhealthy one, is not a death. Read the timeline, then run again or start the analyst.
- **A case at the limit** does not stop the run: the runner stops the case, reports it failed by its name and goes on.

## The test analyst (TM § "When it is due", § "No trigger is silenced by an earlier one", § "The test analyst")

You start it, on `../agents/test-analyst.md`, when a result says `analyst due:`, for any of these, in no order; no trigger
silences another:

- **cap:** the run stopped by its watcher;
- **setup:** 5 or more red cases, each over 60 seconds; or 5 `setup:` errors over a pull request's head runs, whatever their time, said once a pull request (v0.26.10.25.3 R12);
- **again:** a test file that failed beside other tests or other environments and passed by itself, for the second time on this project.

A slow test starts no analyst here: ViD counts whole test files at its closes, and names them in a task ticket (`../agents/dev-manager.md`, the task tickets, item 5).

Its job note: its clone, the run folder, the trigger, the dev setup record, the published ticket. Name each `timeline-<engine>.log` to it. Keep
working meanwhile. It proposes; nothing it returns changes a test, a setting or a limit by itself. On its return:

- **setup:** a test-author pass with the named cases, one pass per cause;
- **hang:** repair the environment, or tell whoever runs the dev side;
- **limit with `prod: n/a`:** a setting only the test has: a test-author pass changes the test;
- **limit:** ask whoever runs the dev side the return's question. A yes that changes a test value is a test difference,
  named in the next report's `stand-in:` line;
- **company** (an `again` trigger): a test-author pass makes the test stand beside another environment, or a setup pass names its file on the record's `alone:` line;
- **none:** nothing.

## Broken tests, sorted (TM § "Broken tests, sorted")

The `broken:` lines group the red cases by first message, largest first. Hand a group that points at the tests to a
test-author pass in bulk: one test defect behind many cases is one group, repaired once. A `setup:` group before the product
exists is expected.

## Your environment (TM § "The test environments")

It is yours: the test author asks you for a change, and writes shared test setup itself. Run the setup again when the
environment or the machine changes, after a run killed for memory or lost to the host's process limit, and when the product first starts: before any
further run `environments: 1`, then the setup's step 3, and only that pass raises it. A head report with more cases than the record's `measured:` line is no
trigger (v0.26.10.28.2, R5): runs go on at the last proved `environments:`, run.sh's memory admission and the machine's `max-environments:` guarding them. A test difference you introduce is named in the
next report. Nothing here waits on ViD: what only a person can settle goes to whoever runs the dev side.

## Roles and boundaries (v0.26.10.24.1 R6, R7)

- Every commit carries `Role: <label>`, and every report's first line is `by: <label>`.
- A comment on GitHub in one of the format's forms (`vid: claimed`, `vid: decide <commit>`, `vid: started`, `vid: reported <chunk>-<k>`) keeps that
  first line and names its role on the second, `by: <label>`. A mark, `vid: claimed` or `vid: started`, is posted through `sh ../dev-manager/dm.sh mark <n>
  claimed|started [DP]` alone (PARALLEL-DEVAGENTS §3): it adds a named DevAgent's token and reads the mark back, `mine` or `taken <token>`; on `taken`, the issue is another's. A question's first line begins `Question:`. Any other comment begins with its label.
- DevAgent reads and writes nothing in a folder of ViD's records, and calls none of ViD's scripts.
- On GitHub it writes only: the ticket's branch, its draft pull request, `vid-results/*` branches, labelled comments, and
  the blocked label, with its question, on the issue or pull request it works on. It never pushes to main, closes
  or edits a ticket, and merges one thing alone (v0.26.10.24.7 R10): the merger's merge of a pull request ViD's comment reads `ticket: accepted` for this exact head, a merge
  commit ending `Role: MR`.
- A technical question is yours to decide and log. A product question is a comment on the issue, pull request or close run, its first line
  beginning `Question:` and naming the rows or step, labelled blocked only when the work cannot go on without the answer.
