# Several systems as one ecosystem: the tutorial

For a product manager, or an engineer with an interest in the product, who has more than one system to look after and wants them built so that they fit together. You define a small ecosystem of three made-up systems, have each new system publish or pin a contract, and have the two new ones built at the same time, each against stand-ins of its neighbours. At the end you know what was proved before staging, what only staging proves, and what is not proved yet.

This is ViD's *local auto* mode: ViD's own agents build on your machine. Read *ViD in local auto mode: the hands-on tutorial* first: this one takes for granted how a spec is made and how a build runs, and spends its time on what changes when there are several systems.

**How this tutorial was checked.** It is written from ViD's scripts and skills at this release. The hub's files, both systems' blocks, the contract, its copy and the faults shown under *When the hub's lines speak* were made on a scratch copy of this toy and run through ViD's own scripts, which gave the lines quoted here. The interviews, the two builds and the staging deploys were not run for it: there, what ViD says will differ in wording, and the ids it gives (`SEAM-002`, `REQ-004`) will be others.

---

## The toy

![The toy: PostDesk asks Roster whether an employer is active and posts each job to the North and South boards; JobDigest reads PostDesk's open jobs through the contract I-01 and reads the North board](img/eco-toy-map.svg)

Every name here is made up.

| System | Kind | What it does | Built by |
|---|---|---|---|
| **Roster** | the legacy | An old employer register, already running. It answers one question: is this employer active, and under what name? | Nobody here. It exists; ViD never builds it and never reads its code |
| **PostDesk** | B2B | An employer writes a job once. PostDesk checks the employer with Roster, posts the job to both job boards, and lists it as open until the employer closes it | ViD, from a one-paragraph spec |
| **JobDigest** | B2C | A job seeker saves a search and gets one email a day of the new jobs that match, from PostDesk's open jobs and from the North board, each job once | ViD, from a one-paragraph spec: a cut-down version of the practice product in the other tutorials |
| **North board, South board** | job boards | Public job boards run by others | Nobody here |

The links, and how each is tested before staging:

| Link | What it carries | Tested before staging against |
|---|---|---|
| JobDigest → PostDesk | the open jobs | a stand-in built from **the contract PostDesk publishes**, and from nothing else |
| PostDesk → Roster | is this employer active? | a stand-in made by hand from what Roster is documented to answer |
| PostDesk → both boards | post a job | the same, from each board's documentation |
| JobDigest → North board | read its jobs | the same |

**Two kinds of neighbour, and why.** PostDesk and JobDigest are *members* of the ecosystem: each has a ViD spec, and each says in it what it provides and what it uses. A member that provides something publishes a **contract**: the operations it answers, and worked examples of each. Roster and the boards are *outside systems*. Roster is ours but has no ViD spec, and ViD gives a contract only to a system that has one, so Roster is treated like the job boards: a neighbour whose answers are known from its documentation until staging shows the real ones.

**The one picture to keep.** JobDigest's tests reach a stand-in of PostDesk that answers only what PostDesk's examples promise. PostDesk's own tests prove that its real code answers every one of those examples. Each system is then tested alone, at the same time, and staging proves only what neither can: the two real copies, deployed, talking to each other.

---

## Before you start

**You need** what the local auto tutorial needs (Claude Code with ViD installed, Docker running), and:

- **A GitHub account with the `gh` command signed in.** The ecosystem lives in one GitHub repository of plain files, the *hub*, and ViD merges changes into it for you on your word.
- **Three folders side by side,** each with its own Claude Code session: `jobs-hub` (the hub), `postdesk` and `jobdigest`. Each new system is its own ViD project.

**What you type into.** Each step names its folder. A command in a code block that starts with `/vid:` is typed into that folder's Claude Code session; the others are typed into a terminal in that folder.

**The lab.** The folder `ecosystem-lab/`, beside this file, holds the two paragraphs you start from (`postdesk-seed.md`, `jobdigest-seed.md`) and PostDesk's contract (`contract-open-jobs-v1.md`), ready to copy.

**One rule for the whole tutorial,** as in the local auto one: when ViD offers more or less, choose less.

---

## Part 1. The hub and two specs

### Stop 1. Make the hub

The hub is yours, made by hand. ViD makes no repository. In a terminal, in the folder that will hold the three:

```bash
gh repo create <your-account>/jobs-hub --private --add-readme --clone
```

Then tell ViD, in that clone, which hub it is and that this folder is its clone, and keep that setting out of the hub:

```bash
cd jobs-hub
mkdir -p .vid
printf 'hub: <your-account>/jobs-hub\nclone: .\n' > .vid/ecosystem
echo .vid/ >> .git/info/exclude
```

This folder is now your *ecosystem folder*. Leave the hub's `main` unprotected for this tutorial. (On a hub whose `main` requires reviews while you are the only person, add `bypass: yes` to that same file and make yourself the bypass actor of the rule: ViD then merges as the administrator, on your word.)

### Stop 2. PostDesk's spec

Make a folder `postdesk` beside `jobs-hub`, open a Claude Code session in it, and start ViD:

```
/vid:vid-init
```

Give it this paragraph:

> PostDesk lets a small employer post a job once. The employer types the job; PostDesk checks with Roster, our old employer register, that the employer is active and takes the employer's registered name from it; then it posts the job to two job boards, the North board and the South board, and lists the job as open until the employer closes it. Partner systems can ask PostDesk for the jobs open now that were posted since a given time. Roster answers one question: given an employer number, whether the employer is active, and its registered name. We have no access to Roster's test copy or to the boards yet. Keep it to the smallest product that does this.

Answer the interview as in the local auto tutorial. Two answers matter here:

- **The requirement partners rely on.** Among the requirements, one says what a partner system gets: here it came out as *Every open job is listed for partner systems with its id, title, employer, place, link and posting time*. Keep it. It is what PostDesk will promise in its contract.
- **The services it reaches.** ViD's architecture step lists every system on the other side of the network as a *seam*: Roster and each board. You have no access to them yet, so each is approved as *checked on the test site*. In the spec this is written `credentials: not-yet` and `probe: unreachable-risk(credentials not-yet)`: the code is written against the documented answers, and the real answers are taken at staging.

Stop when ViD says the spec is made. Do not start the build.

### Stop 3. JobDigest's spec

Make a folder `jobdigest`, open a session in it, `/vid:vid-init`, and give it:

> JobDigest emails job seekers the new jobs that match their search. A visitor saves a search, a few words and an email address, and gets one email a day listing the new jobs whose titles contain those words. The jobs come from two places: PostDesk, our own employer product, which lists its open jobs for partner systems, and the North board, a public job board. A job present in both is listed once. We have no access to either yet. Keep it to the smallest product that does this.

Its seams come out as three: the mail provider, PostDesk's open jobs, and the North board, each *checked on the test site* for now. Stop when the spec is made.

**What you have now:** two specs that each describe their side of a link, in their own words. Nothing yet says the two agree.

---

## Part 2. One ecosystem

### Stop 4. Define it

In the `jobs-hub` session:

```
/vid:vid-ecosystem define ../postdesk ../jobdigest
```

ViD reads the two specs' law files (never code) and does four things:

1. **Reconciles them.** It lists each mismatch by its kind: a need no one provides, an offer no one uses, two sides naming or shaping one link differently, one decision written differently in two places. Here, typically: JobDigest needs open jobs with a place and a link; does PostDesk's requirement give both?
2. **Draws the landscape:** the systems, the outside systems, the people who use more than one system, and the links as arrows. Once the first files are accepted and pulled (below), ask for it again in this session at any time; it is drawn from the hub's files, never stored.
3. **Has a fresh reviewer check the draft** against the specs, then puts each mismatch to you as a question with a recommendation, on one page.
4. **On your yes, proposes the hub's first files:** `ECOSYSTEM.md` with its people (here, say, a support desk that uses both products), the three outside systems under `outside/`, each with the member that watches it for notices, and the link as a draft interface for its provider, `interfaces/I-01/interface.md`, saying `provider: postdesk` and `v1 | drafted`. ViD names the interface; here it is `I-01`, *open jobs*.

**How a proposal reaches the hub in local auto.** ViD sends nothing. It lays the files out in a folder it names, with a page saying what the change is, and you open the pull request from them. In a terminal in `jobs-hub`, with the folder ViD named and the branch name it gave:

```bash
git switch -c vid-eco/ecosystem-1
cp -R <the folder ViD named>/. .
git add -A && git commit -m "The ecosystem's first files"
git push -u origin vid-eco/ecosystem-1
gh pr create --fill
git switch main
```

**Accepting it is yours.** In the `jobs-hub` session, with the pull request's number:

```
/vid:vid-ecosystem accept #1
```

ViD shows what the change is, what it breaks in each system (nothing, here: no system pins anything yet), and the line to type to accept it, with the head it checked. Type that line with your own words:

```
/vid:vid-ecosystem accept #1 <the head it showed> "Yes, the first files of the jobs ecosystem."
```

It merges at exactly that head, and refuses if the pull request or the hub's `main` moved since it checked. Then bring your clone up to date, since in local auto ViD reads the hub from it:

```bash
git pull
```

Do that `git pull` after every accept below.

### Stop 5. PostDesk joins, and publishes its contract

In the `postdesk` session, first tell ViD where the hub's clone is:

```bash
mkdir -p .vid && printf 'clone: ../jobs-hub\n' > .vid/ecosystem
```

Then:

```
/vid:vid-ecosystem join
```

ViD drafts two blocks for PostDesk's `ARCHITECTURE.md` and shows them to you with every place they change the spec. Say yes, and they land as a change of the law, the way any architecture change does in local auto.

**The membership block** says which hub, which system, what it provides and what it uses:

````
```vid-ecosystem
ecosystem: <your-account>/jobs-hub
system: postdesk
provides: I-01 v1 — REQ-004
consumes: outside/roster via SEAM-001 — https://github.com/<your-account>/jobs-hub/blob/<hub commit>/outside/roster.md
```
````

The `consumes: outside/roster` line ties PostDesk's Roster seam to the hub's `outside/roster.md`: a notice posted there later (say, that Roster changes its answer next month) reaches PostDesk at its next read.

**The contract** is one block per version, beside it. Ask ViD to keep it to one operation and two examples:

````
```vid-contract
interface: I-01 v1
operation open-jobs — the jobs open now that were posted since a time
  in: since, a time
  out: a list of jobs, each with id, title, employer, place, link, posted
example EX-1 | open-jobs
  in: since 2026-12-01T00:00Z
  out: two jobs
    id J-1, title "Night baker", employer "Crumb and Co", place "Harbourside", link https://postdesk.example/jobs/J-1, posted 2026-12-02T09:00Z
    id J-2, title "Line cook", employer "Crumb and Co", place "Old Town", link https://postdesk.example/jobs/J-2, posted 2026-12-03T14:30Z
  free: the ids, the last part of each link, the order of the jobs
example EX-2 | open-jobs
  in: since 2026-12-03T00:00Z
  out: one job, J-2 as in EX-1
  free: as in EX-1
```
````

**In GitHub auto and GitHub manual the contract has its own command.** The membership block lands first, without it; then you open a new conversation in the project's folder and type `/vid:vid-contract I-01 v1`. ViD asks its questions, writes the contract, has fresh readers read it until the number of serious problems they find is zero or stops falling, puts what is left to you, and lands it on your yes. PostDesk works in local auto, so here ViD writes it with the join.

Read it as a promise. **Whatever an example writes and does not call free is promised:** the fields, each title and place as given, and that a job posted before the since time is left out. **Whatever the `free:` line names may be any value:** a consumer must not rely on PostDesk's ids looking like `J-1`, or on the jobs coming in that order. **A value the examples repeat stays one value:** EX-2's job is EX-1's J-2, whatever its id is in a run. The lines that start with a space are yours to write in any notation; ViD's court checks only the unindented lines (each operation named once and with an example, each example naming an operation, each example id once).

**PostDesk gains one row,** added with the block:

```
ROW-<n> | behavior | I-01 v1 | (process) | n/a | Each example EX-1, EX-2 of contract I-01 v1 (ARCHITECTURE.md) is answered as stated, through the system's real surface. Fails if an example's answer, or the message it says is sent, differs from what the example states. | REQ-004 | owed: spec-only — ticket | origin: plan provides I-01 v1
```

When PostDesk is built, this row's test calls PostDesk's real code with each example and checks the answer. It stays as long as v1 is offered.

**Then ViD proposes PostDesk's side of the hub:** `systems/postdesk/index.md`, generated from the block, and the interface file, which ViD now takes over as its provider: the requirement the version rests on, and the contract copied under `v1` word for word. Tell ViD to publish v1 in this proposal, so that JobDigest can rely on it:

````
provider: postdesk

v1 | published <today's date>
defined-at: <PostDesk's spec commit> REQ-004
REQ-004 | functional | T1 | Every open job is listed for partner systems with ... | fail-if: ...

```vid-contract
interface: I-01 v1
...
```
````

Open its pull request from the folder ViD names, as at stop 4, and accept it in the `jobs-hub` session. Then `git pull` there.

### Stop 6. JobDigest joins, and pins the contract

In the `jobdigest` folder, the same setting:

```bash
mkdir -p .vid && printf 'clone: ../jobs-hub\n' > .vid/ecosystem
```

and in its session:

```
/vid:vid-ecosystem join
```

**JobDigest's block pins what it uses,** each line citing the hub file at the exact commit it read:

````
```vid-ecosystem
ecosystem: <your-account>/jobs-hub
system: jobdigest
consumes: I-01 v1 via SEAM-002 — https://github.com/<your-account>/jobs-hub/blob/<hub commit>/interfaces/I-01/interface.md
consumes: outside/north-board via SEAM-003 — https://github.com/<your-account>/jobs-hub/blob/<hub commit>/outside/north-board.md
```
````

**The contract comes with the pin.** In the same change ViD copies v1's `vid-contract` block from the hub, at the pinned commit, into JobDigest's `ARCHITECTURE.md`, byte for byte. JobDigest's builders never read PostDesk's spec or code: the copy is all they get, and all they need.

**The seam rows change too.** Each now names the system it reaches with `peer:`, and the seam to PostDesk changes how it is proved:

```
seam | SEAM-002 | PostDesk's open jobs | I-01 v1: read the open jobs each hour | ... | probe: unreachable-risk(contract I-01 v1 at <pin, 12 characters>) | ... | peer: postdesk
seam | SEAM-003 | the North board | outside/north-board: read its jobs each hour | ... | probe: unreachable-risk(credentials not-yet) | ... | peer: outside
```

`unreachable-risk(contract I-01 v1 at …)` says: before staging, this neighbour is the contract at that commit; at staging, it is PostDesk's deployed copy. The commit is in the text on purpose: when JobDigest's pin moves, the row's text changes, so the row comes back into the plan and is proved again.

Open the pull request for `systems/jobdigest/index.md`, accept it, `git pull`.

**Check the ecosystem stands.** In either system's session:

```
/vid:vid-ecosystem read
```

It reads the hub from your clone. Once each system has judged what moved on the hub since it joined (ViD asks you about anything that touches the system), a clean ecosystem prints nothing else. Anything it does print is listed under *When the hub's lines speak*, below.

### Stop 7. Roster and the boards

Nothing more to do: they were settled at stops 2 and 3. Each is a seam with `peer: outside`, checked on the test site. When PostDesk is built, its tests reach a stand-in of Roster made by hand from what you said Roster answers, and each such stand-in's file opens with a `Provenance:` line saying so. At staging the stand-in is replaced by what Roster really answered (stop 10).

That is the difference to remember. **A member's stand-in comes from its contract and stays the contract**, because the member proves its own examples. **An outside system's stand-in comes from its documentation and is corrected by its real answers**, because nothing else proves them.

---

## Part 3. Build each alone

### Stop 8. Start both builds

In the `postdesk` session and in the `jobdigest` session, at the same time:

```
/vid:vid-develop
```

Each build reads the hub first and tells you what it found, then runs as in the local auto tutorial. Neither waits for the other: JobDigest's tests never call the real PostDesk.

**JobDigest's stand-in of PostDesk** is written by JobDigest's own test author, in the product's language, from the copied contract alone, by one rule:

| JobDigest asks | The stand-in answers |
|---|---|
| EX-1's input: the jobs since 2026-12-01T00:00Z | EX-1's two jobs, with ids and link endings other than the example's, freshly chosen each run, in an order of its own |
| EX-2's input: the jobs since 2026-12-03T00:00Z | one job: the same J-2 it gave for EX-1 in that run, whatever its id was |
| anything no example covers: another since time, or the open jobs in one place only | a refusal that no example's answer could be taken for |

So JobDigest **fails its own tests, before staging,** when it leans on what PostDesk did not promise: an id that looks like `J-1`, the jobs' order, a call no example covers. It passes when it relies only on what the examples write. Its tests therefore ask with the examples' inputs; a since time no example shows is not promised, and if JobDigest needs one, that is the question below.

**When JobDigest needs something the contract lacks,** its test fails and ViD asks you, as an architecture question: change JobDigest's call, or have PostDesk add an example. An added example is allowed in a published version; PostDesk's provider row then names it, and JobDigest moves its pin to the hub commit that holds it, which rebuilds the stand-in.

**PostDesk's build** writes its stand-ins of Roster and the boards from what its spec says they answer, and the provider row's test runs EX-1 and EX-2 against PostDesk's real code. If PostDesk ever stops answering EX-1 as written, its own ledger goes red; JobDigest's stand-in is never asked.

### Stop 9. When a promise changes

Say PostDesk later wants every job to carry its salary, in place of the place. A published example is never changed or removed. If PostDesk's session words EX-1 otherwise in v1 and proposes it, the hub's check refuses the proposal before it is sent:

```
example I-01 v1 EX-1 changed — a published example is kept; a changed promise is a new version
```

The rewording could still land in PostDesk's own spec, but its read then prints `eco-provides I-01 v1 its contract block differs from the hub's copy at <commit>` until the block is put back: what PostDesk proves and what JobDigest relies on must be the same text. So PostDesk adds **v2**, a second contract block with its own examples and its own provider row, and keeps serving v1: v1's row stays as long as v1 is served. JobDigest, pinned on v1, changes nothing: its copy still matches the hub at its pin, its stand-in still answers v1, its tests still pass. When JobDigest's read shows v2, ViD asks you whether JobDigest takes it. On your yes it lands through JobDigest's door for hub changes (the `vid-incorporate` skill): the pin moves, the copy becomes v2's block, the seam names v2 and its new commit, and the stand-in is written again from v2.

---

## Part 4. Staging

### Stop 10. Deploy each, PostDesk first

Each system goes to its own test site, as in the local auto overview: in each session,

```
/vid:vid-deploy staging
```

PostDesk first, because JobDigest's staging needs a running PostDesk. At gate 2, where a deploy makes real calls through each seam:

- **JobDigest's seam to PostDesk** is paid by real calls to PostDesk's deployed copy, each one of the examples' inputs, each answer compared as the example writes it, free parts aside. JobDigest's stand-in is **not** changed by what PostDesk answered: it stays the contract's examples. Then the seam is marked `probed(<date>)`. PostDesk's test-site address is yours to give: you hold both systems. If PostDesk's copy cannot be reached, the seam stays unpaid.
- **The Roster and board seams** are paid as any outside service's: the smallest real calls are made, their answers saved, the hand-made stand-ins rewritten from those real answers, and each seam marked `probed(<date>)`.

---

## What is proved where

| Before staging, each system alone | Only at staging | Not covered yet |
|---|---|---|
| JobDigest handles every answer PostDesk's contract promises, and fails when it leans on anything the contract does not promise | PostDesk's and JobDigest's real copies, deployed and wired, talk to each other | **A whole journey across systems at once,** on both deployed copies together: an employer posts a job on PostDesk and a seeker gets it in the next morning's JobDigest email |
| PostDesk's real code answers every example it published, for as long as it serves that version and its block matches the hub's | Roster and the boards answer as their hand-made stand-ins assumed | Its timing, and what happens when a message comes twice |
| A published promise cannot be changed under a system that pins it | | |

The journey in the last column is a later step of ViD's (an integrated staging that runs several systems together). Today each piece of it is proved on one side or the other, and the whole only by trying it yourself.

**Two limits worth knowing.** A stand-in gives a free part one other value each run, not every value: a JobDigest that works with some job orders and not others may pass one run and fail a later one, or fail only at staging. And nothing keeps a member's test site running between deploys: if PostDesk's staging is down when JobDigest deploys, have PostDesk deployed again first.

---

## When the hub's lines speak

`/vid:vid-ecosystem read`, and every build's start and stage close, print a line for anything out of place. These came from the scratch run of this toy (one name misspelt on purpose):

| Line | What it means | What to do |
|---|---|---|
| `eco-seam SEAM-002 names no peer:` | a seam row of a member system says no system it reaches | answer ViD's question: the member it reaches, or `outside` |
| `eco-seam SEAM-002 contract copy of I-01 v1 differs from the hub at <pin>` | JobDigest's copy of the contract is not the hub's at its pin: someone edited it | let ViD land the hub's copy again; a copy is never edited |
| `eco-seam SEAM-002 peer: post-desk is neither a member nor outside`, and with it `eco-seam SEAM-002 its peer is post-desk, but I-01 is provided by postdesk` | a seam names a system the hub does not know (a misspelling, or a system not on the hub yet), so it is not the provider its pin names | correct the name, or have that system join |
| `eco-seam SEAM-001 no seam row of INVENTORY.md has this id (the via of outside/roster)` | the block pins through a seam the inventory does not hold | answer ViD's question: the seam row, or the pin |
| `eco-index` | the system's `index.md` on the hub is not what its block now generates (before its join is merged, it has none) | propose the index |
| `hub-changed <commit>` | the hub moved since this system last looked | ViD judges it against this system's spec and asks you about what touches it |

The read also says when PostDesk's own block and the hub's copy of it drift apart, or when a version is offered with no contract block: in each case, ask ViD to propose the difference, or to land it.

---

## In GitHub auto and GitHub manual

Everything above holds in GitHub auto and GitHub manual: the hub and its verbs, the two blocks, the copy, `peer:`, the seam's contract value, the provider row and the stand-in rule. What differs is who does the work, and where:

- **Proposals.** In GitHub auto ViD opens each hub pull request itself; in GitHub manual it does so on your words, or lays the files out as here. Accepting stays yours, in every mode.
- **The hub's read** is part of every call's read of GitHub, not only a build's start.
- **The provider row** is placed in a step by ViD's planner; the dev side writes and runs its test, and ViD reads the result.
- **The stand-ins** are written by the dev side's test author: ViD's DevAgent in GitHub auto, your team's agents in GitHub manual. The ticket that holds JobDigest's seam to PostDesk carries the stand-in rule in one line, so a dev side that never read this tutorial builds the same stand-in.
- **Staging.** The dev side deploys and reports each seam. For JobDigest's seam to PostDesk, *real* means a deployed copy of PostDesk serving v1, and its address is asked of you as a question on the ticket. A seam reported as still a stand-in comes to your list, and you rule whether that is an accepted limit or must be done again. In GitHub auto ViD's DevAgent deploys each test site to the project's chosen host; copies on your own machine are for a test alone.

---

## What you have done

1. Made a hub, and two ViD projects that each describe their side of a link.
2. Defined one ecosystem from them, with the mismatches put to you.
3. Had PostDesk publish a contract whose examples say what is promised and what is free, and proved by PostDesk's own code.
4. Had JobDigest pin that contract and build against a stand-in made from it alone, at the same time as PostDesk was built.
5. Kept Roster, the legacy, and the job boards as outside systems, their stand-ins corrected by their real answers at staging.
6. Seen what staging proves, and what is not proved yet.
