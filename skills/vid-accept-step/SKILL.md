---
name: vid-accept-step
description: A step's end in ticket mode, in both GitHub modes — the team says a ticket's work is done, ViD decides it accepted or not yet by its decision rules, a held test goes to the owner, the merge and the dev side's decisions are recorded, a ticket closed before its acceptance is told, and decided when its team asks. GitHub auto decides a pull request's ask at its head in /vid run's round; GitHub manual decides a ticket, at a commit of main (GM M8) or at the head of the step's own pull request that asks for it, through one entry, `round.sh accept`, from the team's own results and ViD's own review of the ticket. `/vid:vid-accept-step <ticket> [<commit>]` decides a ticket; `… <ticket> <commit> accepted "<words>"` or `… rows <ids> accepted "<words>"` records what the owner accepted outside ViD; `… engines "<primary> <other>…" "<words>"` names the engines when none are; `… reports` shows the text telling the team what its reports hold. /vid run's round and /vid next's step 2 run the same entries. Use when the owner says "vid accept-step", asks ViD to decide a ticket now, records one accepted elsewhere, asks what the team must send, or names the engines.
---

# /vid:vid-accept-step (GM-4 K2)

The order of a step's end and how each line is said, nothing more: what is decided, posted and recorded, and every refusal,
are the scripts' (`checks/round.sh`, `checks/decide.sh`, `checks/results.sh`, `checks/decisions.sh`; each header says them).
Every decision is made by the existing decision rules, unchanged, in both modes. A regression row a ticket lists (not one of its own
rows) that a landing reset after the ticket was published is not asked of that ticket, in both modes: its evidence is owed where the
landing put it. A row under the ticket's `## Left to the closes` is not asked of it either, and an acceptance says nothing of it: the
decision ends with `left to the closes — <k> older tests, not run at this ticket`, and the next close runs them. Never tell anyone that
an accepted ticket passed every test. One of them that a report shows red, or names on `retested:`, holds the ticket from then on, until
it is shown green (`.vid/results/armed-<n>.txt`).

A task ticket (the vid-tickets skill) is decided the same way, by the same entries: its rows are its done-when lines,
`TASK-<j>-<i>`, each shown by a case that bears its id. No red run and no fault is asked of it, and none of its lines enters
the record of the plan's rows. In GitHub manual no step close closes it: once accepted, its issue is closed,
`ticket-closed #<n>`; `ticket-open #<n>`: GitHub refused, and the next call tries again.

## The owner's command

`/vid:vid-accept-step <ticket> [<commit>]`: `sh checks/round.sh accept <ticket> [<commit>]` (GM-4 E13), one argument each. It
decides one ticket at one commit: in GitHub manual a commit of the code repository's main, on its first-parent line, or the head of
the step's own pull request whose ask stands (FB-5 B1.4), and with no
commit named the newest one there at which a result report holds a test of one of the ticket's rows (FB-3 A1.3); in GitHub auto the
open pull request naming the ticket, at its head, as the round decides it, at the owner's word.

More forms, in both modes:

- `/vid:vid-accept-step reports` (FB-3 A3): `sh checks/results.sh team --hand`. It writes `.vid/plan/TEAM-REPORTS.md`, the text that tells
  the team what its reports hold, and prints it: show it to the owner whole, theirs to hand to the team. No lock, no GitHub, no
  connect, and it posts nothing. The context line `team-reports` says when the text given would differ from the one handed. In GitHub
  manual, while the team's own rules are on record (FB-5 B1.7), run it without `--hand`: the text is shown and nothing is written.
