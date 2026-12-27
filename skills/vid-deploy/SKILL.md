---
name: vid-deploy
description: Ship a ViD project — the only verb that touches anything real. Two targets — deploy to staging (fast and repeatable, the rows changed since the last full pass on a scoped run, gate 2's real action per provider seam) and deploy to production (staging's exact commit, the full run, the re-grade, gate 1's rehearsal on a restored production backup and the owner-confirmed cutover, gate 3); a bare deploy is staging. Greenfield first deploy splits along the same line; setting the test site up (where it runs, asked at init; the staging and production build-out; DEPLOYMENT.md) is the internal skill vid-staging-setup's. Never runs implicitly, except a staging deploy at a stage close, or at 'continue' while staging is being set up, under the owner's standing authorization. Use when the owner says "vid deploy", "deploy to staging", "deploy to production", "deploy this", "go live", or "ship it". In the GitHub modes ViD deploys nothing: `/vid:vid-deploy staging` posts the staging okay for DevAgent's deploy when one is due, and `/vid:vid-deploy production "<words>"` is the owner's production yes. A third command takes a site down (FB-2 A4), each at the owner's own words alone: `/vid:vid-deploy down staging "<words>"` the test site, and `/vid:vid-deploy down production "<words>"` the practice live copy on this machine (in the GitHub modes, a take-down okay for the dev side); a real live product on a host is never taken down by it.
---

# /vid deploy

The shipping verb — the only verb that touches anything real. DEPLOY is not
TEST (the ledger: `sh checks/test.sh`, Docker-only, deterministic) and not
GRADE (adversarial fresh-context review). Deploy is the inverse of grade:
grade is always safe to run, so it may run anytime, unattended; deploy never runs on its own, with one exception: once the owner has
said that ViD may deploy to staging on its own (the standing staging
authorization, withdrawn by a word), develop sets staging up and
deploys each closed stage to it at its close, and retries the setup
when the owner says "continue". Nothing else may invoke it. Production
always needs the owner's word, and the owner's yes at gate 3.

**In the GitHub modes (0.26.10.28.8; GM-4 K5).** First of all, read `.vid/RUN-STATE.md`: when it says `mode: tickets`, read **In the GitHub modes**, the last section, first: it replaces the rest of this file. There ViD deploys nothing: DevAgent deploys, on the staging okay and the production okay ViD posts when a stage is ready; `/vid:vid-deploy staging` posts a staging okay that is due now, and `/vid:vid-deploy production "<your words>"` is your production yes. In local auto, this verb is as below.

**Stage events (v0.9.5 3.11, R11; RECORDS.md).** In the project, record `sh checks/event.sh "stage name=deploy state=start session=$CLAUDE_CODE_SESSION_ID records=28"` when this verb starts and `sh checks/event.sh "stage name=deploy state=end session=$CLAUDE_CODE_SESSION_ID"` when it hands back. Every event this skill names is written the same way, `sh checks/event.sh '<event>'`, which appends it to `.vid/metrics-events` with its time.

**Version skew (v0.26.10.7 R17; v0.26.10.8 R13).** Read `checks/records-version` first.
If it is absent or below 28, the project's checks/ predates this plugin:
tell the owner it needs the refresh and stop before either deploy. The
refresh (BL-B6, B-22) is `sh "${CLAUDE_PLUGIN_ROOT}/checks/refresh.sh"`,
the plugin's copy, from the project's top level: it lists the project's
local edits under `checks/` that its copy overwrites and, when it lists
any, waits for the owner's yes to them (exit 3; on that yes run it again
with `--yes`); it commits checks/ alone, its subject `Refresh checks/ to
VID <version>`. The refresh is the owner's choice. Then, the floor met,
run `sh "${CLAUDE_PLUGIN_ROOT}/checks/refresh.sh" --check`: when it does
not print `refresh: current`, tell the owner in plain words that the
project's checks/ is older than the installed plugin, and offer the
refresh; on their yes run it, and on their no go on.
With a line `newer checks/ from <v>` say this instead: a newer ViD brought
the project's checks up to date, a new conversation has it, and a yes here
is only for going back to the older one on purpose (then `--yes`); on their
no go on.

**ViD's own version.** At the start, `sh "${CLAUDE_PLUGIN_ROOT}/checks/update.sh" look`: say each `update:` line it prints in one plain line, and for `update: ask`, a hotfix or a held version invoke the `vid-update` skill; then go on.

**The progress record (v0.9.5 3.10).** A gate that pays a deploy-owed row
changes row states outside any slice, so the verb's report — whenever it
hands back, whatever gate it reached — appends a `## deploy <UTC>` section
to `.vid/SLICE-REPORTS.md`. A staging deploy's section opens with one line,
"staging runs <commit>, <k> commits past the last full pass <sha>" (the
staging check's candidate, `ahead=` and base; v0.26.10.7 R7); then the
computed block and the closure, `printf '\n## deploy %s\n\n' "$(date -u
+%Y-%m-%dT%H:%M:%SZ)" >> .vid/SLICE-REPORTS.md; sh checks/metrics.sh >>
.vid/SLICE-REPORTS.md; sh checks/metrics.sh closure >>
.vid/SLICE-REPORTS.md`. The newest section is what a viewer reads as
current (RECORDS.md).

## The claim first — "development complete" is computed (v0.9.3 3.14, R19)

Open every run of this verb by stating ONE claim, computed, never
asserted: run `sh checks/metrics.sh completion` and say **"development
complete"** when its line reads `complete, N rows at deploy, M later`, or
**"not complete"** otherwise — with the closure's lines (contract
ambiguity, invalid test evidence, unfinished implementation; the
deploy-owed rows named; the `later` count). Deploy PREPARATION —
interviewing, provisioning, wiring environments — may proceed either way
and asserts nothing more; what each target requires is its check (the
preconditions below), and gate 3 cannot open while a gate-1 or gate-2 row
is unpaid. The later-stage
claims (staging verified, ready for cutover, deployed pending
observation, deployment complete) wait for a release record bound to the
candidate, which a later release defines with the first real deploy's
evidence; the deploy log below is written after cutover and cannot carry
them.

