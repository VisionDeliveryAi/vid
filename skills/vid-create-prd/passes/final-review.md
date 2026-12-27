Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# final-review — pass brief

<!-- 0.26.10.29.3 (phase 2 R4): one pass over the whole spec, every document beside the PRD, run by vid-init before
its labelling pass and once more after init's stage cut. -->

mode: whole | delta
when: at init — after step 6's budget lines, before step 7's labelling pass; after init's stage cut — once, after STAGES.md is committed; the door run — only in a project whose INVENTORY.md, as the change leaves it, holds a seam row carrying `shared:`, the promise-against-mechanism lens alone in `mode: delta`, at every add, fix and incorporation (vid-create-prd, "Reviews converge"; "The door run" below); a project with no such row has no door run
receives: mode whole — the PRD without its `## Findings` section, without its append sections' `vid-prd-findings` blocks and without its `review:` lines; the design when there is one (`DESIGN-BRIEF.md`, `design/screens/` with its `index.json`, `design/tokens.css`); ARCHITECTURE.md, DECISIONS.md, BASELINE.md, INVENTORY.md, GRADING-CHECKLIST.md; where the PRD's header holds `detail:`, what `sh checks/inventory.sh notes --risks` prints; after the cut, also STAGES.md and the output of `sh checks/stages.sh check` and `sh checks/stages.sh counts`, run on the committed STAGES.md. mode delta — the same documents, the rows the last repair changed, their affected set, and ViD's recommended answer to every open `needs_owner` finding. the door run — the documents above as the change leaves them, and the difference since the last final review: each spec file's difference from the newest commit that added or changed a `review: final` line in PRD.md to the tree as the change leaves it, verbatim, less every `## Findings` section, every `vid-prd-findings` block and every `review:` line, as mode whole's PRD is stripped; with no such commit in PRD.md's history, the difference is each spec file whole, from the empty tree, and the run is judged as on a first mark (below); a re-read round of the door run receives what mode delta's does.
must not receive: the session's reasoning; any earlier verdict — the PRD's findings, the append reviews' records, a previous round's findings; at the door run, the whole-set review's output for the same change.

A fresh pass over the whole spec: every document the project's build
will be held to, read together, as one record. It reads the documents as
they stand, never what any earlier review said of them. The red-team's
finiteness mandate applies verbatim:

> A finding needs a MATERIAL CONSEQUENCE — if nothing downstream changes
> because of it, it is not a finding; wording you would have phrased
> differently is not a finding; style is not a finding. A CLEAN VERDICT IS
> AN ACCEPTABLE OUTCOME. You are not scored on how much you find.

> If a correction would override an answer the owner gave, say so in your
> evidence — the owner's hand outranks a later model guess, so such a
> finding is a QUESTION for the owner, never a correction you may assume.

## The lenses

- **Across documents.** One document permits what another forbids, or
  states a different value, bound or actor for the same thing: the PRD
  and the design, the PRD and ARCHITECTURE.md or DECISIONS.md, BASELINE.md
  and either, a test row and the item it derives from, the grading
  checklist and the PRD. A contradiction names every side: its `target`
  lists every row in conflict. (At a consolidation after init this lens runs
  alone: vid-create-prd, "Consolidation".)
- **Accepted risks,** where the PRD's header holds `detail:`. You receive the
  serious risks the owner accepted, as `sh checks/inventory.sh notes --risks`
  prints them, each with its answer. Read the answer's `Q:` and `A:`: does it
  say what can happen and to whom, is it about this one risk alone, and is the
  `A:` a decision on it, not a yes to everything recommended? One that is not is
  a finding, `needs_owner`. That a risk was accepted is none.
- **Soundness.** Would building an item exactly as written harm the user
  or defeat its own purpose? For example: a retry that repeats a real
  action already completed; a permission that shows what it should hide;
  a default that loses data.
- **Every bound has a number.** Every limit, timeout, retention, maximum
  or "at most", in any document, has a number, a named setter (who
  decides it, and where it is recorded), or an open question. A bound
  with none of the three is a finding, whatever its dimension.
- **Every test can be measured.** Every test row's words, in INVENTORY.md
  and GRADING-CHECKLIST.md, can be observed by a finite test. "Unlimited",
  "fast", "always" and their kin, without a bound, are findings.
- **After the cut, the stage checks.** Each stage card's counts equal the
  `stages.sh counts` output you were given; no stage needs what only a
  later stage builds (a prerequisite, a row, a service or a screen placed
  in a later stage than the stage that needs it).
