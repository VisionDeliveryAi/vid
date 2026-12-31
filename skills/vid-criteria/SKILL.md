---
name: vid-criteria
description: Internal — how a criterion is written, one text for every place that writes one — the order of work, the known wording mistakes, the limits nobody set, how many rows a promise takes, the actor, and the hostility, positive-control and property-form rows. Called wherever a row of INVENTORY.md is written — vid-test-inventory (init, /vid add, a design, a stage cut, an incorporation), vid-fix per correction, vid-plan for the rows it appends, vid-replan. It writes nothing itself and is no verb.
user-invocable: false
---

# Writing the criteria (internal)

A criterion is one `ROW-`, `hostility` or `rule` line of INVENTORY.md
(`templates/INVENTORY.md`, its form). What gets one is decided elsewhere:
the enumerations and every other class of row are vid-test-inventory's.
This text says how each is written. A `§` below is a section of
vid-test-inventory, and "the strength pass" is that skill's §3.

**Notes** are the lines of NOTES.md, beside PRD.md: `N-<n> | <REQ-/INV- id,
or -> | <the idea, with its circumstance: how long, at which moment, beside
what> | end: <ends, or owed>`, numbers never reused; an end is `ROW-12
(2)` (its failure 2), `ROW-12 [3]` (its case 3), `HOS-4`, `RULE-7`,
`A-031`, `OQ-5` or `Q12`, a checklist line's id, or `none: <why>`, several
separated by commas. A project without the file gets it with its first
note. It is committed with PRD.md or alone, never beside INVENTORY.md.
When the rows are written, and before the sitting or the draft, `sh
"${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" notes`, from the project's
root, names each note with no end, or with an end that is not there;
repair each. A note whose question was answered since is a NOTE, which
stops nothing: give it its end with the next change of its item.

## The list, the score and the mode

Where PRD.md's header holds `detail: normal` or `detail: cautious`, NOTES.md is
the list of what could happen and what could break, and the mode decides what
of it gets words in a requirement and what gets a test. Without that line a
project keeps its notes as above, and this section asks nothing.

    N-<n> | <REQ-/INV- id> | <situation> -> <result>, or <way to break> | score: <harm>/<the second reader's harm>[, owner][, <n> a year | once][, guess] | end: <ends>

A *case* is one situation and the result the product must give (` -> `); a *way
to break* is an imagined wrong product. What the product must do in a situation
is a case, however it was thought of; a way to break only says how a case that
has its line, or its words, could go wrong. A line stands for every serious case,
every way to break and every case without words; for every case at all where the
requirement has a table, over ten failures or a change of mode ahead. Ways in
with the same result and the same harm are one line, which names them all and
ends at each. A failure that only denies a listed case needs no line. A case
whose words stand in another requirement is a line of that one.

**Harm** is judged for each case and each variant of a test, by what ordinarily
follows if the product is wrong in exactly that case, in the way it would most
likely be wrong: never by the worst answer it could give, nor by a chain of
unlucky events. Between two in real doubt, the higher.

- *serious:* a wrong answer is trusted, or data, money, a secret, a system or a
  person is harmed;
- *annoying:* it costs time or misleads. It then says how often a typical user
  meets it, `<n> a year`, or `once` when most users meet it at least once
  (installing, the first start);
- *small:* hardly noticed.

`owner` stands beside the harm, never in its place, on what rests on the owner's
brief or own answer, not on a delegated one, nor on a detail ViD worked out from
it. `guess` says that a good builder
would do it anyway: it saves words in normal, never a test. **The second reader
scores the harm again,** blind, from `sh
"${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" notes --blind`, which shows no
score; its brief is `skills/vid-create-prd/passes/harm-reader.md`. Where there
is no second model, a second fresh agent that does not see the first one's
answer, and the owner is told so in one line. The higher of the two counts;
where that makes a line annoying, add how often. Lines a later review adds go
to a second reader started anew, once, those lines alone.

| Mode | Words in the requirement | Test |
|---|---|---|
| **normal** | a case that is serious, the owner's, or annoying and frequent, and is no `guess` | every line that is serious, the owner's, or annoying and frequent; a mere repetition apart (below) |
| **cautious** | every case | every case and every way to break |

