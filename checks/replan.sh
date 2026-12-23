#!/bin/sh
# Purpose: GitHub manual's re-plan analysis and its apply (GM-3 U3, U4, U5; GM M10): what the analysis covers, the candidate plan
# checked against the re-plan rules, the proposal and its page, and the apply move on the owner's one yes. Run at the top of ViD's
# repository, in GitHub manual alone (lib.sh manual). All but apply record nothing and post nothing: no event, no plan change,
# nothing under .vid/plan/ or .vid/plans/, no call to GitHub; analyse writes only .vid/next/proposal/ (whole) and its page, .vid/pages/REPLAN-PAGE.html. The rules are read where they stand
# (skills/vid-replan/SKILL.md says where); this script holds the checks. Its two scratch copies take .vid/ by lib.sh's one list (vid_scratch,
# FP-P2 F-052), the share bundles and the live locks left out.
#   scope [<kind> [<subject>]]… [without #<n> <id> | without <step>]…
#              FB-4 A3, A4: first, before every other read, what the analysis and its apply need, met or missing, one line each, none of
#              which refuses (what refuses, refuses after the list, in its own words): `needs <what> <met|missing> <analysis|apply>
#              <who supplies it: owner, ViD or team> <what stands, or the command>`, what being read (kept, of this call, whole), spec
#              (committed, readable at HEAD, the stage court's own, the applied version named; no export is made or read), records (the
#              writer's at HEAD, next.sh pending, changes and triggers), folder (B1's read kept, the spec the folder holds) and accepted
#              (the tickets closed and not accepted) for the analysis, folder and accepted never ending it; call (the call's stage),
#              engines, settings (writer.sh gate less the ratification, the issue form at HEAD, and, with layout: one, spec-publish:
#              not hand and the team's rules on record, each refusal of post-rules.sh trailer pr and commit and first-line pr, which the
#              spec publish checks before any write; SP-F70: with the rules on record, that the read found them changed since (lib.sh
#              ruleschg); both ending "— /vid:vid-mode manual takes stock again") and publish (layout: one with
#              spec-publish: hand, the team's, after the apply) for the apply. Then
#              what an analysis with these arguments covers, tab-separated, one line each: `target <HEAD>`, `applied <commit>`;
#              next.sh pending's lines as it prints them (a failure, or an `unread` line, refuses: nothing pending is never read
#              from a failed read); `moved-stage <id> <stage at the applied commit> <stage at HEAD>` for each row whose stage the
#              planner's rows table gives otherwise at HEAD (GM-3 U1's moved-stage, read from the same two tables); `to-place <id>
#              <place> <words>` (.vid/tw/to-place); `team-in #<n> <id> <evidence>`, each team addition next.sh changes lists
#              pending-only (U5) that the analysis takes into ticket n's step, and `team-out #<n> <id>` for one the owner names
#              without; a `without #<n> <id>` naming no such addition but a test open ticket n holds (its rows=) takes that test out
#              of #n in the owner's words, the candidate placing it in another step or leaving it (left's no-step), `owner-out #<n>
#              <id>` a line; `trigger <tier> <what> <subject> <evidence>` for each trigger covered: by default every critical and
#              important one, and to-place-active and stage-to-correct, not declined (next.sh triggers' trigger and quiet lines), else those of the kinds named (a subject
#              given narrows a kind to it; a kind named that no trigger raises refuses); `ticket #<n> <step> <rows>` for each open
#              published ticket (its newest log line's step= and rows=, not withdrawn, not CLOSED in the call's read). GM M16:
#              an `unread` line of any part but due, in the call's read, next.sh changes or next.sh triggers, refuses,
#              naming it, and no read kept refuses as `unread read`, so an addition a ticket's body holds is never left out unseen. `review
#              needed|none`, needed when `planner.sh rows --added --at HEAD` prints rows. The pending changes and the to-place
#              rows are always covered: the apply makes HEAD the applied version, so each is placed or left either way
#   check <block> [without #<n> <id>]…   the candidate against the newest spec (HEAD), one line a breach, `<rule> <id> — <why>`, rule-1, rule-2,
#              rule-4 and rule-6; then the warnings, never refusals, `size <#n or step> — <why>` and `builds <row> — <why>`. The
#              candidate's other files are read beside the block, each optional: PLAN.md (else HEAD's), changes, left, taken-out
#              (forms below). rule-1: planner.sh check --block <block> --at HEAD --plan-md <PLAN.md> clean, but for its size
#              flags (warnings, GM M4) and its place flags for a row the to-place list holds in the owner's words (the planner
#              drops those), a row the candidate leaves in no step with why (left's no-step), and a published row a landed
#              re-cut moved, left in its ticket (an other-stage row, left alone; the apply puts it on the list); a place flag of
#              another stage in a step the ratified plan does not hold is a new step in two stages, one line for the step. rule-4:
#              that flag in a step the ratified plan holds, `<row> — in step <s> of stage <k>; HEAD's spec gives it stage <j>`;
#              and a row named taken out that is still in its ticket's step; and a row .vid/tw/to-place holds as
#              other-stage that the candidate moves from its ratified step into another step not of its HEAD stage, though the
#              planner drops its flag. rule-2: each row of an open published ticket is in that ticket's step, unless HEAD's
#              inventory no longer holds it (retired), the owner names it taken out of that ticket (`without #<n> <id>`, at the apply
#              the proposal's dropped amend lines; one so named and still in that step is a breach), .vid/next/team-answers holds the owner's yes moving it out (dropped from
#              that ticket, or added to another), recorded after the ticket's newest published or amended line, or a landed re-cut
#              moved its stage and the candidate names it taken out (only the first field of a taken-out line is read) into a step
#              of its HEAD stage, never into no step; a row named taken out that no re-cut moved is a breach too. The top-up of an open
#              ticket (BL-B1 R1, writer.sh amendset's one rule: its step's rows no ticket of the step held, the log read as writer.sh lgof
#              reads it, that the handed record does not hold accepted, known limits apart, on the step's newest open step or skeleton
#              ticket alone; a row the open tickets' rows= lack that it leaves out is a `held` warning, `held #<n> — <row> — #<m> holds
#              it, <closed[ and accepted]|withdrawn|open>` or `held #<n> — <row> — accepted`) is a size warning when
#              `writer.sh topup <added> <tests>` flags it, the one rule (GM-2 T6; its case manual-topup-size); a top-up row sharing no requirement (the rows table's items at
#              HEAD) and no module (a row's module: field; the step's modules: in the ratified block, never the candidate's) with
#              the ticket's rows is a builds warning, the
#              requirements side by side. rule-6: each step the candidate adds, removes or changes from the ratified block
#              (RUN-STATE's, compared field by field, rows and lists sorted and expanded), its shared: or protected: line, and
#              its PLAN.md when it differs from HEAD's, has a line in changes whose triggers are plan.sh change's (TRIGGERS, read
#              from plan.sh), with an evidence reference in a form plan.sh change takes for any trigger but initial and unknown,
#              and an expected effect. Rules 3 and 5 restrict nothing the check can count
#   analyse [--candidate <dir>] [<kind> [<subject>]]… [without #<n> <id> | without <step>]…   (BL-B1 R7: its first output `expected:
#              …`, lib.sh took, and an `analysis` line of .vid/tw/took once the proposal is kept) scope's reads, then the candidate
#              (the folder, .vid/next/candidate by default; its block required) checked as check checks it, and refused (exit 1,
#              each line named, nothing written) on a breach and on these: a ticket a test is named taken out of (without #<n> <id>)
#              that the candidate leaves with no test, none kept in its step (a retired one stays) and no top-up, naming the ticket
#              writer's withdrawal, a team-in addition not in its ticket's step (U5: in by
#              default, out only by `without`; round 2: one whose ticket is no open published ticket, in no step), a team-out one put there, a `without <step>` naming no new step of the candidate,
#              a no-step row of left placed, a left trigger naming no covered trigger, a review needed and missing, or out of
#              form (`none`, or `finding <row ViD added> | <why>` lines), FB-4 A1: placements listed (planner.sh placements write) and no
#              placement/result in the candidate, two readers' (the vid-placement-review skill; a finding refuses nothing; the apply's own
#              proposal needs none). Refused too while HEAD's spec files differ from the
#              working tree's (the analysis targets HEAD), and, SP-F72, while the apply's steps 1 to 4 (below), the plan change the last,
#              refuse on a scratch copy of the repository, tried when the block is not the newest recorded plan's and the call's stage is on
#              (with it off, one line on stderr says it was not tried): its reason, nothing kept,
#              so the plan step's refusal is met here and not after the owner's yes. Then .vid/next/proposal/ written whole, and its page rendered
#              (checks/page.sh) to .vid/pages/REPLAN-PAGE.html; and (P9-11) printed last, refusing nothing, a `title` line for each title
#              the issue form gives that breaks a title rule, as `ready` prints it
#   hash       the hash the apply recomputes and compares (exit 0, 12 hex; BL-B1 R3): over what can change the proposal, each a part
#              (parts_): the applied commit, the newest recorded plan (the newest plan-change's hash=), of .vid/tw/log only its ticket
#              lines (published, amended, withdrawn: exactly that set, so a line of a later kind, phase 4's asked lines among them, never
#              stales a proposal), .vid/tw/to-place, .vid/next/team-answers, of the call's read (.vid/round/read) each published ticket's
#              number and state, and the lines next.sh changes gives (kind, ticket, id, and step or pending-only), their evidence left
#              out, read from next.sh changes itself. A description's other words, its sub-issues, assignees and comments are in none,
#              so a rewording or the team's other work between the two calls never stales it. The analysis keeps each part's hash in
#              the proposal's hash-parts, with HEAD and the files it reads at HEAD (atfiles_); a stale proposal is named part by part
#   content    (BL-B1 R5) the kept proposal's content, `<item>\t<12 hex>` a line (content_): what the apply posts and records, the
#              handed record and the settings read now; implement-replan's fingerprint (next.sh rpfp_) is its git hash-object, 12 hex
#   apply --words "<the owner's words>" [--review <file>]   GM-3 U4, the apply move (U6 wires it as `/vid next implement-replan
#              "<words>"`). First, FB-4 A3, each need of the apply that is missing, a `needs` line as scope prints it, which refuses
#              nothing: a post that cannot be made stays owed. The proposal: .vid/next/proposal/ when the analysis made it (made: analysis) and it is fresh (fresh_: its hash
#              hash prints now, its target HEAD, or HEAD moved by commits of files it does not read, P9-5: its target is then written HEAD), else refused, exit 4, "analyse again", each part changed named (stale_, BL-B1 R3.2); with none, or the apply's own, and nothing
#              pending that adds a test (no added or moved-stage row, no pending-only team addition, no breach of the plan as ratified
#              with its retired rows taken out, a row newly to place among them), the apply's own (made: own, `own` below), kept while
#              fresh; made (or made again) by the apply itself, it is shown, never applied: refused, exit 4, "shown again";
#              anything that adds a test refuses, naming it. The review: the analysis's; for its own, while it is `pending`
#              (planner.sh rows --added --at HEAD prints rows) --review <file> is needed, the fresh agent's review its skill step makes
#              (none, or finding lines); a finding not yet shown refuses this apply, is shown, and is kept in the proposal, so the
#              next apply's words keep it. The review must be the one the page showed (review-hash, kept as the page was written): one
#              changed since refuses (exit 1), shown again, before any finding is kept. Then, before anything is recorded: the check again on its block (a rule- line refuses,
#              exit 1), and steps 1 to 5 on a scratch copy of the repository (land.sh's dry run; a refusal there refuses, exit 1).
#              SP-F69 hotfix: the check and the issue form's titles (planner.sh titles) each run, the dry run too once the check holds,
#              and one refusal names every reason they found; a dry run stopped before its ratification says its later steps were not reached
#              Then, inside the call's stage (vid-connect's, GM-4 F2; with the gate off the apply is refused), in order: (1) .vid/tw/applied set
#              to the target and a line of .vid/tw/applied.log (`<commit>\t<at>\tapply`; the one in force first, `seed`, when the
#              log is empty), the proposal's PLAN.md committed when it differs from HEAD's; (2) .vid/tw/to-place written whole: a row
#              the block puts in a step of its own stage, or moves, off it (FB-4 A1b), the rest kept with their words, left's no-step and other-stage rows put on in the owner's
#              words; (3) each team-in line recorded in .vid/next/team-answers as a yes in the owner's words, and each dropped amend
#              line as the yes to that drop (`<n> dropped <id> <evidence> yes <at> <words>`, its evidence the drop's as next.sh
#              changes gives it, 12 hex of `dropped TAB <n> TAB <id>`), so the drop the amendment then shows reads answered; (4) for a landed
#              re-cut (pending's spec STAGES.md) RUN-STATE's stage: moved, STAGES.md read at the target commit; the block written and plan.sh change
#              rows recorded with the changes' triggers, evidence and expected effects (skipped when the block is the newest
#              recorded plan); (5) planner.sh review --in the proposal's review, each new finding answered keep in the owner's
#              words, planner.sh page, planner.sh ratify; 4 and 5 are land.sh's one landing step (`land.sh step`, GM-4 F9). A step
#              that fails rolls 1 to 5 back whole. (6) the posts, each through the one ticket path (GM-4 F5, K1: github.sh
#              tw-hand amend <n> [<n>…]|publish <step> --words "<the words>", its preparation its own: the export at the new applied
#              version, the sync, the round's read, the handovers): each ticket the proposal's amend names that writer.sh due
#              owes, amended with the apply as its cause (--cause), BL-B1 R6: all in one tw-hand amend call, one preparation; BL-B1
#              R7: before the posts, `expected: …` for them all (lib.sh took: the newest amend and publish times the posts of each); GM-4 K13 (J4): with layout: one, before any post, the
#              export and github.sh spec-publish --words <the apply's words> <that export commit> (FB-1 B6: the words on its line; it
#              does nothing more when its export, folder and stamp
#              are published already), `done spec-publish <12 hex>`; a refused publish or export is `owed spec-publish …`, exit 3, and holds
#              every post below (`owed <kind> <subject>: held, …`);
#              each follow-up the proposal names that due owes (`new step <S>`); each step of its publish; a follow-up due owes that
#              the proposal did not show (its ticket closed since the read) is left owed, named, exit 3, for the next call's publish move. A post that fails stays
#              owed (`owed amend #<n>` or `owed publish <S>`, exit 3), for the next call; steps 1 to 5 stand. The proposal is then
#              kept as .vid/next/applied-proposal
#              The marks of .vid/next/designs, where it is there, are recorded (plan.sh designs read) right after steps 1 to 5, and the
#              file goes: `designs recorded`; refused, `designs not recorded: <why>; …` with the command, the file kept, the apply going on
#              FP-P1 F-36: its progress beside the chat, a `prog now` line under the part that stands: `The new plan is recorded`
#              once steps 1 to 5 stand; `The spec is sent to the team: pull request #<p>` (or `The spec's publish is owed: <why>`);
#              before each post `Ticket <i> of <N>: <#n or step>, <amending|publishing|follow-up>`, N the posts it makes, the same
#              words handed to tw-hand in VID_PROG_NOW (the amendments' lines, one a ticket, in VID_PROG_EACH). Once the plan is recorded, the owner's list written again (next-page.sh
#              write; its failure fails nothing), and `team-first-lanes <name> | <area>` for each team of the setup the new plan
#              gives a step and the plan before gave none (planner.sh steps, before and after; its lane read as next-page reads it)
#   ready      for the call's listing (U6): `apply\t<analysis|own|analyse|none>\t<the block hash, the pending lines, why, or ->`
#              (analysis: a fresh analysis to apply; own: the apply's own proposal, nothing pending adding a test; analyse: the
#              analysis is needed first, why: BL-B1 R3.2, for a stale analysis each part changed named, as stale_ says it; none: nothing pending), with own `own\t<fresh|due|refused>\t<why or ->` (FB-3 C5: its
#              proposal made and fresh; not made, or stale; not to be made, .vid/next/own-refused's reason while what the making read
#              stands), then `review\t<needed|none>`, then, with the apply or its own proposal's making listed, its missing engines and
#              settings `needs` lines (FB-4 A3), said with the move before the owner's yes; and (SP-F69 hotfix, early_) a `title` line
#              for each title the issue form gives that breaks a title rule, and a `dup` line for each follow-up an open issue of the
#              round read likely duplicates. Records nothing
#   own        the apply's own proposal written into .vid/next/proposal/ (as analyse writes one, made: own; the seconds it took
#              an `own` line of .vid/tw/took, FB-3 C5, BL-B1 R7); its first output `expected: …` (lib.sh took); refused when anything pending adds a test, or nothing is pending, or it cannot be made (its first
#              refusal line, kept in .vid/next/own-refused with a hash of what the making read). Records and posts nothing
#   page       (BL-B1 R2) the page written again from .vid/next/proposal/ as it stands, and rendered; refused when the proposal's
#              target is not HEAD and it is not fresh. Records and posts nothing
#   fresh      (P9-5) `fresh`, exit 0, or `stale`, exit 1: whether .vid/next/proposal/ is fresh, for decisions.sh's wait; any other end
#              says it could not be read. Records nothing
#   The proposal gains (GM-3 U4) made (`analysis` or `own`), review-hash (git hash-object of review, as the page shows it), followup (`<step>\t<rows,>`: each follow-up of a closed ticket the
#   apply will publish, writer.sh due --why's followup lines at the target), and amend lines of kind reset, reached and retired (its why
#   lines at the target, BL-B1 R4.2; text a ticket only quotes owes none)
# The candidate's files (the conversation writes them, skills/vid-replan/SKILL.md), tab-separated:
#   block      the plan block, in the plan grammar (planner.sh, plan.sh), as the plan is ratified with the changes made
#   PLAN.md    the PLAN.md the candidate needs, when it differs from HEAD's (standing and class lines; a retired row's lines out)
#   changes    `<subject>\t<trigger>[,<trigger>…]\t<evidence ref>[,<ref>…] or -\t<expected effect>`: subject a step id, shared:,
#              protected: or PLAN.md
#   left       `no-step\t<row>\t<why>` a row left in no step; `trigger\t<what> <subject>\t<why>` a covered trigger left alone
#   taken-out  `<row>` a line: a published row a landed re-cut moved, taken out of its ticket into a step of its new stage
#   review     the fresh agent's review of the rows ViD's planner adds at HEAD (planner.sh review --in's form), or `none`
#   placement/ FB-4 A1: the two readers' folder (planner.sh placements), its result the one the proposal keeps
# The proposal, .vid/next/proposal/ (the apply's input, GM-3 U4), tab-separated, each file present, empty when it has nothing:
#   block, PLAN.md (the candidate's, else HEAD's), review (the candidate's, or `none` when no row is added), changes (the
#   candidate's); target (HEAD, the full commit); hash (as `hash` prints it at the analysis); hash-parts (BL-B1 R3: `<part>\t<12 hex>`, each part
#   of the hash, with HEAD and the files read at HEAD, parts_ all); block-hash (the block's lines, their
#   trailing space trimmed, through SHA-256, 12 hex: the plan's hash once the block is RUN-STATE's); args (`kind\t<kind>\t<subject
#   or ->`, `without\t#<n> <id>`, `without\t<step>`); pending (next.sh pending's lines); triggers (`<tier>\t<what>\t<subject>\t
#   <evidence>`, each covered); amend (`<n>\t<added|dropped|reset|reached|retired>\t<row>`, BL-B1 R4.2: added, the ticket's
#   top-up by R1's rule; dropped, a test taken out of it in the owner's words (without #<n> <id>); reset, reached and retired, writer.sh due --why's why lines at the target); posts (BL-B1 R4.4: `amend\t#<n>`,
#   `publish\t<step>`, `followup\t<step>`, exactly what the apply posts); content (BL-B1 R5.2: content_'s lines, `<item>\t<12 hex>`); publish (`<step>` a line: each step the ratified
#   block lacks that holds a pending reset, added, reached or moved-stage row, unless named without); taken-out (`<row>\t<n>\t
#   <step>`); team-in (`<n>\t<row>\t<evidence>`: recorded as a yes by the apply, U5); moves (`<row>\t<from step or ->\t<to step or
#   ->`); warnings (`<kind>\t<subject>\t<why>`: size, builds, and each published step's GM M12 warnings, limit, stage-ahead and
#   not-taken, as next.sh triggers gives them on a scratch copy holding the candidate with HEAD applied); left (`<kind>\t<subject>
#   \t<why>`: no-step, other-stage (a re-cut-moved row left in ticket n, subject `<row> #<n>`), kept (a to-place row the plan still
#   leaves, its words; FB-4 A1b: in no step, or in the step of another stage the ratified plan has it in), trigger, team (`#<n> <id>`, without), step (without)); placements (FB-4 A1: the candidate's placement/result, empty with none); REPLAN-PAGE.md (the page's markdown, BL-B1 R2: rpw_ below)
# Exit: scope, hash, content, ready 0; check 0 clean (warnings printed or not), 1 a breach; analyse, own and page 0 written, 1 refused (named);
# apply 0 applied and every post out, 3 applied with a post left owed, 1 refused (named, nothing recorded), 4 the proposal stale
# (analyse again); 2 usage, or a read that failed (named).
# Call-cost part 6 (§4.3): ready is a read entry (lib.sh dstart) and a part of the call (lib.sh dpart, its lines whole): the parts
# beneath it, the planner's tables and next.sh's pending, changes, differ and lines, are the call's, worked out once between two
# writes. apply is a write path: it passes no state on, so each part asked beneath it works the state out after the writes before it
# Usage: sh checks/replan.sh scope [<args>] | check <block> [without #<n> <id>]… | analyse [--candidate <dir>] [<args>] | hash | content | apply --words "<words>" [--review <file>] | ready | fresh | own | page
# serves: tickets
set -eu
LC_ALL=C; export LC_ALL
# GM-3 U6: a next.sh triggers run beneath the re-plan never asks replan.sh ready for implement-replan's line (no loop, no second read)
VID_NEXT_NOREADY=1; export VID_NEXT_NOREADY
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
T=$(mktemp -d); trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "replan.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT; trap 'exit 1' INT TERM
TAB=$(printf '\t')
die() { echo "ViD replan: $*" >&2; exit 2; }
ref() { echo "ViD replan: refused — $*" >&2; exit 1; }
usage() { die 'usage — sh checks/replan.sh scope [<kind> [<subject>]]… [without #<n> <id> | without <step>]… | check <block> [without #<n> <id>]… | analyse [--candidate <dir>] [<kind> [<subject>]]… [without …]… | hash | content | apply --words "<words>" [--review <file>] | ready | fresh | own | page'; }
SPECF='PRD.md INVENTORY.md STAGES.md GRADING-CHECKLIST.md ARCHITECTURE.md PLAN.md'
# the trigger kinds next.sh triggers raises (its header's list); ECOSYSTEM (EC-3.7): and the hub read's standing lines (a subject of
# two words, `I-07 v1`, passed as one argument)
KINDS='reset-taken retired-taken blocked close-twice close-shrink lane-gone to-place-active added-active stage-to-correct reset-not-taken reached-closed team-added team-dropped not-taken team-no-lane reached-open added-inactive reset-inactive record hub-pending eco-due eco-index eco-provides eco-seam'
TRIM='function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }'
KEY="$TRIM"' function key(l,   a, k) { split(l, a, "|"); k = tr(a[1]); return (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) ? tr(a[2]) : k }'
sha() { if command -v shasum > /dev/null 2>&1; then shasum -a 256; else sha256sum; fi | cut -c1-12; }