- `/vid:vid-accept-step <ticket> <commit> accepted "<words>"` (FB-3 A4): `sh checks/round.sh accept <ticket> <commit> --outside "<words>"`,
  a ticket the owner accepted outside ViD, at a commit of main, on record by their words alone.
  **ViD's own review first** (GitHub manual): a ticket has one review, once, and the owner sees it before the record. Under the lock (the
  first step below), fetch the team's reports first, `sh checks/github.sh results-fetch`, so `<c>` is there to review, then read GitHub,
  `sh checks/round.sh read`, for the pull requests that name the ticket. A record the entry
  refuses gets no review: when `<c>` is not on main's first-parent line (`git --git-dir=.vid/code rev-list --first-parent main`), or the
  ticket is accepted already, run the entry at once and say what it prints: of a ticket accepted already it
  records the rows that lack an acceptance alone, a failing or held one left, and refuses when there is none. When the ticket has
  a recorded review, at whatever commit (`.vid/decide/review/grade-step-<n>-…`), show its lines that read breached or unclear and the sort's
  words on them, a sort still pending finished first (`CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh due` names its
  `to-sort <id> <k>`: "The review"'s step 1 with that id's commit, then its step 3). When it has none, make it at `<c12>` by "The review"'s
  steps 1 to 3 below and show it so, in place of step 4's `accept`; when step 1 says `review #<n>: no pull request of this ticket was
  found` (`.vid/decide/review/none-step-<n>` holds `<c>`), no merged pull request names the ticket and there is nothing to review: say so.
  A reached ticket, or one that follows another, has none. Then run the `--outside` entry above, whatever the review found or could not
  make: its findings never prevent the record, the owner's words alone make it. The `--rows` form, and GitHub auto, run no review.
  **The tests asked for and not added, said first** (both modes): the record has no decision to say them. Under the same lock, after the review
  in GitHub manual, and in GitHub auto after `sh checks/github.sh results-fetch` and `sh checks/round.sh read`, run `sh checks/decide.sh unmet
  --ticket <ticket> --at <commit>` before the `--outside` entry, and say each `request not met — …` line to the owner, in product words. They
  hold nothing: the owner's word settles them, and nothing more is asked for them, but a part of a row this ticket's step was to show
  (`<row> [3]`): the record makes a fix ticket of it at once.
- `/vid:vid-accept-step rows <ids> accepted "<words>"` (FB-3 A4): `sh checks/round.sh accept --rows "<ids>" --outside "<words>"`, rows of no
  published ticket accepted before ViD kept records: ids and ranges (`ROW-001..ROW-013`), no commit.
- Several tickets at once (FB-3 E1), as /vid mode's list of those that look accepted gives them: `sh checks/round.sh accept --tickets
  "<n>[@<commit>] …" --outside "<words>"`, a commit only where the owner named one; with none, the ticket's accepting decision comment's;
  one not on main, or none, is main's newest commit, where the product stands now, and the record says so. A closed issue is no refusal.
  Before the owner is asked, in both modes, each ticket's `request not met` lines are said as above, `--at` main's newest commit where none is named.
  **What ViD reviewed, said first** (GitHub manual). The entry itself says no word of a review, so before the owner is asked the list says it
  for each ticket, read as this prints it, the tickets' numbers in place of `<the numbers>` (the records are
  `.vid/decide/review/grade-step-<n>-…`, whatever the commit, and the sort's beside them):
  ```sh
  # what ViD reviewed
  for n in <the numbers>; do d=$(find .vid/decide/review -type d -name "grade-step-$n-*" 2> /dev/null | head -n 1); c=${d##*/grade-step-$n-}; c=${c%-1}; s=.vid/decide/review/sort-step-$n-$c-1/sorted.txt
    if [ -f "$d/grade.txt" ]; then echo "$n reviewed at $c"; awk -v n="$n" '$(2) == "breached" || $(2) == "unclear" { print n " " $(0) }' "$d/grade.txt"; [ ! -f "$s" ] || sed "/^by: /d; /^commit: /d; s/^/$n sorted /" "$s"
    elif grep -qE '^- (kind: reached|follows: )' ".vid/tw/out/issue-$n.md" 2> /dev/null; then echo "$n no review of its own"; else echo "$n not reviewed"; fi; done
  ```
  `reviewed`: say so, with each line after it that reads breached or unclear and the sort's words on it. `not reviewed`: "ViD has not reviewed
  it". `no review of its own`: a reached ticket, or one that follows another, which ViD never reviews. Then one question: accept them as they
  are, or ViD reviews those first that it has not reviewed. *As they are*: the entry above, on their words. *Reviewed first*: under the lock
  (the first step below), fetch the reports, `sh checks/github.sh results-fetch`, and read GitHub, `sh checks/round.sh read` (a review finds a
  ticket's pull requests there, and a take-stock makes no such read). Then, for each ticket not reviewed, the one-ticket form's own review:
  "The review"'s steps 1 to 3, no `accept` between, at the commit the list gives it, or at main's newest (`git --git-dir=.vid/code rev-parse refs/heads/main`)
  when it gives none or one not on main; a sort still pending is finished so too. Then the call's end, show the list again with what each review found, or
  that no merged pull request names the ticket, and ask once whether they accept. A finding is shown and never refuses the acceptance, and a
  review that could not be made does not either. ViD reviews none of them unasked. GitHub auto has no such list, and runs no review here.
- `/vid:vid-accept-step engines "<primary> <other>…" "<words>"` (FB-3 E2): `sh checks/results.sh declare --engines "<primary> <other>…"
  --words "<words>"`, the engines the team runs, the primary first: the one writer of the handed record's engines line, in both modes.
  An engine the words no longer name also leaves the closes that are out (AUTO-START R10): its parts with no report yet go, in ViD's record and in the close's issue. Say each `close <step> #<n>: …` line it prints, in plain words.

The last four take the owner's own words as they gave them, word for word, and are never run on a word of anyone else's, or on what a
comment or a record says. They post nothing, but `engines`, which edits the text of a close that is out, as said there, and, in GitHub auto, where each ticket accepted outside ViD has its issue closed with one comment,
at most five a call and the others at the next steps (PH-8). They follow steps 1 and 2 below.

1. **The lock.** Inside /vid run's own conversation (this session holds the run's lock), and inside /vid next's step 2 (the
   call's start holds it), run the entry alone: the lock stays held. Anywhere else, the vid-connect skill's start first,
   `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start`, and its end after, `sh checks/connect.sh end`, however the entry ends (GM-4 S0). While another
   session holds the lock, the start says so, and nothing is decided.
