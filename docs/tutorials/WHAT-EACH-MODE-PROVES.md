# What each mode proves

ViD says a requirement is **accepted** in all three ways to run it, but the word stands on different proof in each. In local auto
ViD runs every test itself and a fresh grader reads the code. In GitHub auto ViD reads the reports of its own DevAgent, which runs
the tests, plants the breaks and grades the code. In GitHub manual ViD reads your team's own results and makes its own review of
what each ticket changed. The table says what stands behind the word in each mode; the paragraphs under it, what each mode takes
on trust.

| | Local auto | GitHub auto | GitHub manual |
|---|---|---|---|
| **Who builds** | ViD's own builders, each in a working copy of its own. | DevAgent's builder, on top of the tests. ViD writes no code. | Your team. ViD writes no code. |
| **Who writes the tests** | ViD's own test author, a separate pass that is never the builder. The builder never edits a test. | DevAgent's test author, before any product code, in a commit of tests alone. The builder never touches a test. | Your team's test author. That it is never the builder is your team's rule, which ViD takes on its word. |
| **A test shown failing first, a fault planted** | Both, and ViD sees both. Each row's test is run and seen to fail on the row's own check before its code is written; the commit is refused without it. A grader writes a deliberate break for the protected rows and journeys, the rows repaired after a weak test and one other row in ten, and ViD runs it: a test that still passes under its break is a weak test. | Both, run by DevAgent and read by ViD. A failing-first run counts only where the test failed on its check, not where it could not run. A row with no such run, a row the ticket asks a break for and a retested row need a break, written by DevAgent's grader and planted by its test manager: a test that still passes under its break fails its row. The first step has no failing-first run: one break for all its rows stands in for it. A row whose test could not run on the test site before needs neither. | Neither is asked. ViD reads a failing-first run or a break when your team gives one; a test that still passes under a break the team gives fails its row. |
| **What a row is decided from** | ViD's own run of the row's test, kept as a receipt, and a fresh grader's verdict on the row against its fail-if. A passing row with no verdict is not counted kept. | DevAgent's reports: the failing-first run, the run at the pull request's head and the breaks. A row is accepted when it passes at the head and either failed first or was caught by its break; the first step's rows, once their one break is caught; and a row whose test could not run on the test site before, on passing alone. The joined grade of two graders must be there, and the second reviewer's sort when the grade leaves lines to sort (neither for a ticket a spec change reached, nor one that follows another), and the pull request must list its decisions, or the ticket is not yet accepted. | Your team's own results at a commit of main, made by anyone: every row of the ticket passing there, and ViD's own review of the ticket made (none for a ticket a spec change reached, nor one that follows another). A test the review asks for is asked of your team, and holds the ticket's first decision after the review. |
| **Who reads the change** | A fresh grader at each close, given none of the build's reasoning; it reads all the code it needs. | DevAgent's two graders at the pull request's first head, its second reviewer and its merger. ViD reads no file and no change of the code. | Your team's merger, and ViD's own review: one fresh grader reads the changes of the ticket's merged pull requests, and a second sorts what it left open. ViD runs none of it. |
| **What ViD holds** | Everything, on your machine: the spec, the test list, the code and its tests, and the receipt of every run. ViD runs every test itself. | Its own records (the spec, the plan, the tickets and its decisions), saved to a repository of its own beside the code's, and a copy of the code repository's history, read for the reports and the commits alone. It runs nothing of the code. | The same records, in a repository of its own beside the code's, and the same copy of the history. It keeps no working copy of the code and runs none of it. |

**Local auto** takes on trust that the failing check seen before a row's code is the row's promise: the one who asks for the run
judges that, and records it for the grader to read. It takes on trust that the builder and the test author were kept apart, which
the commit checks see only through the role each commit declares; and it takes the grader's verdict as the grader gives it. Breaks
are written for some rows, not all.

**GitHub auto** takes on trust that DevAgent's reports ran what they say, at the commit they name: ViD reads reports, never the
code. It takes on trust that the builder left the tests alone, a check DevAgent makes itself, and that each break makes only its
row's fail-if true, for ViD sees what the break did to the tests, not the break. Of the grade and the sort it checks only that
they are there and well formed.

**GitHub manual** takes on trust your team's results, whoever made them, and your team's own rules: the test author is never the
builder, and no builder weakens a test. Failing-first runs and breaks are read only when given. ViD's review reads the changes of
the merged pull requests and runs nothing, so what it cannot see proves nothing and breaks nothing.
