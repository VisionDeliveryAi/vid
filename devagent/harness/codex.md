# DevAgent in a Codex conversation

DevAgent's files are written for Claude Code. They hold on Codex as they are, read this way:

- **The plugin's folder.** `${CLAUDE_PLUGIN_ROOT}` is the folder that holds `devagent/`, two above this file. Your shell does not set it: write its absolute path, quoted.
- **`/vid:vid-devagent`** is typed `$vid:vid-devagent` here. "The Claude Code conversation" is this one, and `claude` in a line that opens it is the line `dm.sh here` prints.
- **The mode is never asked.** `agents: conversation` is the one way here. Where the note has no `agents:` line, write that one at its end, say so in a line, and go on; a named start's `dm.sh here` writes it itself.
- **Full access.** DevAgent commits, reaches GitHub and runs Docker, so this conversation runs with full access, on a machine meant for it. `dm.sh check` says when it does not.
- **A fresh helper (the Agent tool)** is a spawned agent: the prompt `dm.sh start` printed, whole and alone, none of this conversation's history, on the model and at the effort it printed, both given exactly. Wait until it ends; its last message is the hand-back. Two helpers "in one message" are two spawned before you wait. Close each one once its hand-back is written.
- **A command in the foreground (the Bash tool's timeout at 600000)** is one you keep polling, with the longest wait you may give, until it exits. Never end your turn, nor start it again, while it runs.
- **The Write tool** is your own way to write a file, never a shell string.
- **Reading a file whole:** output is cut when it is long. Read in windows of at most 200 lines, to the last line.
- **A role that only judges** (test analyst, test reader, stage grader, second reviewer) edits no tracked file, and Codex does not hold it to that. Run `git status --porcelain --untracked-files=no` in its clone after it ends: anything there, and its hand-back is not used, and you say so.
- **Work it declined.** Compare each hand-back with what its job note asked, row by row. A row left out is asked about, as any question of yours, never passed over.
- **One conversation a work folder.** `dm.sh here` refuses a second conversation in the same folder by what Claude Code says of its own process, which Codex
  does not give: here nothing stops a second one. Before the start, ask the user to close any other conversation opened in this folder.
- **The end of a turn.** The plugin's Stop hook keeps this conversation going while there is work, once the user has trusted it: in the Codex app, Settings, Hooks, Vid; in a terminal, `/hooks`. Each update of the plugin needs that trust again, whichever of its files changed: until then Codex runs no block and shows no question, and this conversation stops at its first turn's end. Say both once at the start.