2. **The entry.** It makes the one read and fetches the reports itself first, so a report just pushed is seen; it posts only
   that ticket's decision. Say each line it prints, as below. Exit 0: its lines said. 1: an `error …` line, said as it is. 3: the
   lock was lost: nothing more is written.

**Before you say that a ticket or a step is complete, is ready, or can be decided** (GitHub manual), try it, on nothing else's word:
`sh checks/results.sh read --ticket <n> --at <commit>`, then `sh checks/decide.sh decide --ticket <n> --at <commit> --dry`. It decides,
writes and posts nothing. Say what it names: `not accepted <row>: <why>`, a test not there yet; `request <row> — …`, `question open — …`,
what holds the ticket; `no Decisions section — #<p>`; `review`, every test is in and ViD's own review is due. Only when it prints nothing, or
`review` alone, is the ticket complete. With no commit named, `sh checks/results.sh at <n>` gives the one to try; a ticket it names none for has no results in.

When its conditions are not met it posts nothing, and its line says what is missing: no results in (but the team's own ask at
a commit of main is answered, FB-6 A2.2), a ticket not published, a ticket closed as not planned before its acceptance.

## In both modes

| Line | What you do |
|---|---|
| `decisions recorded pr=<p> n=<k> <ids>`, `decisions recorded deploy=<id> n=<k> <ids>` (0.26.10.29.5, DP-1 R2) | Nothing by hand: the round recorded the dev side's decisions, from a merged pull request's Decisions section or a deploy report's `decision:` lines, in DECISIONS.md, each numbered, labelled and marked `origin: dev-side`, and exported them. Later tickets they apply to quote them, an open one is amended, and the stage summary names them |
| `fact recorded #<n> <D-id>` (the testing strategy, part O) | Nothing by hand: a `fact:` line of the dev side's on #<n> is in DECISIONS.md, labelled fact. Each open ticket it touches is told, and each later one holds it at its top |
| `fact unplaced #<n> — <the line>` | It names no row and no module of the spec. Read it, and record it with those it touches: `sh checks/decisions.sh add <n> --label fact "<what>" <rows or modules>`; when it touches none, nothing |
| `fact unsaid #<n> <D-id>`, `fact unread #<n>: <why>`, `fact refused #<n> <why>` | The first two, nothing: tried again at the next round (`unsaid`: the comment could not be posted, or the spec holding the fact is not saved on GitHub yet). The third is your own defect: the commit's hook refused the line |
| `decisions wait draft=<n>` | Nothing: a draft waits on the owner, so the round records no decision until it is landed, declined or replaced, then records them |
| `decisions unread pr=<p>: <why>`, `decisions export failed: <why>` | Nothing the first time: the round tries again next round. `the spec is not saved on GitHub yet: <why>` is no defect: the vid-connect skill, "The records and the spec, saved". Said again round after round, it is your own defect (not while a draft is being written: files that `hold changes HEAD does not` are waited for, and recorded once they are landed or put back), `sh checks/queue.sh defect <its ticket's step, or the deploy's stage> "<the line>"` |
| `decisions refused pr=<p> <why>`, `decisions refused deploy=<id> <why>` | The hooks refused the dev side's lines, and nothing was written: `sh checks/queue.sh defect <its ticket's step, or the deploy's stage> "<the line>"`, and one plain line to the owner. It is not tried again; the status names it |
| `decisions architecture read <ids> · open own:<id> (<ids>)`, `decisions architecture yes own:<id>: …`, `decisions architecture no own:<id>: …` (ADR-1b) | What the dev side's decisions still owe the architecture, one step a line: "A decision that changes the architecture", below. It stops nothing else |
| `not decided: pull request #<p> has a newer head than <c12>` | Nothing: a commit came in after ViD read GitHub, so nothing is decided at the older head. The next read has the new one, and its ask is answered there |
| `not decided: #<n> waits for its update, sh checks/round.sh next first` (GitHub auto) | The ticket is owed an update, and the dev side gets that before the decision: `sh checks/round.sh next`, then the same call. With `after "continue"`: say so to the owner, it waits for their continue. With `refused: <why>`: settle that refusal first (the vid-replan skill). With `what it is owed could not be read: <why>`: repair what the words name, then the same call |
| `held <row>` | Its `Q<n>` line is in RUN-STATE with its recommendation: first read its criterion the three ways the vid-answer skill's `dispute` line gives, then say which is at fault, with the recommendation, changed only when the record or that reading says otherwise: `sh checks/queue.sh recommend Q<n> <letter> "<why>" --fault criterion\|product`. Then tell the owner in one plain message what the row promises, what it needs, which of the two you find at fault and the recommendation, and go on. Every other ticket goes on. A row of an outside service said reachable (`place: dev`, FB-4 A2) whose test could not run, the credentials not there where the work is done: say the way on too, the seam amended back to `credentials: not-yet` with no `place: dev` (the vid-fix skill's door); its ticket is then amended, its step accepted, and the staging run owes the row. Where the cause is the way it is built: the vid-tech-design skill, "A mark by hand". |
| `split <row>` | Say it once: every engine is now asked |
| `weak <rows> <#n or pull request> <head 12> — <the row's text>` | Right after its `decided` line, a weak test's lesson: `sh checks/queue.sh lesson <rows, comma-joined> "<the cause>"`, the cause in plain words from the line and the grade's `breached test` line for the row; the next ticket of those rows carries it. For a test changed because it refused a right product, after an answer or a dispute, the same command once it has changed, ending `--kind wrong`, the cause what it asked that the row does not |
| `told <#n or pull request> <head 12> — <row>: <words>; …` | Say it to the owner in one line, in product words, once: tests that are there and could miss a fault, or a question the review left. The review asks the team only for what the product does wrong, or a row with no test at all, so nobody was asked, nothing is held, and nothing is to do unless the owner says so |
| `request not met — <row>: no test was added since <c12> (<words>)` | No line of the round's or of `accept`'s prints it: after each `decided …` or `accepted #<n> <c12>` line, read the decision, `.vid/decide/step-<n>-<c12>.txt`, in GitHub auto `.vid/decide/pr-<p>-<head>.txt`, and say each such line to the owner once, not again when a later decision repeats it: the review asked at <c12> for an added test of <row> (ViD's own in GitHub manual, DevAgent's second reviewer in GitHub auto), and no case naming it here is new since. It holds nothing, and the decision's word is as without it. At the acceptance ViD makes a fix ticket of it in this ticket's step, the row accepted still and the stage waiting (`.vid/decide/unmet`); accepted without it too, it is the owner's question, `unmet:<row>`; nothing by hand |
| `request not met — <row> [3]: no test whose name holds <row> and "case 3" passed at <c12>` (`(2)`: "failure 2") | Said as the line above, once. The part of a row an earlier step could not show, which this ticket's step was to show (`.vid/plan/later`), has no test that shows it: the item stays `open`, and the stage does not close over it. ViD makes a fix ticket of it, as of the line above. What ends it: a test by that name at that ticket or a later one of the step, another step or a deploy-owed row (`plan.sh later`, again), or the owner's word, `sh checks/plan.sh later ruled <row>:<parts> --words "<their words>"` |
| `again <row> — can this be shown here at all?` | In a decision: the row's proof is missing a second time, for the same reason. Answer it before the ticket goes back, from the row and that reason: a repair you can name, said on the ticket; the part it cannot show put on record for a later step, or for a deploy-owed row of its own (the vid-plan skill, "Where each row can be shown"); or the owner's question. The count and its limit stay as they are |
| `stopped <#n or pull request> <head 12> — <why>` | The ticket's step did not converge: its budget of four decisions spent with a row failing, or a decision accepting fewer rows than the one before with a reopened row. Each decision's `trend —` line gives the count, and its `stopped —` line stands until the owner has ruled every row so held; ViD closes and merges nothing meanwhile, and the dev side starts nothing for it. Once, at this line: `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/decide.sh stop-brief <#n or pull request>` (the number the line gives) prints `brief <path>`; spawn one fresh `vid:test-analyst` (the Agent tool, in the foreground) with the repository's path and that brief file alone, and nothing of this conversation (the brief quotes `passes/stop.md` whole); it writes the analysis beside the brief, `analysis.md`. For each of its `row <id> <severity> <letter> — <why>` lines, `sh checks/queue.sh recommend Q<n> <letter> "<why>"` on that row's held line. Then tell the owner in one plain message: the step stopped and why, the trend, the cause and its evidence, and each held row with its severity, the recommendation and the answers (`a` accept, `b <N>` more rounds, `c` a known limit, `d` amend the spec, `e` a follow-up). Every other ticket goes on. Where the cause is the way it is built: the vid-tech-design skill, "A mark by hand". |
| `flag report-skipped <id>: <words>` (FB-3 A2) | Tell the owner once, in plain words they can pass on: which report branch was left out, whose newest commit it is, the ticket it is for and what to put right, as the words say. It stands until the branch is good or gone, and nothing else waits for it |
| `report left out — vid-results/<id>: <why>` (FB-3 A2, A1) | After a `refused … no results` line, and in a `not yet` as posted: say it with the line it follows. That report was not read; nothing was counted for it |
| `accepted #<n> <c12>, outside ViD, by the owner's words[, at main's newest commit (…)]`, `recorded <k> rows accepted outside ViD, by the owner's words — <ids>` (FB-3 A4) | Say it once: the rows are accepted by ruling, a deploy-owed one owed still; for a ticket, its step's close is owed at <c12>, asked of the team as for any accepted ticket, and the team's unanswered ask is answered at the next decision. ViD holds no test evidence for it, and its label says so (`; evidence: none, accepted outside ViD`). A later failing run undoes such a row. A `recorded` line for a ticket accepted already comes with no `accepted` line: the ticket keeps its own acceptance, and only the rows named had lost theirs. Say `Recorded: <k> tests accepted at your word: <ids>.`, and each row it left as failing or held |
| `engines not named — /vid:vid-accept-step engines "<primary> <other>…" "<words>"` (FB-3 E2) | No engines are on record, so no close can be asked of the team: ask the owner which engines the team runs, the primary first, in the vid-answer skill's form ("The form of a question"), and on their words run that command |
| `left <row>: <why>` (FB-3 A4) | Say it with the line above: that row was left as it is |
| `refused <why>`, `refused #<n> <why>`, at a record of an acceptance outside ViD | Nothing was written: say why in one line. A row of a published ticket is recorded with its ticket, whole |