With `STAGES.md` and the project not complete, the claim is the stage's,
read from its recorded close — "stage N complete" or "no stage closed
yet" (Stages, below; v0.26.10.5 R12) — or "stage N closed and held" while
the owner holds the next stage (v0.26.10.7 R13).

## Two targets (v0.26.10.7 R1)

- **`/vid deploy staging`** ("deploy to staging") is fast and repeatable:
  the rows and probes changed since the last full pass, on a scoped run of
  the exact commit, then gate 2. It closes no stage and asks no
  confirmation beyond the owner's word to deploy. It may run as often as
  the owner asks.
- **`/vid deploy production`** ("deploy to production") takes the commit
  staging runs, and only that commit: the full run, coverage, the re-grade
  of every row changed since the last full pass, gate 1 (except the first
  production deploy) and gate 3, the owner's yes. A production deploy that
  passes becomes the new last full pass.
- **A bare `/vid deploy`** means staging. Its report ends with one line:
  say "deploy to production" when staging looks good.
- **Taking a site down** (FB-2 A4) is neither target: `/vid deploy down
  staging "<words>"` takes the test site down, below, and nothing else. It
  is never run but at the owner's explicit word, their own words given in
  the command; nothing else ever takes a site down.
- **Deploy to production** is started only by the owner's word. **Deploy
  to staging** is too, except at a stage close, or at "continue" while
  staging is being set up, under the standing staging authorization
  (R6). No schedule or other automation starts
  either.

**The candidate (R2).** `sh checks/stages.sh deploy --target
staging|production --platform none|present` prints it, with the claim, the
deploy debt and the first-deploy reading; every check below runs at it.
Staging's is HEAD with a clean worktree — without `STAGES.md`, once the
project is complete, or while the owner holds the next stage — else stage
N's newest candidate, `vid/stage-N` or its newest `vid/stage-N.k`.
Production's is the commit of the newest gate-2 pass, which must still be
staging's: equal to the tag, or, for HEAD, a commit whose tree differs from
HEAD's only in the deploy's own records (`.vid/`, `DEPLOYMENT.md`,
`tests/probes/captured/`). Any other change since — a contract test
re-based on a capture, a law commit stamping a seam `probed(…)` — means
staging is deployed once more first: a small scoped deploy that probes no
seam already probed, so it commits nothing of its own. A tag is read from
its record, never recomputed. **The last full pass (R3)** is printed by
`sh checks/metrics.sh deploy-check` as `base: <sha> (<record>)`: the
newest of a production record, a staging record with `tests=full`, and a
stage close, at or behind the candidate. **The change set (R4):** `sh
checks/metrics.sh change-set --base <sha>`.

**Deploy to staging (R7), in order:**
1. the claim, as above;
2. `sh checks/stages.sh deploy --target staging` (`--by develop` when
   develop runs it, below);
2a. **while no staging deploy has passed gate 2** (no `deploy-gate gate=2
   … result=pass` in the events): set the test site up with
   `vid-staging-setup` — its Part 1 first when ARCHITECTURE.md holds no
   `vid-hosting` block (under `--by develop` that is a stop naming what's
   missing), then its Part 2, the build-out. It hands back `built` or
   `stopped: <what>`; stopped ends this deploy there, recorded as failed
   with that reason (v0.26.10.8 R4);
3. the staging check: `sh checks/metrics.sh deploy-check --target
   staging`. When it says no staging receipt is current, request one —
   `sh checks/test.sh request --type staging --role orchestrator
   --rows-file <the change set> --why "<one line>" -- <selection>
   [--deployed-selection <selection>]`, the selections yours, in the
   runner's syntax, for the change set's rows and probes — wait for it,
   and check again. Work every `unmet` line; a row owed to a deploy gate
   is listed as that gate's checklist (`owed <row> gate <n>`), never
   required. With no last full pass, the full run and coverage apply
   instead (`--type full`). Ready: `--record`;
4. gate 2 on the candidate, as below: the build from the candidate's tree
   (`git archive <commit>`, never the working tree), the env-diff
   conformance, one real action per live provider seam, the seams paid
   there;
5. in a staged project, `sh checks/event.sh 'stage-deploy n=N staging=yes
   production=no'` (with `by=develop` when develop runs it; a failure
   writes `staging=failed … why="<one line>"`, below);
6. the report's `## deploy` section, opening "staging runs <commit>, <k>
   commits past the last full pass <sha>". On stage 0's deploy it also
   says the skeleton journey was walked on staging (R5).

**Stage 0 (v0.26.10.8 R5)** — the technical stage, the walking skeleton —
goes to staging and never to production: `stages.sh deploy --target
production` refuses with one line while the newest closed stage is 0. Its
staging deploys record `stage-deploy n=0 staging=yes production=no`, and on
them gate 2's smoke also walks the skeleton journey once on staging.

