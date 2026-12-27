# ViD spec contract 3

Every message between those who change a product's spec and the planner that builds from it, and between ViD and the people outside who review the
spec. It stands beside `contract/CONTRACT.md`, the contract between ViD and the side that builds, and has a number of its own: a new number here stops no
DevAgent. The number is on the first line, in `SPECCONTRACT` of `checks/lib.sh`, and in HISTORY.md, which says what each number means.

- **The home** is the repository that holds the spec. **The planner** is the session that holds ViD's lock and records. **A spec folder** is a
  writer's own folder, made from the home. **A change** is a pull request in the home, S-4. **A request** is an issue in the home, S-12. **In charge** is the login the home's file `in-charge` names last.
- **The rules** say when the number goes up and what each side does when the numbers differ.
- **The messages** and **The lines** are the two tables the check reads. **The forms** follow in words.
- `examples/` holds a sample of each form; `sides` names this contract's letter, title and sides. The check is `contract/check.sh -C contract/spec`.

## The rules

**When the number goes up.** Only when one side must change to understand the other: a form changes so that today's reader would read it otherwise, a
message is added that the other side must act on, or a line is added where today's reader does not skip what it does not know. Anything else keeps
the number. A line of the file `in-charge` (S-2), or of a change's body (S-4), that a side does not know is skipped, so adding one keeps the number.

**To add, change or retire a message:** as `contract/CONTRACT.md` says, with an entry in HISTORY.md. An id is never used again, and a form once released goes
on being read, a retired one too.

**Where the number stands.** The planner's in the file `in-charge` (S-2), the spec side's in the body of each change (S-4), both as `spec-contract: <n>`; a request (S-12) carries the planner's too. No comment carries it.

**When the numbers differ.** Each side knows its own number and the one before.

| | The planner has 1 | 2 | 3 |
|---|---|---|---|
| **The spec side has 1** | works | works: the planner still reads 1 | the spec folder does not open: "update the plugin" |
| **2** | works: the spec side writes 1 | works | works: the planner still reads 2 |
| **3** | the spec folder does not open: "the delivery's ViD is updated first" | works: the spec side writes 2 | works |
| **No number in S-2** | the spec folder does not open: "the delivery's ViD cannot take changes yet; it is updated first" | | |

The spec side compares at each start and at each hand-in. The planner compares the number of S-4 when it reads the change, for one opened before an
update, and sends it back (S-6) when the two are two or more apart.

One number apart works for a spec whose header holds no `detail:` (S-1). With that line the two numbers must be the same: the spec folder does not open, in the words of the
table for two apart, "update the plugin" or "the delivery's ViD is updated first". A plugin at 2 does not know this and opens the folder: a draft refused there ends with the words to update it.

Requests (S-12 to S-14) came with number 2: a spec side at 1 is shown none, and a planner at 1 sends none. The changes go both ways all the same.

## The messages

One line a message, its fields separated by tabs, the first line naming them. The fields are those of `contract/CONTRACT.md`, but for these:

| Field | Holds |
|---|---|
| `id` | `S-<n>`, never used again; the next free one is S-15 |
| `writer` | `spec`, who changes the spec or has it reviewed, or `plan`, the planner |
| `reader` | the same words, or `people`, those who review from outside |
| `modes` | `both`: nothing here differs between GitHub auto and GitHub manual |
| `team` | `-`: a team that builds has no part in it |