*Frequent* is at least once a year, `once`, or 1,000 times a week over all the
`users:` of the header. Nobody works this out by hand: `notes --needs` prints
what each line needs, and after a change of mode the same scores answer again.
A requirement may differ from the header by its own `detail: <mode> — <why>`.

The ends are those above, and five more:

- **its own requirement's id:** the case has words there;
- **`none: left out, <why>`:** the mode asks for neither words nor a test;
- **`<ROW>, none: repeats [n]`,** in normal alone: a variant that only repeats
  case `[n]` of that row, neither serious nor the owner's;
- **`with N-<n>`,** beside the row's: this line was a case of the test that line
  `N-<n>` began, not a test of its own ("Merging the tests");
- **`none: superseded by A-NNN`:** a changed decision's old line; for a serious
  one the answer is the owner's own.

And beside the others, for a serious case that goes without a test or without
protection, `risk accepted A-NNN (test | protection | both)`: only by the
owner's own answer to a question about this one risk (vid-create-prd,
"Accepting a serious risk").

No line disappears. An idea that proves to be no case of this product gets no
score and ends `none: <why>`. `checks/inventory.sh notes` names each line that
lacks its score, or the words or the test its mode asks for.

## The order of work

1. For **every** item of this sitting or change, first: read it, its notes, and the lessons on the
   same subject (`.vid/test-lessons.md`, the `lesson` lines of the handed record), and add notes,
   freely: how could this still be broken? Save them. In an init under `detail:` the script asks it: `sh
   "${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" notes --ask tests`, closed by `notes --asked tests <the ids where nothing new came>`.
2. Only then open `templates/PATTERNS.md`, and follow for each item the recipe of every pattern it
   uses. A recipe is a checklist, never a quota: each line becomes a row, a case of one, or a note
   that ends `none: <why>`.
3. **One row for each thing that can break alone.** Another input or moment for the same failure is
   a case, written down and numbered, never left out to keep the list short. Under PRD.md's
   `detail:` the rows are merged instead, by "Merging the tests" below.
4. A recipe's line is tried at one way in. A must-never-break item is tried at every way in, as
   today.
5. Each row says where it starts, what happens and what can be seen; one edition and one stage. A
   list or table stays in the requirement, and the row points to it. If only a person can judge the
   result, the row says who, by which points and at which gate, in the form there is (`owed:
   sign-off — <who> · <record> · <gate>`); that gate waits for the signature.
6. **Every note gets its end,** and the end keeps the circumstance: who reads only the row would
   test that moment. "It is decided" is no reason.
7. A row, or a case, that goes beyond the owner's words ends `| added: <the harm it prevents>`.
8. **Would it refuse a right product?** Read each row, case and numbered failure three ways:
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

   Loosen the fewest words, in the one case that is too strict. The harm stays tested. A row goes
   only when nothing is left of it.

In the row's line the cases are `| cases: [1] <…>; [2] <…>`, and what goes
beyond the owner's words `| added: <the harm it prevents>`, among its
trailing labelled fields, on a `ROW-` line of any kind but `journey`, a
`hostility` and a `rule` line. A case added or changed changes the row.
Rows that exist get neither field for this.

## The known wording mistakes

- **A promise with no observable effect.** Bad: "Uploads are handled
  robustly." Good: "An upload cut off half-way leaves no file in the list,
  and the page says it did not finish."
- **A mechanism in place of the harm.** Bad: "Fails if no lock is taken
  while an order is saved." Good: "Fails if two people who press Save at
  the same moment make two orders."
- **"Every" with no list.** Bad: "Every page shows the notice." Good:
  "Each page of the route table that a signed-in user can open shows the
  notice."
- **A number nobody set.** Bad: "Fails if the answer takes more than 2
  seconds", where nobody asked for a speed. Good: "Fails if the page never
  answers"; or the number kept as a limit nobody set (below), when it
  guards a harm.