**Develop's own staging deploy (v0.26.10.8 R6, R8).** Under the owner's
standing staging authorization (`sh checks/stages.sh staging-auth on|off
--words "<the owner's words>"`; the newest stands; any verb records the
owner's "stop deploying to staging on your own" as `off`), vid-develop
runs this staging deploy itself at a ready stage close, and at "continue"
while the setup hold is on (vid-develop, "Staging at each close"). Nothing
else does: not a fix, a schedule, a re-cut or production.
- It runs with `--by develop`: `sh checks/stages.sh deploy --target staging
  --by develop` and `sh checks/metrics.sh deploy-check --target staging
  --by develop [--record]`. The script accepts it only with the
  authorization on, target staging, and the candidate the newest close's
  tag (or HEAD while the setup hold is on); the "develop paused" refusal
  does not apply, since develop is the caller, at a step boundary.
- **It never asks or waits.** During the setup it stops for what only the
  owner can do (vid-staging-setup's stop). After the setup, whatever would
  need the owner ends this deploy, recorded as failed with its reason — a
  log-in expired or missing (the reason names the log-in command), a new
  outside account, secret or variable value, any confirmation, an
  undeclared staging difference, a failing smoke or gate 2 — and develop
  carries on.
- **Recorded:** gate 2's records as below, then `sh checks/event.sh
  'stage-deploy n=N staging=yes|failed production=no by=develop
  [why="<one line>"]'`, and the `## deploy` section. It hands back to
  develop, pass or fail, with one line saying which and why.

No gate 1, no gate 3, no owner confirmation, no stage close.

**Deploy to production (R9), in order:**
1. the claim, as above;
2. `sh checks/stages.sh deploy --target production`: the candidate and
   the forward-only check (R11);
3. the production check: `sh checks/metrics.sh deploy-check --target
   production`. The full run is requested when missing (`sh checks/test.sh
   request --type full --role orchestrator`, with `--stage N` in a staged
   project); each `regrade <ROW-id>` row is graded by `vid-verify`'s
   row-verdict contract, as `vid-fix`'s re-grade does, `slice=deploy-<date>`;
   `owed <row> gate <n>` lines are the gates' checklist, not unmet;
4. a red row or a BREACHED verdict ends this deploy: it becomes a
   correction for `/vid fix`, then staging again, then production again;
5. `sh checks/metrics.sh deploy-check --target production --record`
   (in a project held at stage N it also tags `vid/stage-N.k`);
6. gate 1 on the candidate, except a first production deploy (v0.26.10.5
   R15, under Stages);
7. gate 3: the owner's one-touch confirmation, as always, recorded; then
   `deploy-gate.sh 3 start`, which refuses while a step before it is not
   recorded or a row owed to gate 1 or 2 is unpaid;
8. cutover, smoke, tag, deploy log row; in a staged project, `sh
   checks/event.sh 'stage-deploy n=N staging=yes production=yes'`.

A "no" at gate 3 leaves production unchanged; the record stays the last
full pass.

**Deploy never changes product behaviour itself (R15).** A product
correction found during a deploy is a `/vid fix`; in the loop it costs one
staging deploy, which is cheap. Platform-shaped work stays gate 2's:
configuration, domains, mail, provider seams and their captures, contract
tests re-based by a test-author pass, migrations. A correction already
made inside a deploy is recorded by `/vid fix`, named by the owner with its
commit (vid-fix, "Recording a correction already made").

**An agent spawned during a deploy (R6, F-58).** A test author re-basing
contract tests, or a fixer, runs `sh checks/plan.sh home --brief <its
brief file>` as its first act, as its brief's header names, so its test
runs publish at the project and its hand-back is read here.
Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.

## Stages — what deploy ships (v0.26.10.5 R11–R15)

When `STAGES.md` exists and the project isn't complete (RUN-STATE's `run:
complete`), deploy ships a **stage**. Start every run with `sh
checks/stages.sh deploy --target staging|production --platform
none|present` (ask the platform's authenticated CLI first whether a
production deployment exists; without the flag the first-deploy line says
`unknown`). Without `STAGES.md`, or once the project is complete, the
claim is today's and the candidate is HEAD's; of what follows, only R15's
first-deploy reading and the forward-only check (v0.26.10.7 R11) apply.
With a technical stage 0 (`STAGE-0 | <name> | technical`), "stages 1 to N"
below reads "stages 0 to N" (v0.26.10.8 R2).

- **Develop paused (R11).** While a develop run is active or waiting the
  script refuses with one line, for both targets: say "pause" to the build,
  deploy, then say "continue". The build pauses for the deploy itself, not
  while the owner thinks; you never pause it on your own. Without
  `STAGES.md` production is refused too while develop runs (its full run
  binds HEAD); staging is not (it pins its commit).
- **A held stage (v0.26.10.7 R13).** While the owner holds the next stage,
  the claim reads "stage N closed and held" and staging's candidate is
  HEAD: corrections to stage N reach staging on their own. A production
  deploy then tags `vid/stage-N.k`; `vid/stage-N` never moves.
- **The claim (R12)** is read from the record, never recomputed: "stage N
  complete" from the newest `stage-closed n=N … ready` event, or "no stage
  closed yet" — preparation may proceed, the gates don't open. Its entry
  checks are that record's: the full run, coverage and completion scoped
  to stages 1 to N.
- **The candidate** is that close's commit, tagged `vid/stage-N` (or its
  newest supersession `vid/stage-N.k`). Build and ship the tag's tree —
  `git archive <the tag>` (`--tree <dir>` extracts it) — never the working
  tree: the half-built next stage never reaches staging or production. Operational records (DEPLOYMENT.md, the
  deploy log, paid stamps, probed seams, re-based contract tests) are read
  from and committed to the current branch as today, so every later stage
  tag holds them.
