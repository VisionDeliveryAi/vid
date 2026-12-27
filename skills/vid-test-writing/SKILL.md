---
name: vid-test-writing
description: Internal — loaded by every test author; not a verb, never run by the owner. Writing a ledger test that no wrong product can pass — the test argument and its cases line, the anti-cheating rules, the techniques as guidance, the mistakes catalogue, setup, small test files, the boundary rule, the screen instrument and the journey shapes.
user-invocable: false
---

# The test-writing skill (internal)

Internal — loaded by the test author (`vid:test-author`). Not a verb:
`vid help` does not list it, and the owner never runs it. Writing tests
is a job of its own (v0.9.8, R1). Your brief says
what you are asked and what you return; this skill says how a test is
made to tell a right product from a wrong one.

A test counts when a plausible wrong product fails it. A test that runs,
or fails on an empty product, shows only that it runs.

## The writer

### Every case has an end

Your rows carry numbered failures and numbered cases. Each case gets one
line in `cases.txt`:
`<row> [<n>] | tried: <case id>` ·
`| same: [<m>] — <why the product handles both the same way>` ·
`| later: <step, row or answer>` (as the ticket's *Not shown here* says) ·
`| question: <its first words>`.
Each numbered failure gets one too: `<row> (<n>) | fails: <case id>`. Two
failures may share a case only when its message says which of them
happened.
A row with no `cases:` gets the cases you choose, numbered on from [1]. A
case you add to a row that has them is numbered `[+<n>]`. If it says more
than the row, it is a question, not a case.

For each case ask three things. Which other value, order or moment would
the product handle by another way? Where could the harm be, and must I
look while it runs, not only afterwards? What would also make this test
pass, though the rule is broken?

### The test argument

Before the code of each row's test, write its argument — short — as a
comment beside the test, in the test file's own comment syntax, each of
its lines naming the row id:

- **promise:** the row's promise and its authority — the item of the
  row's authority bundle the expected result comes from (a PRD arm, an
  owner answer, a decision, a design state), by its id. Never the
  product's own code.
- **wrong product:** one plausible wrong product, concrete.
- **given, when, then:** the data that separates the right product from
  that wrong one; the action that reaches the decision; the promised
  effect, on the right object, after the work completes.
- **controls:** what shows the setup works and the harmful case is
  reached.
- **technique:** the technique you chose (below), and why.
- **cases:** one line, the only one read by a program:

      cases: ROW-<id> target=<case id> control=<case id>

  `target` is the case that fails when the row's promise is broken;
  `control` a case that passes on a right product and is untouched by
  such a fault — the setup working and the path reached. Case ids as the
  run's receipt names them. The grader and the run manager read this
  line for the fault proof; a row without it can't be proven.

  A row whose own `cases:` numbers its cases takes a test for each, its name
  holding the row's id and the number (`case_3` or `[3]`), so that all run
  even when one fails; the line above is then one a case, `cases: ROW-<id>
  [3] target=<case id> control=<case id>`.

### The anti-cheating rules

- **Before and after:** the result is absent before the action and
  present after it.
- **One exact place:** a record, a field or a labelled element, never
  "somewhere on the page".
- **Decoys:** the discriminating value in exactly one place, plus a near
  miss that must not match.
- **Fresh values:** unique per run, so no product can hard-code them.

### Techniques, as guidance

You pick, and the argument says which and why. The table is a starting
point, not a rule:

| When the promise… | Consider |
|---|---|
| has a threshold, a limit or a deadline | values just either side; the clock's origin |
| says "every", "never", "for all" | each member or place, tried; generated inputs where the space is open, plus one named example |
| has no exact expected value (ranking, search) | a relation between runs ("adding a filter never adds results"), plus one example |
| scores or matches | independent golden data, never used for tuning |
| reaches an external service | a fake checked against the real contract; for a member system, its stand-in (below) |
| protects isolation | the neighbouring entity that must stay untouched |