## A decision that changes the architecture (ADR-1b)

ARCHITECTURE.md is the owner's law, and a team may build past it without asking first. So each decision recorded from a merge or a deploy
is read once, in both modes, at the line that names it; `checks/architecture.sh` holds where each one stands.

**`read <ids>`.** Judge each id by one test, on the decision's words, its ticket and the document, never the team's code:

> With this decision built, is any sentence, table row or block of ARCHITECTURE.md, or BASELINE.md's stack, now false, or missing a
> part it lists all of?

| The owner's | Not the owner's: read, with the why |
|---|---|
| A module added, removed, split or merged | A library, a pattern or a helper inside one module |
| A table, or data, moved to another owner; a new kind of store | A column, an index, a cache the document does not mention |
| A module now depends on one the table says it does not | Sizes, limits, words, formats, error texts |
| A seam or an outside interface changed, added or dropped | How a seam's agreed behaviour is coded |
| The stack or the hosting changed | A version within what the stack states |

1. **The team's own mark decides nothing:** `scope: project` often marks a convention, and its absence proves nothing.
2. **Already said is read, not asked,** as when the team's own architecture question was answered and landed. While that question is open,
   leave the line unread. Read against the document as the open questions would leave it: the line names them.
3. **In doubt, not asked.** If you cannot name the sentence that is now false, it is read, with that why; the stage's summary shows it.