h12_() { git hash-object --stdin | cut -c1-12; }
# atfiles_ <commit> <a rows table> (BL-B1 R3.2, R5.1): the files the analysis reads at HEAD, at that commit: the spec files (SPECF, PLAN.md
# among them), the export's sources (lib.sh's EXPORTP, the one list github.sh spec-export copies) and the golden sets the rows table
# cites, and the issue form issue-form: names (the export publishes it), `at <path>\t<12 hex>` a line, sorted: the path's blob (a folder's tree) there, 000000000000 when it has none
atfiles_() { { printf '%s\n' $SPECF $EXPORTP; skey issue-form; awk -F'\t' '!/^#/ && $12 != "" && $12 != "-" { print $12 }' "$2" 2>/dev/null; } | sed 's#/$##' | grep . | LC_ALL=C sort -u |
    while IFS= read -r _p; do _b=$(git rev-parse -q --verify "$1:$_p" 2>/dev/null) || _b=000000000000; printf 'at %s\t%.12s\n' "$_p" "$_b"; done; }
# parts_ [all] (BL-B1 R3, F-51): what a proposal reads that can change it, one part a line, `<part>\t<12 hex>`, sorted: applied (the
# applied commit), plan (the newest recorded plan's hash), log #<n> (each ticket's published, amended and withdrawn lines of .vid/tw/log:
# exactly that set, so a line of a later kind never stales a proposal), to-place (.vid/tw/to-place), team-answers (.vid/next/team-answers),
# state #<n> (each published ticket's number and state in the call's read, .vid/round/read), and tests #<n> (the lines next.sh changes
# gives for ticket n, kind, ticket, id and step or pending-only, their evidence left out; changes, any line of no ticket); a description's
# other words, its sub-issues, assignees and comments are in none. With all (needs reads_), HEAD and files at HEAD (atfiles_ at HEAD) too
parts_() { _pd=$T/parts; rm -rf "$_pd"; mkdir -p "$_pd"
  applied > "$_pd/applied" 2>/dev/null || :
  grep '^plan-change ' .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p' > "$_pd/plan"
  awk -v D="$_pd" '$1 == "published" && $3 == "kind=task" { K[$2] = 1 } ($2 in K) { next } $1 == "published" || $1 == "amended" || $1 == "withdrawn" { f = D "/log #" $2; print >> f; close(f) }' .vid/tw/log 2>/dev/null || :
  { awk -F'\t' '$1 == "ticket" { print $2 "\t" $0 }' .vid/round/read 2>/dev/null || :; } | notask | cut -f2- > "$T/rdt"   # a task is no step's ticket (the DevAgent communication design §4.3)
  { cat .vid/tw/to-place 2>/dev/null || :; } > "$_pd/to-place"; { cat .vid/next/team-answers 2>/dev/null || :; } > "$_pd/team-answers"
  awk -F'\t' -v D="$_pd" '$1 == "ticket" { f = D "/state #" $2; print $2 "\t" $3 > f; close(f) }' "$T/rdt" 2>/dev/null || :
  : > "$_pd/changes"; if nx_ chg changes; then awk -F'\t' -v D="$_pd" '($1 == "added" || $1 == "dropped") && $2 ~ /^[0-9]+$/ { f = D "/tests #" $2; print $1 "\t" $2 "\t" $3 "\t" $4 >> f; close(f); next }
      { f = D "/changes"; print >> f; close(f) }' "$T/chg"; else echo unread > "$_pd/changes"; fi
  if [ "${1:-}" = all ]; then git rev-parse -q --verify HEAD^{commit} > "$_pd/HEAD" 2>/dev/null || :; atfiles_ HEAD "$T/rh" > "$_pd/files at HEAD"; fi
  ls "$_pd" | LC_ALL=C sort | while IFS= read -r _f; do printf '%s\t%s\n' "$_f" "$(h12_ < "$_pd/$_f")"; done; }
