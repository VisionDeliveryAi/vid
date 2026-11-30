---
name: vid-watch-trace
description: The engineers' watch loop's second part, decide, in GitHub auto and GitHub manual — from a card to a choice: the card's chain from its record to what builds on it, its reach, the questions its family asks with the record's answer beside each, the one rule that picks fine, Ask, Probe, Decide, Raise or doubt, and the experiment written before any probe. Never an owner's verb. Use when an engineer types /vid:vid-watch-trace <card>, asks where a decision came from or what builds on it, or a console line `watch probe <id>` arrives.
---

# /vid:vid-watch-trace <card | commit | ROW | REQ | step>

Decide (ENGINEERS-WATCH EW-2), in the engineer's watch folder, after `vid-watch`'s refresh. Every call is
`sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" …`. The script reads only what `refresh` kept from GitHub; it never reads the code.

## The chain and the reach

- `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" trace <card id | commit | ROW | REQ | step>` prints one chain, a link a line, each with
  its source after ` — `: the DECISIONS.md line; the commit and its `Role:`; the pull request, its heads and its Decisions section;
  the ticket (its step, modules and rows); what it rests on (the answer or requirement it cites); overlaps (`↔`); and what builds on
  it (`→`, the later tickets and the board's unpublished steps). A link no record gives prints `missing`: say it as missing, never
  fill it. From a line of code, read the code yourself to find its commit (the script never does), and trace from that commit.
- `sh "${CLAUDE_PLUGIN_ROOT}/checks/watch.sh" reach <card | step | module>` counts: the rows it binds and how many passed only against
  a stand-in, the merged tickets that build on it, the open and unpublished steps that will, the modules depending on its modules.

## The questions for its family

Put each question with the record's answer beside it (the console's decision page holds them as the card's `questions`); the engineer
answers what the record cannot:

| Family | The questions |
|---|---|
| P. Product | Is the default what a user would expect? Did the owner ever see it? What harm if it is wrong? |
| B. Build | Is the reason sound against the alternatives? Does it fit the spec's decisions on the same items? Is it held by a row? Can it be undone? |
| T. Test | What does the real thing do that the stand-in does not? Would the row fail against the real thing? |
| A. Acceptance | Was the limit or the `note it` right to let through? What would show it was not? |
| O. The owner's | Is there evidence the owner lacks for this ruling? |

## The choice, one rule

| What would settle it | The move |
|---|---|
| the records already answer it | log `fine` |
| the spec, the tickets or the code can answer it | **Ask** |
| only running it can answer it | **Probe**, with the experiment below |
| it is technical and on an open ticket of the engineer's own DevAgent (vid-watch-act's T5) | **Decide** |
| a fact is established, a class is seen, or only the owner can answer | **Raise** |
| not settled, and no time now | log `doubt`: it stays first in its flag for everyone |

Each move is `vid-watch-act`'s.

## The experiment, written before any probe

Before anything runs, write the experiment and show it to the engineer, six lines:

```
claim: <what is believed>
conditions: <the inputs, the data, the state it runs in>
refutes: <what would show the claim wrong>
confirms: <what would show it right>
control: <the same run where the answer is known>
budget: <the time it may take>
```

It runs against a local stack at the traced commit (the watch note's `environment:`), with recorded answers or the engineer's own
sandbox account: never the project's staging or production, and never production data. Its result goes back as vid-watch-act's
probe comment, the experiment's lines as written here, before the run.
