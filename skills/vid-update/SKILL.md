---
name: vid-update
description: ViD's updates of itself — whether it may update itself on this computer (`/vid:vid-update on` or `off`), an update to the newest stable version at once (`now`), what is installed and what was last looked at (nothing after it), and the commands a person types to take a hotfix, to go back to an older version or to return to the stable versions. Invoked by the other skills when ViD's look prints `update: ask`, a hotfix or a held version. Use when the user says "vid update", "update ViD", "stop updating yourself", "take the hotfix", or asks which version is installed or how to go back.
---

# /vid:vid-update

**In a Codex conversation,** read `../CODEX.md` (from this file's folder) whole first.

One job: ViD's own version on this computer. The script does the work, `sh "${CLAUDE_PLUGIN_ROOT}/checks/update.sh" <what>`, always the plugin's own copy, with the Bash
tool's timeout at 600000. Without `claude` on the PATH it uses the desktop app's own copy; it never signs in. It prints lines that begin `update:`; say each in plain words. It never fails a call, and nothing here stops the work that is under way.

| Typed | Run |
|---|---|
| nothing | `status`: say what it prints. When the question is open, fetch it with `question` and say it (below) |
| `on`, `off`, or an answer to the question | `on "<their words>"` or `off "<their words>"` |
| `now` | `now`. In automated mode only when a person typed it |
| a hotfix, an older version, back to the stable versions | the last two sections |

`off` changes ViD's own look alone. Where `status` says that Claude Code's own auto-update is on for this marketplace, say that `/plugin` switches it.

## `update: ask`: the question

Go on with the work: nothing waits for the answer. Only when this turn is about to end, run `sh "${CLAUDE_PLUGIN_ROOT}/checks/update.sh" question` alone, not in one command with others: as the last command before the wait the turn ends beside, or before the pause or stop where a person reads you. It prints the question's words and marks the question as put, so nothing reminds you of it again: put them once, as they stand, never in a box, in the message that ends the turn, whatever a wait begun after it prints. On Codex, where a turn does not end beside a wait, run it and say them at once. With `update: answered already: …` there is nothing to ask. Nobody answers it for the person, in automated mode neither.

When they answer, now or later, write it with `on` or `off` and their own words. No answer is no yes: ViD does not look, and once the question was put it does not ask again; `/vid:vid-help` and `status` say that the question is open.

## What the look says

- `<new> is installed; this conversation goes on with <old> …`: say it once, with both ways to use it.
- `<v> is a hotfix of the version you have`: it is never installed by itself. Say that it is out, and show the commands below with its number.
- `this ViD is held at <version>`: say why, that a newer version is out, and the commands: for a stable version those without a number, for a hotfix those with its number.
- `this ViD comes from <a folder>`: whoever keeps that folder updates it. There are no commands to show.
- `in Codex ViD does not update itself`: the update by hand in Codex, below.
- `<v> changes how ViD and DevAgent talk …`: say it as it stands. On one computer that runs both, `now`, then DevAgent is started again first.
- `<v> is out. ViD found no claude command here …`: say it as it stands, once: a person updates by it. The commands below need that `claude` command too.
- `<v> could not be installed: …`: say it with its last three sentences.
- `update: look again …` is for you, not for the person: `skills/CODEX.md`, "ViD's updates".
- Any other line: say it. ViD looks again tomorrow.

## A hotfix, an older version, and the return to stable versions

A person types these, in a terminal. **Never run them.** Before you show them:

1. With a version named: `git ls-remote --tags https://github.com/VisionDeliveryAi/vid "v<version>"` must print a line. If it prints none, say that this version does not exist, and stop.
2. `claude plugin list --json`: the installs of ViD there are, each with its scope and its project. `status` gives the marketplace's name, which stands in the first command where it is not `vid`.
3. For an older version, both numbers of its records: `checks/records-version` in `${CLAUDE_PLUGIN_ROOT}`, and the older one's, read at `https://raw.githubusercontent.com/VisionDeliveryAi/vid/v<version>/checks/records-version`. Say both.

Then show, with the version filled in, or without `#v<version>` for the return to the newest stable version:

```
claude plugin marketplace remove vid
claude plugin marketplace add VisionDeliveryAi/vid#v<version>
claude plugin install vid@vid
```

And say:

- **Close every ViD conversation and stop every DevAgent of this computer first.** The first command removes every ViD install.
- The third command is typed once for each install: as it stands for the person's own, with `--scope local` or `--scope project` in the project's folder for a project's. Write out a line for each.
- If the second command fails, or the third for every install, there is no ViD until it is typed again and succeeds. No project loses anything: ViD keeps nothing in the plugin's folder.
- With a version, this computer stays at it and does not update itself, until they return. After the return it updates itself again, if the answer is yes.
- Where a project's shared settings file, `.claude/settings.json`, names ViD's marketplace or ViD, the first command takes those lines out: after the return to stable versions, put the file back with git.
- DevAgent's old start line names the old folder: a new one comes from `/vid:vid-devagent`.
- **An older version is not promised to work.** It may not be able to read records a newer one has written. A new conversation puts the project's `checks/` back to the older version, some versions without asking. The surer way out of a bad version is its hotfix, or the next stable version.

## In Codex

Stop DevAgent first, always: Codex removes the old version's folder at the first command. The update by hand: `codex plugin marketplace upgrade vid`, then `codex plugin add vid@vid`. A hotfix or an older version, and without `--ref` the return:

```
codex plugin marketplace remove vid
codex plugin marketplace add VisionDeliveryAi/vid --ref v<version>
codex plugin add vid@vid
```

After each of them, ViD's hook is trusted again: in the Codex app, Settings, Hooks, Vid; in a terminal, `/hooks`.