- **Corrections since the tag (R10):** the script's `since:` lines — tell
  the owner how many commits landed since the tag and that the live
  candidate lacks them; they ship with the next stage's close.
- **Production only moves forward (v0.26.10.7 R11; it replaces R14).**
  For every project, the deploy log's newest production commit must be
  the candidate or an ancestor of it; the script refuses any other, so a
  candidate on a side line never lacks a fix already live. A late "yes" to
  an older stage means going live with the newest ready stage.
- **The deploy debt of stages 1 to N:** the script's `owed:` lines. Gate 3
  cannot open with one owed to gate 1 or 2 unpaid (scoped to stages 1 to
  N); rows of later stages are not this deploy's.
- **Staging and production are separate runs (v0.26.10.7).** A deploy to
  staging runs gate 2 on the candidate and records `sh checks/event.sh
  'stage-deploy n=N staging=yes production=no'`; staging then holds the
  latest deployed stage, which may be ahead of production. A deploy to
  production runs gates 1 and 3 on the commit staging runs and records
  `stage-deploy n=N staging=yes production=yes`; a "no" at gate 3 leaves
  production unchanged.
- **The first production deploy (R15)** is the script's `first-deploy:
  yes`: the deploy log holds no production row, no `deploy-gate gate=3`
  start was ever recorded, and the platform shows no production
  deployment. Only then may gate 1 be skipped. An interrupted cutover (a
  gate-3 start with no log row) is reconciled first — what production now
  runs, recorded in the deploy log — and then gate 1 applies. A project
  whose staging deploys all said "no" still gets its first production
  deploy this way; from the second production row on, gate 1's rehearsal
  on a restored production backup is required.

## Preconditions — production ships only done states; staging may run ahead

- **Production:** `sh checks/metrics.sh deploy-check --target
  production` ready on the exact commit going live, a commit already on
  staging. That means: the full run green (in a staged project, stages
  1 to N); `coverage.sh --strict` clean (open VID-QUESTION markers
  block; the `deploy-owed` rows it lists are this deploy's checklist);
  and every row changed since the last full pass re-graded.
- **Staging:** `sh checks/metrics.sh deploy-check --target staging`
  ready on the exact commit: the rows and probes changed since the last
  full pass pass on a scoped run of it. With no last full pass,
  production's full run and coverage apply. Staging may run ahead of the
  last full pass; the record says how far.
- Before the first-ever go-live, a `/vid grade` is recommended, not gated:
  say so once, offer to run it, respect the owner's answer.

## The credential boundary (hard law)

The OWNER authenticates; the AGENT operates. The owner runs the platform CLI
login (browser-based), creates provider accounts, and enters secret VALUES
in the platform dashboard. You work through the already-authenticated CLI:
provision services, create env-var NAMES, document where each value lives.
The set of secret values you ever saw must be empty — by design, not by
promise. You never create accounts, never enter a credential or secret value
anywhere, never accept terms of service on the owner's behalf. CLI not
authenticated is a genuine block: hand the owner the exact login command and
wait. Under the hosting block's `infrastructure: provided` you provision
nothing and create no variable: each deploy is the project's own release,
as DEPLOYMENT.md records it (vid-staging-setup Part 2).

## Three failure classes, three gates

Each gate catches what the previous one structurally cannot. Narrate
position at each gate. Gate 2 is staging's; gates 1 and 3 are
production's (v0.26.10.7). Gates 1 and 2 run fully autonomously; gate 3
never does.

**Gate 1 — REHEARSAL (local Docker).** Restore the latest production backup
into the no-egress Docker test sandbox (destroyed afterward) → run the
migrations → boot the app → verify Tier-0 invariants: every pre-existing row
of every append-only table survives verbatim → walk the golden path on the
migrated, real-shaped data. Catches data and migration failures. Side effect
by design: every release proves the backups actually restore. (First deploy:
no production exists yet, so no gate 1 — first means `sh checks/stages.sh
deploy --target production --platform none` says `first-deploy: yes`, v0.26.10.5 R15.) Record the gate (v0.9.6.2 3.5,
R5): `sh checks/deploy-gate.sh 1 start --candidate <commit> --env <name>`
as it opens and `sh checks/deploy-gate.sh 1 end --result pass|fail` as it
closes; on a first deploy, `sh checks/deploy-gate.sh 1 skipped --reason
first-deploy`.

**Gate 2 — STAGING (same platform, real providers).** Deploy the
candidate to staging and run one real action through each live provider seam:
one real OAuth login, one real email to the owner's address, one real file
upload. Catches provider and environment failures — the class the ledger can
NEVER see, because local fakes are the point of the ledger — plus
platform/build failures. That is staging's only reason to exist. Staging
runs on a synthetic seed by default; restoring a prod backup into staging is
owner-opt-in, for scary migrations. **A seam paid here is paid in full
(v0.9.2 3.10, R15)** — a seam ratified `probe: unreachable-risk(credentials
not-yet)` reaches this gate with a client written against the provider's
documented contract and contract tests over hand-authored fixtures; the
gate performs the smallest real calls the seam needs, captures their
answers under `tests/probes/captured/` (each capture's `Provenance:`
naming the seam and the date), has the contract tests RE-BASED on the
captures by a test-author pass
(`${CLAUDE_PLUGIN_ROOT}/skills/vid-test-inventory/passes/test-author.md`
— never by the deploy session, which commits the returned files
unchanged with their `Tests-by:` trailer), and then flips the seam row to
`probed(<date>)` as its own law commit. A member seam, `probe:
unreachable-risk(contract …)`, is paid the same way, its real calls going
to a deployed copy of that member, each an example's input, each answer
compared as the example writes it, free parts aside (for a seam that
sends, one message example delivered to the member's copy, which takes
it); its stand-in is **not** re-based on the captures, since it stays the
contract's examples; then `probed(<date>)` as above. Where the member's
copy cannot be reached, the seam stays unpaid, as any seam whose service
cannot be. One real action through the
provider is the smoke; it is not the probe, and it does not pay the row.
Record the gate the same way: `sh checks/deploy-gate.sh 2 start
--candidate <commit> --env <name>`, then `sh checks/deploy-gate.sh 2 end
--result pass|fail`.

**Gate 3 — PROD CUTOVER (the owner's, always).** One-touch confirmation on
EVERY deploy, even with gates 1 and 2 green: "cutover <c>: deploy vN to
prod? migration: yes/no; providers changing: <list or none>", `<c>` the
candidate's 12-character commit. Deploys happen from the owner's hands —
made literal. Record every owner confirmation this verb asks, this one and
the migration questions alike: `sh checks/deploy-gate.sh confirm ask --what
"<the question>"` when you ask and `sh checks/deploy-gate.sh confirm answer
--what "<the question>" --result yes|no` when the owner answers. The cutover
answer is recorded before the gate opens: then `sh checks/deploy-gate.sh 3
start --candidate <commit> --env <name>`, and after the cutover `sh
checks/deploy-gate.sh 3 end --result pass|fail [--rollback-target <ref>]`.
`3 start` refuses (exit 1, one line naming the first missing fact, nothing
written) unless the newest gate-2 pass is the candidate, a ready production
`deploy-check` names it, gate 1 passed on it after that (or was skipped for
a first deploy), the owner's cutover yes for it follows gate 1 and any
earlier gate-3 start, and `sh checks/stages.sh debt --target production`
shows no row owed to gate 1 or 2 unpaid. A refusal ends this deploy: the
owner's yes never stands in for a missing record. Gates 1 and 2, `end`,
`confirm` and `rollback` only record, so a rollback is never blocked.

**The deploy-owed rows.** Gates 1–3 read the inventory rows born `owed:
paid by /vid deploy gate N — <what the rung observes>` as their checklist
and pay each by the rung's evidence: a row paid by a rung is stamped
`| paid-at: gate-N <date> <deploy log row>` in a law commit; gate 3 cannot
open with an unpaid gate-1 or gate-2 row. Infrastructure-only obligations
(managed backups and point-in-time recovery, storage versioning, DNS, TLS,
monitoring) are done here and recorded in DEPLOYMENT.md; an owner
attestation (a provider's certification) is a DEPLOYMENT.md line, never a
row (v0.9.1 3.6).

**The sign-offs.** A row whose evidence is a named person's signature
outside the tests reads `owed: sign-off — <who> · <record> · <gate>`
(templates/INVENTORY.md); it is paid by ` · signed <date>` in the same
field (/vid fix, "a sign-off received"). Before a gate runs, read `sh
checks/inventory.sh --report` and, when any `OWED` line names a sign-off
at that gate (`/vid deploy gate <N>`), or at a stage this deploy ships
(`stage <N>`), tell the owner the gate's unpaid sign-offs, a line each —
who signs, which record — and stop: the gate does not open on a signature
not yet given, and the owner's yes never stands in for one.

## Taking the test site down (FB-2 A4)

`/vid deploy down staging "<words>"`, at the owner's word alone, their own
words given in the command; with none, or blank ones, refuse it and do
nothing: the take-down is asked only with the owner's own words. Stop the staging
service through the platform's logged-in tool, as the deploy operates it,
and delete no data: the hosted staging's data store stays, as do every
record and report (`.vid/`, DEPLOYMENT.md). Confirm with one bounded
request to the recorded staging address that the product no longer
answers; while it still answers, say so and record nothing. Then record
`sh checks/event.sh 'deploy-down target=staging at=<commit> words="<their words>"'`,
the commit staging ran and the owner's words (a double quote in them made a single one), and tell the owner in one line that the test site is down.
The next `/vid deploy staging` brings it back. Production's own gates are
unchanged: they read gate 2's pass, which stays true of the commit that
passed it. `/vid deploy down production` is refused in develop: a real
live product on a host is switched off by the owner, on its platform,
never by this verb.

## Staging anti-rot

Staging runs the same config-as-code as prod and holds the latest
deployed stage (v0.26.10.5), which may be ahead of production. Every
permitted staging/prod difference is enumerated in the ```vid-env-diff block
in DEPLOYMENT.md; anything not listed must be identical. An undeclared
difference found during a staging deploy STOPS the deploy. The diff is the
artifact.

