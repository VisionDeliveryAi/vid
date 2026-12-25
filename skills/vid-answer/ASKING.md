# A change to the spec, asked of who writes it

Ticket mode, both GitHub modes, and only while `.vid/tw/settings` has a `spec-writer:` line: `helper`; `command: <a shell line>`, another tool; or `home`, whoever opens the spec from its repository on GitHub, on any computer. The planner, /vid run's conversation
or /vid next's, then writes a request in place of the change; the change is worked out in a folder of its own (with `home`, one on their computer), which holds the spec and nothing of the plan; and what comes back
is an ordinary draft of this project, asked, answered and landed as any draft. A person who typed a verb in this folder is not sent here: their change is made with them, there.

**Always done here,** by the text that sent you, all of it:

- a correction of ARCHITECTURE.md that a decision of the team's calls for;
- working out a technical design (the vid-tech-design skill). Taking one in is a request, verb `incorporate`;
- a design of screens, a new one or a round;
- the planner's own marked lines: the rows a plan adds, and PLAN.md;
- an incorporation whose record is a link, an ecosystem's hub file or a team's pull request: the folder has no copy of it.

## 1. The request

One for each item, at once when its `door:` line, or its row or finding, comes. A file with these fields, each at a line's start; a text may go on over the next lines:

| Field | What it holds |
|---|---|
| `want:` | what the spec must say, in product words. For a disputed criterion the new line whole, copied from the file its `door:` line names |
| `verb:` | `fix`, `add`, `stage` or `incorporate` |
| `item:` | what it answers, always: `finding:12:1`, `own:5`, `held:ROW-7`, `OQ-3`, or the owner's words when it is on no list |
| `for:` | the keys the `door:` line gives for `--for`, commas between; empty when it gives none |
| `words:` | the words of whoever ruled, whole, with the line's bracket that says whose they are |
| `because:` | what was seen: the finding, the answer, the failure |
| `touches:` | the tests, requirements and decisions you know it bears on |
| `stays:` | what must not change |
| `record:` | an incorporation's alone: a path the project's last commit holds. Commit the record first, as the vid-incorporate skill's §1 says |

`want`, `touches` and `stays` name nothing of the plan: no step, no ticket, no plan block. Who writes it does not have the plan, and what they need of it you say in product words.

`sh checks/ask.sh new <file>` prints `ask <K>`. Refused, it says why: put the file right. `request <K> answers … already` is no fault: the item has its request, and there is
nothing to do. An answer to a question a request waits for is no new request either: `sh checks/ask.sh again <K> "<the words>"`.

## 2. Sent out

`sh checks/ask.sh open <K>` prints `ask-folder <K> <folder>`. One request is worked on at a time; the next is `ask-due` once this one is done. Then, by the setting:

- **`helper`:** one fresh agent (the Agent tool, `claude-opus-5-5`), given three things and nothing else: the folder's path; the path `${CLAUDE_PLUGIN_ROOT}` stands for; and the section "Asked by the
  delivery" of `${CLAUDE_PLUGIN_ROOT}/skills/vid-connect/SPEC-FOLDER.md`, word for word. Tell it nothing of the plan, of a ticket, or of what you think the change is. It starts its own
  reviewer. In /vid run it works in the background, and the round goes on at once; in /vid next wait for it, saying so in one line.
- **`command: …`:** `VID_PLUGIN="${CLAUDE_PLUGIN_ROOT}" sh checks/ask.sh run <K>`, a command of its own with `run_in_background: true`, under no `timeout`, as it may take as long as a change takes. It starts the tool in the
  folder with the same text, and prints `ask-ready <K>` or `ask-failed <K> <times>` at its end. In /vid run go on with the round; in /vid next wait for its end.

- **`home`:** each request goes out at once, however many are out, and `open` prints `ask-sent <K> #<n>`: it is an issue in the spec's repository now. There is nothing to start, to wait for or to take. Tell the owner once, in product
  words, what is wanted, and where it is answered: `/vid:vid-fix <the spec's repository>` in an empty folder, on any computer; typed with no words later, it shows what waits. What comes back is a change, `change-due`, or one of the lines below.

Write no file of the spec here for the same item meanwhile. When the agent or the command ends, `sh checks/ask.sh take <K>`, whatever it said at its end.

In /vid run tell the owner one line when the request goes out, what is being written, and one when its draft is asked. Nothing of the folder, nor of the lines below.

## 3. The lines

`round.sh step` prints them in /vid run, `round.sh wait` ends on `ask-ready` and at the end of a reading, and in /vid next they are the triggers' `context ask-…` lines; `ask.sh take` and `ask.sh reviewed` print
the same words. Each comes again until it is done. `take` run again after a stop anywhere goes on from there, and one draft comes of it. None holds up a ticket, a decision or a landing.

