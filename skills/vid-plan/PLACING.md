# The place of a change in the plan

GitHub auto. A change to the spec is drafted together with its place in the plan. The door, the vid-fix skill's ticket-mode branch, sends here
from its step 2, for every verb that drafts through it, once the change is written in the working tree, uncommitted, and before its checks and
its review. What comes out: the plan block in a file, PLAN.md's lines and the planner's own rows, each only where the change needs it, and what
the draft's call takes of them.

**In GitHub manual** nothing of this goes into a draft: no plan block, no `--plan`, PLAN.md as HEAD holds it. The door says whose
the placing is there.

## The block

For new rows, the plan block as it will stand, in a file: the step each goes in, or a new step with its name, modules, lane and builds-on, and
its `needs` line, so `sh checks/planner.sh check` passes. Where a row goes:

- **A ticket's finding ruled `row`:** in that ticket's own step, never a new step: the open ticket never takes it, and the step's
  follow-up ticket carries it once the ticket merges; the `door:` line names the step.
- **Findings chosen at a stage's end, or a held row's follow-up,** where the `door:` line says `into a step of stage <M>, moved by the owner`: each in a step of that
  stage (a new one when none of it is planned yet), with a PLAN.md line `<row> | moved: STAGE-<M> A-NNN` each, the `A-NNN` the owner's answer that the draft holds.
- **A stage's finding:** in a step of that stage, but one chosen at its end where its `door:` line says; a production- or staging-owed row a difference
  brings, in a step of the next stage.
- **A re-cut of the stages:** each row whose stage changed moved out of its step into a step of its new stage (a new step when none fits).
- **A correction of the architecture:** a block only when a module a step names is renamed or gone. PLAN.md stays as it is.

## PLAN.md's lines, and the planner's own rows

- PLAN.md's standing lines when the change needs them, as a first stored entity needs its standing rehearsal.
- A pin added or moved that names a package: this draft carries its row, in vid-plan's form ("Pin rows"), with its step in the block, also when
  its lowest release moves.
- A version a `provides:` line names whose `vid-contract` block is in ARCHITECTURE.md: this draft carries its row, in vid-plan's form
  ("Provider rows"), with its step in the block, also when a block's examples change.

## What takes the block

| The change | The block goes |
|---|---|
| drafted with `sh checks/land.sh draft …` | `--plan <the block file>` on that call |
| a design round, its delta, or an add with a round in it | `--plan <the block file>` on `design-work.sh draft …`; until then it waits in the work copy, as `.vid/design/work/plan` |
| a correction of the architecture | `--plan <the block file>` on `sh checks/queue.sh ask decision …` |
| an incorporation, its work kept before the draft | `--plan <the block file>` on `sh checks/incorporate.sh work keep … --reached review`, then on the draft; the kept work lists it, and `work back` leaves it to be used again |

## Refused

The draft's dry run names every flag the draft adds to the plan: correct the block or the line, and draft again. A `provides` or `pin` flag among
them means the draft lacks a contract's or a package's row: write each (vid-plan's "Provider rows" and "Pin rows"), with its step in the plan
block, and draft again.
