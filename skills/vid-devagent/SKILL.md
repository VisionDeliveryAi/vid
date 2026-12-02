---
name: vid-devagent
description: Start ViD's own DevAgent, the dev side of GitHub auto, in a Claude Code conversation of its own — by default its agents run in the conversation itself, which is then the dev manager, one pass at a time, and shows each agent's work; the other choice, the command line, runs them through the claude command, its loop running apart from the conversation, which follows each pass in plain words as it ends and a stop as soon as it is written. Typed in a new conversation opened in DevAgent's work folder, with the code repository and the DevAgent's name where ViD keeps a DevAgent registry, else with the job note's path. Use when the user says "vid devagent", "start DevAgent here", or types /vid:vid-devagent <owner/repo> <name> or /vid:vid-devagent <job note>.
---

# /vid:vid-devagent <owner/repo> <name>, or <job note>

**Two starts** (PARALLEL-DEVAGENTS §3). Where ViD keeps a DevAgent registry, each DevAgent has a name, and its start is `/vid:vid-devagent <owner/repo> <name>`, typed in its own work folder: an empty folder, or its own old one. Its note is that folder's `dm-note.txt`, which DevAgent writes from the name's line on the registry issue and reads again at each pass; it waits for that issue when there is none yet, and says once on it that it has started. Otherwise the start is a job note's path, as before. Below, `<the start>` is the repository and the name, each quoted as given, or `"<the note>"`, the job note's path, quoted as given.

DevAgent's agents run in one of two ways, by the job note's `agents:` line (0.26.11.1.3, R5; PD §15):
- **`agents: conversation` (the default):** no `claude` sign-in is needed. This conversation is DevAgent's dev manager, one pass at a time, and each agent is a fresh helper it runs, whose work the user sees here. There is no loop.
- **`agents: command` (the command line, the other choice):** each agent is a `claude -p` of its own, which needs the `claude` command signed in. DevAgent is then its loop, which this conversation starts and never replaces: the loop's passes, limits, checks and stops are its own, and each pass is a fresh dev manager the loop starts. This conversation only shows them, each pass in three lines. The loop can also be started from a terminal with `dm.sh up`, which needs `agents: command` written in the note first.

