# Your spec and other people

For GitHub auto and GitHub manual, once you know one of them. Your spec lives in a private repository of its own on GitHub, the one you named at the plan's setup. This page says how other people can comment on it and change it there, and what you are asked. *Not seen in a recorded run:* it is written from ViD's scripts and its own test cases.

**One person is in charge of the spec.** At first that is whoever started the delivery. Nothing goes into the spec without that person's yes. `/vid:vid-mode in-charge <login> "<your words>"` hands it to somebody else.

| You want | They need | Read |
|---|---|---|
| A client, an expert or a team to comment on the spec | A GitHub account. No ViD | section 1 |
| A colleague to change the spec, or yourself from another machine | ViD, and access to the spec's repository | section 2 |
| The spec, the plan and the building each on a computer of its own | ViD on each, and a sign-in to GitHub | section 3 |

If your project named no repository for the spec, only section 1 works. You can name one at any time: tell ViD, and it makes it at its next start.

---

## 1. Somebody comments on the spec

You type, in the project's folder:

```
/vid:vid-spec-review
```

1. **ViD writes a few pages** for the reviewers: what the product does, its stages, its architecture. Your own answers, the reasons behind your decisions and where the product runs are left out. You read the pages before anybody else does.
2. **You choose a private repository** for them, a new one, and until when they may comment. On your yes, ViD puts the pages there as a pull request. You let the reviewers in on GitHub yourself. They never see the spec's own repository.
3. **They comment** as on any pull request: on a line, on the whole, or as an issue.
4. **ViD brings you the comments,** each with an answer it suggests. You rule each one: the spec already says it; the spec changes; it is theirs to decide; or not now.
5. **Each comment gets one answer.** "The spec changes" is said only once the change is in. When every comment has its answer, the round ends. The next one shows only what is new.

This works before there is a plan, too, and without the two GitHub ways of working.

## 2. Somebody changes the spec

### What they do

They need ViD installed, and you let them in to the spec's repository on GitHub. In a new, empty folder they start Claude Code and type one of these, with the spec's repository:

| To | They type |
|---|---|
| add a feature | `/vid:vid-add <owner>/<the spec's repository>` |
| correct something | `/vid:vid-fix <owner>/<the spec's repository>` |
| cut the stages again | `/vid:vid-stage <owner>/<the spec's repository>` |
| take in a decision or a proposal that is in the spec's repository already | `/vid:vid-incorporate <owner>/<the spec's repository>` |
| design screens, or change them | `/vid:vid-design <owner>/<the spec's repository>` |

ViD fetches the spec, asks its usual questions, has the change reviewed and checks it. Then it **hands it in**: the change shows on GitHub as a pull request in the spec's repository. The spec itself has not changed. Nothing they do in that folder can touch your tickets, your plan or ViD's records.

They can use the folder again for the next change, with the same command and no repository's name. It always starts from the newest spec, and says what became of what they handed in.

### What you see

| Where you work | What happens |
|---|---|
| GitHub auto | ViD finds the change while it runs, and checks it beside its other work. Tickets go on |
| GitHub manual | Your next `/vid:vid-next` finds it and checks it. On a large product the check takes minutes, and ViD says so |

Then ViD asks you one question: who wrote the change, why, how many tests it changes, adds and reaches, and what people said of it on GitHub. You answer yes or no, in your words. In GitHub manual that is `/vid:vid-next answer change:<n> yes "<your words>"`.

- **Yes:** the change goes into the spec, and its writer is told on GitHub. In GitHub manual your developers see it when you apply it, as any change.
- **No:** its writer gets your words, and the pull request is closed.
- **It cannot go in as it is:** ViD sends it back by itself, with the reason and the places. You are told. The writer puts it right and hands it in again, in the same pull request.

**When the spec moved meanwhile,** ViD brings the change forward to the spec as it is now. A new number that both sides gave is changed on the newcomer's side, and the writer is told. ViD never chooses between two texts: where both changed the same words, the change goes back.

**You can say yes in the other folder.** If you wrote the change yourself, on another machine, ViD asks you there. The delivery then takes it in without asking again, unless something new has to be judged.

**Do not press Merge** on such a pull request. ViD alone writes the spec's main branch, after its checks. If somebody presses it, nothing is lost: ViD puts the spec back as it was, keeps what was merged on a branch of its own, and asks the writer to hand the change in again.

