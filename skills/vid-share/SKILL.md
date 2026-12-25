---
name: vid-share
description: Send one run's logs to someone you choose, without making them public — a share bundle of the run's records, its logs folder if you name one, and its conversations, redacted, shown to you, then sent only on your yes to a private repository in your own GitHub account (or an organisation you own), with the person you name invited, or no one; or kept as one file you send by hand. Reads the project and writes only its own folder. Use when the user says "vid share", wants to send a run's logs or findings to someone, or asks how to share a run privately.
---

# /vid:vid-share

One run, one share, each time the user asks (0.26.10.28.7). It works in every mode — local auto, GitHub auto and GitHub manual —
from the project's home (`.vid/home`, when this session's checkout is a builder's worktree). It changes nothing of the
project but its own folder, `.vid/shares/`. It never starts a run, and it writes, reads and runs no DevAgent code.

The scripts hold the order; this skill holds the words. `checks/share.sh` builds, scans and packs the bundle;
`checks/github.sh`'s share subcommands make the repository, push and invite, each reading the repository private and yours
first. Never call `gh` yourself, never ask for, print or store a token, and never send anything the user has not said "send" to.

## DevAgent's side

A DevAgent shares its run by this same skill. Its side is chosen by `/vid:vid-share devagent [<work folder>]`, or when this
conversation's folder holds DevAgent's note, `dm-note.txt`, and no `.vid/`; the work folder is the one named, else this folder.
Everything below holds for it, with only these differences:

- The scripts are the plugin's: every `sh checks/share.sh …` below is `sh "${CLAUDE_PLUGIN_ROOT}/checks/share.sh" …`, and every
  `sh checks/github.sh …` is `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" …`.
- The build takes `--devagent '<work folder>'`, and never `--logs`: the work folder is the logs, its clones, checkouts, caches,
  earlier shares and the product's data and dumps left out. No logs folder is asked; `--leave-out logs` still leaves it out.
- Every `.vid/shares/` below is `<work folder>/shares/`: the bundle, its summary, `.known` and review page. The summary's folder
  is relative to the work folder.
- The run's default name is `<yyyy-mm>-devagent-<project>`, with the DevAgent's name in it for a named one; the project is the
  code repository's name.
- In the conversation way, while DevAgent works or waits, a conversation in its work folder goes on with DevAgent's wait at
  each turn's end. So share from a conversation opened in another folder (not a ViD project), naming the work folder, or after
  DevAgent is stopped with "stop".

## 1. Build

Ask, one at a time, never in one message, taking a plain default when the user does not care:

- **The run's name**, `<yyyy-mm>-<mode>-<short-name>`, the short name from the project; the user can change it.
- **A logs folder**, if any: in GitHub auto, the dev side's work folder. In GitHub manual, the team's side is out of reach,
  and the bundle says so.
- **Further sessions**, by their exact path or id, such as the dev side's own: ViD's events name only the sessions of this home.
- **Words to redact** beyond the built-in kinds: written to a file the build reads, never on a command line.

Then build, with those answers:
`sh checks/share.sh build --run <run> [--logs <folder>] [--session <path or id>]... [--redact-file <file>] [--leave-out conversations|logs]...`.
It writes the bundle under `.vid/shares/<run>/`, with its summary, `.vid/shares/<run>.summary`, beside it (and `.vid/shares/<run>.known`,
the personal values the scan needs, and `.vid/shares/<run>.review`, the review page; neither ever leaves the machine). Its last line
says the scan's result and how many files were left out. Read what you show the user from the summary. If the build refuses the run's name because it holds a value redaction covers (a person's name, the
user name), ask for another name and build again.
On Windows the build can take a few minutes; tell the user so before it starts.

## 2. Show it, then ask

Before any question about sending, show from the summary, in plain words:

- where the bundle is, its size, and its parts with their file counts;
- the redaction counts by kind;
- **the scan's result, always with the number of files left out**, from the summary's `left-out-files` line, by reason: never say
  "scan clean" without it (PH-4). The folders left out whole, such as clones and caches, are no files of that number: they have rows
  of their own;
