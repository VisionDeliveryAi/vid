# What each number of the contract means

The newest first. An entry gives the date, the release, whether the number rose, and why. An addition that keeps the number has its entry too.

## 2026-12-28, a dropped engine leaves the closes already out

Number: 2, kept

A close run's ask (M-20 to M-22): ViD may take a chunk of phase 2, or an engine of one, out of the issue's text while the close is out, when the team no longer names that engine. The form of the text is as it was, and no
other message goes with it. The number stays: a DevAgent that reads the chunks from the issue at each pass runs what is left; one that read them once runs a chunk too many, whose report ViD does not read. An older ViD never edits the text.

## 2026-12-28, a report says how fast the tests ran

Number: 2, kept

A head report (M-77) and a chunk's report (M-72) may hold three lines more: `speed: side by side | <state> | <why>`, `speed: several environments | <state> | <why>` and `took: <seconds on the clock> of <seconds of tests>`. They
are DevAgent's, optional, and no evidence. The number stays: an older ViD reads past them, and a DevAgent that does not write them yet is read as before; ViD then does not know the state of either, and says so where it shows them.

## 2026-12-27, DevAgent's start is read

Number: 2, kept

One line more, *DevAgent's start* (M-116): the commit `dev notes — the name claimed` on the notes branch of a DevAgent with a name. ViD takes a start later than the
stopped report (M-75) for the end of that stop, and counts the DevAgent's silence from it. The number stays: DevAgent wrote this commit before, and an older ViD does not look
at it. What is new on DevAgent's side: a save that claims the name after a stop says `by a save`, and every start makes the commit. A DevAgent that
does not do so yet is read too, but its late save after a stop can pass for a start. Update DevAgent with ViD.

## 2026-12-26, a break for each named case

Number: 2, kept

A Faulted rows line of a ticket (M-1) may name cases of its row, `- ROW-12: a break for each of its cases [1] [3], one at a time: …`; in a reached ticket such a line stands under *Rows a ruling reached*. A note (M-9) may give such lines anew,
under *Faulted rows, as they now stand*. A head report (M-77) then holds a folder for each, `faults/<row>-case-<n>/`, and the decision (M-17) reads `evidence missing — no break of its case [<n>]` where one lacks. Only a spec that says how detailed it is
has such lines. The number stays: the ticket and the decision both say in words what is asked, and the folder names are those of any other break of a row. A dev side that does not know the form makes one break, is told which are missing and loses a round;
nothing is accepted that should not be, and a second miss is held for the owner. Update DevAgent with ViD.

## 2026-12-26, four things that mean a little more

Number: 2, kept

No form changed. *Left to the closes* (M-1): a ticket that is written after its stage's full run was asked leaves older rows there too, and a row of a later stage stands there only while it is red or held. A step's close (M-20) may be asked after its
stage's full run, for a step whose ticket merged too late for that run. The holder's label is put on a ticket last, once its whole text is posted. *Not shown here*, at a ticket's top, also lists the cases the spec leaves out on purpose.

## 2026-12-26, a test that failed beside other tests

Number: 2, kept

An `again:` line (M-72, M-77) may say `beside other tests`: a dev side may run test files side by side in one environment, and a file that failed there ran once more by itself. It may end
`no whole result by itself`, and then the first results stand. The rest is as for a file that failed beside other environments. A ViD that does not know the words reads the report as whole, and its decision (M-17) repeats the line
as it stands. A dev side that runs one test file after another writes neither.

## 2026-12-25, a case's test file

Number: 2, kept

A `testcase` of `cases-<engine>.xml` may give `file` or `classname`, its test file. Most runners write one of them already. ViD adds up a file's times
by it, at its closes, and names the slow ones in a task ticket; without either it goes by the case's own name. A report that gives none is as good as before.

## 2026-12-25, results kept after a change to test files alone

Number: 2, kept

A head report (M-77) may hold one `kept:` line: after a change to test files alone, the cases of the test files that did not change are the earlier report's, which it names. Until now every case
of a report ran at the commit the report names. The report is whole, so a ViD that does not know the line reads it as any other, and does not show it. The decision (M-17) ends with
the line, word for word. A dev side that runs everything writes none.

## 2026-12-25, a test that failed beside other test environments

Number: 2, kept

A head report (M-77) and a chunk's (M-72) may hold `again:` lines, and beside them `first-<engine>.xml`: a test file that failed while other test environments were up ran once
more by itself, and its second results stand when every case passed. The decision (M-17) ends with those lines, word for word. A ViD that does not know the line
reads the report as any other, whole, and does not show it; a dev side that never spreads a run writes none.

## 2026-12-25, 0.26.12.16.1, a ticket's older rows in two lists

Number: 2, kept

