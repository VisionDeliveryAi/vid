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

## The overview

When the owner asks for the overview, or for the whole product or the
plan at a glance (`/vid:vid-view overview`), run in the project:

```
sh "${CLAUDE_PLUGIN_ROOT}/checks/pages.sh" overview
```

It makes one page of the spec in six phases, with its versions, from the
spec and from `OVERVIEW.md`, the texts for people. Then:

1. **`there is no OVERVIEW.md yet`:** say so in plain words, and what it
   takes: one writing of its texts and one reading of the whole spec, by
   an agent that did not write them. Count the requirements first
   (`sh "${CLAUDE_PLUGIN_ROOT}/checks/overview.sh" owed` names each once
   the file has a `## product` entry) and say how many need a text. Start
   only after a yes. The form is in the head of `checks/overview.sh`;
   `owed` names each text still missing, with the `of:` line it needs,
   and `check` each fault of form. Write no text that repeats a
   requirement's wording or a count. The reader checks each text against
   the spec, "gives" and "wrong" first. When both calls print nothing,
   commit `OVERVIEW.md` alone, with no other file, its message ending
   `Decisions: none — texts for people`, and run the call above again.
2. **A `picture` line** names a screen's state, its drawing and where its
   picture goes. Open the drawing in the browser this session looks at
   drawings with, at that state, take one picture 1280 pixels wide, and
   save it at that path. Where a walk's entry has `press:`, write beside
   it, under the same name with `.at`, the four numbers of that control:
   left, top, width and height, in hundredths of the picture. Then run
   the call again. Where no picture can be made, leave it: the page shows
   the screen's name and its file.
3. **An `owed` line** names a text that is missing or out of date. The
   page already shows the requirement's own sentence in its place. Say
   how many are owed; write them when the owner says so.
4. Do what the printed lines say about publishing, and publish nothing
   they do not say to.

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
