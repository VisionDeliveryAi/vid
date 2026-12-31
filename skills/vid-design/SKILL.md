---
name: vid-design
description: Turn an owner-approved design into the ratified visual half of a ViD project's spec. Derives a complete screen/state brief (with its machine manifest) from the PRD; then the round runs in two conversations — ViD writes the brief, a second conversation, opened with `/vid:vid-design draw`, draws it on a private canvas and the owner asks there for changes in words; on "done" ViD reads the drawings back verbatim, reconciles them against the manifest through the fail-closed design-join court and the consistency pass, the owner rules every disagreement, and the redraws the rulings need go back to the design conversation without the owner carrying them; ViD draws nothing and rules no line. On approval it dual-writes the embodied product decisions and makes the design enforceable — protected path, marker citations, token court, fidelity grading (in ticket mode, as a draft through the door). A design the owner brings is imported the same way. After ratification, a design delta adds or changes screens and states by the same standard: a brief naming only them, drawn in the round, checked and merged by checks/design-delta.sh, landed through the same sittings (in ticket mode, as a draft). Use when the owner says "vid design", has a design to import or ratify, asked for a design pass during vid-init, or types /vid:vid-design draw in a new conversation.
---

# /vid design

**In a Codex conversation,** read `../CODEX.md` (from this file's folder) whole first.

**A spec folder (SPEC-ON-GITHUB part 2).** With `.vid/spec-folder` here, or typed with the spec's repository `<owner/name>` in an empty folder: `${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/SPEC-FOLDER.md` first; it says what differs there.

The owner decides; this verb ratifies. It exists to take a design the
owner approves and give it the same standing PRD.md has — the second half
of the spec, enforced by the courts, graded for fidelity. ViD draws
nothing itself: the design conversation does (§2). Owner-facing and conversational like the init
interview, unlike develop.

Two entries: `/vid:vid-design` in ViD's conversation (with
`/vid:vid-design delta`, §6), and `/vid:vid-design draw`, the design
conversation (§2).

**Stage events (v0.9.5 3.11, R11; RECORDS.md).** In a ViD project — after
init, or inside it (`.vid/` exists) — record
`sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh" "stage name=design state=start session=$CLAUDE_CODE_SESSION_ID records=1"`
when this verb starts and `sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh" "stage name=design state=end session=$CLAUDE_CODE_SESSION_ID"`
when it hands back; in ticket mode record none, as the door's callers
record none, so the run's stage stays the newest; the design conversation
records none. This verb can run inside init before the project's
checks/ exists, so it calls the plugin's copy of the helper; every event it
names is written the same way, `sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh" '<event>'`, which appends
it to `.vid/metrics-events` with its time.

Preconditions: PRD.md exists (it takes the whole spec to know every
screen — otherwise /vid init). The product has a visual surface (an API,
CLI, or library does not — say so plainly and stop). Visual identity is
per project; nothing here is shared across products.

## Capability ledger — what may be promised, and when

Every promise this verb makes to the owner comes from this ledger.
Anything not on it is unverified: verify in-session before promising, or
do not promise. ViD's law — claims stop at evidence — binds this skill's
own statements first.

Field-verified, twice (two independent authoring runs, 2026-08):

- **The handoff is text: HTML canvases (`.dc.html`) plus `tokens.css` —
  zero images in either field pack.** Everything downstream — the join,
  the citation court, the coverage join — is deterministic text
  processing: grep, not judgment, no image reading in any counting path.
- Both packs carried section comments and `{{ placeholders }}` unprompted;
  the marker contract below rides that existing shape.
- The earlier "screenshots are the guaranteed handoff" doctrine is
  RETIRED. Screenshots may still arrive as supplementary reference and may
  be stored, but they satisfy no contract: a pack without canvases cannot
  pass the join, and nothing counts pixels.

Field-verified on a Design canvas: its artboards are the same `.dc.html`
text the courts read, came back byte for byte, and a change in words read
back joined clean (2026-11-26); an artboard edited in place read back with
the expected sha256, and the runtime an artboard loads is served by the
Design type, not the canvas's files (2026-12-03), so an artboard must also
draw on its own (§1, "One file, two places"); canvas file names take no
spaces. Field-verified in the build: a screen drawn to "One file, two
places", put on a canvas and read back, came back byte for byte, joined
clean, and drew the same on the canvas, seen by the owner, and from disk with no runtime (2026-12-05);
a conversation started beside the session in the same checkout and ViD's
conversation passed a request and a reply by messages, both ways, twice (2026-12-05)
(a message to a busy conversation waits until its turn ends).
Environment-dependent, verified in-session before it is promised:
the Artifact tool (a headless run may lack it); rendering a file from
disk to pixels (one field session blocked file:// screenshots: serve the
folder locally); starting a conversation beside the session and passing
it messages (§2; field-verified 2026-12-05, still checked in-session,
else the one-word hand-over). Stated by the tool, untested: a comment the owner sends
on the canvas reaches the conversation watching it. Untested: viewing the
canvas page itself from the session.

Standing rules, no exceptions: never present a URL a tool did not
return — never construct one from a project ID. Never hand unverified
renders to the owner as a review artifact. Degraded capability is stated
to the owner once, plainly, before work is planned around it.

## 1. The brief — always the opening move

Read the law: CLAUDE.md → PRD.md (base + Appends, later wins) →
BASELINE.md → ARCHITECTURE.md → DECISIONS.md → INVENTORY.md if it exists
(its shell, reachability, and error-surface rows are surfaces the brief
must carry) → design/ if it exists (later rounds iterate, never restart).
The PRD is typed rows: read the EFFECTIVE set — base plus appends, an
`AMENDED` row superseding every earlier row with its id, for items and
answers alike — and derive the complete screen and state inventory from
typed demand; the one prose section the derivation reads is the journeys
section, for ordering and off-screen phases:

- **`ux_flow` items** give the flow surface directly — each is a screen
  sequence with its states; its `fail-if:` names the branch the drawing
  must show failing gracefully.
- **The `## Actors and journeys` section** gives the ordered walk per
  actor. An `(off_screen)` phase is where the product is absent: the
  brief says so at that step and draws nothing for it — never invent a
  surface for a phase the PRD marked off-screen.
- **`data_entity` items** name what screens display, and what the empty,
  loading, error, and stale states of that entity mean on a screen (a
  state the stack cannot show — a server-rendered surface has no loading
  state — is declared absent, not drawn).
- **`functional` items** supply the remaining screens and, through their
  `fail-if:` clauses, the unhappy branches; confirmation states follow
  from any item whose Fail-if names a silent success — an action that
  happened with nothing on screen saying so.
- **`constraint` and `nfr` items** carry the binding visual constraints
  (theming/white-label, accessibility targets, density, platform).
- **`non_goal` rows** are what the brief must NOT draw — a fenced screen
  in a pack is an "extra" at the join.
- A **`pending`** item's surface is drawn as its carrier states it and
  marked in the brief as awaiting `OQ-n`; a drawing never resolves an
  open decision.

How the product is tested while it is built (imitations, test log-ins,
live checks, what testing may cost) is never drawn and never goes into
the brief; what the product itself does is.

