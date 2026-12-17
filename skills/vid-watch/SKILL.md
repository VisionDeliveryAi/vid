---
name: vid-watch
description: The engineers' watch of their own DevAgent, in GitHub auto and GitHub manual — start a watch session in a watch folder with the watch note, read GitHub whole into the cards (every decision of the project, in five families, with its facts and flags), open the DevAgent console beside the chat, and act on each line the console sends. Observe is this skill; decide is vid-watch-trace, act is vid-watch-act. Never an owner's verb and never run in a ViD project. Use when an engineer types /vid:vid-watch <watch note>, says "watch", "refresh", or a console line beginning `watch ` arrives.
---

# /vid:vid-watch <watch note>

The watch loop's start and its first part, observe (ENGINEERS-WATCH EW-0, EW-1, EW-5, EW-6). An engineer is a person on the team who
keeps one DevAgent running and watches its work. This conversation is the engineer's watch session: it runs in the engineer's watch
folder, on the engineer's own GitHub sign-in, and every script call is `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" …`, run in that folder.
Each part of the loop is one skill, called alike by the console's presses and by the chat: observe here, decide in `vid-watch-trace`
(`/vid:vid-watch-trace`), act in `vid-watch-act` (`/vid:vid-watch-act`).

## The start

1. **The watch note** is `<watch folder>/watch-note.txt`, the engineer's own, four lines and nothing else: `repo: <owner/name>` (the
   code repository), `login: <their GitHub login>`, `devagent: <the name of the DevAgent they keep>`, `environment: <how their local
   stack comes up, in words>`. No ViD state and no secret. Given a path to a note in another folder, say in one line to open the watch
   folder (`cd '<folder>' && claude`, then `/vid:vid-watch watch-note.txt`) and stop. Given nothing, ask in one line for the four
   lines and write the note when the engineer gives them.
2. **Never in a ViD project:** `watch.sh` refuses to run in a folder holding .vid or PRD.md, and the console never draws there. Say
   so in one line and stop.
3. `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" refresh`. It reads GitHub whole (the registry issue, the board, every ticket and
   pull request that names one, their comments, the watch issues, and the code repository's report branches and this DevAgent's
   notes by a bare fetch) and writes the cards and the console's file, `.vid-watch/console.json`. Show its two lines, `as of <time>`
   and the counts, and any `board unread — <why>` line as it is.

**Later reads** ask GitHub only for what changed since the last one, and for everything once in 24 hours. The open panel runs the same
`refresh` by itself as the cards grow old, so it needs no press and no reminder from you; an engineer who wants it now types `watch refresh`.
One read or rebuild runs at a time in a watch folder, and one that finds another under way waits for it, up to 3 minutes: give every
`watch.sh` call that reads or posts a limit of 5 minutes, and never stop one that waits. On a large project the first read can take
longer than that: stopped at the limit, it goes on where it was, so run `refresh` again until it prints `as of`.

**A post is said as soon as it is made,** its line first, then the cards made again. Should that fail, one more line says
`the cards were not made again (<why>); the next refresh makes them`: what was posted or marked stands, so never do it again; say so and
run `refresh` later.

## The cards

Each decision on GitHub is one card with fixed fields: what, who, why, when, binds, held by, undo, moved, overlaps, struggle and
checked. A field with no source says `not found`, never a guess. Five families: **P** product (the spec's decisions and answers, its
defaults, the questions the dev side went on from with a default), **B** build (an open pull request's Decisions lines, the dev side's
recorded decisions), **T** test (stand-ins, staging differences), **A** acceptance (each head's decision, rows accepted short, grader
findings), **O** the owner's (the board's rulings, the answers a ticket quotes).

Flags are facts, never a score: 1 stands on a stand-in, 2 accepted short, 3 defaulted, 4 repeats, 5 wide and unheld, 6 no reason, 7
moved, 8 struggled; and the engineer's own agent's readings from the code, drawn dashed: 9 too small, 10 costly to undo, missing its
part, 11 unrecorded. `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" list` ranks them by the strongest flag, a doubt first within it, then
the engineer's own modules, the most dependents, the newest; cards with no flag come last. The list holds the engineer's modules and
DevAgent's cards, and flags 1, 2 and 4 on every list (`--all` for every card; `--family`, `--flag`, `--module`, `--stage`, `--who`,
`--new`, `--size` narrow it). `card <id>` shows one. A card logged fine or raised leaves every list until it changes; one logged
doubt stays, first in its flag, for everyone.

**Coverage** is counted, never a percentage: each check is one comment on the engineer's log, and ViD counts the checks by family.

