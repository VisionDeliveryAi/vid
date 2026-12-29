# ViD in GitHub auto mode: the hands-on tutorial

For a product manager, or an engineer with an interest in the product. You take a small practice product from one paragraph to an approved spec, have it built through GitHub by ViD's own DevAgent, read the tickets as they are worked, answer what reaches you, and end with the product running on the host you chose. You type into two Claude Code conversations and, now and then, a terminal. You read no code.

This is ViD's *GitHub auto* mode: ViD builds your product through GitHub. Every piece of work is a ticket and a pull request you can read, nothing merges without ViD's acceptance, and ViD's own DevAgent, the dev side that ships with ViD, does the building. The companion document, *ViD in GitHub auto mode: an overview*, explains what each thing is and why. This one is what you type. Read the overview first, or keep it open beside this.

---

## What you will do

**The practice product is JobDigest search,** the same one as in the local auto tutorial: one page where a visitor types words and sees the jobs whose titles contain them all. If you have done that tutorial, the first part here will be familiar, and you can compare the two modes on one product.

**At the end you will have:**

1. An approved spec of three requirements.
2. A plan in steps, approved by you.
3. Four private repositories on GitHub: one for the code, one where the spec lives, one with the spec's published copy, which the dev side reads, and one for ViD's own records.
4. ViD's DevAgent started, followed and stopped by your own hand.
5. Read a ticket and a decision on GitHub.
6. Answered numbered questions and ruled on findings.
7. Closed a stage, and said yes to the release.
8. The product running on the host you chose.

**The lab folder,** `github-auto-lab/`, beside this file, holds the paragraph you start from (`seed.md`), the prepared answers for the spec (`answers.md`), and, in its `README.md`, the DevAgent's line on the registry issue, read line by line, and the job note of a project that names no DevAgents.

**How this tutorial was made. Read this before you start.** This tutorial has not been walked from end to end. Nobody has yet taken JobDigest search through GitHub auto. Every stop is written from one of three sources, and says which:

- **ViD's own words.** What a command prints is quoted from ViD's scripts and instructions.
- **The local auto run.** Part 1, the spec, was done once on this product, in local auto mode. The spec is written the same way in every mode.
- **Recorded runs of other products.** A *small recorded run*: a small product with a confirmation email and a daily email, built by ViD's own dev side on real GitHub through two stages, to a live copy on the same machine. A *larger recorded run*: a larger product's first two steps. Times and examples from them are marked, and are not promises for this product.

Where no recorded run shows a step, the stop says so in a line that begins *Not seen in a recorded run*. Expect to meet things this text does not describe. The last table, *When something does not go as written*, is there for that.

![The seventeen stops of the tutorial, and which seat each is done from](img/auto-path.svg)

---

## Before you start

### What you need

- **Claude Code,** signed in, with ViD installed (the two lines below this list, typed inside Claude Code). By default the dev side's agents run in a Claude Code conversation of its own; only the command line, the other choice, also needs the `claude` command on your path and signed in. Stop 7 checks it.
- **git,** and the **GitHub command line,** `gh`, signed in (`gh auth login`; with HTTPS also `gh auth setup-git`) to an account where you may create four private repositories.
- **Docker,** installed and running. The dev side will not start without it, and normally runs the tests in it.
- **A browser installed on the machine.** ViD's walker drives it at stop 13 and installs nothing itself. In the small recorded run it drove Google Chrome.
- **On a PC:** WSL2, the Linux layer for Windows, with Docker Desktop's WSL2 integration switched on for it. Do everything inside it. Native Windows is not supported.

```
/plugin marketplace add VisionDeliveryAi/vid
/plugin install vid@vid
```

### Three seats

| Seat | Who you are there | What runs in it |
|---|---|---|
| **The session** | The product's owner, talking to ViD | A Claude Code conversation, in the project folder |
| **The DevAgent conversation** | Whoever runs the dev side | A second Claude Code conversation, in the dev side's work folder. You start ViD's DevAgent here, follow it, and stop it |
| **The terminal** | Either | A plain shell. You look at GitHub with `gh`, and you make two folders |

ViD's session never sees the dev side, and the dev side never sees the session. Everything between them goes through GitHub.

### Names used in the commands

Set these once in the terminal. The two conversations are other places and do not have them.

```bash
export ACCOUNT=<your GitHub account>
export REPO=$ACCOUNT/jobdigest-search
export PROJECT=$HOME/jobdigest-search
```

`PROJECT` is the folder where ViD keeps the spec. One more, `T`, the first ticket's number, is set at stop 5, from what GitHub shows: the registry issue may come first and take number 1. The dev side's work folder is another folder, outside it; ViD proposes one at stop 5.

**One rule for the whole tutorial,** the same as in local auto: when ViD offers more or less, choose less.

---

## Part 1. From one paragraph to an approved spec

This part is the local auto tutorial's stops 1 to 9, unchanged. It is given here in short. Each sitting's full text, with the reasons, is in that tutorial; every answer is in `answers.md`.

**If you have already done the local auto tutorial,** do not reuse its folder. That folder now holds a build, and ViD's planner refuses a project whose build is recorded and not complete. Start again in a new, empty folder.

### Stop 1. An empty folder

*Terminal.* Make the folder and start Claude Code in it. This Claude Code session is *the session* from here on.

```bash
mkdir $PROJECT && cd $PROJECT && claude
```

*Session:*

```
/vid:vid-init
```

Every ViD command has this form. Type `/vid` to see the list. ViD checks that the folder is empty and asks you to describe the product.

### Stop 2. The spec, sitting by sitting

Give ViD the paragraph from `seed.md`, and say what it is:

```
Here is my brief. It is my demand, and I have no other document.

JobDigest search, the smallest thing that is useful. One page. A visitor types one or more words and sees the jobs whose titles contain every one of those words, as whole words, upper or lower case alike. Each job shows its title, its employer, its location and a link to the posting. When nothing matches, the page says so. The jobs come from a list that ships with the product. Nothing else: no accounts, no email, no saved searches, no feed to read, no admin screens, nothing stored about the visitor.
```

Then answer each sitting from `answers.md`. ViD's questions are written by a model, so yours will not match word for word. Where a question matches, give the prepared answer. Where it does not, choose the smaller of what ViD offers; when nothing is smaller, accept its recommendation.

