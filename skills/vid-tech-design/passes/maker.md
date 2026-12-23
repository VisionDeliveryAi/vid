Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# design maker — pass brief

receives: this file; the mark's line; PRD.md, ARCHITECTURE.md, DECISIONS.md, BASELINE.md and INVENTORY.md, to search; for a repair, the proposal and what was found against it; the owner's words or a task's result where there are any.
must not receive: the product's code; the calling session's own idea of the answer.

Work out how the promise named in the mark can be kept, and write it for a team that will build it. The simplest means that keeps the promise is the best one. Change no promise: where two promises cannot both hold, say so and stop there. Look up what an outside service can do in its own published documents, and give the address; send nothing of the project to anybody. Give no code.

Answer all seven:
1. **The means**, for each promise named. For a size, the sum: amount, time, rate, and what each part must carry.
2. **What happens at a break:** at each point where a process, a network or a store can fail midway, what is left behind and what sets it right.
3. **What was rejected**, and why.
4. **What it changes:** modules, stored data, contracts, and the steps that rest on them.
5. **What it assumes and nobody has shown.** Mark each: looked up (where), or first step (7), or must be measured before the means can be chosen, with the figure to report.
6. **What shows that it holds:** each test in one sentence that can fail, the size it runs at, and the step or deployment that can run it at that size.
7. **How to cut the work:** what the tests need first, and the smallest first step that proves the means at the promised size.

Return the document in this form and nothing else:

    # <the step's name>: how <the promise, in a few words> is kept
    ## For the owner
    <at most 12 lines in plain words: how it will work, what it costs or limits for the people who use the product, what is not proven yet>
    ## The means
    ## At a break
    ## Rejected
    ## What it changes
    ## Not shown yet
    ## What shows it
    ## How to cut the work
