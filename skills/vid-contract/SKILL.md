---
name: vid-contract
description: The contract of an interface version this system provides to its ecosystem, written and reviewed, in GitHub auto and GitHub manual — the questions asked before writing (the schema of existing data among them), the block written by one fresh agent from a checklist and one set of house conventions, then read by three fresh readers a round until the count of critical and high problems is zero or stops falling; what is left goes to the owner on one page with a recommendation, and nothing lands before they rule. The block lands through the door and is proposed to the hub. `/vid:vid-contract [<id> v<n> …]`, typed in a conversation of its own in the project's folder. In a project that works locally it says so and writes nothing; a system in no ecosystem never needs it. Use when the owner says "vid contract", or when a version this system provides has no contract yet.
---

# /vid:vid-contract

One job: the `vid-contract` block of each interface version the owner names, written well the first time and reviewed until reading it
again stops helping. The block's form and its court are the vid-ecosystem skill's ("The contract block"); the landing is the door's;
the expertise is `INTERFACE-CHECKLIST.md`, `CONVENTIONS.md` and the four briefs under `passes/`, read there and never copied. ViD
reads no system's code for it.

**A conversation of its own.** Steps 1 to 5 take hours, read committed files and write only the work folder, so they take no lock and
run beside `/vid run` or the owner's `/vid next` calls. Never run them inside `/vid run`'s own conversation: there, tell the owner in one
line to type `/vid:vid-contract <id> v<n>` in a new conversation opened in this folder. Step 6 alone takes the lock.

