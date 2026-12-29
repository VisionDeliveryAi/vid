---
name: vid-tell
description: ViD's messages to the dev side, in ticket mode, in both GitHub modes — one short message on an open issue, of one of three kinds (go, what it waited on may proceed; do, do this, it needs no commit; note, know this), in plain product words, through one entry, `checks/tell.sh post`; what came of each, read from the round's own read; every one listed. In GitHub auto /vid run posts them itself and its DevAgent answers each; in GitHub manual one goes only on the owner's words, as /vid next's move `tell`. `/vid:vid-tell list` shows them all. Use when the owner says "vid tell", asks to tell or ask the dev team something on an issue, or asks what ViD told them and whether it was read.
---

# /vid:vid-tell

A message is how ViD says something to the dev side on an issue, outside a ticket, an answer to a `Question:` and an okay: those three
keep their own ways. `checks/tell.sh` holds every rule and check (its header says each); this skill holds when and in what words. ViD
posts nothing free-form: never a comment of your own writing by any other way.

**Called by the owner** as `/vid:vid-tell`: inside /vid run's own conversation it uses the run's lock and leaves it held; anywhere
else the vid-connect skill's start first and its end after, however the call ends. `/vid:vid-tell list [#<n>]` is
`sh "${CLAUDE_PLUGIN_ROOT}/checks/tell.sh" list [<n>]`, shown as printed: every message, newest first, its words, its state, its
times and its link.

**The kinds.** `go`: what this issue waited on may proceed; it also takes the blocked label off when no question on the issue is
unanswered. `do`: the DevAgent is to do this now, and it needs no commit (post a comment, push again, close a pull request of its own).
`note`: it is to know this; nothing is to be done. Work that needs a commit is never a message: it is a ticket or a task, the
vid-tickets skill's.

**The words.** One thing a message, in plain product words, for someone who has never seen ViD's records: what, and why in one
sentence. No code, no test, no file's path, nothing that points into ViD's records; text quoted from the issue goes on lines that
begin `> `. The script refuses the rest by name: write it again, never round the check.

1. **Post.** Write the words to a file, then `sh "${CLAUDE_PLUGIN_ROOT}/checks/tell.sh" post <n> <go|do|note> --file <file>`, on the
   open issue it is about; in GitHub auto, one that is about no issue goes on the DevAgent's board, `post board <token> …` (`post
   board - …` for the one unnamed DevAgent), which the script makes when there is none. Say its `told` line in one line, with its
   link. A refusal posted nothing: say why.
2. **What came of it**, in GitHub auto alone. `round.sh step` reads it from its own read and prints nothing while all is well. Its lines:
   - `tell-unread <k> #<n> <minutes>`: tell the owner once, in one line: ViD's message on #<n> has not been read for that long: that
     DevAgent may be stopped, or run an older ViD plugin. It is on their list under Waiting. Never post it again, and ask nobody
     to pass it on: it is there when the DevAgent starts.
   - `tell-undone <k> #<n> <minutes>`: the same, for something asked, read, and not done.
   - `note #<n> <k> DM: done "vid: tell …`, once: the DevAgent has done what was asked; go on with what waited for it.
   - `tell-form <task> proved`: the DevAgent reads messages, so the task held for it goes: the same step publishes it, `published <n>`. Nothing more is yours.
   A question about a message comes as every `question <n> <k>` line does, and is answered so.

**Its speed, again** (GitHub auto). When the owner says to try running test files side by side, or more test environments, again for a DevAgent, that is
`sh "${CLAUDE_PLUGIN_ROOT}/checks/speed.sh" again "<its name, or - for the unnamed one>" "side by side"`, or `"several environments"`: it writes the message, a `do` on that DevAgent's
board, and posts it as above. Only on the owner's word, never by yourself on a `speed` line.

**In GitHub manual** a message goes only on the owner's words. Show them the words, the kind and the issue first; on their yes, the
move of /vid next `tell "#<n>" <go|do|note> <file> "<their words>"`, or `post … --words "<their words>"`. People answer as people do:
no reply is read, none is said to be unread, and there is no board.

**The owner sees the messages** once one was sent, in their list's own section, Messages, and in a GitHub auto run in the Messages tab
of ViD's console: what is open, what was finished in the past day, and all of them. They are never the owner's to do; nothing there is yours to add.
