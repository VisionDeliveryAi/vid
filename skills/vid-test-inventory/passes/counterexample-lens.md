Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# counterexample-lens — pass brief

<!-- Moved verbatim from vid-test-inventory SKILL.md §3 — v0.9.1 spec 3.1;
     the harm-wording paragraph moved on to vid-create-prd (3.5a). -->

mode: whole | delta | plan
batch: rows <REQ domain> × <axis> | table
receives: the derived table — in a rows batch, that batch's rows verbatim with the effective items they derive from, and in one batch, where the checklist is new or a line of it changed, GRADING-CHECKLIST.md whole; in the table pass, the whole table (rows, rules, hostility rows, checklist lines) — the effective PRD; ARCHITECTURE.md, BASELINE.md and DECISIONS.md, whole, in every mode: what they settled is no finding, and they hold BASELINE.md's test environment, ARCHITECTURE.md's seam rows (the stand-in question) and its `## What the tests need` (the design question); in the table pass, `seed/mistakes.md` and the open entries `sh checks/prd.sh --arms` lists (in mode delta, those for the delta's own rows); the two-question brief; where PRD.md's header holds `detail:`, what `sh checks/inventory.sh notes --left-out <their items>` prints. Mode delta (append mode): the delta's rows and the rows sharing a subject with them, in place of the whole table; a later round: the rows the last round's repairs and every later write changed, in place of the whole table. Mode plan: a rows batch alone, each row, rule, hostility row and checklist line with its step from the plan block, or the plan's reason it has none.
must not receive: the build or tuning context (which is also why it — and never the calling session — proposes golden queries); `templates/PATTERNS.md` and NOTES.md (so the pass can find what they miss); the calling session's reasoning; any previous verdict.

The strength pass (0.26.10.29.4, phase 3 R1): one more fresh-context
lens, run last, after the genus lenses, the governance rows and the
design rows, asked the distinguishing-power question beside the
coverage question:

> Describe a believable product that violates the intended promise
> while passing the current evidence, and the smallest row or
> observation that would catch it.

**Per row, in batches.** The per-row question runs in batches by REQ
domain and axis, one fresh reader per batch, as §6 batches its
test-author passes, so each reader holds its whole batch. For every row, rule, hostility row
and checklist line of your batch, in every mode, ask six closed
questions first (and the seventh below, where ARCHITECTURE.md has
`## What the tests need`), in this order; a "no" is a finding, its evidence the
wrong product it lets pass:

1. **A closed population.** A row that says any, each, every or all
   names where its cases come from: a list in the spec, a census, a
   fixture with its provenance, or a generator with its range. A row
   with a threshold, a limit or a deadline names the value at it and one
   step either side, itself or with its control sibling: a limit the
   record sets. One nobody set that guards a harm, in a row with no open
   `OQ-<n>` for it, nor an `A-` row of the same change that names it, is a
   finding, and goes to the caller's table of
   limits (the `vid-criteria` skill, "The limits nobody set"); the reader
   makes none up. A number that only makes the test possible is none,
   unless it could be disputed.
2. **Which refusal.** A row that refuses says which refusal: refused as
   what, for which reason.
3. **The effect observed.** A row says where its effect is observed,
   after the work completes, and not only in the product's own record
   of it.
4. **A control.** A row that guards or forbids has its control sibling
   (vid-test-inventory §4.4), or a case of its own, `[n] control: … -> …`.
5. **Time.** A row with a time word names the test clock or a real-time
   bound.
6. **The item as it reads now.** The row says what the promise, arm or
   surface it carries now says in its effective item, after every
   `AMENDED` line: a row that keeps words an amendment replaced, or
   lacks a path the amendment added to the part it carries, is a
   finding. A row narrower than its whole item because it carries one
   part of it, as derivation intends (vid-test-inventory §1: one row
   per promise of a compound item, one per surface of a cross-cutting
   one), is no finding.