**To take a change back,** its writer closes the pull request.

---

## 3. The spec, the planner and DevAgent on three computers

One project can run on three computers that share nothing but GitHub: one where the spec is written, one that plans, answers and keeps the tickets going, and one that builds. It may be you on all three. Any of them can be off for a while. What it would do waits, and the others go on.

### What each needs

| Computer | It needs | It reads and writes on GitHub |
|---|---|---|
| The spec | Claude Code with ViD, git, the GitHub command line signed in | the spec's own repository |
| The planner | the same | the spec's own repository, ViD's records, the code repository, and the repository your developers read the spec in |
| DevAgent (GitHub auto) | the same, and what your product needs to be built and tested | the code repository, and the repository it reads the spec in. Never the spec's own |

On a computer that never used git, ViD stops at its first command and prints what to type: your name and address for commits, and `gh auth setup-git`, so that git signs in as the GitHub command line does. Type it once, and give the command again.

### What you type, in order

1. **On the spec's computer,** in an empty folder: `/vid:vid-init`. When ViD offers a private copy on GitHub, name one. That copy is the spec's repository from then on. With "no" the other computers have nothing to open.
2. **On the planner's computer,** in an empty folder: `/vid:vid-plan <owner>/<the spec's repository>`. Answer its questions and approve the plan. From now on the spec is no longer changed in the folder of step 1.
3. **There, in your words:** "leave the changes to the spec on GitHub, I write them on another computer". ViD writes `spec-writer: home` in its settings.
4. **Start the delivery.** GitHub auto: `/vid:vid-run` on the planner's computer; it prints one line for each DevAgent, `/vid:vid-devagent <owner/repo> <name>`, which you type on DevAgent's computer, in an empty folder. GitHub manual: `/vid:vid-next` on the planner's computer, each time you want ViD to look; your developers build as they always do.
5. **On the spec's computer,** in a new empty folder: `/vid:vid-fix <owner>/<the spec's repository>`. Keep that folder. From then on `/vid:vid-fix` there, with no words, shows what the delivery needs changed.

### When the delivery needs the spec changed

A finding, a test that failed for the wrong reason, or an answer of yours can call for a change to the spec. The planner then writes a **request**, an issue in the spec's repository, and goes on with its tickets.

- **On the spec's computer** ViD shows the open requests in product words, and you pick one. ViD asks you what it must, has the change reviewed, and hands it in as in section 2. If the spec says it already, or if you cannot settle a question there, ViD answers that instead.
- **With none open,** ViD offers to wait there. A request that comes is told to you. ViD begins it when you say so.
- **On the planner's computer** you are asked for your yes, as for any change. If you are in charge and gave it on the spec's computer, you are not asked again, unless something new has to be judged. Then the change goes in, the request is closed, and your developers or DevAgent get the new spec.
- **GitHub auto:** all this happens beside the run. **GitHub manual:** the request goes out at one `/vid:vid-next`, and the change comes in at a later one.

You can take a request back on the planner's computer: "write that one here". Closing the issue by hand does not settle it. ViD asks you what you meant.

**Who can read a request.** Everyone you let in to the spec's repository can read it whole, with your own words in it, where an answer of yours called for the change.

---

## 4. The two contracts

ViD's messages on GitHub have fixed forms, so that each side can read the other. They stand in two documents in ViD's own folder. You need neither to use ViD. Read them when you want to connect a tool of your own, or when ViD says that two sides do not know the same number.

| | Who talks | About what | Where the messages are |
|---|---|---|---|
| `contract/CONTRACT.md` | ViD, and whoever builds the product: its own DevAgent, or your developers | tickets, results, questions, decisions | the code repository |
| `contract/spec/CONTRACT.md` | whoever changes the spec, and the ViD that runs the delivery; also ViD and the people who review the spec | who is in charge, changes handed in, their answers | the spec's own repository, and the reviewers' |

**Why two.** They change at different times. A new kind of message about the spec should not stop anybody who is building.

**Each has a number,** on its first line. It goes up only when one side must be updated to understand the other. Each side understands its own number and the one before, so two people need not update ViD on the same day. When they are further apart, ViD stops before any work is done and says which side to update.
