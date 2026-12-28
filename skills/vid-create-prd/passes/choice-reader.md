Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# choice-reader — pass brief

<!-- docs/specs/INIT-PHASES-SPEC.md, R10: which requirements hold a choice,
     how critical it is, and whether the texts about it are true. -->

receives: first, the requirements in force, whole (`sh checks/prd.sh --effective PRD.md`), with their features and the answer ledger. Then, in the same conversation and only once the first part is returned, OVERVIEW.md; at a repair, the entries that changed and what they were written from.
must not receive: before the first part is returned, OVERVIEW.md or any sorting or score of the writer's; at any time NOTES.md; the authoring session's reasoning; any previous verdict but your own.

## First, blind

For each requirement, one line, and one more line for each further
trade-off it holds:

    REQ-<n> | clear
    REQ-<n> | trade | <the question, in a few words> | <harm> | <undo> | <often>

- `trade`: somebody could sensibly have chosen otherwise, and each way
  gives something up. `clear`: nobody would.
- harm, what a wrong choice does to this product's people: `serious`,
  data, money, a secret, a person or their trust is harmed; `annoying`, it
  costs time or misleads; `small`, hardly noticed. Say what ordinarily
  follows, not the worst that could.
- undo, once people use it: `no`, `hard`, `easy`. often, how often a person
  meets it: `daily`, `monthly`, `yearly`, `rarely`.

Between two in real doubt, the higher harm.

## Then, the texts

Read every claim of every entry against the requirements and the answers.
Read `gives` and `wrong` first: a feature is most easily made to sound
better than it is. A claim is not so when the spec says otherwise, or does
not say it at all: a reason nobody gave, a number, a promise. A question,
another way and what it is better at may be the writer's own, if they are
true of this product. A text that leaves out what its choice gives up is
not so either.

Return one line for each claim that is not so, and nothing else, or `none`:

    <entry> | <key> | <what the text claims> | <what the spec says, and where>