# hash_: the apply's hash (GM-3 U3; BL-B1 R3): the parts but HEAD and the files at HEAD, through git hash-object, 12 hex
hash_() { parts_ | h12_; }
# stale_ (BL-B1 R3.2; needs reads_): why .vid/next/proposal is stale, one line: each part changed since its hash-parts, in plain words,
# then that this may change the proposal; HEAD moved alone stales nothing (fresh_, P9-5)
stale_() { parts_ all > "$T/pnow"
  [ -f .vid/next/proposal/hash-parts ] || { echo 'the proposal keeps no parts to compare (an earlier ViD made it); this may change the proposal'; return 0; }
  awk -F'\t' -v RD=.vid/round/read 'BEGIN { while ((getline l < RD) > 0) { split(l, a, "\t"); if (a[1] == "ticket") S[a[2]] = a[3] } }
    FILENAME == ARGV[1] { O[$1] = $2; PO[$1] = 1; K[++n] = $1; next } { N[$1] = $2; PN[$1] = 1; if (!($1 in PO)) K[++n] = $1 }
    END { for (i = 1; i <= n; i++) { k = K[i]; if ((k in PO) && (k in PN) && O[k] == N[k]) continue; t = k; sub(/^[a-z-]+ /, "", t)
        if (k == "HEAD") w = "HEAD moved"; else if (k == "files at HEAD") w = "the files the proposal reads at HEAD changed"; else if (k == "applied") w = "the applied version changed"
        else if (k == "plan") w = "the recorded plan changed"; else if (k == "to-place") w = "the to-place list changed"; else if (k == "team-answers") w = "the team" "\047" "s answers changed"
        else if (k ~ /^log #/) w = t " was published, amended or withdrawn"; else if (k ~ /^tests #/) w = "ticket " t "\047" "s tests changed"
        else if (k ~ /^state #/) { m = substr(t, 2); w = (!(k in PN)) ? t " left the read" : (S[m] == "CLOSED") ? t " closed" : (k in PO) ? t " reopened" : t " is new to the read" }
        else w = "the team" "\047" "s changes read otherwise"
        o = o (o == "" ? "" : ", ") w }
      print "the proposal is stale: " (o == "" ? "its target is not HEAD" : o) "; this may change the proposal" }' .vid/next/proposal/hash-parts "$T/pnow"; }

# content_ <proposal folder> (BL-B1 R5.1, F-52): what the apply posts and records, `<item>\t<12 hex>` a line: each of the proposal's files
# block PLAN.md changes amend posts publish followup taken-out team-in moves review placements left args, its warnings with their counts
# of days left out; at <path>, each file the export publishes and the analysis reads at its target (atfiles_: the export's sources,
# the spec files, the golden sets), taken from the folder's own content once written, since a commit's files never change; issue-form
# and repo, the settings spec-export reads (the issue form's path and its blob at the target, and repo:, which TEAM-PLAN.md is made
# from; TEST-DIFFERENCES.md's input, INVENTORY.md, is an at line); handed (.vid/tw/handed); limit (the open-tickets limit). HEAD, the
# made, target and hash files and replan.sh hash are in none, so a proposal analysed again with the same content has the same lines.
# SP-F69 hotfix: the issue form itself is in none (no `at` line of its path, and issue-form its path alone, not its blob), so a change to
# the form alone never shows the move again; the apply reads the form as it stands, and its dry run and its title check judge it
content_() { _cd=$1; _tg=$(cat "$_cd/target" 2>/dev/null); _xf=$(skey issue-form)
  for _f in block PLAN.md changes amend posts publish followup taken-out team-in moves review placements left args; do printf '%s\t%s\n' "$_f" "$({ cat "$_cd/$_f" 2>/dev/null || :; } | h12_)"; done
  printf 'warnings\t%s\n' "$({ sed -E 's/[0-9]+ days?( ago)?//g' "$_cd/warnings" 2>/dev/null || :; } | h12_)"
  if [ -s "$_cd/content" ]; then grep '^at ' "$_cd/content" || :; elif [ -n "$_tg" ]; then atfiles_ "$_tg" "${2:-/dev/null}"; fi | awk -F'\t' -v x="at ${_xf%/}" '$1 != x'
  printf 'issue-form\t%s\n' "$(printf '%s\n' "$_xf" | h12_)"
  printf 'repo\t%s\n' "$(skey repo | h12_)"; printf 'handed\t%s\n' "$({ cat .vid/tw/handed 2>/dev/null || :; } | h12_)"
  printf 'limit\t%s\n' "$({ grep '^open-tickets:' .vid/tw/settings 2>/dev/null || :; } | h12_)"; }

# BP: a plan block parsed, one line a step, `<id>\t<rows>\t<its fields, each trimmed, lists expanded and sorted, sorted by
# name>\t<modules>`, and `<shared:|protected:>\t\t<its value, sorted>\t`; needs lines are the rows' and are not compared
BP="$RNG$TRIM"'
  function ex(v,   m, a, j, o) { gsub(/[\t,]/, " ", v); m = split(v, a, " "); o = ""; for (j = 1; j <= m; j++) if (a[j] != "" && a[j] != "-") o = o " " rng(a[j]); return substr(o, 2) }
  function srt(v,   m, a, i, j, x, o) { m = split(v, a, " "); for (i = 2; i <= m; i++) { x = a[i]; for (j = i - 1; j >= 1 && a[j] > x; j--) a[j + 1] = a[j]; a[j + 1] = x }
    o = ""; for (i = 1; i <= m; i++) o = o (o == "" ? "" : " ") a[i]; return o }
  { l = tr($0) }
  l ~ /^step[ \t]/ { m = split(l, f, "|"); id = tr(f[1]); sub(/^step[ \t]+/, "", id); rows = ""; mods = ""; nk = 0; split("", K)
    for (j = 2; j <= m; j++) { x = tr(f[j]); k = x; sub(/:.*/, "", k); v = x; sub(/^[^:]*:/, "", v); v = tr(v)
      if (k == "rows") { rows = srt(ex(v)); v = rows } else if (k == "builds-on" || k == "fakes" || k == "modules") { v = srt(ex(v)); if (k == "modules") mods = v }
      K[++nk] = k ": " v }
    for (i = 2; i <= nk; i++) { x = K[i]; for (j = i - 1; j >= 1 && K[j] > x; j--) K[j + 1] = K[j]; K[j + 1] = x }
    o = ""; for (i = 1; i <= nk; i++) o = o " | " K[i]; print id "\t" rows "\t" substr(o, 4) "\t" mods; next }
  l ~ /^(shared|protected):/ { k = l; sub(/:.*/, "", k); v = l; sub(/^[^:]*:/, "", v); print k ":\t\t" srt(ex(v)) "\t" }'

# tickets_ <out>: each open published ticket, `<n>\t<step>\t<rows, space-separated>\t<its at=>\t<its kind=>`: its newest published or
# amended log line, not withdrawn, not CLOSED in the call's read, and no task
tickets_() { awk -v RD=.vid/round/read 'BEGIN { while ((getline l < RD) > 0) { split(l, a, "\t"); if (a[1] == "ticket" && a[3] == "CLOSED") C[a[2]] = 1 } }
    $1 == "withdrawn" { W[$2] = 1 } ($1 == "published" || $1 == "amended") { L[$2] = $0 }
    END { for (n in L) if (!(n in W) && !(n in C)) { s = ""; r = ""; t = ""; k = ""; m = split(L[n], f, " "); for (j = 3; j <= m; j++) { if (f[j] ~ /^step=/) s = substr(f[j], 6); if (f[j] ~ /^rows=/) r = substr(f[j], 6); if (f[j] ~ /^at=/ && t == "") t = substr(f[j], 4); if (f[j] ~ /^kind=/) k = substr(f[j], 6) }
      gsub(/,/, " ", r); print n "\t" s "\t" r "\t" t "\t" k } }' .vid/tw/log 2>/dev/null | notask | sort -n > "$1"; }

# reads_: the reads every subcommand but hash shares, into $T: rh, ra (the rows tables at HEAD and at the applied commit), md
# (`<id>\t<module>` at HEAD), tk (tickets_), rb (the ratified block), rs (it parsed), hpm (HEAD's PLAN.md)
reads_() {
  manual || ref 'the re-plan runs in GitHub manual alone'
  A=$(applied); [ -n "$A" ] && git rev-parse -q --verify "$A^{commit}" > /dev/null 2>&1 || ref 'no applied version: .vid/tw/applied names no commit of this repository (/vid mode manual records it)'
  HD=$(git rev-parse -q --verify HEAD^{commit} 2>/dev/null) || ref 'this repository has no commit'
  lread "$T/rh" planner rows --at HEAD || exit 2; lread "$T/ra" planner rows || exit 2
  git show HEAD:INVENTORY.md 2>/dev/null | awk "$KEY"' /^```vid-inventory/ { b = 1; next } b && /^```/ { b = 0; next }
    b { k = key($0); n = split($0, a, "|"); for (j = 1; j <= n; j++) { x = tr(a[j]); if (x ~ /^module:/) { sub(/^module:[ \t]*/, "", x); if (k != "" && x != "") print k "\t" x } } }' > "$T/md" || :
  tickets_ "$T/tk"; plan_block > "$T/rb"; awk "$BP" "$T/rb" > "$T/rs"
  git show HEAD:PLAN.md > "$T/hpm" 2>/dev/null || : > "$T/hpm"
}

# ratpm_: $T/rpm, the PLAN.md the newest ratification read: an apply commits PLAN.md after the applied version, so it is the one, of that version's
# and those committed since, which with that version's other spec files gives the ratified hash (planner.sh hash); 1 when none does
ratpm_() { _rh=$(tail -n 1 .vid/plan/ratified 2>/dev/null | sed -n 's/^ratified hash=\([0-9a-f]*\) .*/\1/p'); [ -n "$_rh" ] || return 1
  for _c in $(git log --format=%H "$A..HEAD" -- PLAN.md 2>/dev/null) "$A"; do
    if [ "$({ for _f in PRD.md INVENTORY.md STAGES.md GRADING-CHECKLIST.md ARCHITECTURE.md; do printf '== %s\n' "$_f"; git show "$A:$_f" 2>/dev/null || :; done
        printf '== PLAN.md\n'; git show "$_c:PLAN.md" 2>/dev/null || :; } | h12_)" = "$_rh" ]; then git show "$_c:PLAN.md" > "$T/rpm" 2>/dev/null || :; return 0; fi; done; return 1; }
# judge <block>: the check's lines into $T/jo (breaches first: rule-1, rule-2, rule-4, rule-6; then size and builds), and into $T/side
# what analyse reads: `moved\t<row>\t<from>\t<to>`, `no-step\t<row>`, `other-stage\t<row>\t<n>\t<stage>`, `topup\t<n>\t<row>\t<step>`;
# $T/cs the candidate parsed, $T/cpm its PLAN.md. Needs reads_
# pcargs_ <changes file> <target>: TG, EV and EX, the plan change's --trigger, --evidence and --expect as the apply passes them:
# every line's triggers and evidence, each once, its expected effects joined; no line, scope-change on commit:<target>
# (FIX-BATCH-T3 F-35: moved here from the apply, unchanged, so the check judges the very arguments the apply gives)
pcargs_() { TG=$( { cut -f2 "$1" 2>/dev/null || :; } | tr ',' '\n' | grep . | awk '!s[$0]++' | paste -sd , -); EV=$( { cut -f3 "$1" 2>/dev/null || :; } | tr ',' '\n' | grep -v '^-*$' | awk '!s[$0]++' | paste -sd , -)
  EX=$( { cut -f4 "$1" 2>/dev/null || :; } | grep . | paste -sd ';' - | sed 's/;/; /g'); [ -n "$TG" ] || { TG=scope-change; EV=commit:$(printf %.12s "$2"); }; [ -n "$EX" ] || EX='the plan as the re-plan proposal holds it'; }
judge() {
  B=$1; D=$(dirname "$B"); [ -f "$B" ] || die "no candidate block at $B"
  awk "$BP" "$B" > "$T/cs"
  if [ -f "$D/PLAN.md" ]; then cp "$D/PLAN.md" "$T/cpm"; else cp "$T/hpm" "$T/cpm"; fi
  PMD=''; cmp -s "$T/cpm" "$T/hpm" || PMD=1
  RC=0; sh "$HERE/planner.sh" check --block "$B" --at HEAD --plan-md "$T/cpm" > "$T/pk" 2> "$T/pke" || RC=$?
  [ "$RC" = 0 ] || { [ "$RC" = 1 ] && [ -s "$T/pk" ]; } || { sed 's/^/    /' "$T/pke" "$T/pk" >&2; die 'planner.sh check could not read the candidate'; }
  # P9-4: refused only on a flag the candidate adds: the newest recorded plan's own, at the applied version and the PLAN.md it was ratified
  # with, kept in $T/had (place and size apart: the rules below judge those); unread, it holds none and every flag refuses
  : > "$T/had"; : > "$T/pka"; if [ "$RC" = 1 ] && grep -qvE '^(place|size) ' "$T/pk"; then
    _hp=$(grep '^plan-change ' .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p')
    if [ -n "$_hp" ] && [ -f ".vid/plans/$_hp.plan" ] && ratpm_; then RC=0; sh "$HERE/planner.sh" check --block ".vid/plans/$_hp.plan" --plan-md "$T/rpm" > "$T/had0" 2> /dev/null || RC=$?
      [ "$RC" != 1 ] || grep -vE '^(place|size) ' "$T/had0" > "$T/had" || :; fi
    flagsadded "$T/had" "$T/pk" > "$T/pka"; fi
  # GM-4 F10: each candidate step's stage is the planner's (planner.sh steps), never worked out here again
  sh "$HERE/planner.sh" steps --block "$B" --at HEAD --plan-md "$T/cpm" > "$T/pst" 2> "$T/pke" || { sed 's/^/    /' "$T/pke" >&2; die "planner.sh steps could not read the candidate's steps"; }
  for f in changes left taken-out; do if [ -f "$D/$f" ]; then tr -d '\r' < "$D/$f" > "$T/c-$f"; else : > "$T/c-$f"; fi; done
  awk -F'\t' '$5 == "yes"' .vid/next/team-answers > "$T/ta" 2>/dev/null || : > "$T/ta"
  TRIGS=$(sed -n "s/^TRIGGERS='\(.*\)'\$/\1/p" "$HERE/plan.sh" | head -n 1); [ -n "$TRIGS" ] || die "plan.sh's triggers could not be read"
  # BL-B1 R1 (F-48): the top-up's one rule, writer.sh amendset's: what each step's tickets held (the log as writer.sh lgof reads it: a ticket
  # withdrawn closed outside, or with kept=, as never published), `<n>\t<step>\t<rows,>`; each ticket withdrawn; the rows the handed record
  # holds accepted, its newest state of each (accepted or accepted-by-ruling), and those it holds a known limit; the tickets ViD's records
  # hold accepted (.vid/decide/merges)
  awk '$1 == "withdrawn" && ($3 == "decision=closed-outside" || / kept=/) { print $2 }' .vid/tw/log 2>/dev/null | sort -u > "$T/cow"
  awk -v C="$T/cow" 'BEGIN { while ((getline l < C) > 0) W[l] = 1 } ($1 == "published" || $1 == "amended") && !($2 in W) { s = ""; r = ""; for (i = 3; i <= NF; i++) { if ($i ~ /^step=/) s = substr($i, 6); if ($i ~ /^rows=/) r = substr($i, 6) } print $2 "\t" s "\t" r }' .vid/tw/log > "$T/hl" 2>/dev/null || : > "$T/hl"
  awk '$1 == "withdrawn" { print $2 }' .vid/tw/log 2>/dev/null | sort -u > "$T/wdn"
  { sed 's/[ \t]*|[ \t]*stand-in.*$//' .vid/tw/handed 2>/dev/null || :; } | awk '$1 == "row" && NF >= 3 { S[$2] = $3 } END { for (r in S) print r "\t" S[r] }' > "$T/hst"
  awk -F'\t' 'NF >= 4 && $4 != "" { print $2 }' .vid/decide/merges 2>/dev/null | sort -u > "$T/mac"
  awk -F'\t' -v PK="$T/pk" -v PKA="$T/pka" -v CS="$T/cs" -v RSF="$T/rs" -v TK="$T/tk" -v RH="$T/rh" -v RA="$T/ra" -v MD="$T/md" -v TA="$T/ta" \
    -v LF="$T/c-left" -v TO="$T/c-taken-out" -v CH="$T/c-changes" -v PMD="$PMD" -v TRIGS="$TRIGS" -v SIDE="$T/side" -v TP=.vid/tw/to-place -v PST="$T/pst" \
    -v HL="$T/hl" -v WDN="$T/wdn" -v HST="$T/hst" -v MAC="$T/mac" -v TD="$T/tdrop" '
    function has(l, x,   m, a, j) { m = split(l, a, " "); for (j = 1; j <= m; j++) if (a[j] == x) return 1; return 0 }
    function cnt(l,   a) { return split(l, a, " ") }
    function br(rule, id, why) { B[rule] = B[rule] rule " " id " \342\200\224 " why "\n" }
    function wn(kind, id, why) { WN = WN kind " " id " \342\200\224 " why "\n" }
    function rd(f, k,   l, n, a) { n = 0; while ((getline l < f) > 0) { L[k, ++n] = l } N[k] = n; close(f) }
    BEGIN {
      # pst: each candidate step'"'"'s own stage, the planner'"'"'s (planner.sh steps)
      rd(PST, "pst"); for (i = 1; i <= N["pst"]; i++) { split(L["pst", i], a, "\t"); pst[a[1]] = a[3] }
      rd(CS, "cs"); for (i = 1; i <= N["cs"]; i++) { split(L["cs", i], a, "\t"); s = a[1]; if (s ~ /:$/) { cx[s] = a[3]; continue } CO[++nc] = s; cst[s] = 1; crow[s] = a[2]; cnm[s] = a[3]; cmo[s] = a[4]; m = split(a[2], r, " "); for (j = 1; j <= m; j++) cin[r[j]] = s }
      rd(RSF, "rs"); for (i = 1; i <= N["rs"]; i++) { split(L["rs", i], a, "\t"); s = a[1]; if (s ~ /:$/) { rx[s] = a[3]; continue } RO[++nr] = s; rst[s] = 1; rnm[s] = a[3]; rmo[s] = a[4]; m = split(a[2], r, " "); for (j = 1; j <= m; j++) rin[r[j]] = s }
      rd(TK, "tk"); for (i = 1; i <= N["tk"]; i++) { split(L["tk", i], a, "\t"); n = a[1]; TO_[++nt] = n; tst[n] = a[2]; trw[n] = a[3]; tat[n] = a[4]; ur[a[2]] = ur[a[2]] " " a[3]; opn_[n] = 1
        # BL-B1 R1: the top-up goes to the newest open step or skeleton ticket of the step alone, never a fix or reached one
        if (a[5] ~ /^(step|skeleton)$/ && (!(a[2] in stk) || n + 0 > stk[a[2]] + 0)) stk[a[2]] = n
        m = split(a[3], r, " "); for (j = 1; j <= m; j++) tko[r[j], a[2]] = n }
      rd(RH, "rh"); for (i = 1; i <= N["rh"]; i++) { if (L["rh", i] ~ /^#/) continue; split(L["rh", i], a, "\t"); hk[a[1]] = a[2]; hit[a[1]] = a[4]; hst[a[1]] = a[5]; hcl[a[1]] = a[6] }
      rd(RA, "ra"); for (i = 1; i <= N["ra"]; i++) { if (L["ra", i] ~ /^#/) continue; split(L["ra", i], a, "\t"); ast[a[1]] = a[5]; AO[++na] = a[1] }
      for (i = 1; i <= na; i++) { x = AO[i]; if (x !~ /^SEAM-/ && (x in hst) && hk[x] == "row" && hst[x] ~ /^[0-9]+$/ && ast[x] ~ /^[0-9]+$/ && hst[x] != ast[x]) { mv[x] = 1; print "moved\t" x "\t" ast[x] "\t" hst[x] > SIDE } }
      rd(MD, "md"); for (i = 1; i <= N["md"]; i++) { split(L["md", i], a, "\t"); mod[a[1]] = a[2] }
      # BL-B1 R1: what the tickets of each step held (newest holder of each row), withdrawn, accepted rows, known limits and accepted tickets
      rd(HL, "hl"); for (i = 1; i <= N["hl"]; i++) { split(L["hl", i], a, "\t"); m = split(a[3], r, ","); for (j = 1; j <= m; j++) if (r[j] != "" && r[j] != "-" && (!((a[2], r[j]) in hld) || a[1] + 0 > hld[a[2], r[j]] + 0)) hld[a[2], r[j]] = a[1] }
      rd(WDN, "wdn"); for (i = 1; i <= N["wdn"]; i++) wdn[L["wdn", i]] = 1
      rd(HST, "hst"); for (i = 1; i <= N["hst"]; i++) { split(L["hst", i], a, "\t"); if (a[2] ~ /^accepted(-by-ruling)?$/) acc[a[1]] = 1; if (a[2] == "known-limit") lim[a[1]] = 1 }
      rd(MAC, "mac"); for (i = 1; i <= N["mac"]; i++) mac[L["mac", i]] = 1
      # the tests the owner names taken out of an open ticket (without #<n> <id>, or the proposal'"'"'s dropped amend lines at the apply)
      rd(TD, "td"); for (i = 1; i <= N["td"]; i++) { split(L["td", i], a, "\t"); tdr[a[1], a[2]] = 1 }
      rd(TA, "ta"); for (i = 1; i <= N["ta"]; i++) { split(L["ta", i], a, "\t"); YN[i] = a[1]; YK[i] = a[2]; YI[i] = a[3]; YT[i] = a[6] }
      rd(LF, "lf"); for (i = 1; i <= N["lf"]; i++) { split(L["lf", i], a, "\t"); if (a[1] == "no-step") lft[a[2]] = 1 }
      rd(TO, "to"); for (i = 1; i <= N["to"]; i++) { x = L["to", i]; split(x, q_, "\t"); x = q_[1]; gsub(/[ \t]/, "", x); if (x != "") out[x] = 1 }
      rd(TP, "tp"); for (i = 1; i <= N["tp"]; i++) { split(L["tp", i], a, "\t"); if (a[2] == "other-stage") tpo[a[1]] = 1 }
      rd(CH, "ch"); for (i = 1; i <= N["ch"]; i++) { x = L["ch", i]; if (x ~ /^[ \t]*$/) continue; n = split(x, a, "\t"); s = a[1]; gsub(/[ \t]/, "", s); chl[s] = 1; ctr[s] = (n >= 2 ? a[2] : ""); cev[s] = (n >= 3 ? a[3] : ""); cex[s] = (n >= 4 ? a[4] : "") }
      # rule 1 and rule 4, from the planner flags
      rd(PKA, "pka"); for (i = 1; i <= N["pka"]; i++) PA[L["pka", i]]++
      rd(PK, "pk"); for (i = 1; i <= N["pk"]; i++) { f = L["pk", i]; if (f ~ /^planner: clean/ || f ~ /^[ \t]*$/) continue
        k = f; sub(/ .*/, "", k); id = f; sub(/^[^ ]+ /, "", id); sub(/ .*/, "", id); why = f; p = index(why, " \342\200\224 "); why = (p ? substr(why, p + 5) : why)
        if (k == "size") { wn("size", id, why); continue }
        if (k == "place" && why == "in no step") { if (id in lft) { print "no-step\t" id > SIDE; continue } br("rule-1", id, "in no step, and the candidate neither places it nor leaves it alone with why (left: no-step)"); continue }
        if (k == "place" && match(why, /^in step [^ ]+ of stage [^;]+; its own stage is .+$/)) { s = why; sub(/^in step /, "", s); sub(/ .*/, "", s); ks = why; sub(/^in step [^ ]+ of stage /, "", ks); sub(/;.*/, "", ks); js = why; sub(/.*its own stage is /, "", js)
          n = tko[id, s]; if (n != "" && (id in mv) && !(id in out)) { print "other-stage\t" id "\t" n "\t" js > SIDE; continue }
          if (!(s in rst)) { if (!(s in two)) { two[s] = ks; TW[++ntw] = s } if (!has(two[s], js)) two[s] = two[s] " " js; continue }
          br("rule-4", id, "in step " s " of stage " ks "; HEAD" "\047" "s spec gives it stage " js "; a stage changes only by a landed re-cut"); continue }
        if (PA[f] > 0) { PA[f]--; br("rule-1", id, k ": " why); continue }
        if (++nfb <= 3) fb = fb (nfb > 1 ? " \302\267 " : "") f }   # P9-4: a flag the plan had before this change
      if (nfb) wn("flagged", "plan", nfb " flag(s) the plan had before this change, which adds none: " fb (nfb > 3 ? " and " (nfb - 3) " more" : ""))
      # FB-4 A2: a seam is skipped here and above, its stage being its step'"'"'s. A row the to-place list holds as other-stage, moved from its ratified step into another of another stage
      for (x in tpo) if (x !~ /^SEAM-/ && cin[x] != "" && cin[x] != rin[x] && hst[x] ~ /^[0-9]+$/ && pst[cin[x]] != hst[x]) br("rule-4", x, "in step " cin[x] " of stage " pst[cin[x]] "; HEAD" "\047" "s spec gives it stage " hst[x] "; the to-place list accepted it in step " (rin[x] == "" ? "none" : rin[x]) ", not here")
      for (i = 1; i <= ntw; i++) { s = TW[i]; x = two[s]; gsub(/ /, " and ", x); br("rule-1", s, "a new step whose rows are in stages " x "; every step is in one stage") }
      # rule 2, and each ticket'"'"'s top-up
      for (i = 1; i <= nt; i++) { n = TO_[i]; s = tst[n]; m = split(trw[n], r, " ")
        for (j = 1; j <= m; j++) { x = r[j]
          # named taken out of #n in the owner'"'"'s words: out of its step, or a breach
          if ((n, x) in tdr) { if (cin[x] == s) br("rule-2", x, "named taken out of #" n " (without #" n " " x "), yet the candidate keeps it in step " s); continue }
          if (cin[x] == s) continue; if (!(x in hk)) continue
          # a yes moving it out counts only when recorded after the ticket'"'"'s newest writing
          ok = 0; for (e = 1; e <= N["ta"]; e++) if (YI[e] == x && YT[e] > tat[n] && ((YK[e] == "dropped" && YN[e] == n) || (YK[e] == "added" && YN[e] != n))) ok = 1; if (ok) continue
          # a re-cut row taken out only into a step of its new stage, HEAD'"'"'s
          if ((x in mv) && (x in out) && cin[x] != "" && pst[cin[x]] == hst[x]) continue
          br("rule-2", x, "in #" n " (step " s "); the candidate puts it " (cin[x] == "" ? "in no step" : "in step " cin[x]) ": a published ticket is only topped up, and nothing is taken from it without the owner" "\047" "s words") } }
      for (x in out) { n = ""; for (i = 1; i <= nt; i++) if (has(trw[TO_[i]], x)) { n = TO_[i]; s = tst[n] }
        if (!(x in mv)) br("rule-2", x, "named taken out, but no landed re-cut moved its stage")
        else if (n != "" && cin[x] == s) br("rule-4", x, "named taken out, yet still in step " s " of #" n) }
      for (s in stk) { if (!(s in cst)) continue; n = stk[s]; add = ""; k = 0; m = split(crow[s], r, " ")
        # BL-B1 R1 (F-48), the rule of writer.sh amendset: a row no ticket of the step held and the handed record does not hold accepted, a known
        # limit apart; one the old top-up would have added and the rule leaves out is a held warning
        for (j = 1; j <= m; j++) { x = r[j]; if (has(ur[s], x) || hk[x] != "row") continue
          if ((s, x) in hld) { q = hld[s, x]; wn("held", "#" n, x " \342\200\224 #" q " holds it, " ((q in wdn) ? "withdrawn" : (q in opn_) ? "open" : "closed" ((q in mac) ? " and accepted" : ""))); continue }
          if (x in acc) { wn("held", "#" n, x " \342\200\224 accepted"); continue }
          if ((x in lim) || hcl[x] ~ /^(limit|later|record)$/) continue
          add = add " " x; k++; print "topup\t" n "\t" x "\t" s > SIDE }
        if (!k) continue; t = cnt(trw[n])
        print "size\t" n "\t" k "\t" t "\t" s > SIDE
        rq = ""; md = " " rmo[s] " "; q = split(trw[n], tr_, " "); for (j = 1; j <= q; j++) { y = tr_[j]; if (!(y in hit)) continue; z = split(hit[y], ia, " "); for (e = 1; e <= z; e++) if (!has(rq, ia[e])) rq = rq " " ia[e]; if (mod[y] != "") md = md mod[y] " " }
        z = split(add, ad, " "); for (e = 1; e <= z; e++) { x = ad[e]; sh = 0; w = split(hit[x], ia, " "); for (j = 1; j <= w; j++) if (has(rq, ia[j])) sh = 1; if (mod[x] != "" && index(md, " " mod[x] " ")) sh = 1
          if (!sh) { a1 = hit[x]; gsub(/ /, ", ", a1); if (a1 == "") a1 = "none"; a2 = substr(rq, 2); gsub(/ /, ", ", a2); if (a2 == "") a2 = "none"; wn("builds", x, "a top-up to #" n " (step " s ") sharing no requirement and no module with its rows: its requirements " a1 "; the ticket" "\047" "s " a2) } } }
      # rule 6: each change with its trigger, evidence and expected effect
      for (i = 1; i <= nc; i++) { s = CO[i]; if (!(s in rst) || rnm[s] != cnm[s]) CHG[++ng] = s }
      for (i = 1; i <= nr; i++) { s = RO[i]; if (!(s in cst)) CHG[++ng] = s }
      for (s in cx) if (cx[s] != rx[s]) CHG[++ng] = s; for (s in rx) if (!(s in cx)) CHG[++ng] = s
      if (PMD) CHG[++ng] = "PLAN.md"
      nt2 = split(TRIGS, TG, " "); for (j = 1; j <= nt2; j++) TV[TG[j]] = 1
      for (i = 1; i <= ng; i++) { s = CHG[i]; if (s in seen6) continue; seen6[s] = 1
        if (!(s in chl)) { br("rule-6", s, "the candidate changes it, and no change line gives its trigger, evidence and expected effect"); continue }
        t = ctr[s]; gsub(/[ \t]/, "", t); if (t == "") { br("rule-6", s, "the change has no trigger (triggers: " TRIGS ")"); continue }
        m = split(t, a, ","); need = 0; bad = ""; for (j = 1; j <= m; j++) { if (!(a[j] in TV)) bad = a[j]; if (a[j] != "initial" && a[j] != "unknown") need = 1 }
        if (bad != "") { br("rule-6", s, "\047" bad "\047 is no trigger (triggers: " TRIGS ")"); continue }
        v = cev[s]; gsub(/[ \t]/, "", v); if (v == "-") v = ""
        if (need && v == "") { br("rule-6", s, "the trigger " t " needs an evidence reference (receipt:, question:Q, agent:, refusal:, step:, commit:, ticket:)"); continue }
        m = split(v, a, ","); bad = ""; for (j = 1; j <= m; j++) if (a[j] !~ /^(receipt|question|agent|refusal|step|commit|ticket):[^ ]+$/) bad = a[j]
        if (bad != "") { br("rule-6", s, "\047" bad "\047 is no evidence reference in the forms plan.sh change takes"); continue }
        e = cex[s]; gsub(/^[ \t]+|[ \t]+$/, "", e); if (e == "") br("rule-6", s, "the change has no expected effect") }
      printf "%s%s%s%s%s", B["rule-1"], B["rule-2"], B["rule-4"], B["rule-6"], WN }' < /dev/null > "$T/jo"
  # FIX-BATCH-T3 (F-35): the apply's own plan-change arguments for these changes (pcargs_, on the very bytes the apply reads: the
  # stored proposal's own changes at the apply's gate, else a candidate's as the analysis will store them, carriage returns out),
  # judged by plan.sh change's own code (plan.sh args) on the candidate's block; a refusal is a rule-6 break, so nothing the
  # apply's plan change would refuse reaches the owner. Asked when the rules above break nothing (the check refuses already)
  _pcf=$T/c-changes; [ "$(cd "$D" && pwd -P)" != "$(cd .vid/next/proposal 2>/dev/null && pwd -P)" ] || _pcf=$D/changes
  if ! grep -q '^rule-' "$T/jo"; then pcargs_ "$_pcf" "$(cat "$D/target" 2>/dev/null || git rev-parse HEAD)"
    if [ -n "$EV" ]; then set -- --evidence "$EV"; else set --; fi
    sh "$HERE/plan.sh" args --block "$B" --trigger "$TG" "$@" --expect "$EX" > /dev/null 2> "$T/pa" ||
      echo "rule-6 plan.sh change — $(grep -m 1 'refused' "$T/pa" | sed 's/^ViD plan: refused — //; s/;.*//' | grep . || sed -n 1p "$T/pa"): the apply would refuse it" >> "$T/jo"; fi
  touch "$T/side"
  # each top-up's size flag is writer.sh topup's, the one rule (GM-2 T6); this script only words it
  awk -F'\t' '$1 == "size" { print $2 "\t" $3 "\t" $4 "\t" $5 }' "$T/side" | while IFS="$TAB" read -r n k t s; do
    f=$(sh "$HERE/writer.sh" topup "$k" "$t") || exit 2; [ -n "$f" ] || continue
    case $f in *'more than 5'*) w='over 5' ;; *) w='over a fifth of its tests' ;; esac
    echo "size #$n — a top-up of $k tests to a ticket of $t (step $s): $w; shown to the owner, never refused"; done > "$T/sz" || die 'writer.sh topup could not read a top-up'
  cat "$T/sz" >> "$T/jo"
}

# parseargs <args>: $T/kinds (`<kind>\t<subject or empty>`), $T/wo (`team\t#<n> <id>` or `step\t<step>`), CAND
iskind() { case " $KINDS " in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
parseargs() { : > "$T/kinds"; : > "$T/wo"; CAND=.vid/next/candidate
  while [ $# -gt 0 ]; do case $1 in
    --candidate) [ $# -ge 2 ] || usage; CAND=$2; shift 2 ;;
    without) [ $# -ge 2 ] || usage; case $2 in
        '#'*) [ $# -ge 3 ] || usage; case ${2#'#'} in ''|*[!0-9]*) die "without $2: not #<ticket number>" ;; esac; printf 'team\t%s %s\n' "$2" "$3" >> "$T/wo"; shift 3 ;;
        *) printf 'step\t%s\n' "$2" >> "$T/wo"; shift 2 ;; esac ;;
    *) iskind "$1" || die "'$1' is no trigger kind (kinds: $KINDS), nor without"
      if [ $# -ge 2 ] && [ "$2" != without ] && [ "$2" != --candidate ] && ! iskind "$2"; then printf '%s\t%s\n' "$1" "$2" >> "$T/kinds"; shift 2; else printf '%s\t\n' "$1" >> "$T/kinds"; shift; fi ;;
  esac; done; }

# nx_ <file> <next.sh command>: next.sh's output in $T/<file>, read once a run (FB-4 A3: the list of needs and scope_ read the same one)
nx_() { [ -f "$T/$1.rc" ] || { _nr=0; sh "$HERE/next.sh" "$2" > "$T/$1" 2> "$T/$1.e" || _nr=$?; echo "$_nr" > "$T/$1.rc"; }; [ "$(cat "$T/$1.rc")" = 0 ]; }
# needs_ [apply]: FB-4 A3, A4, what an analysis and an apply need (scope's header), or the apply's alone; nd_ <what> <analysis|apply>
# <who> <what is missing, empty when met> [<words when met>]: one line of it
nd_() { printf 'needs\t%s\t%s\t%s\t%s\t%s\n' "$1" "$(if [ -n "$4" ]; then echo missing; else echo met; fi)" "$2" "$3" "$(printf '%s' "${4:-$5}" | tr '\t\n' '  ')"; }
last_() { grep -v '^[[:space:]]*$' "$1" | tail -n 1 | sed 's/^ViD [a-z]*: //; s/^refused — //'; }
join_() { grep . | paste -sd ';' - | sed 's/;/; /g'; }
needs_() { _nh=$(git rev-parse -q --verify HEAD^{commit} 2>/dev/null) || _nh=''; _na=$(applied) || _na=''; git rev-parse -q --verify "${_na:-none}^{commit}" > /dev/null 2>&1 || _na=''; _rd=.vid/round/read; [ -f "$_rd" ] || _rd=/dev/null
  if [ "${1:-}" != apply ]; then
    # read: kept, of this call (connect.sh keeps the read before it as read.prev at the call's start, so a read of this call is newer), whole
    if [ "$_rd" = /dev/null ]; then _w='no read kept'; elif [ -n "$(find .vid/round/read.prev -newer "$_rd" 2>/dev/null)" ]; then _w="the call before's"
    else _w=$(awk -F'\t' '$1 == "unread" && $2 != "due" { printf "%sunread %s %s: %s", (n++ ? "; " : ""), $2, $3, $4 }' "$_rd"); fi
    nd_ read analysis ViD "${_w:+$_w — /vid:vid-read reads GitHub now}" 'GitHub, read in this call'
    # spec: the applied version, the spec files committed, and what the planner cannot read at HEAD, the stage court's refusals among it
    { [ -n "$_na" ] || echo 'no applied version, .vid/tw/applied names no commit of this repository — /vid:vid-mode manual records it'
      _sd=$(specdiff_); [ -z "$_sd" ] || echo "not committed: $(echo $_sd) — commit them"
      _r=0; sh "$HERE/planner.sh" check --at HEAD > "$T/nck" 2> "$T/nce" || _r=$?; awk '$1 == "stages" || $1 == "unread" { print $0 " — a commit of the spec corrects it" }' "$T/nck"; [ "$_r" -le 1 ] || echo "planner.sh check cannot read HEAD: $(last_ "$T/nce")"; } > "$T/nw"
    nd_ spec analysis owner "$(join_ < "$T/nw")" "read at HEAD $(printf %.12s "$_nh"), the team has $(printf %.12s "$_na"); no export is read"
    # records: the writer's own at HEAD, then every part next.sh cannot read that the call's read does not say itself
    { VID_WRITER_AT=${_nh:-HEAD} sh "$HERE/writer.sh" pending > /dev/null 2> "$T/nre" || { last_ "$T/nre" | grep . || echo 'the records cannot be read at HEAD (writer.sh pending)'; }
      [ -z "$_na" ] || for _k in pend:pending chg:changes tg:triggers; do nx_ "${_k%:*}" "${_k#*:}" || grep -q '^unread' "$T/${_k%:*}" || echo "next.sh ${_k#*:}: $(last_ "$T/${_k%:*}.e")"; done
      cat "$T/pend" "$T/chg" "$T/tg" 2>/dev/null | awk -F'\t' -v R="$_rd" 'BEGIN { while ((getline l < R) > 0) { split(l, a, "\t"); if (a[1] == "unread") K[a[2], a[3]] = 1 } }
        $1 == "unread" && $2 != "due" && $2 != "read" && !(($2, $3) in K) { K[$2, $3] = 1; print "unread " $2 " " $3 ": " $4 (($2 == "writing") ? " — /vid:vid-mode manual takes stock again" : "") }'; } > "$T/nw"
    nd_ records analysis ViD "$(join_ < "$T/nw")" 'the records read whole'
    # folder (FB-4 B1, lib.sh foldersay): met while it holds the applied version's spec; else missing, in the words of the call's own context
    # line, and no line while that one is quiet
    if [ -f .vid/round/folder ] && command -v foldersay > /dev/null 2>&1; then _f=$(foldersay 2>/dev/null) || _f=''; _w=$(sed -n "s/^context${TAB}folder$TAB//p" "$T/tg" 2>/dev/null | head -n 1)
      case $_f in '') ;; "holds$TAB"*) nd_ folder analysis owner '' "${_f#*"$TAB"}" ;; *) [ -z "$_w" ] || nd_ folder analysis owner "$_w" ;; esac; fi
    # accepted: a published ticket closed on GitHub and not accepted (next.sh's `context closed`, its command the one that records it)
    _w=$(awk -v M=.vid/decide/merges -v RD="$_rd" 'BEGIN { while ((getline l < M) > 0) { split(l, a, "\t"); if (a[4] != "") A[a[2]] = 1 } while ((getline l < RD) > 0) { split(l, a, "\t"); if (a[1] == "ticket" && a[3] == "CLOSED") C[a[2]] = 1 } }
      $1 == "withdrawn" { W[$2] = 1 } $1 == "published" { P[$2] = 1 } END { for (n in P) if ((n in C) && !(n in W) && !(n in A)) print n }' .vid/tw/log 2>/dev/null | sort -n | sed 's/^/#/' | paste -sd ',' - | sed 's/,/, /g')
    nd_ accepted analysis owner "${_w:+$_w closed and not accepted — /vid:vid-accept-step <n> <commit> accepted \"<words>\" records each; the analysis goes on}" 'every closed ticket is accepted'
  fi
  _w=$(sh "$HERE/plan.sh" gate 2>/dev/null) && _w='' || _w="${_w:-off} — the vid-connect skill's start opens it; a plan that changes needs it"; nd_ call apply ViD "$_w" "the call's stage is on"
  _w=''; ! engnone || _w=$ENGASK; nd_ engines apply owner "$_w" 'named'
  # settings: GIT_OPTIONAL_LOCKS=0, so the gate's git status writes no index: ready runs on a read's path
  _w=$(skey issue-form); { GIT_OPTIONAL_LOCKS=0 sh "$HERE/writer.sh" gate 2>&1 | sed -n 's/^writer: gate — //p' | grep -v '^the plan is not ratified' || :
    [ -z "$_w" ] || [ "$(git cat-file -t "HEAD:$_w" 2>/dev/null)" = blob ] || echo "issue-form: $_w is no file committed at HEAD — commit it, or sh checks/planner.sh setup issue-form <path> --words \"<words>\""
    # SP-F70: the team's rules changed since ViD read them, as the call's read found (lib.sh ruleschg): said with the move, before the yes
    _rc=$(ruleschg); [ -z "$_rc" ] || echo "the team's rules for ViD's posts may have changed since ViD read them ($_rc): a post may break them — /vid:vid-mode manual takes stock again"
    # the trailer and first-line rules the spec publish checks before any write (github.sh spcheck): with ViD's own publish into one repository and
    # the team's rules on record (a rule or form line), each refusal of post-rules.sh trailer, the number not known yet
    if [ "$(skey layout)" = one ] && [ "$(skey spec-publish)" != hand ] && [ -f .vid/tw/post-rules ] && tr -d '\r' < .vid/tw/post-rules | grep -qE "^(rule|form)$TAB"; then
      for _tp in 'trailer pr' 'trailer commit' 'first-line pr'; do sh "$HERE/post-rules.sh" "${_tp% *}" "${_tp#* }" '{issue}' > "$T/ptr" 2>&1 ||
        grep -v '^[[:space:]]*$' "$T/ptr" | sed -e 's|:[[:space:]]*/vid mode manual takes stock again$||' -e 's|$| — /vid:vid-mode manual takes stock again|'; done; fi; } |
    sed -e 's|^the settings name no \([a-z-]*\): .*|& — sh checks/planner.sh setup \1 <owner>/<name> --words "<words>"|' -e 's|^spec-repo: .*|& — sh checks/planner.sh setup spec-repo <owner>/<name> --words "<words>"|' \
      -e 's|^the settings have no labels-prefix: .*|& — any answer sh checks/planner.sh setup records writes it|' -e 's|^open-tickets: .*|& — correct the line of .vid/tw/settings|' -e 's|has an uncommitted change$|& — commit it|' > "$T/nw"
  nd_ settings apply owner "$(join_ < "$T/nw")" 'whole'
  if [ "$(skey layout)" = one ] && [ "$(skey spec-publish)" = hand ]; then nd_ publish apply team "after the apply: its posts wait until the team has published the new export into the folder"; fi; }

# scope_: the analysis's reads (reads_ first): $T/pend, $T/tin (`<n>\t<id>\t<evidence>`), $T/tout (`<n>\t<id>`), $T/trg (covered,
# `<tier>\t<what>\t<subject>\t<evidence>`), $T/tp, REV (needed or none), $T/added
# drops_ <the team additions named without, `<n>\t<id>`>: each `without #<n> <id>` of $T/wo naming no such addition but a test open
# ticket n holds (its rows=, $T/tk) and HEAD's rows table still holds ($T/rh), taken out of #n in the owner's words, `<n>\t<id>` into
# $T/tdrop; each naming neither, or a retired test (the amendment marks it retired), `#<n> <id>: <why>`, printed
drops_() { : > "$T/tdrop"; awk -F'\t' -v TK="$T/tk" -v TD="$T/tdrop" -v RH="$T/rh" 'BEGIN { while ((getline l < TK) > 0) { split(l, a, "\t"); m = split(a[3], r, " "); for (j = 1; j <= m; j++) H[a[1], r[j]] = 1 }
      while ((getline l < RH) > 0) if (l !~ /^#/) { split(l, a, "\t"); hk[a[1]] = 1 } }
    FILENAME == ARGV[1] { O[$1, $2] = 1; next } $1 == "team" { split($2, a, " "); n = substr(a[1], 2); if ((n, a[2]) in O) next
      if (!((n, a[2]) in H)) print "#" n " " a[2] ": no test the team added to that ticket is in the pending spec alone, nor is it a test that open ticket holds"
      else if (!(a[2] in hk)) print "#" n " " a[2] ": a retired test, which the amendment marks retired on #" n ": nothing to take out"
      else if (!S[n, a[2]]++) print n "\t" a[2] > TD }' "$1" "$T/wo"; }
# specdiff_: each spec file whose working-tree bytes differ from HEAD's (a tracked file gone counts), compared byte for byte, so
# a read writes nothing: git diff would write a refreshed .git/index, and next.sh triggers, which reads replan.sh ready, changes no file
specdiff_() { for _f in $SPECF; do if git cat-file -e "HEAD:$_f" 2>/dev/null; then [ -f "$_f" ] && git show "HEAD:$_f" | cmp -s - "$_f" || echo "$_f"
    elif [ -n "$(git ls-files -- "$_f")" ]; then echo "$_f"; fi; done; }
scope_() {
  _sd=$(specdiff_); [ -z "$_sd" ] || ref "the spec files in the working tree differ from HEAD's ($(echo $_sd)): the analysis reads HEAD; land them first"
  nx_ pend pending || { sed 's/^/    /' "$T/pend.e" >&2; ref 'the pending changes could not be read (next.sh pending): nothing is analysed from a failed read'; }
  ! grep -q '^unread' "$T/pend" || { sed 's/^/    /' "$T/pend" >&2; ref 'the pending changes could not be read (an unread line): nothing is analysed from a failed read'; }
  nx_ chg changes || { sed 's/^/    /' "$T/chg.e" >&2; ref "the team's changes could not be read (next.sh changes)"; }
  nx_ tg triggers || { sed 's/^/    /' "$T/tg.e" >&2; ref "the call's triggers could not be read (next.sh triggers)"; }
  # GM M16: a partial read never reads as nothing: any unread part but due refuses, named
  # no read kept is a read unread, named `unread read`
  { if [ -f .vid/round/read ]; then cat .vid/round/read; else printf 'unread\tread\t-\tno read kept (.vid/round/read)\n'; fi; cat "$T/chg" "$T/tg"; } |
    awk -F'\t' '$1 == "unread" && $2 != "due" { print $2 " " $3 ": " $4; exit }' > "$T/unrd"
  [ ! -s "$T/unrd" ] || ref "the call's read is incomplete, unread $(head -n 1 "$T/unrd"): nothing is analysed from a partial read; call /vid next again"
  awk -F'\t' -v OFS='\t' 'FILENAME == ARGV[1] { if ($1 == "team") { split($2, a, " "); W[substr(a[1], 2), a[2]] = 1 } next }
    $1 == "added" && $4 == "pending-only" { if (($2, $3) in W) { print $2, $3 > "/dev/stderr" } else print $2, $3, $5 }' "$T/wo" "$T/chg" > "$T/tin" 2> "$T/tout"
  # else a test open ticket n holds (its rows=): taken out of #n in the owner's words (drops_)
  drops_ "$T/tout" > "$T/wbad"
  [ ! -s "$T/wbad" ] || ref "without $(head -n 1 "$T/wbad")"
  awk -F'\t' -v OFS='\t' -v K="$T/kinds" 'BEGIN { while ((getline l < K) > 0) { split(l, a, "\t"); nk++; KW[nk] = a[1]; KS[nk] = a[2] } }
    $1 == "trigger" || $1 == "quiet" { t = $2; w = $3; s = $4; ev = $5
      if (!nk) { if ((t == "critical" || t == "important" || w ~ /^(to-place-active|stage-to-correct)$/) && !($1 == "quiet" && $6 == "declined")) print t, w, s, ev; next }
      for (i = 1; i <= nk; i++) if (KW[i] == w && (KS[i] == "" || KS[i] == s)) { print t, w, s, ev; HIT[i] = 1; break } }
    END { for (i = 1; i <= nk; i++) if (!(i in HIT)) print "unraised\t" KW[i] (KS[i] == "" ? "" : " " KS[i]) > "/dev/stderr" }' "$T/tg" > "$T/trg" 2> "$T/unr"
  [ ! -s "$T/unr" ] || ref "no trigger is raised now of $(cut -f2 "$T/unr" | tr '\n' ',' | sed 's/,$//; s/,/, /g'): the analysis covers only what the call raises"
  { cat .vid/tw/to-place 2>/dev/null || :; } > "$T/tp"
  lread "$T/added" planner rows --added --at HEAD || exit 2; if grep -q '[^[:space:]]' "$T/added"; then REV=needed; else REV=none; fi
}

# ---- GM-3 U4: the apply move ----
one() { printf '%s' "$1" | tr '\t\n\r' '   ' | tr '"' "'" | sed 's/^ *//; s/ *$//'; }
# owned_ <out>: what the apply owes at the target, from the writer read there (VID_WRITER_AT=HEAD; GM-4 F7: due's own reasons,
# writer.sh due --why): `amend\t<n>\t<kind>\t<row or ->` (kind reset, reached or retired: its `why` lines, BL-B1 R4.2) for each open
# ticket, and `followup\t<step>\t<rows,>`; the tickets the call's read shows closed read as closed (VID_WRITER_CLOSED), since no
# sync is taken before the apply's own; needs reads_
owned_() { : > "$1"; VID_WRITER_CLOSED=$(awk -F'\t' '$1 == "ticket" && $3 == "CLOSED" { print $2 }' .vid/round/read 2>/dev/null | paste -sd ' ' -); export VID_WRITER_CLOSED
  VID_WRITER_AT=$HD sh "$HERE/writer.sh" due --why > "$T/wy" 2> "$T/e" || { sed 's/^/    /' "$T/e" >&2; die "what the apply owes could not be read (writer.sh due --why)"; }
  while IFS="$TAB" read -r n _s _r _a; do awk -v n="$n" -v OFS='\t' '$1 == "why" && $2 == n { print "amend", n, $3, $4 }' "$T/wy" >> "$1"; done < "$T/tk"
  awk -v OFS='\t' '$1 == "followup" { print "followup", $2, $3 }' "$T/wy" >> "$1"; }
# ownblock_ <out>: the plan as ratified ($T/rb) with the retired rows taken out (rows HEAD's rows table lacks), from rows:, needs and
# protected:; $T/oret the retired rows, $T/ochg each step changed; a step left with no row refuses (exit 1: it needs the analysis)
ownblock_() { grep -v '^#' "$T/rh" | cut -f1 > "$T/hid"; : > "$T/oret"; : > "$T/ochg"
  awk -v H="$T/hid" -v RTF="$T/oret" -v CG="$T/ochg" 'BEGIN { while ((getline l < H) > 0) I[l] = 1 }
    function kp(t) { return (t ~ /\.\./ || (t in I)) }
    /^[ \t]*step[ \t]/ { n = split($0, f, "|"); id = f[1]; sub(/^[ \t]*step[ \t]+/, "", id); gsub(/[ \t]+$/, "", id); c = 0
      for (i = 2; i <= n; i++) if (f[i] ~ /^[ \t]*rows:/) { m = split(f[i], t, /[ \t,]+/); v = " rows:"; k = 0
        for (j = 1; j <= m; j++) { if (t[j] == "" || t[j] == "rows:") continue; if (kp(t[j])) { v = v " " t[j]; k++ } else { print t[j] > RTF; c = 1 } }
        f[i] = v (i < n ? " " : "") ; if (!k) { print "empty " id > CG; exit 1 } }
      if (c) { print id > CG; o = f[1]; for (i = 2; i <= n; i++) o = o "|" f[i]; print o } else print; next }
    /^[ \t]*needs[ \t]/ { p = index($0, "|"); m = split(substr($0, 1, p - 1), t, /[ \t,]+/); v = ""; c = 0; for (j = 1; j <= m; j++) { if (t[j] == "" || t[j] == "needs") continue; if (kp(t[j])) v = v " " t[j]; else c = 1 }
      if (!c) print; else if (v != "") print "needs" v " |" substr($0, p + 1); next }
    /^[ \t]*protected:/ { v = $0; sub(/^[ \t]*protected:[ \t]*/, "", v); m = split(v, t, /[ \t,]+/); o = ""; for (j = 1; j <= m; j++) if (t[j] != "" && kp(t[j])) o = o " " t[j]; if (o != "") print "protected:" o; next }
    { print }' "$T/rb" > "$1" || return 1; sort -u "$T/oret" -o "$T/oret"; }
# adds_: why the apply needs the analysis, one line each in $T/adds (empty: nothing pending adds a test): an added row, a row a re-cut
# moved, a pending-only team addition, a row newly to place or another breach of the plan as ratified with its retired rows taken out
adds_() { : > "$T/adds"
  awk -F'\t' '$1 == "pending" && ($2 == "added" || $2 == "moved-stage") { print $2 " " $3 }' "$T/pend" >> "$T/adds"
  awk -F'\t' '{ print "team #" $1 " " $2 }' "$T/tin" >> "$T/adds"
  mkdir -p "$T/oc"; if ownblock_ "$T/oc/block"; then ( judge "$T/oc/block" ) > /dev/null 2> "$T/oje" || { sed 's/^ViD replan: //' "$T/oje" | tail -n 1; echo 'the plan as ratified could not be checked at HEAD'; } >> "$T/adds"
    grep '^rule-[124] ' "$T/jo" >> "$T/adds" 2>/dev/null || :   # rule 6 is the change lines own_ writes
  else echo "a step of the plan would hold no row once its retired rows leave: $(sed -n 's/^empty //p' "$T/ochg")" >> "$T/adds"; fi; }
# fresh_: 0 when .vid/next/proposal is fresh: its target HEAD and its hash the one hash_ prints now; or (P9-5) its target another commit
# and every part of its hash-parts but HEAD, the files it reads at HEAD among them, as parts_ gives it now
fresh_() { [ -f .vid/next/proposal/hash ] || return 1
  if [ "$(cat .vid/next/proposal/target 2>/dev/null)" = "$HD" ]; then [ "$(cat .vid/next/proposal/hash)" = "$(hash_)" ]; return; fi
  [ -s .vid/next/proposal/hash-parts ] || return 1
  parts_ all | grep -v "^HEAD$TAB" > "$T/pf1"; grep -v "^HEAD$TAB" .vid/next/proposal/hash-parts | cmp -s - "$T/pf1"; }
made_() { if [ -f .vid/next/proposal/made ]; then cat .vid/next/proposal/made; elif [ -d .vid/next/proposal ]; then echo analysis; else echo none; fi; }
# ownkey_ (FB-3 C5): what a refused making of the own proposal read that a refusal can come from: HEAD, the applied commit, the plan,
# the tickets' log lines and exports, the handed record, the settings and setup, the to-place list, the team's answers, the recorded
# writings, the tickets GitHub shows closed, ViD's copy of the spec repository and the scripts themselves; never a ticket's body, which the team edits
ownkey_() { { echo "$HD"; applied; grep '^plan-change ' .vid/metrics-events 2>/dev/null | tail -n 1; awk '$1 ~ /^(published|amended|withdrawn|export)$/' .vid/tw/log 2>/dev/null || :
    cat .vid/tw/handed .vid/tw/settings .vid/plan/setup .vid/tw/to-place .vid/next/team-answers 2>/dev/null || :
    for _f in .vid/tw/out/issue-*.md "$HERE/replan.sh" "$HERE/writer.sh" "$HERE/next.sh" "$HERE/planner.sh"; do [ ! -f "$_f" ] || git hash-object "$_f"; done
    awk -F'\t' '$1 == "ticket" && $3 == "CLOSED" { print $2 }' .vid/round/read 2>/dev/null || :; git --git-dir=.vid/spec.git for-each-ref --format='%(objectname) %(refname)' 2>/dev/null || :; } | git hash-object --stdin; }
# own_: the apply's own proposal (GM-3 U4, no analysis): the plan as ratified, the retired rows taken out, each changed step's change,
# written through analyse itself, so it has every file of the proposal's form; made own; its review `pending` while one is needed
own_() { took say own 1   # BL-B1 R7: its first output, what it should take
  [ -s "$T/oc/block" ] || ownblock_ "$T/oc/block" || ref 'a step would hold no row once its retired rows leave: the plan needs the analysis'
  S12=$(printf %.12s "$HD"); : > "$T/oc/changes"; for s in $(grep -v '^empty ' "$T/ochg"); do printf '%s\tscope-change\tcommit:%s\tthe retired tests %s leave the plan; each ticket keeps them listed, marked retired\n' "$s" "$S12" "$(paste -sd ' ' "$T/oret")" >> "$T/oc/changes"; done
  printf 'none\n' > "$T/oc/review"; S0=$(date -u +%s); VID_REPLAN_OWN=1 sh "$0" analyse --candidate "$T/oc" > "$T/oa" 2>&1 || { sed 's/^/    /' "$T/oa" >&2; _w=$(grep -v '^[[:space:]]*$' "$T/oa" | head -n 1 | sed 's/^[[:space:]]*//' | tr '\t' ' ')
    # FB-3 C5 (e): kept, with what it read, so the call leaves the move out while the same reason stands
    [ -z "$_w" ] || { mkdir -p .vid/next; printf '%s\t%s\n' "$(ownkey_)" "$_w" | put .vid/next/own-refused || :; }
    ref "the apply's own proposal could not be made: ${_w:-it was stopped}"; }
  rm -f .vid/next/own-refused; took add own $(( $(date -u +%s) - S0 ))   # FB-3 C5 (g), BL-B1 R7: the seconds it took, in .vid/tw/took
  printf 'own\n' > .vid/next/proposal/made; [ "$REV" != needed ] || { printf 'pending\n' > .vid/next/proposal/review; git hash-object .vid/next/proposal/review > .vid/next/proposal/review-hash; }; }
# rpage_: the page's reviewers' paragraph written again in place from the proposal's review (BL-B1 R2.8: the same form, every part
# before and after it kept), the page rendered, and the review's hash kept as shown
rpage_() { _p=.vid/next/proposal; [ -f "$_p/REPLAN-PAGE.md" ] || return 0; pwprep_ "$_p" && rsaid_ "$_p" > "$T/pw.said" || return 0
  awk -v S="$T/pw.said" 'BEGIN { getline sd < S } /^## / { k = 0 } k { next } { print } $0 == "## What the reviewers said" { print ""; print sd; print ""; k = 1 }' "$_p/REPLAN-PAGE.md" > "$T/rp" && cat "$T/rp" > "$_p/REPLAN-PAGE.md"
  sh "$HERE/page.sh" "$_p/REPLAN-PAGE.md" --out .vid/pages/REPLAN-PAGE.html > /dev/null 2>&1 || :; git hash-object "$_p/review" > "$_p/review-hash"; }
# ---- BL-B1 R2 (F-49): the re-plan page, the plain page the owner approved ----
# Drawn from a proposal's files (<dir>) and the rows tables at the applied commit ($T/ra) and at HEAD ($T/rh); the analysis, the
# apply's own proposal (through analyse) and `page` write it through rpw_ alone, and rpage_ writes its reviewers' paragraph again in
# place. ViD's own text on it (headings, labels, its sentences) uses none of ViD's own terms; a test's or the spec's words are shown
# as they are. Every test, step and ticket id is shown after its words in page.sh's grey form, `{ref: <id>}`. Needs reads_.
# pwprep_ <dir>: $T/pw.wh, $T/pw.wa (`<id>\t<words>`: its promise, else its fail-if, at HEAD and at the applied commit), $T/pw.cs (the
# proposal's plan parsed by BP) and $T/pw.nm (`<step>\t<name>\t<lane>`, the proposal's plan first, then the ratified one's)
pwprep_() { for _x in h a; do awk -F'\t' '!/^#/ && $1 != "" { print $1 "\t" ($8 != "" ? $8 : $9) }' "$T/r$_x" > "$T/pw.w$_x"; done
  awk "$BP" "$1/block" > "$T/pw.cs" || return 1
  awk -F'\t' 'function fv(s, k,   m, a, j) { m = split(s, a, / \| /); for (j = 1; j <= m; j++) if (index(a[j], k ": ") == 1) return substr(a[j], length(k) + 3); return "" }
    $1 !~ /:$/ && !($1 in S) { S[$1] = 1; print $1 "\t" fv($3, "name") "\t" fv($3, "lane") }' "$T/pw.cs" "$T/rs" > "$T/pw.nm"; }
# IDW: idw(s), each id in a sentence (`#<n>`, a step, a test or an item) drawn grey, page.sh's {ref: }, its punctuation kept outside
IDW='function idw(s,   m, a, j, o, t, b, c) { m = split(s, a, " "); o = ""; for (j = 1; j <= m; j++) { t = a[j]; b = ""; c = ""; while (t ~ /^[(]/) { b = b "("; t = substr(t, 2) }
    while (t ~ /[.,;:)]$/) { c = substr(t, length(t)) c; t = substr(t, 1, length(t) - 1) } if (t ~ /^(#[0-9]+|S[0-9]+|[A-Z]+-[0-9]+)$/) t = "{ref: " t "}"; o = o (j > 1 ? " " : "") b t c } return o }'
# rsaid_ <dir> [pending]: the reviewers' paragraph, one line: the two readers' result of the placements, then the review of the tests
# ViD adds (pending: the review not made yet, as the apply's own proposal has it until --review), then what the design reader found
# (.vid/next/designs, the vid-tech-design skill's lines in passes/reader.md's form; nothing said without it): how many it found, each
# mark's step, promise and reach, the owner's own asks, and what was left with why. Needs pwprep_
rsaid_() { _o=''; if [ -n "${VID_REPLAN_OWN:-}" ] || [ "$(cat "$1/made" 2>/dev/null)" = own ]; then _o=1; fi
  awk -F'\t' -v PL="$1/placements" -v RV="$1/review" -v WH="$T/pw.wh" -v NM="$T/pw.nm" -v OWN="$_o" -v PEND="${2:-}" -v DS=.vid/next/designs "$IDW"'
    # btw(s, a, b): the text of s after its first a, to the next b, or to the end; rw(s): idw, a step or a test in its words first
    function btw(s, a, b,   p) { p = index(s, a); if (!p) return ""; s = substr(s, p + length(a)); if (b != "" && (p = index(s, b))) s = substr(s, 1, p - 1); return tr(s) }
    function rw(s,   m, a, j, o, t, c) { m = split(s, a, " "); o = ""; for (j = 1; j <= m; j++) { t = a[j]; c = ""; while (t ~ /[.,;:)]$/) { c = substr(t, length(t)) c; t = substr(t, 1, length(t) - 1) }
        o = o (j > 1 ? " " : "") (((t in N) && N[t] != "") ? st(t) c : (t in W) ? tw(t) c : idw(a[j])) } return o }
    function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function tw(x) { return ((x in W) ? W[x] " " : "") "{ref: " x "}" }
    function st(x) { x = tr(x); return (x == "" || x == "-" || x == "none") ? "no step" : (((x in N) && N[x] != "") ? N[x] " " : "") "{ref: " x "}" }
    function ids(s,   m, a, j, o) { m = split(s, a, /[ ,]+/); o = ""; for (j = 1; j <= m; j++) if (a[j] != "") o = o (o == "" ? "" : ", ") tw(a[j]); return o }
    function kv(l, k) { return match(l, " " k "=[^ ]*") ? substr(l, RSTART + length(k) + 2, RLENGTH - length(k) - 2) : "0" }
    BEGIN { while ((getline l < WH) > 0) { split(l, a, "\t"); W[a[1]] = a[2] } while ((getline l < NM) > 0) { split(l, a, "\t"); N[a[1]] = a[2] }
      while ((getline l < PL) > 0) { if (l ~ /^placed /) P = l; else { split(l, a, "\t"); if (a[1] == "finding") F[++nf] = l } }
      if (P != "") { o = "Two readers checked where the tests go: " kv(P, "listed") " read, " kv(P, "right") " in the right step, " kv(P, "unjudged") " not judged; of their findings " kv(P, "stands") " stand, " kv(P, "partly") " stand in part and " kv(P, "refuted") " were disproved."
        for (i = 1; i <= nf; i++) { split(F[i], a, "\t"); o = o " " ids(a[4]) " in " st(a[5]) ": they would put it in " st(a[8]) (a[2] == "partly" ? ", in part" : "") "; " idw(tr(a[10])) "; the second reader: " idw(tr(a[11])) "." }
        if (nf) o = o " A finding refuses nothing: your words to the apply answer each one." }
      else o = (OWN ? "This proposal places no test anew" : "No test is placed anew") ", so the two readers had nothing to check."
      n = 0; z = 0; while ((getline l < RV) > 0) { l = tr(l); if (l == "") continue; if (l == "none") { z = 1; continue } if (l == "pending") { PEND = 1; continue }
        if (l ~ /^finding /) { sub(/^finding /, "", l); p = index(l, "|"); x = tr(substr(l, 1, p - 1)); R[++n] = tw(x) ": " idw(tr(substr(l, p + 1))) } }
      if (PEND != "") o = o " A fresh agent reviews the tests ViD adds before the apply."
      else if (n) { o = o " The review of the tests ViD adds found: "; for (i = 1; i <= n; i++) o = o (i > 1 ? "; " : "") R[i]; o = o ". Your words to the apply keep each finding shown here." }
      else o = o " The review of the tests ViD adds has nothing to show."
      nd = 0; sd = 0; dm = ""; dl = ""; while ((getline l < DS) > 0) { sub(/\r$/, "", l); if (l ~ /^steps=/) { sd = (l !~ /^steps=0[ \t]/); continue } if (l !~ /^[ \t]*design /) continue
        split(l, a, "|"); s = tr(a[1]); sub(/^design +/, "", s); kd = tr(a[2]); q = btw(l, "| quote: ", " | looked for: "); sub(/ *\([^()]*\)$/, "", q); sub(/^"/, "", q); sub(/[.]?"$/, "", q); p = index(l, " | question: "); qs = p ? substr(l, p + 13) : ""
        lf = btw(qs, " | left: ", ""); p = index(qs, " | left: "); if (p) { dl = dl " Looked at and left: " st(s) ", " idw(tr(substr(qs, 1, p - 1))) " \342\200\224 " idw(lf) (lf ~ /[.]$/ ? "" : "."); continue }
        if (kd != "owner") nd++
        dm = dm " In " st(s) (kd == "owner" ? " you asked for a technical design: \"" : ": \"") idw(q) "\". A wrong guess would reach " rw(btw(l, " | reaches: ", " | question: ")) ". Nothing waits for it. `/vid:vid-tech-design " s "` has ViD work it out." }
      if (sd) o = o " A reader looked for promises whose way of building is written nowhere, and found " (nd ? nd : "none") "."
      print o dm dl }' < /dev/null; }
# ownc_ <at>: the applied commit in force at that time (.vid/tw/applied.log), as the writer's ownc reads it: a ticket's own commit
ownc_() { awk -F'\t' -v t="$1" 'NF >= 2 { if (f == "") f = $1; if ($2 <= t) c = $1 } END { print (c != "" ? c : f) }' .vid/tw/applied.log 2>/dev/null | grep . || echo "$A"; }
# rpw_ <dir>: <dir>/REPLAN-PAGE.md written whole, in R2's order: the status line, in short, the counts, by kind of change, by ticket,
# steps moving teams, left for later, what the reviewers said, heads-ups, what applying does, the footer
rpw_() { _d=$1; pwprep_ "$_d" || return 1
  # what a test comes from: impact from the applied commit to HEAD (a reached line names the items), the items' titles at HEAD
  git show HEAD:PRD.md > "$T/pw.prd" 2>/dev/null || : > "$T/pw.prd"; git show HEAD:INVENTORY.md > "$T/pw.inv" 2>/dev/null || : > "$T/pw.inv"
  sh "$HERE/inventory.sh" impact --base "$A" --prd "$T/pw.prd" --inventory "$T/pw.inv" --detail --tickets > "$T/pw.imp" 2> "$T/e" || return 1
  { model prd "$T/pw.prd" 2>/dev/null | awk -F'|' '{ k = $1; gsub(/[ \t]/, "", k); sub(/AMENDED$/, "", k); t = $4; gsub(/^[ \t]+|[ \t]+$/, "", t); if (k != "" && t != "") print k "\t" t }'
    git show HEAD:DECISIONS.md 2>/dev/null | sed -n 's/^- \*\*\(D-[0-9]*\)\*\* *\([^|]*\).*/\1	\2/p' | sed 's/[[:space:]]*$//'; } > "$T/pw.tt"
  # a follow-up's tests: new, held by no ticket of its step yet (writer.sh mnew), else reworded or to re-check as due sorts them, by impact from the own commit of the closed ticket that last held each
  : > "$T/pw.fk"; if [ -s "$_d/followup" ]; then
    awk '$1 == "withdrawn" { W[$2] = 1 } $1 == "published" || $1 == "amended" { r = ""; t = ""; for (j = 3; j <= NF; j++) { if ($j ~ /^rows=/) r = substr($j, 6); if ($j ~ /^at=/ && t == "") t = substr($j, 4) }
        m = split(r, a, ","); for (j = 1; j <= m; j++) { N[a[j]] = $2; AT[a[j]] = t } } END { for (x in N) if (!(N[x] in W)) print x "\t" AT[x] }' .vid/tw/log 2>/dev/null > "$T/pw.fh"
    awk -F'\t' -v LG=.vid/tw/log 'BEGIN { while ((getline l < LG) > 0) { n = split(l, w, " "); if (w[1] != "published" && w[1] != "amended") continue; s = ""; r = ""; for (i = 3; i <= n; i++) { if (w[i] ~ /^step=/) s = substr(w[i], 6); if (w[i] ~ /^rows=/) r = substr(w[i], 6); if (w[1] == "published" && w[i] ~ /^kind=/ && w[i] !~ /^kind=(step|skeleton)$/) F[w[2]] = 1 }
        m = split(r, a, ","); for (j = 1; j <= m; j++) if (w[2] in F) A[a[j]] = 1; else S[s, a[j]] = 1 } }
      { m = split($2, a, ","); for (j = 1; j <= m; j++) if (a[j] != "" && !(a[j] in A) && !(($1, a[j]) in S)) print a[j] }' "$_d/followup" > "$T/pw.fm"
    for _r in $(cut -f2 "$_d/followup" | tr ',' ' '); do ! grep -qxF "$_r" "$T/pw.fm" && grep -q "^$_r$TAB" "$T/pw.fh" || { printf '%s\tnew\t\n' "$_r" >> "$T/pw.fk"; continue; }; _c=$(ownc_ "$(awk -F'\t' -v r="$_r" '$1 == r { print $2 }' "$T/pw.fh")")
      [ -f "$T/pw.fi.$_c" ] || sh "$HERE/inventory.sh" impact --base "$_c" --prd "$T/pw.prd" --inventory "$T/pw.inv" --detail --tickets > "$T/pw.fi.$_c" 2>/dev/null || : > "$T/pw.fi.$_c"
      awk -F'\t' -v r="$_r" -v OFS='\t' '$2 == r && $3 != "transition" && ($1 == "reset" || $1 == "reached") && !f { print r, $1, $3; f = 1 } END { if (!f) print r, "reached", "" }' "$T/pw.fi.$_c" >> "$T/pw.fk"; done; fi
  # a retired test's words: at the applied commit, else at its ticket's own commit, else from the ticket's recorded writing
  : > "$T/pw.rw"; awk -F'\t' '$2 == "retired"' "$_d/amend" > "$T/pw.rt"; while IFS="$TAB" read -r _n _k _r; do
    ! awk -F'\t' -v r="$_r" '$1 == r { f = 1 } END { exit !f }' "$T/pw.wa" || continue; _w=''
    _c=$(ownc_ "$(awk -F'\t' -v n="$_n" '$1 == n { print $4 }' "$T/tk")"); lread "$T/pw.oc" planner rows --at "$_c" 2>/dev/null || _w=''; [ ! -f "$T/pw.oc" ] || _w=$(awk -F'\t' -v r="$_r" '$1 == r { print ($8 != "" ? $8 : $9); exit }' "$T/pw.oc")
    # the recorded line, `> <its inventory fields>`: keyed as KEY keys a row (the id second for the rule, difference, exception,
    # suppression, hostility and seam kinds), its words the field planner.sh rows reads them from (a ROW's promise before Fails if; a
    # difference's paying-step: when it has one, else its sixth field, as planner.sh keeps it)
    [ -n "$_w" ] || _w=$(awk -v r="$_r" 'index($0, "> ") != 1 { next } { n = split(substr($0, 3), a, "|"); for (i = 1; i <= n; i++) gsub(/^[ \t]+|[ \t]+$/, "", a[i]); k = a[1]
        if (k ~ /^(rule|difference|exception|suppression|hostility|seam)$/) { if (a[2] != r) next; f = (k == "seam") ? 4 : (k == "difference") ? 6 : 3 } else { if (k != r) next; f = 6 }
        w = a[f]; if (k == "difference") for (i = 7; i <= n; i++) if (a[i] ~ /^paying-step:/) { w = a[i]; sub(/^paying-step:[ \t]*/, "", w) }
        p = index(w, " Fails if "); if (p > 1) w = substr(w, 1, p - 1); print w; exit }' ".vid/tw/out/issue-$_n.md" 2>/dev/null)
    [ -z "$_w" ] || printf '%s\t%s\n' "$_r" "$_w" >> "$T/pw.rw"; done < "$T/pw.rt"
  # the posts (BL-B1 R4.4): the proposal's posts, `<amend|publish|followup>\t<#n or step>`, which every analysis writes; a proposal
  # without one was made before them and is analysed again
  [ -f "$_d/posts" ] || { echo "the proposal has no posts list (.vid/next/proposal/posts): it was made before the list was kept; analyse again" > "$T/e"; return 1; }
  awk -F'\t' -v OFS='\t' '$1 ~ /^(amend|publish|followup)$/ { x = $2; sub(/^#/, "", x); print $1, x }' "$_d/posts" > "$T/pw.ps"
  # how long the posts should take (R7): the newest amend and publish runs' seconds times the posts of each kind
  _na=$(grep -c '^amend' "$T/pw.ps" || :); _nn=$(grep -vc '^amend' "$T/pw.ps" || :); _sa=$(took last amend); _sp=$(took last publish)   # lib.sh took, the one reader (BL-B1 R7.3)
  _est=''   # nothing to post: no estimate
  if [ $((_na + _nn)) -gt 0 ]; then if { [ "$_na" -gt 0 ] && [ -z "$_sa" ]; } || { [ "$_nn" -gt 0 ] && [ -z "$_sp" ]; }; then _est='how long they take cannot be told yet: no earlier one to go by'
    else _m=$(( (_na * ${_sa:-0} + _nn * ${_sp:-0} + 59) / 60 )); [ "$_m" -ge 1 ] || _m=1; _est="they should take about $_m min"; fi; fi
  _pe=''; [ -z "${VID_REPLAN_OWN:-}" ] || [ "${REV:-}" != needed ] || _pe=pending; rsaid_ "$_d" $_pe > "$T/pw.said" || return 1
  _o=''; if [ -n "${VID_REPLAN_OWN:-}" ] || [ "$(cat "$_d/made" 2>/dev/null)" = own ]; then _o=1; fi
  awk -F'\t' -v CS="$T/pw.cs" -v RSF="$T/rs" -v TK="$T/tk" -v WH="$T/pw.wh" -v WA="$T/pw.wa" -v NM="$T/pw.nm" -v AM="$_d/amend" -v PB="$_d/publish" \
    -v FU="$_d/followup" -v FK="$T/pw.fk" -v WN="$_d/warnings" -v LF="$_d/left" -v CH="$_d/changes" -v PL="$_d/placements" -v PS="$T/pw.ps" -v IMP="$T/pw.imp" \
    -v TT="$T/pw.tt" -v RW="$T/pw.rw" -v RD=.vid/round/read -v SAID="$T/pw.said" -v EST="$_est" -v LAY="$(skey layout)" -v BH="$(cat "$_d/block-hash" 2>/dev/null)" -v PH="$(cat "$_d/hash" 2>/dev/null)" "$IDW"'
    function tr(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function ref(x) { return "{ref: " x "}" }
    function wd(x) { return (x in W) ? W[x] : (x in RWd) ? RWd[x] : (x in WAd) ? WAd[x] : "" }
    function tw(x,   w) { w = wd(x); return (w != "" ? w " " : "") ref(x) }
    function sw(s) { return ((s in NMn) && NMn[s] != "" ? NMn[s] " " : "") ref(s) }
    # ViD'"'"'s own words in a why: its terms said plainly, and each id in it drawn grey
    function plain(s) { gsub(/topped up/, "added to", s); gsub(/top-ups?/, "addition", s); gsub(/pending/, "waiting", s); gsub(/triggers?/, "reason", s); sub(/[.]+$/, "", s); return idw(s) }
    function holder(n,   h) { h = (n in AS) ? AS[n] : ""; return (h == "" || h == "-") ? "no one yet" : h }
    # a ticket key: <n> a published ticket, S:<step> a new step'"'"'s ticket, F:<step> a follow-up of a step
    function tstep(k) { return (k ~ /^[SF]:/) ? substr(k, 3) : TS[k] }
    function tanc(k) { return (k ~ /^S:/) ? "step-" substr(k, 3) : (k ~ /^F:/) ? "followup-" substr(k, 3) : "ticket-" k }
    function tlab(k,   s) { s = tstep(k); if (k ~ /^S:/) return "[new ticket, " NMn[s] "](#" tanc(k) ") " ref(s); if (k ~ /^F:/) return "[follow-up ticket, " NMn[s] "](#" tanc(k) ") " ref(s); return "[" NMn[s] "](#" tanc(k) ") " ref("#" k " · " s) }
    function from(r, s, it,   m, a, j, o) { m = split(it, a, /[ ,]+/); o = ""; for (j = 1; j <= m; j++) if (a[j] != "") o = o (o == "" ? "" : "; ") ((a[j] in TTl) ? TTl[a[j]] " " : "") ref(a[j]); if (o == "" && (s in CHE)) o = CHE[s]; return o }
    function add(k, r, t, what, it) { if ((t, r, k) in SEEN) return; SEEN[t, r, k] = 1; ++ne; EK[ne] = k; ER[ne] = r; ET[ne] = t; EI[ne] = it; EW[ne] = what; CNT[k]++; if (!(t in CARD)) { CARD[t] = 1; if (t ~ /^[SF]:/) NEWC[++nn] = t; else PUBC[++np] = t } }
    function card(k) { if (!(k in CARD)) { CARD[k] = 1; if (k ~ /^[SF]:/) NEWC[++nn] = k; else PUBC[++np] = k } }
    function has(l, x,   m, a, j) { m = split(l, a, " "); for (j = 1; j <= m; j++) if (a[j] == x) return 1; return 0 }
    function count(n, word, anc) { return (n > 0) ? "[" n " " word "](#" anc ")" : "0 " word }
    BEGIN {
      while ((getline l < WH) > 0) { split(l, a, "\t"); W[a[1]] = a[2] } while ((getline l < WA) > 0) { split(l, a, "\t"); WAd[a[1]] = a[2] }
      while ((getline l < RW) > 0) { split(l, a, "\t"); RWd[a[1]] = a[2] } while ((getline l < TT) > 0) { split(l, a, "\t"); TTl[a[1]] = a[2] }
      while ((getline l < NM) > 0) { split(l, a, "\t"); NMn[a[1]] = a[2] }
      while ((getline l < CS) > 0) { split(l, a, "\t"); if (a[1] ~ /:$/) continue; CO[++nc] = a[1]; CR[a[1]] = a[2]; LC[a[1]] = (match(a[3], /lane: [^|]*/) ? tr(substr(a[3], RSTART + 6, RLENGTH - 6)) : "") }
      while ((getline l < RSF) > 0) { split(l, a, "\t"); if (a[1] ~ /:$/) continue; LR[a[1]] = (match(a[3], /lane: [^|]*/) ? tr(substr(a[3], RSTART + 6, RLENGTH - 6)) : ""); INR[a[1]] = 1 }
      while ((getline l < TK) > 0) { split(l, a, "\t"); TS[a[1]] = a[2]; if (!(a[2] in NT) || a[1] + 0 > NT[a[2]] + 0) NT[a[2]] = a[1] }
      while ((getline l < RD) > 0) { split(l, a, "\t"); if (a[1] == "ticket") AS[a[2]] = a[4] }
      while ((getline l < IMP) > 0) { split(l, a, "\t"); if (a[1] == "reached" && a[3] != "transition") IMI[a[2]] = a[3] }
      while ((getline l < CH) > 0) { split(l, a, "\t"); s = tr(a[1]); if (s == "") continue; if (tr(a[3]) != "" && tr(a[3]) != "-") CHE[s] = tr(a[3]); if (tr(a[4]) != "") CHX[s] = tr(a[4]) }
      while ((getline l < PS) > 0) { split(l, a, "\t"); k = (a[1] == "amend") ? a[2] : (a[1] == "publish") ? "S:" a[2] : "F:" a[2]; POST[k] = 1; PO[++npo] = k }
      while ((getline l < PL) > 0) { split(l, a, "\t"); if (a[1] != "finding") continue; m = split(a[4], q, /[ ,]+/); for (j = 1; j <= m; j++) if (q[j] != "" && tr(a[8]) != "" && tr(a[8]) != "none") BETTER[q[j]] = tr(a[8]) }
      # by kind: the amend lines (added new, reset reworded, reached to re-check, retired retired), a new step'"'"'s rows, a follow-up'"'"'s
      # a test taken out of a ticket in the owner'"'"'s words (dropped): on that ticket'"'"'s card, where it goes said; counted where it goes
      while ((getline l < AM) > 0) { split(l, a, "\t"); if (a[2] == "dropped") { card(a[1]); DRP[a[1]] = DRP[a[1]] " " a[3]; continue }
        k = (a[2] == "added") ? "new" : (a[2] == "reset") ? "reworded" : (a[2] == "reached") ? "recheck" : (a[2] == "retired") ? "retired" : ""
        if (k == "") continue; card(a[1]); if (a[3] != "" && a[3] != "-") add(k, a[3], a[1], (k == "new") ? "added to this ticket" : "", IMI[a[3]]) }
      while ((getline l < PB) > 0) { s = tr(l); if (s == "") continue; card("S:" s); m = split(CR[s], q, " "); for (j = 1; j <= m; j++) add("new", q[j], "S:" s, "in the new ticket of its step", "") }
      while ((getline l < FK) > 0) { split(l, a, "\t"); FKK[a[1]] = (a[2] == "new") ? "new" : (a[2] == "reset") ? "reworded" : "recheck"; FKI[a[1]] = a[3] }
      while ((getline l < FU) > 0) { split(l, a, "\t"); s = tr(a[1]); if (s == "") continue; card("F:" s); m = split(a[2], q, /[ ,]+/); for (j = 1; j <= m; j++) if (q[j] != "") add((q[j] in FKK) ? FKK[q[j]] : "recheck", q[j], "F:" s, "", FKI[q[j]]) }
      for (i = 1; i <= ne; i++) { r = ER[i]; s = tstep(ET[i]); EF[i] = from(r, s, EI[i]); f = (ET[i] ~ /^F:/) ? "; it goes out again in a follow-up ticket of its step" : ""
        if (EK[i] == "reworded") EW[i] = "its words change" f; else if (EK[i] == "recheck") EW[i] = "its words are unchanged; " (EF[i] != "" ? EF[i] : "what it comes from") " changed" f
        else if (EK[i] == "retired") EW[i] = "it is no longer in the spec; the ticket keeps it, marked retired" }
      # steps moving teams: each step of both plans whose lane differs
      for (i = 1; i <= nc; i++) { s = CO[i]; if ((s in INR) && LR[s] != LC[s]) MV[++nm] = s }
      # left for later: each test the proposal leaves, with why
      while ((getline l < LF) > 0) { split(l, a, "\t"); k = a[1]; x = tr(a[2]); y = tr(a[3]); if (k == "trigger" || x == "") continue
        if (k == "step") { m = split(CR[x], q, " "); for (j = 1; j <= m; j++) { LT[++nl] = q[j]; LY[nl] = "its new step " sw(x) " is not published now, in your words" } continue }
        if (k == "team") { split(x, q, " "); LT[++nl] = q[2]; LY[nl] = "the team" "\047" "s addition to " ref(q[1]) ", left out in your words"; continue }
        if (k == "other-stage") { split(x, q, " "); x = q[1] }
        LT[++nl] = x; LY[nl] = plain(y) }
      nk = split("new reworded recheck retired", KO, " "); split("New|Reworded|To re-check|Retired", KH, "|"); split("new|reworded|to re-check|retired", KW, "|")
      for (i = 1; i <= nk; i++) tot += CNT[KO[i]]
      # the page
      print "# The re-plan proposal\n"
      print "Nothing is sent to the team yet: your words to `implement-replan \"<your words>\"` send it, as shown here, and nothing else.\n"
      print "## In short\n"
      o = ""; for (i = 1; i <= nk; i++) o = o (i > 1 ? ", " : "") (CNT[KO[i]] + 0) " " KW[i]
      print "- **Tests changing:** " (tot + 0) ": " o "."
      nnew = 0; for (i = 1; i <= npo; i++) if (PO[i] ~ /^[SF]:/) nnew++
      print "- **Posts:** " (npo ? "the apply posts to " npo " ticket" (npo > 1 ? "s" : "") ", " nnew " of them new; " EST "." : "the apply posts to no ticket.")
      print "- **Steps moving teams:** " (nm + 0) "."
      print "- **Tests left for later:** " (nl + 0) ".\n"
      o = ""; for (i = 1; i <= nk; i++) o = o (i > 1 ? " · " : "") count(CNT[KO[i]] + 0, KW[i], "kind-" KO[i])
      print o " · " count(nm + 0, "steps moving teams", "steps-moving-teams") " · " count(nl + 0, "left for later", "left-for-later") "\n"
      print "## By kind of change\n"; if (!tot) print "No test changes.\n"
      for (i = 1; i <= nk; i++) { if (!CNT[KO[i]]) continue; print "{at: kind-" KO[i] "}\n### " KH[i] "\n"
        for (j = 1; j <= ne; j++) if (EK[j] == KO[i]) print "- " tw(ER[j]) " — on " tlab(ET[j]) ": " EW[j] "." ((EK[j] != "recheck" && EF[j] != "") ? " Comes from: " EF[j] "." : "")
        print "" }
      print "## By ticket\n"; if (!np && !nn) print "No ticket changes.\n"
      # published tickets by number, then the new ones by step, in the plan'"'"'s order
      for (i = 2; i <= np; i++) { x = PUBC[i]; for (j = i - 1; j >= 1 && PUBC[j] + 0 > x + 0; j--) PUBC[j + 1] = PUBC[j]; PUBC[j + 1] = x }
      nq = 0; for (i = 1; i <= np; i++) Q[++nq] = PUBC[i]; for (c = 1; c <= nc; c++) for (i = 1; i <= nn; i++) if (substr(NEWC[i], 3) == CO[c]) Q[++nq] = NEWC[i]
      for (i = 1; i <= nn; i++) { f = 0; for (j = 1; j <= nq; j++) if (Q[j] == NEWC[i]) f = 1; if (!f) Q[++nq] = NEWC[i] }
      for (i = 1; i <= nq; i++) { k = Q[i]; s = tstep(k)
        print "{at: " tanc(k) "}\n### " ((k ~ /^S:/) ? "New ticket: " sw(s) : (k ~ /^F:/) ? "Follow-up ticket: " sw(s) : "Ticket: " NMn[s] " " ref("#" k " · " s)) "\n"
        print "- **Team:** " ((s in LC) && LC[s] != "" ? LC[s] : (LR[s] != "" ? LR[s] : "not named")) ". **Held by:** " ((k ~ /^[SF]:/) ? "no one yet" : holder(k)) "."
        if (s in CHX) print "- **The plan" "\047" "s change here:** " CHX[s] "."
        for (j = 1; j <= ne; j++) { if (ET[j] != k) continue; r = ER[j]
          if (EK[j] == "new") print "- New: " tw(r) "."
          else if (EK[j] == "reworded") print "- Reworded: **Before:** " ((r in WAd) ? WAd[r] : "not in the spec the team has") " **Now:** " ((r in W) ? W[r] : "no longer in the spec") " " ref(r)
          else if (EK[j] == "recheck") print "- To re-check: " tw(r) " — " EW[j] "."
          else print "- Retired: " tw(r) "." }
        q2 = split(DRP[k], dq, " "); for (j = 1; j <= q2; j++) { r = dq[j]; ds = ""; for (c = 1; c <= nc; c++) if (has(CR[CO[c]], r)) ds = CO[c]
          print "- Taken out, in your words: " tw(r) " — " (ds != "" ? "it moves to " sw(ds) : "it is left for later") "." }
        print "- " ((k in POST) ? ((k ~ /^[SF]:/) ? "The apply publishes this ticket." : "The apply posts to this ticket.") : ((k ~ /^[SF]:/) ? "The apply does not publish this ticket now." : "The apply does not post to this ticket.")) "\n" }
      print "## Steps moving teams\n"
      if (nm) { print "| Step | Held by | The plan showed | The plan will show |\n|---|---|---|---|"; for (i = 1; i <= nm; i++) { s = MV[i]; print "| " sw(s) " | " ((s in NT) ? holder(NT[s]) : "no one yet") " | " (LR[s] != "" ? LR[s] : "no team") " | " (LC[s] != "" ? LC[s] : "no team") " |" } print "" }
      else print "None.\n"
      print "## Left for later\n"; if (!nl) print "None.\n"
      for (i = 1; i <= nl; i++) print "- " tw(LT[i]) " — " LY[i] "." ((LT[i] in BETTER) ? " The two readers would put it in " sw(BETTER[LT[i]]) "." : "")
      if (nl) print ""
      getline sd < SAID; print "## What the reviewers said\n\n" sd "\n"
      print "## Heads-ups\n"; nh = 0
      split("size|builds|held|limit|stage-ahead|not-taken|outside|withdraw|design", HK, "|"); split("A large ticket|Built apart|Not asked again|Over the open-ticket limit|Ahead of its stage|Not taken yet|Waits on another system|A ticket withdrawn|Needs a technical design", HL, "|")
      for (i = 1; i <= 9; i++) LAB[HK[i]] = HL[i]
      while ((getline l < WN) > 0) { split(l, a, "\t"); k = tr(a[1]); if (k == "") continue; x = tr(a[2]); y = tr(a[3]); nh++; lb = (k in LAB) ? LAB[k] : k; gsub(/-/, " ", lb)
        p = index(y, " \342\200\224 ")
        if (k == "held" && p) print "- **" lb "** on " ref(x) ": " tw(substr(y, 1, p - 1)) " — " plain(substr(y, p + 5)) "."
        else if (k == "builds" && (p = index(y, "with its rows: "))) print "- **" lb "**: " tw(x) " shares no requirement and no module with the other tests of its ticket: " plain(substr(y, p + 15)) "."
        else if (k == "flagged" && (p = index(y, ": "))) print "- The plan was flagged before this change, which adds none: " plain(substr(y, p + 2)) "."
        else print "- **" lb "** " ref(x) ": " plain(y) "." }
      if (!nh) print "None."
      print "\n## What applying does\n"; n = 0
      print ++n ". The new plan is recorded."
      if (LAY == "one") print ++n ". The spec goes to the team" "\047" "s repository folder, as one pull request, before any ticket."
      for (i = 1; i <= npo; i++) { k = PO[i]; s = tstep(k); if (k ~ /^[SF]:/) print ++n ". A " ((k ~ /^F:/) ? "follow-up" : "new") " ticket is published for " sw(s) "."; else print ++n ". The ticket " tlab(k) " gets its update." }
      if (npo) print ++n ". " toupper(substr(EST, 1, 1)) substr(EST, 2) "."; else print ++n ". No ticket is posted to."
      print ++n ". Nothing else is touched: no other ticket and no code; the tests left for later wait on the list to place.\n"
      print ref("proposal " PH " · plan " BH) }' < /dev/null > "$_d/REPLAN-PAGE.md"; }
# rcheck <file>: a review's form, `none` alone or `finding <row ViD added> | <why>` lines (planner.sh review --in's)
rcheck() { awk -v AD="$T/added" "$KEY"' BEGIN { while ((getline l < AD) > 0) { k = key(l); if (k != "") A[k] = 1 } } /^[ \t]*$/ { next } { n++ } /^[ \t]*none[ \t]*$/ { z++; next }
    /^finding [^ |]+ *\|/ { x = $2; if (!(x in A)) { print x " is no row ViD added"; exit } next } { print "a line out of form: " substr($0, 1, 60); exit } END { if (!n) print "it is empty"; else if (z && n > 1) print "none with findings" }' "$1"; }

# keptin_ <a block parsed by BP> (FB-4 A1b): each row of the to-place list that block leaves in the step the ratified plan ($T/rs) has it
# in, a step of another stage ($T/pst the block's steps' stages, the planner's; $T/rh the rows' at HEAD); needs judge of that block
keptin_() { awk -F'\t' -v CS="$1" -v RSF="$T/rs" -v PST="$T/pst" -v RH="$T/rh" '
  BEGIN { while ((getline l < CS) > 0) { split(l, a, "\t"); if (a[1] ~ /:$/) continue; m = split(a[2], r, " "); for (j = 1; j <= m; j++) c[r[j]] = a[1] }
    while ((getline l < RSF) > 0) { split(l, a, "\t"); if (a[1] ~ /:$/) continue; m = split(a[2], r, " "); for (j = 1; j <= m; j++) o[r[j]] = a[1] }
    while ((getline l < PST) > 0) { split(l, a, "\t"); st[a[1]] = a[3] } while ((getline l < RH) > 0) { split(l, a, "\t"); sg[a[1]] = a[5] } }
  NF && ($1 in c) && c[$1] == o[$1] && st[c[$1]] != sg[$1] { print $1 }' .vid/tw/to-place 2>/dev/null || :; }

# scratch_ <what it is for>: $SC, the scratch copy of the repository a dry run works in: a clone, its branch and settings, the checks as the
# working tree holds them, .vid/ by lib.sh's one list (vid_scratch, FP-P2 F-052) and no half-made proposal; 1, SCW saying why
scratch_() { SCW=''; SC=$T/sc; git clone -q -c core.longpaths=true --no-hardlinks . "$SC" 2> "$T/e" || { SCW="no scratch copy for $1: $(tail -n 1 "$T/e")"; return 1; }
  BR=$(git symbolic-ref -q --short HEAD || true); if [ -n "$BR" ]; then git -C "$SC" checkout -q -B "$BR" HEAD 2>/dev/null; fi
  for k in core.hooksPath user.name user.email; do v=$(git config --get "$k" || true); [ -z "$v" ] || git -C "$SC" config "$k" "$v"; done
  [ ! -d checks ] || cp -R checks "$SC/"
  vid_scratch "$SC" || { SCW="no scratch copy of .vid/ for $1"; return 1; }
  rm -rf "$SC/.vid/next"/.proposal.*; }

# steps15: the apply's steps 1 to 5, in the repository at the working directory (ViD's, or the dry run's scratch copy), the proposal
# at .vid/next/proposal; with PO=--plan-only (SP-F72, the analysis's try), up to the plan change; WD the owner's words (one line), TGT the target. Prints a line each thing recorded; 1 on the first refusal
steps15() { P=.vid/next/proposal; N0=$(now)
  # 1. the applied commit, logged; the proposal's PLAN.md committed when it differs from HEAD's
  A0=$(applied); mkdir -p .vid/tw; touch .vid/tw/applied.log
  [ -s .vid/tw/applied.log ] || [ -z "$A0" ] || [ "$A0" = "$TGT" ] || printf '%s\t%s\tseed\n' "$A0" "$N0" >> .vid/tw/applied.log
  printf '%s\n' "$TGT" | put .vid/tw/applied || { echo 'the applied commit could not be written' >&2; return 1; }
  printf '%s\t%s\tapply\n' "$TGT" "$N0" >> .vid/tw/applied.log; echo "applied $(printf %.12s "$TGT")"
  if ! git show HEAD:PLAN.md 2>/dev/null | cmp -s - "$P/PLAN.md"; then cp "$P/PLAN.md" PLAN.md && git add PLAN.md && git commit -q -m 'PLAN.md: the re-plan applied on the owner'"'"'s yes' -m "REQs: none
Decisions: none — PLAN.md as the re-plan's proposal holds it, applied on the owner's yes (checks/replan.sh apply)
Seams: none
Owner: \"$WD\"" -- PLAN.md > "$T/cm" 2>&1 || { sed 's/^/    /' "$T/cm" >&2; echo 'PLAN.md could not be committed' >&2; return 1; }; echo "plan-md $(git rev-parse --short=12 HEAD)"; fi
  # 2. the to-place list, written whole: each row the block puts in a step of its own stage, or moves, off it (FB-4 A1b: the stages are
  # the apply's check's, $T/pst and $T/rh; the plan as ratified, $T/rs), each other kept with its words, the rows the proposal
  # leaves in no step (no-step) and the re-cut rows it leaves in their tickets (other-stage) put on it in the owner's words
  awk "$BP" "$P/block" | awk -F'\t' '$1 !~ /:$/ { n = split($2, r, " "); for (i = 1; i <= n; i++) print r[i] }' | sort -u > "$T/inb"
  awk "$BP" "$P/block" > "$T/bps"; keptin_ "$T/bps" > "$T/kin"
  # a row the proposal leaves otherwise than its line says (moved out of its step into none) takes a new line
  awk -F'\t' -v B="$T/inb" -v K="$T/kin" -v L="$P/left" 'BEGIN { while ((getline l < B) > 0) I[l] = 1; while ((getline l < K) > 0) delete I[l]
      while ((getline l < L) > 0) { split(l, a, "\t"); if (a[1] ~ /^(no-step|other-stage)$/) { sub(/ .*/, "", a[2]); N[a[2]] = a[1] } } }
    NF && !($1 in I) && (!($1 in N) || N[$1] == $2)' .vid/tw/to-place > "$T/tpk" 2>/dev/null || :
  { cat "$T/tpk"
    awk -F'\t' -v OFS='\t' -v t="$N0" -v w="$WD" -v B="$T/inb" -v TP="$T/tpk" 'BEGIN { while ((getline l < B) > 0) I[l] = 1; while ((getline l < TP) > 0) { split(l, a, "\t"); H[a[1]] = 1 } }
      $1 == "no-step" && !($2 in I) && !($2 in H) { print $2, "no-step", t, w; H[$2] = 1 }
      $1 == "other-stage" { r = $2; sub(/ .*/, "", r); if (!(r in H)) { print r, "other-stage", t, w; H[r] = 1 } }' "$P/left"; } > "$T/tpn"
  awk -F'\t' 'FILENAME == ARGV[1] { N[$1] = 1; next } NF && !($1 in N) { print "off-to-place " $1 }' "$T/tpn" .vid/tw/to-place 2>/dev/null || :
  awk -F'\t' 'FILENAME == ARGV[1] { O[$1] = 1; next } !($1 in O) { print "to-place " $1 " " $2 }' .vid/tw/to-place "$T/tpn" 2>/dev/null || awk -F'\t' '{ print "to-place " $1 " " $2 }' "$T/tpn"
  put .vid/tw/to-place < "$T/tpn" || { echo 'the to-place list could not be written' >&2; return 1; }
  # 3. each pending-only team addition the proposal takes in: the owner's yes, in the apply's words (U5)
  if [ -s "$P/team-in" ]; then mkdir -p .vid/next; awk -F'\t' -v OFS='\t' -v t="$N0" -v w="$WD" 'NF { print $1, "added", $2, $3, "yes", t, w }' "$P/team-in" >> .vid/next/team-answers || return 1
    awk -F'\t' 'NF { print "team-in #" $1 " " $2 }' "$P/team-in"; fi
  # and each test the proposal takes out of an open ticket on the owner's words (its dropped amend lines): the yes to that drop, its
  # evidence the drop's own as next.sh changes gives it (12 hex of `dropped TAB <n> TAB <id>`), so the amendment's drop reads answered
  awk -F'\t' -v OFS='\t' '$2 == "dropped" { print $1, $3 }' "$P/amend" > "$T/pdr"
  if [ -s "$T/pdr" ]; then mkdir -p .vid/next; while IFS="$TAB" read -r _n _r; do
      printf '%s\tdropped\t%s\t%s\tyes\t%s\t%s\n' "$_n" "$_r" "$(printf 'dropped\t%s\t%s' "$_n" "$_r" | git hash-object --stdin | cut -c1-12)" "$N0" "$WD"; done < "$T/pdr" >> .vid/next/team-answers || return 1
    awk -F'\t' '{ print "dropped #" $1 " " $2 }' "$T/pdr"; fi
  # 4 and 5. GM-4 F9: land.sh's one landing step, as a landing in GitHub auto makes it: a landed re-cut's stage: moved (STAGES.md read
  # at the target), the block and its plan change with the proposal's triggers, evidence and expected effects (none when the block
  # is the newest recorded plan), the review recorded, each finding the page showed kept in the owner's words, the planner's page and
  # the ratification
  pcargs_ "$P/changes" "$TGT"   # FIX-BATCH-T3 (F-35): the one building of the plan change's arguments, the check's too
  if [ -n "$EV" ]; then set -- --evidence "$EV"; else set --; fi
  ! grep -q "^spec${TAB}STAGES.md${TAB}" "$P/pending" || set -- "$@" --stages "$TGT"
  if sh "$HERE/land.sh" step --block "$P/block" --if-new --why "the re-plan applied on the owner's yes: $WD" --trigger "$TG" "$@" --expect "$EX" ${PO:-} --review "$P/review" --had "$T/had" --words "$WD" 2> "$T/lse"; then sed 's/^ViD land: //' "$T/lse" >&2
  else sed 's/^ViD land: //' "$T/lse" >&2; return 1; fi; }

# apply_ --words "<words>" [--review <file>]
apply_() { WD=''; RVF=''; while [ $# -gt 0 ]; do case $1 in --words) [ $# -ge 2 ] || usage; WD=$(one "$2"); shift 2 ;; --review) [ $# -ge 2 ] || usage; RVF=$2; shift 2 ;; *) usage ;; esac; done
  [ -n "$WD" ] || ref "no words: the apply is done only on the owner's yes, --words \"<their words>\""
  [ -z "$RVF" ] || [ -f "$RVF" ] || die "--review $RVF: no file there"
  ! manual || needs_ apply | awk -F'\t' '$3 == "missing"'   # FB-4 A3: what its posts need and lack, first; none refuses
  reads_; P=.vid/next/proposal; M=$(made_)
  # which proposal: a fresh analysis; else, with nothing pending that adds a test, the apply's own (kept while fresh, so a review shown stays)
  if [ "$M" = analysis ]; then fresh_ || { echo "ViD replan: refused — $(stale_) (the analysis at $(printf %.12s "$(cat "$P/target" 2>/dev/null)"), HEAD $(printf %.12s "$HD") now): analyse again, /vid next planning-analysis" >&2; exit 4; }
  else scope_; adds_; [ ! -s "$T/adds" ] || { sed 's/^/    /' "$T/adds" >&2; ref "something pending adds a test (above): the apply needs a fresh analysis first, /vid next planning-analysis"; }
    [ -s "$T/pend" ] || ref 'nothing is pending: the applied version is the newest spec, and there is nothing to apply'
    # the apply's own proposal is never applied unseen: made (or made again) here, it is shown, and refused
    if [ "$M" != own ] || ! fresh_; then own_; echo "ViD replan: refused — the apply's own proposal is made and its page written (.vid/pages/REPLAN-PAGE.html, the plan block $(cat "$P/block-hash")): shown again; your next implement-replan words apply it" >&2; exit 4; fi; fi
  # the review: the analysis's; or, for the apply's own proposal, the fresh agent's the apply's skill step made (--review), when
  # planner.sh rows --added --at <target> prints rows. A finding the owner has not seen refuses this apply and is shown
  if grep -qx pending "$P/review"; then [ -n "$RVF" ] || ref "the rows ViD's planner adds at the target need a fresh agent's review first (planner.sh rows --added --at HEAD): its output, --review <file>"
    lread "$T/added" planner rows --added --at HEAD || exit 2; b=$(rcheck "$RVF"); [ -z "$b" ] || ref "--review $RVF: $b"
    tr -d '\r' < "$RVF" > "$P/review"; rpage_
    if grep -q '^finding ' "$P/review"; then grep '^finding ' "$P/review" | sed 's/^finding /    /' >&2
      ref "the review found what you have not seen yet (above): your next implement-replan words keep each as written, or run the analysis again"; fi
  elif [ -n "$RVF" ]; then echo "ViD replan: the proposal's own review stands; --review $RVF is not read"; fi
  # the review recorded is the one the page showed (its hash kept as the page was written); one changed since
  # refuses this apply and is shown again, before any finding is kept
  if [ "$(git hash-object "$P/review")" != "$(cat "$P/review-hash" 2>/dev/null)" ]; then { echo '    the review now:'; sed 's/^/    /' "$P/review"; } >&2; rpage_
    ref "the proposal's review changed since its page showed it (above): shown again; your next implement-replan words keep each finding as written, or run the analysis again"; fi
  # P9-5: fresh over a HEAD that only other files moved: the apply is of this HEAD, so the proposal's target and its HEAD part are
  if [ "$(cat "$P/target")" != "$HD" ]; then awk -F'\t' -v OFS='\t' -v h="$(printf '%s\n' "$HD" | h12_)" '$1 == "HEAD" { $2 = h } { print }' "$P/hash-parts" > "$T/php" && put "$P/hash-parts" < "$T/php" &&
    printf '%s\n' "$HD" | put "$P/target" || ref "the proposal's target could not be written: nothing applied"; fi
  # checked whole before anything is recorded: the check again, then steps 1 to 5 on a scratch copy (land.sh's dry run)
  awk -F'\t' -v OFS='\t' '$2 == "dropped" { print $1, $3 }' "$P/amend" > "$T/tdrop"   # the tests the owner named taken out, as the analysis judged them
  # SP-F69 hotfix: the checks that hang on no other each run, and one refusal names every reason they find: the re-plan rules (the
  # planner's flags among them) and the issue form's titles (planner.sh titles, the ratification's own check, run alone so it is named
  # wherever the apply stops); the dry run, which replays the block, only once the rules hold, and its steps in order, a step that
  # refuses before the ratification leaving the later ones not reached
  judge "$P/block"; grep '^rule-' "$T/jo" > "$T/rbr" || :
  TGT=$(cat "$P/target"); sh "$HERE/planner.sh" titles --block "$P/block" --at "$TGT" > "$T/ttb" 2> /dev/null || : > "$T/ttb"; : > "$T/drye"; DRF=''
  if [ ! -s "$T/rbr" ]; then scratch_ 'the dry run' || ref "$SCW: nothing applied"
  ( cd "$SC" && steps15 ) > "$T/dry" 2> "$T/drye" || DRF=1; fi
  if [ -s "$T/rbr" ] || [ -s "$T/ttb" ] || [ -n "$DRF" ]; then RWS=''
    if [ -s "$T/rbr" ]; then cat "$T/rbr" >&2; RWS="the proposal breaks $(grep -c . "$T/rbr") re-plan rule(s), so its steps 1 to 5 were not tried on a scratch copy"; fi
    if [ -n "$DRF" ]; then sed 's/^/    /' "$T/drye" >&2; _dw=$(grep -v '^ ' "$T/drye" | tail -n 1); RWS="the dry run of the apply's steps 1 to 5 refused: $_dw"
      case $_dw in 'the ratification was refused'*) ;; *) RWS="$RWS; its later steps, the ratification among them, were not reached" ;; esac; fi
    awk -v DF="$T/drye" 'BEGIN { while ((getline l < DF) > 0) d = d "\n" l } index(d, $0) == 0 { print "    the issue form: " $0 }' "$T/ttb" >&2
    [ ! -s "$T/ttb" ] || RWS="${RWS:+$RWS; }the issue form's title breaks the team's title rules for $(grep -c . "$T/ttb") step(s)"
    ref "$RWS (above): nothing applied"; fi
  # the apply: steps 1 to 5 (rolled back whole if one fails), then the posts, inside the call's stage (GM-4 F2: none of its own)
  for f in .vid/tw/applied .vid/tw/applied.log .vid/tw/to-place .vid/next/team-answers .vid/RUN-STATE.md .vid/metrics-events; do if [ -f "$f" ]; then cp "$f" "$T/bk.$(echo "$f" | tr / _)"; fi; done
  mkdir -p .vid/plan .vid/plans; cp -R .vid/plan "$T/bk-plan"; cp -R .vid/plans "$T/bk-plans"; H0=$(git rev-parse HEAD)
  TFR=''; sh "$HERE/planner.sh" steps > "$T/tf0" 2> /dev/null && sh "$HERE/planner.sh" teams > "$T/tft" 2> /dev/null || TFR=no   # FP-P1 F-36
  if ! steps15 > "$T/real" 2> "$T/reale"; then sed 's/^/    /' "$T/reale" >&2
    for f in .vid/tw/applied .vid/tw/applied.log .vid/tw/to-place .vid/next/team-answers .vid/RUN-STATE.md .vid/metrics-events; do b=$T/bk.$(echo "$f" | tr / _); if [ -f "$b" ]; then put "$f" < "$b"; else rm -f "$f"; fi; done
    rm -rf .vid/plan .vid/plans; cp -R "$T/bk-plan" .vid/plan; cp -R "$T/bk-plans" .vid/plans
    [ "$(git rev-parse HEAD)" = "$H0" ] || { git reset -q --soft "$H0"; git reset -q -- PLAN.md; git checkout -q "$H0" -- PLAN.md 2>/dev/null || :; }
    die "the apply's steps refused after its dry run passed: rolled back, nothing applied"; fi
  cat "$T/real"
  # FP-P1 F-36: the plan recorded, said; the owner's list written again at once (its failure fails nothing); each team the new plan
  # gives its first steps, named with its area, for the owner to set (the vid-next skill)
  prog now 'The new plan is recorded'; sh "$HERE/next-page.sh" write > /dev/null 2>&1 || :
  # the marks the page showed, recorded once the plan is; refused, the file stays, the command to run again said, and the apply goes on
  if [ -f .vid/next/designs ]; then _dr=0; sh "$HERE/plan.sh" designs read .vid/next/designs > "$T/ds" 2>&1 || _dr=$?
    if [ "$_dr" = 0 ]; then rm -f .vid/next/designs; echo 'designs recorded'; grep -v '^[[:space:]]*$' "$T/ds" | sed 's/^/    /' || :
    else echo "designs not recorded: $(last_ "$T/ds"); they stay in .vid/next/designs, to run again once put right: sh checks/plan.sh designs read .vid/next/designs"; fi; fi
  [ -n "$TFR" ] || ! sh "$HERE/planner.sh" steps > "$T/tf1" 2> /dev/null || awk -F'\t' -v TT="$T/tft" -v B="$T/tf0" '
    function team(l,   t) { if ((l == "" || l == "-") && nl == 1) return one; t = l; if (t in TM) return t; sub(/-[0-9]+$/, "", t); return (t in TM) ? t : "" }
    BEGIN { while ((getline x < TT) > 0) { split(x, a, "\t"); if (a[1] == "") continue; TM[a[1]] = 1; AR[a[1]] = a[2]; TO[++nt] = a[1]; nl += (a[4] + 0 > 0 ? a[4] : 1); one = a[1] }
      while ((getline x < B) > 0) { split(x, a, "\t"); t = team(a[9]); if (t != "") HAD[t] = 1 } }
    { t = team($9); if (t != "") HAS[t] = 1 }
    END { for (i = 1; i <= nt; i++) if ((TO[i] in HAS) && !(TO[i] in HAD)) print "team-first-lanes " TO[i] " | " AR[TO[i]] }' "$T/tf1" || :
  # 6. the posts, each through the one ticket path (GM-4 F5, K1: github.sh tw-hand, which makes its own preparation, the export, the
  # sync, the read and the handovers, under the call's lock, and prints a publish's warnings), each on the owner's words; in order, the
  # open tickets owed amended, all in one call (BL-B1 R6), the apply its cause, each follow-up of a closed ticket's reset or reached rows,
  # then each new step the proposal publishes; a post tw-hand refuses or holds stays owed
  RCP=0; CA="the re-plan applied on the owner's yes, the plan $(cat "$P/block-hash")"
  sh "$HERE/github.sh" tw-sync > "$T/sy" 2>&1 || :; DUX=''; sh "$HERE/writer.sh" due > "$T/due" 2> "$T/e" || { : > "$T/due"; DUX="what is owed could not be read (writer.sh due): $(tail -n 1 "$T/e")"; }   # P9-3: unread, each amendment and follow-up stays owed
  # GM-4 K13 (J4): with one repository (layout: one) the spec goes first into the code repository's folder: the export at the new
  # applied version, then github.sh spec-publish of that export commit (nothing more when it is published there already); a
  # publish refused, or an export failed, holds every post (owed, exit 3), since each would quote a spec the folder lacks
  SPH=''; if [ "$(skey layout)" = one ]; then
    if sh "$HERE/github.sh" spec-export > "$T/sx" 2>&1; then SX=$(awk '$1 == "export" { x = $2 } END { print x }' .vid/tw/log 2> /dev/null)
      # GM-4 K13: spec-publish alone judges what is published (its export, folder and stamp), so the apply keeps no check of its own
      if [ -z "$SX" ]; then SPH='the export made no export line'
      # FB-1 B6: the apply's words recorded on the spec-published line
      elif sh "$HERE/github.sh" spec-publish --words "$WD" "$SX" > "$T/sp" 2>&1; then echo "done spec-publish $(printf %.12s "$SX")"; grep -v '^[[:space:]]*$' "$T/sp" | sed 's/^/    /'
        _sp=$(sed -n "s/^spec-published pr=\([0-9][0-9]*\) export=$(printf %.12s "$SX") .*/\1/p" .vid/tw/log 2> /dev/null | tail -n 1)   # FP-P1 F-36
        # FP-P1 F-36: sent names its pull request; an exit 0 with none for this export (no main yet) sent nothing, in spec-publish's words
        if [ -n "$_sp" ]; then prog now "The spec is sent to the team: pull request #$_sp"
        else prog now "The spec is not sent: $(grep -v '^[[:space:]]*$' "$T/sp" | tail -n 1 | sed 's/^ViD github: //')"; fi
      else SPH="spec-publish $(printf %.12s "$SX"): $(grep -v '^[[:space:]]*$' "$T/sp" | tail -n 1)"; fi
    else SPH="the export: $(grep -v '^[[:space:]]*$' "$T/sx" | tail -n 1)"; fi
    [ -z "$SPH" ] || { RCP=3; echo "owed $SPH"; prog now "The spec's publish is owed: $SPH"; case $SPH in spec-publish*) ;; *) echo 'owed spec-publish: the export did not go out' ;; esac
      printf '%s\n' "$SPH" > "$P/spec-publish"; }; fi   # GM-4 K13: kept with the proposal applied, so the next call shows the owed publish
  post() { if [ -n "$SPH" ]; then RCP=3; echo "owed $1 $2: held, the spec not in the code repository's folder yet ($SPH)"; return 0; fi
    _pk=$1; _ps=$2; shift 2; _pr=0; PGI=$((PGI + 1)); _pw="Ticket $PGI of $PGN: $_ps, $PGW"; prog now "$_pw"   # FP-P1 F-36
    VID_PROG_NOW=$_pw sh "$HERE/github.sh" tw-hand "$_pk" "${_ps#\#}" --words "$WD" "$@" < /dev/null > "$T/po" 2>&1 || _pr=$?   # no input: it runs inside the loops that read the lists below
    if [ "$_pr" = 0 ]; then echo "done $_pk $_ps"; else RCP=3; echo "owed $_pk $_ps: $(grep -v '^[[:space:]]*$' "$T/po" | tail -n 1)"; fi
    grep -v '^[[:space:]]*$' "$T/po" | sed 's/^/    /'; }
  # FP-P1 F-36: N, the posts it makes: each amendment, follow-up and new step owed
  PGI=0; PGN=$( { for n in $(cut -f1 "$P/amend" | sort -un); do if grep -qx "amend $n" "$T/due"; then echo "$n"; fi; done
    while IFS="$TAB" read -r s _r; do if [ -n "$s" ] && grep -qx "new step $s" "$T/due"; then echo "$s"; fi; done < "$P/followup"; cat "$P/publish" 2> /dev/null; } | grep -c . || :)
  # BL-B1 R7: first, how long the posts should take (lib.sh took): the newest amend's and publish's seconds times the posts of each kind
  AO=$(for n in $(cut -f1 "$P/amend" | sort -un); do if grep -qx "amend $n" "$T/due"; then printf ' %s' "$n"; fi; done); AON=$(printf '%s\n' $AO | grep -c . || :)
  [ -n "$SPH" ] || took say amend "$AON" publish $((PGN - AON))
  for n in $(cut -f1 "$P/amend" | sort -un); do case " $AO " in *" $n "*) ;; *) if [ -n "$DUX" ]; then RCP=3; echo "owed amend #$n: $DUX"; else echo "amend #$n: not owed now"; fi ;; esac; done
  # BL-B1 R6 (F-54): the owed amendments in one tw-hand call, one preparation; each ticket its progress line (VID_PROG_EACH), and done
  # when the call exits 0 or names it amended, else owed with the line that names it
  if [ -n "$AO" ] && [ -n "$SPH" ]; then for n in $AO; do RCP=3; echo "owed amend #$n: held, the spec not in the code repository's folder yet ($SPH)"; done
  elif [ -n "$AO" ]; then _pe=''; for n in $AO; do PGI=$((PGI + 1)); _pe="$_pe${_pe:+
}Ticket $PGI of $PGN: #$n, amending"; done; prog now "$(printf '%s\n' "$_pe" | sed -n 1p)"   # FP-P1 F-36
    _hl=$({ cat .vid/tw/log 2> /dev/null || :; } | wc -l | tr -d ' ')   # the log's lines before the call: a ticket is done once it holds its amendment
    _pr=0; VID_PROG_EACH=$_pe sh "$HERE/github.sh" tw-hand amend $AO --words "$WD" --cause "$CA" > "$T/po" 2>&1 || _pr=$?
    # each ticket by what was amended, the log's `amended <n>` lines since; a refused one's reason, indented or not (a partial refusal
    # prints its lines indented)
    for n in $AO; do if [ "$_pr" = 0 ] || awk -v n0="$_hl" -v n="$n" 'NR > n0 && $1 == "amended" && $2 == n { f = 1 } END { exit !f }' .vid/tw/log 2> /dev/null; then echo "done amend #$n"
      else RCP=3; _w=$(sed -n "s/^[[:space:]]*ViD github: #$n not amended: //p" "$T/po" | tail -n 1); echo "owed amend #$n: ${_w:-$(grep -v '^[[:space:]]*$' "$T/po" | tail -n 1)}"; fi; done
    grep -v '^[[:space:]]*$' "$T/po" | sed 's/^/    /'; fi
  awk -F'\t' '$1 == "amend" { print $2 }' "$T/due" | sort -un | while read -r n; do grep -q "^$n$TAB" "$P/amend" || echo "left owed amend #$n: the proposal did not show it"; done
  PGW=follow-up; while IFS="$TAB" read -r s _r; do [ -n "$s" ] || continue; if grep -qx "new step $s" "$T/due"; then post publish "$s"; elif [ -n "$DUX" ]; then RCP=3; echo "owed publish $s: $DUX"; else echo "follow-up $s: not owed now"; fi; done < "$P/followup"
  PGW=publishing; while IFS= read -r s; do [ -n "$s" ] || continue; post publish "$s"; done < "$P/publish"
  # each follow-up due owes after the sync that the proposal did not show (its ticket closed meanwhile) is left
  # owed, named, for the next call's publish move
  for s in $(sed -n 's/^new step //p' "$T/due"); do grep -q "^published [0-9]* .*step=$s " .vid/tw/log || continue; ! grep -q "^$s$TAB" "$P/followup" || continue; grep -qx "$s" "$P/publish" && continue
    RCP=3; echo "owed publish $s: a follow-up the proposal did not show (its ticket closed since the read); the next call lists it"; done
  rm -rf .vid/next/applied-proposal; mv "$P" .vid/next/applied-proposal
  echo "ViD replan: applied — the applied version $(printf %.12s "$TGT"), the plan $(cat .vid/next/applied-proposal/block-hash) ratified in the owner's words"
  exit "$RCP"; }

# titles_: early_'s title lines, the analysis's last output too (P9-11)
# early_ (SP-F69 hotfix): for the listing, said before the owner's yes and refusing nothing: `title\t<break>`, each step whose title the
# issue form gives breaks a title rule (planner.sh titles, the ratification's own check, on the kept proposal's block, else the plan's, at
# HEAD); `dup\t<step>\t#<n>\t<title>`, each follow-up of the kept proposal whose step id the title of an open issue of the round read holds
# (a sub-issue, or one assigned to the owner; one the log publishes apart), a likely duplicate
titles_() { if [ -f .vid/next/proposal/block ]; then set -- --block .vid/next/proposal/block; else set --; fi
  { sh "$HERE/planner.sh" titles "$@" --at HEAD 2> /dev/null || :; } | sed 's/^/title	/'; }
early_() { titles_
  [ -s .vid/next/proposal/followup ] && [ -f .vid/round/read ] || return 0
  awk -F'\t' -v FU=.vid/next/proposal/followup 'BEGIN { while ((getline l < FU) > 0) { split(l, a, "\t"); if (a[1] != "") S[++ns] = a[1] }
      while ((getline l < ".vid/tw/log") > 0) { split(l, a, " "); if (a[1] == "published") P[a[2]] = 1; else if (a[1] == "withdrawn") delete P[a[2]] } }
    function holds(t, id,   o, i, b, c, L) { L = length(id); o = 0; while ((i = index(substr(t, o + 1), id)) > 0) { i += o; b = (i > 1) ? substr(t, i - 1, 1) : ""; c = substr(t, i + L, 1)
        if (b !~ /[A-Za-z0-9_.-]/ && c !~ /[A-Za-z0-9_-]/ && !(c == "." && substr(t, i + L + 1, 1) ~ /[A-Za-z0-9]/)) return 1; o = i } return 0 }
    { n = ""; if ($1 == "sub" && $5 == "OPEN") { n = $4; t = $7 } else if ($1 == "assigned") { n = $2; t = $5 } }
    n != "" && !(n in P) { for (i = 1; i <= ns; i++) if (holds(t, S[i]) && !((S[i] SUBSEP n) in D)) { D[S[i], n] = 1; print "dup\t" S[i] "\t#" n "\t" t } }' .vid/round/read; }

# ready: for the call's listing (U6), one line `apply <analysis|own|analyse|none>\t<why or the block hash or ->`, then `review <needed|none>`
ready_() { reads_
  if [ "$(made_)" = analysis ] && fresh_; then printf 'apply\tanalysis\t%s\n' "$(cat .vid/next/proposal/block-hash)"
  elif [ "$(made_)" = analysis ]; then printf 'apply\tanalyse\t%s\n' "$(stale_ | tr '\t' ' ')"   # BL-B1 R3.2: each part changed, named
  else scope_; adds_; if [ -s "$T/adds" ]; then printf 'apply\tanalyse\t%s\n' "$(paste -sd ';' "$T/adds" | sed 's/;/; /g')"
    elif [ ! -s "$T/pend" ]; then printf 'apply\tnone\t-\n'; else printf 'apply\town\t%s\n' "$(cut -f2,3 "$T/pend" | tr '\t' ' ' | paste -sd ',' - | sed 's/,/, /g')"
      # FB-3 C5 (e, g): its own proposal fresh, due, or not to be made for a reason that stands
      if [ "$(made_)" = own ] && fresh_; then printf 'own\tfresh\t-\n'
      elif [ -s .vid/next/own-refused ] && [ "$(cut -f1 .vid/next/own-refused)" = "$(ownkey_)" ]; then printf 'own\trefused\t%s\n' "$(cut -f2- .vid/next/own-refused)"
      else printf 'own\tdue\t-\n'; fi; fi; fi
  lread "$T/added" planner rows --added --at HEAD || exit 2; if grep -q '[^[:space:]]' "$T/added"; then echo 'review	needed'; else echo 'review	none'; fi; }

sub=${1:-}; [ $# -gt 0 ] && shift || usage
case $sub in
  hash) [ $# -eq 0 ] || usage; manual || ref 'the re-plan runs in GitHub manual alone'; hash_; exit 0 ;;

  # P9-5: for decisions.sh's wait: `fresh`, or `stale` and exit 1; what cannot be read is neither line
  fresh) [ $# -eq 0 ] || usage; [ -f .vid/next/proposal/hash ] || ref 'no proposal is kept (.vid/next/proposal)'; reads_; if fresh_; then echo fresh; exit 0; fi; echo stale; exit 1 ;;
  check) [ $# -ge 1 ] || usage; _cb=$1; shift; parseargs "$@"; [ "$CAND" = .vid/next/candidate ] && [ ! -s "$T/kinds" ] || usage
    reads_; drops_ /dev/null > /dev/null; judge "$_cb"; cat "$T/jo"; ! grep -q '^rule-' "$T/jo" || exit 1; exit 0 ;;

  scope) parseargs "$@"; [ "$CAND" = .vid/next/candidate ] || usage; ! manual || needs_; reads_; scope_   # FB-4 A3: the list first, whatever refuses after it
    printf 'target\t%s\napplied\t%s\n' "$HD" "$A"; cat "$T/pend"
    judge "$T/rb" > /dev/null 2>&1 || :; awk -F'\t' -v OFS='\t' '$1 == "moved" { print "moved-stage", $2, $3, $4 }' "$T/side"
    awk -F'\t' -v OFS='\t' 'NF { print "to-place", $1, $2, $4 }' "$T/tp"
    awk -F'\t' -v OFS='\t' '{ print "team-in", "#" $1, $2, $3 }' "$T/tin"; awk -F'\t' -v OFS='\t' '{ print "team-out", "#" $1, $2 }' "$T/tout"
    awk -F'\t' -v OFS='\t' '{ print "owner-out", "#" $1, $2 }' "$T/tdrop"
    awk -F'\t' -v OFS='\t' '{ print "trigger", $1, $2, $3, $4 }' "$T/trg"
    awk -F'\t' -v OFS='\t' '{ r = $3; gsub(/ /, ",", r); print "ticket", "#" $1, $2, (r == "" ? "-" : r) }' "$T/tk"
    printf 'review\t%s\n' "$REV"; exit 0 ;;

  # BL-B1 R5: the kept proposal's content, as the apply would post and record it now (its handed record and settings read live)
  content) [ $# -eq 0 ] || usage; manual || ref 'the re-plan runs in GitHub manual alone'; [ -f .vid/next/proposal/target ] || ref 'no proposal is kept (.vid/next/proposal)'
    content_ .vid/next/proposal; exit 0 ;;
  analyse) ;;
  apply) unset VIDD_STATE VIDD_TOP; parseargs; apply_ "$@" ;;   # call-cost part 6: a write path, which passes no state on
  # FB-4 A3: with implement-replan listed, what its posts need and lack
  ready) [ $# -eq 0 ] || usage; dstart
    rdall_() { parseargs; ready_ > "$T/rdo"; cat "$T/rdo"
      if grep -q "^apply${TAB}\(analysis\|own\)$TAB" "$T/rdo" && ! grep -q "^own${TAB}refused" "$T/rdo"; then needs_ apply | awk -F'\t' '$3 == "missing" && $2 ~ /^(engines|settings)$/'; early_; fi; }
    dpart ready '' '' rdall_; exit $? ;;
  own) [ $# -eq 0 ] || usage; parseargs; reads_; scope_; adds_; [ ! -s "$T/adds" ] || { sed 's/^/    /' "$T/adds" >&2; ref 'something pending adds a test (above): the apply needs the analysis'; }
    [ -s "$T/pend" ] || ref 'nothing is pending'; own_; echo "ViD replan: the apply's own proposal is in .vid/next/proposal/ — the plan block $(cat .vid/next/proposal/block-hash); nothing recorded or posted"; exit 0 ;;
  page) [ $# -eq 0 ] || usage; reads_; P=.vid/next/proposal; [ -f "$P/block" ] || ref 'no proposal: .vid/next/proposal/ holds none (the analysis makes it)'
    [ "$(cat "$P/target" 2>/dev/null)" = "$HD" ] || fresh_ || ref "the proposal's target is not HEAD, and what it reads changed: analyse again, /vid next planning-analysis"
    rpw_ "$P" || { sed 's/^/    /' "$T/e" >&2 2>/dev/null; ref 'the page could not be written'; }
    sh "$HERE/page.sh" "$P/REPLAN-PAGE.md" --out .vid/pages/REPLAN-PAGE.html > "$T/pg" 2>&1 || { sed 's/^/    /' "$T/pg" >&2; ref 'the page could not be rendered'; }
    echo "page .vid/pages/REPLAN-PAGE.html"; exit 0 ;;
  *) usage ;;
esac

# analyse
# BL-B1 R7: its first output, what it should take (lib.sh took); the apply's own proposal (VID_REPLAN_OWN) says its own in own_
parseargs "$@"; [ -n "${VID_REPLAN_OWN:-}" ] || { took say analysis 1; AS0=$(date -u +%s); }; reads_; scope_
C=$CAND; [ -f "$C/block" ] || ref "no candidate: $C/block is missing (the conversation writes the candidate there, skills/vid-replan/SKILL.md)"
judge "$C/block"; : > "$T/bad"
# U5: a pending-only team addition in its ticket's step by default, out only by `without`
awk -F'\t' -v CS="$T/cs" -v TK="$T/tk" -v TIN="$T/tin" -v TOUT="$T/tout" -v WO="$T/wo" -v RSF="$T/rs" -v LF="$T/c-left" -v TRG="$T/trg" -v REV="$REV" -v RF="$C/review" -v AD="$T/added" "$KEY"'
  BEGIN { while ((getline l < CS) > 0) { split(l, a, "\t"); if (a[1] ~ /:$/) continue; cst[a[1]] = 1; m = split(a[2], r, " "); for (j = 1; j <= m; j++) cin[r[j]] = a[1] }
    while ((getline l < RSF) > 0) { split(l, a, "\t"); rst[a[1]] = 1 }
    while ((getline l < TK) > 0) { split(l, a, "\t"); tst[a[1]] = a[2] }
    # an addition whose ticket maps to no open step is placed in some step, or named without
    while ((getline l < TIN) > 0) { split(l, a, "\t"); s = tst[a[1]]; if (s == "") { if (cin[a[2]] == "") print "team #" a[1] " " a[2] " \342\200\224 the team added it to #" a[1] ", which is no open published ticket: the candidate places it in a step, or the owner names it left out: planning-analysis \342\200\246 without #" a[1] " " a[2]; continue } if (cin[a[2]] != s) print "team #" a[1] " " a[2] " \342\200\224 the team added it to #" a[1] "; the analysis takes it into its step " s " unless the owner names it left out: planning-analysis \342\200\246 without #" a[1] " " a[2] }
    while ((getline l < TOUT) > 0) { split(l, a, "\t"); s = tst[a[1]]; if (s != "" && cin[a[2]] == s) print "team #" a[1] " " a[2] " \342\200\224 named without, yet the candidate puts it in step " s " of #" a[1] }
    while ((getline l < WO) > 0) { split(l, a, "\t"); if (a[1] == "step" && (!(a[2] in cst) || (a[2] in rst))) print "step " a[2] " \342\200\224 without " a[2] " names no new step of the candidate" }
    while ((getline l < TRG) > 0) { split(l, a, "\t"); cov[a[2] " " a[3]] = 1 }
    while ((getline l < LF) > 0) { split(l, a, "\t"); if (a[1] == "no-step" && cin[a[2]] != "") print "left " a[2] " \342\200\224 left alone in no step, yet the candidate puts it in step " cin[a[2]]
      else if (a[1] == "trigger" && !(a[2] in cov)) print "left " a[2] " \342\200\224 names no trigger this analysis covers"
      else if (a[1] != "no-step" && a[1] != "trigger" && l !~ /^[ \t]*$/) print "left " a[1] " \342\200\224 a line of left is no-step or trigger" }
    # the review of the rows ViD adds at HEAD: needed, it is there and in form
    while ((getline l < AD) > 0) { k = key(l); if (k != "") ADD[k] = 1 }
    if (REV == "needed") { n = 0; bad = ""; none = 0
      while ((getline l < RF) > 0) { if (l ~ /^[ \t]*$/) continue; n++; if (l ~ /^[ \t]*none[ \t]*$/) { none = 1; continue }
        if (l !~ /^finding [^ |]+ *\|/) { bad = "a line out of form, " substr(l, 1, 60); continue } x = l; sub(/^finding /, "", x); sub(/ *\|.*/, "", x); if (!(x in ADD)) bad = x " is no row ViD added" }
      if (!n) print "review \342\200\224 the rows ViD" "\047" "s planner adds at HEAD (planner.sh rows --added --at HEAD) need a fresh agent" "\047" "s review: its output, or none, in the candidate" "\047" "s review"
      else if (bad != "") print "review \342\200\224 " bad
      else if (none && n > 1) print "review \342\200\224 none and findings both" } }' < /dev/null > "$T/bad"
# a ticket a test is named taken out of that the candidate leaves with none: no test of it kept in its step (a retired one stays,
# marked, as do the retired= tests its newest log line keeps) and no top-up. An amendment never leaves a ticket with no test (writer.sh refuses one holding none), so its route is the
# ticket writer's withdrawal first, in the owner's words, then the re-plan
awk -F'\t' -v TD="$T/tdrop" -v CS="$T/cs" -v SD="$T/side" -v RH="$T/rh" -v LG=.vid/tw/log 'BEGIN { while ((getline l < TD) > 0) { split(l, a, "\t"); Q[a[1]] = 1; I[a[1]] = I[a[1]] " " a[2] }
    while ((getline l < CS) > 0) { split(l, a, "\t"); if (a[1] ~ /:$/) continue; m = split(a[2], r, " "); for (j = 1; j <= m; j++) cin[r[j]] = a[1] }
    while ((getline l < RH) > 0) { if (l ~ /^#/) continue; split(l, a, "\t"); hk[a[1]] = 1 }
    while ((getline l < SD) > 0) { split(l, a, "\t"); if (a[1] == "topup") U[a[2]] = 1 }
    while ((getline l < LG) > 0) { m = split(l, a, " "); if (a[1] != "published" && a[1] != "amended") continue; RTD[a[2]] = ""; for (j = 3; j <= m; j++) if (a[j] ~ /^retired=/) RTD[a[2]] = substr(a[j], 9) } }
  ($1 in Q) && !($1 in U) { m = split($3, r, " "); k = (RTD[$1] != "" && RTD[$1] != "-") ? 1 : 0; for (j = 1; j <= m; j++) if (r[j] != "-" && (cin[r[j]] == $2 || !(r[j] in hk))) k++
    if (!k) print "without #" $1 I[$1] " \342\200\224 the candidate leaves #" $1 " no test, and an amendment never leaves a ticket with none: withdraw it first, in the owner" "\047" "s words (the ticket writer" "\047" "s withdraw #" $1 " \"<words>\", /vid:vid-tickets), then re-plan" }' "$T/tk" >> "$T/bad"
# FB-4 A1: the candidate's placements, two readers' (the vid-placement-review skill); the apply's own proposal places no test
PLN=0; if [ -z "${VID_REPLAN_OWN:-}" ] && [ ! -f "$C/placement/result" ]; then
  PLN=$(sh "$HERE/planner.sh" placements write "$T/plc" --block "$C/block" --at HEAD --plan-md "$T/cpm" 2> "$T/e" | sed -n 's/^listed //p'); [ -n "$PLN" ] || { sed 's/^/    /' "$T/e" >&2; die "planner.sh placements could not list the candidate's placements"; }
  [ "$PLN" = 0 ] || echo "placements — $PLN to read (planner.sh placements write), and no $C/placement/result: the vid-placement-review skill's two readers" >> "$T/bad"; fi
if grep -q '^rule-' "$T/jo" || [ -s "$T/bad" ]; then grep '^rule-' "$T/jo" >&2 || :; cat "$T/bad" >&2
  ref "the candidate breaks $(grep -c '^rule-' "$T/jo" || :) re-plan rule(s) and $(grep -c . "$T/bad" || :) of the analysis's — nothing written"; fi

# the proposal, built beside its place, then put in whole
mkdir -p .vid/next .vid/pages; PD=.vid/next/.proposal.$$; rm -rf "$PD"; mkdir "$PD"
trap '_x=$? _c=${BASH_COMMAND-exit}; rm -rf "$T" "$PD"; case "$_x:$_c" in 0:exit*|[1-9]*) ;; *) echo "replan.sh: could not run: its own script failed (the error above)" >&2; exit 2 ;; esac' EXIT   # FB-3 C5 (e): a read that dies half way leaves no folder (once put in place, it is there no more)
fail_() { rm -rf "$PD"; ref "$1"; }
cp "$C/block" "$PD/block"; cp "$T/cpm" "$PD/PLAN.md"; cp "$T/c-changes" "$PD/changes"
if [ "$REV" = needed ]; then tr -d '\r' < "$C/review" > "$PD/review"; else printf 'none\n' > "$PD/review"; fi
if [ -z "${VID_REPLAN_OWN:-}" ] && [ -f "$C/placement/result" ]; then cp "$C/placement/result" "$PD/placements"; else : > "$PD/placements"; fi   # FB-4 A1
printf '%s\n' "$HD" > "$PD/target"; hash_ > "$PD/hash"; parts_ all > "$PD/hash-parts"; sed 's/[[:space:]]*$//' "$C/block" | sha > "$PD/block-hash"
{ awk -F'\t' -v OFS='\t' '{ print "kind", $1, ($2 == "" ? "-" : $2) }' "$T/kinds"; awk -F'\t' -v OFS='\t' '{ print "without", $2 }' "$T/wo"; } > "$PD/args"
cp "$T/pend" "$PD/pending"; cp "$T/trg" "$PD/triggers"
# amend (BL-B1 R4.2): each open ticket's tests named taken out of it (dropped, without #<n> <id>) and its top-up (added, R1's rule,
# judge's topup lines), then what the apply owes at the target (writer.sh due --why's why lines): a row reset, reached or retired since
# the ticket's own commit; text a ticket only quotes owes none, so nothing here compares its quotes. And each follow-up of a closed
# ticket, in followup
: > "$PD/amend"; while IFS="$TAB" read -r n _s _rows _at _k; do
  awk -F'\t' -v n="$n" -v OFS='\t' '$1 == n { print n, "dropped", $2 }' "$T/tdrop" >> "$PD/amend"
  awk -F'\t' -v n="$n" -v OFS='\t' '$1 == "topup" && $2 == n { print n, "added", $3 }' "$T/side" >> "$PD/amend"; done < "$T/tk"
owned_ "$T/ow"
awk -F'\t' -v OFS='\t' -v AM="$PD/amend" 'BEGIN { while ((getline l < AM) > 0) { split(l, a, "\t"); H[a[1], a[3]] = 1 } }
  $1 == "amend" && $3 ~ /^(reset|reached|retired)$/ && !(($2, $4) in H) { print $2, $3, $4; H[$2, $4] = 1 }' "$T/ow" >> "$PD/amend"
awk -F'\t' -v OFS='\t' '$1 == "followup" { print $2, $3 }' "$T/ow" > "$PD/followup"; printf 'analysis\n' > "$PD/made"; git hash-object "$PD/review" > "$PD/review-hash"   # the review as the page shows it
# publish: each new step holding a pending change, unless named without
awk -F'\t' -v CS="$T/cs" -v RSF="$T/rs" -v WO="$T/wo" -v SD="$T/side" 'BEGIN { while ((getline l < RSF) > 0) { split(l, a, "\t"); rst[a[1]] = 1 }
    while ((getline l < WO) > 0) { split(l, a, "\t"); if (a[1] == "step") w[a[2]] = 1 }
    while ((getline l < SD) > 0) { split(l, a, "\t"); if (a[1] == "moved") P[a[2]] = 1 } }
  $1 == "pending" && $2 ~ /^(reset|added|reached|moved-stage)$/ { P[$3] = 1 }
  END { while ((getline l < CS) > 0) { split(l, a, "\t"); s = a[1]; if (s ~ /:$/ || (s in rst) || (s in w)) continue; m = split(a[2], r, " "); for (j = 1; j <= m; j++) if (r[j] in P) { print s; break } } }' "$T/pend" > "$PD/publish"
# posts (BL-B1 R4.4): what the apply posts, `amend\t#<n>` for each ticket of an amend line, `publish\t<step>` for each step of publish
# (the candidate's new steps, without applied), `followup\t<step>` for each follow-up due --why owes; the page names exactly these
{ cut -f1 "$PD/amend" | awk 'NF && !s[$0]++ { print "amend\t#" $0 }'; awk 'NF { print "publish\t" $0 }' "$PD/publish"; awk -F'\t' 'NF { print "followup\t" $1 }' "$PD/followup"; } > "$PD/posts"
awk -F'\t' -v OFS='\t' -v TK="$T/tk" 'BEGIN { while ((getline l < TK) > 0) { split(l, a, "\t"); m = split(a[3], r, " "); for (j = 1; j <= m; j++) n[r[j]] = a[1] } }
  NF && $0 !~ /^[ \t]*$/ { x = $1; gsub(/[ \t]/, "", x); if (x != "") print x, n[x], "" }' "$T/c-taken-out" > "$T/to1"
awk -F'\t' -v OFS='\t' -v CS="$T/cs" 'BEGIN { while ((getline l < CS) > 0) { split(l, a, "\t"); m = split(a[2], r, " "); for (j = 1; j <= m; j++) s[r[j]] = a[1] } } { print $1, $2, s[$1] }' "$T/to1" > "$PD/taken-out"
cp "$T/tin" "$PD/team-in"
awk -F'\t' -v OFS='\t' -v RS_="$T/rs" 'BEGIN { while ((getline l < RS_) > 0) { split(l, a, "\t"); if (a[1] ~ /:$/) continue; m = split(a[2], r, " "); for (j = 1; j <= m; j++) f[r[j]] = a[1] } }
  $1 !~ /:$/ { m = split($2, r, " "); for (j = 1; j <= m; j++) { x = r[j]; t[x] = $1; if (f[x] != $1) print x, ((x in f) ? f[x] : "-"), $1 } }
  END { for (x in f) if (!(x in t)) print x, f[x], "-" }' "$T/cs" | sort > "$PD/moves"
# warnings: the check's, then each published step's GM M12 warnings on a scratch copy: the candidate's block in RUN-STATE, HEAD applied
awk '/^(size|builds|held|flagged) / { k = $1; id = $2; w = $0; p = index(w, " \342\200\224 "); print k "\t" id "\t" substr(w, p + 5) }' "$T/jo" > "$PD/warnings"
SC=''; if [ -s "$PD/publish" ]; then
  scratch_ "the new steps' warnings" || fail_ "$SCW"
  rm -rf "$SC/.vid/next/proposal" "$SC/.vid/next/candidate"; printf '%s\n' "$HD" > "$SC/.vid/tw/applied"; cp "$T/cpm" "$SC/PLAN.md"
  awk -v NB="$C/block" 'BEGIN { while ((getline l < NB) > 0) K[++k] = l } /^## The plan/ { s = 1 } s && !d && /^```vid-plan[ \t]*$/ { print; for (i = 1; i <= k; i++) print K[i]; b = 1; d = 1; next } b && /^```[ \t]*$/ { b = 0 } !b { print }' .vid/RUN-STATE.md > "$SC/.vid/RUN-STATE.md"
  ( cd "$SC" && sh "$HERE/next.sh" triggers ) > "$T/m12" 2> "$T/e" || { sed 's/^/    /' "$T/e" >&2; fail_ "the new steps' warnings could not be read (next.sh triggers on a scratch copy holding the candidate)"; }
  awk -F'\t' -v OFS='\t' -v PB="$PD/publish" 'BEGIN { while ((getline l < PB) > 0) P[l] = 1 } $1 == "warning" && $2 == "publish" && ($3 in P) { print $4, $3, $5 "; " $6 }' "$T/m12" >> "$PD/warnings"
fi
# left: the rows left in no step, the re-cut rows left in their tickets, the to-place rows kept, the triggers, the team's, the steps
{ awk -F'\t' -v OFS='\t' -v LF="$T/c-left" 'BEGIN { while ((getline l < LF) > 0) { split(l, a, "\t"); if (a[1] == "no-step") W[a[2]] = a[3] } } $1 == "no-step" { print "no-step", $2, W[$2] }' "$T/side"
  awk -F'\t' -v OFS='\t' '$1 == "other-stage" { print "other-stage", $2 " #" $3, "a landed re-cut moved it to stage " $4 "; it stays in #" $3 ", where it was published, on the to-place list" }' "$T/side"
  keptin_ "$T/cs" > "$T/kin"   # FB-4 A1b: a test left in another stage's step is said too
  awk -F'\t' -v OFS='\t' -v CS="$T/cs" -v K="$T/kin" 'BEGIN { while ((getline l < CS) > 0) { split(l, a, "\t"); m = split(a[2], r, " "); for (j = 1; j <= m; j++) c[r[j]] = a[1] } while ((getline l < K) > 0) k[l] = 1 }
    NF && (!($1 in c) || ($1 in k)) { print "kept", $1, "on the to-place list (" $2 "): " $4 (($1 in k) ? " (still in step " c[$1] ", of another stage)" : "") }' "$T/tp"
  awk -F'\t' -v OFS='\t' '$1 == "trigger" { print "trigger", $2, $3 }' "$T/c-left"
  awk -F'\t' -v OFS='\t' '{ print "team", "#" $1 " " $2, "left out in the owner" "\047" "s words: without #" $1 " " $2 }' "$T/tout"
  awk -F'\t' -v OFS='\t' '$1 == "step" { print "step", $2, "not published by the apply, in the owner" "\047" "s words: without " $2 }' "$T/wo"; } > "$PD/left"

# SP-F72: the apply's steps up to the plan change, tried here on a scratch copy (the warnings' own when it was made, its three files put
# back), so what the plan step refuses is said now and never first after the owner's yes; nothing to try while the block is the newest
# recorded plan. The plan step needs the call's stage, vid-connect's to open and copied with .vid/: with the gate off it is not tried, and said
_lp=$(grep '^plan-change ' .vid/metrics-events 2>/dev/null | tail -n 1 | sed -n 's/^plan-change what=[^ ]* hash=\([0-9a-f]*\) .*/\1/p')
if [ "$_lp" = "$(cat "$PD/block-hash")" ]; then :; elif ! _g=$(sh "$HERE/plan.sh" gate 2>/dev/null); then echo "ViD replan: the plan change was not tried, the call's stage is not on: ${_g#off }" >&2; else
  if [ -n "$SC" ]; then for f in .vid/RUN-STATE.md .vid/tw/applied; do cp "$f" "$SC/$f" 2>/dev/null || rm -f "$SC/$f"; done; git -C "$SC" checkout -q HEAD -- PLAN.md || :
  else scratch_ "the plan change's try" || fail_ "$SCW"; fi
  rm -rf "$SC/.vid/next/proposal"; mkdir -p "$SC/.vid/next"; cp -R "$PD" "$SC/.vid/next/proposal"
  ( cd "$SC" && WD='the analysis, on a scratch copy' TGT=$HD PO=--plan-only && steps15 ) > "$T/dry" 2> "$T/drye" || { sed 's/^/    /' "$T/drye" >&2
    fail_ "the plan's own checks refuse the candidate, as the apply would meet them: $(grep -v '^ ' "$T/drye" | tail -n 1) (above) — nothing written"; }
fi

# BL-B1 R5.2: what the apply posts and records, item by item; written beside it, then put in place, since content_ keeps a proposal's
# own content's `at` lines once its content file is there, and the file a redirection makes is there before content_ writes a line
content_ "$PD" "$T/rh" > "$T/pcontent" || fail_ "the proposal's content could not be read (replan.sh content)"; cp "$T/pcontent" "$PD/content"

# the page (BL-B1 R2), in plain words
BH=$(cat "$PD/block-hash"); PH=$(cat "$PD/hash"); rpw_ "$PD" || { sed 's/^/    /' "$T/e" >&2 2>/dev/null; fail_ 'the page could not be written'; }
rm -rf .vid/next/proposal; mv "$PD" .vid/next/proposal
sh "$HERE/page.sh" .vid/next/proposal/REPLAN-PAGE.md --out .vid/pages/REPLAN-PAGE.html > "$T/pg" 2>&1 || { sed 's/^/    /' "$T/pg" >&2; rm -rf .vid/next/proposal; ref 'the page could not be written — no proposal kept'; }
[ -n "${VID_REPLAN_OWN:-}" ] || took add analysis $(( $(date -u +%s) - AS0 ))   # BL-B1 R7
echo "ViD replan: the proposal is in .vid/next/proposal/ — the plan block $BH, the proposal $PH; nothing recorded or posted"
echo "page .vid/pages/REPLAN-PAGE.html"
[ -n "${VID_REPLAN_OWN:-}" ] || titles_   # P9-11: said before the owner's yes, refusing nothing
exit
