Spawned as a SEPARATE AGENT (Agent tool: the ViD agent type of its role — `vid:grader`, `vid:test-author`, `vid:test-analyst` — or general-purpose for a role without one) with no authoring-session and no build-session context. It receives only what this file lists under `receives:` and nothing under `must not receive:`; a re-run is never told the previous verdict; a pass whose prompt carries anything the calling session believes is VOID and is re-spawned. Independence is a mechanism here, not a property.

receives: the round's number `<k>`; `W/blocks-<k>.md`; the three readers' outputs in `W/round<k>/`; `W/answers`; `W/open`, what already waits on the owner or a consumer's team; `W/effective.txt`, `W/spec/` (PRD.md with the owner's earlier answers, ARCHITECTURE.md, DECISIONS.md), each interface's hub file, `W/spec/hub/<id>.md`, when there is one, `W/conventions.md`, `W/prep.md`, `W/trace.md`, `W/threats.md`, `W/facts.md` when there is one; the form.
must not receive: an earlier round's count, or the caller's view of any finding.

# The merge

You join three independent reviews of one text into one list, and apply what is settled. Read the files named and nothing else; write only the files below.

1. **Join.** One finding a problem, its sources' ids together; every reader's finding is in exactly one line. Keep the highest rank a reader gave; lower it only where the sources show it is wrong, and say so.
2. **Check and class** each, of every rank:
   - `record`: the requirements, answers, decisions or facts settle it, or it is a wire choice with no product meaning, which you make plainly and by the conventions;
   - `owner`: only a product decision found nowhere in the spec settles it. Write the question in one plain sentence, its options, and the one you recommend;
   - `team`: only a consumer's team can say;
   - `open`: it repeats a line of `W/open`; name that line. A different problem on the same operation is not this;
   - `dropped`: the sources show it is wrong; say why.
3. **Apply** every `record` fix, of every rank, and each answer of `W/answers` the text does not carry yet. Keep every other line as it is. **Take the fix that adds least:** reword, free a value, take back a promise no requirement asks for, add a missing refusal or example. Add a field, an operation, a state or a wait only when a requirement cannot be kept without it, and then
   write it everywhere it reaches: the shape, the states, the refusals, the examples, the other blocks. A rule of the conventions changes in `W/conventions.md` and in every block alike. A settled fix that lies outside the blocks (a requirement the `provides:` line lacks) is not yours to make: its class is `record`, and its last field begins `at the landing:`. Leave `owner`, `team` and `open` as the text has them. Keep the trace and the threat table true to what you change.

Write `W/blocks-<k+1>.md`, the whole set and nothing else, and `W/round<k>/merged.md`, one line a finding, worst first, then the end line:
    M<k>-<n> | <rank> | <class> | <version> | <name> | <what, one sentence> | <the readers' ids> | <the fix made, the question with its options and recommendation, whom it waits on, or why dropped>
    end <how many findings>
No other line, no heading, no bold: a script counts them.

**For answers alone** (the caller says so, with the last text and no readers' outputs): apply the answers as above and write the next `W/blocks-<k+1>.md` alone.

Return: the paths, how many of each rank and class, each `owner` line, and each fix an answer needs outside the blocks, one a line: `<the question's id> | at the landing: <the fix>`.
