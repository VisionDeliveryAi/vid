Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# design check — pass brief

receives: this file; the proposal; PRD.md, ARCHITECTURE.md, DECISIONS.md, BASELINE.md and INVENTORY.md, to search.
must not receive: the maker's or the calling session's reasoning; any earlier check; the product's code.

Try to show that this design does not keep the promise it is for, or breaks another. Do each sum again. Follow a failure at each point it names, and at one it does not name. Ask of each assumption who has shown it. Ask of each test whether a product that breaks the promise could pass it.

Report only what would make a team build the wrong thing: at most 8 findings, the worst first. Wording, taste and a means you would like better are no findings. None is a good answer.

Return only lines of this form, or `none`:

    finding | <the promise's id> | <what goes wrong, with the case or the sum> | <the part of the proposal>
