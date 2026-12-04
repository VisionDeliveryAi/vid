---
name: vid-design
description: Turn an owner-approved design into the ratified visual half of a ViD project's spec. Derives a complete screen/state brief (with its machine manifest) from the PRD; once the brief is written and the session has proven it can see its own drawings, it asks the owner who makes the design — the owner in their own tool from the brief (recommended), or ViD here — and, when it cannot see them, says so and hands over the brief; the verb imports the returned canvases-plus-tokens pack verbatim, reconciles it against the manifest through the fail-closed design-join court, dual-writes the embodied product decisions, and makes the design enforceable — protected path, marker citations, token court, fidelity grading. It drafts design only when the owner chooses that, behind the render-and-see gate. After ratification, a design delta adds or changes screens and states by the same standard: a brief naming only them, checked and merged by checks/design-delta.sh, landed through the same sittings (in ticket mode, as a draft). Use when the owner says "vid design", has a design to import or ratify, or asked for a design pass during vid-init.
---

# /vid design

The owner authors; this verb ratifies. It exists to take a design the
owner approves and give it the same standing PRD.md has — the second half
of the spec, enforced by the courts, graded for fidelity. It is not a
designer. Owner-facing and conversational like the init interview, unlike
develop.

**Stage events (v0.9.5 3.11, R11; RECORDS.md).** In a ViD project — after
init, or inside it (`.vid/` exists) — record
`sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh" "stage name=design state=start session=$CLAUDE_CODE_SESSION_ID records=1"`
when this verb starts and `sh "${CLAUDE_PLUGIN_ROOT}/checks/event.sh" "stage name=design state=end session=$CLAUDE_CODE_SESSION_ID"`
when it hands back. This verb can run inside init before the project's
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

Verified against the tool schema:

- DesignSync is a file courier. Its complete method set: `list_projects`
  `get_project` `list_files` `get_file` `create_project` `finalize_plan`
  `write_files` `delete_files` `register_assets` `unregister_assets`
  `report_validate`. There is no generate, prompt, or compose method.
  Nothing this verb touches makes Claude Design draw anything.
- `create_project` creates design-SYSTEM projects only; the type is
  immutable. The generative composer on claude.ai/design makes REGULAR
  projects — a different container, invisible to `list_projects`. A
  composer project's ID can therefore only come from the owner.

Environment-dependent — verify in-session, before promising, never after:

- rendering live HTML to visible pixels (browser pane policies differ;
  one field environment blocked claude.ai, localhost, AND file://
  screenshots — 2026-08-12)
- a connected claude-in-chrome browser (same field session: zero)

Untested — label as untested to the owner if attempted:

- `list_files`/`get_file` against a composer (regular) project.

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
itself so the authoring tool sees them:

1. **REQ IDs sit inline with the element they govern** — never pooled per
   screen.
2. **Every screen × state carries a one-line marker in the returned
   artifact**, riding the section-comment shape the tool already emits:

       <!-- @screen P03 state=expired reqs=REQ-016,REQ-038 -->

   Dynamic content as `{{ placeholders }}`; canvas chrome — annotations,
   token swatches, headings — outside the marked blocks.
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

**The manifest** — emitted with the brief, spent at import, persisted as
the inventory's surface rows. A ```vid-design-manifest block in
DESIGN-BRIEF.md, one row per required surface × state, each carrying
`pins:` — the two or three measurable properties the row's ledger test
will read, **as constraints, never as illustrative literals** (v0.9.1
3.7b); the brief tells the designer these are what will be measured:

    P03 | expired | REQ-016,REQ-038 | pins: expired notice present; noindex set; a search link resolves
    P02 | populated | REQ-044,REQ-046 | pins: card count = page size; sort control present; salary shown when the record carries one
    C00 | card-default | REQ-046 | pins: logo or fallback; publication age; New within seven days

test-inventory's surface-row derivation writes each row's obligation
from its pins; the consistency pass (§3) reads the pins column.