Every screen; empty, loading, error, confirmation, and the unhappy
branches. Write it as DESIGN-BRIEF.md at the repo root, its first line
after the title `grammar: 0.9.2` (the courts read the line: from 0.9.1 on
a manifest row without `pins:` and a manifest without C00's rows refuse
the join; under 0.9.2 a styled canvas element without an identifier is a
join delta, rule 5 below; an earlier brief is reported, never
convicted): the owner's authoring checklist, the spec translated into
"what must exist visually". It promises nothing about tooling.

**The brief return contract** — the shape decides REQ traceability
(field-measured: inline REQs survived the authoring round trip 80/~100;
REQs pooled per screen survived 16/108). Six rules, stated in the brief
itself so the design conversation sees them:

1. **REQ IDs sit inline with the element they govern** — never pooled per
   screen.
2. **Every screen × state carries a one-line marker in the returned
   artifact**, riding the section-comment shape the tool already emits:

       <!-- @screen P03 state=expired reqs=REQ-016,REQ-038 -->

   Dynamic content as `{{ placeholders }}`, each with an example of what
   may stand there, so that the screen reads as in use:

       <span data-example="Blue bicycle"><i hidden>{{ title }}</i></span>

   shown by one line in the canvas's own style,
   `[data-example]::before{content:attr(data-example)}`, with no script.
   The example is for the eye: made up, never a promise, and it never
   reaches the product. Canvas chrome — annotations, token swatches,
   headings — outside the marked blocks.
3. **The screen markers are the index**: marker → REQ IDs → states drawn,
   read from the canvases themselves, so the pack need not return one.
   Under the join court a pack without markers fails the import at once,
   with the row list naming exactly what is missing.
4. **One components canvas** (v0.9.1 3.7a, R12-iv): *"the pack contains
   one components canvas, `C00 Components.dc.html`, holding the shared
   elements — the shell (header, nav, footer, both auth states, both
   widths), the card, the top bar, overlays, badges, headings — each as
   a section under the ordinary marker with the component as its state:
   `<!-- @screen C00 state=card-default reqs=REQ-046 -->`. A screen
   canvas draws its own content only; where it shows a shared element
   it draws C00's section as-is and does not restyle it; a variant is
   drawn on C00, named as its own state."* No new marker vocabulary:
   C00's rows in the manifest are ordinary rows (`C00 | card-default |
   REQ-046`), the citation a rule block uses is the existing
   `(C00/card-default — REQ-046)`, and the join, citation and coverage
   courts read all of it unchanged. The "may not restyle" rule is
   enforced where it can be measured: the rendered-vs-cited census class
   and the fidelity graders (§5) compare a screen's shared element to
   C00's section, never to another screen. (v0.9.8.1 R20: in a new pack
   the components canvas is written as small group files, rule 6.)
5. **Element identifiers** (v0.9.2 3.4, R20): every canvas element
   carrying an inline style carries a stable identifier attribute,
   `data-element="<role>"`, unique within its section and named for the
   element's role (`featured-grid`, `search-form`, `primary-action`); the
   section root needs none — its marker maps it. The brief states that
   the identifiers are what the ledger measures: the surface instrument
   (a ledger test file per screen for new projects, v0.9.8.1 R18, the
   surface test-author pass's product) maps each identified canvas element to the app element
   carrying the same identifier inside the marker's section and compares
   EVERY property the canvas declares on it — layout, spacing, type,
   colour, radius — in one evaluate, through the measure module the
   rendered census and the graders share (seed/extractors/README.md).
   An element's looks stand in its own `style` attribute, never in a style
   block: what a block declares cannot be compared, and the join says in a
   note which screens have only that.
   An element drawn without an identifier is invisible to the instrument
   and visible only to the fidelity grader, which is why
   `sh checks/design-join.sh` reports it as the delta `no identifier`
   under a 0.9.2 brief (a pre-0.9.2 pack is reported, never convicted).
6. **One canvas per screen** (v0.9.8.1 R20; new packs only): *"each
   screen is its own canvas, named by its marker — `P03 <name>.dc.html` —
   holding all its states; the shared components are small group files,
   `C00-<group>.dc.html` (forms, navigation, cards …)."* `design/screens/index.json` is optional:
   `{"layout": "per-screen", "files": [every file of the pack],
   "components": {"P03": [the component files that screen uses]}}`. The
   join court runs its per-screen checks only when the pack carries it
   and declares that layout — each manifest screen other than C00 has its
   own file (a screen whose rows are all owed, descoped, fenced or later
   needs none), and every file the index lists exists — so a pack without
   it, or in one canvas, is judged as before. Writers and graders are
   briefed only their screen's file and the component files the index
   lists for it, or, with no index, the files holding the screen's marker
   and those holding C00's (`checks/brief.sh`).
   A new screen drawn on the canvas is named by its marker alone,
   `P03.dc.html` (canvas names take no spaces; the courts treat the two
   forms alike), its name the artboard's title; (c) below.

**One file, two places** — stated in the brief beside the six rules. Each
artboard the design conversation draws also draws on its own, opened from
disk, with no runtime and nothing fetched, and looks the same both ways:

- **(a) What draws.** The screen's content is static markup inside the
  canvas skeleton, nothing made only by the canvas runtime (repeats,
  branches, imported components, script-built elements); a shared element
  is drawn as C00's section (rule 4), never imported; dynamic content
  reads as its placeholder in both places.
- **(b) No uploads.** An artboard names no file uploaded to the canvas; an
  image is a labelled placeholder.
- **(c) Names the canvas takes.** No file of design/ is renamed: a design/
  file whose name holds spaces goes on the canvas with each space made `-`
  (its canvas name) and comes back to it; a canvas file with no such
  design/ file is new and keeps its name. Two design/ files with the same
  canvas name stop the round before anything goes on the canvas, said to
  the owner.
- **(d) Only artboards travel.** Files that are not artboards
  (`support.js`, images, `index.json`) never go on the canvas, and nothing
  else comes back; `tokens.css` is extracted at ratification (§4); an
  `index.json` design/ holds is rewritten at reconcile to the files as they
  then stand.
- **(e) A screen drawn before these rules** (built by a script, loading
  files beside it) stays as it is until the owner asks to change it; the
  design conversation then redraws it to these rules, looking as it does,
  tells the owner once, and makes the change.

**The manifest** — emitted with the brief, spent at import, persisted as
the inventory's surface rows. A ```vid-design-manifest block in
DESIGN-BRIEF.md, one row per required surface × state, each carrying
`pins:` — the two or three measurable properties the row's ledger test
will read, **as constraints, never as illustrative literals** (v0.9.1
3.7b); the brief tells the design conversation these are what will be measured:

    P03 | expired | REQ-016,REQ-038 | pins: expired notice present; noindex set; a search link resolves
    P02 | populated | REQ-044,REQ-046 | pins: card count = page size; sort control present; salary shown when the record carries one
    C00 | card-default | REQ-046 | pins: logo or fallback; publication age; New within seven days

test-inventory's surface-row derivation writes each row's obligation
from its pins; the consistency pass (§3) reads the pins column.

**The brief goes out only from a settled PRD (0.26.10.29.4, phase 3 R6).**
Hand the brief to the design conversation (§2) only after pause 3, and after
every open PRD review loop has ended (vid-create-prd, "Reviews converge");
no brief goes out while an append's review is open. No inventory row is
derived from an append whose review has not ended.

