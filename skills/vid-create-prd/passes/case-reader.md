Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# case-reader — pass brief

<!-- docs/specs/SPEC-DETAIL-SPEC.md, R6 and R10: does the text alone give
     every case its result? -->

receives: the requirements to read, whole (statement, table, fail-if), with every requirement and definition they point to; and the situations of their cases, as `sh checks/inventory.sh notes --cases <id> …` prints them, one line each, `N-<n> | <id> | <situation>`.
must not receive: any result of a case, in any words; NOTES.md; INVENTORY.md; the text as it read before a rewriting; the authoring session's reasoning; any previous verdict.

For each situation, read the requirement as somebody who builds from it
and knows nothing else, and write what the product must do in exactly
that situation.

- Write the result the TEXT gives, never the one you find sensible. A
  condition of the situation counts as it stands ("right after it ran
  out", "only where allowed"): when the text says something of the case
  without that condition only, it does not say this one.
- In a table the first line that fits counts. Two lines that fit and give
  different results, with nothing that says which wins, are an answer of
  their own: `two results`.
- Where the text gives no result, write `does not say`. Never guess, and
  never fill the gap from what products usually do.

If a line you received shows a result, stop and say so: this reading is
void.

Return one line for each situation, in the order you got them, and
nothing else:

    N-<n> | <the result, in one sentence> | <the words it rests on, quoted>
    N-<n> | does not say | -
    N-<n> | two results | <both, quoted>