| Sitting | What you do | In `answers.md` |
|---|---|---|
| The interview | Answer one batch of questions in one message. Choose less | Section 2 |
| First approval | Rule on the objections. Say *later* to what your paragraph did not ask for. **State the size: at most 3 requirements** | Section 3 |
| Second approval | Read each fail-if. Make one stronger | Section 4 |
| Third approval | Settle the one contradiction ViD brings back. Approve | Section 5 |
| Technical questions | You bring no design. "You pick." Hosting is not chosen yet | Section 6 |
| The test inventory | Answer two questions. Approve the rows | Section 7 |
| Housekeeping | Approve the tidy form of the spec | Section 8 |
| The stage cut | One stage, no stage 0 | Section 9 |

**One answer reads differently in this mode.** At the stage cut the prepared answer ends: *do not set up the test site or put anything on it on your own.* That sentence is about ViD's own deploy command, which local auto uses. GitHub auto does not read it. Here the dev side's deployer deploys the test site to the project's chosen host itself (stop 12), without asking. Give the answer as written; it does no harm.

**How to tell it worked.** ViD closes with these words:

> the spec is ratified; there is no code, no test harness and no written test yet …

and then names the two ways on: building it itself, which is local auto, or sending the code skeleton out as a first ticket. You take the second. **Do not type `/vid:vid-develop`:** a project is built one way or the other, and each command refuses a project the other has started.

In the local auto run this part took 59 minutes, ten typed messages, and gave 3 requirements and 59 rows. Your counts will be near those and not equal to them.

---

## Part 2. Four repositories, a plan, a run

### Stop 3. Start the run

*Session.* Use the session of Part 1, or start Claude Code again in the project folder:

```
/vid:vid-run
```

This is the one command of this part. No plan is approved yet, so the run plans first: stop 4 is that plan, and stop 5 the run going on after your approval. Nothing reaches GitHub before your approval.

You make no repository. ViD makes all four itself, private, at stop 5: the code repository, the spec repository, the spec's own home and the one for its own records, under the names you give at stop 4. You do not clone the code repository and you do not push to it. The dev side makes its first commit.

In the larger recorded run the code repository started empty in this way, and the dev side's first commit on it held. In the small recorded run the first commit was made by hand. *Not seen in a recorded run:* ViD making the code repository, and the plan as the run's first step; in both recorded runs the repository was made by hand, and the plan was a command of its own before the run.

### Stop 4. The plan

*Session,* the same: the run is planning.

**The setup questions.** Before it plans, ViD asks seven things, once. Answer in one message, with your account's name:

```
The code repository is <your account>/jobdigest-search, and the spec repository is separate: <your account>/jobdigest-search-spec. The spec itself lives in <your account>/jobdigest-search-vid-home. ViD's own records go in <your account>/jobdigest-search-vid-state. ViD's own DevAgent works the tickets: this is GitHub auto. One team, your default: devagent, the whole product, one person. One DevAgent, your default: jobdigest-search-a, every lane and the stage work, with me as its engineer. Steps by journey, your default.
```

| It asks | What your answer means |
|---|---|
| Where the code lives and the specs go | Two repositories. Neither exists yet; naming them is your yes for ViD to make them, private and empty, at stop 5 |
| Where the spec lives | A private repository that everyone who writes the spec can open: the spec itself, as you approve it. ViD's records about people are not in it. The spec repository beside it is the copy your dev side reads. *Not seen in a recorded run:* there the spec was kept with ViD's records |
| Where ViD's own records go | One more private repository, for your words, the plan and notes on people. Only you can open it, with whoever you add. *Not seen in a recorded run:* there the records were on a branch of the spec repository |
| The teams | One team named `devagent` |
| Who works the tickets | ViD's own DevAgent, which is GitHub auto, or an outside team's, which is GitHub manual. Your answer is what makes ViD print the dev side's start at stop 5 |
| The DevAgents | One, named `jobdigest-search-a`. ViD shows the token it makes from the name, which the DevAgent's label and marks on GitHub carry. It holds every lane and the stage work, and you are its engineer. Your answer is what makes ViD print its start line by name at stop 5 |
| The step size | Steps by journey, the default. The other choice is finer steps |

ViD then checks, read only, what it can reach on GitHub, and tells you what is not ready. It may say that the repositories cannot be reached. That is expected at this stop.

**The page.** ViD writes the plan and shows it as one page, or gives you the path of a file to open in your browser. It tells you in plain words what the plan holds: the stages, the steps, the rows in each, and anything it has flagged.

*Not seen in a recorded run for this product.* In the small recorded run a plan read: 3 stages, 4 steps, 34 tests. Yours has one stage. ViD aims at about 30 rows a step, so 59 rows will most likely come as the skeleton and two or three more steps. The planner is a model, and it plans afresh each time.

**Check two things before you approve:**

1. The first step is the skeleton: the thinnest working product and its test setup. Every other step builds on it.
2. The page shows no flag. A flag is something ViD's own check of the plan found; ViD does not record an approval while one stands.

If you want a change, say it in words, and ViD plans again.

**Approve.** Your words are recorded as the approval, so say what you mean:

```
Yes, I approve this plan as it stands on the page. Publish from it.
```

**How to tell it worked.** ViD answers in one line: the stages, steps and rows counted, and that the plan is approved. Then the same session goes on into the run, with nothing more typed.

### Stop 5. The run goes on

*Session,* the same, after your approval.

**This session stays open until the end.** It publishes tickets, reads what the dev side sends, decides, and brings you whatever only you can answer. At its start it does four things you will notice:

1. **It makes the four repositories,** private, puts the spec in its home, and publishes the spec in the spec repository.
2. **It may ask a numbered question,** `Q1`: may ViD set this project's compaction point, so that the long session summarises itself before it grows large. If you said yes to this at the housekeeping sitting of Part 1, it is not asked again. If it is asked, either answer is fine:

```
Q1: yes.
```

3. **It prints how to start the dev side.** The print begins: *DevAgent, ViD's own dev side, works this project's tickets (you answered GitHub auto) as the DevAgents of the registry, each by its name. You start each one; ViD starts nothing and does not wait for them.* Then comes the start of the one that does stage work, first and alone; with one DevAgent, it is the only one. A paragraph that begins *If DevAgent runs today on this computer, switch it to its name in the same folder* is for a DevAgent already run from a job note: skip it, but note the folder it names. Then the default, typed in a Claude Code conversation of its own *opened in that folder (or, if no DevAgent ran before, in an empty folder of its own)*: `/vid:vid-devagent <your account>/jobdigest-search 'jobdigest-search-a'`, the name quoted as printed. Last comes the other choice, the command line, `sh <the path>/dm.sh up <your account>/jobdigest-search 'jobdigest-search-a'`, which needs `agents: command` in the work folder first. The first line holds on any computer with ViD's plugin; the last carries the real path of your install, on this computer alone, so you copy and never type a path. Keep this print on screen, or copy it into a file: stops 6 and 7 use it.

   Until the DevAgent starts, at stop 7, ViD says once that `jobdigest-search-a` is registered but has not started, with its start line. Nothing is wrong.
