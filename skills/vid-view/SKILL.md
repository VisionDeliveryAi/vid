---
name: vid-view
description: Make the project viewer — self-contained HTML snapshots of a ViD project (now, and one for each milestone not yet made, with an index), read from git and ViD's records, each one file that opens offline by double-click. Read-only on the project; writes only into its own folder outside it. Use when the owner says "vid view", asks to see the project, its progress, its evidence or how it changed, or wants a snapshot to share.
---

# /vid view

The project viewer (v0.9.7.4). It shows one ViD project — what is being
built, how far it has got, the evidence behind it, and how all of that
changed — as snapshots, one HTML file each, that open by double-click and
work offline. It changes nothing in the project, commits nothing and asks
the owner nothing.

## Run it

```
sh "${CLAUDE_PLUGIN_ROOT}/viewer/view.sh" <project> [--out <dir>] [--at <commit|UTC time>]
```

- **The project:** the folder the owner names, or the current one. It must
  hold `PRD.md`.
- **Where it writes:** `--out`, else `~/ViD Viewer/<project folder name>/`:
  `index.html`, `now.html`, one `<UTC>-<milestone>.html` per snapshot, and
  `.cache/`. It refuses a folder inside the project.
- **`--at`:** one extra snapshot at a commit or a UTC time
  (`YYYY-MM-DDTHH:MM:SSZ`), marked "requested" in the index and kept by
  later runs.

Run it at the lowest priority on a shared machine (`nice -n 19`). It runs
no tests and starts nothing; it is safe beside a live run.

## What to tell the owner

Relay what it prints, in plain words:
- before it starts, how many snapshots it will compute and, from the
  previous run, an estimate of the time — say it is an estimate;
- at the end, what it made, the time taken and the index's full path, so
  it opens with a click;
- "nothing new" when nothing changed since the last run.

In the GitHub modes, progress and a finish date are the panel's Progress tab, and the date is turned on there.

Point the owner at `index.html` (every snapshot, and the change log across
them) and `now.html` (the latest). Nothing pops up.

## What it reads, and what it does not show

- Test states come from the plugin's own evidence reader, run for each
  moment in a sealed copy of the project's records as they stood then. A
  project whose own `checks/` is older may read some rows differently; the
  snapshot's footer names the rule used.
- A past snapshot shows the moment as recorded. What the records do not
  time — review prose, the wording of a question, the agents working — is
  shown in the latest snapshot only, and the page says so.
- Decisions taken for the owner are listed under what needs the owner,
  from the delegated marks vid-develop records (`metrics.sh delegated`).
- Counts only, never percentages.

## One document as a page

When the owner asks to read one document rather than see the project —
the PRD (`prd`), the technical foundation (`foundation`), the test list
(`tests`), the stages (`stages`), the findings (`findings`), the plan
(`plan`) or the whole book (`book`) — run, in the project:

```
sh "${CLAUDE_PLUGIN_ROOT}/checks/pages.sh" <page>
```

or `all` for every page, and do what its printed lines say: each page's
file and its link where it has one, then whether to ask the owner about
publishing, to publish, or to give each file's path. Publish nothing the
lines do not say to. Unlike the viewer, a page shows the documents as
they stand now, drafts included.

For the team, the product specification (`spec`): the summary and the
goals, the users and their journeys, the scope by phase and every
requirement by feature, with a filter by stage, phase and tier, and none
of the owner's material (answers, decisions, open questions, findings,
history). It is made only by name, never by `all`, and published only on
the owner's yes, as every page.

## When it fails

It stops with one line saying why (no `PRD.md`, no commit, a folder inside
the project, a moment the evidence reader could not read). Relay that
line; do not retry with other arguments unless the owner asks.
