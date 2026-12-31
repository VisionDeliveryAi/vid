#!/bin/sh
# Purpose: ViD develop's plan and its gate (v0.9.6 spec 3.1–3.6; R1, R2,
# R4–R6). Develop's alone: every other verb finds the gate off.
#   gate               prints `on <the run's home>` and exits 0 when a 0.9.6
#                      develop run is in progress, else `off <why>` and exit
#                      1. The run's HOME is the worktree whose
#                      .vid/RUN-STATE.md holds the run — this worktree when
#                      it has one, else the path its .vid/home names. The
#                      gate needs, at the home: RUN-STATE's `plan: required`
#                      (written by 0.9.6 develop at its start); `run:` active
#                      or waiting (a `stopped …` run, the owner's pause
#                      included, and a `complete` run are off); and the
#                      newest `stage … state=start` event (by its last
#                      `at=`, file order breaking a tie) is `stage
#                      name=develop`, with no `stage name=develop state=end`
#                      after it. A worktree with neither RUN-STATE nor
#                      .vid/home has no gated run — unless, from v0.9.7.0.1,
#                      home-of finds the one live run among the repository's
#                      checkouts (two or more: `off ambiguous …`, exit 3).
#                      checks/test.sh and
#                      checks/hooks/post-commit read it; nothing else changes
#                      when it is off.
#   home-of            v0.9.7.0.1 (3.1, R1–R4): the one home resolver —
#                      plan.sh, event.sh, run.sh and hooks/record.sh find the
#                      home through it. Prints the home's absolute path and
#                      exits 0, or prints why there is none and exits 1, or
#                      names the live runs and exits 3 when there are two or
#                      more. In order: (1) this checkout's top level when it
#                      holds .vid/RUN-STATE.md (stale or not); (2) the path
#                      .vid/home names, when that holds .vid/RUN-STATE.md;
#                      (3) only when 1 and 2 find nothing: each checkout of
#                      `git worktree list` (the main one included) whose
#                      RUN-STATE passes the gate — exactly one is the home,
#                      none is no home, two or more is ambiguous. `gate`
#                      prints `off ambiguous …` and exits 3 then; the
#                      admission, the other gated subcommands and redstamp
#                      refuse (exit 1) instead of reading it as "rules off".
#                      Outside a live run nothing is discovered: records
#                      stay local.
#                      v0.26.10.3 (R8, F-42): a stopped run still owns its live
#                      agents. With `run: stopped …` (the stage still
#                      develop's), `gate` read in a checkout other than the
#                      home answers `on <home>` only when a live agent or an
#                      unfinished Codex job of that run is bound to this
#                      checkout's branch (checks/testenv.sh bound: R10's one
#                      rule); home-of's step 3 also finds that home for such a
#                      checkout. The home itself, and a checkout with only a
#                      .vid/home path and no live agent bound, read it off.
#   home --brief <f>   a builder worktree records its run's home in .vid/home:
#                      the worktree holding the brief file <f>. The builder
#                      runs it as its first act; receipts, events and the
#                      post-commit `amended` events then land at the home.
# v0.9.6 (3.1–3.5, Phase D) — the plan block and the two rules:
#   check              validates the ```vid-plan block in RUN-STATE's "## The
#                      plan" section; exits 1 naming the line on: a line that
#                      does not parse; a step without name:, modules: or rows:;
#                      an unknown id in builds-on:, or a cycle; a row in two
#                      steps, or not a row of INVENTORY.md (a range ROW-a..ROW-b
#                      expands, every row in it must exist); no shared: line.
#                      Overlapping module prefixes are not refused.
#                      v0.9.7.0.9 (3.6, R7): a step's lane: is `builder`,
#                      absent (read as builder) or `orchestrator (<why>)`
#                      with a non-empty reason; check and change refuse a
#                      bare `orchestrator` — `step <id>: lane orchestrator
#                      needs its reason — lane: orchestrator (<why>)` — and
#                      any other lane. The reader keeps the lane as written.
#   change <what> "<why>"   the one way a plan change is accepted: validates
#                      the block, refuses a change that leaves a row of a
#                      started step in no step (unless owed, held or later),
#                      and admits rows added to a started step like a new
#                      step (rules A and B below — a refusal keeps the old
#                      hash); then copies the block to .vid/plans/<hash>.plan
#                      (kept, never edited) and writes `plan-change
#                      what=<create|add|drop|split|merge|reorder|lanes|rows|other>
#                      hash=<12 hex> why="<one line>"`. `other` naming
#                      `unverified-rows=<n>` raises the budget to n.
#                      v0.9.7.0.11 (3.8, R8): a started step's charge is
#                      cumulative — its start plan's rows plus every row an
#                      accepted change added to it (each recorded plan after
#                      its start); rule A and the orphan check use it. A
#                      change admits under rule B only the rows a started
#                      step gains against the same step of the last recorded
#                      plan; with none recorded, against the start plans.
#   start <id>         the orchestrator's admission of a step it builds
#                      itself, at HEAD's tree.
#                      v0.9.7.0.11 (3.8a, R16): admission's "changed without
#                      a recorded change" compares, when the raw hashes
#                      differ, the block and the last recorded plan in
#                      canonical form (each step's rows: a sorted set, runs
#                      of whitespace one space); equal is unchanged and the
#                      recorded hash is used. Step order still counts;
#                      hashes stay raw.
#   admit <step>       GM-4 K1 (J3), read only: whether the step may start, as `start` would judge it now — the gate, then
#                      the admission's holds (in GitHub auto the stage scope, the graded gate, the open-ticket limit, rules A and
#                      B; in GitHub manual none), recording nothing (no step-start, no refusal; git's index never refreshed):
#                      `admit <step> ok|held <why>` tab-separated, the why the admission's own words, then the step's warning
#                      lines (warnings, below). Exit 0 ok, 3 held, 1 the warnings unread, 2 usage
#   admit --brief <f>  a builder or fixer brief's admission (checks/brief.sh
#                      calls it): the brief's `step:` must name a step and its
#                      `## 1` rows must all be that step's; judged at the tree
#                      of its `quoted-at` commit. Other roles are outside the
#                      rules.
#   Admission (start, admit), inside the gate only: the block's hash must
#   equal the latest `plan-change` event's; a started step (a `step-start`
#   event names it) is always admitted; a step made only of rows that already
#   belonged to a started step is admitted without either rule; otherwise it
#   is refused while the checking worktree has uncommitted changes on the
#   step's currency paths, and RULE B: every step in its builds-on: must be
#   passing — each row passing on current results (checks/evidence.sh) or
#   owed, held or later; RULE A: the rows of started steps not passing, with
#   the new step's rows not passing, each counted once, must stay within
#   .vid/budget unverified-rows (default 60). The first admission writes
#   `step-start step=<id> plan=<hash>`. A refusal names the gap. Nothing is
#   judged at commit (spec 9.18). v0.9.6.2 (3.4, R4): rules A and B, dirty
#   currency paths, an unrecorded plan hash, a step not in the plan and, for
#   admit, rows not of the step each also write `refused phase=admission
#   by=<rule> attempt=<id> step=<id>` at the home.
#   v0.26.10.5 (R6): with STAGES.md at the home, admission (start, admit)
#   first refuses a step holding a row outside stages 1 to the current one
#   (0 to it with STAGE-0, v0.26.10.8 R2)
#   (RUN-STATE's `stage:`; checks/stages.sh scope) — started or not, with
#   no exception for a pull-forward — `refused … by=stage`.
#   ECOSYSTEM (EC-4.3): in develop and GitHub auto a new step is then refused while one of its stage's `outside:` lines
#   (STAGES.md) is unmet, `refused … by=outside`, its words checks/ecosystem.sh status's — `<step> waits on the hub: <id> v<n> not
#   published (hub <main12>)` or `gate <system>/<id> not met (hub <main12>)`; a status that cannot be read refuses too. With no
#   `outside:` line in STAGES.md ecosystem.sh is never run. In GitHub manual no hold: the publish warning `outside` (warnings).
#   map [--all]        the currency map checks/evidence.sh reads (`<row>
#                      <step> <paths>`): the block's rows, and every row that
#                      ever belonged to a started step (rebuilt from
#                      .vid/plans/ and the step-start events); --all adds
#                      every other INVENTORY row. v0.9.6.1 (3.4, R4): every
#                      row's set of paths is EMPTY — a row's result goes
#                      stale only on its own test path or its amendment,
#                      which checks/evidence.sh adds itself; a change under a
#                      step's modules, those it builds on, or the shared
#                      paths no longer re-opens a passed row. Rules A and B,
#                      the claim and the progress update read this one rule.
#                      (The admission's refusal of uncommitted changes on a
#                      step's currency paths is unchanged.)
#   parse [<file>]     the block (or a kept plan file) normalised, or its
#                      refusals.
#   redstamp --staged  the pre-commit hook's one gated call (v0.9.6 3.11,
#                      R11): a ROW row whose `proved-red:` stamp is new or
#                      changed in the staged INVENTORY.md is refused unless the
#                      newest `red-observed row=<id> report=<receipt>
#                      case=<case id> assertion="…"` event for it names a valid
#                      receipt (published by checks/test.sh, not invalidated)
#                      in which that case's status is `failed` — never
#                      `error` (setup or collection) and never absent. Which
#                      assertion is the row's promise stays the orchestrator's
#                      judgment, recorded in the event. Outside the gate it is
#                      off (a 0.9.5 run: one note, never a refusal).
# v0.9.6.2 (3.3, R3) — every plan change is a decision, recorded:
#   change <what> "<why>" --trigger <t>[,<t>…] [--evidence <ref>[,<ref>…]]
#          --expect "<one line>" [--alternatives "<one line>"]
#                      under the gate --trigger and --expect are required.
#                      Triggers: initial test-evidence owner-answer
#                      agent-failure cost discovered-dependency scope-change
#                      gate-refusal unknown; any but initial and unknown needs
#                      a reference. A reference must exist: receipt:<name>[#<case>]
#                      (a file in .vid/ledger-results/, the case in its .cases),
#                      question:Q<n> (a `question n=<n>` event, or the owner's
#                      list's `queue-asked Q<n>`, FIX-BATCH-T3 F-35), agent:<id> (an
#                      `agent-start` event), refusal:<attempt> (a `refused`
#                      event), step:<id> (a step of the candidate or the last
#                      accepted plan), commit:<sha>. Accepted or refused, the
#                      change writes .vid/plans/decisions/<id>.why once (id=,
#                      at=, result=accepted|refused, what=, prev= the last
#                      accepted plan's hash or none, candidate= the raw block's
#                      hash taken before any validation, commit= HEAD, trigger=,
#                      evidence=, expect=, alternatives=, and refusal=<first
#                      line> when refused) and keeps the candidate block whole
#                      as <id>.plan beside it. The id is the UTC time plus the
#                      candidate hash (`-2`, `-3` … when that id is taken). A
#                      refusal writes no plan-change event and the plan keeps
#                      its recorded hash; an accepted change's `plan-change`
#                      carries decision=<id>. Outside the gate, a note as
#                      before, whatever the arguments.
#   args --block <file> --trigger <t>[,<t>…] [--evidence <ref>[,<ref>…]] --expect "<one line>" [--alternatives "<one line>"]
#                      FIX-BATCH-T3 (F-35): change's decision arguments judged
#                      read only, as change judges them (decide_args), with the
#                      block given as the candidate: its refusal on stderr and
#                      exit 1, else exit 0. Writes nothing; needs no gate. The
#                      re-plan's check runs it on the apply's own arguments.
#   charged            every row that ever belonged to a started step, as
#                      `<row> <step> <plan hash>` — rebuilt from the events
#                      and .vid/plans/, never from RUN-STATE.
# v0.9.6.1 (3.5, R5): the first admission writes `step-start step=<id>
#   plan=<hash> base=<commit>`, the commit HEAD at admission (12 hex).
#   base <id>          prints `base step=<id> commit=<sha> from=<source>`: the
#                      commit a step's diff starts from — the `base=` of its
#                      first `step-start` (from=step-start); for a step started
#                      before 0.9.6.1, the `quoted-at` of its first builder (or
#                      fixer) brief — first by its `brief-check … result=ok`
#                      event, then by path (from=brief); failing that, the
#                      commit HEAD was on at the `step-start` time
#                      (from=step-start-time). Refused for a step never started.
# v0.9.7.2 (3.1–3.5; R1–R7) — breadth first, the owner's strategy:
#   strategy <depth-first|breadth-first> --by owner --words "<the owner's words>"
#                      sets RUN-STATE's `strategy:` (missing: depth first) —
#                      refused without both; the words kept verbatim in
#                      .vid/plans/decisions/<id>.why; records `strategy
#                      set=<s> by=owner decision=<id>`. Setting breadth first
#                      runs the breadth-first checks below on the plan in the
#                      block, when there is one; depth first is always
#                      allowed, and then every marker below is inert.
#   A step line may end `| kind: hardening`; the parsed step line gains it as
#   its 7th column (`-` for a feature step), so every reader keeps its
#   columns. The block may carry one `protected: <ROW ids or ranges>` line,
#   parsed as `prot <id>` lines; `change` refuses a change that removes an id
#   from it, under either strategy (it only grows).
#   Under breadth first (`check`, `change`, `strategy breadth-first`): nothing
#   builds on a hardening step; no protected row — `sh checks/inventory.sh
#   protected` at the home, plus the protected: line — sits in any hardening
#   step, whatever the reason. `change` works out the rows newly in a
#   hardening step against the last recorded plan (PREV; none at create): a
#   change placing any needs what=edge. For each such row whose verdicts hold
#   an open product BREACHED (checks/metrics.sh step-state: any transition,
#   amendments applied, no class read as product), every feature step that
#   built on its PREV step directly and is not done must be named in `--not-needed-by
#   <id>[,<id>…] "<why>"` (a partial list is refused); the ids and the why
#   go in the decision and the event (`not-needed-by=`). Rule A leaves out
#   charged rows parked in an unstarted hardening step (R6); a hardening
#   step's own admission counts its parked rows as new (rule A runs even when
#   all its rows are charged). The graded gate (R7, the owner's option b):
#   admitting any new step needs each step in its builds-on closed at its
#   current rows and graded (metrics.sh step-state) — a split of charged rows
#   too; a started step is never refused. A refusal names the rows and is
#   recorded `refused … by=graded`.
# v0.26.10.26.3 (R5) — breadth first in ticket mode: `breadth_checks` refuses an unstarted hardening step listed before a feature
#   step (started or closed ones are passed over), so the round's in-order admission drains hardening last; `change edge` is
#   refused for a row whose newest decision fails or holds it on a weak test (VE-12); the safeguard's breaches are the newest
#   decisions' product failures, failing or held, whatever the handed line says; ticket-mode rule A leaves out parked rows.
# v0.26.10.9 (R4, R5, R7, R9) — the code skeleton and ticket mode:
#   skeleton           the code skeleton's state (vid-skeleton, develop mode): `done` (a `skeleton state=end`
#                      event), `next part <k>` (a `skeleton` start with no end: the first of parts 1–3 with no
#                      `skeleton state=part-done part=<k>`), or, while no `skeleton` event exists, by provenance:
#                      `not started provenance=spec-only` when the newest `stage name=init state=end` carries
#                      made=spec; `not started provenance=adopted` when it doesn't and HEAD holds no
#                      docker-compose.test.yml and no ROW whose test field is a path (R7, the adoption); else `not
#                      needed`. Once a `skeleton` event exists only the events decide. Read at the home (home-of),
#                      else this checkout.
#   RUN-STATE's `plan: skeleton` (written by develop while it builds the skeleton) reads the gate off, as init's runs
#   were.
#   With RUN-STATE's `mode: tickets` (the planner, /vid plan and /vid replan): the gate is on when `plan: required`,
#   `run:` active or waiting, and the newest stage start is `stage name=plan` or `stage name=replan` with no end of it
#   after; a develop stage start reads it off. v0.26.10.12.3 (R6): admission (start, admit)
#   reads, in place of evidence (checks/evidence.sh is never called), the records .vid/tw/handed holds (stand-ins until
#   their stages): RULE B holds when every step the new step builds on is closed (`closed <step>`) or its rows are owed,
#   held or known limits (`row <id> <state>`, the newest); RULE A counts the rows of started steps not accepted,
#   accepted-by-ruling, owed, paid, held or known limits, with the new step's new rows, each once, against budget()
#   (planner.sh's P12 ceiling). The stage rule admits the next stage once the current one has its candidate
#   (`candidate <n>`), a seam counting as stage 1; breadth first's step states read closed steps and row states; every
#   new step meets the open-ticket limit (.vid/tw/settings open-tickets:; refused by=open-tickets): the newest
#   `sync`'s open tickets in .vid/tw/log, those `published` after it, and the started steps with no ticket published.
#   `ticket:<n>` evidence resolves against a `published <n>` line of .vid/tw/log.
#   GM-2 T2, in GitHub manual: `start` checks only that the plan is recorded and holds the step, and records the start as
#   today; the stage scope, the graded gate, the open-ticket limit and rules A and B are skipped (the publish's warnings).
#   GM-4 F2 (I4): `start` and `change` open no stage of their own: called with the gate off they are refused (the call's stage
#   is vid-connect's, connect.sh start). A move's change passes --trigger owner-answer
#   --evidence ticket:<n> and the owner's words as its why. GM-3 U4: in GitHub manual a row the inventory at the applied commit no
#   longer holds (retired, the apply having moved the applied commit) may leave a started step and the protected: line.
#   GM-2 T7: `change` in GitHub manual skips rules A and B for rows added
#   to a started step, and a row of a started step it leaves in no step is taken when .vid/tw/to-place holds it with the owner's
#   words (its fourth field), in place of the evidence check; any other such row is refused. SP-F72: but a `later` one (planner.sh rows at
#   the applied commit: its requirements later-phase), which leaves freely as in GitHub auto; the owner's words for it are replan.sh's rule 2.
# v0.26.10.12.2.2 (R1) — ticket mode's plan block, only widened: under `mode: tickets` the
#   inventory's ids are every id of every ```vid-inventory line (the first field, or the second on a rule, difference,
#   exception, suppression, hostility or seam line), a rows: or protected: token may be any of them or a range of one
#   prefix (RULE-001..RULE-003), a step's lane may be devagent and its kind skeleton. Every block accepted before is
#   still accepted, in either mode; outside ticket mode nothing changes. checks/planner.sh holds the block to ticket
#   mode's own rules. v0.26.10.12.3.1 (R2, R10), in ticket mode alone: any lane token is
#   read as accepted (planner.sh holds it to the setup's lanes), `fakes:` is a known field, and a `needs <rows> |
#   <steps>` line is read as accepted (planner.sh checks it).
# v0.26.10.24 (the add guards, R3) — no product code during an add:
#   guard --paths -    pre-commit rule 4e's one call: stdin holds the judged paths. Product code is a path under a prefix
#                      of CLAUDE.md's ```vid-placement block, not *.md and not under checks/, tests/ or design/. With
#                      none, no placement block, `mode: tickets`, or this checkout not the home (home-of names another),
#                      exit 0. Exit 1, the refusal on stderr, when CLAUDE_CODE_SESSION_ID's newest `stage name=add
#                      state=start` (events at the home, this checkout's when home-of finds none or more than one, in
#                      the gate's order) has after it no `stage name=add state=end` and no `stage name=init|develop|fix|
#                      deploy state=start` of that session. (IR I5) `stage name=incorporate` is read as `name=add` is: its
#                      start opens the hold, its end closes it, and the refusal names the verb whose start is open.
#                      SPEC-ON-CODEX R12: in Codex the
#                      session is the conversation's name (lib/tool.sh); a start with no session holds a commit with none. (R4) Also exit 1 when the gate is on at this checkout, the home, and no `step-start` or `step-resumed` comes after the gate's newest `stage name=develop
#                      state=start`, in the gate's order. `start <id>` on a started step records `step-resumed step=<id>
#                      plan=<hash>`, outside ticket mode; admission is otherwise unchanged.
#   run-start          (R5) the place, `<at> <line>` tab-separated, of the first develop start after the newest start of
#                      any other verb and the newest develop end, in the gate's order; exit 1 when none.
# 0.26.10.29.2 (R1) — a change in the run is held to ticket mode's plan rules: with `mode: tickets` and the newest stage
#   start `stage name=run`, `change` runs checks/planner.sh check on the candidate after the block's own check and before
#   it records the plan, at the ceiling the change itself raises; it is refused, as any refusal (result=refused, the
#   hash kept), only on a flag the newest recorded plan, checked at the same ceiling, did not have, the flags printed.
#   /vid plan's session (stage plan) and develop never run it.
# 0.26.10.29.2 (R9) — closed at its current rows: rule B (tickets) and breadth first's graded gate read a step built on as
#   closed only with its `closed` line and every row it holds in the plan now in a settled handed state (accepted,
#   accepted-by-ruling, owed, paid, held, known-limit); rule B's other alternative (every row owed, paid, held
#   or a known limit) is as it was.
# GM-4 K9 (J2) — the publish warnings, one helper:
#   warnings <step>…   read only, at the top of ViD's repository, in both GitHub modes: for each step named, in that order, the
#                      lines GM M12 requires, `warning publish <step> <limit|stage-ahead|not-taken|outside> <the numbers> <the risk>`
#                      tab-separated, in next.sh's form and with its predicates, moved here: limit, the open tickets of the
#                      read (.vid/round/read's `ticket` lines OPEN; with none, GitHub auto's read, the published tickets its
#                      `issue` lines hold open) and this one over .vid/tw/settings' open-tickets:;
#                      stage-ahead, the step's stage (planner.sh steps) above the lowest active stage (a stage with an open
#                      published ticket: its stage its recorded writing's header in GitHub manual, else its step's), with that
#                      stage's tests not accepted (accepted, accepted by ruling, owed or paid; held is not) counted;
#                      beside (PD-22), in GitHub manual, a step of the stage after that one whose every prerequisite is closed: the
#                      parts it shares with that stage's published steps not closed, no line when none;
#                      not-taken, the published tickets open 7 days after their creation with no `vid: claimed` comment,
#                      assignee or sub-issue, none of it unread. Exit 0, no line when none is due; 1 a step the plan lacks
#                      or a read that failed, no line. It records and posts nothing. In GitHub auto `start` keeps its own holds.
#                      ECOSYSTEM (EC-4.3), in GitHub manual alone: outside, the step's stage has an unmet `outside:` line (its
#                      ecosystem.sh status lines, `; `-joined, as the numbers), asked only when STAGES.md holds such a line
#   ahead              read only, in GitHub auto (PD-22): the next stage's steps that could start beside the current stage, the
#                      parts each shares with the steps in work, and those that wait for an unfinished one (ahead_, below)
#   canon              stdin's plan block in the admission's canonical form (runs of space one space, each step's rows a
#                      sorted set): planner.sh's ratified compares the block to the newest recorded plan through it.
# FP-P3 R7.2 — readiness before a step's first ticket, at the top of ViD's repository (the home), in either mode; .vid/plan/ready
#   appended to, one line each. Read at the applied commit (lib.sh's), against the newest recorded plan (.vid/plans/<hash>.plan).
#   ready <step> read <file>   the readiness agent's lines (skills/vid-tickets/passes/readiness.md), checked: `number <row> |
#                      product|technical | <words>`, `contradiction <id> <id> <row> … | product|technical | <words>`, `world <row> |
#                      <what is not built> | <the step or stage, or none>`, `case <row> [<n>] | <the value, list or record it names> |
#                      <where it was looked for>` (a case of the row's `cases:`), `applies <row> | <id of the text> | <words>` (another
#                      text on the row's subject, a contract's `<interface> v<n>` of ARCHITECTURE.md among them), `modules | <module> …`
#                      exactly once; every id a row of the
#                      inventory, an item or answer of PRD.md's machine blocks, a decision of DECISIONS.md or, in a contradiction
#                      or an applies line, `ARCHITECTURE`, a line of ARCHITECTURE.md, which has no id; every line but a
#                      contradiction and the modules
#                      names one row of the step, a contradiction at least one among its ids; every module one of ARCHITECTURE.md's
#                      table. A refusal names each line and word (`line <k>: <why> — <word>`), records nothing, exit 1. Else records
#                      `read <step> line=<12> spec=<12> <row>=<12>,… at=<t>` (the step's line in the recorded plan, its rows and lane
#                      aside; R7.1's fingerprint, writer.sh inputs <step> --hash; each row's inventory line, as the writer's rhash) and
#                      one `finding <step> <k> <kind> <ids> | <the line's words>` per line, k numbered on from the step's last
#                      finding, one the step has already (the same text) not added again; and two of its own: `seam <SEAM-id> | probe: owed` for each seam row of the step whose inventory line
#                      holds `probe: owed`, and `modules | <the agent's modules not in the step's modules:>` when there are any. An applies
#                      line is no finding and needs no settling: `applies <step> <row> <id> | <words>`, the newest of a row and text
#                      counting. Each read, and each settlement for what has none yet, also records `texts <step> <id>=<12>,… at=<t>`,
#                      the hash of each text behind a settled finding or an applies line that is no row of the step (a space in an
#                      id written `~`).
#   ready <step> settled   what a second reading is given: `settled <k> <kind> <ids> | <its words> | <how>: <words>` for each finding that
#                      is settled (the owner's answer added in their words), `applies <row> | <id> | <words>`.
#   ready <step> settle <k> <how> <ref> "<words>"   `settled <step> <k> <how> <ref> at=<t> | <words>`, words required, the how
#                      checked: decision <D-n> (in DECISIONS.md at HEAD, naming one of the finding's rows whole or in its applies-to:);
#                      question own:<id> (the queue's own question; a first settlement only: the finding waits until the owner
#                      answers, then is open until settled again with door, plan or none); door <n> (a `land-landed draft=<n>` event,
#                      or draft n made and waiting: .vid/decide/drafts/<n>/ with its base, not landed, declined or replaced; while it
#                      waits, its replacements followed, the finding is `waiting <k> door:<m>`, m the draft it waits on; landed, it is
#                      settled; declined, it is open again and may be settled again, door or none);
#                      later <row>:<parts> (an item of .vid/plan/later, below, its row one of the finding's);
#                      plan <decision> (a plan-change event with that decision=; for a seam finding, in the recorded plan the step
#                      builds on a step holding the seam row and a row tested at its head: one with no seam or owed- mark in
#                      planner.sh rows, the seam row itself when placed `place: dev`); `settle <k> none "<words>"` (ref `-`). A
#                      finding settled already (its door draft waiting or landed among them), asked and then settled other than by
#                      door, plan or none, or whose door draft was declined and then settled other than by door or none, is refused.
#   ready <step>       `ready <step>` (exit 0), or one line per thing missing (exit 3): `unread <rows>` (no read, or a row added or
#                      changed since the newest read), `unread step-line`, `unread spec` (the fingerprint differs), `unread text <id>, …` (a text of the
#                      newest `texts` hashes changed or gone), `open <k> <kind>
#                      <ids>`, `waiting <k> own:<id>`, `waiting <k> door:<n>`. A finding none of whose inventory ids is still a row of
#                      the step is not counted. A finding reads by its newest settlement.
#   ready due          `ready-due <step>` for the steps of the recorded plan not started and not ready: first, always, each the
#                      admission would let start now (as `admit` judges it, the readiness aside), then at most the first 3 others,
#                      each in the plan's order; the others only when none of the first still owes a read or a settlement of ViD's (one
#                      that waits for the owner alone, or lacks only a technical design, holds none back). A step with no ticket to come, every row of it waiting for the owner's answer or out of
#                      tests (writer.sh allwait), is not named.
#   ready due --states [<step>…]   BL-B2 R5: one load; for each step that walk reads, then each step named it did not reach (in the
#                      recorded plan, not started), `state<TAB><step><TAB><exit><TAB><line>` a line of what `ready <step>` prints, with
#                      its exit; then ready due's lines. round.sh step reads every step's readiness from it.
#   ready --states <step>…   AC-4: one load; for each step named (in the recorded plan, not started) its `state` lines, as ready due
#                      --states prints them, with no walk. round.sh next reads the steps it may publish from it.
# A part that needs a technical design (TECH-DESIGN; the vid-tech-design skill): its marks and their ends in .vid/plan/ready, in ticket mode,
#   both GitHub modes, numbered with the step's findings, each mark a finding of the kind `design`:
#     finding <step> <k> design <test ids> | <kind> | "<promise>" (<id>) | <looked for> | <reaches> | <question>
#     settled <step> <k> question own:<id> | task <key> | door <n> | none -   at=<t> | <words>
#     looked steps=<n> designs=<n> at=<t>
#   A mark is `open` (nothing yet, a question answered, a task ended, a draft declined), `waiting own:<id>`, `waiting task:<key>`, `waiting
#   door:<n>` (a replaced draft followed), `dropped` (none), or, its draft landed: `not-held` while a test it is shown by is held or a known limit
#   in the handed record, `held` once every one is accepted, accepted by ruling or paid and .vid/plan/later holds nothing of it, else `not-shown`.
#   designs            `design <step> <k> <state> | <question>`, the plan's order, a step the plan lacks last
#   designs plan [--block <file>]   the newest recorded plan's block (or that one), `judge: <the steps not started, or none>`, then `owner: <words>` for
#                      each `- Needs a technical design:` line of BASELINE.md that no mark quotes
#   designs read [--hand] <file>   `design <step> | size|once|same|ability | tests: <ids> | quote: "<the promise>" (<id>) | looked for: … | reaches: … |
#                      question: …[ | left: <why>]` a line, then `steps=<n> designs=<n>`, or the steps judged by name (by hand, or with the owner's alone, that line may lack): each
#                      recorded, `left:` settled none with it, and the looked line (none at `steps=0`: no reader ran). Refused whole, by line and word: another form, a step or test the
#                      plan lacks, a quote with no id or one the spec lacks (before the first ratification the working tree's INVENTORY.md and
#                      PRD.md count too). Said and not added: a reader's line beside a mark of that kind with one of its tests, open, waiting or
#                      dropped with the same promise, or beside one of the owner's not dropped; by hand, refused beside one open or waiting. The
#                      kind `owner`, its quote `"<their words>" (owner)`, is always taken; an open or waiting mark of another kind with one of
#                      its tests is settled none, `in <step>:<k>`
#   designs due        `design-due <step> <k> <what>`, each open mark, the same order: `answer own:<id>`, `measured <key>`, `declined <n>` while the last
#                      line of proposals/<step>-<k>.md at HEAD, `taken: <own:<id>|task:<key>|draft:<n>>[, …]`, does not name it; else `write` (no
#                      proposal), `check` (no heading `Tests and decisions`) or `ask`. In GitHub manual also `go-owed <n>`: an open ticket stopped
#                      for a design, no go sent since, its step with no mark left to settle
#   designs page       the plan page's part "What nobody has said how to do"
#   designs --stage <N>   `design TAB <step>:<k> TAB <the step's name>: <question> TAB held|not yet shown|did not hold TAB <its tests, how each stands>`
#   ready <step> settle <k> question own:<id> | task <key> | door <n> "shown by <row>[, <row>…] — <words>" | none   for a mark: while it waits, only
#                      none (not over a question), and door while a task is out; never once dropped or landed. It holds each step one of its
#                      tests stands in: `open <step>:<k> design <ids>`, `waiting <step>:<k> own:<id>|task:<key>|door:<n>` from ready <step>.
# What a later step shows (the testing strategy's part K): .vid/plan/later, this script's alone, in ticket mode, both GitHub modes: a failure or a case
#   of a row that its own step cannot show, a line an item: `<row> TAB <parts> TAB <to> TAB open|carried|shown|ruled TAB <why> TAB <evidence>`,
#   <parts> its failures and cases, `(2)` or `[3]`, several joined with nothing between.
#   later <row>:<parts> <to> "<why>" [--block <file>]   <to> a step: `open` until a ticket of it shows it; a deploy-owed row of INVENTORY.md at
#                      HEAD: `carried`, that row its whole life from there. An item open or carried is given another step, or row, by the same
#                      command. Refused: a part the row does not have, or one another item holds; parts that leave the row nothing (the row
#                      moves then); a step that builds on the row's own neither directly nor through others, or that has no ticket left to
#                      decide. --block: the steps of a plan not recorded yet.
#   later list [--step <s>] [--stage <N>]   its lines; of one step; of the steps of one stage, an open item of a step the plan lacks with them.
#   later ruled <row>:<parts> --words "<the owner's>"   given up. later shown <row>:<parts> <evidence>: decide.sh's, at the decision that read it.
#   change is refused while an open item names a step the new plan lacks, or one that no longer builds on the row's, or a carried one a row
#                      the inventory lacks; a retired row takes its items with it; an item whose row moved into the step that was to show it, or
#                      past it, ends, the part the row's own again; and it does what follow does. Each is said: `ViD plan: shown later — <…>`.
#   later follow       the parts by the numbers of the inventory read now: one gone ends there, one whose words stand under another number
#                      takes it, one reworded stays. Run by change, by a new item, and by an apply whose plan is the recorded one.
#   ready <step> settle <k> later <row>:<parts> "<words>": settled by an item on record, its row one of the finding's.
# Call-cost part 6 (§4.3): warnings is a read entry (lib.sh dstart): the rows and steps tables it reads are the planner's parts of the
# call (planner.sh); next.sh keeps its lines as a part of the call
# Usage: sh checks/plan.sh gate | home-of | home --brief <f> | check | change <what> "<why>" [--trigger … --expect … ] [--not-needed-by <ids> "<why>"] | strategy <s> --by owner --words "<…>" | start <id> | admit --brief <f> | map [--all] | charged | base <id> | parse [<file>] | redstamp --staged | skeleton | guard --paths - | run-start | warnings <step>… | admit <step> | ready <step> [settled | read <file> | settle <k> <how> [<ref>] "<words>"] | ready due [--states [<step>…]] | ready --states <step>… | designs [plan [--block <file>] | read [--hand] <file> | due | page | --stage <N>] | later <row>:<parts> <to> "<why>" [--block <file>] | later list [--step <s>] [--stage <N>] | later ruled <row>:<parts> --words "<…>"
# serves: both (0.26.10.28.4, M9)
set -u
IFS='
'
usage() { echo 'ViD plan: usage — sh checks/plan.sh gate | home-of | home --brief <f> | check | change <what> "<why>" --trigger <t>[,<t>…] [--evidence <ref>[,<ref>…]] --expect "<one line>" [--alternatives "<one line>"] [--not-needed-by <id>[,<id>…] "<why>"] | args --block <f> --trigger <t> [--evidence <refs>] --expect "<one line>" | strategy <depth-first|breadth-first> --by owner --words "<the owner'"'"'s words>" | start <id> | admit --brief <f> | map [--all] | charged | base <id> | parse [<file>] | redstamp --staged | skeleton | guard --paths - | run-start | canon | ahead | warnings <step>… | admit <step> | rule-a | ready <step> [settled | read <file> | settle <k> <how> [<ref>] "<words>"] | ready due [--states [<step>…]] | ready --states <step>… | designs [plan [--block <file>] | read [--hand] <file> | due | page | --stage <N>] | later <row>:<parts> <to> "<why>" [--block <file>] | later list [--step <s>] [--stage <N>] | later ruled <row>:<parts> --words "<the owner'"'"'s>"' >&2; exit 2; }
top() { git rev-parse --show-toplevel 2>/dev/null || pwd -P; }
# bound_here <home>: this checkout's branch has a live agent or an unfinished Codex job of the run at <home> bound to it
# (v0.26.10.3 R8, R10: checks/testenv.sh bound, the one liveness rule; without it, nothing is bound)
bound_here() {
  _bt="$(dirname "$0")/testenv.sh"; [ -f "$_bt" ] || return 1
  _bb=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) && [ -n "$_bb" ] && [ "$_bb" != HEAD ] || return 1
  sh "$_bt" bound --home "$1" --branch "$_bb" > /dev/null 2>&1
}
# home_of: the run's home, absolute (exit 0); nothing (exit 1); the live runs, one per line (exit 3)
home_of() {
  _t=$(top)
  if [ -f "$_t/.vid/RUN-STATE.md" ]; then printf '%s\n' "$_t"; return 0; fi
  if [ -f "$_t/.vid/home" ]; then
    _h=$(sed -n 1p "$_t/.vid/home")
    if [ -n "$_h" ] && [ -f "$_h/.vid/RUN-STATE.md" ]; then printf '%s\n' "$_h"; return 0; fi
  fi
  # v0.9.7.0.1 (3.1, R1, R2): the one live run among the repository's checkouts; v0.26.10.3 (R8): a stopped run's home
  # too, for a checkout a live agent or job of that run is bound to (bound_here)
  _live=''; _n=0
  for _w in $(git worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p'); do
    [ -f "$_w/.vid/RUN-STATE.md" ] || continue
    if ! gate_at "$_w" >/dev/null 2>&1; then
      gate_at "$_w" stopped >/dev/null 2>&1 && [ "$(cd "$_w" 2>/dev/null && pwd -P)" != "$(cd "$_t" && pwd -P)" ] && bound_here "$_w" || continue
    fi
    _live="$_live$_w
"; _n=$((_n + 1))
  done
  [ "$_n" -eq 0 ] && return 1
  printf '%s' "$_live"
  [ "$_n" -eq 1 ] && return 0
  return 3
}
# gate_at <home> [stopped]: exit 0 when on; prints the reason when off. With `stopped`, a `run: stopped …` passes too
# (v0.26.10.3 R8: the rest of the rule unchanged) — read only for a checkout a live agent of that run is bound to.
gate_at() {
  _rs="$1/.vid/RUN-STATE.md"; _ev="$1/.vid/metrics-events"
  _pk=$(sed -n 's/^plan:[[:space:]]*//p' "$_rs" | head -n 1 | sed 's/[[:space:]]*$//')
  [ "$_pk" = skeleton ] && { echo 'plan: skeleton — develop is building the code skeleton, outside the gate; rules off'; return 1; }   # v0.26.10.9 (R5)
  [ "$_pk" = required ] || { echo 'no plan: key — a 0.9.5 run, or not develop; rules off'; return 1; }
  # v0.26.10.9 (R9): with `mode: tickets` the planner's sessions hold the gate — stage name=plan or replan, in place of develop
  _vb='develop'; [ "$(sed -n 's/^mode:[[:space:]]*//p' "$_rs" | head -n 1 | sed 's/[[:space:]]*$//')" = tickets ] && _vb='plan replan run'
  _run=$(sed -n 's/^run:[[:space:]]*//p' "$_rs" | head -n 1 | awk '{ print $1 }')
  grep -q '^run:[[:space:]]*stopped owner asked to hold after stage ' "$_rs" && _run=active   # v0.26.10.26.5 (R3): a hold's stop keeps the gate on: it stops only the next stage
  case "$_run" in active|waiting) ;; stopped) [ "${2:-}" = stopped ] || { echo "run: stopped — the gate needs active or waiting"; return 1; } ;; *) echo "run: ${_run:-none} — the gate needs active or waiting"; return 1 ;; esac
  [ -f "$_ev" ] || { echo 'no events — no develop stage has started'; return 1; }
  _st=$(stage_order "$_ev" | awk -F'\t' -v vb=" $_vb " '$3 != "stage" { next } $5 == "start" { last = $4; ended = 0; next } $5 == "end" && $4 == last && index(vb, " " last " ") { ended = 1 } END { if (!index(vb, " " last " ")) print "other:" last; else if (ended) print "ended:" last; else print "on" }')
  case "$_st" in
    on) return 0 ;;
    ended:*) echo "the ${_st#ended:} stage has ended"; return 1 ;;
    *) if [ "$_vb" = develop ]; then echo "the verb in progress is ${_st#other:} — not develop"; else echo "the verb in progress is ${_st#other:} — not plan or run (mode: tickets)"; fi; return 1 ;;
  esac
}