**The agent's readings** stay in this watch folder, never posted: having read the code, the engineer's agent marks
`sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" mark <id> flag 9|10|11 "<why>"`, `mark <id> size read|probe|real`, or names a decision a
merged diff shows that no Decisions line names, `unrecorded <pull request> "<what>"`. A reading that matters becomes a check or a
finding, which are on GitHub.

## The console

In the desktop app the console opens beside the chat by itself, titled `DevAgent <name>`, read from `.vid-watch/console.json`: its tabs
DevAgent <name>, Today, Decisions, and Project when the board's `watcher:` line for this login says `project: yes`. Moving between tabs,
opening a decision, the filters, the ticks and the hours are the panel's own and send nothing. A press that acts sends one line; act on
it at once, through the skill named:

| The line | What to do |
|---|---|
| `watch fine <id> [<id>…] [— <note>]` | vid-watch-act's Log: `post checked <ids> fine "<note>"`; with no note, write one short line of your own saying what in the record settled it |
| `watch doubt <id> [<id>…] [— <note>]` | the same, `doubt` |
| `watch ask <id> — <question>` | vid-watch-act's Ask |
| `watch probe <id>` | vid-watch-trace's experiment, written before anything runs, then vid-watch-act's Probe |
| `watch decide <id> — <what> \| why: <why>` | vid-watch-act's Decide |
| `watch draft <id>` | vid-watch-act's draft: the finding's fields filled from the card and its probes, into the console by `form` |
| `watch check <id>`, then one `<field>: <words>` line a field | vid-watch-act's check, its marks into the console by `form` |
| `watch open-issue <id>`, then the same field lines | vid-watch-act's Raise |
| `watch refresh` | `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" refresh`, its two lines shown |

**What DevAgent keeps on its own machine** it posts on its notes branch, and the DevAgent tab shows it from there: the agents and
test runs going now, first in their tables and drawn running; each reported run's minutes and the tile's test minutes, summed over
every run DevAgent has posted; and DevAgent's state, the first line of Happening now (`DevAgent working since <time>`, `DevAgent waiting
since <time>`, or `DevAgent stopped at <time>: <why>`). While it is stopped nothing is drawn as going. These are as fresh as DevAgent's
last save of its notes, the notes chip's time; a DevAgent that posts none of them shows no running rows, no minutes and no state line.

Ticked ids are joined by single spaces, and ids hold spaces of their own (`si ROW-33@#57`, `ac#61 ROW-40`, `own Q14`), so split them by
the id forms, never by spaces: `D-NNN`, `pr#<p>.<k>`, `q#<n>:<k>`, `un#<p>.<k>`, `ac#<p>.<k>` and `ac#<p>` are one word; `si` and `own`
take the next word with them; `ac#<p>` takes the next word too when it is a row id (`ROW-` or `RULE-`). A note follows the ids after
` — `; with no note the line ends with the last id. The field lines come in the form's order, every field, empty ones too: kind, stage,
about (its items joined with ", "), promise, breaks-if, saw, where, evidence, proposal, same-as, hold (`no` or `asked for stage <N>`).

**In a terminal, outside the desktop app,** there is no panel: say the same views as text in the chat, from `.vid-watch/console.json` and `list`. The
DevAgent view: its head, the tiles' counts, Happening now and Expected next, each ticket's eleven rungs in DevAgent's order, the
agents and runs, the log, the questions posted, the stand-in notes. Today: the list scoped to this DevAgent and flags 1, 2 and 4, cut
after the last card whose sizes fit the engineer's hours (2 by default; `read` half an hour, `probe` 2, `real` 4), and five more under
the cut. Decisions: `list` with the filters the engineer names, 25 a page. A decision: `card <id>`, its family's questions,
`trace` and `reach` (its trail and questions are in the console's files too, `.vid-watch/<cardsDir>/<k>.json` by the names `console.json`
gives). Project: the board's lines, when the login has `project: yes`. Each fact in one place, as the console keeps it.

## Access and limits (EW-5)

The engineers' accounts take the triage role on the code repository: open, comment on and label issues; no push, and no
`vid-results/*` branch of theirs. They have read access to the spec repository, and nothing of ViD's state repository. On ViD's
tickets, pull requests and okays they comment only with an `EN: decision` on an open ticket of their own DevAgent (vid-watch-act's
Decide); every other word goes on watch issues. Their agents instruct only their own DevAgent, only for what the decision rights leave
to the dev side, always recorded on GitHub: never staging, production or production data. The DevAgents run on machine accounts.
Before granting read access, the owner checks what each notes branch exposes (the dev setup's `host:` and sign-in lines).

In GitHub manual the board says `mode: manual`: the same cards and forms, no DevAgent tab and no Decide; Today and Decisions are scoped
by the engineer's modules alone.
