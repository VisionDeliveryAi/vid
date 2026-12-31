---
name: vid-connect
description: Internal — the start and the end of every ViD call in ticket mode, in both GitHub modes, one line each. The connect, for every caller (/vid run, /vid next, /vid mode and every direct call): the refresh of checks/ first, the mode, the repositories, the records' restore, the lock, the notices, GitHub's access check and the call's stage, then Slack. The run's start, for /vid run alone: the run's stage, its state, the watcher, the context line and the dev side's start. At the end the call's stage ended, the records saved and the lock freed. Not a verb.
---

# vid-connect

One job: connect a call, and close it. It decides nothing. Every rule is in `checks/connect.sh` and `checks/github.sh` (GM-4 F2).

## In every call

- **What the owner must read stands in the message that ends your turn:** each question to them, in its full form, each thing only they can do, and each line a command has you `say to the owner now`. What you say between two commands can reach them shortened, or not at all, so keep these for that message, and say there only once what this turn has for them. Only a line the call itself puts last comes after them. In a run nobody can write to (`claude -p`), which has one turn, say them at once instead. In ViD's app, where `VID_APP` is `1`, a person can write, so this is no such run.
- **Dates (FB-5 C1).** A date or a time written anywhere is read from a command (`date -u +%Y-%m-%d`, `date -u +%Y-%m-%dT%H:%M:%SZ`), never from the conversation.
- **Papers worth keeping (RECORDS-REPO R4).** A draft, a review or a reading note worth keeping goes in `.vid/next/papers/`, which is saved with the records; anywhere else under `.vid/`, it is on this machine alone.
- **Search, then ask (FB-5 C3).** Before a question to the owner, search the answers, the decisions and the spec: a line that settles it is done and told in one line, never asked. Before saying that the spec settles something, quote the line's id and words: with no line, it is open, and the owner's.

## The connect, for every caller

**With `.vid/spec-folder` there,** this is a spec folder, where a change to the spec is prepared: `SPEC-FOLDER.md` beside this file is the whole of the start and the end. It is for five
verbs, vid-add, vid-fix, vid-stage, vid-incorporate and vid-design; called by any other, start nothing, say in one line that the verb belongs to the delivery's own folder, and stop.

