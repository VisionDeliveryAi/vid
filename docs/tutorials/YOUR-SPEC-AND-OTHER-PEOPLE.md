# Your spec and other people

For GitHub auto and GitHub manual, once you know one of them. Your spec lives in a private repository of its own on GitHub, the one you named at the plan's setup. This page says how other people can comment on it and change it there, and what you are asked. *Not seen in a recorded run:* it is written from ViD's scripts and its own test cases.

**One person is in charge of the spec.** At first that is whoever started the delivery. Nothing goes into the spec without that person's yes. `/vid:vid-mode in-charge <login> "<your words>"` hands it to somebody else.

| You want | They need | Read |
|---|---|---|
| A client, an expert or a team to comment on the spec | A GitHub account. No ViD | section 1 |
| A colleague to change the spec, or yourself from another machine | ViD, and access to the spec's repository | section 2 |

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

## 3. The two contracts

ViD's messages on GitHub have fixed forms, so that each side can read the other. They stand in two documents in ViD's own folder. You need neither to use ViD. Read them when you want to connect a tool of your own, or when ViD says that two sides do not know the same number.

| | Who talks | About what | Where the messages are |
|---|---|---|---|
| `contract/CONTRACT.md` | ViD, and whoever builds the product: its own DevAgent, or your developers | tickets, results, questions, decisions | the code repository |
| `contract/spec/CONTRACT.md` | whoever changes the spec, and the ViD that runs the delivery; also ViD and the people who review the spec | who is in charge, changes handed in, their answers | the spec's own repository, and the reviewers' |

**Why two.** They change at different times. A new kind of message about the spec should not stop anybody who is building.

**Each has a number,** on its first line. It goes up only when one side must be updated to understand the other. Each side understands its own number and the one before, so two people need not update ViD on the same day. When they are further apart, ViD stops before any work is done and says which side to update.
