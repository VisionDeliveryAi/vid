# The overview's texts, after an approval

OVERVIEW.md holds the texts for people behind the overview, the one page of the spec. Every skill that changes the spec comes here once
its approval is in. Where the project has no OVERVIEW.md, or `.vid/spec-folder` is there, do nothing and say nothing: it is made only when
the owner asks for it, and a change handed in never holds it.

While `.vid/pages/overview/cuts` stands after init, a cut of the stages is being asked, and its texts are in the file: write and commit
nothing, and go on; the door after that answer takes this change in too. Where this session did not ask it, tell the person in one line
that a choice of the stages was left open, and ask whether to take it up again (`/vid:vid-stage`) or drop it: dropped, put OVERVIEW.md
back as HEAD holds it, run `sh "${CLAUDE_PLUGIN_ROOT}/checks/pages.sh" stages`, and go on below. With nobody there, record that line for
the owner, where the skill puts what waits for them, and go on with the work.

Nothing waits for these texts. What the approval or the landing calls for comes first, and no other question is asked for them.

1. `sh "${CLAUDE_PLUGIN_ROOT}/checks/overview.sh" owed` names each text missing or out of date.
2. Write what it names by the form in the head of `checks/overview.sh`: short sentences in product words, no
   requirement's wording and no count. Copy each `of:` line as `owed` gives it, never make one up. Take out an entry whose requirement
   is gone. After a re-cut has landed, the entries its sitting wrote lie in `.vid/decide/drafts/<n>/OVERVIEW.md`: take its `order`,
   `stage-decision` and `stage-group` entries from there, in place of the old ones.
   Then look at what `owed` cannot judge, a text that something new overtook while its own source stands word for word: each big
   decision, technical trade-off and gap, the system picture and the walk. What this change made untrue or incomplete is written anew;
   the rest stays. Where a drawing stays as it was and lacks what the change brings, the walk step's `text:` and the feature's `note:`
   say what it does not show yet. A big decision that a later answer changed gets its new text, `was:`, `was-by:` and `of:` the new answer (`was:` is what the owner had said or agreed, never a draft of ViD's); an `of:`
   line without its hash is answered by `owed` with the whole line.
3. Write a `version` entry for each approval after the final wording, which is version 1 and has none, that changed what the page
   shows: `appends:` as `owed` names them, `none` where it brought none; an append an earlier approval left undescribed gets an entry of
   its own, with its own date, and never goes into this one; `yes: you` for the person's own yes, `for you` for one given in their place,
   `by the spec` for what ViD ruled by it. The first plan is one with `steps: planned`, once it is recorded, on
   GitHub once it is ratified (in GitHub manual by `/vid mode manual`); a later change of the plan is one only when the owner approved it.
4. Start no second reader, with one exception: a new trade-off whose `harm:` is `serious` is read by the choice reader
   (`${CLAUDE_PLUGIN_ROOT}/skills/vid-create-prd/passes/choice-reader.md`), on that entry alone.
5. `sh "${CLAUDE_PLUGIN_ROOT}/checks/overview.sh" owed`, then `… check`: repair until both print nothing. The line on `steps: planned` alone
   may stand until the first plan is ratified.
6. Commit OVERVIEW.md alone, with no other file, its message ending `Decisions: none — texts for people`, before the skill's `copy push`
   where it has one. Inside init it waits instead, uncommitted, until the spec commit is made (vid-init, step 7).
7. `sh "${CLAUDE_PLUGIN_ROOT}/checks/pages.sh" overview` makes the page again. A page published before is published again at its link, as
   the lines say; the question on publishing is not asked here. Give the owner the link or the path in one line.

A session that stops before the end loses nothing: until then the page shows the change as not described yet, and the next `owed` names it.
