---
name: vid-ecosystem
description: ViD above one system, through the ecosystem's hub — one GitHub repository of plain files the ecosystem owner governs — the owner's in any mode (local auto, GitHub auto, GitHub manual). `read` shows what moved on the hub and what stands unanswered; `define`, in the owner's ecosystem folder, reconciles full local ViD projects' law files, drafts the system landscape and, on the owner's yes, proposes the hub's first shared files; `join`, in a system's own session, writes the system's block through the mode's door, records the hub's main it read and proposes its systems/<name>/ folder; `propose` checks a hub change and opens it as a pull request, or lays it out by hand; `impact #<n>` shows what a proposed change breaks, system by system; `accept #<n>` shows its consequences and merges it on the owner's words at the head shown. ViD creates no repository and reads no system's code. Use when the owner says "vid ecosystem", or types /vid:vid-ecosystem read, define, join, propose, impact or accept.
---

# /vid:vid-ecosystem

**In a Codex conversation,** read `../CODEX.md` (from this file's folder) whole first.

One verb for ViD above one system (docs/specs/ECOSYSTEM.md). The hub is one GitHub repository of plain files, the ecosystem's,
governed by its owner; it is not a ViD project. ViD reads six forms of it and no other (`interfaces/<id>/interface.md`,
`systems/<name>/system.md` and `index.md`, `outside/<name>.md`, `decisions/E-NNN.md`, ECOSYSTEM.md's person lines); it writes to it
only by a pull request (`propose`) and merges in it only by `accept`. A system's pin is the `vid-ecosystem` block of its
ARCHITECTURE.md; a provided interface version's contract is a `vid-contract` block beside it (below); a stage's need of the hub
is an `outside:` line of STAGES.md's `vid-stages` block.

Every script line below is `sh "${CLAUDE_PLUGIN_ROOT}/checks/ecosystem.sh" …` (written `ecosystem.sh …`) or
`sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" …` (written `github.sh …`), run at the top of the folder the part names. Each prints
what it did or why it refused; show the owner its lines as they are, never a summary in their place.

The hub is made by the owner, by hand, with its GitHub settings; ViD creates no repository, opens no App, workflow or nightly job,
and reads no system's code nor any repository but the hub and the system's own. In develop no run makes a GitHub call; `impact #<n>`
and `accept` are the stated exceptions, each on the owner's own command, to the hub alone.

## read — what moved on the hub, and what stands

`ecosystem.sh read`, in a system's own folder: two GETs when nothing moved (none in develop, which reads the owner's clone named in
`.vid/ecosystem`'s `clone:`), a fetch into `.vid/hub.git` and `.vid/round/hub` written when something did. In GitHub auto and GitHub
manual the round's read runs it already (`round.sh step`, `round.sh read`); in develop, vid-develop runs it at the run's start and
at each stage close. Here it is the owner's command, at any time. Its lines:
- `hub-changed <main>`: judge `.vid/round/hub` against this system's own spec, once, and record it — `ecosystem.sh judged <main>`
  for nothing relevant, `--pending <path>` for each file that is, `--drop <path> "<the owner's words>"` to leave one. A relevant file
  stands as `hub-pending <main12> <path>` until the owner answers it through vid-incorporate (the hub file at that commit is the
  record, cited as its blob link), whose landing runs `ecosystem.sh judged <main> --answered <path>`.
- `hub-proposal #<n> <head12>`: judge the proposal (impact, below) and record `ecosystem.sh judged-pr #<n> <head> fine|breaks
  "<why>"`.
- The standing lines, `hub-pending`, `eco-due` (critical), `eco-index`, `eco-provides`, `eco-seam`, and `unread <path>:<line>`:
  items of the owner's list, never the dev side's. Each carries its why. `eco-provides <id> v<n>` alone: a REQ row the version's
  `provides:` line names differs from its `defined-at` commit; `eco-provides <id> v<n> <why>` for the rest: the system's contract
  block differs from the hub's copy on main, the hub serves a version of an interface this system provides that no `provides:`
  line names, a `provides:` line has no `vid-contract` block. `eco-seam <SEAM> <why>`: a pin's seam row not naming its version,
  the copy of a pinned version's block that differs from, or is missing against, the hub's at the pin's commit, a seam row of a
  member system with no `peer:` or a peer that is neither a member nor `outside`, a member seam no pin names, a pin's seam whose
  peer is not its provider.

`ecosystem.sh landscape [<commit>]` draws the system landscape from the hub's files at one commit (the hub's main when none): show
its Mermaid diagram on the page or in the chat. It is drawn on demand and never committed.

## define — in the owner's ecosystem folder

`/vid:vid-ecosystem define <project folder> <project folder> …`, run in the owner's ecosystem folder: a local clone of the hub the
owner has already made, with `.vid/ecosystem` naming it (`hub: <owner/repo>`, `clone: .`). With no hub it stops and says so, and
makes nothing: no file, no folder, no proposal; ViD creates no repository. `ecosystem.sh landscape` refuses there with no hub named
or no clone of it — that refusal is define's stop.

Its inputs are full local ViD projects, not exports (an export leaves out ViD's records and its plan). Read their law files alone:
PRD.md, ARCHITECTURE.md, DECISIONS.md, INVENTORY.md's seam rows and STAGES.md's cards — never code. A missing file is listed and
asked about, never guessed.
1. **Reconcile.** Each system's outbound seams and stated needs against what another's requirements provide. List each mismatch,
   by its kind:
   - a need no one provides;
   - an offer no one uses;
   - two sides naming, versioning or directing one interface differently (another name, another version, the call the other way);
   - one decision written differently in two systems.
2. **Draft at one level, the system landscape:** the systems, one box each; the outside systems; the people who use more than one
   system; the interfaces as arrows, each with its provider, its defining rows and its first version; the cross-system decisions.
   No container or component of any system: that stays inside each system.
3. **Review and ratify.** One fresh agent checks the draft against the specs, as vid-row-review does for the rows ViD adds: spawn it
   (the Agent tool, general-purpose, no model override) with the draft and those law files verbatim, and nothing else; run it in the
   foreground and wait for it. Each mismatch it or the reconcile found becomes a question to the owner with a recommendation, all on
   one page; the owner answers there or in the chat.
4. **Write,** on the owner's yes alone: the shared files go up as proposals (propose, below), each through impact and accept:
   ECOSYSTEM.md with its people (`person | <role> | uses: <system> <system>…`), the decisions, the outside systems, and each interface
   file at `drafted` for its provider. Define writes no systems/<name>/ folder and nothing into any system; each system joins in its
   own session.

## join — in a system's own session

`/vid:vid-ecosystem join`, in the system's own folder, in its mode. The owner's merge of its folder makes the system a member.
1. **The block, through the mode's door.** Writing the `vid-ecosystem` block is an architecture change, the owner's: draft it from
   the reconcile of this one system against the hub (its `provides:` lines from PRD.md's rows, its `consumes:` pins each citing the
   hub file at a commit, `via` its seam rows), and land it through the door the mode has for the owner's architecture changes — in the
   GitHub modes the landing (`land.sh draft`, then the owner's yes), in develop vid-incorporate's develop landing. ARCHITECTURE.md
   and DECISIONS.md change together; each `via` seam row is amended in the same landing (its purpose names the pin's `<id> v<n>`,
   its `probe:` back to `owed`, or `unreachable-risk(credentials not-yet)`), each seam row names its `peer:` (the member it
   reaches, or `outside`), and each pinned package gets its row asserting the installed release. A member `via` seam (its
   `peer:` a member, not `outside`) is set instead to `unreachable-risk(contract <id> v<n> at <pin12>)`, `<pin12>` the first
   12 hex digits of the commit the pin's link cites, and a `place: dev` on it is dropped: it is owed at staging
   (vid-test-inventory §4.2). A seam whose purpose names a `provides:` line's `<id> v<n>` and whose `peer:` is not `outside`
   (a seam that sends) is set to `unreachable-risk(contract <id> v<n>)`, whether or not its peer has joined yet, and a
   `place: dev` on it is dropped too. The copy lands in the same
   ARCHITECTURE.md change: for each pinned version whose interface holds a `vid-contract` block at the pin's commit, that block,
   verbatim, as `ecosystem.sh parse contract <id> v<n> @<the pin's commit>` prints it (the 40-hex commit of the pin's link); one
   copy per version, whatever the pins of it; a moved pin replaces it, and it goes with its version's last pin. A provider's `provides:` version with a block gets its provider row (below).
2. **The baseline.** `ecosystem.sh baseline` records the hub's main it read as `baseline <main>` in `.vid/hub/log`: the first read
   lists every change after it.
3. **The folder proposed.** `ecosystem.sh index` writes `systems/<name>/index.md` as it is generated now, into a candidate folder;
   propose it (below). A provider's ViD takes its interface files over at its join, in the same proposal.
4. **The list,** shown to the owner: the interface files the session judges relevant to this system; the read's `eco-seam` lines,
   which `ecosystem.sh read` gives at every read, not once (the seams with no `via` among them: a member seam no pin names, which
   may be a pin not written yet; a seam row with no `peer:`; a pin's seam whose peer is not its provider; a copy that differs or
   is missing); a missing STAGES.md (a one-stage system that must hold on an `outside:` line writes a one-stage STAGES.md at its
   stage sitting) or INVENTORY.md. Each is asked about, never guessed.

## propose — a hub change

A candidate folder of hub paths the session writes: `ecosystem.sh index` for `systems/<name>/index.md`; the provider's
`interfaces/<id>/interface.md` from the block, the rows in force at its `defined-at` commit and the product manager's words, and under
each version's line, after its `defined-at:` line (and its `contract:` and rows), that version's `vid-contract` block copied whole,
fences and all, as `ecosystem.sh parse contract <id> v<n> ARCHITECTURE.md` prints it; a `system.md` gate line; a steward's
`outside/<name>.md` notice. The rows in force are each id's one row as `sh checks/prd.sh --effective` prints PRD.md at the
`defined-at` commit (`git show <commit>:PRD.md` into a file, then `--effective` on it), written exactly as it prints them: the
id with no `AMENDED`, never a Sources line, a superseded row or prose. Then:
1. `ecosystem.sh check <folder>`: a refusal (a pinned version retired, removed or shortened; an example of a published version
   changed or removed, `example <id> v<n> <EX-n> changed|removed`; a line that does not parse; a row not in force, `row <id> v<n>
   — not the row in force at <c12>` or `— missing`) is fixed in the folder, never sent. A row refusal opens nothing whatever the
   owner's words.
   A changed promise is a new version, with examples of its own.
2. `ecosystem.sh impact <folder>`: judge it for this system, and name the others it names. A judged break, in any system, opens
   nothing without the owner's words naming it.
3. Send it: GitHub auto, `github.sh eco-propose <folder> "<words>"` (one branch `vid-eco/<system>-<n>`, one pull request, its page in
   `pages/`, impact's result its first comment; nothing pushed from this machine, nothing merged); GitHub manual, the same on the
   owner's words, or with `spec-publish: hand` the hand form; develop, the hand form, `ecosystem.sh lay <folder> <dir>`, and a person
   opens the pull request from what it laid out.

## The contract block — a provided version's promises

One `vid-contract` block per interface version, in the provider's ARCHITECTURE.md beside its `vid-ecosystem` block:

    ```vid-contract
    interface: I-07 v1
    operation place-order — places an order and returns its number
      <its shape, in any notation>
    message order-placed — sent when an order is kept
      <its fields, in any notation>
    example EX-1 | place-order
      <the input, then the answer>
      free: <the parts of this example that may take other values>
    example EX-2 | order-placed
      <what triggers it, then the message's fields>
    ```

(shown indented here; in ARCHITECTURE.md it starts at the line's first column). A blank line is skipped and a line starting with a
space or a tab is free text, read by no line of ViD's; every other line is `interface: <id> v<n>` (once, first), `operation
<name>[ — <words>]`, `message <name>[ — <words>]` or `example EX-<n> | <name>`. Each name once; each operation and message has an
example; each example names one of them; each example id once; one block per version in a file; and its version is named by a
`provides:` line of the same file's block (the system's own) or a `consumes:` line (a copy of the hub's), so a copy left behind
when its pin moves or goes is refused. The court (`ecosystem.sh court`, at every commit staging ARCHITECTURE.md) checks this form.
The block is law: a change to it is a standalone law commit, the owner's; a dev side that needs a change asks `Question:
architecture —`. An example's text is its `example` line and the free lines under it. Under an `example` line, an indented
line beginning `free:` names the parts of that example, in its input or its answer, that may take other values (`free: the buyer,
the order number, the time`); a value the examples repeat stays one value (EX-2's order number is EX-1's). It is part of the
example's text, so a published example cannot gain or lose a free part; only a new version can. Where ViD writes a provider's
block, in every mode, it writes each example's `free:` line with the version. Every value the provider's own data assigns
(an id, a number, a time) is named free. Example ids keep their meaning: a changed
example takes a new id, and once its version is published an example is never changed or removed (check refuses it), so a changed
promise is a new version. The provider's block travels to the hub at propose, and from the hub to each consumer as a verbatim copy
at join and at the door that lands or moves a pin; the hub's interface form reads it whole.

## The contract's writing — GitHub auto and GitHub manual alone

While `.vid/RUN-STATE.md` says `mode: tickets`, a provided version's block is written by the `vid-contract` skill. Invoke it for each version a join's
`provides:` lines name that has no block, once the join is done and its call has ended, and for a version the read's `eco-provides <id> v<n> no
vid-contract block in ARCHITECTURE.md` names. In `/vid run`'s own conversation do not invoke it: tell the owner, in one line, to type `/vid:vid-contract <id> v<n>` in a new
conversation opened in this folder, and go on. It lands the block through the door and proposes it to the hub. A project that works locally does not read this part: its blocks are written as the parts above say.

## impact — what a proposed change breaks

`/vid:vid-ecosystem impact #<n>`: `ecosystem.sh impact #<n>` lists the hub's pull request, fetches it into `.vid/hub.git` (develop
too, never the owner's clone) and reads its comments: the systems it names mechanically (each pin, cite and `outside:` line on what
changed; a gate's change names who waits on it), the hard breaks, and each system's verdict from the comments naming the current
head alone — a system that has not judged is `not judged`, never fine. Judge it for this system against its own spec and record
`ecosystem.sh judged-pr #<n> <head> fine|breaks "<why>"`; in GitHub auto that posts the verdict, in GitHub manual it records alone
and `/vid:vid-ecosystem impact #<n> post` posts it at the owner's command. A moved head is judged again.

## accept — the ecosystem owner's verb

`/vid:vid-ecosystem accept #<n>`: `ecosystem.sh accept #<n>` fetches into `.vid/hub.git` (in develop too), reads every page of the
pull request's comments, and runs check and impact at its current head against the hub's main as fetched. Show its page whole: what
the change is (a new interface, a new major version, an additive change, a notice, a gate, a join, a retirement) and whether the
merge is a ratification; each system breaks, fine or not judged, and what it must do by when; check's result; whether an interface
change carries its team's `changes/<release>.md` (nothing is refused for it). It ends with the line to authorize it:
`/vid:vid-ecosystem accept #<n> <head12> "<your words>"`.

The owner's words and that head: `ecosystem.sh accept #<n> <head12> "<the owner's words>"`. It lists the hub's main again just before
the merge: a main moved since the check, or a moved head, is refused and the page shown again; a hard break is refused until the pull
request changes. Else it merges at exactly that head (`github.sh hub-merge`, with `--admin` while `.vid/ecosystem` says `bypass: yes`,
the owner being the ruleset's bypass actor), posts the owner's words and the consequences on the pull request, and records
`accepted`. Never pass words the owner did not give, and never a head the owner did not name. ViD merges in the hub through this
verb alone. The accept is the ecosystem owner's ratification of the hub; it changes no system's spec: each system adopts a hub change
only through its own door (read, above).

## Decision rights

- Every change to the block is an architecture change, the owner's: a pin, a `provides:` line or an `outside:` line lands only
  through the owner's door — vid-incorporate of a hub file, join, or the answer to an architecture question — with ARCHITECTURE.md
  and DECISIONS.md changed together, the decision's `applies-to:` naming the rows and requirements the pin bears on (its `via` seams
  named in its text), and those rows amended.
- The dev side never changes the block, a pin or an `outside:` line, and never writes to the hub, but for one file: an engineer of
  the provider's team adds `interfaces/<id>/changes/<release>.md`, the team's schema difference, as a commit to the hub pull request
  that proposes the change. A DevAgent writes nothing to the hub. A DevAgent or engineer who needs another version, a new interface
  or another provider posts `Question: architecture —` on its ticket, and the merge waits for the owner's ruling; an `outside:` hold
  thought wrong is raised as a stage's hold.
- ViD's own lines — `hub-pending`, `eco-due`, `eco-index`, `eco-provides` and `eco-seam` — are the owner's items, never the dev
  side's.