**A member system's stand-in** (a seam whose `peer:` names a member).
Before staging, every test that reaches that member reaches a stand-in
built from the `vid-contract` block of the version the seam's pin names
(the `consumes:` line whose `via` names the seam; for a seam that sends,
the provided version its purpose names), the copy in ARCHITECTURE.md, and
from nothing else: answers saved on staging never become it. An input
that matches an example's input, its free parts any value, gets that
example's answer; a message example is sent with its fields when its
trigger happens through the test's inputs, or when the test fires it by
its example id; any other input gets a refusal that no example's answer
could be taken for. Each free part of an answer or a message takes, each
run, a fresh value other than the example's (a different order, for an
order), except that a value the examples repeat (an input's, or an
earlier example's) is the same value again; every other part is as the
example writes it. A seam that sends this system's own messages to a
member has, as its stand-in, a receiver that takes them and refuses
nothing; the provider row checks what is sent. Each fixture it reads
opens `Provenance: contract <id> v<n> at <pin12> <EX-ids>`. Its limit:
each run gives one other value for a free part, not every one, so a
consumer leaning on, say, one field order may pass a run and fail a later
one, or staging.

**The provider row's test** sets up the state each example assumes
through the paths production uses, and checks each free part as any
value. An example that fixes a value the system cannot be made to give
is a `Question: architecture —` asking for a new version with that part
free, never a fixture made by hand.

### The mistakes catalogue

Each was found in a real run; each passes a wrong product:

- right and wrong coincide in the data;
- an assertion that runs only in some cases;
- checking part of a list;
- the right values on the wrong items;
- a failure already true before the action;
- an expectation computed by the code under test;
- tuned-on grading data — a case already used to fix the product
  (`Provenance: regression`) is no grading evidence;
- the row's own example values ignored.

Your brief may carry lessons (`## 17 lessons`): each an earlier weak
test's bad example, why, and a good example, naming the file and the row
ids. Read them as part of this catalogue. A lesson has this form
(v0.9.8.1 R21; vid-verify's "Sweeps and lessons" writes it, no blank line
inside it):

```
## L-<n> · <UTC date> · from ROW-<id>
helpers: <the helper files it concerns, comma-separated, or none>
rules: <the REQ, RULE or ROW ids it concerns, comma-separated>
bad: <the weak test, one line>
why: <the wrong product it let pass>
good: <the strong form, one line>
```

### Mistakes that fail a right product

Each refused a product that kept its promise:

- guessing what the spec leaves open, where a question was due;
- another limit or guard that ends the case before the one tested: set
  every other one far away, and let the message say which one ended it;
- a set-up the product is right to refuse;
- a wait shorter than the product is allowed;
- counting the test's own traffic or files as the product's: mark what is
  the test's, or count before and after;
- expecting what a later decision changed.

### Setup

You own your step's setup, built through the shared harness contract:
fresh data builders, one test clock, readiness waits, never fixed sleeps.
One test clock drives dates, timers, queued delays and expiry alike; a
test that waits on time uses it or names its real-time bound in its test
argument; a clock that moves dates but not timers counts as two clocks. A
setup failure is reported as setup, never as the row failing. With the
product running, an outcome a fail-if of the row names (a refusal, a
status, an absence) is the row's promise, never a door on the way: the
test asserts it and fails on that assertion, never `setup:`; a check
that a prerequisite is there is set-up, never the row's evidence; the
run without the product (the skeleton's, before any product code
exists) is apart: there a test that reaches for the product still
reports setup. A change to the shared harness goes through the existing
harness route (`class=harness`). A test moves its time and puts fakes in
the place of outside services only through the doors its harness
contract offers (in a project whose ARCHITECTURE.md has `## What the
tests need`, the doors that section names); a test that needs a control
the harness does not offer asks for it, by the route its role already
has (a request to the test manager, or a question), and never builds a
door into the product itself. Starting state stays the fixture law's.

### Small test files (v0.9.8.1 R18)

A new test file holds one row, or up to 5 related rows (one rule's
cases, one screen's states). Your batch keeps its size: return several
files, each named by the stack's runner convention. Shared setup stays
in the harness and the one shared measure module, never copied into
each file, and a helper you add stays a public harness boundary. Setup
that two rows' tests both need belongs in the project's shared fixture
code, never in another row's test file; a row still cites one test file
(v0.9.8.1 R36).
Existing files are not split or moved. There is no size court.

### A row whose authority changed (v0.26.10.3 R3)

A row briefed as authority-changed or to confirm: *keep only when the changed clause is not one this row tests; when unsure, amend.*
"The test still passes" never confirms a row.

### Before you hand back

- **A check for "nothing is left" or "nothing was sent" has seen the harm once:**
  something is put there on purpose, and the check finds it.
- **Every expected value, wording and order has its source:** the row, the
  record or an answer. Without one it is a question. The failure names the
  harm, and what another row or item allows is no failure.
- **What you believe of a browser, a tool, a service or this machine, you have tried,**
  in a few lines apart from the product, before a test rests on it. What
  cannot be tried here is a question, or the test checks it first and
  stops with `setup:`.
- **The set-up has been run,** as far as the product goes. A test that
  stops in its set-up has not failed as it should, unless what is missing
  is what this ticket builds.
- **The set-up may come from an accepted test,** never the expected
  result, which comes from the row and is worked out apart from the
  product.
- **"Every" is every one:** each member of a list; where anything can be
  typed in, generated inputs and one fixed example.
- **Cases share one start of the product** where they can. A test that a
  part of the product can answer says `part: <modules>` in its argument,
  for quick runs while building.

### Carried over

**The boundary rule (R6), verbatim:** *A promise is proved at the
cheapest boundary that observes it: the HTTP harness for rules and
behaviour; the browser only for paint and operation; a crawler's,
worker's or webhook's own entry point for its process; never an
implementation-keyed test.*

#### The surface pass — one instrument, a file per screen (3.4, R7, R20; v0.9.8.1 R18)

The batch is `surface`: every surface row of the inventory (screen ×
state × auth state), briefed together. The product is the ledger's
surface instrument, written as a file per screen —
`tests/invariants/<surfaces file for the screen>`, named by the stack's
runner convention, its states together (a screen with more than 5 rows
split by state) — every file through the one shared measure module, one
load and one evaluation per state, and never a pins hook written by
anyone but this pass. Its inputs are read now, at
production time, never at collection time: the surface rows (kind,
subject, actor/state, marker, obligation with its `pins:`), the shell
rows' markers, the canvases' declarations for each state, the manifest,
and the measure module's contract (seed/extractors/README.md, "The
measure module"). Each file carries, as a table at its head, the row ids
it serves with their marker, state, actor and route — checks/inventory.sh
joins each row to its file by that table — and, per state, the
**literal set** the canvas declares: for the section root and for every
element carrying an identifier (`data-element="<role>"`) every property
the canvas declares on it, the content the canvas draws for the state,
the controls it draws. At collection the file reads nothing but itself,
the harness and design/ (the canvases, for the measure). Reading
design/ is not reading application source.

**One case per surface row, per engine the harness contract declares.**
Each case: sign in as the row's actor through the harness's actor door
(`anonymous` needs none); reach the state's fixture through the harness
(a fixture the harness lacks is the only legal deferral, below); load
the state's route ONCE through the measure module, handing it the
state's literal set — one navigation, one evaluate — and assert that it
answered only `ok` lines: every declared property of every identified
element equal (colours as colours, lengths as computed lengths), the
state's content present, no control drawn by a sibling state present —
the denominator being every control on the page outside the shell
(header, footer, primary navigation, identified by the shell rows'
markers), never the box the implementation labelled — no console error,
no `missing element`, no `missing marker`, no `status` other than the
page's own. **Then the row's pins hook**, on the SAME loaded page:
for each surface row the file declares a hook `pins_<marker>_<state>`
(marker and state with `-` and `/` as `_`) and this pass writes its
body — the row's `pins:` constraints asserted against the loaded page
and the harness's own fixture data, two or three assertions, no
navigation: "card count = page size" reads the page size the fixture
set; "salary shown when the record carries one" reads a fixture record
that carries one and one that does not. An empty hook fails the case
(`pins not authored`); a hook that navigates is a defect.

**A missing route, a 404 or a missing marker is a FAILING case**,
collected and red — never a deferral, never a skip. At init the
instrument is red against the empty scaffold (no route, no marker) and
that red is the proved-red stamp. A surface row may be deferred ONLY as
`owed: prerequisite — <a harness fixture the state needs and the
harness lacks: a provider capture, an external dataset>`, returned as
`unwritable: missing prerequisite`; "no route yet", "not built yet",
"marker missing" are red cases, and the par gate treats such a deferral
as unclassed. Every case id names the row id (the receipt joins cases
to rows by it); every failure names the row.

**Element identifiers (R20).** The instrument maps every identified
canvas element to the app element carrying the same identifier inside
the marker's section and compares EVERY property the canvas declares on
it — layout, spacing, type, colour, radius — in the same single
evaluate; the section root is mapped by its marker; an identifier the
page lacks is `missing element <marker>/<state>/<identifier>`, a failing
case by name; an identifier the page carries that the canvas does not
falls under the stray-control rule. Property count is not the cost —
navigation was; one load per state still. The pins hooks remain for the
constraints that are not paint. An element the designer drew without an
identifier is invisible to the instrument and visible only to the
fidelity grader; the join court reports it, and this pass does not
invent an identifier for it.

**A surface row added later** (a design round, an append) goes through
the standard rhythm exactly: (1) this pass regenerates its screen's file — table,
literal set, the new hook — committed as a free ledger addition and
observed red by a scoped run at that commit; (2) the row's law commit
stamps `proved-red: <that commit>`; (3) the code. Because the file
collects from its own table, the new case exists and runs at step (1).

**What the instrument does not claim.** The measure is against the
tenant the harness provisions; configuration the product provisions
differently outside the harness is a divergence row and a deploy-gate
check, not this file's. It compares declared values, never pixels; it
reads the first element carrying an identifier when the page repeats
one (the hook counts them); font-metric-dependent values are out of its
scope by the owner's ruling on the rendered class.

#### The journeys pass — paid per transition (3.5, R8)

The batch is `journeys`: every journey row, each carrying its narrative
and its `transitions:` list — one numbered item per transition, `<actor>
at <state> · <entry control> · <action> · <next state> · <observable
effect>`; an `(off_screen)` phase is in the narrative and is no
transition. **The authoring rule:** the test runs in the browser (the
harness's engine door), operates the real control for every transition,
and asserts the transition's effect; setup may reach the starting state
through the API or a fixture, and may never perform an action that is
itself a transition; a crawler, worker or webhook journey uses its own
real entry point (HTTP, the queue, the hook) and no browser. **A
`(process)` journey (v0.9.3 3.2)** enters at the product's inbound
boundary — the address it polls, the upload path, the webhook route —
with the external party played by the harness's fake (itself a derived
`difference` row), and asserts each stage's effect where the product
exposes it. **Every journey test and every `(process)` test carries the
harness contract's deployed-shape selector** (`deployed-selector:`,
v0.9.3 3.3): the close run's deployed pass is its receipt, with the
product's declared processes running and nothing inline. **The
shape:** one test per journey row, its steps named for the transitions
in the row's order — a step per numbered transition, each operating that
transition's entry control through the engine door and asserting its
observable effect — so the verdict pass can return one KEPT / BREACHED
per transition and the row-count completeness check applies per
transition. **The return rule:** a transition operated through the API,
a fixture or any door but the engine's is not a paid transition; a
journey whose transitions cannot all be reached returns `unwritable:
missing prerequisite — <the fixture or interface the harness lacks> —
paid at <slice/boundary>` for the missing ones — never a test that stops
early and cites the whole row, never a test that reaches a transition by
API and asserts its effect as if operated. A row's return is one line:
the test path and function when every transition is operated, the
`unwritable:` line otherwise.