# --- v0.9.6 Phase D: the plan block ------------------------------------------------
TMPD=''
tmpd() { [ -n "$TMPD" ] || { TMPD=$(mktemp -d); trap 'rm -rf "$TMPD"' EXIT; }; }
AWKAT='function lastat(  i) { for (i = NF; i >= 2; i--) if (index($i, "at=") == 1) { if ($i ~ /^at=[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z$/) return substr($i, 4); return "" } return "" }
function kv(k,  i) { for (i = 2; i <= NF; i++) if (index($i, k "=") == 1) return substr($i, length(k) + 2); return "" }'
# stage_order <events file>: the stage, step-start and step-resumed events in the gate's order (time, then file order),
# tab-separated `<at> <line> <type> <name> <state> <session>` (v0.26.10.24: the one reader of the gate, guard and run-start)
stage_order() { awk "$AWKAT"' $1 == "stage" || $1 == "step-start" || $1 == "step-resumed" { a = lastat(); if (a == "") a = "0000"; printf "%s\t%09d\t%s\t%s\t%s\t%s\n", a, NR, $1, kv("name"), kv("state"), kv("session") }' "$1" | sort -t "$(printf '\t')" -k1,1 -k2,2n; }
h256() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 | cut -c1-12; else sha256sum | cut -c1-12; fi; }
# block <RUN-STATE>: the vid-plan block's lines, trailing space trimmed
block() { awk '/^## The plan/ { s = 1; next } s && /^## / { exit } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b { print }' "$1" | sed 's/[[:space:]]*$//'; }
# canon: a plan block in canonical form (v0.9.7.0.11 3.8a, R16) — runs of whitespace one space, each step line's rows: a
# sorted set; step order and every other field as they are
canon() { awk '{ gsub(/[ \t]+/, " "); sub(/^ /, ""); sub(/ $/, "") }
  /^step / { n = split($0, f, "|"); o = ""
    for (i = 1; i <= n; i++) { x = f[i]; sub(/^ /, "", x); sub(/ $/, "", x)
      if (x ~ /^rows:/) { m = split(substr(x, 6), r, " "); k = 0; split("", u)
        for (j = 1; j <= m; j++) if (r[j] != "" && !(r[j] in u)) { u[r[j]] = 1; v[++k] = r[j] }
        for (a = 2; a <= k; a++) { t = v[a]; b = a - 1; while (b > 0 && v[b] > t) { v[b + 1] = v[b]; b-- } v[b + 1] = t }
        x = "rows:"; for (j = 1; j <= k; j++) x = x " " v[j] }
      o = o (i > 1 ? " | " : "") x }
    print o; next }
  { print }'; }
# events <type>: that type's lines at the home, in time order (file order breaks a tie)
events() { [ -f "$H/.vid/metrics-events" ] || return 0; awk -v t="$1" "$AWKAT"' $1 == t { a = lastat(); if (a == "") a = "0000"; printf "%s\t%09d\t%s\n", a, NR, $0 }' "$H/.vid/metrics-events" | sort -t "$(printf '\t')" -k1,1 -k2,2n | cut -f3-; }
evkv() { printf '%s\n' "$1" | awk "$AWKAT"' { print kv("'"$2"'") }'; }
# tinvids (v0.26.10.12.2.2, R1): ticket mode's inventory ids — every id of every ```vid-inventory line
# GM-1 S3: in GitHub manual the inventory is the applied commit's, as planner.sh reads it, so a plan of the version the team has is not
# refused for a row retired since; GM-4 F8, F10: the mode and the applied commit are lib.sh's manual and applied, read at the home
# (a GitHub manual project with no applied version recorded reads the working tree, as before)
LIBF=$(cd "$(dirname "$0")" && pwd)/lib.sh
lmode() { [ -f "$LIBF" ] || return 1; ( cd "$1" && shift && . "$LIBF" && "$@" ); }   # lmode <home> manual|applied|appliedat <at>: lib.sh's, there
tinv() { _ta=''; ! pman "$H" || _ta=$(lmode "$H" applied)
  if [ -n "$_ta" ]; then
    git -C "$H" show "$_ta:./INVENTORY.md" 2>/dev/null; else [ -f "$H/INVENTORY.md" ] && cat "$H/INVENTORY.md"; fi; }
tinvids() { tinv | awk '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } b' | awk -F'|' '{ k = $1; gsub(/^[ \t]+|[ \t]+$/, "", k)
    if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) { k = $2; gsub(/^[ \t]+|[ \t]+$/, "", k) } if (k ~ /^[A-Z]+-[0-9]+$/) print k }'; }
invread() { tinv 2>/dev/null | grep -q '^```vid-inventory'; }   # FIX-BATCH-T1 (B-11): the inventory read finds its machine block
invids() { if tickets_mode; then tinvids; return; fi; [ -f "$H/INVENTORY.md" ] && sed -n '/^```vid-inventory/,/^```$/p' "$H/INVENTORY.md" | sed '1d;$d' | awk -F'|' '$1 ~ /^[[:space:]]*ROW-/ { id = $1; gsub(/^[ \t]+|[ \t]+$/, "", id); print id }'; }
# parse_block <block file> <inventory ids file or ''>: normalised lines, or ERR lines (exit 1)
parse_block() {
  awk -v invf="$2" -v lanechk="${LANECHK:-}" -v tk="$( [ -n "${H:-}" ] && tickets_mode && echo 1)" '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function err(m) { print "ERR\tline " NR ": " m; bad = 1 }
    function erre(m) { print "ERR\t" m; bad = 1 }
    function put(r, s, pr) { if (pr) { if (chk && !(r in INV)) err("protected: " r " is not a row of INVENTORY.md"); if (!(r in PROT)) { PROT[r] = 1; PO[++npo] = r } } else addrow(r, s) }
    # toks: a rows: or protected: value — ROW ids and ranges ROW-a..ROW-b
    function toks(rw, s, pr,   m, t, q, tok, ra, rb, da, db, w, lo, hi, v) { m = split(rw, t, /[ \t]+/)
      for (q = 1; q <= m; q++) { tok = t[q]; if (tok == "") continue
        # v0.26.10.12.2.2 (R1): in ticket mode, any inventory id <PREFIX>-<n>, and a range of one prefix
        if (tk && tok ~ /^[A-Z]+-[0-9]+\.\.[A-Z]+-[0-9]+$/ && tok !~ /^ROW-[0-9]+\.\.ROW-/) { ra = tok; sub(/\.\..*/, "", ra); rb = tok; sub(/.*\.\./, "", rb); pa = ra; sub(/-[0-9]+$/, "", pa); pb = rb; sub(/-[0-9]+$/, "", pb)
          da = ra; sub(/^[A-Z]+-/, "", da); db = rb; sub(/^[A-Z]+-/, "", db); w = length(da); lo = da + 0; hi = db + 0
          if (pa != pb || hi < lo || hi - lo > 20000) { err((pr ? "protected:" : "step " s ":") " the range " tok " is of two prefixes, backwards or too wide"); continue }
          for (v = lo; v <= hi; v++) put(sprintf("%s-%0" w "d", pa, v), s, pr); continue }
        if (tk && tok ~ /^[A-Z]+-[0-9]+$/ && tok !~ /^ROW-/) { put(tok, s, pr); continue }
        if (tok ~ /^ROW-[0-9]+\.\.ROW-[0-9]+$/) { ra = tok; sub(/\.\..*/, "", ra); rb = tok; sub(/.*\.\./, "", rb); da = substr(ra, 5); db = substr(rb, 5); w = length(da); lo = da + 0; hi = db + 0
          if (hi < lo || hi - lo > 20000) { err((pr ? "protected:" : "step " s ":") " the range " tok " is backwards or too wide"); continue }
          for (v = lo; v <= hi; v++) put(sprintf("ROW-%0" w "d", v), s, pr) }
        else if (tok ~ /^ROW-[0-9A-Za-z-]+$/) put(tok, s, pr)
        else err((pr ? "protected:" : "step " s ":") " \047" tok "\047 is neither a ROW id nor a range ROW-a..ROW-b") } }
    function addrow(r, s) { if (r in RSTEP) { if (RSTEP[r] != s) err(r " is in two steps: " RSTEP[r] " and " s); return }
      if (chk && !(r in INV)) err(r " (step " s ") is not a row of INVENTORY.md"); RSTEP[r] = s; RORD[++nr] = r }
    function visit(s,   n, a, k) { if (COL[s] == 1) { cyc = s; return 1 } if (COL[s] == 2) return 0; COL[s] = 1
      n = split(BO[s], a, /[ \t]+/); for (k = 1; k <= n; k++) if (a[k] != "" && a[k] != "-" && (a[k] in SEEN)) if (visit(a[k])) return 1
      COL[s] = 2; return 0 }
    function reach(s, root,   n, a, k) { if ((root, s) in RCH) return; RCH[root, s] = 1
      n = split(BO[s], a, /[ \t]+/); for (k = 1; k <= n; k++) if (a[k] != "" && a[k] != "-" && (a[k] in SEEN)) reach(a[k], root) }
    BEGIN { if (invf != "") { chk = 1; while ((getline l < invf) > 0) INV[l] = 1 } }
    { line = $0 }
    line ~ /^[ \t]*$/ || line ~ /^[ \t]*#/ { next }
    line ~ /^[ \t]*shared:/ { v = line; sub(/^[ \t]*shared:[ \t]*/, "", v); v = trim(v); if (v == "") { err("shared: names no path"); next } nsh++; SH = SH (SH == "" ? "" : " ") v; next }
    line ~ /^[ \t]*protected:/ { v = line; sub(/^[ \t]*protected:[ \t]*/, "", v); v = trim(v)
      if (nprl++) { err("a second protected: line — the plan carries one, which only grows"); next }
      if (v == "") { err("protected: names no row"); next } toks(v, "", 1); next }
    tk && line ~ /^[ \t]*needs[ \t]/ { next }   # v0.26.10.12.3.1 (R10): a row needs, checked by planner.sh
    line ~ /^[ \t]*step[ \t]/ {
      n = split(line, f, "|"); id = trim(f[1]); sub(/^step[ \t]+/, "", id); id = trim(id)
      if (id == "" || id ~ /[ \t]/) { err("a step line is: step <id> | name: … | modules: … | builds-on: … | rows: … | lane: … [| kind: hardening]"); next }
      if (id in SEEN) { err("step " id " is declared twice (an id is never reused)"); next }
      SEEN[id] = 1; ORD[++ns] = id
      nm = ""; md = ""; bo = ""; rw = ""; ln = ""; kd = ""
      for (k = 2; k <= n; k++) { x = trim(f[k]); if (x == "") continue
        if (x ~ /^name:/) nm = trim(substr(x, 6))
        else if (x ~ /^modules:/) md = trim(substr(x, 9))
        else if (x ~ /^builds-on:/) bo = trim(substr(x, 11))
        else if (x ~ /^rows:/) rw = trim(substr(x, 6))
        else if (x ~ /^lane:/) ln = trim(substr(x, 6))
        else if (x ~ /^kind:/) kd = trim(substr(x, 6))
        else if (tk && x ~ /^fakes:/) { }   # v0.26.10.12.3.1 (R2): a dashed link, checked by planner.sh
        else err("step " id ": unknown field \047" x "\047") }
      if (nm == "") err("step " id " has no name:")
      if (md == "") err("step " id " has no modules:")
      if (rw == "") err("step " id " has no rows:")
      # v0.26.10.12.2.2 (R1): in ticket mode the lane devagent and the kind skeleton are read as accepted (v0.26.10.12.3.1: any lane)
      tl = (tk && ln != "" ? ln : ""); tkd = (tk && kd == "skeleton"); if (tl) ln = "builder"; if (tkd) kd = ""
      # v0.9.7.0.9 (3.6, R7): under check and change, a lane is builder, absent (read as builder) or orchestrator (<why>)
      if (lanechk && ln != "" && ln != "-" && ln != "builder") {
        lr = ln; if (lr ~ /^orchestrator[ \t]*\(.*\)$/) { sub(/^orchestrator[ \t]*\(/, "", lr); sub(/\)$/, "", lr); lr = trim(lr) } else lr = ""
        if (lr == "") { if (ln ~ /^orchestrator/) err("step " id ": lane orchestrator needs its reason — lane: orchestrator (<why>)")
          else err("step " id ": lane \047" ln "\047 is neither builder nor orchestrator (<why>)") } }
      # v0.9.7.2 (3.2, R2): kind: hardening, or absent (a feature step)
      if (kd != "" && kd != "hardening") err("step " id ": kind is hardening, or absent (a feature step) — not \047" kd "\047")
      if (tl) ln = tl; if (tkd) kd = "skeleton"
      NAME[id] = nm; MOD[id] = md; BO[id] = (bo == "" ? "-" : bo); LANE[id] = (ln == "" ? "-" : ln); KIND[id] = (kd == "" ? "-" : kd)
      toks(rw, id, 0)
      next }
    { err("does not parse — a line is `step <id> | …`, `shared: <paths>`, blank, or a # comment") }
    END {
      if (nsh == 0) erre("no shared: line — name the paths every step depends on (the harness, the fakes, the compose file, migrations)")
      for (i = 1; i <= ns; i++) { s = ORD[i]; n = split(BO[s], a, /[ \t]+/); for (k = 1; k <= n; k++) if (a[k] != "" && a[k] != "-" && !(a[k] in SEEN)) erre("step " s " builds on " a[k] ", which is no step of the plan") }
      for (i = 1; i <= ns; i++) if (visit(ORD[i])) { erre("builds-on: has a cycle through " cyc); break }
      if (bad) exit 1
      for (i = 1; i <= ns; i++) { s = ORD[i]; printf "step\t%s\t%s\t%s\t%s\t%s\t%s\n", s, NAME[s], MOD[s], BO[s], LANE[s], KIND[s] }
      printf "shared\t%s\n", SH
      for (i = 1; i <= ns; i++) { s = ORD[i]; reach(s, s); P = ""
        for (j = 1; j <= ns; j++) if ((s, ORD[j]) in RCH) { n = split(MOD[ORD[j]], a, /[ \t]+/); for (k = 1; k <= n; k++) if (a[k] != "" && !((s, a[k]) in PD)) { PD[s, a[k]] = 1; P = P (P == "" ? "" : " ") a[k] } }
        n = split(SH, a, /[ \t]+/); for (k = 1; k <= n; k++) if (a[k] != "" && !((s, a[k]) in PD)) { PD[s, a[k]] = 1; P = P (P == "" ? "" : " ") a[k] }
        printf "cur\t%s\t%s\n", s, P }
      for (i = 1; i <= nr; i++) printf "row\t%s\t%s\n", RORD[i], RSTEP[RORD[i]]
      for (i = 1; i <= npo; i++) printf "prot\t%s\n", PO[i]
    }' "$1"
}
# load_plan: the home's current block → $TMPD/block, $TMPD/parsed (or refusals on stderr, exit 1), PLANHASH
# R12-SPEED part B: within one `ready due` (ADMEMO, as amemo's) a plan that loaded, and started's two files, are kept there whole and
# copied for the next step's admission: only when every read behind them succeeded (started's _sm, emptied by one that failed), so a
# failed read is one step's alone, as before, and a copy that fails is worked out again; elsewhere nothing is kept
load_plan() {
  tmpd; _lm=${ADMEMO:+$ADMEMO/load}
  if [ -n "$_lm" ] && [ -f "$_lm/ok" ] && cp "$_lm/block" "$_lm/inv" "$_lm/parsed" "$TMPD/" && PLANHASH=$(cat "$_lm/ok"); then return 0; fi
  block "$H/.vid/RUN-STATE.md" > "$TMPD/block"
  [ -s "$TMPD/block" ] || { echo "ViD plan: refused — RUN-STATE has no \`\`\`vid-plan block under \"## The plan\"." >&2; return 1; }
  invids > "$TMPD/inv" || : > "$TMPD/inv"
  if ! parse_block "$TMPD/block" "$TMPD/inv" > "$TMPD/parsed"; then
    echo 'ViD plan: refused — the plan block does not hold:' >&2; sed -n 's/^ERR\t/    /p' "$TMPD/parsed" >&2; return 1
  fi
  PLANHASH=$(h256 < "$TMPD/block") || return $?
  [ -z "$_lm" ] || [ -z "$PLANHASH" ] || { mkdir -p "$_lm" && cp "$TMPD/block" "$TMPD/inv" "$TMPD/parsed" "$_lm/" && printf '%s\n' "$PLANHASH" > "$_lm/ok"; } || rm -rf "$_lm"
}
# started: the charged rows — every row that ever belonged to a started step — as `<row> <step> <plan>` in $TMPD/charged; started steps in $TMPD/started
# v0.9.7.0.11 (3.8, R8): the charge is cumulative — a started step's rows in its start plan, then its rows in every plan an
# accepted change recorded after its start (each a .vid/plans/<hash>.plan, named by its plan-change event), in time order
pplan() { [ -f "$TMPD/p.$1" ] || { [ -f "$H/.vid/plans/$1.plan" ] && parse_block "$H/.vid/plans/$1.plan" '' > "$TMPD/p.$1" 2>/dev/null; } || : > "$TMPD/p.$1"; }
started() {
  tmpd; _sm=${ADMEMO:+$ADMEMO/started}
  if [ -n "$_sm" ] && [ -f "$_sm/ok" ] && cp "$_sm/charged" "$_sm/started" "$TMPD/"; then return 0; fi
  : > "$TMPD/charged"; : > "$TMPD/started"
  if [ -f "$H/.vid/metrics-events" ]; then awk "$AWKAT"' $1 == "step-start" || $1 == "plan-change" { a = lastat(); if (a == "") a = "0000"; printf "%s\t%09d\t%s\n", a, NR, $0 }' "$H/.vid/metrics-events" > "$TMPD/sp0" || _sm=''
    sort -t "$(printf '\t')" -k1,1 -k2,2n "$TMPD/sp0" > "$TMPD/sp1" || _sm=''; cut -f3- "$TMPD/sp1" > "$TMPD/sp" || _sm=''; fi
  for l in $(cat "$TMPD/sp" 2>/dev/null); do
    case "$l" in
      step-start*)
        st=$(evkv "$l" step); ph=$(evkv "$l" plan); [ -n "$st" ] || continue
        printf '%s\n' "$st" >> "$TMPD/started"
        [ -n "$ph" ] || continue; pplan "$ph"; [ -s "$TMPD/p.$ph" ] || [ ! -e "$H/.vid/plans/$ph.plan" ] || _sm=''
        awk -F'\t' -v s="$st" -v h="$ph" '$1 == "row" && $3 == s { print $2 "\t" s "\t" h }' "$TMPD/p.$ph" >> "$TMPD/charged" || _sm='' ;;
      plan-change*)
        ph=$(evkv "$l" hash); [ -n "$ph" ] && [ -s "$TMPD/started" ] || continue; pplan "$ph"; [ -s "$TMPD/p.$ph" ] || [ ! -e "$H/.vid/plans/$ph.plan" ] || _sm=''
        awk -F'\t' -v h="$ph" -v sf="$TMPD/started" 'BEGIN { while ((getline x < sf) > 0) S[x] = 1 } $1 == "row" && ($3 in S) { print $2 "\t" $3 "\t" h }' "$TMPD/p.$ph" >> "$TMPD/charged" || _sm='' ;;
    esac
  done
  awk -F'\t' '!seen[$1]++' "$TMPD/charged" > "$TMPD/charged.u" || _sm=''; mv "$TMPD/charged.u" "$TMPD/charged" || _sm=''
  # FIX-BATCH-T1 (B-11): GM-3 U4 in every mode — a row the inventory no longer holds has no charge (no orphan of its started
  # step, not in the map, not counted by rule A); only when the read found the inventory's machine block
  if invread; then invids | sort -u > "$TMPD/inv.c"; awk -F'\t' 'FILENAME == ARGV[1] { I[$1] = 1; next } ($1 in I)' "$TMPD/inv.c" "$TMPD/charged" > "$TMPD/charged.k" || _sm=''; [ -s "$TMPD/inv.c" ] || _sm=''; mv "$TMPD/charged.k" "$TMPD/charged" || _sm=''; else _sm=''; fi
  sort -u "$TMPD/started" -o "$TMPD/started" || return $?
  [ -z "$_sm" ] || { mkdir -p "$_sm" && cp "$TMPD/charged" "$TMPD/started" "$_sm/" && : > "$_sm/ok"; } || rm -rf "$_sm"
}
# mkmap <out> [all]: the currency map — block rows by their step; charged rows no longer in the block by the plan they were admitted under; with `all`, every other INVENTORY row;
# v0.9.6.1 (3.4): each with an empty set of paths
mkmap() {
  awk -F'\t' -v pd="$TMPD" -v all="${2:-}" -v invf="$TMPD/inv" '
    BEGIN { while ((getline l < (pd "/parsed")) > 0) { split(l, a, "\t"); if (a[1] == "row") { RST[a[2]] = a[3]; ORD[++n] = a[2] } } }
    { CH[$1] = $2 "\t" $3; CO[++m] = $1 }
    END {
      for (i = 1; i <= n; i++) { r = ORD[i]; print r "\t" RST[r] "\t"; done[r] = 1 }
      for (i = 1; i <= m; i++) { r = CO[i]; if (r in done) continue; split(CH[r], a, "\t"); print r "\t" a[1] "@" a[2] "\t"; done[r] = 1 }
      if (all == "all") while ((getline r < invf) > 0) if (!(r in done)) { print r "\t-\t"; done[r] = 1 }
    }' "$TMPD/charged" > "$1" || { echo 'ViD plan: refused — the currency map could not be built.' >&2; return 1; }
}
# states <tree-ish>: $TMPD/states from checks/evidence.sh over $TMPD/map
states() { ( cd "$H" && sh checks/evidence.sh rows --at "$1" --map "$TMPD/map" ${VID_EVIDENCE_LEGACY:+--legacy} ) > "$TMPD/states" || { echo 'ViD plan: refused — checks/evidence.sh could not read the evidence.' >&2; return 1; }; }
okstate() { case "$1" in pass|owed|deploy-owed|held|later) return 0 ;; *) return 1 ;; esac; }
# cdef: rule A's default by the inventory (lib.sh's radef), 60 where lib.sh is not beside this file
cdef() { _cd=$(tinv | ( [ -f "$LIBF" ] && . "$LIBF" && radef )) || _cd=''; echo "${_cd:-60}"; }
budget() {
  [ -z "${BUDOV:-}" ] || { echo "$BUDOV"; return 0; }   # 0.26.10.29.2 (R1): the raise of the change being judged
  _b=''; _s=''; [ -f "$H/.vid/budget" ] && { _b=$(sed -n 's/^unverified-rows=\([0-9][0-9]*\).*/\1/p' "$H/.vid/budget" | tail -n 1); _s=$(sed -n 's/^stacks=\([0-9][0-9]*\).*/\1/p' "$H/.vid/budget" | head -n 1); }
  _bd=$(cdef); _base=$((_bd * ${_s:-1})); [ -n "$_b" ] || _b=$_bd
  if [ "$_b" -gt "$_base" ] && ! events plan-change | grep ' what=other ' | grep -q "unverified-rows=$_b\([^0-9]\|$\)"; then
    echo "ViD plan: note — .vid/budget unverified-rows=$_b was raised without a recorded \`plan-change what=other\` naming it; admitting under $_base." >&2; _b=$_base
  fi
  echo "$_b"
}
# v0.9.6.2 (3.4, R4): an admission refusal is recorded at the home —
# `refused phase=admission by=<dirty-currency|rule-B|rule-A|unrecorded-plan|no-step|rows-not-of-step|stage|outside> attempt=<UTC time plus 4 hex> step=<id>`
refused_ev() {
  [ -z "${DRY:-}" ] || return 0   # GM-4 K1 (J3): admit's dry admission records no refusal
  mkdir -p "$H/.vid" 2>/dev/null || return 0
  printf 'refused phase=admission by=%s attempt=%s step=%s at=%s\n' "$1" "$(date -u '+%Y%m%dT%H%M%SZ')-$(od -An -N2 -tx1 /dev/urandom 2>/dev/null | tr -d ' \n')" "$2" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> "$H/.vid/metrics-events"
}
# --- v0.9.7.2 (3.1–3.5; R1–R7): breadth first ---
# strat: the run's strategy — RUN-STATE's `strategy:` line; missing, or anything but breadth-first, is depth first
strat() { case "$(sed -n 's/^strategy:[[:space:]]*//p' "$H/.vid/RUN-STATE.md" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')" in breadth-first) echo breadth-first ;; *) echo depth-first ;; esac; }
# prot_set: R4's protected rows → $TMPD/prot (`<ROW><TAB><from>`): checks/inventory.sh's derivation at the home, and the plan's protected: line
prot_set() {
  [ -f "$H/checks/inventory.sh" ] || { echo "ViD plan: refused — no checks/inventory.sh at the run's home: the protected rows cannot be derived." >&2; return 1; }
  ( cd "$H" && sh checks/inventory.sh protected ) > "$TMPD/protinv" 2> "$TMPD/protinv.err" || { echo "ViD plan: refused — checks/inventory.sh protected failed: $(head -n 1 "$TMPD/protinv.err")" >&2; return 1; }
  { awk '$1 == "protected" && $2 ~ /^ROW-/ { f = $3; sub(/^from=/, "", f); print $2 "\t" f }' "$TMPD/protinv"
    awk -F'\t' '$1 == "prot" { print $2 "\tdesignated" }' "$TMPD/parsed"; } > "$TMPD/prot"
}
# breadth_checks: nothing builds on a hardening step (3.2); no protected row sits in one — every hardening row checked (R4)
breadth_checks() {
  # v0.26.10.26.3 (R5): in ticket mode hardening drains after the features — no unstarted hardening step is listed before a feature
  # step; a started or closed one is passed over. The round admits in plan order, so this is the drain, with no refusal of its own
  if tickets_mode; then started; { hand closed || true; } | sed 's/[[:space:]].*$//' > "$TMPD/closed"
    _bad=$(awk -F'\t' -v sf="$TMPD/started" -v cf="$TMPD/closed" 'BEGIN { while ((getline l < sf) > 0) U[l] = 1; while ((getline l < cf) > 0) U[l] = 1 }
      $1 == "step" { if ($7 == "hardening") { if (!($2 in U)) h = h (h == "" ? "" : " ") $2 } else if (h != "") print "    feature step " $2 " is listed after the unstarted hardening step " h }' "$TMPD/parsed")
    if [ -n "$_bad" ]; then echo 'ViD plan: refused — under breadth first, in ticket mode, every unstarted hardening step comes after the feature steps in plan order:' >&2; printf '%s\n' "$_bad" >&2; return 1; fi
  fi
  _bad=$(awk -F'\t' '$1 == "step" { K[$2] = $7; B[$2] = $5; O[++n] = $2 } END { for (i = 1; i <= n; i++) { s = O[i]; m = split(B[s], a, /[ \t]+/); for (k = 1; k <= m; k++) if ((a[k] in K) && K[a[k]] == "hardening") print "    step " s " builds on " a[k] ", a hardening step" } }' "$TMPD/parsed")
  if [ -n "$_bad" ]; then echo 'ViD plan: refused — under breadth first nothing builds on a hardening step:' >&2; printf '%s\n' "$_bad" >&2; return 1; fi
  prot_set || return 1
  _bad=$(awk -F'\t' 'FILENAME == ARGV[1] { if ($1 in P) P[$1] = P[$1] "," $2; else P[$1] = $2; next } $1 == "step" && $7 == "hardening" { K[$2] = 1; next } $1 == "row" && ($3 in K) && ($2 in P) { print "    " $2 " in hardening step " $3 " (protected: " P[$2] ")" }' "$TMPD/prot" "$TMPD/parsed")
  if [ -n "$_bad" ]; then echo 'ViD plan: refused — a protected row never sits in a hardening step, whatever the reason:' >&2; printf '%s\n' "$_bad" >&2; return 1; fi
  return 0
}
# stepstate <ids, comma-separated>: checks/metrics.sh step-state at the home → $TMPD/ss; exit 1 when it cannot be read
stepstate() { if tickets_mode; then tstepstate "$1"; return $?; fi; ( cd "$H" && sh checks/metrics.sh step-state "$1" ) > "$TMPD/ss" 2> "$TMPD/ss.err" && grep -q '^step-state ' "$TMPD/ss"; }
# graded_gate <step>: R7 — every step in its builds-on closed at its current rows and graded; a refusal names the rows
graded_gate() {
  _bo=$(awk -F'\t' -v s="$1" '$1 == "step" && $2 == s { print $5 }' "$TMPD/parsed" | tr ' ' '\n' | grep -v '^-$' | grep -v '^$' | paste -sd, -)
  [ -n "$_bo" ] || return 0
  if ! stepstate "$_bo"; then echo "ViD plan: refused — the graded gate cannot read the steps $1 builds on (checks/metrics.sh step-state): $(head -n 1 "$TMPD/ss.err")" >&2; refused_ev graded "$1"; return 1; fi
  _g=$(awk 'function kv(k,  i) { for (i = 2; i <= NF; i++) if (index($i, k "=") == 1) return substr($i, length(k) + 2); return "" }
    $1 == "step-state" { s = kv("step"); O[++n] = s; C[s] = kv("closed"); G[s] = kv("graded"); CL[s] = kv("close"); next }
    $1 == "not-closed" { s = kv("step"); r = kv("row"); NC[s] = NC[s] (NC[s] == "" ? "" : " ") r; nc[s]++; next }
    $1 == "ungraded" { s = kv("step"); r = kv("row"); UG[s] = UG[s] (UG[s] == "" ? "" : " ") r; ug[s]++ }
    END { for (i = 1; i <= n; i++) { s = O[i]
      if (C[s] != "yes") { if (CL[s] == "none") printf "    %s is not closed: never closed\n", s; else printf "    %s is not closed at its current rows: %d rows (%s)\n", s, nc[s], NC[s] }
      else if (G[s] != "yes") printf "    %s is closed, not graded: %d rows (%s)\n", s, ug[s], UG[s] } }' "$TMPD/ss")
  [ -z "$_g" ] && return 0
  echo "ViD plan: refused — the graded gate: $1 starts only when every step it builds on is closed and graded:" >&2; printf '%s\n' "$_g" >&2
  echo "    Grade a closed step's rows from its close (sh checks/brief.sh write --role grader --catch-up <step> --slice <N>); close an unclosed one first." >&2
  refused_ev graded "$1"; return 1
}
# dep_safeguard: R5 — over $TMPD/newh (`<row> <hardening step> <PREV step or ->`), the dependents taken from PREV ($_pv):
# the feature steps there whose builds-on names the row's step (a hardening step is where edge work goes, not a core path)
dep_safeguard() {
  awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "step" && $7 != "hardening") { n = split($5, a, /[ \t]+/); for (k = 1; k <= n; k++) if (a[k] != "-" && a[k] != "") D[a[k]] = D[a[k]] (D[a[k]] == "" ? "" : " ") $2 } next }
    $3 != "-" && D[$3] != "" { print $1 "\t" $3 "\t" D[$3] }' "$_pv" "$TMPD/newh" > "$TMPD/deps"
  [ -s "$TMPD/deps" ] || return 0
  # the steps read: the hardening steps holding the moved rows (their breaches), and every dependent still in the plan (done)
  _q=$( { cut -f2 "$TMPD/newh"; cut -f3 "$TMPD/deps" | tr ' ' '\n'; } | grep -v '^$' | sort -u | while IFS= read -r _x; do hasstep "$_x" && printf '%s\n' "$_x"; done | paste -sd, -)
  stepstate "$_q" || { echo "ViD plan: refused — the dependency safeguard cannot read step-state (checks/metrics.sh): $(head -n 1 "$TMPD/ss.err")" >&2; return 1; }
  _need=$(awk -F'\t' -v sf="$TMPD/ss" 'function kv(l, k,   n, a, i) { n = split(l, a, " "); for (i = 2; i <= n; i++) if (index(a[i], k "=") == 1) return substr(a[i], length(k) + 2); return "" }
    BEGIN { while ((getline l < sf) > 0) { split(l, a, " "); if (a[1] == "breach") BR[kv(l, "row")] = 1; else if (a[1] == "step-state") DN[kv(l, "step")] = kv(l, "done") } }
    ($1 in BR) { n = split($3, d, " "); for (k = 1; k <= n; k++) if ((d[k] in DN) && DN[d[k]] != "yes") print $1 "\t" d[k] }' "$TMPD/deps")
  [ -n "$_need" ] || return 0
  _miss=$(printf '%s\n' "$_need" | cut -f2 | sort -u | while IFS= read -r _x; do case ",$NNB," in (*",$_x,"*) ;; (*) printf '%s\n' "$_x" ;; esac; done | paste -sd, -)
  [ -z "$_miss" ] && return 0
  echo "ViD plan: refused — the dependency safeguard: a row with an open product breach moves to hardening while a step that built on its step is not done:" >&2
  printf '%s\n' "$_need" | awk -F'\t' '{ printf "    %s, needed by %s (not done)\n", $1, $2 }' >&2
  if [ -n "$NNB" ]; then echo "    --not-needed-by names $NNB, not every such step: $_miss is missing." >&2
  else echo "    Fix it first, or name every such step and why it doesn't need the row: --not-needed-by $(printf '%s\n' "$_need" | cut -f2 | sort -u | paste -sd, -) \"<why>\"." >&2; fi
  return 1
}
# --- v0.26.10.12.3 (R6): ticket-mode admission reads the stand-in records of .vid/tw/handed and TW's
# .vid/tw/log, never evidence or receipts: closed steps (`closed <step>`), row states (`row <id> <state>`, the newest
# counts), the current stage's candidate (`candidate <n>`) ---
# tickets_mode: RUN-STATE at the home says `mode: tickets`
# hasstep <id>: the parsed plan holds that step, its id read as it stands, never as a pattern nor a number
hasstep() { awk -F'\t' -v s="$1" '$1 == "step" && $2 "" == s "" { f = 1; exit } END { exit !f }' "$TMPD/parsed"; }
tickets_mode() { [ "$(sed -n 's/^mode:[[:space:]]*//p' "$H/.vid/RUN-STATE.md" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')" = tickets ]; }
# hand <kind>: the handed lines of that kind, less the kind and the stand-in label; trs: $TMPD/rs, `<row><TAB><state>`
hand() { [ -f "$H/.vid/tw/handed" ] && sed -n "s/^$1[[:space:]][[:space:]]*//p" "$H/.vid/tw/handed" | sed 's/[[:space:]]*|[[:space:]]*stand-in.*$//'; }
trs() { tmpd; { hand row || true; } | awk '{ S[$1] = $2 } END { for (r in S) print r "\t" S[r] }' > "$TMPD/rs"; }
TOK='function ok(x) { return x ~ /^(accepted|accepted-by-ruling|owed|paid|held|known-limit)$/ }'
# 0.26.10.29.2 (R9): tclosed <step> (after trs): closed at its current rows — its `closed` line, and every row it holds in this
# plan in a settled handed state (accepted, accepted by ruling, owed, paid, held, known limit), so rows it gained after
# its close, rows a landing reset and rows a later C3 marked failing all hold it open; TUN, the rows that are not settled,
# set only when it has its closed line
tclosed() { TUN=''; { hand closed || true; } | grep -qxF -- "$1" || return 1
  TUN=$(awk -F'\t' -v b="$1" "$TOK"' FILENAME == ARGV[1] { S[$1] = $2; next } $1 == "row" && $3 == b && !ok(S[$2]) { printf "%s%s", (n++ ? " " : ""), $2 }' "$TMPD/rs" "$TMPD/parsed"); [ -z "$TUN" ]; }
# trules <step> <new rows file>: rule B — each step it builds on closed at its current rows (tclosed), or its rows owed, paid,
# held or known limits; rule A — the rows of started steps not accepted, ruled, owed, paid, held or limits, with the step's
# new rows, each once, within budget() (60 × .vid/budget stacks=, or unverified-rows=: planner.sh's P12 reads the same)
# R12-SPEED part B: rule B in ticket mode refuses a step with a test no started step ever held while a step it builds on is closed with a
# test not settled (accepted, accepted by ruling, owed, paid, held, known limit), or not closed with a test not owed, paid, held or a
# known limit. The rule stands in plan.sh twice, in trules and in rd_blk: changed in both, or in neither
trules() {
  _s=$1; _nr=$2; GAP=''; trs
  for _b in $(awk -F'\t' -v s="$_s" '$1 == "step" && $2 == s { print $5 }' "$TMPD/parsed" | tr ' ' '\n' | grep -v '^-$' | grep -v '^$'); do
    tclosed "$_b" && continue
    if [ -n "$TUN" ]; then GAP="$GAP
    $_s builds on $_b, which is closed, but its rows $TUN are not accepted, ruled, owed, paid, held or known limits (gained or reset since its close, or failing)"; continue; fi
    _o=$(awk -F'\t' -v b="$_b" 'FILENAME == ARGV[1] { S[$1] = $2; next } $1 == "row" && $3 == b && S[$2] !~ /^(owed|paid|held|known-limit)$/ { printf "%s%s", (n++ ? " " : ""), $2 }' "$TMPD/rs" "$TMPD/parsed")
    [ -z "$_o" ] || GAP="$GAP
    $_s builds on $_b, which is not closed, and its rows $_o are not owed, held or known limits"
  done
  if [ -n "$GAP" ]; then echo "ViD plan: refused — rule B (tickets):$GAP" >&2; refused_ev rule-B "$_s"; return 1; fi
  # PD §6 (PARALLEL-DEVAGENTS): in GitHub auto, with a registry, rule A refuses nothing here; its warning is rule-a's, per DevAgent, in
  # round.sh's alarms. GitHub manual as before, whatever the settings hold
  if ! lmode "$H" manual && grep -q '^devagent:' "$H/.vid/tw/settings" 2>/dev/null; then return 0; fi
  _bud=$(budget); _cf=$TMPD/charged
  # v0.26.10.26.3 (R5): under breadth first, charged rows parked in an unstarted hardening step leave rule A's count, as develop's
  if [ "$(strat)" = breadth-first ]; then
    awk -F'\t' -v sf="$TMPD/started" 'BEGIN { while ((getline l < sf) > 0) S[l] = 1 } FILENAME == ARGV[1] { if ($1 == "step" && $7 == "hardening" && !($2 in S)) K[$2] = 1; else if ($1 == "row" && ($3 in K)) P[$2] = 1; next } !($1 in P)' "$TMPD/parsed" "$TMPD/charged" > "$TMPD/charged.a"; _cf=$TMPD/charged.a
  fi
  _u=$(awk -F'\t' "$TOK"' FILENAME == ARGV[1] { S[$1] = $2; next } FILENAME == ARGV[2] { C[$1] = 1; next } { N[$1] = 1 } END { for (r in C) if (!ok(S[r])) n++; for (r in N) if (!(r in C) && !ok(S[r])) k++; print n + k, k + 0 }' "$TMPD/rs" "$_cf" "$_nr")
  _tot=${_u% *}; _new=${_u#* }
  if [ "$_tot" -gt "$_bud" ]; then
    echo "ViD plan: refused — rule A (tickets): $_tot open rows would exceed the ceiling of $_bud ($((_tot - _new)) rows of started steps are not accepted, ruled, owed, paid, held or known limits; $_new of $_s's rows are new). Split $_s smaller, or let started rows be accepted." >&2; refused_ev rule-A "$_s"; return 1
  fi
  return 0
}
# tlimit <step>: the open-ticket limit (.vid/tw/settings open-tickets:) — the newest sync's open tickets, those published
# after it, and every started step with no ticket published yet, each once; at the limit a new step is refused
tlimit() {
  _l=$(sed -n 's/^open-tickets:[[:space:]]*\([0-9][0-9]*\)[[:space:]]*$/\1/p' "$H/.vid/tw/settings" 2>/dev/null | head -n 1); [ -n "$_l" ] || return 0
  _n=$( { cat "$H/.vid/tw/log" 2>/dev/null || true; } | awk -v sf="$TMPD/started" "$AWKAT"' BEGIN { while ((getline l < sf) > 0) U[l] = 1 }
    $1 == "sync" { split("", O); n = split(kv("open"), a, ","); for (i = 1; i <= n; i++) if (a[i] ~ /^[0-9]+$/) O[a[i]] = 1 }
    $1 == "published" && $3 == "kind=task" { K[$2] = 1; next }   # a task holds no lane of the limit (the DevAgent communication design §4.3)
    $1 == "published" { O[$2] = 1; P[kv("step")] = 1 } $1 == "withdrawn" { delete O[$2] }
    END { for (t in O) if (!(t in K)) { c++; o = o " #" t } for (s in U) if (!(s in P)) { c++; o = o " " s } print c + 0 ":" o }')
  [ "${_n%%:*}" -lt "$_l" ] && return 0
  echo "ViD plan: refused — the open-ticket limit: ${_n%%:*} tickets open or owed (${_n#*: }) of open-tickets: $_l; $1 waits until one closes (sh checks/github.sh tw-sync)." >&2; refused_ev open-tickets "$1"; return 1
}
# tstepstate <ids, comma-separated>: breadth first's step states in ticket mode → $TMPD/ss, as metrics.sh step-state's
# lines: a closed step (handed) is closed and graded (its rows' T5 is in their acceptance); a failing row a breach.
# 0.26.10.29.2 (R9): closed at its current rows, as rule B reads it (tclosed); a closed line with rows not settled since is
# not closed, each such row a not-closed line
tstepstate() { trs; : > "$TMPD/ss"; for _x in $(printf '%s\n' "$1" | tr ',' '\n'); do
    if tclosed "$_x"; then _c=yes; _w=handed; elif [ -n "$TUN" ]; then _c=no; _w=handed; for _r in $(printf '%s\n' "$TUN" | tr ' ' '\n'); do printf 'not-closed step=%s row=%s\n' "$_x" "$_r" >> "$TMPD/ss"; done; else _c=no; _w=none; fi
    _d=$_c; [ "$_c" = no ] || ! awk -F'\t' -v s="$_x" 'FILENAME == ARGV[1] { S[$1] = $2; next } $1 == "row" && $3 == s && S[$2] == "held" { f = 1 } END { exit !f }' "$TMPD/rs" "$TMPD/parsed" 2>/dev/null || _d=no   # done: closed, with no held row (v0.26.10.25.3)
    printf 'step-state step=%s closed=%s graded=%s close=%s done=%s\n' "$_x" "$_c" "$_c" "$_w" "$_d" >> "$TMPD/ss"; done
  # v0.26.10.26.3 (R5): a breach is the row's newest decision failing or held on a product failure, whatever its handed line says; a
  # handed failing line with no weak-test decision under it (a close's red) stays one
  tdec; awk -F'\t' 'FILENAME == ARGV[1] { if ($3 == "product") P[$2] = 1; else W[$2] = 1; next } $2 == "failing" && !($1 in W) { P[$1] = 1 } END { for (r in P) print "breach row=" r }' "$TMPD/dec" "$TMPD/rs" >> "$TMPD/ss"; grep -q '^step-state ' "$TMPD/ss"; }
# tdec (its names _d…, for it runs inside the admission's): $TMPD/dec, `<row or transition> TAB <its row> TAB product|weak` for each one whose newest decision (.vid/decide/state, its
# rows file's words) fails or holds it on a failure (v0.26.10.26.3; decide.sh: a product failure, else a weak test)
tdec() { : > "$TMPD/dec"; [ -f "$H/.vid/decide/state" ] || return 0
  while IFS=$(printf '\t') read -r _dr _dfi _dst _dp _dh _dw; do case $_dfi in failing|held) ;; *) continue ;; esac; [ "$_dst" = failing ] || continue
    _dtx=$(awk -F'\t' -v r="$_dr" '$1 == r { print $6; exit }' "$H/.vid/decide/pr-$_dp-$_dh.rows" 2>/dev/null)
    _dtx=${_dtx%% — earlier:*}; _dtx=${_dtx%% — siblings:*}   # its own kind, never an earlier one's (decide.sh's words)
    case $_dtx in *'failing, a product failure'*) _dk=product ;; *'failing, a weak test'*) _dk=weak ;; *) continue ;; esac; printf '%s\t%s\t%s\n' "$_dr" "${_dr%-T[0-9]*}" "$_dk" >> "$TMPD/dec"; done < "$H/.vid/decide/state"; }
