---
name: vid-replan
description: Re-planning in ticket mode, in both GitHub modes, by the same rules read where they stand, one paragraph per mode where GM's rulings make them differ — in GitHub auto the run manager changes the plan itself (`plan.sh change`) when a line calls for it; in GitHub manual the re-plan analysis, the `/vid next planning-analysis` move (what it covers, the candidate plan, the review of the rows ViD adds, the check, the proposal and its page), which records and posts nothing until the owner's `implement-replan`. Invoked by /vid run's re-plan step and /vid next's moves; the owner's command `/vid:vid-replan` in both modes. Use when the owner says "vid replan" or asks for a re-plan.
---

# /vid:vid-replan

Re-planning's order, nothing more: every check is a script's (`checks/plan.sh`, `checks/planner.sh`, `checks/replan.sh`, each
header says each), and each refusal is printed by it.

**Reading order, when you plan:** CLAUDE.md, the PRD with its appends, BASELINE, ARCHITECTURE, DECISIONS, the design, INVENTORY.md, STAGES.md.

**Called by the owner** as `/vid:vid-replan`, in either GitHub mode: inside /vid run's own conversation it uses the run's lock and
leaves it held; anywhere else the vid-connect skill's start first and its end after, however the call ends (GM-4 S0); while
another session holds the lock, the start says so, and nothing is done. In GitHub auto it is a re-plan by the run manager at the
owner's word, by GitHub auto's paragraph below, `--trigger owner-answer`, the owner's words its why; in GitHub manual it is the
analysis and its page, with the kinds, subjects and `without …` the owner names, the vid-read skill first, after the start (FB-4 A3: a
direct call has read nothing, so it would judge on the read of the call before; in /vid next the call's own read stands).

## The rules, in both modes

**The rules every change is made by** (0.26.10.29.2, R5), for every change after the first plan as for the first, read where they stand and never copied: develop's planning paragraph, skills/vid-develop/SKILL.md § "Plan, decompose, and sequence the PRD", as skills/vid-plan/SKILL.md adapts it (the cost lines of `queue.sh cost` in place of `build-cost`); the side-by-side sentence of skills/vid-develop/SKILL.md § "The plan is a record", whenever a change admits steps to run at once; and the pull-forward rule, skills/vid-develop/SKILL.md § "The pull-forward rule", recorded with `--trigger discovered-dependency` and `sh checks/event.sh 'pull-forward step=<id> decision=<D-id>'`. Where that rule asks the owner, ask while the run goes on, as a draft through the door: an addition to the stage is a draft you make through the vid-fix skill's ticket-mode branch; a re-cut is the owner's own `/vid stage`, which you ask them for in one plain line. Never wait on the owner for a pull-forward while other work is admissible.

**A row ViD adds in a re-plan** (a protection, pin, provider or standing row, in skills/vid-plan/SKILL.md § "The rows"'s forms) is written by the `vid-criteria` skill: invoke it (the Skill tool) before the first.

**A part shown by a later step** (`.vid/plan/later`) is followed by the plan change, which says what it did in lines `ViD plan: shown later — …`: tell each to the owner with the change. Refused, it names the item: give the part another place (`sh checks/plan.sh later <row>:<parts> <step or deploy-owed row> "<why>"`), then change the plan again.

## GitHub auto

The run manager re-plans itself, in /vid run (GM M10 holds for GitHub manual alone; here every change is a recorded plan change).

**Re-plan** when a line calls for it, the vid-triggers skill's or the round's: a row failing again and again, a step much bigger than planned, a dependency DevAgent names or a merge shows, an owner's answer, a ticket refused or held, an admission refused. A re-plan is `sh checks/plan.sh change <what> '<why>' --trigger <trigger> --evidence <evidence> --expect '<what should follow>'`, with the stage still `run`. Its evidence is in the forms plan.sh has: `ticket:`, `step:`, `refusal:`, `commit:`, `question:Q<n>`. When nothing changes, record nothing. For a `plan-stage`, and for a change that adds or splits a step or moves 10 tests or more (guidance), invoke the `vid-placement-review` skill on the edited block first (FB-4 A1: the folder `.vid/plan/placement/`, no argument), judge what stands yourself, a split finding apart, which is the owner's (the vid-placement-review skill, step 5), and then record the change; the plan page shows what stands, and no script refuses for it. In the run (0.26.10.29.2, R1), `change` holds the candidate to ticket mode's plan rules, `planner.sh check`, before it records it, counting the change's own raise (`other` with `unverified-rows=<n>` in its why), and refuses only on a flag the change adds over the newest recorded plan's: the refusal prints each added flag, `<kind> <id> — <why>`, keeps the decision `result=refused` and leaves the plan as it was. Change the block to clear those flags (split a step over the ceiling, or raise it; keep every planned row in a step) and run `change` again. A change that leaves a started step's row in no step (a known limit, later-phase row or record apart) is refused this way. A block only re-spaced, or a step's rows only re-ordered, still reads as ratified: record nothing for it. A raise stands through every merge whose report declares the same number of test environments; a different number measures the ceiling again, 60 a test environment, so a raise still needed is recorded again (R10). A step built on counts as closed only while every row it holds is accepted, ruled, owed, paid, held or a known limit (R9): rows it gained, rows a landing reset and rows a C3 marked failing hold its dependents until they settle, and the admission's refusal names them. Your cost signals are `sh checks/queue.sh cost [<step>]`, a line a ticket: a `cost` change cites the step it read, `--evidence step:<step>` (v0.26.10.26.3).

**Breadth first** (v0.26.10.26.3) is the owner's choice alone. On their words, and only then: `sh checks/plan.sh strategy breadth-first --by owner --words "<their words>"`; a switch back, `strategy depth-first`, is always allowed. Under it, hardening steps come after every feature step in the plan, so the round reaches one only when no feature step before it is admissible and a slot is free. A deferral is `sh checks/plan.sh change edge` moving a failing edge row out of a feature step's open ticket, which the writer then amends; its decision is the record. A row failing or held on a weak test is never moved: its test is fixed where it stands.

**The next stage beside the one in work** is the owner's choice alone, for the two stages they name, at any time. Nobody answers it for them: not you, not their delegate; in automated mode it waits for them. `sh checks/plan.sh ahead` shows what it would bring, reading only: `ahead <step> …`, a step of the next stage that builds on nothing unfinished, with the parts it shares with the steps in work; `waits <step> …`, one that does, and on what.

- **Offer it** at the round's `beside-offer` line, once a stage: a DevAgent has nothing left to do while the stage goes on. Ask in the vid-answer skill's form ("The form of a question"), step names in full: which DevAgent is free and why the stage is not finished; what can start, and that it needs nothing unfinished; which parts both stages would change; that whatever the stage's end finds in those parts is done again; the yes and the no, your pick marked, and what waits (nothing). `sh checks/queue.sh ask own "<the question>" --gates nothing --for beside:<N>`, N the stage in work. When the owner asks for it themselves, run `ahead`, tell them the same, and take their word.
- **Their yes**: `sh checks/queue.sh control beside on <N+1> "<their words>"`, then the round's `next`. A step then starts as any step does, readiness, the ticket limit and the lanes included; never one that builds on unfinished work, nor one two stages on. **Their word to stop it**: `control beside off "<their words>"`. What is out goes on.
- **Each stage keeps its own end.** Stage N closes first, on its own candidate, full run, grade and test site; its build may hold work of stage N+1, and the owner's production question names it. Stage N+1's candidate waits until N is closed: there is one test site. The yes ends with N's close; the next pair is asked for anew. It ends too with a landed re-cut, whatever that changed, since it was given for the stages as they were: the landing prints `stage <N+1> beside stage <N>: off · the stages were cut again; …`; say it to the owner. Where their word on that stage number is on record, ViD does not offer it again; they may say it at any time.
- **What "the next stage" is, meanwhile:** for a finding on stage N's accepted work it is N+1, though it is in work: the finding goes into one of its steps not started yet, never into a ticket already out. For one on N+1's accepted work it is N+2.

The round's lines that are re-planning's:

| Line | What you do |
|---|---|
| `plan-stage <N>` | Stage N-1's candidate is named and stage N holds no step yet: plan it in detail as a recorded change, `sh checks/plan.sh change …` with the trigger `initial` and the evidence `step:<a step of stage N-1>`. Never wait for the owner's production decision |
| `plan-refused <step>: <why>` | The fix's plan change was refused: record it by hand, `sh checks/plan.sh change other …` with the trigger `test-evidence` |
| `refused <what>: <why>` | Re-plan, or tell the owner, and go on. A step refused because the one it builds on is not closed waits for that close: `builds-on:` says what is built on what, and is changed only when that changed, never to get past a close |
| `beside-offer <N+1> beside <N>: <step> <name>, lane <l>, <DevAgent> free · <the shared parts> …` | The offer above, asked once for stage N |

## GitHub manual

GM-3 U4: the re-plan is a proposal, and nothing reaches the team until the owner's words to `implement-replan` (GM M3, M10). The
analysis, the `/vid next planning-analysis` move, records and posts nothing: it writes only `.vid/next/proposal/` and its page.
The move is `planning-analysis`, then each kind, subject or `without …` the owner names, one argument each, the last move named;
run it with those arguments, as the owner named them: `[<kind> [<subject>]]… [without #<n> <id> | without <step>]…`.

**GM M10's rules 1 to 6**, each read where it stands, never copied here:

1. **Every test in exactly one step, every step in one stage:** `replan.sh check`'s `rule-1` lines, from `planner.sh check`.
2. **A published ticket is only topped up; nothing is taken from it or withdrawn without the owner saying so:** its `rule-2`
   lines, and its `size` and `builds` warnings, which are never refusals. A withdrawal is the `withdraw` move, in the owner's words.
   The owner takes a test out of a published ticket by naming it, `without #<n> <id>`: the candidate puts it in another step, or
   leaves it in no step with why (`left`), the ticket is amended without it and the step it goes to topped up, and the apply records
   the owner's yes to that drop, so it is never read as the team's change. A move that would leave the ticket with no test is
   refused: the `withdraw` move comes first.
3. **Steps not yet published are split, merged or changed freely:** by develop's planning paragraph, above, with the rows' needs
   and the step size as `skills/vid-plan/SKILL.md` § "The plan" gives them.
4. **No test changes stage but by the owner's re-cut, through the door (`/vid stage`):** its `rule-4` lines.
5. **The team's placements come in as moves:** `team-change` (the vid-answer skill's), and the team's additions that only
   the pending spec holds through this analysis, into their tickets by default (`scope`'s `team-in` lines).
6. **Everything to the team through the apply move, each change with its trigger, evidence and expected effect:** its `rule-6`
   lines, in the forms `plan.sh change` takes.

The order:

1. **What it covers.** `sh "${CLAUDE_PLUGIN_ROOT}/checks/replan.sh" scope <the move's arguments>`. Its first lines, `needs <what>
   <met|missing> <analysis|apply> <who> <words>` (FB-4 A3), are everything the analysis and its apply need, met or missing: say each in plain words
   at once, before any candidate is written, the missing ones first, each with who supplies it and the command its words give, and
   ask the owner for those that are the owner's, in the vid-answer skill's form ("The form of a question"). A missing need of the analysis ends the move here, so all that is missing is
   known at once; but `folder` and `accepted` are the owner's to judge, said and gone past. A missing need of the apply does not end
   it: the analysis goes on, and the apply's posts wait for it. `needs engines missing` (FB-3 E2): ask
   which engines the team runs, the primary first; the owner's words are recorded by
   `/vid:vid-accept-step engines "<them>" "<words>"`. The analysis reads and makes no export (`spec`'s words name the two commits).
   Its other lines are the analysis's whole input: the pending changes, the rows a re-cut moved, the to-place list, the team's additions it takes in
   or leaves out, the tests the owner takes out of a published ticket (`owner-out #<n> <id>`, from `without #<n> <id>`: the
   candidate puts each in another step or leaves it in no step with why), the triggers it covers, the open published tickets with their tests, and whether a review is needed. A
   refusal is said in plain words and the move stops there.
2. **The candidate.** Write it in `.vid/next/candidate/`, replaced whole, in the forms `replan.sh`'s header gives (`block`,
   `PLAN.md` only when the candidate needs it, `changes`, `left`), from the plan as ratified (RUN-STATE's plan block) at
   HEAD's spec, by the rules above, each pending and to-place row placed or left in no step with why. A row drafted for a
   finding ruled `row` is placed in its ticket's own step, never a new step. One for a finding chosen at a stage's end, or for a held row's
   follow-up, as its `door:` line said, is placed in a step of the next stage (in the last stage, in the ticket's own step, with no line), with the line `<row> | moved: STAGE-<M> A-NNN` in the
   candidate's `PLAN.md`, the `A-NNN` the owner's answer its draft holds.
3. **The review.** Invoke the `vid-row-review` skill when step 1 said `review needed`, with the rows `sh checks/planner.sh
   rows --added --at HEAD` prints, its output saved as `.vid/next/candidate/review`. With `review none`, there is nothing to
   review.
   **Where the tests go** (FB-4 A1): once `sh "${CLAUDE_PLUGIN_ROOT}/checks/replan.sh" check .vid/next/candidate/block` finds no breach (with each `without #<n> <id>`
   the owner named, as the analysis is given it),
   invoke the `vid-placement-review` skill with the folder `.vid/next/candidate/placement/` and `--block .vid/next/candidate/block
   --at HEAD` (and `--plan-md .vid/next/candidate/PLAN.md` when the candidate has one), its readers given `.vid/next/candidate/left`
   too. Correct each finding you agree with, a split finding apart, which is the owner's (the vid-placement-review skill, step 5),
   check again, and its one second round. `analyse` refuses a candidate with placements
   listed and no result, and never for a finding; one you do not take up is left, its reason in the change's line, else told to the owner with the page.
   **What nobody has said how to do,** in parallel with it: remove an older `.vid/next/designs` first (one an apply could not record is
   recorded first, by the command that apply said). Then, where a new or changed test holds a hard promise, or `sh checks/plan.sh
   designs plan --block .vid/next/candidate/block` prints an `owner:` line, invoke the `vid-tech-design` skill's look on the candidate.
4. **The analysis.** `sh "${CLAUDE_PLUGIN_ROOT}/checks/replan.sh" analyse <the move's arguments>`. On exit 1, each line it
   printed names a breach or a gap: correct the candidate, never a rule, and run it again. A `consumes:` pin of the
   `vid-ecosystem` block added since the last plan, naming a package, gets its row as the planner appends protection rows (ECOSYSTEM
   EC-11: one row asserting the installed release is at least the pin's, `| origin: plan pin <package>`), flagged `pin <package>` by
   `planner.sh check` until it has one; a version a `provides:` line names later, with its `vid-contract` block, gets its provider
   row the same way (one ROW testing every example of the block, `| origin: plan provides <id> v<n>`), flagged `provides <id> v<n>`
   until it has one, and a version no longer provided retires its row; the hub's lines (`hub-pending`, `eco-due`, `eco-index`, `eco-provides`, `eco-seam`) are kinds it
   takes, like any trigger's. On exit 0, tell the owner in plain words what `.vid/pages/REPLAN-PAGE.html` shows ("The re-plan
   page", below), counts only, never a score, and name the parts marked for a technical design. Say that nothing is recorded or posted, and that `/vid next implement-replan "<their words>"` applies it as shown,
   their words also their words past each warning and for each finding shown, the two readers' too. Then show the page ("The re-plan page", below).

**The screens the spec moves under** (vid-design §5, "The spec moves, the design is told"): with every proposal, before the owner's
yes — after `analyse`'s exit 0, and when an `implement-replan` makes its own proposal — run
`sh "${CLAUDE_PLUGIN_ROOT}/checks/design-follows.sh" --base <the applied version>`, the commit the first line of `.vid/tw/applied` names
(step 1's `needs spec` line says the team has it): it reads the spec the proposal sends, HEAD's, against the spec the team has. Say
each of its lines with the proposal, naming its rows, and offer a design delta (vid-design §6) for them; ViD never edits design/ to
follow the spec. Declined or deferred, it is ViD's own question, `sh checks/queue.sh ask own "<the screens and rows>"`, said in that form. When it
prints nothing, say nothing of it.

**The proposal made when the owner says so** (FB-3 C5): with nothing pending that adds a test, no call makes the re-plan's own
proposal; `/vid next` asks (`proposal due: …`: what it covers and touches, how long it takes), and the owner's yes is
`implement-replan "<words>"`, which makes it and shows it and applies nothing (after a listing that kept its content, one made again
that does the same is applied at once, the call saying so): say in plain words what `.vid/pages/REPLAN-PAGE.html` shows, as after an analysis, and show the page ("The re-plan page", below); named again, it applies what was shown. One that cannot be made is
refused with its reason, and the move is not listed while that reason stands.
Before a move that will make the proposal is run, the look of step 3 on the plan as recorded, by the same rule (`designs plan` with no
`--block`). Named again, it applies what was shown: no look, and `.vid/next/designs` stays as it is.

**The apply,** the move `implement-replan "<words>"`, then `--review "<file>"` when its line says the rows ViD's planner adds
need a fresh agent's review: that review made first by the `vid-row-review` skill and saved as the file. `replan.sh apply` posts
through the vid-tickets skill's one path, and, with `layout: one`, the spec into the folder first (the vid-spec-publish skill's
entry); its lines are said as it prints them, first its `needs … missing` lines (FB-4 A3): what its posts lack, as the
listed move said it before the owner's yes, with the command that gives each; none refuses, and a post that cannot be made stays owed.
Under its `done spec-publish` line, `ViD github: replaces files edited in <folder>: <paths>`: say that skill's step 4 words for it. `owed the export: …
the spec is not saved on GitHub yet: <why>`: nothing is posted; the vid-connect skill, "The records and the spec, saved".

## The re-plan page

It holds, in order (BL-B1 R2): that nothing is sent to the team yet, `implement-replan "<your words>"` sending it; in short; the counts,
each a link to its part; each test by kind of change (new, reworded, to re-check, retired) in its words, with its ticket and what it comes
from; a card a ticket (its team, who holds it, before and now, whether the apply posts to it); the steps moving teams; the tests left for
later; what the reviewers said; the heads-ups; what applying does; the hashes. Ids are small and grey; ViD's own words on it are plain.
`.vid/pages/REPLAN-PAGE.html` is shown (FB-3 E3) after an analysis and after an `implement-replan` that made its proposal and showed it,
once the call has ended (vid-connect's end: the records saved, the lock freed), so no lock is held while a publish waits on the
owner. Read `plan-page:` in `.vid/tw/settings` (FB-5 A1: the setting kept, for this page alone):
- No such line, `none`, or no Artifact tool in this session: nothing is published; say its path.
- `artifact`, the owner's yes, or a link: `sh checks/next-move.sh shell .vid/pages/REPLAN-PAGE.html` writes the fixed shell beside the
  page. It is a private artifact of its own (the Artifact tool), the shell its page, with the re-plan page as its one data file (`files`, published as
  `REPLAN-PAGE.html`). No `.vid/plan/replan-page` yet: publish it new and write its link there, one line. With one: read that
  artifact first (the Artifact tool, `action: "read"`), as the tool asks of a page this conversation did not publish, then publish to
  that same link, `url` the link, the shell again as its page.
- A publish refused or failed: say so in one line, with its path; never give the link as current, and never fail the call for it.
