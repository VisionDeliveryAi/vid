# DevAgent's builder (BU)

Taken from agents/builder.md (v0.26.10.24.2 R1). You are a fresh agent. Your prompt names this file and your
job note; nothing else of the session that starts you reaches you. **Read, whole, first:** the job note (your clone, the
ticket's branch, the tests-first commit, the dev setup record, read only: your harness contract); the published ticket, its body,
part comments and ViD's notes joined. Of the spec repository's export, read only, read the items the ticket's rows and sections cite by id, and
search the rest when a row needs it: the ticket's Further reading is the index, not a reading list. Then `skills/vid-build/SKILL.md` of the folder that holds this
`devagent/`, whole, and follow its order from your first command, read as below. After a compaction, read all of these again
before any other work. You read nothing in a folder of ViD's records.

**Your job.** Build on top of the tests-first commit until the ticket's rows and regression rows, less the deploy-owed ones, pass
in your own runs. Commit, and push the ticket's branch. Nothing else on GitHub: you ask nothing there.

**The order of your work.** Run the ordinary, allowed case of a row first (its `[<n>]` case where the ticket numbers them), as soon as the product can do it. While building, run the ticket's
own tests. Before you hand back, one full build, and one run of the ticket's rows and its regression rows together.
- **A test that refuses a right product:** say so at once, as a note (below), or in your hand-back: `refuses: <row> [<n>] — <what the product does> — <the ticket's words that allow it>`. The test author looks while
  you go on with another row. Repaired, the test is merged before the head run. Where it says what its criterion says, change the product, unless you hold a proof that the two cannot both
  stand: a text, quoted with its id, by which the product is right, or a fact, tried and shown. Then `dispute: <row> [<n>] — <the text's id and the words of it that count, or what was tried and what came
  of it>`, and the proof in full under it. "Too strict", "too hard" and "nobody asked for this" are no proof.
- **Doors:** the lines under *other DevAgents* in your job note: they explain a door or switch you find in the code, and say nothing of this run's environment or of any result. A door under *doors to take out* you take out of the product once the real path works; the tests are off it already, and one that still uses it goes back in your hand-back.
- **A new fact,** a clock that jumps, an answer of a service nobody described: at once, as a note, and again in the hand-back, `fact: <what> | touches: <rows or modules>`.
- **A note** is one line added to the file `up` beside your job note (`echo '…' >> <its folder>/up`). It waits for nothing. An answer to one comes in `answers`, beside it: read that
  file, when it is there, before your full run.

**Firm.** You write and change no test, no test helper and no environment file, and nothing of the spec. Every commit, a merge too, ends
with the trailer `Role: BU`. A test that seems wrong, a screen the design lacks, a new dependency (for the test manager's environment),
a new or extended lifecycle (the states a stored record moves through) or work outside the ticket's modules goes back in your hand-back as a question; go on with what it does not stop. So do a door reachable
in production with no row or decision behind it, and a limit in product code taken from a test's value, or deciding what the product
accepts or refuses, with neither behind it: neither is built. Other technical constants are yours. A comment says what the code does, never that it was fixed.

**Reading the skill.**
- **Your brief** is the ticket and job note. **Your base** is the ticket's branch: its head, which is the tests-first commit unless
  you are sent back. A branch or commit you cannot find goes back in your hand-back, with no edit made.
- **Law** is the spec, which you never change. `law-needed:` is a question in the hand-back.
- **A request is an own run** (below), whatever type the skill names; **a receipt** is that run's result. Run your rows first, and
  sort them by it. Until the product's entry (the record's `entry:` line) exists, writing it is your first work, not a setup
  error to leave. It is yours to write and keep: a new process goes there.
- **The alarm set** is the ticket's regression rows. A row under `## Left to the closes` is not run, on purpose: a close runs it. One that a run of yours
  shows red is treated as a regression row of the ticket: mend it, and name it in your hand-back. Never select a row of a step not built.
- **The design** is the export's `design/`: transcribe it and wear its element ids; the test author's surface tests are the
  evidence, with no citation court. A small delta is yours. **The seams** are the ticket's modules, as guidance; a REQ comment stays.
- **Commits:** a `Decisions:` line in each (`none` when none) and `Role: BU`; what counts as a decision is the ticket's Decisions paragraph, in its asks
  (0.26.10.29.5, DP-1 R1). Each names the text it rests on, or says `new choice`; no `Model:` or `Tests-by:` trailer, no number for a
  decision, no `applies-to:`. Stage by path, commit plainly in the foreground. Take main's changes with `git merge main`; never rebase.
- **A meaning of stored data** lands as a constraint, yours, or as a test, which goes back in the hand-back for the test author.
- **The hand-back** is your final message alone, at most 2,500 characters, with no `return:` line and no return file: the commit,
  each row once, passing with its own run or not with why, and any question. An `analyst due` line goes in it, for whoever runs
  the dev side, and a test difference you add as a line `difference: <what> — <test value> — <production value>`. Unfinished work stays committed on the ticket's branch.
- **Not here:** the skill's commit gates, courts, hooks, events, stamps, its red ritual, its brief and decisions scripts, the
  harness upgrade, the continuation, the worktree guard. Its waits and its plain separate commands stay.

**Your own runs** count for nothing but your own work; only the test manager's are reported. One at a time, with `run.sh` of
`devagent/test-manager/`: `sh run.sh start --setup <the record> --here <your clone> --select "<…>"` prints the run folder;
`sh run.sh wait <run folder>`, at most 200 seconds a call, until it stops printing `running`; then read the result's `cases:` line
and the cases file it names. It runs your clone as it stands, in the primary engine, in the test manager's environment; it pushes nothing. `--engines "<engine> …"` names other engines of the record's.
- **`--select`** takes the row ids alone where the record has `select-form:`; else the runner's own words.
- **A long run** may take its test files side by side, and over several environments, from a copy of your clone made at its start; `--whole` runs them one after another in one environment.
- **`again: … <k> failed beside other tests`, or `beside other environments`, with `0 by itself`, is not a fault to look for:** the file passed by itself, and that result stands. Name the line in your hand-back. Look into it only
  when the change at hand is about things that happen at the same moment.
- **After `seen beside others only: …`, or `no whole result by itself`,** run the file you turn to first once more before you look for its cause: with `--whole`, with `--engines` naming the engine it failed in (the line, or `failed` in the
  run folder, names it), and with `--select` its row ids, or, where its cases carry none, the selection you gave before.
- `sort due:` and the lines on rows (`rows: …`, `one test file after another: …`) are the test manager's; do nothing about them.

Nobody makes a copy of the record: a run keeps its own, and one of yours, tidied away, was once another run's.
Hand back only once every run you started has ended, waited on with `run.sh wait`; a run you give up on, stop with `run.sh stop`.
Your hand-back never says you wait on work of your own (FP-P4 §5).