- what was left out, and why, and what is missing. A file named `<name>@<commit>.ts`, which reads as a mail address, is in the share
  as `<name>-at-<commit>.ts` when the commit is one of the project's;
- that **the conversations carry your own CLAUDE.md, your memory files, and anything a tool printed** during the run, and that
  you may leave the conversations out;
- that **what people said in chat is left out**, when the summary has a `left-out chat` line: `[REDACTED:chat]` stands in its place in the
  records and the conversations. But **ViD's own sentences to you that repeat a chat message stay**, as do chat words you typed or pasted:
  no script can tell them apart, so read for them, or leave the conversations out;
- that **a pattern catches only what it knows**: look at the bundle yourself before you send it;
- **what is caught for certain, what by rule, and what is not caught**, in plain words from the summary's `caught-certain`,
  `caught-by-rule` and `not-caught` lines: say plainly that a secret or a person's data in a form the rules do not know is sent as it is,
  and that a secret value in quotes written over several real lines is hidden only on its first; with its line breaks written as
  escapes (a backslash and an n), to its closing quote within 8,192 characters;
- **the review page**, `.vid/shares/<run>.review`, and its two counts from the summary's `review` line: **what you typed** in the
  run's main sessions, as it would be sent, and the product's data files the conversations touched (fixtures, seeds, test data),
  where personal data typed into them reached the conversations. Ask the user to **read what they typed, at least**, before they
  answer.

Then ask **one question, with three answers:**

1. **send** — to a private GitHub repository in your account (below);
2. **file** — keep it as one file you can send by hand: `sh checks/share.sh pack .vid/shares/<run>`, and say its path;
3. **stop** — the bundle stays where it is, and nothing more happens.

**Leaving parts out:** if the user wants the conversations, or the logs, left out, rebuild with `--leave-out conversations` or `--leave-out logs` and show
it all again before asking again. Nothing is sent without "send".

## 3. Send

1. **The login.** `sh checks/github.sh share-login`. If it fails, say there is no GitHub login, so the bundle stays a file
   they can send by hand, and offer **file**.
2. **Whose account.** Ask whether the repository goes in their own account or in an organisation they own, and say in one
   line: **read-only access for a person you invite needs an organisation's repository**; this cannot be changed after the push.
   The repository's name has a default, `vid-shares`, which the user can change. Make it only on their yes:
   `sh checks/github.sh share-create --repo <owner>/<name>` (always private).
3. **The push.** `sh checks/github.sh share-push --repo <owner>/<name> --project <project> --run <run> .vid/shares/<run>`. It
   scans the bundle again first and refuses on anything left, saying which file and which kind; then tell the user, and stop.
   A run folder already in the repository is never overwritten: offer another run name.
4. **Who is invited: the user says.** Ask which GitHub account to invite, or **none**. There is no default: never suggest an
   account.
   - **None:** the repository stays private and nothing is invited. Say how to invite someone later: the repository's
     Settings, then Collaborators (or Collaborators and teams), then Add people.
   - **A name:** first say, in these words or plainer:

     > On a repository in a personal account, GitHub gives every invited person write access, not read only: they will be able to read, push and change it. A personal account's repository can invite only people, not an organisation. If you want read-only access, make the repository in an organisation you own; there you can give the Read role to a person, or to one of that organisation's own teams.

     Then ask **a second, separate yes** to invite. Only after that yes:
     `sh checks/github.sh share-invite --repo <owner>/<name> --who <login> --shown-write-words --second-yes`.
     In an organisation's repository the person is invited with the Read role; a team is added by hand, as the words say.
     An account that reads as an organisation is refused on a personal account's repository; an invitation pending or
     accepted is not sent again.
5. **At the end, say what was done:** the repository, the run's folder in it (`projects/<project>/<run>/`), whether an
   invitation went and to whom, and how to take that access away later (the repository's Settings, then Collaborators, then
   Remove) — or, with no one invited, how to invite someone later.