A step's, a follow-up, a fix, a reached-rows and a task ticket (M-1, M-2) may hold one section more after `## Regression rows`: `## Left to the closes`, the older
rows that are not run at that ticket. The next close that covers the ticket runs each of them, and does not end while one is red. A dev side that does
not know it runs the regression rows alone, which is what is asked. A left row that a report shows failed, or names on `retested:`, is a regression row of the ticket
from then on, so a later head whose report lacks it reads as missing it; an older dev side may need a word to run it again. A ticket
with one list is read as before. The decision (M-17) may end with one line more, `left to the closes — <k> older tests, not run at this ticket`,
which no program reads. A step's close (M-20) now asks a row that is red at another close or stands in another open ticket too; its form does not change.

## 2026-12-25, 0.26.12.16.0, an open question holds the acceptance

Number: 2, kept

Until now only a `Question: architecture —` held a ticket's acceptance, so a ticket could be merged before the answer to another question of its own came. Now every
question on the ticket, a unit of it or its pull request does, until it is answered or taken back (M-115); a disputed criterion still holds its row alone.
No message changes. The decision's line reads `question open — <n>:<k>: its answer waits`, for an architecture question too, in place of `architecture question
open — <n>:<k>: its ruling waits`. No failed round is counted for it. A side that leaves a question open waits for its merge until it is answered; the work goes on as before.

## 2026-12-25, 0.26.12.16.0, a row read from the newest attempt that holds it

Number: 2, kept

Until now only the newest attempt of a head's run, of a close's chunk and of a team's own results was read, so an attempt that held a few rows alone
hid the whole one before it. Now each row is read, in each engine, from the newest attempt at that commit that holds a case of it. No message and no file changes. A side
that sends every row again reads as it did, but for a row the newest attempt leaves out by mistake: it reads as the attempt before it said, no longer
as missing. The words of an again for rows with no case say that the next report may hold those alone; ViD's older words, `a report holds every row of its
chunk`, still ask no more than a whole report, which is read as before.

## 2026-12-23, 0.26.12.14.0, a question taken back

Number: 2, kept

One message more, the dev side's in both GitHub modes: `DM: withdrawn "<the question's first line>"` (M-115), when nothing in an open question is left to
answer. Until now a question could end by an answer alone. A ViD that does not know it goes on asking, as before; a dev side that never
sends it loses nothing, and every question already posted is read as it was.

## 2026-12-22, 0.26.12.14.0, the name of a part of a row

Number: 2, kept

The section on matching a case to a row says how a case is named for one part of it. ViD reads one form more, the part's number right after the
row's id, `ROW-12 [3]` or `ROW-12 (2)`, beside `case 3` and `failure 2`. No message changes, and nothing that showed a part before stops doing so.

## 2026-12-22, 0.26.12.13.0, messages the first table left out

Number: 2, kept

Release 0.26.12.13.0 already posts each of these, all in GitHub manual, and the number 2 means that release's messages, so nothing in them changes:

- M-112, on an okay: `No report that can be read has come since ViD asked again, …`. The okay it stands on still asks for the deploy and its report.
- M-113, on production's okay: `Read: production runs this okay's commit, …`, after a recovery to that commit.
- M-114, on production's okay: `The newest recovery comment here names no commit ViD knows, …`. It asks for `vid: recovered` (M-42) again.
- M-51, `vid: tell <k> — go|do|note`, had GitHub auto alone. In GitHub manual the team gets it too, and no reply to it is read.
- M-19, the requests alone, had GitHub auto. ViD posts it in GitHub manual alone; in GitHub auto the requests stand in the decision on the pull request.

## 2026-12-22, 0.26.12.13.0's last fixes, a retested journey and a refused report

Number: 2, kept

Section on `retested:`: a journey retested by its id needs a fault proven for each of its transitions, by one fault that fails them all or by
more. ViD always read it so; the text now says it. A decision may name a refused report on a `report left out` line, with what to put right; a
dev side that does not know the added words loses nothing.

## 2026-12-22, 0.26.12.14.0, a wait on the dev side's own user

Number: 2, kept

Two messages more, both DevAgent's in GitHub auto: `DM: waits on its user — <the question>` (M-110) and `DM: goes on` (M-111). ViD must do
nothing about either: a ViD that does not know them reads them as notes (M-66). The asks of a step's close and of a stage's full run (M-20, M-21) say that
their parts may run at once; a DevAgent that runs them one after another answers them as well.

## 2026-12-22, 0.26.12.14.0: the spec's pull request

Number: 2, kept

The body of the spec's pull request (M-82) may hold one paragraph more, after its text, naming the files it replaces that somebody edited in the folder.
Its first line is unchanged, and no program reads the rest.

## 2026-12-22, 0.26.12.14.0

Number: 2, raised

The first number of the contract. It means the messages as release 0.26.12.13.0 writes them, with one form more: the first line of a ticket's part 1
that an amendment in GitHub manual left in the issue's body (M-1). Until now the registry alone was numbered, 2
since DevAgent takes ViD's messages and task tickets, so the contract begins at that number. The earlier name of a part of it was "ViD results format 1".
