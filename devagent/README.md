# DevAgent, ViD's own dev side

**What it is.** DevAgent's side of ticket mode, shipped with ViD: ViD's own dev side, for a project with no outside dev team. It works the tickets ViD publishes on a code repository: its agents write the tests and the code, run them, report the results on `vid-results/*` branches, and merge a pull request once ViD's decision says `ticket: accepted`. ViD and this side meet only on the repository, in the forms of `docs/RESULTS-FORMAT.md`.

- `dev-manager/dm.sh`: the loop, and the one script a person runs.
- `agents/`: the roles it starts, each a fresh agent: a `claude -p` of its own, or a helper of DevAgent's conversation (below).
- `test-manager/`: how the tests are set up and run, in Docker.
- `deployer/deploy.sh`: the deploys ViD's okays ask for.

**Two ways its agents run,** by the job note's `agents:` line (PARALLEL-DEVAGENTS §15):
- **`agents: conversation`, the default:** DevAgent's own Claude Code conversation is its dev manager, one pass at a time, and runs each agent as a fresh helper, whose work you see there. It needs no sign-in of the `claude` command, but the conversation must stay open: closing it stops DevAgent until it is opened again. There is no loop: `up` refuses. The plugin's Stop hook keeps such a conversation going: while its work folder's `live.txt` says working or waiting, and its last `next` or `check` ended in neither an `end` line nor a `missing:` stop, the end of a turn is blocked with the wait to run again, `dm.sh next --wait`.
- **`agents: command`, the command line, the other choice:** each agent is a `claude -p` of its own, started by DevAgent's loop, which runs on its own, apart from any conversation. It needs the `claude` command signed in.

With no `agents:` line, `/vid:vid-devagent` asks once, recommending the conversation, the default, whatever the `claude` command's sign-in, and writes the answer in the note; `dm.sh` alone reads such a note as `agents: command`. So `dm.sh up` from a terminal needs `agents: command` in the note, written there before `up`: once the conversation has written the default there, `up` refuses it.

**What it needs.**
- With `agents: command`, `claude` on the PATH, signed in. Every agent runs on the job note's `model:`, or on the default `dev-manager/dm.sh` names when it has none.
- `gh`, signed in with write access to the code repository.
- Docker, running.
- git.
- A ViD project in ticket mode whose run is going: `/vid:vid-run` publishes the tickets and decides on what this side returns.
- The work folder on the machine's own disk, outside any synced folder: a push from a synced folder can fail. On Windows, DevAgent runs inside WSL, not through `wsl.exe` calls from Windows: a run that one such call starts ends with it.
- A work folder outside that project, holding a job note. The note's head is `key: value` lines: `repo:` (owner/name), `labels-prefix:`, `work:` (the work folder), `time-limit:` (the loop's seconds), `agent-time-limit:` (one agent's seconds), `agent-turn-limit:` (one agent's turns), `agents:` (`conversation` or `command`) and, if another model is wanted, `model:`. The head of `dev-manager/dm.sh` describes each.

**Where its deploys end.** DevAgent deploys staging and production to the project's chosen host, the one its hosting names: its deployer (`devagent/agents/deployer.md`) sets the host up through the host's own command-line tool, which you log in yourself, and `deployer/deploy.sh` deploys there. The rehearsal is a sealed copy on this machine. Local copies of staging and production, with `deploy: local` in the job note, are for a test alone. A hosted deploy also needs `curl`. Where the hosting says `infrastructure: provided`, the team's own infrastructure code owns the base: DevAgent creates nothing there, checks before each deploy that the base is all there by the dev setup record's `resources:` command, and releases through the team's own command. A staging or production reachable only inside the team's private network needs DevAgent to run on a machine inside that network, and ViD's stage-end walk needs the machine ViD runs on to reach it (for example through the network's VPN); there the record's `ready:` command, the host's own readiness wait, says when a release is up. When a hosted address gives DevAgent's machine no answer, its deployer stops on the okay with a question naming the address, as for a missing resource, rather than passing the deploy.

**An example job note** with working values is `job-note.example`, beside this file: copy it, fill in your repository and work folder, and save it outside the work folder and the project. It is for a project with no DevAgent registry.

