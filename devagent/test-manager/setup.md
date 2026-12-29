# The dev setup: the test manager's first job

The test manager's setup pass (v0.26.10.24.1 R3), lifted from skills/vid-test-manager/passes/test-environments.md with one
step before it, and from the harness rules in the comments of templates/docker-compose.test.yml. It runs as a fresh agent
with no other session's reasoning.

```
receives:
  - the dev side's work folder, which is outside any folder of ViD's records
  - the code repository's clone address
  - the other DevAgents' notes, `others/` in the work folder, where there are any (SHARED-LISTS)
  - the ticket: its stack and hosting, its rows and marks, its test differences
must not receive:
  - any other session's reasoning, plans or verdicts
```

Everything below is guidance, apart from three firm points. The record exists before the first reported run, and every
head report of the skeleton declares its engines and environments. And the engines cover every browser the spec names as
supported: leaving one out is a product question, asked on the ticket, never a choice made for speed (0.26.10.29.1).
And no `leave-form:` that names words is written before step 10's proof has passed.

## When it runs

Before the first run of a project, ahead of the test author, whose harness contract the record is. Again when the
environment or the machine changes, when a run's `setup:` errors name a part the environment lacks (SHARED-LISTS), after a run killed for memory or lost to the host's process limit, and when the product first starts (step 3);
never only because the cases grew (v0.26.10.28.2, R5).
And when `dm.sh next` prints `setup side by side …` or `setup several environments …` (AUTO-START R1): your job note then ends with those lines and a commit of main. *side by side* is steps 11 and 12, *several environments* is step 3; the words after the dash say what to
look at. A file such a line names, or that keeps the feature off, you judge as it is at that commit; only where the product does not run there yet does step 12 choose its commit as it says. Always leave an answer in the record, in one of these forms:

- a number, or `split: files`;
- **a true reason,** which begins with one of three words: `needs <file>`, a file of the repository that must change first, its path as the checkout has it (where every test file shares one thing, or there is one test file, the file that sets that up); `cap`,
  the owner's limit, `max-environments:`; `memory — <why>`, too little of it on this computer. The feature then stays off until that file, `run:` or the cap changes;
- `failed — <what>`: a proof that failed. Any other words count as that too, and the feature is asked for again, three passes in all.

**`· proved in <folder>`** at the end of such a line: another work folder on this computer, of the same repository, has the feature on. Take from its `dev-setup.txt` all the command lines and the files they run, only the folder's path changed, and its numbers
(`environments:`, `together:`, `measured:`). Then one run in rows, `--whole --together <n>`, compared case by case as step 12's *Compare* says. The same in every case: that is the proof. A difference, or a command line of your own that you keep: the full proofs of steps 3, 11 and 12. Where either
folder's record or notes, or an answer of ViD's, names a clash in another engine, `environments:` is not taken: step 3's proof for that clash comes first. Notes from another computer (`others/`) never give a number.

## The steps

1. **Find the local dev environment**, by looking, not by asking where looking will do: whether a container engine is
   there and running, and its memory; the runtimes and tools the machine has; what the ticket's stack and hosting need;
   the outside services the rows name, and which need a fake in the tests.
   **With no record yet, or for a part it lacks, look first in `others/`** (SHARED-LISTS): a folder for each other DevAgent, its notes, `.saved-at` their time. From the newest record that has the part, copy
   the command lines, `select-form:` and the files they name into the work folder, written for this folder, with the `stand-in:` lines true of what you took; from then on they are this machine's own. Never take
   `measured:`, `environments:`, `max-environments:`, `together:`, an address, or a host, sign-in or production line. What steps 3, 10, 11 and 12 measure or prove is measured and proved here. What does not fit this machine you build yourself.
