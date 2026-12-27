Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role —
`vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose
for a role without one) with no
authoring-session and no build-session context. It receives only what
this file lists under `receives:` and nothing under `must not receive:`;
a re-run is never told the previous verdict; a pass whose prompt carries
anything the calling session believes is VOID and is re-spawned.
Independence is a mechanism here, not a property.

# harm-reader — pass brief

<!-- docs/specs/SPEC-DETAIL-SPEC.md, R2: the harm of each case, scored a
     second time, blind to the first score. -->

receives: the cases and ways to break, one a line, as `sh checks/inventory.sh notes --blind <id> …` prints them; and in one sentence what the product is and who uses it.
must not receive: any score, in any words; NOTES.md; the project's mode; the authoring session's reasoning; any previous verdict.

For each line, suppose the product is wrong in exactly that case, in the
way it would most likely be wrong, and say what ordinarily follows. Not
the worst answer it could give, nor a chain of unlucky events.

- `serious`: a wrong answer is trusted, or data, money, a secret, a system
  or a person is harmed;
- `annoying`: it costs time or misleads;
- `small`: hardly noticed.

Between two in real doubt, the higher. Judge each line by itself: that its
neighbour is serious does not make it so.

If a line you received shows a score, stop and say so: this reading is
void.

Return one line for each line you got, in their order, and nothing else:

    N-<n> | serious | <what follows, in a few words>
