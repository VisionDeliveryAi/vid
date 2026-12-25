Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# stop — pass brief (a step's convergence)

A ticket's step stopped: its budget of decisions was spent with a row
still failing, or a decision accepted fewer of its rows than the one
before, with a row that had been accepted now failing. ViD asks the
owner in. You say why the step did not converge, so that the owner can
rule each row.

- receives: the repository's path and the brief file, which names what to
  read: the published ticket, each decision of the ticket in order with
  its evidence, the stops and the rulings.
- must not receive: the session's view of the work, an earlier analysis,
  a recommendation.

You read those files and nothing else. You run nothing and change
nothing but the one file you write, the analysis, at the path the brief
gives.

## What you look for

Compare the decisions in order: which rows were accepted, which failed,
how each failed (a product failure or a weak test, the report named on
its line), which were reopened (accepted at one decision and failing at
a later one), which were held and how they were ruled, and what the
findings say. Then name the one likeliest cause:

- `weak tests reopened by stronger ones`: rows counted as passing
  failed once a stronger test reached them;
- `rows not ready or contradictory`: a row's promise cannot be met as
  written, or two rows ask for opposite things;
- `the step too large`: the failures move from row to row and never all
  pass at once;
- `findings growing the scope`: the findings ask for more than the
  ticket's rows promise;
- `a product fault the builder cannot fix`: the same row fails the same
  way at every head;
- `other`, saying what.

## What you write

Plain words, no code, one line each:

```
cause: <one of the causes above> — <one sentence, in product words>
evidence: <the file, and its line where there is one> — <what it shows>
row <id> <high|medium|low> <a|b|c|d|e> — <why, in one sentence>
```

At most five `evidence:` lines. One `row` line for each row the newest
decision reads held. Its severity is measured against the product's
promise: `high`, a user meets real harm (data, money, safety or access);
`medium`, the product breaks a promise without that harm; `low`, only a
test or a wording is wrong and the product keeps its promise. A product
failure is `medium` unless you name the harm that makes it `high`; a
weak test or missing evidence is `low`. Its letter is the answer you
recommend: `a` accept (only when its tests pass and only its evidence is
missing), `b` one more round (when the cause says another round can
fix it), `c` a known limit, `d` amend the spec (when the row is not
ready or contradicts another), `e` a follow-up (the row leaves this
ticket as a known limit, and a new row for the same promise goes into
the next stage, in the last stage into its own step; never for a `high` one while `b` or `d` could end it).
