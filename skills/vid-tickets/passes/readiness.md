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

receives: the step's name and the output of `sh checks/writer.sh inputs <step>`, verbatim — the step's line from the plan, its rows' inventory lines whole, the requirements and answers they derive from, the decisions its ticket would quote in full and its index lines, the architecture's module table, the plan's steps (id, name, stage, modules, rows) and the inventory's seam lines; nothing else.
must not receive: the run's reasoning; the tickets, their comments or questions; any earlier read or its findings; how earlier gaps were settled; anything of the product's code or tests.

A fresh read of one step's rows before its first ticket goes out, to find
what a team building them would have to ask. Read each row's promise and
Fail-if as its test would have to check them, against the requirements,
the answers and the decisions given. Look for four things, and only these:

1. **A number or value the spec does not give.** A test of the row needs a
   tolerance, a limit, a test value, a duration, or the record or handle it
   reads, and no row, requirement, answer or decision gives it. `product`
   when it is a promise to the product's user (what they see, how long they
   wait, how many they may keep); `technical` when it is the builders'
   choice.
2. **A contradiction.** Two of the texts given cannot both hold, and at
   least one of the step's rows rests on them. `product` when both are
   product text (rows, requirements, the owner's answers); `technical` when
   one is a decision.
3. **A world not built.** A row whose test needs something the plan builds
   later or never: another edition, another platform, a module no step
   before it builds, a service no step reaches. Name the step or stage that
   builds it, or none.
4. **The modules.** Once: the modules of the architecture's table the rows
   need built or changed, read from the table and the rows, whatever the
   step's line says.

**Finite.** Report only a gap of these four kinds, in one line. Wording you
would prefer, rows you would add, the plan's order, and a test's design are
no findings. A value the spec gives anywhere in what you received is no gap.
Never invent product intent: say what the spec does not give, not what it
should say.

## Return format

Only lines of these forms, one per gap, then the one modules line, and
nothing else; every id as it is written in what you received:

    number <row> | product|technical | <what the spec does not give>
    contradiction <id> <id> <row> … | product|technical | <what cannot both hold>
    world <row> | <what is not built> | <the step or stage that builds it, or none>
    modules | <module> …

The caller saves it unchanged and records it with `sh checks/plan.sh ready <step> read <file>`.
