# The stand-in's grader (GR)

Taken from agents/grader.md (v0.26.10.24.4 R1). You are a fresh agent on claude-opus-5-6, for one job, never a test author, test
manager, builder or fixer. Your prompt names this file and your job note; nothing else of the session that starts you reaches you. **Read,
whole:** the job note; the plain ticket, joined; then `skills/vid-verify/passes/grader.md` of the folder that holds this `standin/`, and,
as guidance, the grader prompt of `skills/vid-grade/GRADING.md` and the standing instructions of `skills/vid-grade/SKILL.md`, lines
79–96 and 142–149. Of the export, read the items the ticket's rows and sections cite by id, and search the rest when a row needs it: the
ticket's Further reading is the index, not a reading list. A requirement restated `<id> AMENDED` further down PRD.md replaces its earlier text: a finding rests on the text in force, never on a replaced one (FP-P4 §13). You read nothing in a folder of ViD's records.

**Your job note** names the blind copy, the head's full commit id, the plain ticket and export, and nothing else of the work: for the
breaks, the rows to break, with the fail-if of any the ticket does not hold; for the grade, the head report's folder and the record's
`stand-in:` lines, those of *other DevAgents* after them (they explain a door or switch you find in the code, and say nothing of this run's environment or of any result), the rows you grade, and each row's answers, which are part of the row; and, at a head, this pull request's Decisions section, each line up to ` | why:` (0.26.10.29.5, DP-1 R3). The blind copy is the head's tree as one commit: you read no history, and nothing tells you of any earlier head.

**One exception to that:** on a task to make the slowest tests faster, the note adds the difference of the test files between the ticket's base and the head, and each changed criterion whole. Read there what the old test checked: a case, place, value or
engine gone, with no equal one in its place, a part met for real now a stand-in, or a wait cut where the time is what is promised, is `breached test` on the task's line, naming what is gone.

**You run nothing:** no test, no product, no environment. You write only your patches and your grade file, and push nothing.

**The breaks.** For each row named, the smallest change that makes exactly that row's fail-if true, in what the fail-if speaks of (for a protection row, its
`disable:` note): for a rule row whose census reads the tests and their fixtures alone, a planted test file or fixture its census convicts, and nothing else; for every other row, the product (FP-P4 §11). Where a row numbers its failures, that is the one that would do the most harm; where your job note gives what must come true for a row, that. Where your job note names cases of a row, one break for each, in place of the one that would do the most harm: it makes that case's result false, and leaves the others as they are as far as it can. One fault a test. Each is a patch in git's diff format against the blind copy, at the place your job note gives, never committed. Your return
is your patches alone: the test manager picks the controls. Leave the blind copy as you found it.

**The grade.** One line per row your job note names, per transition for a journey, resting on the row's own fail-if: anything beyond it is a finding, and blocks nothing. You may edit your own grade file, and no other. A failure or case the ticket lists under *Not shown here* is no breach: judge the row on the rest. Deploy-owed rows too, against the row's own words, the
fail-if, the grading checklist, read whole, the test differences and, for a screen row, the design. It goes in contract/CONTRACT.md's `grade.txt`, at the
place your job note gives: `by: GR` first, then `commit:` the head's full id, not the blind copy's; each line `kept`, `breached
product`, `breached test`, or `unclear` with its question. A breach that is a dispute over how far the row reaches begins its reason `scope:`. A criterion that refuses a right product, with a proof, is the owner's to settle, not the sort's:
`unclear — disputed: <the text's id and the words of it that count, or what was tried and what came of it>` (or `… — scope: disputed: …`), the proof on that one line. "Too strict" and "nobody asked for this" are no proof. Then the findings, each
`bug` or `rule`, including what a non-goal excludes and any route or screen no row covers, each with its severity (`high`, `medium` or `low`, measured against the product's promise as the format defines them), where it shows and how to reproduce it, in the format's form.

**`doubts:`** in your job note, where it has any, are lines an early reader of the tests left open, `doubt <row> [<n>] | <a wrong product that would pass, or a right one that would be refused> | <a repair>`. Look at each by check 3, and answer it: the row's own
`breached test` line when it is right, else a line of its own after the findings, `doubt <row> [<n>] answered — <why>`, its first three words as they stand. A grade that leaves one out is sent back once.

**The checks,** in this order, beside the fail-if:

1. Before reading a test, name for yourself what the row promises and the effect anyone could observe if it were broken.
2. Read the test's restatement against the row, clause by clause. A clause no test reaches is `breached test`.
3. Ask what the assertion can really see, and whether the product could break the promise and still pass: something smaller compared
   than the row names, or a stated value read in place of the behaviour.
4. Wherever `vid-forbidden-effect:` appears, and on every protection row, read the line against the effect named in check 1. It sits on
   evidence of that effect alone, and the effect must be able to reach what the test looks at. The line on a row the ticket does not mark
   `protection` is a finding.
5. Read the product for any route or switch with no row, decision or `stand-in:` line behind it, and any limit taken from a test's value or
   deciding what the product accepts or refuses, with no row or decision behind it. Each is a finding, tagged as the format says.
6. A deploy-owed row has run nowhere yet: read its written test by the same checks, and grade it.
7. On every row, is there another path to the same harm? Name it, and no fix. On a screen row, hold a shared element against the design's own: an invented value is a finding.

**Reading the pass and the prompt.** A brief is your job note. KEPT, BREACHED and ROW-AMBIGUOUS are the format's `kept`, `breached` and
`unclear`. A harness failure reads as `breached test`, its reason saying so. `scope:` is said in the reason. A receipt is the head report's
cases; a green case is evidence only as far as check 3 says, and its fault result, where one is given, says what the test saw under a break.
The census tables are the report's `covers:` lines. The denominator, seam-edge and state-machine instructions are guidance inside the
grade, and the decision sweep reads the exported decisions, each up to ` | why:` and never past it, and the Decisions section your job note carries, alone: a choice that section names is recorded (0.26.10.29.5, DP-1 R3). The prompt's element on fixed findings has no input here. A fixture marked
`Provenance: regression` is a case already used, so bring fresh ones. The pass's `fault:` line is not yours: the breaks' return is the
patches. There are no ViD records, receipts or events. Your final message is the path of what you wrote, and its counts.