- **An attack that attacks nothing.** Bad: "Open another user's document
  while signed out; it is refused": signing in is all that was tried. Good:
  "Signed in as one user, open the address of another user's document; it
  is refused, and no part of it is shown."
- **A fail-if that repeats the promise.** Bad: "The total is right. Fails
  if the total is not right." Good: "The total is the sum of the lines
  shown, the discount taken off once. Fails if a line is left out, or the
  discount is taken off twice."
- **A circumstance lost.** The note: "a link used again after its user was
  removed". Bad: "Fails if a used link works again." Good: "Fails if a link
  works again after its user was removed."

## The limits nobody set

The limits step 8 keeps go to the owner together, as one question of the
sitting or the change that writes the rows: a table with the limit, the
value ViD proposes and the harm it guards. One yes approves them all; the
owner may change any line. With no such limit there is no question.

- **The answer** is one `A-` line whose table names each row beside its
  limit. The rows get no field for it, and never `limit: A-NNN`, which
  would waive them.
- **Until the answer,** at a sitting and in local develop, only the rows
  with such a limit wait, their test field `owed: owner-decision — OQ-<n> pending`, one carrier for the whole
  table; the others go on. In ticket mode such a row goes into no ticket
  while its field says so, unless a ticket held it already; answered, its
  field is what it would have been, and it goes out as any row no ticket
  has held.
- **Through the door** (/vid fix in ticket mode) the draft carries its own
  answer, one `A-` row of PRD.md: `A-NNN | human | <date> | Q: which limits
  does this change set? | A: a yes to this draft approves: ROW-31, <the
  limit>, against <the harm>; ROW-32, … | settles: <the requirements the
  rows come from>`. Its rows are written as they will stand once answered,
  with no `owed: owner-decision` and no open question. Nothing lands before
  the owner's yes, so nothing waits, and that one yes answers both. A line
  the owner changes is a new draft (`--replaces <n>`), asked again. A draft
  that holds such a limit is always asked: ViD never lands a limit of its
  own unseen.

## How many rows

**Compound-promise decomposition — the ROW is the atomic unit.** A
demand item that bundles independently breakable promises gets one row
PER PROMISE, never one row's worth of demand for the bundle. The source
is the COMPLETE live requirement block — the statement, its Fail-if, the
design markers that apply to it, and every amendment — not the Fail-if
alone: the measured case (a security item naming ten protections under
one Fail-if and one test) kept its rate-limit promise in the statement,
where a Fail-if-only split would have lost it. Each promise-row is
`derived-from` the same REQ, its obligation the one thing that can
independently be wrong; the Fail-if stays the observable failure
statement of the item and is never the whole source denominator. No
sub-ids, no new schema: rows are rows.

**How to decide.** Number the failures. Split when one of them can be
repaired while another stays broken; keep together only what stands or
falls together. Over 6, `inventory.sh` says so: split the row, or end it with
`| together: <why one repair mends them all>`. The form is `Fails if (1) <a
failure>; (2) <a failure>` (`templates/INVENTORY.md`, `obligation`).

## Merging the tests

Where PRD.md's header holds `detail:`, the rows are written from the list, in
four steps, all before the owner sees them. Without that line this section asks
nothing, and one row stands for each thing that can break alone.

1. **Invent, in both modes the same.** "How could this still be broken?" is
   asked of every item, whatever its text says, by the order of work above.
   Each idea is a line of the list with its score; only then does the mode
   decide. An invented rule that the owner would notice is their question, and
   its answer goes into the requirement.