# rules <step> <tree-ish> <new rows file> [dirty-check yes|no]: rules A and B for a step whose rows are new; prints the refusal, exit 1
rules() {
  _s=$1; _at=$2; _nr=$3
  CURP=$(awk -F'\t' -v s="$_s" '$1 == "cur" && $2 == s { print $3 }' "$TMPD/parsed")
  if [ "${4:-yes}" = yes ]; then
    # shellcheck disable=SC2086
    _d=$(IFS=' '; git status --porcelain -- $CURP 2>/dev/null | grep -v ' \.vid/' | head -n 5)
    if [ -n "$_d" ]; then echo "ViD plan: refused — $_s: the checking worktree has uncommitted changes on its currency paths (commit or restore them first; an unseen edit to what it builds on can neither pass nor hide):" >&2; printf '%s\n' "$_d" | sed 's/^/    /' >&2; refused_ev dirty-currency "$_s"; return 1; fi
  fi
  if tickets_mode; then trules "$_s" "$_nr"; return $?; fi
  mkmap "$TMPD/map" || return 1
  states "$_at" || return 1
  GAP=''
  for _b in $(awk -F'\t' -v s="$_s" '$1 == "step" && $2 == s { print $5 }' "$TMPD/parsed" | tr ' ' '\n' | grep -v '^-$' | grep -v '^$'); do
    _g=$(awk -F'\t' -v b="$_b" 'NR == FNR { if ($1 == "row" && $3 == b) R[$2] = 1; next } ($1 in R) && $2 != "pass" && $2 != "owed" && $2 != "deploy-owed" && $2 != "held" && $2 != "later" { printf "%s%s %s", (n++ ? ", " : ""), $1, ($2 == "never" ? "never run" : ($2 == "stale" ? "never run on the current code" : $2 " — " $3)) }' "$TMPD/parsed" "$TMPD/states")
    [ -n "$_g" ] && GAP="$GAP
    $_s builds on $_b, which is not passing: $_g"
  done
  if [ -n "$GAP" ]; then echo "ViD plan: refused — rule B:$GAP" >&2; echo "    Fix $_s's prerequisite, or change the plan (sh checks/plan.sh change split \"…\"): a red row split into its own step that $_s does not build on." >&2; refused_ev rule-B "$_s"; return 1; fi
  _bud=$(budget)
  # v0.9.7.2 (3.2, R6): under breadth first, charged rows now parked in an unstarted hardening step leave rule A's count
  _cf=$TMPD/charged
  if [ "$(strat)" = breadth-first ]; then
    awk -F'\t' -v sf="$TMPD/started" 'BEGIN { while ((getline l < sf) > 0) S[l] = 1 } FILENAME == ARGV[1] { if ($1 == "step" && $7 == "hardening" && !($2 in S)) K[$2] = 1; else if ($1 == "row" && ($3 in K)) P[$2] = 1; next } !($1 in P)' "$TMPD/parsed" "$TMPD/charged" > "$TMPD/charged.a"; _cf=$TMPD/charged.a
  fi
  _u=$(awk -F'\t' 'FILENAME == ARGV[1] { C[$1] = 1; next } FILENAME == ARGV[2] { N[$1] = 1; next } (($1 in C) || ($1 in N)) && $2 != "pass" && $2 != "owed" && $2 != "deploy-owed" && $2 != "held" && $2 != "later" { n++; if ($1 in N && !($1 in C)) k++ } END { print n + 0, k + 0 }' "$_cf" "$_nr" "$TMPD/states")
  _tot=${_u% *}; _new=${_u#* }
  if [ "$_tot" -gt "$_bud" ]; then
    echo "ViD plan: refused — rule A: $_tot unverified rows would exceed unverified-rows=$_bud ($((_tot - _new)) rows of started steps are not passing on current results; $_new of $_s's new rows are not). Turn started rows green, or split $_s smaller." >&2; refused_ev rule-A "$_s"; return 1
  fi
  return 0
}
# EC-4.3 (ECOSYSTEM): eco_unmet <step>, the step's stage's unmet `outside:` lines (checks/ecosystem.sh status at the home, `unmet `
# cut off), nothing when STAGES.md holds no `outside:` line (ecosystem.sh not run); non-zero when the status cannot be read
eco_unmet() { grep -qE '^[[:space:]]*outside:' "$H/STAGES.md" 2>/dev/null || return 0
  ( cd "$H" && sh "${LIBF%/lib.sh}/ecosystem.sh" status "$1" ) > "$TMPD/eco" 2> "$TMPD/eco.e" || return 1; sed -n 's/^unmet //p' "$TMPD/eco"; }
# amemo <key> <command>…: the command's output. Within one `ready due` (ADMEMO, a folder of its own) a read that succeeded is kept under
# the key and given again to the next step's admission, nothing in the project changing between them; elsewhere the command alone
amemo() { _mk=$1; shift; if [ -n "${ADMEMO:-}" ] && [ -f "$ADMEMO/$_mk" ]; then cat "$ADMEMO/$_mk"; return 0; fi
  "$@" > "$TMPD/am.o" || return $?; [ -z "${ADMEMO:-}" ] || cp "$TMPD/am.o" "$ADMEMO/$_mk"; cat "$TMPD/am.o"; }
# admit_step <step> <tree-ish>: the admission (start, admit)
admit_step() {
  _s=$1; _at=$2; _nh=''; _bes=''
  load_plan || return 1
  # GM-2 T2: in GitHub manual the holds are skipped — the stage scope, the graded gate, the open-ticket limit and rules A and B; their
  # facts are the publish's warnings (GM M12). The plan must still be recorded and hold the step, and the start is recorded as today
  ! pman "$H" || _nh=yes
  _lh=$(events plan-change | tail -n 1 | awk "$AWKAT"' { print kv("hash") }')
  if [ -z "$_lh" ]; then echo "ViD plan: refused — the plan has no recorded change: run sh checks/plan.sh change create \"<why>\"." >&2; refused_ev unrecorded-plan "$_s"; return 1; fi
  # v0.9.7.0.11 (3.8a, R16): a raw-hash mismatch is no change when the block equals the last recorded plan in canonical form
  if [ "$_lh" != "$PLANHASH" ] && [ -f "$H/.vid/plans/$_lh.plan" ] && [ "$(canon < "$TMPD/block")" = "$(canon < "$H/.vid/plans/$_lh.plan")" ]; then PLANHASH=$_lh; fi
  if [ "$_lh" != "$PLANHASH" ]; then echo "ViD plan: refused — the plan changed without a recorded change (block $PLANHASH, last recorded $_lh): run sh checks/plan.sh change <what> \"<why>\"." >&2; refused_ev unrecorded-plan "$_s"; return 1; fi
  hasstep "$_s" || { echo "ViD plan: refused — no step $_s in the plan." >&2; refused_ev no-step "$_s"; return 1; }
  # v0.26.10.5 (R6): with STAGES.md at the home, a step holding a row outside stages 1 to the current one is refused,
  # started or not, a pull-forward or not — the next stage's steps are planned when the current one closes
  if [ -z "$_nh" ] && [ -f "$H/STAGES.md" ] && [ -f "$H/checks/stages.sh" ]; then
    ( cd "$H" && amemo scope sh checks/stages.sh scope ) > "$TMPD/stscope" 2> "$TMPD/stscope.err" || { echo "ViD plan: refused — the stage scope cannot be read (checks/stages.sh scope): $(head -n 1 "$TMPD/stscope.err")" >&2; refused_ev stage "$_s"; return 1; }
    _cur=$( cd "$H" && amemo current sh checks/stages.sh current )
    # v0.26.10.12.3 (R6): in ticket mode the next stage too once the current has its candidate (handed); a seam is stage 1;
    # each row's stage, a seam's too, is planner.sh rows' where it gives one (its moved: counts), else stages.sh's;
    # a started step passes, its rows moved since or not (a started step is never refused)
    # v0.26.10.26.2 (R2): the setup hold — the next stage waits for a first passed D1 (`staged`) or the owner's `setup-hold off`
    # v0.26.10.26.5 (R3): with `held-after: <N>` recorded, no step of stage N+1 more is admitted
    _ha=$(sed -n 's/^held-after:[[:space:]]*//p' "$H/.vid/RUN-STATE.md" 2>/dev/null | head -n 1)
    [ -z "$_ha" ] || [ "$_cur" -le "$_ha" ] || _cur=$_ha   # the close moved stage: on, the hold keeps N+1 out
    # PD-22: or, with `beside: <N>` recorded on the owner's word (queue.sh control beside), N the current stage; still one stage further
    if tickets_mode; then _bes=''; { { hand candidate || true; } | grep -qx "$_cur" || { grep -qx "beside: $_cur" "$H/.vid/RUN-STATE.md" && _bes=$_cur; }; } && [ "$_ha" != "$_cur" ] && { { hand staged || true; } | grep -q . || { hand setup-hold || true; } | grep -qx off; } && _cur=$((_cur + 1)); _pl=$(cd "$(dirname "$0")" && pwd)/planner.sh
      # 0.26.11.1.2 (R6): either read failing refuses, as the scope's read above does; never an empty list
      ( cd "$H" && amemo "upto-$_cur" sh checks/stages.sh scope --upto "$_cur" ) > "$TMPD/st0" 2> "$TMPD/st0.err" || { echo "ViD plan: refused — the stage scope cannot be read (checks/stages.sh scope --upto $_cur): $(head -n 1 "$TMPD/st0.err")" >&2; refused_ev stage "$_s"; return 1; }
      ( cd "$H" && amemo rows sh "$_pl" rows ) > "$TMPD/plr" 2> "$TMPD/plr.err" || { echo "ViD plan: refused — the plan's rows cannot be read (checks/planner.sh rows): $(head -n 1 "$TMPD/plr.err")" >&2; refused_ev stage "$_s"; return 1; }
      [ "$_cur" -lt 1 ] || tinvids | grep '^SEAM-' >> "$TMPD/st0"
      awk -F'\t' -v c="$_cur" 'FILENAME == ARGV[1] { if ($1 !~ /^#/ && ($5 ~ /^[0-9]+$/ || $5 == "later")) P[$1] = ($5 != "later" && $5 + 0 <= c); next } !($1 in P) || P[$1] { print } END { for (r in P) if (P[r]) print r }' "$TMPD/plr" "$TMPD/st0" > "$TMPD/stscope"
      started; ! grep -qxF -- "$_s" "$TMPD/started" || cut -f2 "$TMPD/parsed" >> "$TMPD/stscope"; fi
    _lo=1; sed -n '/^```vid-stages$/,/^```$/p' "$H/STAGES.md" | grep -qE '^[[:space:]]*STAGE-0+[[:space:]]*\|' && _lo=0   # v0.26.10.8 (R2)
    _out=$(awk -F'\t' 'NR == FNR { S[$1] = 1; next } $1 == "row" && $3 == s && !($2 in S) { printf "%s%s", (n++ ? ", " : ""), $2 }' s="$_s" "$TMPD/stscope" "$TMPD/parsed")
    if [ -n "$_out" ]; then
      echo "ViD plan: refused — $_s holds rows outside stages $_lo to $_cur (the current stage): $_out. A later stage's rows are planned when the current stage closes; a pull-forward brings the minimum piece forward and never admits a later row (proven by this stage's rows that use it)." >&2
      refused_ev stage "$_s"; return 1
    fi
  fi
  started
  if grep -qxF -- "$_s" "$TMPD/started"; then
    # v0.26.10.24 (R4): `start` on a started step is recorded, outside ticket mode, for the commit guard
    if [ "${RESUMING:-}" = yes ] && ! tickets_mode; then printf 'step-resumed step=%s plan=%s at=%s\n' "$_s" "$PLANHASH" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> "$H/.vid/metrics-events"; fi
    echo "ViD plan: $_s already started — admitted (a started step is never refused again)"; return 0; fi
  # EC-4.3 (ECOSYSTEM): in develop and GitHub auto, an unmet outside: line of the step's stage holds it (GitHub manual: a warning)
  if [ -z "$_nh" ]; then _eu=$(eco_unmet "$_s") || { echo "ViD plan: refused — the hub's hold cannot be read (checks/ecosystem.sh status $_s): $(head -n 1 "$TMPD/eco.e")" >&2; refused_ev outside "$_s"; return 1; }
    if [ -n "$_eu" ]; then echo "ViD plan: refused — $_s waits on the hub: $(printf '%s\n' "$_eu" | paste -sd ';' - | sed 's/;/; /g'). A step of a stage whose outside: line is unmet starts once the hub has it, read again." >&2; refused_ev outside "$_s"; return 1; fi; fi
  _bf=$(strat)
  # v0.9.7.2 (3.5, R7): the graded gate — every admission of a new step under breadth first, a split of charged rows too
  if [ -z "$_nh" ] && [ "$_bf" = breadth-first ]; then graded_gate "$_s" || return 1; fi
  if [ -z "$_nh" ] && tickets_mode; then tlimit "$_s" || return 1; fi   # v0.26.10.12.3 (R6): the open-ticket limit, every new step
  awk -F'\t' -v s="$_s" '$1 == "row" && $3 == s { print $2 }' "$TMPD/parsed" > "$TMPD/steprows"
  awk -F'\t' 'FILENAME == ARGV[1] { C[$1] = 1; next } !($1 in C)' "$TMPD/charged" "$TMPD/steprows" > "$TMPD/newrows"
  # PD-22: a step of the stage opened beside the one in work, its rows a started step's before a split: rule B all the same
  if [ -n "${_bes:-}" ] && [ ! -s "$TMPD/newrows" ] && awk -F'\t' -v c="$_bes" 'FILENAME == ARGV[1] { R[$1] = 1; next } ($1 in R) && $5 ~ /^[0-9]+$/ && $5 + 0 > c { f = 1 } END { exit !f }' "$TMPD/steprows" "$TMPD/plr"; then cp "$TMPD/steprows" "$TMPD/newrows"; fi
  # v0.9.7.2 (3.2): a hardening step's admission runs rule A with its parked rows counted as new rows
  if [ "$_bf" = breadth-first ] && [ "$(awk -F'\t' -v s="$_s" '$1 == "step" && $2 == s { print $7 }' "$TMPD/parsed")" = hardening ]; then cp "$TMPD/steprows" "$TMPD/newrows"; fi
  if [ -z "$_nh" ] && [ -s "$TMPD/newrows" ]; then rules "$_s" "$_at" "$TMPD/newrows" yes || return 1; fi
  # GM-4 K1 (J3): admit's dry admission (DRY) judges as start does and records no start
  [ -n "${DRY:-}" ] || { mkdir -p "$H/.vid"; printf 'step-start step=%s plan=%s base=%s at=%s\n' "$_s" "$PLANHASH" "$(git rev-parse --short=12 HEAD 2>/dev/null || echo nohead)" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> "$H/.vid/metrics-events"; }
  _av=admitted; [ -z "${DRY:-}" ] || _av='would be admitted'
  if [ -n "$_nh" ]; then echo "ViD plan: $_av $_s under plan $PLANHASH — GitHub manual: no hold (its stage, its builds-on, rules A and B, the graded gate and the open-ticket limit are the publish's warnings)"
  elif [ -s "$TMPD/newrows" ]; then echo "ViD plan: $_av $_s under plan $PLANHASH"; else echo "ViD plan: $_av $_s under plan $PLANHASH — its rows all belonged to a started step, so neither rule applies"; fi
  return 0
}
# step_base <step>: `base step=<id> commit=<sha> from=step-start|brief|step-start-time` (v0.9.6.1 3.5)
step_base() {
  _l=$(events step-start | awk "$AWKAT"' kv("step") == "'"$1"'"' | head -n 1)
  [ -n "$_l" ] || { echo "ViD plan: refused — step $1 was never started (no step-start event names it)." >&2; return 1; }
  _b=$(evkv "$_l" base)
  if [ -n "$_b" ]; then echo "base step=$1 commit=$_b from=step-start"; return 0; fi
  # before 0.9.6.1: the first builder (or fixer) brief naming the step
  tmpd; : > "$TMPD/bq"
  for _f in $(find "$H/.vid/briefs" -type f -name '*.md' 2>/dev/null | sort); do
    _hd=$(sed -n '1,12p' "$_f")
    _ro=$(printf '%s\n' "$_hd" | sed -n 's/^.*role:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]].*$//')
    _st=$(printf '%s\n' "$_hd" | sed -n 's/^.*step:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]].*$//')
    _qa=$(printf '%s\n' "$_hd" | sed -n 's/^.*quoted-at:[[:space:]]*//p' | head -n 1 | sed 's/[[:space:]].*$//')
    case "$_ro" in builder|fixer) ;; *) continue ;; esac
    [ "$_st" = "$1" ] && [ -n "$_qa" ] || continue
    _rel=${_f#"$H"/}
    _at=$(events brief-check | awk "$AWKAT"' kv("result") == "ok" && (kv("path") == "'"$_rel"'" || kv("path") == "'"$_f"'") { a = lastat(); if (a != "") { print a; exit } }')
    printf '%s\t%s\t%s\n' "${_at:-9999}" "$_rel" "$_qa" >> "$TMPD/bq"
  done
  _q=$(sort -t "$(printf '\t')" -k1,1 -k2,2 "$TMPD/bq" | head -n 1 | cut -f3)
  if [ -n "$_q" ] && _c=$(git rev-parse -q --verify "$_q^{commit}" 2>/dev/null); then
    echo "base step=$1 commit=$(git rev-parse --short=12 "$_c") from=brief"; return 0; fi
  _a=$(printf '%s\n' "$_l" | awk "$AWKAT"' { print lastat() }')
  if [ -n "$_a" ] && _c=$(git rev-list -1 --before="$_a" HEAD 2>/dev/null) && [ -n "$_c" ]; then
    echo "base step=$1 commit=$(git rev-parse --short=12 "$_c") from=step-start-time"; return 0; fi
  echo "ViD plan: refused — step $1 has no base: its step-start carries no base=, no builder brief names it, and no commit precedes its start time." >&2
  return 1
}
# v0.9.6.2 (3.3): the decision arguments and their references
TRIGGERS='initial test-evidence owner-answer agent-failure cost discovered-dependency scope-change gate-refusal unknown'
# decide_args: refuses (stderr, exit 1) a change whose decision arguments do not hold
decide_args() {
  if [ -n "$ARGERR" ]; then echo "ViD plan: refused — $ARGERR." >&2; return 1; fi
  if [ -z "$TRIG" ] || [ -z "$EXPECT" ]; then
    echo "ViD plan: refused — a plan change under the gate is a decision: name its trigger and its expected effect, --trigger <t>[,<t>…] [--evidence <ref>[,<ref>…]] --expect \"<one line>\" (triggers: $(printf '%s' "$TRIGGERS" | sed 's/ /, /g'))." >&2; return 1; fi
  case "$EXPECT$ALTS" in *'
'*) echo 'ViD plan: refused — --expect and --alternatives are one line each.' >&2; return 1 ;; esac
  _need=no
  for _t in $(printf '%s\n' "$TRIG" | tr ',' '\n'); do
    case " $TRIGGERS " in *" $_t "*) ;; *) echo "ViD plan: refused — '$_t' is no trigger (triggers: $(printf '%s' "$TRIGGERS" | sed 's/ /, /g'))." >&2; return 1 ;; esac
    case "$_t" in initial|unknown) ;; *) _need=yes ;; esac
  done
  if [ "$_need" = yes ] && [ -z "$EVID" ]; then echo "ViD plan: refused — the trigger $TRIG needs at least one evidence reference: --evidence receipt:<name>[#<case>] | question:Q<n> | agent:<id> | refusal:<attempt> | step:<id> | commit:<sha>." >&2; return 1; fi
  for _r in $(printf '%s\n' "$EVID" | tr ',' '\n'); do
    [ -n "$_r" ] || continue
    ref_ok "$_r" || { echo "ViD plan: refused — the evidence reference '$_r' does not resolve; the plan keeps its recorded hash." >&2; return 1; }
  done
  return 0
}
# ref_ok <ref>: exit 0 when the reference names something that exists
ref_ok() {
  case "$1" in
    receipt:*)
      _n=${1#receipt:}; _c=''; case "$_n" in *'#'*) _c=${_n#*#}; _n=${_n%%#*} ;; esac
      case "$_n" in ''|*/*|.*) return 1 ;; esac
      [ -f "$H/.vid/ledger-results/$_n" ] || return 1
      [ -z "$_c" ] || awk -v c="$_c" '$1 == "case" && $2 == c { f = 1 } END { exit f ? 0 : 1 }' "$H/.vid/ledger-results/$_n.cases" 2>/dev/null ;;
    question:Q*) _q=${1#question:Q}; [ -n "$_q" ] || return 1   # FIX-BATCH-T3 (F-35): develop's question event, or the owner's list's Q<n>
      events question | awk -v q="$_q" "$AWKAT"' kv("n") == q { f = 1 } END { exit f ? 0 : 1 }' || events queue-asked | awk -v q="Q$_q" '$2 == q { f = 1 } END { exit f ? 0 : 1 }' ;;
    agent:*) _a=${1#agent:}; [ -n "$_a" ] && events agent-start | awk -v a="$_a" "$AWKAT"' kv("agent") == a { f = 1 } END { exit f ? 0 : 1 }' ;;
    refusal:*) _a=${1#refusal:}; [ -n "$_a" ] && events refused | awk -v a="$_a" "$AWKAT"' kv("attempt") == a { f = 1 } END { exit f ? 0 : 1 }' ;;
    step:*)
      _s=${1#step:}; [ -n "$_s" ] || return 1
      for _f in "$TMPD/block" "$H/.vid/plans/$PREV.plan"; do
        [ -f "$_f" ] && awk -v s="$_s" '{ l = $0; sub(/^[ \t]*/, "", l) } l ~ /^step[ \t]/ { split(l, a, "|"); id = a[1]; sub(/^step[ \t]+/, "", id); gsub(/[ \t]+$/, "", id); if (id == s) f = 1 } END { exit f ? 0 : 1 }' "$_f" && return 0
      done
      return 1 ;;
    commit:*) _c=${1#commit:}; [ -n "$_c" ] && git rev-parse -q --verify "$_c^{commit}" >/dev/null 2>&1 ;;
    ticket:*) tickets_mode && [ -n "${1#ticket:}" ] && grep -q "^published ${1#ticket:} " "$H/.vid/tw/log" 2>/dev/null ;;   # v0.26.10.12.3 (R9)
    *) return 1 ;;
  esac
}
# write_decision <accepted|refused> [<refusal line>]: .vid/plans/decisions/<DID>.why and <DID>.plan, written once
write_decision() {
  _dd="$H/.vid/plans/decisions"; mkdir -p "$_dd" || return 0
  cp "$TMPD/block" "$_dd/$DID.plan"
  { printf 'id=%s\nat=%s\nresult=%s\nwhat=%s\nprev=%s\ncandidate=%s\ncommit=%s\n' "$DID" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$1" "$WHAT" "$PREV" "$CAND" "$(git rev-parse --short=12 HEAD 2>/dev/null || echo none)"
    printf 'trigger=%s\nevidence=%s\nexpect=%s\nalternatives=%s\n' "${TRIG:--}" "${EVID:--}" "${EXPECT:--}" "${ALTS:--}"
    [ -z "${NNB:-}" ] || printf 'not-needed-by=%s\nnot-needed-why=%s\n' "$NNB" "$NNW"
    if [ "$1" = refused ]; then printf 'refusal=%s\n' "$2"; fi
  } > "$_dd/$DID.why.tmp" && mv "$_dd/$DID.why.tmp" "$_dd/$DID.why"
}
# 0.26.10.29.2 (R1): runstage, the newest stage start at the home (the gate's order). tplanner: in ticket mode, while it is `run`, or
# `replan`, a call's own (connect.sh), with a plan recorded before (never /vid plan's session, /vid mode's sitting, VID_CALLER, nor a
# call's first plan, which are recorded first and checked by the ratification after, nor develop), the candidate is
# held to ticket mode's own plan rules before it is recorded: planner.sh check on it, at the ceiling this change raises
# (`other` naming unverified-rows=<n>, read as the kept plan's raise is), refused only on a flag the newest recorded plan,
# checked at that same ceiling, did not have; so a flag outside the block, or one already there, never blocks a change.
# The flags it adds are printed and the refusal is kept as any other (result=refused, the recorded hash unchanged).
# planner.sh's P3 (a planned, moved or owed row in no step) refuses a change that orphans a started row, whatever its state
runstage() { [ -f "$H/.vid/metrics-events" ] && stage_order "$H/.vid/metrics-events" | awk -F'\t' '$3 == "stage" && $5 == "start" { l = $4 } END { print l }'; }
tplanner() {
  tickets_mode || return 0; case ${VID_CALLER:-} in mode|mode-auto) return 0 ;; esac
  case $(runstage) in run) ;; replan) [ "$PREV" != none ] || return 0 ;; *) return 0 ;; esac
  _pl=$(cd "$(dirname "$0")" && pwd)/planner.sh; _cl=''
  [ "$WHAT" != other ] || _cl=$(printf '%s\n' "$WHY" | sed -n 's/.*unverified-rows=\([0-9][0-9]*\).*/\1/p' | head -n 1)
  _rc=0; ( cd "$H" && sh "$_pl" check --ceiling "$_cl" ) > "$TMPD/pk" 2> "$TMPD/pk.err" || _rc=$?
  [ "$_rc" != 0 ] || return 0
  # P9-3: a check that could not read the plan (an end that is no flag's, or a flag's with no line) refuses the change
  if [ "$_rc" != 1 ] || [ ! -s "$TMPD/pk" ]; then echo "ViD plan: refused — planner.sh check could not read the plan ($(tail -n 1 "$TMPD/pk.err")); the plan keeps its recorded hash." >&2; return 1; fi
  _pb=$H/.vid/plans/$PREV.plan; [ "$PREV" != none ] && [ -f "$_pb" ] || { _pb=$TMPD/none.plan; : > "$_pb"; }   # no recorded plan: an empty block's flags
  ( cd "$H" && sh "$_pl" check --block "$_pb" --ceiling "$_cl" ) > "$TMPD/pk0" 2> /dev/null || :
  # GM M4: in GitHub manual a size flag is a warning (rule A holds no ticket back), as in planner.sh ratify
  ( . "$LIBF" && flagsadded "$TMPD/pk0" "$TMPD/pk" ) > "$TMPD/pkn"; ! pman "$H" || { grep -v '^size ' "$TMPD/pkn" > "$TMPD/pkm" || :; mv "$TMPD/pkm" "$TMPD/pkn"; }   # SC-10b: lib.sh's one comparison
  [ -s "$TMPD/pkn" ] || return 0
  echo "ViD plan: refused — planner.sh check: this change adds $(grep -c . "$TMPD/pkn") flag(s) the recorded plan ($PREV) did not have: $(awk '{ printf "%s%s", (NR > 1 ? " · " : ""), $0 }' "$TMPD/pkn"). Change the plan to clear them; the plan keeps its recorded hash." >&2
  sed 's/^/    /' "$TMPD/pkn" >&2; return 1
}
# change_body: the 0.9.6 checks of a plan change and, when they hold, the kept plan (run in a subshell; a refusal exits 1)
change_body() {
  LANECHK=1; load_plan || exit 1
  started
  # a row of a started step may not be left in no step, unless owed, held or later
  awk -F'\t' 'NR == FNR { if ($1 == "row") P[$2] = 1; next } !($1 in P) { print $1 "\t" $2 "\t" $3 }' "$TMPD/parsed" "$TMPD/charged" > "$TMPD/orph"
  # GM-2 T7: in GitHub manual a row left in no step stands on .vid/tw/to-place with the owner's words, in place of the evidence
  # check, which ticket mode never fills; any other such row is refused
  # GM-3 U4: and a row the spec at the applied commit no longer holds (retired: the apply moved the applied commit) leaves the
  # started step freely, since no spec holds it
  if [ -s "$TMPD/orph" ] && pman "$H"; then
    tinvids | sort -u > "$TMPD/tids"; [ ! -s "$TMPD/tids" ] || awk -F'\t' 'FILENAME == ARGV[1] { I[$1] = 1; next } ($1 in I)' "$TMPD/tids" "$TMPD/orph" > "$TMPD/orph2" && cp "$TMPD/orph2" "$TMPD/orph"
  fi
  if [ -s "$TMPD/orph" ] && pman "$H"; then
    BADO=$(awk -F'\t' 'FILENAME == ARGV[1] { if ($4 ~ /[^ \t]/) P[$1] = 1; next } !($1 in P) { printf "%s%s", (n++ ? " " : ""), $1 }' "$H/.vid/tw/to-place" "$TMPD/orph" 2>/dev/null || cut -f1 "$TMPD/orph" | paste -sd ' ' -)
    if [ -n "$BADO" ]; then   # SP-F72
      ( cd "$H" && sh "${LIBF%/lib.sh}/planner.sh" rows ) > "$TMPD/lrow" 2> "$TMPD/lrow.err" || { echo "ViD plan: refused — the plan's rows cannot be read (checks/planner.sh rows): $(head -n 1 "$TMPD/lrow.err")" >&2; exit 1; }
      BADO=$(awk -F'\t' -v B="$BADO" '$6 == "later" { L[$1] = 1 } END { n = split(B, b, " "); for (i = 1; i <= n; i++) if (!(b[i] in L)) printf "%s%s", (k++ ? " " : ""), b[i] }' "$TMPD/lrow"); fi
    if [ -n "$BADO" ]; then echo "ViD plan: refused — this change leaves rows of started steps in no step: $BADO. In GitHub manual each such row stands on .vid/tw/to-place with the owner's words, or its requirements are in a later phase." >&2; exit 1; fi
  elif [ -s "$TMPD/orph" ]; then
    cp "$TMPD/orph" "$TMPD/map.o"
    awk -F'\t' '{ print $1 "\t-\t" }' "$TMPD/orph" > "$TMPD/map"
    states HEAD || exit 1
    BADO=$(awk -F'\t' '$2 != "owed" && $2 != "deploy-owed" && $2 != "held" && $2 != "later" { printf "%s%s", (n++ ? " " : ""), $1 }' "$TMPD/states")
    if [ -n "$BADO" ]; then echo "ViD plan: refused — this change leaves rows of started steps in no step: $BADO. Their charge follows the row: keep them in a step (they stay counted), or show them owed, held or later." >&2; exit 1; fi
  fi
  # rows added to a started step are admitted like a new step — v0.9.7.0.11 (3.8, R8): only the rows it gains against the
  # same step of the last recorded plan ($PREV); with none recorded, against the charge (its start plans), as before
  _pv=''; [ "${PREV:-none}" != none ] && [ -f "$H/.vid/plans/$PREV.plan" ] && { pplan "$PREV"; _pv="$TMPD/p.$PREV"; }
  # v0.9.7.2 (3.3, R4): the plan's protected: line only grows, under either strategy
  if [ -n "$_pv" ]; then
    # GM-3 U4: in GitHub manual a retired row (one the spec at the applied commit no longer holds) leaves the protected: line with it
    # FIX-BATCH-T1 (B-11): in every mode, a row the inventory read no longer holds, once the read finds the machine block
    _m=''; : > "$TMPD/tids"; if invread; then { if pman "$H"; then tinvids; else invids; fi; } | sort -u > "$TMPD/tids"; _m=1; fi; [ -s "$TMPD/tids" ] || echo '-' > "$TMPD/tids"
    _rm=$(awk -F'\t' -v M="$_m" 'FILENAME == ARGV[1] { I[$1] = 1; next } FILENAME == ARGV[2] { if ($1 == "prot") N[$2] = 1; next } $1 == "prot" && !($2 in N) && !(M && !($2 in I)) { printf "%s%s", (n++ ? " " : ""), $2 }' "$TMPD/tids" "$TMPD/parsed" "$_pv")
    [ -z "$_rm" ] || { echo "ViD plan: refused — the plan's protected: line only grows; this change removes $_rm." >&2; exit 1; }
  fi
  # v0.9.7.2 (3.2–3.4; R3–R5): under breadth first — the placement checks, the rows newly in hardening (PREV; none at create), the safeguard
  if [ "$(strat)" = breadth-first ]; then
    breadth_checks || exit 1
    if [ -n "$_pv" ]; then
      awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "step") K[$2] = $7; else if ($1 == "row") S[$2] = $3; next }
        $1 == "step" { HK[$2] = ($7 == "hardening"); next } $1 == "row" && HK[$3] && (!($2 in S) || K[S[$2]] != "hardening") { print $2 "\t" $3 "\t" (($2 in S) ? S[$2] : "-") }' "$_pv" "$TMPD/parsed" > "$TMPD/newh"
      if [ -s "$TMPD/newh" ] && [ "$WHAT" != edge ]; then
        echo "ViD plan: refused — this $WHAT change places rows in a hardening step: $(cut -f1 "$TMPD/newh" | paste -sd ' ' -). A move into hardening is its own recorded change: sh checks/plan.sh change edge \"<why>\" …" >&2; exit 1
      fi
      # v0.26.10.26.3 (R5, VE-12): in ticket mode a row whose newest decision fails or holds it on a weak test is never deferred
      if [ -s "$TMPD/newh" ] && tickets_mode; then tdec; _wk=$(awk -F'\t' 'FILENAME == ARGV[1] { if ($3 == "weak") W[$2] = 1; next } ($1 in W) { print $1 }' "$TMPD/dec" "$TMPD/newh" | sort -u | paste -sd ' ' -)
        [ -z "$_wk" ] || { echo "ViD plan: refused — a row failing or held on a weak test is never moved to hardening: $_wk. A test-class breach never waits: its test is fixed where it stands." >&2; exit 1; }; fi
      if [ -s "$TMPD/newh" ]; then dep_safeguard || exit 1; fi
    fi
  fi
  # 0.26.10.29.2 (R1): in ticket mode the change's own raise (`other` naming unverified-rows=<n>) is the ceiling its
  # rows added to started steps are judged by, as planner.sh check reads it in tplanner
  if tickets_mode && [ "$WHAT" = other ]; then BUDOV=$(printf '%s\n' "$WHY" | sed -n 's/.*unverified-rows=\([0-9][0-9]*\).*/\1/p' | head -n 1); fi
  # GM-2 T7: in GitHub manual rows added to a started step skip rules A and B, as start's admission does (T2)
  pman "$H" || for st in $(cat "$TMPD/started"); do
    hasstep "$st" || continue
    if [ -n "$_pv" ]; then awk -F'\t' -v s="$st" 'FILENAME == ARGV[1] { if ($1 == "row" && $3 == s) C[$2] = 1; next } $1 == "row" && $3 == s && !($2 in C) { print $2 }' "$_pv" "$TMPD/parsed" > "$TMPD/added"
    else awk -F'\t' -v s="$st" 'FILENAME == ARGV[1] { C[$1] = 1; next } $1 == "row" && $3 == s && !($2 in C) { print $2 }' "$TMPD/charged" "$TMPD/parsed" > "$TMPD/added"; fi
    [ -s "$TMPD/added" ] || continue
    if ! rules "$st" HEAD "$TMPD/added" no; then echo "ViD plan: refused — rows added to the started step $st are admitted like a new step; the plan keeps its recorded hash." >&2; exit 1; fi
  done
  # the notes of NOTES.md, when there is one: each has its end, and the end is there (inventory.sh notes), before the plan is recorded
  if [ -f "$H/NOTES.md" ]; then _in=$(cd "$(dirname "$0")" && pwd)/inventory.sh
    ( cd "$H" && sh "$_in" notes ) > "$TMPD/nt" 2>&1 || { echo "ViD plan: refused — NOTES.md: $(grep -c '^GAP ' "$TMPD/nt") note(s) with no end, or one that is not there (sh checks/inventory.sh notes): $(grep '^GAP ' "$TMPD/nt" | head -n 3 | sed 's/^GAP  *//' | paste -sd ';' - | sed 's/;/; /g'). Repair them; the plan keeps its recorded hash." >&2; exit 1; }; fi
  # the testing strategy, part K: what is to be shown by a later step, or by a deploy-owed row, is never lost by a plan change: its parts by
  # the new inventory's numbers (lt_follow), a retired row's items gone with it; an item whose row moved into the step that was to show it, or
  # past it, ends, the part the row's own again; refused while a step, or a deploy-owed row, an item names is gone, or that step no longer
  # builds on the row's. Put on file once nothing refuses
  _lk=''; if tickets_mode && [ -s "$H/.vid/plan/later" ] && invread; then _lk=1; tinvids > "$TMPD/ltids"; lt_follow; : > "$TMPD/ltr"
    awk -F'\t' -v SF="$TMPD/lts" -v RF="$TMPD/ltr" 'function on(a, b,   q, n, i, j, m, w, D) { q[1] = a; n = 1; for (i = 1; i <= n; i++) { m = split(B[q[i]], w, " "); for (j = 1; j <= m; j++) { if (w[j] == b) return 1; if (!(w[j] in D)) { D[w[j]] = 1; q[++n] = w[j] } } } return 0 }
      FILENAME == ARGV[1] { if ($1 == "step") { S[$2] = 1; B[$2] = $5 } else if ($1 == "row") W[$2] = $3; next } FILENAME == ARGV[2] { I[$0] = 1; next } !($1 in I) { next } { k = $1 " " $2 }
      $4 == "open" && !($3 in S) { G = G "; " k ", to be shown by " $3; next } $4 == "carried" && !($3 in I) { C = C "; " k ", to be shown by " $3; next }
      $4 == "open" && ($1 in W) { l = W[$1]; if (l == $3 || on(l, $3)) { print k " is the row\047s own again: " $1 " stands in " l ", " (l == $3 ? "the step that was" : "past " $3 ", which was") " to show it" >> SF; next } if (!on($3, l)) { M = M "; " k ", to be shown by " $3 ", does not build on " l; next } } { print }
      END { if (G != "") print "removes a step that is to show a part of a row: " substr(G, 3) > RF; if (C != "") print "retires a deploy-owed row that is to show a part of a row: " substr(C, 3) > RF
        if (M != "") { gsub(/, does not build/, ", which does not build", M); print "moves a row to where the step that is to show a part of it does not build on its step: " substr(M, 3) > RF } }' "$TMPD/parsed" "$TMPD/ltids" "$TMPD/ltn" > "$TMPD/ltk" && mv "$TMPD/ltk" "$TMPD/ltn" || exit 1
    [ ! -s "$TMPD/ltr" ] || { echo "ViD plan: refused — this change $(paste -sd '~' "$TMPD/ltr" | sed 's/~/; and it /g'). Give each another place first (sh checks/plan.sh later <row>:<parts> <a step, or a deploy-owed row> \"<why>\", with --block <the new plan> for a step of it alone)." >&2; exit 1; }; fi
  tplanner || exit 1
  [ -z "$_lk" ] || lt_took || exit 1
  mkdir -p "$H/.vid/plans"
  [ -f "$H/.vid/plans/$PLANHASH.plan" ] || cp "$TMPD/block" "$H/.vid/plans/$PLANHASH.plan"
  if [ "$WHAT" = other ]; then
    NB=$(printf '%s\n' "$WHY" | sed -n 's/.*unverified-rows=\([0-9][0-9]*\).*/\1/p' | head -n 1)
    if [ -n "$NB" ]; then { [ -f "$H/.vid/budget" ] && grep -v '^unverified-rows=' "$H/.vid/budget"; printf 'unverified-rows=%s\n' "$NB"; } > "$H/.vid/budget.tmp"; mv "$H/.vid/budget.tmp" "$H/.vid/budget"; fi
  fi
}
# guard: rule 4e's check (v0.26.10.24 R3): reads the judged paths; exit 1, named on stderr, when the commit is refused
product_paths() { # $1=the placement map: the product paths of stdin
  while IFS= read -r _gf; do
    case "$_gf" in ''|*.md|checks/*|tests/*|design/*) continue ;; esac
    for _gx in $1; do case "$_gf" in "$_gx"*) printf '%s\n' "$_gf"; break ;; esac; done
  done
}
guard() {
  _gt=$(top); _gm=$(sed -n '/^```vid-placement/,/^```$/p' "$_gt/CLAUDE.md" 2>/dev/null | sed '1d;$d' | sed 's/[[:space:]]*$//' | grep -v '^$')
  _gp=$(product_paths "$_gm")
  [ -n "$_gp" ] || return 0
  H=$(home_of 2>/dev/null); _grc=$?
  if [ "$_grc" -eq 0 ]; then [ "$(cd "$H" && pwd -P)" = "$(cd "$_gt" && pwd -P)" ] || return 0; else H=$_gt; fi
  tickets_mode && return 0
  _ge=$H/.vid/metrics-events; [ -f "$_ge" ] || return 0
  _g1=$(printf '%s\n' "$_gp" | head -n 1); _gn=$(( $(printf '%s\n' "$_gp" | grep -c .) - 1 ))
  # IR I5: an incorporation is held as an add is, by its own stage name; the refusal names the open one
  # SPEC-ON-CODEX R12: by the name lib/tool.sh gives; an event with no name and a commit with none are one conversation, and a commit
  # in the person's own terminal, which has none, is free of an add begun under a name
  _t=$(dirname "$0")/lib/tool.sh; [ ! -f "$_t" ] || . "$_t"   # which tool this is, and in Codex the conversation's name (SPEC-ON-CODEX R1)
  if _gv=$(stage_order "$_ge" | awk -F'\t' -v s="${CLAUDE_CODE_SESSION_ID:-}" '$3 == "stage" && $6 == s { if ($4 ~ /^(add|incorporate)$/ && $5 == "start") { o = 1; v = $4 } else if (($4 ~ /^(add|incorporate)$/ && $5 == "end") || ($5 == "start" && $4 ~ /^(init|develop|fix|deploy)$/)) o = 0 } END { if (o) print v; exit !o }'); then
    if [ "$_gv" = incorporate ]; then
      echo "ViD pre-commit: rejected — product code staged during /vid incorporate: $_g1 (and $_gn more): an incorporation writes the spec and its tests; develop builds it as a plan step once the incorporation hands over (vid-incorporate)." >&2; return 1
    fi
    echo "ViD pre-commit: rejected — product code staged during /vid add: $_g1 (and $_gn more): an add writes the spec and its tests; develop builds it as a plan step once the add hands over (vid-add §3)." >&2; return 1
  fi
  if [ -f "$H/.vid/RUN-STATE.md" ] && gate_at "$H" > /dev/null 2>&1 && stage_order "$_ge" | awk -F'\t' '$3 == "stage" { if ($4 == "develop" && $5 == "start") { d = 1; g = 0 } next } { g = 1 } END { exit !(d && !g) }'; then
    echo "ViD pre-commit: rejected — product code staged in a develop run with no step started since its stage start: $_g1 (and $_gn more): run sh checks/plan.sh start <id> for the step you build (a started one included), or hand the work to a builder." >&2; return 1
  fi
  return 0
}
# GM-4 K9 (J2): warnings_ <step>…, read only: GM M12's publish warnings for each step named, in its order, next.sh's line form
# and next.sh's predicates (moved here, not changed). Read at the top of ViD's repository, in a subshell holding lib.sh's helpers
# (manual, epoch, lread); it writes nothing. A technical design's `design` line, each mark not settled with a test in the step, comes last. A step the plan lacks, or a read that fails, refuses (exit 1), no line printed
warnings_() { (
  HERE=$(cd "$(dirname "$0")" && pwd); . "$LIBF"; cd "$(top)" || exit 1; dstart; tmpd; WD=$TMPD/warn; rm -rf "$WD"; mkdir -p "$WD"
  lread "$WD/rows" planner rows --newest || exit 1; lread "$WD/steps" planner steps || exit 1
  for _ws; do awk -F'\t' -v s="$_ws" '$1 == s { f = 1 } END { exit !f }' "$WD/steps" || { echo "ViD plan: refused — no step $_ws in the plan (sh checks/planner.sh steps)" >&2; exit 1; }; done
  RDF=.vid/round/read; LOGF=.vid/tw/log
  # the published tickets: each the log publishes and does not withdraw, its newest line's step (next.sh's pubs_)
  { cat "$LOGF" 2> /dev/null || true; } | awk 'function kv(k,   i) { for (i = 3; i <= NF; i++) if (index($i, k "=") == 1) return substr($i, length(k) + 2); return "" }
    $1 == "withdrawn" { W[$2] = 1 } ($1 == "published" || $1 == "amended") && $2 ~ /^[0-9]+$/ { if (!($2 in S)) O[++n] = $2; S[$2] = kv("step") }
    END { for (i = 1; i <= n; i++) if (!(O[i] in W)) print O[i] "\t" (S[O[i]] == "" ? "-" : S[O[i]]) }' | notask > "$WD/pub"
  {
    awk -F'\t' -v OFS='\t' '!/^#/ { print "R", $1, $2, $5, $6 }' "$WD/rows"
    { awk -F'\t' '{ print $1 "\t" $2 }' .vid/decide/state 2> /dev/null || true; sed -n -e 's/^row \([^ ]*\) \([^ |]*\).*/\1	\2/p' -e 's/^closed \([^ |]*\).*/closed	\1/p' .vid/tw/handed 2> /dev/null || true; } | sed 's/^/S	/'
    awk -F'\t' '{ print "PST\t" $1 "\t" $3 "\t" $5 "\t" $7 }' "$WD/steps"; sed 's/^/PUB	/' "$WD/pub"
    # GM-3 S2: in GitHub manual a published ticket of kind step or skeleton is of the stage its recorded writing's header names
    if manual; then hstages "$WD/pub"; echo MAN; fi
    printf 'LIM\t%s\nNOW\t%s\n' "$(sed -n 's/^open-tickets:[[:space:]]*\([0-9][0-9]*\)[[:space:]]*$/\1/p' .vid/tw/settings 2> /dev/null | head -n 1)" "$(date -u +%s)"
    if [ -f "$RDF" ]; then awk -F'\t' -v OFS='\t' '$1 == "unread" { print "U", $2, $3 } $1 == "issue" { print "ISS", $2, $3, $4 } $1 == "sub" { print "SUB", $2 }' "$RDF"
      awk -F'\t' '$1 == "ticket" { print $2 "\t" $3 "\t" $4 "\t" $5 }' "$RDF" | notask | epochs | awk -F'\t' '{ print "TK\t" $1 "\t" $2 "\t" $3 "\t" $5 }'; fi
    for _ws; do printf 'WANT\t%s\n' "$_ws"; done
    # EC-4.3 (ECOSYSTEM): in GitHub manual, each step's unmet outside: lines (ecosystem.sh status), asked only when STAGES.md holds one
    if manual && grep -qE '^[[:space:]]*outside:' STAGES.md 2> /dev/null; then for _ws; do sh "$HERE/ecosystem.sh" status "$_ws" > "$WD/eco" || exit 1
      [ ! -s "$WD/eco" ] || printf 'OUT\t%s\t%s\n' "$_ws" "$(sed -n 's/^unmet //p' "$WD/eco" | paste -sd ';' - | sed 's/;/; /g')"; done; fi
    # the marks not settled with a test in the step, `DSG <step> <words> <risk>` (a technical design; in GitHub manual they hold nothing)
    H=$(pwd -P); RF=$H/.vid/plan/ready; _dm=''; if [ -f "$RF" ]; then while IFS=' ' read -r _d1 _d2 _d3 _d4 _d5; do case "$_d1 $_d4" in 'finding design') _dm=1; break ;; esac; done < "$RF"; fi   # no program started where there is none
    if [ -n "$_dm" ]; then rd_dsn
      awk -F'\t' '$4 == "open" && $10 == "question" { print $1 " " $2 " " $11 }' "$TMPD/dsn" | while IFS=' ' read -r _d1 _d2 _d3; do rd_dwhat "$_d1" "$_d2" question "$_d3"; case $DW in answer*) echo "$_d1 $_d2" ;; esac; done > "$WD/dan"
      awk -F'\t' -v OFS='\t' -v AN="$WD/dan" 'BEGIN { while ((getline l < AN) > 0) A[l] = 1 } FILENAME == ARGV[1] { n = split($4, a, /[ ,]+/); for (i = 1; i <= n; i++) RWS[a[i]] = $1; next }
        $4 ~ /^(open|waiting )/ { C = "/vid:vid-tech-design " $1; q = $7; sub(/ \([^()]*\)$/, "", q); w = substr($4, 9)
          if ($4 == "open") w = (($1 " " $2) in A) ? "your answer to its design is not taken in yet: " C : ($6 == "owner" ? "you asked for a technical design of this" : "no text says how " q " is kept") ": " C " has ViD work it out, /vid:vid-incorporate takes in the team" "\047" "s own design"
          else if (w ~ /^own:/) w = "its design waits for your answer, " w; else if (sub(/^task:/, "", w)) w = "its design waits for the result of task " w; else { sub(/^door:/, "", w); w = "its design waits in draft " w " to land" }
          split("", D); n = split($3, a, " "); for (i = 1; i <= n; i++) if ((a[i] in RWS) && !D[RWS[a[i]]]++) print "DSG", RWS[a[i]], w, $9 " built twice" }' "$WD/steps" "$TMPD/dsn"; fi
  } > "$WD/f"
  awk -F'\t' -v OFS='\t' "$AHM"'
    function num(s) { return s ~ /^[0-9]+$/ }
    function add(a, x) { return a == "" ? x : a "," x }
    # acc: accepted, for the stage-ahead warning: accepted, accepted by ruling, owed or paid (held is not accepted)
    function acc(x) { return x ~ /^(accepted|accepted-by-ruling|owed|paid)$/ }
    $1 == "R" { if (!($2 in RK)) RO[++nr] = $2; RK[$2] = $3; RG[$2] = $4; RC[$2] = $5; next }
    $1 == "MAN" { MAN = 1; next } $1 == "S" && $2 == "closed" { CLO[$3] = 1; next }
    $1 == "S" { ST[$2] = $3; next }
    $1 == "PST" { PSTG[$2] = $3; PSB[$2] = $4; PSM[$2] = $5; PSO[++np] = $2; next } $1 == "HS" { HS[$2] = $3; next }
    $1 == "PUB" { TO[++nt] = $2; TS[$2] = $3; PUBS[$3] = 1; next }
    $1 == "LIM" { LIM = $2; next } $1 == "NOW" { NOW = $2; next }
    $1 == "U" { UN[$2, $3] = 1; UP[$2] = 1; next }
    $1 == "ISS" { IH[$2] = $4; ISO[$2] = 1; next } $1 == "SUB" { HASSUB[$2] = 1; next }
    $1 == "TK" { TKS[$2] = $3; TKA[$2] = $4; TKE[$2] = $5; HTK = 1; if ($3 == "OPEN") OPEN++; next }
    $1 == "WANT" { WO[++nw] = $2; next } $1 == "OUT" { OUT[$2] = $3; next }
    $1 == "DSG" { DG[$2, ++dg[$2]] = $3 OFS $4; next }
    END {
      # the tests: rows of kind row, class planned, moved or owed, not a known limit by its handed state
      for (i = 1; i <= nr; i++) { r = RO[i]; if (RK[r] == "row" && RC[r] ~ /^(planned|moved|owed)$/ && ST[r] != "known-limit") TEST[r] = 1 }
      # GM-4 K9: GitHub auto'"'"'s read (no --bodies) holds no ticket lines: a published ticket is open while the read holds its open issue
      if (!HTK) for (i = 1; i <= nt; i++) { n = TO[i]; if (n in ISO) { TKS[n] = "OPEN"; OPEN++ } }
      # each ticket: its stage (GM-3 S2: its header, in GitHub manual; else its step'"'"'s), taken or not; a stage is active while it has an open one
      for (i = 1; i <= nt; i++) { n = TO[i]; TST[n] = ((n in HS) ? HS[n] : PSTG[TS[n]])
        h = ""; if (index("\001" IH[n] "\001", "\001vid: claimed")) h = add(h, "c"); if (TKA[n] != "" && TKA[n] != "-") h = add(h, "a"); if (n in HASSUB) h = add(h, "s")
        TK_[n] = h; if (TKS[n] == "OPEN" && num(TST[n])) ACT[TST[n]] = 1 }
      lo = ""; for (s in ACT) if (lo == "" || s + 0 < lo + 0) lo = s
      # the tickets not taken 7 days after their creation: open, no vid: claimed comment, assignee or sub-issue, all read
      st = ""; nst = 0; for (i = 1; i <= nt; i++) { n = TO[i]; if (TKS[n] != "OPEN" || TK_[n] != "" || TKE[n] + 0 == 0 || (("ticket", n) in UN) || (("sub", n) in UN) || ("round" in UP)) continue
        if (NOW - TKE[n] > 7 * 86400) { st = add(st, "#" n); nst++ } }
      for (i = 1; i <= nw; i++) { s = WO[i]
        if (LIM != "" && OPEN + 1 > LIM + 0) print "warning", "publish", s, "limit", (OPEN + 0) " open tickets, " (OPEN + 1) " with this one, over open-tickets: " LIM, "work spread, the plan fixed early"
        g = PSTG[s]
        if (lo != "" && g != "" && g + 0 > lo + 0) { c = 0; for (r in TEST) if (RG[r] == lo && !acc(ST[r])) c++; print "warning", "publish", s, "stage-ahead", "stage " g ", ahead of stage " lo ", the lowest active stage, whose " c " tests are not yet accepted", "half-built work in a release, lost learning"
          # PD-22: in GitHub manual, the next stage'"'"'s step whose every prerequisite is closed: what it shares with the steps of the stage in work, published and not closed
          m = split(PSB[s], b, /[ ,]+/); w = 0; for (j = 1; j <= m; j++) if ((b[j] in PSTG) && !(b[j] in CLO)) w = 1
          if (MAN && !w && g + 0 == lo + 1) { h = ""; for (j = 1; j <= np; j++) { t = PSO[j]; if (PSTG[t] == lo && (t in PUBS) && !(t in CLO)) { x = both(PSM[s], PSM[t]); if (x != "") h = h (h == "" ? "" : ", ") x " with " t } }
            if (h != "") print "warning", "publish", s, "beside", "it can be built beside stage " lo ", and shares " h ", still in work", "that part done again if stage " lo " finds something there" } }
        if (nst) print "warning", "publish", s, "not-taken", nst " published tickets not taken 7 days after their creation: " st, "a stale ticket"
        if (s in OUT) print "warning", "publish", s, "outside", OUT[s], "work built before another system has what it needs"
        for (j = 1; j <= dg[s]; j++) print "warning", "publish", s, "design", DG[s, j] } }' "$WD/f"
) }
# GM-4 K1 (J3): admit_dry <step>, read only — whether the step may start, as `start` would judge it now (the gate, then the
# admission, DRY: no start, no refusal, nothing else recorded; git's index never refreshed), one line `admit <step> ok|held
# <why>`, tab-separated, the why the admission's own words on one line; then the step's publish warnings (warnings_). Exit 0 ok,
# 3 held, 1 when the warnings cannot be read
admit_dry() {
  tmpd; GIT_OPTIONAL_LOCKS=0; export GIT_OPTIONAL_LOCKS
  _ar=0; ( DRY=yes; need_gate 'admission'; admit_step "$1" HEAD ) > "$TMPD/ad.o" 2> "$TMPD/ad.e" || _ar=$?
  if [ "$_ar" = 0 ]; then _ak=ok; _aw=$(sed 's/^ViD plan: //' "$TMPD/ad.o" | grep -v '^[[:space:]]*$' | paste -sd ' ' -)
  else _ak=held; _aw=$(sed 's/^ViD plan: refused — //; s/^ViD plan: //; s/^[[:space:]]*//' "$TMPD/ad.e" | grep -v '^[[:space:]]*$' | paste -sd ' ' -); fi
  printf 'admit\t%s\t%s\t%s\n' "$1" "$_ak" "$(printf '%s' "${_aw:-no reason given}" | tr '\t' ' ')"
  warnings_ "$1" || { [ "$_ak" = ok ] || return 3; return 1; }
  [ "$_ak" = ok ] || return 3; return 0
}
# GM-2 T2: pman <home>, GitHub manual there: lib.sh's manual (GM-4 F10), its newest github-mode answer manual, or /vid mode's mark
pman() { lmode "$1" manual; }
need_gate() { # $1=what: inside the gate H is set; ambiguous, refused; outside, a note and exit 0
  G=$(sh "$0" gate 2>/dev/null); _grc=$?
  case "$G" in 'on '*) H=${G#on }; return 0 ;; esac
  [ "$_grc" -eq 3 ] && { echo "ViD plan: refused — ${G#off } — $1 cannot tell which run this checkout belongs to." >&2; exit 1; }
  # GM-4 F2 (I4), GM M16: in GitHub manual no script opens a stage of its own; the call's stage is the connect's
  # (sh checks/connect.sh start), so a call with the gate off is refused there, never passed by as a run that is not develop's
  _nh=$(home_of 2>/dev/null) && pman "$_nh" && { echo "ViD plan: refused — GitHub manual: ${G#off } — $1 needs the call's stage, which vid-connect's start opens (sh checks/connect.sh start)" >&2; exit 1; }
  echo "ViD plan: note — ${G#off } — $1 is off (a 0.9.5 run, or not develop)."; exit 0
}