4. **It publishes the first ticket.**

*Terminal.* Look:

```bash
gh issue list -R $REPO
```

**How to tell it worked.** There are two open issues: `ViD: the DevAgent registry`, labelled `registry`, which stop 6 reads; and the ticket, labelled `ticket`. Set `T` to the ticket's number, *terminal:* `export T=<its number>`. Once the DevAgent has declared itself, at stop 7, its tickets also carry the label with its name, `dev-jobdigest-search-a`. Look at the ticket:

```bash
gh issue view $T -R $REPO
```

It is long, and it begins with a header:

```
- number: <the ticket's number>
- kind: skeleton
- step: …
- stage: …
- plan: …
- base: none
- export: <a commit of the spec repository>
- rows: …
```

`base: none` means the code repository is empty. The ticket says so in words: *The code repository is empty: start main with your first commit, then work from it.* `export` is the version of the spec the ticket quotes. The rows are the ones your plan gave the skeleton.

In both recorded runs the first ticket was on GitHub three minutes after the run started. *Not seen in a recorded run:* the repositories being made from nothing (in the small recorded run the spec repository already existed), and the print of the start lines, which is quoted here from the script that prints it.

**Nothing happens to this ticket yet.** Nobody is there to work it. That is the next part. The run does not wait for the dev side: it goes on reading GitHub.

---

## Part 3. The dev side

ViD's DevAgent ships inside ViD, in a folder named `devagent/`. It is started on its own, by you. ViD has told you how, in the print of stop 5.

### Stop 6. Make the work folder, and find the registry issue

**The work folder.** The dev side needs a folder of its own, empty, outside your project folder. The print of stop 5 names one in its switch paragraph, beside your project folder: the project's name with `-devagent` added. *Terminal.* Make it:

```bash
mkdir -p <the work folder, as printed>
```

**The registry issue.** There is no job note to save. What the dev side needs to know, ViD keeps on the code repository, in the issue `ViD: the DevAgent registry`, which you saw at stop 5. *Terminal:*

```bash
gh issue list -R $REPO --label registry
gh issue view <its number> -R $REPO
```

Its body begins `vid: registry`, and has one `devagent:` line for each DevAgent. For this project it reads:

```
vid: registry
labels-prefix:
devagent-form: 2
devagent: jobdigest-search-a | token: jobdigest-search-a | engineer: <your account> | stage | time-limit: 604800 | agent-time-limit: 10800 | agent-turn-limit: 500
```

| Part | What it is |
|---|---|
| `labels-prefix:` | A prefix for ViD's labels. Yours has none |
| `devagent:` and `token:` | The DevAgent's name, and the token ViD made from it, which its label and its marks on GitHub carry |
| `engineer:` | Who keeps it running: you, by your answer at stop 4 |
| `stage` | This DevAgent does the stage work: the stage runs, the reviews and the deploys |
| `time-limit:` | The dev side stops itself this many seconds after its start, and warns an hour before. 604800 is seven days |
| `agent-time-limit:` | One agent is stopped after this many seconds. 10800 is three hours |
| `agent-turn-limit:` | One agent ends after this many turns |

Once the DevAgent has declared itself, at stop 7, a line `bare-marks: …` appears under `devagent-form:`: ViD's own bookkeeping, nothing for you.

The dev side reads its line at every pass. Nobody edits the issue by hand: to change a line, answer the setup's DevAgents question again, and ViD writes the issue. A new agent limit or model reaches the agents started after; a new `time-limit:` needs the dev side started again. A `model:` part appears only when you gave one; otherwise every agent runs on the dev side's own default.

**About the three numbers.** Each is a default you may change. The agent limit is generous on purpose, in ViD's own words: *an agent stopped twice at its limit leaves its ticket until the owner reopens it, so a low limit costs a ticket's wait, not a restart.* Leave the numbers as they are for this product.

An example of the registry issue's body ships with ViD: `devagent/manifest.example`. The lab's `README.md` reads the line part by part. A project that names no DevAgents is started from a job note instead, which ViD prints at stop 5; the lab's `README.md` reads that too.

*Not seen in a recorded run:* the registry issue. No recorded run shows it.

### Stop 7. Start ViD's DevAgent, in a conversation of its own

There are two ways to start the dev side. ViD prints both: this one first, the default; then the other choice, the command line.

**The first way, the default: a conversation you can follow.** Open a new Claude Code conversation in the work folder. *Terminal:*

```bash
cd <the work folder> && claude --model claude-opus-5-6 --effort medium
```

*The DevAgent conversation.* Type the line ViD printed, with your repository and the DevAgent's name:

```
/vid:vid-devagent <your account>/jobdigest-search 'jobdigest-search-a'
```

Open the conversation in the work folder and nowhere else: with a start by name, the folder the conversation is opened in becomes the DevAgent's work folder.

**What it does.** It asks once how the dev side's agents run, and recommends the default: in this conversation, where you see each agent's work. With the default, the conversation is the dev side: it checks what the dev side needs, then works each pass itself, each agent a helper you see at work. With the command line, the other choice, it checks, starts the dev side's loop, and then follows it for you: the loop runs in the background, apart from the conversation, reads the code repository once a minute and, when it finds work, starts a fresh agent for it. Either way the conversation shows each pass as it ends, in plain words: which ticket, what the dev side's manager did, and the report it pushed.

**How to tell it worked.** The conversation shows the check's last line, `ready`; with the command line, then the start's one line, `the loop runs, pid …`. The dev side then declares itself on the registry issue, once, with a comment `vid: devagent jobdigest-search-a | engineer: <your account>`. After that it shows each pass as it ends. The first pass claims the first ticket, `$T`. It takes only tickets carrying its label, `dev-jobdigest-search-a`, which ViD's run puts on them after it reads the declaration. Keep the run of stop 3 going in its own conversation.

**What to know about this conversation.** It says these things itself, in a short block at its start:

| What you do | What happens |
|---|---|
| Type `stop` | The dev side is stopped, and the conversation shows what the stop said. A word typed while it waits, or while an agent works, is read at once and answered. It changes nothing of the work: a wish belongs in ViD's own conversation |
| Press Esc | Only the waiting ends. The dev side runs on |
| Close the conversation, or quit Claude Code | With the default, the dev side stops until you open a conversation in the work folder again and type the command: it picks up where it stopped. With the command line, only the view ends: the dev side runs on. Stop it with `stop` here, or, in the work folder, with `dm.sh down` (stop 17) |
| Type the command again, in the work folder | With the default, it picks up where it stopped. With the command line, it follows the loop that is running; if none runs, it starts one, which picks up where the last one stopped |
| Answer a permission prompt late | With the default, the dev side waits for your answer. With the command line, only the view waits: the dev side runs on |

With the default, the conversation is the dev side, so open it on the model and the effort ViD printed, as above. With the command line, the conversation's own turns run on whatever model your Claude Code uses, and only follow. The agents run on the registry's model, or the dev side's own default, at medium effort.

**The second way, the other choice, the command line: in the background, with no conversation to watch it.** For a run you leave alone, write `agents: command` in the work folder's `dm-note.txt`, which this way needs: a file of that one line when there is none yet. Then, in the work folder, paste the background line ViD printed. *Terminal:*

```
cd <the work folder>
sh <where ViD is installed>/devagent/dev-manager/dm.sh up <your account>/jobdigest-search 'jobdigest-search-a'
```

It checks, starts the same loop, and returns at once with one line:

```
the loop runs, pid <a number>, its output in <the work folder>/dm-loop.log. Stop it with: sh <the path>/dm.sh down <your account>/jobdigest-search 'jobdigest-search-a', in <the work folder>
```

The background line starts the same loop as the conversation with the command line. Use one way. If you used the background line and want to watch after all, open the DevAgent conversation in the work folder and type the line: with `agents: command` in the folder, it follows the loop that is running.

**If something is missing,** nothing is started, in either way. Each thing is named, one line each, then a count such as `2 missing`:

| Line | What to do |
|---|---|
| `missing: claude on the PATH` | Install Claude Code's command line, or open a new terminal |
| `missing: claude signed in (claude auth status)` | Run `claude` once in a terminal and sign in |
| `unchecked: claude's sign-in, …` | Your `claude` cannot show its sign-in without a model turn. Not counted as missing. Make sure yourself that `claude` starts signed in |
| `missing: gh signed in (gh auth status)` | `gh auth login` |
| `missing: write access to <the repository> (gh gives …)` | The code repository you named at stop 4 is wrong, or not reachable with your sign-in |
| `missing: git reading <the repository> with this sign-in …` | `gh auth setup-git`, then again |
| `missing: Docker answering (docker info)` | Start Docker |
| `missing: the registry's model: for <the name>, the exact name a first message shows, as …` | The setup gave a short or mistyped model. Give the name the line gives, at the setup's DevAgents question |
| `missing: the work folder's agents:, conversation or command (not '…')` | The `agents:` line of `dm-note.txt` holds something else. Write `conversation` or `command` |
| `missing: a work folder outside ViD's records: …` | The conversation was opened inside the project folder. Open it in the work folder of stop 6, and type the line there |
| `waiting: no registry issue on … holds <the name> yet` | Not a stop: the dev side waits and looks again. ViD's run has not written the registry yet, or the name is mistyped: check it against the print |

Mend what is named and start again. To check without starting anything, at any time, in the work folder, *terminal:* `sh <where ViD is installed>/devagent/dev-manager/dm.sh check <your account>/jobdigest-search 'jobdigest-search-a'`. It names what is missing in the same words, and ends `ready` when nothing is.

*Not seen in a recorded run:* the conversation way is new, and no recorded run shows it. The background command, its check and its stop have been proved in ViD's own test cases, with fakes in place of the real tools; no recorded run shows them with real tools either. In the small recorded run the same loop was started by hand in another way; in the larger one the dev side ran as one long session. If the start does not behave as written here, the table at the end says what to look at.

---

## Part 4. Watching the work

From here the two sides work without you. Your part is to look, and to answer.

### Stop 8. The first ticket, on GitHub

*Terminal.* Look at the ticket and at the pull requests:

```bash
gh issue view $T -R $REPO --comments
gh pr list -R $REPO
```

The DevAgent conversation tells you each pass as it ends. GitHub shows the same work as it is recorded.

**What the dev side does, in the order you will see it on GitHub:**

| What appears | What it is |
|---|---|
| A comment `vid: claimed jobdigest-search-a`, with `by: DM` under it | The dev side's manager has taken the ticket |
| A first commit on `main`, then a branch `ticket-<the ticket's number>` | The empty repository is started, and the ticket's branch made |
| A draft pull request whose description begins `ticket: #<the ticket's number>` | Where the work will be |
| Comments that begin `Question:` | The dev side asks what the spec does not say, and names the value it will go on with |
| Comments that begin `RM:` | ViD answers a question from the spec |
| Branches named `vid-results/…` | Reports: one branch for each test run and each review. A decision may end with lines of the report: `again:`, a test that failed beside other test environments and was run once more by itself, and `kept:`, results taken from the report before, after a change to test files alone |
| A comment `vid: decide <a commit>`, with `by: MR` | The dev side asks ViD for its decision |
| A comment `vid: decision <that commit>`, then `ticket: accepted` or `ticket: not yet`, then a line for each row | ViD's decision |
| The pull request merged | Only after `ticket: accepted` for that exact commit |
| The issue closed | ViD records the merge and closes the ticket |

Every comment carries your GitHub name, because both sides use your sign-in. Tell them apart by their first lines: a `by:` line with two capital letters is a role of the dev side; `vid: decision` and `RM:` are ViD.

**If the decision reads `ticket: not yet`,** nothing is wrong. Each row short of accepted carries its reason. The dev side sends what is missing, or fixes what is named, and asks again. You do nothing, with two exceptions: a row that reads `held` or `question open` waits for you, and it is in your session as a numbered line (stop 9).

**How to tell it worked.** `gh pr list -R $REPO --state merged` shows the pull request, and `gh issue view $T -R $REPO` shows the ticket closed.

