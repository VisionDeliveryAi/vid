---
name: vid-mode
description: GitHub manual and GitHub auto, both ways — `/vid mode manual` switches a ticket-mode project to GitHub manual and `/vid mode auto` switches it back to GitHub auto, each taking stock of the tickets already published; run again in the mode it is in (in GitHub manual after any hand publish, amendment or spec application), it takes stock again. The switch to auto is refused while an open ticket has sub-issues, a change is pending or a row is to place, and until the plan is ratified again in GitHub auto in the owner's words. The switch changes neither the main branch nor a ticket nor a pull request of the team's repositories; in GitHub manual ViD keeps the plan by team on a branch of its own, `vid-plan`, in the code repository. `/vid mode in-charge <login> "<words>"` hands the delivery to another person, in both GitHub modes. Use when the owner says "vid mode manual" or "vid mode auto", hands the delivery over, or wants ViD to take stock of the published tickets.
---

# /vid:vid-mode

The switch's order, nothing more: every step and check is `checks/mode.sh`'s (GM-1 S2; GM-4 F13), each refusal printed by it.
`/vid:vid-mode auto|manual`: `manual` switches to GitHub manual, or takes stock again in it; `auto` switches from GitHub manual
to GitHub auto, or takes stock again in it (GM M2). From any other mode, `auto` is refused. `/vid:vid-mode in-charge <login> "<words>"` is no switch: "Handing the delivery over", below.
Whatever it asks the owner has the vid-answer skill's form ("The form of a question").

1. **Nothing asked first** (GM-3 S1). The switch finds its own inputs: the register from GitHub and ViD's record, the plan block, PLAN.md
   and the applied commit from ViD's records, each printed `found …` with where it came from. Ask the owner nothing before
   the first run, except, coming from GitHub auto to manual, their words that DevAgent is stopped.
2. **The review.** Invoke the `vid-row-review` skill (GM-4 F12) with the rows `sh checks/planner.sh rows --added` prints; its
   output saved under `.vid/plan/` is the switch's `--review`. With no row added, there is nothing to review: the switch records
   that itself.
