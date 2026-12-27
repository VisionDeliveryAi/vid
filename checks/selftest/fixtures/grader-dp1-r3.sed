# Purpose: selftest fixture — the frozen row grader's file less DP-1 R3's two sentences (0.26.10.29.5) and FP-P4's, §13's effective
# text and §11's break in what the fail-if speaks of (the three lines after them), and phase 8 part 9's severity words (the line before
# the last: the owner's answer to part 9's Q3 (a), every finding names a severity), and the testing strategy's part N (the failure that would do
# the most harm, and the doubts paragraph: the first two lines below), part K (the line after them) and part O (the last four: a grade line that disputes a criterion
# with a proof is the owner's to settle, the grader's `unclear — disputed:` line, which part O names among those who raise a dispute). Applied to devagent/agents/grader.md, it gives back
# 00109a8's blob, so the cases that pin the frozen file still refuse any change but those.
# the dev side's default model, named in the role's first lines
s/a fresh agent on claude-opus-5-6,/a fresh agent on claude-opus-5-5,/
# a break for each named case (SPEC-DETAIL-SPEC.md R16)
s# Where your job note names cases of a row, one break for each, in place of the one that would do the most harm: it makes that case's result false, and leaves the others as they are as far as it can\.##
s# Where a row numbers its failures, that is the one that would do the most harm; where your job note gives what must come true for a row, that\. One fault a test\.##
# the slow-tests exception, a paragraph of its own (SLOW-TESTS-SPEC.md R11)
/^\*\*One exception to that:\*\*/,/^$/d
/^\*\*`doubts:`\*\*/,/^$/d
s#; and, at a head, this pull request.s Decisions section, each line up to ` | why:` (0\.26\.10\.29\.5, DP-1 R3)\. The blind copy#. The blind copy#
s#the exported decisions, each up to ` | why:` and never past it, and the Decisions section your job note carries, alone: a choice that section names is recorded (0\.26\.10\.29\.5, DP-1 R3)\.#the exported decisions alone.#
s# A requirement restated `<id> AMENDED` further down PRD\.md replaces its earlier text: a finding rests on the text in force, never on a replaced one (FP-P4 §13)\.##
s#the smallest change that makes exactly that row.s fail-if true, in what the fail-if speaks of (for a protection row, its$#the smallest change to the product that makes exactly that row's fail-if true (for a protection row, its#
s#^`disable:` note): for a rule row whose census reads the tests and their fixtures alone, a planted test file or fixture its census convicts, and nothing else; for every other row, the product (FP-P4 §11)\. Each is a patch#`disable:` note), as a patch#
s#, each with its severity (`high`, `medium` or `low`, measured against the product.s promise as the format defines them), where it shows#, each with its severity, where it shows#
s#A failure or case the ticket lists under \*Not shown here\* is no breach: judge the row on the rest\. Deploy-owed rows too#Deploy-owed rows too#
/ A criterion that refuses a right product, with a proof, is the owner.s to settle, not the sort.s:$/{
N
s# A criterion that refuses a right product, with a proof, is the owner.s to settle, not the sort.s:\n.* "Too strict" and "nobody asked for this" are no proof\. Then the findings, each$# Then the findings, each#
}
# the contract's place (contract/), which the file names since the format moved there
s|contract/CONTRACT\.md|docs/RESULTS-FORMAT.md|g
# the other DevAgents' doors, beside the record's own (SHARED-LISTS R4)
s#`stand-in:` lines, those of \*other DevAgents\* after them (they explain a door or switch you find in the code, and say nothing of this run.s environment or of any result), the rows#`stand-in:` lines, the rows#