# FP-P3 R7.2: readiness before a step's first ticket — the record .vid/plan/ready, at the top of ViD's repository (the home)
# rd_load: the newest recorded plan parsed ($TMPD/rp), the inventory's lines at the applied commit ($TMPD/ri, `<id> TAB <line>`),
# the ids a finding may name ($TMPD/rids), the architecture's modules ($TMPD/rmods), the started steps ($TMPD/rst)
rd_load() {
  tmpd; RF=$H/.vid/plan/ready; RAT=$(lmode "$H" applied 2>/dev/null); [ -n "$RAT" ] || RAT=HEAD
  RPH=$(events plan-change | tail -n 1 | awk "$AWKAT"' { print kv("hash") }')
  [ -n "$RPH" ] && [ -f "$H/.vid/plans/$RPH.plan" ] || { echo 'ViD plan: refused — no recorded plan (sh checks/plan.sh change create …)' >&2; return 1; }
  parse_block "$H/.vid/plans/$RPH.plan" '' > "$TMPD/rp" 2> /dev/null || { echo "ViD plan: refused — the recorded plan $RPH does not parse" >&2; return 1; }
  git -C "$H" show "$RAT:INVENTORY.md" 2> /dev/null | awk '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0; next } b' | awk -F'|' '{ k = $1; gsub(/^[ \t]+|[ \t]+$/, "", k)
    if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) { k = $2; gsub(/^[ \t]+|[ \t]+$/, "", k) } if (k ~ /^[A-Z]+-[0-9]+$/ && !(k in S)) { S[k] = 1; print k "\t" $0 } }' > "$TMPD/ri"
  { cut -f1 "$TMPD/ri"
    git -C "$H" show "$RAT:PRD.md" 2> /dev/null | awk '/^```vid-prd/ { b = 1; next } /^```/ { b = 0; next } b' | awk -F'|' '{ k = $1; sub(/[ \t]+AMENDED[ \t]*$/, "", k); gsub(/^[ \t]+|[ \t]+$/, "", k); if (k ~ /^[A-Z]+-[0-9]+$/) print k }'
    git -C "$H" show "$RAT:DECISIONS.md" 2> /dev/null | sed -n 's/^- \*\*\(D-[0-9][0-9]*\)\*\*.*/\1/p'; } | sort -u > "$TMPD/rids"
  git -C "$H" show "$RAT:ARCHITECTURE.md" > "$TMPD/rarch" 2> /dev/null || : > "$TMPD/rarch"
  ( . "${LIBF%/lib.sh}/labels.sh"; label_items /dev/null "$TMPD/rarch" ) > "$TMPD/rmods"
  awk '/^```vid-contract/ { b = 1; next } /^```/ { b = 0; next } b && sub(/^interface:[ \t]*/, "") { sub(/[ \t\r]+$/, ""); gsub(/[ \t]+/, " "); print }' "$TMPD/rarch" > "$TMPD/rctr"
  events step-start | awk "$AWKAT"' { print kv("step") }' | sort -u > "$TMPD/rst"
}
rd_nm() { awk '{ n = split($0, a, /[ ,\t]+/); for (i = 1; i <= n; i++) { x = a[i]; gsub(/`/, "", x); gsub(/\./, "/", x); sub(/\/+$/, "", x); if (x != "") print x } }'; }
rd_has() { awk -F'\t' -v s="$1" '$1 == "step" && $2 == s { f = 1 } END { exit !f }' "$TMPD/rp"; }
rd_rows() { awk -F'\t' -v s="$1" '$1 == "row" && $3 == s { print $2 }' "$TMPD/rp"; }
rd_mods() { awk -F'\t' -v s="$1" '$1 == "step" && $2 == s { print $4 }' "$TMPD/rp" | rd_nm; }
# rd_line <step>: the hash of its line in the recorded plan, its rows and lane aside (its name, modules, builds-on and kind)
rd_line() { awk -F'\t' -v s="$1" '$1 == "step" && $2 == s { print $3 "\t" $4 "\t" $5 "\t" $7 }' "$TMPD/rp" | h256; }
rd_rhash() { awk -F'\t' -v r="$1" '$1 == r { print substr($0, length(r) + 2); exit }' "$TMPD/ri" | git hash-object --stdin | cut -c1-12; }
# rd_spec <step>: R7.1's fingerprint, the writer's own (writer.sh inputs <step> --hash). Call-cost part 5: every step's at once, lib.sh's
# model inputs (kept by what the writer reads), read once a process and home into $TMPD when there is one (nothing this script writes
# between two readings is read by the writer's inputs: ready records its events and .vid/tw/ready alone)
rd_spec() { if [ ! -f "$LIBF" ]; then ( cd "$H" && sh "${LIBF%/lib.sh}/writer.sh" inputs "$1" --hash ) 2> /dev/null | tail -n 1 | cut -c1-12
  elif [ -n "$TMPD" ] && [ -d "$TMPD" ]; then _rsf=$TMPD/rspec.$(printf '%s' "$H" | cksum | cut -d' ' -f1)
    [ -f "$_rsf" ] || ( cd "$H" && HERE=${LIBF%/lib.sh} && . "$LIBF" && model inputs ) > "$_rsf" 2> /dev/null || :
    awk -F'\t' -v s="$1" '$1 == s { print $2; exit }' "$_rsf"
  else ( cd "$H" && HERE=${LIBF%/lib.sh} && . "$LIBF" && model inputs "$1" ) 2> /dev/null | tail -n 1 | cut -c1-12; fi; }
