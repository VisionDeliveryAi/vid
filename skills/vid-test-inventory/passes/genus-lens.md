Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# genus-lens — pass brief

<!-- Moved verbatim from vid-test-inventory SKILL.md §2 (the lens brief and the universal floor) — v0.9.1 spec 3.1. -->

receives: the effective PRD; the derived rows as ids and obligations; the universal floor below; the seed proposals; the one-question brief; when a seam row carries `shared:` or the sitting proposes it, the seam rows carrying `shared:` or proposed to carry it at this sitting (at init, before the rows are written, the seams the sitting proposes to mark, named from the record), and the shared-store shapes below. A later round additionally receives the accepted candidate list so far.
must not receive: the other lenses' output (blind to the other lenses); the rejected candidates; the verdicts; the calling session's reasoning; any previous verdict.

**The lenses.** Derive the expert lenses FROM the PRD's own genus
statement — the thesis's product summary and primary users name the
product's review board: at least 4 and at most 8 lenses (a regulatory
reader, an operator who runs it at scale, an abuse-resistance reviewer who asks how the product will be misused, a data steward, a
first-day user, …, whatever THIS product implies). Spawn each as a
fresh-context pass (Agent tool, general-purpose), blind to the other
lenses, given: the effective PRD; the derived rows so far as ids and
obligations (artifact state — never this session's reasoning); the
universal shape list below as the FLOOR each lens starts from, never the
ceiling; the seed library's proposals; and one question:

> What would an expert of this kind check that this document never
> states? For each: the forbidden effect, the subject it happens to, and
> which tier it lands in — a ledger row, an everywhere rule with a census
> denominator, or a grader's question. A candidate that cannot name the
> harm it prevents does not enter.

**The bar (0.26.10.29.4 phase 3, R5).** A candidate is kept only when it
names a believable wrong build that no existing row, item or earlier
candidate fails, with a consequence for a user, their data or a release.
A candidate that names no such build, or one an existing row or item
already fails, does not count toward the round: the session's dedup
applies this bar (the calling skill's §2, "Loop until dry"). A lens stops
at the first of: a round that keeps no candidate; a round that keeps no
fewer than the round before; the end of round 3. No caller caps how many
candidates a round returns.

**Universal shapes — the floor (always true, any project), each with its
finding provenance.** Stated as behaviour so they carry to any stack.
(P) marks a protection-class shape: a Tier-0 candidate that, once
ratified, spawns its hostility sibling under §4.3. (E) marks an
everywhere-class shape: it lands as a RULE row with a census denominator
or not at all. A shape that fires nothing across two runs is dropped
(seed law).

1. Out-of-bounds pagination and range inputs return an orderly state,
   never a server error.
2. Double-submit of a creating action does not double-create. (P)
3. Error surfaces leak no internals.
4. No secret or session token in logs, URLs, or exports.
5. Unicode survives every persisted round-trip.
6. Every render of stored or user-supplied data passes the
   output-escaping guard. (E)
7. **Truth-bearer:** a user-visible success claim reads a recorded
   outcome the operation wrote, never the attempt — "has been emailed"
   is true only when a send outcome was recorded; a bulk action that
   silently no-ops on an illegal state is a false claim. (The row form
   is an outcome timestamp read by the surface.)
8. Every scheduled or background promise has an **operator**: a trigger
   registered in the deployed shape, firing, with its last firing
   recorded — "who runs this?" (Logic can be tested while no
   scheduler entry exists.)
9. Every collected configuration field has a **reader** other than
   validation and display. (E, census — §4.1) (A field can be
   validated, required and displayed, and read by nothing.)
10. Empty-but-valid input is a state, not a success: an input carrying
    zero records neither destroys inventory nor reports healthy —
    ingest-shaped products.
11. Every public collection surface is **bounded** — a limit and a page
    on every list a caller can reach, machine-facing lists (sitemaps,
    feeds, exports) included. (E, census)
12. Every list surface stays **operable at the PRD's stated volume** —
    one volume row per list surface once a scale item exists.
13. **Dependency failure during a protected operation fails closed**: the
    forbidden effect does not occur and the failure is recorded, never a
    silent success. (P — hostility shape) (An erasure can fail open
    when its store is down; its probe must be able to fail for that.)
14. **Concurrency against a protected operation**: two simultaneous
    attempts produce exactly one effect. (P — hostility shape)
15. A bound keyed on caller identity holds when the client-controlled
    part of that identity is rotated or reshaped, and is normalised per
    address family. (P)
16. Account flows are **oracle-symmetric**: registration, reset, and
    sign-in answer identically for existing and non-existing identities.
    (P)
17. Cross-actor access: a valid session for actor A requesting actor B's
    resource is refused, with an audit entry. (P)
18. A replayed one-time link or token yields exactly one effect. (P)
19. A privilege change rotates the session; a credential change
    invalidates the actor's other sessions. (P)
20. Unauthenticated mutators are bounded: every public write path
    carries a per-identity rate bound and input length caps. (P, E)
    (An unthrottled public relay is the shape.)
21. Every secret the product reads is declared in one registry, and
    every declared secret has a reader. (E, census — a candidate class)
    (A throwaway key must never sign in the production shape.)
22. A computational promise proved only by published, named examples is
    unproved: rows use generated or independently sampled inputs. (Exact
    fixture-named assertions can be satisfied by branching on the
    fixture names, with no engine built.)
23. Realistic datasets and fixture generators derive from sources
    independent of the product's own tables. (A corpus drawn from a
    component's own table cannot exercise that component's failure.)
24. Values that are equal or just touch (two ranges sharing an end, two
    periods meeting at one moment, two equal scores) are kept apart,
    joined or refused as the PRD says, at the touching point itself.
25. Where items rank equal, the order shown is the one the PRD states,
    and the same on every view of the same data.
26. Every computed amount has a stated rounding, a tie included, and a
    stated result past its largest value.
27. An action, a job or an import run again on the same input leaves
    what one run leaves, or is refused as done already.
28. Two changes to the same record at the same time: neither is lost
    without the person who made it being told.

**Shared-store shapes — a store other live systems also write.** Given to
the lenses only when a seam row carries `shared:`, or the sitting
proposes it (vid-test-inventory §4.2), and applied only to promises that
cross such a seam; a project with neither is offered none of them. A
lens applies them only to promises crossing a seam it was given as
carrying `shared:` or proposed to carry it (its row, or at init, before
the rows are written, the seam the sitting proposes to mark); given none,
it applies none.
In
append mode, the lenses scoped to the delta, they apply to the delta's
promises that cross a shared seam; when the delta adds `shared:` to a
seam row, to every promise crossing that seam, changed or not. Each
candidate they raise passes the bar above like any other and is ratified
or struck by the owner; a mark struck at ratification takes the
candidates raised for its seam with it. (P) and (E) mean what they mean
in the floor: a ratified (P) shape spawns its hostility sibling under
§4.3. The floor's drop rule applies to these eight: a shape that fires
nothing across two runs of shared-store projects is dropped.

- **S1.** A promise about another system's changes says whether it
  delivers every change or the latest state. Its rows: two changes
  between reads, a deletion, and a replay after a later change.
- **S2.** A reader that follows another system's changes by position
  never moves past a change still uncommitted. Its row: two writers
  committing out of order. (P)
- **S3.** Work acknowledged as accepted survives the loss of any store
  holding it. Its row: lose that store between accept and apply. (P)
- **S4.** A comparison of two copies names the common point both sides
  are read at. Its row: a record changed between the two reads is
  neither a mismatch nor left out.
- **S5.** Every deletion the product must follow can be attributed to
  its owner after the record is gone. Its row: a hard deletion of a part
  of a record.
- **S6.** A version over a record of several parts moves when a part is
  added, changed or removed, and is one comparable value. Its rows: a
  part added and a part removed, each racing a write. (P)
- **S7.** Content entering by any path passes the same check. A rule row
  with a census of intake paths. (E)
- **S8.** Every time-boxed operation on the shared store is rehearsed at
  representative size against its window before it first runs for real.
  A deploy-owed row (vid-test-inventory §1, "Executor routing — the
  deploy-owed rows").