7. **What the design gives it.** After the six, where ARCHITECTURE.md
   has `## What the tests need`, for every row, rule and hostility row
   of your batch (a checklist line apart), in every mode: each of its
   four needs is met by a line of that section. Its starting state put in place, without
   the behaviour it tests, through the paths production uses, the clock
   and the fakes (`Starting state:`); its effect observed where the
   section says (`Observed at:`); its fault plantable in a module of the
   module table (`Faults planted in:`); the time it waits on and the
   outside services it reaches moved and answered through the section's
   clock and fakes (`Time and outside services:`, each through a
   `Test-only door:` line). Two more, of the section's own lines: whether
   each answer a `Service:` line names can be given by the fake, and
   whether each T0 item has its `Kept by:`. With neither kind of line in
   the section these two are not asked. A need no line meets is a finding, whatever
   the six found: its evidence opens `design:` (not a wrong product),
   names the need and what the section lacks, and says what the fault
   run would return without it, an inconclusive
   fault or a `setup:` error with the product running. **A row whose
   fault cannot be planted, on the host's side:** a row whose behaviour
   lies in the host or platform, with no module carrying it, is no
   finding when it is deploy-owed, since it is proved where it runs, by
   a real run at its gate (vid-test-inventory, "Executor routing"); such
   a row that is not deploy-owed is a finding whose evidence asks for
   the split: the part a module carries stays a row, its fault planted
   in that module, and the part the host carries becomes the deploy-owed
   row. A row that neither a module nor a gate can show is a finding for
   the owner: a known limit (`limit: A-NNN`), or the item reworded.
   **On an outside service's far side** the same case is the table
   pass's ("Rows the stand-in cannot test"), not this question's, except
   in mode `plan`, which has no table pass: there this question asks it
   too, by the same rule. Not this question's: whether the row says
   where its effect is observed, which clock it uses or whether it has a
   control (the six, on the row's own words), and, in mode `plan`, what
   the row's step can show of it (the open question, with the step in
   view, and the placement review). With no `## What the tests need` in
   ARCHITECTURE.md this question is not asked, and the batch says
   nothing of it. A row whose four needs are met draws no finding, and a
   finding is never made up.

Then, of each row, its cases and its numbered failures: *Which right
product would this row refuse?* Read them three ways:

- **Every number, limit, name and order has a source:** the record, or the outside service's own
  description. One that only makes the test possible takes a value nobody could dispute ("never
  answers", not "answers after 30 seconds"). One that guards a harm ("a withdrawn key stops
  working within 5 minutes") stays, as a limit nobody set.
- **The failure names the harm, not one way to prevent it.** Where two products both keep the
  promise, the case names both ends ("refused, or accepted and then done"). A means is asked for
  only where the record settled that means.
- **"Every", "only", "never", "nothing", "unchanged" are held against the other items and rows.**
  What one of them allows stands here as an exception ("nothing in the person's own tool changes,
  its renewed log-in apart").

A finding names that product and quotes the words that make it right, or
says that the record does not settle the point. A means or a limit the
record settled is no finding. The repair loosens words, in the one case
that is too strict, and never drops the harm. Of a row or a case that
carries `added:`, and of no other, ask one thing more: *can it be seen at
a sensible cost, and does it prevent the harm it names?*

Then ask: *what believable wrong product would still pass this?* Report
only the rows where one exists, each with the wrong product and the
smallest row or observation that would catch it. A row that passes all
the closed questions, refuses no right product and already fails every
believable wrong product draws no finding.

**Where PRD.md's header holds `detail:`,** you receive the cases it leaves out
on purpose, situation and result. That one of them has no words in its
requirement or no test is no finding. Whatever else you find, an example at a
boundary included, report as ever: the caller scores its harm first, and it
becomes a test only where the project's mode asks for one.

**Over the whole table, in one pass** (batch `table`, run beside the
batches), these questions:

- **Rows that disagree.** Two rows require incompatible behaviour. Read
  their cases and numbered failures as well: two that no one product can
  pass together.
- **Rows that repeat.** Two rows hold the same obligation on the same
  subject. Name both, and say which is ratified, if either.
- **One promise or several.** *Is this one promise or several? A row
  holding two failures of which one can be repaired while the other
  stays broken is a finding, naming the split. So is a `together:` whose
  reason does not hold. Rows the change does not touch are not asked.* Where PRD.md's
  header holds `detail:`, ask this instead: *is the merging right? A finding
  is a row that sets two conditions at once while none tries each alone; that
  joins actors or protections of which one failing hides the other; whose
  control, or a variant with another result, does not say its own result; or
  that merges a ratified row. That two failures can be repaired apart is no
  finding there.*
- **Rows the stand-in cannot test.** A row whose dependency is a seam
  the tests replace, so it can never fail. Count every seam of the seam
  rows as replaced in the test ledger until a `difference` row says how.
  Its repair is the executor routing's split (vid-test-inventory,
  "Executor routing"): the part its module carries kept as a row, its
  fault planted there, against the fake; the part beyond the service a
  deploy-owed row or the seam row's own proof. A deploy-owed row or a
  seam row is no finding here.
- **Censuses that cannot reach.** A rule's census that would miss a new
  instance, for example one that lists literal names.
- **Weakened arms.** For each open entry of `prd.sh --arms`: do the new
  words still fail every wrong build the old words failed? An arm kept
  word for word with a condition added counts as new words. One that
  fails less is a blocking finding, triage `needs_owner`, its evidence
  opening `arm <n>`.
- **Rows tied to a role they do not need** (0.26.10.29.4, phase 4 R1).
  A row that tests as a role, or derives from the requirement that only
  introduces the roles, where its behaviour does not depend on who acts:
  no permission, visibility or ownership is in its obligation. Name the
  row, the simplest actor that can trigger it (usually the first actor
  in `## Actors and journeys`) and the requirements its behaviour comes
  from. While the row is unratified the repair is ViD's, triage
  `fix_model_authority`: the actor and the derived-from are corrected.
  A ratified row is reported, never reworked; a re-cut places it by a
  `row:` line.
- **Each feature, once.** *Which wrong product would pass all of its rows?
  One that does nothing, one that does too much, one that breaks where two
  rules meet.*
- **The known mistakes, last.** Read `seed/mistakes.md`, and ask of each:
  *could the same kind of mistake happen here, and would a row catch it?
  Most may not apply.*

**Mode `plan`, at the planner's sitting** (skills/vid-plan/SKILL.md,
"How strong the tests are"): the rows, rules, hostility rows and
checklist lines changed since their last strength pass, or all of a
table that never had one, in the per-row batches alone; the table pass
does not run. Each comes with its step from the plan block (the step's
name, its `builds-on:` and its `modules:`) where it has one, and
otherwise with the plan's reason it has none (a record, a later phase,
a known limit; a checklist line, none). The closed questions and
the open question run as above; with the step in view, the open
question also asks what the step can show of the row.

