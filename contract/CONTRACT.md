# ViD contract 2

Every message between ViD and the side that builds: ViD's own DevAgent in GitHub auto, a team of people in GitHub manual. One document,
one number, for both sides. The number is on the first line, and nowhere else in this folder does it have to be changed by hand but in
HISTORY.md, which says what each number means.

- **The rules** below say when the number goes up, how a message is added, changed or retired, and what each side does when the numbers differ.
- **The messages** and **The lines** are the two tables the check reads.
- **The forms** follow in words: first what the building side sends, report by report, then the messages the rest of the text does not give.
- `examples/` holds a sample of each form, and the check beside this file holds the tables, the samples and both sides' texts together.

## The rules

**When the number goes up.** Only when one side must change to understand the other: a form changes so that today's reader would read it
otherwise, a message is added that the other side must act on, or a line is added where today's reader does not skip what it does not
know (the table below). Anything else keeps the number.

**To add a message.** A new line in The messages with the next free id, its lines in The lines when a program reads them, its form in
words below, a sample, and an entry in HISTORY.md, all in the change that first writes it. An id is never used again.

**To change a form.** The new form gets a line of its own, or its expression takes both, so that the old form goes on being read: messages in
the old form stand on open issues. A form once released is read for good, unless a line here says from which number it is not.

**To retire a message.** Nobody writes it any more: its `until` names the number it was retired at. Its line, its id and its sample stay.

**What a reader does with a line it does not know:**

| Where | An unknown line | So an addition there |
|---|---|---|
| `results.txt`, of any report; `report.txt` | ignored | keeps the number |
| `grade.txt` of a ticket | taken for a row's verdict | raises the number |
| `grade.txt` of a stage or a grade ask | the whole report is not read | raises the number |
| `sorted.txt` | the whole report is not read | raises the number |
| The head of an ask or of a ticket | ignored by the programs; the agents read all of it | keeps the number, when nothing must be done about it |
| The registry's body, a field or a line; a declaration, a field | ignored | keeps the number |

**Where the number stands.** At the end of the description of the labels on ViD's work, `(contract 2)`, on the registry as `devagent-form: 2`,
and in the asks of each ticket. No comment and no report carries it.

**When the numbers differ.** DevAgent knows its own number and the one before it. It reads ViD's on the labels and the registry, while an issue
of ViD's work is open:

| | DevAgent knows only 2 | knows 3 | knows 4 |
|---|---|---|---|
| **ViD writes 2**, or no number yet | works | works | stops: ViD is to be updated first |
| **3** | stops: update the plugin | works | works |
| **4** | stops: update the plugin | stops: update the plugin | works |

So a release that raises the number goes to DevAgent first, then to ViD. A team of people is never stopped by the number: when it changes, the team is
handed its page again.

## The messages

One line a message, its fields separated by tabs, the first line naming them.