1. `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start`, the plugin's own copy, from the project's top level, with the Bash tool's timeout at 600000. In an empty folder
   with a state repository named, `--state <owner/name>`: the records are restored from it first, and a repository that is not
   private is refused. It runs the mode, the repositories, the records' restore and the lock first, then the refresh of
   `checks/`, the notices, `github.sh access` and the stage. Say each line it prints, in plain
   words, as your own text before the next command: the owner sees nothing a command prints. Never left out: the version when it was
   updated (`refresh: refreshed <version> …`), and `connect home-place:`.
   - `update:` ViD's look for a new version of itself, once a day at most, before anything else. Say it in one plain line; for `update: ask`, a hotfix or a held version, invoke the `vid-update` skill. `update: look again …` is for you, not for the person: `skills/CODEX.md`, "ViD's updates". It ends nothing: go on.
   - `connect mode:` a refusal, said in one line as it prints it; nothing is recorded and no lock is held. A project whose `.vid/RUN-STATE.md` does not say `mode: tickets`: "this project is not in ticket mode". A project the old ticket mode planned (0.26.10.28.1, stage 9 R4) — `mode: tickets`, a `.vid/tickets/` folder and no `.vid/tw/settings`: "This project was planned by the old ticket mode; re-plan it with /vid plan.". A project recorded in GitHub team, which is retired (FB-1 C1): "this project is recorded in GitHub team, which is retired: /vid mode manual moves it to GitHub manual"; only `/vid mode`'s own call passes, to move it over. With no `state-repo:` in `.vid/tw/settings`, in GitHub manual (GM M15) and, in GitHub auto, while nothing of the project was ever saved (RECORDS-REPO R1): ask the owner for it as the line says. The run's start in GitHub manual (GM-1 S1): "this project is in GitHub manual: call /vid next"; `checks/round.sh` refuses too, as a backstop.
   - `connect records-move:` (RECORDS-REPO R2) a move of the records that stopped goes on by itself, before anything else; nobody is asked again. Say what it prints. When it could not go on yet but the records are whole in one place, the start goes on too; when it stopped between the two places, the call ends with the reason, and the next one goes on with it.
   - `connect repo:`, `connect spec-repo:`, `connect state-repo:` (FB-2 A1): for each repository `.vid/tw/settings` names, the code repository `repo:`, ViD's spec repository `spec-repo:` and its state repository `state-repo:`, when `.vid/tw/log` has no line for it under the name the settings hold now, `github.sh code-setup`, `spec-setup --make-only` or `state-setup` makes it, private and empty, or checks the one named (the spec and state repositories private; the code repository used as it is). A state repository that exists and holds things of others is refused, naming them: ask for another name (RECORDS-REPO R1). One refused because the project's records are in the spec repository already: "Moving the records" below, with that name. With `layout: one` in GitHub manual there is no spec repository: ViD's export is kept in the project (FB-3 B2), so `connect spec-repo:` is not made, whatever the key says. Naming a repository at the setup is the owner's yes to make it. It exports nothing (the first export is a move's or the round's, under the lock). When the settings name a `spec-repo:`, unless the project is in GitHub manual with `layout: one`, or `sh "${CLAUDE_PLUGIN_ROOT}/checks/devagent-start.sh" mode` prints `auto` (GitHub auto, v0.26.10.28.8 R10: ViD's own DevAgent works on the owner's same `gh` sign-in, and needs no read access given), tell the owner, in one line, to give DevAgent read access to it and to the code repository.
   - `connect records:` `github.sh state-restore`, which brings a folder behind the records up to date and does nothing to one that is current. When the line names `.vid/replaced/` (FP-P2 REC-2: the restore kept this folder's earlier records there before it replaced them), tell the owner in one plain line that this folder's earlier records were kept aside there, in case something made here was not saved.
   - `connect lock:` `github.sh lock-take`. If it refuses, say what it said in plain words, write nothing, and end: `run:` belongs to the session that holds the lock. A lock not renewed for 15 minutes may be taken, and the refusal says when. Where the refusal says that the owner's word opens it now, ask once: "Another conversation holds this run. Did you close it?" On a yes, run `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" lock-free --closed "<their words>"`, then the same start again. Where it says that the conversation still runs on this computer, name that: they end it there, or go on in it.
   - `connect spec-home:` (SPEC-ON-GITHUB R1) the spec's own repository, made private or used, once, when the settings name one. `not ready`: the reason stands above it and the call ends; one that is public, or holds things of others: ask for another name.
   - `connect in-charge:` (SPEC-ON-GITHUB R6) who is in charge: one person at a time, whose yes counts.
     - `<login>` alone: who is in charge is now on record. Say it, and go on.
     - `<login> is in charge since <date>; no lock is held`: the call ended, nothing changed. Ask once: "<login> is in charge of this delivery. Do you take it over? They can no longer approve changes from their folder then." On a yes, the same start with its same options and `--take-over "<their words>"`; on a no, end. The owner's own login there means another folder of theirs: say so, and ask the same.
     - `<login> runs the delivery since <date>: ask them for your change, or go on with it by /vid:vid-run <state repo>; no lock is held`: say it as written, and end. It is no take-over question.
     - `who is signed in to GitHub could not be read, or not recorded; no lock is held`: say why, from the lines above it, and end.
   - `connect refresh:` the refresh prints `refresh: current`, or copies the plugin's `checks/` less ViD's own cases over `./checks/` and commits it alone (`VID_ROLE=fix`, `Refresh checks/ to VID <version>`). ViD's own cases are the files of `checks/selftest/cases/` that `checks/selftest/shipped` names, and those an older ViD published and a later one removed (`checks/selftest/retired`): a project never runs them, so it does not carry them, and the refresh removes any the project holds, in that same commit (call-cost §6.1); a case the project generated is never named there and is kept.
   - The WSL notice (0.26.11.1.3, R2), `sh "${CLAUDE_PLUGIN_ROOT}/checks/lib/wsl.sh" notice`, which the connect runs: it prints nothing except once on a native Windows shell with no answer recorded for this PC: there it checks that WSL starts, records the answer and prints one line. Show the owner that line as written, and go on; it asks nothing.
   - `connect hooks:` the commit checks (FB-1 A1), `connect.sh hooks`, which the start runs right after the notices. With `core.hooksPath` already set, by ViD or another tool, it prints nothing. Else it runs the project's courts on the tree: all passing, it switches the checks on and says that a commit made by hand now needs the message lines `REQs:`, `Decisions:` and `Seams:`; one refusing, it prints a `refused by <court>` line for each, and that the next call switches them on once those are closed. Show the owner those lines as written, and go on; they never end the call.
   - `connect access …`: GitHub's access check, one line a part.
   - `connect contract:` after an update of ViD or a change of mode, the number of the contract with the dev side: in GitHub auto it is now on the labels, once, and nothing is asked; in GitHub manual, when it says so, the page for the team is to be handed over again. One that failed ends the call, and the next tries again.
   - `connect slack-direct:` (GitHub manual) ask the owner now, this once, in the vid-answer skill's form ("The form of a question"): may ViD read the direct messages people write to them on Slack, so that
     nothing asked there is missed? Only messages that reached them. The messages stay on this machine; one sentence of ViD's own on what each asks of them is saved with the
     project's records. Record their yes or no,
     `sh checks/planner.sh setup slack-direct <on|off> --words "<their words>"`; with no answer go on: it stays off, and is not asked again.
   - `connect records-place:` (RECORDS-REPO R1) a project saved or approved before its records had a repository of their own: who can open the spec repository they are in, and how to move them. Say it as written, and go on; it asks nothing. When the owner names a repository, "Moving the records" below.
   - `connect home-place:` (SPEC-ON-GITHUB R8) the spec has no repository of its own yet. Say it as written, and go on; it asks nothing. When the owner names one, `sh checks/planner.sh setup spec-home <owner/name> --words "<their words>"`: naming it is their yes, and the next start makes it, private, and puts the spec there. Refused: say why, and ask for another name.
   - `connect stage:` the call's stage, opened once (`stage name=replan`), so every script the call runs finds the gate on and
     opens none of its own; or none, when a stage holds the gate on already. With `--run` (/vid run's alone), the run's start
     below in its place.

   By its exit:
   - 0, `connect: ready`: go on.
   - 3, the refresh waits, and the lock is freed. With `newer checks/ from <v>: this conversation runs <own>`, another conversation on a newer ViD brought the project's checks up to date: tell the owner to open a new
     conversation, which has the newer ViD, and that a yes here is only for going back to the older one on purpose; `refresh-no` then records nothing, and the call ends. Otherwise it lists the local edits a copy of `checks/` would overwrite. Show the owner the
     list and ask once. On a yes, run `connect.sh start --yes` at once, with the same options. On a no, record it,
     `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" refresh-no "<their words>"`, the one record of that no, and end the call: every
     later call ends at the refresh until the owner says yes.
   - 1, a refusal or GitHub not ready: end the call. The lock is not held: the script frees it.
2. **Slack.** Read `slack-channels:` in `.vid/tw/settings`.
   - `none`, or no such line: say "Slack: not used".
   - Otherwise say first "Slack: last read <time> ago", from the newest `slack-read` event in `.vid/metrics-events` (its
     last `at=`), or "Slack: never read" with none. Then say whether this session has a Slack connector's tools (a tool
     whose name holds `slack` and reads a channel). With none, say "Slack: no connector in this session". With one,
     read each channel the setup names since its mark, and the messages in those channels since that mark that mention
     the owner (thread replies too), and in GitHub manual, where `slack-direct:` is `on`, the owner's direct messages, by the `vid-read` skill's Slack steps: each matched to
     its `#<n>`, its text in no saved record, the mark advanced.
     Say for each "Slack <channel>: read" or "Slack <channel>: not read, <why>". Then record the read,
     `sh checks/event.sh 'slack-read channels=<k> messages=<m>'`, the channels read and the messages read in all.
   - A Slack line not ready is said, and the call goes on: Slack never stops a call.

## Moving the records (RECORDS-REPO R2)

The owner names a private repository for ViD's records, in answer to the `connect records-place:` line or by themselves. Before
anything runs, say which accounts can open the records now, the new repository's name, that the old records branch is then removed from the spec
repository, and the limit: what could be read before may have been copied, and GitHub may keep removed commits for a time. On
their yes to that, and not before, `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" state-move <owner/name> --words "<their yes>"`, in
the background: nothing else runs or is saved until its notice comes. Exit 0: say its last line. Exit 4: the records are whole in one place; say the line and go
on, the next start ends the move. Exit 1 with a name refused: nothing was made or moved; ask for another. Any other exit 1: end the call,
and start it again, which goes on with the move. A line saying the owner's yes is not on record: ask for it again, and run the act with the same name and their words. Never change `state-repo:` any other way.

## The records and the spec, saved (SPEC-ON-GITHUB R2, R3)

A save puts the spec in its home first, then the records. Say these lines when a save or a start prints them:
- `ViD github: commits not made by this delivery were on the home's main: kept on vid-kept/<time>`: somebody changed the spec's home by hand. "Someone put changes straight into <home>. They are kept there on the branch vid-kept/<time>, and are not in the spec. If one belongs in it, tell me which, and I make it a change of the spec."
- `…; commits the saved records do not name are kept here on the branch vid-kept/<time>`, at the end of a start's line on this folder's records: "Changes made to the spec in this folder were never saved to GitHub, and the delivery went on elsewhere. They are kept here on the branch vid-kept/<time>, and are not in the spec. If one belongs in it, tell me which, and I make it a change of the spec."
- `… is not as this folder left it: <why> Nothing is saved; the next start goes on from there`: someone else opened the spec, or went on from another folder. Say it, and end the call: the next start asks who goes on.
- `the spec is not saved on GitHub yet: <why>`, from an export, `/vid run`'s round, a decision or the apply: what waits on the spec is not posted, and is tried again at the next round or call. Say once, in one line, what is not saved, why, and what the owner can do about it (their access, a repository's rule). In `/vid run` it is an error like any other: the third running stops the run.
- `you can open the records in <state repo> but not the spec's home <home>: its owner lets you in on GitHub`: say it, and end.