**Several DevAgents, by name** (PARALLEL-DEVAGENTS). In GitHub auto, ViD's plan setup can name several DevAgents, each with its lanes and its engineer, one of them doing the stage work. ViD keeps them on the code repository's registry issue, `ViD: the DevAgent registry`; `manifest.example`, beside this file, is an example of its body. Each DevAgent then starts from the repository and its name, with no job note: the default, `/vid:vid-devagent <owner/repo> <name>` in a conversation opened in its own work folder; or, the other choice, the command line, `sh <plugin>/devagent/dev-manager/dm.sh check <owner/repo> <name>` and then `up <owner/repo> <name>` from a terminal in that folder, which needs `agents: command` in that folder's saved answer, the `agents:` line of `dm-note.txt` (made with that line alone when there is none), written there before `up` (`down <owner/repo> <name>` stops it). `/vid:vid-run` prints each line. DevAgent writes its note, `dm-note.txt` in the work folder, from its name's line on the registry issue and reads that line again at each pass; a change there reaches the agents started after it, never one already running, nor the loop's own time limit. It waits while no registry issue holds its name, says once there that it has started, and works only what carries its name: the issues labelled `<prefix>dev-<token>` (the token is the name in lower case, other characters made `-`) and those it marked first. A name the owner drops finishes the work it marked, then signs off on the registry issue and stops. Its notes are on `vid-dev/notes-<token>`, its stopped reports `vid-results/stopped-<token>-<k>`. A job note's start, where a registry issue exists, ends at once and says so. While the code repository has no `main`, DevAgent pushes nothing to it.

**What ViD says to it.** Everything ViD needs this side to know or do reaches it on the code repository, in a form `dm.sh next` reads, so nobody passes a word on by hand:
- **A message,** a comment begun `vid: tell <k> — go`, `— do` or `— note`, on the issue it is about, or on the DevAgent's board, one standing issue labelled `<prefix>board`, when it is about no open issue. DevAgent replies `DM: taken "<that line>"`, and, for a `do`, `DM: done "<that line>"` once it is done; what it cannot do, it asks about in a `Question: vid: tell <k> — …`. In a conversation it also says each message to you.
- **An answer** to any `Question:` of its, a comment begun `RM:`, which it takes by the same reply.
- **A task ticket,** for work that ends in a commit and that no row asks for, such as a fix of a deploy script. It is built, tested, graded, decided and merged as any ticket. A deploy that failed on the release's own scripts is reported `change: tooling` (`deploy.sh … --product-change tooling`), and ViD answers it with such a ticket.

These came with the registry's `devagent-form: 2`: a named DevAgent whose plugin reads form 1 alone stops, and says to update ViD's plugin on its machine.

**Limits, stated.**
- During the switch from a job note to the registry, the stage work's DevAgent keeps its work folder: its first save under its name carries its notes from that folder, and the old `vid-dev/notes` branch is not read for it.
- One name, one live copy. A named start (`here`, `up`) is refused while the name's notes say another work folder's copy of it is working or waiting, naming when that copy last saved; once that copy is stopped, or its machine is gone, its engineer starts it again with their own words as a third argument (`dm.sh here <owner/repo> <name> "<words>"`), which the notes record. Each work folder has an id of its own, made at random, in `live.txt`; the file that keeps it, `dm-folder-id`, never goes to the notes. While the code repository has no `main`, the first save after it claims the name.
- A lane moved to another DevAgent starts without the lists its first holder kept (the dev setup's `stand-in:` lines and `known-limits.txt`).
- Each pass reads at most the 1000 newest open issues of the code repository, as ViD's own read does; while 1000 or more are open, a name the owner drops does not sign off, since an issue past them may hold its mark.
- An issue's marks are read from its first 100 comments: an issue whose first claim comes after its 100th comment is listed by no DevAgent, and a dropped name that holds one does not sign off. A ticket is claimed minutes after it is published, so this does not arise in practice.

**Access** (words only; nothing here sets it): the DevAgents run on machine accounts, one machine account per DevAgent; `main` protected. The engineers (ENGINEERS-WATCH EW-5): their accounts take the triage role on the code repository (open, comment on and label issues; no push, no `vid-results/*` branch), read access to the spec repository where it is another, and nothing of ViD's state repository. They comment on ViD's tickets, pull requests and okays only with an `EN: decision` on an open ticket of their own DevAgent; every other word goes on watch issues. Their agents instruct only their own DevAgent, only for what is the dev side's to decide, always recorded on GitHub; never staging, production or production data. Anyone with read access reads the notes branches: they show the dev setup's `host:` line, the addresses, and the sign-in roles and pages of staging and production, never a password.

**Its notes** (ENGINEERS-WATCH EW-7). DevAgent saves its own records on the code repository's notes branch, at each tick of a pass, at its end and at a stop, so a lost work folder comes back: `dm-note.txt`, `dm-registry.txt`, `dev-setup.txt` (less its `host-login:`, `deploy:`, `production-logs:`, `resources:` and `ready:` lines, which stay in the work folder alone: the deployer writes them again before each deploy), `agents.txt`, `tickets/`, `known-limits.txt`, the newest part of `dm-report.txt` (its last lines, under 1 MB), and the deployer's state, `production/`, `staging/` and `rehearsal/` with their markers (`live`, `down`, `hosted`) and, of the instance folders those name, `commit`, `prev`, `backup`, `addr` and `port`. Nothing else is ever committed: no checkout, data, backup, dump or log. Each save is made on the notes branch as GitHub holds it, so a refused save never comes back in a later one. A listed file over 1 MB is left out of that save. A save refused, or that left a file out, is said once on the open ticket the pass works, `vid: notes not saved <token> — <the reason>` (`-` for a DevAgent with no name), and the next whole save says `vid: notes saved <token>` on each ticket told.

**What it alone knows, posted** (BL2-1). Two more records on the notes branch say what DevAgent keeps only on this machine, so ViD and the engineers read it from GitHub:
- `live.txt`, rewritten whole: whether DevAgent is working, waiting or stopped, and since when (a stop with its words), and the work folder's id; each agent alive now, by role, ticket and start; and each test run going now, by its run folder, its ask and its start. Under a stop it lists nothing going.
- `runs.txt`, a line added once for each test run that ended: its run folder, ask, report (or `-`), start, end, seconds and exit, or `gone` for a run whose process died with no end. Past 2,000 runs the oldest are folded into its first line, `before <count> <seconds>`, so the total stays whole. Each run's own record, `run.txt` in its run folder, written by `test-manager/run.sh`, is where these come from; a run folder with none (made before, or a grade's) is never posted.

