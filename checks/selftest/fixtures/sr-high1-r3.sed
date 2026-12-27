# Purpose: selftest fixture — the frozen second reviewer's file less 0.26.11.1.3 R3's `prove it real` (its table row, the `note it` row's
# narrowed third column, and the paragraph after the table), and the testing strategy's part K (the last block). Applied to devagent/agents/second-reviewer.md, it gives back aa6e610's
# blob, so the cases that pin the frozen file still refuse any change but those.
# DEC-1's first question, whether the line names a fault of the product or a row with no test, and its column
s/answer four questions about each line/answer three questions about each line/
/^1\. Does the line name something the product itself does wrong/d
s/^2\. Does it belong/1. Does it belong/
s/^3\. Could it really/2. Could it really/
s/^4\. Can a test show it/3. Can a test show it/
s/^| Product wrong, or no test | /| /
s/^|---|---|---|---|---|$/|---|---|---|---|/
/^| no | either | either | either | `drop it` |$/d
s/^| yes | \([^|]*\) | \([^|]*\) | \([^|]*\) | \(`[^|]*`\) |$/| \1 | \2 | \3 | \4 |/
# the dev side's default model, named in the role's first lines
s/^A fresh agent on claude-opus-5-6,/A fresh agent on claude-opus-5-5,/
/^| yes | yes | no: it happens only outside the test environment | `prove it real` |$/d
s/^| yes | yes | no, for any other reason | `note it` |$/| yes | yes | no | `note it` |/
/^`prove it real` (0.26.11.1.3, R3) is for /{
N
d
}
/^A line on a failure or case the ticket lists under \*Not shown here\*/{
N
d
}
# the other DevAgents' doors, beside the record's own (SHARED-LISTS R4)
s#the record.s `stand-in:` lines, and those of \*other DevAgents\* (they explain a door or switch you find in the code, and say nothing of this run.s environment or of any result); `to-sort#the record's `stand-in:` lines; `to-sort#