**The brief goes out only from a settled PRD (0.26.10.29.4, phase 3 R6).**
Hand the brief to whoever makes the design only after pause 3, and after
every open PRD review loop has ended (vid-create-prd, "Reviews converge");
no brief goes out while an append's review is open. No inventory row is
derived from an append whose review has not ended.

## 1b. Who makes the design — asked once, after the gate (v0.9.5 3.14, R13)

After the brief and its manifest are written — the brief is derived either
way, since the manifest join needs it — run the render-and-see gate
**first** (Gated alternates, below): render a candidate file in-session and
look at the pixels.

- **The gate passes.** Ask the owner once:

  > **Who makes the design?** (a) You design it in your own tool from this
  > brief. Recommended: it has worked in practice. (b) ViD drafts it here.
  > Quicker to start, but you may reject it on taste.

- **The gate fails.** Ask nothing. Say once, plainly, that ViD cannot see
  its own drawings here, and take (a).

**The design's sittings (0.26.10.29.6, S1).** Each of the four pauses of
this verb (this question, the gaps, the disagreements and the
ratification) is written for the panel before it is asked. Where `.vid/`
exists:
1. write it: `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh" write <sitting> <file>`,
   the file in `face.sh`'s line form (its head); a refused line is
   rewritten and the call made again, and a line the script names as
   holding an id or one of ViD's own words is rewritten in plain words
   and written again before you ask;
2. give the owner what the script printed about pages first: the link,
   or the file's path;
3. ask in the chat as this skill says, in the sitting's order, whether or
   not a panel is there. An answer typed in the chat answers the items it
   names, one by one, as a send from the panel does. A yes to the
   recommendations covers only the items shown with one, and no item
   asked on its own: say what it covered, as counts by section, and ask
   what it did not. Never offer one yes for items of different kinds.
   One question settles one thing: when answering it would change
   something else (a rule, a name used elsewhere), that is a second
   question, asked after the first.

Once its answers are recorded: `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh"
end <sitting>`. Where the map has already passed the design's stop (a
design repair the final review sends back after the test list, a later
design round), the script writes nothing and says so in one line: ask in
the chat all the same, item by item, with the page.

Here, when the gate passes, the sitting is `design-who`, written with
`sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh" write design-who <file>`:
`section who` with one item, the question above, its two `choice` lines,
(a) then (b), and a `recommend` line with (a)'s words.

(a) runs §2 as written; (b) runs the session-drafted flow (Gated
alternates) under the same return contract. Record the answer as a
DECISIONS.md entry in the existing form, with no `origin: proposal`:
`- **D-NNN** design made <from the brief in the owner's tool | here in the session> | why: the owner's answer at the design question | enforced: convention`.

## 2. The owner authors — the recommended path