rd_now() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
# rd_state <step>: what the step lacks, one line each, or `ready <step>`
rd_state() {
  rd_rows "$1" | awk '!s[$0]++' > "$TMPD/srows"   # in the plan's order
  RL=$(awk -v s="$1" '$1 == "read" && $2 == s { l = $0 } END { print l }' "$RF" 2> /dev/null)
  : > "$TMPD/miss"
  if [ -z "$RL" ]; then printf 'unread %s\n' "$(paste -sd ' ' "$TMPD/srows")" >> "$TMPD/miss"
  else
    printf '%s\n' "$RL" | tr ' ' '\n' | grep -E '^[A-Z]+-[0-9]+=' | tr ',' '\n' | tr '=' '\t' > "$TMPD/rh"
    for _r in $(cat "$TMPD/srows"); do [ "$(awk -F'\t' -v r="$_r" '$1 == r { print $2; exit }' "$TMPD/rh")" = "$(rd_rhash "$_r")" ] || echo "$_r"; done > "$TMPD/un"
    [ ! -s "$TMPD/un" ] || printf 'unread %s\n' "$(paste -sd ' ' "$TMPD/un")" >> "$TMPD/miss"
    [ "$(evkv "$RL" line)" = "$(rd_line "$1")" ] || echo 'unread step-line' >> "$TMPD/miss"
    _sp=$(evkv "$RL" spec); { [ -n "$_sp" ] && [ "$_sp" = "$(rd_spec "$1")" ]; } || echo 'unread spec' >> "$TMPD/miss"
    rd_txnew "$1" > "$TMPD/txo"; if [ -s "$TMPD/txo" ]; then cut -f1 "$TMPD/txo" | rd_txh "$1" | awk -F'\t' -v O="$TMPD/txo" 'BEGIN { while ((getline l < O) > 0) { split(l, x, "\t"); H[x[1]] = x[2] } } H[$1] != $2 { o = o (o == "" ? "" : ", ") $1 } END { if (o != "") print "unread text " o }' >> "$TMPD/miss"; fi
  fi
  # each finding still counted (a row of the step among its ids, or none at all), by its newest settlement; a door's draft as rd_door reads it
  Q=$H/.vid/decide/queue
  awk -v s="$1" '$1 == "settled" && $2 == s && $4 == "door" { print $5 }' "$RF" 2> /dev/null | sort -u | while read -r _d; do printf '%s\t%s\n' "$_d" "$(rd_door "$_d")"; done > "$TMPD/rdoor"
  awk -v s="$1" -v DM="$TMPD/dmk" -v RS0="$TMPD/srows" -v OWN="$Q/own" -v ANS="$Q/answers" -v DRS="$TMPD/rdoor" '
    BEGIN { while ((getline l < RS0) > 0) R[l] = 1; while ((getline l < OWN) > 0) { split(l, x, "\t"); if (x[1] != "") O[x[1]] = 1 }
      while ((getline l < ANS) > 0) { split(l, x, "\t"); A[x[2]] = 1 } while ((getline l < DRS) > 0) { split(l, x, "\t"); DS[x[1]] = x[2] } }
    $1 == "finding" && $4 == "design" { if (!dm++) print > DM; next }   # a mark, of any step: its hold is below, by where its tests stand
    $1 == "finding" && $2 == s { k = $3; h = $0; sub(/[ \t]*\|.*$/, "", h); n = split(h, w, " "); ids = ""; inv = 0; in_ = 0
      for (i = 5; i <= n; i++) { ids = ids " " w[i]; if (w[i] ~ /^[A-Z]+-[0-9]+$/ && w[i] !~ /^(D|A)-/) { inv = 1; if (w[i] in R) in_ = 1 } }
      if (!(k in K)) { K[k] = 1; KO[++nk] = k } KIND[k] = $4; IDS[k] = ids; CNT[k] = (!inv || in_); next }
    $1 == "settled" && $2 == s { k = $3; if ($4 == "question") Qn[k] = $5; L[k] = $4; LR[k] = $5 }
    END { for (j = 1; j <= nk; j++) { k = KO[j]; if (!CNT[k]) continue
        # a door: waiting on its draft, or settled once it landed (or with no draft at all, as before); declined, open again
        if (L[k] == "door") { d = DS[LR[k]]; if (d ~ /^waiting /) { print "waiting " k " door:" substr(d, 9); continue } if (d != "open") continue }
        else if (L[k] != "" && L[k] != "question") continue
        if (k in Qn) { if (!(Qn[k] in A)) { print "waiting " k " " Qn[k]; continue } }
        print "open " k " " KIND[k] IDS[k] } }' "$RF" 2> /dev/null >> "$TMPD/miss"
  if [ -f "$TMPD/dmk" ]; then rd_dsn; awk -F'\t' 'FILENAME == ARGV[1] { R[$1] = 1; next } $4 ~ /^(open|waiting )/ { n = split($3, a, " "); for (i = 1; i <= n; i++) if (a[i] in R) { i = $1 ":" $2; print ($4 == "open" ? "open " i " design " $3 : "waiting " i substr($4, 8)); next } }' "$TMPD/srows" "$TMPD/dsn" >> "$TMPD/miss"; fi
  if [ -s "$TMPD/miss" ]; then cat "$TMPD/miss"; return 3; fi
  echo "ready $1"; return 0
}
# rd_read <step> <file>: the agent's lines checked, then recorded; a refusal names each line and word, and records nothing
rd_read() {
  S=$1; [ -f "$2" ] || { echo "ViD plan: refused — no file $2 (the readiness agent's lines, saved unchanged)" >&2; return 1; }
  rd_rows "$S" | awk '!s[$0]++' > "$TMPD/srows"; rd_mods "$S" | sort -u > "$TMPD/smods"
  tr -d '\r' < "$2" | awk -F'|' -v SR="$TMPD/srows" -v ID="$TMPD/rids" -v MO="$TMPD/rmods" -v CT="$TMPD/rctr" -v RI="$TMPD/ri" -v s="$S" -v OUT="$TMPD/rf" -v MX="$TMPD/rmx" -v AP="$TMPD/rap" '
    function tr(x) { gsub(/^[ \t]+|[ \t]+$/, "", x); return x }
    function bad(m, w) { print "line " NR ": " m " — " w; B = 1 }
    function nm(x) { gsub(/`/, "", x); gsub(/\./, "/", x); sub(/\/+$/, "", x); return x }
    function rest(from,   i, o) { o = ""; for (i = from; i <= NF; i++) o = o (i > from ? "|" : "") $i; return tr(o) }
    BEGIN { while ((getline l < SR) > 0) R[l] = 1; while ((getline l < ID) > 0) I[l] = 1; while ((getline l < MO) > 0) M[l] = 1
      while ((getline l < CT) > 0) C[l] = 1; I["ARCHITECTURE"] = 1   # a line of ARCHITECTURE.md, which has no id
      while ((getline l < RI) > 0) { m = split(l, a, "|"); k = a[1]; sub(/\t.*/, "", k); for (i = 2; i <= m; i++) { x = tr(a[i]); if (index(x, "cases:") == 1) while (match(x, /\[[0-9]+\]/)) { CS[k " " substr(x, RSTART, RLENGTH)] = 1; x = substr(x, RSTART + RLENGTH) } } } }
    /^[ \t]*$/ { next }
    { h = tr($1); n = split(h, w, /[ \t]+/); kd = w[1]
      if (kd == "modules") { if (n > 1) { bad("a modules line is `modules | <module> …`", w[2]); next }
        if (nmod++) { bad("a second modules line: the read names the modules once", "modules"); next }
        if (NF != 2 || tr($2) == "") { bad("a modules line names the modules the rows need", "modules"); next }
        m = split(tr($2), a, /[ ,\t]+/); for (i = 1; i <= m; i++) { x = nm(a[i]); if (x == "") continue; if (!(x in M)) bad("no module of the architecture'"'"'s table", a[i]); else MODS[x] = 1 }
        next }
      if (kd == "case") { if (n != 3 || w[3] !~ /^\[[0-9]+\]$/ || NF < 3 || tr($2) == "" || rest(3) == "") { bad("a case line is `case <row> [<n>] | <the value, list or record it names> | <where it was looked for>`", h); next }
        if (!(w[2] in I)) { bad("no row of the inventory, requirement, answer or decision", w[2]); next }
        if (!(w[2] in R)) { bad("names no row of step " s, h); next }
        if (!((w[2] " " w[3]) in CS)) { bad("no case " w[3] " of " w[2], h); next }
        F[++nf] = "case " w[2] " " w[3] " | " rest(2); next }
      if (kd == "applies") { if (n != 2 || NF < 3 || tr($2) == "" || rest(3) == "") { bad("an applies line is `applies <row> | <id of the text> | <what it says that the row'"'"'s reader must know>`", h); next }
        if (!(w[2] in R)) { bad("names no row of step " s, h); next }
        x = tr($2); gsub(/[ \t]+/, " ", x); if (x == w[2]) { bad("another text than the row itself", h); next }
        if (!(x in I) && !(x in C)) { bad("no row of the inventory, requirement, answer, decision or contract", x); next }
        A[++na] = w[2] " " x " | " rest(3); next }
      if (kd != "number" && kd != "contradiction" && kd != "world") { bad("an unknown kind (number, contradiction, world, case, applies, modules)", kd == "" ? $0 : kd); next }
      ok = 1; ins = 0; for (i = 2; i <= n; i++) { if (!(w[i] in I)) { bad("no row of the inventory, requirement, answer or decision", w[i]); ok = 0 } if (w[i] in R) ins = 1 }
      if (!ok) next
      if (kd == "contradiction") { if (n < 4) { bad("a contradiction names two texts, then the step'"'"'s rows that rest on them", h); next } }
      else if (n != 2) { bad("a " kd " line names one row", h); next }
      if (!ins) { bad("names no row of step " s, h); next }
      if (kd == "world") { if (NF < 3 || tr($2) == "" || rest(3) == "") { bad("a world line is `world <row> | <what is not built> | <the step or stage that builds it, or none>`", h); next } }
      else { c = tr($2); if (c != "product" && c != "technical") { bad("product or technical", c == "" ? "(nothing)" : c); next } if (rest(3) == "") { bad("the words say what the spec does not give", h); next } }
      F[++nf] = kd " " substr(h, length(kd) + 2) " | " rest(2) }
    END { if (!nmod && !B) { print "line " NR + 1 ": no modules line — the read names the modules the rows need once"; B = 1 }
      if (B) exit 1
      for (i = 1; i <= nf; i++) print F[i] > OUT
      for (i = 1; i <= na; i++) print A[i] > AP
      for (x in MODS) print x > MX }' > "$TMPD/rerr" || { echo "ViD plan: refused — the readiness lines of $S do not hold:" >&2; sed 's/^/    /' "$TMPD/rerr" >&2; return 1; }
  touch "$TMPD/rf" "$TMPD/rmx" "$TMPD/rap"
  # the two findings it adds itself: each seam row of the step whose inventory line holds `probe: owed`; the agent's modules not the step's
  for _r in $(grep '^SEAM-' "$TMPD/srows"); do awk -F'\t' -v r="$_r" '$1 == r { print $2 }' "$TMPD/ri" | grep -qE '\|[[:space:]]*probe:[[:space:]]*owed[[:space:]]*(\||$)' && printf 'seam %s | probe: owed\n' "$_r"; done >> "$TMPD/rf"
  _x=$(sort -u "$TMPD/rmx" | grep -vxF -f "$TMPD/smods" | paste -sd ' ' -); [ -z "$_x" ] || printf 'modules | %s\n' "$_x" >> "$TMPD/rf"
  _sp=$(rd_spec "$S"); [ -n "$_sp" ] || { echo "ViD plan: refused — the fingerprint of $S could not be read (sh checks/writer.sh inputs $S --hash)" >&2; return 1; }
  _hs=$(for _r in $(cat "$TMPD/srows"); do printf '%s=%s\n' "$_r" "$(rd_rhash "$_r")"; done | paste -sd , -)
  K0=$(awk -v s="$S" '$1 == "finding" && $2 == s && $3 + 0 > m { m = $3 + 0 } END { print m + 0 }' "$RF" 2> /dev/null); K0=${K0:-0}
  mkdir -p "$H/.vid/plan"; _t=$(rd_now)
  { printf 'read %s line=%s spec=%s %s at=%s\n' "$S" "$(rd_line "$S")" "$_sp" "$_hs" "$_t"
    # a finding the step has already (the same kind, ids and words, settled or not) is not added again: a read again finds the same gaps
    awk -v s="$S" -v k="$K0" -v RF="$RF" 'BEGIN { while ((getline l < RF) > 0) { split(l, x, " "); if (x[1] == "finding" && x[2] == s) { t = l; sub(/^finding [^ ]+ [^ ]+ /, "", t); E[t] = 1 } } }
      !($0 in E) { E[$0] = 1; printf "finding %s %d %s\n", s, ++k, $0 }' "$TMPD/rf"
    # an applies line the step's newest of that row and text already says is not added again
    awk -v s="$S" -v RF="$RF" 'function key(t) { sub(/ \|.*/, "", t); return t } BEGIN { while ((getline l < RF) > 0) { split(l, x, " "); if (x[1] == "applies" && x[2] == s) { t = l; sub(/^applies [^ ]+ /, "", t); E[key(t)] = t } } }
      E[key($0)] != $0 { E[key($0)] = $0; print "applies " s " " $0 }' "$TMPD/rap"; } >> "$RF"
  rd_txrec "$S" all
  echo "ViD plan: read $S recorded — $(awk -v s="$S" -v k="$K0" '$1 == "finding" && $2 == s && $3 + 0 > k' "$RF" | grep -c . | tr -d ' ') new findings"
}
# The texts behind what a step has settled: rd_txids <step>, the ids of its settled or asked findings and of its applies lines that are no
# row of it, and each decision a finding was settled by, one a line; rd_txh <step>, the ids on stdin, `<id> TAB <12>` each, `gone` for one
# no longer there (a decision less its label, and less its mark when a readiness decision of this step replaced it); rd_txnew <step>, its
# newest recorded hash an id; rd_txrec <step> [all], the hashes recorded, all of them at a read, at a settlement those with none yet
rd_txids() { rd_rows "$1" > "$TMPD/txr"; awk -v s="$1" -v SR="$TMPD/txr" 'BEGIN { while ((getline l < SR) > 0) R[l] = 1 } function p(x) { if (!(x in R) && !S[x]++) print x }
    $2 != s || ($1 == "finding" && $4 == "design") { next } $1 == "finding" { h = $0; sub(/[ \t]*\|.*$/, "", h); F[$3] = h; next } $1 == "settled" { n = split(F[$3], w, " "); for (i = 5; i <= n; i++) if (w[i] ~ /^[A-Z]+-[0-9]+$/) p(w[i]); if ($4 == "decision") p($5); next }
    $1 == "applies" { h = $0; sub(/ \|.*$/, "", h); sub(/^applies [^ ]+ [^ ]+ /, "", h); p(h) }' "$RF" 2> /dev/null; }
rd_txh() { [ -f "$TMPD/rtx" ] || { cat "$TMPD/ri"
      git -C "$H" show "$RAT:PRD.md" 2> /dev/null | awk '/^```vid-prd/ { b = 1; next } /^```/ { b = 0; next } b' | awk -F'|' '{ k = $1; sub(/[ \t]+AMENDED[ \t]*$/, "", k); gsub(/^[ \t]+|[ \t]+$/, "", k); if (k ~ /^[A-Z]+-[0-9]+$/) print k "\t" $0 }'
      for _c in "$RAT" HEAD; do git -C "$H" show "$_c:DECISIONS.md" 2> /dev/null | sed -n 's/^- \*\*\(D-[0-9][0-9]*\)\*\*/\1	/p'; [ "$RAT" != HEAD ] || break; done   # GitHub manual: one not applied yet, as it stands at HEAD
      awk '/^```vid-contract/ { b = 1; t = ""; next } /^```/ { if (b && k != "") print k "\t" t; b = 0; k = ""; next } b { if (/^interface:/) { k = $0; sub(/^interface:[ \t]*/, "", k); sub(/[ \t\r]+$/, "", k); gsub(/[ \t]+/, " ", k) } t = t $0 " / " }' "$TMPD/rarch"; } > "$TMPD/rtx"
  rm -rf "$TMPD/tx"; mkdir "$TMPD/tx"; awk -F'\t' -v s="$1" -v D="$TMPD/tx" 'FILENAME == ARGV[1] { if (!($1 in V)) { V[$1] = substr($0, length($1) + 2); if ($1 ~ /^D-/ && index($0, "| enforced: readiness " s " ")) O[$1] = 1 } next }
      { t = ($1 in V) ? V[$1] : "gone"; if ($1 ~ /^D-/) { gsub(/ \| (applies-to|scope):[^|]*/, " ", t); if (match(t, / \| replaced-by: D-[0-9]+/)) { x = substr(t, RSTART + 16, RLENGTH - 16); if (x in O) t = substr(t, 1, RSTART - 1) substr(t, RSTART + RLENGTH) } gsub(/[ \t]+/, " ", t); sub(/ $/, "", t) }
        f = D "/" (++n); print t > f; close(f); print f > (D "/f"); print $1 (($1 in V) ? "" : "\tgone") > (D "/i") }' "$TMPD/rtx" -
  [ ! -s "$TMPD/tx/f" ] || git hash-object --no-filters --stdin-paths < "$TMPD/tx/f" | paste "$TMPD/tx/i" - | awk -F'\t' '{ print $1 "\t" ($2 == "gone" ? $2 : substr($2, 1, 12)) }'; }
rd_txnew() { awk -v s="$1" '$1 == "texts" && $2 == s { n = split($3, a, ","); for (i = 1; i <= n; i++) { split(a[i], x, "="); gsub(/~/, " ", x[1]); if (!(x[1] in H)) O[++m] = x[1]; H[x[1]] = x[2] } } END { for (i = 1; i <= m; i++) print O[i] "\t" H[O[i]] }' "$RF" 2> /dev/null; }
rd_txrec() { rd_txids "$1" > "$TMPD/txw"; if [ "${2:-}" != all ]; then rd_txnew "$1" | cut -f1 > "$TMPD/txk"; grep -vxF -f "$TMPD/txk" "$TMPD/txw" > "$TMPD/txw2" || :; mv "$TMPD/txw2" "$TMPD/txw"; fi
  _tx=$(rd_txh "$1" < "$TMPD/txw" | awk -F'\t' '{ gsub(/ /, "~", $1); printf "%s%s=%s", (NR > 1 ? "," : ""), $1, $2 }'); [ -z "$_tx" ] || printf 'texts %s %s at=%s\n' "$1" "$_tx" "$(rd_now)" >> "$RF"; }
# rd_settled <step>: what a second reading is given (ready <step> settled)
rd_settled() { rd_rows "$1" > "$TMPD/srows"; awk -v s="$1" '$1 == "settled" && $2 == s && $4 == "door" { print $5 }' "$RF" 2> /dev/null | sort -u | while read -r _d; do printf '%s\t%s\n' "$_d" "$(rd_door "$_d")"; done > "$TMPD/rdoor"
  [ -f "$RF" ] || return 0
  awk -v s="$1" -v SR="$TMPD/srows" -v ANS="$H/.vid/decide/queue/answers" -v DRS="$TMPD/rdoor" 'BEGIN { while ((getline l < SR) > 0) R[l] = 1; while ((getline l < DRS) > 0) { split(l, x, "\t"); DS[x[1]] = x[2] }
      while ((getline l < ANS) > 0) { split(l, x, "\t"); if (x[2] ~ /^own:/ && x[5] == "owner") AW[x[2]] = (x[3] == "-") ? x[4] : x[3] } }
    $2 != s || ($1 == "finding" && $4 == "design") { next }
    $1 == "finding" { h = $0; sub(/[ \t]*\|.*$/, "", h); n = split(h, w, " "); inv = in_ = 0; for (i = 5; i <= n; i++) if (w[i] ~ /^[A-Z]+-[0-9]+$/ && w[i] !~ /^(D|A)-/) { inv = 1; if (w[i] in R) in_ = 1 }
      if (inv && !in_) next; t = $0; sub(/^finding [^ ]+ [^ ]+ /, "", t); if (!($3 in T)) O[++m] = $3; T[$3] = t; next }
    $1 == "settled" { w0 = $0; sub(/^[^|]*\| /, "", w0); if ($4 == "question") { Q[$3] = $5; delete L[$3]; next } L[$3] = $4 ($5 == "-" ? "" : " " $5) ": " w0; if ($4 == "door" && DS[$5] ~ /^(waiting|open)/) delete L[$3]; next }
    $1 == "applies" { t = $0; sub(/^applies [^ ]+ /, "", t); k = t; sub(/ \|.*/, "", k); if (!(k in A)) AO[++na] = k; A[k] = t }
    END { for (i = 1; i <= m; i++) if (O[i] in L) print "settled " O[i] " " T[O[i]] " | " L[O[i]] ((O[i] in Q) && (Q[O[i]] in AW) ? "; the owner answered: \"" AW[Q[O[i]]] "\"" : "")
      for (i = 1; i <= na; i++) { split(AO[i], x, " "); if (!(x[1] in R)) continue; t = A[AO[i]]; sub(/^[^ ]+ /, "", t); print "applies " x[1] " | " t } }' "$RF"; }
# rd_door <n>: where door draft n stands, its replacements followed (land.sh's records under .vid/decide/drafts/, and its land-landed
# events): `landed`; `waiting <m>`, m the draft made and waiting (its base, not landed, declined or replaced); `open`, declined (or a
# replacement that names no draft); `none`, no such draft (a settlement recorded before drafts were read: settled, as before)
rd_door() { [ -f "$TMPD/rlanded" ] || events land-landed | awk "$AWKAT"' { print kv("draft") }' > "$TMPD/rlanded"; _dn=$1; _dv=' '
  while :; do case $_dv in *" $_dn "*) echo open; return 0 ;; esac; _dv="$_dv$_dn "; _dx=$H/.vid/decide/drafts/$_dn   # a replacement loop reads open
    if grep -qxF -- "$_dn" "$TMPD/rlanded" || [ -f "$_dx/landed" ]; then echo landed; return 0; fi
    [ ! -f "$_dx/declined" ] || { echo open; return 0; }
    if [ -f "$_dx/replaced" ]; then _dn=$(head -n 1 "$_dx/replaced" | tr -cd 0-9); [ -n "$_dn" ] || { echo open; return 0; }; continue; fi
    if [ -f "$_dx/base" ]; then echo "waiting $_dn"; elif [ "$_dn" = "$1" ]; then echo none; else echo open; fi; return 0; done; }
# rd_draft: the draft a door settlement names (RFX): landed (its event), or made and waiting on the owner's yes: neither landed, declined nor replaced
rd_draft() { case "$RFX" in ''|*[!0-9]*) echo "ViD plan: refused — door names a draft's number" >&2; return 1 ;; esac
      if ! events land-landed | grep -qE "^land-landed draft=$RFX( |\$)"; then _dx=$H/.vid/decide/drafts/$RFX
        [ -f "$_dx/base" ] || { echo "ViD plan: refused — no draft $RFX: it was not made (no .vid/decide/drafts/$RFX/base) and has not landed" >&2; return 1; }
        [ ! -f "$_dx/declined" ] || { echo "ViD plan: refused — draft $RFX was declined" >&2; return 1; }
        [ ! -f "$_dx/replaced" ] || { echo "ViD plan: refused — draft $RFX was replaced by draft $(head -n 1 "$_dx/replaced"): settle on that one" >&2; return 1; }; fi; }
# rd_settle <step> <k> <how> <ref> <words>: checked, then `settled <step> <k> <how> <ref> at=<t> | <words>`
rd_settle() {
  S=$1; K=$2; HW=$3; RFX=$4; WD=$5
  case "$K" in ''|*[!0-9]*) echo "ViD plan: refused — '$K' is no finding number" >&2; return 1 ;; esac
  [ -n "$(printf '%s' "$WD" | tr -d ' \t')" ] || { echo 'ViD plan: refused — a settlement needs its words: why it is settled so' >&2; return 1; }
  FL=$(awk -v s="$S" -v k="$K" '$1 == "finding" && $2 == s && $3 == k { print; exit }' "$RF" 2> /dev/null)
  [ -n "$FL" ] || { echo "ViD plan: refused — step $S has no finding $K in .vid/plan/ready" >&2; return 1; }
  ! rd_isd "$S" "$K" || { rd_dset; return $?; }
  FK=$(printf '%s\n' "$FL" | awk '{ print $4 }'); cut -f1 "$TMPD/ri" > "$TMPD/riids"
  FR=$(printf '%s\n' "$FL" | sed 's/[[:space:]]*|.*$//' | awk '{ for (i = 5; i <= NF; i++) print $i }' | grep -xF -f "$TMPD/riids" || true)
  PRV=$(awk -v s="$S" -v k="$K" '$1 == "settled" && $2 == s && $3 == k { p = $4 " " $5 } END { print p }' "$RF" 2> /dev/null)   # the newest settlement
  # FP-P3 R7.2: a question is a first settlement only — door, plan or none settles the finding once the owner's question has its answer;
  # a door whose draft waits is a settlement made, one whose draft was declined leaves the finding to settle again (door or none)
  case "${PRV%% *}" in '') ;; question) case $HW in door|plan|none|later) ;; *) echo "ViD plan: refused — finding $K of $S was asked of the owner: once answered, door <n>, plan <decision>, later <row>:<parts> or none settles it" >&2; return 1 ;; esac
      QID=${PRV#* }
      awk -F'\t' -v q="$QID" '$2 == q { f = 1 } END { exit !f }' "$H/.vid/decide/queue/answers" 2> /dev/null || { echo "ViD plan: refused — finding $K of $S waits for the owner's answer to $QID: door <n>, plan <decision>, later <row>:<parts> or none settles it once answered" >&2; return 1; } ;;
    door) _ds=$(rd_door "${PRV#* }"); case $_ds in
        open) case $HW in door|none) ;; *) echo "ViD plan: refused — finding $K of $S: its door draft ${PRV#* } was declined; door <n> or none settles it again" >&2; return 1 ;; esac ;;
        waiting*) echo "ViD plan: refused — finding $K of $S is settled already: door ${PRV#* } waits on draft ${_ds#waiting }" >&2; return 1 ;;
        *) echo "ViD plan: refused — finding $K of $S is settled already" >&2; return 1 ;; esac ;;
    *) echo "ViD plan: refused — finding $K of $S is settled already" >&2; return 1 ;; esac
  case "$HW" in
    decision)
      git -C "$H" show HEAD:DECISIONS.md 2> /dev/null | grep -E "^- \*\*$RFX\*\*( |\$)" > "$TMPD/dl" || { echo "ViD plan: refused — DECISIONS.md at HEAD holds no $RFX" >&2; return 1; }
      [ -n "$FR" ] && printf '%s\n' "$FR" | awk -v DL="$TMPD/dl" 'function whole(s, id,   p, q, b, a) { q = s; while ((p = index(q, id)) > 0) { b = (p > 1) ? substr(q, p - 1, 1) : ""; a = substr(q, p + length(id), 1); if (b !~ /[A-Za-z0-9_-]/ && a !~ /[A-Za-z0-9_-]/) return 1; q = substr(q, p + 1) } return 0 }
        BEGIN { getline d < DL; n = split(d, f, "|"); lab = ""; for (i = 2; i <= n; i++) { x = f[i]; sub(/^[ \t]+/, "", x); if (x ~ /^applies-to:/) { sub(/^applies-to:[ \t]*/, "", x); m = split(x, a, /[ ,]+/); for (j = 1; j <= m; j++) L[a[j]] = 1 } } }
        { if (($0 in L) || whole(d, $0)) f0 = 1 } END { exit !f0 }' || { echo "ViD plan: refused — $RFX names none of finding $K's rows${FR:+ ($(printf '%s\n' "$FR" | paste -sd ' ' -))}, whole or in its applies-to:" >&2; return 1; } ;;
    question)
      case "$RFX" in own:?*) ;; *) echo "ViD plan: refused — a question settlement names the owner's question, own:<id>" >&2; return 1 ;; esac
      awk -F'\t' -v i="${RFX#own:}" '$1 == i { f = 1 } END { exit !f }' "$H/.vid/decide/queue/own" 2> /dev/null || { echo "ViD plan: refused — the queue holds no own question $RFX (sh checks/queue.sh ask own …)" >&2; return 1; } ;;
    door)
      rd_draft || return 1 ;;
    plan)
      events plan-change | awk "$AWKAT"' kv("decision") == d { f = 1 } END { exit !f }' d="$RFX" || { echo "ViD plan: refused — no plan change recorded with decision=$RFX" >&2; return 1; }
      if [ "$FK" = seam ]; then rd_seam "$S" "$(printf '%s\n' "$FL" | awk '{ print $5 }')" || return 1; fi ;;
    later)
      RFX=$(lt_key "$RFX") || return 1
      awk -F'\t' -v k="$RFX" '$1 ":" $2 == k { f = 1 } END { exit !f }' "$H/.vid/plan/later" 2> /dev/null || { echo "ViD plan: refused — .vid/plan/later holds no $RFX (sh checks/plan.sh later $RFX <step or deploy-owed row> \"<why>\" first)" >&2; return 1; }
      printf '%s\n' "$FR" | grep -qxF -- "${RFX%%:*}" || { echo "ViD plan: refused — ${RFX%%:*} is none of finding $K's rows${FR:+ ($(printf '%s\n' "$FR" | paste -sd ' ' -))}" >&2; return 1; } ;;
    none) RFX=- ;;
    *) echo "ViD plan: refused — '$HW' is no way to settle (decision, question, door, plan, later, none)" >&2; return 1 ;;
  esac
  printf 'settled %s %s %s %s at=%s | %s\n' "$S" "$K" "$HW" "$RFX" "$(rd_now)" "$(printf '%s' "$WD" | tr '\n' ' ')" >> "$RF"
  rd_txrec "$S"
  echo "ViD plan: finding $K of $S settled — $HW $RFX"
}
# rd_seam <step> <seam>: in the recorded plan the step builds on a step that holds the seam row and a row tested at its head (no seam or
# owed- mark: an ordinary row, or the seam row itself placed `place: dev`, its service mark)
rd_seam() {
  ( cd "$H" && sh "${LIBF%/lib.sh}/planner.sh" rows ) > "$TMPD/prow0" 2> "$TMPD/prow.err" || { echo "ViD plan: refused — the plan's rows cannot be read (checks/planner.sh rows): $(head -n 1 "$TMPD/prow.err")" >&2; return 1; }
  sed '/^#/d' "$TMPD/prow0" > "$TMPD/prow"
  for _b in $(awk -F'\t' -v s="$1" '$1 == "step" && $2 == s { print $5 }' "$TMPD/rp" | tr ' ' '\n' | grep -v '^-*$'); do
    rd_rows "$_b" > "$TMPD/br"; grep -qxF "$2" "$TMPD/br" || continue
    awk -F'\t' -v BR="$TMPD/br" 'BEGIN { while ((getline l < BR) > 0) B[l] = 1 } ($1 in B) && $2 == "row" && $7 !~ /(^| )(seam|owed-[a-z]+)( |$)/ { f = 1 } END { exit !f }' "$TMPD/prow" && return 0; done
  echo "ViD plan: refused — in the recorded plan $1 builds on no step holding $2 and a row tested at its head (a row with no seam or owed- mark, or $2 itself placed place: dev)" >&2; return 1
}
# TECH-DESIGN, the record of the designs (the header): rd_dsn, every mark of $RF, a line each in $TMPD/dsn, tab-separated: 1 step, 2 k, 3 tests,
# 4 state (open | waiting own:<id>|task:<key>|door:<n> | dropped | held | not-shown | not-held), 5 question, 6 kind, 7 "<promise>" (<id>),
# 8 looked for, 9 reaches, 10 the newest settlement's way, 11 what it names (a draft's replacements followed), 12 its words. Read once a process,
# and only where the file holds a mark. A task has ended when each TASK- line of its newest ticket is accepted, accepted by ruling or a known
# limit, when that ticket was withdrawn or its merge is on record, or when it was never sent and is dropped or its file is gone
rd_dsn() { tmpd; [ ! -f "$TMPD/dsn" ] || return 0
  awk -v OFS='\t' '{ gsub(/\t/, " ") } $1 == "finding" && $4 == "design" { i = $2 SUBSEP $3; if (!(i in S)) O[++n] = i; m = split($0, p, / \| /); t = p[1]; sub(/^finding [^ ]+ [^ ]+ design /, "", t); S[i] = $2 OFS $3 OFS t; Q[i] = p[6] OFS p[2] OFS p[3] OFS p[4] OFS p[5]; next }
    $1 == "settled" && (($2 SUBSEP $3) in S) { i = $2 SUBSEP $3; H[i] = $4; R[i] = $5; w = $0; sub(/^[^|]*\| /, "", w); W[i] = w }
    END { for (j = 1; j <= n; j++) { i = O[j]; print S[i], "", Q[i], H[i], R[i], W[i] } }' "$RF" > "$TMPD/ds0"
  awk -F'\t' '$10 == "door" { print $11 }' "$TMPD/ds0" | sort -u | while read -r _dd; do rd_door "$_dd" > "$TMPD/ddo"; printf '%s\t%s\t%s\n' "$_dd" "$(cat "$TMPD/ddo")" "$_dn"; done > "$TMPD/ddr"
  awk -F'\t' '$10 == "task" { print $11 }' "$TMPD/ds0" | sort -u > "$TMPD/dt0"; : > "$TMPD/dtf"; : > "$TMPD/dte"
  if [ -s "$TMPD/dt0" ]; then while read -r _dk; do [ ! -f "$H/.vid/tw/tasks/$_dk.md" ] || echo "$_dk"; done < "$TMPD/dt0" > "$TMPD/dtf"
    awk -v V="$H/.vid" -v TF="$TMPD/dtf" 'BEGIN { while ((getline l < TF) > 0) F[l] = 1; while ((getline l < (V "/tw/log")) > 0) { split(l, x, " "); if (x[1] == "published" && x[3] == "kind=task") { k = substr(x[4], 5); N[k] = x[2]; delete D[k] } if (x[1] == "withdrawn") W[x[2]] = 1; if (x[1] == "task-dropped") D[x[2]] = 1 }
        while ((getline l < (V "/decide/merges")) > 0) { split(l, x, "\t"); M[x[2]] = 1 } while ((getline l < (V "/decide/merged-tickets")) > 0) { split(l, x, "\t"); M[x[1]] = 1 } while ((getline l < (V "/decide/state")) > 0) { split(l, x, "\t"); S[x[1]] = x[2] } }
      { k = $0; if (!(k in N)) e = (k in D) || !(k in F); else if ((N[k] in W) || (N[k] in M)) e = 1; else { c = 0; e = 1; f = V "/tw/out/issue-" N[k] ".md"; while ((getline l < f) > 0) if (l ~ /^> TASK-/) { split(l, x, " "); c++; if (S[x[2]] !~ /^(accepted|accepted by ruling|known limit)$/) e = 0 } if (!c) e = 0 }
        if (e) print k }' "$TMPD/dt0" > "$TMPD/dte"; fi
  awk -F'\t' -v OFS='\t' -v V="$H/.vid" -v DR="$TMPD/ddr" -v TE="$TMPD/dte" 'BEGIN { while ((getline l < DR) > 0) { split(l, x, "\t"); DS[x[1]] = x[2]; DN[x[1]] = x[3] } while ((getline l < TE) > 0) E[l] = 1; while ((getline l < (V "/decide/queue/answers")) > 0) { split(l, x, "\t"); A[x[2]] = 1 }
      while ((getline l < (V "/tw/handed")) > 0) { split(l, x, " "); if (x[1] == "row") T[x[2]] = x[3] } while ((getline l < (V "/plan/later")) > 0) { split(l, x, "\t"); if (x[4] ~ /^(open|carried)$/) L[x[1]] = 1 } }
    function landed(w,   n, i, a, r, t, ok) { ok = 0; if (sub(/^shown by /, "", w) && (i = index(w, " — "))) { n = split(substr(w, 1, i - 1), a, /[ ,]+/); ok = n > 0
        for (i = 1; i <= n; i++) { r = a[i]; if (r == "") continue; t = T[r]; if (t ~ /^(held|known-limit)$/) return "not-held"; if (t !~ /^(accepted|accepted-by-ruling|paid)$/ || (r in L)) ok = 0 } } return ok ? "held" : "not-shown" }
    { s = "open"; if ($10 == "none") s = "dropped"; else if ($10 == "question" && !($11 in A)) s = "waiting " $11; else if ($10 == "task" && !($11 in E)) s = "waiting task:" $11
      else if ($10 == "door") { d = DS[$11]; if (d ~ /^waiting /) s = "waiting door:" substr(d, 9); else if (d != "open") s = landed($12); $11 = DN[$11] } $4 = s; print }' "$TMPD/ds0" > "$TMPD/dsn"; }
