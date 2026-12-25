Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.


# readiness — pass brief

<!-- FP-P3 R7.1: a step's rows read against the spec before its first ticket goes out; RM settles what it finds (vid-tickets, "Readiness"). -->

receives: the step's name and the output of `sh checks/writer.sh inputs <step>`, verbatim — the step's line from the plan, its rows' inventory lines whole, the requirements and answers they derive from, the decisions its ticket would quote in full and its index lines, the architecture's module table, the plan's steps (id, name, stage, modules, rows) and the inventory's seam lines; at a second reading, the settled points too, as `sh checks/plan.sh ready <step> settled` prints them. It may search the spec, in the project's folder and nowhere else: PRD.md, ARCHITECTURE.md, DECISIONS.md, INVENTORY.md and the plan, whose steps it was given; the first four each as `git show <commit>:<file>` gives it where the prompt names a commit.
must not receive: the run's reasoning; the tickets, their comments or questions; any earlier read but the settled points, at a second reading; anything of the product's code or tests.

A fresh read of one step's rows before its first ticket goes out, to find
what a team building them would have to ask. Read each row's promise and
Fail-if as its test would have to check them, against the requirements,
the answers and the decisions given, and search the spec where they do not
say it. Look for six things, and only these:

1. **A number or value the spec does not give.** A test of the row needs a
   tolerance, a limit, a test value, a duration, or the record or handle it
   reads, and no row, requirement, answer or decision gives it. `product`
   when it is a promise to the product's user (what they see, how long they
   wait, how many they may keep); `technical` when it is the builders'
   choice.
2. **A contradiction.** Two texts of the spec cannot both hold, and at
   least one of the step's rows rests on them: two of the texts given, or
   lines of ARCHITECTURE.md. Read there, for this, what it says of the
   step's modules, of the services that run them and of who may write or
   call what. `product` when both are product text (rows, requirements, the
   owner's answers); `technical` when one is a decision or a line of
   ARCHITECTURE.md.
3. **A world not built.** A row whose test needs something the plan builds
   later or never: another edition, another platform, a module no step
   before it builds, a service no step reaches. Name the step or stage that
   builds it, or none.
4. **A case that leads nowhere.** Follow each case of a row's `cases:` to its
   end: the value, the list or the record it names. Does it exist by then,
   given by the spec or made by this step or one before it? If not, say what
   it names and where you looked.
5. **What else applies.** Another criterion, ruling or contract on the same
   subject as a row, that what you were given does not quote and that the
   row's reader must know: name it by its id (a contract by its interface and
   version), never the row itself, and say what it says. It is no gap: it is
   handed on with the ticket. Only what would change how the row is built or
   tested; none is a good answer.
6. **The modules.** Once: the modules of the architecture's table the rows
   need built or changed, read from the table and the rows, whatever the
   step's line says.

**A second reading.** The lines `settled …` are points already settled, each
with how; the lines `applies …` are what the ticket already hands on. Report
only what is new, or what no longer fits the texts as they stand now, saying
why; give an `applies` line again only where its words no longer hold.

**Finite.** Report only these six kinds, in one line each. Wording you
would prefer, rows you would add, the plan's order, and a test's design are
no findings. A value the spec gives anywhere is no gap.
Never invent product intent: say what the spec does not give, not what it
should say.

## Return format

Only lines of these forms, one per point, then the one modules line, and
nothing else; every id as it is written in the spec:

    number <row> | product|technical | <what the spec does not give>
    contradiction <id> <id> <row> … | product|technical | <what cannot both hold>
    world <row> | <what is not built> | <the step or stage that builds it, or none>
    case <row> [<n>] | <the value, list or record it names> | <where it was looked for>
    applies <row> | <id of the text> | <what it says that the row's reader must know>
    modules | <module> …

A line of ARCHITECTURE.md has no id: in a `contradiction` or an `applies`
line it is `ARCHITECTURE` (twice, where both texts are); one such `applies`
line a row holds all its points of ARCHITECTURE.md. Say what each line
says in plain words, a module by what it does, with no path, file name or
code mark: a ticket leaves such words out.

The caller saves it unchanged and records it with `sh checks/plan.sh ready <step> read <file>`.