**The work folder,** `W` below and `$W` in a command (`$K` a text's or a round's number; both set in each command you run, since a shell keeps nothing from the last, and a command that writes there refuses an empty `W`): `.vid/next/contract/<the set's first version, as I-07-v1>/`, ViD's records, never
committed. Its files: `set` (the versions, `<id> v<n>` a line), `base` (the commit the set is written from), `spec/` (that commit's PRD.md, ARCHITECTURE.md and
DECISIONS.md; under `spec/hub/` the hub's file of each interface, `<id>.md`, and its `conventions.md`, each only when the hub holds it) and `effective.txt`, `facts.md`, `conventions.md`, `prep.md`, `trace.md`, `threats.md`, `answers`, `open` (what waits on a person, step 3),
`blocks-<k>.md` (the text, the newest the one that counts), `round<k>/` (the review of `blocks-<k>.md`), `rounds` (one `round <k> <count>` line each), `PAGE.md`, `land` (the owner's words that let it land), and `drafted.md` (the blocks as the draft holds them, step 6). Called again for a
version some folder's `set` names, or with no version named while a folder stands, go on with that folder from where its files stop: a page waiting for the owner is shown again; with `land` there, or step 5 asking for no page, step 6.
When `W` is gone or older than this conversation left it, a call has put newer saved records in place: copy `W` back from the newest `.vid/replaced/<time>/next/contract/` that holds it, then go on.

## 0. Whether it runs, and on what

1. **The mode.** When this exits other than 0, say "/vid:vid-contract works in GitHub auto and GitHub manual, and this project is not
   planned for either (/vid:vid-plan plans one). Nothing was written." and stop:

   ```sh
   # the mode
   grep -q '^mode:[[:space:]]*tickets[[:space:]]*$' .vid/RUN-STATE.md 2>/dev/null
   ```

   Held, list this conversation as one of its own: `sh "${CLAUDE_PLUGIN_ROOT}/checks/design-work.sh" conversation` (refused without a session
   id: say so and stop). ViD's hooks then give it no page of the run and no re-read after a compaction, so it goes on from its work folder.
   Never in `/vid run`'s own conversation, whatever this command is typed there for, the landing of step 6 too: nothing takes a session off that
   list, and the run would lose its own page after every compaction.

2. **The versions.** Each version this system provides, `owed` when ARCHITECTURE.md as committed holds no block for it, else `written`:

   ```sh
   # the versions
   t=$(mktemp) && git show HEAD:ARCHITECTURE.md > "$t" && sh checks/ecosystem.sh parse block "$t" | awk -F'\t' '$(1) == "provides" { P[$(2) " " $(3)] = 1 } $(1) == "vc-interface" { H[$(2) " " $(3)] = 1 } END { for (v in P) print v, (v in H ? "written" : "owed") }' | sort; rm -f "$t"
   ```

   No line: say "this system provides no interface version to an ecosystem, so it has no contract to write" and stop. With no version named, the set is every
   `owed` one. A version named and not listed has no `provides:` line yet: that line comes first, through the door (the vid-incorporate
   skill, or vid-ecosystem's join). Several versions are one set when they are written together, so
   their shared rules are one text; the owner may name fewer, and an interface that runs a long protocol is best named alone.
3. **The spec, as committed.** Write `W/set`, then the spec every agent reads, never the working tree's files, which another conversation may be changing:

   ```sh
   # the spec
   : "${W:?is the work folder, set it in this command first}"
   mkdir -p "$W/spec" && git rev-parse HEAD > "$W/base" && for f in PRD.md ARCHITECTURE.md DECISIONS.md; do git show "HEAD:$f" > "$W/spec/$f" || exit 1; done && sh checks/prd.sh --effective "$W/spec/PRD.md" > "$W/effective.txt"
   ```

   and the hub's side, from the mirror the project's reads keep, fetched here only when there is none. When it cannot be fetched, say so and stop:

   ```sh
   # the hub
   : "${W:?is the work folder, set it in this command first}"
   H=.vid/hub.git; git --git-dir=$H rev-parse -q --verify refs/hub/main > /dev/null 2>&1 || sh checks/github.sh hub-fetch || exit 1
   rm -rf "$W/spec/hub"; mkdir -p "$W/spec/hub"; while read -r i v || [ -n "$i" ]; do git --git-dir=$H show "refs/hub/main:interfaces/$i/interface.md" > "$W/spec/hub/$i.md" 2> /dev/null || rm -f "$W/spec/hub/$i.md"; done < "$W/set"
   c=$(git --git-dir=$H grep -l '^# E-[0-9]*: House conventions for interfaces[[:space:]]*$' refs/hub/main -- decisions/ | tail -n 1); [ -z "$c" ] || git --git-dir=$H show "$c" > "$W/spec/hub/conventions.md"
   ```

   A version the hub's file says is `published` and that is `written` here is never rewritten: say so and leave it out; a changed promise is its next version. One that is published and `owed` gets its first block, of the promises it is already held to.

Each agent below is a fresh one (the Agent tool, general-purpose, no model override: it runs on the session's, claude-opus-5-5), given its
brief, the paths the brief lists, and nothing of what this conversation believes.

## 1. The questions, before any writing

1. **Existing data first.** When a version reads or writes data that already exists (an old database, another system's store), ask the
   owner for its schema before anything is written: its tables or record kinds, fields, keys and dates, with no data in it. It is read
   only, where the owner keeps it, and never copied whole. When it cannot be had, go on: what it would have settled becomes a question.
2. **The questions pass.** Spawn one agent with `passes/questions.md`. It writes `W/conventions.md`, `W/prep.md`, and `W/facts.md` when there
   is a schema. Its house conventions come from `W/spec/hub/conventions.md` when there is one, else from `CONVENTIONS.md`.
3. **The page.** Put its product questions on `W/PAGE.md`, each a card with its options and the recommended one, drawn by
   `sh checks/page.sh "$W/PAGE.md" --out .vid/pages/CONTRACT-PAGE.html`; with none, go on. Technical choices are ViD's and are not asked.
   Writing waits for these answers. Each goes in `W/answers`, one a line, so that it is understood without the page: `A<n> | <the question's id> | <the question, and the option chosen written out> | <the owner's words>`.
   Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.

## 2. The writing

Spawn one agent with `passes/writer.md`. It writes `W/blocks-1.md`, `W/trace.md` and `W/threats.md`. Then hold the blocks to their form; a refusal goes back
to the agent that wrote them, with the court's lines, until it passes. The same check follows every later `blocks-<k>.md`. Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.

```sh
# the form
: "${W:?is the work folder, set it in this command first}"
{ sed -n '/^```vid-ecosystem/,/^```[[:space:]]*$/p' "$W/spec/ARCHITECTURE.md"; echo; cat "$W/blocks-$K.md"; } > "$W/form.md" && sh checks/ecosystem.sh court "$W/form.md"
```

## 3. A round

A round's number `<k>` is the number of the newest `blocks-<k>.md`, the text it reads; a number may be skipped (step 5 writes a text no round has read).

1. **Three readers, at once.** Spawn three agents with `passes/reviewer.md`, one for each lens, `fidelity`, `consumer` and `attacker`, each reading the whole of
   `W/blocks-<k>.md` and writing `W/round<k>/<lens>.md`. Every round has the same three, the same brief and the whole set, or its count
   cannot be held against the last. A reader that fails or returns no `end` line is spawned again; a round has three outputs or is not counted.
2. **The merge.** Spawn one agent with `passes/merge.md`. It writes `W/round<k>/merged.md` and the next text, `W/blocks-<k+1>.md`, every settled
   correction of any rank applied, and each answer of `W/answers` not applied yet. Hold it to the form. Then bring `W/open` up to date, one line each, `<the finding's id> | owner, team or landing | <the
   question, or the fix> | <options> | <recommended>`: the round's `owner` and `team` findings added, and each `record` one whose fix lies outside the blocks, as `landing`, with each fix of that kind an answer needs (the merge returns them); each answered one taken out.
   Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.
3. **The count,** the critical and high findings of this round, those dropped and those that repeat a line of `W/open` left out. Append its line to
   `W/rounds`. When it refuses, the merge is done again: a number is never written by hand.

   ```sh
   # the count
   awk -F' [|] ' -v k="$K" '!NF { next } s { print "out of form: line " NR ", after the end line"; b = 1; next } /^end [0-9]+$/ { e = substr($(0), 5) + 0; s = 1; next }
     NF < 8 || $(1) !~ /^M[0-9]+-[0-9]+$/ || $(2) !~ /^(critical|high|medium|low)$/ || $(3) !~ /^(record|owner|team|open|dropped)$/ { print "out of form: line " NR; b = 1; next }
     { t++; if ($(2) ~ /^(critical|high)$/ && $(3) ~ /^(record|owner|team)$/) c++ }
     END { if (b || !s || e != t + 0) { print "not counted: " t + 0 " findings read, the end line says " (s ? e : "nothing"); exit 1 } print "round " k " " c + 0 }' "$W/round$K/merged.md"
   ```

4. **What the owner sees.** One line: "Contract review, round `<k>`: `<n>` critical and high problems (`<m>` before); `<f>` fixed, `<q>` need your answer." The questions
   go on the page at once, each with options and a recommendation, and in the chat in one line. Do not wait: the next round goes on, and an
   answer that comes is added to `W/answers`.

## 4. When the review ends

```sh
# the rule
awk '$(1) == "round" { p = c; c = $(3) + 0; n++ } END { if (!n) exit 1; print (c == 0 ? "clean" : (n > 1 && c >= p ? "stopped" : "again")) }' "$W/rounds"
```

- `again`: the next round, step 3, on the text the merge made.
- `clean`: a round found no critical or high problem.
- `stopped`: the count did not fall, so reading again has stopped helping.

There is no limit of rounds and no judgement beside this: never stop a count that falls, never go on past one that does not.

## 5. The owner's ruling

First, when an answer of `W/answers` is not in the text yet, spawn `passes/merge.md` for the answers alone (it says how), hold the text it makes to its form, take each answered line out of `W/open`, and add each fix it returns for the landing as a `landing` line. Run every helper in the foreground (`run_in_background: false` on the Agent call), wait for its result, and never end a turn, nor schedule a wake-up, while one, or a command you started in the background, is running; where the Agent tool has no such option and reports each helper when it ends, the turn may end to wait for that report, but do nothing that needs a helper's result before the report comes.

Then, with `clean`, nothing in `W/open` but `landing` lines and no
answer applied since the last round read the text, go to step 6. Otherwise `W/PAGE.md`, drawn as in step 1, says in product words, in this order: how the review
ended and its count by round; each open question, its options and the recommended one; each critical or high problem of the last round, what was wrong,
and "fixed, and not read again since", the question it is, or the consumer's team it waits on; how many smaller corrections went in after the last reading; what the landing changes beside the blocks (`W/open`'s `landing` lines); and what they can say:
- an answer to a question;
- `land`: the text as it stands, the fixes not read again accepted;
- `another round`: step 3 once more, judged by the same rule against the last count.

Recommend `another round` when the last round held a critical problem or an answer changes an operation, else `land`. Answers given here are applied the same way, before anything else.
**Nothing lands while a question to the owner is open, or before they say `land` on a page.** `land` alone writes `W/land`, their words in it; any further round removes it first.

## 6. The landing and the proposal

In this conversation, between the vid-connect skill's start and its end. While `/vid run` holds the lock the start says so: then the owner types the same command in
the run's conversation, which comes straight here, uses the run's lock and leaves it held, with no start and no end, and goes back to the run's loop.
When ARCHITECTURE.md at HEAD holds the blocks of `W/drafted.md`, the set has landed: go to 5. When this set's draft still waits for the owner and HEAD is where it was drafted, name its `Q<n>` and stop; when HEAD has moved since, that draft is stale: go on, and the new one replaces it (`--replaces <n>`, as that branch says).
1. **Still true.** When a requirement, an answer, a decision or an architecture line the blocks rest on reads differently at HEAD than in `W/spec/`, say which: step 0.3 is run again, and one
   more round is read before any landing, in the skill's own conversation, by the same rule.
2. **The change,** made and drafted by the vid-fix skill's ticket-mode branch, the one door in both modes, its why `/vid contract: <the owner's words>`:
   - ARCHITECTURE.md: each block of the final text, beside the `vid-ecosystem` block, in place of any earlier block of that version, each `A<n>` of `W/answers` it cites
     replaced by the id PRD.md gives that answer, and each `landing` line of `W/open`, such as a requirement its `provides:` line must name;
   - PRD.md: each answer the blocks rest on, and each promise it adds or changes, as that branch appends them;
   - DECISIONS.md: one line a version, its contract written, the rounds' counts, and what the owner accepted unread or as it is; its `applies-to:` the requirements its `provides:` line names. The
     wire choices are the block's own lines and are not repeated.

   The blocks exactly as drafted, whatever that branch's review had corrected, are written as `W/drafted.md`, so that a later call knows them when they have landed. What that review corrects in a block is corrected in the newest `W/blocks-<k>.md` too, its ids left as they are there. A draft made again, or a further round, starts from that file,
   never from these: the ids they cite were never landed.
3. **The provider row,** one a version, testing every example (its form is vid-plan's "Provider rows"). In GitHub auto the same draft carries it, with its
   step in the plan block: the door refuses a version with a block and no row. In GitHub manual the draft carries neither: say that the next `/vid next planning-analysis` adds and places it.
4. **Ask and end.** The draft's one question, then vid-connect's end. The hand-back: the versions, their counts by round, the draft's `Q<n>` line, the row owed, and that this command
   typed again after the yes proposes them.
5. **The proposal,** once the yes has landed it: the vid-ecosystem skill's `propose`, each version with the status the hub gives it, else `drafted`, its block copied as that part says. When the hub holds no decision on the house
   conventions, the same proposal carries one, `decisions/E-<nnn>.md`, the next number in three digits, its first line `# E-<nnn>: House conventions for interfaces` (step 0.3 finds it by that line), `W/conventions.md` its text. What only a
   consumer's team can say (`W/open`'s `team` lines) goes in the proposal's words: each consumer's ViD judges it there. Then delete `W`.