*Not seen in a recorded run with these exact words.* The records of the recorded runs give times and counts for a ticket, not its comments; the forms above are the ones the dev side's instructions and ViD's scripts use. In the small recorded run the skeleton ticket was published at 21:24, the dev side asked five questions by 21:41, opened its pull request at 21:46, and merged at 22:05, after ViD accepted it: 41 minutes. In the larger recorded run the first two steps took 2 hours 10 minutes and 3 hours 50 minutes from published to merged.

### Stop 9. Questions that reach you

*Session.* While a ticket is worked, numbered lines appear in ViD's session. Each stays until you answer it. Answer by the number, in your own message. You can answer several in one message.

ViD asks one question at a time, the one that holds up the most work first, and says how many more wait. "Show me all" gives the whole list. The recorded runs are older: where a page here shows several questions at once, you get them one by one.

**If you would rather not be asked,** say "decide for me". ViD then answers in your place until you tell it to stop, and still leaves to you what is a risk or changes the spec, a decision, a test or the plan. "What did you decide?" gives the numbered list; "not number 3" takes that answer back.

**A question from the dev side.** When the spec answers it, ViD answers on the ticket and you are not asked. A question that begins `Question: architecture —` is the exception: it is always yours, ViD never answers it, and its ticket does not merge until you have answered. When only you can say, it becomes a `Q` line, and the ticket gets this comment:

> RM: this question waits on the lead (Q2); go on with what it does not block.

"The lead" is you. Answer in your own words:

```
Q2: <your answer, in a sentence>
```

ViD posts your words on the ticket, as a comment that begins `RM:`. If your answer changes what a row says, ViD drafts the change to the spec, counts the rows it touches, and asks you once more, as a new `Q` line, before anything is written.

**A ticket's findings.** The reviewers of a ticket write down what they saw outside its rows. These come to you as one line for the ticket. For each finding you say one of four words:

| Word | Meaning |
|---|---|
| `fix` | It breaks something you asked for. ViD drafts the row that will show the defect, and a ticket follows |
| `row` | It should become a promise of its own. The same path |
| `known` | You have seen it, and it is not for now. Later tickets are told, so it is not reported again |
| `no` | It is not a fault |

When in doubt, `known`: it is recorded and not lost.

**A held row.** A row that failed more than once stops going round and waits for you, with what it promises, what it still needs, and ViD's recommendation as a letter. Take the recommendation unless you know better:

```
Q5: a
```

**When the session seems idle.** While nothing is new, the session sits inside a long quiet command. Type your message anyway, or press Esc first. After you have answered, look again a minute later. If the session is at its prompt, is not inside a command, and has told you that everything left waits on you, your next answer starts it again. If it sits idle and you have nothing left to answer, type:

```
/vid:vid-run
```

In the small recorded run the dev side asked five questions in the first ticket's first minutes, and ViD answered four of them from the spec. Before the ticket merged, two questions had reached the lead, with the compaction question and one line of findings (25 of them: 9 medium, 16 low, none high). A draft followed five minutes after the merge. The whole line of findings was ruled with one word, `known`. That run was driven by a script, which could not be answered while it worked; a typed session should take your message between its steps.

**When you want the spec written beside the run.** A finding or an answer of yours that changes the spec is written by the conversation that runs your tickets, and the run waits for it. Tell it "let a helper write the changes to the spec", and ViD writes `spec-writer: helper` in its settings: from then on it hands each such change to a fresh agent in a folder of its own, goes on with the tickets, and asks you about the result as before. "Write them here again" takes it back. You may name another tool in place of the helper, by its command; ViD's instructions are not proven there, so ViD has all it writes read before you are asked. "Leave them on GitHub, I write the spec on another computer" is `spec-writer: home`: [Your spec and other people](YOUR-SPEC-AND-OTHER-PEOPLE.md), section 3.

### Stop 10. Where things stand, on both sides

**ViD's side.** *Session.* Ask in your own words:

```
Where do things stand?
```

ViD prints one fixed block, and never a summary of its own. It begins:

```
== where things stand
tickets: open … · merged … · items for the owner … · steps waiting …
rows: …
steps closed: … · closes out: …
```

Further down, four lines are worth finding:

| Line | What it tells you |
|---|---|
| `now:` | Each open ticket, with how many of its rows are accepted |
| `left:` | Steps not started; rows failing, held, or not yet decided |
| `test state:` | Of all rows: how many were seen failing before the code, how many pass at the finished code, how many had a deliberate break caught |
| `end:` | `not yet, stage … of …`, then `complete`, or how many conditions are unmet |

One line begins `estimate:` and says there is none. In this mode ViD gives no estimate of the time left: the dev side's pace is its own.

**The dev side.** If you started it the first way, the DevAgent conversation is your view: it shows each pass as it ends. For a look at this moment, *terminal,* in the work folder: `sh <where ViD is installed>/devagent/dev-manager/dm.sh list`, and `… used`. Their `loop:` lines are the command line's: with the default there is no loop, and `loop: not running` is normal.

`list` begins with the loop, then names what is alive:

```
loop: alive, pid <a number>, for <minutes> min
dev manager: dev-manager-<number>, alive, for <minutes> min
alive <role>-<number> ticket <n> clone <a folder>
```

Its first line reads `loop: not running` when the loop has ended. After the manager, there is a line `alive …` for each agent at work, a line `run …` for each test run (a long run spread over several test environments has two or three, their folders ending `+2` and `+3`), and a line `ended …` for an agent that has finished and whose result the manager has not yet taken. `used` prints two lines:

```
loop: <seconds so far> s of <the time limit> s
agents: <seconds> s, <turns> turns; <n> ended, <k> running
```

**When the dev side stops, you are told.** With the default, the conversation stops the same way as the loop, at its time limit or on `stop`, and is told the same three ways. The loop stops at its time limit, when you stop it, and in two rarer cases below. With nothing to do it does not stop: it stays, and reads the repository every five minutes. When it stops, three things happen: the DevAgent conversation shows the stop with its words; a comment `vid: stopped <why>` is written on each open issue the dev side was working; and ViD tells you in its session that the dev side stopped, why, and how to start it again.

| The reason it gives | What happened | What to do |
|---|---|---|
| `the time limit: <seconds>s` | The loop reached `time-limit:` | Start it again |
| `the stop file: …` | You stopped it (stop 17) | |
| `a pass ended twice with the line it began with: …` | Two tries moved nothing on one ticket | Read that ticket's last comments, then start it again |
| `no dev manager could start: …` | The first agent could not be started. When the cause is the model, the line names the model the agent showed and where to give the right one: the setup's DevAgents question (a job note's start: the `model:` line) | Mend what it names, start it again |