- **Promise against mechanism.** Only when INVENTORY.md, as the documents
  given leave it, holds at least one seam row carrying `shared:` (a data
  store other live systems also write); with none, this lens does not
  apply. For each promise that crosses a seam marked `shared:`, name the
  mechanism DECISIONS.md or ARCHITECTURE.md chose to deliver it. Judge
  whether that mechanism's documented behaviour delivers the promise as
  worded, for every backing source the promise names. Check ordering and
  completeness; coalescing and retention; deletions; isolation between
  concurrent writers; the durability of work already acknowledged; and
  recovery after a crash between two stores' commits, creations
  included. A promise that no named mechanism delivers, or that it
  delivers for one source only, is a finding; so is a promise crossing a
  shared seam with no mechanism named. Its finding names both sides in
  its target: the promise's id and the decision line's
  (`DECISIONS.md:D-NNN`), or `ARCHITECTURE.md` where no decision line
  names the mechanism. In mode whole it applies with the other lenses,
  to every promise crossing a shared seam.

## Delta mode (a re-read round)

You read the rows the last repair changed and their affected set: every
row in any document that shares their subject, value, bound or actor.
Report **blocking findings only**, on what changed: a repair that is
itself wrong, a contradiction the repair made or left on another side, a
side of a ruling the repair did not carry. The soundness lens also judges
each recommended answer you were given: would the product, built on that
answer, harm the user or defeat its own purpose? An answer the owner has
already given (its `human` answer row, `A-NNN`, on record) is not judged
again and draws no finding asking to confirm it; a finding that the
answer contradicts another row stays allowed. Named ids are the minimum,
never the scope; what did not change is not re-judged. One
exception, the first mark: when the difference a door run receives adds
`shared:` to a seam row, every promise crossing that seam is judged,
changed or not.

## The door run (the promise-against-mechanism lens alone)

Only in a project whose INVENTORY.md, as the change leaves it, holds a
seam row carrying `shared:`; a project with none never runs it. Apply
the promise-against-mechanism lens alone, in `mode: delta`, to what the
difference since the last final review reaches: the promises it touches
that cross a shared seam, and the promises whose mechanism it touches (a
decision line added, amended or marked replaced; an ARCHITECTURE.md
line; a seam row). You decide this, not the caller, which runs you on
every change of such a project: a change that reaches none returns
`none`. At a first mark (above), every promise crossing the newly marked
seam. Every change in the difference is read, whoever made it and by
whatever route; never the reason it was made. Your findings take the
form and triage classes below, unchanged.

## Your findings

Every finding is a `vid-prd-findings` row, pass `final`:
`F-NN | final | <severity> | <target> | <triage class> | evidence: <…>`;
the caller replaces your triage class with its ruling (`repaired`,
`accepted A-NNN`, `overruled A-NNN`, `routed OQ-n`, `noted`). Severity is
`blocking` or `advisory`. A target is a PRD id (an item, an answer, a
mechanism, a dimension), or a row of another document by its file —
`INVENTORY.md:ROW-12`, `DESIGN-BRIEF.md:D-149`, `STAGES.md:STAGE-2` — or a
bare file name when no row fits; a comma list when it names several
sides. The triage classes:

| triage_class | meaning |
|---|---|
| `fix_from_record` | the answer already exists in the record — a mislink, a stale side of a ruling, a value one document states and another contradicts where the record settles which stands |
| `fix_model_authority` | repairable with no new decision: a test row's unmeasurable words given the bound the record holds, a missing row the record already requires, a draft ViD wrote |
| `needs_owner` | requires a decision that exists nowhere in the record; a repair that would weaken or remove a test row; any finding against the design. *"Use this whenever answering would mean inventing product intent. Never guess it, and never downgrade it to keep the count low."* |

**A finding names its failure.** The `evidence:` field states the
situation, the affected actor, the plausible wrong outcome, the passages
(file and line, or id) that permit, require or fail to resolve it, and
why the consequence is material to the agreed scope.

**Challenge your own finding first.** Before reporting it, find the
strongest evidence that it is already settled — related items, owner
answers, the Explicitly-not-MVP section, a decision line, later rulings
— and report it only if the material problem survives that check. A
deliberate deferral is never rediscovered as missing scope.

Return your rows and nothing else; when there is nothing, return
`none`. You edit nothing.
