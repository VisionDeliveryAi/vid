---
name: vid-read
description: The reads of a ViD call in ticket mode, in both GitHub modes: GitHub through the one read, `checks/round.sh read` into `.vid/round/read` (the round read; in GitHub manual each published ticket's body, its sub-issues at every depth and the issues assigned to the owner too), then Slack, when set up, for context alone, and in GitHub manual the look, one fresh agent's reading of all that reached the owner since the last. Invoked by /vid next; the owner's command `/vid:vid-read` shows it at any time. Use when the owner says "vid read" or asks what ViD reads on GitHub now.
---

# /vid:vid-read

One job: read, and write down what was read. It decides nothing, and never stops a call: it says what it could not read.

**Called by the owner** as `/vid:vid-read`, in either GitHub mode: inside /vid run's own conversation it uses the run's lock and
leaves it held; anywhere else the vid-connect skill's start first and its end after, however the call ends (GM-4 S0).

## GitHub

`sh checks/round.sh read`: the one read of GitHub (GM-4 F3), `github.sh round-read`'s lines written whole into
`.vid/round/read`; in GitHub manual with the ticket bodies, sub-issues and assignees, which `round.sh` adds itself. Say each
`unread` line it holds, in plain words: what could not be read, and why. In GitHub manual with one repository it also reads the names
and ids of the folder's files, no file's content (FB-4 B1, `.vid/round/folder`); a line saying that read failed is said, and stops nothing. On exit 1 the read failed and the file is as it
was: say the lines it printed.

## Slack, for context alone

Only when `slack-channels:` in `.vid/tw/settings` names channels and this session has a Slack connector's tools. The
vid-connect skill's Slack step runs these steps at every call's connect, /vid run's hourly `update` among them, and records
the read, `slack-read channels=<k> messages=<m>`; a call that has just connected does not run them again here.

1. For each channel, read its messages since its mark in `.vid/next/slack-read` (`<channel> <the newest message's time>`,
   one line a channel; with no line, since GitHub manual was recorded, the newest `mode name=manual` event's time in
   `.vid/metrics-events`; with neither, since the run first started, the oldest `stage name=run state=start` event's time there,
   or the last day with none), and the messages in it since that mark that mention the owner, thread replies too. In GitHub manual with
   `slack-direct: on` in the settings, and never otherwise, read the owner's direct messages the same way, each that someone wrote to them and
   what they answered, and no private message that did not reach them, its mark the line `direct <time>`. In GitHub auto none is read, whatever the
   setting says. While it is not on say "direct messages: not read, off in the setup"; the owner turns it
   on or off in their own words, `sh checks/planner.sh setup slack-direct on --words "<their words>"`.
2. Match each message to a ticket, a sub-issue or a pull request of the code repository: by a `#<n>` in it, or a link to
   one. A message that names none is unmatched.
3. Record one line per message in `.vid/next/slack`, tab-separated: the message's link, what it matched (`#<n>`, or
   `unmatched`), and your own one-line reading of it. Never the message's text, and never a person's name beyond what
   the link holds; a direct message has no line here. In GitHub manual the words of every message read, the owner's own among them, go whole, as
   they were written, to the end of `.vid/round/look/chat`: `- <time in UTC>, <#channel, or direct message>, <who>, <link>`, then the words, each line
   indented; and for each place a line at the end of `.vid/round/look/places`, `read — <channel>` or `not read — <channel>: <why>`, the direct
   messages' place `direct messages`. These two files stay on this machine: no word of a message goes into a record that is saved.
4. Then advance each channel's mark to the newest message read, so no message is read twice across two calls. In GitHub manual write the mark in
   `.vid/round/look/marks`, the same lines, and start from there where it has a line: `.vid/next/slack-read` moves when the words were looked at.
5. In GitHub auto a team ask seen only on Slack, or a message that mentions the owner, is a line for the owner: where it was said, and for
   a team ask, that it belongs on its ticket. In GitHub manual the look says what is one.

## The words, and the look (GitHub manual)