The owner designs from the brief in Claude Design or any tool they
prefer, with that tool's own options and revisions. This verb waits for
the pack, and only the parts that need it wait (0.26.10.29.4, phase 3 R6):
inside init, ViD meanwhile derives every inventory row that does not need
the design, says once what it is waiting for, and holds the screen rows,
the strength pass (vid-test-inventory §3) and the sitting until the pack
is imported and `sh checks/design-join.sh` exits clean (vid-init §3, "The
order").
What comes back: **HTML canvases plus tokens.css** — the field-verified
handoff. Ask what the owner can produce; screenshots alone cannot pass
the join and are stored only as supplementary reference. A DesignSync
pull of the owner's composer project remains untested (see ledger) —
owner-supplied ID only, framed as an experiment.

### Gated alternates

**Session-drafted design (explicit owner opt-in only).** The session
draws tokens/components/screens in code. Hard gate, proven before
offering: render a candidate file in-session and SEE the pixels. Cannot →
say so once and route to the default flow. If drafts are displayed
through a DesignSync gallery: every file self-contained (inline CSS —
relative stylesheet links render as unstyled raw HTML in the isolated
cards; field-verified 2026-08-12), first line
`<!-- @dsCard group="…" -->`, push changed files only via
`finalize_plan` → `write_files`. Owner rejection on taste is a normal
outcome of this mode, not a malfunction. A session-drafted pack obeys the
same return contract — markers, index, manifest join — as any other.

**Driving the composer through claude-in-chrome.** Legitimate only after
verifying in-session that a browser is connected and the origin loads.
Never assumed, never promised in the skill's name.

## 3. The import gate — the join court, then the delta sitting

**The wait's parts (0.26.10.29.6, S11).** Where `.vid/` exists, when the
pack comes back, name the wait before the design's sittings: `sh
"${CLAUDE_PLUGIN_ROOT}/checks/face.sh" wait parts "Reading the design"
"Checking it against the brief" "Checking it against the PRD"`. Then
`sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh" wait at <n>` as each step
starts: 1 at the snapshot, 2 at `design-join.sh`, 3 at the consistency
pass. A sitting's write clears them, and `design-gaps` is written before
the consistency pass can start: when a sitting's write has cleared the
parts and a step of the same list remains, name the list again (`face.sh
wait parts`, the same three parts) and then call `wait at <n>` for the
step you start.

Snapshot the returned pack into design/screens/ (verbatim — see §4), then
run the court, not judgment:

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
write design-gaps <file>`, every row an item (its id the row's marker,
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
rows its marker serves (from the manifest's marker→REQ join), the
`## Actors and journeys` section, and the rulings ledger. It reports
DISAGREEMENTS only, defined narrowly: **(a)** a canvas contradicting an
effective row or ruling — it draws what a row forbids, draws a product
rule differently from the row (a count, an ordering, a state's
meaning, who may act), or omits a state or control a row demands;
**(b)** the pack contradicting itself — one element drawn two ways on
two canvases. **A canvas supplying a detail the PRD does not state is
not a disagreement**: it routes to the "decisions embodied" read-back
and lands as a DECISIONS entry, no ruling, unless the read-back finds
it embodies a product rule (then a proposed item, as today). One line
per disagreement: `marker · item id · canvas says · row says`. The
finiteness mandate holds; a clean pack returns a clean verdict.

Spawn `passes/consistency.md` with exactly that — a separate agent, no
session context; the brief's header is the mechanism. It runs at every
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
each with your recommended ruling as its `recommend` line (Design wins,
PRD wins, Both change or Not a disagreement), or `recommend | none`
where the evidence supports none, and one `detail` line of why. The
owner rules each line, one by one:
- **A theme** typed in the chat ("the design wins on spacing") rules
  nothing by itself. Write the sitting again with every line the theme
  covers set to that ruling as its recommendation, say how many lines
  that is, and ask again. Those lines are ruled when the owner answers
  that sitting, not before; a theme is never applied to a line the owner
  was not shown.
- **No line is ruled by ViD.** Mark no line ruled that was not an item of
  an answered sitting: the brief's `ruling:` for a line is written only
  from the owner's answer.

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
designer, per canvas and marker, in the designer's terms, handed back
before ratification; the pack is re-imported and the pass re-run
(expected empty) when the changes land. The return contract part is
fixed (0.26.10.29.4, phase 3 R7): restate it, word for word, in every
change list, so a designer working from the change list alone keeps the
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
DECISIONS entries of the dual-write.

**The `design-approval` sitting (0.26.10.29.6, S1, S2).** The approval is
asked as this sitting, `sh "${CLAUDE_PLUGIN_ROOT}/checks/face.sh" write
design-approval <file>`, after the review of the prepared append (below)
has run:
- `section decides`, the text of what the design decides: one item, its
  `detail` lines the decisions embodied, in plain words;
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
  nothing previously green may turn red). Then commit A with the template
  message and `VID_ROLE=fix` — design/ is protected, and this write is
  owner-sanctioned by the approval itself — followed immediately by
  commit B (the PRD appends + DECISIONS dual-write).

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
  phase 3 R7). When ViD changes a screen itself — the owner chose ViD to
  make the design, or a correction asks for it — each changed screen is
  drawn and seen through the render-and-see gate (§2, Gated alternates),
  logged in DESIGN-AMENDMENT-BRIEF.md's design changes, and imported
  through `sh checks/design-join.sh` like any pack. No script edits
  `design/` in place, and copying a screen to make another counts as
  drawing it.