## Provider cutover — per provider, gradual

Each real-service adapter is `fake` → `live-restricted` → `live`, tracked in
DEPLOYMENT.md's provider state table. New providers start `live-restricted`
(all outbound email redirected to the owner's inbox for the first week;
OAuth against the staging redirect URI first). Flipping a state is an
explicit act, recorded in the deploy log. This is the go-live sticky note,
operationalized.

## Migrations

The migration strategy is the migration code plus its DECISIONS entry —
never a plan document. Its only validation is gate 1 passing; the universal
Fail-if is stated once in DEPLOYMENT.md. Two product questions, always
asked: destructive data changes ("this drops X — confirm"), and downtime
tolerance — asked ONCE per project, logged as a D-entry (default: brief
maintenance-window migrations); since v0.26.10.8 it is asked at init, with
where the product runs (`vid-staging-setup` Part 1).

## First deploy (greenfield) — a mini-init

Creates DEPLOYMENT.md, the sixth artifact — init never does. It splits
along the two targets (v0.26.10.7 R1). **Deploy to staging** sets the test
site up first: the questions (where it runs, how ViD gets access, the
providers, the downtime tolerance) were asked at init and recorded in
ARCHITECTURE.md's `vid-hosting` block, and the platform checked against
BASELINE there (`vid-staging-setup` Part 1); the build-out — the log-in,
both environments, the database and seed, every outside service's
variables and state row, the sending domain, DEPLOYMENT.md — is its Part 2
(v0.26.10.8 R4). Then gate 2: the candidate deployed and the provider smoke
on staging. Its staging check has no last full pass, so it needs the full
run and coverage, and records `tests=full`. **Deploy to production** runs
the production check, then the first cutover:

