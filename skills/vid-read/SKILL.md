---
name: vid-read
description: The reads of a ViD call in ticket mode, in both GitHub modes: GitHub through the one read, `checks/round.sh read` into `.vid/round/read` (the round read; in GitHub manual each published ticket's body, its sub-issues at every depth and the issues assigned to the owner too), then Slack, when set up, for context alone. Invoked by /vid next; the owner's command `/vid:vid-read` shows it at any time. Use when the owner says "vid read" or asks what ViD reads on GitHub now.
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
   or the last day with none), and the messages in it since that mark that mention the owner, thread replies too.
2. Match each message to a ticket, a sub-issue or a pull request of the code repository: by a `#<n>` in it, or a link to
   one. A message that names none is unmatched.
3. Record one line per message in `.vid/next/slack`, tab-separated: the message's link, what it matched (`#<n>`, or
   `unmatched`), and your own one-line reading of it. Never the message's text, and never a person's name beyond what
   the link holds.
4. Then advance each channel's mark to the newest message read, so no message is read twice across two calls.
5. A team ask seen only on Slack, or a message that mentions the owner, is a line for the owner: where it was said, and for
   a team ask, that it belongs on its ticket.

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