Every command here is one of DevAgent's own, run on DevAgent's script in the plugin, with `<the start>` as above. Run no other script. The user sees your text alone, never what a command prints: what this file or the dev manager file has you say or show is your text in the chat before the next command. With `agents: command`, read no file but the job note's head and what those commands print, and write nothing but the note's `agents:` line (for a named start, the work folder's `dm-note.txt`).

## Before anything

1. **The start.** Nothing given: ask in one line for the repository and the name (or, with no registry, the job note) and stop. A job note: read its `work:` line; when this conversation's folder is not that work folder, say so in one line, with the line to open the right one: `cd '<work>' && claude`, then `/vid:vid-devagent '<the note>'`. Stop. A repository and a name: this conversation's folder is the work folder; run `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" check <the start>` first, which brings a lost folder's notes back and prints the folder's `agents:` line (`not set` when it has none), and read the mode from that line.
2. **The mode.** When the note's head has `agents: conversation` or `agents: command`: ask nothing, and go on in that way. When it has neither, ask once, in one line, how DevAgent's agents should run, and recommend `conversation` whatever `claude`'s sign-in (PD §15): in this conversation, where you see each agent's work (the default), with no sign-in needed but this conversation kept open; or the command line, through the claude command, its loop running apart from this conversation, which shows each pass in three lines (it needs `claude` signed in, which `dm.sh check` checks). Write the answer as one line at the end of the note, `agents: conversation` or `agents: command`, the one line this conversation writes there, so the question is never asked again for this note; for a named start, at the end of the work folder's `dm-note.txt` (made with that line alone when there is none). It is saved with DevAgent's notes, so it comes back with a lost folder.
3. **Say once, in one short block**, before the first command:
   - With the default, `agents: conversation`, this conversation is DevAgent: closing it stops DevAgent until the conversation is opened again, in this folder, with `/vid:vid-devagent` and the note. It picks up where it stopped: its state is on the repository and in the work folder.
   - With the command line, `agents: command`, closing this conversation, or quitting Claude Code, ends only this view: DevAgent runs on this machine, in its own process. Stop it by saying "stop" here, or from any terminal with the down line `/vid:vid-run` printed. Typing `/vid:vid-devagent` again in this folder follows the running loop, or starts one if none runs; it picks up where it stopped.
   - A word typed while this conversation waits is read when the wait ends, within 9 minutes. Pressing Esc ends only the wait.
   - This conversation's turns run on whatever model this session uses. DevAgent's agents run on the note's `model:`.
   - For a named start: until a registry issue holds this name, DevAgent waits for it, looking again each minute; it says once on that issue that it has started. Its limits and model are the registry's, read at each pass: a change reaches the agents started after it, never one already running.

## With `agents: command`: start, or follow what runs

4. `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" follow`, in the work folder, before anything is started: it prints whether a loop lives and `mark: …`. Keep the mark, so nothing the loop writes from here on is missed, a stop at its very start included. When its first line is `loop: alive, pid <p>`, a loop runs already: say so in one line, start nothing, and go to 6. (`sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" list` shows more, if the user asks what runs.)
5. Otherwise `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" check <the start>`. Show what it printed. On `missing:` lines, say each in plain words and stop: nothing is started. A `waiting:` line is no stop: say it once. On `ready`, `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" up <the start>`, and show its one line.

### Follow

6. Then, from the mark kept at 4, again and again, in the foreground with the Bash tool's timeout at 600000: `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" follow <the mark>`. It waits with no model and returns at once when a pass ends or the loop writes a stop, and otherwise within 9 minutes with `nothing new`. A permission prompt for the wait pauses only this view, and Esc ends only the wait, never DevAgent. Each time:
   - **Each `pass <id> ended: …` block, or `pass <id> cut off by the stop: …`:** say it in plain words, in at most three lines: which ticket, what the dev manager did (its hand-back's lines, shortened), and the report it pushed, or that it pushed none.
   - **Each `stop: …` line:** say it at once, word for word. It is the loop's own stop, the one ViD hears about.
   - **Each `vid-silent: …` line** (FB-7 B4)**:** say its words after the time, at once, and wait again. It is no stop.
   - **Each `unlabelled: …` line:** (FP-P4 §9) say its words after the time, at once, and wait again. It is no stop: the loop writes it once while it stands.
   - **`nothing new …`:** say nothing, and wait again.
   - **`loop: not running`:** say that DevAgent has stopped, with the stop's words if they were shown (a `stop:` line, or the `last words of its log:` line under it), and that `/vid:vid-devagent` again in this folder starts it. Then stop following.
   - Keep the new `mark:` for the next wait.
   - **`and more passes: …` or `and more stops: …`:** the call held some back at its cap. Call again at once, from the new mark: it returns at once with the rest. `loop: not running` comes only once nothing is held back.
   - A wait that ends without its lines (Esc, a refused permission, a timeout): say so in one line and wait again from the last mark you kept.

### Stop

7. On the user's word "stop", or "stop DevAgent": `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" down <the start>`, show what it printed in one line, and stop following. Any other message: answer it in one line, then wait again.

## With `agents: conversation`: this conversation is the dev manager

8. `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" check <the start>`. Show what it printed. On `missing:` lines, say each in plain words and stop. A `waiting:` line is no stop: say it once. On `ready`, once: `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" here <the start>`. It sets the work folder up, and shows when it gave the folder a compaction point: say that line once. It prints a `DM_WORK=…` line: put that line before every later command of DevAgent's that this conversation runs, the dev manager file's included.
9. **Each pass:** read `${CLAUDE_PLUGIN_ROOT}/devagent/agents/dev-manager.md` whole, afresh, as a fresh dev manager would, and do one pass as it says, from its `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" next`. What it says a dev manager writes (job notes, records, comments, the report) this conversation writes.
10. **Each agent it starts:** `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" start <role> <job note> <clone>` starts nothing. It prints the agent's id, the prompt, the model, the limits and the hand-back path.
   - Run that prompt as a fresh helper, on that model, in the foreground, and wait for it to end. Past the limits it printed, stop it.
   - Write the helper's final message, whole, to the hand-back path; a helper stopped, or ended with no final message, leaves it empty.
   - Then `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" done <id> <the seconds it ran>`, and go on as the dev manager file says: the hand-back, a line in the record, then `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" take <id>`.
11. **A pass ended,** where the dev manager file ends one: say it in at most three lines: which ticket, what was done, and the report pushed, or none; a `vid-silent` line in the dev manager file's words, once while it stands. Then the next pass. When `next` calls for nothing, say so once, then wait in the foreground, with the Bash tool's timeout at 600000, by `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" next --wait`, again and again, with no word between but one its lines call for: it reads `next` each minute and returns at the first line that calls for work, which is the next pass, at a `vid-silent` line not said yet, or within 9 minutes. Past the note's `time-limit:`, `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" stopped "the time limit: <its seconds>s"`, which says the stop where ViD reads it; show what it printed, and say so (FB-7 B5). For a named start, the time limit is the one `dm-note.txt` had when this conversation began.
   - **`wait registry`:** no registry issue holds this name yet: say so once, then wait as for nothing to do.
   - **`quiet <n>`:** (FP-P4 §6) ViD has heard no sign of DevAgent on #<n> for its quiet hours. It calls for work: the next pass answers it as the dev manager file says, with a `DM: awake — …` comment there.
   - **`unlabelled <k>`:** (FP-P4 §9) after `none`: nothing to do. Say once, while it stands, in the dev manager file's words: `<k>` tickets carry no DevAgent's label, ViD labels them from its running /vid run, which may not be running. Then wait as for nothing to do.
   - **`stop <why>`:** say it word for word, run `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" stopped "<why>"`, show what it printed, and say that DevAgent is stopped.
   - **`end <why>`:** say it word for word, and say that DevAgent ends here: the registry no longer holds this name, it has signed off, or this project starts its DevAgents by name. Run nothing more.
12. On the user's word "stop", or "stop DevAgent": let a helper that runs hand back and run `done` for it, end the pass as the dev manager file ends one, run `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" stopped "the user's stop"`, show what it printed, and say that DevAgent is stopped until `/vid:vid-devagent` is typed again in this folder. Any other message: answer it in one line, then go on.

## Never

- With `agents: command`: start an agent, a run or a loop yourself but through `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" up <the start>`; stop anything but through `sh "${CLAUDE_PLUGIN_ROOT}/devagent/dev-manager/dm.sh" down <the start>`; edit the job note, but for its `agents:` line, or any file of the work folder but that line of `dm-note.txt`; read the repository, the issues, or any record outside what these commands print; or change what a pass did.
- With `agents: conversation`: start an agent but by a helper run in the foreground on the prompt `start` printed; give a helper anything beyond that prompt; or write a hand-back other than the helper's own final message.
- With a name: start it in a second folder, or on another computer, while it still runs where it ran: a name is not a machine. Restart it elsewhere only once its engineer has stopped the old one, or knows that machine is gone.