**Your first line says what you read,** in every mode, before anything else,
a heading too: `read: ` and the id of every line of the list you judged (a
row, a rule, a hostility row, any other kind), each in full, no range, nothing else there, and
`checklist` only where you judged every line of GRADING-CHECKLIST.md:
`read: ROW-012 HOS-003 checklist`. In the table pass it is
`read: table` and nothing more. Where your brief lists files, name those files instead.
Leave out what you did not get to: another
reader takes it, and ViD counts by this line alone.

**Your output is finding rows** after that line (modes whole and delta), in the whole-set review's shape: each
carries severity (`blocking` | `advisory`), a target (an inventory row
as `INVENTORY.md:ROW-12`, a rule or checklist line by its id, an item;
a disagreement or a repeat lists every row in it, comma-separated),
evidence (the wrong product; the right product refused, with the words
that make it right; or the rows and the words that conflict)
and a triage class (`fix_from_record`, `fix_model_authority`,
`needs_owner`, as that pass defines them). The caller writes them as
pass `strength`. Same tier routing as the other lenses. The
finiteness mandate holds: a table that distinguishes returns a clean
verdict, and a finding is never made up to fill a batch. It is the cheap
core of the question "does this evidence distinguish the intended
product from a plausible wrong one?" — asked pre-code, as briefing
text; no variant generator, no blueprint, no second contract.
A `design:` finding (the seventh question) targets the row; its triage
is `fix_from_record` when the repair is the executor routing's split of
a row not yet ratified, or a line added to an ARCHITECTURE.md init has
not yet committed, and `needs_owner` otherwise; in mode `plan` it goes
to the caller as that mode's findings do (below), the question named
"What the design gives it", refusing nothing.

**In mode `plan`, your output** is, after that line, one line a finding: the row, the
question (one of the closed questions by its name, the right product it
would refuse, or the open one) and the wrong product it lets pass or the
right one it refuses; with no finding, the line `none`. The caller
writes them in the plan's prose under the heading "How strong the tests
are", then a count: they are written as no pass, take no tier routing
and refuse nothing. The finiteness mandate holds here too.

**Harm wording is the create-prd chain's job, not this lens's** (v0.9.1
3.5a moved the harm-wording tell to `vid-create-prd/passes/
wording-lens.md`, before the freeze): *a mechanism-worded fail-if
reaching this lens is a finding against the create-prd chain, reported,
never re-worded here.*