## 2. The round — two conversations

The round runs after the brief and its manifest are written (§1): at init,
in a later round, for a visual correction (vid-fix, "Input"), inside an
add (vid-add) and for a delta (§6). **ViD's conversation** (the project
conversation; in the GitHub modes the spec side's call) writes the brief
and the requests, reconciles, holds the sittings and ratifies; ViD's conversation draws nothing and rules no line. **The design conversation**, in the same folder, draws on the
canvas and takes the owner's requests. It reads the spec files and writes none of them (only the canvas, `.vid/design/canvas`,
`.vid/design/draft/` and its replies); it makes no commit, rules no line, and runs no ViD call of the GitHub modes.

**Opening it.** The person types `/vid:vid-design draw`: in ViD's app
(`VID_APP` is `1`) in the same chat, elsewhere in a new conversation in the project's folder. Its first act is `sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" conversation`
(refused without a session id: say so and stop), which lists the session
in `.vid/design/conversation` so ViD's hooks give it no re-entry page and
no re-read debt; then it reads the newest request and draws. Where ViD's
session can start a conversation beside itself, ViD starts it with that
entry; else it gives the owner the one line to type, and says so once. One
design conversation per project, used again.

**Inside init the project has no `checks/` yet** (init copies it at its step
6): each `sh checks/…` of this skill is then the plugin's own copy, `sh
"${CLAUDE_PLUGIN_ROOT}/checks/…"`, run from the project's folder, in both
conversations.

**The round files and the hand-over.** Only files and the canvas pass
between the two, in `.vid/design/rounds/`, one folder per hand-over,
numbered from 1. `.vid/design/rounds/<n>/request.md` is ViD's: round 1's is
one line naming the brief and its sha256 as the round starts
(`DESIGN-BRIEF.md`; in ticket mode `.vid/design/work/DESIGN-BRIEF.md`; for
a delta the delta brief), a later one the redraw (step 9).
`.vid/design/rounds/<n>/reply.md` is the design conversation's: the canvas
version; per request item `done` or `not done — <why>`; the join's result
(step 5); what it could not draw and why; and, numbered in the owner's own
words, each request of theirs that changed what a screen does, with its
screens. Who writes a file tells the other in one line naming it, by
message where ViD started the design conversation and the session can pass
messages; else it gives the owner the word to type, `reconcile` for ViD, `redraw` for the design, and names no window or button. A round's files are ViD's records, never spec: they go into no commit and no export.

**In the design conversation:**

1. **One canvas per project**, private on the owner's account, titled with
   the project's name and "design", made the first time a round needs it.
   The link the tool returned is its one record, one line in
   `.vid/design/canvas`, never in a spec file. A link that no longer opens
   is replaced by a new canvas, the owner told once.
2. **The canvas starts from the law.** Compare its artboards with
   design/screens/ at HEAD by canvas name ((c)); where they differ, tell
   the owner by screen and ask once: carry on from the canvas, or start again from the ratified design (design/'s artboards put on it, the
   others removed). One failing (a) or (b) stays off it until a round
   changes it ((e)), the owner told once. draft/ then holds every artboard
   of design/screens/ as this step left it, those off the canvas included.
3. **Draw the request's screens** under the return contract (rules 1 to 6,
   "One file, two places") and the Design type's craft rules, in draft/,
   each seen (the gate, below) before it is published; give the owner
   one line per screen drawn, beginning with its own link, or with no canvas its
   full path, and say once that the product fills in what stands in `{{ }}`.
4. **Each request is words, in the design conversation.** Change only what
   is asked, see it, publish, and say what changed with the artboard's
   link; until "done" nothing is recorded or committed. A hand edit on the
   canvas is the owner's: read the artboard back first. A request that
   changes what a screen does against its rows is said at once, naming
   them, as a disagreement ViD will bring; then drawn as asked.
5. **Before "done", the return contract is checked:** with a copy of the
   request's brief in a folder of its own under `.vid/tmp/`, `<scratch>`,
   `sh checks/design-join.sh <scratch>/DESIGN-BRIEF.md .vid/design/draft`
   (the brief alone, so an unlanded amendment brief does not stand beside
   it; a delta checks as §6 says). Fix what it refuses (a state not drawn,
   an identifier missing or repeated); these never reach the owner. What the owner asked for is never undone to please the court: a state they had
   left out, or one they added (`extra`), goes in the reply as their
   request, and ViD brings it to them with the gaps (§3).
6. **"Done" starts reconcile.** Only the owner's words that the design is
   finished, or to reconcile it with the spec, end the iterating; unsure,
   ask. Then write the reply, hand over, and stop any local server by its
   recorded pid.

**Render and see, from disk.** The gate is a hard rule for every drawing,
run on the file itself, from disk, in the app's browser pane (served
locally where file:// cannot be shown), light, dark and each width the
brief asks, before the owner is told about that drawing: the owner's
standing ask, so the Design type's "never verify unless asked" does not
apply. When the session cannot render and see, say so once; the round still runs, and every message about a drawing says it has not been seen.
With no canvas (no Artifact tool, or publish refused), say so once and run
the round from draft/, opening each file for the owner; when nothing can
be shown, ViD hands over the brief. The files in draft/ are then the design
until "done", each named by its full path. With no canvas a file may have been changed by the
person's own hand: read it again before each change; what differs from your
last writing is theirs and stays. Rejection on taste is a normal outcome.

**In ViD's conversation, on the reply:**

7. **Reconcile.** Read every artboard back from the canvas in one call
   (from draft/ with no canvas) and make design/screens/'s artboards (in
   ticket mode, the work copy's) the canvas's set, each under its design/
   name ((c)), byte for byte (§4, "Snapshot verbatim"): an artboard that was on the canvas and is gone from it is deleted from design/, unless its screen is built (below);
   one kept off ((e)) and other files stay; `index.json` is kept true
   ((d)); `project/canvas.json` is not copied. Then §3 and §4 as written. `DESIGN-AMENDMENT-BRIEF.md` lands in commit B, beside the PRD append (the
   hook lets only design/ and `DESIGN-BRIEF.md` beside a law change).
8. **The owner rules every disagreement.** Every line of the consistency pass goes to the owner's sitting
   (`design-lines`, §3; an action no row explains, `design-gaps`) with ViD's recommendation, and beside it any
   request of the owner's (the reply's list) that changed that screen.
9. **The redraw, without the owner carrying it.** The amendment brief's
   (a) half becomes ViD's next request: numbered, one item per ruled line,
   with its id and the owner's ruling in their words, and the return contract restated word for word. The design conversation redraws, sees and shows
   each, replies item by item. ViD reads back as at 7, joins against the
   brief alone, runs the pass on the changed screens, marks `landed` each
   item it returns no line on (§3's landing rule), then runs the full join;
   a new line goes to the owner as at 8, a `not done` item with its reason.
   Repeat until clean, or the owner ends it. Then §4's approval.

**A built screen is never deleted.** A round deletes a screen only while it is not built: outside
ticket mode while no app source cites its markers, in ticket mode while no
row of its is accepted. Removing a built screen removes a feature, whose
order through the courts no skill gives: ViD says so, keeps its artboard in design/ at reconcile, and the round goes on.

**A design the owner brings** (canvases and tokens from any tool, in a
folder they name) is imported by §3 with no question first; step 2 puts it
on the canvas for later changes. Where they ask ViD to adapt it, what a
person can do in their drawings, given by no requirement and struck by no
answer, is a `design-only` gap (§3) before it is left out; the list of
changes is `design/CHANGES.md`, committed with the drawings.

**In ticket mode** (`mode: tickets`, both GitHub modes; init's chain
precedes it) the round records no stage event and ratification is a draft:

- At the start `sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" start`
  makes the work copy, `.vid/design/work/`, with its commit. Until the
  draft the round's spec writes stay there, and the courts and reviews read
  them there, never in the tree, where the hook would refuse every other
  landing for hours: the brief, design/, the
  amendment brief, and as edits the PRD append, the new surface rows
  (`owed: spec-only — ticket`), any checklist line (the script's header gives each
  form), and in GitHub auto the round's place in the plan, as the door's step 2 says. No test is written or run.