# rd_dwhat <step> <k> <way> <what it names>: DW, what is due for an open mark, from its proposal at HEAD: an answer, a task's result or a declined
# draft its last line, `taken: …`, does not name; else write (no proposal), check (no `Tests and decisions` in it) or ask
rd_dwhat() { git -C "$H" show "HEAD:./proposals/$1-$2.md" > "$TMPD/dpr" 2> /dev/null || : > "$TMPD/dpr"
  case $3 in question) _dt=$4; DW="answer $4" ;; task) _dt=task:$4; DW="measured $4" ;; door) _dt=draft:$4; DW="declined $4" ;; *) _dt='' ;; esac
  DW=$(awk -v t="$_dt" -v d="${DW:-}" '{ sub(/[ \t\r]+$/, "") } /^#+[ \t]+Tests and decisions$/ { c = 1 } $0 != "" { l = $0 } END { if (t != "") { n = 0; if (sub(/^taken:[ \t]*/, "", l)) n = split(l, a, /[ \t,]+/); for (i = 1; i <= n; i++) if (a[i] == t) t = "" } print (t != "" ? d : l == "" ? "write" : c ? "ask" : "check") }' "$TMPD/dpr"); }
# rd_isd <step> <k>: a mark; rd_iv: the ids of the inventory on stdin
rd_isd() { awk -v s="$1" -v k="$2" '$1 == "finding" && $2 == s && $3 == k && $4 == "design" { f = 1; exit } END { exit !f }' "$RF" 2> /dev/null; }
rd_iv() { awk '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0; next } b' | awk -F'|' '{ k = $1; gsub(/^[ \t]+|[ \t]+$/, "", k); if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) { k = $2; gsub(/^[ \t]+|[ \t]+$/, "", k) } if (k ~ /^[A-Z]+-[0-9]+$/) print k }'; }
# rd_dset: a mark's settlement (rd_settle's S, K, HW, RFX and WD): its own order, by its state now; no text hashes are recorded for it
rd_dset() { rd_dsn; _ds=$(awk -F'\t' -v s="$S" -v k="$K" '$1 == s && $2 == k { print $4 }' "$TMPD/dsn")
  dno() { echo "ViD plan: refused — the design $S:$K $*" >&2; return 1; }
  case $HW in question|task|door|none) ;; *) dno "is settled by question own:<id>, task <key>, door <n> or none, not '$HW'"; return 1 ;; esac
  case $_ds in open) ;; 'waiting own:'*) dno "waits for the owner's answer to ${_ds#waiting }: once answered, it is settled again"; return 1 ;;
    'waiting task:'*) case $HW in none|door) ;; *) dno "waits for the task ${_ds#waiting task:}: door <n> or none settles it before that"; return 1 ;; esac ;;
    'waiting door:'*) [ "$HW" = none ] || { dno "waits on draft ${_ds#waiting door:}: only none settles it before that"; return 1; } ;;
    *) dno "is settled already ($_ds): make a new mark"; return 1 ;; esac
  case $HW in
    question) case "$RFX" in own:?*) ;; *) dno "is asked by the owner's question, own:<id>"; return 1 ;; esac
      awk -F'\t' -v i="${RFX#own:}" '$1 == i { f = 1 } END { exit !f }' "$H/.vid/decide/queue/own" 2> /dev/null || { dno "cannot wait on $RFX: the queue holds no such question (sh checks/queue.sh ask own …)"; return 1; } ;;
    task) case "$RFX" in ''|*[!A-Za-z0-9_-]*) dno "names no task: '$RFX'"; return 1 ;; esac
      [ -f "$H/.vid/tw/tasks/$RFX.md" ] || awk -v k="key=$RFX" '$1 == "published" && $3 == "kind=task" && $4 == k { f = 1 } END { exit !f }' "$H/.vid/tw/log" 2> /dev/null || { dno "cannot wait on the task $RFX: no file .vid/tw/tasks/$RFX.md and no ticket"; return 1; } ;;
    door) rd_draft || return 1; _dw=${WD#shown by }; { [ "$_dw" != "$WD" ] && [ "${_dw%% — *}" != "$_dw" ] && [ -n "$(printf '%s' "${_dw#* — }" | tr -d ' \t')" ]; } || { dno "lands with the tests that show it: \"shown by <row>[, <row>…] — <words>\""; return 1; }
      { cut -f1 "$TMPD/ri"; cat "$H/.vid/decide/drafts/$RFX/files/INVENTORY.md" 2> /dev/null | rd_iv; git -C "$H" show HEAD:./INVENTORY.md 2> /dev/null | rd_iv; } | sort -u > "$TMPD/div"
      _dw=$(printf '%s\n' "${_dw%% — *}" | awk -v I="$TMPD/div" 'BEGIN { while ((getline l < I) > 0) K[l] = 1 } { n = split($0, a, /[ \t,]+/); for (i = 1; i <= n; i++) if (!(a[i] in K)) { print "\047" a[i] "\047"; exit } }')
      [ -z "$_dw" ] || { dno "is shown by $_dw, which is no row of draft $RFX's inventory or of the recorded one"; return 1; } ;;
  esac
  printf 'settled %s %s %s %s at=%s | %s\n' "$S" "$K" "$HW" "$RFX" "$(rd_now)" "$(printf '%s' "$WD" | tr '\n\t' '  ')" >> "$RF"
  echo "ViD plan: design $S:$K settled — $HW $RFX"; }
# rd_dord: the marks in the plan's order, each step's as they were made, a step the plan lacks last
rd_dord() { awk -F'\t' 'FILENAME == ARGV[1] { if ($1 == "step") P[$2] = ++n; next } { print (($1 in P) ? P[$1] : 999999) "\t" FNR "\t" $0 }' "$TMPD/rp" "$TMPD/dsn" | sort -t "$(printf '\t')" -k1,1n -k2,2n | cut -f3-; }
# rd_dgo: GitHub manual, `go-owed <n>` for an open ticket (published, not withdrawn, not decided or closed) whose newest message to stop for a
# design (.vid/tell/<k>.md) has no go after it, by their numbers (a post read back late is logged late), once no mark of its step, or with a test in it, is left to settle
rd_dgo() { [ -s "$H/.vid/tell/log" ] || return 0; awk -F'\t' '$4 ~ /^(open|waiting )/' "$TMPD/dsn" > "$TMPD/dsu"
  awk -v V="$H/.vid" -v DU="$TMPD/dsu" -v RP="$TMPD/rp" 'BEGIN { while ((getline l < RP) > 0) { split(l, x, "\t"); if (x[1] == "row") RWS[x[2]] = x[3] } while ((getline l < DU) > 0) { split(l, x, "\t"); B[x[1]] = 1; n = split(x[3], t, " "); for (i = 1; i <= n; i++) if (t[i] in RWS) B[RWS[t[i]]] = 1 }
      while ((getline l < (V "/tw/log")) > 0) { n = split(l, x, " "); if (x[1] == "withdrawn") delete P[x[2]]; if (x[1] == "published" || x[1] == "amended") { if (x[1] == "published") P[x[2]] = 1; for (i = 3; i <= n; i++) if (index(x[i], "step=") == 1) ST[x[2]] = substr(x[i], 6) } }
      while ((getline l < (V "/decide/merges")) > 0) { split(l, x, "\t"); delete P[x[2]] } while ((getline l < (V "/round/read")) > 0) { split(l, x, "\t"); if (x[1] == "ticket" && x[3] == "CLOSED") delete P[x[2]] } }
    $1 == "told" { n = substr($3, 2); if ($4 == "go" && $2 + 0 > Y[n]) Y[n] = $2 + 0; if ($4 == "do") { s = ""; f = V "/tell/" $2 ".md"; while ((getline l < f) > 0) s = s " " l; close(f); gsub(/[ \t]+/, " ", s); if (index(s, "Stop the work on this ticket and keep what you have.") && index(s, "worked out on paper first")) { if (!(n in O)) { O[n] = 1; W[++m] = n } if ($2 + 0 > G[n]) G[n] = $2 + 0 } } }
    END { while ((getline l < (V "/tell/pending")) > 0) { split(l, x, "\t"); if (x[3] == "go" && x[1] + 0 > Y[x[2]]) Y[x[2]] = x[1] + 0 } for (i = 1; i <= m; i++) if (G[W[i]] > Y[W[i]] && (W[i] in P) && !(ST[W[i]] in B)) print "go-owed " W[i] }' "$H/.vid/tell/log"; }
# rd_dread [--hand] <file>: the reader's lines, or one written by hand, checked, then recorded in one write; a refusal names each line and word
rd_dread() { DH=''; [ "${1:-}" != --hand ] || { DH=1; shift; }; [ $# -eq 1 ] || usage; [ -f "$1" ] || { echo "ViD plan: refused — no file $1 (the reader's lines, saved unchanged)" >&2; return 1; }
  rd_load || return 1; [ -s "$H/.vid/plan/ratified" ] || { rd_iv < "$H/INVENTORY.md"; awk '/^```vid-prd/ { b = 1; next } /^```/ { b = 0; next } b' "$H/PRD.md" | awk -F'|' '{ k = $1; sub(/[ \t]+AMENDED[ \t]*$/, "", k); gsub(/^[ \t]+|[ \t]+$/, "", k); if (k ~ /^[A-Z]+-[0-9]+$/) print k }'; } >> "$TMPD/rids" 2> /dev/null
  : > "$TMPD/dsn0"; if [ -n "$DSM" ]; then rd_dsn; cp "$TMPD/dsn" "$TMPD/dsn0"; fi; : > "$TMPD/dad"; : > "$TMPD/dsy"
  awk -v HD="$DH" -v AT="$(rd_now)" -v RP="$TMPD/rp" -v ID="$TMPD/rids" -v DM="$TMPD/dsn0" -v RF="$RF" -v AD="$TMPD/dad" -v SY="$TMPD/dsy" '
    function tr(x) { gsub(/^ +| +$/, "", x); return x }
    function bad(m, w) { print "line " NR ": " m " — " w; B = 1 }
    function words(q) { sub(/^"/, "", q); sub(/" \([^()]*\)$/, "", q); gsub(/ +/, " ", q); sub(/[ .]+$/, "", q); return q }
    function share(a, b,   n, m, i, j, x, y) { n = split(a, x, " "); m = split(b, y, " "); for (i = 1; i <= n; i++) for (j = 1; j <= m; j++) if (x[i] == y[j]) return 1; return 0 }
    function live(j) { return MS[j] ~ /^(open|waiting )/ }
    function add(i,   k) { k = ++K[ST[i]]; OUT = OUT "finding " ST[i] " " k " design " TS[i] " | " KD[i] " | " QU[i] " | " LK[i] " | " RE[i] " | " QN[i] "\n"; j = ++nm; MP[j] = ST[i]; MK[j] = k; MT[j] = TS[i]; MS[j] = "open"; MD[j] = KD[i]; MQ[j] = QU[i]; MN[j] = QN[i]; NEW[j] = 1
      if (LF[i] != "") { OUT = OUT "settled " ST[i] " " k " none - at=" AT " | " LF[i] "\n"; MS[j] = "dropped" } SAY = SAY "ViD plan: design " ST[i] ":" k " marked, " KD[i] ", " TS[i] (LF[i] != "" ? " — left: " LF[i] : "") "\n"; return k }
    function had(i, j) { SAY = SAY "ViD plan: line " LN[i] " not added: " MP[j] ":" MK[j] " has it, " MS[j] "\n" }
    BEGIN { NL = split("tests:|quote:|looked for:|reaches:|question:|left:", L, "|"); while ((getline l < RP) > 0) { split(l, x, "\t"); if (x[1] == "step") SP[x[2]] = 1; if (x[1] == "row") RWS[x[2]] = x[3] } while ((getline l < ID) > 0) I[l] = 1
      while ((getline l < RF) > 0) { split(l, x, " "); if (x[1] == "finding" && x[3] + 0 > K[x[2]]) K[x[2]] = x[3] + 0 } while ((getline l < DM) > 0) { split(l, x, "\t"); j = ++nm; MP[j] = x[1]; MK[j] = x[2]; MT[j] = x[3]; MS[j] = x[4]; MN[j] = x[5]; MD[j] = x[6]; MQ[j] = x[7] } }
    { gsub(/[\t\r]/, " "); l = tr($0) } l == "" { next }
    LOOK != "" { bad("a line after the last one, `steps=<n> designs=<n>`", l); next }
    l ~ /^steps=[0-9]+ designs=[0-9]+$/ { LOOK = l; sub(/ .*/, "", LOOK); next }
    # the steps judged named, not counted: counted here
    l ~ /^steps=[^ |]+([ ,]+[^ |=]+)* designs=[0-9]+$/ { t = l; sub(/^steps=/, "", t); sub(/ designs=[0-9]+$/, "", t); n = split(t, a, /[ ,]+/); e = B; B = 0
      split("", JS); m = 0; for (i = 1; i <= n; i++) { if (!(a[i] in SP)) bad("no step of the recorded plan", a[i]); if (!(a[i] in JS)) m++; JS[a[i]] = 1 } if (B) next; B = e; LOOK = "steps=" m; next }
    { n = split(l, p, / *\| */); if (split(p[1], w, / +/) != 2 || w[1] != "design" || n < 3) { bad("a line is `design <step> | <kind> | tests: … | quote: \"…\" (<id>) | looked for: … | reaches: … | question: …`", l); next }
      s = w[2]; kd = p[2]; split("", V); c = 0; for (i = 3; i <= n; i++) { if (c < NL && index(p[i], L[c + 1]) == 1) { c++; V[c] = tr(substr(p[i], length(L[c]) + 1)) } else if (!c) break; else V[c] = V[c] " / " p[i] }
      if (c < 5) { bad("the form misses `" L[c + 1] "`", l); next } for (i = 1; i <= c; i++) if (V[i] == "") { bad("`" L[i] "` says nothing", l); next }
      e = B; B = 0; if (kd !~ /^(size|once|same|ability|owner)$/) bad("an unknown kind (size, once, same, ability)", kd); if (!(s in SP)) bad("no step of the recorded plan", s)
      n = split(V[1], a, /[ ,]+/); t = ""; for (i = 1; i <= n; i++) { if (a[i] == "" || a[i] == "none") continue; if (s in SP && RWS[a[i]] != s) bad("no test of step " s " in the recorded plan", a[i]); t = t (t == "" ? "" : " ") a[i] } if (t == "") bad("names no test", "tests: " V[1])
      q = V[2]; if (!match(q, /" *\([^()]*\)[ .]*$/) || q !~ /^"/ || RSTART < 3) bad("the quote is \"<the promise>\" (<its id>)", q)
      else { d = substr(q, RSTART + 1); q = substr(q, 1, RSTART); gsub(/^ *\(|\)[ .]*$/, "", d); d = tr(d); q = q " (" d ")"; if (kd == "owner") { if (d != "owner") bad("the quote of an owner" "\047" "s line ends with (owner)", d) } else { n = split(d, a, /[ ,]+/); if (!n) bad("the quote has no id", V[2]); for (i = 1; i <= n; i++) if (!(a[i] in I)) bad("the spec has no such id", a[i]) } }
      if (kd == "owner" && c == 6) bad("what the owner asked for is not left out", "left: " V[6])
      if (B) next; B = e; i = ++N; LN[i] = NR; ST[i] = s; KD[i] = kd; TS[i] = t; QU[i] = q; LK[i] = V[3]; RE[i] = V[4]; QN[i] = V[5]; LF[i] = (c == 6) ? V[6] : ""; if (kd != "owner") ND++ }
    END { if (LOOK == "" && !HD && !B && (ND || !N)) bad("no last line, `steps=<n> designs=<n>`", "the end of the file"); if (B) exit 1
      # what the owner asked for first: it takes the place of another kind, not settled, that shares a test, and stands beside another of theirs
      for (i = 1; i <= N; i++) { if (KD[i] != "owner") continue; h = 0; for (j = 1; j <= nm && !h; j++) if (MD[j] == "owner" && live(j) && MP[j] == ST[i] && MT[j] == TS[i] && MQ[j] == QU[i] && MN[j] == QN[i]) h = j; if (h) { had(i, h); continue }
        m = nm; k = add(i); for (j = 1; j <= m; j++) if (MD[j] != "owner" && live(j) && share(MT[j], TS[i])) { OUT = OUT "settled " MP[j] " " MK[j] " none - at=" AT " | in " ST[i] ":" k "\n"; SAY = SAY "ViD plan: design " MP[j] ":" MK[j] " settled — in " ST[i] ":" k (MS[j] == "open" ? "" : "; it was " MS[j]) "\n"; MS[j] = "dropped" } }
      for (i = 1; i <= N; i++) { if (KD[i] == "owner") continue; h = 0; for (j = 1; j <= nm && !h; j++) { if (!share(MT[j], TS[i])) continue
          if (MD[j] == "owner") { if (HD ? live(j) : MS[j] != "dropped") h = j } else if (MD[j] != KD[i]) continue; else if (NEW[j]) { if (MQ[j] == QU[i] && MN[j] == QN[i]) h = j } else if (live(j) || (!HD && MS[j] == "dropped" && words(MQ[j]) == words(QU[i]))) h = j }
        if (!h) add(i); else if (HD) { NR = LN[i]; bad("the step has this design already", MP[h] ":" MK[h] ", " MS[h]) } else had(i, h) }
      if (B) exit 1; if (LOOK != "" && LOOK != "steps=0") { OUT = OUT "looked " LOOK " designs=" ND + 0 " at=" AT "\n"; SAY = SAY "ViD plan: the look recorded — " LOOK " designs=" ND + 0 "\n" }
      printf "%s", OUT > AD; printf "%s", SAY > SY }' "$1" > "$TMPD/derr" || { echo 'ViD plan: refused — the design lines do not hold:' >&2; cat "$TMPD/derr" >&2; return 1; }
  mkdir -p "$H/.vid/plan"; cat "$TMPD/dad" >> "$RF" && cat "$TMPD/dsy"; }
# rd_dpage: the plan page's part "What nobody has said how to do": each mark not settled, then each looked at and left; one landed is in the spec
rd_dpage() { _dg=''; ! pman "$H" || _dg=1; : > "$TMPD/dsn1"; : > "$TMPD/dso"; : > "$TMPD/rst"; if [ -n "$DSM" ]; then rd_load || return 1; rd_dsn; rd_dord > "$TMPD/dsn1"
    { cat "$TMPD/rst"; awk '$1 == "published" && ($3 == "kind=step" || $3 == "kind=skeleton") { P[$2] = $4 } $1 == "withdrawn" { delete P[$2] } END { for (n in P) print substr(P[n], 6) }' "$H/.vid/tw/log" 2> /dev/null; } > "$TMPD/dso"; else : > "$TMPD/rp"; fi
  awk -F'\t' -v MAN="$_dg" -v RF="$RF" -v RP="$TMPD/rp" -v SO="$TMPD/dso" 'function end(x) { sub(/[ .]+$/, "", x); return x ~ /[?!]$/ ? x : x "." }
      function nm(s, t,   n, i, a) { if (s in N) return N[s]; n = split(t, a, " "); for (i = 1; i <= n; i++) if (a[i] in RWS) return N[RWS[a[i]]]; return "A part the plan no longer has" }
      function named(x,   o, w, r) { o = ""; while (match(x, /[A-Za-z0-9_-]+/)) { w = substr(x, RSTART, RLENGTH); o = o substr(x, 1, RSTART - 1) ((w in N) ? N[w] " (" w ")" : w); x = substr(x, RSTART + RLENGTH) } return o x }
      BEGIN { while ((getline l < RP) > 0) { split(l, x, "\t"); if (x[1] == "step") N[x[2]] = x[3]; if (x[1] == "row") RWS[x[2]] = x[3] } while ((getline l < SO) > 0) OT[l] = 1
        while ((getline l < RF) > 0) if (l ~ /^looked /) { split(l, x, " "); sub(/^steps=/, "", x[2]); LK = 1; if (x[2] + 0 > m) m = x[2] + 0 } }
      { q = $7; sub(/ \([^()]*\)$/, "", q); sub(/[.]"$/, "\"", q); s = nm($1, $3) }
      $4 ~ /^(open|waiting )/ { A = A "- **" s ".** " ($6 == "owner" ? "You asked for a technical design: " q "." : "You promised: " q ". No text says how this is done.") " A wrong guess would reach " end(named($9)) " To work out: " end($5) " "
        A = A (MAN ? (($1 in OT) ? "This part is already being built." : "Nothing waits.") " Say so and ViD works it out, or the team does." : "ViD works this out on paper first and asks you once. " (($1 in OT) ? "This part is already being built." : "This part and what builds on it wait; everything else goes on.")) " Say \"build it without\" to skip it.\n" }
      $4 == "dropped" { w = $12; if (w ~ /^in [^ ]+:[0-9]+$/) w = "it is in what you asked for yourself"; else if (w ~ /^said again as /) w = "you said it again, with more"; Z = Z "Looked at and left: " s ", " $5 " — " end(w) "\n\n" }
      END { print "## What nobody has said how to do\n"; print (LK ? "A reader looked through " m " part" (m == 1 ? "" : "s") " for promises whose way of building is written nowhere." : "Nobody has looked yet."); if (A != "") printf "\n%s", A; if (Z != "") { sub(/\n$/, "", Z); printf "\n%s", Z } if (LK && A Z == "") print "\nEvery part" "\047" "s way of building is said, or is ordinary." }' "$TMPD/dsn1"; }
# rd_dstage <N>: whether each landed design held, for the stage's summary: one whose step, or a test that shows it, stands in the stage
rd_dstage() { ( cd "$H" && sh "${LIBF%/lib.sh}/planner.sh" steps ) > "$TMPD/dst" 2> "$TMPD/dste" || { echo "ViD plan: refused — the plan's steps cannot be read (checks/planner.sh steps): $(head -n 1 "$TMPD/dste")" >&2; return 1; }
  awk -F'\t' -v OFS='\t' -v N="$1" -v V="$H/.vid" -v RP="$TMPD/rp" 'FILENAME == ARGV[1] { G[$1] = $3; NM[$1] = $2; next }
    function say(r,   o) { o = (r in T) ? T[r] : "not decided yet"; if (o == "accepted-by-ruling") o = "accepted by ruling"; if (o == "known-limit") o = "a known limit"; return r " " o ((r in L) ? ", " L[r] : "") }
    BEGIN { while ((getline l < RP) > 0) { split(l, x, "\t"); if (x[1] == "row") RWS[x[2]] = x[3] } while ((getline l < (V "/tw/handed")) > 0) { split(l, x, " "); if (x[1] == "row") T[x[2]] = x[3] }
      while ((getline l < (V "/plan/later")) > 0) { split(l, x, "\t"); if (x[4] ~ /^(open|carried)$/) { if (x[1] in L) L[x[1]] = L[x[1]] ", " x[2] " to be shown by " x[3]; else L[x[1]] = x[2] " to be shown by " x[3] } } }
    $4 !~ /^(held|not-shown|not-held)$/ { next }
    { w = $12; sub(/^shown by /, "", w); sub(/ — .*/, "", w); n = split(w, a, /[ ,]+/); f = (($1 in G) && G[$1] == N); o = ""; for (i = 1; i <= n; i++) { if (a[i] == "") continue; if ((a[i] in RWS) && G[RWS[a[i]]] == N) f = 1; o = o (o == "" ? "" : "; ") say(a[i]) }
      if (f) print "design", $1 ":" $2, (($1 in NM) ? NM[$1] : "a part the plan no longer has") ": " $5, ($4 == "held" ? "held" : $4 == "not-held" ? "did not hold" : "not yet shown"), o }' "$TMPD/dst" "$TMPD/dso"; }
# designs_ [plan [--block <f>] | read [--hand] <f> | due | page | --stage <N>]: the one reader and writer of marks (the header)
designs_() { H=$(home_of 2> /dev/null) || H=$(top); tmpd; tickets_mode || { echo 'ViD plan: refused — technical designs are worked out in the GitHub modes (ticket mode) alone' >&2; return 1; }
  RF=$H/.vid/plan/ready; DSM=''; ! grep -q '^finding [^ ]* [^ ]* design ' "$RF" 2> /dev/null || DSM=1
  case ${1:-} in
    plan) shift; DB=''; if [ $# -gt 0 ]; then { [ $# -eq 2 ] && [ "$1" = --block ]; } || usage; DB=$2; [ -f "$DB" ] || { echo "ViD plan: refused — no file $DB" >&2; return 1; }; fi
      if [ -z "$DB" ]; then rd_load || return 1; DB=$H/.vid/plans/$RPH.plan
      else parse_block "$DB" '' > "$TMPD/rp" || { echo "ViD plan: refused — $DB is no plan block:" >&2; sed -n 's/^ERR	/    /p' "$TMPD/rp" >&2; return 1; }; events step-start | awk "$AWKAT"' { print kv("step") }' > "$TMPD/rst"; fi
      cat "$DB"; awk -F'\t' 'FILENAME == ARGV[1] { S[$1] = 1; next } $1 == "step" && !($2 in S) { o = o " " $2 } END { print "judge:" (o == "" ? " none" : o) }' "$TMPD/rst" "$TMPD/rp"
      : > "$TMPD/dq"; [ -z "$DSM" ] || awk -F' [|] ' '/^finding [^ ]+ [^ ]+ design / { print $3 }' "$RF" > "$TMPD/dq"
      sed -n 's/^[[:space:]]*- Needs a technical design:[[:space:]]*//p' "$H/BASELINE.md" 2> /dev/null | awk 'function nm(x) { gsub(/ *[|] */, " / ", x); gsub(/[ \t\r]+/, " ", x); sub(/^ ?"/, "", x); sub(/" ?$/, "", x); return x }
        FILENAME == ARGV[1] { q = $0; sub(/ \([^()]*\)$/, "", q); Q[nm(q)] = 1; next } { x = nm($0) } x != "" && !(x in Q) { print "owner" ": " x }' "$TMPD/dq" - ;;
    read) shift; rd_dread "$@" ;;
    page) [ $# -eq 1 ] || usage; rd_dpage ;;
    ''|due|--stage) case ${1:-} in --stage) [ $# -eq 2 ] || usage; case $2 in ''|*[!0-9]*) usage ;; esac ;; *) [ $# -le 1 ] || usage ;; esac
      [ -n "$DSM" ] || return 0; rd_load || return 1; rd_dsn; rd_dord > "$TMPD/dso"
      case ${1:-} in '') awk -F'\t' '{ print "design " $1 " " $2 " " $4 " | " $5 }' "$TMPD/dso" ;; --stage) rd_dstage "$2" ;;
        due) awk -F'\t' '$4 == "open" { print $1 " " $2 " " ($10 == "" ? "-" : $10) " " ($11 == "" ? "-" : $11) }' "$TMPD/dso" | while IFS=' ' read -r _d1 _d2 _d3 _d4; do rd_dwhat "$_d1" "$_d2" "$_d3" "$_d4"; echo "design-due $_d1 $_d2 $DW"; done; ! pman "$H" || rd_dgo ;; esac ;;
    *) usage ;; esac; }