3. **The switch.** `sh "${CLAUDE_PLUGIN_ROOT}/checks/mode.sh" manual [--devagent "<their words>"] [--review <f>]`, or
   `sh "${CLAUDE_PLUGIN_ROOT}/checks/mode.sh" auto [--review <f>]`; `--applied, --from, --take-over, --devagent and --to-place`
   are the switch to manual's alone, never passed to auto. While it runs, the panel beside the chat shows its parts, and at a stop
   what it needs; the script says them (FB-3 D2), and you write none. Then by its exit:
   - 5: each `need <input> — <where ViD looked>` line is an input ViD could not find. Ask the owner for those alone, each a
     file or a commit of theirs, saying where ViD looked: the register of the published step tickets (`--register`,
     `<issue number> <step id>` a line), the plan block in the plan grammar `planner.sh check` takes (`--plan`), the
     project's PLAN.md (`--plan-md`), the commit the published tickets were written from (`--applied`), and, when the
     tickets quote rows the spec lacks, the copy they were written from (`--from <folder>`, GM-3 S2: its INVENTORY.md, and
     its PLAN.md and plan records where the project holds none). Run the switch again with them; each one given overrides
     what ViD would find.
   - Whatever the exit, a `folder …` line (FB-4 B1: which commit's spec the code repository's folder holds, told from its files' ids) is
     the first thing to say to the owner, in plain words. When it says another commit's than the applied one, ask which of the two the
     published tickets were written from before going on; their answer is `--applied`. It is a warning: ViD never takes that commit itself.
   - 3: each `ask <key>` line is a setup question. Ask each as /vid plan's setup asks it, record the answer with
     `sh checks/planner.sh setup <key> <answer> --words "<their words>"`, and run the switch again. The answer to
     `state-repo` is also the owner's yes to make that repository, private. When `planner.sh` refuses it and names `state-move`, the
     records are in the spec repository (RECORDS-REPO R2): the vid-connect skill's "Moving the records" moves them, on the owner's yes to what it
     says, and records the answer; then run the switch again.
   - 4: the refresh of `checks/` waits, as in vid-connect: ask once; on a yes run again with `--refresh-yes`, on a no run
     `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" refresh-no "<their words>"` and end.
   - 1, `the connection is not ready`: the lines above it are vid-connect's, each said as that skill says it. At `connect in-charge: <login> is in
     charge since <date>`, on the owner's yes to taking it over run `sh "${CLAUDE_PLUGIN_ROOT}/checks/connect.sh" start --take-over "<their
     words>"`, then the switch again as it was: the switch's own `--take-over` is for rows, never for this.
   - 1: say each refusal in plain words. When the page is written, show it to the owner
     (`.vid/pages/PLAN-PAGE.html`) and tell them what it holds, counts only. Rows to place need their words accepting
     them (`--to-place "<their words>"`; on a take-stock only the rows not accepted before, or changed since, are listed and
     asked); the ratification needs their yes (`--words "<their words>"`; on a take-stock only when the spec or the plan is not
     as last ratified). Before the yes to a switch to GitHub manual the question says, in plain words: ViD changes neither the
     main branch nor a ticket nor a pull request of the team's by it, and keeps the plan by team on a branch of its own,
     `vid-plan`, in the code repository. Rows to take over
     (`take-over-row` lines) need their yes to write those rows into the spec, on the commit the tickets were written from
     and at HEAD (`--take-over "<their words>"`); a `take-over-refused` row has no line in the copy matching the ticket's
     quote: say which and why, and write none. Run the switch again with them, the same flags kept; a take-over already
     made is found recorded and never asked again. A `stages STAGES.md — <why>` flag is a cut the stage court refuses: the fix
     is a commit of the spec, given with `--applied`. Any other refusal is fixed first; the next run goes on from what this
     one wrote.
     The switch to auto's refusals (GM M2), each said as mode.sh prints it, the mode left GitHub manual: `no-auto sub-issues`
     (an open ticket has sub-issues: DevAgent works whole tickets, so the team closes or merges them first), `no-auto pending`
     (a change is pending: the apply brings it to the team, through /vid next), `no-auto to-place` (a row is to place: /vid
     next's re-plan places it). Then the plan is ratified again in GitHub auto: the page shown, and the owner's yes, `--words
     "<their words>"`; until then the switch is refused.
   - 0: say what it recorded, line by line: the inputs found and where each came from, the tickets taken over, those taken over from the body, those not taken
     over, those on record GitHub no longer has (`not-found`), those that look accepted (`looks-accepted`, below), the rows and the ratification kept (`to-place-kept`,
     `ratified-kept`: nothing was asked), each ticket the switch to auto finds `unlabelled`, the rows to place, the rows that differ at the applied commit, the take-over commit and the rows added at HEAD,
     the rows held since and left as they are, the rows taken out of steps not published (and a step left with none, taken
     out), and the mode: `mode: GitHub manual, recorded` or `mode: GitHub manual, re-taken`, `mode: GitHub auto, recorded` or
     `mode: GitHub auto, re-taken`. Once in GitHub auto, /vid:vid-run works the tickets.
     In GitHub manual a last line names the text that tells the team what its reports hold (FB-3 A3):
     `team-reports .vid/plan/TEAM-REPORTS.md new`, `changed` or `unchanged`. At `new` or `changed`, show the owner that file whole
     and say it is theirs to hand to the team; ViD posts it nowhere. At `unchanged`, nothing.
     `/vid:vid-accept-step reports` shows it again at any time. With the team's own rules on record (FB-5 B1.7, the setup's `team-rules`,
     the owner's words alone, never asked) there is no such line: nothing is written or shown.
     `engines not named — …` (FB-3 E2): no engines are on record. Ask the owner which engines the team runs, the primary first, and on
     their words do `/vid:vid-accept-step engines "<them>" "<words>"` (the vid-accept-step skill) once this call has ended.

**Stories already accepted** (FB-3 E1). In GitHub manual the call prints `looks-accepted #<n> <step> <commit or -> <why>` for each ticket
on record whose issue is closed and which ViD has not accepted. It ends nothing and records nothing. After the call has ended (exit 0),
show the list once, in plain words: each ticket's number, its step and its decision comment (the commit, by whom, when), or that it was
closed with none; whether ViD's own review of it is on record (`.vid/decide/review/grade-step-<n>-…`, read as the vid-accept-step skill's
"Several tickets at once" reads it), with each line that review marks broken or unclear (`breached`, `unclear`), or that there is none; and
what is missing, ViD holds no test evidence for them. Such as: "#14, the saved search: closed on 3 Nov, accepted by its comment; ViD has not reviewed it."
Then ask once: accept them as they are, or, where one is not reviewed, ViD reviews those first, by that skill's own review, and shows the list
again. A finding is shown and never refuses the acceptance; ViD reviews none of them unasked, since a list can be long and each review takes time. On their words accepting them,
under the vid-accept-step skill's own start and end (its step 1),
`sh "${CLAUDE_PLUGIN_ROOT}/checks/round.sh" accept --tickets "<n>[@<commit>] …" --outside "<their words>"`, the tickets they named, each
line it prints said as that skill says it; a commit only where they gave one. No answer, or a no: write nothing; the next take-stock
lists them again.

**The team's rules for ViD's posts** (BL2-3 §4), in GitHub manual, the last step after the switch's or the take-stock's exit 0. ViD reads
the team's files and never runs one of them.
1. `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" rules-read`: the team's contributing guides, templates, workflows and the spec folder's
   README at the code repository's main, copied into `.vid/tw/rules-src/` with its labels (`@labels`) and its branch rules
   (`@branch-rules`). Read the copy whole. When a workflow runs a script of the repository, run the read again naming each such script
   (`rules-read <path>…`), and read those too.
2. For each rule the files state or enforce, write one line of the record's grammar (tab-separated; its posts `issue`, `ticket`,
   `spec-ticket`, `ask`, `pr`, `commit`, `branch`, `comment`): `rule <post> <title|section|trailer|first-line|label|parent|parent-list|name>
   <value> <source>`, the source a path read, `labels`, `branch-rules` or `owner`; a `trailer` rule has a sixth field, the team's
   line copied character for character from its source (or from the owner's words, given with the install), and its value is that
   line with one part of it made `{issue}`, every other character kept, or the line itself when it holds no number. The part is the
   team's placeholder for the number alone, however the team writes it; every character the team wrote around it stays outside the
   slot (the team's `Issue: #N` is recorded `Issue: #{issue}` with `Issue: #N` after it, and `Refs: #ISSUE_NUMBER` is recorded
   `Refs: #{issue}`). The install checks only that every other character is the team's, in place, so the slot is yours to mark;
   a `first-line` rule (SP-F70, `pr` alone) is written the same way, for a team whose pull requests begin with a line naming their
   ticket (the team's `ticket: #N` is recorded `ticket: #{issue}` with `ticket: #N` after it): the publish puts it first;
   `form <post> <file>` for the spec publish's ticket,
   the asks, the pull request and the commit (never `ticket`: its form is `issue-form:`), a file of ViD's repository, committed,
   drafted from the team's own template with ViD's text in `{vid-body}` and its title in `{vid-title}`, and, where the team asks for
   a Decisions section in a pull request, `{vid-decisions}` under that heading, in the team's order, with the rule `pr` `section`
   `Decisions` (SP-F70: the publish writes `Decisions: none`, or a line `- <choice> | why: <why>` for each decision new in the export); `unfollowed <post> <the rule
   in words> <source>` for a rule ViD does not follow (a comment's, a branch name ViD's names break). Begin the draft with a
   `source <path> <blob id>` line for each file printed `rules-src`, so the next read knows what was read; with no rule found, the draft
   holds those lines alone. Keep it under `.vid/plan/`.
3. Ask the owner only what the files do not say (for example which issue the spec's tickets go under, when a rule names none), never
   what the copy states. Then show them the list in plain words, a line a rule: followed, met by a form, or not followed and why; and
   each `rules-left` file, which ViD did not read. Before their yes, show each trailer rule as
   `sh "${CLAUDE_PLUGIN_ROOT}/checks/post-rules.sh" trailer <post> 1015 --record <the draft>` prints it, for `pr` and for `commit`,
   and a first-line rule as `first-line pr 1015 --record <the draft>` in place of `trailer <post> 1015 …` does:
   the team's line beside the line ViD will post for issue 1015, so a slot that took in a character of the team's shows there. A rule
   it refuses is drafted again as step 2 says.
4. On their yes: `sh "${CLAUDE_PLUGIN_ROOT}/checks/planner.sh" setup post-rules <the draft> --words "<their words>"`. Say each refusal it
   prints in plain words, mend the draft and show the change before installing again; no yes, nothing installed.

**A team with its own publish route** (`layout: one`): when the draft records a branch rule `unfollowed`, or the owner says the team
keeps its own stamp form or one standing publish pull request, say it once, in one sentence: ViD's own publish puts each export on the branch `vid-spec/<12 hex>`, sets the stamp to the export's commit alone and opens a new pull request each export, closing the older one, so a team with its own branch rule, its own stamp form or one standing publish pull request publishes by its own process instead with `spec-publish: hand`, in GitHub manual: its own branch, its own stamp form (ViD does not read the stamp) and one standing pull request ViD never replaces, set by `sh checks/planner.sh setup spec-publish hand --words "<their words>"`.

On a take-stock with a record, `rules-same` and no `rules-check-failed` or `rules-trailer` line: say nothing and ask nothing. With
`rules-trailer`, a trailer rule the spec publish refuses (recorded without the team's line, or not fitting it): draft that rule
again from the copy as step 2 says, show the change, and install it on the owner's words. With `rules-differ`, show the
changes alone, a line each (a source changed, gone, or a file new on main), and the record changes only on the owner's words. With
`rules-check-failed #<p> <check>`, find that check in the copy (its workflow, the script it runs) and the rule ViD's post broke, and
draft it as any rule; when the copy does not show it, ask the owner what the check said on GitHub, which they can see there. Never
leave such a line without a rule drafted or a sentence saying why none is.

**Handing the delivery over** (SPEC-ON-GITHUB R6), when the person in charge wants someone else to go on. In a `/vid run` conversation, end the
run first, as at the vid-run skill's `run: waiting` stop.
1. `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" hand-over <login>`, without words, even when they have said yes already. It hands nothing over: it prints
   what that person will be able to read and the repositories they need write access to. Tell the person in charge exactly that, and ask
   whether to hand it over. The access is theirs to give, on GitHub: ViD adds nobody.
2. On their yes to that line: `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" hand-over <login> --words "<their words>"`. Say its lines: who is in charge from
   now, and what that person types, `/vid:vid-run <state repo>` in an empty folder, and in GitHub manual `/vid:vid-next` there after it, for
   the person in charge to pass on. Nothing more is approved from this folder.
3. Refused: nothing was handed over; say why. `only they hand it over`: someone else is in charge, and the vid-connect skill's take-over question is
   the other way. `the spec has no home of its own on GitHub yet`: that skill's `connect home-place:` says how one is named.

**What stays readable after the switch** (GM-4 F13): what GitHub manual recorded at a step's end is read in both modes, and the
switch keeps it as it is: each ticket's `step-` decision files and merge lines, and the units' merges in `.vid/decide/unit-merges`,
so the next round in GitHub auto reads each acceptance as a merge.

Four sets of the owner's words, each their own: DevAgent stopped, the take-over, the rows to place, the ratification (the
switch to auto takes the ratification's alone). Never one for another. A switch asks each; a take-stock asks only what is new.