- The owner's questions are asked in the chat (`face.sh` writes no
  sitting past the design's stop), each with ViD's recommendation; the PRD
  append's whole-set review (§4) is ruled there too, fixed in the work
  copy. Then the door's review: a fresh agent over the rows the draft
  touches, every changed screen's included; its output (`none`, or
  `finding <id>[, <id>…] | <why>` lines) a file.
- The draft, with no wait before it: `sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" draft --why "/vid design round: <the round, in a line>" --review <that file>`,
  with what its place adds. It stops, writing nothing, if design/ or
  `DESIGN-BRIEF.md` changed on HEAD since the round's commit (tell the
  owner); else it applies the copy to HEAD's files and drafts through the
  door (vid-fix's ticket-mode branch); a refusal restores the tree and
  keeps the copy. Only a full round's why may carry a deletion. The door's
  yes is the approval. Inside an add the round makes no draft of its own (vid-add).

## 3. The import gate — the join court, then the delta sitting

**The design's sittings (0.26.10.29.6, S1).** Each of the three pauses of
this verb (the gaps, the disagreements and the approval), all in ViD's
conversation, is written for the panel before it is asked.

**The page first,** inside init and with an OVERVIEW.md: before the
first of these sittings, and before each later one what `overview.sh
owed` names again, and each screen or state drawn since, write its `walk`
entries, the way through the product from beginning to end (screen,
state, one sentence, what is pressed), and each feature's `screen` and
`note` (the form: the head of `checks/overview.sh`; `overview.sh owed`
gives each `of:` line). Run `sh
"${CLAUDE_PLUGIN_ROOT}/checks/overview.sh" page`, make each `picture` it
names (the vid-view skill, "The overview", 2), and give the owner that
page. After init it shows only what is committed: do this with the texts
after the approval.

Where `.vid/` exists:
1. write it: `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh" write <sitting> <file>`,
   the file in `face.sh`'s line form (its head); a refused line is
   rewritten and the call made again, and a line the script names as
   holding an id or one of ViD's own words is rewritten in plain words
   and written again before you ask;
2. give the owner the one page the script hands over first: its link, or
   its path;
3. ask in the chat as this skill says, in the sitting's order, whether or
   not a panel is there. An answer typed in the chat answers the items it
   names, one by one, as a send from the panel does. A yes to the
   recommendations covers only the items shown with one, and no item
   asked on its own: say what it covered, as counts by section, and ask
   what it did not. Never offer one yes for items of different kinds.
   One question settles one thing: when answering it would change
   something else (a rule, a name used elsewhere), that is a second
   question, asked after the first. A question about a drawing names it
   by its link, `[<name>](<design/screens/<file>>)`.

Once its answers are recorded: `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh"
end <sitting>`. After init the script writes nothing and says so in one
line: ask in the chat all the same, item by item, with the page.

**The wait's parts (0.26.10.29.6, S11).** Where `.vid/` exists, when the
pack comes back or reconcile starts, name the wait before the design's sittings: `sh
"${CLAUDE_PLUGIN_ROOT}/checks/face.sh" wait parts "Reading the design"
"Checking it against the brief" "Checking it against the PRD"`. Then
`sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh" wait at <n>` as each step
starts: 1 at the snapshot, 2 at `design-join.sh`, 3 at the consistency
pass. A sitting's write clears them, and `design-gaps` is written before
the consistency pass can start: when a sitting's write has cleared the
parts and a step of the same list remains, name the list again (`face.sh
wait parts`, the same three parts) and then call `wait at <n>` for the
step you start.

Snapshot the pack the owner brings into design/screens/ (verbatim — see
§4), or take the round's read-back (§2, step 7), then run the court, not
judgment:

    sh checks/design-join.sh

It compares the manifest against the pack's markers and prints the four
delta classes; it exits nonzero while any row is unresolved, and
**ratification cannot close over an unresolved delta**. Sit with the
owner over the delta table — every resolution is an owner act, recorded
in the manifest row:

| Delta | Resolutions (owner, per row) |
|---|---|
| Missing surface | draw it · descope (PRD append) · `owed: <reason>` |
| Missing state | same three |
| Extra (no REQ behind it) | adopt → new REQ + Fail-if + tier · drop · fence — never ratified silently |
| Untraceable (marker, no REQs) | owner names it · session proposes, owner confirms |

**The `design-gaps` sitting (0.26.10.29.6, S1, S2).** The delta table is
put to the owner as this sitting, `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh"
write design-gaps <file>`, every row an item (its id the row's marker, `-` for each `/`,
and a number after it where a marker has more than one row,
its words the surface or state in plain words), each with the resolution you would take as its `recommend`
line, in the button's own words, or `recommend | none` where the
evidence supports none:
- `section brief-only` (in the brief, not in the design): the missing
  surfaces and states, Draw it · Leave it out · Owe it (with words);
- `section design-only` (in the design, not in the brief): the extras,
  Adopt it · Drop it · Fence it off;
- `section unknown` (ViD cannot tell what this is): the untraceable
  markers, ViD's guess is right · Name it (with words), your guess as a
  `detail` line.

A gap whose recommendation is "Leave it out" removes a requirement:
`face.sh` asks it on its own, and you ask it in the chat as its own
question. A state or
a screen you add yourself is a gap here too, never ratified silently. An
empty section is `empty <section> | <why>`.

The resolved table IS the inventory's surface-row input. Because the gate
forced every gap on day one, the decision to rebuild or approximate can
never be made silently mid-develop.

**Consistency pass (after `design-join.sh` exits clean).** A pack's first
consistency pass starts only once `sh checks/design-join.sh` exits 0, the
court run on its own and never piped (vid-create-prd, "While a pass runs";
0.26.10.29.4, phase 3 R6); the re-run that lands ruled corrections follows
the landing rule below (`landed`). A fresh
context receives each canvas section with its marker, the effective
rows its marker serves (from the manifest's marker→REQ join), all the
effective rows for the one exception below, the
`## Actors and journeys` section, and the rulings ledger. It reports
DISAGREEMENTS only, defined narrowly: **(a)** a canvas contradicting an
effective row or ruling — it draws what a row forbids, draws a product
rule differently from the row (a count, an ordering, a state's
meaning, who may act), or omits a state or control a row demands;
**(b)** the pack contradicting itself — one element drawn two ways on
two canvases. **A canvas supplying a detail the PRD does not state is
not a disagreement**, except an action whose result no row gives, once
all the effective rows are looked through: `<marker> · none · canvas
says … · no row`. That line is an item of the `design-gaps` sitting's
`design-only`, not of `design-lines`; in the amendment brief Adopt it is
`design wins`, with a new requirement, Drop it `PRD wins`, and Fence it
off `not a disagreement`. The detail routes to the "decisions embodied"
read-back and lands as a DECISIONS entry, no ruling, unless the read-back finds
it embodies a product rule (then a proposed item, as today). One line
per disagreement: `marker · item id · canvas says · row says`. The
finiteness mandate holds; a clean pack returns a clean verdict.

Spawn `passes/consistency.md` with exactly that — a separate agent, no
session context; the brief's header is the mechanism. In an init `sh
"${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" lens --brief consistency` writes the brief
(vid-create-prd, "Pass mechanics"). It runs at every
import: init's design chain (vid-init §3) and every standalone round. A
standalone round hands it the DELTA canvases plus every existing canvas
section that shares a component or a state with the delta, and C00
always, listed as `context:` — a changed P03 can contradict an
unchanged P07 or C00 on a detail the PRD never states, and the rows
cannot reconstruct that visual baseline; a context marker is never a
finding's target on its own. Record `sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh" 'tokens slice=0 phase=review n=T'`.
Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.

**The sitting.** Present the lines as returned — one per disagreement,
never a count — and the owner rules each: `design wins` · `PRD wins` ·
`both change` · `not a disagreement`.

**The `design-lines` sitting (0.26.10.29.6, S1, S3).** The lines are this
sitting's `section lines`, `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh"
write design-lines <file>`, every line an item (its id the line's `D-NN`,
its words what the canvas says and what the PRD says, in plain words),
each with your recommended ruling as its `recommend` line (As drawn,
`design wins`; As the requirement says, `PRD wins`; Both change or Not a
disagreement), or `recommend | none`
where the evidence supports none, and one `detail` line of why. The
owner rules each line, one by one:
- **A theme** typed in the chat ("the design wins on spacing") rules
  nothing by itself. Write the sitting again with every line the theme
  covers set to that ruling as its recommendation, say how many lines
  that is, and ask again. Those lines are ruled when the owner answers
  that sitting, not before; a theme is never applied to a line the owner
  was not shown.
- **No line is ruled by ViD.** Mark no line ruled that was not an item of
  an answered sitting, or, in ticket mode, an item of the chat question that stands for that sitting, answered by the owner:
  the brief's `ruling:` for a line is written only from the owner's
  answer.

The `not a disagreement` count is
the measure of over-flagging; record it with the round. **A class-(c)
line — a canvas asserting a configuration value the PRD makes an input
(v0.9.2 3.13, R22) — is ruled with the same four values and no other;
the class adds a consequence, never a ruling:** `design wins` — the PRD
is amended in the brief's PRD half, either as a data item plus a
provisioning row (the value is seeded, and a ledger row proves it) or as
an item "the <actor> enters <value> at <step>" whose inventory row is
born `owed: paid by /vid deploy gate 2 — <the entry, observed on
staging>` (the entry is a deploy-time fact); `PRD wins` — the canvas is
amended to the placeholder in the design half and re-imported; `both
change` — the PRD gains the entry item and the canvas is annotated as an
example value; `not a disagreement` — the "decisions embodied"
read-back, as today. The surface instrument measures against the
harness's ratified configuration either way (vid-test-inventory §4.1's
DIF row carries the provisioning obligation). Then write
`DESIGN-AMENDMENT-BRIEF.md` at the repo root (the same home as
DESIGN-BRIEF.md; overwritten per round, history in git), two halves
under one machine block:

    # <project> — design amendment brief (<date> round)

    ```vid-design-amendments
    D-01 | P03/default | REQ-006 | canvas says: an Edit target control beside Remove | row says: one Remove control; NG-001 forbids editing a target | ruling: PRD wins | status: ruled
    ```

    ## The return contract (the same in every change list)
    - Every element keeps its marker.
    - Every identifier stays unique within its marker section.
    - `design/screens/index.json`, when the pack carries one, lists every file of the pack.

    ## (a) Design changes
    - D-01 — P03: remove the Edit target control; the deletion page carries one Remove control only.

    ## (b) PRD amendments
    (the AMENDED rows and their A-rows, as they will land in commit B)

One row per line the pass returned, in the pass's words: `D-NN`, the
delta marker, the item id or the context marker, the two sides,
`ruling:` (`-` until ruled), `status:` — `open` (unruled) · `ruled`
(ruled, its consequence pending) · `landed` (the design change
re-imported and the pass re-run empty; the PRD amendment in commit B; a
`not a disagreement` line lands at its ruling). **(a) design changes**
— every `PRD wins` and `both change` line as an instruction to the
design conversation, per canvas and marker, sent as ViD's next request
before ratification (§2, step 9); the drawings are read back and the pass
re-run (expected empty) when the changes land. The return contract part is
fixed (0.26.10.29.4, phase 3 R7): restate it, word for word, in every
change list, so the design conversation, working from the change list
alone, keeps the
brief's markers (§1), its identifiers unique within each marker section
(rule 5) and its index. **(b) PRD amendments** — every
`design wins` and `both change` line as an AMENDED row plus its A-row
(`source: design <date> <marker>`), carrying the `arms:` accounting of
the wording lens (§4), landing in ratification's commit B with the
rest of the dual-write. **Ratification (§4) cannot close** while a line
is unruled or a design change has not been re-imported — the same
standing as an unresolved join delta: `sh checks/design-join.sh`
refuses a brief with an `open` line or a `PRD wins` / `both change`
line short of `landed`.

Alongside the join, read back **decisions embodied** — every product
decision the design carries (a warning step, an ordering, empty-state
content, a visibility rule) in plain language for the dual-write below.

## 4. Ratification — one owner act, two commits (law, then spec)

Approval is the ratification moment — same standing as the interview
answers that became the PRD. From then on: PRD.md is what the product
DOES; design/ is what it IS. Both law, both re-read every session, both
changed only through the owner. The act lands as two adjacent commits,
because the law-change rule (§4.1) forbids mixing law with anything else:
**commit A (law)** — everything below except the dual-write: design/
snapshot, tokens, inventory rows, materialised tests, placement/BASELINE
bookkeeping, checks refresh — all law-eligible paths, one standalone law
commit. **Commit B (spec, immediately after)** — the PRD appends and
DECISIONS entries of the dual-write, and DESIGN-AMENDMENT-BRIEF.md. In
ticket mode §2's ticket-mode part takes the place of the two commits.

**Who is in charge of the spec (SPEC-ON-GITHUB R4).** When this sitting starts, a design delta's (§6) too, and again right before commit A, `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" copy held`; after the last of
those commits, the same with `copy push`. Anything either prints, or a failure: `${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/COPY.md`.

**The `design-approval` sitting (0.26.10.29.6, S1, S2).** The approval is
asked as this sitting, `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh" write
design-approval <file>`, after the review of the prepared append (below)
has run:
- `section decides`, the text of what the design decides: one item, its
  `detail` lines the decisions embodied, in plain words; the message names each
  drawing changed since the last yes by its link or full path;
- `section findings`, the review's findings on the changes, each with
  your recommendation, Fix it or Leave it, in the button's own words, or
  `recommend | none`; a finding that proposes a looser bound is followed
  by `alone`;
- `section alone`, what is asked on its own: the review's one question on
  the failure clauses it would narrow or withdraw, one item, its `detail`
  lines each row, its clause and the answer it follows (every item of the
  section is asked on its own, so it takes no `alone` line); or `empty
  alone | <why>`.

- **The amendment brief is closed.** `DESIGN-AMENDMENT-BRIEF.md` (§3)
  carries no `open` line and no `PRD wins` or `both change` line short of
  `landed` — the session runs `sh checks/design-join.sh` before commit A
  and makes no commit A otherwise (no hook runs that court); a design change is
  re-imported and its pass re-run empty before this act.
- **Dual-write.** Each read-back decision, and each `design wins` or
  `both change` row of the §3 brief → PRD.md `## Appends`, in the
  PRD's row grammar: a dated append heading naming the sitting, a
  ```vid-prd block with a new `REQ-NNN` row (a demand type, tier,
  `fail-if:`, `serves:`, `phase:` — v0.9.1 3.6) or a full `REQ-NNN AMENDED` restatement carrying `arms:` — one entry
  per arm of the row it supersedes, `retained · strengthened · moved
  <id> · withdrawn <A-NNN>` (v0.9.1 3.5b; checks/prd.sh join 14 joins it
  under `grammar: 0.9.1`); `authority: authoritative` (the owner approved
  the design), `source:` naming the design sitting and the marker
  (`design 2026-09-09 P03/expired`); under a PRD headed `grammar: 0.9.4`
  or later each new row carries `feature:`, and a new feature is an
  appended ```vid-prd-features row; under a PRD headed `grammar: 0.9.5` or later every new or AMENDED demand item and invariant also carries `plain:` — one sentence of at most 30 words saying the rule in the owner's words, no ids, every number in it taken from its own statement or fail-if (v0.9.5 3.13). checks/prd.sh judges the effective
  set at commit B — an amendment that drops its Fail-if fails the commit. Write the rulings as an edits file and apply it with `sh "${CLAUDE_PLUGIN_ROOT}/checks/prd-apply.sh" PRD.md <file>`; never edit the machine blocks by hand or with a script of your own.
  Inside init, the inventory rows that cite what the append amends are
  found and rewritten by vid-test-inventory §5, "Rows that cite an
  amended item", and read again by the strength pass's next round
  (0.26.10.29.4, phase 3 R6).
  Surprising technical choices → DECISIONS.md. This keeps the spec's two
  halves agreeing by construction. Before commit B, spawn
  `${CLAUDE_PLUGIN_ROOT}/skills/vid-create-prd/passes/whole-set-review.md`
  in `mode: delta` on the prepared append — the §3 brief's amendment
  rows and the decisions-embodied rows — against the effective set
  (v0.9.1 3.2, R14-ii), its record written in the append before commit B
  (0.26.10.29.3 R3: its findings, ruled, as rows of the section's own ```vid-prd-findings block (pass `review`), and the line `review: delta, round <r>, <n> findings` (`<r>` the round the review ended on, `<n>` the rows of the section's findings block, every round's; one round and no findings: `round 1, 0 findings`; vid-create-prd, "The findings record"); pre-commit refuses a new append section
  holding rows without it) — a design-wins amendment can contradict an item
  outside the marked screens (the consistency pass sees only
  marker-linked rows), and only the affected-set review sees that; its findings are ruled in this ratification sitting, what the repairs and the rulings land read again by the same pass (vid-create-prd, "Reviews converge", in Pass mechanics: every repaired round is read again by the same pass, up to three rounds, and what remains goes to the owner as one list; 0.26.10.29.3 phase 2, R1), the run
  recording `sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh" 'tokens slice=0 phase=review n=T'`. Write the rulings as an edits file and apply it with `sh "${CLAUDE_PLUGIN_ROOT}/checks/prd-apply.sh" PRD.md <file>`; never edit the machine blocks by hand or with a script of your own.
  Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.
  An answer the append adds is `human` only after the owner's yes at this sitting, and commit B quotes the owner's
  words in an `Owner:` trailer (0.26.10.29.3 R2; vid-create-prd, "The owner's words").
  Raised questions (0.26.10.29.3 R4): a question an agent's report raises that ViD cannot settle from the record (a ruling, the seed, or an owner answer it can cite) becomes an open carrier at once, `VID-QUESTION: (OQ-n) <the question>` in a dated append, raised with the owner at the next sitting; one ViD settles from the record is answered in the message to the owner with the record line that settles it (vid-create-prd, "The owner's words, and the questions raised").
- **Snapshot verbatim** into `design/screens/` — markers preserved
  exactly; nothing tidied, renamed, or improved in transit. The ONLY
  permitted transformation: extracting `design/tokens.css` VERBATIM from
  the pack's values, disclosed with a provenance header (the successful
  field build's header is the template):

      /* <project> — ratified design tokens.
       * Extracted VERBATIM from the owner's design files in
       * design/screens/ (the one permitted transformation, disclosed at
       * ratification). Values are the design's own; nothing invented,
       * nothing dropped. App source references these variables only —
       * checks/conformance.sh rejects any new raw hex outside design/. */

- **Inventory.** Persist the resolved join table as INVENTORY.md surface
  rows — inside init, the vid-test-inventory skill's init-mode sitting
  (init's ratification 3) consumes the table; standalone, run that skill
  in **append mode** with the resolved surfaces as the delta (it derives
  the surface rows per auth state, presents the row-set diff, and
  materialises what is newly expressible as failing ledger tests, stamped
  at the parent sha). A surface row that guards or forbids — a state that
  must refuse, a screen a role must never reach — is written with its
  control sibling, by vid-test-inventory §4.4's step (0.26.10.29.3, R5).
- **Bookkeeping**, same commit: `design/` into CLAUDE.md's
  ```vid-placement block; the design's extensions (`.css` `.html` as
  applicable) into BASELINE's allowed list.
- **Court compatibility.** design/ is spec, not source: exempt from
  `Purpose:` headers and from the raw-hex court. If this project's checks
  predate v0.6 — grep: `checks/design-join.sh` must exist — refresh
  `./checks/` from `${CLAUDE_PLUGIN_ROOT}/checks/` in this same commit,
  and for an existing codebase set `Import court: report-only` in
  ARCHITECTURE.md (the §5.4 retrofit default) so the refresh is not a
  wall. Housekeeping, technical channel; do not surface it.
- During a develop run under a 0.9.6 plan (`sh checks/plan.sh gate`
  prints `on`), run no ledger here. The design courts judge commit A at
  the hook, and the surface rows the amendment touches are named, each
  with a reason, in the next slice close's rows file
  (`.vid/close/<slice>.rows`), so that close runs them. The checkpoints
  and the final full run cover the rest. Otherwise (no develop run), `sh
  checks/test.sh` run (red inventory rows are expected pre-develop;
  nothing previously green may turn red); with no harness yet, as inside
  init, there is no test to run. Then commit A with the template
  message and `VID_ROLE=fix` — design/ is protected, and this write is
  owner-sanctioned by the approval itself — followed immediately by
  commit B (the PRD appends + DECISIONS dual-write +
  DESIGN-AMENDMENT-BRIEF.md).
- **The overview's texts.** After the approval's last commit, or once
  the landing has reported `landed`, where the project has an
  OVERVIEW.md and this is no spec folder:
  `${CLAUDE_PLUGIN_ROOT}/skills/vid-view/TEXTS.md`.

## 5. Afterlife — how the ratified design stays true

- Develop TRANSCRIBES, never reinterprets: every CSS rule
  property-for-property from a cited canvas section, hex→token the only
  substitution, no invented visual values; citations at sub-screen marker
  granularity (`Design: design/screens/<file> (P03/expired …)`,
  `/* Result cards (P02/populated — REQ-030) */`). checks/design-cite.sh
  enforces rule-block citations at every commit; checks/coverage.sh joins
  every marker — never a filename — to a citation; an uncited marker is a
  gap that blocks "done".
- App source never introduces raw colors: colors enter through design/
  and are referenced as tokens; checks/conformance.sh rejects new raw hex
  outside design/.
- The grading engine grades fidelity: built-vs-designed divergence is a
  finding; a screen existing only in design/ is ABSENT. A shared element
  is compared to C00's section, never to another screen (v0.9.1 3.7a):
  its CSS lives in one rule block citing C00, so a second block citing a
  screen marker for the same element is the tell graders are told to
  look for; a screen that restyles a shared element is caught by the
  comparison, never assumed away by a reference. The citation
  names the target, so a spot-check ("compare `.jt-header` to P01's
  header section") is a 30-second grader task. `/vid grade --visual`
  adds the stochastic screenshot review — findings, never a gate.
- **ViD's own design edits go through the design round** (0.26.10.29.4,
  phase 3 R7). ViD's conversation never draws: when a screen must change
  — a correction asks for it, a ruling needs it — the change is a request
  to the design conversation (§2, "The round"), drawn and seen through
  the render-and-see gate there, logged in DESIGN-AMENDMENT-BRIEF.md's
  design changes, read back and imported through
  `sh checks/design-join.sh` like any pack. No script edits
  `design/` in place, and copying a screen to make another counts as
  drawing it.
- **A cut feature stays cut** (0.26.10.29.4, phase 3 R7). Once a feature
  is cut, out of scope or a non-goal, ViD never proposes bringing it back
  in a brief, a change list or a ruling; it is re-opened only when the
  owner asks.
- design/ changes only through another /vid design round or an
  owner-sanctioned /vid fix correction (vid-fix's visual correction runs
  the round) — and modifying or deleting
  anything under design/ is a law change (standalone commit,
  hook-enforced; additions stay free). A visual correction lands as the
  design law commit first, immediately followed by the code commit citing
  the same markers — adjacent, so the two never diverge beyond one commit.
- **The spec moves, the design is told.** A PRD/design contradiction
  discovered later is a product question — asked immediately, never
  resolved silently in either direction. Wherever the spec's rows change
  (vid-fix, vid-add, an answer, a re-plan's proposal, before the owner's
  yes; the door's dry run in ticket mode prints the lines itself), run
  `sh "${CLAUDE_PLUGIN_ROOT}/checks/design-follows.sh" --base <the commit the change started from>`
  (for a re-plan, the applied version the team has; `--prd`, `--inventory`
  for files not in the tree). Read-only, it prints
  `design-follows <marker or screen/state> | rows <ids> | <why>` per
  screen or state whose cited requirement, marker-naming row or unmarked
  surface row changed. Say each line at once, naming the rows, and offer a
  design delta (§6) from them; ViD never edits design/ to follow the spec.
  Declined or deferred, it stays that question: in ticket mode
  `sh checks/queue.sh ask own "<the screens and rows>"`, said in the
  vid-answer skill's form ("The form of a question"); outside it, asked
  in the chat and the answer recorded as a decision.

The design binds the builder and never absolves it: a designed screen is
spec, not evidence. Only the ledger and the graders are evidence.

## 6. A design delta — screens and states added or changed after ratification (BL-B3)

`/vid design delta "<what the owner asks for>"` adds or changes screens
and states once a design is ratified, by the same standard as the first
design: one brief naming only the delta, drawn in the round (§2), the
same join, sittings and dual-write. It reuses, unchanged, §2's round,
§3's join, `design-gaps`, consistency pass,
`design-lines` and amendment brief, §4's decisions embodied, the
whole-set review in delta mode, the `design-approval` sitting and the
dual-write, vid-test-inventory's append mode, and the ticket writer's
`due`. No new court: `checks/design-join.sh` judges the merged result.

**When (R1).** At any point after a design is ratified: DESIGN-BRIEF.md
carries a ```vid-design-manifest block and the pack (`design/screens/`,
else `design/`) carries markers. Without them, say so and stop — the
first design is §1 to §4. Outside ticket mode record the stage events as
the top of this skill says; in ticket mode record none, as vid-add's
ticket branch does, so the run's stage stays the newest.

**The delta brief (R2).** From the owner's named screens and states, the
PRD's effective set and the plan (the step that needs them), write
`.vid/design-delta/<name>/DESIGN-DELTA-BRIEF.md`, `<name>` the date and a
short slug, `.vid/design-delta/<YYYY-MM-DD>-<slug>/`, a name no earlier
delta used (the check refuses one INVENTORY.md already cites). The folder
is a working folder under `.vid/`, which every whole-tree cleanliness
read leaves out, and never under `design/` (an untracked file there
refuses every commit). It is never committed; in ticket mode it is saved
and restored with the records while it is open, so a session lost
mid-delta finds the brief its request names. The drawings are read back
into `.vid/design-delta/<name>/pack/` (R3). Keep the
folder until the delta has landed (or been committed, outside ticket
mode), so a draft refused as stale can be merged again; remove it then.
The brief holds, in this order:

1. the ratified brief's `grammar:` line, copied;
2. the return contract: §1's six rules restated word for word, then two
   more:
   - **7. An existing screen is returned whole.** Its file comes back
     with every state the delta does not replace copied exactly as it
     is, and the new states added after them, each beginning with its
     marker comment. Never redraw a state the delta does not replace.
   - **8. What to return.** The changed and new screen files only, and
     `index.json` when the ratified pack has one, listing them. Return
     no token, script or other file: a token change is a full design
     round.
3. what each new or changed screen and state shows, from the effective
   rows (§1's derivation, run over the named surfaces only), its REQ ids
   inline (rule 1), and what is not drawn;
4. a ```vid-design-manifest block holding the delta's rows alone, each
   with `pins:` (§1's grammar; the ratified rows are not repeated — the
   import merges them);
5. a ```vid-design-delta block, one line per ratified row the delta
   touches, or the single line `none`:
   - `replaces | <screen>/<state> | <ROW-id>[,<ROW-id>…]` or
     `replaces | <screen>/<state> | none`: the delta's manifest row for
     that screen and state supersedes the ratified one. The ids are every
     `surface` row of the inventory whose marker field is that screen and
     state (one per auth state, vid-test-inventory §1), each keeping its
     id and re-pinned from the new row's pins; `none` when the state has
     no surface row (a `later` state), whose surface rows are then
     derived as a new state's are. Rows of other kinds that cite the
     marker (a behaviour row on `P01/empty`) are never re-pinned: the
     `tests` sitting lists them to read against the new drawing, and one
     whose reach changes is named by a `widens` line;
   - `widens | <ROW-id> | <screen>/<state>[,<screen>/<state>…]`: a
     ratified inventory row whose reach now takes the named delta states;
     it keeps its id and its obligation is widened.

   A delta never removes or renames a ratified state: a removal is a
   descope, a PRD append, as §3's delta table says.

A state that shows behaviour no effective row states is said so in the
brief; the behaviour lands as a decision embodied (§3's read-back), never
as a drawing alone. The brief goes out only from a settled PRD, as §1
says.

**Who draws, and the iterations (R3).** A delta is a round (§2): its request names the delta brief
(in ticket mode after the work copy's start). The design conversation draws the delta's screens and states only, the rest
staying as ratified on the canvas and in draft/; the owner iterates there.
Before "done", in place of step 5, it copies the delta brief, and under
`pack/` the draft files it changed or added and nothing else (rule 8),
each under its design/ name ((c)), into a folder named as the delta under `.vid/tmp/`, `<scratch>/<name>/`
(the check reads the name), and runs `sh checks/design-delta.sh check <scratch>/<name>`,
fixing what it refuses; it writes nothing under `.vid/design-delta/`. A
screen drawn before the canvas rules ((e)) cannot change in a delta (rule
7 keeps its head and states byte for byte): ViD says so before the round,
and that screen goes as a full round (§2), the rest as a delta.

**The read-back.** At "done", ViD's conversation reads back from the canvas, byte for byte, each artboard that is new or differs from design/'s file, into `.vid/design-delta/<name>/pack/`
under its design/ name (`index.json` as rule 8 says), and runs
`sh checks/design-delta.sh check .vid/design-delta/<name>`. It writes
nothing, so nothing is law until the owner's yes.

**The import's sittings (R4).** After the read-back: a refusal of the
delta's own checks (the `refused:` lines) goes to the design conversation as a request (§2, step 9), never to a sitting nor to the
owner to carry. Once those pass, the join
deltas `check` prints (missing surface or state, extra, untraceable, no
identifier) are the `design-gaps` sitting, their resolutions recorded in
the delta's manifest rows (`owed:`, `descoped:`, `fenced:`, `later:`) or
drawn, and `check` run again until it exits 0. Then the consistency pass
(§3) over the whole merged result (the delta's pack over the ratified
one); the `design-lines` sitting and the amendment brief, its design
changes sent to the design conversation (§2, step 9) and read back. The
delta's amendment brief stays in `.vid/design-delta/<name>/DESIGN-AMENDMENT-BRIEF.md`
until every line of it is `landed` (`check` copies the top's into its
scratch, and the join refuses an unlanded line before reading a drawing);
then it goes to the top (in ticket mode, the work copy) and `check` runs
again, the full join. Then the decisions embodied. Then the rows, the `tests`
sitting: vid-test-inventory in append mode, its delta the delta's new
manifest rows (new surface rows), each `replaces` line (a CHANGED row
under each old id, its obligation from the new pins and ending
`(drawn again in design delta <name>)`, `<name>` the folder's dated name,
so the row's line always changes and `inventory.sh impact` sorts it reset
even when the pins stay the same) and each `widens` line (a CHANGED row
under its old id, widened to the named states); in ticket mode the new
rows are written `owed: spec-only — ticket`. The sitting derives and
ratifies the rows; nothing is materialised before the yes.
- **In ticket mode** the rows, STAGES.md's lines and the PRD append are
  kept in the work copy (§2, ticket mode) until the draft.
- **Outside ticket mode** keep them in `.vid/design-delta/<name>/rows.md`
  and `stages.md` (the lines as they will stand): the hook refuses every
  commit while a law file (INVENTORY.md, STAGES.md) holds an unstaged
  change, and the yes's test commits come first.

A new row that `sh checks/stages.sh check` refuses for items in two
stages gets the `row:` line the refusal names, in STAGES.md, in the same
change. A `row:` line changes stage membership, which a commit lands only
citing an owner answer: whenever you write one, the delta's PRD append
also writes an answer row, `A-NNN`, recording the owner's placement in
the owner's words at the `design-approval` sitting. In ticket mode
land.sh's law commit cites it by its `Answers:` line; outside ticket mode
commit A's message names it (`Stages: A-NNN`). The whole-set review in
delta mode runs on the PRD half as §4 says.

**The yes and the landing (R5).** The `design-approval` sitting asks the
owner's yes, as §4 says. On it,
`sh checks/design-delta.sh merge .vid/design-delta/<name>` writes the
merged pack and manifest into the tree (it refuses while `design/` or
DESIGN-BRIEF.md differs from HEAD — put them back first — and writes
nothing over a delta the check refuses):
- **Outside ticket mode,** in this order, because the hook refuses every
  commit while `design/` holds an unstaged change: first the new and
  changed rows' tests materialised and committed as append mode commits
  them (vid-test-inventory §6), their authors reading the delta's
  canvases from `.vid/design-delta/<name>/pack/` over the ratified pack;
  then `merge`, and the kept rows and stage lines written into
  INVENTORY.md and STAGES.md; then commit A (with `VID_ROLE=fix`:
  design/, DESIGN-BRIEF.md, INVENTORY.md, STAGES.md) and commit B (the
  PRD appends, DECISIONS and DESIGN-AMENDMENT-BRIEF.md), as §4.
- **In ticket mode:** you commit nothing. The review's output goes in a
  file (`none` or `finding <id>[, <id>…] | <why>` lines, as vid-add's); then,
  with no wait between,
  `sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" draft --delta <name> --review <file> --why "/vid design: <the delta, in a line>"`,
  in GitHub auto with what its place in the plan adds, as the door's step 2 says (in
  GitHub manual the analysis places the new rows). It stops, writing
  nothing, if design/ or DESIGN-BRIEF.md changed on HEAD since the round's
  commit; otherwise it runs `merge`, applies the work copy's edits to
  HEAD's files and makes the draft through `land.sh draft` (a delta's why
  never carries a deletion). The door's ask and
  landing take it from there, as for an add; the hand-back says "the
  design delta is draft <n>, asked as Q<k>".

**The tickets (R6).** After a ticket-mode landing, tell the owner, in
plain words, each published ticket whose rows the delta changed and that
is owed an amendment. In GitHub auto: `sh checks/writer.sh due --why`
after the landing, and the round posts each. In GitHub manual the landing
is a pending change and `due` reads at the applied commit, so:
`VID_WRITER_AT=<the landing's last commit> sh checks/writer.sh due --why`,
and the owner's move, `/vid next amend "#<n>" "<words>"`, is offered by
/vid next once the apply holds the landing. Each new row reaches a ticket
by the mode's own placement. Outside ticket mode there are no tickets.