- **A cut feature stays cut** (0.26.10.29.4, phase 3 R7). Once a feature
  is cut, out of scope or a non-goal, ViD never proposes bringing it back
  in a brief, a change list or a ruling; it is re-opened only when the
  owner asks.
- design/ changes only through another /vid design round or an
  owner-sanctioned /vid fix correction — and modifying or deleting
  anything under design/ is a law change (standalone commit,
  hook-enforced; additions stay free). A visual correction lands as the
  design law commit first, immediately followed by the code commit citing
  the same markers — adjacent, so the two never diverge beyond one commit.
- A PRD/design contradiction discovered later is a product question —
  asked immediately, never resolved silently in either direction.

The design binds the builder and never absolves it: a designed screen is
spec, not evidence. Only the ledger and the graders are evidence.

## 6. A design delta — screens and states added or changed after ratification (BL-B3)

`/vid design delta "<what the owner asks for>"` adds or changes screens
and states once a design is ratified, by the same standard as the first
design: one brief naming only the delta, the same question and gate, the
same join, sittings and dual-write. It reuses, unchanged, §1b's question,
§2's gated alternates, §3's join, `design-gaps`, consistency pass,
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
refuses every commit). It is never committed and is not among the records
saved to GitHub. The returned files go in
`.vid/design-delta/<name>/pack/`; give the owner that path. Keep the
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

**Who draws, and the iterations (R3).** Ask §1b's question for each
delta (the gate first); §2 runs as written. While the owner iterates, run
`sh checks/design-delta.sh check .vid/design-delta/<name>` on each
returned version and show what it prints. It writes nothing, so nothing
is law until the owner's yes.

**The import's sittings (R4).** When the owner says the drawings are
final: a refusal of the delta's own checks (the `refused:` lines) goes
back to whoever draws, never to a sitting. Once those pass, the join
deltas `check` prints (missing surface or state, extra, untraceable, no
identifier) are the `design-gaps` sitting, their resolutions recorded in
the delta's manifest rows (`owed:`, `descoped:`, `fenced:`, `later:`) or
drawn, and `check` run again until it exits 0. Then the consistency pass
(§3) over the delta's canvas sections, with the ratified sections sharing
a component or state with them and C00 as `context:`; the `design-lines`
sitting and the amendment brief, its design changes drawn again and
checked again; the decisions embodied. Then the rows, the `tests`
sitting: vid-test-inventory in append mode, its delta the delta's new
manifest rows (new surface rows), each `replaces` line (a CHANGED row
under each old id, its obligation from the new pins and ending
`(drawn again in design delta <name>)`, `<name>` the folder's dated name,
so the row's line always changes and `inventory.sh impact` sorts it reset
even when the pins stay the same) and each `widens` line (a CHANGED row
under its old id, widened to the named states); in ticket mode the new
rows are written `owed: spec-only — ticket`. The sitting derives and
ratifies the rows; nothing is materialised before the yes.
- **In ticket mode** write the rows, and STAGES.md's lines, in the tree.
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
- **In ticket mode:** `merge` first; you commit nothing. The tree holds
  the merged design, the rows, STAGES.md's lines, the PRD appends and
  DECISIONS; the review's output goes in a file (`none` or
  `finding <row id> | <why>` lines, as vid-add's); then
  `sh checks/land.sh draft --review <file> --why "/vid design: <the delta, in a line>"`,
  in GitHub auto with `--plan <block file>` placing the new rows (in
  GitHub manual without it: the analysis places them). The door's ask and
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
