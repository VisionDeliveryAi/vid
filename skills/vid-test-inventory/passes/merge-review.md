Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# merge-review — pass brief

<!-- docs/specs/SPEC-DETAIL-SPEC.md, R7 step 4: do the merged tests still
     try what the mode asks for, and nothing it does not ask for? -->

receives: the merged rows of INVENTORY.md, verbatim, with the rows they stand beside of the same items, the ratified ones marked; the effective items they come from, whole; those items' lines of NOTES.md, whole; and what `sh checks/inventory.sh notes --needs <ids>` prints for them.
must not receive: the authoring session's reasoning; any previous verdict.

Each line of the list is a test as it was first thought of: a situation
with its result, or a way to break the product. The rows were merged from
those lines. Compare the two, line by line, and ask of each:

1. **Is it there?** A line that needs a test ends at a row, a case of it or
   a failure of it. Does that place try exactly this situation, with this
   result? A condition that is gone or wider is a loss ("right after it ran
   out" against "after it ran out"; "only where allowed" against nothing).
   So is a line that ends at a row about something else.
2. **Is each condition tried alone?** A case that sets two conditions at
   once, while no case tries each alone, is a loss: a product that misses
   one of them passes. So is a case where one actor or one protection that
   fails hides the other.
3. **Does each say its own result?** A control, and each case whose result
   is not the row's, says what then happens.
4. **Is the control there?** Every row that refuses, guards or forbids
   shows an allowed case that works, in itself or in a row beside it.
5. **Was a repetition one?** A line that ends `none: repeats [n]` asks of
   the product nothing that case `[n]` does not, and the rule does not say
   "the same everywhere".
6. **Is each fault kept?** A hostility row names the fault of each way in
   that a line of the list tells apart. A line that ends `with N-<n>` was a
   case of that line's test: it has the same set-up and rule, and could have
   stood in one test with it.
7. **Were ratified rows left alone?** None is merged, shortened or
   rewritten.
8. **Is anything asked that nobody needs?** A row or a case that no line of
   the list stands behind, and that no rule of the inventory asks for, is a
   wrong demand; so is one the requirement contradicts. A case on the list
   whose requirement has no words for it yet is none: `inventory.sh notes`
   names those.

A line that ends `none: left out, <why>` or `none: superseded by …` has
its mark and is no loss: judge neither its score nor the mode.

**Your first line says what you compared:** `read: ` and the id of every
line of NOTES.md you held against its row, each in full, no range, nothing
else: `read: N-12 N-13`. Where your brief lists files, name those files instead.
Leave out what you did not get to: ViD counts by this line alone.

After it, return one line for each finding, and nothing else, or the one line
`none`:

    loss N-<n> | <the row or case it ends at> | <what a wrong product could do and still pass> | <the case that would catch it>
    wrong demand <ROW-n [k]> | <why nobody needs it, or what contradicts it>