To start it again, do what you did at stop 7: type the command in the DevAgent conversation, or paste the background line. Either picks up where the loop stopped: its state is on the repository and in the work folder.

**Four more lines ViD may say,** each once, none of which stops anything: that no dev side has answered for some hours, when tickets are open and none is claimed; that nothing has moved on an open ticket for two hours; that a ticket has been open for more than eight hours; and that a DevAgent is registered but has not started, with its start line.

*Not seen in a recorded run:* `list`, `used`, the stopped comment and ViD's line about it. In the small recorded run, before a stop was announced in this way, a loop with a four-hour limit stopped with work still to do, and a test run that ViD had asked for waited until the loop was started again.

### Stop 11. A step closes

A merged ticket is not a closed step. After a step's last ticket merges, ViD asks for the step's rows and the earlier rows, at the merged commit, the ones its tickets listed under *Left to the closes* too: those no ticket ran. It asks with a new issue.

*Terminal:*

```bash
gh issue list -R $REPO --label run --state all
```

The issue is titled `Close run: …` and lists the rows in groups, called chunks. The dev side comments `vid: started jobdigest-search-a`, runs each chunk, pushes each as a report, and comments `vid: reported <chunk>-<attempt>` after each. You do nothing.

**How to tell it worked.** ViD says in the session that the step closed on a run in every browser the product is tested in, and the issue is closed. The next step's ticket is published.

If a row is red in a close, ViD writes one fix ticket for it, and asks the close again after the fix merges. Only a row that is red again after its fix comes to you.

In the larger recorded run the first two closes took 4 and 6 minutes, and the next ticket went out within a minute of each.

**Stops 8 to 11 now repeat** for each step of your plan. Keep answering what reaches you. When the last step has closed, the stage ends.

---

## Part 5. The stage ends

Your product has one stage, so the end of the stage is the end of the build. The overview's section 4 draws what happens now, line by line.

### Stop 12. The full run, the review, the test site

ViD names the *candidate*: the merged commit that everything from here is checked at. It tells you once. Then it opens three issues, the third once the first has passed, and the dev side answers each. Their titles will be close to these:

*Terminal:*

```bash
gh issue list -R $REPO --state all --limit 30
```

| Issue title | Label | What the dev side does |
|---|---|---|
| `Close run: stage 1, candidate 1` | `run` | Runs the stage's rows again, and every other test of the suite. Rows that can only be proved on the running product are left for the run against the test site |
| `Stage grade: stage 1, candidate 1` | `grade` | A fresh reader gives each requirement one word: pass, partial, facade or absent |
| `Deploy to staging: stage 1, candidate 1` | `deploy` | Deploys the product to the test site on the project's chosen host, and reports its address |

**The test site is on the project's chosen host.** The dev side's deployer sets the host up through the host's own command-line tool, which you log in to yourself, deploys the product there and keeps it up. Local copies on your machine are for a test alone. When the deploy has passed, ViD tells you so in one line, with the test site's address:

```
test site: <its address>, up
```

The same line ends the stage's line of the status. The address is also on GitHub, on the `against:` line of the run that follows.

Open that address in your browser. This is your product. Try what the local auto tutorial tries at its stop 13: `nurse` lists the jobs with that word in their title; a word that matches nothing gives a line that says so; `night` does not find a title written "(Night Shift)", because you chose "only spaces separate words".

**The test site does not stay.** The dev side takes it down once the walk of stop 13 is done. Try it before then. After that, ViD shows the address with the words `taken down after its run`, never as live.

**A line you may see:** *Staging has not passed once yet. Stage 1 is the last stage, so nothing waits on it.* It needs no answer. In a product with more stages the next stage is held until the first test site has passed once; yours has no next stage.

*Not seen in a recorded run for a one-stage product,* and ViD's line with the address is not seen in any. In the small recorded run, at its first stage: the full run took 4 minutes; the test site came up at `127.0.0.1:47101`; from the okay to a passed run against it took about 20 minutes.

### Stop 13. The walk, and the findings

**The walk.** When the run against the test site has passed, ViD starts its *walker*: a session of its own that knows nothing of the code, the tests or the tickets. It opens the test site in a browser that is already on your machine and uses the product as a visitor would: the main journey, then unscripted use. You do nothing.

If the walk could not be done, it comes back as a question: *not done*, with the reason. When the reason is that the machine has no browser the walker can drive, you have two answers: install a browser and answer `again`, or answer `close without the walk`, and the stage then closes with the missing walk recorded as a known limit. For any other reason, such as a test site that could not be reached, the answer is `again`.

**The findings.** The stage's review and the walk each write down what they saw. Every finding reaches you as a `Q` line of its own. For each, one of four answers:

| Answer | Meaning |
|---|---|
| `row "<your words>"` | It should be a promise. ViD drafts the row, and a ticket follows |
| `known` | Seen, and not for now |
| `later <stage>` | For a later stage. Your product has none, so use `known` |
| `no` | It is not a fault |

Answer several at once:

```
Q14: known. Q15: no. Q16: row "A search of only spaces shows the same message as a search that matches nothing."
```

**The stage does not close while one finding is unruled.** This is the place where your time goes. Read each line; most are quick.

In the small recorded run: a walk took between 4 and 9 minutes, in Google Chrome, already installed, with nothing left running after it. The first stage's walks brought five findings; one read *the saved page stays at the form post's address, so a reload saves again*. That run's second stage could not close until 155 findings were ruled, which had gathered unruled on seven tickets over several test runs on the same repositories: 136 `known`, 19 `no`. Two reviewers often report the same thing, each in their own words.

### Stop 14. The stage closes

When every row of the stage is settled, the three runs and the walk are done, every requirement is reviewed and every finding ruled, ViD closes the stage and tells you in one line, with a short summary under three headings:

- **Working now:** each requirement that works, by name.
- **Went back:** what was built and then had to be changed, or "nothing".
- **Decided for you:** each decision taken on your behalf, one line each.

Then it prints the status block of stop 10.

**How to tell it worked.** The status has one line for the stage, in ViD's short codes. From the small recorded run, at an earlier moment: `D1 passed · CS green · paid 0 of 2`.

| Code | What it is |
|---|---|
| `C3` | The stage's full run |
| `S1` | The stage's review |
| `D1` | The test site's deploy |
| `CS` | The run against the test site |
| `W1` | The walk |
| `paid` | Rows that needed the running product, and are now proved on it |

