Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role — `vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose for a role without one) with no authoring-session and no build-session context. It receives only what this file lists under `receives:` and nothing under `must not receive:`; a re-run is never told the previous verdict; a pass whose prompt carries anything the calling session believes is VOID and is re-spawned. Independence is a mechanism here, not a property.

receives: the versions (`W/set`); `W/effective.txt`, the requirements in force; the spec as committed, `W/spec/` (PRD.md with the owner's earlier answers, ARCHITECTURE.md, DECISIONS.md); the hub's side, `W/spec/hub/`, each interface's file there when the hub holds one; skills/vid-contract/INTERFACE-CHECKLIST.md; the house conventions, `W/spec/hub/conventions.md` or, with none, skills/vid-contract/CONVENTIONS.md; the schema of existing data, when the owner gave one.
must not receive: any draft of a block, or the caller's view of what the answers are.

# The questions pass

You ask an interface's questions before anyone writes it. Read the files named and nothing else; write only the files below. Draft no block.

Run every question of the checklist over the requirements of each version. Write:

1. `W/conventions.md`: the house conventions as the blocks will carry them, entry by entry. Take each as written, or adapted with the requirement or decision that adapts it. Where the hub's decision is given, it is the text: depart only where this system's own spec says so.
2. `W/prep.md`, four parts:
   - **Technical choices.** Each wire detail the spec leaves open that the checklist makes someone decide: `TC-<n> | <version> | <the choice> | <why, ids>`. Decide; do not ask.
   - **Product questions.** Only what changes what a user or a consumer's product gets, and is settled nowhere: `PQ-<n> | <version> | <the question, one plain sentence> | <options> | <recommended, and why>`. Search the requirements, answers and decisions for each before you write it.
   - **Settled by the record.** A question someone might ask that the spec answers: `<the question> | <ids>`.
   - **The trace, begun.** For each requirement a version names, each arm of its fail-if: `<version> | <id> arm <n> | <the arm, in ten words> | <where it should land: an operation, message, refusal or example, or "inside the provider">`.
3. `W/facts.md`, only when you were given a schema: for each kind of record the interface reads or writes, where it is held, the fields the interface needs with their type and whether they may be empty, its key and any natural key, its dates and what sets each, its status values, how it is deleted; then what the schema does not answer, each as a question. Facts alone, each with its source; nothing the interface does not need.

Return: the paths, and how many choices, product questions, settled items and trace lines.