## The run's start, /vid run's alone

`connect.sh start --run`, for /vid run alone (no other caller passes `--run`), at each `/vid run` start, a resume included, and
again whenever a session takes over. In place of the call's stage, after access, its lines:

- `connect stage:` the run's stage, `stage name=run state=start session=<the session> records=29`.
- `connect run:` the run's state, RUN-STATE's keys: `run: active` unless a pause is recorded, or a hold whose stage has closed (`run: stopped owner asked to hold after stage <N>` with its `stage-closed <N>` line: v0.26.10.26.5), `session:`, `plan: required`, and `run state=active` recorded. A recorded pause, `run: stopped owner asked to pause`, stays: the session keeps reading and deciding while something is out, and `round.sh next` publishes nothing.
- `connect watcher:` `sh checks/observe.sh start`, then `sh checks/observe.sh alive`, which exits 0 only when the watcher ticked here within the last 30 minutes. Not alive: tell the owner what it printed; the run is stopped, `run: stopped the watcher is not running`, the records saved and the lock freed, exit 1: end. Its notices are `observe: notice —` lines in the run's heartbeat.
- The context line, `sh checks/brief.sh context`: say its line. Then `sh checks/brief.sh plugins`: give the owner its lines when it names any plugin. It never stops the run. The compaction question is the vid-answer skill's.
- The dev side's start (v0.26.10.28.8, R4), `sh "${CLAUDE_PLUGIN_ROOT}/checks/devagent-start.sh"`, which the run's start runs after the refresh and before the loop. In GitHub auto (the owner's setup answer, `github-mode: auto`) it prints the line that makes DevAgent's work folder, the filled-in job note and where to save it, the first way to start DevAgent (`/vid:vid-devagent <job note>` in a new Claude Code conversation in the work folder, R12), then the background line, and the lines for check, list, used and down; in GitHub manual, or with no answer, it prints nothing. With a registry (the setup's `devagent:` lines, PD §2.6) it prints the start lines by name in place of the job note: `/vid:vid-devagent <owner/repo> <name>`, or, for one registered on a `gpt-` model, `$vid:vid-devagent <owner/repo> <name>` in a Codex conversation, typed in a new conversation opened in that DevAgent's own folder, on any computer with ViD's plugin, and, for one on Claude and this computer alone, `sh <dm.sh> up <owner/repo> <name>` for the background; while the one that does stage work has not declared itself on the registry issue, its lines alone, with the switch of a DevAgent that runs today in both ways; once it has, every DevAgent's. Show the owner devagent-start.sh's output as it is, unchanged, in the message that ends this turn ("In every call"), and go on meanwhile: never run those lines yourself, never write the note, and never wait for the dev side.

## The end

`sh checks/connect.sh end`: the call's stage ended (when the start opened it), the records saved, then the lock freed, one line
each. Run it on every way the call ends once the start held the lock, a failure included. If it exits 1, say which line failed.
In GitHub manual the end first writes the plan by team to the code repository's branch `vid-plan`, whatever the caller, and
prints one line when it wrote or could not; say any `team-plan` line: `team-plan made <commit> <link>`, the branch made, with its
link, for the owner to pass to the team; `team-plan written <commit>`, the team's copy brought up to date; `team-plan unwritten —
<GitHub's words>`, in plain words: GitHub refused the write, the team sees the last version written, nothing is owed, and the next
call tries again. It stops nothing.
In GitHub manual the end's last line is the call's, `call: took <m> min <s> s; <g> GitHub calls`: say it as it prints it, last, a
call whose moves were refused included. `<g>` counts the calls the call made to GitHub, from the start to the lock's free (each gh
call once, a read of several pages among them); the time and the count are the call's folder's, so a call with no folder of its own
prints no such line.
The call's folder (call-cost part 4) is the scripts' own: the start checks the sign-in once and keeps it, with the repositories'
addresses, for every script of the call, and the end removes it. In GitHub auto each round has one of its own (call-cost part 8),
from `round.sh step` to the end of `round.sh next`, which the round's scripts make and remove themselves; nothing to do for it. A sign-in lost during the call is refused with gh's own words, as at
the start: tell the owner to sign in again with `gh auth login`.
In `/vid next` it comes after the moves named and the page (GM-2 T10): every move runs inside the lock the start took and the
stage it opened, and nothing waits on the owner while the lock is held. /vid run ends by its own stops.