| Field | Holds |
|---|---|
| `id` | `M-<n>`, never used again |
| `writer` | `vid`, `dev` (the dev side), `team` (a team of people alone) or `eng` (an engineer) |
| `reader` | the same words, or `people`; several joined by commas |
| `modes` | `both`, `auto` (GitHub auto) or `manual` (GitHub manual) |
| `place` | `issue` and `pull`, a body; `comment`, on either; `report`, a branch `vid-results/<id>`; `branch`, `label`, `commit`, `file`, `act`; two joined by `+` |
| `first line` | an extended regular expression for the first line; for a report its id, for a branch or a label its name (a label's without the prefix), for a commit its last line. `=M-<n>`: that line's. `-`: none |
| `found by` | how the check finds the writer in its side's files: by its `words`, or not, its first line being a `pattern`, or `none` |
| `words` | the fixed words that stand in the writer's files; `-` when not `words` |
| `team` | in GitHub manual, a team of people `must` send it, `may`, or `reads` it; `-`, it has no part in it |
| `since`, `until` | the number it came in with, and the one it was retired at, or `-` |

Four messages are general, M-54, M-62, M-66 and M-80: a first line is one of those only when it is no other. The numbers M-105 to M-109 are taken, by what
passes between other repositories or is GitHub's own state; the next free one is M-117.

```contract-messages
id	writer	reader	modes	place	first line	found by	words	team	since	until
M-1	vid	dev	both	issue+comment	^Ticket #[0-9]+, part [0-9]+ of [0-9]+, (writing [0-9a-f]{12}\.( This part is replaced: .*)?|is replaced: the current one is writing [0-9a-f]{12} in this issue's comments\. This one was writing [0-9a-f]{12}\.)$	words	, part 	reads	2	-
M-2	vid	dev	both	issue+comment	=M-1	words	Task ticket	reads	2	-
M-3	vid	dev	auto	issue	^ViD is writing this ticket; its body follows in a moment\.$	words	ViD is writing this ticket	-	2	-
M-4	vid	dev,team	both	issue	-	none	-	reads	2	-
M-5	vid	dev	auto	comment	^vid: amended .*(Earlier results for .* do not count|Earlier results stand)	words	vid: amended 	-	2	-
M-6	vid	team	manual	comment	^vid: amended\. Cause: 	words	vid: amended. Cause:	reads	2	-
M-7	vid	dev	both	comment	^vid: amended\. Its rows 	words	vid: amended. Its rows	reads	2	-
M-8	vid	dev	both	issue+comment	^vid: replaced\. This comment held a part of an earlier writing of this ticket	words	vid: replaced. This comment held	reads	2	-
M-9	vid	dev	both	comment	^vid: note\. At the spec export [0-9a-f]{40}, 	words	vid: note. At the spec export	reads	2	-
M-10	vid	dev	both	comment	^vid: withdrawn(\. (Cause: |Its rows |This ticket )| by plan change )	words	vid: withdrawn. 	reads	2	-
M-11	vid	dev	both	comment	^vid: reopened at the owner's word	words	vid: reopened at the owner	reads	2	-
M-12	vid	dev	both	comment	^vid: closed — the step's close passed at [0-9a-f]{12}	words	vid: closed — 	reads	2	-
M-13	vid	dev	auto	comment	^vid: accepted — the owner accepted this ticket outside ViD, at [0-9a-f]{12}\.	words	vid: accepted — 	-	2	-
M-14	vid	dev	auto	comment	^vid: ticket #[0-9]+ was closed outside ViD and is withdrawn	words	was closed outside ViD and is withdrawn	-	2	-
M-15	vid	team	both	comment	^vid: [A-Z]+-[0-9][A-Za-z0-9-]* (is not taken into|stays in) this ticket: 	words	this ticket: 	reads	2	-
M-16	vid	dev	manual	comment	^vid: fact [A-Za-z0-9-]+ — 	words	vid: fact 	reads	2	-
M-17	vid	dev	auto	comment	^vid: decision [0-9a-f]{40}$	words	vid: decision 	-	2	-
M-18	vid	team	manual	comment	=M-17	words	vid: decision 	reads	2	-
M-19	vid	team	manual	comment	^request [A-Z]+-[0-9][^ ]* — 	words	request 	reads	2	-
M-20	vid	dev	both	issue	^close: [A-Za-z0-9][A-Za-z0-9-]*$	words	close: 	reads	2	-
M-21	vid	dev	both	issue	=M-20	words	close: stage-	reads	2	-
M-22	vid	dev	both	issue	=M-20	words	close: %s	reads	2	-
M-23	vid	dev	auto	issue	^grade: stage-[0-9]+$	words	grade: stage-	-	2	-
M-24	vid	dev	auto	issue	^grade: ask-[0-9]+$	words	grade: ask-	-	2	-
M-25	vid	dev	both	issue	^okay: staging$	words	okay: staging	reads	2	-
M-26	vid	dev	both	issue	^okay: rehearsal$	words	okay: %s	reads	2	-
M-27	vid	dev	both	issue	^okay: production$	words	okay: production	reads	2	-
M-28	vid	dev	both	issue	^okay: down (staging|production)$	words	okay: down 	reads	2	-
M-29	vid	dev	both	comment	^vid: again (p[0-9]+c([0-9]+|x)|s1|d1|rh|d2|dn)$	words	vid: again 	reads	2	-
M-30	vid	dev	both	comment	^vid: refused (s1|d1|rh|d2|dn)-[0-9]+$	words	vid: refused 	reads	2	-
M-31	vid	dev	both	comment	^vid: failed at .	words	vid: failed at 	reads	2	-
M-32	vid	dev	both	comment	^vid: withdrawn\. 	words	vid: withdrawn. 	reads	2	-
M-33	vid	dev	both	comment	^Production(('s deploy of [0-9a-f]{12} has not reported)| failed at )	words	Production failed at 	reads	2	-
M-34	vid	team	manual	comment	^Read [a-z0-9]+-[0-9]+: 	words	Read 	reads	2	-
M-35	dev	vid	both	comment	^vid: claimed( [a-z0-9-]+)?$	words	vid: claimed	may	2	-
M-36	dev	vid	both	comment	^vid: started( [a-z0-9-]+)?$	words	vid: started	may	2	-
M-37	dev	vid	both	comment	^vid: reported (p[0-9]+c([0-9]+|x)|s1|d1|rh|d2|dn)-[0-9]+$	words	vid: reported 	must	2	-
M-38	dev	vid	both	comment	^vid: lost p[0-9]+c([0-9]+|x) [0-9]+$	words	vid: lost 	may	2	-
M-39	dev	vid	auto	comment	^vid: released( [a-z0-9-]+)?$	words	vid: released	-	2	-
M-40	dev	vid	auto	comment	^vid: stopped .	words	vid: stopped 	-	2	-
M-41	dev	vid	auto	comment	^vid: decide [0-9a-f]{40}$	words	vid: decide 	-	2	-
M-42	dev	vid	both	comment	^vid: recovered ([0-9a-f]{7,40}|none) — 	words	vid: recovered 	must	2	-
M-43	team	vid	manual	comment	^vid: decide [0-9a-f]{7,40}$	pattern	-	must	2	-
M-44	dev	vid	auto	comment	^vid: notes not saved [^ ]+ — 	words	vid: notes not saved 	-	2	-
M-45	dev	vid	auto	comment	^vid: notes saved [^ ]+$	words	vid: notes saved 	-	2	-
M-46	dev	vid	auto	comment	^vid: devagent [a-z0-9-]+ \| engineer: 	words	vid: devagent 	-	2	-
M-47	dev	vid	auto	comment	^vid: retired [a-z0-9-]+$	words	vid: retired 	-	2	-
M-48	vid	dev	auto	comment	^vid: quiet$	words	vid: quiet	-	2	-
M-49	vid	dev	auto	comment	^vid: move [a-z0-9-]+$	words	vid: move 	-	2	-
M-50	vid	dev	auto	issue	^vid: registry$	words	vid: registry	-	2	-
M-51	vid	dev	both	comment	^vid: tell [0-9]+ — (go|do|note)$	words	vid: tell 	reads	2	-
M-52	vid	dev	auto	issue	^ViD posts here what it has to say to 	words	ViD posts here what it has to say to	-	2	-
M-53	vid	dev	auto	comment	^RM: this DevAgent is retired, so its board is closed\.$	words	RM: this DevAgent is retired	-	2	-
M-54	vid	dev	both	comment	^RM: .*	words	RM: 	reads	2	-
M-55	vid	dev	both	comment	^RM: Question: criterion — 	pattern	-	reads	2	-
M-56	vid	dev	both	comment	^RM: this question waits on the owner \(Q[0-9]+\)	words	RM: this question waits on the owner	reads	2	-
M-57	vid	team	manual	act	-	none	-	-	2	-
M-58	dev	vid	auto	comment	^DM: awake — 	words	DM: awake — 	-	2	-
M-59	dev	vid	auto	comment	^DM: taken ".*"$	words	DM: taken 	-	2	-
M-60	dev	vid	auto	comment	^DM: done "vid: tell [0-9]+ — do"$	words	DM: done 	-	2	-
M-61	dev	vid	auto	comment	^DM: left: 	words	DM: left: 	-	2	-
M-62	dev	vid	both	comment	^Question: 	words	Question: 	may	2	-
M-63	dev	vid	both	comment	^Question: criterion — [A-Z]+-[0-9][^ ]*( \[[0-9]+\])? — 	words	Question: criterion — 	may	2	-
M-64	dev	vid	both	comment	^Question: architecture — 	words	Question: architecture	may	2	-
M-65	dev	vid	auto	comment	^Question: vid: tell [0-9]+ — 	words	Question: vid: tell 	-	2	-
M-66	dev	vid	auto	comment	^[A-Z][A-Z]: 	pattern	-	-	2	-
M-67	dev	vid	both	comment	^fact: .* \| touches: 	words	fact: 	may	2	-
M-68	dev	vid	auto	pull	^ticket: #[0-9]+$	words	ticket: #	-	2	-
M-69	team	vid	manual	pull	=M-68	pattern	-	must	2	-
M-70	dev	vid	both	pull	-	words	Decisions:	must	2	-
M-71	dev	vid	auto	act	-	none	-	-	2	-
M-72	dev	vid	both	report	^req-[0-9]+-p[0-9]+c([0-9]+|x)-[0-9]+$	words	req-	must	2	-
M-73	dev	vid	auto	report	^grade-[0-9]+-[0-9]+$	words	grade-	-	2	-
M-74	dev	vid	both	report	^deploy-[0-9]+-[0-9]+$	words	deploy-	must	2	-
M-75	dev	vid	auto	report	^stopped-([a-z0-9-]+-)?[0-9]+$	words	stopped	-	2	-
M-76	dev	vid	both	report	^red-[0-9]+-[0-9]+$	words	red-	may	2	-
M-77	dev	vid	auto	report	^pr-[0-9]+-[0-9a-f]{12}-[0-9]+$	words	pr-	-	2	-
M-78	dev	vid	auto	report	^grade-pr-[0-9]+-[0-9a-f]{12}-[0-9]+$	words	grade-pr-	-	2	-
M-79	dev	vid	auto	report	^sort-pr-[0-9]+-[0-9a-f]{12}-[0-9]+$	words	sort-pr-	-	2	-
M-80	team	vid	manual	report	^.+$	pattern	-	must	2	-
M-81	vid	dev	both	branch	^main$	pattern	-	reads	2	-
M-82	vid	dev,team	both	pull	^vid: this pull request brings the spec ViD exported, export [0-9a-f]{12}, 	words	vid: this pull request brings the spec	reads	2	-
M-83	vid	dev,team	both	issue	^vid: pull request #[0-9]+ brings the spec at export [0-9a-f]{12} 	words	brings the spec at export 	reads	2	-
M-84	vid	dev,team	both	comment	^vid: replaced by (pull request )?#[0-9]+	words	vid: replaced by 	reads	2	-
M-85	team	vid	both	file	-	none	-	may	2	-
M-86	vid	team	manual	branch	^vid-plan$	words	vid-plan	reads	2	-
M-87	vid	dev	both	label	^(ticket|run|grade|deploy|spec|registry|watch|board|dev-[a-z0-9-]+)$	pattern	-	-	2	-
M-88	dev	vid	both	label	^blocked$	words	blocked	may	2	-
M-89	vid	dev	both	act	-	none	-	-	2	-
M-90	team	vid	manual	act	-	none	-	must	2	-
M-91	dev	vid	auto	commit	^Role: (TM|TA|BU|FX|GR|SR|MR|DP|DM)$	words	Role: 	-	2	-
M-92	eng	dev	auto	comment	^EN: decision [^ ]+$	words	EN: decision 	-	2	-
M-93	dev	eng	auto	comment	^DM: not taken ".*"$	words	DM: not taken "	-	2	-
M-94	dev	vid	auto	comment	^DM: decision from [^ ]+, given in the conversation$	words	DM: decision from 	-	2	-
M-95	eng	vid	both	issue	^vid: watch finding$	words	vid: watch finding	-	2	-
M-96	eng	eng	both	issue+comment	^(vid: watch log [^ ]+ stage [0-9]+|checked: .+ (fine|doubt|raised #[0-9]+)( — .*)?)$	words	vid: watch log 	-	2	-
M-97	eng	eng	both	comment	^vid: probe .+ attempt [0-9]+$	words	vid: probe 	-	2	-
M-98	vid	eng	both	comment	^RM: (known |ruled |answered |landed |closed )	words	RM: known since 	-	2	-
M-99	vid	eng	both	issue	^vid: watch board$	words	vid: watch board	-	2	-
M-100	dev	dev,eng	auto	branch	^vid-dev/notes(-[a-z0-9-]+)?$	words	vid-dev/notes	-	2	-
M-101	dev	people	auto	branch	^vid-dev/view-[a-z0-9-]+$	words	vid-dev/view-	-	2	-
M-102	vid	vid	both	branch	^vid-state/records$	words	vid-state/records	-	2	-
M-103	vid	vid	both	branch	^vid-state/lock$	words	vid-state/lock	-	2	-
M-104	vid	people	both	branch	^vid-state/console$	words	vid-state/console	-	2	-
M-110	dev	vid	auto	comment	^DM: waits on its user — 	words	DM: waits on its user — 	-	2	-
M-111	dev	vid	auto	comment	^DM: goes on$	words	DM: goes on	-	2	-
M-112	vid	team	manual	comment	^No report that can be read has come since ViD asked again, 	words	No report that can be read has come since ViD asked again	reads	2	-
M-113	vid	team	manual	comment	^Read: production runs this okay's commit, [0-9a-f]{7,40}, by your recovery; 	words	Read: production runs this okay	reads	2	-
M-114	vid	team	manual	comment	^The newest recovery comment here names no commit ViD knows, 	words	The newest recovery comment here names no commit ViD knows	reads	2	-
M-115	dev	vid	both	comment	^DM: withdrawn "Question: .*"$	words	DM: withdrawn 	may	2	-
M-116	dev	vid	auto	commit	=M-91	words	dev notes — the name claimed	-	2	-
```

## The lines

What a message holds past its first line. `need` is `must`, `may`, or `any`: lines beyond those named are allowed. A file with no `any` line is closed: each of
its lines that is not blank must be one of those named. `modes` stands here too, since a team's report asks less than DevAgent's. A ticket's lines
are those of its parts joined. A message with no line here has its form in words alone.

```contract-lines
id	modes	file	need	line
M-72	auto	results.txt	must	^by: TM$
M-72	auto	results.txt	must	^commit: [0-9a-f]{40}$
M-72	auto	results.txt	may	^engines: .+$
M-72	auto	results.txt	may	^environments: [0-9]+$
M-72	auto	results.txt	may	^covers: [A-Z]+-[0-9][A-Za-z0-9-]* [0-9]+$
M-72	auto	results.txt	may	^plant: .+ — .+$
M-72	auto	results.txt	may	^none left$
M-72	auto	results.txt	may	^again: [^ ]+ .+ — [0-9]+ failed beside other (environments|tests), ([0-9]+|no whole result) by itself$
M-72	auto	results.txt	may	^speed: (side by side|several environments) \| (on|off|due|stuck) \| .+$
M-72	auto	results.txt	may	^took: [0-9]+ of [0-9]+$
M-76	auto	results.txt	must	^by: TM$
M-76	auto	results.txt	must	^commit: [0-9a-f]{40}$
M-76	auto	results.txt	may	^engines: .+$
M-76	auto	results.txt	may	^environments: [0-9]+$
M-76	auto	results.txt	may	^covers: [A-Z]+-[0-9][A-Za-z0-9-]* [0-9]+$
M-76	auto	results.txt	may	^plant: .+ — .+$
M-76	auto	results.txt	must	^rows: [A-Z]+-[0-9][A-Za-z0-9-]*( [A-Z]+-[0-9][A-Za-z0-9-]*)*$
M-77	auto	results.txt	must	^by: TM$
M-77	auto	results.txt	must	^commit: [0-9a-f]{40}$
M-77	auto	results.txt	may	^engines: .+$
M-77	auto	results.txt	may	^environments: [0-9]+$
M-77	auto	results.txt	may	^covers: [A-Z]+-[0-9][A-Za-z0-9-]* [0-9]+$
M-77	auto	results.txt	may	^plant: .+ — .+$
M-77	auto	results.txt	may	^retested: [A-Z]+-[0-9][A-Za-z0-9-]*( [A-Z]+-[0-9][A-Za-z0-9-]*)*( \| why: (weak|wrong|changed))?$
M-77	auto	results.txt	may	^stand-in: .+ — .* — .+$
M-77	auto	results.txt	may	^again: [^ ]+ .+ — [0-9]+ failed beside other (environments|tests), ([0-9]+|no whole result) by itself$
M-77	auto	results.txt	may	^kept: pr-[0-9]+-[0-9a-f]{12}-[0-9]+ — [0-9]+ cases of [0-9]+ test files that did not change; run here: .+$
M-77	auto	results.txt	may	^speed: (side by side|several environments) \| (on|off|due|stuck) \| .+$
M-77	auto	results.txt	may	^took: [0-9]+ of [0-9]+$
M-75	auto	results.txt	must	^by: DM$
M-75	auto	results.txt	must	^stopped: .+$
M-75	auto	results.txt	must	^at: [0-9TZ:-]+$
M-73	auto	grade.txt	must	^by: GR$
M-73	auto	grade.txt	must	^commit: [0-9a-f]{40}$
M-73	auto	grade.txt	may	^[A-Z]+-[0-9]+ (pass|partial|facade|absent) — .+$
M-73	auto	grade.txt	may	^finding: (bug|rule)( (high|medium|low))? — .+$
M-78	auto	grade.txt	must	^by: GR$
M-78	auto	grade.txt	must	^commit: [0-9a-f]{40}$
M-78	auto	grade.txt	may	^[A-Z]+-[0-9][A-Za-z0-9-]* (kept|breached product|breached test|unclear) — .+$
M-78	auto	grade.txt	may	^finding: (bug|rule)( (high|medium|low))? — .+$
M-79	auto	sorted.txt	must	^by: SR$
M-79	auto	sorted.txt	must	^commit: [0-9a-f]{40}$
M-79	auto	sorted.txt	may	^[^ ]+ (test it|note it|drop it|prove it real) — .+$
M-74	auto	report.txt	must	^by: DP$
M-74	auto	report.txt	must	^commit: [0-9a-f]{40}$
M-74	auto	report.txt	must	^(decision: .+|decisions: none)$
M-74	auto	report.txt	must	^outcome: (passed|down|no backup yet|failed .+)$
M-74	auto	report.txt	may	^(product change: (yes|no)|change: tooling)$
M-74	auto	report.txt	any	-
M-72	manual	results.txt	must	^by: .+$
M-72	manual	results.txt	must	^commit: [0-9a-f]{7,40}
M-72	manual	results.txt	any	-
M-76	manual	results.txt	must	^by: .+$
M-76	manual	results.txt	must	^commit: [0-9a-f]{7,40}
M-76	manual	results.txt	any	-
M-74	manual	report.txt	must	^by: .+$
M-74	manual	report.txt	must	^commit: [0-9a-f]{7,40}
M-74	manual	report.txt	must	^(decision: *[^ ].*|decisions: *none *)$
M-74	manual	report.txt	must	^outcome: *(passed|down|no backup yet|failed .+)$
M-74	manual	report.txt	any	-
M-80	manual	results.txt	must	^by: .+$
M-80	manual	results.txt	must	^commit: [0-9a-f]{7,40}$
M-80	manual	results.txt	any	-
M-1	both	body	must	^# (Skeleton|Step|Follow-up|Fix|Reached-rows|Task) ticket .+$
M-1	both	body	must	^## Header$
M-1	both	body	must	^- number: .+$
M-1	both	body	must	^- kind: (skeleton|step|follow-up|fix|reached|task)$
M-1	both	body	must	^- step: .+$
M-1	both	body	must	^- export: .+$
M-1	both	body	any	-
M-20	both	body	must	^commit: [0-9a-f]{40}$
M-20	both	body	must	^engines: .+$
M-20	both	body	must	^- chunk p[0-9]+c([0-9]+|x), .+: .+$
M-20	both	body	any	-
M-21	both	body	must	^commit: [0-9a-f]{40}$
M-21	both	body	must	^engines: .+$
M-21	both	body	must	^- chunk p[0-9]+c([0-9]+|x), .+: .+$
M-21	both	body	any	-
M-22	both	body	must	^commit: [0-9a-f]{40}$
M-22	both	body	must	^engines: .+$
M-22	both	body	must	^- chunk p[0-9]+c([0-9]+|x), .+: .+$
M-22	both	body	any	-
M-23	both	body	must	^commit: [0-9a-f]{40}$
M-23	both	body	must	^requirements: .+$
M-23	both	body	any	-
M-24	both	body	must	^commit: [0-9a-f]{40}$
M-24	both	body	must	^requirements: .+$
M-24	both	body	any	-
M-25	both	body	must	^commit: [0-9a-f]{40}$
M-25	both	body	must	^seed: (synthetic|production)$
M-25	both	body	must	^outside-service rows: .+$
M-25	both	body	any	-
M-26	both	body	must	^commit: [0-9a-f]{40}$
M-26	both	body	any	-
M-27	both	body	must	^commit: [0-9a-f]{40}$
M-27	both	body	any	-
M-28	both	body	must	^commit: [0-9a-f]{40}$
M-28	both	body	must	^address: .+$
M-28	both	body	any	-
M-50	auto	body	must	^vid: registry$
M-50	auto	body	must	^labels-prefix:.*$
M-50	auto	body	must	^devagent-form: [0-9]+$
M-50	auto	body	may	^bare-marks: .+ before #[0-9]+$
M-50	auto	body	may	^devagent: [^|]+ \| token: [a-z0-9-]+ \| engineer: .+$
M-17	both	comment	must	^ticket: (accepted|not yet).*$
M-17	both	comment	any	-
M-18	both	comment	must	^ticket: (accepted|not yet).*$
M-18	both	comment	any	-
M-51	both	comment	must	^by: RM$
M-51	both	comment	any	-
M-92	auto	comment	must	^.+ \| why: .+$
M-92	auto	comment	must	^by: .+$
M-92	auto	comment	any	-
M-94	auto	comment	must	^.+ \| why: .+$
M-94	auto	comment	must	^by: .+$
M-94	auto	comment	any	-
```

## What the building side sends

The agreement between ViD and the team that works its tickets. ViD runs nothing: all it knows of a ticket's work is
what the team sends in this form. A ticket says what to run; this document says how the answer comes back.

Roles are the team's, named as the ticket names them: DM (manager), TA (test author), TM (test manager), AN (test
analyst), BU (builder), FX (fixer), GR (grader), SR (second reviewer), MR (merger), DP (deployer). Every report names the role that made it.