```contract-messages
id	writer	reader	modes	place	first line	found by	words	team	since	until
S-1	spec	plan	both	branch	^main$	pattern	-	-	1	-
S-2	plan	spec	both	file	^in-charge [A-Za-z0-9-]+ since=[0-9TZ:-]+ by=[A-Za-z0-9-]+$	words	in-charge 	-	1	-
S-3	plan	spec	both	branch	=S-1	none	-	-	1	-
S-4	spec	plan	both	pull	^vid: change — .+$	words	vid: change — 	-	1	-
S-5	spec	plan	both	comment	^vid: yes [0-9a-f]{40} — .+$	words	vid: yes 	-	1	-
S-6	plan	spec	both	comment	^vid: back [0-9a-f]{40} — .+$	words	vid: back 	-	1	-
S-7	plan	spec	both	comment	^vid: no [0-9a-f]{40} — .+$	words	vid: no 	-	1	-
S-8	plan	spec	both	comment	^vid: in at [0-9a-f]{40}$	words	vid: in at 	-	1	-
S-9	spec	plan	both	act	-	none	-	-	1	-
S-10	spec	people	both	pull	^vid: review [0-9]+ of the spec at [0-9a-f]{12}, until [0-9]{4}-[0-9]{2}-[0-9]{2}$	words	 of the spec at 	-	1	-
S-11	spec	people	both	comment	^vid: answered — (the spec says it|the spec changes|your call|not now)$	words	vid: answered — 	-	1	-
S-12	plan	spec	both	issue	^vid: wanted — .+$	words	vid: wanted — 	-	2	-
S-13	spec	plan	both	comment	^vid: answer (question|nothing) — .+$	words	vid: answer 	-	2	-
S-14	plan	spec	both	act	-	none	-	-	2	-
```

## The lines

The lines a program reads, under the messages they belong to, in the form of `contract/CONTRACT.md`: a file with no `any` holds no other line.

```contract-lines
id	modes	file	need	line
S-2	both	body	must	^in-charge [A-Za-z0-9-]+ since=[0-9TZ:-]+ by=[A-Za-z0-9-]+$
S-2	both	body	may	^state-repo: [A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$
S-2	both	body	must	^spec-contract: [0-9]+$
S-2	both	body	must	^stages-closed: (-|[0-9]+( [0-9]+)*)$
S-4	both	body	must	^spec-contract: [0-9]+$
S-4	both	body	must	^commit: [0-9a-f]{40}$
S-4	both	body	must	^base: [0-9a-f]{40}$
S-4	both	body	must	^why: .+$
S-4	both	body	must	^count: [0-9]+ changed, [0-9]+ added, [0-9]+ reached$
S-4	both	body	may	^answers: #[0-9]+ [0-9]+$
S-4	both	body	may	^tool: (claude-code|other)$
S-4	both	body	any	-
S-8	both	comment	must	^vid: in at [0-9a-f]{40}$
S-8	both	comment	must	^change: [0-9a-f]{40}$
S-8	both	comment	may	^renumbered: [A-Z]+-[0-9]+ -> [A-Z]+-[0-9]+$
S-11	both	comment	must	^vid: answered — (the spec says it|the spec changes|your call|not now)$
S-11	both	comment	must	^to: https://[^ ]+$
S-11	both	comment	any	-
S-12	both	body	must	^spec-contract: [0-9]+$
S-12	both	body	must	^request: [0-9]+ [0-9TZ:-]+$
S-12	both	body	must	^sent: [0-9]+$
S-12	both	body	must	^at: [0-9a-f]{40}$
S-12	both	body	any	-
S-13	both	comment	must	^vid: answer (question|nothing) — .+$
S-13	both	comment	must	^to: [0-9]+$
S-13	both	comment	any	-
```

## The forms, in words

### Between the spec side and the planner, in the home

- **The spec** *(S-1)*, the home's branch `main`. The planner plans from it. Only a spec whose PRD.md holds `detail:` in its header has the forms that came with number 3:
  `users:` beside it, an item's own `detail:`, the `score:` of a line of NOTES.md and the ends HISTORY.md names, and the marks of a case in INVENTORY.md, `[n] control:`, `-> own result`, `disable:` and `proved-red:`.
  Without that line a spec is as with number 2, whichever side writes it.
  PRD.md's header may also hold the line `tool: other`: the spec was made, all or partly, outside Claude Code. Neither side must act on it: ViD reads such a spec
  whole once before it plans it, and a side that does not know the line skips it.
- **Who is in charge** *(S-2)*, the file `in-charge` on the branch `vid/in-charge`, written by the planner: a line `in-charge <login> since=<UTC time> by=<login>` for
  each time it changed, the last one counting; `state-repo: <owner/name>` when there is one; `spec-contract: <n>`; and `stages-closed:`, each stage closed
  or deployed, or `-`. The writer learns from it who is in charge, which number to write, and which stages stand: a new cut of the stages may not change those.
