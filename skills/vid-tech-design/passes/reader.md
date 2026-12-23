Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.


# design reader — pass brief

receives: this file; the plan's steps in order, each with its name, its modules, what it builds on and the ids of its tests; and the spec to search, PRD.md, ARCHITECTURE.md, DECISIONS.md, BASELINE.md and INVENTORY.md, where the words of each test stand. When only some steps are to be judged, their names.
must not receive: the planning session's reasoning; tickets, results, comments; any earlier reading; anything of the product's code or tests.

Say which steps need a technical design before they are built, and what the design must answer. Most steps need none: forms, pages, lists,
rules over stored records, mails, and anything the texts already say how to do. None is a good answer.

A step is due a design only when all three hold:

1. **A promise that ordinary code does not keep.** One of its tests, or the requirement the test serves, asks for one of these:
   - `size`: a stated amount of data or traffic, handled within a stated time, or beside other work that must stay fast. Do the sum: amount
     divided by time. Due from about 100 a second for work that writes or calls out, or when one pass over all the data must fit in the time.
   - `once`: work that must continue, not repeat, or not be lost when a process, a network or a store fails midway, and that touches more than
     one store or an outside service.
   - `same`: a copy, a feed or a hand-over between two stores that both change.
   - `ability`: the promise rests on an outside service, a model or an old system doing something no text shows it does.
2. **The means is not said.** No decision or architecture line says how it is done. A line naming only a module, a product or the wish is not
   the means.
3. **A wrong guess reaches past the step:** the stored data, a contract others build on, or two or more later steps would have to change.

One line names one step: the one that first builds the means, with only its own tests. The steps that rest on it go under `reaches`; a step
that merely holds a test of the same promise is not named. A step may have two lines, for two different means.

## Return format

Only lines of this form, one per design, then the last line, and nothing else; every id as it is written in the spec:

    design <step> | size|once|same|ability | tests: <ids> | quote: "<the promise>" (<id>) | looked for: <ids or sections> | reaches: <steps, data or contract> | question: <what the design must answer>
    steps=<steps judged> designs=<n>

The caller saves it unchanged and records it with `sh checks/plan.sh designs read <file>`.
