---
name: vid-watch-act
description: The engineers' watch loop's third part, act, in GitHub auto and GitHub manual — the four actions, each with one form posted by checks/watch.sh (Ask, then a log line; Probe; Decide, an EN: decision on an open ticket of the engineer's own DevAgent; Raise, a watch finding), every check a comment on the engineer's log, and the decision rights' tests T1 to T5 and routes that say who decides. Never an owner's verb. Use when an engineer types /vid:vid-watch-act, says fine, doubt, ask, probe, decide or raise about a card, or a console line `watch fine|doubt|ask|probe|decide|draft|check|open-issue` arrives.
---

# /vid:vid-watch-act <card> <action>

Act (ENGINEERS-WATCH EW-3, the decision rights DR-1 to DR-7), in the engineer's watch folder. Every write is
`sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" post …`, which checks the form, posts, says so, then refreshes; nothing else reaches GitHub.
A line after it that the cards were not made again is the refresh's alone: the post stands, so never post it twice.
Every action shows on the card it is about at the next refresh: its checks, probes and findings, and later ViD's `RM:` replies.

## Who decides (DR-1 to DR-3)

The owner holds what the product is, what is accepted, and the architecture; ViD decides each head by its rules and prepares every
ruling; the dev side, a DevAgent or the engineer who keeps it, decides how an open ticket's rows are met. The tests, in order; the first
yes decides the route, and an engineer unsure of an answer takes it as yes:

| Test | If yes |
|---|---|
| T1 does it change what the product promises (a row, a requirement, a non-goal, what a test must show)? | the owner: R-O |
| T2 does it contradict a spec decision or an owner's answer? | the owner: R-O |
| T3 is it about acceptance (a head's decision, a known limit, a weak test let through, a row accepted by ruling)? | ViD's rules, then the owner: R-A |
| T4 does it touch the architecture, or reach beyond the open tickets the engineer's own DevAgent holds (another lane, merged work, a class for later tickets, the plan, a stage's hold)? | the owner, the team lead's ruling first for the architecture: R-O |
| T5 none of these (structure, libraries, data shape inside a module, retries, test technique, the test environment and its stand-ins, on an open ticket of their own DevAgent) | the dev side: R-D |

A hand-rolled security mechanism or a stored-data change inside one module stays T5, with what every ticket asks of it. The routes:
**R-O**, a finding ruled by the owner and landed by a door; **R-A**, evidence on the open item it is about, or with none a finding of
kind defect or question; **R-D**, a decision (Decide), or the engineer's word in their DevAgent's own conversation, recorded in the pull
request's Decisions section and DECISIONS.md at the merge.

**Scope** (DR-7): 1 the ticket's own rows and 2 modules only this DevAgent's lane builds are the dev side's, unless they touch the
architecture; 3 a module another lane builds or depends on and 4 the project (the stack, storage, sign-in, the error model) are raised.
The dev side marks a decision of scope 3 or 4 `| scope: project`. A decision touches the architecture when it changes what
ARCHITECTURE.md states or its scope is 3 or 4: DevAgent asks it first, as a question whose first line begins `Question: architecture —`,
and the merge waits for its ruling. One built unraised is raised by the engineer as a finding.

## Ask

A question to this conversation, answered only from the export, the tickets, the pull requests and the code at a named commit. End it
`answer: <words> — cites: <ids> at export <c>`, then log it: `post checked <id> fine "<the answer>"`. If they cannot answer it, end
`unanswered: <why>`, which becomes a question or gap finding (Raise).

## Log

`sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" post checked <id> [<id>…] fine|doubt|raised [#<n>] "<one line>"`: one comment on the
engineer's log issue for the current stage, made the first time (`vid: watch log <login> stage <N>`, nothing else in its body), a line
an id, `checked: <id> fine|doubt|raised #<n> — <one line>` (`raised #<n>` names the finding). The console's ticks are one call.

## Probe

With vid-watch-trace's experiment written, run it as it says, then write the comment and
`sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" post probe <id> <file> [--on #<finding>]`, on the engineer's log or on the finding it
supports. The form: first line `vid: probe <card id> attempt <k>` (k one past the last attempt on record), the experiment's six lines as
written before the run, `commit:`, `environment:`, `run:`, the script in a fenced block, and last `observed: <commit>
confirmed|refuted|inconclusive — <summary>`. The script checks the form alone and never reads the script. Anyone repeats it in their
own environment and posts attempt k+1.

## Decide

Only on a card that sits on an open ticket of the engineer's own DevAgent, in GitHub auto, and only for what T5 leaves to the dev side:
`sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" post decision <ticket> "<what>" "<why>"`. It posts on the ticket's pull request (or on the
ticket while it has none), three lines: `EN: decision <login>-<UTC to the second>[-<k>]`, `<what> | why: <why>`, `by: <login>`. It is
refused on another DevAgent's ticket, on a closed or merged one, for a login the registry issue does not name as this DevAgent's
engineer, and with the board's `mode: manual`. DevAgent quotes it to the agent working the ticket, adds it to the Decisions section
"decided by" the engineer, and replies `DM: taken "<the first line>"`, which the card shows at the next refresh. A decision given in
DevAgent's own conversation instead is recorded by DevAgent itself (`DM: decision from <login>, given in the conversation`).

## Raise

One finding per watch issue. Write the body, then `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" check <file>`, then, once every line
reads `✓`, `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" post finding <file>`:

```
vid: watch finding
kind: defect | gap | rule | decision | question | evidence
stage: <N>
about: <card ids, ROW/REQ ids, ticket #n>
promise: <what it must do or never do, in product words>
breaks-if: <the harm, in product words>
saw: <product words>
where: <commit, file — carried, never read by ViD>
evidence: <probe link> confirmed|refuted|inconclusive
proposal: <for a decision: the change proposed, in product words>
same-as: <key, watch #m, or none>
hold: no | asked for stage <N>
ruling: <words>          (the team lead's, on kind evidence alone)
```

`check` prints `✓ <field>` or `✗ <field> — <what to change>` a field. It refuses code or a path anywhere but `where:`, a defect or rule
with no evidence, a gap with no `promise:` and `breaks-if:`, a decision with no `proposal:`, a `ruling:` from anyone but the board's
`team-lead:` or on another kind, and a field out of its form. Say each `✗` in plain words and change only that field.

**From the console:** `watch draft <id>`, fill every field you can from the card and its probes (the newest probe's link and word for
`evidence:`, the card's commit for `where:`), write them a line each into a file and run
`sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" form <id> <file>`, which puts the draft and its marks in the console; `watch check <id>` with
its field lines, write them to the file as they came and run `form`; `watch open-issue <id>` with its field lines, write the body
(`vid: watch finding` then the lines), `check` it, and `post finding` once it passes. Saying the finding in the chat works the same.