# Call-cost part 8 (§8.2 "Readiness"): a step's readiness (what rd_state prints, and its exit) is a part of the call (lib.sh dpon, the
# call's folder and its state: in GitHub auto the round's, from round.sh step to the end of next), worked out at most once between two
# writes: kept in $RDK/<step> (its exit, then its lines), reused by every read-only `ready` (due, --states, <step>) under the same state
# and code (dcode) and VID_ variables (dvars), and dropped with every part at any write. A step's state read by the walk or --states
# is kept as in the plan and not started (<step>.in), one --states skipped as started or not in the plan as such (<step>.out); so a
# `ready --states` whose every step is kept, and a `ready <step>` kept, need no rd_load. Each logged `worked|reused ready <step>` in
# the call's plog (and as lib.sh dplog, in VID_COUNT_D). Nothing kept outside a call's folder, at a home that is not the folder's top, or with VIDD_OFF
rd_kon() { RDK=''; [ -f "$LIBF" ] && [ -z "${VIDD_OFF:-}" ] && [ -e .git ] && [ "$(cd "$H" && pwd -P)" = "$(pwd -P)" ] || return 0
  RDK=$(HERE=${LIBF%/lib.sh}; . "$LIBF" && dpon && dcode && printf '%s/ready/%s\n' "$DPD" "$({ printf 'ready\n%s\n' "$VIDD_CODE"; dvars; } | git hash-object --stdin)") 2> /dev/null || RDK=''
  [ -z "$RDK" ] || mkdir -p "$RDK" 2> /dev/null || RDK=''; }
rd_kok() { case $1 in ''|.*|*/*|*[!A-Za-z0-9._-]*) return 1 ;; esac; [ -n "$RDK" ]; }
rd_klog() { printf '%s ready %s\n' "$1" "$2" >> "${RDK%/parts/ready/*}/plog" 2> /dev/null || :; [ -z "${VID_COUNT_D:-}" ] || printf 'part %s ready %s\n' "$1" "$2" >> "$VID_COUNT_D" 2> /dev/null || :; }
# rd_kst <step>: rd_state's lines and exit, the kept ones when there are; rd_kin <step> in|out: the step's filter kept
rd_kst() { if rd_kok "$1" && [ -f "$RDK/$1" ]; then { IFS= read -r _ke; cat; } < "$RDK/$1"; rd_klog reused "$1"; return "$_ke"; fi
  _ke=0; rd_state "$1" > "$TMPD/rks" || _ke=$?; cat "$TMPD/rks"
  if rd_kok "$1"; then case $_ke in 0|3) { echo "$_ke"; cat "$TMPD/rks"; } > "$RDK/.$1.$$" && mv -f "$RDK/.$1.$$" "$RDK/$1" 2> /dev/null || rm -f "$RDK/.$1.$$" ;; esac; rd_klog worked "$1"; fi
  return "$_ke"; }
rd_kin() { ! rd_kok "$1" || : > "$RDK/$1.$2" 2> /dev/null || :; }
# rd_blk: before ready due's walk, the steps of the plan that admission refuses for certain in GitHub auto, one a line, in one pass over
# the same files; rd_can answers no for them and asks the whole admission for every other step. It may only be stricter than trules: a
# step that started, an id of other characters than letters, digits, _ and -, and every step when a read failed (exit 1) are not named
# R12-SPEED part B: rule B in ticket mode refuses a step with a test no started step ever held while a step it builds on is closed with a
# test not settled (accepted, accepted by ruling, owed, paid, held, known limit), or not closed with a test not owed, paid, held or a
# known limit. The rule stands in plan.sh twice, in trules and in rd_blk: changed in both, or in neither
rd_blk() { ( tickets_mode && ! pman "$H" || exit 0
  TMPD=$(mktemp -d) || exit 1; trap 'rm -rf "$TMPD"' EXIT; load_plan && started && [ -f "$ADMEMO/load/ok" ] && [ -f "$ADMEMO/started/ok" ] || exit 1
  _hf=$H/.vid/tw/handed; [ -e "$_hf" ] || _hf=/dev/null   # its lines read as hand and trs read them, in the one awk, whose failure is known
  awk -F'\t' "$TOK"' function id(x) { return x ~ /^[A-Za-z0-9][A-Za-z0-9_-]*$/ }
    FILENAME == ARGV[1] { l = $0; if (l !~ /^(closed|row)[ \t]/) next; k = substr(l, 1, 1); sub(/^[a-z]+[ \t]+/, "", l); sub(/[ \t]*\|[ \t]*stand-in.*$/, "", l)
      if (k == "c") C[l] = 1; else { split(l, w, /[ \t]+/); S[w[1]] = w[2] } next }
    FILENAME == ARGV[2] { CH[$1] = 1; next } FILENAME == ARGV[3] { U[$0] = 1; next }
    $1 == "step" { O[++n] = $2; B[$2] = $5 }
    $1 == "row" { if (!($2 in CH)) NEW[$3] = 1; if (!ok(S[$2])) NS[$3] = 1; if (S[$2] !~ /^(owed|paid|held|known-limit)$/) NO[$3] = 1 }
    END { for (i = 1; i <= n; i++) { s = O[i]; if ((s in U) || !(s in NEW) || !id(s)) continue; m = split(B[s], b, " ")
      for (j = 1; j <= m; j++) if (id(b[j]) && ((b[j] in C) ? (b[j] in NS) : (b[j] in NO))) { print s; break } } }' "$_hf" "$TMPD/charged" "$TMPD/started" "$TMPD/parsed" ); }
# PD-22: ahead, read only, in GitHub auto: what the next stage could start beside the current one, tab-separated. `ahead <step> <name> <lane> <the parts it
# shares with a step of the current stage started and not closed, or -> <the steps it is built against a stand-in for, or ->`, a step of the next stage
# that rule B lets start (rd_blk's reading, each row read as new); `waits <step> <name> <lane> <the steps it builds on, not closed>`, one it does not; `now <step>`, a step of the
# current stage or an earlier one not started. Every other hold of its start is asked as ever, once the owner has said yes
ahead_() { ( H=$(home_of 2> /dev/null) || H=$(top); tickets_mode && ! pman "$H" || { echo 'ViD plan: refused — ahead is GitHub auto'"'"'s: in GitHub manual the publish move'"'"'s warnings say it' >&2; exit 1; }
  tmpd; ADMEMO=$TMPD/admemo; mkdir -p "$ADMEMO"; load_plan && started && : > "$ADMEMO/started/charged" && rd_blk > "$TMPD/rblk" || { echo 'ViD plan: refused — the plan could not be read' >&2; exit 1; }
  _c=$( cd "$H" && sh "${LIBF%/lib.sh}/stages.sh" current ) && ( cd "$H" && sh "${LIBF%/lib.sh}/planner.sh" steps ) > "$TMPD/pst" || { echo 'ViD plan: refused — the stages could not be read' >&2; exit 1; }
  _hf=$H/.vid/tw/handed; [ -e "$_hf" ] || _hf=/dev/null
  awk -F'\t' -v c="$_c" "$AHM"' FILENAME == ARGV[1] { if ($0 ~ /^closed /) { sub(/^closed +/, ""); sub(/ *[|].*/, ""); CL[$0] = 1 } next } FILENAME == ARGV[2] { X[$0] = 1; next } FILENAME == ARGV[3] { U[$0] = 1; next }
    FILENAME == ARGV[4] { if ($0 !~ /^[ \t]*step[ \t]/) next; n = split($0, f, "|"); s = f[1]; gsub(/^[ \t]*step[ \t]+|[ \t]+$/, "", s); for (i = 2; i <= n; i++) if (sub(/^[ \t]*fakes:[ \t]*/, "", f[i])) { gsub(/[ \t]+$/, "", f[i]); FK[s] = f[i] } next }
    { O[++k] = $1; NM[$1] = $2; G[$1] = $3; B[$1] = $5; M[$1] = $7; LN[$1] = ($9 == "" ? "-" : $9) }
    END { for (i = 1; i <= k; i++) { s = O[i]; if ((s in U) || G[s] !~ /^[0-9]+$/) continue; if (G[s] + 0 <= c + 0) { print "now\t" s; continue } if (G[s] + 0 != c + 1) continue
        if (s in X) { w = ""; n = split(B[s], b, /[ ,]+/); for (j = 1; j <= n; j++) if ((b[j] in G) && !(b[j] in CL)) w = w (w == "" ? "" : " ") b[j]; print "waits\t" s "\t" NM[s] "\t" LN[s] "\t" (w == "" ? "-" : w); continue }
        h = ""; for (j = 1; j <= k; j++) { t = O[j]; if (G[t] + 0 <= c + 0 && (t in U) && !(t in CL)) { m = both(M[s], M[t]); if (m != "") h = h (h == "" ? "" : ", ") m " with " t } }
        print "ahead\t" s "\t" NM[s] "\t" LN[s] "\t" (h == "" ? "-" : h) "\t" ((s in FK) ? FK[s] : "-") } }' "$_hf" "$TMPD/rblk" "$TMPD/started" "$TMPD/block" "$TMPD/pst" ); }