A project in **GitHub manual** has rules of its own for a ticket's results, its review and its closes: the section "GitHub manual"
below. Where it says otherwise than the rest of this document, it stands there.

## Words

| Word | Meaning |
|---|---|
| Row | One checkable promise, with an id (`ROW-12`, or another prefix) and a fail-if |
| Journey, transition | A journey row is made of transitions, each with its own id (`ROW-12-T1`, `ROW-12-T2`, …) and fail-if |
| Ticket | ViD's request to build some rows, published as an issue |
| Head | The newest commit of the ticket's pull request |
| Ask | One thing ViD asks for: T1 to T5 in a ticket; C1, C3, CS, CP, CR (a run), S1 or a grade ask, on an issue of its own; D1, RH, D2 (a deploy), on an okay's issue |
| Attempt | A report sent again for the same ask, numbered from 1 |
| Engine | One place a test case runs, a browser for instance. The first one declared is the primary |
| Fault | A deliberate break of a row: make this row's fail-if true, and nothing else |
| Protection row | A row the ticket marks `protection`: it names something that must never happen. A row not so marked is not one, however it is worded, and carries no `vid-forbidden-effect:` line |
| Control | A row, or another case of the faulted row, whose test must keep passing while a fault is planted |

## The transport

Each report is one folder, `<id>/`, pushed to the code repository as the branch `vid-results/<id>`. ViD reads that folder
alone: a branch that holds anything beside it is not read, and ViD says so. A branch without a folder of its own name is left out, and said:
put the report's files in a folder named `<id>` on it and push it again. `<id>` names the ask the report answers; `<k>` is the attempt, from 1.

| Report | Id | Made by |
|---|---|---|
| T2, the red run | `red-<ticket>-<k>` | TM |
| Head report: T3, and T4's faults | `pr-<pull request>-<head12>-<k>` | TM |
| Head grade: T5 | `grade-pr-<pull request>-<head12>-<k>` | GR |
| The sort: T5 | `sort-pr-<pull request>-<head12>-<k>` | SR |
| C1, the step close: one chunk | `req-<ask issue>-<chunk>-<k>` | TM |
| C3, the stage's full run: one chunk, its rest chunk `p1cx` too | `req-<ask issue>-<chunk>-<k>` | TM |
| CS, the staging run: one chunk | `req-<ask issue>-<chunk>-<k>` | TM |
| CP, CR: one chunk | `req-<ask issue>-<chunk>-<k>` | TM |
| S1, the stage grade, and a grade ask | `grade-<ask issue>-<k>`, then the comment `vid: reported s1-<k>` | GR |
| D1, RH, D2 | `deploy-<okay issue>-<k>`, then the comment `vid: reported d1-<k>` for D1 | DP |
| The dev side stopped | `stopped-<k>`, answering no ask | DM |
| GitHub manual alone: the team's own results | any id but those beginning `red-`, `req-`, `grade-`, `sort-`, `deploy-` or `stopped-`; `step-<ticket>-<commit12>-<k>` for one | anyone |

`<ticket>`, `<pull request>`, `<ask issue>` and `<okay issue>` are GitHub numbers; `<head12>` is the first 12
characters of the head's commit id, `<commit12>` the same of a commit of the code repository's main; `<chunk>` is a close chunk's name, `p<phase>c<n>`. Of a head report, a close chunk's report and an attempt of a team's own results, each row is read, in each engine, from the
newest attempt at that commit that holds a case of it, a journey by its transitions, a rule row's `covers:` and a `retested:` line's rows with it.
So a second attempt may hold only the rows that lacked: a row it leaves out reads as the attempt before it says, passed or failed. A row in no attempt has no case.
An attempt at another commit, but for the cases a head report's `kept:` line names, one that cannot be read, or one made before the row was amended gives no row its result, and while the newest attempt is
itself one that cannot be read, nothing is read until the next. Each attempt still holds a whole cases file for every engine asked, empty where nothing ran
again. A close chunk's row that could not run in its newest attempt and passed in an earlier one at the same commit reads passed. Of T2, each report lists
the rows it covers, and for each row the newest T2 report that lists it counts. Of a grade, a sort, a deploy and the rest chunk `p1cx`, which holds no row, the newest attempt alone counts. A new attempt may carry the
earlier attempt's unchanged files. In GitHub auto no other id is read: a report under a name that is not in this table answers no ask.

## Test reports (T2, the head report, C1, C3, CS, CR, CP)

The folder holds `results.txt` and one `cases-<engine>.xml` for each engine named. `results.txt`, one item a line:

```
by: TM
commit: <the full commit id the tests ran on>
engines: <engine> [<engine> …]
environments: <n>
covers: <rule row id> <number of places>
retested: <row id> [<row id> …] [| why: weak|wrong|changed]
stand-in: <what> — <test value> — <production value>
rows: <row id> [<row id> …]
```

- `by:` is the first line. `commit:` is the commit the tests ran on, in a clean checkout of it, but for the cases a `kept:` line names.
- `engines:`, the declaration, primary first, and `environments:`, how many test environments the team runs: every
  head report of the skeleton ticket has both. Later reports need them only for a change.
- `covers:`, one line per rule row run: the number of places its test covered. Zero means the row fails.
- `retested:`, in a head report, when any: a row whose test or helper changed after T2 so that it now checks something
  different. Such a row joins this head's T3 and needs its fault proven; a journey retested by its id, for each of its transitions:
  one fault that fails them all, or more than one. A retested deploy-owed row takes no T3 and no
  fault: it is owed again until TM proves it again on the deployed product. `| why:` says what was wrong with the old test, a line for
  each word: `weak`, it passed under its fault or missed part of its row; `wrong`, it failed a right product; `changed`, anything
  else. ViD counts the words at the stage's end and decides nothing by them; a line without it is read as before, its rows `unsaid`.
- `stand-in:`, in a head report, one line per test difference first used at this head.
- `rows:`, in a T2 report: the rows it covers.
- `again:`, in a head report or a chunk's, DevAgent's alone: `again: <engine> <test file> — <k> failed beside other environments, <m> by itself`. The run spread over several
  test environments, `<k>` of that file's cases failed, and the file ran once more by itself; `beside other tests`, when it ran beside other test files in one environment. Its second results stand here when every case passed; else its first do, whole, and
  so when there are no second ones to go by, `no whole result by itself` in place of `<m> by itself`. The folder
  then holds `first-<engine>.xml` too, the first results, which decide nothing. ViD repeats the line at the end of its decision, and no verdict changes by it.
- `kept:`, in a head report, DevAgent's alone: `kept: <earlier report id> — <n> cases of <m> test files that did not change; run here: <test file>, …`. Between that report's commit and this one test
  files alone changed. The files named ran at this commit; the other cases, with their `covers:` lines, are that report's, all of them passed. The report is whole. ViD repeats
  the line at the end of its decision, and no verdict changes by it. A close's and a stage's runs never keep a result.
- `speed:`, in a head report or a chunk's, DevAgent's alone, at most one a feature: `speed: side by side | <state> | <why>` and `speed: several environments | <state> | <why>`, whether DevAgent runs test files
  side by side, and in more than one test environment at once. The state is `on`; `off`, for a true reason; `due`, a setup pass is to look at it; or `stuck`, whose why begins `<n> tries, last <day> — `. As
  `speed: side by side | on | 5 at once`, or `speed: several environments | off | cap`. It says how the run was done and is no evidence: no result, verdict or count comes from it.