- **Not the owner's:** `sh checks/architecture.sh read <id>[,<id>] "<why the document stays true>"`, said nowhere. A later decision that makes the
  document right again withdraws the open question it answers: `read` with all the question's ids and its own, never one of them alone.
- **The owner's:** the vid-fix skill's ticket-mode branch, "A correction of the architecture", makes it one question on their list,
  which stops no work. Decisions that change the same lines are one question; different changes are different questions, said in one message.

**`yes own:<id>: land it`,** after the `read` line when both are there, since a later decision may have overtaken the words:
`sh checks/architecture.sh land own:<id>`, run as an answer that lands a draft is (the vid-answer skill). **`yes
own:<id>: draft it again, <why>`:** the words the owner saw no longer fit, and nothing landed: draft it on the spec as it stands, the same
question in a new form (`--at own:<id>`), and say why it is asked again.

**`no own:<id>: …`,** the product is wrong until it is put back; two steps, each safe to run again:

1. `the decision that replaces <ids>`: `sh checks/architecture.sh keep own:<id> "<what the document says>"`, one decision of the owner's.
2. `the task that puts it back`: `sh checks/architecture.sh undo own:<id> "<the task, one line>" "<why, in the owner's words>" "<done when: what the
   product does again, a line each>"`. ViD issues it in GitHub auto. In GitHub manual it waits on the owner's list, and goes out by their
   move `task <key> "<their words>"`.

