---
name: vid-incorporate
description: Incorporate a decision record or a proposal into a ViD project's spec — the owner names the record and says, in their own words, what to take; ViD reads it, shows the map (every place the spec changes, today's text, the change, the record's words; what is left out and why; what is open), writes the amendment (decision lines citing the record, replaced lines marked, architecture and stack edits, PRD appends where a promise changes, test rows for the new risks) and lands it through the mode's own door on the owner's yes. Never looks for records. Use when the owner says "vid incorporate", or names a decision record (ADR) or proposal (RFC) to take into the spec.
---

# /vid:vid-incorporate

**In a Codex conversation,** read `../CODEX.md` (from this file's folder) whole first.

**A spec folder (SPEC-ON-GITHUB part 2).** With `.vid/spec-folder` here, or typed with the spec's repository `<owner/name>` in an empty folder: `${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/SPEC-FOLDER.md` first; it says what differs there.

One verb for a record someone already wrote: a decision record (a choice made) or a proposal (a change put forward).
The owner names it and says what to do with it ("this is a decision, take all of it"; "take the new write path, leave
the cost part for later"). Nothing else is read: a record the owner did not name is never read or acted on, and the
skill never goes looking for records. Requires an existing ViD project, else point the owner at /vid:vid-init: in develop,
CLAUDE.md with a ```vid-placement block; in ticket mode, `.vid/RUN-STATE.md` saying `mode: tickets` (no CLAUDE.md is needed). An
init under way, before its spec commit, is the one exception (§0). A technical design is a record like any other, whoever made it,
and needs no form.

Every call below is the project's `checks/` copy, run at the top of ViD's repository (the project, in develop). When
`checks/incorporate.sh` is not there, the project's `checks/` predates this verb: tell the owner it needs the refresh
(vid-develop's "Version skew"; in ticket mode, vid-connect's) and stop before any work. An init that has not copied `checks/` yet
needs none of them: §0's intake is a copy and a line.

## 0. The mode

- **develop:** `.vid/RUN-STATE.md` does not say `mode: tickets`.
- **GitHub manual:** `sh "${CLAUDE_PLUGIN_ROOT}/checks/devagent-start.sh" mode` prints `manual`. GM-3 U2: it drafts as GitHub
  auto does (one draft, one yes), so below, where a step names GitHub auto, GitHub manual takes it too.
- **GitHub auto:** `mode: tickets` otherwise.

**Who is in charge of the spec (SPEC-ON-GITHUB R4).** In develop, when this starts, and again right before each commit of §5's, `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" copy held`; after the last of
those commits, the same with `copy push`. Anything either prints, or a failure: `${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/COPY.md`.

**The overview's texts.** After the approval's last commit, or once the landing has reported `landed`, where the project
has an OVERVIEW.md and this is no spec folder: `${CLAUDE_PLUGIN_ROOT}/skills/vid-view/TEXTS.md`.

**Asked by the delivery itself (THREE-LAYERS, step 2).** When a `door:` line, a finding or an answer of the run's or the call's brings you here, nobody having typed the verb in this folder, and `.vid/tw/settings` has a `spec-writer:` line: `${CLAUDE_PLUGIN_ROOT}/skills/vid-answer/ASKING.md`, in place of all that follows; when a person typed it here, go on here.

**Work kept before** (GitHub auto, GitHub manual). First, `sh checks/incorporate.sh work`. When it prints, an incorporation
was under way here: tell the owner in plain words which record (each cite of its first line), from which commit (`base=`) and
how far it got (`reached=`: `rows` the rows ratified, `map` the map shown, `review` the review written). At `reached=review`,
look first, before anything is put back, for a draft already made from it: one whose `.vid/decide/drafts/<n>/why` is
`/vid incorporate: <the kept words>` and whose `map` is the kept map. When there is one, `sh checks/incorporate.sh work drop`
and hand back that draft instead of a second one. Otherwise, on the owner's word, either
`sh checks/incorporate.sh work back`, which puts the kept spec files in the working tree, and go on from the step after the
one reached, with every cite it kept, the owner's words it kept and the files it lists;
or `sh checks/incorporate.sh work drop` and start over. A `work back` is taken after commits of
other files; it is refused when a spec file or a cited record changed since the base (it names each), or when the tree
holds a change that is neither HEAD's nor the kept copy's. Refused, it changes nothing: say it to the owner in one line, and
drop the work or put the tree right on their word. Develop keeps none of this: its stage event and `.vid/incorporate/<n>/` keep its work.

**Before there is a spec or a plan to change.** The record waits where it is safe, with one line in BASELINE.md's Owner hints,
`- Has a technical design: proposals/<name>.md`, and is taken in as soon as it can be. The line goes with that change.
- **vid-init at work, before the spec commit:** there is no spec to change yet. Copy the file to `proposals/<name>.md`, uncommitted,
  and write the line (in BASELINE.md as soon as init writes it); both go with the spec commit, and the architecture is written by the design. Right after that commit, before
  the stages are cut (vid-init, 7b), it is taken in as develop's below; its map then holds only what init did not write already.
- **vid-plan at work, before the first ratification:** no draft can be made yet, since a landing ratifies again what is not ratified.
  The file and the line wait in the working tree and go with vid-plan's own commits: the line with INVENTORY.md in one (alone where
  the plan added no row), the file in a commit of its own right after. Then it is taken in by an ordinary draft, before vid-plan
  hands back.
- **No plan recorded and no code yet, in a project whose spec is committed:** taken in now, as develop's below. It starts no build.

## 1. The input, the owner's words, the read

**The record** is, in every mode, a path in ViD's repository. It must be committed and unchanged:
`sh checks/incorporate.sh cite <path>` prints its cite, `<path>@<12-hex commit>`, and refuses otherwise. A path not yet
committed is committed first, on the owner's word, before it is read, so the cite names a commit (in GitHub manual
this is the only way a record the team wrote reaches ViD: the owner puts a copy in ViD's repository, or names the file, below).

**A file from elsewhere:** a file the owner names or gives, wherever it is on this machine, is copied to `proposals/<name>.md` in
ViD's repository (its own name, spaces made hyphens; another file of that name there: the next free `<name>-2`) and committed alone;
their naming it is the word. The copy is the record from there on. A proposal of the vid-tech-design skill, `proposals/<step>-<k>.md`,
is committed by that skill already.

In GitHub auto it may also be a GitHub link, a file at a commit or a pull request: read it with
`sh checks/github.sh record-read <link>`, which writes nothing. Each file it prints follows a line
`record: <the blob link at that commit>`; that link is the cite. A pull request of several Markdown files gives one cite
a file: pass each to `check` with its own `--record`, and each new decision line's `why:` holds the one it rests on. In GitHub manual never call `record-read` and never
read a file of the team's repositories: the record is the owner's copy, a path, nothing else.

**A hub file is a record in every mode** (ECOSYSTEM EC-3.5): a file of the hub the `vid-ecosystem` block's `ecosystem:`
names, at a commit. It is the stated exception to "never read a file of the team's repositories": the hub is the
ecosystem owner's repository, not a team's (decision D-G). Its cite is its blob link at that commit:
`sh checks/incorporate.sh cite https://github.com/<hub>/blob/<40 hex>/<path>` prints the link, and refuses a branch
link, another repository or a commit the mirror does not hold. Read the file from the mirror, never from GitHub:
`git --git-dir=.vid/hub.git show <commit>:<path>` in both GitHub modes, `git -C <clone> show <commit>:<path>` in develop
(the clone `.vid/ecosystem`'s `clone:` names). For a `hub-pending <main12> <path>` item the commit is the one its
`pending` record of `.vid/hub/log` cites (its last field: the main, or for a deleted file main's last commit holding it).

**The owner's words** say what the record is and what to take; for a proposal of the vid-tech-design skill on a mark they are the
answer to its question, `own:<id>`. Keep them verbatim: they go into the draft's `--why`
(GitHub auto, GitHub manual) or each commit's `Owner: "<words>"` trailer (develop). The owner asked for the
incorporation, so every incorporation waits for their yes, technical or not.

**The read.** Before writing anything, read the law in the order every door reads it: CLAUDE.md, PRD.md (base and
appends), BASELINE.md, ARCHITECTURE.md, DECISIONS.md; then the record, whole.

## 2. The map

The map is a file kept with the amendment, one entry a line (blank lines and lines starting `#` are skipped):

- a change: `<file> | <where> | today: <text, short> | change: <text, short> | record: <its words, short>`. For a new
  decision line `<where>` is its id, `D-NNN`; for a marked line, the marked line's id; elsewhere a section, row or line.
- `left: <file> | <where> | <why>`: a place the record names that the owner's words leave out, or a decision that
  brings no row (§4).
- `open: <question>`: anything the record leaves undecided. A link the record makes to an id (a decision, a
  requirement, a row, a section) that the spec does not hold is an `open:` line.

Its counts are `sh checks/incorporate.sh check`'s last line, `map: <c> changes, <l> left, <o> open`. Show the owner the
map and its counts in one plain message. Where it is kept: in GitHub auto and GitHub manual `land.sh draft --map` keeps it with the draft;
in develop it is `.vid/incorporate/<n>/map` (n the next free number), with the HEAD before the
amendment's first commit in `.vid/incorporate/<n>/base`.

In develop the map comes in **two parts**: the first holds the spec text (architecture, stack,
decisions, PRD) and its counts; the rows' lines (their changes and their `left:` lines) join it at their ratification
(§4). In GitHub auto and GitHub manual it is shown **whole**, after the rows are ratified,
and each question to the owner, the rows' and any the record leaves open, has the vid-answer skill's form ("The form of a question").

## 3. The amendment

- **Every binding part is a decision line.** A rule the record sets (what writes where, what owns what, what must never
  happen) is a DECISIONS.md line in the template's form, its number from `sh checks/decisions.sh next` (one call per
  new line, made as the line is written: each call reserves the number it prints):
  `- **D-NNN** <what> | why: <why, then the cite> | enforced: convention | applies-to: <ids and codes>` (or `| scope:
  project` when it bears on many areas). Its `why:` holds the record's cite verbatim. Its `enforced:` is `convention`:
  its rows land after it, and a reference to a test not yet there is refused. Its label names the modules it bears on
  (new modules included: the architecture lands first) and the requirements it serves that existing rows derive from;
  it names no row this amendment adds, since those are committed after it.
- **ARCHITECTURE.md never carries a rule alone.** Edit it (and BASELINE.md) so the file stays true for a reader, but
  its prose is not quoted into briefs or tickets: every rule there is also a decision line.
- **A replaced line is marked, and only marked.** For each line a new one replaces, whole or in part:
  `sh checks/incorporate.sh mark <old D-id> <new D-id>` puts `| replaced-by: <new>` before the old line's ` | why:`,
  or adds the id to the mark it has. When the old line has no label the commit hook accepts, the helper labels it
  first, alone, through `checks/decisions.sh apply` (give it `--label "applies-to: <items>"` when you know where the
  line bears; it is `scope: project` otherwise). Never edit an old line's words, and mark nothing outside an
  incorporation.
- **A promise change goes through the answer route.** Where the record changes a promise (a requirement's statement
  or fail-if, a cost, what users see), append it to PRD.md exactly as /vid:vid-add's §2 does: a dated heading naming
  the source, `(/vid incorporate)`, the answers block with the owner's answer, the items in the PRD's grammar, the
  wording lens, the whole-set review in delta mode and its findings record, and the placement in STAGES.md a new
  pilot feature needs. Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes. A record that changes no promise appends nothing to the PRD.
- **The promise-against-mechanism lens.** Only in a project whose INVENTORY.md, as the incorporation leaves it, holds a
  seam row carrying `shared:` (with none, no lens runs): every incorporation, a mechanism-only one included, runs the
  final review's lens alone (vid-create-prd, "Reviews converge"), where §5 says for its mode. Its record is a
  `### <date> — promise against mechanism, run <k>` heading under PRD.md's `## Findings`, with its `PRD.md` change line
  on the map, as append mode's own records (§4).
- **A technical design asked for.** The owner says that a part needs a technical design: the `vid-tech-design` skill, "The owner's word".
- **A pin added or moved** (a `consumes:` line of the `vid-ecosystem` block, EC-2.3, EC-10.1) is an architecture change,
  the owner's: ARCHITECTURE.md and DECISIONS.md change in the same landing. The decision line's `applies-to:` names the
  rows and requirements the pin bears on; its text names the `via` seams (a seam id is no label). Each seam row the
  `via` names is amended in the same amendment: its purpose names the interface and version it now carries (`<id>
  v<n>`, or `outside/<name>`), its `probe:` back to `owed` (or `unreachable-risk(credentials not-yet)` where the row's
  `credentials:` is `not-yet`), unpaid until the next staging pass. A row left naming the old version is an `eco-seam` line
  at the next read. A member `via` seam (its `peer:` names a member, not
  `outside`) is set instead to `unreachable-risk(contract <id> v<n> at <pin12>)`, `<pin12>` the first 12 hex digits of the
  commit the pin's link cites, and a `place: dev` on it is dropped: it is owed at staging, against the member's deployed
  copy (vid-test-inventory §4.2). An architecture change that adds a `provides:` line sets each seam whose purpose names
  that provided `<id> v<n>` and whose `peer:` is not `outside` (a seam that sends) to `unreachable-risk(contract <id>
  v<n>)`, whether or not its peer has joined the hub yet, and a `place: dev` on it is dropped. In a member system each seam row names its `peer:` (the member it reaches, or `outside`); the
  door adds it to the existing seam rows once, their `probe:` untouched. The pinned version's `vid-contract` block lands
  with the pin, in the same ARCHITECTURE.md change, verbatim, as
  `sh checks/ecosystem.sh parse contract <id> v<n> @<the pin's commit>` prints it (the 40-hex commit of the pin's link):
  one copy per version, a moved pin replacing it, the copy
  removed with its version's last pin; with no block at that commit, none. A pin may name no package (`consumes: <id>
  v<n> via SEAM-a — <hub link>`) when the system picks the version at run time; it pins each version it may pick.
- **The check.** Before the map is shown, and again before each landing:
  `sh checks/incorporate.sh check <map> --record <cite> [--record <cite>…] [--base <commit>] [--text]`. It refuses,
  naming each place, when a change is not on the map (DECISIONS.md by D-id, INVENTORY.md by row id, PRD.md by REQ id,
  the other files file by file), an old decision line's words change or a line is removed, the map names a change the amendment lacks, a new decision line lacks the cite or
  is not `enforced: convention`, a new or changed row derives from a decision id, a new row of any kind lacks its
  origin, or a new decision line has
  no row and no `left:` line. `--text` is the first part (develop): the spec text alone, INVENTORY.md
  untouched. `--base` is the HEAD before the amendment's first commit (`.vid/incorporate/<n>/base`).

## 4. The rows

The rows are the vid-test-inventory skill's (`${CLAUDE_PLUGIN_ROOT}/skills/vid-test-inventory/SKILL.md`), in
**append mode**, naming the delta as an incorporation's: the amendment's decision lines, with the REQs each one serves.
It derives over that delta with every axis, its genus lenses scoped to it, then the strength pass; presents NEW,
CHANGED, ORPHANED and UNCHANGED; and ratifies with its own questions, never one yes for items of different kinds.
- Each new row derives from the REQs its decision serves, never from a D-id, and carries
  `origin: incorporation <YYYY-MM-DD> D-NNN`; a rule row, which has no derived-from field, names its REQs after the
  D-id, `origin: incorporation <YYYY-MM-DD> D-NNN REQ-NNN`.
- A decision that serves no requirement and sets no rule a row can test brings no row:
  `left: DECISIONS.md | D-NNN | <why>`.
- A row whose premise the record changes (CHANGED) is amended in the same amendment, or named by
  `left: INVENTORY.md | <row id> | <why>`.
- Under tickets (GitHub auto and GitHub manual) and before the code skeleton, append mode stops after the
  ratification as it says: the rows are written `owed: spec-only — ticket` (or `— first stage`, or the owed form the
  inventory routes a row to, such as a deploy gate's), nothing materialised or run in ViD's repository.
- In develop, which has no planner, a pin added or moved that names a package brings its row here (EC-11): one row per
  consumed package, asserting that the release installed of `<package>` is at least `<lowest release>`, in the
  schema's form, `owed: spec-only — ticket`, `| origin: plan pin <package>` last; a package with a row gets none, a
  moved lowest release amends that row's text, a removed pin retires it.
- In develop, a version a `provides:` line names whose `vid-contract` block is in ARCHITECTURE.md brings its provider
  row here, one per version: `ROW-<n> | behavior | <id> v<n> | (process) | n/a | Each example <EX-a>, <EX-b> … of contract
  <id> v<n> (ARCHITECTURE.md) is answered as stated, through the system's real surface. Fails if an example's answer, or
  the message it says is sent, differs from what the example states. | <the provides: line's REQ ids> | owed: spec-only —
  ticket | origin: plan provides <id> v<n>`, naming every example id of the block once. A new example amends its text; a
  version no longer provided retires it. `incorporate.sh check` takes it, and refuses one for a version no `provides:`
  line names, one whose example ids are not the block's, or a second one.
- In GitHub auto and GitHub manual neither of the two rows above is written by this section: the door, the vid-fix skill's ticket-mode
  branch, says whose they are.
- A design whose question was answered (a proposal of the vid-tech-design skill on a mark): its tests and decision lines are taken
  word for word from its part "Tests and decisions", only the numbers, the cite and each row's origin added. The owner's yes stands
  for their ratification: append mode asks nothing again. A design with no such part, or one without that yes, is asked as above.
- Append mode's own PRD records (its findings, and an open question it routes to the owner) are its own appends, not a
  promise the record changes: each gets a `PRD.md` change line on the map, by its id where it has one.

## 5. The landing, by mode

### develop

Outside a develop run, in /vid:vid-add's order, so no law file is left dirty under a commit:
1. Record `sh checks/event.sh "stage name=incorporate state=start session=$CLAUDE_CODE_SESSION_ID records=34 base=$(git rev-parse --short=12 HEAD)"`;
   a session that takes the incorporation over records it again with its first `base=`.
2. Write the first part in the working tree, `check --text`, and show the map's first part. On the owner's yes, the
   commits, each through the hooks with the owner's words in `Owner: "<words>"`: ARCHITECTURE.md and BASELINE.md (the
   lines in their law regions, `checks/lawfiles`, as a law commit of its own, since a law commit holds nothing else;
   then their other lines); then DECISIONS.md, with the marks, and any PRD append (the
   decisions commit); then any placement, as /vid:vid-add places. No yes: put the files back as HEAD holds them,
   record `sh checks/event.sh "stage name=incorporate state=end session=$CLAUDE_CODE_SESSION_ID"`, so the plan's guard
   holds nothing open, and stop.
3. Then §4 over the landed decision lines: ratified, the rows' lines join the map, `check` with `--base`, and the rows
   committed as append mode makes them, red and stamped. Then, only in a project whose INVENTORY.md, as the rows leave it,
   holds a seam row carrying `shared:` (with none, step 4 follows), the promise-against-mechanism lens (§3), after the
   door's rows are committed and before any implementation change and the hand-over: its record's line joins the map,
   `check` with `--base`, and the record is a PRD.md commit of its own, its repairs further commits of the incorporation.
4. The hand-over: record `sh checks/event.sh "stage name=incorporate state=end session=$CLAUDE_CODE_SESSION_ID"`,
   tell the owner the rows' counts in one line, then invoke the vid-develop skill (the Skill tool) and go on from its
   "Before any work". Inside develop the rows join the plan through `sh checks/plan.sh change add "<why>" --trigger
   scope-change --evidence commit:<the decisions commit> --expect "<one line>"`; work already built is changed only
   through the new and changed rows. An incorporation that brings no row (every decision a `left:` line, or every row
   declined at the ratification) has nothing to build: it still records the end event above, so the plan's guard holds
   nothing open, tells the owner the counts, and stops with no hand-over.
   **With no code and no plan yet** (`sh checks/plan.sh skeleton` prints `not started …`, and RUN-STATE.md is not there or holds no
   vid-plan block), an incorporation never starts the build, rows or none: it records the end event, tells the owner the counts and
   the two ways on, `/vid develop` and `/vid plan`, and hands back; whichever comes takes the rows as any. Inside vid-init it hands
   back to vid-init, which says them at its own end.

### GitHub auto

A draft through the door, the vid-fix skill's ticket-mode branch: no stage event, nothing committed. In the working tree: the spec
text, the rows ratified (§4), its place in the plan as that branch's step 2 says (in GitHub auto), the map whole, `check`. Then the whole-set review in delta mode by a fresh agent, its output (`none`, or
`finding <id>[, <id>…] | <why>` lines) in a file. Then, only in a project whose INVENTORY.md, as the tree leaves it,
holds a seam row carrying `shared:` (with none, no lens runs), the promise-against-mechanism lens (§3) on the whole
change in the tree, a mechanism-only incorporation included: its record in PRD.md, its line on the map, and its last
round's rows joining the same file as `final:` lines after the whole-set review's, as the door's step 3 says.

The work is kept as it goes, so a session that ends leaves it for the next: once the rows are ratified, once the map is
shown, and once the review's file is written,
`sh checks/incorporate.sh work keep --record <cite> [--record <cite>…] --words "<the owner's words>" --reached <rows|map|review> [--map <file>] [--review <file>]`
(`--reached rows`, then `--reached map` with the map, then `--reached review` with the map, the review and what its place adds),
every cite each time. It keeps a copy of each spec file that differs from HEAD, in `.vid/decide/incorporate/`, and is
refused, keeping nothing, when a spec file or a cited record changed in a commit since the last keep (it names each; say it to
the owner in one line). After each keep,
`sh checks/github.sh state-save` (the call holds the lock), so a lost folder keeps it too; a refused save is said to the
owner in one line and the work stays in the folder. Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes. Then
`sh checks/land.sh draft --review <file> --why "/vid incorporate: <the owner's words>" --map <file>`, with what its place adds, and with `--for watch:<n>` added when the source is a watch finding's proposal (its door names it)
(refused, it names the check and keeps the tree); the door's ask and landing take it from there. Once the draft is made,
`sh checks/incorporate.sh work drop`: the draft keeps the work from there. The hand-back is the
door's: "the incorporation is draft <n>, asked as Q<k>", and that the owner's yes lands it.

When the amendment adds a `provides:` line, its version's `vid-contract` block is not written here: the draft goes without it, and the hand-back, in GitHub auto and GitHub manual, says that once the
yes has landed it the owner types `/vid:vid-contract <id> v<n>` in a new conversation opened in this folder, which writes it.

### GitHub manual

GM-3 U2: a draft as GitHub auto's above, through the door, with GitHub manual's one difference as the vid-fix skill's
ticket-mode branch says it (placing the rows is `/vid next planning-analysis`'s):
`sh checks/land.sh draft --review <file> --why "/vid incorporate: <the owner's words>" --map <file>`. The work is kept
and dropped as GitHub auto's above (`--reached rows`, `map`, `review`; the save after each keep; `work drop`
once the draft is made). Nothing is posted to GitHub; the change's `spec` lines show with it. The hand-back names the draft, and /vid:vid-next, where the
change waits as pending once landed.

### A hub file landed

When the record was a `hub-pending` item, its landing closes it, in every mode, once the amendment lands (develop:
after its commits; GitHub auto and GitHub manual: once the door lands the draft on the owner's yes):
`sh checks/ecosystem.sh judged <main12> --answered <path>`, the main and path of the item. In the ticket modes
vid-replan then re-plans what the change leaves. Leaving an item instead takes the owner's own words, recorded with it:
`sh checks/ecosystem.sh judged <main12> --drop <path> "<the owner's words>"`.

### A design whose question was answered (GitHub auto, GitHub manual)

A proposal of the vid-tech-design skill on a mark: the draft is made as above, the same reviews over the change, with
`--for own:<id>` added.
- They find nothing that changes a test or a decision: the draft is made and handed back to that skill, which lands it on the yes the
  owner gave. It is never asked.
- They do: no draft is made and the spec files are put back as HEAD holds them. The proposal is corrected and committed, its `taken:`
  line naming the answer, and the owner is asked about that change alone, by a new `ask own` that settles the mark again.

A design worked out without a mark, and one the owner or the team brings, is asked as any incorporation: its map, its tests, one
draft and its yes.

**A mark it answers.** Where a record was taken in without its mark being named, and `sh checks/plan.sh designs` lists a mark not
settled for what it covers, invoke the vid-tech-design skill, "The answer", as "I have one": it settles the mark by the draft. In a
project with no plan, the owner's kept line in BASELINE.md's Owner hints that asked for it is taken out in the same change.

## 6. Hand back

The map's counts, the rows' counts (append mode's buckets), and where it landed: the commits (develop),
or the draft and its question (GitHub auto, GitHub manual; for a design whose question was answered, the draft alone, to the
vid-tech-design skill). Counts, never scores.