- `took:`, in the same reports, DevAgent's alone: `took: <seconds on the clock> of <seconds of tests>`, as `took: 1620 of 5880`. No evidence either. A reader needs neither line.

A T2 report and a head report may also hold `cases.txt`, the test author's end for each numbered failure and case of the ticket's rows, a line each:
`<row> [<n>] | tried: <case id>`, `same: [<m>] — <why>`, `later: <step or row>` or `question: <its first words>`, and `<row> (<n>) | fails: <case id>`.
People and graders read it; no decision rests on it, and a report without one is whole.

`cases-<engine>.xml` is an XML test report, the layout most test runners write: one `testsuite` of `testcase`
elements, each with a `name`, and a `time` in seconds where the runner gives one. A `testcase` may give `file` or
`classname`, its test file: ViD adds up a file's times by it. A `testsuites` wrapper is allowed. A failure's
`message` begins with the assertion's own line, what was promised and what was seen; the traceback goes in the element's text.
A runner's own class name before that line, one word ending `Error:`, `Exception:`, `Failed:` or `Failure:`, is allowed and read past.

### What a case result means

| In the file | The case |
|---|---|
| A `testcase` with no `failure`, `error` or `skipped` child | passed; `system-out`, `system-err` and `properties` may appear and mean nothing |
| `<failure>` | failed on its assertion |
| `<failure>` whose message begins `setup:` | errored: the runner's message must begin with that word |
| `<error>` | errored |
| `<skipped>` | was skipped |