2. **Merge.** One row for one situation with one expected result. The other
   ways in, values and moments of it are its variants, numbered in `cases:`,
   and each line of the list ends at its own: `end: ROW-12 [3]`. The list keeps
   the test as it was thought of, its circumstance included; a variant says all
   that its line says ("right after it ran out", never only "after it").
   Which test a line belonged to stays on record: the lines that "How many
   rows", or a row that stands now, would hold in one test are one former
   test, and each but its first says so, `end: ROW-12 [4], with N-31`.
   - *May be merged:* lines with the same set-up and the same rule, even
     where one of their failures could be repaired and another not ("How many
     rows" is then no reason to split; more than about six failures is); and a
     control into the row it belongs to, as a variant with its own result,
     `[3] control: <the allowed case> -> <what then happens>`. A variant whose
     result is not the row's says its own the same way.
   - *Never merged:* two conditions into one set-up, since a product that
     misses one of them passes when the other holds it back: each is tried
     alone; actors or protections where one that fails hides the other; more
     than about six failures; journeys; a ratified row. A variant that a
     ratified row needs but cannot take becomes a new row.
   - An attack's ways in are variants of one hostility row, and its `disable:`
     names the fault of each, `[1] <toggle>; [2] <toggle>`. A way in is written
     once: the row it protects holds the promise and the control, never the
     same ways in again.
   - Each former test that is serious, or guards a must-never-break item, keeps a
     fault of its own, one for all the lines it had, and the row is proven only
     when each is (`sh "${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" notes --faults
     <ids>` names the case each one breaks).
     An attack row names them in `disable:`; any other row's are written by the
     grader, or the team. Any other merged row takes one at most. A control's
     fault is the allowed case refused.
3. **Keep the variants by harm.** *Cautious* keeps all. In *normal* these
   stay: each serious one and each of the owner's, however rare; of the
   others, only among the annoying and frequent, the plain example and each in
   which the product must do something different. A repetition goes, its line
   ending `<ROW>, none: repeats [n]`, except where the rule itself says "the
   same everywhere" (systems, browsers, ways in, and parts built apart that do
   the same, such as two engines or two providers). Whatever their harm, two
   more stay: a variant that a planted fault names, and a control as long as
   its row, since without it a product that refuses everything would pass.
4. **The second reader compares** the merged rows with what the mode asks for:
   `skills/vid-test-inventory/passes/merge-review.md`, by vid-create-prd's
   "The second reader"; where there is no second model, a second fresh agent,
   blind to this session, and the owner is told so in one line. Each report
   begins with the reader's own line of the ids it compared, saved as
   `.vid/reviews/merge-review-…` whichever model read; at init a line of the
   list that ends at a row and stands in no report holds the sitting back
   (vid-test-inventory §3), one added later too. A loss comes
   back, a wrong demand goes. The strength pass reads the result.

**Nothing left out comes back unscored.** The strength pass and the grader are
handed what `sh "${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" notes --left-out
<ids>` prints for their rows' items, situation and result only. That such a
case has no words or no test is no finding; that the product does it otherwise
is no breach, unless the requirement or a decision in force says how it must
be. Whatever else they find, an example at a boundary included, is a line of
the list with its two harms first, and a test only where the mode asks for one.

## Who acts

**The actor — a role only where the behaviour depends on who acts**
(0.26.10.29.4, phase 4 R1). A row's actor is a role only when its
obligation depends on who acts: a permission, a visibility, an
ownership. Behaviour that is the same whoever triggers it — an engine
rule, a calculation, a pipeline step — is tested as the simplest actor
that can trigger it, usually the first actor in `## Actors and
journeys`. Such a row's derived-from names the requirements its
behaviour comes from, never the one that only introduces the roles: a
row's stage is read from that column (`checks/stages.sh`, its header's
reading of a ROW), so a row tied to the roles requirement follows it
into whatever stage the roles land in, and the cut cannot spread it.
The strength pass (§3) asks this of every row before the sitting, and
while a row is unratified its repair is ViD's: the actor and the
derived-from are corrected. A ratified row is not reworked for it: its
derived-from is part of the key the row-set diff matches on (§5), so a
changed derived-from would retire the row and make a new one with no
test. A re-cut places such a row by a `row:` line, as for any row.

## The classes

### 4.3 Hostility rows — the must-never-happen list

(Under PRD.md's `detail:`, the ways in to one failure may be the variants of
one row, each with its fault: "Merging the tests".)

