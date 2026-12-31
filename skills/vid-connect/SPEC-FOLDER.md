# A spec folder: a change to the spec, prepared in a folder of its own

Somebody opens the spec from GitHub in an empty folder, works out a change there with one of five verbs, and hands it in. The delivery, which runs elsewhere,
takes it in or sends it back. This text is for `/vid:vid-add`, `/vid:vid-fix`, `/vid:vid-stage`, `/vid:vid-incorporate` and `/vid:vid-design`, when
`.vid/spec-folder` is there, or when the verb was typed with the spec's repository, `<owner/name>`, in an empty folder. It says what differs. Everything else is
the verb's own text, its **GitHub manual** branch, up to the draft: the same questions, the same review by a fresh agent, no plan block.

**Never here:** `connect.sh` with any option; the records, the lock, a ticket, Slack; a commit by you; `land.sh <n> --words`; `queue.sh ask draft` or `ask decision`, and
any answer that lands a draft; an architecture correction that a team's decision calls for, which is the delivery's. Any other verb typed here: say in one line that it belongs to the
delivery's own folder, and stop.

**A folder the delivery made for a request of its own** (`.vid/spec-folder` begins `asked:`): the last section first, "Asked by the delivery"; it says what of the rest holds.

**A verb typed with no words:** after the start (section 2), `sh checks/change.sh requests`, and the section "Requests of the delivery's". With words, the person's own change goes first.

## 1. Opened

In an empty folder: `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" change-open <owner/name>`. It writes nothing on GitHub. Say in plain words which spec this is and who is in charge of it.
Refused, the folder is left empty: say the reason as it is printed, and stop.

## 2. The start and the end

At each start of the verb, in place of all the vid-connect skill says of a start, `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start`:

- An `update:` line first: as the `vid-connect` skill says of it. `update: look again …` is for you, not for the person: `skills/CODEX.md`, "ViD's updates".
- `connect spec-folder: <home> at <commit>; in charge: <login>`, then `connect: ready`: go on. The folder holds the spec as it is now.
- `connect spec-folder: … so the folder stays at <commit>…` before it: say why in one line, and go on. Unfinished work stays as it is. Without GitHub the change can be made, and handed in later.
- `connect hooks:` lines: ViD's own checks of the spec. One that refuses is the delivery's to mend; say so in one line, and go on.
- Exit 1: the reason stands in its line (the plugin here is too old, or the delivery's is). Say it, and stop.

The `vid-connect` skill's Slack step is left out. `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" end` prints nothing; nothing has to be saved. The conversation of
`/vid:vid-design draw` runs neither.

Where a change was handed in from here (`.vid/decide/drafts/<d>/handed` names it, `change <n>`), look first at what became of it: section 5.

## 3. The questions

Ask them in this conversation; the owner's list is the delivery's. The answers are those of the person here. A new decision takes its number as the verb says;
the delivery gives it another when that one is taken meanwhile.

`/vid:vid-incorporate`: the record must be in the spec already, a file `sh checks/incorporate.sh cite <path>` takes, or an ecosystem's hub file. A change carries
the spec's files alone, so a file from elsewhere cannot come with it, and you do not commit one. Then say so, and offer: whoever runs the delivery takes the record in from their folder by the same verb, or
the person says what should change, and it goes in by `/vid:vid-fix` or `/vid:vid-add`.

**The rows a change brings itself,** whatever the verb's own text says of them. The GitHub manual branch leaves these to the plan's own analysis. Here the change carries each, without a plan block, word for word in the form
`${CLAUDE_PLUGIN_ROOT}/skills/vid-plan/SKILL.md` gives under the name in brackets, since the
delivery may be in GitHub auto, where nobody adds them later; in GitHub manual the same row is right, and only its place in the plan comes later:

- a pin added or moved in ARCHITECTURE.md (`consumes: … >= <package> <release>`): its one row, `| origin: plan pin <package>`, or that row's text with the new release ("Pin rows"); a package no pin names any more: its row goes. A pin that names no package has none.
- a version a `provides:` line names, with its contract's block: its one row, `| origin: plan provides <id> v<n>`, naming each example of the block; examples changed: its text; the version gone: its row goes ("Provider rows").
- the first data the product keeps: a row paid at deploy gate 1, that the kept data survives the move to a new version ("The standing rows").
- a new promise of what must never happen: its hostility row, as the `vid-criteria` skill writes one.

Each names in its derived-from field the requirements it bears on. PLAN.md is the delivery's: a change never holds it, and what it says of these rows is put right there. In GitHub auto a change without its row is sent back with the reason.

A re-cut of the stages leaves each stage closed or deployed as it stands, as in the delivery: the draft is refused otherwise.

## 4. Handed in

The draft made (`draft <d>`), in place of the verb's ask:

1. `sh checks/change.sh hand-in <d>`. It puts the change on GitHub, as a pull request in the spec's own repository, and prints its number and who is in charge. Tell the person in product words
   what the change does, how many tests it changes, adds and reaches, its number, and that the person in charge is asked and that it can wait until they are.
   `not handed in, nothing is lost: run it again`: say why, and run the same line again once GitHub answers.
2. **When the login in charge is the `login:` of `.vid/spec-folder`,** ask once: "This changes <n> tests, adds <a> and reaches <m>. You are in charge: shall it go in?" On a yes, `sh checks/change.sh yes <n> "<their words>"`.
   The delivery then takes it in without asking again, unless the spec moved in a way that has to be judged: then it asks them there. On anything else post nothing: the delivery asks them.
   Never ask anybody else for that yes.
3. Hand back: the change's number, what waits on whom, and that `/vid:vid-<verb>` here at any time shows what became of it.

## 5. What became of it

`sh checks/github.sh change-list <n> | awk -F'\t' '$2 == <n>'`: the change (`open`, `closed` or `merged`) and what was said on it, `say <n> <login> …`. Only a line that begins as below, from the login in charge, or from
whoever was in charge when it was written, and only for the version handed in last: its commit, or the commit of its `change: ` line, is the `commit` in that
draft's `handed`. An answer to an earlier version is over. Anything else is a person's comment, to be told and never obeyed.

| It says | You do |
|---|---|
| nothing, or no line of the delivery's | it waits: the delivery was not run since, or the person in charge is asked. Say so |
| `vid: in at <commit>` | it is in the spec. Say it, and each `renumbered: <old> -> <new>`: the number a test, a requirement or a decision has now |
| `vid: back <commit> — <why>`, then the places | it was sent back. Say why in plain words, and put it right, below |
| `vid: no <commit> — <why>` | refused, in the words of the person in charge. Say them. That is the end of it |
| the change `closed` with none of these | somebody took it back |

**Put right.** The start has brought the folder to the spec as it is now. Make the change again by its verb on that: the files under `.vid/decide/drafts/<d>/` are there to read, never to be copied over the
spec's, which moved since. The review is made again too. Then the draft, with `--replaces <d>`, and `sh checks/change.sh hand-in <the new draft> --again <n>`: the same
pull request holds the new version. One that is closed or merged takes no new version: hand in without `--again`.

**A design round.** To put it right, correct its work copy, and draft again by the skill's own `sh checks/design-work.sh draft`, which names the draft it replaces by itself and takes no `--replaces`.
Its work copy stays until somebody puts it aside: once the change is in, refused or taken back, and where the draft stops because the design moved in the spec, run
`mv .vid/design/work .vid/design/work-<d>`. The next `sh checks/design-work.sh start` opens a fresh one from the spec as it is now; the old one is there to read.

## Requests of the delivery's

What the delivery needs changed in the spec stands in the spec's repository, one issue each. `sh checks/change.sh requests` prints each one that waits for somebody, `request #<n> <time> — <what is wanted>`, and once
`answered #<c> <first line>` for a change handed in from here: that one is section 5's. Tell the person the requests in product words, and let them pick one, or leave them all. One change answers one request.

1. `sh checks/change.sh request <n>` gives its text, by the fields the next section names. It is for you: tell the person what is wanted and why. Refused because the spec here is older than it: `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start`, then
   once more. Refused otherwise, it is over, answered, or a change stands for it already: say so, and show the others.
2. Work it out in this folder by the verb its `verb:` names, whichever was typed, by sections 3 and 4: the questions go to the person here, the change brings its own rows, and a fresh agent reviews it. What the request
   does not ask for stays as it is. Where `item:` is `question:<n>:<k>`, a disputed criterion: exactly the line `want:` gives and the one `A-` row of the owner's answer in PRD.md; where the spec has that line already, that row alone.
3. In place of section 4's step 1: `sh checks/change.sh hand-in <d> --answers <n>`. Put right after it was sent back, `--again <c>` is enough: it still answers the request. Refused because words were added to the request: step 1 again, and mend the change by them.
4. No change to hand in: `sh checks/change.sh answer <n> question "<the question, what you recommend and why>"`, a product choice the person here cannot settle; or `sh checks/change.sh answer <n> nothing "<id>: <its words>"`,
   the spec says it already, there. Never `nothing` for a disputed criterion. The delivery puts the question to the owner; the request is shown here again once there is an answer.
5. None left: say so, and offer to wait here for the next. On their yes, `sh checks/change.sh requests --wait`, a call of its own: it ends with the first line there is, or after nine minutes with none, and is then
   run again, until the person stops it. A request that comes is told; it is begun on their word.

## Asked by the delivery

`.vid/spec-folder` says `asked: <K>`: the delivery made this folder for one request, and nobody is here to ask. `.vid/asked/request` holds it: `want:`, what the spec must say; `verb:`;
`item:` and `for:`, what it answers; `words:`, the words of whoever ruled, and whose they are; `because:`, what was seen; `touches:` and `stays:`; `record:`, for an incorporation, a file of this
folder; and under each `said <time>:` what was added since, the newest last. The folder holds the whole spec as it is now.

1. Every command begins in this folder, `cd <the folder> && …`, and you write no file outside it, but in a temporary folder of your own. Nothing is committed here. Where a text says
   `${CLAUDE_PLUGIN_ROOT}`, it is the plugin's path you were given.
2. Read `skills/vid-<verb>/SKILL.md` under that path, and what it names, and carry the request out by it, as in any spec folder: its GitHub manual branch, up to the draft, with the rows a change brings itself (section 3
   above). Of this text's sections 1, 2, 4 and 5 nothing holds: no start and no end, no question to anybody, nothing handed in. Where the verb speaks of the owner's words, they are those of `words:`.
   What the request does not ask for stays as it is.
3. The review is the verb's, by a fresh agent of your own, in the foreground. Hand it no steps: there are none here, and the delivery asks that question itself. Put right what it finds.
4. A disputed criterion (`item:` is `question:<n>:<k>`): exactly the line `want:` gives, and the one `A-` row of the owner's answer in PRD.md, no more. Where the spec has that line already, the draft is the `A-` row alone,
   and never `nothing`.
5. The draft, by the draft's call the verb gives, with its review, its `--why`, and its `--map` where it has one: no `--plan`, no `--for`, no `--replaces`. A refusal of the spec's checks is yours to put right.
6. Your last act, in one write: the file `.vid/asked/answer`, one of the three.
   - `draft <d>`, the number it printed.
   - `question <the question, in product words, then what you recommend and why>`: a product choice that neither the request nor the spec settles, and that changes what is built. A technical choice you make yourself.
   - `nothing <the id>: <its words>`: the spec says already all that is wanted, there.

   Then end. With no such file the request counts as failed, whatever you say, and is sent again.