# AHM: the awk function both(<modules>, <modules>): the parts two steps share, joined by "and"
AHM='function both(a, b,   n, i, x, r) { n = split(a, x, /[ ,]+/); r = ""; b = " " b " "; gsub(/,/, " ", b); for (i = 1; i <= n; i++) if (x[i] != "" && index(b, " " x[i] " ")) r = r (r == "" ? "" : " and ") x[i]; return r }'
# rd_allwait <step>: no ticket of it is owed yet, by writer.sh's allwait: each row waits for the owner (its test owed: owner-decision), is a
# limit, for later or for the record, or is a known limit, and one at least waits. planner.sh's rows are read only for a step with a waiting row
rd_allwait() { rd_rows "$1" > "$TMPD/awr"; awk -F'\t' 'FILENAME == ARGV[1] { R[$1] = 1; next } ($1 in R) && /[|][ \t]*owed:[ \t]*owner-decision/ { f = 1 } END { exit !f }' "$TMPD/awr" "$TMPD/ri" || return 1
  [ -f "$TMPD/awp" ] || ( cd "$H" && sh "${LIBF%/lib.sh}/planner.sh" rows ) < /dev/null > "$TMPD/awp" 2> /dev/null || { rm -f "$TMPD/awp"; return 1; }; _hf=$H/.vid/tw/handed; [ -f "$_hf" ] || _hf=/dev/null
  awk -F'\t' -v HF="$_hf" 'BEGIN { while ((getline l < HF) > 0) { split(l, x, /[ \t]+/); if (x[1] == "row") S[x[2]] = x[3] } } FILENAME == ARGV[1] { R[$1] = 1; next } /^#/ || $2 != "row" || !($1 in R) { next }
    $11 ~ /(^| · )test: owed:[ \t]*owner-decision/ { w = 1; next } $6 ~ /^(limit|later|record)$/ || S[$1] == "known-limit" { next } { o = 1 } END { exit !(w && !o) }' "$TMPD/awr" "$TMPD/awp"; }
ready_() {
  H=$(home_of 2> /dev/null) || H=$(top); RDK=''; case ${2:-} in read|settle) ;; *) rd_kon ;; esac   # a read or a settle writes: kept nothing
  if [ -n "$RDK" ] && [ "$1" = --states ] && [ $# -gt 1 ]; then _ka=1; shift; for _s in "$@"; do rd_kok "$_s" && { [ -f "$RDK/$_s.out" ] || { [ -f "$RDK/$_s.in" ] && [ -f "$RDK/$_s" ]; }; } || { _ka=''; break; }; done
    if [ -n "$_ka" ]; then tmpd; for _s in "$@"; do [ -f "$RDK/$_s.in" ] || continue; _e=0; rd_kst "$_s" > "$TMPD/rso" || _e=$?; awk -v s="$_s" -v e="$_e" '{ print "state\t" s "\t" e "\t" $0 }' "$TMPD/rso"; done; return 0; fi
    set -- --states "$@"; fi
  if [ -n "$RDK" ] && [ $# -eq 1 ] && [ "$1" != due ] && [ "$1" != --states ] && rd_kok "$1" && [ -f "$RDK/$1" ]; then tmpd; rd_kst "$1"; return $?; fi
  rd_load || return 1
  # BL-B2 R5: with --states, each step walked (and each named the walk did not reach, in the plan and not started) as `state<TAB><step><TAB>
  # <exit><TAB><line>` a line of what ready <step> prints, then the ready-due lines: one rd_load for a round step's every read.
  # The steps due: first, always, each not ready that the admission would let start now (admit_step as `admit` judges it, DRY, the
  # readiness aside: rd_can), then the first 3 others not ready, in plan order. The walk goes on past those 3 only to a step the
  # admission lets start; the admissions of one call share their reads of the stage scope and the plan's rows (amemo)
  rd_sl() { echo "$1" >> "$TMPD/rwk"; rd_kin "$1" in; _e=0; rd_kst "$1" > "$TMPD/rso" || _e=$?; awk -v s="$1" -v e="$_e" '{ print "state\t" s "\t" e "\t" $0 }' "$TMPD/rso"; return "$_e"; }
  # AC-4: --states <step>…, the state lines of the steps named alone (in the recorded plan, not started), with no walk: one rd_load
  # for round.sh next's every read
  if [ "$1" = --states ]; then shift; for _s in "$@"; do if grep -qxF -- "$_s" "$TMPD/rst" || ! rd_has "$_s"; then rd_kin "$_s" out; else rd_sl "$_s" || :; fi; done; return 0; fi
  if [ "$1" = due ]; then shift; _st=''; [ "${1:-}" != --states ] || { _st=1; shift; }; [ -n "$_st" ] || [ $# -eq 0 ] || usage; _n=0; _h=''; : > "$TMPD/rdue"; : > "$TMPD/rdf"; : > "$TMPD/rwk"
    ADMEMO=$TMPD/admemo; mkdir -p "$ADMEMO"; rd_blk > "$TMPD/rblk" 2> /dev/null || : > "$TMPD/rblk"
    rd_can() { ! grep -qxF -- "$1" "$TMPD/rblk" || return 1; ( TMPD=$(mktemp -d); trap 'rm -rf "$TMPD"' EXIT; DRY=yes; GIT_OPTIONAL_LOCKS=0; export GIT_OPTIONAL_LOCKS; admit_step "$1" HEAD ) > /dev/null 2>&1; }
    rd_walk() { if [ -n "$_st" ]; then rd_sl "$1"; else rd_kin "$1" in; rd_kst "$1" > "$TMPD/rso"; fi; }
    # FLOW-WAITS-SPEC.md (D1): _h, a step that could start now still owes a read or a settlement of ViD's, by round.sh's test of its lines: the others wait
    rd_first() { echo "ready-due $1" >> "$TMPD/rdf"; ! grep -qvE '^(waiting |open [^ ]+:[0-9]+ design( |$))' "$TMPD/rso" || _h=1; }
    for _s in $(awk -F'\t' '$1 == "step" { print $2 }' "$TMPD/rp"); do grep -qxF "$_s" "$TMPD/rst" && continue
      ! rd_allwait "$_s" || continue
      if [ "$_n" -lt 3 ]; then rd_walk "$_s" && continue; if rd_can "$_s"; then rd_first "$_s"; else echo "ready-due $_s" >> "$TMPD/rdue"; _n=$((_n + 1)); fi
      else rd_can "$_s" || continue; rd_walk "$_s" || rd_first "$_s"; fi; done
    [ -z "$_st" ] || for _s in "$@"; do grep -qxF -- "$_s" "$TMPD/rwk" && continue; if grep -qxF -- "$_s" "$TMPD/rst" || ! rd_has "$_s"; then rd_kin "$_s" out; else rd_sl "$_s" || :; fi; done
    cat "$TMPD/rdf"; [ -n "$_h" ] || cat "$TMPD/rdue"; return 0; fi
  rd_has "$1" || { [ "${2:-}" = settle ] && rd_isd "$1" "${3:-}"; } || { echo "ViD plan: refused — no step $1 in the recorded plan $RPH" >&2; return 1; }   # a mark outlives its step
  case "${2:-}" in
    '') [ $# -eq 1 ] || usage; rd_kst "$1"; return $? ;;
    settled) [ $# -eq 2 ] || usage; rd_settled "$1"; return $? ;;
    read) [ $# -eq 3 ] || usage; rd_read "$1" "$3"; return $? ;;
    settle) [ $# -ge 5 ] || usage; if [ "$4" = none ]; then [ $# -eq 5 ] || usage; rd_settle "$1" "$3" none - "$5"; else [ $# -eq 6 ] || usage; rd_settle "$1" "$3" "$4" "$5" "$6"; fi; return $? ;;
    *) usage ;;
  esac
}

# the testing strategy, part K (the header): the record of what a later step shows
# lt_key <row>:<parts>: the same, its parts each once, failures before cases, by number; refused in any other form
lt_key() { printf '%s\n' "$1" | awk '{ p = index($0, ":"); r = substr($0, 1, p - 1); x = substr($0, p + 1); gsub(/[ \t,]/, "", x); if (p < 2 || r !~ /^[A-Z][A-Z0-9]*-[0-9]+$/ || x == "") exit 1
    while (x != "") { if (!match(x, /^(\([0-9]+\)|\[[0-9]+\])/)) exit 1; t = substr(x, 1, RLENGTH); x = substr(x, RLENGTH + 1); k = (t ~ /^\(/) ? "(" : "["; v = substr(t, 2) + 0; if (!((k, v) in S)) { S[k, v] = 1; if (v > m) m = v } }
    o = ""; for (i = 0; i <= m; i++) if (("(", i) in S) o = o "(" i ")"; for (i = 0; i <= m; i++) if (("[", i) in S) o = o "[" i "]"; print r ":" o; ok = 1 } END { exit !ok }' || { echo "ViD plan: refused — '$1' is no <row>:<parts>, as ROW-7:(2) or ROW-7:[3]" >&2; return 1; }; }
# lt_words: the parts of every row of the inventory on stdin, a line each, `<row> TAB <part> TAB <its words>`: failures `Fails if (1) …; (2) …`
# (a journey has none), cases `cases: [1] …; [2] …`. lt_has <row>: one row's, from the inventory read now
lt_words() { awk -F'|' 'function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function w(p, x) { gsub(/[ \t]+/, " ", x); x = tr(x); sub(/[ .;,]+$/, "", x); if (!((k, p) in S)) { S[k, p] = 1; print k "\t" p "\t" x } }
    /^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } !b { next } { k = tr($1); if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) k = tr($2); if (k in D) next; D[k] = 1 }
    { if (k ~ /^ROW-/ && tr($2) != "journey" && match(tolower($6), /fails if[ \t]+\(1\) /)) { x = substr($6, RSTART + RLENGTH); n = 1; while (q = index(x, "; (" (n + 1) ") ")) { w("(" n ")", substr(x, 1, q - 1)); n++; x = substr(x, q + 4 + length(n)) } w("(" n ")", x) }
      for (i = 2; i <= NF; i++) { x = tr($i); if (x !~ /^cases:/) continue; sub(/^cases:/, "", x); m = split(x, p, ";"); for (q = 1; q <= m; q++) { x = tr(p[q]); if (match(x, /^\[[0-9]+\]/)) w(substr(x, 1, RLENGTH), substr(x, RLENGTH + 1)) } } }'; }
lt_has() { tinv | lt_words | awk -F'\t' -v r="$1" '$1 == r { print $2 }'; }
# lt_follow: the record with its parts numbered as in the inventory read now, into $TMPD/ltn, changing nothing: a part gone ends there (its
# item too, with no other), one whose words stand under another number of its row takes that number, one only reworded stays; each said in
# a line of $TMPD/lts. The inventory they were numbered by is .vid/plan/later-at's (a git blob), or, with none, the one the newest
# recorded plan was made with: its decision's commit, in GitHub manual the version the team had then. lt_took: that record and $TMPD/lti, the
# inventory's blob, put on file, and the lines said
lt_follow() { _lf=$H/.vid/plan/later; : > "$TMPD/lts"; : > "$TMPD/ltn"; _lc=''; ! pman "$H" || _lc=$(lmode "$H" applied)
  if [ -n "$_lc" ]; then git -C "$H" rev-parse -q --verify "$_lc:./INVENTORY.md"; else ( cd "$H" && git hash-object -w INVENTORY.md ); fi > "$TMPD/lti" 2> /dev/null || : > "$TMPD/lti"
  [ -s "$_lf" ] || return 0; cp "$_lf" "$TMPD/ltn"; _lw=$(cat "$H/.vid/plan/later-at" 2> /dev/null || :)
  if [ -z "$_lw" ]; then _lq=$(events plan-change | tail -n 1); if [ -n "$_lc" ]; then _lc=$(lmode "$H" appliedat "$(evkv "$_lq" at)")
    else _lc=$(sed -n 's/^commit=//p' "$H/.vid/plans/decisions/$(evkv "$_lq" decision).why" 2> /dev/null); fi; [ -z "$_lc" ] || _lw=$(git -C "$H" rev-parse -q --verify "$_lc:./INVENTORY.md" 2> /dev/null || :); fi
  [ -n "$_lw" ] && [ -s "$TMPD/lti" ] && [ "$_lw" != "$(cat "$TMPD/lti")" ] && git -C "$H" show "$_lw" > "$TMPD/lto" 2> /dev/null || return 0
  lt_words < "$TMPD/lto" > "$TMPD/ltow"; tinv | lt_words > "$TMPD/ltnw"
  awk -F'\t' -v OFS='\t' -v SF="$TMPD/lts" 'function same(a, b) { return tolower(a) == tolower(b) }
    FILENAME == ARGV[1] { O[$1, $2] = $3; OP[$1, ++on[$1]] = $2; next } FILENAME == ARGV[2] { N[$1, $2] = $3; NP[$1, ++nn[$1]] = $2; next }
    { r = $1; x = $2; g = t = ""; m = 0; split("", K); if (!(r in nn) && !(r in on)) { print; next }
      while (match(x, /\([0-9]+\)|\[[0-9]+\]/)) { p = substr(x, RSTART, RLENGTH); x = substr(x, RSTART + RLENGTH); c = substr(p, 1, 1); q = p; v = substr(p, 2) + 0; if (v > m) m = v
        if (((r, p) in O) && !(((r, p) in N) && same(O[r, p], N[r, p]))) { q = ""; for (i = 1; i <= nn[r] && q == ""; i++) if (substr(NP[r, i], 1, 1) == c && same(N[r, NP[r, i]], O[r, p])) q = NP[r, i]
          if (q != "") t = t "; " r " " p " is " q " now, its words the same"
          else if ((r, p) in N) { q = p; for (i = 1; i <= on[r]; i++) if (OP[r, i] != p && substr(OP[r, i], 1, 1) == c && same(O[r, OP[r, i]], N[r, p])) q = ""; if (q != "") t = t "; " r " " p " has other words now, and keeps its place: " N[r, p] }
          if (q == "") { g = g p; continue } }
        v = substr(q, 2) + 0; if (v > m) m = v; K[q] = 1 }
      if (!(r in nn)) { print; next } o = ""; for (i = 0; i <= m; i++) if (("(" i ")") in K) o = o "(" i ")"; for (i = 0; i <= m; i++) if (("[" i "]") in K) o = o "[" i "]"
      if (g != "") t = t "; " r " no longer has " g (o == "" ? ", so nothing of it is left to be shown by " $3 : ""); if (t != "") print substr(t, 3) > SF; if (o != "") { $2 = o; print } }' "$TMPD/ltow" "$TMPD/ltnw" "$_lf" > "$TMPD/ltn"; }
lt_took() { [ ! -f "$_lf" ] || { cp "$TMPD/ltn" "$_lf.tmp" && mv "$_lf.tmp" "$_lf"; } || return 1; [ ! -s "$TMPD/lti" ] || { mkdir -p "$H/.vid/plan" && cp "$TMPD/lti" "$H/.vid/plan/later-at"; } || return 1; sed 's/^/ViD plan: shown later — /' "$TMPD/lts"; }
# lt_put <awk program> [<file read first>]: the record through it, put in one rename
lt_put() { _lf=$H/.vid/plan/later; mkdir -p "$H/.vid/plan" && touch "$_lf" && R=${LR:-} P=${LP:-} TO=${LT:-} ST=${LS:-} WY=${LW:-} EV=${LE:-} awk -F'\t' -v OFS='\t' 'BEGIN { R = ENVIRON["R"]; P = ENVIRON["P"]; TO = ENVIRON["TO"]; ST = ENVIRON["ST"]; WY = ENVIRON["WY"]; EV = ENVIRON["EV"] } '"$1" ${2:+"$2"} "$_lf" > "$_lf.tmp" && mv "$_lf.tmp" "$_lf"; }
lt_ref() { echo "ViD plan: refused — $*" >&2; return 1; }
lt_line() { printf '%s' "$1" | tr '\t\n' '  ' | sed 's/^ *//; s/ *$//'; }
later_() {
  H=$(home_of 2> /dev/null) || H=$(top); tmpd; tickets_mode || { lt_ref 'what a later step shows is on record in ticket mode alone'; return 1; }
  _lv=${1:-}; [ $# -ge 1 ] || usage
  if [ "$_lv" = list ]; then shift; _ls=''; _ln=''; while [ $# -ge 2 ]; do case $1 in --step) _ls=$2 ;; --stage) _ln=$2 ;; *) usage ;; esac; shift 2; done; [ $# -eq 0 ] || usage
    [ -s "$H/.vid/plan/later" ] || return 0; : > "$TMPD/lst"
    [ -z "$_ln" ] || ( cd "$H" && sh "${LIBF%/lib.sh}/planner.sh" steps ) > "$TMPD/lst" 2> "$TMPD/lste" || { lt_ref "the plan's steps cannot be read (checks/planner.sh steps): $(head -n 1 "$TMPD/lste")"; return 1; }
    awk -F'\t' -v s="$_ls" -v n="$_ln" 'FILENAME == ARGV[1] { G[$1] = $3; next } (s == "" || $3 == s) && (n == "" || (($3 in G) ? G[$3] == n : $4 == "open"))' "$TMPD/lst" "$H/.vid/plan/later"; return 0; fi
  if [ "$_lv" = follow ]; then [ $# -eq 1 ] || usage; [ -s "$H/.vid/plan/later" ] && invread || return 0; lt_follow && lt_took; return $?; fi
  case $_lv in ruled) [ $# -eq 4 ] && [ "$3" = --words ] || usage; LE=$(lt_line "$4"); [ -n "$LE" ] || { lt_ref "a part is given up in the owner's words alone"; return 1; }; LE="the owner: $LE"; LS=ruled; _lk=$2 ;;
    shown) [ $# -eq 3 ] && [ -n "$3" ] || usage; LE=$(lt_line "$3"); LS=shown; _lk=$2 ;; *) LS=''; _lk=$_lv ;; esac
  _lk=$(lt_key "$_lk") || return 1; LR=${_lk%%:*}; LP=${_lk#*:}
  if [ -n "$LS" ]; then
    [ "$LS" = ruled ] || ! awk -F'\t' -v r="$LR" -v p="$LP" '$1 == r && $2 == p && $4 == "shown" { f = 1 } END { exit !f }' "$H/.vid/plan/later" 2> /dev/null || return 0   # a decision read again at its head
    awk -F'\t' -v r="$LR" -v p="$LP" '$1 == r && $2 == p && $4 == "open" { f = 1 } END { exit !f }' "$H/.vid/plan/later" 2> /dev/null || { lt_ref ".vid/plan/later holds no open $_lk"; return 1; }
    lt_put '$1 == R && $2 == P && $4 == "open" { $4 = ST; $6 = EV } { print }' || return 1; echo "ViD plan: $LR $LP $LS — $LE"; return 0; fi
  [ $# -ge 3 ] || usage; LT=$2; LW=$(lt_line "$3"); shift 3; _lb=''; if [ $# -gt 0 ]; then [ $# -eq 2 ] && [ "$1" = --block ] && [ -f "$2" ] || usage; _lb=$2; fi
  [ -n "$LW" ] || { lt_ref 'the reason has no words'; return 1; }
  ! invread || { lt_follow && lt_took; } || return 1   # its parts, and the others', by the inventory read now
  lt_has "$LR" > "$TMPD/lh"; printf '%s\n' "$LP" | sed 's/\([])]\)/\1 /g' | tr ' ' '\n' | grep . > "$TMPD/lp"
  _lx=$(grep -vxF -f "$TMPD/lh" "$TMPD/lp" | paste -sd ' ' -); [ -s "$TMPD/lh" ] || _lx=$(paste -sd ' ' "$TMPD/lp")
  [ -z "$_lx" ] || { lt_ref "$LR has no $_lx: $(if [ -s "$TMPD/lh" ]; then echo "its parts are $(paste -sd ' ' "$TMPD/lh")"; else echo 'the inventory gives it no numbered failure or case'; fi)"; return 1; }
  # the parts of its other items; an item neither shown nor given up that names these very parts is given another end
  awk -F'\t' -v r="$LR" -v p="$LP" '$1 == r && !($2 == p && $4 ~ /^(open|carried)$/) { print $2 }' "$H/.vid/plan/later" 2> /dev/null | sed 's/\([])]\)/\1 /g' | tr ' ' '\n' | grep . > "$TMPD/lo"
  _lx=$(grep -xF -f "$TMPD/lo" "$TMPD/lp" | paste -sd ' ' -); [ ! -s "$TMPD/lo" ] || [ -z "$_lx" ] || { lt_ref "$LR $_lx is in another item already: $(awk -F'\t' -v r="$LR" '$1 == r { printf "%s%s %s, %s", (n++ ? "; " : ""), $2, $4, $3 }' "$H/.vid/plan/later")"; return 1; }
  cat "$TMPD/lo" "$TMPD/lp" | sort -u > "$TMPD/la"; grep -vxF -f "$TMPD/la" "$TMPD/lh" > /dev/null || { lt_ref "that is all $LR has: move the row to the step that can show it (sh checks/plan.sh change rows …)"; return 1; }
  if [ -n "$_lb" ]; then tinvids > "$TMPD/inv"; parse_block "$_lb" "$TMPD/inv" > "$TMPD/parsed" || { lt_ref "the plan of $_lb does not hold: $(sed -n 's/^ERR\t//p' "$TMPD/parsed" | head -n 1)"; return 1; }; else load_plan || return 1; fi
  if awk -F'\t' -v s="$LT" '$1 == "step" && $2 == s { f = 1 } END { exit !f }' "$TMPD/parsed"; then LS=open
    _lo=$(awk -F'\t' -v r="$LR" '$1 == "row" && $2 == r { print $3; exit }' "$TMPD/parsed"); [ -n "$_lo" ] || { lt_ref "$LR stands in no step of the plan"; return 1; }
    awk -F'\t' -v s="$LT" -v o="$_lo" '$1 == "step" { B[$2] = $5 } END { q[1] = s; n = 1; for (i = 1; i <= n; i++) { m = split(B[q[i]], b, " "); for (j = 1; j <= m; j++) { if (b[j] == o) exit 0; if (!(b[j] in D)) { D[b[j]] = 1; q[++n] = b[j] } } } exit 1 }' "$TMPD/parsed" ||
      { lt_ref "$LT does not build on $_lo, the step of $LR, directly or through others, so it does not hold what $LR needs"; return 1; }
    ! hand closed 2> /dev/null | grep -qxF -- "$LT" || { lt_ref "$LT is closed: it has no ticket left to decide"; return 1; }
    awk -v s="$LT" -v A="$H/.vid/decide/accepted-at" 'BEGIN { while ((getline l < A) > 0) { split(l, x, " "); D[x[2]] = 1 } } $1 == "withdrawn" { delete P[$2]; next }
      $1 == "published" { k = t = ""; for (i = 3; i <= NF; i++) { if ($i ~ /^kind=/) k = substr($i, 6); if ($i ~ /^step=/) t = substr($i, 6) } if (t == s && k ~ /^(step|skeleton)$/) P[$2] = 1 } END { for (n in P) { c++; if (!(n in D)) f = 1 } exit (c && !f) }' "$H/.vid/tw/log" 2> /dev/null || [ ! -f "$H/.vid/tw/log" ] ||
      { lt_ref "$LT has no ticket left to decide: each of its tickets is accepted"; return 1; }
  else
    git -C "$H" show HEAD:./INVENTORY.md 2> /dev/null | awk -F'|' -v t="$LT" '/^```vid-inventory/ { b = 1; next } /^```/ { b = 0 } b { k = $1; gsub(/^[ \t]+|[ \t]+$/, "", k); if (k == t && $0 ~ /[|][ \t]*[Oo][Ww][Ee][Dd]:[ \t]*paid by \/vid deploy gate [123]/) f = 1 } END { exit !f }' && [ "$LT" != "$LR" ] ||
      { lt_ref "$LT is neither a step of the plan nor a deploy-owed row of INVENTORY.md at HEAD"; return 1; }; LS=carried; fi
  LE=-; lt_put '$1 == R && $2 == P && $4 ~ /^(open|carried)$/ { next } { print } END { print R, P, TO, ST, WY, EV }' || return 1; echo "ViD plan: $LR $LP $LS — $LT"
}

case "${1:-}" in
  later) shift; later_ "$@"; exit $? ;;
  args)   # FIX-BATCH-T3 (F-35): decide_args read only, as change runs it, the block given standing for RUN-STATE's
    shift; BLK=''; TRIG=''; EVID=''; EXPECT=''; ALTS=''; ARGERR=''
    while [ $# -gt 0 ]; do
      case "$1" in
        --block|--trigger|--evidence|--expect|--alternatives)
          if [ $# -lt 2 ]; then ARGERR="$1 has no value"; shift; continue; fi
          case "$1" in --block) BLK=$2 ;; --trigger) TRIG=$2 ;; --evidence) EVID=$2 ;; --expect) EXPECT=$2 ;; --alternatives) ALTS=$2 ;; esac
          shift 2 ;;
        *) ARGERR="'$1' is no argument of plan.sh args"; shift ;;
      esac
    done
    [ -n "$BLK" ] && [ -f "$BLK" ] || usage
    H=$(home_of 2>/dev/null) || H=$(top)
    # the block as change reads it once the landing has put it in RUN-STATE's plan fence (land.sh pchange): through block()
    tmpd; { printf '## The plan\n\n```vid-plan\n'; cat "$BLK"; printf '```\n'; } > "$TMPD/rs"; block "$TMPD/rs" > "$TMPD/block"
    PREV=$(events plan-change | tail -n 1 | awk "$AWKAT"' { print kv("hash") }'); PREV=${PREV:-none}
    decide_args; exit $? ;;
  gate)
    H=$(home_of); _hrc=$?
    case "$_hrc" in
      0) ;;
      3) printf 'off ambiguous — %s live develop runs among this repository'"'"'s checkouts (%s); record this checkout'"'"'s home first: sh checks/plan.sh home --brief <your brief file>\n' "$(printf '%s\n' "$H" | grep -c .)" "$(printf '%s\n' "$H" | paste -sd ',' - | sed 's/,/, /g')"; exit 3 ;;
      *) echo 'off no run here — neither .vid/RUN-STATE.md nor .vid/home, and no live run among the repository'"'"'s checkouts'; exit 1 ;;
    esac
    if WHY=$(gate_at "$H"); then printf 'on %s\n' "$H"; exit 0; fi
    # v0.26.10.3 (R8): a stopped run still owns its live agents — a checkout other than the home, its branch bound to a
    # live agent or an unfinished Codex job of that run, reads the gate on; the home itself, and a checkout with only a
    # .vid/home path, read it off; a complete run, or one whose develop stage ended, is off everywhere
    if [ "$(cd "$(top)" && pwd -P)" != "$(cd "$H" && pwd -P)" ] && gate_at "$H" stopped > /dev/null 2>&1 && bound_here "$H"; then printf 'on %s\n' "$H"; exit 0; fi
    printf 'off %s\n' "$WHY"; exit 1 ;;
  home-of)
    H=$(home_of); _hrc=$?
    case "$_hrc" in
      0) printf '%s\n' "$H"; exit 0 ;;
      3) printf 'ambiguous — %s live develop runs among this repository'"'"'s checkouts (%s); record this checkout'"'"'s home first: sh checks/plan.sh home --brief <your brief file>\n' "$(printf '%s\n' "$H" | grep -c .)" "$(printf '%s\n' "$H" | paste -sd ',' - | sed 's/,/, /g')"; exit 3 ;;
      *) echo 'no home — neither .vid/RUN-STATE.md nor .vid/home, and no live run among the repository'"'"'s checkouts'; exit 1 ;;
    esac ;;
  guard)
    [ "${2:-}" = --paths ] && [ "${3:-}" = - ] || usage
    guard; exit $? ;;
  run-start)
    H=$(home_of 2>/dev/null) && [ "$(printf '%s\n' "$H" | grep -c .)" -eq 1 ] || H=$(top)
    [ -f "$H/.vid/metrics-events" ] || exit 1
    stage_order "$H/.vid/metrics-events" | awk -F'\t' '$3 != "stage" { next } $4 != "develop" && $5 == "start" || $4 == "develop" && $5 == "end" { p = ""; next } $4 == "develop" && $5 == "start" && p == "" { p = $1 "\t" $2 } END { if (p == "") exit 1; print p }'
    exit $? ;;
  home)
    [ "${2:-}" = --brief ] && [ -n "${3:-}" ] || usage
    [ -f "$3" ] || { echo "ViD plan: refused — no brief at $3" >&2; exit 1; }
    H=$(cd "$(dirname "$3")" && git rev-parse --show-toplevel 2>/dev/null) || { echo "ViD plan: refused — $3 is in no git worktree" >&2; exit 1; }
    [ -f "$H/.vid/RUN-STATE.md" ] || { echo "ViD plan: refused — the brief's worktree ($H) holds no .vid/RUN-STATE.md; the home is the worktree that holds the run" >&2; exit 1; }
    T=$(top)
    if [ "$(cd "$T" && pwd -P)" = "$(cd "$H" && pwd -P)" ]; then echo "ViD plan: this worktree is the run's home ($H) — nothing to record"; exit 0; fi
    mkdir -p "$T/.vid"; printf '%s\n' "$H" > "$T/.vid/home"
    echo "ViD plan: home $H recorded in $T/.vid/home — receipts, events and amendments land there"
    exit 0 ;;
  check)
    need_gate 'the plan check'
    LANECHK=1; load_plan || exit 1
    _bfn=''
    if [ "$(strat)" = breadth-first ]; then breadth_checks || exit 1; _bfn=" · breadth first: $(awk -F'\t' '$1 == "step" && $7 == "hardening"' "$TMPD/parsed" | grep -c . || true) hardening steps, $(cut -f1 "$TMPD/prot" | sort -u | grep -c . || true) protected rows"; fi
    echo "ViD plan: ok — hash $PLANHASH, $(grep -c '^step	' "$TMPD/parsed") steps, $(grep -c '^row	' "$TMPD/parsed") rows$_bfn"
    exit 0 ;;
  strategy)
    # v0.9.7.2 (3.1, R1): the owner's strategy, in the owner's words
    [ $# -ge 2 ] || usage
    SS=$2; shift 2; SBY=''; SW=''
    while [ $# -gt 0 ]; do
      case "$1" in --by|--words) [ $# -ge 2 ] || usage; if [ "$1" = --by ]; then SBY=$2; else SW=$2; fi; shift 2 ;; *) usage ;; esac
    done
    case "$SS" in depth-first|breadth-first) ;; *) usage ;; esac
    if [ "$SBY" != owner ] || [ -z "$(printf '%s' "$SW" | tr -d '[:space:]')" ]; then
      echo "ViD plan: refused — the strategy is the owner's choice: --by owner --words \"<the owner's words, verbatim>\"." >&2; exit 1; fi
    need_gate 'the strategy'
    tmpd
    if [ "$SS" = breadth-first ]; then
      block "$H/.vid/RUN-STATE.md" > "$TMPD/b0"
      if [ -s "$TMPD/b0" ]; then
        LANECHK=1; load_plan || exit 1
        breadth_checks || { echo 'ViD plan: the strategy is unchanged.' >&2; exit 1; }
      fi
    fi
    _dd="$H/.vid/plans/decisions"; mkdir -p "$_dd"
    DID="$(date -u '+%Y%m%dT%H%M%SZ')-strategy"
    if [ -e "$_dd/$DID.why" ]; then _k=2; while [ -e "$_dd/$DID-$_k.why" ]; do _k=$((_k + 1)); done; DID="$DID-$_k"; fi
    { printf 'id=%s\nat=%s\nresult=accepted\nwhat=strategy\nset=%s\nby=owner\ncommit=%s\nwords:\n' "$DID" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$SS" "$(git rev-parse --short=12 HEAD 2>/dev/null || echo none)"
      printf '%s\n' "$SW"; } > "$_dd/$DID.why.tmp" && mv "$_dd/$DID.why.tmp" "$_dd/$DID.why"
    RSF="$H/.vid/RUN-STATE.md"
    if grep -q '^strategy:' "$RSF"; then awk -v n="strategy: $SS" '/^strategy:/ && !d { print n; d = 1; next } { print }' "$RSF" > "$RSF.tmp"
    else awk -v n="strategy: $SS" '{ print } /^plan:/ && !d { print n; d = 1 }' "$RSF" > "$RSF.tmp"; grep -q '^strategy:' "$RSF.tmp" || { cat "$RSF"; echo "strategy: $SS"; } > "$RSF.tmp"; fi
    cat "$RSF.tmp" > "$RSF"; rm -f "$RSF.tmp"
    printf 'strategy set=%s by=owner decision=%s at=%s\n' "$SS" "$DID" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> "$H/.vid/metrics-events"
    echo "ViD plan: strategy $SS, set by the owner — decision $DID (.vid/plans/decisions/$DID.why)"
    exit 0 ;;
  ready) shift; [ $# -ge 1 ] || usage; ready_ "$@"; exit $? ;;   # FP-P3 R7.2: readiness before a step's first ticket
  designs) shift; designs_ "$@"; exit $? ;;   # TECH-DESIGN: the parts marked as needing a technical design
  warnings) shift; [ $# -ge 1 ] || usage; warnings_ "$@"; exit $? ;;   # GM-4 K9 (J2): read only, GM M12's publish warnings
  ahead) [ $# -eq 1 ] || usage; ahead_; exit $? ;;   # PD-22: read only, what the next stage could start now
  canon) canon; exit 0 ;;   # 0.26.10.29.2 (R1): stdin's plan block in the admission's canonical form, for planner.sh's ratified, shared not copied
  parse)
    if [ -n "${2:-}" ]; then parse_block "$2" ''; exit $?; fi
    need_gate 'parsing the plan'; load_plan || exit 1; cat "$TMPD/parsed"; exit 0 ;;
  redstamp)
    [ "${2:-}" = --staged ] || usage
    G=$(sh "$0" gate 2>/dev/null); _grc=$?
    [ "$_grc" -eq 3 ] && { echo "ViD plan: refused — ${G#off } — the red-stamp check cannot tell which run this checkout belongs to." >&2; exit 1; }
    case "$G" in 'on '*) H=${G#on } ;; 'off no run here'*) exit 0 ;; *) echo "ViD plan: note — ${G#off } — the red-stamp check is off."; exit 0 ;; esac
    tmpd
    stamps() { git show "$1INVENTORY.md" 2>/dev/null | sed -n '/^```vid-inventory/,/^```$/p' | awk -F'|' '$1 ~ /^[[:space:]]*ROW-/ { id = $1; gsub(/^[ \t]+|[ \t]+$/, "", id)
        for (i = 2; i <= NF; i++) { f = $i; gsub(/^[ \t]+|[ \t]+$/, "", f); if (f ~ /^proved-red:/) { sub(/^proved-red:[ \t]*/, "", f); print id "\t" f } } }'; }
    stamps HEAD: > "$TMPD/old"; stamps : > "$TMPD/new"
    awk -F'\t' 'FILENAME == ARGV[1] { O[$0] = 1; next } !($0 in O) { print $1 }' "$TMPD/old" "$TMPD/new" | sort -u > "$TMPD/stamped"
    [ -s "$TMPD/stamped" ] || exit 0
    RD="$H/.vid/ledger-results"; BAD=''
    for id in $(cat "$TMPD/stamped"); do
      l=$(events red-observed | awk "$AWKAT"' kv("row") == "'"$id"'"' | tail -n 1)
      if [ -z "$l" ]; then BAD="$BAD
    $id: no red-observed event names it — record the red you observed first: sh checks/event.sh 'red-observed row=$id report=<receipt> case=<case id> assertion=\"<the failing assertion>\"'"; continue; fi
      rp=$(evkv "$l" report); cs=$(evkv "$l" case)
      case "$rp" in *.proof.*) BAD="$BAD
    $id: the red-observed receipt '$rp' is a proof receipt — never an ordinary one (checks/evidence.sh ordinary): observe the row red on an ordinary prove-red"; continue ;; esac   # v0.9.8 (R15)
      if ! events ledger-run | awk "$AWKAT"' { print kv("report") }' | grep -qxF -- "$rp" || events invalidated | awk "$AWKAT"' { print kv("report") }' | grep -qxF -- "$rp" || [ ! -f "$RD/$rp" ]; then
        BAD="$BAD
    $id: the red-observed receipt '$rp' is not a valid receipt (published by checks/test.sh, present, not invalidated)"; continue; fi
      if [ -f "$RD/$rp.cases" ]; then st=$(awk -v c="$cs" '$1 == "case" && $2 == c { s = $3 } END { print s }' "$RD/$rp.cases")
      else st=$( [ -f checks/extractors/results.sh ] && sh checks/extractors/results.sh "$RD/$rp" 2>/dev/null | awk -v c="$cs" '$1 == "case" && $2 == c { s = $3 } END { print s }'); fi
      case "$st" in
        failed) ;;
        '') BAD="$BAD
    $id: case '$cs' is absent from $rp — a missing case is nothing, never red" ;;
        error) BAD="$BAD
    $id: case '$cs' ended in error in $rp — that is its setup or collection, not the row's check" ;;
        *) BAD="$BAD
    $id: case '$cs' is '$st' in $rp, not failed" ;;
      esac
    done
    if [ -n "$BAD" ]; then echo "ViD plan: rejected — a proved-red stamp needs the row's case observed failing on its real check:$BAD" >&2; exit 1; fi
    echo "ViD plan: proved-red stamps joined to their observed red: $(tr '\n' ' ' < "$TMPD/stamped")"
    exit 0 ;;
  skeleton)
    # v0.26.10.9 (R4, R7): the code skeleton's state, one reader — its own events first, then provenance
    H=$(home_of 2>/dev/null) && [ "$(printf '%s\n' "$H" | grep -c .)" -eq 1 ] || H=$(top)
    EVF="$H/.vid/metrics-events"
    if [ -f "$EVF" ] && grep -q '^skeleton ' "$EVF"; then
      if grep -q '^skeleton .*state=end' "$EVF"; then echo done; exit 0; fi
      for _k in 1 2 3; do grep -Eq "^skeleton .*state=part-done( .*)? part=$_k( |\$)" "$EVF" || { echo "next part $_k"; exit 0; }; done
      echo 'next part 3'; exit 0   # every part done, no end: Part 3 ends it
    fi
    _ie=$( [ -f "$EVF" ] && grep '^stage .*name=init.*state=end' "$EVF" | tail -n 1 )
    case " $_ie " in *' made=spec '*) echo 'not started provenance=spec-only'; exit 0 ;; esac
    # the adoption (R7): no made=spec, and HEAD holds no docker-compose.test.yml and no ROW whose test field is a path
    if ! git -C "$H" cat-file -e HEAD:docker-compose.test.yml 2>/dev/null \
       && ! git -C "$H" show HEAD:INVENTORY.md 2>/dev/null | sed -n '/^```vid-inventory/,/^```$/p' | awk -F'|' '$1 ~ /^[[:space:]]*ROW-/ { t = $8; gsub(/^[ \t]+|[ \t]+$/, "", t); if (t != "" && t !~ /^[Oo][Ww][Ee][Dd]/) f = 1 } END { exit !f }'; then
      echo 'not started provenance=adopted'; exit 0
    fi
    echo 'not needed'; exit 0 ;;
  charged)
    need_gate 'the charged rows'; started; cat "$TMPD/charged"; exit 0 ;;
  base)
    [ -n "${2:-}" ] || usage
    need_gate 'the step base'
    step_base "$2"; exit $? ;;
  map)
    need_gate 'the currency map'; load_plan || exit 1; started
    if [ "${2:-}" = --all ]; then mkmap "$TMPD/map" all; else mkmap "$TMPD/map"; fi
    cat "$TMPD/map"; exit 0 ;;
  change)
    WHAT=${2:-}; WHY=${3:-}
    case "$WHAT" in create|add|drop|split|merge|reorder|lanes|rows|other|edge) ;; *) usage ;; esac
    [ -n "$WHY" ] || usage
    case "$WHY" in *'
'*) echo 'ViD plan: refused — the reason is one line.' >&2; exit 2 ;; esac
    shift 3
    # v0.9.6.2 (3.3): the decision arguments, read here, judged inside the gate
    TRIG=''; EVID=''; EXPECT=''; ALTS=''; ARGERR=''; NNB=''; NNW=''
    while [ $# -gt 0 ]; do
      case "$1" in
        --not-needed-by)   # v0.9.7.2 (3.4, R5): the steps that don't need the moved rows, and why
          if [ $# -lt 3 ] || [ -z "$2" ] || [ -z "$3" ]; then ARGERR='--not-needed-by takes the steps and the why: --not-needed-by <id>[,<id>…] "<why>"'; shift $#; continue; fi
          NNB=$2; NNW=$3; shift 3 ;;
        --trigger|--evidence|--expect|--alternatives)
          if [ $# -lt 2 ]; then ARGERR="$1 has no value"; shift; continue; fi
          case "$1" in --trigger) TRIG=$2 ;; --evidence) EVID=$2 ;; --expect) EXPECT=$2 ;; --alternatives) ALTS=$2 ;; esac
          shift 2 ;;
        *) ARGERR="'$1' is no argument of plan.sh change"; shift ;;
      esac
    done
    case "$NNW" in *'
'*) echo 'ViD plan: refused — the --not-needed-by why is one line.' >&2; exit 2 ;; esac
    need_gate 'plan change'
    tmpd
    block "$H/.vid/RUN-STATE.md" > "$TMPD/block"
    CAND=$(h256 < "$TMPD/block")
    PREV=$(events plan-change | tail -n 1 | awk "$AWKAT"' { print kv("hash") }'); PREV=${PREV:-none}
    DID="$(date -u '+%Y%m%dT%H%M%SZ')-$CAND"
    if [ -e "$H/.vid/plans/decisions/$DID.why" ]; then _k=2; while [ -e "$H/.vid/plans/decisions/$DID-$_k.why" ]; do _k=$((_k + 1)); done; DID="$DID-$_k"; fi
    if ! ( decide_args && change_body ) 2> "$TMPD/err"; then
      cat "$TMPD/err" >&2
      write_decision refused "$(grep -m 1 'refused' "$TMPD/err" || sed -n 1p "$TMPD/err")"
      echo "ViD plan: decision $DID recorded as refused (.vid/plans/decisions/$DID.why)" >&2
      exit 1
    fi
    cat "$TMPD/err" >&2
    write_decision accepted
    W1=$(printf '%s' "$WHY" | tr '"' "'")
    PLANHASH=$CAND   # the accepted block is the candidate: load_plan hashed the same lines
    printf 'plan-change what=%s hash=%s decision=%s%s why="%s" at=%s\n' "$WHAT" "$PLANHASH" "$DID" "${NNB:+ not-needed-by=$NNB}" "$W1" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" >> "$H/.vid/metrics-events"   # fields: not-needed-by=
    echo "ViD plan: change recorded — what=$WHAT hash=$PLANHASH decision=$DID (kept in .vid/plans/$PLANHASH.plan)"
    exit 0 ;;
  start)
    [ -n "${2:-}" ] || usage
    need_gate 'admission'
    RESUMING=yes; admit_step "$2" HEAD; exit $? ;;
  rule-a)   # PD §6 (PARALLEL-DEVAGENTS): read only, with a registry (.vid/tw/settings' devagent: lines), else nothing: one line a DevAgent, in
    # the registry's order, `<token> TAB <rows> TAB <the ceiling> TAB <name>`: the rows of the started steps it holds that are not accepted,
    # ruled, owed, paid, held or known limits (rule A's count of tickets), a step held by the holder of its tickets by their newest line of
    # .vid/decide/holders, so taken work stays charged to its taker, else by its lane's holder (lib.sh devagents, steplane); the ceiling 60,
    # or the unverified-rows= of .vid/budget a recorded `plan-change what=other` names, the owner's own (a stacks= a head report wrote raises
    # nothing). round.sh's alarms read it, `flag rule-a <token>` over the ceiling; admission reads it never
    [ $# -eq 1 ] || usage; need_gate "rule A's warning"; grep -q '^devagent:' "$H/.vid/tw/settings" 2>/dev/null || exit 0
    load_plan || exit 1; started; trs
    _b=$(sed -n 's/^unverified-rows=\([0-9][0-9]*\).*/\1/p' "$H/.vid/budget" 2>/dev/null | tail -n 1); _c=$(cdef)
    [ -z "$_b" ] || ! events plan-change | grep ' what=other ' | grep -q "unverified-rows=$_b\([^0-9]\|$\)" || _c=$_b
    _cf=$TMPD/charged; if [ "$(strat)" = breadth-first ]; then
      awk -F'\t' -v sf="$TMPD/started" 'BEGIN { while ((getline l < sf) > 0) S[l] = 1 } FILENAME == ARGV[1] { if ($1 == "step" && $7 == "hardening" && !($2 in S)) K[$2] = 1; else if ($1 == "row" && ($3 in K)) P[$2] = 1; next } !($1 in P)' "$TMPD/parsed" "$TMPD/charged" > "$TMPD/charged.a"; _cf=$TMPD/charged.a; fi
    ( cd "$H" && . "$LIBF" && devagents > "$TMPD/da" && while read -r _s; do printf '%s\t%s\n' "$_s" "$(steplane "$_s")"; done < "$TMPD/started" > "$TMPD/sl" ) || exit 1
    cat "$H/.vid/tw/log" > "$TMPD/lg" 2>/dev/null || : > "$TMPD/lg"; cat "$H/.vid/decide/holders" > "$TMPD/ho" 2>/dev/null || : > "$TMPD/ho"
    awk -F'\t' -v C="$_c" "$TOK"'
      FILENAME == ARGV[1] { S[$1] = $2; next }
      FILENAME == ARGV[2] { n = split($3, a, " "); for (i = 1; i <= n; i++) if (a[i] != "-" && !(a[i] in LH)) LH[a[i]] = $2; O[++k] = $2; NM[$2] = $1; next }
      FILENAME == ARGV[3] { SL[$1] = $2; next }
      FILENAME == ARGV[4] { m = split($0, x, " "); if (x[1] == "published") for (i = 3; i <= m; i++) if (x[i] ~ /^step=/) TS[x[2]] = substr(x[i], 6); next }
      FILENAME == ARGV[5] { split($0, x, " "); if (x[1] == "holder" && (x[2] in TS)) SH[TS[x[2]]] = x[3]; next }
      !ok(S[$1]) { s = $2; h = ((s in SH) && SH[s] != "-") ? SH[s] : LH[SL[s]]; if (h != "") R[h]++ }
      END { for (i = 1; i <= k; i++) printf "%s\t%d\t%s\t%s\n", O[i], R[O[i]], C, NM[O[i]] }' "$TMPD/rs" "$TMPD/da" "$TMPD/sl" "$TMPD/lg" "$TMPD/ho" "$_cf"; exit 0 ;;
  admit)
    # GM-4 K1 (J3): admit <step>, read only — the dry admission and the step's publish warnings
    if [ "${2:-}" != --brief ]; then [ $# -eq 2 ] && [ -n "$2" ] || usage; admit_dry "$2"; exit $?; fi
    [ "${2:-}" = --brief ] && [ -f "${3:-}" ] || usage
    need_gate 'admission'
    BF=$3
    hv() { sed -n "1,12s/^.*$1:[[:space:]]*//p" "$BF" | head -n 1 | sed 's/[[:space:]]\{2,\}[a-z -]*:.*$//;s/[[:space:]]*$//'; }
    ROLE=$(hv role); STEP=$(hv step); QAT=$(hv quoted-at)
    case "$ROLE" in builder|fixer) ;; *) echo "ViD plan: a $ROLE brief is outside the rules — it starts no step"; exit 0 ;; esac
    [ -n "$STEP" ] || { echo "ViD plan: refused — a $ROLE brief names its step in the header (step: <id>)." >&2; exit 1; }
    git cat-file -e "$QAT^{commit}" 2>/dev/null || { echo "ViD plan: refused — quoted-at '$QAT' names no commit." >&2; exit 1; }
    load_plan || exit 1
    hasstep "$STEP" || { echo "ViD plan: refused — the brief names step $STEP, which is no step of the plan." >&2; refused_ev no-step "$STEP"; exit 1; }
    OUTR=$(awk '/^## [0-9]/ { on = ($2 == 1); next } on' "$BF" | grep -oE '^ROW-[0-9A-Za-z-]+' | awk -F'\t' -v s="$STEP" -v pf="$TMPD/parsed" 'BEGIN { while ((getline l < pf) > 0) { split(l, a, "\t"); if (a[1] == "row" && a[3] == s) R[a[2]] = 1 } } !($1 in R) { printf "%s%s", (n++ ? " " : ""), $1 }')
    [ -z "$OUTR" ] || { echo "ViD plan: refused — the brief's rows are not all rows of step $STEP: $OUTR." >&2; refused_ev rows-not-of-step "$STEP"; exit 1; }
    admit_step "$STEP" "$QAT"; exit $? ;;
  *) usage ;;
esac
