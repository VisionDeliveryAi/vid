# VID records — the contract a reader relies on

records: 51

This file lists every record a reader outside VID may rely on — a viewer,
a script, a person — with its path, its writer, when it is written, its
fields and, where it has one, its grammar version. The reader reads files
only; it runs no VID command, so nothing here is command output. What is
not listed is VID's own working state and may change without notice.

**The version.** `records: <n>` covers two sets of writers:
- a project's `checks/` — the courts, the hooks and the helpers. Its
  version is `checks/records-version` (a `Purpose:` line, then
  `records: <n>`), copied at init and at every refresh of `checks/`; a
  project without the file predates this contract;
- the plugin's skills and hooks. A verb's version rides its
  `stage … state=start` event as `records=<n>`; a hook's lines carry the
  plugin's version on the session's `vid=` (version 9, below).

After a plugin update without a `checks/` refresh, a project's files can
mix two versions; those two fields say which lines came from which. **The
version rule:** a change to any documented file, field or event raises
`records:`, and the CHANGELOG names it.

**Version 2 (v0.9.6) only adds to 1.** Every file, field and event of 1
keeps its name, place and meaning, and a reader of 1 keeps working; what 2
adds is marked *(2)* below. `records=` on a stage event names the version
of the records THAT verb writes: vid-develop writes `records=10` (from
v0.9.7.0.7; `records=8` from 0.9.7.0.4, `records=7` under 0.9.7.0.3, `records=6` under 0.9.7.0.2, `records=5` under 0.9.7.0.1, `records=4` under 0.9.6.2, `records=3` under 0.9.6.1,
`records=2` under 0.9.6), and
vid-deploy `records=4` (from v0.9.6.2), and vid-fix `records=10` (from
v0.9.7.0.7; `records=8` from 0.9.7.0.5, `records=7` from v0.9.7.0.3, `records=1` before); the other verbs write exactly what
they wrote under 1 and keep `records=1`, which stays true.

**Version 3 (v0.9.6.1) only adds to 2**, the same way: what it adds —
the selected close and the checkpoint, their receipts and `kind=`,
`step-start base=`, `step-closed`, `checkpoint`, `.vid/close/<slice>.rows`
and the close's lines in a slice section — is marked *(3)* below. Under a
develop run, a row's result stands until its own test changes (a changed
line naming the row, or inside the block of a case it ran), it is
amended, or a newer receipt shows it otherwise; a reader that recomputes
row states from receipts orders them by the commit each tested.

**Version 4 (v0.9.6.2) only adds to 3**, the same way: what it adds — the
run id (`.vid/run`, `run=` on a stage start), the session and agent
events, the plan decisions (`.vid/plans/decisions/`, `decision=` on
`plan-change`), the `refused` event and `by=` in `.vid/hook-times`, the
deploy gate events, the export (`.vid/exports/`) and the grade header's
`graded:` and `dirty:` — is marked *(4)* below. **The one change in
place:** `checks/event.sh` now writes at the run's home — the worktree
holding `.vid/RUN-STATE.md`, named by a builder worktree's `.vid/home` —
not in the current directory; a builder worktree's events, which landed
in its own `.vid/` where a reader of the home did not see them, now land
at the home.

**Version 5 (v0.9.7.0.1) only adds to 4**, the same way: what it adds —
the `ledger-run` role values `test-author` and `testenv`, and `role=-` on
a run outside a develop run that names no role; and `checks/plan.sh
home-of`, the one way the home is found, which adds the live run among the
repository's checkouts to the lookup — is marked *(5)* below. A reader of
4 keeps working: `role=` was already an optional field.

**Version 6 (v0.9.7.0.2) only adds to 5**, the same way: what it adds —
every test run inside a develop run is a request with a ticket; the
`ledger-run` request fields (`request=<ticket> type=<type> rows=<n>
estimate=<s> cap=<s> [expect=<s>] [no-history=<n>] [capped=yes]
[outside=<n>] why="<line>"`), `form=legacy` on a plain run outside a
develop run, the `role=orchestrator` value, and the `.vid/requests/`
folder — is marked *(6)* below. A reader of 5 keeps working: every new
field is a key it may skip, and `why="…"` is the last field before
`at=`.

**Version 7 (v0.9.7.0.3) only adds to 6**, the same way: what it adds —
the test analyst's two events, `analyst-due` (written by `checks/test.sh`
at a request's completion) and `analyst-done` (written by the conductor,
vid-develop or vid-fix, when the analyst returns), and the `analyst due`
lines of a request's `result` — is marked *(7)* below. vid-fix now
stamps `records=7`, since it writes `analyst-done`. A reader of 6 keeps
working: two new event types and new lines at the end of `result`.

**Version 8 (v0.9.7.0.4) only adds to 7**, the same way: what it adds —
`verdict`'s optional `scope="<question>"`, `reissued`'s optional
`rounds=<N>`, and the held reasons `scope` and `rounds` — is marked *(8)*
below. vid-fix wrote neither field and stayed at 7 under 0.9.7.0.4;
from v0.9.7.0.5 it writes `records=8` — its graders get the `scope:`
sentence and it follows the shared recording and hold release
(`vid-verify`), so it can write both. A reader of 7 keeps working: both
are optional keys it may skip, and a held reason is a value.

**Version 9 (v0.9.7.0.6) only adds to 8**, the same way: what it adds —
`agent-start`'s `transcript=<the parent session's transcript>` — is marked
*(9)* below. **Hook lines and verb lines are told apart.** A stage
event's `records=` names what that verb's own text writes; lines written
by the plugin's hooks (`session`, `agent-start`, `agent-stop`, `died`)
carry the plugin's version on the session's `vid=`, and a reader takes an
optional field by its presence, as every version only adds. So no verb's
stamp changes: vid-develop and vid-fix both stay at `records=8`, since
neither writes the field itself; a project's `checks/` is 9, the version
develop's start requires, since it needs the observer that reads it. A
reader of 8 keeps working: one more field, taken by key.

**Version 10 (v0.9.7.0.7) only adds to 9**, the same way: what it adds —
the `build-cost` event, the hand-back file `.vid/briefs/<N>/<role>-<n>.return.md`
and `.vid/budget`'s `builder-context-tokens` — is marked *(10)* below.
vid-develop and vid-fix both write `records=10` and stop on a `checks/`
below 10: their builders and fixers hand back through `sh checks/brief.sh
return`, which writes the event. The context net's once-only marker,
`.vid/net.<agent id>`, is the plugin's hook's file, as version 9's debt
is. A reader of 9
keeps working: one more event type and one more file, both optional.

**Version 11 (v0.9.7.0.8) only adds to 10**, the same way: what it adds —
a queued request's `holders` file and the `slot-reclaimed` event — is
marked *(11)* below. Both are `checks/test.sh`'s own, so no verb's stamp changes: vid-develop and vid-fix
both stay at `records=10` and stop on a `checks/` below 10. A reader of 10
keeps working: one more file in a request's folder and one more event
type.

**Version 12 (v0.9.7.0.9)** changes the watcher's records; what it adds or
changes is marked *(12)* below. It adds `.vid/observer.pid`,
`.vid/observer.log`, `.vid/observer.lock` and `.vid/observer.start` (the
watcher loop develop starts, and the tick's lock); `.vid/observer.state`
carries `tick <epoch> <home>` and the loop's `loop <token> <home>`, and no
longer a `notifier` line; the observer's notices are heartbeat lines
`observe: notice — <text>` in place of `notify — …`, since nothing is sent;
and `.vid/budget` loses `progress-notify`. vid-develop writes `records=12`
and stops on a `checks/` below 12: it calls `sh checks/observe.sh start`
and `sh checks/test.sh analyst-due`, which only a 12 `checks/` has.
vid-fix calls neither and stays at `records=10`, stopping below 10 — the
minimum follows each verb's own writers and readers. A reader of 11 keeps
working: a notice line is an `observe:` line, a missing key is a key it
skips, and nothing it read is moved.

**Version 13 (v0.9.7.0.10)** changes when a request's run writes and
what it records; what it adds or changes is marked *(13)* below. Inside a
develop run a pass is published before its teardown, so a `ledger-run`
event's `seconds=` no longer holds the teardown; each teardown is its own
`teardown` event, a failed one `teardown-failed`; a request's `result`,
`exit` and final `state` are written when its last pass is published,
while its run folder and slot are still held (the ticket's `run` names
the folder). Each pass published inside a develop run adds `overhead=`;
the ticket's `request` adds `teardown=`; a request whose inline pass
spent over 120 s outside its cases keeps its test environment's
`timeline.log` in the ticket, and nothing becomes due for it.
`.vid/budget`'s proof becomes `testenv=proved harness=<hash>`: a bare
`testenv=proved` reads as proved on no known harness, so admission uses
one environment until the test-environments pass proves again. The
harness upgrade's states are `harness-upgrade` events. vid-develop writes
`records=13` and stops below 13: it calls `checks/harness.sh rules`,
which an older `harness.sh` ignores, passing silently. vid-fix calls
nothing new and stays at `records=10`, stopping below 10. A reader of 12
keeps working: three more event types, one more field taken by key, a
proof line read by its prefix, and a `ledger-run` without
`teardown=failed` inside a develop run — a reader that summed `seconds=`
as the run's whole time adds the `teardown` events' seconds.

**Version 14 (v0.9.7.0.11)** changes what a request's reports credit and
what a run keeps; what it adds or changes is marked *(14)* below. A
request's report carries `<report>.rows`, the rows the request was
frozen with, and credits only those (`sh checks/evidence.sh credit`); a
report reaching rows outside them is kept, its `ledger-run` carrying
`outside=<n>` and its result `outside n=<n> rows=<…> — not credited`. A
run whose stack loses a service while the tests run is stopped:
`ledger-run … report=none status=130 … stopped=service:<name>`, the
ticket's `stopped` and the result's first line naming the cause. Each
pass keeps the ticket's `services.<pass>.txt` and `timeline.<pass>.log`
(the latter replacing 13's `timeline.log` and its threshold). The harness
gains rule 4: `x-vid-harness`'s `case-limit: <seconds>` and `rules: 2`.
`harness-upgrade` events carry `target=<n>` (none reads as 1);
`analyst-done` may carry `owner=no`; a `.vid/hook-times` line written
from another checkout lands at the run's home with `checkout=<name>`.
vid-develop writes `records=14` and stops below 14: its upgrade step
reads `harness.sh rules`' targets and `rules: 2`. vid-fix stays at
`records=10`. A reader of 13 keeps working: new fields taken by key, new
files beside the old, and an outside report that is now kept — a reader
crediting a report's rows reads its `.rows` first.

**Version 15 (v0.9.7.0.12)** adds the close batch; what it adds or
changes is marked *(15)* below. A close is one request with `batch=yes`:
its ticket keeps the groups it was asked with, the `batch` record, the
`frozen` inputs, the `layout` of its chunks and the `receipts` they
published; each chunk is a sub-ticket `<ticket>/chunks/<n>/` with its own
control files, and its retry `<n>-retry`. A chunk's run writes
`request=<ticket>/<n>` and `batch=<ticket>` in its `ledger-run`, and its
analyst dues are keyed `request=<ticket>/<n>`. The batch ends with a
`close-batch` event; the claim by batch writes `step-closed … batch=`.
`close-rows` prints each row's `sets=` and `phase=`; `.vid/budget` may
carry `chunk-seconds`. A checkpoint's receipt carries its population in
its `.rows`, and checkpoint 2 is due at two thirds whatever checkpoint 1
found. vid-develop writes `records=15` and stops below 15: its close
writes groups and claims by batch. vid-fix stays at `records=10`. A
reader of 14 keeps working: a new event type, new fields taken by key, a
ticket folder holding sub-tickets, and `required` lines whose `set=`
became `sets=`.

**Version 16 (v0.9.7.1)** adds agent cost; what it adds or changes is
marked *(16)* below. A builder's or fixer's brief carries its attempt id
(`try:`), its branch and its return path; `try=` rides its tickets, their
`ledger-run` events and its job. A ticket may end `cancelled` (its
`cancel` mark, `pid-start` beside `pid`; `wait` exits 77). New files: a
continuation package `.vid/continuations/<step>/<try>/`, a Codex builder's
job record `.vid/jobs/<try>` with its `.events`, `.final`, `.err` and
worktree `<try>.wt`, and an agent's detailed report
`.vid/briefs/<N>/<role>-<n>.report.md` beside its return. `.vid/budget`
may carry `builder-tool=`, `codex-model=` and `codex-effort=`. New events
are below; `build-cost` gains `tool=`, `model=`, `effort=` and
`brief-bytes=` and is written for every role, and `brief-written` records
each brief's size. vid-develop and vid-fix write `records=16` and stop
below 16: they spawn by agent type, pass the selection, and hand back
through `return --agent`. A reader of 15 keeps working: new event types,
new fields taken by key, new files beside the old, one more terminal
ticket state.

**Version 17 (v0.9.7.2)** adds breadth first, the owner's strategy; what
it adds or changes is marked *(17)* below. RUN-STATE may carry
`strategy:`; a plan step line may end `| kind: hardening`, and the plan
block may carry one `protected:` line. A plan change may be `what=edge`
and carry `not-needed-by=`; a strategy decision is kept beside the plan
decisions. `.vid/budget` may carry `builders-target=`. New events:
`strategy`, `step-done` (a stamp), `step-rows-passing`, `deferred` and
`deferred-resolved`; `refused` gains `by=graded`. The progress table's
"Done" row is named "Passing" and gains the Debt and Builders-at-once rows
(and three shown only when they apply). vid-develop and vid-fix write
`records=17` and stop below 17. A reader of 16 keeps working: new event
types, new fields taken by key, a new last column in the plan's parsed step
lines; RUN-STATE without `strategy:` is depth first, as before.

**Version 18 (v0.9.7.3)** adds agent cost, part 2; what it adds or changes
is marked *(18)* below. A DECISIONS.md line may carry a label after its
`enforced:` field — `| applies-to: <ids and codes>` or `| scope: project`
— and the commit hook refuses a new or changed line with neither (a line
changed only in its label is judged by that rule alone). New files: the
labelling pass's `.vid/briefs/labels-<n>.md` and
`.vid/decision-labels.proposed`; a refused commit's
`.vid/refusals/<attempt>/`; the self-test certificate,
`<git common dir>/vid-selftest/<key>`, shared by every checkout (it
replaces `<git dir>/vid-memo/selftest`; not written from 0.26.10.12.1). New events: `decision-labels`
and `court-refused`; `refused` gains `by=decisions-label`. New lines in a
request's `result`: `retry: --expect <s>` and `build failed: no test ran —
…`. The progress table gains a Refused commits row and
`builders <n>` per tool. vid-develop and vid-fix write `records=18` and
stop below 18. A reader of 17 keeps working: new event types, new fields
taken by key, new files beside the old.

**Version 19 (v0.9.7.4)** adds the delegated mark; what it adds is marked
*(19)* below. New event: `delegated`, written by `sh checks/metrics.sh
delegated --answer <A-id>` for an answer VID wrote under the owner's
delegation. The project viewer (`/vid view`) writes only its own files,
outside the project (below, "The viewer's own files"); they are not
project records. vid-develop and vid-fix write `records=19` and stop below
19. A reader of 18 keeps working: one new event type.

**Version 20 (v0.9.8)** adds test writing as a job; what it adds or
changes is marked *(20)* below. New events: `test-proven` (the proof's
attestation, or `result=inconclusive`) and `authority-kept`;
`amended` gains `by=obligation|fail-if`, `ledger-run` gains
`purpose=proof`, a `verdict` from a failed proof gains `proof=<receipt>`.
A receipt of a proof request is named `.proof.` where an
ordinary scoped one is `.live.`, its `.tree` carrying `purpose=proof`: it is
no ordinary receipt and nothing credits it. New files: `.vid/test-lessons.md`;
a grader's patches, `.vid/briefs/<N>/grader-<n>.faults/`.
In a ticket's `services.<pass>.txt`, `ready-at=` is renamed
`kept-healthy-at=` (R17). The host's admission lock, `vid-host/admit.lock`,
is a symbolic link whose target text is `<pid> <start time>`; an older VID's
was a directory (R16). The progress table
gains a Test state row. vid-develop and vid-fix write `records=20` and stop
below 20. A reader of 19 keeps working: new event types, new fields taken by
key, new files beside the old — and a `.proof.` receipt, read by name as a
scoped one, is the only record a reader of 19 could mistake: it names no
ordinary result.

Version 21 (VID 0.9.8.1, small fixes) only adds to 20. New events:
`selftest-retried` (a listed flaky case's one retry) and `agent-brief` (each
agent's brief at its first tool call, once: `.vid/agents/<id>.brief`).
`build-cost` and `agent-returned` gain `agent=`; `build-cost`'s `brief=` is
written relative to the home (an older absolute value is still read, up to
the next field); a cost with no transcript may carry the caller's total,
`source=agent-tool`. A red pass keeps `timeline.<pass>.log.gz`, its whole
log. A design pack may carry `design/screens/index.json` declaring `layout:
per-screen`. A ticket cancelled by its id (`cancel --ticket`) may carry an
empty `try=` on `ticket-cancelled`. A resume's re-entry page writes
`.vid/reentry-shown.<session>` and no re-read debt; only a compaction writes
the debt. vid-develop and vid-fix write `records=21` and stop below 21.
A reader of 20 keeps working: new event types, new fields taken by key, new
files beside the old; a relative `brief=` reads as the path it is.

Version 22 (VID 0.26.10.2, the viewer's architecture view) only adds to 21.
A decision's `applies-to:` label may name module ids of ARCHITECTURE.md's
module table (its Module column, a dotted label read as a path), beside its
row, requirement or screen items; the commit hook accepts them. An
INVENTORY.md `seam` row may carry `module: <module id>`, read by label.
Both are optional to write. A checks/ of 21 refuses a module item, so
vid-develop and vid-fix write `records=22` and stop below 22, and a
project's checks/ is refreshed before its builders write one. A reader of
21 keeps working: a label item and a seam field are taken by name.

Version 23 (ViD 0.26.10.3, amendments that don't wipe) only adds to 22.
A new event, `law-changed row= sha= item=`: post-commit writes it, in place
of `amended … by=fail-if`, for a row present at both commits whose own
obligation did not change but an item it derives from changed its
effective fail-if; such a row is **to confirm** (Readings, below) and keeps
its verdicts, attempts, holds, allowances and evidence. Post-commit's row
sets are `sh checks/inventory.sh impact`'s (`--detail`), the calculation
the owner's questions quote. From 23 post-commit writes `amended` only
`by=obligation`; an `amended … by=fail-if` already written keeps its
meaning: every reader still wipes on any `amended`. A new event,
`vid-finding`, beside a new file, `.vid/VID-FINDINGS.md` (ViD's own defect
log, from `templates/VID-FINDINGS.md`). The observer keeps
`.vid/observer.passing` and `.vid/observer.drop` and writes the drop
notice (`.vid/HEARTBEAT.md`). The progress table's Estimate leaves out the
rows to re-run and says so. A checks/ of 22 wipes where 23 puts a row to
confirm, and lacks `metrics.sh to-confirm` and `inventory.sh impact`, so
vid-develop and vid-fix write `records=23` and stop below 23. A reader of
22 keeps working: new event types and new files beside the old; a row a
reader of 22 counts as unchanged may be to confirm, which only completion
reads.

Version 24 (ViD 0.26.10.4, a test run stopped on silence) only adds to 23,
apart from what a run stopped by its watcher writes. A request's watcher
stops it on silence (no new output for `silence-minutes`, 20), a pass's
start-up past `startup-minutes` (60), or `run-limit-minutes` (1440) awake
— three new `.vid/budget` keys; the estimate stops nothing. The names stay:
`state` `capped`, `cap-hit`, `capped=yes`. `cap-hit` holds `reason=`,
`pass=`, `last-output=` and `at=` lines (before 24 a UTC time alone); the
result's first line says why; the capped `ledger-run` adds
`stop=silent|startup|limit`; `analyst-due … reason=cap` adds `stop=` and
`last-output=`; a request and its events carry `silence=`, `startup=` and
`limit=` in place of `cap=`, and the request's estimate start-up term moves
from `startup=` to `estimate-startup=`. New ticket files: `watch` (the
watcher's counts), `pass`, `compose.inline.err`, `svcout.<pass>`, and
`tests-at.<pass>` in place of `tests-at`. No longer written: `slept`,
`slept=`, `host slept …`, `retry: --expect …`; older tickets keep them and
are read as written. A new file, `.vid/decision-ids`, holds D-number
reservations (`checks/decisions.sh next`). vid-develop and vid-fix write
`records=24` and stop below 24: their agents reserve D-numbers through a
`next` a checks/ of 23 lacks, and a checks/ of 23 still stops runs at twice
their estimate. A reader of 23 keeps working: `capped` reads as before,
new keys are taken by name, new files sit beside the old; a reader of a
request's `startup=` reads the start-up limit from 24 on.

Version 25 (ViD 0.26.10.5, staged delivery) only adds to 24. A new law
file, `STAGES.md` at the project root (from `templates/STAGES.md`), the
stage cut: the cards, and its ```` ```vid-stages ```` block — the region
`checks/lawfiles` names (`STAGES.md vid-stages`). New events `stage-cut`,
`stage-closed`, `pull-forward` and `stage-deploy`; RUN-STATE's `stage:`;
a `## stage N <UTC>` section of `.vid/SLICE-REPORTS.md`; a request's
`stage=` (`--stage N`); the annotated tags `vid/stage-N`; `refused … by=`
gains `stages` (commit-msg), `stages` among the pre-commit courts, and
`stage` (admission). A project without STAGES.md writes none of them.
vid-develop and vid-fix write `records=25` and still stop below 24 — a
project without STAGES.md is unchanged by 25 — and a project holding
STAGES.md whose checks/ is below 25 stops: its stage court, `stages.sh`
and `metrics.sh stage-close` are 25's. A reader of 24 keeps working: new
event types, a new key and a new file beside the old.

Version 26 (ViD 0.26.10.6, the viewer's execution and economics) only
adds to 25. One new event, `usage`: each agent's, each Codex job's and
each run-manager window's tokens in four kinds that never overlap (fresh
input, cache read, cache write, output) with its model, so totals are
comparable and priceable. It is written by the plugin's
`hooks/record.sh` at SubagentStop (after `agent-stop`), by
`checks/job.sh run` (beside `job-exit`) and by `checks/brief.sh return`
(beside `manager-cost`). Nothing reads it but the viewer. vid-develop and
vid-fix write `records=26` and still stop below 24: no floor rises, and a
project without it reads "not recorded in kinds". A reader of 25 keeps
working: a new event type beside the old.

Version 27 (ViD 0.26.10.7, deploy to staging and deploy to production)
only adds to 26. New events `deploy-check` (`checks/metrics.sh
deploy-check --record`, one per target) and `stage-hold` (the owner's hold
after a stage: `checks/stages.sh hold`, and the stage close turning it
on); `stage-deploy` is now written by each target. A request's `--type
staging` (its `ledger-run` carries `type=staging`), and a request's home
outside develop's gate: whenever `checks/plan.sh home-of` resolves, a
request's ticket, its receipts (frozen, with `.tree` and `.cases`, named by
run id) and its events are at the home. The annotated tags
`vid/stage-N.k`; RUN-STATE's `run: stopped owner asked to hold after
stage N`; the `## deploy` section's first line. vid-develop and vid-fix
write `records=27` and still stop below 24 (25 with STAGES.md); vid-deploy
writes `records=27` and stops below 27 — its checks are 27's. A reader of
26 keeps working: new event types, a new value and new tags beside the old.

Version 28 (ViD 0.26.10.8, release B: stage 0, the standing staging
authorization, staging at each close, the viewer's stages) only adds to 27.
STAGES.md's `STAGE-0 | <name> | technical` line (stage 0, fed by `row:`
lines only; added or removed only by the commit creating STAGES.md);
ARCHITECTURE.md's ```` ```vid-hosting ```` block (where the product runs,
access recorded by shape only — `cli-login <platform>`, `env <NAME>` or
`none` — refused otherwise by pre-commit, `by=hosting-access`); RUN-STATE's
`stage: 0`; the event `staging-auth` (`checks/stages.sh staging-auth
on|off`); `stage-deploy`'s `staging=failed`, `by=` and `why=`; `stage-closed`
written for the final stage too, tagged `vid/stage-k`, with no next stage;
`stages.sh deploy --by develop`, `candidate --by develop` and `metrics.sh
deploy-check --by develop`; the setup hold — `stage-hold … words="staging
setup"`, RUN-STATE's `run: stopped staging setup after stage N` and its
release `stages.sh hold --off --setup`; a request's `--stage 0`. vid-develop
and vid-fix write `records=28`; their floors are unchanged (24; 25 with
STAGES.md) but for a project whose STAGES.md holds STAGE-0, which stops
develop below 28; vid-deploy and vid-stage write `records=28`, and vid-deploy
stops below 28. A reader of 27 keeps working: a new event type, new values
and keys, a new block beside the old. The viewer's contract moves to
`viewer-data 4` (adds `stages`).

Version 29 (ViD 0.26.10.9, the ticket planner with spec-only init) only adds
to 28. Init makes the spec only: its end event carries `made=spec`;
INVENTORY.md's owed class `spec-only` (details `first stage` and `ticket`);
the code skeleton's `skeleton` events, `checks/plan.sh skeleton` and
RUN-STATE's `plan: skeleton` (the gate off). Ticket mode: RUN-STATE's `mode:
tickets`; the stage names `plan` and `replan` (`replan`: old ticket mode, removed in 0.26.10.28.1; the gate on under them, and
admission reading ticket grades); ARCHITECTURE.md's ```` ```vid-code ````
block; ANSWERERS.md; `.vid/code/` (the read-only copy, not a record),
`.vid/tickets/` (`map`, `state`, `PLAN.md`, `pr-<n>/`, `commit-<sha>/`),
`.vid/replans/<round>.md` (these two: old ticket mode, removed in 0.26.10.28.1), `.vid/pages/`; CI receipts `<code
sha>.ci-<run>-<attempt>.xml` with `.cases` and `.rows` (no `.tree`) and
`ledger-run … type=ci`; the events `ticket`, `milestone`,
`publish-approved`, `copy-check`, `skeleton`, `red-observed`'s ticket-mode
form, `question … to=`, `stage-closed … source=ci`; a brief's `ticket:`,
`base:` and `return: pull request` and its `## 16 ticket`; the `vid-ticket`
part header and the `vid-return 1` block; the skeleton contract's artifact
name `vid-junit-<run attempt>`; `metrics.sh stage-close --ci`; outside ViD's
records, in the stand-in's clone, `.git/vid/` and the `Stand-in:` commit
trailer. vid-init, vid-develop, vid-plan and vid-replan (old ticket mode, removed in 0.26.10.28.1) write `records=29`;
develop stops below 29 only for a `made=spec` or adopted project (R5); the
other verbs keep what they write. A reader of 28 keeps working: new event
types, values, keys, blocks and files beside the old. The viewer's contract
stays `viewer-data 4` (a spec-only init's milestone reads "Spec ratified",
its kind `setup-done`).

Version 30 (ViD 0.26.10.11, the /vid add refresh) only adds to 29. vid-add's
start event carries `base=<HEAD, 12 hex>` and `records=30`; vid-develop's
completion grade reads it: while one or more `stage name=add state=start`
events come after the newest `completion unmet=0 strict-gaps=0`, it grades
the requirements those adds' appends add or amend and those of the modules
changed since the earliest such add's `base=`, with their declared
dependents. vid-add writes RUN-STATE's `stage:` when it opens a new final
stage after the final close. The other verbs keep what they write. A
reader of 29 keeps working: a new key on an existing event.

Version 31 (ViD 0.26.10.12, ticket-mode CI scope) only adds to 30.
ARCHITECTURE.md's vid-code block gains `run-full: <how the full run is
started>`, written by vid-replan from the skeleton's block (old ticket mode, removed in 0.26.10.28.1); the skeleton
ticket's return block gains `skeleton: run-full:`, required only of a
skeleton ticket that asks for it. A feature or fix ticket's section 16
gains `### CI scope` and its return block `ci-scope:`. The event
`run-full started` (`checks/github.sh run-full` (old ticket mode, removed in 0.26.10.28.1)); with `run-full:`, `ticket.sh
import --main` and `metrics.sh stage-close --ci` read only a run such an
event names. Without `run-full:` a project keeps
0.26.10.11's behaviour. The verbs keep what they write. A reader of 30
keeps working: a new key in a block, a new line in another.

Version 32 (ViD 0.26.10.24, the add guards) only adds to 31. The events
`step-resumed` and `overrun`; `refused phase=pre-commit by=no-plan-step`,
from `checks/plan.sh guard --paths -` (pre-commit rule 4e); `checks/plan.sh
run-start`, the place of the run's start; `checks/observe.sh notices`; two
`observe: notice — <text>` lines, the hand-back's (key `handback.<cksum>`)
and the overrun's (key `overrun.<ticket>`); a `| Notices |` first row in the
progress table. vid-add stops below 32. A reader of 31 keeps working: new
event types, a new `by=` value, new notice lines, a new table row.

Version 33 (ViD 0.26.10.27.4, the ticket flow's files and fields) only adds
to 32: no file or field of 32 changes meaning. The Files section gains "The
ticket flow's files" — `.vid/tw/`, `.vid/decide/`, `.vid/results/`,
`.vid/round/` (local scratch, never saved), `.vid/plan/`, `.vid/code`,
`.vid/pages/`, `.vid/state-at` and `.vid/lock-session`, which the rebuilt
ticket flow writes and no version listed; the first mode's section keeps only
what is that mode's alone. The Events table lists the fields every writer
writes: the `ticket` event's asks (`kind=deploy|grade|close
state=asked`, `stage=`), `run … by=owner`, `progress … mode=tickets`, and
the ticket-flow events' fields their rows left out; a field no writer writes
is marked *(not written from <version>)*. `checks/selftest/cases/records-drift.sh`
now checks both ways, names and fields. The readers' gates stay below 32.
A reader of 32 keeps working: what 33 adds is documentation of lines
already written.

Version 35 (ViD 0.26.12.1.0 and the backlog release BL-B1 to BL-B6) adds to 34 and changes two files' fields, each marked where it is listed. 0.26.12.1.0 adds: *(FP-P1)* `.vid/tw/settings`' `title-rule:`, the backlog's `review:<p>` and `review-over:<p>` items and the read's `review` lines, the team plan (`.vid/face/team-plan.md`, `.vid/pages/team-plan.html`, `.vid/tw/team-plan-body`, the `vid-plan` branch's `TEAM-PLAN.md` and the export's link); *(FP-P2)* `.vid/lock-at`, `.vid/replaced/<time>/`, `.vid/landing/`, `.vid/landing.lock` (all never saved) and the event `land-recovered`; *(FP-P3)* `.vid/tw/out/`'s `note-<n>.md` and the log's `noted`, `.vid/plan/ready`, DECISIONS.md's `enforced: readiness <step>` decisions, `.vid/round/ready-due`; *(FP-P4)* `.vid/decide/step-holders`, the alarm `move-waiting`, the event `queue-closed` and `round-refused`'s `why=`. This release adds: *(BL-B1)* `.vid/next/proposal/REPLAN-PAGE.md`, `hash-parts`, `content` and `posts`, `.vid/next/listed-content`, `.vid/tw/took` (replacing `.vid/next/proposal/took`, retired); *(BL-B3)* a draft's `design/` and its design briefs under `files/`; *(BL-B4)* `.vid/next/slack-send/S-<n>`, `S-<n>.send` and `log`, `.vid/next/slack-names`; *(BL-B5)* `.vid/face/console.json` and `.vid/console.failed` (work in progress, not records), and `console`'s use of `.vid/face/plan.cache`. It changes, by BL-B1: `.vid/next/proposal/amend` loses the kinds `restated` and `quoted`, and `warnings` gains `held`; `.vid/next/team-answers`' `dropped` evidence is 12 hex of `dropped TAB <n> TAB <id>` (an older answer still covers its drop while its hash matches); `writer.sh due --why` no longer prints `why <n> writing -`. A reader of 34 keeps working but for those three, whose old values are no longer written.

Version 36 (the BL2 release, BL2-1 to BL2-5) adds to 35 and changes two files' fields, each marked where it is listed. It adds: *(BL2-1)* DevAgent's notes branch's `live.txt` and `runs.txt` and a run folder's `run.txt` (DevAgent's work folder, never posted), and `.vid/face/devagents/` (`watch-note.txt`, the read and its key, the bare `code.git`, one `<token>.json` per DevAgent, `why`, `ended`, `readat`, `run`, `shown`: a derived cache, never saved and never a source of any fact); *(BL2-3)* `.vid/tw/post-rules`, `.vid/tw/rules-src/`, `.vid/round/rules` and `.vid/round/rules-at` (never saved), the `.vid/tw/log` lines `listed` and `unlisted`, `.vid/plan/setup`'s key `post-rules`, and `next.sh`'s warning kind `rules`; *(BL2-5)* `.vid/design/canvas` and `.vid/design/rounds/<n>/request.md` and `reply.md`, and `.vid/design/` and, while a delta is open, `.vid/design-delta/` among the records `state-save` saves and `state-restore` brings back. It changes, by BL2-1: `.vid/face/console.json`'s `vid.devagents[]` entries gain `posted` and `read`, `file` is a view read from GitHub and the `why` texts change (the engineer's `.vid-watch/console.json` keeps its fields, with more in `agents`, `runs`, `counts` and `now`); by BL2-5: face.sh's table no longer holds the sitting `design-who`. BL2-2 and BL2-4 add none: BL2-2's kept results in the git folder's `vid-cache/` are scratch, not records. A reader of 35 keeps working but for `design-who`, no longer written.

Version 37 (the contracts release, CONTRACTS-1) adds to 36 and changes one line's field, each marked *(CONTRACTS-1)* where it is listed. It adds: ARCHITECTURE.md's `vid-contract` block (a law block, `checks/lawfiles`), which the ecosystem court checks with the `vid-ecosystem` block (its form; a block whose version no `provides:` or `consumes:` line of the file names; a block in a file with no `vid-ecosystem` block), each bad line printed `ECOSYSTEM  <path>:<line> — <why>`; `planner.sh check`'s four `provides` flags beside `pin`; and, in develop, `checks/incorporate.sh check`'s refusals of a provider row (`| origin: plan provides <id> v<n>`) as the door appends it. A pin naming no package has no pin row. It changes `.vid/round/eco`'s `eco-provides <id> v<n>` line: bare for a REQ row differing from its defined-at commit, as before, and carrying its why for each other reason. CONTRACTS-2 and BL3 add none. A reader of 36 keeps working: an `eco-provides` line with a why still names its interface and version first.

Version 38 (phase 1) adds to 37 and changes four files' fields, each marked *(phase 1)* where it is listed. It adds: *(AR-5)* DevAgent's work folder's `dm-folder-id` and `dm-claimed`, and *(TS-1)* its `dm-outcome.txt` (never saved); *(PB-4)* a run folder's `beat`; *(AR-5)* the claim commit on the notes branch, `dev notes — the name claimed`, and `dm-report.txt`'s two lines, `started over the copy of another work folder …` and `not saved: …`; *(PB-8)* `devagent/test-manager/run.sh`'s result `not pushed: vid-results/<id>: <the step>`; *(F-72)* `checks/github.sh rules-read`'s line kind `rules-trailer TAB <why>`; *(AR-8)* `.vid/` in the project's `.gitignore`, from `checks/eol.sh write`, and in `.git/info/exclude`, at `checks/connect.sh start` (no record of ViD's own). It changes: *(PB-9)* the watch board's `step:` lines gain `devagent:` and `waits:` at their end, and `.vid/face/console.json`'s and `.vid-watch/console.json`'s `board.stages[].waves[].steps[]` gain `group`, `devagent` and `waits`, their `after` naming only the builds-on steps not closed; *(F-72)* `.vid/tw/post-rules`' `trailer` rule gains a sixth field, the team's line; *(PB-3)* `.vid/round/ready-due` gates only the steps waiting on the owner alone; *(AR-5)* `live.txt`'s `state` line gains a fifth field, the work folder's id; *(AR-7)* the notes branch's `dev-setup.txt` loses its `host-login:`, `deploy:` and `production-logs:` lines. A reader of 37 keeps working but for a five-field `trailer` rule, which no publish takes now, and an `after` that named a closed step, no longer written. Phase 2 and phase 3 add to version 38 without raising it, each marked *(phase 2)* or *(phase 3)* where it is listed. They add: *(F-74)* the event `accepted-already ticket=<n> commit=<c12>`; *(AR-3)* `.vid/decide/incorporate/` and its files, saved and restored with `.vid/decide/`; *(F-70)* the `vid-hosting` block's optional `infrastructure: provided` line. They change: *(P1-2)* `.vid/plan/ready`'s `settled <step> <k> door <n>` may now be recorded while draft n waits, and `plan.sh ready` prints `waiting <k> door:<n>`; *(F-74)* `checks/decide.sh outside --already` writes the ticket's accepted-at line with no owner's words, and `checks/round.sh accept` its merges and merged-prs lines; *(P1-1)* `.vid/tw/post-rules`' `trailer` value is the team's line with any one non-empty part made `{issue}`; *(PB-12)* the authority bundle also holds the answers no `source:` cites whose `settles:` or `unchanged:` names one of the row's items or the row, so each row with such an answer gets a new digest, once; *(F-71)* the notes branch's `dev-setup.txt` also leaves out `resources:` and `ready:`. Phase 2's part 4 adds none. A reader of 37 keeps working; a reader of phase 1's 38 too, but for a `trailer` value whose `{issue}` stands for a part that is not a number marker, and an attestation made before the upgrade that reads `authority-changed` once for a row whose bundle gained such an answer.

Version 39 (0.26.12.11.0) adds to 38 and changes the fields named here, each marked where it is listed. It adds: *(the DevAgent messages)* `.vid/tell/` and its files, saved and restored with the records, `messages` in `.vid/face/list.json` and `.vid/face/console.json` once ViD sent one, and the owner's `tell-wait-minutes:` in `.vid/tw/settings`; *(the task tickets)* `.vid/tw/tasks/<key>.md`, the log's `kind=task` lines with `key=`, `serves=`, `to=`, `tooling=` and `adopts=`, `.vid/tw/adopts`, and `step=task` on the event `close-ticket-closed`; *(the okay's protocol)* `told`, `telling`, `task` and `shut` in a deploy's folder, `tooling` in a candidate's `withdrawn` and in `closed`, `.vid/round/unsaid` and the event `tooling-task`; *(DEVAGENT-COMMS)* DevAgent's `taken tell <k>` and `done tell <k>` lines and `down/<attempt>/held`, its `DM: taken` and `DM: done` comments, and `change: tooling` in a deploy's `report.txt`; *(RECORDS-REPO)* the log's `state-move`, `state-moved` and `state-cleared` lines, the old place's lock dated ahead, `.vid/next/papers/`, and the project's git settings `vid.copy` and `vid-copy`; `.vid/next/contract/<set>/`; *(SP-F70)* the post rules' `first-line` rule and `{vid-decisions}`. It changes: the registry issue's `devagent-form:` is 2; `state-repo:` is asked in both GitHub modes, the records' place then that repository; the events `stage-d1`'s and `stage-rh`'s `change=` also reads `tooling`; *(SP-F73)* a `faults/<row id>-<words>/` folder is another break of that row, and one that names no row is only said; *(SC-11)* a draft is stale only by a spec file changed since; *(DEVAGENT-COMMS)* a task merged with no decision is in `merges`, its issue closed. A reader of 38 keeps working, but for one that took every `published` line of the log for a plan step's ticket (`kind=task` is none), and a deploy report with no `product change:` line, which may hold `change: tooling`.

Version 40 (0.26.12.12.0) adds to 39 and changes the fields named here, each marked where it is listed. It adds: *(live panels)* ViD's console posted beside its records, `vid-state/console`, each DevAgent's view posted in the code repository, `vid-dev/view-<token>`, `.vid/console-at`, `.vid/console-post.failed`, `repo` in `.vid/face/console.json`, the watch folder's `cards-<UTC>-<pid>/`, `cardsDir`, `cardsMore`, `read/rsha`, `read/cpos` and `part/`, and a DevAgent's work folder's `view/`; *(PACE-TAB)* `pace` in `.vid/face/console.json` and `.vid/face/list.json`, and `.vid/face/pace.cache`; *(ADR-1b)* the events `architecture-due` and `architecture-read`, the question `own:<id>` with its folder `.vid/decide/queue/own-<id>/`, the answers' seventh column `form <n>`, and DECISIONS.md's `enforced: own:<id>`; *(PH-8)* `.vid/decide/outside`; *(P9-7)* `.vid/decide/changed-owed`; *(P9-12)* the log's `task-dropped` line; *(P9-4)* `.vid/plan/ratified-flags`; *(P9-5)* `.vid/next/proposal/hash-parts`; *(PH-6)* `dm-asked`; *(PH-4)* `left-out-files` and `left_out_files` in a share. It changes: *(live panels)* the paths in `.vid/face/console.json` are written from the project's folder, a stage's `n` is null when its name is no number, several stages may read `building` at once, and `.vid-watch/console.json` holds neither trails nor questions; *(PH-2)* a chunk's row with no case in the first report reads `not run`, not `failed`; *(P9-11)* a test's reason names each break it missed. A reader of 39 keeps working, but for one that read a card's trail in `.vid-watch/console.json`, or that took one stage alone for the one under way.

Version 41 (0.26.12.13.0) adds to 40 and changes the fields named here, each marked where it is listed. It adds: *(testing strategy, A)* the test author's `.vid/briefs/<N>/test-author-<n>.cases.txt` and `cases-<ticket>.txt`, copied into a run's folder and report as `cases.txt`, and the event `lesson`'s `kind=wrong`; *(testing strategy, B, I, J)* PRD.md's labels `together:` and `table:`, a `ROW-` row's numbered failures `Fails if (1) …; (2) …`, its fields `cases:` and `added:`, `inventory.sh`'s `over-six=`, and `inventory.sh notes`'s `GAP`, `OWED`, `NOTE` and `notes:` lines; *(testing strategy, D)* `.vid/decide/stage/<N>/<c>/lows` and its item `stage:<N>:<c>:lows`, the findings' answers in `.vid/decide/queue/answers` (`act`, `row`, `known`, `same`, `fix`, `into stage <M>`), and a draft landed by ViD, by the spec (`--by RM`, `drafts/<n>/byspec`, its commits' and plan change's words); *(testing strategy, G, H)* NOTES.md; *(TS-2 K)* `.vid/plan/later`, `.vid/plan/later-at`, `.vid/decide/requested-later-<n>`, the readiness read's `settled … later <row>:<parts>`, `noted-<n>.md`'s regression rows, and a `pr-*` evidence's `later` and `part` lines; *(TS-2 L)* `.vid/reviews/strength-read`; *(testing strategy, M)* a ticket's `## Read this first`, and the readiness read's finding kind `case` and its `applies` and `texts` lines; *(testing strategy, N)* `doubts-<ticket>.txt`, the grade report's `doubts.txt`, a builder's `up`, `up.n` and `answers`, the role `TR`, `.vid/decide/stage/<N>/<c>/slow` and the event `slow-tests`; *(testing strategy, O)* `.vid/decide/facts`, `.vid/decide/unmet`, the question `unmet:<row>` and `decisions-recorded`'s `fact=`; *(TS-2 O)* the disputed criterion — the question `Question: criterion —` in the state `to-read`, its key `<n>:g<row>`, the answers `loosen`, `stands` and `sent-back`, `.vid/decide/queue/dispute/<n>-<k>`, `queue/recommend`'s fourth column, `.vid/decide/requested-dispute-<n>` and the evidence's `disputed:` lines; *(testing strategy, P)* a stage candidate's `facts.txt` and its report's *How it went*, the evidence's `retested-why:`, and `accepted-at`'s `open=<n>`; *(TS-2 amendment 1, P)* `.vid/decide/asks` and the fifth number of `facts.txt`; *(READ-DELTA)* `.vid/round/kept/`, never saved. It changes: *(TS-2 F)* in GitHub auto a pull request's first decision with the sort read holds `request <row> — …` and `requests open — …` and reads `not yet` once, its `pr-*` evidence holds `request:` and `case` lines, and `.vid/decide/requested-step-<n>` is written there too, with the pull request's head; *(TS-2 amendment 1, S)* a row `evidence missing` for missing proof ends with ` — also: <reasons>`, which `rows/<row>.txt` leaves out; *(testing strategy, P)* the completion report's part 4 is *What is proved, and where*; *(testing strategy, D)* `publish-approved`'s words may begin `ViD, by the spec: `; *(testing strategy, A)* a `lesson` line's words may begin `refused a right product: `; a row whose test field is `owed: owner-decision …` with no line in `.vid/tw/log` is left out of every ticket until it is answered; a ticket writing's `qhash=` covers its *Read this first*. A reader of 40 keeps working, but for one that took `requested-step-<n>` for GitHub manual's alone, a `pr-*` evidence for holding no `request:`, `case`, `later` or `part` line, an `evidence missing` line's text whole, `accepted-at`'s `at=` as the field after the head, the completion report's part 4 as it was, a `publish-approved` or a landing's words as the owner's always, or a question of the owner's list as one the owner was asked.

Version 42 (0.26.12.14.0) adds to 41 and changes the fields named here, each marked where it is listed. It adds: *(SPEC-ON-GITHUB)* the spec's home on GitHub and its branches, `spec-home:` in `.vid/tw/settings`, the log's `spec-home` line, `home.head` in the saved records, `.vid/tw/in-charge`, `.vid/tw/home-first`, `.vid/home-at` and `.vid/home-claim` (both never saved), `vid.login` in the project's git configuration, `copy held`, and a commit's last line `Said-by:`; *(TECH-DESIGN)* in `.vid/plan/ready` the finding kind `design` and the lines `looked`, `.vid/next/designs`, `proposals/`, BASELINE.md's `- Needs a technical design:` and `- Has a technical design:` lines, and the `design` lines of a stage candidate's `facts.txt`; *(CONTRACT-DOC)* the log's `contract` line; *(PT-14)* `.vid/decide/queue/unsaid`; *(PT-21)* a question taken back, `answered` with no line in `answers`; `.notes.why` and `dm-claimed`'s three lines in a DevAgent's work folder; and the warning kind `blocked-by` of `checks/next.sh`. It changes: with a home in use the saved records hold no `home.bundle`; a fact's line in `.vid/decide/facts` stays `owed` until the spec that holds it is saved; a draft landed by a yes given in the owner's place, or by a stand-in, says so in its commits and records and no longer names the owner; *(FX-27)* on a fix or reached ticket the status counts a row once it was decided after the ticket was published. A reader of 41 keeps working, but for one that took the saved records for holding the spec always, every line of `.vid/plan/ready` for a readiness finding, a landing's `Owner:` words as there always, or an `answered` question as one with an answer on record.

Version 46 (0.26.12.17.0) adds to 45 and changes one event's fields, marked where it is listed. It adds: `.vid/decide/slow-files`, `slow-files:` in `.vid/tw/settings`, `.vid/decide/waiting` and `.vid/round/tried`. The event `slow-tests` names a step or a stage and its count of files; a stage's `slow` file is written and read no more.

Version 47 (0.26.12.18.0) adds to 46. In a spec, only where PRD.md's header holds `detail:`: *(SPEC-DETAIL)* the header lines `detail: normal | cautious` and `users:`, an item's own `detail: <mode> — <why>`, in NOTES.md a line's `score:` and the ends for what is left out, accepted or shown by another test, and in INVENTORY.md a case's marks `[<n>] control:`, `-> own result`, `disable:` and `proved-red:`. A spec without that header is read as before. In a DevAgent's work folder: *(VID-98)* a run's `measure` and `times`, and the fields of `measure` after a `runs.txt` line; *(VID-97)* a run's `together`, `shares`, `rowable` and `unsorted`, and `again-seen`. Outside every project, for the person on this computer: *(VID-88)* `${XDG_CONFIG_HOME:-~/.config}/vid/update/`, whether ViD may update itself and what it last looked at (`checks/update.sh`).

Version 51 (0.26.12.22.0) adds to 50 and changes the fields named here, each marked where it is listed. It adds: *(REQUIRED-STEPS)* `readings=1` on vid-init's start, `.vid/readings/` (`issued`, a folder for each round of briefs, `for-<pass>.md`), `.vid/asked`, and the event `stage-0`; *(YES-ASKED)* `yeses=1` beside it, `.vid/face/put`, `.vid/face/late` and `.vid/face/plans`; *(APP-SAYS, YES-ASKED)* `.vid/pages/cuts-tests`, the tests of the plan recommended and of the approved list, and each plan of stages shown; *(RUN-FIXES)* `.vid/round/walk-told`. It changes: `.vid/face/agreed` may hold `plan` lines, the plan of stages the owner agreed to; a `strength` or `merge-review` report opens with its reader's own `read:` line, and `.vid/reviews/strength-read` with a `read-by` line for each report kept; *(RUN-FIXES)* the progress lines `done: <time> | stage <n> closed`, and a `stage:` line may end `; not walked`; *(FINISHED)* a row a person has signed has the state `signed`, with ` · signed S` in the rows headline and the line `closure signed` where there is one, and `step-closed` has one line for each step of a claim by batch, an older line for several being completed once; `.vid/reread-owed.<session_id>` is not written in ticket mode while no stage is open. An init begun by an older ViD carries neither `readings=1` nor `yeses=1`, and is asked for neither. A reader of 50 keeps working.

Version 50 (0.26.12.21.0) adds to 49 and changes the fields named here. It adds: *(AUTO-START R11)* `.vid/results/speed.txt`, what each DevAgent's reports say of its two speed features and of the time their runs took, seven columns, and `.vid/results/speed-said.txt`, what was said of each last; *(AUTO-START R10)* in a close's folder, `.vid/decide/close/<step>/<k>/`, `engines`, the names the owner gave, and `drop`, the ask to come until its issue is edited; *(R9)* the fifth field `auto` of a line of `.vid/decide/queue/own`, the one offer of automated mode; in a DevAgent's work folder, none saved to its notes but `dm-report.txt`: *(R1)* `speed`, `speed.kept` and `speed.tries`; *(R8)* `dm-tlim`, its start, its job note, its limit and whether its end was told; and `dm-report.txt`'s lines `stops-soon <minutes> — …`, `time-limit: …` and `#<n> is accepted and could not be merged beside other work: <why>`; *(INIT-FIXES-6)* `.vid/tmp/`, the passing files of helpers and the copies a stage plan is tried in, in no commit, export or share, and `design/CHANGES.md`, the changes to drawings the owner brought, committed with them. It changes: the event `accepted-outside` may carry `of=<n>` with `ticket=-`, for a ticket accepted already whose rows had none; a job note without `time-limit:` stops a DevAgent after 604800 seconds, not 86400; *(INIT-FIXES-6)* PRD.md's answers keep their `Q:` when the document is tidied, whose history file is now written at any change; the sitting `settings` is gone, one that waits is put away; and an `A:` that opens `As recommended:` is the owner's yes to ViD's own proposal. Outside every project, for the person on this computer: *(LOCAL-APP)* `${XDG_CONFIG_HOME:-~/.config}/vid/app/`, the app's own list of projects, settings and chats, which nothing of ViD's method reads. A reader of 49 keeps working.

Version 49 (0.26.12.20.0) adds to 48 and changes no field. It adds: *(INIT-PHASES)* `OVERVIEW.md`, a committed file of the project with the texts for people that no other file holds, `.vid/pages/overview/`, the page made from it, and `OVERVIEW.md` in a draft's folder, `.vid/decide/drafts/<n>/`; *(TIDY-UP-LOSES)* the part `Base — Mechanisms as ratified` in `PRD-HISTORY-<date>.md`. An older ViD skips each of them.

Version 48 (0.26.12.19.0) adds to 47 and changes no field. It adds: *(SPEC-ON-CODEX)* the header line `tool: other` in PRD.md, a spec made, all or partly, outside Claude Code; `tool` in a draft's folder, `.vid/decide/drafts/<n>/`; and, in a Codex conversation, `.vid/face/page.html`, never saved. SEED.md holds the person's own words from the interview's start, not only an imported file. *(DEV-UNSEEN)* the save's words `dev notes — the name claimed by a save` on a DevAgent's notes branch. An older ViD skips each of them.

Version 45 (0.26.12.16.1) adds to 44: `.vid/results/armed-<n>.txt`, and what `.vid/decide/record` holds, marked where they are listed.

Version 44 (0.26.12.16.0) adds to 43 and changes the fields named here, each marked where it is listed. It adds: *(THREE-LAYERS, step 3)* `.vid/tw/asks/issues`, `.vid/asks-read`, and `home` as a value of `spec-writer:`; *(DEC-2)* `.vid/next/look`, `.vid/next/looked`, `.vid/round/said/`, `.vid/round/look/` and `slack-direct:` in `.vid/tw/settings`; *(DEC)* `.vid/round/decide/`; *(PD-11)* the answer `waits`; *(PD-20)* `answers: auto` in RUN-STATE.md, `.vid/decide/queue/answers-back`, a seventh field of `answers`, and the events `auto-answers` and `answer-back`; *(PD-21)* `.vid/decide/queue/asking`; *(PD-22)* `beside:` in RUN-STATE.md and the event `stage-beside`. It changes: `.vid/round/wait` (its longest wait, its process and its conversation), `.vid/decide/queue/unsaid` (what a wait still has to name), `.vid/decide/queue/moves` (asked from the first day of its stage), and the line `question open`, which any open question of a ticket now gives. A reader of 43 keeps working: it skips what is added, and a project without `asking` is taken to have been asked all it holds in `unsaid`.

Version 43 (0.26.12.15.0) adds to 42 and changes the fields named here, each marked where it is listed. It adds: *(SPEC-ON-GITHUB part 2)* `.vid/tw/changes/` (`log`, `others`, a folder a change, its review's `answer` in it), `.vid/change-<n>.lock` and `.vid/change-<n>.new.lock` (never saved), `.vid/round/home-tick` (never saved), `.vid/spec-folder`, `.vid/tw/reviews/<k>/`, the lines `spec-contract:` and `stages-closed:` of the home's `in-charge` file, and in a landing's commits `Change:`, `Proposed-by:` and `Renumbered:`; *(THREE-LAYERS)* `.vid/tw/asks/` (`log`, `laid`, a folder a request, its reading's `answer` in it), `.vid/ask.lock` (never saved) and `spec-writer:` in `.vid/tw/settings`; *(TDL-1)* in `.vid/plan/ready` the lines of a readiness read in GitHub manual. A reader of 42 keeps working: without a change handed in, a review, or a `spec-writer:` line, nothing new is written but those two lines of `in-charge` and the readiness reads of GitHub manual.

## The pages: work in progress, not records *(usability)*

`checks/pages.sh` makes a readable page of each document the owner is
asked to read, and writes only `.vid/pages/` and `.vid/pagelinks`, only
where `.vid/` exists. Nothing in ViD reads them back to decide anything:
the documents stay the only truth, and a page lost is made again by one
call.

- `.vid/pages/<NAME>.md` and `.vid/pages/<NAME>.html` — a page's
  markdown and its rendering by `checks/page.sh`: `PRD`, *(phase 8, AC-3)* `SPEC` (the
  product specification, the team's page), `FOUNDATION`,
  `FINDINGS`, `TESTS`, `CUTS` (only where no overview can be made: the cuts to choose from, read from the
  rungs' scratch folders), `STAGES` (the committed cut), `BOOK` (the
  product book: the pages as its chapters, made again by every `all` and
  `for <stop>`, its waiting note and marks read from `face.sh waiting`
  when it is made, never kept), and the plan's `PLAN-PAGE.html` (made by `planner.sh page`,
  only indexed here). Never saved to the state repository, as the rest
  of `.vid/pages/`.
- `.vid/pages/overview/` *(INIT-PHASES)* — the overview, one page of a
  few files, made by `checks/overview.sh page` from the spec and
  `OVERVIEW.md`, a committed file of the project with the texts for
  people that no other file holds: `index.html`, `app.js`, `app.css`,
  `data.js`, `stamp.js`, `img/` (one picture a drawn view, and beside it
  `.at`, where on it is pressed), `cuts/` (while the cuts are chosen
  from) and `.made` (what it was made from). `.vid/pages/.overview-said`
  holds the last failure said. Never saved to the state repository.
- `.vid/pages/index` — one line a page that exists, five fields
  separated by tabs: the page's id (`prd`, `spec` *(phase 8, AC-3)*, `foundation`, `findings`,
  `tests`, `cuts`, `stages`, `plan`, `book`), its title (no tab), the
  html file's full path, its link or `-`, and the stops it is due at as
  numbers separated by commas, or `-`. Written whole, by rename, at every
  call; a page whose file is gone is left out. The cuts' line leaves only
  when `pages.sh stages` is called by name (the pick; with no STAGES.md,
  the project keeps one stage) or when `pages.sh cuts` writes a new one;
  `for <stop>` and `all` never take it out. The panel reads it.
- `.vid/pagelinks` — outside the pages folder, so emptying it loses
  neither: `publish<TAB>yes|no<TAB><the owner's own words><TAB><UTC time>`,
  the owner's one answer on publishing (the latest replaces the earlier),
  and `link<TAB><page id><TAB><address>`, each page's private claude.ai
  link (an address starting `https://claude.ai/`). This checkout's own:
  not saved to the state repository, so after a restore ViD asks again.

## The viewer's own files *(19)*

`/vid view` (the plugin's `viewer/view.sh`) reads the project's documents
in git and the records above, and writes only into its own folder, outside
the project (`--out <dir>`, else `~/ViD Viewer/<project folder name>/`):
`index.html`, one `<UTC>-<milestone>.html` per snapshot, `now.html`, and
`.cache/`. They are the viewer's, not project records: nothing in VID
reads them, and their shape is the viewer's data contract,
`viewer/DATA.md` (`viewer-data 1`), not this file's version.

## ViD's face: work in progress, not records *(0.26.10.29)*

`checks/face.sh` writes two files for the panel in the Claude desktop app,
`.vid/face/sitting.json` and `.vid/face/standing.json`, and only where
`.vid/` exists; in a Codex conversation also `.vid/face/page.html`, the same
two as one page for the person, written anew each time. They are work in progress, not records: the PRD and its
answer ledger stay the only truth, nothing in ViD reads them back, and a
file lost is rewritten at the next sitting. The sitting is what ViD
presents at one of the four PRD sittings (`format`, `sitting`, `stop`,
`session`, `written`, `state` waiting or ended, `ended`, and `sections`,
each `id`, `kind`, `title`, `source`, `empty`, `why`, `acts`, `items`);
the standing is the nine stops (`format`, `written`, `current`, `turn`
person or vid, `sitting`, `session`, `next`, `stops`). Both are written
whole, by rename. Their shape is face.sh's head, not this file's version.

*(usability, release A)* Both now say `format` 2. Each item of a sitting
also carries `preset` (the answer it starts at: `choose:<choice>`,
`<act>` or `<act>:<words>`, or empty), `presetBy` (`vid` for ViD's
recommendation for that item, `standing` for its section's standing act,
or empty), `alone` (asked on its own, never part of a bulk answer) and
`norecommend` (ViD said it has none). A section may be of a seventh kind,
`alone`; each pause ends with one, the checks ViD's draft would remove,
filled from what `prd.sh --pause` prints under "owner questions". A
sitting may stand at any stop from 2 to 9; a stop's `sitting` in the
standing is true where face.sh's table holds one for it, and only the four
PRD sittings close their stop when they end. The standing also carries
`wait`: the parts of the wait now running (`parts`, each `name` and
`state` done, now or to come) and `now`, what ViD is doing, from
`.vid/face/wait` (`part`, `at` and `now` lines, tab-separated; *(FB-3 D2)*
`stop`, what a call that stopped needs, and `when`, the write's UTC time,
the standing's `stop` and `written`, a part then also `stopped`; the scripts
of a ticket-mode call write theirs, lib.sh's `prog`, where the call named its parts), which
`sh checks/face.sh wait …` writes and a sitting written or ended clears.
`.vid/face/run.<session id>` is one line, `<running|waiting|stopped> <since,
UTC> <last step, UTC|->`: the plugin's `hooks/face-standing.sh` writes it
at a prompt, after a step, at Stop and at StopFailure (by rename), and
the panel module's recorder writes it stopped at the end of every turn,
an interrupted one too. Every run of the standing removes `.standing.*`
files older than a minute and `run.*` files older than seven days. These
too are work in progress, not records.

*(FB-3 D1)* The standing also carries `backlog`, null where `.vid/tw/settings`
is not: `items`, the open items of `.vid/decide/queue/backlog` in its order
(`id`, `state`, `who`, `words`, `next`, `note`, `since`, `ended`), `done`, the
newest ten, and `doneCount`. `checks/queue.sh` computes the standing again
after each write that changed the list, and in a ticket-mode project
`hooks/face-standing.sh` makes the first one.

*(FB-5 A1)* `.vid/face/list.json` is the owner's panel in ticket mode:
`checks/next-page.sh write` makes it, whole, by a rename, after each write
of the backlog and each sort (`checks/queue.sh`), in both GitHub modes,
from the sort as `queue.sh sorted` gives it, the backlog's open items and,
in GitHub manual, the plan's steps, the setup's teams, the read and the
read before it, the log, the accepted records and the call's lines kept in
`.vid/next/lines`. Its fields, every one always set: `format` 1,
`written`, `title` (the product's), `state` (sorted, stale or none),
`sortedAt`, `unsorted` (how many open items are not sorted); `todo`,
`waiting` and `changed`, the sort's lines; `rest`: `vid`, `later`, `team`,
`suggested`, `leftOut`, then `holds`, each open item of the backlog (`id`,
`words`, `where`, the section it is in) and `counts`, the call's counts in
words; `plan`: `releases` (`n`, -1 for steps in no release, `name`,
`accepted`, `steps`, `say`, `stuck`, `words`) and `hold`, what holds the
rest up; and `teams`, each its releases, tracks and cards, a step on one
card; and *(the DevAgent messages)* `messages`, the second line, only once
ViD sent one: `manual`, and `all`, each message newest first (`k`, `n`,
`kind`, `to`, `say` its first sentence, `state`, `open`, `sent`, `taken`,
`done`, `asked`, `over`, `url`), from `.vid/tell/` by `checks/tell.sh json`;
and *(PACE-TAB)* in GitHub manual alone `pace`, below, the line before the
plan's, only once a ticket is published.
In GitHub auto `plan` and `teams` are empty. The plan and the teams each stand
on a line of their own, so a plan that could not be read leaves the two as
they were. Nothing in ViD reads a fact
back from it, and a file lost is made again at the next write. Beside it
`.vid/face/plan.cache` keeps what `planner.sh teams` and `steps` last gave
(`key <checksum of what they read>`, `T` and `S` lines, `end`), so a write
runs the planner only when one of its inputs changed. *(BL-B5)* `console`
keeps it too, and the watch board (`next-page.sh board`) takes its steps
from it when its key holds; in GitHub auto the key reads the working
tree's spec files in place of the log and the recorded writings.

*(PACE-TAB)* `pace`, in `list.json` (GitHub manual) and `console.json`
(GitHub auto), is the history the panel's Progress tab draws, worked out by
`checks/lib/pace.awk` from the records alone and holding no clock: `from`,
the day of the first ticket published; `noDay`, the plan's accepted tests
with no day on record; `toPlace`, the tests of `.vid/tw/to-place` in no step;
`days`, for the first day and each on which one of them moved, the date
(UTC), the tests accepted by its end, the tests in the plan at its end, those
accepted that day, recorded as accepted outside ViD, added, taken out and
opened again; `releases`, `{n, days}`, each day the date, accepted by its
end, in the plan at its end, accepted that day; and `old`, 1, only while the
plan cannot be read: the line as last worked out. There is no such field
while no ticket is published, or when it could not be worked out. Beside it
`.vid/face/pace.cache` keeps the line last worked out (`key <checksum of what
it is made from>`, the line, `end`), so a write works it out only when a
record it reads changed; never saved with the records, and no source of any
fact: lost or cut off, it is made again at the next write.

*(BL-B5)* ViD's console, in GitHub auto alone (the setup's newest
`github-mode` answer exactly `auto`, `lib.sh ghmode`): `.vid/face/console.json`
is the file the owner's panel draws ViD's console from, a derived view like
`list.json`, made again from the records and never a source of any fact.
`checks/next-page.sh console` writes it whole, by a rename, at the start of
`checks/github.sh state-save` and of `checks/round.sh wait`. It is the
DevAgent console's own file (`.vid-watch/console.json`'s shape), drawn by the
DevAgent console's drawing, with `kind` `vid` and ViD's records beside it.
*(phase 1, PB-9)* In both consoles' files, `.vid/face/console.json` and
`.vid-watch/console.json`, each of `board.stages[].waves[].steps[]` gains
`group` (`done`, `ongoing` or `not started`), `devagent` and `waits` (the
board line's own, above in the watch board), and its `after` names only the
builds-on steps not yet closed (before, the first builds-on step, whatever
its state); the engineers' `next` lists `<step> <waits>`. *(live panels)* A
stage's `n` there is null when its name is no number (before, 0); its
`state`, the board's `stage:` line's own, is `building` for each stage
neither closed nor closing with a step closed or a step with a ticket not
withdrawn, beside the one RUN-STATE's `stage:` names, so several stages may
be under way at once (before, that one alone).
The DevAgent console's fields as ViD fills them: `mode` `auto`; `name`,
`login`, `keeps`, `stage` and `about` empty and `lanes` none (no DevAgent's
own); `project` the title; `projectRight` true; `notes`, `counts`, `now`,
`next`, `tickets`, `agents`, `runs`, `log`, `questions` and `standIns` empty;
`form` null; `cards`, the Decisions view's, made from ViD's own decision
records alone (no GitHub read), newest first by the record's own time (a
record with none after), each `{id, family, what, who, why, when, module,
moved}` with a field no record gives left empty: each `DECISIONS.md` entry
(P, or B where the line is the dev side's), ViD's newest decision on each
ask (`.vid/decide/last-*` and its decision file, A), each row's newest
decision (`.vid/decide/state`, A), each ruling (`.vid/decide/rulings`, O
for the owner's, else A), each `plan-change` event with its
`.vid/plans/decisions/<id>.why` (B, the nearest family to a plan
decision), and each of the owner's questions on the board (O). ViD's own
fields: `format` 1, `kind` `vid`, `written`, `title` (the product's);
*(live panels)* `repo`, the code repository's name (`ARCHITECTURE.md`'s
vid-code block, else the settings' `repo:`; empty when neither names one);
`board`, the
watch board's body (`next-page.sh board`) parsed by the board's one parse
(`checks/lib/board.awk`, as `watch.sh` parses it), or null with `boardWhy`;
`findings`, `{md, path}`, `.vid/decide/queue.md` as it stands and the
path of `queue.html`, or null (*(live panels)* this `path`, the stages' and
the completion's are written from the project's folder, `.vid/decide/…`;
before, whole paths of the machine); `replans`, `{at, what, why}` of each
`plan-change` event after the plan's first, newest first; `stages`, `{n,
name, candidate, md, path}`, each stage's `summary.md` of its newest
candidate, newest stage first; `completion`, `{md, outcome, path}`, the
completion report with its outcome, or null; *(PACE-TAB)* `pace`, above,
only once a ticket is published; *(the DevAgent messages)*
`messages`, the owner's list's own field of that name, from `.vid/tell/` by
`checks/tell.sh json`, only once a message was sent: `tell.sh post` and
`read` write this file again after `list.json` when they wrote a line; `devagents`, `{name, file,
why, posted, read}` of each DevAgent the registry names (`lib.sh
devagents`), in its order *(BL2-1 D3.5)*: `file` its view as ViD last read
it from GitHub, `.vid/face/devagents/<token>.json` (`-.json` for one with no
token), never a file of a DevAgent's or an engineer's folder; `posted`
the view's `notes.saved` (when DevAgent last saved its notes on GitHub, its
last post of its own state), empty when none; `read` when ViD last read
GitHub for the views, empty before any read; with no view, `file` null and
`why` the failed read's line (`.vid/face/devagents/why`), else `DevAgent
has posted nothing to GitHub yet` once a read stands, else `ViD has not
read the DevAgents' views from GitHub yet`. It is made whole at every call
(the board's steps from `.vid/face/plan.cache` while its key holds), and a
file that differs from the one in place only in `written` and the board's
`asOf` is not written again, so `written` is the time of its last change. A write that fails keeps the old file and writes
`.vid/console.failed`, one line, `<UTC> <why>` (beside `.vid/face`, so a face
folder that cannot be written still says it), removed by the next good
write; `round.sh wait` prints it once, `console failed — <why>`, and a post
that failed (below) the same way.
`checks/end.sh complete` writes `.vid/decide/completion.outcome` beside the
report, by the same rename, after it: one line, `met` or `unmet <n>` (the
report's own computation, never RUN-STATE's `run:`); a report with none
beside it reads `unknown`; it is saved with `.vid/decide`. The console's
two files are not saved with the records.

*(live panels)* What a panel reads of both consoles on GitHub, two kinds of
branch, each one commit with no parent that holds one file, and neither ever
a source of any fact:
- `vid-state/console`, beside the saved records, in the repository that holds
  them: `console.json`, this file, posted by `checks/github.sh state-save` in
  GitHub auto alone, in a push of its own once the records of that save are
  accepted or found as saved, with a lease on the branch's head as the save
  read it at its start; only when that head is not the commit
  `.vid/console-at` names, or the file differs but for `written` and the
  board's `asOf`. Over 3 MB (3,145,728 bytes) each `devagents[].file` there
  is null, its `why` `its own view is on GitHub`. A post refused, or with no
  answer in 60 seconds, changes nothing of the save: one line in
  `.vid/console-post.failed`, `<UTC> the console could not be posted to
  <owner>/<name>: <why>`, its time the first refusal's until a post goes
  through, and the next save tries again. A move of the records
  removes it from the old place before the old records (`github.sh
  state-move`), so `state-cleared` is written only with it gone.
- `vid-dev/view-<token>`, in the code repository: `view.json`, one
  DevAgent's view in the form `watch.sh views` writes it, posted by that
  DevAgent's own dev manager (`devagent/dev-manager/dm.sh`).

*(BL2-1 D3.1, D3.3, D3.4)* `.vid/face/devagents/` is the DevAgents' views,
a derived cache made from GitHub alone, never saved with the records and
never a source of any fact; a lost folder is made again at the next wait.
`checks/next-page.sh devagents` (GitHub auto, a DevAgent registered) writes
its `watch-note.txt` (`repo:`, the code repository, alone) and runs
`checks/watch.sh views --every 300` in it, which keeps there its read and
its key, the bare `code.git`, one `<token>.json` per DevAgent the registry
issue on GitHub names (the DevAgent console's own file, format 1, as
`refresh` writes it for that DevAgent read by its own engineer, `cards`
empty) and `why`, the failed read's line, until the next good read.
`next-page.sh devagents` keeps beside them `ended`, one line at its end,
`<UTC> TAB <exit> TAB <views' last line>`, and `readat`, `<seconds of the
last whole read> TAB <UTC>`: the `as of` time of a read, or the time of a
`views unchanged` once 300 seconds had passed since the last whole read
(the key was read then). `checks/round.sh wait` starts it detached, in a
process group of its own, at its start and at each tick when none runs,
and keeps `run`, `<pid> TAB <start stamp> TAB <start, seconds>`, stopping
the recorded group past 600 seconds; `shown`, the `ended` line the console
was last written after, so a read that finished writes the console again
at the next tick or the wait's end; a failed read is said once a wait,
`views unread — <why>`.

*(FP-P1 F-45)* The plan by team, for the team, in GitHub manual alone:
`.vid/face/team-plan.md` is the team's copy of the plan, Markdown, which the
same write draws from what fills `plan` and `teams` (a head with the title and
`Drawn at <time>.`, then lists of labelled lines, no tables; left out, the
owner's alone: card notes beginning `Since your last call:` and the releases'
`words`), put in place by a rename; `.vid/pages/team-plan.html` its page, made
by `checks/page.sh` at the same write. A plan that could not be read leaves
both as they were. At every call's end (`checks/connect.sh end`, before the
save) `checks/github.sh team-plan` writes the copy to the code repository's
branch **`vid-plan`**, one file, `TEAM-PLAN.md`, by GitHub's API (a tree, a
commit on the branch's head, the branch moved, never forced; nothing pushed,
no pull request): `team-plan made <commit> <link>`, `team-plan written
<commit>`, or `team-plan unwritten — <GitHub's words>`, which stops nothing.
**`.vid/tw/team-plan-body`**, saved with the records, holds what was last
written: its first line `repo: <owner/name>`, then the copy; a copy that
equals it but for its `Drawn at` line, to the same repository, makes no
request, and a refused write keeps none, so the next call tries again. The
export carries, in GitHub manual, **`TEAM-PLAN.md`**: a title and the link
`https://github.com/<repo:>/blob/vid-plan/TEAM-PLAN.md`, its words changing
only with `repo:`.

*(usability, release C)* A sitting also carries `ready`, its short phrase
for when it waits, and its `state` may be `drafting` (written by
`sh checks/face.sh draft`: only the session's sections given, never the
person's turn, no marks kept); an item also carries `about`, the
`<section>/<item>` a finding is about, or empty. When a sitting ends,
face.sh appends `<stop><TAB><title>: <n> items, agreed <day> <month>` to
`.vid/face/agreed`; each stop of the standing carries `agreed`, its latest
line while the stop is done (`Done` with none), empty while it is not.

*(usability, release B)* The standing also carries `pages`, one entry a
line of `.vid/pages/index` (the pages section), in order: `id`, `title`,
`file`, `link` (empty for none) and `stops` (numbers). Where
`checks/pages.sh` is beside face.sh, writing or ending a sitting runs
`pages.sh for <its stop>` once the sitting is in place, then recomputes
the standing; a failure of that script leaves the sitting as written.
`sh checks/face.sh waiting` prints the sitting that waits, for the book:
`<name><TAB><stop><TAB><title>`, then `<item id><TAB><its words>` a line.

*(0.26.10.29.6, the pauses)* face.sh's table also holds the eleven
sittings of stops 6 to 9 (`technical`, `design-gaps`,
`design-lines`, `design-approval`, `architecture`, `tests`, `tests-review`,
`consolidation`, `product`, `stages`, `stages-own`), none closing its
stop. An item may also carry `look`, why ViD points to it (`An open
finding`, `Shapes a rule that must never break` or `No recommendation`),
or empty; the pointed items come first in their section. Pauses 2 and 3
carry a section `changed`, of kind decided: each line of the PRD's thesis
and mechanisms that differs from the commit named by the last line under
`## Ratifications`, the line as it is now with the line as it was as its
detail. Stop 7 of the standing is done, after the latest `stage
name=design … state=start` event, only at that verb's `state=end` (with no
design event, when `design/` exists, as before). Where the map, as the standing
shows it, stands past a sitting's stop, `face.sh write` and `draft` write
nothing and exit 0; `face.sh end` of a sitting not on disk, or at a stop
the map has left, says so and exits 0; both leave the files as they are. Still no format change: both files say `format` 2.

*(0.26.12.22.0, the yeses)* Only in an open init whose start carries `yeses=1`.
`face.sh end` of a sitting that is a yes (pauses 1 to 3, `design-approval`,
`architecture`, `tests`, `tests-review`, `consolidation`, `product`, `stages`)
is refused, exit 1, when it was never put to the owner; one that
`.vid/face/agreed` does not hold can be written at a later stop too, and
`stages` always. `.vid/pages/cuts-tests` holds, after its line of two counts,
one line for each plan of stages shown, `plan <folder><TAB>REQ-<n>=<stage> …
tests:<stage>=<count> … at:<row>=<stage> …` (`at:` a row placed by hand),
without stage 0; `.vid/face/plans` is their copy
from when `stages` was written; the plan agreed, or each plan shown where no
folder was named, stands in `.vid/face/agreed` in the same form, only the last
ones, and the map skips it. `.vid/face/put` names each such sitting put to the
owner, `.vid/face/late` each one written after its stop was passed, one a line.
Pre-commit (`yes-asked`) and the event `stage-cut` with `n=1` read `agreed`:
`checks/readings.sh yes`.

## Reading rules

- **Time.** Every line appended to `.vid/metrics-events` ends
  ` at=<UTC>`, in the form `YYYY-MM-DDTHH:MM:SSZ`. Take a line's **last**
  `at=` token, and only in that exact form: free text inside an event may
  contain the string. A line without one is untimed (written before
  0.9.5, or by a writer that skipped the helper) and stays readable.
- **Order.** Order lines by that time, file order breaking a tie; never by
  position alone.
- **Fields.** An event line is `<type> <field>=<value> …`; pick fields by
  key, never by position — a later version may add fields.
- **Latest wins.** In `PRD.md` and `INVENTORY.md` a later row with the same
  id supersedes an earlier one (`<id> AMENDED` restates the whole row).
- **Commits.** Commit shas are 12 hex characters in events and receipt
  names.

## Files

| path | writer | when | what a reader takes from it |
|---|---|---|---|
| `PRD.md` | vid-create-prd (creation, three ratification commits); the append doors — vid-add, vid-fix, vid-design's dual-write, vid-develop's two-channel appends; every sitting's rulings, creation's and the doors', written through `checks/prd-apply.sh` (FB-1 A2); `checks/prd-consolidate.sh` | at those commits | the product's items, features and decisions (below) |
| `NOTES.md` | the author of the requirements (vid-create-prd §6), init's architecture step (vid-init), the writer of the test criteria; a change of the spec through the door (`checks/land.sh`, `checks/architecture.sh`, `checks/incorporate.sh`) | with PRD.md's commits, or alone; never beside INVENTORY.md | what was thought of and where it ended, one line a note: `N-<n> \| <REQ-/INV- id, or -> \| <the idea, with its circumstance> \| end: <ends, or owed>`, an end `ROW-12 (2)`, `ROW-12 [3]`, `HOS-4`, `RULE-7`, `A-031`, `OQ-5`, `Q12` (a question, also once it is answered), a checklist line's id or `none: <why>`, several by commas. ViD's own: in no export, ticket or text to the team; absent in a project made before it |
| `INVENTORY.md` | vid-test-inventory; row changes are standalone commits | at init and at every re-derivation | the rows that will be verified, with their `kind` |
| `DESIGN-BRIEF.md` | vid-design | at the brief and at import | the manifest: marker → REQ map |
| `STAGES.md` *(25)* | vid-stage (the ratification), vid-add and vid-fix (a new feature's placement); every change to its ```` ```vid-stages ```` block a standalone law commit citing the owner's answer | at the stage sitting, a re-cut, a new feature's placement | the stage cut: which stage each feature, requirement and row is in (`sh checks/stages.sh scope`, `stage-of`) |
| `.vid/SLICE-REPORTS.md` | vid-develop at every slice close; vid-fix and vid-deploy at their final report | appended | VID's computed progress at each report; *(19)* the project viewer does not read it — it computes each moment's row states with the plugin's own evidence reader |
| `.vid/metrics-events` | the courts, hooks and helpers of `checks/`, and the skills through `checks/event.sh`; *(4)* the plugin's `hooks/record.sh` | appended, one line per event; *(4)* `checks/event.sh` appends at the run's home | the run's history (Events, below) |
| `.vid/briefs/<N>/<role>-<n>.return.md` *(10)* | vid-develop's or vid-fix's session (the run manager), from a builder's or fixer's report; *(16)* the agent itself, at the path its brief's `return:` gives (written `.tmp`, then renamed) | when the agent returns, before the run manager acts on it | the hand-back block: `brief:`, `agent:` (added by the run manager — *(16)* by `sh checks/brief.sh return <file> --agent <id\|codex:<try>>`), `branch:`, `commit:`, then one line per row of the brief, `ROW-… \| pass \| <receipt>` or `ROW-… \| not \| <receipt or none> \| <reason and evidence>`; checked by `sh checks/brief.sh return`, which writes `build-cost` |
| `.vid/briefs/<N>/<role>-<n>.report.md` *(16)* | the agent | beside its return, when it has more to say than the return's lines | free text: the detail a `not` reason may point at ("see the report"); `return` refuses such a reason when this file is missing; *(18)* one written in the worktree of the return's branch, at the same path, is copied here by `return` |
| `.vid/briefs/<N>/test-author-<n>.cases.txt` *(41)* | the test author, at the path its brief's `its cases.txt:` gives | with its return | each numbered failure's and case's end, in the forms of `cases-<ticket>.txt` (below); read by `sh checks/brief.sh return <the brief>`, which writes nothing |
| `.vid/briefs/labels-<n>.md` *(18)* | `sh checks/decisions.sh propose [--all]` | once per labelling pass (at init, step 7; once for an existing project) | the labeller's brief: the unlabelled decisions (`--all`: every one; else those citing no ROW, REQ or RULE id), each `D-NNN <text hash> \| <the line>`, the items a label may name and the return form |
| `.vid/decision-labels.proposed` *(18)* | the run manager, from the labeller's return, unchanged | after the labeller returns | one line per decision, `D-NNN <hash> \| applies-to: <items> \| sure\|unsure` or `… \| scope: project \| …`; read by `decisions.sh apply` — a label is written only where the decision's text hash still matches |
| `.vid/decision-labels.applied` *(18)* | `checks/decisions.sh apply` | appended at each labelling pass | one line per label written, `D-NNN<TAB><label><TAB>sure` or `…<TAB>widened: <why>` — a label the labeller was unsure of, a malformed proposal, or one naming an item no brief joins on, written `scope: project` instead |
| `.vid/decision-ids` *(24)* | `checks/decisions.sh next` (an agent with `--try <try>`, a run manager without) | appended at each reservation, under the home's lock `.vid/decision-ids.lock`; at the run's home | one line per D-number reserved, `D-NNN<TAB><try\|manager><TAB><UTC>` — above every D-number in the caller's HEAD, the home's checked-out HEAD and every earlier reservation; a reserved number never used is a gap |
| `.vid/refusals/<attempt>/` *(18)* | `checks/hooks/pre-commit`, at the run's home (a builder's worktree's refusal too) | one folder per refused commit attempt, before the hook's cleanup; kept | `meta` (`tree=` the index's tree, `head=`, then a `court=<name> rule=<rule\|-> subject=<subject\|->` line per refusing court — rule and subject from census's `FAIL  <rule>  <subject>` and inventory's `GAP  <subject>` lines, else `-`), and each refusing court's `<court>.out` and `.err`; a refusal before the courts keeps only its meta |
| `<git common dir>/vid-selftest/<key>` *(18; not written from 0.26.10.12.1: a project's law commit runs only its own cases, F-108; older ones are left as data and nothing reads them)* | `checks/hooks/pre-commit` | after a law commit's complete self-test pass, while the key's inputs and every file under `checks/` still equal what was judged; written privately, then renamed | `pass <key>` — the self-test certificate, shared by every checkout of the repository; the key is 0.9.5's memo key; anything else in the file is a miss |
| `.vid/continuations/<step>/<try>/` *(16)* | `sh checks/brief.sh save` (the builder, the run manager, or `checks/job.sh`) | when a builder or fixer stops with unfinished work; published atomically; kept until a later return's commit contains it or `continuation-superseded` | `manifest` (`schema=`, `run=`, `step=`, `try=`, `role=`, `brief=`, `brief-hash=`, `quoted-at=`, `head=`, `landed=<commits past quoted-at>`, `report=`, then `file<TAB><path><TAB><mode><TAB><hash>` per payload), `tracked.patch` (`git diff --binary HEAD`, may be empty), `new/<path>` (each untracked file); read by `sh checks/brief.sh restore` |
| `.vid/jobs/<try>` *(16)* | `checks/job.sh` | at `start`; `run` appends the launch and the exit; `stop` the intent | `key=value` lines: `run=`, `step=`, `try=`, `brief=`, `brief-hash=`, `quoted-at=`, `worktree=`, `plugin=`, `version=`, `model=`, `effort=`, `return=`, `started=`; then `pgid=`, `pid-start=`, `supervisor=`, `supervisor-start=`, `[task=]`; `stop=<UTC>`; `exit=<n\|recovered\|not-launched>`, `[stopped=yes]`, `ended=`. Beside it `<try>.events` (Codex's `--json` stream), `<try>.final` (its last message), `<try>.err`, `<try>.save`, and the worktree `<try>.wt/` |
| `design/screens/index.json` *(21)* | the design pack (vid-design rule 6), new packs only | at import, with the pack | `{"layout": "per-screen", "files": [every file], "components": {"<screen>": [its component group files]}}` — under `layout: per-screen` design-join judges one canvas per screen and every listed file present, and briefs name a screen's own file and its components; absent, or another layout, nothing changes; `sh checks/design-join.sh --index` reads it |
| `.vid/reread-owed.<session_id>` *(9)* | the plugin's `hooks/reentry.sh` (SessionStart `compact`) writes it; `hooks/reread.sh` (PostToolUse Read) appends `cover` lines and removes it when paid | at a compaction in a live run; a cover at each main-session read of a listed path | the session's re-read debt: `since <UTC>`, one `file <path>` per skill file to re-read, one `cover <path> <first> <last> <total>` per read (from v0.26.10.10 a truncated read too, its last line withheld); while it stands every main-session tool but Read is refused. From v0.26.12.22.0, in ticket mode with no stage open none is written, and this session's older one is removed by `hooks/reentry.sh`, also while the run is paused. The owner may delete it from another terminal to lift the block; no agent-facing text says so |
| `.vid/reentry-shown.<session_id>` *(21)* | the plugin's `hooks/reentry.sh` (SessionStart `resume`) | when a resume prints the re-entry page | its UTC time: a resume within 30 minutes of it prints nothing; a resume writes no re-read debt — only a compaction does |
| `.vid/VID-FINDINGS.md` *(23)* | the run managers of vid-init, vid-develop, vid-fix and vid-add | an entry appended when a ViD check, hook, skill or agent role misbehaves (refuses legitimate work, crashes, contradicts itself or its documentation, gives a wrong count) or is worked around; created from `templates/VID-FINDINGS.md` at the first | ViD's own defect log, one entry each, numbered in the file: `## F-<n> · <title>`, then `- **Seen:** <UTC date> · ViD <version> · records <n> · <verb>, <step>`, `- **Where:** <ViD file>[:<line>]`, `- **What happened:**`, `- **Evidence:** <project paths, never pasted product content>`, `- **Cost:** <counted minutes, re-runs or tokens lost> \| not counted`, `- **Local workaround:** <…>[ (owner answer A-<n>)] \| none`, `- **Ask:**`; each with its `vid-finding` event; the export carries it with the home's `.vid/` |
| `.vid/agents/<agent id>.brief` *(21)* | the plugin's `hooks/net.sh` (PostToolUse) | made exclusively at an agent's first tool call | an empty marker: that agent's `agent-brief` is recorded, so it is recorded once |
| `.vid/hook-times` | `checks/hooks/pre-commit` | one line per commit attempt, refused ones included | where the commit gate's time goes |
| `.vid/RUN-STATE.md` | vid-develop's session; `metrics.sh completion --record` writes `run: complete` | created at develop's start; rewritten at every slice open and close, handoff, state change and completion report | where the run stands now, and the open questions |
| `.vid/HEARTBEAT.md` | `checks/watchdog.sh` (the session's lines) and `checks/observe.sh` (the observer's) | appended, newest last | what is running, since when, on what evidence; *(12)* the owner's notices, `observe: notice — <text>`; *(23)* the drop notice, `ViD: passing rows fell from <A> to <B> since <HH:MM> UTC: <x> reset by an amendment (commits <shas>), <y> now red, <z> not re-run since a test change, <h> held, <o> other. Open the session and ask what changed.` (only the non-zero parts; they add up to A − B) — when passing falls 20 or more against the last 60 minutes' high |
| `.vid/observer.state` *(12)* | `checks/observe.sh` (each tick, under its lock) | rewritten whole at each tick | the observer's memory, `<key> <value>` lines: `tick <epoch> <home>` (the newest tick and the home it ran for — `alive` reads both), `loop <token> <home>` (the watcher loop's acknowledgement, written as each of its ticks begins, and as a tick held back by the interval ends), `notified.<key> <epoch>` (a notice recorded, until its condition clears), `quiet.standing`, `idle`, `fail.<op>`, `epstart.<episode>`; no `notifier` line; *(23)* `notified.drop.<epoch>` — a drop notice, keyed on the tick its drop is counted from |
| `.vid/observer.passing` *(23)* | `checks/observe.sh` (each tick of a run with `plan: required`) | rewritten at each tick | the passing rows of the last 60 minutes' ticks, one line a tick: `<epoch> <HH:MM UTC> <passing count> <ROW-id,…\|->` (checks/evidence.sh's `pass` rows) — the drop alarm's window |
| `.vid/observer.drop` *(23)* | `checks/observe.sh` | at a drop notice; emptied when passing recovers to within 20 of the drop's high | the drop standing: `<epoch> <HH:MM UTC> <the high A> <B at the last notice> <ROW-id,…>` (the rows passing then) — a further notice needs 20 below B |
| `.vid/observer.pid` *(12)* | `checks/observe.sh start` | at each start of the loop | three lines: the loop's pid, the run's home (`pwd -P`) and the loop's random token; a loop whose token is not here ends |
| `.vid/observer.log` *(12)* | the watcher loop | its output, appended; cut to its last 200 lines at each start | the loop's ticks and its end, `observe loop <token> ended at <UTC>` |
| `.vid/observer.lock` *(12)* | `checks/observe.sh` (a tick) | while a tick runs, per worktree; removed at its end | `pid` — the tick's; a live holder's lock makes another tick skip, a dead holder's is reclaimed |
| `.vid/observer.start` *(12)* | `checks/observe.sh start` | while a start runs; removed at its end | `pid` — the start's; serialises two starts |
| `.vid/SUMMARY.md` | vid-develop | a section appended at every slice close | the slice in the owner's words |
| `.vid/verdicts/<ROW-id>.md` | vid-develop, vid-fix | one block per verdict | a row's attempt record, prose |
| `.vid/ledger-results/` | `checks/test.sh` | one file per ledger run that ran to its end; *(2)* inside a 0.9.6 develop run, at the run's home, with `<receipt>.tree` and `<receipt>.cases` beside each kept receipt | the receipts (below) |
| `.vid/runs/<run-id>/` *(2)* | `checks/test.sh`, inside a 0.9.6 develop run | one folder per test run while it runs, at the run's home; deleted after publish; kept only when its teardown failed | a live run (its `holder`: `pid=`, `start=`, `kind=`, `worktree=`, `slot=`, `project=`, `tree=`, and `teardown-failed <UTC>` when that happened); temporary |
| `.vid/requests/<ticket>/` *(6)* | `checks/test.sh request` (and the run it starts) | one folder per test request, at the run's home (in the checkout outside a develop run; *(27)* at the home `checks/plan.sh home-of` resolves, when it does; a `staging` request's `type=staging`); `<ticket>` is the UTC time and 4 hex; kept | `request` (`key=value` lines: `type=`, `role=`, `runrole=`, `why=`, `rows=`, `estimate=`, `cap=` (*(24)* gone: `silence=`, `startup=`, `limit=` in its place — the watcher's silence, start-up and run limits in seconds; an older ticket's `cap=` is still read as written), `startup=` (before 24 the estimate's start-up term; *(24)* the start-up limit, the estimate's start-up term then `estimate-startup=`), *(13)* `teardown=` (the teardown between two passes the estimate counts; 0 for one pass), `cases=`, `expect=`, `no-history=`, `cwd=`, `sel=`, `dsel=`, `steps=`, `gated=`, `prove=`, `created=`; *(15)* a close batch's `batch=yes`; *(25)* a full run's `stage=<N>` (`--stage N`: the analyst's setup and slow triggers count only the cases of stages 1 to N; *(28)* `stage=0` when STAGES.md holds STAGE-0, stages 0 to N); a chunk's `id=<ticket>/<n>`, `batch=<ticket>`, `chunk=<n>`, `phase=1\|2`, `export=`, `tree=`, `base=`), `rows` (the requested rows, one per line), `state` (`queued`, `running`, `done`, `capped`, `failed-to-start` or `stopped`), `running-at`, `result` (at most: `status=<n> ran-to-end=<yes\|no> capped=<yes\|no> report=<receipt\|none>`, `cases <status>=<n> …`, the red groups, `outside n=<n> rows=…`, `why: …`, `no-history rows=…`, *(7)* one `analyst due: <reason> request=<ticket> [rows=…] [cases=…] [group="…"]` line per test-analyst trigger that fired; *(18)* `retry: --expect <s>` on a capped result, s twice `cases=` (*(24)* gone); *(24)* a capped result's first line says why — `stopped: no new output for <n> min (last at HH:MM UTC)`, `stopped: the <inline\|deployed> pass's start-up passed <n> min`, or `stopped at the run limit (<n> h awake)`; `build failed: no test ran — <the build's last error line>`, the result's first line, when the image build failed — no later pass, no receipt; the ticket keeps it as `build-failed`), `exit`, `cap-hit` when the cap stopped it (*(24)* when its watcher stopped it: `reason=silent\|startup\|limit`, `pass=inline\|deployed`, `last-output=<UTC>` (the last new output it saw), `at=<UTC>`, one a line — before 24 a UTC time alone); *(24)* `watch` — the watcher's counts, rewritten each 5 s tick while the run runs: `awake=<s> silent=<s> pass=<inline\|deployed> phase=<startup\|tests> at=<UTC>` (ticks × 5 s, so a host sleep never counts; `wait` reads it); *(24)* `pass` — the pass in progress, `inline` or `deployed`; *(24)* `compose.inline.err` — the inline pass's Compose output as `up` writes it, removed when the pass is read; *(24)* `svcout.<pass>` — inside a develop run, each service's last log line, `<service><TAB><line>`, rewritten each poll of the services watcher from the pass's bring-up; `outside` (the rows it reached outside the request; *(14)* the report is kept all the same and credits none of them — before 14, the kept-out candidate report beside it); *(14)* `stopped` — the cause line when a service died while the tests ran (`stopped: service <name> exited code <c>\|killed for memory at <UTC> — see services.<pass>.txt`), also the result's first line; `services.<pass>.txt` (`inline`, `deployed`) — inside a develop run, each pass's containers' end states before its teardown, a header line then one line each, `<name> state= exit= memory-kill=yes\|no health= restarts= started-at= ready-at= finished-at=` (`ready-at` the first passing readiness check Docker kept, else `-`; *(20)* renamed `kept-healthy-at=` — the first passing check Docker still kept in its rolling health log when VID read it, not when the service became ready); `timeline.<pass>.log` — each pass's test-environment log lines with their times (the last 20,000, at most 20 MB), after its result and before its teardown; *(21)* a pass that is red or ran short of its end keeps `timeline.<pass>.log.gz` instead — its whole log, compressed, at most 100 MB keeping the end (when cut, its first line says so); *(21)* a pass stopped short (a cap, a cancel, any stop) keeps it too, and `last-lines.<pass>.log` — each service's last 200 lines — both taken before its down; *(21)* `tests-at` — when the tests container was first seen running (the cap counts from it; *(24)* one per pass, `tests-at.<pass>`: that pass's start-up ends there); *(21)* `slept` — the seconds of host sleep the cap watcher saw (a tick gap over 40 s), not counted against the cap, recorded as `slept=<n>` in `request` and said in `result` as `host slept <n> s during this run` (*(24)* no longer written: ticks never count a sleep; an older ticket's `slept`, `slept=` and line are still read as written); *(21)* `result`'s `deployed pass: ended outside completed (exit <n>), no receipt — the inline pass's receipt is kept` when only the deployed pass of an iterate ended outside completed; *(11)* `holders` — while the run waits for a test environment, one line per held slot on the host as of its latest try (`stack.<k>: held by pid <pid> — repository <path>, compose project <name>, for <s> s`, or `stack.<k>: STALE — pid <pid> is gone (repository <path>, compose project <name>), <s> s old. …`; *(15)* a chunk's `giving way: request <ticket> waits and this batch holds <n> of <k> slot(s)`), left as last written; *(13)* `timeline.log` — inside a develop run, when its inline pass's `overhead=` is over 120 s, the test environment's own log lines with their times (Compose `logs --timestamps`), saved before its teardown (*(14)* replaced by `timeline.<pass>.log`); *(13)* `run` — inside a develop run, the run folder's path: the result, `exit` and the final `state` are written when the last pass is published, before the final teardown, so a request can be `done` while its run folder and slot are still held (*(21)* written once the folder and its holder exist, and removed with the folder); `log`, `passes`, `pid`, `supervisor`, `watcher` are its working state; *(15)* a close batch's ticket also holds `groups` (its groups as asked, one per line: `G <phase> <phase.line> <rows,…> <inline words> <deployed words> <the line>`, tab-separated), `batch` (`id=`, `tree=`, `base=`, `steps=`, `chunk-seconds=`, `stacks=`, `export=`, `frozen-at=`, `frozen=computed\|reused from <ticket>`), `frozen/` (close-rows' required rows with sets, phases and shapes, the expected cases' inputs and the population reference, as frozen at its start; `key` — the tree, steps, slice, rows file and plan it was frozen for and the events line count then: a later batch reuses it while nothing else close-rows reads has changed), `layout` (`<n> <phase> run\|adopted <seconds\|source chunk>` a chunk a line), `receipts` (`<chunk> <receipt path> inline\|deployed`, the newest sub-ticket's each), `export` while it runs, and `chunks/<n>/` — a sub-ticket with the files above plus `groups`, `phase`, `outcome` (`green`, `red`, `incomplete`, `retry`, `stopped`), `why`, `judged`, `receipts`, and `adopted` (`<ticket>/<n>` of the chunk it took); `<n>-retry` is its one retry; a chunk never launched ends `stopped`. The parent's `result` is `green`, `red phase <p>[, rows <ids>][, chunks <ns>]`, `incomplete phase <p>, chunks <ns>` or `stopped: …`, then `chunks <n> retried= adopted= stacks-max= wall= chunk-seconds-sum=`, `incomplete chunk=<n> why=…` and `red row=<id> case=<case>` lines, a `chunk <n> phase=<p> <outcome> [adopted=…] [report=…]` line each, and the chunks' `analyst due:` lines; *(16)* `try=` in `request` for a builder's or fixer's ticket; `pid-start` beside `pid`; a `cancel` mark (`by=`, `at=`); the state `cancelled` (exit 77, the result's first line `cancelled by <who>`) |
| `.vid/budget` | vid-init (`stacks=`, `memory-headroom-mb=`); the owner; *(2)* `checks/testenv.sh record` | at init; *(2)* at develop's test-environment step | `key=<number>` lines: `stacks`, `memory-headroom-mb`, `claims-per-slice`, `wall-hours-per-slice`, `court-seconds`; *(10)* `builder-context-tokens` (400000); *(15)* `chunk-seconds` (a close batch's chunk size in recorded case seconds, default 1200); *(2)* `unverified-rows` (60 per environment), `env-mb` (one environment's measured peak), `testenv=proved\|one` (two or more environments proved side by side, or one); *(13)* `testenv=proved harness=<cksum of docker-compose.test.yml>` — the harness it was proved on: admission and the checkpoint use `stacks=` only when it matches the requesting checkout's harness, else one environment; a bare `testenv=proved` reads as proved on no known harness; *(12)* `progress-notify` is gone — nothing is sent; *(17)* `builders-target=<n>`, the owner's: how many builders at once, shown by the progress table, never enforced; *(24)* `silence-minutes` (20), `startup-minutes` (60), `run-limit-minutes` (1440) — a test run's silence, start-up and run limits, read when it is requested |
| `.vid/windows` *(0.26.10.29.3; 0.26.11.1.3)* | `sh checks/lib/wsl.sh notice` (init's first step, create-prd's when standalone, and the starts of /vid run, /vid plan and /vid develop), which checks once that WSL starts and records the answer, with no question (*(0.26.11.1.3)* the question, `ask` and `record`, is cut); the owner, by editing it | once per machine, only on a native Windows shell; at the main checkout (the parent of `git rev-parse --git-common-dir`; outside a repository, the working directory); untracked | `wsl: yes` (WSL started) or `wsl: no` with a `# WSL did not start <UTC>` line: with `yes`, the courts run directly (prd, inventory, design-join, imports, seams, stages) re-run under WSL, never by themselves under a git hook; *(FB-7 D1)* in ticket mode, at the main checkout, a commit's hooks (pre-commit, commit-msg, post-commit) re-run there whole; with no file they run natively; while the file exists nothing is checked or said again, and deleting it checks again; builder worktrees and other sessions read the main checkout's |
| `.vid/reviewers` *(0.26.10.29.3, phase 2)* | `sh checks/lib/wsl.sh reviewers record yes\|no`, on the owner's answer to the one second-reviewer question (asked at the first whole-mode review, only when `codex` is on the PATH); the owner, by editing it | once per machine; at the main checkout, beside `.vid/windows`; untracked | one line, `codex: yes` or `codex: no`: with `yes` (and `codex` still on the PATH; `sh checks/lib/wsl.sh reviewers` prints the answer), every round of the whole-mode reviews (create-prd's §10, 7b, the final passes) has a second reader, Codex, beside the fresh agent; while the file exists the question is not asked again |
| `.vid/briefs/<pass>-<n>.md` *(0.26.10.29.3, phase 2)* | the session that starts a review pass (vid-create-prd, "The second reader") | once per pass run that Codex reads, before it starts; `<n>` counts that pass's briefs | the pass's brief: its pass file and its inputs, as paths only, never their contents; Codex is started with one short sentence naming this file |
| `.vid/reviews/<pass>-<date>-<n>-r<round>-<reader>.md` *(0.26.10.29.3, phase 2)* | the session that started the pass, from the reader's return, verbatim | once per reader per round, before the return is read; `<n>` counts that pass's runs that day, `<reader>` is `agent` or `codex` | the whole report, unedited; *(0.26.12.22.0)* a `strength` or `merge-review` report's first line is its reader's own, `read:` and the ids it judged (`read: table` for the table pass), or, where `lens --brief` wrote its brief, the files that brief lists; the PRD's findings rows for that review are written from these files, every finding one row, and the `review:` line's count is of those rows |
| `.vid/reviews/strength-read` *(TS-2 L)* | `checks/inventory.sh lens --read <report> …`, once the strength pass's readers returned (*(0.26.12.22.0)* the reports are named; before, none was, and every row was kept) | written whole | the rows as that pass last read them, `<id> TAB <the row's words, its test field and proof left out> | <each item of PRD.md it names>`, a checklist line `checklist: <line> TAB -`; `inventory.sh lens` lists each that reads otherwise now, and the plan's strength pass reads those alone. No file: every row is read. *(0.26.12.22.0)* First, a line for each report kept, `read-by TAB <the report's file name> TAB <its first line, `read: <ids> [checklist]` or `read: table`>`: a row, an attack, a rule or the checklist is kept from a report that names it (a difference, an exception, a suppression or a seam also with a `read: table`), and in an open init `inventory.sh lens --ready` counts from these lines what no reader has read. A file with none was written by an older ViD: its rows still count for `lens`, and for `--ready` nobody has read them |
| `.vid/readings/issued` *(0.26.12.22.0)* | `checks/readings.sh brief` (`inventory.sh lens --brief <pass>`) | a line appended for each reader a brief was written for; never edited | TAB-separated: the report's file name, the pass, the place it is asked at, the round, the plan's folder or `-`, the init it belongs to (its start event's `at=`), the brief's folder, the reader's number. A report counts only when it is named here A report `void: I have read before` (its reader had begun another brief of this project) counts for nothing; the next brief goes to a helper started anew |
| `.vid/readings/<pass>-<date>-<k>/` *(0.26.12.22.0)* | the same | one folder a call | `brief-<n>.md` (what reader n is started with), the files it lists, each at most 24,000 bytes or one longer line (`the-pass.md`, the documents, `part-<n>-<k>.md`; a long document `<name>-1.md` …), `whole/` (each document uncut), `sizes`, and `held-<n>`: `role TAB <part\|whole\|second>`, `file TAB <a document>`, and in a part `item TAB <id> TAB <its words then> TAB <its requirements' words> TAB <the id as the list writes it> TAB <the files that hold it and what it is judged against>`. The report's first line names files, `read: <file> …`; an item is read when all the documents and its own files are named, a reader of documents read all or nothing; an item whose words changed since is unread again; for the choice reader's second part `first-return.md`, the blind first part's reports alone, less void ones |
| `.vid/readings/for-<pass>.md` *(0.26.12.22.0)* | the session that starts the readers | anew before a call of `lens --brief` | what only it holds: from round 2 on its recommended answer to each question open for the owner, `<target> \| <the answer>`; for `genus-lens` the accepted candidates and the seams proposed as `shared:` |
| `.vid/asked` *(0.26.12.22.0)* | `checks/inventory.sh notes --ask` and `--asked requirements\|tests` | a line each time | TAB-separated: `begin`, `requirements` or `tests`, the highest note number then; and, once closed, `<which>`, the id, `note` (a line of NOTES.md added since names it) or `nothing` (looked at, nothing new), the words of the requirement as it was asked: changed since, it is asked again |
| `.vid/close/<slice>.rows` *(3)* | vid-develop (the orchestrator or builder that made the change) | before each selected close, from the closing steps' diff | the rows the builder names as affected, one line each — `ROW-<id> \| <one-line reason>` — and `note \| <what was checked>` for a change to shared paths or uncited code; read by `checks/metrics.sh close-rows` as set 5 |
| `.vid/plans/<hash>.plan` *(2)* | `checks/plan.sh change` | every accepted plan, copied whole when its change is recorded; never edited or removed | the plan a `step-start` was admitted under — with the events, what every started step held, rebuilt without RUN-STATE |
| `.vid/PROGRESS.md` *(2)* | `checks/progress.sh --record` (the observer hourly and after a plan change; the session) | a table appended per update, newest last | the progress update — the fixed table below; the newest section is current |
| `.vid/home` *(2)* | `checks/plan.sh home --brief <f>` | a builder worktree's first act | one line: the absolute path of its run's home, where its receipts, events and amendments land |
| `.vid/grades/YYYY-MM-DD-grade.md` | vid-grade | one per grade (`-2` for a second the same day) | the ranked findings table, with an `adjudication:` cell per row; *(4)* the header's `graded: <commit, 12 hex>` and `dirty: yes\|no` (the worktree had uncommitted changes) name what was graded |
| `.vid/run` *(4)* | `checks/event.sh` (through `checks/run.sh id`) on every `stage … state=start`; `checks/run.sh new` and `label` | created at the first stage start at the run's home; renewed when the project was copied (its `path=` is not the home's) or by `run.sh new`; `team=` and `series=` set by `run.sh label` | `key=value` lines: `id=` (the UTC time plus 6 hex), `path=` (the home when the id was made), `start=` (HEAD then, or `none`), `parent=` (the id it was renewed from, or `-`), `parent-start=` (the parent's `start=`), `copied-at=` (HEAD when a copy was detected, or `-`), `created=`, `team=`, `series=` (`unknown` until set). One id per trial, kept through handoffs, restarts and refreshes of `checks/` |
| `.vid/run.parent` *(4)* | `checks/run.sh` | when `.vid/run` is renewed | the file it replaced, whole |
| `.vid/plans/decisions/<id>.why` *(4)* | `checks/plan.sh change`, inside a develop run under the gate | one per plan change, accepted or refused; written once, never edited | `key=value` lines: `id=` (the UTC time plus the candidate hash), `at=`, `result=accepted\|refused`, `what=`, `prev=` (the last accepted plan's hash, or `none`), `candidate=` (the hash of the raw block, taken before validation), `commit=` (HEAD), `trigger=`, `evidence=`, `expect=`, `alternatives=` (`-` when not given; the trigger, expectation and alternatives are the model's declaration), `refusal=<first line>` when refused; *(17)* `not-needed-by=<step ids>` and `not-needed-why=<one line>` when given. What moved between two plans is not stored: it is computed from the two kept blocks. *(17)* A strategy decision, `<UTC>-strategy.why` (written by `checks/plan.sh strategy`): `id=`, `at=`, `result=accepted`, `what=strategy`, `set=`, `by=owner`, `commit=`, then a line `words:` and the owner's words verbatim to the end of the file |
| `.vid/plans/decisions/<id>.plan` *(4)* | `checks/plan.sh change` | beside each `.why` | the candidate block whole, accepted or refused, a block that does not parse included |
| `.vid/shares/<run>/` *(0.26.10.28.7)* | `sh checks/share.sh build` (through `/vid:vid-share`, the user) | one folder per share, its summary beside it; rebuilt when the user leaves a part out; nothing else of the project changes | the bundle in the share form: RUN.md, FINDINGS.md, `findings/`, MANIFEST.json and MANIFEST.md, `records/`, `logs/`, `conversations/`, redacted and scanned; never part of a later share's `records/`; *(phase 8, SP-F31)* `next/people` and `next/slack-names`, at any depth (the restore's `replaced/<time>/next/` copies too), are listed left out, why "the people list or the chat name list: names, never shared"; *(DEC-2)* so are `next/slack`, `next/looked` and `next/slack-send/`, and `[REDACTED:chat]` stands for a chat message's link, for the words of an item of the owner's list made from one, and, in the conversations, for what a chat tool or a read of the folders of what was said gave back; one `left-out chat` line of the summary says so. A sentence of ViD's own that repeats a message stays |
| `.vid/exports/<run id>-<UTC>/` *(4)* | `sh checks/export.sh [--out <dir>]` (the owner) | one folder per export; the export changes nothing else | `manifest.tsv` (`<kind> <path> <bytes> <sha256> <source> <captured>`, tab-separated; kind `file`, `part` — a file over 95 MiB cut into `<path>.part-000` … —, `split` — that whole file's bytes and sha256 — and `missing`), `export.tsv`, `vid/home/` (the home's `.vid/`, `exports/` left out; *(phase 8, SP-F31, AC-3)* `next/people`, `next/slack-names` and `pages/SPEC.*` left out too, wherever they sit; *(DEC-2)* and `shares/`, `next/slack`, `next/looked` and `next/slack-send/`, with `[REDACTED:chat]` in the records for a chat message's link and for the words of an item made from one; `transcripts/` is whole, as ever), `vid/worktrees/<name>/`, `repo.bundle` (every ref, plus `refs/vid-export/tree/<receipt>` per receipt tree), `transcripts/<folder>/`, `plugin/<version>/` |

### PRD.md

- **Grammar.** The header line `grammar: <x.y.z>` before the first `## `.
  `0.9.4` and later (compared component by component) carry the features
  block and the decision labels; `0.9.5` and later also carry `plain:`; a
  file without the line is legacy. A grammar line is never lowered.
- **Machine blocks**, each a fenced block named below; `#` lines inside
  are annotations:
  - ```` ```vid-prd ```` — the items, `ID | type | tier | statement |
    <label>: <value> | …`. Demand items are `REQ-NNN` (types
    `functional`, `nfr`, `ux_flow`, `data_entity`); frame items `INV-`,
    `NG-`, `RISK-`, `HYP-`, `OUT-`, `MET-`, `CON-`. Labels a reader may
    use: `fail-if:`, `serves:`, `feature:` (one `FEAT-NN`, on every demand
    item and invariant under 0.9.4), `plain:` (the rule in one plain
    sentence, at most 30 words, no ids, on every demand item and invariant
    under 0.9.5 — what a viewer shows the owner), `authority:` (`authoritative` |
    `provisional` | `pending`), `confirms_via:`, `source:`, `phase:`
    (`pilot` | `later`), `together:` (why an item of more than 10 numbered
    failures is one decision), `table:` (several conditions, `<condition>,
    <condition> -> <result>; …`; `?` a cell nobody decided, an open question
    naming the item), read with the fail-if by `prd.sh --failifs`.
  - ```` ```vid-prd-features ```` — `FEAT-NN | goal label or - | name`,
    the parts of the product the owner would name.
  - ```` ```vid-prd-answers ```` — the decisions: `A-NNN | <tier> |
    <date> | Q: … | A: … | settles: … | importance: priority | shown:
    pause-N <sum> | delegated: yes`. The tier `human` is the owner's decision,
    `model_proposed` a decision VID took; `importance: priority` marks the
    owner's big decisions; `delegated: yes` (0.26.10.29.3 R2) a human answer
    VID wrote under the owner's delegation, until the owner confirms it
    (restated without the field).
  - ```` ```vid-prd-mechanisms ````, ```` ```vid-prd-contract ````,
    ```` ```vid-prd-findings ```` — the thesis mechanisms, the coverage
    contract, the review findings. A findings row is `F-NN | pass |
    severity | target | disposition | evidence: …`; pass `red-team |
    audit | review | lens | final | strength` (`strength`, the test
    list's strength pass; 0.26.10.29.4 phase 3 R1); a target names items, mechanisms,
    dimensions or answers, the thesis or the seed, or another document by
    form only (`INVENTORY.md:ROW-12`, `DESIGN-BRIEF.md:D-149`, a bare
    name; 0.26.10.29.3 phase 2 R6).
- **Review lines.** *(0.26.10.29.3 phase 2 R2)* A review's record is a line
  `review: <delta|whole|final>, round <r>, <n> findings` (a final review
  adds `, read: <files>`; a whole or final review's repair append says
  `, 0 findings, see <its heading under ## Findings>`), in the append
  section of a delta review or the dated `### ` heading under
  `## Findings` of a whole or final one; `<n>` is the rows of the
  findings block(s) under the same heading, checked by `checks/prd.sh`.
  Phase 1's `review: delta, <n> findings` reads as round 1, its count not
  judged.
- **Open decisions.** `VID-QUESTION: (OQ-n) A-NNN — <question>` lines ask
  the owner to confirm a VID decision; `RESOLVED: (OQ-n) A-NNN` closes one.
- **Appends.** Everything under `## Appends` supersedes by the latest-wins
  rule.

### INVENTORY.md

The ```` ```vid-inventory ```` block; its first line `grammar: 0.9.3` for
a 0.9.3-or-later project. Rows:

    ROW-NNN | kind | subject | actor/state | marker | obligation | derived-from | test

- `kind`: `surface` · `journey` · `shell` · `behavior` · `reachability`.
- `derived-from`: `REQ-NNN` ids and/or design markers (`P03/expired`).
- `test`: a ledger test path, or `owed: <reason>` (`owed: paid by /vid
  deploy gate N — …` is paid at deploy). *(29)* `owed: spec-only — first
  stage` on a row ratified at a spec-only init whose test is not written yet
  (the code skeleton writes it), `owed: spec-only — ticket` on a row appended
  under ticket mode (its ticket carries it); legitimate on the par line, its
  count `spec-only=<n>` in the class split after `prerequisite=`. *(phase 8,
  AC-2)* `owed: sign-off — <who> · <record> · <gate>[ · signed <YYYY-MM-DD>]`,
  evidence a named person signs off outside the harness (signed, the row's state is `signed` *(0.26.12.22.0)*), `<gate>` `stage <N>`
  or `/vid deploy gate <1|2|3>`; paid by its `signed` part, written in the
  owed field itself. In ticket
  mode a row's `test` field is a path under `tests/` in ViD's copy — the
  file at the path it has in the code repository — and never carries a
  `proved-red:` stamp.
- `rule`, `seam` and the governance rows sit in the same block; their
  first field is the word `rule` or `seam`. A `seam` row may carry
  `module: <module id>` *(22)*.
- *(41)* Two failures or more in one obligation are numbered, `Fails if
  (1) <a failure>; (2) <a failure>`, in a `ROW-` row of any kind but
  `journey`; `checks/inventory.sh` prints a `NOTE` for a row over 6 and
  counts it as `over-six=`, last on its `inventory notes:` line, unless the
  row carries `together: <why one repair mends them all>`. Labelled fields
  after `test`, on a `ROW-` row of any kind but `journey`, a `hostility` and
  a `rule` row: `cases: [1] <…>; [2] <…>`, part of the row's words (one
  added or changed resets the row), and `added: <the harm it prevents>`.
- *(41)* `sh checks/inventory.sh notes` reads NOTES.md against this file, in
  silence where there is none: `GAP  N-<n> (<item>) — <why>` for a note with
  no end or one that is not there, exit 1; `OWED`, for an end still owed while
  HEAD holds no row of the item; `NOTE  N-<n> (<item>) — …`, for an end that
  is a question answered since; `NOTE  <row> — …`, for a skipped case number
  or a fail-if cut off; then `notes: <n> read, gaps=<g> owed=<o>`.
  `checks/land.sh`'s dry run and `checks/plan.sh change` refuse on a GAP.

### ARCHITECTURE.md's vid-code block *(29)*

Ticket mode only (vid-plan; vid-replan wrote the test facts and `run-full:`, old ticket mode, removed in 0.26.10.28.1): the code repository on GitHub, by
name only, one `key: value` line each in a ```` ```vid-code ```` block —
`repo: <owner>/<name>`, `labels-prefix: <empty, or a prefix>`; once the code
skeleton is merged and checked, `test-framework:`, `test-dir: tests/<dir>`,
`run-one: <the command that runs named tests>`, `ci-workflow: <the
workflow's name>`, `report: vid-junit-<run attempt>`; *(31)* `run-full: <how
the full run is started>` — the skeleton's CI runs every test only on a
manual start of main. Committed alone.

### ANSWERERS.md *(29)*

Ticket mode: one line per area in a ```` ```vid-answerers ```` block — `<area:
feature ids, or all> | <name> | <how reached>`. A question card names the
answerer of its area (vid-replan's question cards: old ticket mode, removed in 0.26.10.28.1).

### Ticket mode's files — .vid/tickets/, .vid/replans/ *(29)*

The first ticket mode's alone (vid-plan's publish, vid-replan): old ticket mode, removed in 0.26.10.28.1. *(33)* Its `.vid/code/` and `.vid/pages/` entries,
which the rebuilt flow writes and reads too, are under "The ticket flow's files" below.

- `.vid/tickets/map` — one line per thing created on GitHub, written by
  `checks/github.sh publish`: `label name=<label>`, `milestone stage=<n>
  number=<n> hash=<12>`, `step step=<id> number=<n> hash=<12>`, `ticket
  number=<n> step=<id|-> kind=feature|fix|skeleton brief=<file> parts=<n>
  hash=<the written: hash>`.
- `.vid/tickets/state` — `github.sh pull`'s reading: `ticket number=
  state=OPEN|CLOSED labels=<names|-> taken=yes|no` and `pr number= ticket=
  state=open|merged|closed draft=true|false head= merge=<sha|->`.
- `.vid/tickets/pr-<n>/` — a pull request naming a ticket: `meta` (the same
  fields), `body.md`, `comments/<k>.md`, `runs` (`run id= attempt= sha=
  workflow=<spaces as %20> event= status= conclusion= repo=`, each run of its
  commits) and `artifacts/<run>-<attempt>/` (the report downloaded as
  `vid-junit-<attempt>`; `<run>-<attempt>.none` when that download failed: no
  report). `.vid/tickets/commit-<sha>/` holds main's runs at a stage's last
  merge the same way.
- `.vid/tickets/PLAN.md` (`checks/ticket.sh plan-md`) — the plan page's
  source; `.vid/tickets/skeleton.md` (`ticket.sh skeleton-body`) — the
  skeleton ticket, a `kind: skeleton` header, `quoted-at:`, `base:`, a
  `written: ticket.sh skeleton-body <hash>` stamp.
- `.vid/replans/<round>.md` — a replan's report (its page rendered under
  `.vid/pages/`).
- **A ticket on GitHub:** parts of at most 60,000 characters, each opening
  with a ```` ```vid-ticket ```` header — `issue= step= stage=
  kind=feature|fix|skeleton part=<k>/<n> hash=<the written: hash> base=<code
  commit> branch=vid/<issue>`, part 1 adding `rows:` and `run:` — and ending
  `<!-- vid-ticket end part=<k>/<n> -->`; part 1 the issue's body, the rest
  its comments. **The return block, `vid-return 1`:** one ```` ```vid-return
  ```` block at the end of a pull request's description: `ticket: #<n>`;
  `rows:` then one line per ticket row, `<REQ-id>/<ROW-id>
  pass|fail|not-run ci: <run id> [reason: <one line>]`; `decisions:`,
  `discovered:` (`early-technical|user-visible|new-work: <line>` or
  `blocked-by: #<n>`), `law-needed:` (`<ROW-id>: <why>`) and `questions:`,
  each a list or `- none`; the skeleton ticket's block `rows: none` and one
  `skeleton: <key>: <value>` line each for test-framework, test-dir,
  run-one, ci-workflow and report, *(31)* and run-full when its ticket asks
  for it; *(31)* one `ci-scope: <selector>` line, equal to the ticket's CI
  scope's selector when it has one. **The skeleton contract's artifact:**
  every CI run publishes its JUnit XML report as `vid-junit-<run attempt>`,
  each case `<test path>::<test name>`, the name carrying the ROW id.
- **Outside ViD's records, in the stand-in's clone:** `.git/vid/` (its
  fetched tickets, reviews and claims), `.git/vid/sessions` (`verb=
  session= transcript= at=`, one line per stand-in verb start), and the
  `Stand-in: worker-<k>` / `Stand-in: approver` commit trailer on the root
  commit, every claim commit and every approver's merge.

### The ticket flow's files *(33)*

The rebuilt ticket mode's records, at the top of ViD's repository (the run's home): its plan, its tickets, what the
dev side sent back and what ViD decided. Each script writes only under `.vid/`, reads no code but the bare copy and
runs nothing of the code repository. `checks/github.sh state-save` saves `.vid/decide/`, `.vid/tw/`, `.vid/tell/`, `.vid/plan/`,
`.vid/plans/`, `.vid/results/*.txt`, `.vid/design/`, `.vid/design-delta/`, RUN-STATE, the budget, the events and the findings log to the state repository's
`vid-state/records` (*RECORDS-REPO*: the repository `state-repo:` names, else, in a project saved or approved before that setting, the spec repository; after a move the old
place's `vid-state/lock` names the session `the-records-moved-to-<owner>/<name>` at a time in the year 2100, so no folder left behind starts or saves), and `state-restore` brings them back. *(SPEC-ON-GITHUB)* Where the settings name a `spec-home:` in use, the spec itself, HEAD and `refs/vid/*`, is saved there first and restored from there, `home.head` in the records naming its commits, and the records hold no `home.bundle`; `.vid/round/`, `.vid/code`, `.vid/pages/`,
`.vid/state-at`, `.vid/home-at`, `.vid/home-claim`, `.vid/spec-folder`, `.vid/change-<n>.lock`, `.vid/change-<n>.new.lock`, `.vid/change-<n>.failed.lock`, `.vid/ask.lock`, `.vid/console-at`, `.vid/console-post.failed`, `.vid/lock-session`, `.vid/lock-at`, `.vid/replaced/`, `.vid/landing/`, `.vid/landing.lock` and
`.vid/decide/tmp.*` are never saved. *(call-cost part 4)* The git folder's `vid-call/` (the call's folder: the sign-in, the
repositories' addresses, the count of GitHub calls) and `vid-records.git` (the saved records' head this checkout last saved or
restored, kept as a local ref) are scratch, not records, like the spec model's `vid-cache/spec-model/`. *(call-cost part 6)* The
call's folder also holds the call's start time (`start`) and the call's derived parts (`parts/`, worked out once between two writes
and dropped at any write, and their log, `plog`); BL2-2's kept results (`vid-cache/<part>/`, the call's note `vid-cache/call`) are
cut, and no record changes with them. *(call-cost part 8)* In GitHub manual it also holds the mark of a read made in this call
(`read`), the issues this call's writes named since its last read (`posted`, so its own work's scoped reads read them again) and
the hub's read once a call (`hub`, `ok` or `failed`); scratch too, and no record changes with them. The git folder's `vid-round/` is GitHub auto's round's folder, the same
scratch for one round, from `round.sh step` to the end of `round.sh next` (a step replaces one a round that died left), with each
step's readiness among its parts (`parts/ready/`); no record changes with it. A row's *(v0.26.10.x)* names the
release that began the file; *(33)* is when this contract first lists it.

| path | writer | when | what a reader takes from it |
|---|---|---|---|
| `.vid/tw/settings` | `checks/planner.sh setup` (the owner's setup answers, *(v0.26.10.26.7)*; `labels-prefix:` added empty when missing); the owner, by hand, for the rest | at the setup sitting and each later setup answer; an owner's edit | `key: value` lines: `layout: separate\|one`, `team: <name> \| <area> \| strict\|core \| <people>` (one a team), `split:`, `github-mode: auto\|team` (who works the tickets, ViD's own DevAgent or an outside team's, asked with no default, *(v0.26.10.28.8)*), `repo: <owner>/<name>`, `spec-repo:` (*FB-3 B2*: none with `layout: one` in GitHub manual), `labels-prefix:`, `open-tickets:`, `state-repo:` (*RECORDS-REPO*: ViD's own private repository for its records and its lock, asked in both GitHub modes; none only in a project saved or approved before, whose records are in the spec repository; in GitHub auto one that names the spec repository counts as none; written in such a project by `checks/github.sh state-move` alone), `spec-home:` (*SPEC-ON-GITHUB*: the private repository the spec lives in, none of the other three; asked in both GitHub modes before the plan's first approval, absent in a project approved before the question until its owner names one; no other name once `.vid/tw/home-first` stands), `spec-path:`, `spec-stamp:`, `spec-publish: vid\|hand` (*FB-3 B1*: who publishes the folder in GitHub manual, `vid` while missing); *(FP-P1 F-38)* `title-rule: <an extended regular expression>` (every ticket title ViD posts in GitHub manual matches it; recorded only while `issue-form:` is set); the round's `ticket-hours:` (8), `quiet-hours:` (2) and `stand-in: on` (off by default, never written by ViD); the close's `close-chunk-minutes:` (20) and `close-wait-minutes:` (180); *(0.26.12.17.0)* `slow-files: <minutes> <minutes> <hours> <minutes>` (5 3 2 10): a test file is slow over the first a time, or over the second once it has used the third in all, and the owner is asked over the fourth; a line that is not four numbers is said, and those four used; *(phase 8, AC-5)* `wait-tick: <30..600>`, the round's wait's tick in seconds, written by `planner.sh setup wait-tick <s>` (`wait-tick default` removes the key) and read by `round.sh wait` as its tick when `VID_WAIT_TICK` is unset. *(THREE-LAYERS, step 2)* `spec-writer: helper\|command: <a shell line>`, who writes a change to the spec the delivery itself asks for, by `planner.sh setup spec-writer`; *(THREE-LAYERS, step 3)* `home`, whoever opens the spec from its home on GitHub, taken only with a home in use; `here`, or no line, the planner's own conversation. A default ViD wrote is no answer: `planner.sh setup "not yet"` writes no key; *(PD §2.1)* the registry, `devagent: <name> \| lanes: <lane> … or - [\| stage] \| engineer: <login> [\| model:] [\| time-limit:] [\| agent-time-limit:] [\| agent-turn-limit:] [\| deploy: local]` (one a DevAgent, every one written by one `planner.sh setup devagent` answer, read by lib.sh's `devagents`); *(the DevAgent messages)* `tell-wait-minutes: <minutes>`, the owner's, by hand: how long a message of ViD's may stay unread before it is said (30) |
| `.vid/tw/devagents-dropped` *(PD §2.1)* | `checks/planner.sh setup devagent` | at each accepted registry answer that drops a name | `<name> TAB <token>` a line, each name an earlier answer held and this one does not; added to, never shortened: a token stays its first name's for good, and the round keeps a dropped name's manifest marked retiring |
| `.vid/tw/log` | `checks/github.sh` (each act on GitHub: tw-post, tw-close, tw-sync, code-setup, spec-setup, state-setup, spec-export, spec-publish, tw-reopen, the asks) | appended, one line an act | the writer's and the asks' history: `published\|amended <n> <the meta's fields> parts= at=`, then `sent <row> ticket=<n> hash=<h>` a row; `withdrawn <n> decision=`; *(FP-P3 R3)* `noted <n> qhash= export= at=`, a comment posted by `tw-act note` for a change that touches no row, in GitHub auto (the writer's `due` compares a ticket's quoted text against its newest published, amended or noted line); `sync main=<sha>|none|absent open=<n,…>` (*v0.26.10.28.2*: `none` an empty code repository, `absent` heads but no main; a failed read writes no line); `export <c> from=<ViD commit> state=pushed\|local\|unchanged` (*FB-3 B2*: `local`, kept in the project, with `layout: one` in GitHub manual); `repo\|spec-repo\|state-repo <name> created\|exists at=` (*FB-2 A1*: each repository the setup names, made at the connect when missing, private and empty); `spec-home <name> made\|exists at=` (*SPEC-ON-GITHUB*: written last by `home-setup` or `home-open`; the home is in use from this line); `spec-published pr=<n\|-> export=<12 hex> path= stamp= at=[ by=hand][ words="<w>"]` (*FB-3 B1*: `by=hand`, the team's own publish ViD read, `pr=-` at main; *FP-P1 F-42*: ViD's own logged once its pull request exists, and, when an open one is reused, once it and its publish ticket are given this publish's title and body); `spec-failed export=<12 hex\|-> at= why="<the line, GitHub's words in it>"` (*FB-2 B2*: each folder publish not finished, exit 5, no reader keys on it); `landed <draft> ids=<id,…>[ stays=<id,…>] at=` (`checks/land.sh`, each landing of the door's: the ids it reset; *(PT-12)* `stays=`, in GitHub auto, those of them that are a disputed criterion the owner loosened, or the one that gave way: the open ticket that holds such a row keeps it, and its evidence counts from the `amended` line there whose `restated=` names it; every other id, and every one of a line without the field, leaves a ticket published before the line); `lock-closed session=<s> words="<w>" at=` (`lock-free --closed`: the owner's word that the conversation holding the lock is closed, its lock freed); `reopened <n> at= open=left[ words="<w>"]` (*FB-2 A3*: an open ticket its dev side left, reopened with one comment); `asked <n> close\|deploy\|grade step=\|stage= commit= at=` — what admission, the writer's `due`, the results reader and the round read for which ticket holds a row *(41: a row whose test field is `owed: owner-decision …` and that no line here holds is left out of every ticket until it is answered)*; *(phase 8, SP-F66 c)* `published <n> <the writing's meta line 1> taken-over=comments writing=<12 hex> at=<UTC> words="<w>"`, written by `tw-hand record` for a ticket the owner posted by hand, with no `sent` line and no `parts=`; it also writes `.vid/tw/out/issue-<n>.md` (the step's writing with the number in it) and `.vid/tw/body/issue-<n>` (the kept body ids); refused, with nothing written, in GitHub auto, with no words, for an issue on record (`published`, `asked`, or a `spec-ticket … issue=<n>`), a step not in the plan or an issue not open; *(RECORDS-REPO)* `state-move to=<new> from=<old> words="<the owner's yes>" at=`, `state-moved to= from= head=<the records commit copied, or none> at=` and `state-cleared from= at=`, written by `state-move` as ViD's records move to a repository of their own: before anything is copied, when the setting changes, and once the old branch is gone; a move is under way while the newest `state-move` has no `state-cleared` after it (lib.sh mvup), and the next start goes on with it; *(CONTRACT-DOC)* `contract <n> <auto\|manual> at=`, the number of the contract with the dev side, once ViD's open work on GitHub says it on its labels (`checks/github.sh contract-sync`) |
| `.vid/tw/in-charge` *(SPEC-ON-GITHUB R6)* | `checks/github.sh in-charge --first` (the first start with a home), `in-charge --take` (a take-over, `home-open`), `hand-over` | at each | `in-charge <login> since=<UTC> by=<login> words="<their words, or ->"` a line, added to, never changed: the newest names the one person in charge of the spec; `by=` who said so, `-` where nobody was asked |
| `.vid/tw/changes/log` *(SPEC-ON-GITHUB part 2, R12 to R14)* | `checks/change.sh` `read`, `check`, `reviewed`, `land`, `no` | at each step of a change, with a home in use | what became of each change to the spec somebody handed in, `<state> #<n> <head, 40> at=<UTC>[ <fields>]` a line, added to, never changed: the newest line of a `#<n>` says how it stands. `seen by=<login>`, a head read and due for its check; `checked`; `review count=`, a fresh agent's review is wanted; `asked count=<changed>,<added>,<reached> s5=ok\|no`, a question of the owner's, `ok` where a yes given on GitHub is taken for it; `yes count= by=owner\|delegate\|<login> words="…"`, recorded before anything lands; `landed commit=<40>`; `in commit=<40>`, its writer told; `back[ said=yes] words="<why>"` and `no[ said=yes] words="…"`, `said=yes` once it is said on GitHub, owed till then; `gone`, closed by a person |
| `.vid/tw/changes/others` *(SPEC-ON-GITHUB part 2, R12)* | `checks/change.sh read` | when one is first seen | the number of each open pull request in the spec's home that is no change, a line each, so each is named once |
| `.vid/tw/changes/<n>/` *(SPEC-ON-GITHUB part 2, R12, R13)* | `checks/change.sh` | at a read that finds it otherwise; `say` and `place` when they are owed | a change as GitHub had it at the last read: `change`, `<n> <login> <head> open\|closed\|merged <branch>`, tabs between; `body`, its text; `says`, `<login> edited\|as-written <UTC> <text>` a comment, tabs between; `edited`, when the text was last edited, empty when never. `say`, the answer sent back, refused or taken in, as it is or will be said there. `place`, while its yes waits for the plan (GitHub auto): the ids of its new tests, or `<ids or -> — <what planner.sh check says of the plan with the change in>` |
| `.vid/tw/changes/<n>/<head>/` *(SPEC-ON-GITHUB part 2, R13)* | `checks/change.sh check`, `reviewed`, `land` | at a check that ends well; removed once the change is in, back, refused or gone, or has a newer head | the result of the check of that version: `draft/`, a draft in `.vid/decide/drafts/<n>/`'s form, made on the spec as it was then; `at`, the commit it was checked on; `count`, `<changed> <added> <reached>`; `renumbered`, `<old> -> <new>` a line; `decisions`, the decision lines new since the change was made that name something it touches; `question`, the question's lines (`change:`, `why:`, `count:`, `renumbered:`, `decision:`, `said by`); `answer`, a fresh agent's review as it wrote it, whose coming ends `round.sh wait`; and after a fresh agent's review found nothing, `reviewed`, the commit it saw, and `review`, its file |
| `.vid/change-<n>.lock`, `.vid/change-<n>.new.lock`, `.vid/change-<n>.failed.lock` *(SPEC-ON-GITHUB part 2, R13)* | `checks/change.sh` | while change `<n>` is checked, answered or landed | **the first a lock, never a record:** a folder naming its holder in `h`, one step on a change at a time. The second, a check's result on its way to its place, named so that no save and no dry run copies it. The third, empty, the sign that a check failed itself: a standing `round.sh wait` ends by it, and the round's next read of the changes, which names the change again, takes it. None is saved |
| `.vid/spec-folder` *(SPEC-ON-GITHUB part 2, R9, R18)* | `checks/github.sh change-open`, `change-who` (each start and each hand-in) | at each | this folder is a spec folder: somebody's own, where a change to the spec is prepared, and no delivery's. `home: <owner/name>`, `address: <its address>`, `login: <who works here>`, `spec-contract: <the number of the delivery's side>`, and the newest `in-charge` line of the home. With it `checks/connect.sh start` and `end` take no lock and save nothing. The folder holds beside it `.vid/RUN-STATE.md` with `mode: tickets` alone, `.vid/plan/setup` with GitHub manual, the drafts made there, and in `.vid/tw/handed` the closed stages, `stage-closed <N> \| told by the home`. In its git: `refs/spec-home/main` and `refs/spec-home/in-charge`, the home as last read, and `refs/spec-home/at`, the commit the last start put it on. *(THREE-LAYERS, step 2)* A file of the one line `asked: <K>` is a folder `checks/ask.sh open` made for request `<K>`, under the machine's temporary folder: `connect.sh start` and `end` do nothing there and `change.sh hand-in` and `yes` are refused; beside it `.vid/asked/request`, the request with every word added since, and `.vid/asked/answer`, its writer's: `draft <d>`, `question <…>` or `nothing <…>` |
| `.vid/asks-read` *(THREE-LAYERS, step 3)* | `checks/change.sh request` | in a spec folder, at each request read there | `<n> <k>` a line: the issue and the count `sent:` of the text read last, which `hand-in` and `answer` go by |
| `.vid/tw/reviews/<k>/` *(SPEC-ON-GITHUB part 2, R2 to R5)* | `checks/spec-review.sh`, and `checks/github.sh review-*` for `round` | at each of its commands, in every mode | a round of an outside team's review of the spec: `look-at`; `pages/`, what the reviewers read; `made`: `commit <40>`, `at <UTC>`, `page <sum> <size> <name>`; `round`, a line each, the newest of a key counting: `until <date>`, `words <the yes>`, `repo <owner/name>`, `at <UTC>`, `base <40>` and `head <40>` (the review repository's commits), `login <who answered>`, `pr <n>`, `ended pushed\|moved at=<UTC>`; `read`, the last read of GitHub, tab-separated: `pr <state> <head> <main>`, `e <key> <kind> <id> <address> <login> <time> <state> <where> <title>`, `b <line>`; `rulings`, tab-separated, added to: `rule <key> <address answered to> spec\|change\|team\|later <UTC> <login> <text> <words>`, `in <key> <address> <commit> <UTC>`, `said <key> <address> <outcome> <UTC>`. On GitHub, in the repository `repo` names alone: `main`, the pages of the ended rounds, and `review/<k>` |
| `.vid/tw/asks/log` *(THREE-LAYERS, step 2)* | `checks/ask.sh` | at each step of a request, where `.vid/tw/settings` has a `spec-writer:` line; no file without one | how each request to who writes the spec stands, `<state> <K> at=<UTC>[ <fields>]` a line, added to, never changed: the newest line of a `<K>` says it. `open`, to be sent; `out session= writer=helper\|command folder="…"`, worked on in that folder; *(step 3)* `out session= writer=home issue=<n> sent=<k>`, an issue of the spec's home, S-12, its text sent for the `<k>`th time; `question [own=<id>] words="…"`; `nothing words="<the line of the spec>"`; `place ids="…"[ why="…"]`, its place in the plan is wanted; `review[ read=yes]`; `back why="…"`; `draft n=<n>`, that draft of `.vid/decide/drafts/`; `done why="…"` |
| `.vid/tw/asks/issues` *(THREE-LAYERS, step 3)* | `checks/change.sh read` | at each read of the changes in which something moved; no file while nothing was ever asked | the last read of the requests in the spec's home, tabs between, in the lines of `checks/github.sh change-list`: `wanted <n> <login> <open\|closed> <time>`, `wbody <n> <a line of its text>`, `wsay <n> <login> <edited\|as-written> <time> <text>`, a comment on it. `checks/ask.sh list` works from it, with no call to GitHub |
| `.vid/tw/asks/<K>/` *(THREE-LAYERS, step 2)* | `checks/ask.sh` | from `new` on; once the request is over `request` and `more` alone stay, and after `here` the draft too, to be read | `request`, the planner's file, `want:`, `verb:`, `item:`, `for:`, `words:`, `because:`, `touches:`, `stays:`, `record:`; `more`, each word added since, after `said <UTC>:`; `draft/`, the writer's draft in `.vid/decide/drafts/<n>/`'s form, brought to the newest commit, and in it `moved`, what changed of the spec since and was not read; `place/`, `plan` and `plan-md` as given, and `at`, what they were given for; `to-read`, what a fresh agent is to read, a reason a line; `answer`, that agent's reading as it wrote it, whose coming ends `round.sh wait`; `reviewed`, what was read: `whole`, `step <row> <step> <8 hex of that step's line and of those it builds on>` |
| `.vid/tw/asks/laid` *(THREE-LAYERS, step 2)* | `checks/ask.sh take` | while it drafts, and after one that was stopped | `laid <K> <the newest draft before> <commit>`, then `<hash or -> TAB <path>` a file laid in the tree: the next call puts each back that still holds what was laid |
| `.vid/ask.lock` *(THREE-LAYERS, step 2)* | `checks/ask.sh` | while one of its calls runs | **a lock, never a record**, not saved: a folder naming its holder in `h` |
| `.vid/tw/home-first` *(SPEC-ON-GITHUB R1)* | `checks/github.sh`, the first save to the home | once | `<owner/name> at=<UTC>`: the spec was saved there, so `spec-home:` keeps that name |
| `.vid/tw/handed` | `checks/decide.sh` (merged, held and failing rows; *(FB-3 A4)* `outside`, the rows the owner accepted outside ViD, labelled `owner at <t>, words "<w>"`, *(FB-3 E1)* ending `; evidence: none, accepted outside ViD`), `checks/results.sh declare` (the engines), `checks/close.sh` (`closed <step>`, fix lines, a stage's candidate), `checks/round.sh` (the interim `closed <step>`), `checks/land.sh` (`reached` lines, a landing's drops), `checks/queue.sh lesson` | appended, and rewritten when a landing drops a row's lines | what later roles hand in, each line ending `\| stand-in: <who>` until their stages: `engines <primary> <other>…`, `engine-split <row>`, `closed <step>`, `row <id> <state> [fault-proven]`, `fix <row> [<row> …] \| <reason> \| <links>`, `lesson <ids> \| <words>` (*41*: of a weak test, or, its words beginning `refused a right product: `, of a test changed because it refused one; both reach the next ticket of the rows), `reached <row> <REQ\|INV id> [<the landing>]`, `candidate <stage>` (it stands for good, so it says a full run was named, never that one is still to come: which run closes a step is `checks/close-candidate.sh`'s `fullrun`) — what `plan.sh start` admits by and the writer reads |
| `.vid/tw/out/` | `checks/writer.sh write` (`<kind>-<arg>.md` and its `.meta`: the log line's fields, then *(phase 7, S2L-d)* `inputs at=<commit> hand=<cksum>` (`at=` the commit the quotes were read at, `hand=` the cksum of `.vid/tw/handed`), then `sent <row> <hash>` a row; `parts` into a folder it is given); `checks/github.sh tw-post` (`issue-<n>.md`, the ticket as published); *(FP-P3 R3)* `checks/writer.sh write note <n>` (`note-<n>.md`, the comment; `note-<n>.writing`, the ticket's writing as noted; `note-<n>.meta`, `kind=note ticket= qhash= plan= export= named=`, then the same `inputs` line *(phase 7, S2L-d)*, `named=` the decisions and sections the note names; at `named=0` the act posts nothing and logs `noted` alone); *(testing strategy, M)* a writing may hold `## Read this first` after its header, made from `.vid/plan/ready`, `.vid/plan/later`, DECISIONS.md's `label: fact` lines, ARCHITECTURE.md's `Service:` and `Old data:` lines and NOTES.md; `qhash=` then covers it too, but `due` leaves it out for a ticket whose newest writing has none, unless an item of `.vid/plan/later` puts one there; a note names each of its items added or no longer there, counted one in `named=` and `checks/github.sh tw-act note` (`noted-<n>.md`, that writing once posted, the base of the next note or amendment) | at each write; at each publish or amendment | the tickets ViD wrote, before and as published; the results reader, the close and the writer's amend read `issue-<n>.md`, its two lists of older rows too, `## Regression rows` and `## Left to the closes` (0.26.12.16.1; the second holds the rows that the step's close or the stage's next full run asks: none but a red one once a step of the ticket's own rows is closed; a ticket with the first alone was published with one whole list and keeps it), and, *(TS-2 K)* while a note is ticket n's newest writing, the results reader and the step's close take from `noted-<n>.md` the regression rows its *Also shown here* brought in or took back (`checks/lib.sh` tkw). The skill reads only the file the write just printed, never one left from before; *(phase 7, S2L-d)* a meta without the `inputs` line (written before) reads stale once |
| `.vid/tw/named` *(0.26.10.29.5, DP-1 R5)* | `checks/writer.sh name <step> <D-id,…>` (RM, an unknown step or id refused before anything is written) | appended, one line a name | `<step> <D-id>,<D-id>…`: the decisions RM named for every ticket of that step, its fix tickets included; the writer joins them to each such ticket's Decisions section whatever their label and always keeps them, a decision about ViD's own settings apart; the section is in the ticket's hash, so a name for a step with an open ticket makes `writer.sh due` owe its amendment |
| `.vid/tw/took` *(BL-B1 R7)* | `checks/lib.sh` took (`took add`): `checks/replan.sh` analyse (`analysis`) and its own proposal (`own`), `checks/github.sh tw-hand` (`amend`, one a ticket amended; `publish`, a new ticket posted by publish, fix or reached) | appended, one line a run, once it has done its work | `<what> TAB <seconds> TAB <UTC>`: how long the newest of each kind took, read by `took say` for the `expected: about <m> min (the last one took <s> s)` line each prints first, by the apply's line for its posts and by `/vid next`'s `proposal due` question (newest `own`); an amendment's seconds are its own and its share of its call's preparation. It replaces `.vid/next/proposal/took`, retired; saved and restored with `.vid/tw/`. Beside it, BL-B1 R4: `writer.sh due --why` no longer prints `why <n> writing -`, as quoted text alone owes no amendment |
| `.vid/tw/read-form` *(call-cost part 2)* | `checks/github.sh round-read` (the read's check, once a form: rfrec) | written whole at a check's end; a read that compares nothing, or one with the tickets while none is published, writes none | `<form> same\|differs\|unsettled <tries> <UTC>`: the batched read's form (github.sh's `RFORM`) and the check's result. `same`: later reads batched; `differs`, or `unsettled` at its third try: later reads today's (a view and a GET each); `unsettled` below three tries, or a record of another form or none: the next read checks again. `<form>p`: a check of a read without the tickets (GitHub auto's), the pull requests alone compared; it stands for such reads, and a read with the tickets checks again |
| `.vid/tw/read-check` *(call-cost part 2)* | `checks/github.sh round-read` (rfrec) | written whole when a check finds items differing | `<item> TAB old\|new TAB <a read line>` a line, `<item>` one of `ticket #<n>`, `sub-issue #<n>`, `assigned #<n>`, `pull request #<n>`: each differing item's lines, today's read's (`old`) then the batched read's (`new`) |
| `.vid/tw/read-said` *(call-cost part 2)* | `checks/github.sh round-read` (rfsay), in GitHub manual alone | appended at a check's result that is said | the `read check: …` line and the first differing items under it; `checks/next-move.sh call` (every /vid next call runs it after its read) prints it and removes it, and so does `checks/next.sh read` at a call's own read (not a move's read again); in GitHub auto nothing keeps it: the line goes to the read's stderr, which round.sh read shows only when the read fails, so it reaches no one there yet (the record and .vid/tw/read-check are written all the same) |
| `.vid/tw/known-findings` | `checks/queue.sh answer` (a finding ruled `known`) | appended, a line once | one finding's words a line: what the owner keeps as a known limit, so it is not asked again |
| `.vid/tw/stood-in-answers.txt` | `checks/round.sh` | appended, only under `stand-in: on` | `<UTC> TAB <row or ticket> TAB <the answer> TAB <why>`: each answer the round gave in the owner's place (a held row with only its evidence missing accepted, a held weak test ruled a known limit, each `--by stand-in`) |
| `.vid/plan/setup` *(v0.26.10.26.7)* | `checks/planner.sh setup` | appended, one line a setup answer; the planner writes no event | `setup-answered key=<layout\|team\|split\|repo\|spec-repo\|spec-publish\|github-mode\|team-rules\|post-rules> value="<the answer>" words="<the owner's words>" at=<t>` (*(phase 8, AC-5)* `key=wait-tick` too, as every setup key writes it); until the first ratify, `planner.sh check` flags each setup key no line covers; `checks/devagent-start.sh` reads the newest `github-mode` line, the GitHub mode, for the start it prints and for vid-run's read-access line *(v0.26.10.28.8)* |
| `.vid/plan/review` | `checks/planner.sh review --in <file>`, `answer <n> keep` | at each review pass recorded; at the owner's keep | `review <r> hash=<h> findings=<k> key=<rk> at=<t>`, then `finding <n> review=<r> hash=<h> key=<rk> \| <row id> \| <why>` each, *(phase 7, PU-review)* `<rk>` the review's key, 12 hex of PRD.md, PLAN.md and the `origin: plan` rows, a line without `key=` (written before) matched by its `hash=`; `answer <n> keep hash=<h> at=<t> words=<…>` |
| `.vid/plan/<the review's output>` | the session (vid-plan: the fresh agent's review, saved under `.vid/plan/`) | at each review pass | the reviewer's `finding <row id> \| <why>` lines or `none`, as it returned them; read once by `planner.sh review --in` |
| `.vid/plan/TEAM-REPORTS.md` *(FB-3 A3)* | `checks/results.sh team --hand` (`/vid:vid-accept-step reports`); `checks/mode.sh manual`, at the switch and each take-stock; by neither while `team-rules` is set (FB-5 B1.7) | at each, whole | the text last handed to the owner telling the team what its reports hold; `checks/next.sh triggers` names it when the text ViD would give now differs |
| `.vid/plan/replan-page` *(FB-3 E3)* | the session (vid-replan, "The re-plan page") | at the re-plan page's first publish | the link of the artifact that shows `.vid/pages/REPLAN-PAGE.html`, one line; each later re-plan page is published to it |
| `.vid/next/proposal/REPLAN-PAGE.md` *(BL-B1 R2)* | `checks/replan.sh` (`analyse`, the apply's own proposal through it, and `page`; the apply writes its reviewers' paragraph again in place) | at each proposal and each `page`; at an apply that shows a review | the re-plan page's markdown, the record, rendered to `.vid/pages/REPLAN-PAGE.html` by `checks/page.sh`, in order: a status line naming `implement-replan "<your words>"`; `## In short` (four lines: the tests changing by kind, the posts and how long they should take, the steps moving teams, the tests left for later) and the counts, each a link to its part, a 0 linking nowhere; `## By kind of change` (`### New`, `Reworded`, `To re-check`, `Retired`, each after `{at: kind-<new\|reworded\|recheck\|retired>}`: a test's words, its ticket's card as a link, what changes, what it comes from); `## By ticket` (a card a ticket after `{at: ticket-<n>}`, `step-<S>` or `followup-<S>`: its team and holder, the plan's change for its step, each test change, a reworded one's Before and Now, whether the apply posts to it); `## Steps moving teams` (a table: step, held by, the plan showed, the plan will show); `## Left for later`; `## What the reviewers said` (one paragraph); `## Heads-ups`; `## What applying does` (numbered); and a last line `{ref: proposal <12 hex> · plan <12 hex>}`. Every test, step and ticket id is in page.sh's grey `{ref: }` |
| `.vid/plan/placement/` *(FB-4 A1)*; `.vid/plan/placement-check/`, the owner's `/vid:vid-placement-review`; `.vid/next/candidate/placement/`, a re-plan's candidate | `checks/planner.sh placements write` (`part-<k>.md`, `listed`, `judged`) and `result` (`result`, `reviewed`); the session (the vid-placement-review skill: `part-<k>.reader`, `part-<k>.refuter`) | at each review of the placements, the first round emptying the folder | the plan's steps and the placements to judge, a part a file; each part's two readers' outputs as they gave them; `result`, tab-separated: `placed round=<r> listed= right= stands= partly= refuted= unjudged= at=` a round, then `finding <stands\|partly> <round> <ids> <step> <rule> <wrong\|doubt> <better> <quote> <harm> <why>` and `unjudged <id> <why>` lines; `reviewed`, the block judged. The pages show it; `ratify` refuses a first ratification, and `replan.sh analyse` a candidate with placements listed, with no `result`; the re-plan's proposal keeps it as `.vid/next/proposal/placements` |
| `.vid/next/contract/<set>/` | the session and its agents (the vid-contract skill); no script reads it | written as the skill's steps go, deleted once the set is proposed | one set of contract blocks being written: `set`, `base`, `spec/`, `effective.txt`, `facts.md`, `conventions.md`, `prep.md`, `trace.md`, `threats.md`, `answers`, `open`, `blocks-<k>.md`, `round<k>/` (the three readers' outputs and `merged.md`), `rounds` (`round <k> <count>`, a line a round), `PAGE.md`, `land`, `drafted.md`; saved and restored with `.vid/next/` |
| `.vid/plan/PLAN-PAGE.md` | `checks/planner.sh page` | at each page | the plan page's markdown, the record; rendered to `.vid/pages/PLAN-PAGE.html`; *(phase 8, SP-J2)* its notes hold `<id>: a journey with no transitions: graded as one row` |
| `.vid/plan/paged` | `checks/planner.sh page` | appended at each page | `paged spec= plan=` — the spec and plan hashes the owner was shown; ratify refuses a plan no page showed |
| `.vid/plan/ratified` | `checks/planner.sh ratify`; `reratify` (a landing's, from `checks/land.sh`) | appended at each ratification | `ratified hash=<h> plan=<plan hash> at=<t> words=<verbatim>` — `planner.sh ratified` and the writer's gate read the newest |
| `.vid/plan/ratified-flags` *(0.26.12.12.0, P9-4)* | `checks/planner.sh ratify` and `reratify` | at each ratification, whole; no file when it let none through | the `planner.sh check` lines that stood and refused nothing, the change having added none of them, a line each; `planner.sh ratified` shuts the writer's gate only on a line added since |
| `.vid/plan/ready` *(FP-P3 R7.2)* | `checks/plan.sh ready <step> read <file>` and `settle` | appended, one line each | `read <step> line=<12> spec=<12> <row>=<12>,… at=<t>`, a readiness read: the step's plan line, the fingerprint of its inputs (`writer.sh inputs <step> --hash`) and each row's inventory line; `finding <step> <k> <number\|contradiction\|world\|modules\|seam> <ids> \| <words>`, one a finding; `settled <step> <k> <decision\|question\|door\|plan\|none> <ref> at=<t> \| <words>`. `plan.sh ready <step>` reads it (`ready <step>`, or `unread …`, `open …`, `waiting …`); the round holds a step's first ticket in GitHub auto until it prints `ready`. *(phase 2, P1-2)* `settled <step> <k> door <n>` may be recorded while draft n waits on the owner, before it lands; a finding reads by its newest settlement, so a later `settled … none\|plan\|door` after a declined door stands; while draft n waits, `plan.sh ready` prints `waiting <k> door:<n>`. *(TS-2 K)* `settled <step> <k> later <row>:<parts>`: the finding's part is an item of `.vid/plan/later`. *(testing strategy, M)* A finding's kind may be `case`, its ids `<row> [<n>]`, its words `<what it names> \| <where it was looked for>`; `applies <step> <row> <id> \| <words>`, another text on the row's subject, no finding and never settled, the newest of a row and text counting; `texts <step> <id>=<12>,… at=<t>`, at each read and settlement, the hash of each text behind a settled finding or an applies line that is no row of the step (a space in an id written `~`, `gone` for one no longer there): the newest of an id changed, `ready <step>` prints `unread text <id>, …`; with no such line nothing is asked. `ready <step> settled` prints the settled points and the applies lines for a second reading; *(TDL-1)* in a `contradiction` finding and as the id of an `applies` line, `ARCHITECTURE` is a line of ARCHITECTURE.md, which has no id: a change to it asks for no reading (its hash in `texts` is always `gone`); the ticket's `## Read this first` is written from them (`checks/writer.sh`); *(TECH-DESIGN)* a part that needs a technical design is a finding of the kind `design`, numbered with the step's others, written by `checks/plan.sh designs read`: `finding <step> <k> design <test ids> \| <size\|once\|same\|ability\|owner> \| "<the promise>" (<id>) \| <looked for> \| <reaches> \| <question>`; its settlements `settled <step> <k> question own:<id>`, `task <key>`, `door <n>` or `none -`, then ` at=<t> \| <words>`; and `looked steps=<n> designs=<n> at=<t>`, one a look at the plan. `plan.sh designs` says how each stands: `open`, `waiting …`, `dropped`, `held`, `not-shown` or `not-held` |
| `.vid/next/designs` *(TECH-DESIGN)* | the session (the vid-tech-design skill) | at a re-plan's analysis in GitHub manual, before its page | the candidate plan's parts that need a design, in the form `checks/plan.sh designs read` takes: `design <step> \| <kind> \| tests: … \| quote: … \| looked for: … \| reaches: … \| question: …`, then `steps=<n> designs=<n>`; shown on the re-plan page and recorded in `.vid/plan/ready` by the apply; saved with `.vid/next/` |
| `proposals/<step>-<k>.md`, `proposals/<name>.md` *(TECH-DESIGN)* | the session's maker agent (the vid-tech-design skill), committed alone in the project's repository | when a design is written, and at each repair or new round | one technical design: how it will work, its heading `Tests and decisions` once it was checked, and a last line `taken: <own:<id>\|task:<key>\|draft:<n>>[, …]` naming what its last round answered. The file named `<step>-<k>` belongs to that mark of `.vid/plan/ready`; one under another name has none |
| BASELINE.md's Owner hints, `- Needs a technical design: "<the owner's words>"` and `- Has a technical design: …` *(TECH-DESIGN)* | the session (vid-init, the vid-tech-design skill) | when the owner says so before there is a plan | the first is marked in `.vid/plan/ready` when the plan is read; the second names a design the owner already has, taken in through the vid-incorporate skill |
| `.vid/decide/pr-<p>-<head12>.txt` | `checks/decide.sh decide` | at each decision, overwritten | the decision on that head, as its comment says it: each row's state and the ticket's (`ticket: accepted` and the like); it names reports, never their words; *(phase 8, part 9 R1, R2)* in both modes it ends with `trend — <k> of <B> decisions: <a> of <n> rows accepted[, <a'> at <previous 12>][; reopened: <rows>]`, and while a row of the ticket is stopped it reads `not yet` and carries `stopped — <why>: each row not accepted waits on the owner's ruling`, each stopped row's line `held — the step stopped — <its line>`; *(TS-2 amendment 1, S)* a row `evidence missing` for missing proof ends with ` — also: <reasons>`, `; ` between them, when it has others its text leaves out: `fault inconclusive, <report>` or `no red and no proven fault` (GitHub auto, a row neither owed, regression nor retested, its case passing and its fault read), then `question open` while the ticket is held by an open question; nothing of it is counted, held or keyed on, and the `.rows` file's line holds it as the comment does; *(phase 8, SP-F33b)* the step form, `.vid/decide/step-<n>-<commit12>.txt`, and its posted comment: a decision at a commit after the requests' own (`requested-step-<n>` is not this commit, and `.vid/results/step-<n>-<that commit>.txt` exists) may hold one line a requested row of the ticket, `request not met — <row>: no test was added since <commit12> (<its words>)`, when no case naming the row there is new since that evidence; it holds nothing, and the word is as without it; *(TS-2 F)* the pull request form too, GitHub auto's: its first decision with the sort read holds a `request <row> — <its words>` line for each `test it` line and `requests open — …`, and reads `not yet` for them that once; a later one may hold `request not met — …`, as may one at the requests' own head asked again |
| `.vid/decide/pr-<p>-<head12>.rows` | `checks/decide.sh decide` | at each decision | tab-separated, a row a line: row, journey, state, what stands under a hold, fault, line, undone, t3, what it has failed as on this pull request, w or p, 1 when a later head must shrink past it, the same before this head |
| `.vid/decide/posted-pr-<p>-<head12>`, `.vid/decide/last-pr-<p>` | `checks/decide.sh decide --post`; `decide` | at a post; at each decision | the comment as last posted at that head (posted again only if it changed); the pull request's newest head decided |
| `.vid/plan/later` *(TS-2 K)* | `checks/plan.sh later`; `checks/decide.sh`, by it, at the decision that shows an item; `plan.sh change`, which takes out a retired row's, ends an item whose row moved into or past the step that was to show it, and renumbers the parts, as `plan.sh later follow` and a new item do | written whole at each change, in both GitHub modes | what a row's own step cannot show, one item a line: `<row> TAB <its numbered failures and cases: (2)[3]> TAB <to: a step, or the deploy-owed row that shows it> TAB open\|carried\|shown\|ruled TAB <why> TAB <evidence>` (`-`; for `shown`, `<pr-<p> or step-<n>>-<head12>`; for `ruled`, `the owner: <words>`). `carried`, with a row as `to`, is that item's end while that row stands: a plan change that retires the row is refused until the part has another place, and an `open` or `carried` item takes one by `plan.sh later` again; an `open` one is read as a request by the decision of its step's own ticket, or of any other ticket whose text holds it under *Also shown here*, keeps that ticket from being accepted already, and holds its stage's close, `5 later:<row>:<parts>`. While an item is not `shown`, a skipped case named for its part is no case of its row, in a decision or a close. No file: nothing is shown elsewhere |
| `.vid/plan/later-at` *(TS-2 K)* | `checks/plan.sh change`, `later` and `later follow` | at each, in both GitHub modes | the git blob of the INVENTORY.md whose numbers `.vid/plan/later`'s parts are (in GitHub manual the applied commit's). At the next one a part gone ends its item, one whose words stand under another number takes it, one reworded stays, each said in a line `ViD plan: shown later — …`. No file: the inventory of the newest recorded plan change |
| `.vid/decide/facts` *(testing strategy, O)* | `checks/decisions.sh add … --label fact`, `record` | at each fact recorded, in GitHub manual alone | `<D-n> TAB <ticket> TAB owed\|told`: each ticket open then that the fact touches, by a row it holds or a module of its step; `owed` until its comment, `vid: fact <D-n> — …`, is posted, which waits until the spec holding the fact is saved in its home (*SPEC-ON-GITHUB*). In GitHub auto the writer's note tells it |
| `.vid/decide/unmet` *(testing strategy, O)* | `checks/decide.sh` (`merged`, `outside`), at a ticket's acceptance; `checks/queue.sh answer`, its last word | one line a row of a ticket accepted with a request not met, or with a part of `.vid/plan/later` its step was to show still open (alone, when accepted outside ViD), in both GitHub modes | `<key> TAB <row> TAB <what was asked, comma-joined: - a test it line, (2) or [3] an item of .vid/plan/later> TAB <the row's numbers it names, or -> TAB <ticket> TAB <state> TAB <UTC> TAB <what no test shows, in the row's own words>`. `<key>` is that of its line of `.vid/tw/handed`, `fix <row> \| no test shows <…> \| unmet #<ticket> of <step>, <the sort report>`, as `fix=` names it in `.vid/tw/log`; the row's own line there stays accepted. State: `fix`, its ticket owed or out, and the stage of the step has no candidate until it is accepted; `met`; `settled`, that ticket was accepted outside ViD, the owner's word; `owner`, that ticket was accepted without it too, the question `unmet:<row>`, which holds the stage; `test`, the owner asked for one more ticket, a new line; `limit`. No file: nothing of the kind |
| `.vid/decide/requested-later-<n>` *(TS-2 K)* | `checks/decide.sh decide` | at the decision that asks it | `<row>:<parts> TAB <commit12>`, an item of `.vid/plan/later` ticket <n> was asked to show, and the commit of that decision: the item holds no decision at another commit |
| `.vid/decide/requested-dispute-<n>` *(TS-2 O)* | `checks/decide.sh decide --post` | at the post that asked it | `<row> TAB <commit12> TAB <the question's key>`, a grade line of ticket <n> that disputed its criterion and became a request once the criterion stood, and the commit whose decision asked it: it holds no later one |
| `.vid/decide/requested-step-<n>` *(FB-3 A1.4)* | `checks/decide.sh decide --post` | at the post that asked them | the commit12 whose decision asked the ticket's requests: the `test it` lines of ViD's own review in GitHub manual and, *(TS-2 F)* of the second reviewer's sort in GitHub auto, where the commit is the pull request's head: no later ask is held by them. A ticket a ViD before that decided with its sort read has none |
| `.vid/decide/asks` *(TS-2 amendment 1, P)* | `checks/decide.sh decide --post` | appended, at each decision it posts | `<ticket> TAB <pr-<p> or step-<n>> TAB <head12 or commit12> TAB <UTC> TAB accepted\|proof\|other`: `proof`, refused for missing proof alone (each row not accepted `evidence missing`, no `question open` under its ` — also: `, or the sort missing, and no line of the ticket holding it for anything else, a step's stop among them); read by `checks/metrics.sh stage-numbers` |
| `.vid/decide/pr-asks` *(FB-5 B1.4)* | `checks/round.sh` (step, accept) | at each call that finds one, whole | in GitHub manual, `<p> TAB <n> TAB <commit>` a line, a step's own pull request whose newest ask stands, the ticket its line names and the commit asked; a line goes once the ticket is accepted and the ask answered, the ticket is withdrawn, or the pull request is closed unmerged. `checks/decide.sh` and `checks/review.sh` read it |
| `.vid/decide/state`, `.vid/decide/log` | `checks/decide.sh` (`state` rewritten by `checks/land.sh` and `rule`) | at each decision | `state`: each row's newest decision, tab-separated (`accepted`, `accepted by ruling`, `held`, `failing`, …); `log`: date, pull request, head12, row, state — a line a row decided |
| `.vid/decide/counts`, `.vid/decide/limits`, `.vid/decide/halted`, `.vid/decide/record`, `.vid/decide/analyst`, `.vid/decide/accepted-at` | `checks/decide.sh`; `checks/land.sh` drops a landed id's lines | at each decision | the hold: `counts` (`<row> <head12 or report id>`, once each), `limits` (`<row> <n>`), `halted` (pull request, row, `i` for an inconclusive fault: held until a ruling, or a later head that proves the row; *(phase 8, part 9 R2)* `s`, a row of a stopped step: held until a ruling on the row, whatever a later head shows), `record` (the rows truly on the handed record; *(0.26.12.16.1)* a row a close finds red is put there too, when it was accepted till then: `checks/close-decide.sh`), `analyst` (ticket, head12: analyst due once a ticket), `accepted-at` (*(v0.26.10.26.3)* pull request, ticket, head12, `at=<UTC>`: the first decision reading `ticket: accepted`, the only time kept; *(41, part P)* `open=<n>` before it, its decision's `request not met` lines, on a line ViD's own decision wrote; *(phase 2, F-74)* `checks/decide.sh outside --ticket <n> --at <c> --already`, GitHub manual, a ticket whose every row is accepted already: `step-<n> <n> <c12> at=<t>`, with no owner's words) |
| `.vid/decide/trend` *(phase 8, part 9 R1)* | `checks/decide.sh decide` (not with `--dry`) | at each decision, the line of that ticket and head replaced when the head is decided again | one line for each ticket and head, tab-separated: `<ticket> TAB <P> TAB <head12> TAB <k> TAB <a> TAB <n> TAB <accepted base rows, comma-joined, or -> TAB <B> TAB <rulings read>`: `k` the distinct heads decided for the ticket, `a` of `n` rows (by base id) accepted, `B` the budget, the last field the count of `rulings` lines when it was written; the decision comment's `trend —` line is made from it |
| `.vid/decide/stops` *(phase 8, part 9 R2)* | `checks/decide.sh decide` | once a stop, at the decision that stops the ticket (none at a later head while its rows stay stopped) | `<ticket> TAB <P> TAB <head12> TAB <k> TAB <UTC> TAB <why>`, `why` `the budget is spent, <k> of <B>` or `it went backwards, <a> of <n> accepted, <a'> before`; read by `decide.sh stop-brief` and by the round, which prints once, right after the `decided` line of the step whose decision wrote it (*(phase 8, part 9 R4)*, in both modes), `stopped <#n or pull request> <head 12> — <why>` |
| `.vid/decide/stop/<ticket>-<head12>/` *(phase 8, part 9 R5)* | `checks/decide.sh stop-brief <ticket>` (`brief.md`); the `vid:test-analyst` the vid-accept-step skill starts (`analysis.md`) | at the ticket's newest stop, on the skill's call | `brief.md`, the analysis's brief (the ticket, its decisions in order, the stops, the rulings, its evidence files, the output path and the pass `skills/vid-accept-step/passes/stop.md`); `analysis.md`, one `cause: <cause> — <sentence>` line, at most five `evidence: <file or line> — <what it shows>` lines, and one `row <id> <high\|medium\|low> <a\|b\|c\|d\|e> — <why>` line for each held row |
| `.vid/decide/rulings`, `.vid/decide/rows/<row>.txt` | `checks/decide.sh rule` (the owner's answer for a held row, given through `checks/queue.sh answer`; `checks/land.sh` writes a landing's `reset`, `checks/decide.sh amended` that of each done-when line of a task its amendment added, changed or took out); `outside` *(FB-3 A4)*, an `accept` by the owner for each row and transition accepted outside ViD; `decide` | at each ruling; at each decision | `rulings`: date, row, word (`accept`, `limit`, `amend`, `more`, a landing's or a task's amendment's `reset`), words, who — tab-separated; a ruling given in the owner's place that they took back is `back` in its line, the ruling its words, and a `back` line after it; `rows/<row>.txt`: the row's record, as the queue page shows it, each line's text without its ` — also: ` segment |
| `.vid/decide/queue.md`, `.vid/decide/queue.html` | `checks/decide.sh queue` (rendered by `checks/page.sh --out`) | at each queue | the owner's queue page: the headline, each held row with its record and the four answers, the findings ranked; the markdown is the record |
| `.vid/decide/merged-prs`, `.vid/decide/merges`, `.vid/decide/refused`, `.vid/decide/flags`, `.vid/decide/accepted-log`, `.vid/decide/ruled` | `checks/round.sh` | at each step of the round | `merged-prs`: a merged pull request a line, once its merge is recorded; `merges`: pull request, ticket, head, merge commit (tab), read by the grade asks and the status; *(DEVAGENT-COMMS)* a task's pull request merged with no decision of ViD's too, its issue closed then; a ticket accepted at a commit of main, or outside ViD *(FB-3 A4)*, `step-<n>-<commit12>` in both; accepted at the head of its own pull request *(FB-5 B1.4)*, the same at its merge, its third and fourth columns that head and the merge's commit; *(phase 2, F-74)* a ticket accepted already, through `round.sh accept` and `decide.sh outside --already`, `step-<n>-<c12>` in both, as an outside acceptance writes them; `refused`: `<the work> <plan change>`, a refusal said once until the plan or the handed record changes; `flags`: `<word> <on>`, each alarm standing (cleared when it clears); *(FB-2 A3)* `ticket-left <n>`, a ticket DevAgent left (its newest `DM: left: <why>` comment with no `vid: reopened at the owner's word` after it), GitHub auto alone, cleared by the reopen; `accepted-log`: `<epoch> <rows>` a step, the accepted rows with those accepted before that passed again or wait on a run asked again; `ruled`: the count of rulings and answers last acted on |
| `.vid/decide/outside` *(PH-8)* | `checks/round.sh` (`accept --outside`, `step`) | at an acceptance outside ViD, in both modes; in GitHub auto, at the call's end and at each step, its word changed once its issue is dealt with, at most five issues closed a call | `<ticket> <word>`, one line a ticket accepted outside ViD: `accepted`, its issue still to close; `closed`, dealt with, and a reopened one stays open; `left`, open for good, as its commit does not hold its pull requests' work. A ticket accepted so before this record, one line from its `accepted-outside` event, once. Only GitHub auto reads it and closes |
| `.vid/decide/changed-owed` *(0.26.12.12.0, P9-7)* | `checks/round.sh step`: its lines in GitHub auto alone; their fourth field and their end in both modes | at the merge of a task's pull request, before its line in `merged-prs`; the fourth field once the new task's file is written; a line dropped at the next step once its new task was sent, or dropped by the owner (`task-dropped`), never to be made again | `<pull request> TAB <ticket> TAB <TASK-<j>-<i>,…>[ TAB <key>]`, one line a pull request: the task's done-when lines an amendment changed, not accepted since by a decision or by the owner outside ViD (`decide.sh changed`), and the key of the one new task of those lines, serving the ticket. In GitHub auto it goes out; while its DevAgent is not shown to read messages, or the task is refused, the line stays and each step tries again. In GitHub manual, after a switch, nothing goes out by itself: it is an item of the owner's list, `tell-post:<key>`, until they send it (the move `task <key>`) or drop it (`withdraw <key>`). Until it is sent or dropped the line is an unmet condition of the project's end (`close.sh endconds`) |
| `.vid/decide/landed`, `.vid/decide/drafts/<n>/` *(v0.26.10.25.5)* | `checks/land.sh` (draft, and the landing on the owner's yes) | at a draft; at a landing | `landed`: `<id> <the landing, 12> <time>`, each reset or added line, a journey's transitions with it — the ids no earlier evidence decides; a draft's `base`, `files/`, `tool` (*(SPEC-ON-CODEX R1)* `claude-code` or `other`, what wrote it, which the change's `tool:` line says whichever tool hands it in; an older draft has none), `plan` (the whole new vid-plan block when the change places rows), `why`, `count`, `sets`; *(v0.26.10.26.7)* `review` (the fresh-agent review's output the draft was made with, `none` or `finding <row id> \| <why>` lines) and `replaced` (the number of the draft that replaced it); *(0.26.10.29.2, R2)* `deleted` (a spec file the draft deletes, one a line: STAGES.md, a re-cut back to one stage); *(BL-B3 R8)* `design/` (each file under `design/` the draft changes or adds, at its path: `<n>/design/…`; a draft deleting one is refused), and `files/` may hold DESIGN-BRIEF.md and DESIGN-AMENDMENT-BRIEF.md; *(INIT-PHASES R13)* `OVERVIEW.md`, the overview's texts as a re-cut's sitting wrote them, taken in once it has landed; *(SPEC-ON-GITHUB part 2)* `handed`, in a spec folder: the draft went out as a change, `branch <name>`, `commit <40>` and, once GitHub named it, `change <n>`; `change`, in the delivery's folder: the draft is a change somebody handed in, and these lines go into its commits (below); *(THREE-LAYERS, step 3)* `told <commit>` in `handed`, what was answered to that version was shown by `change.sh requests`; `request`, `<K>`, the request of ViD's the change answers, in a draft that landed, and in one with `declined`, `for` and `why` alone, made when the owner refused that change; `holder`, `<pid> <start>`, while that one lands: one left by a process that is gone, not landed, is removed at the next read |
| `.vid/decide/queue/` *(v0.26.10.25.3)* | `checks/queue.sh` (`update-at` by `checks/round.sh`; `status.txt` by `queue.sh status`, which `checks/observe.sh` runs on its ticket-mode ticks) | at each sync, ask, answer and status | `ids` (`<item key> TAB Q<n> TAB <UTC>`: a Q line's number, never reused), `keyform` (`<UTC>`: when GitHub manual's first scan moved the questions' keys to the one form, `<n>:<k>`, k the comment's place; a key moved is changed in every record that holds it, and a project that began in GitHub auto, whose keys had that form always, has none moved: one that an earlier version moved there to `<n>:m<k>` is put back at the next scan), *(PD-21)* `asking` (GitHub auto: a `Q<n>` a line, the question that is out, said to the owner and not over: one as a rule, more where `queue.sh said` recorded that they were said together; one answered, gone from the queue, set aside or waiting on a person frees the place, and so does a stage's hold, `hold:<n>`, once a wait has named it, and the next takes it; with no such file, a project of an earlier version, those `unsaid` holds were all said, and are out), *(PT-14, PD-21)* `unsaid` (GitHub auto: a `Q<n>` a line, each open question a `round.sh wait` still has to name, `say first: Q<n>`, in place of waiting: the one that is out, once more, and those that wait their turn; a name leaves it once named, or when its question is over; the start of a `/vid run` puts the one that is out back, first, since the conversation it was said in is over), `answers` (`<UTC> TAB <item key> TAB <word> TAB <words> TAB <who> TAB <outcome>`, `<who>` owner, RM, delegate or stand-in *(v0.26.10.28.8)*; a seventh field `known: <the finding's line>` where this answer put it in `.vid/tw/known-findings`, `known before: …` where it stood there; the key `control:auto`, answered `on` or `off` in the owner's words; an answer the owner took back keeps its line, its key now `back:<key>`, or, where something came of it, the owner's words and the outcome `taken back: a correction`; *(phase 8, part 9 R6)* a held row's word may be `e`, a follow-up, recorded as the others are; *(v0.26.10.26.7)* the keys `hold:<N>`, the setup hold answered `continue`, and `context:window`; *(P8-4)* `signoff:<row>`, answered `signed`), `answers-back` (each answer given in the owner's place that they took back, added to: `<UTC> TAB <key> TAB undone\|correction TAB <the owner's words> TAB <the line it was in answers, whole>`), `questions` (the dev side's questions, their words as typed but for a line end's carriage return and a tab, read as a space, and their state; a line of before, whose words are in the reader's table form, `\r`, `\t` and `\\`, is the same question: the scan writes it in the words, its state kept), *(FB-1 B2)* `own` (`<id> TAB <UTC> TAB <what it gates> TAB <question>`: ViD's own questions, `ask own`, each the item `own:<id>` until answered), `recommend` (`<item key> TAB <letter> TAB <why>`, the session's own), `seen` (what was announced once), `waited` (the questions told they wait on the owner), *(FB-7 B3)* `say` (GitHub auto: `<Q<n>> TAB <its words>`, the questions asked since a command last printed their words to say, emptied then), *(SPEC-ON-GITHUB part 2, R17)* `shown` (`<n> <the line of .vid/tw/changes/log>`, each asking of a change somebody handed in that the owner was shown, added to: an answer to one not in it is refused), `doors` (the items sent to /vid fix's door), `started` (`run-start <epoch>`), `updated`, `update-at`, `status.txt` (the status block), *(FB-3 D1)* `backlog` (the owner's one list, in their order, tab-separated: `<id> TAB <key> TAB <state> TAB <who> TAB <words> TAB <next action> TAB <note> TAB <since, UTC> TAB <ended, UTC, or ->`; ids `Q<n>`, a queue line, and `B<n>`, an item of the owner's or the session's own, its key `own:<id>`, or an issue assigned to the owner, `assigned:<n>` and, once a whole read lacked it, `assigned-over:<n>`, or *(FB-5 C2)* an open pull request of the owner's own or of a logged publish, `publish:<n>` and, once a read shows it open no more, `publish-over:<n>`, or *(FP-P1 F-44)* an open pull request asking the owner's review, `review:<p>` and, once a whole read lacked it, `review-over:<p>`; states `to do`, `doing`, one at most, `waiting`, `aside`, `done`; an empty field `-`; written whole under `.vid/backlog.lock`, a lock of this machine, and the done kept), *(FB-5 A1)* `sorted` (the owner's list as the vid-sort skill last sorted it, written whole by `queue.sh sort` under the same lock: `sorted <UTC>`, `raise <the calls counted then>`, then a block a line, `line <todo\|waiting\|changed\|vid\|later\|team\|suggested\|left-out\|plan> <ids, comma-separated, or ->`, its parts one a line, `placed`, `title`, `do`, `new`, `what`, `ask`, `about`, `choice`, `choose`, `message`, `then`, `who`, `since`, `details`, and `sum <id> <checksum of its words, its counts of days left out> <state, - once set since>` for each id, then `release <N> <words>` and `name <login or team key> <name>`; a placing by the owner moves and marks a line, and a sync follows an item's new id; a closed line stays in it until the next sort, and `queue.sh sorted` says what stands), `sorted.prev` (the sort before it), *(v0.26.10.27.4)* `offer` (the owner's answer to the grade before the first go-live: `grade <ask>` or `yes`); every other file in it is working state; *(phase 7, T3-6)* `checks/queue.sh`'s per-call working files live in a `.vid/decide/tmp.*` folder removed at the call's end and never saved, and stale copies an older ViD left are removed at each call |
| `.vid/tell/log` *(the DevAgent messages)* | `checks/tell.sh` (`post`, `read`, `hold`), in the GitHub modes alone | appended, an event a line; nothing is there while no message was sent | `told <k> #<n> go\|do\|note [mode=manual] at=<UTC> url=<the comment's address>` once the post is read back, `mode=manual` on one posted in GitHub manual: such a message is sent and no more, whatever the mode is later; `taken <k> at=`, `done <k> at=`, `asked <k> #<n> at=` (a `Question:` naming it) and `ended <k> at=` (its issue closed before it was taken or done), once each, from the first lines the round's read holds; `unread <k> at=`, said to the owner once as not read after `tell-wait-minutes:`, and, later than its newest `taken`, `asked` or answer, as a `do` not done after `quiet-hours:`, again after a new answer and new quiet hours; `held <task> why=form at=`, a task not posted until its DevAgent's form is proved, and `released <task> at=` once it is. In GitHub manual, `told` lines alone. The owner's list's Messages section, and the Messages tab of ViD's console, are made from it |
| `.vid/tell/<k>.md`, `.vid/tell/<k>.owner`, `.vid/tell/last`, `.vid/tell/who` *(the DevAgent messages)* | `checks/tell.sh` | at each post; `who` again when its issue changes hands | the message as posted; the owner's words it went on, in GitHub manual; the last number used, never used again; `<k> TAB <its DevAgent's name>` |
| `.vid/tell/boards` *(the DevAgent messages)* | `checks/tell.sh` (`post board`, `hold … board`; `read` drops a closed one's line) | at a board's first message; at its DevAgent's retirement | `<token> <issue>`, `-` the one unnamed DevAgent: the issue ViD's messages to it go on when they have no other. `checks/round.sh`'s label pass keeps its holder label |
| `.vid/tell/pending`, `.vid/tell/unblock`, `.vid/tell/blocked` *(the DevAgent messages)* | `checks/tell.sh` | at each post and read; a line goes once it is settled | what the next read is still to do: `<k> TAB <n> TAB <kind> TAB <address or -> TAB <UTC> TAB <mode=manual or nothing>`, a post not read back yet; an issue whose blocked label could not be taken off; an issue told that its blocked label has no question, until the label goes |
| `.vid/tw/tasks/<key>.md` *(the task tickets)* | the run manager, `checks/github.sh tw-task` | when a task is needed; changed before an amendment; never removed by a script | one task for the dev side, `<key>` `t<j>`, one series a project: `task: <line>`, `serves: #<issue>\|stage <N>\|none`, then, where they hold, `tooling: yes` and `adopts: #<pull request>`; `why:`, its lines quoted (`> `); `done when:`, a `- ` line each, its ticket's rows `TASK-<j>-<i>`. Its writing is `.vid/tw/out/task-<key>.md` and its `.meta`; its ticket, once published, `.vid/tw/out/issue-<n>.md`; its log lines `published\|amended <n> kind=task key=<key> serves=<#n, stage-<N> or none> to=<its DevAgent's token or -> [tooling=yes] [adopts=<p>] hash=<the file's> plan= base= export= parts= at=` (an amendment also `restated=`, the done-when lines it added or changed, and in GitHub manual `words=`) and `withdrawn <n> decision=none at=`. A ticket of `kind=task` is no plan step: `checks/lib.sh notask` leaves it out of every count of steps' tickets |
| `.vid/tw/adopts` *(the task tickets)* | `checks/round.sh step`, GitHub auto alone | at an ask on a pull request whose first line names an issue that is no ticket; a pull request's line replaced at its next head | `<issue> TAB <pull request> TAB <head> TAB <the task's number, held while its DevAgent is not shown to read messages, or - when the issue is not ViD's or the task was refused>`: each such ask dealt with, once a head |
| `.vid/next/papers/` *(RECORDS-REPO R4)* | the session, in any ticket-mode call | when a draft, a review or a reading note is worth keeping | any file, read by no script; saved with `.vid/next/`, as nothing else under `.vid/` that no row names is |
| `vid.copy` and the remote `vid-copy`, in the project's git configuration *(RECORDS-REPO R3)* | `checks/github.sh copy set`, `copy no` | at the owner's answer to init's question | `<owner>/<name>` or `no`, and that repository's address with no fetch line: the early private copy of the project's commits on its `main`, brought up to date by `copy push` until `.vid/state-at` exists; in no file, never saved. *(SPEC-ON-GITHUB)* `copy held` prints `held <login> <UTC time>` when its `vid/in-charge` names someone else since this folder; `copy push` then sends nothing |
| `vid.login`, in the project's git configuration *(SPEC-ON-GITHUB R7)* | `checks/github.sh in-charge` (each start), `copy set`, `home-open` | at each | the login signed in to GitHub there, whose name the commit-msg hook writes as `Said-by:`; in no file, never saved |
| `.vid/next/lines` *(FB-5 A1)* | `checks/next-move.sh call` | at the end of each /vid next call, before its raise | the call's last `next.sh triggers` lines, whole, made after its moves: what `checks/next-page.sh` and `queue.sh backlog` take the counts and the moves from; replaced at the next call; saved with `.vid/next/` |
| `.vid/next/slack-send/S-<n>`, `S-<n>.send` *(BL-B4)* | `checks/slack.sh` (`draft`; `send` writes `S-<n>.send`) | a draft at its `draft`, written once and never changed; `S-<n>.send` at its `send` | one Slack draft of the owner's, `n` one more than the highest ever written, never reused: `kind: message\|reaction`, `channel: <name> <id>`, `reply: <link> <thread ts>` or `reply: -`, `react: <emoji> <link> <ts>` or `react: -`, `author:`, `at:`, `first: -` (the target's first line is on the card that `draft` prints, never in the file; a draft of an earlier version holds it, 80 characters at most, and every save writes `first: -` in its place), one `tag: <handle> <member id> <name>` line a mention, resolved from the name list at draft and read alone after, `from: <item>\|-` (the panel's item its text came from), `replaces: S-<m>\|-`, `made: <UTC>`, then a line `text:` and the text (none for a reaction). `S-<n>.send`: what the vid-slack skill posts, no other values: `channel <id>`, `thread <ts>` or `thread -`, then `react <emoji> <ts>`, or `text` and the text, its mentions written `<@<member id>>`; saved with `.vid/next/` |
| `.vid/next/slack-send/log` *(BL-B4)* | `checks/slack.sh` | appended, one line a step | tab-separated, `<UTC> TAB S-<n> TAB <state> TAB <detail>`: `drafted -`, `approved <the draft's hash> <the owner's words>`, `sending <the owner's words>`, `sent <link>`, `refused <why>`, `replaced S-<m>` (the draft that replaces it), `dropped <the owner's words>`; a draft's state is its last line, and only `drafted`, `approved` and `sending` are open (`slack.sh list`). A name-list change is a line `<UTC> TAB name TAB <handle> TAB <member id> <the owner's words>`; saved with `.vid/next/` |
| `.vid/next/slack-names` *(BL-B4)* | `checks/slack.sh name`, on the owner's words | at each name added or replaced, whole | the owner's name list, `<handle> TAB <member id> TAB <the person's name>`, one line a person: a `@<handle>` in a draft becomes a real mention only from it, and a handle not on it refuses the draft; a change changes no draft already made; saved with `.vid/next/` |
| `.vid/next/slack-read`, `.vid/next/slack` *(phase 8, SP-F62)* | the vid-connect skill's Slack step, by the vid-read skill's Slack steps | at every call's connect, /vid run's hourly update among them, in GitHub auto too | `slack-read`: `<channel> <the newest message's time>`, one line a channel, the mark the next read starts after; a channel with no mark is read since the newest `mode name=manual` event, else since the oldest `stage name=run state=start` event, else the last day; *(DEC-2)* in GitHub manual with `slack-direct: on` a line `direct <time>` too, the owner's direct messages, of which `slack` holds no line. `slack`: one line a message read, tab-separated: its link, what it matched (`#<n>` or `unmatched`) and a one-line reading, never its text; a message that mentions the owner is a line of it like any other, and in GitHub auto a line for the owner. Each read is recorded by the `slack-read` event |
| `.vid/next/look`, `.vid/next/looked` *(DEC-2)* | `checks/look.sh` (GitHub manual) | `look` when a look's answer is taken, or a read finds nothing by anyone but ViD; `looked` at each entry named | `look`: `<UTC> <UTC>`, GitHub's time up to which the owner has been told what waits, and GitHub's newest update looked at; the first never within two minutes of the read, then `<link> <time>` a line for what was seen from there on. `looked`: `<link> TAB <B<n>> TAB <UTC>`, each message a look put on the owner's list, once ever, whatever became of the item; saved with `.vid/next/` |
| `.vid/next/people` *(phase 8, SP-F31)* | the session, from the owner's own words only, never looked up | at each change the owner gives | the owner's list of the people, one line a person, tab-separated: name, GitHub login, chat handle, what they look after, away until (a date or `-`); read by vid-sort and vid-slack. Private: left out of shares and exports at any depth; saved by `github.sh state-save` with `.vid/next/` |
| `.vid/next/proposal/hash-parts`, `content`, `posts` *(BL-B1 R3, R4.4, R5)* | `checks/replan.sh analyse` (and its own proposal, `own`, through it) | at each analysis, with the proposal it belongs to | `hash-parts`: `<part> TAB <12 hex>` a line, each part of what the proposal reads that can change it (`applied`, `plan`, `log #<n>`, `to-place`, `team-answers`, `state #<n>`, `tests #<n>`, `changes`), with `HEAD` and `files at HEAD`; `ready` and the apply's exit 4 name each part changed since *(0.26.12.12.0, P9-5)* (`HEAD` alone stales nothing: the apply writes the new HEAD there and in `target`). `content`: `<item> TAB <12 hex>` a line, what the apply posts and records (the proposal's files, its warnings, `at <path>` each file the export publishes and the analysis reads at its target, `issue-form`, `repo`, `handed`, `limit`; *(SP-F69 hotfix)* the issue form's own `at` line left out and `issue-form` its path alone, so a change to the form alone changes no fingerprint); implement-replan's fingerprint is the hash of `replan.sh content`. `posts`: `amend TAB #<n>`, `publish TAB <step>`, `followup TAB <step>` a line, exactly what the apply posts |
| `.vid/next/proposal/amend`, `warnings` *(changed, BL-B1 R4.2, R1)* | `checks/replan.sh analyse` | at each analysis | `amend`: `<n> TAB <added\|reset\|reached\|retired> TAB <row>` (the kinds `restated` and `quoted` are cut: text a ticket only quotes owes no post); *(phase 8, SP-F63)* the kind `dropped`, `<n> TAB dropped TAB <id>`, a test the owner takes out of published ticket n (`without #<n> <id>`), written by the analysis, read by the apply and the page: the kinds are now added, dropped, reset, reached and retired; `warnings` gains the kind `held`: `held TAB #<n> TAB <row> — #<m> holds it, <closed[ and accepted]\|withdrawn\|open>` or `held TAB #<n> TAB <row> — accepted`, a row the top-up leaves out |
| `.vid/next/listed-content` *(BL-B1 R5.2)* | `checks/next-move.sh call` | at the end of each /vid next call whose listing raises implement-replan with a proposal made; a listing that shows it due keeps the one there (BL-B1); removed when the proposal is applied, when no proposal is made, or when the listing raises none | first line `<fingerprint> TAB <12 hex of the proposal's hash and target>`, then `replan.sh content`'s lines as listed; the owner's yes to implement-replan is judged against it (a yes met by the due line once the apply made the proposal again), and a refusal names the items that differ |
| `.vid/next/team-answers` *(changed, BL-B1 R8)* | `checks/team-change.sh`; `checks/replan.sh apply` (team-in) | appended, an answer a line | `<n> TAB <added\|dropped> TAB <id> TAB <evidence> TAB <yes\|no> TAB <at> TAB <words>`, *(call-cost part 7)* then ` TAB first shown in this call, taken on your words` on an answer `/vid next` took in the call that first showed the change (CALL-COST §7); a `dropped` answer's evidence is now 12 hex of `dropped TAB <n> TAB <id>`, as `next.sh changes` gives it; an older answer holding the whole body's hash still covers its drop while that hash matches; *(phase 8, SP-F63)* a new writer, `checks/replan.sh apply` (step 3), of `<n> TAB dropped TAB <id> TAB <ev> TAB yes TAB <at> TAB <words>` lines, the owner's yes to each drop; the line's form and the evidence (`dropped TAB n TAB id`, hashed, first 12 hex) are next.sh's as they were |
| `.vid/decide/stage/<N>/s1` *(v0.26.10.26.1)* | `checks/close.sh` (S1's read) | at each S1 report read whole | `<REQ id> TAB <pass\|partial\|facade\|absent> TAB <candidate>`: the newest grade of each requirement of stage N, by the candidate it was graded at; the end grade's (v0.26.10.27.4) holds every live requirement; `end.sh` reads the newest over every stage |
| `.vid/decide/completion.md` *(v0.26.10.27.4)* | `checks/end.sh complete` | each completion run, met or unmet (never `--check`) | the completion report, nine parts in develop's order, each line naming its evidence; *(41, part P)* its part 4 is *What is proved, and where*: a line for each live requirement, and each invariant a row names, with what passed in the test environment, on the test site, in the rehearsal and in production, each with its run and commit (`nothing recorded` where no run holds it) and what it still owes, then the findings made after production by their `escaped: <step>`; complete only when its part 2 says so, and only then is RUN-STATE's `run: complete`; it is no production okay |
| `.vid/decide/close/<step>/<k>/` *(v0.26.10.25.3)* | `checks/close.sh` (`read` by `checks/results.sh close`; `withdrawn` and `reached` by `checks/land.sh`) | at the step's k-th ask and each decide | the step close's k-th ask: `ask` (its issue, commit, chunks), `again`, `items`, `read` (the results reader's chunk, row, split and engine lines), `chunks`, `rows`, `failed`, `acted`, `lined`, `fixes`, `result`, `numbers` (the three numbers after the first ask), `done`; *(v0.26.10.25.5)* `withdrawn` — a landing reopened the step; *(FB-7 A2)* `waits` — its red rows another close's fix, or a ticket whose merge its commit does not hold, holds: no fix line, and the close is owed again, or the next build due, once each has merged or was withdrawn; *(v0.26.10.26.7)* `reached` — the reached rows that withdrew it, one a line, gathered over the landings while it stays withdrawn; the close waits for the tickets holding them and is asked at their merge; *(v0.26.10.28.2)* a chunk DevAgent says lost on the issue, `vid: lost <chunk> <k>` at the current count of `vid: again <chunk>`, is `again` at once the first time and an `items` line `lost …` the second, with no quiet time; *(0.26.10.28.10)* `lostsig` — each lost attempt's unrun rows, `<chunk> <attempt> <signature>` (by engine and state, messages apart); `same` — the chunks lost as at the attempt before, one a line, for which a bare again is refused; `againwhy` — an owner's again's words, `<chunk> TAB <words>`, posted under its `vid: again` as `why:` and then dropped, as is its `same` line. The newest k is the step's newest ask; *(phase 8, AC-4b)* `lined`, `fixes` and `acted` keep their words and form and are written in a new order: `acted` after the row's failing line, `lined` after the plan change, and a `fixes` line with a row not lined is finished at the next decide; *(PT-18)* of a green run, `fixes` holds the line of each request no test met (`.vid/decide/unmet`) whose ticket is still to come, or merged after the run's commit: the run is `done`, the step not closed, and its close owed again once that ticket has merged; *(PH-2)* in `read`, a `not run` row its report holds no case of says so, `<row> with no case`, a transition's id where it is the one missing; a `red <chunk> …` line leaves `items` once the chunk's newest report is green, or is red with other rows; *(PD-4)* in `read`, `from TAB <chunk> TAB <engine> TAB <row> TAB <k>`, a line each row read from an attempt before the chunk's newest, as the newest holds no case of it |
| `.vid/decide/stage/<N>/<c>/` *(v0.26.10.26.1)* | `checks/close.sh` (the candidate, C3, S1, the okays and the staging run); `checks/walk.sh` (`w1/`); `checks/results.sh` (each `read`) | at each stage step | candidate c of stage N: `named`, `commit`; *(0.26.10.29.2, R2)* `withdrawn` (*(the okay's protocol)* `tooling <d1\|rh> #<the okay> <time>`, `checks/close.sh`: the dev side's own tooling stopped that deploy; its S1 and an earlier production okay are still read, and no new candidate is named until the task merges; or `<the landing, 12> <time>`, `checks/land.sh`: a re-cut changed the stage; its C3 is read no more, its S1 gets `s1withdrawn`, its D1 okay a `d1/closed` of `withdrawn by the landing <12> <time>`, and close.sh names a new candidate once one is due; *(FB-1 C3)* then an `issue <n>` line for each of those asks told and closed on GitHub, by land.sh in GitHub auto or by close.sh's reclose at a later owed, in GitHub manual once the apply holds the landing; *(PD-6)* or `dropped <time>`, then `words TAB <the owner's words>`, `checks/close.sh drop`: the owner called off its full run; the same follows, its D1 okay's `d1/closed` `withdrawn by the owner's word <time>`, but the next candidate is named only at a merge of the stage's rows this one does not hold, or once a line `off <time>` takes the drop back); C3's `ask`, `body`, `rows`, `chunks`, `packed`, `read`, `again`, `items`, `result`, `passed`, `done` (*(phase 8, AC-4b)* `passed` and `done` written after the steps' `closed` lines); S1's `s1ask`, `s1body`, `s1read`, `s1done`, `s1again`, `s1withdrawn`, `findings`; *(FB-7 A1)* `held`, there and in `cs/` — the rows said to hold the build (`close-held`), one a line; *(FB-7 A3)* `newbuild` — what makes a new build after this one, for the words of a limit's question: `merged <n>`, `open <n>`, `fix <row> <n>`, a ticket each, written at each decide; `d1/` (*(v0.26.10.26.2)* staging's okay: `ask`, `read`, `passed`, `again`, `items`, `closed`, `door`; *(0.26.11.1.3, R3)* `ask` holds `real TAB <n> TAB <line>`, one for each real check the okay lists (stage 0's skeleton line, each `finding: real` line of its tickets), and `read` holds `real TAB <n> TAB done\|not done\|missing TAB <words>`, one for each; *(the okay's protocol)* in `d1/`, `rh/`, `d2/` and `dn-<target>/`: `told`, what was said on the okay, a key a line, each said once; `telling`, `<message> TAB <key>`, a message GitHub may have taken, settled by a later read; `task`, `<key> <#n\|held>`, the task a tooling fault made, one a fault, read in a folder moved by an `again` too: while it is out, and at a commit without its merge, its stage and each later one get no new okay (on the owner's list `tell-post:<key>`, in GitHub manual till it is published, and `tell-again:<target>`, a take-down's once it is merged and till one is asked again); `shut`, the okay's issue closed; `closed` also `tooling <step>`; and in `read` a failure's fifth field `tooling` (a take-down's line `change TAB tooling`), then `quote TAB <line>`, the report's own lines), `cs/` (the staging run, as a close; *(PB-5)* `waits-fix`, `<chunk> TAB <rows>`, a chunk lost twice whose rows could not run there, waiting on ViD's fix line for them, `lostat`, `<chunk> <attempt> #<asks again>`, each loss already the owner's question at that attempt, decided once; and `lostsig`'s fourth field, each attempt's rows that could not run), *(v0.26.10.27.1)* `rh/` and `cr/` (the rehearsal and its run), `d2/` (the production deploy), *(FB-2 A4)* `dn-staging/` and `dn-production/` (a take-down okay: `ask` with `target`, `address` and the owner's `words`, for either target; `body`, `read` (`checks/results.sh deploy --kind dn`: `dn down <k>` and `down TAB <target> TAB <address>`, `dn failed <k> <why>` or `dn refused <k> <why>`), `again`, `done`, then `down` or `failed`, or `lost` (asked again once, after no report or a refused one posted back, and never reported after it: nothing taken down, the target free); an earlier one at that candidate moved to `dn-<target>-<j>`), *(v0.26.10.26.4)* `w1/` (the walk: `<s>/` a start with its `brief.md`, `pid`, `walk.txt` and `read`; `done`, empty or, *(FB-7 C1)* with items the product stopped, its line `walk <u> of <n> items used, <s> stopped by the product: <ids>`; `withdrawn`, `findings`, `items`, `again`; *(FB-7 C2)* a start whose address does not answer holds a `read` and no `pid`), *(v0.26.10.26.5)* `summary.md` (the stage's summary, before its close) |
| `.vid/decide/grade/<n>/` *(v0.26.10.27.2)* | `checks/grade.sh` (`read` by `checks/results.sh grade`) | at an owner's grade ask and each step | `<n>` the ask's issue; in GitHub manual *(FB-3 A1.6)* ViD's own number, `091` and seven digits, with no issue, read from ViD's own record (`.vid/decide/review/grade-<n>-1/`), never asked again nor lost. `ask` (issue, commit, asked, reqs, deferred, vs, robustify, focus; tab), `body`, `read`, `grades` (REQ, word, reason, vs word, vs reason; tab), `findings`, `done`, `refused`, `again`, `allow`, `lost`, `withdrawn` |
| `.vid/decide/review/<report id>/` *(FB-3 A1.4, A1.6)* | `checks/review.sh` | in GitHub manual, at a review's `record` and `sorted`, once each | ViD's own reviews, each the report `vid-results/<report id>` of `.vid/code` (`checks/github.sh own-refs`): `grade-step-<n>-<c12>-1/` a ticket's one review (`grade.txt`: `by: GR`, `commit:`, a line a row or transition, findings; `prs`: `<pull request> TAB <ticket> TAB <merge> TAB c`, the list it read), `sort-step-<n>-<c12>-1/` its sort (`sorted.txt`, `by: SR`), `grade-<ask>-1/` a stage's grade or an owner's grade ask's, the ask's ten digits (`grade.txt` S1's form, `prs` with `c`, `vs` or `both`, by which of the ask's two commits hold the merge). No line of the code; a line may name a file |
| `.vid/decide/review/none-step-<n>` *(FB-3 A1.4)* | `checks/review.sh prepare` | when no pull request of a ticket is found; removed once one is | the commit the review was asked at, for the decision's `review missing` line |
| `.vid/decide/production` *(v0.26.10.27.1)* | `checks/close.sh` | appended at each passed D2 | `<commit> TAB <the D2 issue> TAB <UTC>`: production's commit, the newest line now |
| `.vid/decide/duties-known` *(0.26.11.1.1, R3)* | `checks/queue.sh answer` (the owner's `known` on a D1 duty not done); read by `checks/results.sh deploy` | appended, a line an answer | `<duty> TAB <the owner's words> TAB owner TAB <UTC>`: a staging duty the owner ruled a known limit of the project, whose `not done` a passed D1 may then say |
| `.vid/decide/real-known` *(0.26.11.1.3, R3)* | `checks/queue.sh answer` (the owner's `known` or `row` on a real check not done or missing, its D1 refused twice); read by `checks/results.sh deploy` | appended, a line an answer | `<issue>-<n> TAB <the owner's words> TAB <who> TAB <UTC> TAB known\|row`: a real check of a staging okay the owner ruled a known limit of the project, or a new row for /vid fix; a passed D1 may then say it `not done` or leave it out |
| `.vid/decide/tmp.*` | `checks/decide.sh` | while it runs; removed at its exit | working state, never saved |
| `.vid/results/pr-<p>-<head12>.txt`, `.html` *(v0.26.10.24.5)* | `checks/results.sh read`; `page` (the `.html`, by `checks/page.sh --out`) | at each head read | the evidence for that head: report lines, then a tab-separated line per row or transition (row, kind, red, t3, fault, reason), the grades' findings, `open grade line:` lines, *(TS-2 O)* `disputed: <row> — <its proof>` lines (a grade line that disputes its criterion, not yet settled; once the criterion stands it is a `request:` line ending ` — the criterion stands, <n>:g<row>`), `finding: note` lines, a fault folder for no row (*(SP-F73)* one that names no row of the ticket's or the inventory's; a row's `<row id>-<words>` folders are breaks of it, the reason naming the one it is from, `faults/<folder>; …`, and *(0.26.12.12.0, P9-11)* of more than one ending `; the break it misses: <folder>`, or `; the breaks it misses: <folder>, …`, by name, as the decision then says), and the head report's engines, environments and retested — what decide.sh decides from; *(41, part P)* after `retested: <ids>`, `retested-why: <row> <weak\|wrong\|changed\|unsaid>, …`, read by `metrics.sh stage-numbers` alone; *(FB-3 A2)* `report skipped <id> <why>`, a report branch of the ticket's left out; *(PT-10)* `stands TAB <row> TAB proven\|inconclusive\|none TAB same\|new\|old TAB <report id>`, a line a row whose newest word on its break is in another report, at a head no decision was made at: `none`, its test missed it, or the row was retested or amended since; `same`, an earlier report at this head, `new`, at a head since the last one decided, `old`, before it. *(FB-3 A1)* GitHub manual's, `step-<n>-<commit12>`, from the team's own results: also `fin`, `near` and `request:` lines; *(phase 8, SP-F33b)* and `case TAB <row> TAB <name>` lines, one a row (each row or transition id of the ticket, and its base) and each distinct name of a case at the commit naming it, a refused report's too *(SP-F82)* and, with no head report read, the red runs', as the reader matches a name to an id, a name whole (a comma in it included), written by `results.sh read --at` only; *(TS-2 F)* GitHub auto's, `pr-*`: a `request: <row> — <words>` line for each `test it` line of the sort, and the `case` lines of the rows those name, and of no other *(TS-2 K)* while the ticket's step has an open item of `.vid/plan/later`: `later TAB <row> TAB <parts>` for each, and `part TAB <row> TAB <(2) or [3]> TAB passed` for each part a case of this commit names by the row's id and `failure 2` or `case 3`, one at least passed and none of them failed, skipped or not run; *(PD-4)* `from TAB <row> TAB <report id>, …`, a line each row whose head result is read from an attempt before the newest at that commit, which holds no case of it, and in GitHub auto `fin TAB <row> TAB <report id>` too when it failed, or could not run, there |
| `.vid/results/armed-<n>.txt` *(0.26.12.16.1)* | `checks/results.sh read` | when a report read for a decision of ticket `<n>` names a row of its `## Left to the closes` on `retested:`, or has a failed case of it | the rows, one a line: each is read as a regression row of the ticket at every later head, whatever its pull request; none is taken out |
| `.vid/results/stand-in-pr-<p>.txt`, `.vid/results/stand-in.txt` | `checks/results.sh read` | rebuilt at each read | `<head12> TAB <the line>`: every head report's stand-in lines, by pull request and all of them, each once |
| `.vid/results/tmp.*` | `checks/results.sh` | while it runs | working state |
| `.vid/run-state.lock` *(0.26.10.28.4)* | `checks/lib.sh` (`rs_edit`, the run record's one writer on the ticket side) | while a writer rewrites RUN-STATE.md | **a lock, never a record:** a folder naming its holder in one file, `h`: `<pid> <start>`; a dead holder's is taken over. `.vid/decision-ids.lock` is the same lock (`checks/decisions.sh`, 0.26.10.28.4) |
| `.vid/round/` *(v0.26.10.25.1)* | `checks/round.sh` (`read`, round-read's lines), `checks/close.sh`, `checks/grade.sh`, `checks/queue.sh`, `checks/walk.sh` (their working files and `stg.*`, `walk.*` folders) | each step | **local scratch, never saved:** `read` holds the newest read of GitHub (`open <p> <ticket> <head> …`, `merged <p> <ticket> <head> <merge>`, `issue <n> …`, *(v0.26.10.28.2)* `main <commit>|none|absent`, *(FB-5 C2)* an `open` line's author last and `publish <n> push|state|said|unread …`, *(FP-P1 F-44)* in GitHub manual `review <p> <author> <the owner's newest review state, or -> <title>` for each open pull request asking the owner's review, tab-separated); *(v0.26.10.28.2)* `code-main`, `checks/github.sh` round-read's last good read of main, given again when a read fails, and `code-url`, the address it reads, dropped when a read fails; *(phase 8, AC-4b)* `fp`, the decide's scratch list; *(call-cost part 8)* `probe`, what the step's read saw of the change probe (`item <n> <updated>`, `main …`, `result <id> <commit>`, tab-separated; `checks/github.sh` round-read --watch, then each wait tick that read), the wait's baseline, none when a read of it failed; `state-url`, `<state repository> <its address>` as the lock's last take or renewal read it, for the wait's renewal, dropped by `checks/round.sh` when a renewal fails; `lock-proc`, one line, `<the lock's commit> TAB <the computer and its last start> TAB <pid> TAB <start> TAB <pid> TAB <start>`, written with each push of the lock where a conversation can be seen above the command: its process, and the command of its that pushed; `lock-take` takes a warm lock at once when `.vid/lock-at` names it, the computer is this one and both have ended; every other file is a working file. Nothing outside the round reads it as a record |
| `.vid/round-errors` | `checks/round.sh` | at each failed step | the count of the round's errors running, beside each `round-error` event |
| `refs/vid/export` of ViD's repository *(FB-3 B2)* | `checks/github.sh spec-export` (and its first call in a project whose exports were pushed) | at each export, forward only | the line of export commits: with `layout: one` in GitHub manual the one record of it, `.vid/spec.git` a copy made from it; in GitHub auto and with two repositories it follows each pushed export. Saved in state-save's bundle (`refs/vid/*`) and restored with it |
| `.vid/spec-out/<export 12>/` *(FB-3 B1)* | `checks/github.sh spec-publish`, with the setup's `spec-publish: hand` | each call that finds the folder without the export; made again each call, never saved | `files/`, the export's files as the team's folder must hold them; `changes.tsv`, `new\|changed\|gone <path>` (tab-separated) against the folder read |
| `.vid/code` *(v0.26.10.24.5; the first mode's since 29)* | `checks/github.sh results-fetch` (and `state-restore`, through it); the first mode cloned it too | at each fetch | the copy `checks/results.sh` reads: the `vid-results/*` reports, and every other head's commits (0.26.10.28.4: no file of the code, below); not a record. The first mode's vid-replan read code commits there (`git -C .vid/code …`; old ticket mode, removed in 0.26.10.28.1). *(0.26.10.28.1, S5)* A working clone found there, the first mode's, is moved aside to `.vid/code.old-<UTC>` and the bare copy cloned; a ticket-mode export leaves both out. *(0.26.10.28.4, M5)* It holds no file of the code: a partial copy (`extensions.partialClone=vid-commits`, no stored address, HEAD on the unborn `refs/vid/none`), the `vid-results/*` branches each its own folder alone (*(FB-3 A2)* whatever else the branch holds is never named, sent or kept), every other branch and pull-request head with no tree (`--filter=tree:0`); proved at each fetch, else removed and refused; a copy in the earlier full form is replaced |
| `.vid/pages/<name>.html` *(29)* | `checks/page.sh` (`planner.sh page`'s `PLAN-PAGE.html`; the first mode's pages) | at each render | a page rendered from its markdown, which stays the record; one file, offline. A page rendered with `--out` lands where it says |
| `.vid/home-at` *(SPEC-ON-GITHUB R2)* | `checks/github.sh home-setup`, `home-open`, `copy push`, each save and restore | at each | what this folder left on the spec's home, or read there: `home <name>`, `head <commit>`, `refs <checksum>`, `who <checksum>` (each `-` when not known), and `at <commit> <branch>` a branch; a save that finds nothing changed since makes no call |
| `.vid/home-claim` *(SPEC-ON-GITHUB R6)* | `checks/github.sh home-setup` and a save that finds it | when the home's `in-charge` file names someone this project's record does not | that file as found; the next start settles it: taken into the record, a take-over asked, or the start ended; removed once the home holds this project's own |
| the spec's home on GitHub, the repository `spec-home:` names *(SPEC-ON-GITHUB)* | `checks/github.sh home-setup`, `home-open`, each save | at each | `main`, the spec's commits; `vid/<x>`, this project's `refs/vid/<x>` (`vid/export`, `vid/applied/<k>`); `vid/in-charge`, one file `in-charge`: the lines of `.vid/tw/in-charge` less the words, then `state-repo: <owner/name>`, none while nobody runs the delivery, *(SPEC-ON-GITHUB part 2, R8)* `spec-contract: <the number of contract/spec/CONTRACT.md this ViD knows>` and `stages-closed: <each stage closed or deployed, or ->`; *(part 2, R10)* `vid-change/<UTC time>-<login>`, a change handed in from a spec folder (`checks/change.sh hand-in`): one commit on the commit of `main` it was made from, holding spec files, files of `design/`, and `vid-change/review` and `vid-change/map`, the draft's papers, which never reach `main`; `vid-kept/<UTC time>[-<name>]`, commits not made by this delivery, put aside and never removed |
| `.vid/state-at` *(v0.26.10.25.1)* | `checks/github.sh state-save`, `state-restore` | at each save or restore | the commit of the state repository's `vid-state/records` this home's records equal; a restore is skipped while it matches |
| `.vid/console-at` *(live panels)* | `checks/github.sh state-save`, in GitHub auto alone | at each post of ViD's console that goes through | one line, `<commit> <checksum> <bytes>`: the commit of `vid-state/console` this checkout posted last, and `cksum`'s two numbers of `.vid/face/console.json` as it was then, less `written` and the board's `asOf`; never saved or restored, so a folder restored posts at its next save |
| `.vid/lock-session` *(v0.26.10.25.1)* | `checks/github.sh lock-take`; removed by `lock-free` | at the lock's take | the session id holding the run's lock (`vid-state/lock` of the state repository) from this checkout |
| `.vid/lock-at` *(FP-P2 REC-1)* | `checks/github.sh` (lpush: `lock-take`, `lock-renew`; *(call-cost part 4)* `lock-free`'s lock freed in place) | at each push of the lock from this checkout | one line, `<commit> <session>`: the lock commit this checkout pushed last and the session it named; *(call-cost part 4)* `<commit> -` for a lock freed in place; `state-save` reads the lock's holder from it while `vid-state/lock` is still that commit, else fetches the lock; *(call-cost part 4)* `lock-renew` and `lock-free` push with a lease on its commit, with no read, while it names this session, and `lock-take` reads no lock commit that it names for the session taking it or as freed in place; never saved |
| `.vid/replaced/<time>/` *(FP-P2 REC-2)* | `checks/github.sh state-restore` | at each restore into an existing project that replaces records, before any is replaced | a copy of this folder's records as they were (the files `state-save` carries), `<time>` `YYYY-MM-DDTHH-MM-SSZ` (`-2`, `-3`… within a second); the newest five kept, older ones removed; putting one back is by hand; never saved, restored or copied into a scratch copy |
| `.vid/landing/` *(FP-P2 OW-5)* | `checks/land.sh` (a landing, `<n> --words`); removed at the landing's end or by `land.sh recover` | from right after the dry run passes until the landing ends, or until a recovery | the mark of a landing in progress: `h` (`<pid> <start>`), `base`, `draft`, the roll-back's backups `bk-*`, `ready` written last; present with its `h` gone, a landing stopped from outside: the named entries recover it first, and `state-save` and `state-restore` refuse while it exists; never saved |
| `.vid/landing.lock` *(FP-P2 OW-5)* | `checks/land.sh recover` (lib.sh `lock_take`) | while a recovery runs | **a lock, never a record:** a folder naming its holder in `h`, as `.vid/run-state.lock`; one recovery at a time |

### The pre-publish releases' records *(34)*

Added by 0.26.10.28.1 to 0.26.10.28.8, after the ticket flow's files above; each item names its release.

- **`.vid/round/wait`** *(0.26.10.28.6)*, `checks/round.sh wait`: while a wait runs, from its first moment, `start=<epoch>`, `max=<seconds>`
  (540, or 1800 for `wait --long`), `pid=<its process>` and `claude=<the conversation it wakes>`; removed at its end. The watcher counts a wait whose process lives, within its limit and a
  margin, as activity; the panel says that ViD waits while it runs beside an ended turn.
- **`.vid/round/walk-told`** *(0.26.12.22.0)*, `checks/round.sh` step and wait, in GitHub auto, never saved: `<stage> <candidate> <start>`, one line each walk that has ended,
  is unread and was already told, by the step or by a wait that ended for it (`checks/walk.sh ended`, no stage named).
- **`.vid/round/unsaid`** *(the okay's protocol)*, `checks/round.sh`, at each read: `<deploy report> TAB <its commit> TAB <first seen, epoch>`, each
  deploy report pushed while no comment on its open okay says it is there; ten minutes on (in GitHub manual at once) it is new.
- **`.vid/round/lock/`** *(FB-7 B2)*, `checks/round.sh` wait, step, next, asks and accept, in GitHub auto: the round's lock, `h` its holder's
  pid and start, `what` `round.sh <command>, since <UTC>`; removed at the call's end. A call that finds a live one prints `busy: …` and exits 5.
- **`.vid/round/dev`** *(FB-7 B1)*, `checks/round.sh` step's alarms, in GitHub auto: the dev side's last sign, `<UTC> TAB <what it owes, #<n>,…>`,
  then `<what> TAB <value>` lines, what only it makes (`open <p>`, `merged <p>`, `result <id>`, `said <n>`, its comments' first lines). The time is when one was first seen new
  or changed, or the last step at which it owed nothing; `queue.sh status` prints its age while `devagent-quiet` stands.
- **`.vid/round/code-results`** *(0.26.10.28.6)*, `checks/github.sh round-read`: `<id> TAB <commit>`, one line each `vid-results/*`
  branch, from the same read of the code repository as its main; round-read prints them as `result <id> <commit>`.
- **`.vid/tw/settings`' `slack-direct:`** *(DEC-2)*, `on` or `off`, `checks/planner.sh setup slack-direct` with the owner's words, or
  `asked`, `checks/connect.sh`, once it had the owner asked: whether the owner's direct messages are read, in GitHub manual alone. Only `on` is yes.
- **`.vid/round/said/<n>.md`** *(DEC-2)*, `checks/look.sh collect` (GitHub manual): people's own words since the last look, each with who,
  when and its link, on GitHub and in chat; at its head, `Not read:`, each place not read and why. Kept, a file a look, or, over 240,000 bytes, several,
  `<n>.md`, `<n>-2.md`, …, each saying its part and what the others hold; private: never
  saved, committed, exported or shared, and gone with the folder. Read by the look's agent, and by whatever needs what was said.
- **`.vid/round/decide/<item>/`** *(DEC)*, the vid-decide skill (both GitHub modes): a question that needs a judgement and its answers; `<item>` the id of its item of the
  owner's list, or `own`. `record/`, a copy of all it is answered from: the spec's `.md` files and the design's screens, `said/`, `plan`, the plan alone, `owner`, the owner's own answers and
  messages, `question` and `thread`; none of ViD's own view. `answer-1`, `answer-2`, the two agents'; `result`, the third's, a labelled line each: `agreed: yes|no…`,
  whether the two agreed on the main point, `first:`, `second:`, `answer:`, `reason:`, `rests on:`, `whose:`, `changes:` (spec, decision, test, plan, or
  `nothing`), `not read:`, `words:`, `also noticed:`. Made anew for a question asked again; private as `said/` is: never saved, committed, exported or shared.
- **`.vid/round/look/`** *(DEC-2)*, the look under way, never saved either: `chat` and `places` (`read — <place>`, `not read — <place>: <why>`), and `marks`, as `.vid/next/slack-read`
  is, into which they go once the words were looked at, by the vid-read skill's Slack steps; `due`, the `<n>` that waits; `list-<n>`, the owner's list for the agent; `answer-<n>`, the agent's (with several files one each, `answer-<n>-2`, …); `say`, the look's line; `to`,
  the next mark; `cn`, how many of `chat`'s lines are in the words. Gone once the look is done, but for chat given since.
- **`.vid/round/kept/`** *(READ-DELTA)*, `checks/github.sh round-read`, rewritten whole by each read that passes in the batched form,
  never by a scoped one, never saved: the read before, for the next to read only what GitHub says changed since. `read` its lines as it
  printed them; `meta` its `key <form> <read form> <p or b> <repository> <login> <prefix>`, `whole <epoch>` (the last whole read's start),
  `anchor <UTC>` (GitHub's newest update then), `counts <open issues> <open watch issues> <issues> <open pull requests> <newest issue>`
  and `merged <cksum>`; `heads` (`<n> TAB <head branch>` an open pull request); `tc` (the closed tickets whose comments it read). Lost or
  of another key, the next read is whole; so is one 6 hours (VID_READ_WHOLE_EVERY seconds) after the last whole one.
- **`.vid/round/reports-skipped`** *(FB-3 A2)*, `checks/github.sh results-fetch`, rewritten at each fetch that passes, never saved:
  `<id> TAB <commit> TAB <author> TAB <date> TAB <why>`, one line each `vid-results/*` branch left out, with no folder of its own name to
  read. ViD's flag for each is the alarm word `report-skipped` (a `flag` and later a `flag-cleared` event, `on=<id>`, and a line of
  `.vid/decide/flags`). In `.vid/code` a report's ref is a commit of ViD's holding the report's folder alone, its message
  `vid-report: <the branch's commit>`; one of ViD's own reviews, `vid-own`.
- **`.vid/round/retry-tickets`** *(FB-7 D2)*, `checks/round.sh`, GitHub auto, never saved: empty, a ticket was refused because a spec file is
  being changed; `next` removes it before it publishes, and while it stands and the writer's gate is open `step` says `retry tickets`.
- **`.vid/round/ready-due`** *(FP-P3 R7.5)*, `checks/round.sh` step, GitHub auto, never saved: `<step> <cksum>` a line, each step
  `step` has said `ready-due` for and what `plan.sh ready <step>` printed then, so each is said once until that print changes.
  *(phase 1, PB-3)* The keys gate only the steps waiting on the owner alone: a step whose `plan.sh ready` prints any line other than
  `waiting …` is said at every round step, until it starts.
- **`.vid/` kept out of the project's git** *(phase 1, AR-8)*: `checks/eol.sh write` puts a `.vid/` line in the project's `.gitignore`,
  and `checks/connect.sh start` one in `.git/info/exclude`, each once however often it runs. No record of ViD's own.
- **`.vid/round/folder`** *(FB-4 B1)*, `checks/github.sh spec-folder`, in GitHub manual with `layout: one`, at each take-stock and each
  `checks/round.sh read`, never saved: `main TAB <the code repository's main> TAB <repo> TAB <spec-path:>`, then `<blob id> TAB <path from
  the folder>`, one line a file (none when the folder is not there). Kept as it is while that first line stands; a read that fails leaves
  it out. `checks/lib.sh folderis` reads which commit's spec it is.
- **`.vid/round/review/<id>/`** *(FB-3 A1.4, A1.6)*, `checks/review.sh`, never saved: a review being made, `<id>` `step-<n>-<c12>` or an
  ask's ten digits: `brief.md`, `ticket.md`, `spec/` (ViD's own repository's, at the applied commit), `prs`, `rows` or `reqs` and `unread`, the
  reviewer's `grade.txt`, `to-sort.txt`, `sort-brief.md`, `sorted.txt`. It holds the cases' names, results and messages, and no change of a pull request.
- **The dev side's stopped report** *(0.26.10.28.6)*: a `vid-results/stopped-<k>` branch on the code repository holding
  `stopped-<k>/results.txt` (`by: DM`, `stopped: <why>`, `at:`), in contract/CONTRACT.md. ViD's flag for it is the alarm word
  `devagent-stopped` (a `flag` and later a `flag-cleared` event, `on=stopped-<k>`, and a line of `.vid/decide/flags`).
- **`.vid/decide/stage/<N>/<c>/w1/none` and `w1/limit`** *(0.26.10.28.6)*, `checks/walk.sh` and `checks/queue.sh`: no walk owed (no row
  of the stages up to it cites a screen, and it has no journey of its own), or the owner's close without the walk (`limit`: its words, then who answered and when), which the end
  report lists as a known limit; the events `walk-none` and `walk-limit`.
- **`.vid/tw/log`'s `withdrawn <n> decision=known-limit rows=<rows>`** *(0.26.10.28.6)*, `checks/github.sh tw-close`: a fix ticket whose
  rows were all ruled known limits, withdrawn.
- **`.vid/tw/log`'s `task-dropped <key> words="<the owner's>" at=`** *(docs/specs/R12-SMALL-SPEC.md, P9-12)*, `checks/github.sh tw-hand withdraw t<k>`, in
  GitHub manual: a task written and never sent, dropped in the owner's words; nothing is posted and `.vid/tw/tasks/<key>.md` stays. It holds no
  candidate and no okay and is no item of the owner's list, until a later `published … key=<key>` line sends it after all. Back in GitHub auto
  the round does not send it (`round.sh` `sent_`), and it is no more among the tasks held for a DevAgent's form.
- **`.vid/tw/log`'s `handover <n> pr=<p>[,<p>…]|- rows=<rows> at=`** *(0.26.10.29.2, R3)*, `checks/github.sh tw-handovers` (before the round or a hand-call writes any ticket), else `tw-close` and `tw-post --amend`:
  the rows a plan change took out of ticket n, withdrawn (every row of its newest writing, `pr=` its open pull requests or `-`), or
  amended while a pull request naming it is open (the rows it lost). The ticket the writer next writes holding any of them names n in its
  header, `- earlier work: ticket #<n>[, pull request #<p>]`, until a later published or amended ticket has carried that row. A
  withdrawn ticket's pull request is never decided again (checks/round.sh), and its withdrawal comment, on the issue and on each open
  pull request, names the change's why and where each row went (`checks/writer.sh where <n>`).
- **`.vid/tw/log`'s `withdrawn <n> decision=<D> kept=<step>` and `told <n> limits=<rows> at=`** *(0.26.10.29.2, R11)*, `checks/github.sh
  tw-close` and `tw-tell`: a step or skeleton ticket withdrawn because more than half of the rows it held at its last writing are gone or
  replaced, its step kept, which the writer counts as never sent (as a closed-outside one), so the step's kept rows go out in a new
  ticket naming it; and a fix ticket whose every row was ruled a known limit while a pull request names it, told so once and left to
  merge as it is. A ticket's `.meta` gains `tell <line>` lines at an amendment, its cause and each row added, removed or changed by id
  and promise, which `tw-post --amend` posts on the issue and each open pull request.
- **`.vid/shares/<run>.summary` and `.vid/shares/<run>.known`** *(0.26.10.28.7)*, `checks/share.sh build`, beside the bundle
  (`.vid/shares/<run>/`, in the table above): the summary, one item a line (`folder` relative to the project, `size`, `part`,
  `redacted`, `left-out`, *(0.26.12.12.0, PH-4)* `left-out-files <count> <by reason>`, `missing`, `split`, `scan`, `limit`), what `/vid:vid-share` shows; the known personal values the scan
  needs, mode 600, never in the bundle and never sent. *(0.26.12.12.0, PH-4)* MANIFEST.json gains `left_out_files`, `total` and a number
  a reason, the files left out of the parts the bundle carries; a bundle made before has none.
- **DECISIONS.md's `| origin: dev-side`** *(0.26.10.29.5, DP-1 R2)*: a decision the dev side made, recorded by `checks/decisions.sh
  record` from a merged pull request's Decisions section (`| enforced: ticket <n> |` and its label) or a passed deploy report's
  `decision:` lines (`| enforced: deploy <id> | scope: project`), in the dev side's words; in ticket mode the pre-commit hook's
  ledger-path test does not read such a line, which its ticket or deploy ref enforces.
- **DECISIONS.md's `| enforced: readiness <step> | … | origin: vid`** *(FP-P3 R7.4)*: ViD's own technical decision settling a
  readiness finding, written by `checks/decisions.sh add <step> [--replaces <D-m>]` in one commit with its `applies-to:` label; the
  readiness fingerprint of that step leaves it out.
- **DECISIONS.md's `| enforced: own:<id> | …`** *(ADR-1b)*: the owner's no to a question on the architecture, written by
  `checks/decisions.sh add own:<id> --replaces <D-a>[,<D-b>]` in one commit with the marks on the lines it replaces: what the document says,
  the owner's words its why, the first replaced line's label, no `origin`.
- **DECISIONS.md's `| about: vid-settings` mark** *(0.26.10.28.5)*: beside a decision's label, a decision about ViD's own settings,
  which no ticket quotes (vid-init records its budget with it).
- **The recorded GitHub mode** *(0.26.10.28.8)*, `checks/planner.sh setup github-mode`: `.vid/tw/settings`' `github-mode:` key and its
  `setup-answered key=github-mode` line in `.vid/plan/setup` (their rows above), the owner's answer, GitHub auto or GitHub manual (FB-1 C1: an old `team` answer, retired, is refused at the connect); and
  `queue-answered`'s `by=delegate` and `by=stand-in` (its row in the Events table).
- **`.vid/run-state.lock`** *(0.26.10.28.4)* and the event **`round-main-changed`** *(0.26.10.28.2)*: listed with their own rows.

### PARALLEL-DEVAGENTS's records *(PD)*

Added by PARALLEL-DEVAGENTS (several DevAgents on one ViD system), each in GitHub auto alone and only with a registry (the settings'
`devagent:` lines, with the table's `.vid/tw/settings` row); with none, nothing of these is written.

- **`.vid/tw/log`'s `contract <n> <auto|manual> at=<UTC>`** *(new)*, `checks/github.sh contract-sync`, at a call's start in ticket mode: the number of
  the contract (`contract/CONTRACT.md`) this project was last brought to, in the GitHub mode named. In GitHub auto the labels on ViD's work say it from then on; in GitHub
  manual no label is written for it. The newest line of the mode the project is in is the one read; one that holds today's number asks nothing of GitHub.
- **`.vid/tw/log`'s `registry <n> at=<UTC>`** *(PD §2.2)*, `checks/github.sh registry-sync`: the registry issue of the code repository,
  made once (or taken by its label from the round's read), never `published`, so the round's stray stop and open count leave it alone.
- **`.vid/tw/log`'s `routing stage=<token> before=<n> at=<UTC>`** *(PD §2.6)*, `checks/github.sh registry-sync`, once, at the first round
  that reads the stage holder's declaration: routing began; `<token>` the bare-mark token for good, `<n>` the highest issue ViD published
  or asked before it (0 for none). `checks/devagent-start.sh` prints every start line once it stands; the label pass and the turns run by it.
- **`.vid/tw/registry-body`** *(PD §2.2)*, `checks/github.sh registry-sync`: the registry issue's body as last written (`vid: registry`,
  `labels-prefix:`, `devagent-form: 2`, `bare-marks: <token> before #<n>` once routing began, a `devagent:` manifest a line, a dropped
  name's marked `retiring` until its own `vid: retired <token>`); the body is edited only when the new one differs from it.
- **`.vid/round/devagents`** *(PD §2.4)*, `checks/github.sh registry-sync`, rewritten at each step and next, never saved: `<token> TAB
  <state> TAB <name>`, a registered name `live` (declared after its token's newest `vid: retired`) or `waiting`, a dropped one `retiring`
  or `retired`, a declared one neither registered nor dropped `unknown` (name `-`); from the registry issue's comments, read whole. The
  round's alarms (`devagent-waiting`, `devagent-retiring`, `devagent-retired`), its turns (the live ones) and `queue.sh`'s
  `devagent-unknown:<token>` item read it.
- **`.vid/decide/incorporate/`** *(phase 2, AR-3)*, the ticket modes: an incorporation's work kept as it goes. Written whole by
  `checks/incorporate.sh work keep` (built under `.vid/decide/tmp.*`, never saved, then swapped in), read by `work` and `work back`,
  removed by `work drop` (once `land.sh draft` has made the draft). Files: `cites` (each record's cite, one a line), `words` (the owner's
  words), `base` (the 40-hex HEAD at the keep; *(0.26.12.12.0, P9-5)* a later HEAD is taken while no spec file and no file a cite names changed since), `reached` (`rows`, `map` or `review`), `at` (UTC of the keep), `map`,
  `review`, `plan` (copies of the files given, each optional), `spec/<file>` (a copy of each spec file `incorporate.sh check` reads that
  differs from HEAD in the working tree), `removed` (the spec files HEAD holds and the tree lacks, one a line; absent when none). Saved
  and restored with `.vid/decide/` by `github.sh state-save` and `state-restore`.
- **`.vid/decide/holders`** *(PD §2.3)*, `checks/round.sh`'s label pass: `holder <n> <token or -> at=<UTC>`, a line each holder label set
  or moved (`-`: taken off, its lane held by none); saved with the records. *(phase 8, AC-7)* The deploy, grade and run asks append
  `holder <n> <token> at=<UTC>` when they set a holder label, in the label pass's own words. ticket-hours counts from a ticket's newest line, and `plan.sh
  rule-a` charges a started step to the holder of its tickets' newest line. **`.vid/decide/holder-labels`**: each token whose label
  `<prefix>dev-<token>` was made, once; *(phase 8, AC-7)* a token whose label an ask made too, as the label pass makes it.
- **`.vid/decide/step-holders`** *(FP-P4 §10)*, `checks/round.sh`'s label pass while routing: `<step> TAB <lane> TAB <token or ->`, a line
  each plan step, its lane and that lane's holder at the last label pass, the file written whole at each pass; a move is asked only
  for a step whose lane now differs from the recorded lane, and only when the ticket's mark is the recorded holder.
- **`.vid/round/dev-<token>`** *(PD §4)*, `checks/round.sh` step's alarms while routing: one DevAgent's own sign, in `.vid/round/dev`'s
  form, from what it owes (by holder) and what only it makes on its own work, its time that of its newest start when that is later; `devagent-quiet <token> <items>` reads it, and
  `queue.sh status` prints its age while that flag stands.
- **`.vid/decide/flags`' named lines** *(PD §2.4, §2.5, §4, §5, §6)*: a flag's key is its whole line, `<word> <on>`, its `on` of one word
  or more: `devagent-waiting|devagent-retiring|devagent-retired <token>`, `bare-mark <n>`, `open-tickets <n> <m>`, `rule-a <token>`, and
  while routing `devagent-stopped <token> <id>`, `devagent-quiet <token> <items>`, `ticket-hours <n> <token>`; *(FP-P4 §10)*
  `move-waiting <n> <old token>`, while a ticket's `vid: move` has no `vid: released` after it; the events' `on=` with its spaces as `-`.

### ENGINEERS-WATCH's records *(EW)*

Added by ENGINEERS-WATCH (the engineers' watch loop and the DevAgent console), in both GitHub modes and only while `.vid/tw/settings`
names an engineer (a `watcher:` line) or the team lead; with none, nothing of these is written and the round's GitHub calls are as before.

- **`.vid/tw/settings`' `watcher:` and `team-lead:` lines** *(EW-4.2)*, `checks/planner.sh setup watcher` (every engineer in one answer,
  `watcher: <login> | devagent: <name> | modules: <module> … [| project: yes]` a line, in place of every one there) and `setup team-lead`
  (`team-lead: <login>`, one): who the watch read reads. Routing, not security.
- **`.vid/round/watch`** *(EW-4.1)*, `checks/github.sh round-read --watch` (the step's read in GitHub auto) and `--bodies` (GitHub manual's
  one read), written whole by `put`, never into the read, never by the wait's tick: `watch <n> <author> <updatedAt>` and `wbody <n>
  <line>` for each finding by a registered login, `unregistered <n> <author>` for one by any other, `wlog <login> <stage> <card id>
  <fine|doubt|raised>` for each `checked:` line of a registered engineer's own log. A read that fails keeps it whole and leaves gh's words in
  **`.vid/round/watch-unread`**, never in the read (removed at the next read that succeeds); the round says `watch unread — <why>`. `checks/queue.sh` (the `watch:<n>` items, the team lead's ruling, the status's watch line) and the board read it.
- **`.vid/round/watch-said`** *(EW-4.2, EW-4.6)*, `checks/round.sh`: `unregistered <k>`, the count last said, and `hold <n>`, each
  `watch-hold` said, so each is said once.
- **`.vid/decide/watch/<n>/`** *(EW-4.3 to EW-4.8)*, `checks/queue.sh`: `ruled`, the finding's `watch` and `wbody` lines as they stood at
  the ruling (later edits ignored); `rm`, the RM: comments posted on the issue, a kind a line (`ruling`, `landing`, `close`, `known`),
  three at most; `known`, the time it was answered `RM: known since <date>` with no item; `proposal.md`, a decision's copy of its proposal
  with the owner's words of what to take, the path `/vid:vid-incorporate` is given. **`.vid/decide/watch/known-at`**: `<words> TAB <UTC>`,
  each promise ruled known and when, for the date of `RM: known since`. A known ruling also appends `watch: <promise>` to
  `.vid/tw/known-findings`.
- **`.vid/decide/queue/own`'s fifth column** *(EW-4.6)*, `checks/queue.sh ask own … --for watch:<n>`: the watch finding the question holds
  for; its item leaves the list, and the answer is posted on that issue as an RM:. *(PD-22)* `beside:<N>`, `--for beside:<N>`: the question
  whether the stage after N starts beside it, one a stage; the owner's alone to answer, and off the list once N has its candidate, is no
  longer the stage in work, or their word is on record. `beside:cut`, by `checks/land.sh`: a re-cut landed before
  that question was answered; it is off the list and takes no answer.
- **`beside: <N>` in RUN-STATE.md** *(PD-22)*, after `run:`, `checks/queue.sh control beside`: on the owner's own words, stage N+1's
  steps may start while N, the stage in work, is still being built. Written by `beside on <N+1> "<words>"`, removed by `beside off
  "<words>"`, by N's close, or by a landed re-cut of the stages (`checks/land.sh`); it means nothing while `stage:` is not N. Each word is a line of `.vid/decide/queue/answers`,
  `control:beside`, its value `on <N>` or `off <N>`, always the owner's; with none, no project holds the line.
- **A question on the architecture** *(ADR-1b)*, `checks/queue.sh ask decision`, its life `checks/architecture.sh`'s: its line of
  `.vid/decide/queue/own` gates `nothing`, and its fifth column is `decision:<form>:<D-a>[,<D-b>]`, the form its words stand at and every
  decision it asks about; the line is rewritten in place at a new form. Its answer in `.vid/decide/queue/answers`, `yes`, `no` or `leave`, has a
  seventh column, `form <n>`, the words it was given to (none: form 1); the question is open until its newest form is answered or all its
  decisions are read. **`.vid/decide/queue/own-<id>/<form>/`**, the words asked, written before that line: `diff` (the specs' difference from
  HEAD, less DECISIONS.md and PLAN.md), `plan` and `plan.at` (GitHub auto: the plan block's difference, with no context, and the block's hash
  when it was made), `review`, `tests` (the rows it resets or adds, `reset|added TAB <id>`), `ends` (older decisions it ends, an id a
  line), `why` (the question), `unfit` (why these words could not land: a new form is owed) and, while an asking or a landing has the tree changed,
  `applying`: `<blob> <file>` a file as it holds it (`- <file>`, removed; `* DECISIONS.md`, its marks), put back by the next call where it still
  does, and `draft <n>`, the draft under way, removed when its making was never finished. **`.vid/decide/queue/own-<id>/undo/`** (`task`, `why`, `done`, `serves`) the words of a no's task, kept before it is made, and
  **`own-<id>/task`** its key. A draft such a yes makes holds `own:<id>.<form>` in its `for`. In a stage candidate's
  `facts.txt`, a team decision's `decided` line has a fourth field, how it stands with the architecture, once it was read or asked about.
- *(41, part P)* In a stage candidate's **`facts.txt`**, `number TAB <what it counts> TAB <value>`, the ten numbers of `sh checks/metrics.sh stage-numbers <N>`
  in their order, the first five to decide by (the fifth, *(amendment 1)* the asks refused for missing proof alone, of all asks, by `.vid/decide/asks`), `not recorded` where no record holds one; and `taken TAB <key> TAB <what was found> TAB <the ruling's
  words>`, each finding of the stage and its tickets taken as work. **`report.md`** holds the numbers under *How it went*. Neither refuses a summary.
- *(TECH-DESIGN)* In a stage candidate's **`facts.txt`**, `design TAB <step>:<k> TAB <the step's name>: <question> TAB held|not yet shown|did not hold TAB <its tests, how each stands>`, a line
  a technical design of the stage, from `checks/plan.sh designs --stage <N>`; the stage's summary says what each came to.
- *(41)* **`.vid/decide/stage/<N>/<c>/slow`**, `checks/close.sh`'s stage close in GitHub auto, but the last stage's: `<task key> <#n|held>`, the task for the slowest tests of the candidate's full run;
  `refused`, one the ticket writer refused; or `none`: the ten slowest take less than half of it or under 300 seconds together, or it has fewer than eleven timed tests. *(0.26.12.17.0)* Written and read no more; one that stands is left.
- *(0.26.12.17.0)* **`.vid/decide/waiting`**, `checks/round.sh`, GitHub auto: `<ticket> <pull request> <head>`, a line a decision to make again that waits because its ticket still owes an update; the line goes when it is decided.
- *(0.26.12.17.0)* **`.vid/round/tried`**, `checks/round.sh` step, GitHub auto, never saved: the pull request and head of each decision this step tried, so that `next` stops only for one it did not.
- *(0.26.12.17.0)* **`.vid/decide/slow-files`**, `checks/close.sh` at a step's and a stage's green close: `<test file> TAB <seconds then> TAB <task key> TAB <time>`, a line a file named in a task for slow test files, once the task is written; added to,
  never shortened. The file is named again only when its time is twice its newest line's. The task's state is its key's in `.vid/tw/log`. The limits are the settings' `slow-files:`; the count is `sh checks/results.sh slow --step <S>|--stage <N>`.
- **`.vid/decide/stage/<N>/<c>/lows`**, `checks/queue.sh blockers`: the low findings of stage N and of its tickets, and *(PD-11)* those set aside (`waits`), with no ruling, at its
  newest candidate, `<number> TAB <key> TAB <words>` a line, a ticket's `finding: note` line among them; a number is never given again nor
  moved, and a line whose finding stands no more has the key `-`. It is the list of the one item `stage:<N>:<c>:lows`.
- *(PD-11)* **`waits`**, a finding's answer in `.vid/decide/queue/answers`, a ticket's or a stage's, its fourth column why it is no harm and breaks no promise, its
  sixth `waits for the end of stage <N>: <the finding>`: the one answer that leaves the finding unruled. It stands in `.vid/decide/stage/<N>/<c>/lows` with the low ones, and a later answer to the same key replaces it.
  ViD gives it by RM; *(PD-20)* by delegate in automated mode, where it is a doubt decided in the owner's place, on their list and theirs to take back.
  **`.vid/decide/queue/moves`**, the owner's `later <M>`, is asked from the day stage M is the current one (`stage:<M>:moved:<key>`), no longer from its first candidate.
- **`.vid/decide/queue/answers`' findings**, `checks/queue.sh answer`: `stage:<N>:<c>:lows` with `act <numbers>|none` and the owner's
  words, its sixth column ending `into stage <M>` where the work goes to a later stage, then each listed finding under its own key, `row` or
  `known`, in the same words; a grade line with `same <a finding's key>` by RM, settled by that finding; `row` or `fix` by RM with
  `breaks <id>: … | no row: … | no answer against`, a finding ViD ruled by the spec; and `draft:<n>` with `yes` by RM, a draft landed so, `drafts/<n>/byspec` (the words) marking the one found ViD's to land.
- **A draft landed by ViD, by the spec**, `checks/land.sh <n> --words "<ids>" --by RM`: its commits say `ViD's yes, by the spec: "<ids>"` and
  `Decisions: admits … — ViD's yes, by the spec`, with no `Owner:` line; its plan change says `ViD's yes, by the spec, to draft <n>: …`, its
  trigger `test-evidence`; and the ratification's and `publish-approved`'s words begin `ViD, by the spec: `.
- **A draft landed by a yes given in the owner's place or by a stand-in**, `checks/land.sh <n> --words "<words>" --by delegate|stand-in`: as the owner's
  yes, but its commits, plan change, ratification and `publish-approved` say `ViD's yes, in the owner's place` or `a stand-in's yes` (their words
  `ViD, in the owner's place: …`, `a stand-in: …`), with an `Owner:` line, in those words, only where the draft adds an owner's answer. The door
  lines of such an answer say the same. Older ones name the owner.
- **`Said-by: <login>`** *(SPEC-ON-GITHUB R7)*, the last line of a commit whose message has an `Owner:` line: the GitHub login whose yes it is,
  `vid.login`, written by `checks/hooks/commit-msg`; by vid-init and vid-create-prd until the hooks are on; and by `checks/mode.sh` in the
  switch's take-over commit. None where no login is kept.
- **The lines of a change somebody handed in** *(SPEC-ON-GITHUB part 2, R14)*, in each commit of its landing, before `Owner:`: `Change: #<n> <head>`, the pull
  request in the spec's home and the version taken; `Proposed-by: <login>`, who handed it in; and, where numbers changed, `Renumbered: <old> -> <new>, …`.
  `checks/change.sh` reads the first to know that a change is in, whatever its own records say.
- **A disputed criterion** *(TS-2 O)*, `checks/queue.sh`'s scan, `graded`, `ask`, `sent-back` and `answer`: a question whose first line begins
  `Question: criterion —` is in `.vid/decide/queue/questions` as `to-read`, ViD's to read and on no list of the owner's, till `ask` makes it
  `asked` or `sent-back` ends it; one of a ticket's grade has the key `<n>:g<row>` (`g<row>.2` and on for a new proof of the same row's), its line made of the grade's words, and no comment of its own.
  `answers` holds `loosen`, `stands` (the owner's alone) or `sent-back` (RM) for it, and its key is a line of `queue/arch` too, when recorded,
  when answered and when its draft is declined. **`.vid/decide/queue/dispute/<n>-<k>`**, written by `ask`: `criterion:`, `line:` and
  `new-line:` (the row's whole line, and as it would read), `now:` and `new:` (the criterion's words in each), where its proof is another
  criterion or an item of PRD.md the same of that one, `other-id:`, `other-line:`, `other-new-line:`, `other-now:` and `other:`, then `recommend:` and `example:`. A draft
  made of it holds `question:<n>:<k>` in its `for`. `queue/recommend` gains a fourth column for a held row, `criterion` or `product`, which of the two ViD finds at fault.
- **A question taken back** *(PT-21)*, `checks/queue.sh`'s scan: `DM: withdrawn "<the question's first line>"`, a comment after it on its issue or pull request,
  makes its line of `.vid/decide/queue/questions` `answered`; `answers` holds nothing for it. So does an `RM:` comment with the question's line,
  written on GitHub by hand *(PD-7)*. While a question of a ticket, of a unit of it or of its pull request is neither, the ticket's decision holds the line
  `question open — <key>: its answer waits` (before this release, `architecture question open — <key>: its ruling waits`, for one of those alone).
- **`.vid/decide/queue/arch`** *(DR-8.1, DR-8.3)*, `checks/queue.sh`'s scan: the key of each question when first
  recorded, open (one `Question: architecture —` is recorded `asked` at once), and again when its words change, or it is answered on GitHub or taken back, and once for one an older ViD recorded, still open; `.vid/decide/ruled` gains a third count, its lines read, so the step re-decides its ticket.
- **The watch board** *(EW-4.7)*, `checks/github.sh board-sync` from `checks/next-page.sh board`: one issue of the code repository labelled
  `<prefix>watch`, first line `vid: watch board`, then `labels-prefix:`, `mode:`, `as-of:`, `spec:`, the `watcher:` lines, `team-lead:`,
  `run:`, `counts:`, `now:` and `next:` (five at most), a `stage:` line a stage, a `step:` line every plan step, an `item:` line each
  open finding item, a `question:` line each Q line (the ruling in ViD's words, or waiting), `done:` lines
  (*(0.26.12.22.0)* also `<time> | stage <n> closed`; a `stage:` line may end `; not walked`, where the stage's walk ended without one made); never closed, edited only when
  it changed without its `as-of:`; past 65,536 characters the oldest answered questions go first, then the oldest done lines.
  **`.vid/round/board`** its number, **`.vid/round/board-body`** the body last written. *(phase 1, PB-9)* Each `step:` line gains at
  its end ` | devagent: <the DevAgent holding it, or -> | waits: <why it waits, or ->`, its leading fields and state words unchanged.
  `devagent:` is `.vid/decide/step-holders`' holder read back to the registry's name, `-` for a closed or merged step. `waits:`, for a
  step in the `after` state: `after <the builds-on steps not closed>`, else, in GitHub auto alone, `the readiness to read`, `a
  readiness finding to settle` or `waiting on an owner's answer` (from `plan.sh ready <step>`), else `waiting to start`; `-` in any
  other state.
- **The watch issues' own forms** *(EW-3, lane C's `checks/watch.sh`)*: a finding (`vid: watch finding`, contract/CONTRACT.md), a log
  (`vid: watch log <login> stage <N>`, its comments `checked: <card id> fine|doubt|raised #<n> — <one line>` and the probes); ViD reads
  them and writes only its RM: comments and closes.
- **The engineer's watch folder** *(EW-0, EW-1, EW-6)*, never a ViD project and nothing of ViD's records: **`watch-note.txt`**, the
  engineer's (`repo:`, `login:`, `devagent:`, `environment:`, nothing else, no secret); **`.vid-watch/`**, `checks/watch.sh`'s: the cards,
  the engineer's agent's readings (flags 9 to 11, sizes, unrecorded decisions), never posted, the code cache, and `console.json`, the
  console's file, written whole by `checks/watch.sh` and read by the panel.
- **The watch folder's cards and its lighter read** *(0.26.12.12.0, LIVE-PANELS §5 and §7)*, all in `.vid-watch/`, derived and never posted:
  **`cards-<UTC>-<pid>/`**, one `<k>.json` a card, `{"trace": […], "questions": [{"q", "a"}]}`, whole before the `console.json` that names
  the folder (`cardsDir`, and each card's `k`) is put in place; the folder of the `console.json` before it stays until the next build, older
  ones are removed. `console.json` holds neither trails nor questions any more, stays within 3.5 MB, and counts in `cardsMore` the cards,
  listed last, it left out to do so. **`read/rsha`**, `<report> TAB <commit>`, the commit each report kept in `read/reports` was parsed at;
  `read/upd` and `read/cfull` (each issue's update time, and when every comment was last read) now serve `refresh` as they do `views`,
  and **`read/cpos`**, the last issue's number the 24 hours' read of every comment came to, stands while that read is spread over several.
  **`part/`** stands only while a read is not whole: `c.<issue>` and `p.<pull request>`, its comments and its commits, `at <update time>` first, and
  `at`, when that read began (seconds since 1970); a read stopped is gone on with from it, for 24 hours.
  **`views.lock/`** (`pid`, `stamp`) is taken by `refresh` and every rebuild too, and **`views.lock.take/`** while a dead holder's is taken over.
- **A named DevAgent's view, made in its work folder** *(0.26.12.12.0, LIVE-PANELS §5)*, `view/`, never saved to its notes: `watch-note.txt`
  (`repo:` alone), `.vid-watch/` and `<token>.json`, as `checks/watch.sh views --only <token>` writes them there; `posted`, `<commit> <checksum and size of
  the view without its times>`, what this folder posted last; `next`, the time (seconds since 1970) before which no other view is
  started; `fails`, the posts failed in a row, gone at one that goes through; `run/` (`pid`, `at`), the view under way, and `run.take/` while a gone one's is taken over; `post.git`, the one
  commit while it is pushed. All may be deleted: the next post makes them again.
- **What DevAgent posts of its own state** *(BL2-1 D1)*: on its notes branch (`vid-dev/notes[-<token>]`), in `dm.sh`'s one save list
  beside `agents.txt`, `known-limits.txt`, `dm-report.txt`, `tickets/<n>.txt`, `doubts-<n>.txt` and *(VID-97)* `again-seen`, one test file a line, that failed in company and passed by itself: **`live.txt`**, rewritten whole, tab-separated, a
  `state <working|waiting|stopped> <since> <why or -> <folder id, or ->` line (*(phase 1, AR-5)* the fifth field, the work folder's id), an `agent <role> <ticket or -> <started>` line for each agent alive now and a
  `run <run folder name> <ask> <started>` line for each test run going now (none under `stopped`); **`runs.txt`**, appended once a run
  ended, `<run folder name> <ask> <report id or -> <started> <ended> <seconds> <exit, or gone>`, then *(VID-98)* the fields of that run's `measure`, or one `-`
  (a line written before has the seven alone; a reader takes fields by place), its newest 2,000 run lines kept and the
  older folded into its first line, `before <count> <seconds>`. Saved when either changed, never by a commit that changes nothing. In
  each run folder of DevAgent's work folder, never posted itself, **`run.txt`**, `devagent/test-manager/run.sh`'s: `ask <ask, or here>`,
  `started <UTC>`, and at its end `ended <UTC>`, `exit <code>`, `report <report id, or ->`; and *(VID-98)* **`measure`**, one line, tab-separated, seconds, `-` for what cannot be known: tests, clock,
  environments, first start, longest file, its engine and name, the least the run could take, then what lay between that and the clock: one behind another, why the run was not
  cut (`-` when it was), too few environments, memory, starts, stops and second tries; then idle, waited before for an environment, waited before for memory. A run with no
  report holds its two waits alone. Beside it `times`, what it is made from. *(VID-97)* A run whose test files may go in rows also holds `together`, `shares`, `rowable` and `unsorted`, as run.sh says there. The engineer's `console.json` gains, from
  them, the going agents and runs, a report's minutes, `counts.testMinutes` and the state's line first in `now` (D2).
- **DevAgent's one live copy, and its run's beat** *(phase 1: AR-5, TS-1, PB-4, AR-7, PB-8)*: in DevAgent's work folder, never saved
  to the notes nor restored, **`dm-folder-id`**, the folder's id, 16 hex digits made once at random (no machine name, path or user),
  written as `live.txt`'s fifth field; **`dm-claimed`**, this folder holds the name's claim (empty, or three lines naming the conversation that holds it: its process, its session, its process's start stamp), removed at each named `here` or `up`
  and after a stop's save; and, in a conversation's folder, **`dm-outcome.txt`**, the last outcome of `next` or `check`, `end`,
  `next`, `missing` or `ready`, read by the Stop hook (TS-1), and *(0.26.12.12.0, PH-6)* **`dm-asked`**, a line `<issue>` tab `<question>` for
  each issue that waits on DevAgent's user, written by `dm.sh asked`, taken out by `dm.sh answered` (each once its comment is on the issue) and by `mark <n> released`, read by `next`; and **`.notes.why`**, the reason the last notes save failed, gone at a whole one, so `dm-report.txt` says it once; **`.notes.left`**, what the notes last left out by rule, for the same; and **`.waits/<pid>`**, `<its latest end, epoch> next|run <the conversation it wakes>`, a wait in the background beside which the conversation's turn ended (`dm.sh next --wait --long`, `run.sh wait <folder> --long`), read by the Stop hook. A claim is the notes branch's commit `dev notes — the name claimed`,
  `Role: DM`: one at each start (`here`, `up`) once the code repository has a main, whose time `checks/round.sh` reads as that DevAgent's newest start; one that a save makes, after a stop, reads `dev notes — the name claimed by a save`, and is no start. `dm-report.txt` gains `<UTC> started over the copy of another work folder (folder <id>, its notes <state>, last saved at
  <UTC>), on the engineer's words: <words>` (also in the claim's commit) and, once while a refused claim stands, `<UTC> not saved:
  <why>`. *(AR-7)* The notes also hold what the record's command lines run in the work folder, each ticket's `requests-`, `cases-` and `no-red-<n>.txt`, and `faults/`, less secrets, folders of over 500 files and files over 1 MB, each named once in `dm-report.txt` and in the commit (`dev notes — left out: …`); restored, they name the new folder, and the record has no `measured:`. The notes branch's `dev-setup.txt` is the work folder's without its `host-login:`, `deploy:` and
  `production-logs:` lines (the work folder's file unchanged); *(phase 3, F-71)* nor its `resources:` and `ready:` lines
  (`infrastructure:` kept). *(PB-4)* In each run folder, **`beat`**, the run's current time in
  seconds, rewritten every 2 s from its start to its end: a run whose pid this side cannot see is alive while its beat is under 60 s
  old. *(PB-8)* `devagent/test-manager/run.sh`'s result may be `not pushed: vid-results/<id>: <the step>`: the run ran, but its
  report could not be built or pushed (git init, git add or git commit failed, the push was refused 3 times, or the report could not
  be written), the step named. *(41)* **`cases-<ticket>.txt`**, the test author's, one file a ticket: `<row> [<n>] | tried: <case id>`,
  `same: [<m>] — <why>`, `later: <step or row>` or `question: <its first words>`, `[+<n>]` for a case added to a row that has `cases:`,
  and `<row> (<n>) | fails: <case id>` (or `later:`, `question:`), a line each, held to the plain ticket by
  `devagent/test-manager/cases.sh`. A red run's and a head run's `--cases` copies it into the run's folder and its report as
  **`cases.txt`**, which a later fault attempt of the same report keeps; a report without one is as before, and no decision rests on it.
  **`doubts-<ticket>.txt`**, `dm.sh doubts <n> settle`, once the early reader's doubts on a step ticket are settled; none for a ticket with no doubt, nor
  with no reader or pass: a doubt a line, `repaired|stands|break|grade TAB <the doubt's line as
  the reader gave it> TAB <the test author's reason>`; `break` and `grade` are open, the first its row's planted fault's, the second the graders'; then `retest TAB <row>`, each row a merged pass repaired, and `pass TAB <agent>`, each pass settled. `run.sh grade --doubts` reads it, and the graders' answers
  go in the grade report's **`doubts.txt`**, never in its `grade.txt`. In a builder's agent folder, **`up`**, its notes while it works, a line each (`fact:`, `refuses:`), **`up.n`**, how many `wait` gave, and
  **`answers`**, the dev manager's answer, word for word. A role `TR` in `agents.txt` is that reader.
  *(phase 8, NL-1, NS-1)* `dm-report.txt` gains the lines `<git|gh call> gave no answer in <n> s; trying once more`, `… , twice: given
  up`, `…: given up` (a post, tried once), `gh issue comment gave no answer in <n> s: not tried again, as it may have been posted`,
  `the notes save's <n> s ran out before <call>; left for the next save` and `the posts' <n> s ran out …`, `the notes save was skipped:
  another save in this folder held the lock (pid <p>); the next save makes it`, and `the stopped report was not pushed: the code
  repository could not be read`; a notice's reason may be `the code repository could not be read` or a stop line. **`.net.<pid>`**,
  in the work folder, transient: a dm.sh process's stop lines, written on its standard error at its exit, `die` and a conversation's
  save, then removed; never saved to the notes. run.sh's `not pushed:` and `not run: … could not be read:` results may carry the stop's
  words, and deploy.sh's `die` may end `(<stop>)`. The limits are settings of the environment: `DM_NET` 120 s (`ls-remote`, every `gh`
  call), `DM_NET_MOVE` 600 s (fetch, push, pull, the notes branch's clone), `DM_NET_LONG` 3600 s (the code repository's clone),
  `DM_SAVE` 60 s (a notes save) and `DM_POST` 30 s (its posts).
- **DevAgent's records of the watch** *(EW-7, DR-4, lane A's `devagent/dev-manager/dm.sh`)*, in DevAgent's work folder: `dm-notes.failed`,
  the tickets told of a standing failed notes save; `dm-notes.ticket`, the ticket the current pass works, for that notice. Its comments on
  GitHub: `vid: notes not saved <token or -> — <reason>` and `vid: notes saved <token or ->` on its tickets; its replies to an engineer's
  `EN: decision <key>` (contract/CONTRACT.md): `DM: taken "<first line>"`, `DM: not taken "<first line>"` and `DM: decision from
  <login>, given in the conversation`. ViD reads none of these as the dev side's notes, and an `EN:` line as no sign (DR-5).
- **DevAgent's records of ViD's messages** *(DEVAGENT-COMMS §3, §5.3, §6)*, in DevAgent's work folder: `tickets/<n>.txt`'s lines `taken tell <k>` and
  `done tell <k>`, the dev manager's, once it has replied; `down/<attempt>/held`, `devagent/deployer/deploy.sh`'s, why a take-down's `host-down:` failed,
  kept until it is judged. Its comments on GitHub: `DM: taken "<the message's or the RM: answer's first line>"`, `DM: done "vid: tell <k> — do"` and `DM: withdrawn "<its own question's first line>"`. In a
  pushed `report.txt`, `change: tooling`, in place of `product change: yes|no`, when the fix is a commit to the release's own scripts alone.
  `tickets/<n>.txt` also holds `dm.sh merge`'s own lines: `merged[ already] <head>[, while <agent or run> worked]`, and `not merged <head>: <GitHub's words>` for a head GitHub refused.
  `.beside/` and `.beside-next`, never saved: the process that reads GitHub beside a conversation's work, and the time of its next read; either may be deleted.

### ECOSYSTEM's records *(EC)*

Added by ECOSYSTEM (ViD above one system, through the hub, `docs/specs/ECOSYSTEM.md`), in every mode, only for a system whose
ARCHITECTURE.md holds a `vid-ecosystem` block, or a folder with `.vid/ecosystem`; with neither, nothing of these is written and no
call is made. Their writers: `checks/ecosystem.sh` writes `.vid/hub/` (`seen`, `log`) and `.vid/round/hub`; `checks/github.sh hub-fetch` fetches into
`.vid/hub.git` and `github.sh state-restore` restores `.vid/hub/seen` and `log` from the saved records; `checks/round.sh` writes
`.vid/round/eco` and `.vid/round/hub-tick`; `.vid/ecosystem` is the owner's. The hub itself is read through a local mirror and never
written by them.

- **`.vid/ecosystem`** *(EC-2.5, EC-9.1)*, the owner's, by hand: `key: value` lines, `clone: <path>` (develop's local clone of the
  hub, relative to the project's top or absolute; the owner fetches it) and, in the ecosystem folder, `hub: <owner/repo>`;
  *(EC-8.4)* `bypass: yes` when the owner is the hub ruleset's bypass actor: `checks/ecosystem.sh accept` then merges with
  `--admin` and says so.
- **`.vid/hub/seen`** *(EC-3.2)*, `checks/ecosystem.sh read`, whole at each read that found something moved: tab lines, `main
  <40 hex>` (the hub's main at the newest listing; develop: the clone's main), then `pr <n> <head 40 hex> <base 40 hex>` a line per
  open pull request (GitHub modes alone), in number order. A read whose listing equals it, the mirror holding every commit of it, is
  quiet: nothing fetched, `.vid/round/hub` not written.
- **`.vid/hub/log`** *(EC-3.3, EC-3.4)*, `checks/ecosystem.sh` alone (`read`, `judged`, `baseline`, and the hub's other
  subcommands), appended: tab lines, the UTC time first (`YYYY-MM-DDTHH:MM:SSZ`), then `baseline <main>` (join's, or a system's
  first read with none), `judged <main>`, `pending <main> <path> <cited commit>` (the commit holding the blob cited: the main, or
  for a deleted path the first parent of the commit that deleted it, along main's first-parent history), `answered <main> <path>`,
  `drop <main> <path> <the owner's words>`, `judged-pr <n> <head> fine|breaks <why>`, `posted <n> <head>`, `accepted <n> <head>
  <words>`; commits whole. The newest `baseline` or `judged` main is the last judged commit; a `pending` stands, as the read's
  `hub-pending <main12> <path>` line, until an `answered` or `drop` of the same main and path.
- **`.vid/hub/seen` and `.vid/hub/log` are saved with the records** (`checks/github.sh state-save`, `state-restore`); a
  restore from a save lacking one removes it, as with the other records.
- **`.vid/hub.git`** *(EC-3.3)*, `checks/github.sh hub-fetch` (the read's fetch; `impact` and `accept` in every mode): a bare
  mirror of the hub, `refs/hub/main` its main as last fetched and `refs/hub/pr/<n>` each open pull request's head; **not a
  record:** never saved, fetched again. Develop reads the owner's clone instead.
- **`.vid/round/hub`** *(EC-3.3)*, `checks/ecosystem.sh read`, whole, at each read that found something moved; **local scratch,
  never saved**, read by the session that judges: its form in its own header — `hub <owner/repo> <UTC>`; `main <last judged>
  <main>` and a `file <A|M|D> <path>` line per file changed on main since; `pr <n> <head> <base>` and its `file` lines (its head
  against its base) for each open pull request whose head this system has not judged; the pages folder left out; then each
  difference under `== diff main` or `== diff pr <n>`.
- **`.vid/round/eco`** *(EC-3.1, EC-3.7)*, `checks/round.sh` (step and read, GitHub modes), whole at each hub read that succeeds;
  **local scratch, never saved**: the read's lines as `checks/ecosystem.sh read` prints them, one a line; `checks/next.sh triggers`
  reads them as triggers (`eco-due` critical; `hub-pending`, `eco-index`, `eco-provides`, `eco-seam` important; `unread` minor). A
  read that fails leaves it as it was. *(CONTRACTS-1)* `eco-provides <id> v<n>` is bare for a REQ row differing from its
  defined-at commit, and carries its why for each other reason (`eco-provides <id> v<n> <why>`); `next.sh triggers` shows that
  why, or today's words when there is none.
- **`.vid/round/hub-tick`** *(EC-3.1, EC-4.4)*, the hub's main the round's signature holds, in step and wait alike: written by the
  step's hub read (the main it read, or, when that read fails, its one GET, `checks/github.sh hub-list --main`) and by `checks/round.sh
  wait`'s tick (that GET); a GET that fails keeps the last main; **local scratch, never saved**; the signature's `hub <main>` line
  takes it over `.vid/hub/seen`'s main, which serves while it is empty.
- **`.vid/round/home-tick`** *(SPEC-ON-GITHUB part 2)*, `checks/round.sh wait`, with a home of the spec in use: the line `home <n> <updated>`
  of `checks/github.sh probe`, tabs between, the home's newest update the changes were last read for; another one has the wait read them;
  **local scratch, never saved**.
- **The ecosystem court's refusal** *(EC-2.2)*: `checks/hooks/pre-commit` runs `checks/ecosystem.sh court` when ARCHITECTURE.md is
  in the commit; each bad line of the `vid-ecosystem` block, and *(CONTRACTS-1)* of each `vid-contract` block (its form; a block
  whose version no `provides:` or `consumes:` line of the file names; a block in a file with no `vid-ecosystem` block), prints
  `ECOSYSTEM  <path>:<line> — <why>`, and the `refused` event names `ecosystem` among its courts.
- **`planner.sh check`'s `pin` flags** *(EC-11)*: `pin <package> — a consumed package with no row …` (a package the block pins
  with no row of `origin: plan pin <package>`), `pin <package> — <row> does not name its lowest release <release>`, `pin <row>
  — <package> already has a pin row, <row>`, and (EC-11.3, a pin removed retires its row) `pin <row> — no consumes: line of
  ARCHITECTURE.md's vid-ecosystem block pins <package>; …`, the block there or not. In develop `checks/incorporate.sh check` takes such a row as the door appends it.
  A pin naming no package has no pin row.
- **`planner.sh check`'s `provides` flags** *(CONTRACTS-1)*, beside `pin`: `provides <id> v<n> — no row tests its contract's
  examples (| origin: plan provides <id> v<n>)` (a version a `provides:` line names, with its `vid-contract` block, and no such
  row), `provides <row> — its example ids <ids> are not the block's <ids>`, `provides <row> — <id> v<n> already has a provider
  row, <row>`, and `provides <row> — no provides: line of ARCHITECTURE.md's vid-ecosystem block names <id> v<n>; a version no
  longer provided retires its row`. In develop `checks/incorporate.sh check` takes a new or changed provider row, `| origin: plan
  provides <id> v<n>`, as the door appends it, and refuses one for a version no `provides:` line names, one whose example ids
  are not the block's, and a second one.
- **The admission's hold on the hub** *(EC-4.3)*: `checks/plan.sh` refuses a new step while `checks/ecosystem.sh status <step>`
  prints an unmet `outside:` line (develop and GitHub auto), event `refused phase=admission by=outside step=<id>`; its words
  `<step> waits on the hub: <the status lines>`.

### The team's rules for ViD's posts *(BL2-3)*

Added by BL2-3, in GitHub manual alone; with none of them written, every post is as before. This phase raises no version: the
integration names them in its records version.
- **`.vid/tw/post-rules`** *(new)*, written whole by `checks/planner.sh setup post-rules <draft> --words "<the owner's words>"` alone:
  the team's rules for ViD's posts, tab-separated lines, `#` lines and blank lines comments: `source <path> <40-hex blob id>` (a team
  file read, at the code repository's main), `rule <post> <kind> <value> <source>` (a post of `issue`, `ticket`, `spec-ticket`, `ask`,
  `pr`, `commit`, `branch`, `comment`; a kind of `title`, `section`, `trailer`, *(SP-F70)* `first-line` (`pr` alone, one a record: the description's first line, its fields and checks a `trailer` rule's), `label`, `parent`, `parent-list`, `name`; the source a
  `source` path, `labels`, `branch-rules` or `owner`; *(phase 1, F-72)* a `trailer` rule has a sixth field, the team's line copied
  character for character from its source, or the owner's words, its value that line with one number marker made `{issue}`, or the
  line itself (*(phase 2, P1-1)* now that line with exactly one non-empty part of it, any part, made `{issue}`, every other character
  equal and in place, nothing about that part's characters checked; two `{issue}` never; `post-rules.sh trailer <post> <issue> --record
  <draft>`, a reader, prints `<the team's line> TAB <the filled line>` a rule); a five-field `trailer` rule is no longer installed, and the publish refuses it), `form <post> <a file of ViD's repository, at HEAD>` (its first line the title,
  `{vid-title}` and `{vid-body}` ViD's own text; *(SP-F70)* in the form `pr`, `{vid-decisions}`: `Decisions: none`, or a line `- <choice> | why: <why>` for each decision of the export that the newest publish of another export did not hold) and `unfollowed <post> <the rule in words> <source>`. A record of `source` lines alone
  says the files were read and held no rule. `.vid/tw/settings`' `issue-form:`, `issue-parent:` and `title-rule:` stand beside it.
- **`.vid/tw/rules-src/`** *(new)*, `checks/github.sh rules-read`, replaced whole at each read that passes (one that fails leaves it as
  it was): the team's files last read, each at its path, with `@labels` (the labels' names, one a line), `@branch-rules` (main's branch
  rules as GitHub gives them, or `unread <GitHub's words>`) and `@left` (`<blob id> TAB <path> TAB <why>`, each candidate file the read
  left out, over 256 KB or past 30 files, which no record can name, so its being on main is no change). *(phase 1, F-72)* With a
  record, `rules-read` prints after its `rules-same` or `rules-differ` line a `rules-trailer TAB <why>` line for each trailer or first-line rule the
  publish would refuse (recorded without the team's line, or not fitting it).
- **`.vid/plan/setup`**: the key `post-rules` (above), its value the record's 12 hex.
- **`.vid/tw/log`**: `listed <n> parent=<p> at=` (issue n added to the list in its parent's body) and `unlisted <n> parent=<p> why=<…> at=`
  (not added, and why: no such heading, or GitHub refused the link or the edit).
- **`.vid/round/rules`** *(new)*, `checks/github.sh round-read --bodies` (GitHub manual's one read), written whole at each read whose
  comparison passes, never saved: `rules-differ TAB <path>…` (with a record: each source whose id changed or that is gone, and each
  candidate file new on main), `rules-check-failed TAB #<p> TAB <check>…` (the checks failed on ViD's own open publish, the log's newest
  `spec-published` line not `by=hand`), or nothing. **`.vid/round/rules-at`** *(new)*, beside it: `<main> <the record's git hash>
  <spec folder or nothing>`, the main and record last compared, so the tree is read once for each.
- **`checks/next.sh`'s warning kind `rules`** *(new)*: in GitHub manual, `warning rules - none - <words>` while no record is kept, else
  `warning rules - changed <the paths and checks> <words>` while `.vid/round/rules` holds a line; bound to no move.
- **`checks/next.sh`'s warning kind `blocked-by`** *(new)*: in GitHub manual, `warning blocked-by #<n> fake <the tickets it names> <words>` for
  each open ticket whose body's Blocked by names the ticket of a step that fakes its own, or of one that builds on such a step; bound to no move.

### DESIGN-BRIEF.md

The ```` ```vid-design-manifest ```` block, one row per surface × state:
`<screen> | <state> | REQ-NNN,REQ-NNN | pins: …`. The marker is
`<screen>/<state>`.

### STAGES.md *(25)*

Present only for a project delivered in stages (none: one stage). The
```` ```vid-stages ```` block, law (`checks/lawfiles`), one line each:

    STAGE-<n> | <name> | features: FEAT-a FEAT-b …     one per stage, numbered 1..k; `features: -` for a stage fed only by split: lines
    STAGE-0 | <name> | technical                      (28) the technical stage 0, the walking skeleton: rows only, each placed by a row: line; stages then run 0..k; added or removed only by the commit creating STAGES.md
    split: REQ-x REQ-y -> STAGE-<n>                  a split feature's requirements placed in another stage
    row: <ROW|RULE|DIF|EXC|SUP>-x -> STAGE-<n>        a row placed: a ROW whose requirements span stages, or a census row later
    needs: FEAT-a needs FEAT-b — <source>            an ordering edge, with its source
    rules: by-origin                                 (0.26.10.29.4) at most once: census rows placed by their origin (below); written by vid-stage only while no stage is closed or deployed, kept as it stands by a later re-cut

What gets which stage: a requirement or invariant its feature's (a
`split:` line overrides), none when `phase: later`; a ROW its items'
when they agree, a `row:` line when they don't, stage 1 with no item
(*(28)* stage 0 only by a `row:` line; its rows' requirements keep their
own stages); a
census row (RULE, DIF, EXC, SUP) stage 1 unless placed (*(0.26.10.29.4)*
with `rules: by-origin`, the earliest stage of the PRD items its `origin:`
names; stage 1 still when it names none, when they are all `phase: later`,
and for a Tier-0 rule row; a `row:` line first); a HOS row the
stage of what its `protects:` names. Around the block, one card per stage
in plain language (no reader parses them). A stage's close is tagged
`vid/stage-N` (annotated, at the commit `stage-closed` names; a tag never
moves). *(27)* While the owner holds the next stage, each production
deploy of a correction to stage N is tagged `vid/stage-N.k` (k = 1, 2, …;
annotated, at the commit its `deploy-check target=production` record
names): a supersession of stage N's candidate. `vid/stage-N` never moves;
the newest of `vid/stage-N` and `vid/stage-N.k` is stage N's candidate.
*(28)* The final stage (the highest number) is closed and tagged
`vid/stage-k` too; `vid/stage-0` is stage 0's, which goes to staging and
never to production.

### ARCHITECTURE.md's vid-hosting block *(28)*

Where the product runs, recorded at init by `vid-staging-setup` Part 1
(and by vid-deploy, for a project made by an older init), one `key: value`
line each inside a ```` ```vid-hosting ```` fence — not a table, so the
seam table's readers never see it: `platform`, `region`, `staging`,
`production`, `sending`, `spend-cap`, `access`, `dns-access`, `owner-only`
(the steps left to the owner's hands, each named), `providers` (each
outside service: `live-restricted` or `fake` on staging). `access:` and
`dns-access:` take only `cli-login <platform>` (the word equal to
`platform:`), `env <NAME>` (NAME `[A-Z_][A-Z0-9_]*`) or `none`; never a
credential. A later answer updates its key in place. Read by
`vid-staging-setup` Part 2, the build-out of staging and production.
*(phase 3, F-70)* An optional line `infrastructure: provided`: the
project's own infrastructure code owns the base of staging and production,
and a deploy only releases onto it; absent, the base is built as before.

### .vid/SLICE-REPORTS.md

Sections, newest last; **the newest section is current**:
- `## slice <N> <UTC>` — vid-develop at each slice close;
- `## fix <UTC>` — vid-fix at its final report;
- `## deploy <UTC>` — vid-deploy at its report; *(27)* a staging deploy's
  opens with one line, `staging runs <commit>, <k> commits past the last
  full pass <sha>`;
- *(25)* `## stage <N> <UTC>` — `checks/metrics.sh stage-close --record` at
  a ready stage close: counts only — what stage N holds (requirements,
  rows, hostility probes, rule rows), the full run's cases for stages 1 to
  N and the rows kept, the deploy debt with what each owed row needs, the
  pull-forwards, open questions, and what stage N+1 holds. It holds no
  ```` ```vid-metrics ```` block.

Each section holds `sh checks/metrics.sh`'s ```` ```vid-metrics ```` block,
whose first line is the rows headline —
`rows: kept K · unverdicted U · breached B · red R · owed O · deploy-owed D (unmet …)`,
with ` · signed S` after `deploy-owed D` where a person has signed a row *(0.26.12.22.0)*,
or `rows: receipt: none — materialised rows unverified · …` when no
current full report exists — and the five closure lines, each unmet row
exactly once:

    closure contract-ambiguity n=<k> <ROW-id> …
    closure invalid-test-evidence n=<k> <ROW-id> …
    closure unfinished-implementation n=<k> <ROW-id> …
    closure deploy-owed n=<k> <ROW-id> …
    closure later n=<k>
    closure signed n=<k> <ROW-id> …

The sixth line, `closure signed`, stands only where there is one *(0.26.12.22.0)*: a row paid by its
`signed` part is in the state `signed`, neither unmet nor kept, and is asked for no verdict.
A row named in none of the first four, nor in `signed`, is met. A section written before
this contract may carry the block without a heading.

*(2)* Under a 0.9.6 develop run a slice section also carries `sh
checks/testenv.sh leftovers`' lines — `leftover <what> (<age>)`, one per
container, dead run folder, merged worktree or undone operation the
project still has, then `leftovers n=<k>` — and `metrics.sh completion`
counts each leftover as a strict gap, listing it `leftover …` after the
closure.

*(3)* Under a 0.9.6 develop run a slice section closed on a selected close
also carries the close's lines, as `checks/metrics.sh` prints them:
- from `close-rows --steps <ids>`: `base step=<id> commit=<sha>
  from=step-start|brief|step-start-time` (the commit each closing step's
  diff starts from), one `required row=<id> set=<1–5> step=<id>` per row
  the close had to run (a hostility probe as `step=-`; *(15)* `sets=<n,…>`
  every set the row is in, then `phase=1|2` — 1 when a set is 1, 4 or 5),
  `note <text>` for
  each note of the rows file, and `close-rows steps=<ids> required=<n>`;
- from the claim: `claim row=<id> why=unverdicted|breached|re-paid`,
  `held row=<id> reason=<r>` (*(8)* `scope` and `rounds` join `bound`,
  `test` and `harness`), `provisional row=<id>` after the claim line
  of a row whose cases no checkpoint or full run has yet run whole, and
  `claim rows=<n> held=<h> provisional=<p> from=<report> to=<report>
  steps=<ids>` (*(15)* by batch: `claim rows=<n> held=<h> provisional=<p>
  from=<batch ticket|receipt|none> batch=<ticket> steps=<ids>`, refused
  also with `not-run chunk=<n> — …` and `mixed tree chunk=<n> report=<r>
  — …`); a refused claim prints instead `not-run row=<id>
  case=<case id>` (`case=-` when a provisional row has none) and
  `failed row=<id> case=<case id>`, and no `claim` line.

*(3)* Under a 0.9.6 develop run with two or more proved test environments,
the ```` ```vid-metrics ```` block carries `checkpoint due n=<1|2>
built=<b> plan=<p>` while a checkpoint is due and not yet recorded (the
built rows — of closed steps, not owed, held or `later` — have reached a
third of the plan's rows for checkpoint 1, two thirds for checkpoint 2
after a checkpoint 1 that found a regression — *(15)* whatever checkpoint
1 found); the progress update's
Tests cell shows the same line.

### .vid/RUN-STATE.md

Keys first, one line each, then the session's own prose:

    run: active|waiting|stopped <reason>|complete    (27) `stopped owner asked to hold after stage N`, written by `metrics.sh stage-close --record` under a hold
    session: <the id of the session running the build>
    questions: <k> open · next Q<m>        (or: - · next Q<m>)
    slice: <N> open|closed    since: <UTC>    commit: <sha>     (slice: - before the first)
    modules: <paths>
    claims: <ROW-id> …
    receipt: <report name>|none    briefs: <files>|-
    held: <ROW-id> …|-
    answers: auto <UTC>                     automated mode, since when: ViD answers in the owner's place; written and taken out only by `checks/queue.sh control auto on|off` (off by `checks/mode.sh` too, at a switch to GitHub manual); absent: every question is the owner's
    plan: required                          (2) written by 0.9.6 develop at its start
    plan: skeleton                          (29) while develop builds the code skeleton (vid-skeleton): the gate off
    mode: tickets                           (29) written by /vid plan: the planner's run; develop refuses it
    now: <one line>|-                       (2) the build's own words, `checks/progress.sh --now`
    strategy: depth-first|breadth-first     (17) absent: depth first; written only by `checks/plan.sh strategy … --by owner`
    stage: <N>                              (25) only with STAGES.md: the stage being built; 1 at develop's start, N+1 written by `metrics.sh stage-close --record`; (28) 0 at develop's start with STAGE-0; the final stage's close sets none; (30) k+1 written by vid-add right after the placement commit that opens STAGE-k+1 after the final close

- `run:` — `active`; `waiting`: everything left depends on an open
  question; `stopped <reason>`: genuinely blocked, or `stopped owner asked
  to pause`; `complete`: written only by `metrics.sh completion --record`,
  when the computed claim is complete. A file written before 0.9.5 has no
  `session:` or `questions:` and only `active` or `complete`.
- `plan: required` *(2)* — a develop run under a 0.9.6 plan. With it, `run:`
  active or waiting, and a develop stage the newest started, the run's
  gate is on (`sh checks/plan.sh gate`): its test runs are frozen and kept
  by run, below. A file without the key is a 0.9.5 run, read as before.
- **The plan** *(2)* — the section `## The plan` holds one fenced
  ```` ```vid-plan ```` block, a line per step and one `shared:` line:

      step <id> | name: <plain words> | modules: <path prefixes> | builds-on: <ids or -> | rows: <ROW ids, ROW-a..ROW-b ranges> | lane: orchestrator|builder [| kind: hardening]
      shared: <paths every step depends on>
      protected: <ROW ids, ROW-a..ROW-b ranges>      (17) optional, one line, only grows

  *(17)* `kind: hardening` marks a step that holds edge rows under breadth
  first (nothing builds on it); absent, a feature step. `protected:` names
  rows designated protected beside those `checks/inventory.sh protected`
  derives; a change may add an id, never remove one. Under depth first both
  are read and kept, and inert.

  Its hash (12 hex) is the sha256 of the block, trailing space trimmed;
  the newest `plan-change` event names the hash in force. A row belongs
  to one step; `name:` is what the progress update shows.
- **The run's home** *(2)* is the worktree whose `.vid/RUN-STATE.md` holds
  the run — Git's main checkout or a linked worktree. A builder worktree
  names it in `.vid/home`. *(5)* `sh checks/plan.sh home-of` prints it:
  this worktree when it holds `.vid/RUN-STATE.md`, else the path its
  `.vid/home` names, else the one checkout of the repository (`git worktree
  list`) whose run is live — a develop run in progress. With two or more
  live runs and no `.vid/home` there is no home (exit 3) and a test run is
  refused; outside a live run a worktree's records stay its own.
- **The open questions**, in the section `## Open product questions`, one
  line each and nothing else:

      - Q<n> · asked <UTC> · gates <rows | modules | all remaining work> · <the question, one plain sentence>

  A line is deleted when its answer lands in the PRD; `questions:`'s count
  equals the lines.

### .vid/PROGRESS.md *(2)*

A header line, then one section per update, newest last:

    ## <UTC to the minute> — progress (hourly|plan-change|session)

    | | |
    |---|---|
    | Passing | <k> of <n> steps passing: <names>. <P> rows passing |      (17) was "Done"
    | Debt | <n> rows owed — in hardening, not done <a> · passing, not KEPT <b> (never graded <b1> · product breach <b2> · test or harness breach <b3> · journey part-graded <b4> · re-grade after amendment <b5>) · held <h> (with their questions: <Q ids>) · deferred open <d> |   (17); under depth first: <b> rows owed — passing, not KEPT <b> (…)
    | Closed, not graded | <step> (<k> rows), … — … |      (17) breadth first, when any
    | Hardening | <n> rows in <k> steps |      (17) breadth first, once every feature step is done
    | Now | <step name> (<lane>): <x> of <y> rows passing · … |
    | Left | <steps not started>. <rows> rows not yet passing (<r> red, <v> never run[, <u> not in the plan]); blocked: <b> (…). Apart: <d> checked at deploy, <l> later |
    | Tests | <busy> of <stacks> environments busy · red by where it stops: setup <s>, failed <f> |
    | Builders | … |
    | Builders at once | <now> open · target <t|none> · last 6 h average <x> |      (17)
    | Rows passing | closed: <step> <h> h, … (includes regression checks) · open: <step> waiting <h> h, … |      (17) when a step has step-rows-passing
    | Refused commits | <n> — <court> <k> (<rule> <j>, …) · … |      (18) when any, from court-refused
    | Your questions | <k> open — Q<n>: <question> (holds <what>) |
    | Estimate | <lo>–<hi> h to the last row passing, at <a>–<b> rows/hour (<how>). Not included: … — or "no estimate yet", or "no estimate: no rows turned green in the last 3 h" |
    | Plan changes since the last update | <what> — "<why>"; … |
    | Now (the build's own words) | <RUN-STATE now:> |

Steps show by their `name:`, questions by their sentence; no row ids,
paths or court names. The format is VID's (`checks/progress.sh`).

### .vid/HEARTBEAT.md

A `# Heartbeat` header, then lines `- <UTC> | <text>`, newest last. A line
whose text starts `observe: ` is the observer's; every other line is the
session's, written through `checks/watchdog.sh` (declare, re-declare,
check, claim, done, note). *(12)* A notice for the owner is the observer's
line `observe: notice — <text>`, once per condition until it clears;
nothing is sent. The tick's activity line reads `observe: run activity
<s>s ago (<source>) · last commit <g>s ago · run: …` (the source: events,
commit hooks, heartbeat, git or `agent <id>`), or `observe: run activity:
none recorded · …`.

### .vid/hook-times

One line per commit attempt, newest last:

    hook result=pass|refused|killed seconds=<total> placement=<s> conformance=<s> imports=<s> seams=<s> inventory+census=<s> design-cite=<s> prd=<s|memo|-> harness=<s> selftest=<s|memo|-> redstamp=<s|-> [by=<names>] [checkout=<name>] at=<UTC>

- `result=pass` is the pre-commit hook's verdict; the message check that
  follows can still refuse the commit. `killed`: the hook was interrupted.
- *(2)* `redstamp=` — the red-stamp check's seconds (a commit staging
  INVENTORY.md inside a 0.9.6 develop run), `-` otherwise.
- *(4)* `by=` — on a refused line only: what refused, the same names as
  the `refused` event's `by=`; a comma-separated list of every reason of
  the attempt, since the hook goes on past a refusal (FB-4 C2).
- *(14)* `checkout=` — a commit attempt in another checkout than the run's
  home (a builder's worktree) writes its line at the home, naming that
  checkout's folder; a line without it is the checkout's own (the home's,
  or any with no live run).
- A court field is `-` when the court did not run (absent, the hook
  stopped earlier, or the attempt was refused for law the commit does not
  carry or may not write), `memo` when its memo skipped it; the courts run side by
  side, so the fields add up to more than `seconds=`. From 0.26.10.12.1
  `selftest=` times the project's own cases only and is never `memo`.

### .vid/SUMMARY.md

A header comment and `# Slice summaries`, then one section per closed
slice, newest last, in the owner's words (no row ids; decision ids only):

    ## <UTC> — slice <N>

    - **Working now:** <features and journeys that now pass>
    - **Went back:** <what stopped working, or "nothing">
    - **Decided for you:** <each decision VID took for the owner, with its id>

### .vid/test-lessons.md *(20)*

Written by the run manager after a confirmed weak test with a new cause;
one entry each, no blank line inside it: `## L-<n> · <UTC date> · from
ROW-<id>`, then `helpers: <paths, comma-separated, or none>`, `rules: <REQ,
RULE or ROW ids>`, `bad:`, `why:` and `good:` lines. Test-author briefs
quote the entries matching their rows (`## 17 lessons`), whole.

### Briefs — .vid/briefs/<N>/ *(20, the new ones)*

*(29)* A ticket — a builder or fixer brief written with `brief.sh write
--ticket` — carries `ticket: pending` (the issue's number is kept in
`.vid/tickets/map`), `base: <the code repository's commit>` and `return:
pull request`, no `first act:`, the plan's `shared:` line in section 10, and
a `## 16 ticket` section: `stage: <n>    step: <id> — <name>`, `modules:`,
`shared:`, `base:`, then `### Acceptance tests` (each file whole under
`#### <path>`, fenced), `### Design screens`, `### Instructions` and `### The
return block (vid-return 1)`. *(31)* Once the vid-code block names
`run-full:`, a `### CI scope` before the instructions: `selector: <the
--selection>`, then one `<ROW-id> <test path> ticket|alarm` line per row —
the ticket's rows citing a test, and the journeys, shell and reachability
rows of merged tickets — and the return block's `ci-scope: <the selector>`. A ticket's hand-back is
`<role>-<n>.return.md`, written by `ticket.sh import` from the block (old ticket mode, removed in 0.26.10.28.1).

A grader brief's patches,
one per row in proof scope, in `grader-<n>.faults/<ROW-id>.patch`, and its
return's `fault: ROW-<id> | target=<case> | control=<case> | patch=<path>`
lines.

### Receipts — .vid/ledger-results/

*(29)* A CI receipt, ticket mode: `<code sha, 12>.ci-<run>-<attempt>.xml` —
the dev team's JUnit XML report, imported by `checks/ticket.sh import` (old ticket mode, removed in 0.26.10.28.1) —
with `.cases` (`case <test path>::<name> <status> <seconds>`) and `.rows`
(the rows it was imported for) and no `.tree`; its `ledger-run … type=ci`
event names the run. Readers take its cases from `.cases`; a grader brief
credits its `.rows`; no reader resolves its commit in ViD's repository.

The runner's own per-case results report, renamed by `checks/test.sh` only
when the run ran to its end: `<sha>.full.xml` (the whole ledger on an
export of commit `<sha>` — certifiable), `<sha>.deployed.xml` (its
deployed-shape pass), `<sha>.live.sel-<hash>.xml` and
`<sha>.live.deployed.sel-<hash>.xml` (scoped runs, never certifiable). The
content is the runner's format; the progress a reader needs is already in
SLICE-REPORTS.

*(2)* Inside a 0.9.6 develop run every run tests a frozen copy of a git
tree and is kept under a name no later run reuses, at the run's home:
`<sha>.run-<id>.full.xml`, `<sha>.run-<id>.deployed.xml`,
`<sha>.live.sel-<hash>.run-<id>.xml` and
`<sha>.live.deployed.sel-<hash>.run-<id>.xml` (`<sha>` is HEAD when the
run froze; `<id>` the run's start time and pid). `<sha>.full.xml` and
`<sha>.deployed.xml` are then copies of the newest kept one, so a reader of
1 reads them as before; an event names the kept receipt, never the copy.
Beside each kept receipt:
- `<receipt>.tree` — `tree=<the git tree tested>`, `base=<the commit it
  was frozen on>`, `frozen-at=<UTC>`, `shape=inline|deployed`;
- `<receipt>.cases` — the results reader's `case <id> <status> <seconds>`
  lines;
- *(14)* `<receipt>.rows` — a request's receipt only (a full run has
  none): the rows the request was frozen with, one per line, written
  before the receipt and copied with it to its commit-named copy. The
  receipt credits only these rows; a row its cases reach outside them is
  not credited. *(15)* A chunk's receipt carries its chunk's rows; a
  checkpoint's, its population (the rows of closed steps and the
  materialised probes). *(27)* A `staging` request's carries its change
  set whole (ROW, census and HOS ids).

*(27)* **A request's home outside the gate.** Whenever `checks/plan.sh
home-of` resolves — a checkout holding `.vid/RUN-STATE.md`, or one whose
`.vid/home` names one — a request's ticket is at that home, and its run is
frozen and kept as inside a run: the names above with `.run-<id>`, the
`.tree`, `.cases` and `.rows` beside them, its `ledger-run` event at the
home. A direct `sh checks/test.sh` run outside the gate is unchanged.

*(3)* Inside a 0.9.6 develop run, a **selected close** (`sh checks/test.sh
--role close -- <selection>`, v0.9.6.1) is export-backed like the full
run and kept as `<sha>.run-<id>.close.xml`, with its deployed-shape pass
`<sha>.run-<id>.close.deployed.xml` when the harness declares one;
`<sha>.close.xml` and `<sha>.close.deployed.xml` are copies of the newest.
It holds only the rows the caller selected: a row absent from it keeps
its earlier result. A **checkpoint** (`sh checks/test.sh --role checkpoint
-- <selection>`) takes the same path, kept as
`<sha>.run-<id>.checkpoint.xml` and `<sha>.run-<id>.checkpoint.deployed.xml`,
with the copies `<sha>.checkpoint.xml` and `<sha>.checkpoint.deployed.xml`;
it runs every built row once, and tests the commit `<sha>` it was frozen on
— work committed while it ran is not in it. Under a develop run, a result
is ordered by the commit its receipt tested (its `.tree`'s `base=`): a
descendant's beats an ancestor's, whenever each was published.

*(20)* A **proof's** runs (`--purpose proof`, the run manager's
`prove-red` or `deployed` from a proof worktree) are kept as
`<sha>.proof.sel-<hash>.run-<id>.xml` and
`<sha>.proof.deployed.sel-<hash>.run-<id>.xml` (`<sha>.proof.sel-<hash>.xml`
outside a develop run), their `.tree` adding `purpose=proof`. They are no
ordinary receipts: no reader that credits, claims, briefs, estimates or
triggers reads them (`sh checks/evidence.sh ordinary <receipt>` exits 1),
no copy or alias is ever written for them, and their `ledger-run` events
stand for cost and export.

`.vid/ledger.lock` is written only outside a 0.9.6 develop run; a reader
of who is running looks at it and at the live run folders
(`.vid/runs/*/holder`).

## Events

`.vid/metrics-events`, one line per event: `<type> <fields> at=<UTC>`.
Every type written is listed here; `checks/selftest/cases/records-drift.sh`
fails when code or a skill writes one that is not. *(33)* It also fails on a
listed type no writer writes, a field written but missing from its row's
fields cell (the keys of its code spans), and a field listed that no writer
writes — the last two unless marked *(not written from <version>)*, on the
row's writer or when cell for a type, right after the key's code span for a
field. A writer that builds keys or a type at run time names them in a
`# fields: <key>= …` comment on its line.

| type | fields | writer | when |
|---|---|---|---|
| `adjudicated` | `class=<name> promoted\|advisory\|deleted tp=<n> fp=<n>` | vid-develop | a report-only class decided at the first slice close |
| `agent-returned` | *(16)* `role=<role> n=<n> try=<try\|->` *(21)* `agent=<the return's agent id>` | `checks/brief.sh return` | a builder's or fixer's return passes the check, once per brief |
| `brief-written` | *(16)* `path=<brief> role=<role> try=<try\|-> bytes=<n>` | `checks/brief.sh write` | each brief written |
| `builder-tool` | *(16)* `set=<claude\|codex> by=owner`, or `paused reason=codex-limit reset=<time\|unknown>` | `checks/job.sh` | the owner switches the builders' tool; Codex runs out |
| `decision-labels` | *(18)* `applied=<n> widened=<n> changed=<n> skipped=<n>` | `checks/decisions.sh apply` | the labelling pass applied: labels written, of them written `scope: project` because the labeller was unsure (or the proposal could not be used), decisions changed since their proposal (left unlabelled), proposals skipped |
| `delegated` | *(19)* `answer=<A-id>` | `checks/metrics.sh delegated` | vid-develop marks an answer it wrote under the owner's delegation, before its commit (0.26.10.29.3 R2; before it, in the step that commits it), and once at the first session after the 0.9.7.4 refresh for the answers taken before; refused for an id not in the PRD's effective answer ledger, an answer of tier `model_proposed`, an id already marked, and (0.26.10.29.3 R2) an answer that a withdrawn arm of any item row, superseded or not, cites (`arms:` … `withdrawn <A-id>`), and an answer whose effective row lacks `delegated: yes`; the mark says how an answer was made, never when |
| `deferred` | *(17)* `row=<ROW-id> kind=product\|test why="<one line>" from=brief:<path>#<row>\|receipt:<name> by=<who>` | `checks/metrics.sh defer` | under breadth first, an edge finding — a row in a hardening step with an eligible BREACHED verdict — waits for its step; never a core or protected row |
| `deferred-resolved` | *(17)* `row=<ROW-id> by=commit:<12 hex>\|verdict:<brief>` | `checks/metrics.sh defer-resolved` | an open deferral's disposition — never a verdict |
| `context-high` | *(16)* `n=<tokens>` | `checks/brief.sh write`, `return` | the run manager's context is above 350000, once per crossing (none since its session's latest `session` event) |
| `context-window` | *(16)* `requested=<n>\|declined` | vid-develop, vid-init; *(v0.26.10.26.7)* `checks/queue.sh` (ticket mode's `context:window` question) | the owner answers the compaction-setting question |
| `continuation-restored` | *(16)* `try=<the successor's> from=<the package's>` | `checks/brief.sh restore` | a package restored |
| `continuation-saved` | *(16)* `try=<try> files=<n> bytes=<n>` | `checks/brief.sh save` | a package published |
| `continuation-superseded` | *(16)* `try=<try>` `[why=<…>]` *(not written from 0.9.7.1)* | vid-develop | the run manager drops a package it will not restore |
| `job-cleaned` | *(16)* `try=<try>` | `checks/job.sh clean` | every cancelled ticket of the job is terminal |
| `job-exit` | *(16)* `try=<try> exit=<n> reason=exit\|stopped\|codex-limit` | `checks/job.sh run` | the supervisor reaps its Codex process |
| `job-recovery-required` | *(16)* `try=<try> reason=no-identity\|group-remains` | `checks/job.sh stop` | a dead supervisor's job can't be confirmed gone; nothing saved, the worktree kept |
| `job-start` | *(16)* `try=<try> step=<id\|->` | `checks/job.sh start` | a Codex builder's job is recorded |
| `job-stop` | *(16)* `try=<try> saved=yes\|no [reason=not-launched]` | `checks/job.sh stop` | a job stopped, its work saved and its tickets cancelled |
| `manager-cost` | *(16)* `calls=<n> input=<tokens> since=<the previous manager-cost's at\|-> return=<file>` | `checks/brief.sh return` | once per return file, from the run manager's own session's transcript |
| `takeover` | *(16)* `started reason=<cause> scope=tests\|commits\|both`, or `ended fix=<what was fixed>` | vid-develop | the run manager takes a builder's tests or commits, and gives them back (at the latest when the next step starts) |
| `ticket-cancelled` | *(16)* `ticket=<id> try=<try> by=<who>` — *(21)* `try=` empty for a ticket with none, cancelled by `cancel --ticket <id>` | `checks/test.sh cancel` | a ticket of the try marked cancelled, once |
| `agent-death` | `slice=<N> <which>` | vid-develop | a spawned agent lost |
| `analyst-done` | *(7)* `request=<ticket> reason=cap\|setup\|slow outcome=setup\|hang\|limit\|none [rows=<ROW-id,…>] [cases=<case id,…>]` — `rows=` and `cases=` from the return's `limit:` lines; *(14)* `[owner=no]` when every limit line says `prod: n/a` (a setting only the test has: the test author's, no owner question) | the conductor: vid-develop, vid-fix (`vid-test-manager`) | the test analyst returned; an `outcome=limit` naming a slow case's row or case id stops that case from triggering again |
| `analyst-due` | *(7)* `request=<ticket> reason=cap\|setup\|slow [rows=<ROW-id,…>] [cases=<case id,…>] [group="<first message>"]` — `rows=`/`cases=` the slow cases, by row when the evidence join credits one, else by case id; *(15)* a close batch's chunk as `request=<ticket>/<n>`; *(21)* `group="<message> (<n> case[s]); …"` — the groups of the red cases over 60 s that tripped the setup trigger, each with its count; *(24)* a capped run's `stop=silent\|startup\|limit last-output=<UTC>` after `reason=cap` | `checks/test.sh` | a request's completion, after `result` and before the final `state`, once per trigger that fired: capped (*(21)* not when the host slept during the run; *(24)* on any of the watcher's three reasons); 5 or more red cases each over 60 s; a case over 240 s |
| `agent-start` | *(4)* `session=<session id> agent=<agent id> type=<agent type>`; *(9)* `transcript=<the parent session's transcript, as the hook receives it>` last, before the time — the agent's own is `<it without .jsonl>/subagents/agent-<agent id>.jsonl` | the plugin's `hooks/record.sh` (Claude Code's SubagentStart) | an agent starts; a resumed agent starts again under the same id; its brief, role and step are joined at export, never here |
| `agent-stop` | *(4)* `session=<session id> agent=<agent id> type=<agent type> transcript=<the agent's transcript path>` | the plugin's `hooks/record.sh` (SubagentStop) | an agent stops; no "accepted" status is recorded |
| `build-cost` | *(10)* `role=<builder\|fixer> slice=<N> step=<id\|-> brief=<path> rows=<n> rows-passed=<k> peak=<t> total=<t> before-change=<t\|unknown>[ shell]` — tokens of the agent's own transcript: per API call input + cache read + cache creation, the largest and the sum; before-change the call that made the first product mutation under the step's modules, ` shell` when only a shell call could have (possible, not proven); `unknown` when the transcript is not found *(16)* then `tool=claude\|codex model=<m\|unknown> effort=<e\|unknown> brief-bytes=<n>` — the effective model and effort from the agent's transcript (Codex: its job record); for a Codex builder the tokens are read from its events file by their own reader (`turn.completed` usage, summed per turn), `peak=unknown` (an exec is one turn, so no call's context is readable), `before-change=unknown`; for a grader, test-author or analyst (`sh checks/brief.sh cost <brief> --agent <id>`) `step=-`, `rows-passed=-`; *(21)* `brief=` relative to the home (an older record's absolute path is still read, up to the next field, its home prefix removed); *(21)* for a cost with no transcript found, `cost … --tokens <n> --source agent-tool` records `total=<n>` and `source=agent-tool` after `before-change=` — the caller's own total, reported, never `unknown`; *(21)* `agent=<the agent's id>` last, before the time — an agent whose `build-cost` or `agent-returned` carries its id after its latest `agent-start` is finished (resume and the watcher never call it quiet); older records without it stay as they are | `checks/brief.sh return` | a hand-back passes the check, once per brief *(29)* a ticket's hand-back (`brief.sh return … --agent pr:<n>`): `tool=ticket model=unknown effort=unknown`, the token fields `unknown`, `agent=pr:<n>` |
| `amended` | `row=<ROW-id> sha=<commit>` *(20)* `by=obligation\|fail-if` — the row's own obligation changed, or an item it derives from changed its fail-if; only `obligation` clears its authority flag | `checks/hooks/post-commit` | after a commit that changed the row's obligation or its item's effective fail-if; wipes the row's verdicts; *(2)* inside a 0.9.6 develop run, written at the run's home; *(23)* written only `by=obligation` (a changed fail-if writes `law-changed`); one written `by=fail-if` before 23 still wipes |
| `law-changed` | *(23)* `row=<ROW-id> sha=<12 hex> item=<REQ-id,…>` — the items it derives from whose effective fail-if changed | `checks/hooks/post-commit` (the row sets of `sh checks/inventory.sh impact --detail`) | after a commit that changed an effective fail-if, for each row present at both commits whose own obligation did not change and that derives from such an item (a row new at the commit gets none); no wipe — the row is to confirm (Readings); inside a develop run, written at the run's home |
| `attempts` | `row=<ROW-id> n=<k>` | (legacy, 0.9.2) | no longer written; read as 0.9.2 read it |
| `brief-check` | `path=<brief> result=ok\|fail` | `checks/brief.sh` | every brief check — including the observer's, so never session activity |
| `checkpoint` | *(3)* `n=1\|2 report=<the kept checkpoint receipt> built=<b> regressions=<k> base=<the commit it tested>` | `checks/metrics.sh checkpoint --n <n> --to <report>` | a checkpoint recorded once its receipt holds every expected case of every built row (*(15)* of the population its `.rows` carries); `regressions=` counts built rows that passed before it and do not in it — checkpoint 2 runs only when checkpoint 1's is above zero (*(15)*: due at two thirds whatever checkpoint 1 found) |
| `close-batch` | *(15)* `id=<ticket> chunks=<n> retried=<n> adopted=<n> stacks-max=<k> wall=<s> chunk-seconds-sum=<s> load-start=<1-min load> load-end=<1-min load>` | `checks/test.sh` (the batch's supervisor) | a close batch ended, green or not: `wall` from its first chunk's start to its end, `chunk-seconds-sum` each chunk run's seconds from its slot to its result, `stacks-max` the most at once |
| `completion` | `unmet=<U> strict-gaps=<G>` | `checks/metrics.sh completion --record` | at the completion report |
| `court` | `name=inventory\|census\|coverage seconds=<s>` | those courts' report modes | court runtime |
| `court-refused` | *(18)* `court=<name> rule=<rule\|-> subject=<subject\|-> tree=<the index tree> attempt=<the refused event's attempt>` | `checks/hooks/pre-commit` | one per refusing court of a refused commit, beside `refused`; its record is `.vid/refusals/<attempt>/`; progress counts them by court and rule |
| `deploy-check` | *(27)* `target=staging sha=<12 hex> tests=scoped\|full base=<12 hex\|-> ahead=<n> rows=<n> receipt=<name\|-> result=ready`; `target=production sha=<12 hex> tests=full base=<12 hex\|-> regraded=<n> result=ready` | `checks/metrics.sh deploy-check --record` | a target's check ready on its candidate; a production record, and a staging one with `tests=full`, is a last full pass |
| `deploy-confirm` | *(4)* `state=ask\|answer what="<the question>" [result=yes\|no]` | `checks/deploy-gate.sh confirm`, called by vid-deploy | an owner confirmation asked, and answered; gate 3's question begins `cutover <the commit, 12>:`, and only its answers are read by a gate 3 start |
| `deploy-down` | *(FB-2 A4)* `target=staging at=<commit> words="<the owner's words>"` (develop: the test site taken down, its address no longer answering); in the GitHub modes `target=staging\|production at=<commit> stage=<N> issue=<n> result=down\|failed words="<the owner's words>"`, a take-down's report read; `words=` last, the owner's own words from the command, a double quote in them made a single one | vid-deploy (develop); `checks/close.sh` (the GitHub modes) | a site taken down at the owner's word, or a take-down that failed |
| `deploy-gate` | *(4)* `gate=1\|2\|3 state=start candidate=<commit> env=<name>`; `state=end result=pass\|fail [rollback-target=<ref>]`; `gate=1 state=skipped reason=first-deploy` | `checks/deploy-gate.sh`, called by vid-deploy | a gate opens, closes, or is skipped. A gate 3 start is written only when the newest gate-2 pass, a ready production `deploy-check`, gate 1 after it (or a first-deploy skip), the owner's `cutover <c>:` yes after that and `stages.sh debt` all hold for the commit; else it is refused, nothing written (0.26.11.1.2, R2). Every other call only records. A missing record means "not recorded", not "not done" |
| `deploy-rollback` | *(4)* `gate=1\|2\|3 why="<one line>"` | `checks/deploy-gate.sh rollback`, called by vid-deploy | a rollback starts |
| `died` | `reason=<the API error type, or usage-limit-waiting> session=<id> [details="<text, 200 characters at most>"]` | the plugin's `hooks/stop-failure.sh` (StopFailure, and the Notification types `quota_auto_resume_stale` and `quota_auto_resume_disabled`) | the run's own session stopped on an API error, or a usage-limit pause is left waiting; never for a subagent or another session; stands until a newer `run` event |
| `engine-only` | `breach row=<ROW-id> engine=<name>` | vid-develop | a breach seen in one test engine only |
| `failif-amendment` | `n=<k>` | `checks/hooks/pre-commit` | a PRD change counting amended items or removed fail-ifs (written before the message check, so a refused commit can still record it) |
| `harness-upgrade` | *(13)* `state=due\|dispatched\|asked\|applied\|declined harness=<cksum of docker-compose.test.yml as it was, the original harness>`; *(14)* `target=<the rules version the step brings the harness to>` — none reads as 1; states are keyed by hash and target, so a target-1 decline leaves target 2 due | vid-develop (`sh checks/event.sh`) | the upgrade step for a harness with no `rules:` line (`sh checks/harness.sh rules`, at develop's start): `due` once, `dispatched` with the first admitted step's upgrade pass, `asked` with the owner's law question, then `applied` (after the law commit) or `declined`; the latest state for the hash is where a resumed run goes on; events only — a declined hash is due again once the harness file changes |
| `incident` | `slice=<N> <what>` (free text; `harness row=<ROW-id> …` for a harness breach) *(16)* `slice=- coordination-fault try=<try> ticket=<id> ledger=<path>` (`checks/job.sh status`: a job's ticket outside the run's home) | vid-develop | an incident |
| `invalidated` | `slice=<N> <why>`; *(2)* `slice=<N> report=<receipt> <why>` names the void receipt | vid-develop | the close run invalidated; *(2)* any run found void — its receipt is then no current result |
| `ledger-run` | `seconds=<s> kind=full\|deployed\|scoped report=<name>\|none status=<n> [role=builder\|fixer\|close\|grader]`; *(5)* `role=` always present — also `test-author` and `testenv` (a scoped run, like a builder's), and `-` for a run outside a develop run that names no role; *(6)* `role=orchestrator` (the orchestrator's own `prove-red`); a request's run adds `request=<ticket> type=prove-red\|iterate\|close\|checkpoint\|full\|deployed rows=<n> estimate=<s>` `cap=<s>` *(not written from 0.26.10.4)* (*(24)* `silence=<s> startup=<s> limit=<s>` in its place; an older event's `cap=` is still read) `[expect=<s>] [no-history=<n>]` (*(15)* a close batch's chunk: `request=<ticket>/<n>` and, after those, `batch=<ticket>`), then `[outside=<n>]` on a pass kept out of the evidence (`report=none`; *(14)* on a kept pass whose cases reached `<n>` rows outside its frozen rows, none credited) and `capped=yes` on a run stopped at its cap (`report=none status=130`; *(24)* `capped=yes stop=silent\|startup\|limit` — its watcher's reason) — *(14)* or `stopped=service:<name>` in its place on a run stopped by a service's death, and `why="<line>"` last, before the time; a plain run outside a develop run adds `form=legacy` after `role=`; *(2)* inside a 0.9.6 develop run also `tree=<sha> run=<run-id> [waited=<s>] [teardown=failed]`, and `report=` names the kept receipt; *(13)* inside a develop run a pass is published before its teardown, so `seconds=` holds no teardown and `teardown=failed` rides only a capped run's event — a failed teardown is its own `teardown-failed` event; *(13)* each pass published inside a develop run adds `overhead=<s>` after the request's fields (before `why=`): its seconds minus the sum of its cases' seconds in its `.cases`, never below 0 — the image build, the services, installs and the runner's start; a run outside a develop run keeps no `.cases` and writes none; *(3)* `kind=close` for a selected close's inline pass and `kind=checkpoint` for a checkpoint's (their deployed passes are `kind=deployed`), with `role=checkpoint` *(16)* `try=<try>` after the request's fields when its ticket carries one; a cancelled run `report=none status=130 … cancelled=yes`; *(0.26.10.28.3)* a run whose publish lock stayed held, or whose reclaim folder stood, past 20 s `report=none … pid=<p> why=publish-lock-held\|publish-reclaim-stands`, its report kept beside as `<report>.unpublished`; *(20)* `purpose=proof` on a proof request's run, its receipt named `.proof.`: cost and export read it; nothing that credits, claims, briefs, estimates or triggers does; *(27)* `type=staging` on a staging request's run (`kind=scoped`, its receipt today's scoped one); *(29)* a CI receipt's: `type=ci report=<code sha>.ci-<run>-<attempt>.xml repo=<owner/name> workflow=<name, spaces as %20> run=<id> attempt=<n> commit=<code sha, 12> pr=<n\|-> [stage=<n>] status=0` *(not written from 0.26.10.28.1)* (`checks/ticket.sh import` (old ticket mode, removed in 0.26.10.28.1)) | `checks/test.sh`; *(29)* `checks/ticket.sh import` (old ticket mode, removed in 0.26.10.28.1) | every ledger run; *(2)* written at the run's home; *(27)* a request's run is written at its home whenever `checks/plan.sh home-of` resolves, the gate on or off, with `tree=` and `run=` |
| `owed-close` | `slice=<N> n=<k>` | vid-develop | owed rows at slice close |
| `overrun` | *(32)* `ticket=<ticket> estimate=<s> awake=<s>` | `checks/test.sh` (the request's watcher) | once per request, the first tick its awake seconds pass twice its estimate; it stops nothing |
| `paid` | `row=<ROW-id> via=ledger\|browser\|census\|deploy` | vid-develop | a row paid, and by which channel |
| `plan-change` | *(2)* `what=create\|add\|drop\|split\|merge\|reorder\|lanes\|rows\|other hash=<12 hex> why="<one line>"`; *(4)* `decision=<id>` before `why=`; *(17)* `what=edge` (rows moved into a hardening step), `not-needed-by=<step ids>` before `why=` when given | `checks/plan.sh change` | every accepted change to the plan block, with its reason; the block is kept in `.vid/plans/<hash>.plan`; *(4)* its decision record in `.vid/plans/decisions/<id>.why`. A refused change writes no event, only its record |
| `progress` | *(2)* `trigger=hourly\|plan-change\|session by=observer\|session rows-passing=<n> rows-left=<n> estimate=<lo>-<hi>\|none`; *(33)* in ticket mode `trigger=<…> by=observer mode=tickets` — the watcher's tick that rewrites `.vid/decide/queue/status.txt` | `checks/progress.sh --record`; *(33)* `checks/observe.sh` (ticket mode) | a progress update; `by=observer` lines are never session activity |
| `pull-forward` | *(25)* `step=<id> decision=<D-id>` | vid-develop | a minimum technical piece of a later stage brought forward into the current one (its plan change and decision recorded with it) |
| `question` | `n=<n> state=asked gates=<ROW-ids and paths, comma-separated, or all>`; `n=<n> state=answered` | vid-develop | a develop question asked (after its `Q<n>` line is written), and answered (after the PRD append) *(29)* in ticket mode `to=<answerer>` on `state=asked` (ANSWERERS.md), written by vid-replan (old ticket mode, removed in 0.26.10.28.1) |
| `red-observed` | *(2)* `row=<ROW-id> report=<receipt> case=<case id> assertion="<the failing assertion>"`; *(29)* ticket mode: `row=<ROW-id>` `pr=<n> commit=<code sha, 12>` *(not written from 0.26.10.28.1)* — the row's cases failing in the dev team's CI report for the tests-first commit; no receipt, no stamp | vid-develop; *(29)* `checks/ticket.sh import` (old ticket mode, removed in 0.26.10.28.1) | a new row's test observed failing on its real check, before its `proved-red:` stamp; *(29)* in ticket mode, at the import of the tests-first commit's CI report |
| `re-verdict` | `slice=<N> round=<r> breached=<k>` | vid-develop | a re-verdict round |
| `regressions` | `slice=<N> n=<k>` | vid-develop | at slice close |
| `refused` | *(4)* `phase=pre-commit\|commit-msg\|admission by=<court or rule> attempt=<the UTC time plus 4 hex> [step=<id>]` | `checks/hooks/pre-commit` (`by=` every reason of the attempt, comma-separated (FB-4 C2): the courts that refused, and `protected-paths`, `law-dirty`, `law-standalone`, `purpose-header`, `decisions-enforced`, `decisions-promissory`, *(18)* `decisions-label`, `index-copy`, `red-stamp`, `prd-grammar`, `selftest`; *(25)* `stages` among the courts; *(EC)* `ecosystem`, the block's court; `append-review`, a new append section holding rows with no record of its delta review, 0.26.10.29.3 R3; `arm-accepted`, an arm marked kept whose review row says the owner accepted it narrower, FB-4 C1); `checks/hooks/commit-msg` (comma-separated as well: `decisions`, `tests-by`, *(25)* `stages`; `owner`, a human answer added with no `Owner:` trailer, 0.26.10.29.3 R2); `checks/plan.sh` (`rule-A`, `rule-B`, `dirty-currency`, `unrecorded-plan`, `no-step`, `rows-not-of-step`, *(17)* `graded`, *(25)* `stage`, *(EC)* `outside`, with `step=`) | every refusal of a commit or an admission, at the run's home |
| `reissued` | `row=<ROW-id> why=<answer id>` *(8)* `[rounds=<N>]` — the owner's allowance: the row is held, reason rounds, once N distinct briefs breach it with no KEPT | vid-develop | an owner ruling releases a held row |
| `reverted` | `row=<ROW-id>` | (legacy, 0.9.2) | no longer written; wipes as 0.9.2 read it |
| `rows-paid` | `slice=<N> n=<k>` | vid-develop | at slice close |
| `run` | `state=<the run: value>` — `state=active`, `state=waiting`, `state=stopped <reason>`, `state=complete`; the reason is free text; *(33)* `state=stopped by=owner` or `state=active by=owner` — the owner's pause or continue in ticket mode | vid-develop; *(33)* `checks/queue.sh` (the owner's pause and continue) | every write of RUN-STATE's `run:`; the newest one's time starts the run's current episode |
| `session` | *(4)* `id=<session id> source=<as Claude Code gives it> [model=<when given>] transcript=<path> vid=<plugin version>` | the plugin's `hooks/record.sh` (SessionStart), wherever the project already has `.vid/` | a session starts; the session that creates a project has none (it starts before `.vid/` exists) — the export recovers it from the stage events' `session=`; nothing is backdated |
| `slice-close` | `slice=<N> sha=<commit>` | vid-develop | a slice closes |
| `slice-modules` | `slice=<N> <path> …` | vid-develop | a slice opens: the modules it touches |
| `slice-open` | `slice=<N> sha=<commit>` | vid-develop | a slice opens |
| `slot-reclaimed` | *(11)* `slot=<k> project=<the holder's compose project> holder-pid=<pid> age=<s>` | `checks/test.sh` | a run that found no free test environment freed a host slot left by a run that died: its holder pid gone, Docker answering, no container, running or stopped, of that compose project left; written at the run's home, once per slot freed |
| `stage` | `name=<verb> state=start\|end\|pause-1\|pause-2\|pause-3 session=<id> [records=<n>]`; *(4)* `run=<the run id>` on every `state=start`, last, before the time (`checks/event.sh` adds it); *(0.26.12.22.0)* `readings=1` on vid-init's start (`checks/event.sh` adds it): this init is asked for every required reading at its place (`checks/readings.sh`), where an open init without it keeps the two questions of 0.26.12.21; *(0.26.12.22.0)* `yeses=1` on vid-init's start, beside it: this init is asked for the owner's yeses ("ViD's face", the yeses), where an open init without it is not; *(29)* `made=spec` on vid-init's end for a spec-only init; *(30)* `base=<HEAD when it starts, 12 hex>` on vid-add's start; *(IR I5)* the stage name `incorporate`, with `base=` on its start as vid-add's | every verb but vid-grade, in a VID project | a verb starts or ends; vid-create-prd also at each pause commit; `records=` is the version the verb writes (vid-develop 8, vid-fix 8, vid-deploy 4, the others 1) *(20)* vid-develop and vid-fix write `records=20`. *(29)* the stage names `plan` and `replan` (vid-plan, vid-replan, `records=29`; `replan`: old ticket mode, removed in 0.26.10.28.1); vid-init's end carries `made=spec` for a spec-only init (an older init wrote no `made=`); vid-init and vid-develop write `records=29` *(30)* vid-add writes `records=30` and `base=<HEAD when it starts, 12 hex>` on its `state=start`, read by vid-develop's completion grade (the adds since the newest `completion unmet=0 strict-gaps=0`, from the earliest one's `base=`) *(IR I5)* vid-incorporate writes `stage name=incorporate` at its start and end outside ticket mode (none under tickets, GitHub auto and manual alike, as vid-add records none there), its start carrying `base=` as vid-add's; vid-develop's completion grade reads it as an add's, and `checks/plan.sh guard` refuses product code while it is open, as during an add |
| `stage-closed` | *(25)* `n=<N> sha=<12 hex> ready rows=<n> debt=<n> stages-blob=<HEAD:STAGES.md blob\|none>`; *(29)* ticket mode: `n=<N> sha=<the code commit, 12> source=ci run=<id> rows=<n> debt=<n>` (`metrics.sh stage-close --ci --record`) — no `ready` token, so no reader of a close's ViD sha reads it; no tag | `checks/metrics.sh stage-close --record`; *(v0.26.10.26.5)* `checks/close.sh close-stage` in ticket mode, no tag | a ready stage close, with the tag vid/stage-N at sha (in develop); what vid-deploy reads, never recomputing a past commit |
| `stage-cut` | *(25)* `n=<stages> answer=<A-id> [blob=<HEAD:STAGES.md blob>]` | vid-stage; *(0.26.10.29.2, R2)* `checks/land.sh`, at a re-cut's landing in ticket mode | the owner ratified a cut (n=1: one stage, no STAGES.md), at init or a re-cut |
| `stage-deploy` | *(25)* `n=<N> staging=yes production=yes\|no`; *(28)* `staging=failed`, `[by=develop]`, `[why="<one line>"]` | vid-deploy | a stage deployed to staging and the owner's gate-3 answer; *(27)* written by each target — `production=no` by a staging deploy, `production=yes` by a production cutover; *(28)* `by=develop` for develop's own staging deploy under the standing authorization, `staging=failed` with its reason when that deploy ended without gate 2's pass |
| `stage-hold` | *(27)* `n=<N> state=asked words="<the owner's words>"`; `n=<N> state=on`; `n=<N> state=off` | `checks/stages.sh hold --after N` (asked), `checks/metrics.sh stage-close --record` (on), `checks/stages.sh hold --off` (off); *(v0.26.10.26.5)* in ticket mode `checks/queue.sh control hold` (asked), `checks/close.sh close-stage` (on), `control continue` (off); *(30)* vid-add (off, for an asked hold the owner's yes to an add withdraws before the build) | the owner's "hold after this stage"; stage N's ready close under it; the owner's "continue"; *(28)* `words="staging setup"` is the setup hold, asked by vid-develop while no staging deploy has passed gate 2 (its close writes `run: stopped staging setup after stage N`), released by `checks/stages.sh hold --off --setup` once staging works — which, when the owner also asked to hold, records nothing and rewrites the run line to the owner's hold |
| `stage-0` | *(0.26.12.22.0)* `answer=yes\|no words="<the owner's words>"` | `checks/stages.sh stage-0 yes\|no --words` (vid-stage's sitting) | the owner answered whether a release of its own comes first; the newest stands. In an open init whose start carries `readings=1`, the commit that first adds STAGES.md, and the event `stage-cut` with `n=1`, are refused without it |
| `staging-auth` | *(28)* `state=on\|off words="<the owner's words>"` | `checks/stages.sh staging-auth on\|off --words` (vid-stage's sitting; any verb, at the owner's word) | the standing staging authorization: develop may set staging up and deploy each closed stage to it on its own; the newest stands |
| `stall` | `op=<op> elapsed=<s> envelope=<s>` | `checks/watchdog.sh` | a session's check of an operation past its envelope |
| `step-closed` | *(3)* `step=<id> report=<the kept receipt the claim read>`; *(15)* `batch=<ticket>` from a claim by batch, `report=` its newest constituent; *(0.26.12.22.0)* one line for each step; a claim by batch before that wrote one line for all, `step=<id> <id> …`, and `checks/metrics.sh` then adds, once, the line each later step lacks, with the same report, batch and time | `checks/metrics.sh claim --steps` | a claim on a selected close, or on the final full run, succeeded; the step's rows are then eligible at every later close |
| `step-done` | *(17)* `step=<id>` | `checks/metrics.sh step-state` | the first time a step is computed done; a stamp for measurement, never read back as done |
| `step-resumed` | *(32)* `step=<id> plan=<hash>` | `checks/plan.sh start <id>` | outside ticket mode, on a step already started; with `step-start`, it lets product code past the commit guard after a develop start |
| `step-rows-passing` | *(17)* `step=<id> tree=<12 hex> receipts=<names, comma-separated>` | `checks/metrics.sh step-state` (read at `brief.sh return` and by `progress.sh`) | once per feature step, the first time every row of it passes (or is owed, held or later) on receipts of one tree: the time it was seen |
| `step-start` | *(2)* `step=<id> plan=<hash>`; *(3)* `base=<commit>`, HEAD at admission (absent on a step started before 0.9.6.1) | `checks/plan.sh` (a builder or fixer brief checked ok, or `plan.sh start <id>`) | a plan step's first admission |
| `strategy` | *(17)* `set=depth-first\|breadth-first by=owner decision=<id>` | `checks/plan.sh strategy` | the owner sets the run's strategy; the words are in `.vid/plans/decisions/<id>.why` |
| `teardown` | *(13)* `seconds=<s> report=<the pass's kept receipt\|none>` | `checks/test.sh` | inside a develop run, each pass's teardown that succeeded, after the pass is published (so its `ledger-run` seconds hold no teardown); written at the run's home |
| `teardown-failed` | *(13)* `request=<ticket\|->` `project=<compose project>` | `checks/test.sh` | inside a develop run, a teardown failed — between two passes (the later pass did not start) or after the result (the result stands); the slot and the run folder are kept, both holders marked `teardown-failed <UTC>`; written at the run's home |
| `testenv` | *(2)* `stacks=<k> env-mb=<n> docker-mb=<n> other-mb=<n> case-seconds=<s> compose=<version> resets=yes\|no` | `checks/testenv.sh record` | develop's test-environment step: the environments recorded, with the figures they were picked from |
| `tokens` | `slice=<N> phase=build\|verdict\|fix\|re-verdict\|review n=<k>` | vid-develop; the append doors and reviews (`phase=review`, `slice=0` before the first slice) | tokens spent |
| `verdict` | per row: `slice=<N\|fix-<date>> row=<ROW-id> result=KEPT\|BREACHED class=product\|test\|harness [transition=k/n]` *(8)* `[scope="<the grader's question>"]` `brief=<path> quoted-at=<sha>` — `scope=` on a BREACHED holds the row, reason scope; per slice: `slice=<N> claimed=<k> breached=<k>`; *(20)* a failed fault proof's `result=BREACHED class=test proof=<the faulted receipt> brief=<the grader brief> quoted-at=<sha>` (`checks/metrics.sh proof`) | vid-develop; vid-fix's re-grade; *(20)* `checks/metrics.sh proof` | a grader's verdict; the slice's tally; a fault proof that failed |
| `wall-clock` | `slice=<N> seconds=<s>` | vid-develop | at slice close |
| `ticket` | *(29)* `issue=<n> step=<id\|-> kind=feature\|fix\|skeleton state=published\|rewritten\|commented\|taken\|returned\|merged\|graded\|fix\|done\|blocked\|unblocked` `[pr=<n>]` *(not written from 0.26.10.28.1)* `[resolved-by=<issues>]` *(not written from 0.26.10.28.1)* `[why=<word>]` *(not written from 0.26.10.28.1)* (the first ticket mode's); *(33)* the ticket flow's asks: `issue=<n> stage=<N> kind=deploy\|grade state=asked` (a staging or production okay, `github.sh deploy-ask`; a stage's grade, `github.sh grade-ask`) and `issue=<n> step=<step> kind=close state=asked` (a close's run, `github.sh run-ask`; `step=stage-<N>` and the like for a stage's runs) | `checks/github.sh` (published, rewritten, commented; taken, returned, merged as `pull` first sees them; *(33)* the asks); vid-replan (old ticket mode, removed in 0.26.10.28.1: graded, fix, done, blocked, unblocked) | a ticket's state changes; `state=done` is what admission under tickets reads (the original completed by its fix carries `resolved-by=`); *(33)* an ask's issue made on GitHub |
| `milestone` | *(29)* `stage=<n> number=<n> state=created\|edited\|closed [commit=<code sha>]` | `checks/github.sh publish` (old ticket mode, removed in 0.26.10.28.1), `close --milestone` | a stage's milestone made, its title or card changed, or closed naming the commit that passed the stage |
| `publish-approved` | *(29)* `words="<the owner's words>"`, or `words="ViD, by the spec: <ids>"` at a landing ViD makes by the spec | vid-plan; `checks/land.sh` | the owner's yes to the plan page; nothing goes to GitHub before it |
| `run-full` | *(31)* `started run=<id> attempt=<n> sha=<the run's head commit, 12>` | `checks/github.sh run-full` (old ticket mode, removed in 0.26.10.28.1) *(not written from 0.26.10.28.1)* | ViD started the skeleton's manual run of every test on main (ticket mode, the vid-code block naming `run-full:`); the run's commit descends from every merge of the stage's tickets. `ticket.sh import --main` and `metrics.sh stage-close --ci` read only a run one of these names |
| `copy-check` | *(29)* `pr=<n> files=<n> changed=<n> missing=<n>` | `checks/ticket.sh import` (old ticket mode, removed in 0.26.10.28.1) *(not written from 0.26.10.28.1)* | ViD's copy check of a merged pull request: its ticket's test files at the merge commit against ViD's copy; `brief.sh return` reads the newest for the pull request |
| `skeleton` | *(29)* `state=start provenance=spec-only\|adopted`; `state=part-done part=<1\|2\|3>`; `state=end sha=<HEAD> materialised=<n> red=<n> spec-only=<n> prerequisite=<n>` | vid-skeleton (develop's first step) | the code skeleton's parts; `checks/plan.sh skeleton` reads them |
| `test-proven` | *(20)* `row=<ROW-id> result=proven\|inconclusive why=<-\|unappliable\|no-baseline\|no-fault-run\|shape\|baseline-tree\|fault-tree\|missing-case\|baseline-failed\|control-<status>\|target-<status>> fault=<patch> clean=<receipt\|none> red=<receipt\|none> target=<case> control=<case> commit=<12 hex> file=<test path> blob=<blob> helpers=- obligation=<cksum> authority=<digest> brief=<grader brief>` | `checks/metrics.sh proof` | a fault proof judged; a conclusive failure is a `verdict … class=test proof=<receipt>` instead |
| `authority-kept` | *(20)* `row=<ROW-id> sha=<HEAD>` | `checks/brief.sh authority --kept` | a test-author pass kept the row as it is under its changed authority; its flag clears until the bundle changes again. *(phase 2, PB-12)* The bundle (`brief.sh authority --row`, `test-proven`'s `authority=` digest, `authority-changed … what=`, and section 15 of the test-author's and grader's briefs) also holds each answer no `source:` cites whose `settles:` or `unchanged:` names one of the row's items or the row: a row with such an answer has a new digest, so an attestation recorded before the upgrade reads `authority-changed` for it once after |
| `selftest-retried` | *(21)* `case=<path from checks/selftest/> result=convicts\|failed` | `checks/selftest/run.sh` | a case listed in `checks/selftest/flaky` failed in the suite and ran once more, alone, where a `.vid/` is present; a run a retry rescued publishes no self-test certificate and is never evidence |
| `vid-finding` | *(23)* `n=<n> area=check\|hook\|skill\|agent file=<ViD path>` | the run managers of vid-init, vid-develop, vid-fix and vid-add, through `checks/event.sh` | with each entry appended to `.vid/VID-FINDINGS.md` (its `F-<n>`) |
| `agent-brief` | *(21)* `agent=<agent id> brief=<path relative to the home>\|unavailable` | the plugin's `hooks/net.sh` (PostToolUse) | at an agent's first tool call in a VID project, every role, once (`.vid/agents/<id>.brief`); the brief read from the agent's first user entry as the context net reads it, without its builder-and-fixer gate; `unavailable` when none is found |
| `usage` | *(26)* `agent=<agent id\|codex:<try>\|manager> session=<id\|-> tool=claude\|codex model=<m\|mixed\|unknown> effort=<e\|unknown> calls=<n\|unknown> input=<n> cache-read=<n> cache-write=<n> cache-write-1h=<n> output=<n> scope=agent\|since:<UTC\|->` — tokens in four kinds that never overlap; `cache-write-1h` is the part of `cache-write` written for one hour. A Claude agent's (`scope=agent`): every API call of its whole transcript once, by message id, its last entry's usage (`input_tokens`, `cache_read_input_tokens`, `cache_creation_input_tokens`, of which `cache_creation.ephemeral_1h_input_tokens`, `output_tokens`); entries whose model is `<synthetic>` skipped; `model` the calls' model, or `mixed` when they name more than one (never priced); cumulative — a resumed agent's later record covers its earlier runs, and a reader takes the newest per agent, never a sum. A Codex job's (`scope=agent`, `session=-`, `calls=unknown`): its events file's `turn.completed` usage summed, `input` = `input_tokens` less `cached_input_tokens`, `cache-read` = `cached_input_tokens`, `cache-write` = `cache_write_input_tokens` (0 when absent), `cache-write-1h` 0, `output` = `output_tokens` (reasoning tokens within it); model and effort the job record's. The run manager's (`agent=manager`, `scope=since:<the window's start, the previous manager-cost's at, or ->`): its transcript's entries after the window's start, each message id's last entry, split the same way | the plugin's `hooks/record.sh` (SubagentStop, after `agent-stop`, from the agent's own transcript); `checks/job.sh run` (beside `job-exit`); `checks/brief.sh return` (beside `manager-cost`, over the same window) | once per writing; a transcript or events file not found, or a hook stopped by its timeout (SubagentStop's 10 s), writes none, and the reader falls back to the older totals |
| `close-again` | *(v0.26.10.25.3)* `step=<step> chunk=<chunk>` | `checks/close.sh` | a close's chunk lost or not wholly run, asked again once |
| `close-asked` | *(v0.26.10.25.3)* `step=<step> issue=<n> commit=<sha> chunks=<n> ask=<k>` | `checks/close.sh` | a step's close run asked, as ask k of the step |
| `close-closed` | *(v0.26.10.25.3)* `step=<step> issue=<n> commit=<sha>`, or `step=<step> rows=0` | `checks/close.sh` | the step closed on a green close, or with no row to run |
| `close-done` | *(v0.26.10.25.4)* `step=<step> issue=<n>` | `checks/close.sh` | a red close's ask finished: its rows acted on and its issue closed |
| `close-failing` | *(v0.26.10.25.4)* `step=<step> row=<id> issue=<n>` | `checks/close.sh` | a red row of a close read failing, with its one count |
| `close-fix` | *(v0.26.10.25.4)* `step=<step> issue=<n> rows=<ids>` | `checks/close.sh` | a close's red rows written as one fix line |
| `close-unrun` | *(PB-5)* `step=<run> chunk=<chunk>` | `checks/close.sh` | a staging run's chunk lost twice, its rows unable to run there, waiting on ViD's fix line for them |
| `close-unrun-fix` | *(PB-5)* `step=<run> issue=<n> rows=<ids>` | `checks/close.sh` | ViD's fix line written for rows of a staging run that could not run there |
| `close-unrun-cut` | *(PB-5)* `step=<run> row=<id>` | `checks/close.sh` | a row red later in the staging run, cut from its unpublished could-not-run fix line |
| `close-item` | *(v0.26.10.25.3)* `step=<step> what=<kind-chunk>` | `checks/close.sh` | a close's item for the owner: red, lost twice, or red again after its fix |
| `close-numbers` | *(v0.26.10.25.4)* `step=<step> ask=<k> regressions=<n> open=<n> fixed=<n>` | `checks/close.sh` | the three numbers of a close after the first |
| `close-ticket-closed` | *(GM-4 K3)* `step=<step> issue=<n>` | `checks/close.sh`; `checks/round.sh` (a task) | in GitHub manual, a closed step's open ticket closed on GitHub, its one comment posted once (`commented <n>`, then `closed <n>` in `.vid/decide/close/<step>/tickets`); `step=task`: an accepted task's, closed at its acceptance with no comment, the event its one record |
| `draft` | *(v0.26.10.25.5)* `n=<k> files=<the spec files>` | `checks/land.sh` | a counted change to the spec drafted, committing nothing |
| `engine-split` | *(v0.26.10.25.3)* `row=<id> from=<close or a decision> [step=<step>]` | `checks/decide.sh`, `checks/close.sh` | a row passing in one engine and failing in another: every engine is asked from then on |
| `flag` | *(v0.26.10.25.1)* `word=<alarm> on=<what>` | `checks/round.sh` | a round alarm raised, once until it clears |
| `flag-cleared` | *(v0.26.10.25.1)* `word=<alarm> on=<what>` | `checks/round.sh` | the alarm cleared |
| `land-landed` | *(v0.26.10.25.5)* `draft=<k> at=<the landing, 12>` | `checks/land.sh` | a draft landed on the owner's yes and re-ratified |
| `land-recovered` | *(FP-P2 OW-5)* `draft=<k> base=<the base, 12>` | `checks/land.sh` | a landing stopped from outside rolled back to its base by `land.sh recover`, nothing landed |
| `landed` | *(v0.26.10.25.5)* `draft=<k> at=<the landing, 12> ids=<n> reopened=<steps or ->` | `checks/land.sh` | a landing's records written, before its commits |
| `lesson` | *(v0.26.10.25.3)* `rows=<ids>`; *(41)* then `kind=wrong` for the lesson of a test that refused a right product, nothing for a weak test's | `checks/queue.sh` | a lesson line for the next ticket of those rows |
| `lock-taken` | *(v0.26.10.25.1)* `session=<id> from=<the earlier holder or none>` | `checks/github.sh` | the run's lock taken |
| `auto-answers` | `state=on\|off by=owner` | `checks/queue.sh` | automated mode switched on or off in the owner's words (`control auto`) |
| `answer-back` | `what=<kind> how=undone\|correction by=owner` | `checks/queue.sh` | the owner took back an answer given in their place (`back`) |
| `queue-answered` | *(v0.26.10.25.3)* `what=<kind> by=<owner, RM, delegate or stand-in>` (delegate: RM in the owner's place, in automated mode; stand-in: the round's, for an absent answerer; *(v0.26.10.28.8)*) | `checks/queue.sh` | an answer to a Q line recorded |
| `queue-asked` | *(v0.26.10.25.3)* `Q<n> what=<kind>` | `checks/queue.sh` | a Q line given its number |
| `queue-closed` | *(FP-P4 §12)* `Q<n> why=<released, moved or closed>` | `checks/queue.sh` | a held row's Q line that needs no answer, closed: the newest decision no longer holds its row, or its pull request was closed unmerged (a move's, or another); its words said once by the next `sync --say` |
| `queue-draft` | *(v0.26.10.25.5)* `n=<k>` | `checks/queue.sh` | a draft asked of the owner |
| `queue-refused` | *(v0.26.10.25.5)* `what=draft n=<k>` | `checks/queue.sh` | the owner's yes, and the landing refused: nothing landed |
| `queue-stale` | *(v0.26.10.25.5)* `what=draft n=<k>` | `checks/queue.sh` | the owner's yes to a stale draft: SP redrafts it *(SC-11)* stale only when a spec file changed since it was drafted, never by a commit of other files; the draft's `state` names the files and the commit |
| `queue-waits` | *(v0.26.10.25.5)* `what=draft n=<k>` | `checks/queue.sh` | the owner's yes while paused or stopped: it waits for continue |
| `round-error` | *(v0.26.10.25.1)* `step=<what failed> count=<n>` | `checks/round.sh` | a round's step failed |
| `decisions-recorded` | *(0.26.10.29.5, DP-1 R2)* `pr=<p> n=<k\|none\|missing\|refused>` or `deploy=<report id> n=<k\|none>` (k=0: every line held already), or *(testing strategy, O)* `fact=<key> n=<1\|none\|refused>`, a fact of the dev side's read on a ticket, by the cksum of its line (`none`: it touches nothing the spec names) | `checks/decisions.sh record`; `checks/round.sh` (`n=missing` for a merge with no decision of ViD's) | the dev side's decisions of a merged pull request or a deploy report the reader did not refuse: k lines recorded in DECISIONS.md in one commit; `none`, its `Decisions: none` (or `decisions: none`); `missing`, no Decisions section; `refused`, the hooks refused the commit and nothing was written. Once a pull request or report, never tried again |
| `architecture-due` | *(ADR-1b)* `ids=<D-a>[,<D-b>]` | `checks/decisions.sh record` | before the commit of a merge's or a deploy's lines: the decisions owed one reading against the architecture, an id no line of HEAD's `DECISIONS.md` marked `origin: dev-side` holds owed none; one recorded before this event existed is owed none |
| `architecture-read` | *(ADR-1b)* `ids=<D-a>[,<D-b>] why="<words>"` | `checks/architecture.sh read` | ViD's session read them, and the document stays true, with why; it withdraws an open question all of whose decisions are read |
| `round-merged` | *(v0.26.10.25.1)* `pr=<p> decision=none` | `checks/round.sh` | a pull request merged with no decision of ViD's |
| `round-main-changed` | *(v0.26.10.28.2)* `main=<commit>\|none\|absent` | `checks/round.sh` | the step saw the code repository's main change, and printed `main-changed` for `next` |
| `round-refused` | *(v0.26.10.25.1)* `what=<the work refused>`; *(FP-P4 §7)* `why=<the reason, spaces as ->` | `checks/round.sh` | ticket work or an admission the round was refused, recorded once; *(FP-P4 §7)* a step's again only when its newest such event names another reason, or none |
| `round-stop` | *(v0.26.10.25.1)* `stray=<n>` | `checks/round.sh` | the round stopped for a stray, its count |
| `vid-defect` | *(v0.26.10.25.3)* `step=<where>` | `checks/queue.sh` | ViD's own defect, an entry in .vid/VID-FINDINGS.md |
| `stage-candidate` | *(v0.26.10.26.1)* `stage=<N> commit=<sha> candidate=<c>` | `checks/close.sh` | a stage's candidate named, its C3 and S1 asked |
| `stage-candidate-withdrawn` | *(0.26.10.29.2, R2)* `stage=<N> candidate=<c> by=<the landing, 12>\|tooling\|owner` | `checks/land.sh`; `checks/close.sh` *(the okay's protocol)* | a deploy the dev side's own tooling stopped (`tooling`); or the owner dropped its full run (`owner`, *(PD-6)*); or a re-cut that changed stage N withdrew its newest candidate, with its C3, S1 and D1 okay still out; a new one is named once due |
| `stage-c3` | *(v0.26.10.26.1)* `stage=<N> ask=<c> result=passed` | `checks/close.sh` | a stage's full run green: its steps closed |
| `stage-s1` | *(v0.26.10.26.1)* `stage=<N> candidate=<c> graded=<n>` | `checks/close.sh` | a stage's grade read whole |
| `grade-ask` | *(v0.26.10.27.2)* `issue=<n> commit=<c> reqs=<n>` [`vs=<c>`] [`robustify=yes`] | `checks/grade.sh` | the owner's grade ask posted |
| `grade-read` | *(v0.26.10.27.2)* `issue=<n> graded=<n> findings=<n>` | `checks/grade.sh` | a grade ask's report read |
| `grade-lost` | *(v0.26.10.27.2)* `issue=<n>` | `checks/grade.sh` | a grade ask lost twice: the owner's again or no |
| `grade-withdrawn` | *(v0.26.10.27.2)* `issue=<n>` | `checks/grade.sh` | a grade ask withdrawn on the owner's no |
| `draft-replaced` | *(v0.26.10.26.7)* `n=<k> by=<m>` | `checks/land.sh` | draft k replaced by draft m (`draft --replaces`): k's question closes, m is asked afresh |
| `queue-waiting` | *(v0.26.10.26.7)* `n=<issue or pull request> q=Q<m>` | `checks/queue.sh` | the dev side told, once, that its question waits on the owner; *(phase 7, T3-4)* posted by the `sync` after the ask, not by `ask`; a post that fails prints the round-step line `waiting-comment-failed <n>` from `queue.sh sync`, and the next `sync` posts it |
| `stage-okay` | *(v0.26.10.26.2)* `stage=<N> candidate=<c> issue=<n> commit=<sha>`; *(v0.26.10.27.1)* `kind=rh\|d2` on the rehearsal's and the production deploy's okay (none on staging's); *(FB-2 A4)* `kind=dn words="<the owner's words>"` on a take-down okay, `words=` last | `checks/close.sh` | the staging okay posted, for DevAgent's D1 |
| `stage-okay-withdrawn` | *(v0.26.10.26.2)* `issue=<n> by=<the newer okay>` | `checks/close.sh` | an earlier okay with no D1 passed withdrawn by a newer one |
| `stage-okay-again` | *(v0.26.10.26.2)* `stage=<N> candidate=<c> kind=d1\|rh` — the okay asked again; *(0.26.11.1.1, R4)* `kind=stand-in`, D1 and CS asked afresh on the owner's again to a stand-in row | `checks/close.sh` | a failed okay asked again at the same commit, on the owner's again |
| `stage-beside` | *(PD-22)* `n=<N> state=on\|off` | `checks/queue.sh`, `checks/land.sh` | the owner's word that stage N+1 is built beside stage N (`control beside on`), or no longer (`off`); or `off` by a landed re-cut, which ends that word |
| `staging-seed` | *(0.26.11.1.1, R6)* `seed=production\|synthetic by=owner` | `checks/queue.sh` | the owner's word for staging's data (`control seed`), which each later staging okay's `seed:` follows |
| `stage-d1` | *(v0.26.10.26.2)* `stage=<N> issue=<n> result=passed attempt=<k>`; `result=failed step=<step> change=yes\|no\|tooling` | `checks/close.sh` | a D1 report read |
| `tooling-task` | *(the okay's protocol)* `stage=<N> issue=<the okay> task=<key>:<#n\|held>` | `checks/close.sh` | a deploy the dev side's own tooling stopped, its task issued |
| `slow-tests` | *(41)* `stage=<N>` or, *(0.26.12.17.0)*, `step=<S>`; *(0.26.12.17.0)* `files=<k>`, where an older line gives the ten slowest tests' share; `task=<key>:<#n\|held>\|refused` | `checks/close.sh` | *(0.26.12.17.0)* a step or a stage closes with k test files over the project's limits, three at most: their task, into the next stage or, in the last, that one; said again when a held one goes out |
| `stage-staged` | *(v0.26.10.26.2)* `stage=<N> issue=<n>` | `checks/close.sh` | the run's first passed D1: the setup hold ends |
| `stage-differs` | *(v0.26.10.26.2)* `stage=<N> issue=<n>` | `checks/close.sh` | a passed D1 named a new difference from production, for the door |
| `stage-cs` | *(v0.26.10.26.2)* `stage=<N> result=passed issue=<n>` (`rows=0` when none ran) | `checks/close.sh` | a staging run green |
| `stage-cs-withdrawn` | *(v0.26.10.26.2)* `stage=<N> issue=<n>` | `checks/close.sh` | an older candidate's staging run withdrawn by a newer candidate |
| `stage-paid` | *(v0.26.10.26.2)* `stage=<N> row=<id> issue=<n>`; *(0.26.11.1.1, R4)* `by=limit` when the owner's `limit` pays a stand-in row against its stand-in (`checks/queue.sh`) | `checks/close.sh` | a seam or staging-owed row passed at CS: `paid` |
| `duty-known` | *(0.26.11.1.1, R3)* `duty=<duty> by=owner` | `checks/queue.sh` | the owner ruled a staging duty not done a known limit of the project: `.vid/decide/duties-known` |
| `mode` | *(GM-1 S2)* `name=manual from=<auto\|team\|none> words="<the owner's words>"` | `checks/mode.sh` | `/vid mode manual` switched the project to GitHub manual, its plan ratified; the newest one's time is where Slack's first read starts |
| `slack-read` | *(phase 8, SP-F62)* `channels=<k> messages=<m>` | the vid-connect skill's Slack step, through `checks/event.sh` | each call's Slack read, /vid run's hourly update too: the channels read and the messages read in all; its newest `at=` gives the "Slack: last read <time> ago" line |
| `mode-devagent` | *(GM-1 S2)* `words="<the owner's words>"` | `checks/mode.sh` | a switch from GitHub auto: the owner's words that DevAgent is stopped |
| `accepted-outside` | *(FB-3 A4)* `ticket=<n\|-> rows=<row>,<row>…\|- commit=<commit12\|-> words="<the owner's words>"`, *(FB-3 E1)* `note="at main's newest commit (<why>)"` when that is the commit | `checks/decide.sh outside`, through `checks/round.sh accept --outside` | the owner's record of a ticket, or of rows in no published ticket, accepted outside ViD: the rows recorded, those left apart |
| `accepted-already` | *(phase 2, F-74)* `ticket=<n> commit=<c12>` | `checks/decide.sh outside --already`, through `checks/round.sh accept` | GitHub manual: a published ticket whose every row is accepted already, its acceptance recorded at a commit of main's first-parent line with no owner's words; nothing posted but the answer to an unanswered ask of the team's; *(phase 7, P2-3)* only a follow-up (`- follows:`) or a reached ticket with no unit merged under it: `outside --already` and `--test` refuse any other, `ticket <n> is not accepted already: …, so it is decided as every ticket is`, and it is decided as every ticket is |
| `mode-retake` | *(GM-1 S2)* `words="<the owner's words>"`; *(FB-3 C4)* ` ratified-kept=<the kept ratification's at>` with `words=""` when nothing was asked | `checks/mode.sh` | a take-stock, `/vid mode manual` or `auto` run again in its mode: the stock of published tickets re-taken, the plan ratified again, or (FB-3 C4) its ratification kept, the spec files and the plan being those ratified |
| `mode-take-over` | *(GM-3 S2)* `commit=<the take-over commit> on=<the commit the tickets were written from> ref=refs/vid/applied/<k> rows=<id,…> words="<the owner's words>"` | `checks/mode.sh` | the switch took the project over as its tickets were published: the rows they quote, missing from INVENTORY.md, written on the commit they were written from; that commit, kept under `refs/vid/applied/`, is the applied version |
| `stage-rh` | *(v0.26.10.27.1)* `stage=<N> issue=<n> result=passed attempt=<k>`; `result=no-backup`; `result=failed step=<step> change=yes\|no\|tooling` | `checks/close.sh` | the rehearsal's report read |
| `stage-cr` | *(v0.26.10.27.1)* `stage=<N> result=passed issue=<n>` (`rows=0` when none ran) | `checks/close.sh` | the rehearsal run green |
| `stage-d2` | *(v0.26.10.27.1)* `stage=<N> issue=<n> result=passed`; `result=failed` `step=<step>` *(not written from 0.26.10.27.3)* | `checks/close.sh` | the production deploy's report read |
| `stage-cp` | *(v0.26.10.27.1)* `stage=<N> result=passed issue=<n>` (`rows=0` when none ran) | `checks/close.sh` | the production run green |
| `production` | *(v0.26.10.27.1)* `stage=<N> commit=<sha>` | `checks/close.sh` | stages up to N in production |
| `production-asked` | *(v0.26.10.27.1)* `stage=<N> candidate=<c>` | `checks/close.sh` | the owner's production yes asked |
| `production-yes` | *(v0.26.10.27.1)* `stage=<N> candidate=<c>` | `checks/queue.sh` | the owner's yes to production |
| `production-commit` | *(v0.26.10.27.1)* `commit=<sha\|none>` | `checks/close.sh` | production's commit recorded: a passed D2 |
| `production-recovery-asked` | *(v0.26.10.27.1)* `stage=<N> issue=<n>` | `checks/close.sh` | a failed D2 or a red CP: recovery asked |
| `production-recovered` | *(v0.26.10.27.1)* `stage=<N> issue=<n> commit=<sha\|none>` | `checks/close.sh` | DevAgent's `vid: recovered` read |
| `production-lost` | *(v0.26.10.27.1)* `stage=<N> issue=<n>` | `checks/close.sh` | a production deploy with no report after the run wait |
| `production-grade` | *(v0.26.10.27.4)* `ask=<n>` | `checks/queue.sh` | the owner's `grade` to the offer before the first go-live: the grade ask posted, which holds every production yes until read and ruled, or withdrawn |
| `stage-summary-refused` | *(v0.26.10.26.5)* `n=<N>` | `checks/close.sh` | a stage close refused: its summary misses a fact |
| `walk-brief` | *(v0.26.10.26.4)* `stage=<N> candidate=<c> start=<s>` | `checks/walk.sh` | a walk's brief written, outside the project |
| `walk-start` | *(v0.26.10.26.4)* `stage=<N> candidate=<c> start=<s>` | `checks/walk.sh` | the walker started, a session of its own |
| `walk-read` | *(v0.26.10.26.4)* `stage=<N> start=<s> result=done\|not-done\|refused` | `checks/walk.sh` | the walker's return read |
| `walk-withdrawn` | *(v0.26.10.26.4)* `stage=<N> candidate=<c>` | `checks/walk.sh` | an older candidate's walk withdrawn by a newer candidate |
| `walk-none` | *(34; 0.26.10.28.6)* `stage=<N> candidate=<c>` | `checks/walk.sh` | no walk owed: the product has no screens; the walk's step closes |
| `walk-limit` | *(34; 0.26.10.28.6)* `stage=<N> candidate=<c> by=owner` | `checks/queue.sh` | the owner closed without the walk (screens, no browser; FB-7 C1: or nothing the product let the walk use), a known limit in the end report |
| `stage-move` | *(GM-4 K4)* `kind=walk-stage\|read-walk\|write-summary stage=<N> words="<the owner's words>"` | `checks/next-move.sh` | in GitHub manual, the owner's move on a stage's walk or summary done, its line taken out of `.vid/next/stage-moves` |
| `ticket` … `state=closed-outside` | *(v0.26.10.27.3, 8.1b R1)* `issue=<n> state=closed-outside` | `checks/github.sh` (`tw-outside`) | a published ticket closed on GitHub with no merged pull request naming it, read as withdrawn: `.vid/tw/log` gains `withdrawn <n> decision=closed-outside at=<UTC>` |
| `close-reopened` | *(v0.26.10.27.3, 8.1b R3)* `step=<s> ticket=<n>` | `checks/round.sh` | a closed step whose ticket was closed outside ViD opens again: its `closed <s>` line dropped, its newest close ask withdrawn |
| `setup-hold` | *(v0.26.10.26.2)* `state=off by=owner` | `checks/queue.sh` | the owner's continue ended the setup hold |

**Stages.** An `end` closes the latest open `start` of the same name; a
`pause-N` belongs to it; a `start` with no `end` is open. Nesting (init
containing create-prd and test-inventory) and repeats (develop after a
takeover) pair by that rule. A standalone create-prd outside a VID project
writes none; vid-grade never writes them.

## Readings

- **Progress by feature.** An inventory row joins to a REQ directly
  (`derived-from`), or through the manifest (its marker's row in
  DESIGN-BRIEF.md). The REQ names its feature (`feature:`). The row's
  latest state is read from the newest SLICE-REPORTS section's closure.
- **"Needs me".** It combines:
  - the open `Q<n>` lines in RUN-STATE;
  - rows held for the owner (RUN-STATE `held:`);
  - the owner-decision rows in the newest closure's `contract-ambiguity`
    line;
  - `run: waiting` or `run: stopped <reason>`;
  - a `died` event with no newer `run` event (the observer's rule);
  - the newest `observe:` line in the heartbeat when the session cannot
    write (the observer's view of a stopped or quiet run).
- **An episode** of the run is the time of the newest `run` event; a
  resumption followed by the same stop is a new episode.
- **Durations.** A stage's span from its `start` and `end`; a slice's wall
  between its `slice-open` and `slice-close`, by `at=`; the rows paid in
  the slice by INVENTORY `kind`; the product rounds by kind (one distinct
  brief among a row's product-class BREACHED verdicts, counted in the slice
  its first verdict falls in — a history, never reduced by a later KEPT);
  a question's window from `question … state=asked` to `state=answered`;
  the hook's share of a slice from the `.vid/hook-times` lines inside it.
  A negative span (a clock step) is uncounted. `sh checks/metrics.sh
  timing` computes the same from the same lines; before any timed run,
  what to estimate is the reader's choice.
- **To confirm** *(23)*. A row is to confirm when it has a `law-changed`
  at commit L that no resolution covers. A resolution — `authority-kept
  row= sha=<S>` or `amended row= sha=<S>` — covers L only when L is an
  ancestor of S (or S itself) and S is an ancestor of the HEAD read; a
  change at an L that HEAD does not hold puts nothing to confirm. Its
  verdicts, attempts, holds and evidence stand; completion counts it unmet
  (`to confirm: N (ids)`). `sh checks/metrics.sh to-confirm` computes the
  same from the same lines.

## The question numberings

- `Q<n>` is a develop-time question, a line in RUN-STATE; numbers are
  never reused (`questions: … next Q<m>`).
- `OQ-n` is a PRD open-decision carrier (`VID-QUESTION: (OQ-n) …`).
- `VID-QUESTION` at a code site is a non-blocking marker.
- A `Q<n>` answer lands in the PRD as usual. When a `Q<n>` concerns an
  `OQ-n`, its line names it.