A case that needs something the test environment does not have errors with a message beginning `setup:`, and so does one that
stops at a missing door, a set-up or an earlier step before its row's own promise. With the product running, an outcome a
fail-if of the row names (a rejection, a status, an absence) is the row's promise, never a door on the way: it is asserted, and
fails on its assertion, never `setup:`; a check that a prerequisite is there is set-up, never the row's evidence; the run
without the product (the skeleton's, before any product code exists) is apart: there a case that reaches for the product still
errors `setup:`. Such a `setup:` case is not a
failure of its row's promise, and it never counts as a red. A case that runs past the team's case limit is stopped and
reported failed by its name, and the run goes on.

### Matching a case to a row

A case's name matches a row id when it contains the id, with `-`, `_` and `.` counted as the same character, and with
neither a letter nor a digit directly before or after it.

- `ROW-12` matches `test_ROW_12_adds_item` and `ROW-12 adds an item`.
- `ROW-12` does not match `ROW-120`.
- `ROW-12-T1` matches `test_ROW_12_T1_opens_cart`.
- A journey's id also matches its transitions' cases. A journey listed by its id means all its transitions.
- A part of a row the ticket is asked to show (*Also shown here*, or a `request <row> [3] — to be shown by this ticket` line) is shown by a case
  whose name holds the row's id and the part's: `case 3` or `failure 2` anywhere in it, or `[3]` or `(2)` right after the id, as the row's own line
  writes it: `ROW-12 [3] adds an item twice`. Brackets elsewhere in the name are a test runner's own, and show nothing.

**A row's result, when several cases match it.** The row passes when every matching case passed. It fails when any
case failed, errored or was skipped. When none matches, in an engine the ticket asks, and no case of it failed in another, it has not failed: it is
missing, `evidence missing — no case of it in the results at this commit`, and nothing is counted against it (a close's chunk, below, asks for it once more). Where every case that did not pass, in every engine and transition, errored with a message beginning
`setup:`, the row has not failed: its test could not run, and it reads `evidence missing — its test could not run`, never a product failure, and waits for its fault as a failing row does.

**Every engine is read.** A head report's every `cases-<engine>.xml` is read, not only the engines the ticket asks. In an engine
the ticket did not ask, a case that failed, or errored but for `setup:`, fails its row; a `setup:` error, a skipped case or no case
there stops nothing, and the reader's evidence counts them in one line an engine, `engine <e>: <n> could not run`, `<n>` the rows
and transitions so read. A row that failed in one engine and passed in every case of another reads `split <row> <engines it passed in>
<engines it failed in>`, tab-separated. Once the handed record holds an `engine-split` line, every engine the skeleton declared is
asked of every ticket, those already open too: a head report then needs a cases file for each. The evidence also counts, for
each engine, the `setup:` errors of the pull request's head reports, each head's newest attempt, as `setup errors <e>: <n> cases over <k> runs`.

### The red rule (T2)

TA commits the tests alone, before any product code; that is the tests-first commit, and TM names it as the `commit:`
of its T2 report. A row's red is at least one case matching the row that failed on its assertion, with no matching case
errored. An error, a failure whose message begins `setup:`, a skipped case, a passing case and a row with no case are
none of them a red. A row with no red needs its fault proven at the head instead, deploy-owed rows apart. In GitHub auto a
ticket lists under Faulted rows every row but its deploy-owed, seam and service rows, a row that could not run on the deployed
test site and a journey's other transitions (a journey is listed by its lowest transition), and each needs its fault at the
head, red or not.

### Faults (T4)

The head report adds `faults/<row id>/cases-<engine>.xml`, in the primary engine: the faulted run of that row's test
and of its control's, with `control.txt` naming the control. A fault TM could not plant has
`faults/<row id>/inconclusive.txt` instead, with one line saying why. `faults/<row id>-<words>/` is another break of the same row, in
the same form, as many as wanted, in any report that holds breaks. Every break of a row counts: one its test misses makes the row fail,
whichever folder holds it, and one that is inconclusive takes nothing from a proven one. The row is the longest id, of the ticket's or of
the test inventory's, that is the folder's name or that its name begins with before a dash. A fault folder is read wherever it is: one for
a row of the inventory the ticket does not list is read as a regression row, its fault beside it, so a break its test misses makes it
fail. A folder that names no such row (`faults/harness/`, say) adds no row, is asked for no cases file, holds no decision, and is only
said, as `fault folder for no row`.

In GitHub auto, a Faulted rows line that says `a break for each of its cases [1] [3]` asks a break of each case it names, all in one report, each in
`faults/<row id>-case-<n>/`. It is read against that case's own tests alone (a name that holds the row's id and `case_<n>` or `[<n>]`), and
the row's fault is proven only when each is. One that is missing leaves the row `evidence missing — no break of its case [<n>]`, whatever the
others prove, and one that could not be planted leaves the fault inconclusive. A case that is a control needs no `vid-forbidden-effect` line.
A case that did not pass at the head has no break that counts. A break left inconclusive is excused only by a red of that very case, for one of the ticket's own rows and for an
earlier row whose case the ticket lists under *Also shown here*; an inconclusive break of an earlier row that is retested is read as that of any retested row. A retested row of an earlier ticket owes a break
for each case its own ticket's line names, as a later note restates it, or, where this ticket's own line names cases of it, for those. A reached ticket carries these lines under *Rows a ruling reached*. A case that another ticket shows owes no break here: the ticket that lists it under
*Also shown here* asks it, on a Faulted rows line of its own. A note that changes such lines says them whole, under *Faulted rows, as they now stand*, and they replace the ticket's. In GitHub manual no break is owed, and one that is sent is read.

A fault is proven when, under the fault, the faulted row's test fails on its assertion, the control's test passes, and
both passed at this head's T3. A control may name the faulted row or its journey: then the row's cases fail on their assertion, none errors, and at least one other case of the row passes under the fault, or the fault is inconclusive, `no case of its own passed under the fault`. The skeleton's fault has no control. A protection row's failure carries the line
`vid-forbidden-effect: <row id>`, on a line of its own, white space around it ignored; it marks evidence of the forbidden effect itself, never a mismatched error word. A faulted row's test that still passes cannot see its row, and the row fails. A fault
that cannot be planted, a test that errors or is skipped, a control that fails and a missing forbidden-effect line
leave the fault inconclusive, which is no verdict: a row with a red, or a proven fault, is accepted without it. A row with neither reads `evidence missing — fault inconclusive, <report>`, counted by its report as a test that could not run is, and is held only at the count's limit; a later head that proves the row releases that hold and its count. A proven fault stands until a later fault on that row reads proven or not proven, or the row is retested: an inconclusive fault, a failing head and a head where the row needs no fault take nothing away. A journey's fault proves the transitions it failed, and says nothing of the others.

## GitHub manual: the team's own results

A ticket of a team of people is decided at a commit of the code repository's main, from the team's own results there and ViD's own
review of the ticket, once. Nothing here is asked in GitHub auto.

**A result report** is any branch `vid-results/<id>` whose id does not begin `red-`, `req-`, `grade-`, `sort-`, `deploy-` or `stopped-`. Its
folder holds `results.txt`, whose first line is `by: ` and whoever made it, with a `commit:` line naming a commit the code repository holds;
and at least one whole results file with a test case, any `.xml` at the folder's top, of any name. Nothing else keeps it from being read.
Every other line of `results.txt` is read when given: `covers:`, `retested:`, `stand-in:`, and on the skeleton ticket's results `engines:` and
`environments:`.

**It counts at a commit** when its `commit:` is that one, or one that holds the very same files; whose ticket or pull request it was made
for does not matter. An id that ends with the first 7 or more characters of its own commit and a number is an attempt: each row
is read from the newest attempt that holds a case of it, in each engine whose file is named `cases-<engine>.xml`; any other id is a report of its own, and adds to the others. A test that passed at other files alone reads `passed at <commit12>, not at this
commit`. A test an amendment of the ticket adds or restates is read only from reports made after it, each report by itself.

**A row** (or a journey's transition) is read from all the reports at the commit as one: it passes when at least one file has a case of
it, every case of it in that file passed, and no file has a failed or errored case of it. A skipped case, or one that errored with
`setup:`, in another file stops nothing. A file that is not whole can fail a row and never pass one. A test's name also holds a row's id written without its first dash (`ROW012`), and a failure so named fails the row. No engine is asked by name, and a
regression row is read the same way. A rule row's `covers:` line of 0 fails it; with no line nothing is missing.

**Read when the team gives it, never asked:** a red run, `red-<ticket or a sub-issue of it>-<k>`; a deliberate break, the report's
`faults/<row id>/` folder, or `faults/<row id>-<words>/` for another break of that row, each read as a fault is, by
itself, in each report that holds it (a test that still passes under one of them fails its row as a weak test); where the ticket's line names
cases, the row's break reads proven only when each has its own.

**The review, the stage's grade and any other grade** are ViD's own: no `grade-` or `sort-` report is asked of the team or read. A
`request <row> — …` line of a decision asks one added test, and holds that decision alone.

**A close's run, a stage's, a staging, a rehearsal and a production run:** `req-` reports, their ids and the commit asked as below, `by:`
anyone, with any results files; a row passed in a chunk's files passes for each engine of its chunk. A file named `cases-<engine>.xml` is read as
that engine's names for the run's `not run` reading. **Deploys:** `deploy-` reports as below, `by:` anyone.

## The step close (C1)

When every ticket of a step has merged, ViD asks for the close run on an issue of its own, labelled `run`, naming the commit (the
step's last merge), the engines (every one declared) and the chunks. Phase 1, `p1c1`, `p1c2`, …, runs the primary engine alone;
phase 2, `p2c1`, …, every other engine together, the same rows chunk by chunk. A journey is named by its own id, all its
transitions in one chunk. Each chunk's report is `req-<ask issue>-<chunk>-<k>`, `by: TM`, its `commit:` the asked one, one
`cases-<engine>.xml` for each engine of its chunk; a report without them is not read, and its chunk reads absent.
Chunks may run at once, each on its own test environment. Their reports and comments come in any order.

A chunk whose run TM lost, with no report, is said on the issue once, as the comment `vid: lost <chunk> <k>`, `by: DM` on its second line, `<k>` the
number of `vid: again <chunk>` comments on the issue then. ViD reads it at once, with no wait for the issue to go quiet: the first loss is asked again,
`vid: again <chunk>`, and a loss said after that again is asked no more: the chunk waits on a person's answer. A loss whose `<k>` is older than the issue's count of agains, or that is older
than the chunk's newest report, changes nothing.

ViD reads each chunk's newest report, and for a row it holds no case of, the one before that does. In each engine of its chunk a row reads:

| Reading | When |
|---|---|
| passed | every matching case passed |
| failed | a case failed, errored but for `setup:`, or was skipped; or, in phase 1, no case matches the row, or one of a journey's transitions, in any report of the chunk at the commit, and it is not the first |
| could not run | every case that did not pass errored with `setup:`; it reads passed when an earlier attempt of the chunk, at the same commit, passed |
| not run | a case that the row's newest accepted head report named, in that engine, is not in the close; that head report is the newest whose head is an ancestor of the close's commit. Or, in phase 1, no case matches the row, or one of a journey's transitions, in the chunk's first report |

In phase 2 a row with no case at all stops nothing: it is counted in the tab-separated line `engine <e> <n> could not run`. A chunk reads green when
every row passed, red when one failed, incomplete when one could not run or was not run, and absent with no report, or with its
newest not read. A failed row makes it red beside rows that only have no case. A chunk short of cases alone is asked again once, `vid: again <chunk>`, its `why:` line naming
the rows; the next report may hold those alone. A row failing in one engine and passing in another reads a `split` line.

## The stage's full run (C3)

At a stage's candidate ViD asks C3 as it asks a step close, on an issue labelled `run`, its body beginning `close: stage-<N>`:
every row of the stages so far that a merged ticket holds, every declared engine, phase 1 then phase 2, chunk by chunk, each
chunk reported as `req-<ask issue>-<chunk>-<k>` with `vid: reported <chunk>-<k>`. One more chunk, `p1cx`, asks every other
test case of the suite, in the primary engine, but the cases of the deploy-owed rows its line names (CS runs those): the
cases outside the rows, never the whole suite. When no case is left outside the rows, its report's cases file holds no test
case, its outer tag closed, and its results.txt the line `none left`; a report with no test case and no such line is not
read as green. Its report is read as any chunk's; its cases credit no row, and each whose name holds no id of the inventory is listed. A red C3 gives fix tickets as a red step close does; a green one closes the stage's steps.

## The staging deploy (D1)

Once a candidate's C3 has passed, ViD gives the okay on an issue labelled `deploy`, its body beginning `okay: staging`,
`commit:` the candidate's, `seed: synthetic` (or `seed: production`, once production exists and the product's sponsor asks for
production's data on staging: load a copy of production's newest backup into staging before the migration, in place of the
made-up data, and keep every outside service on staging limited), and `outside-service rows:` the outside-service rows the
staging run will ask, or `none`. Further down the body quotes the hosting, a paragraph `The hosting:` of `> <key>: <value>`
lines, and names the duties, a paragraph `Duties:` of `- <duty>: <what is asked>` lines: `log-in`, `environments`,
`outside-services`, `sending-domain`, `deploy-notes` and `captures`. ViD deploys nothing: DP deploys that commit to staging, within the downtime
tolerance the skeleton ticket's hosting states, comments `vid: started` when it starts, and asks a step only the product's sponsor can take as a question on that issue, labelled blocked. Staging holds one candidate at a time: an okay comes only
once every earlier deploy that passed has had its staging run read. A newer okay withdraws an earlier one that has not passed.
The folder `deploy-<okay issue>-<k>/` holds:

- `report.txt`: `by: DP`, `commit:` the okay's, `outcome: passed` or `outcome: failed <step>`, and for a failed step
  `product change: yes` or `product change: no`, or, in its place, `change: tooling` when its fix is a commit that changes only the
  release's own scripts in the code repository (a deploy script, a check script, the release's set-up) and nothing the product does;
- `deploy.xml`, one case per deploy step;
- for a passed deploy, `staging.txt`: `staging: <address>`; one `signin: <role> <address>` line for each role DP can sign in
  as; and one `differs: <what> — <on staging> — <on production>` line for each way staging differs from production beyond
  the head reports' `stand-in:` lines, or the one line `differs: none`; `seed: synthetic` or `seed: production`, as the okay's;
  for each outside-service row the okay names, one `seam: <row> real` when its outside service is the real one on this staging,
  or `seam: <row> stand-in — <why>` (for a member seam, `real` means a deployed copy of that member that serves that version,
  or for a seam that sends one that reads it, such as the member's own staging, and the one real action is one of that version's
  examples, its answer as written, free parts aside; its address and access are the product's sponsor's to give, asked as a
  `Question:` on the ticket); and `stays: up` when staging stays up between deploys;
- for a passed deploy, `duties.txt`: for each duty the okay names, one line `<duty>: done — <what and where>`,
  `<duty>: not needed — <why>` or `<duty>: not done — <why>`.

Then `vid: reported d1-<k>` on the issue. A report is not read when its role is not DP, its commit is not the okay's or is not
in the code repository, a passed deploy has no `staging.txt`, no `staging:` line, no `differs:` line, no `seed:` line or one other than
the okay's, or no `seam:` line for a row the okay names, has no `duties.txt`, or leaves a duty the okay names without a line or
`not done`, or a failed one has neither a `product change:` line nor `change: tooling`; ViD's comment says why, naming the duty and your words, and DP sends
it again as attempt k+1. A second such report on the same okay waits on ViD; for a duty not done, the product's sponsor may rule
it a known limit of the project, and from then on that duty's `not done` is read. A `not needed` duty is read, its words passed
on. An outside-service row is paid only when the passed deploy marks it `real`; any other the staging run passes waits on ViD,
which may ask the deploy and the staging run again at the same commit once the real service is on. A failed step that needs no product change is DP's to fix: ViD's comment `vid: failed at <step>:
deploy again and report as attempt <k+1>` asks it again at the same commit, and a second failure at the same step waits
on ViD. A fix that needs a commit to the code repository is a product change: ViD closes the okay, and the change
comes back as a row in a ticket. With `change: tooling` ViD closes the okay too, and gives the fix as a task ticket; a new okay
follows at a commit that holds it. With no report for a long while ViD comments `vid: again d1` once.

## The staging run (CS)

Once D1 has passed, ViD asks CS as it asks C3, on an issue labelled `run`, its body beginning `close: staging-<N>`, then
`commit:` the candidate's, `against:` staging's address, the `signin:` lines of the passed deploy, and `engines:`. Its rows:
the golden path (the skeleton step's rows, but production- and rehearsal-owed ones), and every seam and staging-owed row of
the stages so far, each of a ticket merged at or before the candidate. TM runs them against that address, signed in through
those lines, not in a clean checkout of its own, chunk by chunk, each chunk reported as `req-<ask issue>-<chunk>-<k>` with
`vid: reported <chunk>-<k>`, and read as a C3 chunk is. A rule row needs its `covers:` line: zero fails the row, and a chunk
with a rule row and no `covers:` line for it is asked again. A seam or staging-owed row that passes in every engine is paid;
one that fails, and any red row, gives a fix ticket as C3's do. Keep the staging up until the CS issue closes: ViD's walk of the staging, W1, comes after
this run, and the issue closes only when the walk is done, or withdrawn by a newer candidate.


## The rehearsal (RH) and its run (CR)

After a stage's close, ViD gives the rehearsal okay, an issue labelled `deploy`, its body beginning `okay: rehearsal` and
`commit:`. DP restores the newest production backup somewhere that is not production, sealed: no connection from it to anything
outside it, reachable only from where TM runs; migrates it, boots it, and reports `deploy-<okay issue>-<k>/`. Before the migration DP notes every row of each table the product
only ever adds to; after it, it checks each of those rows is still there, word for word:
- `report.txt`: `by: DP`, `commit:`, `outcome: passed`, `outcome: failed <step>` (with `product change: yes` or `no`, or `change: tooling`), or
  `outcome: no backup yet` (a first deploy, before any production exists); for a passed one, `sealed: yes`, `copy: <address>`,
  one `signin: <role> <address>` line a role, and one `kept: <table> — <n> rows` line a table, or the one line
  `kept: none — <why>`; a lost or changed row is `outcome: failed kept`;
- `deploy.xml`, the steps restore, migrate, kept and boot, kept after migrate and before boot;
- `change.txt`, for every outcome: `migrates: yes` or `no`; one `drops: <data>` and one `rewrites: <data>` line for each piece of
  data the migration drops or rewrites; one `services: <outside service>` line for each that changes; or `drops: none` and
  `services: none`.

Then `vid: reported rh-<k>`. A report without these lines, or a passed one not `sealed: yes`, with no `kept:` line or no kept
step, is not read; a failed `kept` is a failed step like any other, and ViD's comment says
why. `no backup yet` is not read once production exists. CR, the rehearsal run, is asked as CS is, on an issue whose body begins
`close: rehearsal-<N>`, against the copy's address: the golden path's rows that are not deploy-owed, and the rehearsal-owed
rows. DP destroys the copy once its run is read.

## The production deploy (D2) and its run (CP)

Once the product's sponsor has said yes to the rehearsal, ViD gives the production okay, its body beginning `okay: production` and `commit:`.
DP backs production up first, deploys, and reports `deploy-<okay issue>-<k>/`:
- `report.txt`: `by: DP`, `commit:`, `outcome: passed` or `outcome: failed <step>`, `production: <address>`, and on the first
  production deploy ever, `logs: <where production's logs are read>`;
- `deploy.xml`, its first step `backup` (before any production exists, it passes with nothing to back up);
- for a passed deploy, `duties.txt`: for each duty the okay names (`service-switch-on`, `backups`, `point-in-time-recovery`,
  `storage-versioning`, `dns`, `https`, `monitoring`), one line in the staging deploy's form. Production is live once it reports,
  so a duty without a line or `not done` never sends the report back: each waits on ViD, until the product's sponsor rules it
  known or a later production report says it done. The production okay quotes the hosting and names these duties as the
  staging okay does.

Then `vid: reported d2-<k>`. Before any restore, DP asks on the issue first, naming the recovery point (the backup's time) and the writes at risk (every
write since). When a deploy fails, or its run
is red, ViD asks for a recovery: DP recovers as it judges and comments `vid: recovered <the commit production runs now, or none>
— <what it did>`; the okay is then closed, never deployed again. A recovery to the okay's own commit counts as its deploy: the okay
stays open, CP is asked again, and a later `vid: recovered` comment on it is read the same way. The production okay closes once
CP is green. A production okay with no report a day after it was given (25
hours after its start comment) is asked what production runs now, and never asked again. CP, the production run, is asked as CS is, on
an issue whose body begins `close: production-<N>`, against production's address, TM signing in through its own production test
accounts: the golden path's rows that are not deploy-owed, and the production-owed rows.

## Grades (T5, S1, a grade ask)

The folder holds `grade.txt`:

```
by: GR
commit: <the commit graded>
ROW-12 kept — <reason>
ROW-13 breached product — <reason>
ROW-14 unclear — <the question>
REQ-3 facade — <reason>
finding: bug high — <what> — <where it shows> — <how to reproduce>
finding: rule low — <one line>
```

Beside it there may be `doubts.txt`, the graders' answers to what an early reader of the tests doubted, a line each: `doubt <row> [<n>] answered — <why>`. People read it; no decision rests on it.

A ticket has one grade, at its first head, the head its first `vid: decide` names: one line per row or transition, every row, from two fresh readers joined. A row both keep reads the first's line; a row one breaches reads that line, word for word; a row both breach in other words reads the stronger line, then ` — also: ` and the other's line less its row id. No later head has a grade, and one pushed is not read. A line is `kept`; `breached product` (the product is wrong) or `breached test` (the test
cannot see the promise); or `unclear`, the row cannot be judged as written, with the question it raises. S1 and a grade
ask have one line per requirement. S1's issue, labelled `grade`, names the stage, the commit and the requirements asked;
`grade.txt` holds one line for each, `REQ-<n> pass|partial|facade|absent — <reason>` (facade: it looks built, and isn't),
and no other requirement. Then `vid: reported s1-<k>` on the issue; a `vid: again s1`, or ViD's comment saying why the report is not read, asks a
new attempt. The findings follow: anything seen outside the rows, tagged `bug` (one case) or
`rule` (holds everywhere). After the tag a finding gives its severity, measured against the product's promise: `high`, a user meets real
harm (data, money, safety or access); `medium`, the product breaks a promise without that harm; `low`, only a test or a wording is wrong and
the product keeps its promise. Then what, where it shows and how to reproduce it, each after a dash; an older line with no severity still
reads, shown as having none, and sorts last. A breach that disputes how far a row reaches begins its reason `scope:`, and is read as `unclear`.
A line that disputes the criterion itself, with a proof, is `unclear — disputed: <the text's id and the words of it that count, or what
was tried and what came of it>`, or the same after `scope:`. It is a disputed criterion (below), raised by the grade: no sort is asked for it,
and none is taken for it. Its row reads `question open` until it is settled. Once the criterion stands it is a `request`, as a `test it` line
is, and holds one decision; with no proof, or with the criterion loosened, it asks nothing.

**A grade ask** is an issue labelled `grade` whose body begins `grade: ask-<n>`, n its own number, then `commit:`, the commit
to grade, and `requirements:`, the ones asked (`none` for a robustify ask). Its report's `commit:` is the ask's commit; any other is not
read. It may also name, each on a line of its own after those three:
- `vs: <commit>`: each requirement graded at both, its line running on, `REQ-<n> <word> — <reason> — vs: <word> — <reason>`, the second at
  the `vs:` commit. A line with no second word, or a second word outside the four, is not read;
- `robustify: <area>; <area>; …`: three to five areas, graded as built, with no requirement line; each protection an area lacks is
  `finding: rule <severity> — <the invariant, in plain words>`, naming every place it must hold, and never a command.

A focus-areas line, when the ask has one, says what to grade first and deepest. A grade ask asks each finding's severity after its tag.

## The sort (T5)

Only a failed run stops a ticket: a test failing, or a planted break the tests miss. A grade's verdicts decide no row. One exception, in both GitHub modes: each `test it` line of the sort (in GitHub manual, of ViD's own review's) is a request, and a ticket's first decision with requests is `not yet`, once (The decision). At the ticket's first head, once its grade holds a `breached` or `unclear` line, SR, a fresh agent, sorts each such line of the one grade, once a ticket, before the ask; `kept` lines and findings do not reach it. The folder holds `sorted.txt`, the ticket's one sort report:

```
by: SR
commit: <the head read>
ROW-13 test it — <one-line reason> — <the grade line, word for word>
ROW-14 note it — <one-line reason> — <the grade line, word for word>
ROW-15 drop it — <one-line reason> — <the grade line, word for word>
ROW-16 prove it real — <one-line reason> — <the grade line, word for word>
```

The sort leaves out known-limit rows, and a `breached test` line on a row that is not deploy-owed, which skips it: TM plants a break aimed at what the line says, at that head, before the ask, and it reads as any fault. An inconclusive one stands apart, and replaces no fault folder. With no fault folder for that row, at the grade's own head, the line goes to the sort; at any later head it is closed. A joined line's break is aimed at its first reason. `test it` goes to TA after the decision that holds its request, for a tests-only commit on the head that adds a case under the row's id, and then the head report alone, or with a decision's failing rows beside it, in the one pass of all that head's test lines: a failing test makes its row failing, a product failure, and a passing test closes it. A change to an existing case makes that row `retested:` in the next head report, and it takes its break. `note it` reaches the queue as a `finding: note` line. `prove it real` is for a line that belongs and could happen in normal use but that no test here can show, because the test environment is not where it happens (another operating system, the person's own machine, a real sign-in, a real outside service): it reads as a `finding: real` line, decides nothing of the ticket, and goes to the stage's staging okay, settled by its `real:` answer there, never by a finding's ruling. `drop it` stays on the report. A line on a deploy-owed row is never `test it`.

## The decision

In GitHub manual a ticket is decided: the comment goes on the ticket's issue, for the commit of main its ask
names, or on the ticket's own pull request that asked, for its head, in the same form, the ticket's reports named by their `step-` ids; a pull request of a unit merged under the ticket at or
before that commit with no Decisions section makes it `not yet` with one line `no Decisions section — #<pull request>` each. A
commit not on main's own line (its first parent line; a pull request's head a merge brought in is not on it) is answered `ticket:
not yet` with the one line `not on main — <commit>`.

ViD posts one comment on the pull request for a head, again only if it changes, naming reports, not their words:
```
vid: decision <the head's full commit>
ticket: accepted | not yet
ROW-13 failing, a product failure — its test failed, pr-<pull request>-<head12>-1
ROW-14 failing, a weak test — its fault not proven, pr-<pull request>-<head12>-2 — siblings: ROW-15, and any other test with the same data pattern
ROW-17 evidence missing — no fault folder, pr-<pull request>-<head12>-2
```
A row also reads `accepted`, `accepted by ruling`, `known limit`, `owed`, `passing`, `question open`, `its state stands` or `held`; `held — it did not shrink`, when a new head's failing rows, held ones too, are not fewer than the head before's, leaving out a row at its first product failure that was failing as a weak test at the head before, or has a `list:` line. A row's state comes from runs alone. With no grade report, or a line of the one grade breached or unclear and open with no sort report, a decision reads `not yet` with one line, `sort evidence missing — <what>`, against no row, whatever else it reads. A pull request whose description has no Decisions section (neither the line `Decisions: none` nor a line `Decisions:` with at least one `- ` line under it) reads `not yet` with one line, beside every other line of the decision, against no row, and moves no row's state, count or hold: `decisions missing — the pull request's description has no Decisions section, nor Decisions: none`; once the section is there, the next `vid: decide` at that same head is answered without it. A ticket's first decision with the sort read also holds one line `request <row> — <its words>` for each `test it` line and the line `requests open — …`, and reads `not yet` for them, that once, beside every other line: no row moves for them, and no later decision waits for them. At the next decision a requested row whose added test fails is failing as any is, and is not counted as going backwards. A requested row with no case new since that head gets the line `request not met — <row>: no test was added since <head12> (<its words>)`, which holds nothing; so does one whose head is asked again as it was. Once the ticket is accepted, ViD makes a fix ticket of each such line, `no test shows <what can fail>`, asked as a request is, once, and met by a case of the row that the first ticket's results did not hold. The reader's evidence holds a line `list: <row>` for each row with a line other than `kept` in the one grade, closed or not. A decision holding a product failure ends by asking for the whole harm to be fixed.
After the rows, three ticket-level lines stop nothing: `engine <e>: <n> could not run`, for an engine the ticket did not ask;
`split — every engine is now asked: <engines>`, when a row failed in one engine and passed in another, or once one has and the
ticket asked fewer engines than are declared; and once a ticket, at the head where the pull request's head reports reach 5 cases
that could not run in one engine, `analyst due — <engine>, <n> cases could not run over <k> runs`.

## Deploy reports (D1, RH, D2)

- `report.txt`: `by: DP`, the commit, and the outcome (passed, or failed with the failing step and whether it needs a
  product change, or a change of the release's own scripts alone, `change: tooling`); the okay's issue says which target the report is for;
- `deploy.xml`: one case per deploy step, named by the step (for RH: restore, migrate, boot);
- for RH, also `change.txt`: whether data migrates, each piece of data the migration drops or rewrites, and which
  outside services change; and in its `report.txt` the `kept:` lines, a table each, and in its `deploy.xml` the kept step;
- for a passed D1 or D2, also `duties.txt`: one line a duty its okay names, done, not needed or not done, each with its words;
- in every `report.txt`, of every target and outcome, the deploy's own decisions: one line `decision: <what> | why: <why>`
  for each choice it made, or the one line `decisions: none`. A report with neither is sent back, as an RH report with no
  `drops:` line is. ViD records each line of a report it accepts, whatever its outcome, in its DECISIONS.md, `enforced: deploy
  <the report's id>`, `scope: project`, `origin: dev-side`, once: a line whose words it holds already is not recorded again;
- for a passed D1, also `staging.txt`: a `staging: <address>` line, and one `signin: <role> <address>` line for each
  role the sign-in rows name; its `seed:` line, a `seam:` line for each outside-service row its okay names, and `stays: up`
  when staging stays up; and for each real check its okay lists (stage 0's okay always lists the skeleton's journey, run end
  to end where the product's people run it), `real: #<the okay's issue>-<n> done — <what was run, where>` or
  `real: #<the okay's issue>-<n> not done — <why>`, its why begun `tooling:` when the check's own script in the code repository is
  what fails, the key never another okay's. A check with no line, or not done, sends the
  report back; sent back twice, it waits on ViD's ruling: fixed, a row or a known limit. Each sign-in is test-only: it signs in as that role on staging, with no password, and
  never works on production.

**Test differences.** Each `stand-in:` line names a setting that differs between the team's tests and production. ViD
proves the real thing on staging. **Sign-ins.** A role's missing `signin:` line makes its sign-in row fail.

## The dev side stopped

When the team's own loop stops, for whatever reason, it says so where ViD reads, whether or not any work is open:

- **The stopped report:** the folder `stopped-<k>/`, on the branch `vid-results/stopped-<k>`, `<k>` one more than the newest
  before it. It holds `results.txt` alone, by DM:

  ```
  by: DM
  stopped: <why, in the words the team's own record gives>
  at: <UTC>
  ```

- **The comment:** `vid: stopped <why>`, then `by: DM`, on each open issue of ViD's that the team holds work for: a ticket it
  has claimed, a run or grade it has started, an okay it is working.

ViD reads a stopped report that is newer than every other report as the team stopped, and says so once. A later report
of any kind clears it. Starting the team again is the team's own act; ViD starts nothing.

**DevAgent's start** *(M-116, GitHub auto)*: a DevAgent with a name makes a commit on its notes branch, `vid-dev/notes-<token>` (M-100), each time it is started,
before any work: `dev notes — the name claimed`, its last line `Role: DM`. Only while the code repository has no
main does it make none. A start later than its stopped report clears the stop as a later report does, and its silence counts from that start when
nothing of it is newer. Notes saved after a stop that claim the name again say `dev notes — the name claimed by a save`: that is no start.

## What makes a report complete

ViD reads the form only (in GitHub manual, of a ticket's results and a run's, the form its own section gives):

- the branch holds the report's folder;
- the commit is the one asked for (for T2, the one TM names), and the code repository holds it;
- `results.txt`, `sorted.txt`, `grade.txt` and `report.txt` each name the role this document gives them;
- each line of `sorted.txt` holds one of the four words;
- an S1 report's `commit:` is the candidate's, and it grades every asked requirement once, with one of the four words, and no other;
- a test report has a cases file for every asked engine (T2 and faults need only the primary; a close chunk's report, every engine of its chunk);
- a `retested:` line holds row ids alone, and at its end at most one `| why:` with one of its three words;
- a passed D1 report has its `staging.txt`, with staging's address, and a `real:` line for each real check its okay lists.

A report that lacks one of these is not read: ViD says why on the issue or pull request it answers, and the role that
made it sends a new attempt. Nothing about a single row stops a report being read: a missing case makes its row fail, a
zero `covers:` makes its rule row fail unless its test could not run, and a retested row's missing fault folder leaves its evidence missing.

## Claims, pull requests and asks

- **A claim** is a comment on the ticket whose first line is `vid: claimed`.
- **A pull request** names its ticket: its body begins `ticket: #<n>`.
- **Its Decisions section:** the body holds a line `Decisions:` and under it one line a technical decision of the branch,
  `- <what was chosen> | why: <the reason>`, a line whose scope is another lane (a module another lane builds or depends on) or the
  project (the stack, storage, sign-in, the error model) ending `| scope: project`; or the one
  line `Decisions: none`. ViD records each line in its DECISIONS.md when the pull request merges, marked `origin: dev-side`, in the
  dev side's words (a `|` in them written `/`), and a pull request with no section is not accepted.
- **An empty code repository:** a skeleton ticket whose header says `base: none` was written while the code repository had no
  branch at all. Its body says so; the dev side pushes main's first commit, then branches from it. No other ticket goes out
  until main exists.
- **Asking for ViD's decision** is a comment on the pull request whose first line is `vid: decide <the head's full
  commit>`. After it the comment may hold `by: <role>` and a line for each point the asker knows is still open; nothing in them decides, and ViD finds the
  reports by their ids.
- **In GitHub manual alone, asking for ViD's decision** is a comment on the published ticket's issue, of any kind, whose first line
  is `vid: decide <a full commit of the code repository's main>`, or its first 7 characters or more, once results that count at that commit are
  pushed ("GitHub manual" above); no grade and no sort is. It is
  unanswered while no `vid: decision <that commit>` comment follows it. A pull request whose first line, `ticket: #<n>`, names the published ticket may
  ask too, at its own head: it is answered there, by the same rules, and the ticket is accepted once that head is merged. A pull request whose
  line names no published ticket is never answered: its ask belongs on the ticket. A ticket closed on GitHub as completed
  is asked and answered the same way. An ask at a commit where no result report counts is answered once, `not yet`, `no results at this
  commit — …`, with what is missing: push the report and ask again. A test the newest amendment of the ticket adds or restates counts the ticket's
  evidence only from reports made after that amendment.
- **A started run or grade:** on a run or grade ask's issue, the role the ask names comments `vid: started` when it starts.
- **Quiet:** when ViD finds the dev side has owed something with no sign of it for `quiet-hours:`, it comments on each issue
  of what is owed, once a raise, two lines: `vid: quiet`, then `no sign from the dev side since <UTC>`. The dev manager answers it with
  a comment whose first line is `DM: awake — <what the ticket waits on now>`, with `by: DM` on its second line; that comment is a sign of
  the dev side.
- **A wait on the dev side's own user** *(M-110, GitHub auto)*: when work on an issue waits on something only DevAgent's user can give, a
  sign-in or a command their machine would not run, the dev manager comments there, once a question: `DM: waits on its user — <the question>`,
  on one line, then `by: DM`. ViD tells it to its own user once, and asks nothing: the answer is given in DevAgent's conversation.
- **The end of that wait** *(M-111, GitHub auto)*, a comment on the same issue: `DM: goes on`, then `by: DM`. A post that failed may have
  landed, so either may stand twice, and then says the same thing again.
- **A move:** when a plan change moves a taken ticket's step to another lane, ViD comments on the ticket, once a move,
  `vid: move <the new DevAgent's token>`, then `by: RM`. The DevAgent holding it stops its work there, closes its own pull request,
  deletes its branch, and comments `vid: released <its own token>`, then `by: DM`. The marks after the newest `vid: released` alone
  name the ticket's holder; until a mark follows it, only the DevAgent the move names may claim it.
- **An open question holds the acceptance** *(M-62, both modes)*: the work, the tests and the grades go on, with the question's default if it has one; the
  merge waits. While a question on the ticket, a unit of it or its pull request has no answer, posted as `RM: <the question's first line>` and the words,
  and is not taken back (M-115), ViD's decision reads `not yet`, `question open — <n>:<k>: its answer waits`, and that counts as no failed round. Answered or
  taken back, the same head is decided again with no new ask. No blocked label is needed for it. A disputed criterion holds its row instead (below).
- **An architecture question** *(ENGINEERS-WATCH DR-8)*: a decision that changes anything ARCHITECTURE.md states (a module added,
  removed, split or merged, what depends on what, a seam or an outside interface, the stack, the hosting, how the product stores its
  data), or whose scope is another lane or the project, is asked before it is built: a comment on the ticket whose first line begins
  `Question: architecture —`, with the default the work builds on. It holds the acceptance as any question
  does. Applying its answer, the dev manager replies `DM: taken "<the RM: line's first line>"`.
- **A disputed criterion:** whoever holds a proof that a row's criterion fails a right product says so in a comment on the ticket whose first
  line is `Question: criterion — <row> [<n>] — <the text's id and the words of it that count, or what was tried and what came of it>`, then the
  proof in full. A proof is one of two: a text (a requirement, a decision, an answer, another criterion), quoted, by which the product is right;
  or a fact: what the criterion asks cannot be done with the real service, tool or machine, tried and shown. "Too strict", "too hard" and
  "nobody asked for this" are none. While it is open the row reads `question open — its criterion is disputed, <n>:<k>: …`: no failed round is
  counted, nothing is built or tested for it, everything else goes on, and the ticket is accepted only after the answer. The answer is posted as
  `RM: <that first line>`, then one of: `Sent back, no proof: <why>` or `The criterion stands: <words>`, and the product is changed; `The criterion
  is loosened, and its new words come in the ticket: <words>`, and the row waits for them. The same line again is no dispute; one with a new proof is.

## ViD's messages to the dev side *(DEVAGENT-COMMS)*

- **A message,** a comment of ViD's on the issue it is about, or, about no open issue, on the DevAgent's board, the issue labelled
  `<prefix>board`: its first line `vid: tell <k> — go` (what you wait on may proceed), `vid: tell <k> — do` (do this; it needs no
  commit) or `vid: tell <k> — note` (know this), then the words, then `by: RM`.
- **In GitHub manual** the same message comes to the team, always on an issue and never on a board, when the person in charge of ViD has words for it.
  The team reads it, and does what a `do` says. ViD reads no reply to it: `DM: taken`, `DM: done` and the question below are GitHub auto's.
- **The dev manager's replies** *(GitHub auto)*, on the same issue: `DM: taken "<the message's first line whole>"`, with `by: DM` on its second line,
  for each message; and for a `do`, once it is done, `DM: done "vid: tell <k> — do"`, then one line of what was done, then `by: DM`.
  What it cannot do it asks: a comment whose first line begins `Question: vid: tell <k> —` and says why; the message waits for the answer.
- **An answer** of ViD's to any question, `RM: <the question's first line>` and the words, is taken the same way, with
  `DM: taken "<the RM: line whole>"`.
- **A question taken back** *(M-115, both modes)*: when nothing in an open question is left to answer, whoever asked it says so where it stands, on the
  same issue or pull request, in a comment after it: `DM: withdrawn "<the question's first line, whole>"`, then `by: DM`, then why, in a line or two. ViD
  closes the question: it asks nobody, holds no decision for it any more, and posts no `RM:` line to it. It takes back the questions of that first line
  above it; the same line asked again later is a new question. Nothing else takes a question back: neither its comment deleted nor other words that say so.

## The engineers' watch *(ENGINEERS-WATCH)*

The engineers' forms, on the code repository, in both GitHub modes. A watch issue carries the watch label, `<prefix>watch`, and never a
ticket, run, grade, deploy, registry or holder label.

- **A finding** *(EW-3)*, one an issue, opened with the watch label once the watch's check passes it; its field lines in this order,
  `ruling:` last and only the team lead's, on kind evidence alone:

  ```
  vid: watch finding
  kind: defect | gap | rule | decision | question | evidence
  stage: <N>
  about: <card ids, ROW/REQ ids, ticket #n>
  promise: <what it must do or never do, in product words>
  breaks-if: <the harm, in product words>
  saw: <product words>
  where: <commit, file — carried, never read by ViD>
  evidence: <probe link> confirmed|refuted|inconclusive
  proposal: <for a decision: the change proposed, in product words>
  same-as: <key, watch #m, or none>
  hold: no | asked for stage <N>
  ruling: <words>
  ```

  No code and no path outside `where:`; a defect or rule carries evidence, a gap `promise:` and `breaks-if:`, a decision `proposal:`.
  ViD reads a finding only by a login on a `watcher:` line or the `team-lead:`, and answers it with at most three RM: comments: at the
  ruling (in ViD's words), at the landing (the draft, its commit, its rows) and at the close, which closes the issue.
- **A log**, one an engineer and a stage: an issue whose body is the one line `vid: watch log <login> stage <N>`. **A check** is one line
  of a comment on it, `checked: <card id> fine|doubt|raised #<n> — <one line>` (`raised #<n>` only with raised), several lines a comment.
- **A probe comment**, on the engineer's log or on the finding it supports: first line `vid: probe <card id> attempt <k>`, then the
  experiment's lines as written before the run, `commit:`, `environment:`, `run:`, the script in a fenced block, and the last line
  `observed: <commit> confirmed|refuted|inconclusive — <summary>`. Anyone repeats it and posts attempt k+1; ViD never reads or runs it.
- **The board**, one issue, first line `vid: watch board`, kept by ViD alone (RECORDS.md's row).

## The engineers' decisions *(ENGINEERS-WATCH DR-4, GitHub auto)*

- **An engineer's decision** on an open ticket their own DevAgent holds, or on its pull request:

  ```
  EN: decision <login>-<UTC to the second>[-<k>]
  <what> | why: <the reason>
  by: <login>
  ```

  `-<k>` when that key is on the pull request or ticket already. DevAgent takes one only when `by:` is its manifest's `engineer:`.
- **The dev manager's replies:** `DM: taken "<the decision's first line whole>"` when it takes one (also when it applies an architecture
  answer, quoting the RM: line's first line); `DM: not taken "<the first line whole>"` then `<login> is not this DevAgent's engineer`,
  once, for one from anyone else, holding nothing; `DM: decision from <login>, given in the conversation` then the same two lines, for a
  decision given in its conversation, which needs no taking. A decision taken is a line of the pull request's Decisions section,
  `- <what> | why: <the reason> — decided by <login>`, recorded by ViD at the merge like any other.
- **ViD reads these as the engineer's:** a line beginning `EN: ` is no note and no sign of the dev side; `DM: taken `, `DM: not taken `
  and `DM: decision from ` lines are no notes. ViD rules on none of it: its decision at each head judges the rows.

## ViD's own messages, in words

The forms ViD writes that the text above does not give in full. "Nothing" means that no program of the reader's acts on it: it is said for people.

### On a ticket

- **A ticket** *(M-1, M-4)*, an issue labelled `<prefix>ticket`. It is written in parts, part 1 the issue's body and each other part a comment, each
  beginning `Ticket #<n>, part <k> of <m>, writing <12 hex>.` Joined in order, less those first lines, they are the ticket: `# <Skeleton|Step|Follow-up|Fix|Reached-rows>
  ticket <step>: <name>`, then `## Header` with a line each for `number`, `kind`, `step`, `stage`, `plan`, `base`, `export`, `rows`, `follows`, and `earlier work` and `amended` when
  there are any, then its sections, the last of them `## Asks`, which names this contract. In a project's own issue form the body is the form filled in, and all the parts are comments. The reader joins
  the parts of the newest writing and builds its rows. When an amendment in GitHub manual leaves part 1 in the body, that first line reads `Ticket #<n>, part 1 of
  <m>, is replaced: the current one is writing <12 hex> in this issue's comments. This one was writing <12 hex>.`; the form before, `…, writing <12 hex>. This
  part is replaced: the current one is writing …`, is still read.
- **A task ticket** *(M-2)*, the same, `# Task ticket t<j>: <task>`, its header `kind: task`, `step: none`, `rows: none`, `serves: #<n>|stage <N>|none`, and `tooling: yes` or `adopts: #<p>` when so. Its rows
  are `TASK-<j>-<i>`. It asks a case for each, and no red and no fault.
- **A ticket being written** *(M-3)*, the body of a new ticket's issue for a moment: `ViD is writing this ticket; its body follows in a moment.` Wait for the ticket.
- **An amendment** *(M-5, GitHub auto)*, a comment on the ticket and on each open pull request of it: `vid: amended <why>. Earlier results for <rows> do not count; the others stand.` or `vid: amended <why>.
  Earlier results stand: no row was added or changed.`, then `- added: …`, `- changed: …`, `- removed: …`, a line a row. Read the ticket again.
- **An amendment** *(M-6, GitHub manual)*, the same places: `vid: amended. Cause: <why>.`, then `- added: …`, `- restated: …`, `- taken out: …`, or `No test was added, restated or taken out.`,
  then what of the issue's body was left as the team changed it. A restated test needs results made after it.
- **All its rows known limits** *(M-7)*, the same places: `vid: amended. Its rows <rows> were ruled known limits, so nothing in it is left to build; it is not withdrawn, as a pull request names it: it merges
  as it is.` Build nothing more; merge it.
- **An earlier part** *(M-8)*, its comment edited in place: `vid: replaced. This comment held a part of an earlier writing of this ticket. The current one is:`, then `writing <12 hex>`, then `It is <where>.` Leave that comment out.
- **A note** *(M-9)*, a comment: `vid: note. At the spec export <commit>, what this ticket quotes beside its rows changed. No row of it changed: earlier results stand.`, then the changed texts, which
  stand in place of the body's.
- **A withdrawal** *(M-10)*, a comment on the ticket and its open pull requests, the issue then closed as not planned: `vid: withdrawn. Cause: <why>. This ticket is not to be merged.`,
  `vid: withdrawn. Its rows <rows> were ruled known limits or taken out of the plan, so nothing in it is left to build. This ticket is not to be merged.`, `vid: withdrawn by plan change <id>, what <what>.
  This ticket is not to be merged; its rows are planned again.` or `vid: withdrawn. This ticket is not to be merged; its rows are planned again.`, then where its rows went. Stop the work.
- **A reopening** *(M-11)*, a comment, the issue open again: `vid: reopened at the owner's word`. A ticket that was left is taken up again.
- **Its step closed** *(M-12)*, a comment, then the issue closed: `vid: closed — the step's close passed at <12 hex>`. Nothing.
- **Accepted elsewhere** *(M-13, GitHub auto)*, a comment on the closed issue: `vid: accepted — the owner accepted this ticket outside ViD, at <12 hex>. Nothing more is asked of it.` Nothing.
- **Closed elsewhere** *(M-14, GitHub auto)*, a comment on its pull request: `vid: ticket #<n> was closed outside ViD and is withdrawn; its rows come in a new ticket.` Do not merge it.
- **No to a change of its tests** *(M-15)*, a comment: `vid: <row> is not taken into this ticket: …` or `vid: <row> stays in this ticket: …`. The tests are as the ticket had them.
- **A fact found elsewhere** *(M-16, GitHub manual)*, a comment: `vid: fact <id> — <what>`, then `Found while building #<n>. Every later ticket it touches carries it at its top. Nothing is asked of you.`, then `by: RM`. Nothing.
- **A decision in GitHub manual** *(M-18)*, a comment on the ticket, or on the pull request that asked: the same as on a pull request (The decision), `vid: decision <commit>` then `ticket: accepted` or `ticket: not yet` and its
  lines. It may also read `ticket: accepted at <12 hex>; its close runs there`, `not on main — <commit>`, `no results at this commit — …`, `review missing — …` or `no Decisions section — #<pull request>`.
- **The requests alone** *(M-19, GitHub manual)*, a comment on the ticket when its decision was asked on a pull request and stands there: the `request <row> — <words>` lines of the first decision that has any,
  and of a later one that has new ones to be met. They are the decision's own.

### On a run, a grade or a deploy

- **A close run's ask** *(M-20 to M-22)*, an issue labelled `<prefix>run`: `close: <step>`, `close: stage-<N>`, or `close: staging-<N>`, `rehearsal-<N>` or `production-<N>`; then `commit: <commit>`; for the last three `against: <address>` and, never for production, a
  `signin: <role> <address>` line a role; `engines: <engine> …`; the instruction; then `- chunk p<phase>c<n>, <engines>: <rows>` a chunk. Run each chunk and report it.
  ViD may take a chunk, or an engine of a chunk, out of a close that is out, by editing the issue's text: read the chunks from it each time; a chunk no longer there is not run, and its report is not read.
- **A stage grade's ask** *(M-23, GitHub auto)*, an issue labelled `<prefix>grade`: `grade: stage-<N>`, `commit: <commit>`, `requirements: <REQ ids>`, then the instruction. One fresh grader grades each.
- **A take-down** *(M-28)*, an issue labelled `<prefix>deploy`: `okay: down staging` or `okay: down production`, `commit: <commit>`, `address: <address>`, then the instruction. Take it down, and delete no data.
- **Again** *(M-29)*, a comment: `vid: again <chunk>`, or `s1`, `d1`, `rh`, `d2`, `dn`; `by: RM`; and `why: <words>` when there is one. The same work once more, as its next attempt.
- **A report not read** *(M-30)*, a comment: `vid: refused <kind>-<k>`, `by: RM`, then why. Send the next attempt.
- **An ask withdrawn** *(M-32)*, a comment, the issue then closed: `vid: withdrawn. <why>`, with or without `by: RM`. Stop.
- **Production failed, or is silent** *(M-33)*, a comment on production's okay: `Production failed at <step>. Recover as you judge; …`, then `by: RM`; or `Production's deploy of <12 hex> has not reported: what does production run now? …`.
  Recover, and answer with `vid: recovered <commit|none> — <what was done>`, `by: DP`.
- **What ViD read** *(M-34, GitHub manual)*, a comment on the okay: `Read <kind>-<k>: <what was read>.`, `by: RM`, the report's line quoted, and what it waits on. Nothing. In GitHub auto the same words go as a message, `vid: tell <k>`.
- **No report after the second ask** *(M-112, GitHub manual)*, a comment on the okay, once, when `vid: again <kind>` (M-29) too brought no report that can be read: `No report that can be read has come since ViD asked again, and the owner is told. This okay still stands: deploy it, and report as it asks.`,
  then `by: RM`. The okay's own work is still owed: deploy, and report. In GitHub auto the same words go as a message, `vid: tell <k>`.
- **Production runs the okay's commit after a recovery** *(M-113, GitHub manual)*, a comment on production's okay, once, when `vid: recovered <commit>` (M-42) names that okay's own commit:
  `Read: production runs this okay's commit, <commit>, by your recovery; production's own run follows on it. Do not deploy this okay again.`, then `by: RM`. Nothing: the production run comes as an ask of its own (M-22).
- **A recovery that names no commit** *(M-114, GitHub manual)*, a comment on production's okay, when the newest `vid: recovered` names neither `none` nor a commit of the code repository:
  `The newest recovery comment here names no commit ViD knows, so what production runs is not read. Comment again, its first line in this form.`, then `by: RM`, an empty line, and the form, quoted: `> vid: recovered <the commit production runs now, or none> — <what you did>`.
  Comment `vid: recovered` again (M-42), with the commit production runs now, or `none`. In GitHub auto the words of M-113 and M-114 go as a message, `vid: tell <k>`.

### On the project

- **The registry** *(M-50, GitHub auto)*, one issue labelled `<prefix>registry`, its body kept by ViD: `vid: registry`, `labels-prefix: <prefix>`, `devagent-form: <the contract's number>`, `bare-marks: <token> before #<n>` once there is one, and a line a
  DevAgent, `devagent: <name> | token: <token> | engineer: <login>`, then ` | stage`, ` | retiring`, ` | time-limit: …`, ` | agent-time-limit: …`, ` | agent-turn-limit: …`, ` | model: …` and ` | deploy: …` as they apply. A named DevAgent finds its settings there.
- **A board closed** *(M-53, GitHub auto)*, a comment on it: `RM: this DevAgent is retired, so its board is closed.`, `by: RM`. Nothing.
- **A question passed on** *(M-56)*, a comment where it was asked: `RM: this question waits on the owner (Q<n>); go on with what it does not block.` Nothing: the answer comes as `RM: <the question's first line>`.
- **The spec's pull request** *(M-82)*, with one repository, the spec put into the team's folder: its first line names the export and the folder, then what to merge first. When it replaces files somebody edited in the folder, a paragraph after that names them,
  `These files were changed in this folder since ViD last wrote them.` …, ten at most and then how many more. The team merges it; whoever wants an edit kept tells the person in charge of the spec.
- **The order of the tickets** *(M-57, GitHub manual)*, GitHub's own links, no words: a ticket a sub-issue of the setup's parent issue, blocked by the tickets its step builds on, and listed in the parent's body as `- [ ] #<n>`.

## The dev side's own messages, in words

The forms of DevAgent, in GitHub auto, that the text above does not give in full.

- **Notes not saved** *(M-44)*, a comment on the ticket it works: `vid: notes not saved <token> — <why>` (`-` for a DevAgent with no name), `by: DM`. The engineers' watch shows its notes as behind.
- **Notes saved** *(M-45)*, a comment on each ticket told: `vid: notes saved <token>`, `by: DM`. It clears the one before.
- **A DevAgent declares itself** *(M-46)*, a comment on the registry: `vid: devagent <token> | engineer: <login>`, `by: DM`. It is at work from then on.
- **A DevAgent retires** *(M-47)*, a comment on the registry: `vid: retired <token>`, `by: DM`. Its board is closed.
- **A ticket left** *(M-61)*, a comment on it: `DM: left: <why>`. The ticket waits until it is reopened *(M-11)*.
