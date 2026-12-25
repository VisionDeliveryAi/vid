# A task ticket

Work that needs a commit to the code repository and that no test of the inventory asks for goes to the dev side as a task, never as a message and never through the owner. In GitHub auto you issue it yourself, and the owner sees it on their list under Waiting; in GitHub manual show them the file's words first; it goes on their own words alone.

1. Write `.vid/tw/tasks/<key>.md`, `<key>` the next `t<j>` (no file of that name yet), in plain words:

```
task: <what is needed, one line, as an order: Make the deploy finish its second step>
serves: #<issue> | stage <N> | none
why:
> <the evidence, quoted: a report's line, the dev side's own words>
done when:
- <an outcome a reader of the report can check, one a line>
```

   `tooling: yes` on a line of its own after `serves:` when it mends what deploys or runs the product, not the product. Say what is needed and how it will be seen done, never how in code: no code, test, file's path or command outside the quoted lines, and nothing that points into ViD's records. Each done-when line is one a test can show; it becomes a row of the ticket, `TASK-<j>-<i>`.
2. `sh checks/github.sh tw-hand task <key>`. It goes to `--to <token>`'s DevAgent when you name one, else to the one that holds the issue it serves, else to the stage holder. It asks neither a step's admission nor the plan's ratification, and takes no place of `open-tickets:`. `held <key>: …`: the one unnamed DevAgent has not shown yet that it reads messages; a note told it that a task is coming, and `round.sh step` publishes it, `published <n>`, once that is read. Nothing more is yours.
3. ViD decides it as every ticket, from reports: each done-when line and each regression row passing (while its stage's full run is still to come, the older rows it does not run stand under `## Left to the closes`), the grade's findings sorted, the pull request's Decisions there. Its merge closes it, and the owner's list says so once.

It changes when its file changed: edit the file, then `tw-hand amend <n>`, refused while the file is as it was last written. Each done-when line it adds or changes needs results sent after it, and starts anew when it was held. It is dropped by `tw-hand withdraw <n>`. `due` never names it. **A pull request that asks while its first line names an issue that is no ticket** (an okay, a run, a grade, a board) needs nothing from you in GitHub auto: `round.sh step` issues one task for its work, `published <n>`, and tells the dev side on it which first line to write, `told <k> #<n>`.