They are worked out at every tick of the loop and at every step of a conversation (`next`, `start`, `mark`, `done`, `take`, `stopped`), and in a conversation also at a test run's start and end; the notes are saved when either changed, and not while nothing does.

**How to start it.** In GitHub auto, `/vid:vid-run` prints this project's job note, filled in, and the lines below with the
plugin's real folder. Make the work folder, and save the note where it says. Then start DevAgent in one of two ways.

**In a conversation of its own, the default.** Open a new Claude Code conversation in the work folder and type
`/vid:vid-devagent <job note>`. It asks the `agents:` way when the note has none, recommending the conversation, checks what DevAgent needs, and starts it. Say "stop" there to stop DevAgent.
- With the default, `agents: conversation`, the conversation runs `dm.sh check` and `dm.sh here` once, then works each pass itself, reading
  `devagent/agents/dev-manager.md` afresh each time; each agent is a helper it runs in the foreground, whose final message it writes as the hand-back
  before `dm.sh done`. Closing the conversation stops DevAgent until the conversation is opened again; `/vid:vid-devagent` again in the work
  folder picks up where it stopped.
- With the command line, `agents: command`, it starts the loop and shows each pass as it ends, in three lines: which ticket, what the dev manager did, and the report it
  pushed. A stop shows as soon as the loop writes it. With the command line, closing the conversation, or quitting Claude Code, ends only the view: DevAgent runs on,
  as after `up` from a terminal. Typing `/vid:vid-devagent` again in the work folder follows the running loop, or starts one if none runs,
  picking up where it stopped.
- A word you type while the conversation waits is read when its wait ends, within 9 minutes. Esc ends only the wait, never DevAgent.
- A permission prompt for the wait pauses only the view.
- The conversation's own turns run on your session's model; they only follow. DevAgent's agents run on the note's `model:`.

**The other choice, the command line, for a run with no conversation to watch it,** in the background. It needs `agents: command` in the job note: write that line at the note's end before `up`. From any terminal:

```
sh <plugin>/devagent/dev-manager/dm.sh check <job note>
sh <plugin>/devagent/dev-manager/dm.sh up <job note>
```

`check` names each thing above that is missing, one line each, and ends `ready`; it starts nothing and runs no model. `up` runs the check, then starts the loop in the background, apart from the terminal and any session that started it, and returns at once. Its output goes to `dm-loop.log` in the work folder. Once a minute the loop reads the repository and starts a fresh agent for each piece of work it finds. `sh <plugin>/devagent/dev-manager/dm.sh list`, run in the work folder, shows what is alive; `dm.sh used` the time and turns so far.

**How to share its run.** To send DevAgent's run to someone, redacted, shown to you first and sent only on your "send" to a private repository of your own (or kept as a file), type `/vid:vid-share devagent '<work folder>'` in a Claude Code conversation: it is ViD's one share skill, with a section for DevAgent's side. The bundle goes in the work folder's `shares/`, which DevAgent's notes never save; its clones, checkouts, caches and the product's data and dumps are left out. In the conversation way, while DevAgent works or waits, open that conversation in another folder, or share after "stop".

**How to stop it.** `sh <plugin>/devagent/dev-manager/dm.sh down <job note>`. It writes the stop file, `dm-stop` in the work folder, and waits up to two minutes for the loop to end: at its next minute the loop stops its agents and itself, and writes why in `dm-report.txt`. The loop also stops by itself at the note's time limit; with nothing to do it stays, and reads the repository every 5 minutes. Every stop is also said where ViD reads it: a stopped report, and a `vid: stopped` comment on each issue it holds work for. An agent past its own time limit is stopped by the loop. `up` again picks up where it stopped: its state is on the repository and in the work folder.