**Hostility rows ratify here too (§4.1)** — one sibling row per ratified
Tier-0 protection, each attempting the forbidden thing against the running
app through its real public surface. The set is DERIVED from the Tier-0
rules and items (T0 demand rows and T0 invariants) the owner has just
ratified, never invented. A Tier-0 rule or invariant, which carries no
fail-if, keeps its one sibling row. A Tier-0 **demand item** derives one
row per fail-if arm (the arms as `checks/prd.sh` splits them, join 14's
split) and, for each arm, one per way in that reaches the arm's subject
(0.26.10.29.4 phase 3, R3). The ways in are a join, not recall: the
union of the design's screens (the manifest), each journey's entry
control (§1's journeys axis) and every external input boundary
ARCHITECTURE.md declares (§1's machine-journeys axis). Each row names its
way in inside its `attempt` sentence; the grammar is unchanged. A way in
that none of these lists is the strength pass's to find (§3).
`checks/inventory.sh` prints `NOTE  REQ-n — <a> arms, <p> probes` for a
Tier-0 demand item that fewer hostility rows protect than its fail-if has
arms: a NOTE, never owed. The rows take the behavior shapes in
templates/INVENTORY.md — concurrent double-submit, replayed one-time link,
cross-actor resource request, transition out of a forbidding state,
rotated client-identity header against a bound, stale-state resubmit,
**dependency failure during the protected operation, concurrency against
the protected operation**. It
is a fixed list, not a fuzzer and not a scanning tool; the way to add a
probe is to ratify the protection it is the sibling of. Each row is born
naming its `disable:` toggle — the reversible way that protection is
turned off — because the toggle is what makes the probe provable. Present
them with the rest of the table; the owner is ratifying a
must-never-happen list, which is exactly the recognition-level judgment
they are best placed to make.

The two shapes new since v0.8.1d: the **seam × Tier-0 product** — every
Tier-0 operation touching a declared seam derives a "seam fails
mid-operation" probe, `protects:` the item, `disable:` the fail-closed
handling itself (remove it and watch the forbidden effect occur; the
measured case: an erasure that failed open when its store was down while
its probe counted residue through the pointer it had just blanked, so it
could not fail for the failure that would actually happen); and the
**concurrency probe** — two simultaneous attempts against the protected
operation, `disable:` the serialisation guard.

### 4.4 Positive-control siblings

(Under PRD.md's `detail:`, the control may be a variant of the row it belongs
to, with its own result: "Merging the tests".)

Every guard/never row derives its **control sibling**: the allowed case
demonstrably works, with the effect observed — "consent on → exactly one
send, recorded" beside "consent off → none". An ordinary ROW,
`derived-from` the same REQ, obligation opening "control of ROW-NNN: …";
no new field, no new class. It kills exactly one class — the
implementation that keeps the promise by never doing anything — and
claims nothing about one-path bypasses (a protected scheduled send beside
an unguarded retry passes both arms): those belong to the path
enumerations of §1, the everywhere routing of §2, and the hostility
siblings above.

Every step that writes rows names this step (0.26.10.29.3, R5): the genus
rows (§2), the design delta (vid-design), the sitting's rows (§5), append
mode and the fix verb's corrections (vid-fix). Guard and never rows carry
no marker a court could read, so the writing step is the mechanism. The
court reads the one case it can: a ROW a hostility row's `protects:` names
by its ROW id, with no row whose obligation opens "control of" that ROW,
prints `NOTE  ROW-n — no control sibling: the allowed case is never shown
working (§4.4)` in `sh checks/inventory.sh`, counted on its own line and
never owed (a REQ or rule target is not resolved to rows).

### 4.5 Property-form rows

Interior depth lands as many-input datasets through the public surface —
real salary strings through ingest, an independent town sample through
the geocoder's public path — ratifiable and refactor-proof. Invariance
relations are legal property-form shapes, stated as rows over the public
surface: **reorder-invariance** (reordering inputs leaves the result
unchanged), **rename-invariance** (renaming identities leaves aggregates
unchanged), **repeat-idempotence** (repeating a request does not duplicate
the effect), **unrelated-state-unchanged** (one preference transition
leaves unrelated preferences unchanged). No oracle, no reference
implementation: a relation is a row with a falsifiable predicate over the
product's own outputs.