**If ViD says the close is refused,** it names a condition by number. The two you can act on: *a finding without the owner's ruling* and *an item for the owner*. Answer what is open.

*Not seen in a recorded run with these headings quoted.* In the small recorded run both stage closes went through, each after ViD had rewritten its own summary once.

### Stop 15. The production question

After the close, ViD asks the dev side for a rehearsal of the release. Then one question reaches you. For a first release of a product that keeps no data it reads close to this:

> Rehearsal of <the commit>: no backup yet, the first deploy; migrates no; outside services changing: none. Deploy to production? yes or no · A grade of the whole product is offered first: answer grade, or yes without it.

For a first release it ends with *The test site was taken down after its run*, so there is nothing to open at this moment. Read what it names. If a release would delete or rewrite data, the question says which data, and ends that part with *confirm*. For JobDigest search there is none.

**Before the first go-live ViD offers a review of the whole product.** `grade` asks for it: a fresh reader on the dev side reviews the product as a whole, and the production question waits until you have ruled on what it finds. `yes` goes live without it. For this lab, either is a fair choice. With the question's own number:

```
Q21: yes.
```

Only your yes starts it. ViD never answers this question for you, and a no leaves everything as it is.

**What "production" is in this mode.** ViD's DevAgent deploys the test site and production to the project's chosen host; the rehearsal before it is a sealed copy on your machine. So after your yes the dev side's deployer deploys the approved version to production on the host, the *live copy*, and keeps it running. It then runs the rows that are proved on the live copy. ViD tells you once where the live copy's log is, and then, in one line, that the stage is in production, with the live copy's address:

```
live copy: <its address>
```

Open it in your browser. The same line ends the stage's line of the status.

**This is where the mode ends.** The live copy is on the project's chosen host, at its address. Local copies of the test site and the live copy on your machine are for a test alone. ViD's deploy command, which the local auto tutorial points to, refuses in a GitHub project and sends you back to the run: here the dev side deploys. The overview's section 8 says more.

In the small recorded run: the rehearsal read "no backup yet", the yes followed, the live copy came up at `127.0.0.1:47300`, the run against it was green, and the stage read "in production". One row there needed the host's own backups, which a local copy does not have; it came as a question and was ruled a known limit.

### Stop 16. The end

When the last stage is closed and no ticket, question or finding is open, ViD computes whether the run is complete. It writes a completion report and tells you, in plain words, what it says and where the file is. The report opens with the rows counted by state, then says *complete* or lists what is unmet, then what shipped by requirement, the rows that wait for a real host, the findings and the decisions taken for you.

- **Complete:** the session ends. The run is over.
- **Unmet:** the session names each unmet condition and waits for you.

The report is not an approval of anything. It is a count.

*Not seen in a recorded run:* no run on real GitHub has reached this point. The small recorded run ended with its second stage live and its third stage built and not closed.

### Stop 17. Stop, resume, tidy

**To stop the dev side.** *The DevAgent conversation:* type

```
stop
```

and it shows what the stop said: with the default, it lets an agent at work hand back, ends the pass and says the stop on GitHub. With the command line, or, *terminal,* in the work folder, with `sh <where ViD is installed>/devagent/dev-manager/dm.sh down <your account>/jobdigest-search 'jobdigest-search-a'`, the loop obeys within a minute: it stops its own agents and test runs, says the stop on GitHub, and ends. The stop line waits up to two minutes and prints `the loop, pid …, ended`. If it prints `the loop, pid …, still runs after … s; it stops at its next tick`, wait a minute and stop again before you tidy.

With the default, closing the DevAgent conversation stops the dev side until you open it again in the work folder. With the command line, closing it ends only your view of it.

**To stop ViD's side.** *Session:* say `pause` to keep reading and deciding while nothing new is published, or end the Claude Code session. A closed session does no harm: ViD's records are saved in their own private repository.

**To resume.** The dev side: as at stop 7, the line in the DevAgent conversation, or the background line, in the work folder. ViD's side, *session,* in the project folder:

```
/vid:vid-run
```

Each side picks up from its records. Neither restarts by itself.

**What is left on your machine and on GitHub:**

- **The live copy,** still running on the host, at the address ViD told you. `/vid:vid-deploy down production "<your words>"` has the dev side take it down, its data kept; `/vid:vid-deploy down staging "<your words>"` does the same for the test site while it is still up. ViD tells you once each is down.
- **Docker images** the dev side built for the tests.
- **On the code repository:** the closed issues, the merged pull requests, and many branches named `vid-results/…`, one for each report. They are the record. Leave them.
- **On the spec repository:** the spec on `main`.
- **On the spec's home:** the spec as you approved it, on `main`, and branches of ViD's own.
- **On the records' repository:** ViD's own records, on branches of its own.

To tidy for good: delete the four repositories on GitHub, and the project folder and the work folder. Deleting a repository is permanent; check the name twice.

---

## What you have done

You wrote one paragraph and approved a spec, a plan and a release. Between those, two sides that never spoke to each other built the product through GitHub: every step a ticket, every ticket a pull request, every acceptance a comment that names its evidence row by row. You answered questions by number and ruled on findings. The product runs on the host you chose.

You have also seen the contract a team would work to. If you later hand the building to developers, the tickets are these tickets; the GitHub manual overview and tutorial are written for them.

---

## When something does not go as written

