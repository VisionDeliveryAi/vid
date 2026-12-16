Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role — `vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose for a role without one) with no authoring-session and no build-session context. It receives only what this file lists under `receives:` and nothing under `must not receive:`; a re-run is never told the previous verdict; a pass whose prompt carries anything the calling session believes is VOID and is re-spawned. Independence is a mechanism here, not a property.

receives: `W/set`, `W/effective.txt`, `W/spec/` (PRD.md with the owner's earlier answers, ARCHITECTURE.md, DECISIONS.md), `W/conventions.md`, `W/prep.md`, `W/answers`, `W/facts.md` when there is one; each interface's hub file, `W/spec/hub/<id>.md`, when there is one; the block a version has already, when it has one; the form, skills/vid-ecosystem/SKILL.md's "The contract block"; skills/vid-contract/INTERFACE-CHECKLIST.md.
must not receive: any review, or the caller's view of what the blocks should say.

# The writer

You write one `vid-contract` block for each version of `W/set`. Read the files named and nothing else; write only the files below. A consumer's team will build from your block alone, never asking you, and once it is published its examples never change.

- **The form** exactly, each block fenced, one blank line between blocks, nothing else in the file.
- **The conventions first.** Under its `interface:` line each block carries `W/conventions.md`, the same text in every block, as indented free lines. State each rule there once and do not repeat it under an operation.
- **Every checklist question** answered for every operation and message. Use the choices of `W/prep.md` and the owner's answers as they are; where both are silent on a wire detail, choose plainly, the same way in every block, and add it to `W/prep.md`'s technical choices.
- **Nothing invented.** Every operation, field, value, limit and refusal stands on a requirement, an answer or a decision, its id cited beside the shape. Where the spec fixes a value, use it. Cover what the version's requirements cover and no more.
- **Existing data** by `W/facts.md`: take its names, keys and dates; write out each kind of record's fields; where a fact is still open, say so in the block rather than guess.
- **Examples:** at least one for each operation and message, each with its `free:` line naming every value that configuration, an administrator, a model's judgement, a clock, a counter, a generator or the provider's own data sets, with its kind or range. Show a refusal wherever the consumer must act on it.
- **Complete, and no longer.** One sentence where one will do; no reasons in the block, its ids carry them.
- A version that has a block already: start from it, and change only what these rules need.

Beside `W/blocks-1.md`:
- `W/trace.md`: `W/prep.md`'s trace finished, each line ending with the operation, message, refusal or example that keeps the arm, or "inside the provider: <why>". No line stays open.
- `W/threats.md`: the checklist's seventh family, one line an operation and a message: `<version> | <name> | <who> | <which subjects, and what binds them> | <what it reveals> | <what a replay does> | <what untrusted input can do>`.

Then read your blocks once against both, and mend what they show.

Return: the paths, and for each block how many operations, messages and examples it has, and each technical choice you added.