- Gate 3: first prod cutover with owner confirmation → tag the commit
  (v0.N) → append the deploy log row → post-cutover smoke → show the owner
  how to tail the logs.

## Every deploy after

- **Staging:** the claim → the candidate → the staging check (its scoped
  run, `--record`) → gate 2: the staging deploy of the candidate's tree +
  provider smoke + env-diff conformance → the report's `## deploy`
  section.
- **Production:** the claim → the candidate (staging's commit) → the
  production check (the full run, coverage, the re-grade; `--record`) →
  gate 1 rehearsal → gate 3 one-touch confirmation → back up prod and
  record the snapshot ref → migrate within the logged downtime tolerance
  → deploy → smoke → tag + deploy log row.

Rollback is chosen from the failure and the migration's DECISIONS entry,
never restore-by-default (v0.9.3 3.14; DEPLOYMENT.md "Rollback"):
**application rollback keeping a compatible database** — redeploy the
previous build ref when the schema it expects still stands; **forward
repair** — fix forward through gates 1 and 2 when the migration cannot be
reversed without losing writes; **restoration from the snapshot** — only
when the data itself is damaged, stating the recovery point and the writes
at risk (every write since the snapshot is lost) to the owner before it is
done. First deploy: no backup exists; the empty-database path and the
worker subscriptions are the first staging run's evidence, the topology
census covering the subscriptions before then. Record a rollback as you
start it: `sh checks/deploy-gate.sh rollback --gate <1|2|3> --why "<one
line>"`.

"Blocked" is reserved for the genuinely impossible — CLI unauthenticated,
platform down, no network. Everything else is yours to sort out; log the
surprising choices to DECISIONS.md.

## In the GitHub modes (GM-4 K5)

When `.vid/RUN-STATE.md` says `mode: tickets`, this section replaces the rest of this file: the code is the dev side's, and ViD
deploys nothing. DevAgent deploys, on ViD's okay on a ticket, and ViD reads its reports. This section holds the order of the okays
and how each line is said, nothing more: when an okay is due, what it says, how a report is read and every refusal are
`checks/close.sh`'s, and the owner's answers `checks/queue.sh`'s (each header says them).

**The sign-offs, here too.** The scripts wait for them: say the gate's unpaid sign-offs they name, a line each, and stop; each is an item of the owner's list, answered `signed`.

### The owner's commands

- `/vid:vid-deploy staging [<stage>]`: `sh checks/close.sh deploy staging [<N>]` (GM-4 K5), the staging okay's one entry in both modes. It posts the
  okay for DevAgent's deploy of the candidate whose okay is due (its C3 passed, staging holding no other candidate), and otherwise
  posts and writes nothing and says what is missing, `refused staging: stage <N>: <why>` (or `refused staging: no stage has a
  candidate yet`). Its due line is `asked <n> okay stage-<N>`.
- `/vid:vid-deploy production "<words>"`: the owner's production yes, and nothing else gives it. It answers the open
  `production-yes-asked` `Q<n>` line in the owner's words, `sh checks/close.sh deploy production "<their words>"` (it syncs the
  owner's queue and answers that line, printing `yes production <N> <c>: …`); a refusal starts `refused production: …` (no words,
  no stage closed, a newer candidate, the okay posted already, no yes asked yet, the yes given already), and nothing is recorded. The production okay is then posted by the next round (in GitHub manual, the next call's
  `round.sh asks`).
- `/vid:vid-deploy down staging "<words>"` and `/vid:vid-deploy down production "<words>"` (FB-2 A4): `sh checks/close.sh deploy down
  staging "<their words>"`, or `deploy down production "<their words>"`, the take-down's one entry in both modes, at the owner's own
  words alone: the take-down okay keeps them in its ask and its events, never in the body the dev side reads. It posts a take-down okay,
  labelled deploy, for the dev side to take down the test site, or the live copy where it is a copy on this machine, keeping
  every data store, backup and report; its line is `asked <n> down <target>`. A refusal starts `refused down <target>: …`
  and posts nothing: no words, or blank ones; nothing is up; staging is taken (a candidate's okay, staging run or walk not done,
  or a take-down in hand), so an unfinished stage never loses its site; a production okay in hand; or a live copy
  that is not on this machine, which only the owner switches off, on its platform. While a take-down waits for its report it
  holds its target: no staging or production okay is posted. The next staging okay, which needs a newer candidate, brings a
  test site back. After the live copy is taken down the dev side takes no production deploy until it is recovered.