## The review (FB-3 A1.4)

A ticket has one review, once. **GitHub auto:** DevAgent's: two graders at the ticket's first head and a second reviewer, as their
reports, read by the round; nothing is made here, and no line below is printed. The second reviewer's `test it` lines hold the ticket's first
decision once, as ViD's own review's do in GitHub manual.

**GitHub manual:** ViD makes it itself, when a decision would be accepted but for it. `round.sh accept` then decides and posts nothing,
leaves the ask owed, and prints `review #<n> <c12>`: make it now, in this order, and run the same `accept` again. A reached ticket, and
one that follows another, has none. ViD keeps and runs none of the team's code: the reviewer reads the changes of the ticket's merged
pull requests through `sh checks/review.sh show`, which writes nothing, and no file of them is opened here.

1. `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh prepare step-<n> <c12>`. `brief <id> <path>`: go on.
   `to-sort <k> <path>`: the review is recorded and only its sort is missing, so go to step 3. `review #<n>: no pull request of this
   ticket was found`: run `accept` again, which decides `not yet`, `review missing — no merged pull request names this ticket`; tell the
   owner the team adds the ticket's line to a pull request's description, or they accept it outside ViD. Refused as reviewed already: `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh due`
   names the `to-sort <id> <k>` that waits, and `prepare step-<n>` with that id's commit.
2. Spawn one fresh `vid:grader` agent (the Agent tool, no model override, in the foreground) with the repository's path and that brief
   file, and nothing else: no line of this conversation, no decision, no count. It writes `.vid/round/review/<id>/grade.txt` alone. Then
   `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh record <id> .vid/round/review/<id>/grade.txt`. `recorded <id>`: go to step 4. `to-sort <k> <brief>`: step 3.
3. One fresh `vid:grader` agent more, the second reviewer, with the repository's path and the sort's brief alone, never the one of
   step 2. It writes `.vid/round/review/<id>/sorted.txt`. Then `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh sorted <id> .vid/round/review/<id>/sorted.txt`: `recorded <id>`.
4. Run the `accept` again, at the commit of its line, and say its lines.

Refused at `record` or `sorted`, or no file written: one fresh agent more with the same brief; failing again, say the line as it stands.
The review is due at the next call, and nothing loops. The pass is `passes/review.md` beside this file; `CLAUDE_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT}" sh checks/review.sh due` lists what waits.

## GitHub auto

The entry is `sh checks/round.sh step`'s ask, merge and outside paths, unchanged: /vid run's round answers each unanswered
`vid: decide <head>` on a pull request, records each merge, closes its ticket's issue, and withdraws a ticket closed outside ViD.
/vid run loads this skill at its start and says these lines as it says them.

| Line | What you do |
|---|---|
| `decided <p> <head> ticket: …` | Nothing: it is posted. A `not yet` is DevAgent's to act on, one that its requests alone hold (`requests open`, once a ticket) included; a `request not met` line in it is said (above) |
| `decided <p> <head> ticket: not yet` with `decisions missing — …` (0.26.10.29.5, DP-1 R8) | Nothing: a pull request whose description has no Decisions section, nor `Decisions: none`, is not accepted, and no row moves for it. DevAgent adds the section and asks again at the same head |
| `merged <p>` | Read the merged pull request's text, as a re-plan needs |
| `closed-outside <n> <step>` (v0.26.10.27.3) | Tell the owner once, in one line: ticket #<n> was closed on GitHub without its merge, so ViD reads it as withdrawn and writes it again. This holds for every kind of ticket, a step's, the skeleton's, a fix or a reached one, in every stage (0.26.10.29.2, R4) |
| `closed-stage-rows <s> <N>` (v0.26.10.27.3) | Tell the owner once, in one line: step <s>'s stage <N> is closed; any of its rows still open go out again in a new ticket, and the stage stays closed (0.26.10.29.2, R4; the line also prints for an older ticket already sent again) |
| `step-reopened <s> #<n>` (v0.26.10.27.3) | Nothing by hand: step <s> is open again, as ticket #<n> was closed outside ViD and its rows are owed a new ticket; its close is asked again once that ticket merges |