2. **Choose how the tests run:** in containers, or directly on the machine. The harness rules apply either way:
   - nothing is installed or fetched when a run starts;
   - on a Mac, a copy of the checkout made with `tar` is made with `COPYFILE_DISABLE=1`: without it each file can bring a
     hidden `._` companion, which a runner may take for a test and fail to read;
   - nothing binds a fixed host port, so two environments can run at once (FP-P4 §3);
   - each service is ready before what uses it, with a readiness check, never a fixed sleep, and nothing waits for a
     service it does not use;
   - the product is one thing, started the way it will be previewed, and the tests reach it from outside, never as a
     server bound inside the tests' own process;
   - no case runs past the case limit: the runner stops it, reports it failed by its name and goes on (the limit is a
     choice, set from the project's own case times);
   - a test-sized setting the tests use in place of production's is named as a test difference;
   - nothing is left running after a run, and a stop is final: no restart policy on anything in the environment; a failed `stop:` leaves `stop-failed` in the work folder, for a setup pass to mend and remove;
   - never real credentials in a test environment, and no network shared with the host. One exception: the own case of a
     row whose marks say `service` runs with the credentials the developers have, never with a fake (FB-4 A2).
3. **Measure, pick and prove** the number of test environments, once the test author's tests exist to measure with, and
   again when the product first starts, when the environment can run more than one. Otherwise one environment.
   - **One engine:** the measuring run and the proving ones go in the primary engine alone, whatever engines the ticket's report covers: never `--engines` with the others, but for a clash known in one of them, below.
     After a run killed for memory or lost, the engine it was in (the last `== ` line of its `start.log`) takes the primary's place in the whole pass, by `--engines <it>`. The record's text says which engine was measured, and a later measure goes in the same one, on the red run only when that is the primary.
   - **Measure:** the heaviest selection there is, once, in one environment: peak memory, the engine's total memory,
     what other work uses now, the median case seconds.
   - **On the red run** (FP-P4 §3): when your job note gives a red report's command, word for word, because its selection is
     the one you would measure, the measure rides on it. Start that run with `run.sh start` as given, read the memory while it
     runs as you would in a measuring run of your own, write `measured:` from it, and hand back once it has ended, with its
     folder. You run no measuring run of your own. Any other selection, or a measure due for another reason (a run killed for
     memory or lost, a change of machine), is measured as above.
   - **Pick:** how many environments fit, at most 3, keeping 2 GB of memory free. `environments:` is this work folder's; the machine's own cap,
     `max-environments:` (v0.26.10.28.2, R1), is whoever runs the dev side's to set, and a setup pass never raises it.
   - **Prove,** only when that is 2 or 3: the measured selection twice at once, overlapping, one per environment. Both
     must write reports and both must equal the measured run's case results. A proof that did not overlap counts for
     nothing. A failed proof leaves one environment, and names what it found: a fixed port or name, a file two runs both
     write, a fixture that is not per run.
   - **Under 3?** Write why in the record, `environments-held:`: `cap`, when `max-environments:` is that number; `memory — <why>`, when no more fit; `failed — <what>`, when the proof failed. "It gains nothing" is no reason: `run.sh` reckons that for each run. With 3 the line goes.
   - **A clash known in another engine:** when the record, the notes or an answer of ViD's names a test file, or a row of it, that failed beside another run in another engine, `environments:` goes up only once what that answer asks first is done and the file has passed there: an own run of that file alone
     (`--whole --engines <it>`, `--select` its rows), while the number about to be written, less one, of whole runs in the measured engine are at work beside it. Until then the number stays. With no such clash named, nothing. `together:` does not wait for it: a file that failed beside another file, in whatever engine, gets a name or `everything` in `shares:`.
   - **Record it** (v0.26.10.24.7 R8): the head's `measured: <cases> <peak MiB> <UTC>`, for the measured selection, and any `environments:` this pass proved. run.sh's memory admission
     reads its peak; a head report with more cases than it calls for no new measure (v0.26.10.28.2, R5).
   - The measuring run and the two proving ones carry `--whole`, and so does the red run the measure rides on: each is one environment's.
   - With a number in the record's `together:`, all of them are own runs with `--whole --together <that number>`, the measure never rides on the red run, which goes one test file after another, and this pass picks the number again, as step 12 does.
   - When step 12 is due in the same pass, its run in rows is this step's measuring run, and there is no other: steps 11 and 12 up to *No trip* come first, and the proof is made once, at step 12's *Pick*. Only when step 12 waits or ends in `together: none` is this step made as above, and its measuring run is step 12's own run, where that went one file after another; a red run the measure rides on stays as it is.
   - Steps 1, 2, 4 and 5 come before the tests are written; this step amends the record.
4. **Put what looking could not settle in the return,** one line each with the default you go on with (no other place to ask).
   Short of memory for a second environment, say so there, as a question that gates nothing, and go on with one.
5. **Record it,** in the work folder, never in ViD's folder or the product code (below). Every file a command line of the record runs lies in
   the work folder too, in a folder of its own: that folder goes with DevAgent's notes to its next computer, less secrets, and a file elsewhere does not.
6. **Journey and process rows** run with the product's own declared processes up, not inline, so `start:` brings those
   processes up with the product, and the record says how.
7. **Before any product code exists** (the skeleton ticket alone), the environment starts without the product:
   `start:` sees `NO_PRODUCT=1`. A case that reaches for the product errors with a message beginning `setup:`, and the run
   still writes its results report. That is not a failed run. At a step ticket's tests-first commit the product as it
   stands on the base starts, and a missing route, a 404 or a missing element on the row's own page fails on its assertion, which
   is a red. One on the way to the row's promise, a door or an earlier step, is no red: the helper says `setup:`.
8. **The product's entry** (v0.26.10.24.2 R9), named by a setup pass before the builder starts on the first ticket: one file
   or command in the product that `start:` runs to bring it and its declared processes up, and `stop:` runs to take them down.
   It is the builder's to write and keep, no environment file: a new process goes there, with `start:` and `stop:` unchanged.
   Step 3's run at the product's first start waits until it first works.
9. **The test differences** (v0.26.10.24.4 R6): the record keeps every one in use, one `stand-in:` line each, in the report's form, below
   the head, with any set-up door (the door table in `SKILL.md`) and, for a door alone, the row or step that replaces it.
10. **Leaving cases out,** before the first rest chunk of a stage's full run (`p1cx`), when the record has no `leave-form:` line, and
    again when `run:` or the runner changes. Write the line, so that a case is left out when its name holds a left-out id with no
    letter or digit next to it. SELECTION goes where `run:` puts it: when leaving out needs another option than choosing, `run:`
    tells the two apart.
    Prove it once, in a throwaway clone, never pushed, whose tests are only these four, named as this project names its own: one of
    the row ROW-10; one of ROW-101; one of no row in the same file as ROW-10's and, where the runner has groups whose name its
    report does not write into the test's name, in a group named after ROW-10; one of no row in another file. Fill the form with two
    ids, ROW-10 and one no test has, and run `run:`: the other three run, and only ROW-10's does not. Then take the two of no row
    away and fill it with ROW-10 and ROW-101: nothing runs, and `run:` still writes its results report.
    A form that leaves out one case too many is never written: those tests would go unrun and the report read as whole. When no words
    pass, write `leave-form: none — <why>`: the whole suite runs, as before.

11. **Running named test files only,** when the record has no `split:` line, before the next long run, with one environment too, and again when `run:` or the runner changes. `run.sh` gives
    `run:` one more variable beside SELECTION: ONLY_FILES, test files of the checkout, one a line, which run alone, or NOT_FILES, those which do not run. At most one is
    set, and it narrows SELECTION, never widens it. Make `run:` keep to both, and each case of its report name its test file, as `file` or `classname`, by its path in the checkout.
    Prove it once, in a throwaway clone, never pushed, whose tests are these alone, named as this project names its own: a file whose name holds another's (`a`, `data`), and
    one name in two folders. For each file, ONLY_FILES with it runs it alone, and NOT_FILES with it runs all the others; then the same with two files in the list; then once
    with a SELECTION too; and with nothing left to run, `run:` still writes its results report, with no case.
    All of it held: write `split: files`. Else `split: none — needs <file>`, or `split: none — failed — <what>` (the forms: *When it runs*): each run stays in one piece and repeats whole. A test file that loads the machine on purpose goes on an `alone:` line:
    it runs last, once the run's other environments are down. When the project has scripts of its own that split a run, note in the record that they are no longer used.

12. **Test files side by side,** when the record has `split: files` and no `together:` line, before the next long run, as step 11, and again when `run:` changes. In a head run, a close's chunk and an agent's own run `run.sh` calls `run:` up to five times at the same
    moment in one environment, each with test files of its own (ONLY_FILES), a results file of its own and LANE, 1 to 5, the row's number, and each call runs its files one after another. A project whose own tool already runs several files at once keeps that:
    `together: none — its own tool runs <n>`, and nothing more of this step.
    - **What a file uses.** Write the `shares:` command. It runs in the checkout and prints a line for each test file it can tell: `<test file>`, a tab, then `nothing`, or the names of what it uses with a space between, or `everything`. It
      follows a test file into every helper it uses, and names each thing that two tests at the same moment would fight over: a fixed address, port, file or name, one store or queue, one account. The names are yours. Easily
      missed: a folder of sign-ins that several files write, and a key stored in the product that all share. `everything` is a file that lists or counts all processes, ports or stored records, restarts or stops the product, sets the clock,
      loads the machine on purpose, or changes a setting all share.
      **`nothing` only when the command knows everything the file uses:** it holds a list of the helpers, packages and programs you have looked at, and a file that uses one not on it, or in a way it cannot follow, gets no line. **No line means that
      the file runs by itself.** Where you are in doubt, no line: a shared thing that nobody names lets a test pass that should fail, and nothing in that run shows it. A test's own note, `shares: everything` or `shares: <name>`, adds; it never takes away what
      the code shows. Then read 20 files by hand against its answers, those marked `nothing` first, and put right what you find. It ends within two minutes.
    - **No trip.** Two calls of `run:` at once must not trip over each other: each keeps its reports, caches and temporary files in a folder of its own, by LANE. See to it in your own files, which `run:` calls, and hand LANE to the tests. Prove it before anything else: two
      calls at once in one environment, with two lists of files, each leave a whole report with their own files' cases and nobody else's, twice over; and a call to which nothing is left still writes its report, with no case (step 11). Where only a file of the product's repository could change
      it, write `together: none — needs <that file>` and name it in your return, for a task of the dev side; you never edit the repository. A helper that can hand two tests the same port is named in the return, for the next test author's pass, to take it from a range of its LANE; until then its files share the name `port`.
    - **Measure.** Every run of this step, Pick's proof too, goes in step 3's one engine alone. The measured selection (step 3) once more as an own run, `run.sh start --setup <the record> --here <a fresh clone of `repo:`, which holds the reports, at the commit of the last report that has this engine, or of the last report when none has; with no report made with the product running, at the head where it first starts, and before that this step waits and writes no `together:` line> --select "<…>" --whole --together 5`: the flag makes rows whatever the time and with no `measured:` line. This run
      comes first, on a new computer too: the times are read from the reports on GitHub. The result must say `rows: 5`, as many as you asked, with no `not whole`: a number that never ran proves nothing. Only when it made fewer, or none, and a file of the selection that `shares:` sorts and does not call
      `everything` has no known time (the run folder's `shares` and `secs`) is it made once more, once: the first has then given the times. Fewer for any other reason: that number is the most there is, so go on with it; with no two rows, `together: none — failed — <the result's why>`, or `needs <file>` where one file is why.
      After `the record's shares: …`, mend the command, after `not whole` or `its rows gave no whole report`, mend and prove *No trip* again; then make the run once more, and a second time, `together: none — failed — <why>`. `measured:` is written from the run in rows.
      **Compare** each case with the newest report that has it in this engine. Its file runs once more, all such files in one run one after another (`--whole --together 1`, `--select` their rows, or the whole selection when no report has this engine), when the case ended otherwise, is in no report, is missing in the new run, or did not pass: that result is then the one to compare with.
      Where the first run made no rows, its results are the ones to compare with. For a case that ended otherwise in rows, its file gets a name or `everything`, and the run is made once more; a second difference, `together: none — failed — <what differed>`.
    - **Pick.** The number of environments stays, or, when this was step 3's measure too, is picked first, from this run's peak. The highest number, 5 down to 2, whose peak memory fits in all of them with 2 GB free; with `environments:` over 1, step 3's proof again, overlapping, at that number. Write `together: <n>`, and the new peak in `measured:`. When none fits, `together: none — memory — <why>`.
    - **Looked at again** for a result's `sort due:` or a `shares:` that failed: answer for each file the run folder's `unsorted` names, `everything` when you cannot tell, so the same files never call twice. For `not whole` or `its rows gave no whole report` in two long runs one after the other: prove *No trip* again, from what the run folder's `log` says of those rows. A file you mend that the work folder's `again-seen` names has its line taken out there.

## The record

`dev-setup.txt` in the work folder; run.sh's runs live beside it. Its head is one `key: value` a line, read by run.sh,
which will not run without the first seven keys. Each command runs in the clean checkout, or the builder's clone, under `sh -c`.

```
repo: <the code repository's clone address>
engines: <engine> [<engine> …]             the primary first
environments: <n>
max-environments: <n>                      optional, 3 when absent (v0.26.10.28.2, R1): at most this many test environments up at once on the
                                           machine, counted across every agent and builder of the dev side, whatever its work folder, the deployer's
                                           live instances among them; run.sh's runs wait for a free one, a staging run's chunk (--against) takes none.
                                           Set by whoever runs the dev side, as environments: is; a setup pass never raises it. The count is held in
                                           DEVAGENT_ENVIRONMENTS, ~/.devagent/environments when unset, the same folder for every agent on the machine
case-limit: <seconds>
start: <command>                           returns once the environment is ready; sees NO_PRODUCT
stop: <command>                            takes down all that start: started
run: <command>                             runs ENGINE and, in the runner's own syntax, SELECTION (empty for all), each
                                           case stopped at CASE_LIMIT, and writes its results report to RESULTS, each
                                           failure's message beginning with the assertion's own line, its traceback in the text,
                                           and lets a case's own `covers:` lines through to its output. LANE, 1 to 5, tells calls at one moment
                                           in one environment apart (step 12)
select-form: <the runner's words>          how to name cases, with <words> where the names go, quoted as the runner needs: a dev manager gives the names alone
leave-form: <the runner's words>           how to leave cases out, with <words:JOIN> where the names go, JOIN what stands between two of them, so <words:|>
                                           gives ROW-1|ROW-2; or `none — <why>` when the runner has no such words (step 10)
environments-held: <why>                   only with environments: under 3 (step 3): `cap`, `memory — <why>` or `failed — <what>`; read by dm.sh and run.sh, so that no pass is asked for in vain
split: files                               or `none — <why>` (step 11), <why> in one of the forms of *When it runs*: `run:` keeps to ONLY_FILES and NOT_FILES, and each case names its test file; so
                                           run.sh may spread one run over up to 3 of `environments:`, and after a change to test files alone run those alone
alone: <test file> …                       optional: files that load the machine on purpose, run last, beside no other environment of the run
together: <n>                              or `none — <why>` (step 12), <why> in the same forms, or `its own tool runs <n>`: 2 to 5 rows of test files side by side in one environment, in head runs, close chunks and own runs
shares: <command>                          with together:, what each test file uses: `<test file>`, a tab, then `nothing`, names, or `everything`; a file with no line runs by itself
entry: <file or command>                   the product's entry (step 8); the builder's own runs need it
services: <command>                        optional: prints a line for each service that died, with its exit code, as
                                           `<name> died … exit <code>`, nothing while all live. 137 means memory
free-memory: <command>                     written with measured:: prints the MiB free now, for run.sh's memory admission
measured: <cases> <peak MiB> <UTC>         written by step 3
leftovers: <command>                       optional: prints what is still up of this run's RUN_ID, nothing when clear
logs: <command>                            optional: prints the environment's log lines with their times and each
                                           service's end state; it runs before stop:
silent-seconds: 1200                       optional, as are the next three: the limits, at develop's values
startup-seconds: 3600
run-seconds: 86400
service-seconds: 15
host: <platform>                           0.26.11.1.1 (R1), the deployer's, all optional: the hosting's platform: word, which turns on deploy.sh's
                                           hosted mode; with none, staging, the rehearsal and production are local copies, for a test
staging-address: <address>                 the hosted staging's, http:// or https://; production-address: <address> the hosted production's
production-address: <address>
host-login: <command>                      exits 0 while the host's tool is logged in, printing nothing secret; run before any hosted step
deploy: <command>                          deploys the checkout it runs in to TARGET (staging or production) on the host
host-down: <command>                       (FB-2 A4) optional: stops the hosted staging (TARGET=staging, BASE_URL its address), deleting no data;
                                           a take-down okay runs it, and with none a hosted staging is not taken down
production-logs: <words>                   where production's logs are read on the host
ready: <command>                           optional, with host: alone: the host's own readiness wait, used from inside the team's private
                                           network: exits 0 once the hosted instance is up; deploy.sh runs it once in the instance's checkout,
                                           bounded by ready-seconds:, in place of its web check, and on a rollback's or restore's wait. A
                                           staging or production reachable only inside that network needs DevAgent to run on a machine inside
                                           it, and the walk needs the machine ViD runs on to reach it (for example through the network's VPN):
                                           a hosted address that gives the deployer's machine no answer is a stop on the okay, its question
                                           naming the address, as a missing resource is, never a ready: line
infrastructure: provided                   optional, with host: alone: the team's own infrastructure code owns the base of staging and
                                           production, and a deploy only releases onto it; deploy.sh refuses any other value
resources: <command>                       needed with infrastructure: provided: exits 0 while every resource the team's infrastructure
                                           provides for TARGET exists, changing nothing and printing nothing secret; run after host-login:
duty: <duty> — done|not needed|not done — <words>   (R3) one a duty of the okay, as the set-up stands when the deploy starts
seam: <row> real                           (R4) or seam: <row> stand-in — <why>, one a row of the staging okay's outside-service rows: line
kept: <command>                            (R5) the rehearsal's check that permanent records survive the migration: sees DUMP and DATA_DIR,
                                           prints kept: <table> — <n> rows or kept: none — <why>, exits non-zero on a row lost or changed
```

Below that head, in plain words: what was found and the choice, with why; how the environment starts and stops; how the
tests reach the product and read each fake; which fixtures must not change; how the product's processes start; the
measure, pick and prove figures, or the reason for one environment; the questions of step 4, each with its default.

## Return

The record's path and at most 10 lines: the choice, the engines, the environments, the leave-form, or why none, the split, or why none, the rows (`together:`), or why none, and anything left to ask, a line each with its default.
Hand back only once every run you started has ended, waited on with `run.sh wait`; a run you give up on, stop with `run.sh stop`.
Your hand-back never says you wait on work of your own (FP-P4 §5).