**The words.** The read writes what people wrote since the last look into `.vid/round/said/<n>.md` (`checks/look.sh`): their own words, each
with who, when and the link, never a summary, and at its head each place that was not read. The folder stays on this machine, is never saved,
committed or shared, and is there for whoever needs what was said, not for the look alone. Say its "Not read" lines when they changed.

**The look.** One fresh agent reads those words whole, never you: you have read them in pieces, and this conversation colours them. The read
prints `look due — <k> on GitHub, <m> in chat: .vid/round/said/<n>.md` when anyone wrote anything; with no such line there is nothing to look at.
More than one agent can read is in several files, `…, in <f> files: .vid/round/said/<n>.md to <n>-<f>.md`: one look, its files read side by side.

1. At that line, spawn one fresh `vid:grader` agent (the Agent tool, no model override, in the background, the call going on) with the
   repository's path, `${CLAUDE_PLUGIN_ROOT}/skills/vid-read/passes/look.md` and the two paths, `.vid/round/said/<n>.md` and `.vid/round/look/list-<n>`, and nothing else: not what you think waits.
   With several files, one agent for each, up to four side by side, each given its own file and that one list; before each group
   `sh checks/github.sh lock-renew`, since a lock goes cold in 900 seconds. A line that ends `still to read: <files>` is a look an earlier read began: agents for those alone.
2. Before the call's sort, once it ends: `sh checks/look.sh done <n>`. Each `waits B<n> — <words>` is a new item of the
   owner's list, which the sort places as any other; `settled B<n> — <why>`, one closed; `known B<n> — <words>`, a message
   named before that changed, or an item closed already: say it. Refused: the same agent corrects the line it names,
   once. Still refused, or no answer: say "the look was not made", and go on. The next call makes it again, whole. A later
   `look due` line with another `<n>` in the same call: another agent for it, the first one's answer left.
   With several files, `done` takes all answers or none, and names each file whose answer is missing or refused. Ask for those once more, each for its
   own file alone (a missing one by a fresh agent), then `done` again. Still not all: say "the look was not made" and which files are missing, and go on:
   the answers that are there stay, and the next call asks for the others alone.
3. A file that was asked for again in a later call too and still has no right answer: tell the owner which one, its path, and that the rest of the
   look waits for it. Only on their word write the one line `unread — <why>` as its answer; `done` then takes the look and says `unread <the file's path> — <why>`: say that too. Never on your own.

`look unread — <why>` is said in one line: GitHub is looked at again at the next call. A chat item is done once a reply to it is sent (the
vid-slack skill), so an answer given on GitHub to a question asked in chat still owes them that pointer: draft it.

**The watch read** (ENGINEERS-WATCH EW-4.1), while `.vid/tw/settings` names an engineer (`watcher:`) or the team lead: after the round read
the open watch issues are read whole, one paged GET by the watch label with no search, and each registered engineer's open log's
comments, into `.vid/round/watch`, never into the read: in GitHub auto at the round's step alone (the wait's tick reads none, so a new
finding wakes no wait), in GitHub manual inside the one read. A finding by a login on no `watcher:` line and not the team lead's is not
read. Every limited read of open issues leaves the watch issues out by `-label:<prefix>watch`, so a crowded watch never cuts a ticket out
of the read; the open tickets' states are read by their label, each one on record the list lacks viewed directly. A failed watch read
keeps the last one whole and is said, `watch unread — <why>`; it is never a line of the read, so no part of the call reads as unread.

**The hub** (ECOSYSTEM EC-3.1), in a system of an ecosystem (a `vid-ecosystem` block in ARCHITECTURE.md, or `.vid/ecosystem`): right
after the round read, `round.sh` reads the hub too (`checks/ecosystem.sh read`, two GETs on the hub and no fetch while nothing moved),
its lines kept in `.vid/round/eco` for the vid-triggers skill; a hub read that fails is said and stops nothing.

Never post to Slack: a post is the vid-slack skill's alone, on the owner's own `send S-<n>`.
Nothing read there changes a record, decides, answers or counts as a report, and your reading of a message never goes into a
ticket or the spec. GitHub is the source of truth.