## GitHub manual (GM M8: a ticket is decided, at a commit of main; FB-5 B1.4: or on its own pull request)

By GM M8 a ticket is decided, never a piece. The team asks on the ticket's issue, a comment whose first line is `vid: decide <a commit of main, 7 to 40 characters>`, or on the step's
own pull request, one whose description's first line is `ticket: #<that ticket>`, at its head. A piece's pull request, whose line names a
sub-issue or no ticket of ViD's, is never decided or answered, and a merge alone decides and closes nothing. `sh checks/round.sh step`
decides nothing: it prints `decide #<n> <commit>` for each ticket owed a decision, and each is decided through `round.sh accept`, the one
entry of every decision here (GM-4 E13), in /vid next's step 2 or by the owner's command. A later ticket whose every test is accepted already
(a follow-up whose rows the step's first ticket had accepted) is listed so too, at main's newest commit unless an ask of the team's
lists it already, and `accept` records it accepted at that commit of main, posting nothing but the answer to an unanswered ask:
`accepted #<n> <c12>, every row accepted already`. Only a follow-up or a reached ticket, owed no review of ViD's own and with no piece
merged under it, is accepted so; any other ticket whose tests were all accepted elsewhere is decided as every ticket is, so ViD's own
review and its requests hold it until the team has done what they ask. At a commit of main the ticket's acceptance is
its merge: the step's close reads it there (the vid-step-close skill). Asked on its own pull request, it is decided from the reports at
that head and answered there, once; nothing is on record until that head is merged on main's own line, and then the next call, or the
same one when it was merged already, records the acceptance at that merge and posts nothing.

**The team's own rules** (FB-5 B1.7). A team that already works to rules of its own is not told twice: on the owner's words, `sh
checks/planner.sh setup team-rules <a path or a link, or none> --words "<their words>"`. While it is on record the text for the team is
neither written nor said to be owed, whatever it becomes, and the two lines of a decision that are about form alone are told to the owner
in place of the team. It is the owner's to say; never ask it.

**The rule** (FB-3 A1): a test that passes in the team's own results at the commit of main, with ViD's own review of the ticket, is proof
enough. A result report is any `vid-results/<id>` branch's own folder (but ids beginning `red-`, `req-`, `grade-`, `sort-`, `deploy-` and
`stopped-`), by anyone, with any results files, whose commit is the one decided or holds its very files; all of them are read as one. A row
passes when one file shows it passing and none shows it failing. A run that failed first, a deliberate break and a `covers:` count are
read when the team gives them, never asked.