| Line | What you do |
|---|---|
| `ask-due <K> — <want>` | Section 2: `open`, then the helper or the command. With `own:<id> is answered: <words>`, first `sh checks/ask.sh again <K> "<those words>"`. With `since <time>`, it is out for over an hour: look whether the agent or the command still works; if it does, leave it |
| `ask-sent <K> #<n>` | It is out, on GitHub. Nothing to do |
| `ask-out <K> #<n> since <time> — <want>` | GitHub manual: it waits for whoever writes it. One line to the owner, nothing to do |
| `ask-ready <K>` | `sh checks/ask.sh take <K>`: its answer is there; or its draft is made and was neither asked nor landed yet, and `take` names it again |
| `draft <n>`, exit 0 | It is a draft of this project now, with the lines `land.sh draft` prints. Go on with the text that sent you, from its ask: asked, or landed on the answer already given, as the item's `door:` line says. A technical design's: as the vid-tech-design skill's "The answer" says |
| `ask-place <K> <ids>` | GitHub auto: the change is written, and its place is yours. Its text is under `.vid/tw/asks/<K>/draft/`; the tree stays as it is. For its new tests write the plan block in a file, as `${CLAUDE_PLUGIN_ROOT}/skills/vid-plan/PLACING.md` says; for `unmet:<id>`, a known limit of a problem with no test, or a standing line that needs it, the whole of PLAN.md as it should stand, in a file outside the tree. Then `sh checks/ask.sh take <K> [--plan <block file>] [--plan-md <file>]`, both when both are wanted. With ` — <words>`, what the plan's check or the reader found wrong of the place you gave: mend that. A row of the change that itself is wrong is not yours to mend: `again` |
| `ask-review <K> <folder>` | One fresh agent (the Agent tool, `claude-opus-5-5`), beside the round in /vid run, one at work not started again. `<folder>/to-read` says what is read: section 4. Its answer goes in `<folder>/answer`, `none` or its `finding <id>[, <id>…] \| <why>` lines; `sh checks/ask.sh reviewed <K> <folder>/answer`, and with nothing printed `take <K>` again |
| `ask-question <K> — <the question>` | Look in the spec first, as for any question of a team's: what stands there you answer, `sh checks/ask.sh again <K> "<the answer, and the text it rests on>"`. Else it is the owner's: `sh checks/queue.sh ask own "<the question, and what is recommended>" --gates "<what waits>"`, then `sh checks/ask.sh waits <K> own:<id>`. Other requests go on. The answer's `door:` line leads to `again <K>` with their words |
| `ask-nothing <K> — <the line of the spec>` | Read that line in the spec. **It does not say it:** `again <K> "<why not>"`. **It does,** and ViD ruled the item: `sh checks/queue.sh answer <its Q or key> --by RM no "the spec says it already: <id>"`, one line to the owner. **It does,** and the owner ruled it: tell them, with that line, and settle it by their answer, never by yours. Then `sh checks/ask.sh end <K> "<why>"`. It is refused while the item's newest answer still asks for a change, or when no answer could settle it: then `again`, or `here` |
| `ask-back <K> — <why>`, `ask-failed <K> <times>` | `sh checks/ask.sh again <K> "<the reason, in product words>"`, then section 2. The second time, propose to the owner once that this change is written here; on their word `sh checks/ask.sh here <K>`. `ask-back <K> — it was closed on GitHub`: ask the owner what it means: still wanted, `again`; written here, `here`; wanted no more, `end <K> "<their words>"` |
| `ask-stale <K> <n>` | A landing moved the spec under its draft: `take <K>` makes the new one from the text kept. Then as `draft <n>`; a yes given to the draft before it is not used for this one, but where the item's own skill says it holds |

`again`, `here` and `end` are refused with `answer change #<c> first` while a change handed in stands for the request: see that one through, by the vid-answer skill.

**Here after all.** At the owner's word, at any time, `sh checks/ask.sh here <K>`: the request is over, and the change is made in this conversation by the text that sent you. What was drafted so far
is there to read under `.vid/tw/asks/<K>/draft/`, never to be copied over the spec's files.

## 4. What the fresh agent reads

`to-read` has a line for each thing, by its first word:

- **`whole:`**, since another tool wrote the change, or the spec moved since it was made: the whole change, by the review the vid-fix skill's step 2 names, delta mode. Give it `<folder>/draft/` (`files/` the spec's files as the change
  leaves them, `deleted`, `why`) with the request's `words:`; where `to-read` says `the spec moved:`, those lines too, and that a contradiction with one of them is a finding.
- **`step <row> <step> …`**, since you placed those tests: whether each can be shown in its step with what that step and the steps it builds on bring, the last question of
  `whole-set-review.md`, which its writer's reviewer could not be asked. Give it those rows, the lines of their steps in the block you gave, ARCHITECTURE.md, and whole each row you added yourself. A finding
  of this kind begins `step:` after the bar. Ten or more such rows go to the vid-placement-review skill, as in any plan.

Both at once are one agent and one file. A finding on a step comes back to you as `ask-place`; any other goes back to the writer.