- **The spec, taken in** *(S-3)*, the same branch `main`. This is the spec; only the planner writes it.
- **A change** *(S-4)*, a pull request from the branch `vid-change/<UTC time>-<login>`, which is one commit on `base`: spec files, files of `design/`,
  `vid-change/review`, and for an incorporation `vid-change/map`. Its body:

  ```
  vid: change — <what it changes, in a few words>
  spec-contract: <n>
  commit: <the branch's head>
  base: <the commit of main it was made from>
  why: <why>
  count: <n> changed, <n> added, <n> reached
  tool: <claude-code, or other>
  answers: #<the request's issue> <its count>

  <text for people>
  ```

  `tool:` says what wrote it; with `other`, the planner has the whole reviewed afresh. `answers:` is there only when the change answers a request
  (S-12), with the count `sent:` the writer read: the request's item is settled by the same landing.

  It counts only when `commit:` is the branch's head: the branch is pushed first and the body written after, so a hand-in cut off is never read as whole.
  The planner checks it, and asks the person in charge.
- **The yes, given beforehand** *(S-5)*, a comment on the change: `vid: yes <commit> — <their words>`. The planner takes the change without asking again. It counts
  only from the login in charge, never edited, and only for that commit; where the check finds something new to judge, the planner asks all the same.
- **Sent back** *(S-6)*, a comment on the change: `vid: back <commit> — <the reason>`, then the places, one a line. The writer puts it right and hands in
  again; the pull request stays open.
- **Refused** *(S-7)*, a comment on the change, which is then closed: `vid: no <commit> — <why>`. That is the end of it.
- **Taken in** *(S-8)*, a comment on the change, which is then closed: `vid: in at <the commit of main that holds it>`, then `change: <the head that was
  taken>`, then `renumbered: <old id> -> <new id>`, a line for each id that got another number. The change is in the spec, at that commit.
- **Withdrawn** *(S-9)*, no words: a person closed the pull request. The change is withdrawn, unless it had landed already.
- **A request** *(S-12)*, an issue in the home, opened by the login in charge: something the planner needs changed in the spec. Its title is its first line:

  ```
  vid: wanted — <what is wanted, in a few words>
  spec-contract: <n>
  request: <its number with the planner> <the UTC time it was made>
  sent: <k>
  at: <the commit of main it was written from>

  <the request: its fields, and each word added since, `said <time>:`>
  ```

  `sent:` counts how often the text was written: words added write the same issue again, one higher. The spec side works it in a folder at `at:` or after it, and
  answers with a change (S-4, `answers:`) or a comment (S-13). It is open while it is wanted. A change stands for it while its pull request is open and its
  newest version was neither sent back nor refused; of two, the one with the lower number.
- **Answered without a change** *(S-13)*, a comment on the request, by anybody who may write in the home: `vid: answer question — <a question for the owner>`,
  or `vid: answer nothing — <id>: <its words>`, when the spec says it already; then `to: <the count sent: it answers>`. One to an older count does not
  count. It decides nothing: the planner checks it, or asks the owner.
- **The request is over** *(S-14)*, no words: the planner closes the issue. It alone does. One closed by a person is told to the owner, and is open again only
  when the planner sends it again.

### To the people who review the spec, in the review's own repository

- **A round of review** *(S-10)*, a pull request whose title and first line read `vid: review <k> of the spec at <12 hex>, until <YYYY-MM-DD>`. People comment on
  its lines, on the whole, or in an issue.
- **An answer** *(S-11)*, a comment on each thread or issue: `vid: answered — <outcome>`, then `to: <the address of the newest comment it answers>`, then the words. The
  outcome is one of four: `the spec says it`, with the spec's line; `the spec changes`, said only once the change is in; `your call`, a technical point left
  to them; `not now`, with why. A newer comment by somebody else opens the thread again, and it gets a new answer.