| Line | What you do |
|---|---|
| `decide #<n> <commit>` | `sh checks/round.sh accept <n> <commit>`, in /vid next's step 2, its lines said as below |
| `review #<n> <c12>` (FB-3 A1.3) | Nothing is decided yet, and the ask stays owed: every row passes, and ViD's own review is due. Make it now, as "The review" above says, then the same `accept` again |
| `decided #<n> <c12> ticket: …` | Posted once, on ticket #<n>'s issue, or on the step's own pull request when the ask is there: say it in one line, with each row it names. A `not yet` is the team's to act on: `passed at <c12>, not at this commit` is results at other files; a `request <row> — …` line asks one added test, and holds that one decision alone; one naming `no Decisions section — #<p>` waits for the team to add the section to that pull request's description, or `Decisions: none`, and ask again (a ticket whose writing asks for none is told it, and not held) |
| `decided #<n> <c12> ticket: not yet — not on main` | The commit asked is not on main's own line, so no row moved: say so, and that the team asks again at a commit of main |
| `accepted #<n> <c12>` | Say it once: ticket #<n> is accepted at <c12>; its acceptance is its merge, so its step's close is owed there |
| `accepted #<n> <c12>, every row accepted already` | Say it once: ticket #<n> held only tests accepted already, so it is accepted at <c12>, nothing posted but the answer to an ask of the team's; its issue stays open until the team closes it |
| `accepted #<n> <m12>, the merge of pull request #<p>` (FB-5 B1.4) | Say it once: accepted at that pull request's head, it was merged, and its acceptance is on record at the merge, <m12>, where its step's close is owed. Nothing was posted |
| `decided #<n> <c12> ticket: accepted` with no `accepted` line after it (FB-5 B1.4) | The head of its own pull request is accepted, and the pull request told so; nothing is on record until it is merged with that head |
| `undecided #<n> <c12> — <why>` (FB-5 B1.5, B1.6) | Say it, at each call, as the line says it: nothing was decided, recorded or posted for that ask. With another of the ticket's pull requests open, the owner may still decide it by the command the line names; never run that unasked |
| `lacks #<n> <c12> — <what>` (FB-5 B1.8) | Tell the owner in one line, for them alone: what the team's older form did not hold. Post it nowhere, and tell the team nothing of it |
| `accepted #<n> at <m12>; its close runs there` | Nothing more: the ticket was accepted already, and nothing was decided again. An open ticket's ask was answered at the commit asked; on a ticket closed on GitHub no ask is read and nothing was posted |
| `refused #<n> no results on main; …`, `refused #<n> no results at <c12>; …`, `refused #<n> no results at <c12>, the head of pull request #<p>` (FB-3 A1.3, A4; FB-5 B1.6) | Nothing was posted: no result report that counts there is in yet. Say so in one line, with the `missing …` line (FB-6 A2.2) and each `report left out` line after it, and the command it names for a ticket the owner accepted outside ViD; never run that command unasked |
| `decided #<n> <c12> ticket: not yet — no results`, then `missing #<n> <c12> — …` (FB-6 A2.2) | The team's ask at a commit of main with no result there, answered once on the ticket with what is missing and, when there is one, the pull request whose last commit would count. No row moved and nothing is on record: say it in one line, with each `report left out` line; the team sends the report and asks again |
| `refused #<n> no published ticket that is not withdrawn` | Nothing was posted: say which number was named |
| `context closed #<n> <words>` (FB-6 A1.3), `refused #<n> closed on GitHub before its acceptance: …` | Tell the owner, at every call, own work on or off, as the line names it: ticket #<n> was closed on GitHub before ViD accepted it. Closed as completed, it is decided like an open one: the team's ask is the `context ask` line above, or, accepted at its own pull request, the command it names records it. With no ask, or closed as not planned (refused at `accept`), it stays told until the owner chooses: `/vid:vid-accept-step <n> <commit> accepted "<their words>"`, when they accepted it outside ViD (FB-3 E1), or one of the ticket writer's two commands, `/vid:vid-tickets reopen #<n> "<their words>"` or `/vid:vid-tickets withdraw #<n> "<their words>"` (GM-4 E6). A ticket closed after its acceptance is not told |
| `refused #<n> its issue could not be read: try again` (FB-6 A1.2) | Nothing was decided: GitHub's read of that closed ticket failed. Say so; the next call reads it again |
| `context ask #<n> <c12> /vid:vid-accept-step <n> <c12>` | With own work off, say it with its command: the team asks ViD to decide ticket #<n> at <c12>, on its issue or its own pull request, and `/vid:vid-accept-step <n> <c12>` decides it |
| `unit-merged <p> <ticket or ->` | Nothing: the unit's merge is on record, under the ticket its ticket line names; it decides and closes nothing |
| `context unit-ask #<p> <ticket or -> <h12> [<words>]` | Say it once: pull request #<p>, a piece's, asks; nothing is owed to it (FB-5 B1.5). With own work off, /vid next's lines say it at each call, with its words: say them as they stand (FIX-BATCH-T2 F-34) |
| `context no-ticket #<p>` | Say it once: merged pull request #<p> maps to no published ticket yet, so its decisions wait; they are read again at each call |
| `decisions wait proposal` | Nothing: a re-plan analysis is fresh, so the dev side's decisions wait for it |

## The moves, in /vid next

Named in the call and passed to `next-move.sh call` as the vid-next skill's step 6 passes every move, each with the owner's own words.

- `engines "<primary> <other>…" "<words>"`: the engines the team runs, the primary first, recorded through the one writer of the
  handed record's engines line, `sh checks/results.sh declare --engines "<them>" --words "<words>"` (GM-4 F16), the owner its
  stand-in (GM-2 T4): for a project with no skeleton ticket decided, or one whose results named none, since the skeleton's results
  declare them at its acceptance, when they name them (GM-4 E4, FB-3 A1.3). No close is owed while none is named.
- `own-work on|off "<words>"`: the owner's switch of /vid next's step 2, ViD's own work (GM §6: the phase's first write is one the
  owner names), recorded in the setup; it holds from the next call.

Say each line it prints, as the vid-next skill's step 6 says: `done engines <them>: …`, `done own-work on: …` or `off`, or what was
refused and why.