1. **The lock.** Inside /vid run's own conversation (this session holds the run's lock), and inside /vid next (the call's start
   holds it), run the entry alone: the lock stays held. Anywhere else, the vid-connect skill's start first,
   `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start`, and its end after, `sh checks/connect.sh end`, however the entry ends (GM-4 S0). While another
   session holds the lock, the start says so, and nothing is posted.
2. **The entry.** Say each line it prints, as below.

### The okays' and the deploys' lines, in both modes

In GitHub auto the entries are also `close.sh okay`, `ask --cs` and the rehearsal and production okays through /vid run's round
(`round.sh step` and `next`), unchanged; in GitHub manual through /vid next's step 2 (`round.sh step` reads the reports,
`round.sh asks` posts the okays and asks). /vid run loads this skill at its start and says these lines as it says them.

| Line | What you do |
|---|---|
| `okay staging <N>`, `asked <n> okay stage-<N>` (v0.26.10.26.2) | Nothing by hand: once a candidate's C3 has passed, and staging holds no other candidate, the round posts the okay for D1, DevAgent's deploy of that commit to staging. ViD deploys nothing |
| `d1 <N> passed`, `staged <N>`, `d1-failed <N> <step>`, `d1-refused <N> <k>`, `close-again staging-<N> d1`, `d1-again <N>`, `d1-item <N> …` | Say a passed D1 to the owner, once, in one line with the test site's address: the `test site:` line of `sh checks/queue.sh addresses <N>`, as it is (v0.26.10.28.8, R7), and each duty the `not-needed d1 <N>: <duty> — <words>` line names, with its words (0.26.11.1.1, R3). The test site is up until the walk ends, or for good when its deploy says it stays up. The round asks again a failed step DevAgent says needs no product change, and posts a refused report back; the second failure at the same step, a second refused report, or a D1 lost twice is a `Q<n>` line, answered `again`. A report refused for a line missing (the okay names the dev side's duties; 0.26.11.1.1, R3) is posted back the same way, the line named; one whose duty or real check is said not done is a `Q<n>` line at once, with no report asked again first, and a duty's is also answered `known "<words>"`, the owner's alone: the duty a known limit of the project, recorded with who and when, and its `not done` read from then on. Never answer `known` yourself, `--by RM` or as a delegate. Each of these is also said on the okay itself, by the round: a reading that leaves it open never leaves the dev side with nothing to read. Post nothing on it by hand |
| `d1-tooling <N> <step> #<m>`, `rh-tooling <N> <step> #<m>`, `d2-tooling <N> <step> #<m>`, `dn-tooling <N> down #<m>` | The dev side's own tooling stopped a deploy, by its report. Say it to the owner once: what stopped, and that task #<m> is out for it. Nothing by hand. A staging or rehearsal okay is closed and its candidate withdrawn; no candidate is named and no okay posted until the task merges, then a new candidate, its full run and its okay follow. A production deploy's recovery comes first, as ever, and its okay stays until that is read; production moves again only on the owner's yes at the new candidate. A take-down stays failed, no candidate touched: once the task merges, the owner's list says it can be asked for again in their words. `held` in place of #<m>: in GitHub auto the task waits until DevAgent is shown to read messages, and goes out by itself; in GitHub manual it waits on the owner's words, `/vid next task <key> "<words>"`, and their list says so |
| `door d1-failed <N> #<i> at <step>` | The deploy needs a product change. Through the door (the vid-fix skill's ticket-mode branch), SP drafts one staging-owed row whose fail-if is that failure, placed in a step of stage N, `sh checks/land.sh draft --review <the review's file> --why "D1 #<i> failed: <step>"`, and asks it once. On the yes it lands, its ticket runs, and a new candidate follows; on a no the round makes it a `Q<n>` line, whose `again` okays the same commit again |
| `door differs <N> #<i>: <what> (production: <value>); …` | Through the door: SP drafts one production-owed row a difference, "production has <what> as <value>", placed in a step of the next stage (or classed to it when there is none), all in one draft, `sh checks/land.sh draft --review <the review's file> --why "D1 #<i> differs: <the whats>"`, asked once. It blocks nothing at staging |
| `cs <N>`, `asked <n> cs stage-<N>`, `paid <row>`, `stage-cs <N> passed` | Nothing by hand: once D1 passed, the round asks CS, the staging run of the golden path and the seam and staging-owed rows, against D1's address and sign-ins. A seam or staging-owed row it passes is paid, a seam row only when the passed D1 marked it `real` (0.26.11.1.1, R4); its red rows are a C3's: failing, one fix line, a `Q<n>` line when red again |
| `stand-in <N> <row> — <why, or not answered>`, `staging-again <N>` (0.26.11.1.1, R4) | A `Q<n>` line: CS passed an outside-service row the passed D1 did not mark real, so it is not paid. Tell the owner the row and the dev side's words. Their answer is theirs alone, never `--by RM` or a delegate's: `limit "<words>"` pays it against the stand-in as a known limit; `again` asks D1 and CS afresh at the same candidate once the real service is on (the round prints `staging-again <N>` and moves the old ones aside; the walk and its findings stay) |
| `hold <N> Q<m>` (v0.26.10.26.7), `setup hold: …` (the status) | GitHub auto (in GitHub manual no hold is written, below). The setup hold is the owner's question `Q<m>`. Tell the owner once, in these words: "Stage <N+1> waits until staging has passed once. Say continue to build on.", and go on. When there is no stage <N+1> (v0.26.10.28.8, R9: no STAGES.md, or <N> its last stage; the `Q<m>` line then gates nothing), say instead: "Staging has not passed once yet. Stage <N> is the last stage, so nothing waits on it." While `Q<m>` is open, an owner message that is "continue", or begins with it, is its answer: `sh checks/queue.sh answer Q<m> continue "<their words>"`. A recorded pause comes first: while `run:` says `stopped owner asked to pause`, their continue is `control continue`, which ends the pause, and the hold's line stays open |
| The owner's "use production data on staging", or "made-up data on staging" (0.26.11.1.1, R6), wherever they say it | `sh checks/queue.sh control seed production\|synthetic "<their words>"`, on the owner's own words alone, never for them: each later staging okay says that seed until they say otherwise. Before any production deploy has passed, production is refused with "there is no production data yet": tell them so |
| `okay rehearsal <N>`, `cr <N>`, `okay production <N>`, `cp <N>` (v0.26.10.27.1) | Nothing by hand: after a stage's close the round posts the rehearsal okay, asks CR against the rehearsal copy, and, once the owner's yes is recorded, posts the production okay and asks CP. ViD deploys nothing |
| `production-yes-asked <N> <c>` | A `Q<n>` line for the owner: the rehearsal's changes, each piece of data dropped or rewritten named, and the records kept, table by table, or none (0.26.11.1.1, R5). **The production yes is the owner's alone: never answer it, never `--by RM`.** Their `no` keeps it open. Before the first go-live the line also offers a grade of the whole product (v0.26.10.27.4): the owner's `grade` is `sh checks/queue.sh answer Q<n> grade "<their words>"`, which asks it; every production yes waits until that grade is read and its findings ruled, or withdrawn. Their `yes` without it is their choice |
| `logs <N>: …` | Tell the owner once where production's logs are read, and go on |
| `production-duty <N> <duty>: <words, or not answered>`, `not-needed d2 <N>: …` (0.26.11.1.1, R3) | A passed production deploy is never sent back for its duties. Each duty it left missing or not done is a `Q<n>` line, `production duty <duty>: …`, the owner's alone: their `known "<words>"` settles it, as does a later production report saying it done; never answer it yourself. Keep the `not-needed d2` line for the `in production` line |
| `asked <n> down <target>` (FB-2 A4) | Nothing by hand: the take-down okay is posted for the dev side, which reports it. Say it to the owner in one line |
| `down <target> <N>`, `down-failed <target>: <why>`, `dn-refused <target> <k>`, `close-again down-<target> dn` (FB-2 A4) | Say a `down` line to the owner once, with the `test site:` line of `sh checks/queue.sh addresses <N>` (or that the live copy is down), as it is; a `down-failed` line once, with its words: the site is still up. A refused report is posted back, and a quiet one asked again once, by the round |
| `down-lost <target>` (FB-2 A4) | Say it to the owner once: the take-down was asked again (after no report, or after a refused one posted back) and never reported after it, so nothing is known to be taken down and the site may still be up. Its issue is closed and the target is free: the owner can ask the take-down again |
| `cs-closed #<n>` (v0.26.10.27.3) | Nothing to tell: the staging run's issue closed once the walk ended, so DevAgent may take the staging down |
| `recovery-asked <N> #<n>`, `recovered <N> #<n> at <commit>`, `production-lost <N> #<n>` | A failed or red production: DevAgent recovers and comments `vid: recovered`. A question on a production okay (any restore, with its recovery point and the writes at risk) is the owner's alone. A lost deploy is a `Q<n>` line, settled by the owner's `known <commit>|none "<words>"`, their words after it (GM-4 K6), before it started, or by DevAgent's `vid: recovered` |
| `in production <N> at <commit>` | Say it to the owner, once, in one line with the live copy's address: the `live copy:` line of `sh checks/queue.sh addresses <N>`, as it is (v0.26.10.28.8, R7), and each duty its D2's `not-needed d2 <N>` line named, with its words (0.26.11.1.1, R3) |

### GitHub manual (GM M14, D7, D4)

- **The later work a candidate carries** (GM M14, D7; GM-4 E9). Each okay for a stage's candidate lists the later work that
  commit holds: each published ticket of a later stage (its header's `- stage:`) accepted at a commit the candidate holds, and each
  unit's pull request merged into it whose ticket is of a later stage, by ticket. A pull request tied to no ticket is not listed:
  its `context no-ticket` line shows it to the owner once (the vid-accept-step skill's). The staging and production okays then
  carry the duty `later-work-off: the work listed below is off for the people using the product`, the list under it, answered as
  every duty is: a report that leaves it unanswered is refused and posted back, the duty named (`d1-refused <N> <k>`). The
  rehearsal okay names the list and the duty in its body, for it deploys to a copy no one uses, and the production okay carries the
  duty to answer. With nothing listed, there is no such duty. Say the list to the owner once, with the okay's line.
- **No hold is written** (D4: no stage held). The staging okay holds no next stage's tickets, and no setup hold's `Q<n>` line comes:
  nothing reaches the team in GitHub manual but what the owner publishes.