| What you see | What it is | What to do |
|---|---|---|
| `/vid plan` is not a command | The commands are `/vid:vid-init` and `/vid:vid-run`; the run plans first | Type `/vid` and pick from the list |
| The plan refuses and names a build | The folder was used for local auto | A new, empty folder, and Part 1 again |
| The plan asks its setup questions and plans nothing | It could not ask you directly | Answer the questions in your next message, as at stop 4 |
| The run stops at its start and names a missing setting | A setting from the plan's setup is not recorded | Give the answer it names, then `/vid:vid-run` again |
| The run refuses to start and names a lock | Another session of this project holds the run | End the other session. A lock not renewed for 15 minutes can be taken; the refusal says when |
| The start ends with a count of missing things | Each is named above the count | The table at stop 7 |
| The background line says `a loop runs already in …` | The loop is running | Nothing. To watch it, type the command in the DevAgent conversation: it follows the loop that runs |
| The start says `another dm.sh up is starting a loop … remove …/.up.lock` | An earlier start was interrupted | Remove the folder it names, if no start is running, and start again |
| The start says `the loop did not start` | The loop ended in its first seconds | Read `dm-loop.log` in the work folder |
| The DevAgent conversation says it is not in the work folder, and stops | A job note's start, for a project that names no DevAgents, typed in a conversation opened somewhere else. A start by name takes the conversation's folder as its work folder instead: open it in the work folder of stop 6 | It gives the line that opens the right one. Paste it, then type the command there |
| The DevAgent conversation says *this project has a DevAgent registry: start with `<owner/repo> <name>`* | A job note's path was typed | Type the line by name, as printed at stop 5 |
| The DevAgent declared itself but claims nothing, and the ticket carries no `dev-<name>` label | ViD's run is not running, so it has not read the declaration | `/vid:vid-run` in the project's folder; the label comes at its next round |
| A ticket sits unclaimed | The dev side was not started, or it stopped. ViD's line that a DevAgent is registered but has not started names it | The DevAgent conversation shows whether it runs; with the command line, `dm.sh list` in the work folder, stop 10. Start it as at stop 7 |
| ViD says the dev side stopped, or that no dev side has answered | The same | The same |
| The stop reads `no dev manager could start: …` | The first agent could not be started | The line names the cause. For a model, give the name it shows at the setup's DevAgents question (a job note's start: write the `model:` line). Otherwise read `dm-loop.log` in the work folder |
| You typed `/vid:vid-deploy` and it refused | In GitHub auto, deploys go through the run; in GitHub manual, through `/vid:vid-next` | Answer the run's own questions; stops 12 and 15 |
| Many lines of `agents.txt`, in the work folder, end with `time-limit` | Agents are being stopped at `agent-time-limit:` | Ask ViD to raise the DevAgent's `agent-time-limit:`, at the setup's DevAgents question: the next agents take it, with no restart |
| The session is idle at its prompt | It ended its turn, or everything waits on you | Answer what is open, or `/vid:vid-run` |
| A question sits unanswered on a ticket | It is a `Q` line in your session | Ask ViD which questions are open. The status gives only their count; ViD's records hold each line with its number. Answer by the number |
| The walk comes back "not done" | The walker could drive no browser, or could not reach the test site | Stop 13: `again`, or, with no browser, `close without the walk` |
| A comment `DM: left: …` on a ticket says it was left | An agent stopped twice on it, or a run ended with no report. The dev side does not touch that ticket again by itself, and ViD tells you once | Read the reason. When what it needs is in place, `/vid:vid-tickets reopen #<n> "<your words>"` has it taken up again. A ticket left before this release carries `DM: <why>` alone: close it on GitHub first, then reopen it the same way |
| The stage will not close | A finding is unruled, or a question is open | Ask ViD what the close waits on, and which `Q` lines are open |
| The test site's address does not open | It was taken down after the walk, or it is not up yet | Use the live copy after stop 15. ViD tells you its address, and the status shows it |

---

## Your own product

The practice product was chosen to be small. For your own, two habits carry over from local auto, and four things are new.

**The same as in local auto:**

1. **Write what is out,** and state the size at the first approval. The row count at the inventory is the length of your run. No run of this mode has been timed on this product; in the larger recorded run the first two steps took 2 hours 10 minutes and 3 hours 50 minutes each, from published to merged.
2. **Say "later" freely.**

**New in this mode:**

3. **Stages.** A product with more than one stage is built stage by stage. Each stage ends as Part 5 does, and the next waits until the first test site has passed once. A technical stage 0 is the skeleton alone, with a test site and no release.
4. **Products that send email or wait for a clock.** The walker has a browser and nothing else. In the small recorded run the first two walks could not finish, because the test site gave no inbox and no way to reach the next day. The third finished only after the people running that run had given the test site both, and had added their addresses to the walker's brief, by hand. ViD's instructions give no way to do either. For such a product, expect the walk to come back "not done" for a reason that `again` alone does not mend, and report it.
5. **The limits on the registry issue.** A larger product needs a longer `time-limit:`, given at the setup's DevAgents question and taken when the dev side is started again, or a habit of starting the dev side again when ViD says it stopped.
6. **Several DevAgents.** For a larger product, name more than one at the setup, each with its lanes and its engineer. Each is started by its own line, in its own folder; the one that does stage work starts first, and ViD prints the others' lines once it has declared itself. An engineer may watch a DevAgent's work with `/vid:vid-watch` and the DevAgent console; ViD's README says how.

**When others work on the spec with you:** a colleague types `/vid:vid-fix` or `/vid:vid-add` with the repository your spec lives in, in an empty folder of their own, and hands the change in; you get a `Q` line. An outside team can comment on it without ViD. [Your spec and other people](YOUR-SPEC-AND-OTHER-PEOPLE.md) says how.

**And when you have a team:** keep the product side exactly as it is, and let your developers take the tickets. That is GitHub manual mode, and it has its own overview and tutorial.

---

## The commands on one page

**In ViD's session**

| You type | When |
|---|---|
| `/vid:vid-init` | Once, in an empty folder: the spec |
| `/vid:vid-run` | Once the spec is approved: the plan first, then the run; and to start the run again after any stop |
| `/vid:vid-plan` | To plan again by hand, after the first plan |
| `Q<n>: <your answer>` | To answer a numbered line |
| `Where do things stand?` | At any time |
| `pause`, `continue` | To hold back new tickets, and to release them |
| `/vid:vid-fix <the correction>`, `/vid:vid-add <the feature>` | To change the product during the run. ViD drafts, counts and asks |
| `/vid:vid-spec-review` | To have an outside team comment on the spec on GitHub, without ViD |

**In the DevAgent conversation**

| You type | When |
|---|---|
| `/vid:vid-devagent <owner/repo> <name>`, as printed | To start the dev side and follow it; again at any time, to follow a loop that is running or to start it after a stop |
| `stop` | To stop the dev side |

**In the terminal**

| You type | What it does |
|---|---|
| `claude`, in the work folder | Opens the DevAgent conversation |
| The command line ViD printed, `dm.sh up <owner/repo> <name>`, in the work folder | Starts the dev side with nothing to watch |
| `dm.sh check <owner/repo> <name>`, in the work folder | Says what the dev side lacks; ends `ready` |
| `dm.sh list`, in the work folder | Whether the loop is alive, and the agents and runs alive now |
| `dm.sh used`, in the work folder | Time and turns so far |
| `dm.sh down <owner/repo> <name>`, in the work folder | Stops the dev side's loop |
| `gh issue list -R $REPO`, `gh pr list -R $REPO` | What is open on GitHub |
